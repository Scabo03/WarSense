import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// IL COPIONE DELLA PARTITA SALVATA CON LA BUILD 40 (00 §15; incarico 41; RDA-242): un regno col mondo e un
/// fronte aperto sul guado, nato con la QUARTA edizione delle regole, con le scorte e un agguato ordinato, lasciato a metà. Usa
/// soltanto ciò che esisteva nel codice della build 40 (commit `342f9ba`, valori 0.23.0), perché lo stesso file, copiato nel
/// pacchetto di allora, ne scriva i giornali — così il confronto è fra due codici diversi e non di un codice
/// con sé stesso. `GeneraFixtureBuild40Test` lo esegue e ne scrive i file quando la variabile d'ambiente
/// `WARSENSE_FIXTURE_BUILD_40` indica dove; le fixture NON si rigenerano col codice di oggi.
enum CopioniBuild40 {

    static let versione = "0.23.0"

    static func valoriRegno(_ valori: ValoriDiGioco) throws -> ValoriRegno {
        try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                   miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
    }

    /// Chiude giornate sul fronte col comando del giocatore, concludendo ogni battaglia che nasce con l'esito
    /// scritto qui: perde chi è entrato nella casella dell'altro, e lascia il fronte; l'altro resta com'era.
    static func chiudi(_ giornate: Int, _ campagna: SessioneCampagna) async throws {
        var fatte = 0
        while fatte < giornate, await campagna.stato.conclusione == nil {
            let stato = await campagna.stato
            if let battaglia = stato.battaglieInSospeso.first {
                let mio = try XCTUnwrap(stato.gruppi[battaglia.gruppoGiocatore])
                _ = try await campagna.concludiBattaglia(EsitoInCampagna(
                    identificatore: battaglia.identificatore, casella: battaglia.casella, sconfitto: .avversario,
                    modo: .annientamento, gruppoGiocatore: battaglia.gruppoGiocatore,
                    gruppoAvversario: battaglia.gruppoAvversario, composizioneGiocatore: mio.composizione,
                    composizioneAvversario: [], posizioneGiocatore: battaglia.casella,
                    posizioneAvversario: nil))
                continue
            }
            _ = try await campagna.chiudiGiornata()
            fatte += 1
        }
    }

    /// Ordina al gruppo con quel nome la marcia verso la casella adiacente che più lo avvicina alla meta, se una
    /// marcia è possibile; altrimenti nulla: la giornata la chiude il comando.
    static func avanza(_ campagna: SessioneCampagna, _ nome: String, verso meta: Cella) async throws {
        let stato = await campagna.stato
        guard let gruppo = stato.gruppiInAttesa(di: .giocatore).first(where: { $0.nome == nome }) else { return }
        let vista = await campagna.vista(per: .giocatore)
        let griglia = stato.griglia
        let passi = vista.destinazioniValide(per: gruppo.id)
            .filter { griglia.distanza($0, meta) < griglia.distanza(gruppo.posizione, meta) }
            .sorted { (griglia.distanza($0, meta), $0) < (griglia.distanza($1, meta), $1) }
        guard let casella = passi.first, let comando = vista.comandoDiMarcia(per: gruppo.id, a: casella) else { return }
        let esito = try await campagna.esegui(comando, parte: .giocatore).esito
        XCTAssertTrue(esito.eValido, "marcia respinta: \(String(describing: esito.motivo))")
    }

