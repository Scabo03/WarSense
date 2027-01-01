import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// IL COPIONE DELLA PARTITA SALVATA CON LA BUILD 41 (00 §15; incarico 42; RDA-253): un regno col mondo e un
/// fronte aperto sul guado, nato con la QUINTA edizione delle regole, con le scorte e un agguato ordinato, lasciato a metà. Usa
/// soltanto ciò che esisteva nel codice della build 41 (commit `a8cbc61`, valori 0.24.0), perché lo stesso file, copiato nel
/// pacchetto di allora, ne scriva i giornali — così il confronto è fra due codici diversi e non di un codice
/// con sé stesso. `GeneraFixtureBuild41Test` lo esegue e ne scrive i file quando la variabile d'ambiente
/// `WARSENSE_FIXTURE_BUILD_41` indica dove; le fixture NON si rigenerano col codice di oggi.
enum CopioniBuild41 {

    static let versione = "0.24.0"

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
                                            versioneTesti: "0.1.1", cartella: cartella, seme: 410,
                                            identificatore: "regno-build-41", difficolta: nil)
        let (scorte, _) = try await regno.esegui(.compraScorte)
        XCTAssertNil(scorte.motivo)
        let (destinata, _) = try await regno.esegui(.destina(unita: "corvo", alFronte: false))
        XCTAssertNil(destinata.motivo)
        let aperta = try await regno.apriCampagna(
            fronte: "guado", scenarioDelFronte: try XCTUnwrap(fronti["guado"]), valori: valori,
            valoriCampagna: valoriCampagna, versioneTesti: "0.1.1", cartellaDelRegno: cartella, seme: 411,
            identificatore: "fronte-guado-build-41", giorno: nil)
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

    /// IL REGNO GIÀ VINTO: il mondo di allora ne aveva uno solo, e presa la capitale non restava nessuno. Comincia dal regno
    /// com'era con la capitale presa — lo stato che il motore di allora dà —, e ne gioca altri due anni: l'inverno, le sue
    /// quattro schermate con una leva ordinata, la primavera.
    static func regnoGiaVinto(in cartella: URL, valori: ValoriDiGioco) async throws -> SessioneRegno {
        let valoriRegno = try valoriRegno(valori)
        let fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
        let motore = MotoreRegno(valori: valoriRegno, fronti: fronti)
        var stato = try motore.statoIniziale()
        stato.anno = 7
        stato.territoriPresi = valoriRegno.fronti.map(\.identificatore)
        stato.regnoAvversario?.vinto = true
        stato.regnoAvversario?.regno.forze = .vuote
        stato.regnoAvversario?.presidi = [:]
        try FileManager.default.createDirectory(at: cartella, withIntermediateDirectories: true)
        _ = try Giornale.nuovo(a: cartella.appendingPathComponent(SessioneRegno.nomeGiornale),
                               fondazione: FondazioneRegno(versioneSchema: FondazioneRegno.schemaCorrente, versioneValori: valori.versioneEffettiva,
                                                           versioneTesti: "0.1.1", seme: 412, identificatore: "regno-vinto-build-41",
                                                           modalita: FondazioneRegno.modalitaASciami, statoIniziale: stato))
        let regno = try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: fronti,
                                            versioneValori: valori.versioneEffettiva, versioniCompatibili: valori.versioniCompatibili)
        for _ in 0..<2 {
            let inverno = try await regno.esegui(.attendiInverno)
            XCTAssertNil(inverno.esito.motivo)
            _ = try await regno.esegui(.ordina(voce: "leva_fanteria_leggera", bersaglio: nil))
            for _ in 0..<4 { _ = try await regno.esegui(.prosegui) }
        }
        return regno
    }
}

/// Scrive le fixture della build 41, quando si esegue nel pacchetto di quella build con la variabile
/// d'ambiente che indica la cartella; altrove è saltata.
final class GeneraFixtureBuild41Test: XCTestCase {
    func test_genera_le_fixture_della_build_40() async throws {
        guard let percorso = ProcessInfo.processInfo.environment["WARSENSE_FIXTURE_BUILD_41"] else {
            throw XCTSkip("si esegue soltanto nel pacchetto della build 41")
        }
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(valori.versione, CopioniBuild41.versione, "le fixture si generano coi valori della build 41")
        let valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        let cartella = URL(fileURLWithPath: percorso).appendingPathComponent("SalvataggioRegnoBuild41")
        try? FileManager.default.removeItem(at: cartella)
        let partita = try await CopioniBuild41.regnoColFronte(in: cartella, valori: valori, valoriCampagna: valoriCampagna)
        func scrivi(_ impronta: String, in cartella: URL) throws {
            try (impronta + "\n").write(to: cartella.appendingPathComponent("impronta.txt"), atomically: true, encoding: .utf8)
        }
        try scrivi(await partita.regno.impronta(), in: cartella)
        try scrivi(await partita.fronte.impronta(), in: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")))
        let vinto = URL(fileURLWithPath: percorso).appendingPathComponent("SalvataggioRegnoVintoBuild41")
        try? FileManager.default.removeItem(at: vinto)
        try scrivi(await CopioniBuild41.regnoGiaVinto(in: vinto, valori: valori).impronta(), in: vinto)
        let stato = await partita.fronte.stato
        print("FIXTURE-BUILD-41 giorno \(stato.giorno) conclusione \(String(describing: stato.conclusione)) gruppi "
              + stato.gruppiOrdinati.map { "\($0.parte.rawValue):\($0.nome)@\($0.posizione.riga),\($0.posizione.colonna)" }.joined(separator: " "))
    }
}
