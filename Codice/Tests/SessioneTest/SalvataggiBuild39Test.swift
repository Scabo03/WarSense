import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 39 (00 §15; incarico 40; RDA-237). La build 40 porta i valori alla 0.23.0 e
/// l'edizione delle regole di campagna alla quarta: il richiamo del contrattacco battuto, l'ultimo passo che lo
/// stratega ricorda, il verso delle mosse detto soltanto quando riguarda chi ascolta, le scorte. Un REGNO e un
/// FRONTE salvati con la build 39 si riaprono com'erano: gli schemi dei giornali non sono cambiati, i campi e le
/// righe nuove sono facoltativi, e il fronte — nato con la terza edizione — prosegue con le regole con cui è nato.
///
/// La fixture è scritta dal codice della build 39 (commit `687a52f`, valori 0.22.0) eseguendo `CopioniBuild39` nel
/// pacchetto di allora, con le impronte che QUEL codice ha calcolato. Non si rigenera col codice di oggi.
final class SalvataggiBuild39Test: XCTestCase {

    static let regno = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoBuild39")
    static var fronte: URL { regno.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")) }

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!
    private var fronti: [IdentificatoreDati: ScenarioCampagna]!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CopioniBuild39.valoriRegno(valori)
        fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
    }

    private func slot(istantanee: Bool) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-39-\(UUID().uuidString)")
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

    // MARK: - La fixture è quella della build 39

    func test_la_fixture_e_scritta_dalla_build_39_coi_valori_0_22_0_e_la_terza_edizione() throws {
        XCTAssertTrue(try righe(Self.regno).first?.contains("\"versione_valori\":\"0.22.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"versione_valori\":\"0.22.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"edizione\":3") == true, "il fronte è nato con la terza edizione")
        XCTAssertEqual(Giornale.schemaDelRegno(a: Self.regno.appendingPathComponent(SessioneRegno.nomeGiornale)), 5)
        XCTAssertEqual(FondazioneRegno.schemaCorrente, 5, "lo schema del giornale del regno non è cambiato")
        XCTAssertEqual(FondazioneCampagna.schemaCorrente, 9, "né quello del giornale di campagna")
        XCTAssertEqual(Fondazione.schemaCorrente, 2, "né quello di battaglia")
        XCTAssertFalse(try righe(Self.fronte).joined().contains("scorte"), "il codice di allora non conosceva le scorte")
    }

    // MARK: - Il regno e il fronte si riaprono com'erano

    func test_un_regno_e_un_fronte_della_build_39_si_riaprono_con_l_impronta_di_allora() async throws {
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

    func test_senza_la_0_22_0_fra_le_compatibili_le_partite_della_build_39_sarebbero_rifiutate() async throws {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        let manifest = copia.appendingPathComponent("manifest.json")
        var oggetto = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: manifest)) as? [String: Any])
        oggetto["versioni_compatibili"] = (oggetto["versioni_compatibili"] as? [String])?.filter { $0 != CopioniBuild39.versione }
        try JSONSerialization.data(withJSONObject: oggetto).write(to: manifest)
        let senza = try CaricatoreValori.carica(da: copia)
        let cartella = try slot(istantanee: true)
        XCTAssertThrowsError(try ripresa(delFronteIn: cartella, valori: senza))
        do {
            _ = try await ripreso(cartella, valori: senza)
            XCTFail("un regno della 0.22.0 non dovrebbe aprirsi senza la 0.22.0 fra le compatibili")
        } catch {}
    }

    // MARK: - Il fronte di allora prosegue con le sue regole

    func test_il_fronte_di_allora_conta_i_viveri_e_prosegue_senza_le_regole_nuove() async throws {
        let cartella = try slot(istantanee: true)
        let fronte = try ripresa(delFronteIn: cartella)
        var stato = await fronte.stato
        XCTAssertTrue(stato.terzaEdizione)
        XCTAssertFalse(stato.quartaEdizione, "il fronte è nato prima: le regole nuove non lo toccano (00 §15)")
        let lupo = try XCTUnwrap(stato.gruppiOrdinati.first { $0.nome == "lupo" })
        XCTAssertNotNil(lupo.viveri, "Lupo è oltre la propria metà, e i suoi viveri si contano come allora")
        let ricevute = try await fronte.imponi(scorte: 5)
        XCTAssertFalse(ricevute, "le scorte valgono per i fronti nati da qui in poi")
        try await CopioniBuild39.chiudi(4, fronte)
        stato = await fronte.stato
        XCTAssertTrue(stato.gruppi.values.allSatisfy { $0.ultimoPasso == nil }, "l'ultimo passo non si ricorda")
        XCTAssertFalse(stato.registro.contains {
            if case .mossaAvversariaOsservata(let mossa) = $0.fatto { return mossa.senso == .siMuove } else { return false }
        }, "le mosse si dicono col senso di allora")
        // Rigiocato dal giornale, il fronte proseguito è lo stesso.
        let improntaDopo = await fronte.impronta()
        let riletto = try ripresa(delFronteIn: cartella)
        let improntaRiletta = await riletto.impronta()
        XCTAssertEqual(improntaRiletta, improntaDopo)
    }
}