    /// Il regno del gioco, alla difficoltà di riferimento: tiene in patria Corvo, apre un fronte sul guado con
    /// tutto il resto, e Lupo marcia verso il quartier generale avversario per dodici giornate — oltre la linea
    /// di mezzo della mappa, dove consuma i viveri che le scorte hanno allungato —; poi chiama Corvo dalla patria,
    /// mette Lupo in agguato per due giornate e, con l'ordine della terza già dato, lascia il fronte aperto.
    static func regnoColFronte(in cartella: URL, valori: ValoriDiGioco, valoriCampagna: ValoriCampagna) async throws
        -> (regno: SessioneRegno, fronte: SessioneCampagna) {
        let valoriRegno = try valoriRegno(valori)
        let fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
        let regno = try await SessioneRegno(nuovo: valoriRegno, fronti: fronti, versioneValori: valori.versioneEffettiva,
                                            versioneTesti: "0.1.1", cartella: cartella, seme: 400,
                                            identificatore: "regno-build-40", difficolta: nil)
        let (scorte, _) = try await regno.esegui(.compraScorte)
        XCTAssertNil(scorte.motivo)
        let (destinata, _) = try await regno.esegui(.destina(unita: "corvo", alFronte: false))
        XCTAssertNil(destinata.motivo)
        let aperta = try await regno.apriCampagna(
            fronte: "guado", scenarioDelFronte: try XCTUnwrap(fronti["guado"]), valori: valori,
            valoriCampagna: valoriCampagna, versioneTesti: "0.1.1", cartellaDelRegno: cartella, seme: 401,
            identificatore: "fronte-guado-build-40", giorno: nil)
        XCTAssertNil(aperta.esito.motivo)
        let fronte = try XCTUnwrap(aperta.campagna)
        let suo = await fronte.stato.mappa.quartierGenerale(di: .avversario)
        // La meta è la casella accanto al quartier generale avversario dalla parte del giocatore: Lupo vi arriva
        // e vi resta, senza entrare.
        let meta = Cella(riga: suo.riga + 2, colonna: suo.colonna)
        for giornata in 1...12 {
            try await avanza(fronte, "lupo", verso: meta)
            if giornata == 6 {
                let chiamata = try await regno.chiama("corvo", sul: "guado", campagna: fronte)
                XCTAssertNil(chiamata.esito.motivo)
            }
            try await chiudi(1, fronte)
        }
        // L'agguato di allora: nasconde da subito, e si perde a ogni mattina.
        for giornata in 1...3 {
            guard let lupo = await fronte.stato.gruppiInAttesa(di: .giocatore).first(where: { $0.nome == "lupo" }) else { break }
            let ordinato = try await fronte.esegui(.imboscata(gruppo: lupo.id), parte: .giocatore)
            XCTAssertNil(ordinato.esito.motivo)
            if giornata < 3 { try await chiudi(1, fronte) }
        }
        return (regno, fronte)
    }
}

/// Scrive le fixture della build 40, quando si esegue nel pacchetto di quella build con la variabile
/// d'ambiente che indica la cartella; altrove è saltata.
final class GeneraFixtureBuild40Test: XCTestCase {
    func test_genera_le_fixture_della_build_40() async throws {
        guard let percorso = ProcessInfo.processInfo.environment["WARSENSE_FIXTURE_BUILD_40"] else {
            throw XCTSkip("si esegue soltanto nel pacchetto della build 40")
        }
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(valori.versione, CopioniBuild40.versione, "le fixture si generano coi valori della build 40")
        let valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        let cartella = URL(fileURLWithPath: percorso).appendingPathComponent("SalvataggioRegnoBuild40")
        try? FileManager.default.removeItem(at: cartella)
        let partita = try await CopioniBuild40.regnoColFronte(in: cartella, valori: valori, valoriCampagna: valoriCampagna)
        func scrivi(_ impronta: String, in cartella: URL) throws {
            try (impronta + "\n").write(to: cartella.appendingPathComponent("impronta.txt"), atomically: true, encoding: .utf8)
        }
        try scrivi(await partita.regno.impronta(), in: cartella)
        try scrivi(await partita.fronte.impronta(), in: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")))
        let stato = await partita.fronte.stato
        print("FIXTURE-BUILD-40 giorno \(stato.giorno) conclusione \(String(describing: stato.conclusione)) gruppi "
              + stato.gruppiOrdinati.map { "\($0.parte.rawValue):\($0.nome)@\($0.posizione.riga),\($0.posizione.colonna)" }.joined(separator: " "))
    }
}
