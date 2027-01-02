import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 41 (00 §15; incarico 42; RDA-255). La build 42 porta i valori alla 0.25.0, l'edizione delle
/// regole di campagna alla sesta — la postazione rinforzata, la fortezza, il campo dalla casella — e quella del regno alla
/// seconda: i regni vengono uno dopo l'altro. Un REGNO e un FRONTE salvati con la build 41 si riaprono com'erano: gli schemi dei
/// giornali non sono cambiati, e il fronte — nato con la quinta edizione — prosegue con le regole con cui è nato. E un regno GIÀ
/// VINTO, che allora non aveva più nessuno contro, si riapre com'era e confina col secondo al primo inverno che gioca.
///
/// Le fixture le ha scritte il codice della build 41 (commit `a8cbc61`, valori 0.24.0) eseguendo `CopioniBuild41` nel pacchetto
/// di allora, con le impronte che QUEL codice ha calcolato. Non si rigenerano col codice di oggi.
final class SalvataggiBuild41Test: XCTestCase {

    static let regno = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoBuild41")
    static var fronte: URL { regno.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")) }

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!
    private var fronti: [IdentificatoreDati: ScenarioCampagna]!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CopioniBuild41.valoriRegno(valori)
        fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
    }

    private func slot(istantanee: Bool) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-41-\(UUID().uuidString)")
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

    // MARK: - La fixture è quella della build 41

