import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 43 (00 §15; incarico 43; RDA-266). I valori salgono alla 0.27.0 e le regole di campagna alla
/// settima edizione: le macchine si logorano e si guastano. Un fronte della sesta edizione, aperto con la build 43 e con due
/// macchine da tiro in marcia, si riapre com'era e prosegue senza logorarle; il regno apre da qui i fronti con le regole nuove.
///
/// La fixture l'ha scritta il codice della build 43 (commit `4492fca`, valori 0.26.0) eseguendo `CopioniBuild43` nel pacchetto di
/// allora, con le impronte che QUEL codice ha calcolato. Non si rigenera col codice di oggi.
final class SalvataggiBuild43Test: XCTestCase {

    private static let regno = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoBuild43")
    private static var fronte: URL { regno.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")) }
    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CopioniBuild43.valoriRegno(valori)
    }

    private func slot() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-43-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        try FileManager.default.copyItem(at: Self.regno, to: url)
        return url
    }
    private func impronta(_ cartella: URL) throws -> String {
        try String(contentsOf: cartella.appendingPathComponent("impronta.txt"), encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func test_un_fronte_della_build_43_si_riapre_com_era_e_le_sue_macchine_non_si_logorano() async throws {
        XCTAssertTrue(try String(contentsOf: Self.fronte.appendingPathComponent("giornale.jsonl"), encoding: .utf8).contains("\"versione_valori\":\"0.26.0\""))
        let cartella = try slot()
        let regno = try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: MotoreRegno.basiDeiFronti(di: valoriRegno),
                                            versioneValori: valori.versioneEffettiva, versioniCompatibili: valori.versioniCompatibili)
        let improntaDelRegno = await regno.impronta()
        XCTAssertEqual(improntaDelRegno, try impronta(Self.regno))
        let fronte = try SessioneCampagna(riprendi: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")),
                                          valori: valori, valoriCampagna: valoriCampagna)
        let improntaDelFronte = await fronte.impronta()
        XCTAssertEqual(improntaDelFronte, try impronta(Self.fronte), "rigiocato dal codice di oggi è quello lasciato")
        var stato = await fronte.stato
        XCTAssertEqual(stato.regole?.edizione, 6)
        XCTAssertNil(stato.guasti)
        XCTAssertTrue(stato.gruppiOrdinati.contains { $0.composizione.contains { $0.archetipo == "macchina_tiro" } }, "ha macchine sul fronte")
        try await CopioniBuild42.chiudi(10, fronte)
        stato = await fronte.stato
        XCTAssertTrue(stato.gruppiOrdinati.allSatisfy { $0.macchine == nil }, "prosegue con le regole con cui è nato")
    }

    /// Qui lo slot perduto che si ricrea: le armate di allora sono tutte sul guado.
    func test_un_regno_della_build_43_apre_i_fronti_con_i_guasti() async throws {
        let regno = try await SessioneRegno(riprendi: try slot(), valori: valoriRegno, fronti: MotoreRegno.basiDeiFronti(di: valoriRegno),
                                            versioneValori: valori.versioneEffettiva, versioniCompatibili: valori.versioniCompatibili)
        let scenario = try PonteRegnoCampagna.scenario(delFronte: try XCTUnwrap(MotoreRegno.basiDeiFronti(di: valoriRegno)["guado"]), fronte: "guado",
                                                       regno: await regno.stato, valoriRegno: valoriRegno, valori: valoriCampagna)
        XCTAssertEqual(scenario.regole?.edizione, 7)
        XCTAssertTrue(valori.versioniCompatibili.contains(CopioniBuild43.versione), "la 0.26.0 della build 43 è fra le compatibili")
    }
}
