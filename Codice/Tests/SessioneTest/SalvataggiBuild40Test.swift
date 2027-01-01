import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 40 (00 §15; incarico 41; RDA-242). La build 41 porta i valori alla 0.24.0 e
/// l'edizione delle regole di campagna alla quinta: l'avversario che decide sulla situazione dell'apertura, l'agguato
/// che nasconde dalla giornata dopo, il meteo. Un REGNO e un FRONTE salvati con la build 40 si riaprono com'erano: gli
/// schemi dei giornali non sono cambiati, i campi e le righe nuove sono facoltativi, e il fronte — nato con la
/// quarta edizione — prosegue con le regole con cui è nato.
///
/// La fixture è scritta dal codice della build 40 (commit `342f9ba`, valori 0.23.0) eseguendo `CopioniBuild40` nel
/// pacchetto di allora, con le impronte che QUEL codice ha calcolato. Non si rigenera col codice di oggi.
final class SalvataggiBuild40Test: XCTestCase {

    static let regno = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoBuild40")
    static var fronte: URL { regno.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")) }

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!
    private var fronti: [IdentificatoreDati: ScenarioCampagna]!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CopioniBuild40.valoriRegno(valori)
        fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
    }

    private func slot(istantanee: Bool) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-40-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        try FileManager.default.copyItem(at: Self.regno, to: url)
        if !istantanee {
            for caso in FileManager.default.enumerator(at: url, includingPropertiesForKeys: nil)?.allObjects as? [URL] ?? []
            where caso.lastPathComponent.hasPrefix("istantanea-") { try FileManager.default.removeItem(at: caso) }
        }
        return url
    }

    private func impronta(_ cartella: URL) throws -> String {
        try String(contentsOf: cartella.appendingPathComponent("impronta.txt"), encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func righe(_ cartella: URL) throws -> [String] {
        try String(contentsOf: cartella.appendingPathComponent("giornale.jsonl"), encoding: .utf8).split(separator: "\n").map(String.init)
    }

    private func ripreso(_ cartella: URL, valori v: ValoriDiGioco? = nil) async throws -> SessioneRegno {
        let v = v ?? valori!
        return try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: fronti,
                                       versioneValori: v.versioneEffettiva, versioniCompatibili: v.versioniCompatibili)
    }

    private func ripresa(delFronteIn cartella: URL, valori v: ValoriDiGioco? = nil) throws -> SessioneCampagna {
        try SessioneCampagna(riprendi: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")),
                             valori: v ?? valori, valoriCampagna: valoriCampagna)
    }

    // MARK: - La fixture è quella della build 40

    func test_la_fixture_e_scritta_dalla_build_40_coi_valori_0_23_0_e_la_quarta_edizione() throws {
        XCTAssertTrue(try righe(Self.regno).first?.contains("\"versione_valori\":\"0.23.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"versione_valori\":\"0.23.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"edizione\":4") == true, "il fronte è nato con la quarta edizione")
        XCTAssertEqual(Giornale.schemaDelRegno(a: Self.regno.appendingPathComponent(SessioneRegno.nomeGiornale)), 5)
        XCTAssertEqual(FondazioneRegno.schemaCorrente, 5, "lo schema del giornale del regno non è cambiato")
        XCTAssertEqual(FondazioneCampagna.schemaCorrente, 9, "né quello del giornale di campagna")
        XCTAssertEqual(Fondazione.schemaCorrente, 2, "né quello di battaglia")
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"scorte\":5") == true, "le scorte comprate prima di aprirlo")
        XCTAssertTrue(try righe(Self.fronte).joined().contains("imboscata"), "e l'agguato di allora")
        XCTAssertFalse(try righe(Self.fronte).joined().contains("seme_del_meteo"), "il codice di allora non conosceva il meteo")
    }

    // MARK: - Il regno e il fronte si riaprono com'erano

    func test_un_regno_e_un_fronte_della_build_40_si_riaprono_con_l_impronta_di_allora() async throws {
        for istantanee in [true, false] {
            let cartella = try slot(istantanee: istantanee)
            let primaDelRegno = try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl"))
            let regno = try await ripreso(cartella)
            let improntaDelRegno = await regno.impronta()
            XCTAssertEqual(improntaDelRegno, try impronta(Self.regno), "il regno, istantanee \(istantanee)")
            XCTAssertEqual(try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl")), primaDelRegno, "riaprire non riscrive")
            let fronte = try ripresa(delFronteIn: cartella)
            let improntaDelFronte = await fronte.impronta()
            XCTAssertEqual(improntaDelFronte, try impronta(Self.fronte),
                           "il fronte rigiocato dal codice di oggi è quello lasciato, istantanee \(istantanee)")
            let stato = await regno.stato
            XCTAssertEqual(stato.frontiAperti.map(\.territorio), ["guado"])
            XCTAssertEqual(stato.forze.fronte(di: "corvo"), "guado", "Corvo era stato chiamato dalla patria")
        }
    }

    func test_senza_la_0_23_0_fra_le_compatibili_le_partite_della_build_40_sarebbero_rifiutate() async throws {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        let manifest = copia.appendingPathComponent("manifest.json")
        var oggetto = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: manifest)) as? [String: Any])
        oggetto["versioni_compatibili"] = (oggetto["versioni_compatibili"] as? [String])?.filter { $0 != CopioniBuild40.versione }
        try JSONSerialization.data(withJSONObject: oggetto).write(to: manifest)
        let senza = try CaricatoreValori.carica(da: copia)
        let cartella = try slot(istantanee: true)
        XCTAssertThrowsError(try ripresa(delFronteIn: cartella, valori: senza))
        do {
            _ = try await ripreso(cartella, valori: senza)
            XCTFail("un regno della 0.23.0 non dovrebbe aprirsi senza la 0.23.0 fra le compatibili")
        } catch {}
    }

    // MARK: - Il fronte di allora prosegue con le sue regole

    func test_il_fronte_di_allora_prosegue_senza_meteo_e_con_l_agguato_di_allora() async throws {
        let cartella = try slot(istantanee: true)
        let fronte = try ripresa(delFronteIn: cartella)
        var stato = await fronte.stato
        XCTAssertTrue(stato.quartaEdizione)
        XCTAssertFalse(stato.quintaEdizione, "il fronte è nato prima: le regole nuove non lo toccano (00 §15)")
        XCTAssertNil(stato.meteo)
        let lupo = try XCTUnwrap(stato.gruppiOrdinati.first { $0.nome == "lupo" })
        XCTAssertTrue(lupo.ordineImboscata, "lasciato in agguato")
        XCTAssertNil(lupo.nascostoDal)
        try await CopioniBuild40.chiudi(4, fronte)
        stato = await fronte.stato
        XCTAssertTrue(stato.gruppi.values.allSatisfy { $0.nascostoDal == nil && $0.distaccatoIl == nil })
        XCTAssertNil(stato.riunitiOggi)
        XCTAssertNil(stato.meteo, "sul fronte di allora non piove")
        // Rigiocato dal giornale, il fronte proseguito è lo stesso.
        let improntaDopo = await fronte.impronta()
        let riletto = try ripresa(delFronteIn: cartella)
        let improntaRiletta = await riletto.impronta()
        XCTAssertEqual(improntaRiletta, improntaDopo)
    }

    /// Un regno di allora apre da qui i fronti con le regole nuove, e col meteo: qui, lo slot perduto che si ricrea.
    func test_un_regno_della_build_40_apre_fronti_col_meteo() async throws {
        let regno = try await ripreso(try slot(istantanee: true))
        let stato = await regno.stato
        let scenario = try PonteRegnoCampagna.scenario(delFronte: try XCTUnwrap(fronti["guado"]), fronte: "guado", regno: stato,
                                                       valoriRegno: valoriRegno, valori: valoriCampagna)
        XCTAssertEqual(scenario.regole?.edizione, RegoleDiCampagna.edizioneCorrente)
        XCTAssertNotNil(scenario.conIlMeteo(seme: 1).regole?.semeDelMeteo)
    }
}
