import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// IL COPIONE DELLA PARTITA SALVATA CON LA BUILD 43 (00 §15; incarico 43; RDA-266): un regno della fase antica, con un gruppo che ha
/// due macchine da tiro, e un fronte aperto sul guado nato con la SESTA edizione delle regole, dove marcia per otto giornate. Usa
/// soltanto ciò che esisteva nel codice della build 43 (commit `4492fca`, valori 0.26.0), perché lo stesso file, copiato nel
/// pacchetto di allora, ne scriva i giornali. `GeneraFixtureBuild43Test` lo esegue quando la variabile d'ambiente
/// `WARSENSE_FIXTURE_BUILD_43` indica dove; la fixture NON si rigenera col codice di oggi.
enum CopioniBuild43 {

    static let versione = "0.26.0"

    static func valoriRegno(_ valori: ValoriDiGioco) throws -> ValoriRegno {
        try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                   miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
    }

    static func regnoColFronte(in cartella: URL, valori: ValoriDiGioco, valoriCampagna: ValoriCampagna) async throws
        -> (regno: SessioneRegno, fronte: SessioneCampagna) {
        let valoriRegno = try valoriRegno(valori)
        let fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
        var stato = try MotoreRegno(valori: valoriRegno, fronti: fronti).statoIniziale()
        stato.anno = 9
        stato.acquisizioni = ["ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette", "carico_animale", "corpo_permanente", "macchina_da_tiro"]
        guard case .sciami(let formazioni, let prossimo) = stato.forze else { throw XCTSkip("un regno a sciami") }
        stato.forze = .sciami(formazioni: formazioni.map { f in
            guard f.nome == "lupo" else { return f }
            var con = f; con.composizione = f.composizione + [Reparto(archetipo: "macchina_tiro", atomi: 2)]; return con
        }, prossimoNome: prossimo)
        try FileManager.default.createDirectory(at: cartella, withIntermediateDirectories: true)
        _ = try Giornale.nuovo(a: cartella.appendingPathComponent(SessioneRegno.nomeGiornale),
                               fondazione: FondazioneRegno(versioneSchema: FondazioneRegno.schemaCorrente, versioneValori: valori.versioneEffettiva,
                                                           versioneTesti: "0.1.1", seme: 430, identificatore: "regno-build-43",
                                                           modalita: FondazioneRegno.modalitaASciami, statoIniziale: stato))
        let regno = try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: fronti,
                                            versioneValori: valori.versioneEffettiva, versioniCompatibili: valori.versioniCompatibili)
        let aperta = try await regno.apriCampagna(
            fronte: "guado", scenarioDelFronte: try XCTUnwrap(fronti["guado"]), valori: valori,
            valoriCampagna: valoriCampagna, versioneTesti: "0.1.1", cartellaDelRegno: cartella, seme: 431,
            identificatore: "fronte-guado-build-43", giorno: nil)
        XCTAssertNil(aperta.esito.motivo)
        let fronte = try XCTUnwrap(aperta.campagna)
        let suo = await fronte.stato.mappa.quartierGenerale(di: .avversario)
        for _ in 1...8 {
            try await CopioniBuild42.avanza(fronte, "lupo", verso: Cella(riga: suo.riga + 2, colonna: suo.colonna))
            try await CopioniBuild42.chiudi(1, fronte)
        }
        return (regno, fronte)
    }
}

/// Scrive la fixture della build 43, quando si esegue nel pacchetto di quella build con la variabile d'ambiente che indica la
/// cartella; altrove è saltata.
final class GeneraFixtureBuild43Test: XCTestCase {
    func test_genera_la_fixture_della_build_43() async throws {
        guard let percorso = ProcessInfo.processInfo.environment["WARSENSE_FIXTURE_BUILD_43"] else {
            throw XCTSkip("si esegue soltanto nel pacchetto della build 43")
        }
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(valori.versione, CopioniBuild43.versione, "la fixture si genera coi valori della build 43")
        let valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        let cartella = URL(fileURLWithPath: percorso).appendingPathComponent("SalvataggioRegnoBuild43")
        try? FileManager.default.removeItem(at: cartella)
        let partita = try await CopioniBuild43.regnoColFronte(in: cartella, valori: valori, valoriCampagna: valoriCampagna)
        func scrivi(_ impronta: String, in cartella: URL) throws {
            try (impronta + "\n").write(to: cartella.appendingPathComponent("impronta.txt"), atomically: true, encoding: .utf8)
        }
        try scrivi(await partita.regno.impronta(), in: cartella)
        try scrivi(await partita.fronte.impronta(), in: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")))
        let stato = await partita.fronte.stato
        print("FIXTURE-BUILD-43 giorno \(stato.giorno) edizione \(stato.regole?.edizione ?? 0) gruppi "
              + stato.gruppiOrdinati.map { "\($0.parte.rawValue):\($0.nome)@\($0.posizione.riga),\($0.posizione.colonna):\($0.composizione.map(\.archetipo))" }.joined(separator: " "))
    }
}
