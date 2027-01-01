import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 42 (00 §15; incarico 43; RDA-263). La build 43 porta i valori alla 0.26.0 e l'edizione delle
/// regole del regno alla terza: il regno lontano, e chi marcia sulla patria. Un REGNO e un FRONTE salvati con la build 42 si
/// riaprono com'erano: gli schemi dei giornali e l'edizione delle regole di campagna non sono cambiati. E un regno che aveva
/// GIÀ VINTO I DUE REGNI di allora, e non aveva più nessuno contro, si riapre com'era e confina col regno lontano al primo
/// inverno che gioca.
///
/// Le fixture le ha scritte il codice della build 42 (commit `6078f4b`, valori 0.25.0) eseguendo `CopioniBuild42` nel pacchetto
/// di allora, con le impronte che QUEL codice ha calcolato. Non si rigenerano col codice di oggi.
final class SalvataggiBuild42Test: XCTestCase {

    static let regno = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoBuild42")
    static var fronte: URL { regno.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")) }

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!
    private var fronti: [IdentificatoreDati: ScenarioCampagna]!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CopioniBuild42.valoriRegno(valori)
        fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
    }

    private func slot(istantanee: Bool) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-42-\(UUID().uuidString)")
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

    // MARK: - La fixture è quella della build 42

    func test_la_fixture_e_scritta_dalla_build_42_coi_valori_0_25_0_e_la_sesta_edizione() throws {
        XCTAssertTrue(try righe(Self.regno).first?.contains("\"versione_valori\":\"0.25.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"versione_valori\":\"0.25.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"edizione\":6") == true, "il fronte è nato con la sesta edizione")
        XCTAssertEqual(Giornale.schemaDelRegno(a: Self.regno.appendingPathComponent(SessioneRegno.nomeGiornale)), 5)
        XCTAssertEqual(FondazioneRegno.schemaCorrente, 5, "lo schema del giornale del regno non è cambiato")
        XCTAssertEqual(FondazioneCampagna.schemaCorrente, 9, "né quello del giornale di campagna")
        XCTAssertEqual(Fondazione.schemaCorrente, 2, "né quello di battaglia")
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"scorte\":5") == true, "le scorte comprate prima di aprirlo")
        XCTAssertTrue(try righe(Self.fronte).joined().contains("rinforzo"), "e la postazione rinforzata")
        XCTAssertTrue(try righe(Self.fronte).joined().contains("seme_del_meteo"), "col meteo di allora")
        XCTAssertFalse(try righe(Self.regno).joined().contains("edizioneDelRegno"), "il codice di allora non conosceva l'edizione del regno")
    }

    // MARK: - Il regno e il fronte si riaprono com'erano

    func test_un_regno_e_un_fronte_della_build_42_si_riaprono_con_l_impronta_di_allora() async throws {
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

    func test_senza_la_0_25_0_fra_le_compatibili_le_partite_della_build_42_sarebbero_rifiutate() async throws {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        let manifest = copia.appendingPathComponent("manifest.json")
        var oggetto = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: manifest)) as? [String: Any])
        oggetto["versioni_compatibili"] = (oggetto["versioni_compatibili"] as? [String])?.filter { $0 != CopioniBuild42.versione }
        try JSONSerialization.data(withJSONObject: oggetto).write(to: manifest)
        let senza = try CaricatoreValori.carica(da: copia)
        let cartella = try slot(istantanee: true)
        XCTAssertThrowsError(try ripresa(delFronteIn: cartella, valori: senza))
        do {
            _ = try await ripreso(cartella, valori: senza)
            XCTFail("un regno della 0.25.0 non dovrebbe aprirsi senza la 0.25.0 fra le compatibili")
        } catch {}
    }

    // MARK: - I due regni già vinti

    /// Rigiocando i suoi due inverni con le regole di oggi, il regno lontano sarebbe comparso in un inverno già giocato. Si
    /// riapre com'era; col primo comando passa all'edizione di oggi, una volta sola; e all'inverno che gioca confina con lui,
    /// forte dove il giocatore aveva meno acquisizioni. Rigiocato, è lo stesso.
    func test_chi_aveva_vinto_i_due_regni_si_riapre_com_era_e_confina_col_lontano_al_prossimo_inverno() async throws {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("build-42-vinto-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        try FileManager.default.copyItem(at: Self.regno.deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoVintoBuild42"), to: cartella)
        let prima = try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl"))
        let regno = try await ripreso(cartella)
        let riaperto = await regno.impronta()
        XCTAssertEqual(riaperto, try impronta(cartella))
        XCTAssertEqual(try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl")), prima, "riaprire non riscrive")
        var stato = await regno.stato
        XCTAssertEqual(stato.regnoAvversario?.eVinto, true)
        XCTAssertEqual(stato.edizione, 2)
        XCTAssertNil(stato.specializzazione)
        let (_, eventi) = try await regno.esegui(.attendiInverno)
        XCTAssertTrue(eventi.contains(.regnoConfinante(regno: "vereth")))
        XCTAssertTrue(eventi.contains(.regnoLontano(regno: "vereth", noto: .certa, ambito: .economiaMilitare)),
                      "aveva il ferro, la cavalleria e per ultime le staffette: gli mancavano logistica ed economia")
        XCTAssertFalse(eventi.contains { if case .partitaCompiuta = $0 { return true } else { return false } }, "i regni di allora li aveva vinti allora")
        for _ in 0..<4 { _ = try await regno.esegui(.prosegui) }
        stato = await regno.stato
        XCTAssertEqual(stato.edizione, StatoRegno.edizioneCorrente)
        XCTAssertEqual(stato.frontiAperti.map(\.territorio), ["patria"], "e il suo governo marcia sulla patria con la primavera")
        XCTAssertEqual(try righe(cartella).filter { $0.contains("edizioneDelRegno") }.count, 1)
        let dopo = await regno.impronta()
        let riletto = try await ripreso(cartella)
        let improntaRiletta = await riletto.impronta()
        XCTAssertEqual(improntaRiletta, dopo)
    }
}
