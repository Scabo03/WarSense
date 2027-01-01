import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// IL COPIONE DELLA PARTITA SALVATA CON LA BUILD 42 (00 §15; incarico 43; RDA-262): un regno col mondo e un
/// fronte aperto sul guado, nato con la SESTA edizione delle regole, con le scorte e una postazione rinforzata, lasciato a metà. Usa
/// soltanto ciò che esisteva nel codice della build 42 (commit `6078f4b`, valori 0.25.0), perché lo stesso file, copiato nel
/// pacchetto di allora, ne scriva i giornali — così il confronto è fra due codici diversi e non di un codice
/// con sé stesso. `GeneraFixtureBuild42Test` lo esegue e ne scrive i file quando la variabile d'ambiente
/// `WARSENSE_FIXTURE_BUILD_42` indica dove; le fixture NON si rigenerano col codice di oggi.
enum CopioniBuild42 {

    static let versione = "0.25.0"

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
    /// fa rinforzare a Lupo la postazione, e due giornate dopo lascia il fronte aperto.
    static func regnoColFronte(in cartella: URL, valori: ValoriDiGioco, valoriCampagna: ValoriCampagna) async throws
        -> (regno: SessioneRegno, fronte: SessioneCampagna) {
        let valoriRegno = try valoriRegno(valori)
        let fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
        let regno = try await SessioneRegno(nuovo: valoriRegno, fronti: fronti, versioneValori: valori.versioneEffettiva,
                                            versioneTesti: "0.1.1", cartella: cartella, seme: 410,
                                            identificatore: "regno-build-42", difficolta: nil)
        let (scorte, _) = try await regno.esegui(.compraScorte)
        XCTAssertNil(scorte.motivo)
        let (destinata, _) = try await regno.esegui(.destina(unita: "corvo", alFronte: false))
        XCTAssertNil(destinata.motivo)
        let aperta = try await regno.apriCampagna(
            fronte: "guado", scenarioDelFronte: try XCTUnwrap(fronti["guado"]), valori: valori,
            valoriCampagna: valoriCampagna, versioneTesti: "0.1.1", cartellaDelRegno: cartella, seme: 411,
            identificatore: "fronte-guado-build-42", giorno: nil)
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
        // La postazione rinforzata, che è della build 42: la si ordina una volta, e vale finché Lupo non si sposta.
        if let lupo = await fronte.stato.gruppiInAttesa(di: .giocatore).first(where: { $0.nome == "lupo" }) {
            let ordinato = try await fronte.esegui(.rinforzo(gruppo: lupo.id), parte: .giocatore)
            XCTAssertNil(ordinato.esito.motivo)
        }
        try await chiudi(2, fronte)
        return (regno, fronte)
    }

    /// I DUE REGNI GIÀ VINTI: il mondo di allora ne aveva due, e presa anche la capitale di Moldar non restava nessuno. Comincia
    /// da Moldar vinto — lo stato che il motore di allora dà —, e ne gioca altri due anni: l'inverno, le sue quattro schermate
    /// con una leva ordinata, la primavera.
    static func regnoGiaVinto(in cartella: URL, valori: ValoriDiGioco) async throws -> SessioneRegno {
        let valoriRegno = try valoriRegno(valori)
        let fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
        let motore = MotoreRegno(valori: valoriRegno, fronti: fronti)
        var stato = try motore.statoIniziale()
        stato.anno = 15
        stato.regniVinti = 1
        stato.regnoAvversario?.identificatore = "moldar"
        stato.acquisizioni = ["ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette"]
        stato.territoriPresi = valoriRegno.tuttiIFronti.map(\.identificatore)
        stato.regnoAvversario?.vinto = true
        stato.regnoAvversario?.regno.forze = .vuote
        stato.regnoAvversario?.presidi = [:]
        try FileManager.default.createDirectory(at: cartella, withIntermediateDirectories: true)
        _ = try Giornale.nuovo(a: cartella.appendingPathComponent(SessioneRegno.nomeGiornale),
                               fondazione: FondazioneRegno(versioneSchema: FondazioneRegno.schemaCorrente, versioneValori: valori.versioneEffettiva,
                                                           versioneTesti: "0.1.1", seme: 412, identificatore: "regno-vinto-build-42",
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

/// Scrive le fixture della build 42, quando si esegue nel pacchetto di quella build con la variabile
/// d'ambiente che indica la cartella; altrove è saltata.
final class GeneraFixtureBuild42Test: XCTestCase {
    func test_genera_le_fixture_della_build_42() async throws {
        guard let percorso = ProcessInfo.processInfo.environment["WARSENSE_FIXTURE_BUILD_42"] else {
            throw XCTSkip("si esegue soltanto nel pacchetto della build 42")
        }
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(valori.versione, CopioniBuild42.versione, "le fixture si generano coi valori della build 42")
        let valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        let cartella = URL(fileURLWithPath: percorso).appendingPathComponent("SalvataggioRegnoBuild42")
        try? FileManager.default.removeItem(at: cartella)
        let partita = try await CopioniBuild42.regnoColFronte(in: cartella, valori: valori, valoriCampagna: valoriCampagna)
        func scrivi(_ impronta: String, in cartella: URL) throws {
            try (impronta + "\n").write(to: cartella.appendingPathComponent("impronta.txt"), atomically: true, encoding: .utf8)
        }
        try scrivi(await partita.regno.impronta(), in: cartella)
        try scrivi(await partita.fronte.impronta(), in: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")))
        let vinto = URL(fileURLWithPath: percorso).appendingPathComponent("SalvataggioRegnoVintoBuild42")
        try? FileManager.default.removeItem(at: vinto)
        try scrivi(await CopioniBuild42.regnoGiaVinto(in: vinto, valori: valori).impronta(), in: vinto)
        let stato = await partita.fronte.stato
        print("FIXTURE-BUILD-42 giorno \(stato.giorno) conclusione \(String(describing: stato.conclusione)) gruppi "
              + stato.gruppiOrdinati.map { "\($0.parte.rawValue):\($0.nome)@\($0.posizione.riga),\($0.posizione.colonna)" }.joined(separator: " "))
    }
}
