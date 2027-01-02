import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// I COPIONI DELLE PARTITE SALVATE CON LA BUILD 44 (00 §15; incarico 44; RDA-275): ciò che i numeri della taratura cambierebbero se
/// il gioco li usasse per rigiocare il passato. UN REGNO a livello facile che ha appena vinto il primo avversario: con l'inverno
/// confina Moldar, e passano tre anni di leve, riserva e presidi, che nessuna riga del giornale racconta. E UNA BATTAGLIA di
/// cavalleria lasciata a metà, coi reparti già feriti: i loro punti vita per uomo sono cambiati. Usa soltanto ciò che esisteva
/// nel codice della build 44 (commit `70bd302`, valori 0.27.0); `GeneraFixtureBuild44Test` lo esegue nel pacchetto di allora
/// quando `WARSENSE_FIXTURE_BUILD_44` indica dove. Le fixture NON si rigenerano col codice di oggi.
enum CopioniBuild44 {

    static let versione = "0.27.0"

    static func regnoDiTreAnni(in cartella: URL, valori: ValoriDiGioco) async throws -> SessioneRegno {
        let valoriRegno = try CopioniBuild43.valoriRegno(valori)
        let fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
        var stato = try MotoreRegno(valori: valoriRegno, fronti: fronti).statoIniziale()
        stato.anno = 8
        stato.difficolta = "facile"
        stato.territoriPresi = valoriRegno.fronti.map(\.identificatore)
        stato.regnoAvversario?.vinto = true
        stato.regnoAvversario?.regno.forze = .vuote
        stato.regnoAvversario?.presidi = [:]
        try FileManager.default.createDirectory(at: cartella, withIntermediateDirectories: true)
        _ = try Giornale.nuovo(a: cartella.appendingPathComponent(SessioneRegno.nomeGiornale),
                               fondazione: FondazioneRegno(versioneSchema: FondazioneRegno.schemaCorrente, versioneValori: valori.versioneEffettiva,
                                                           versioneTesti: "0.1.1", seme: 440, identificatore: "regno-build-44",
                                                           modalita: FondazioneRegno.modalitaASciami, statoIniziale: stato))
        let regno = try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: fronti,
                                            versioneValori: valori.versioneEffettiva, versioniCompatibili: valori.versioniCompatibili)
        for _ in 0..<3 {
            _ = try await regno.esegui(.attendiInverno)
            _ = try await regno.esegui(.ordina(voce: "leva_fanteria_pesante", bersaglio: nil))
            for _ in 0..<4 { _ = try await regno.esegui(.prosegui) }
            // Il fronte che Moldar può avere aperto con la primavera si lascia cadere: l'inverno arriva comunque.
            let adesso = await regno.stato
            for fronte in adesso.frontiAperti {
                _ = try await regno.concludiCampagna(EsitoCampagna(
                    fronte: fronte.territorio, anno: adesso.anno, modo: .presa, vincitore: .avversario, giornate: 20,
                    battaglieVinte: 0, battagliePerse: 0, superstiti: .vuote, superstitiAvversari: .vuote,
                    riservaAvversaria: adesso.regnoAvversario?.riservaPartita(per: fronte.territorio) ?? .vuote))
            }
        }
        return regno
    }

    static func battagliaDiCavalleria(in cartella: URL, valori: ValoriDiGioco) async throws -> SessioneBattaglia {
        func reparto(_ archetipo: String, _ atomi: Int64, _ esemplari: Int) -> ScenarioBattaglia.ElementoScenario {
            ScenarioBattaglia.ElementoScenario(archetipo: archetipo, protezione: .antiSaturazione, atomi: atomi, esemplari: esemplari)
        }
        let scenario = ScenarioBattaglia(
            formato: "cento", caratteristica: "campo_aperto", ostacoli: [], primoOccupante: .avversario, imboscata: false,
            deckGiocatore: [reparto("cavalleria_manovrata", 6, 3), reparto("fanteria_pesante", 12, 1)],
            deckAvversario: [reparto("cavalleria_manovrata", 6, 2), reparto("fanteria_leggera", 18, 1)],
            ufficialeAvversario: "ardan", fase: .arcaica)
        let sessione = try await SessioneBattaglia(nuova: scenario, valori: valori, versioneTesti: "0.1.1", cartella: cartella,
                                                   seme: 441, identificatore: "battaglia-build-44")
        let motore = MotoreBattaglia(valori: valori)
        let tattici = Parte.allCases.map { TatticoBattaglia(motore: motore, ufficiale: valori.ufficiali["ardan"]!, parte: $0) }
        // Si ferma al primo giro in cui un reparto di cavalleria di ciascuna parte è ferito e ancora vivo.
        for _ in 0..<2_000 {
            let stato = await sessione.stato
            let pieno = valori.archetipi["cavalleria_manovrata"]!.puntiVitaPerAtomo * 6
            let feriti = Set(stato.sciami.values.filter { $0.archetipo == "cavalleria_manovrata" && $0.serbatoio < pieno }.map(\.parte))
            if stato.esito != nil || feriti.count == 2 { break }
            let tattico = tattici.first { $0.parte == stato.parteDiTurno }!
            _ = try await sessione.esegui(tattico.prossimoComando(stato: stato), parte: stato.parteDiTurno)
        }
        return sessione
    }
}

final class GeneraFixtureBuild44Test: XCTestCase {
    func test_genera_le_fixture_della_build_44() async throws {
        guard let percorso = ProcessInfo.processInfo.environment["WARSENSE_FIXTURE_BUILD_44"] else {
            throw XCTSkip("si esegue soltanto nel pacchetto della build 44")
        }
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(valori.versione, CopioniBuild44.versione, "le fixture si generano coi valori della build 44")
        func scrivi(_ impronta: String, in cartella: URL) throws {
            try (impronta + "\n").write(to: cartella.appendingPathComponent("impronta.txt"), atomically: true, encoding: .utf8)
        }
        let radice = URL(fileURLWithPath: percorso)
        let delRegno = radice.appendingPathComponent("SalvataggioRegnoBuild44"), dellaBattaglia = radice.appendingPathComponent("SalvataggioBattagliaBuild44")
        for c in [delRegno, dellaBattaglia] { try? FileManager.default.removeItem(at: c) }
        let regno = try await CopioniBuild44.regnoDiTreAnni(in: delRegno, valori: valori)
        try scrivi(await regno.impronta(), in: delRegno)
        let battaglia = try await CopioniBuild44.battagliaDiCavalleria(in: dellaBattaglia, valori: valori)
        try scrivi(await battaglia.impronta(), in: dellaBattaglia)
        let s = await regno.stato, b = await battaglia.stato
        print("FIXTURE-BUILD-44 anno \(s.anno) avversario \(s.regnoAvversario?.identificatore ?? "primo") misura \(s.regnoAvversario?.regno.forze.consistenzaInArmi.misura ?? 0) fronti \(s.frontiDellAnno.count); battaglia giro \(b.giro) esito \(String(describing: b.esito)) sciami \(b.sciami.count)")
    }
}