    func test_la_fixture_e_scritta_dalla_build_41_coi_valori_0_24_0_e_la_quinta_edizione() throws {
        XCTAssertTrue(try righe(Self.regno).first?.contains("\"versione_valori\":\"0.24.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"versione_valori\":\"0.24.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"edizione\":5") == true, "il fronte è nato con la quinta edizione")
        XCTAssertEqual(Giornale.schemaDelRegno(a: Self.regno.appendingPathComponent(SessioneRegno.nomeGiornale)), 5)
        XCTAssertEqual(FondazioneRegno.schemaCorrente, 5, "lo schema del giornale del regno non è cambiato")
        XCTAssertEqual(FondazioneCampagna.schemaCorrente, 9, "né quello del giornale di campagna")
        XCTAssertEqual(Fondazione.schemaCorrente, 2, "né quello di battaglia")
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"scorte\":5") == true, "le scorte comprate prima di aprirlo")
        XCTAssertTrue(try righe(Self.fronte).joined().contains("imboscata"), "e l'agguato di allora")
        XCTAssertTrue(try righe(Self.fronte).joined().contains("seme_del_meteo"), "col meteo di allora")
        XCTAssertFalse(try righe(Self.regno).joined().contains("edizioneDelRegno"), "il codice di allora non conosceva l'edizione del regno")
    }

    // MARK: - Il regno e il fronte si riaprono com'erano

    func test_un_regno_e_un_fronte_della_build_41_si_riaprono_con_l_impronta_di_allora() async throws {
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

    func test_senza_la_0_24_0_fra_le_compatibili_le_partite_della_build_41_sarebbero_rifiutate() async throws {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        let manifest = copia.appendingPathComponent("manifest.json")
        var oggetto = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: manifest)) as? [String: Any])
        oggetto["versioni_compatibili"] = (oggetto["versioni_compatibili"] as? [String])?.filter { $0 != CopioniBuild41.versione }
        try JSONSerialization.data(withJSONObject: oggetto).write(to: manifest)
        let senza = try CaricatoreValori.carica(da: copia)
        let cartella = try slot(istantanee: true)
        XCTAssertThrowsError(try ripresa(delFronteIn: cartella, valori: senza))
        do {
            _ = try await ripreso(cartella, valori: senza)
            XCTFail("un regno della 0.24.0 non dovrebbe aprirsi senza la 0.24.0 fra le compatibili")
        } catch {}
    }

    // MARK: - Il fronte di allora prosegue con le sue regole

    func test_il_fronte_di_allora_prosegue_senza_la_postazione_rinforzata_e_senza_i_campi_nuovi() async throws {
        let cartella = try slot(istantanee: true)
        let fronte = try ripresa(delFronteIn: cartella)
        var stato = await fronte.stato
        XCTAssertTrue(stato.quintaEdizione)
        XCTAssertFalse(stato.sestaEdizione, "il fronte è nato prima: le regole nuove non lo toccano (00 §15)")
        XCTAssertNotNil(stato.meteo)
        XCTAssertNil(stato.fortezze)
        let orso = try XCTUnwrap(stato.gruppiOrdinati.first { $0.nome == "orso" })
        let rifiutato = try await fronte.esegui(.rinforzo(gruppo: orso.id), parte: .giocatore)
        XCTAssertNotNil(rifiutato.esito.motivo)
        try await CopioniBuild41.chiudi(4, fronte)
        stato = await fronte.stato
        XCTAssertTrue(stato.gruppi.values.allSatisfy { $0.rinforzatoDal == nil && $0.dellaFortezza == nil })
        let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto", protezione: .antiSaturazione,
                                                     daiTerreni: valori.caratteristicheDaiTerreni)
        for casella in stato.griglia.tutteLeCaselle {
            XCTAssertEqual(PonteCampagnaBattaglia.caratteristica(di: casella, stato: stato, modello: modello), "campo_aperto")
        }
        let improntaDopo = await fronte.impronta()
        let riletto = try ripresa(delFronteIn: cartella)
        let improntaRiletta = await riletto.impronta()
        XCTAssertEqual(improntaRiletta, improntaDopo)
    }

    /// Un regno di allora apre da qui i fronti con le regole nuove: qui, lo slot perduto che si ricrea.
    func test_un_regno_della_build_41_apre_fronti_con_l_edizione_di_oggi() async throws {
        let regno = try await ripreso(try slot(istantanee: true))
        let stato = await regno.stato
        let scenario = try PonteRegnoCampagna.scenario(delFronte: try XCTUnwrap(fronti["guado"]), fronte: "guado", regno: stato,
                                                       valoriRegno: valoriRegno, valori: valoriCampagna)
        XCTAssertEqual(scenario.regole?.edizione, 7)
    }

    // MARK: - Il regno già vinto

    /// Rigiocando i suoi due inverni con le regole di oggi, Moldar sarebbe comparso in un inverno già giocato, e avrebbe
    /// aperto un fronte che il giornale non conosce: il regno non si sarebbe più riaperto. Si riapre com'era; col primo comando
    /// passa all'edizione di oggi, una volta sola; e all'inverno che gioca confina col secondo regno. Rigiocato, è lo stesso.
    func test_un_regno_gia_vinto_si_riapre_com_era_e_confina_col_secondo_al_prossimo_inverno() async throws {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("build-41-vinto-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        try FileManager.default.copyItem(at: Self.regno.deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoVintoBuild41"), to: cartella)
        let prima = try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl"))
        let regno = try await ripreso(cartella)
        let riaperto = await regno.impronta()
        XCTAssertEqual(riaperto, try impronta(cartella))
        XCTAssertEqual(try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl")), prima, "riaprire non riscrive")
        var stato = await regno.stato
        XCTAssertEqual(stato.regnoAvversario?.eVinto, true)
        XCTAssertNil(stato.edizione)
        let (_, eventi) = try await regno.esegui(.attendiInverno)
        XCTAssertTrue(eventi.contains(.regnoConfinante(regno: "moldar")))
        for _ in 0..<4 { _ = try await regno.esegui(.prosegui) }
        stato = await regno.stato
        XCTAssertEqual(stato.edizione, StatoRegno.edizioneCorrente)
        XCTAssertEqual(stato.frontiAperti.map(\.attaccante), [.avversario], "e il suo governo attacca con la primavera")
        XCTAssertEqual(try righe(cartella).filter { $0.contains("edizioneDelRegno") }.count, 1)
        let dopo = await regno.impronta()
        let riletto = try await ripreso(cartella)
        let improntaRiletta = await riletto.impronta()
        XCTAssertEqual(improntaRiletta, dopo)
    }
}
