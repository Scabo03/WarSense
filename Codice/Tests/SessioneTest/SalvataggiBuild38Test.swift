import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 38 (00 §15; incarico 39; RDA-228). La build 39 porta i valori alla 0.22.0 e
/// l'edizione delle regole di campagna alla terza: i viveri oltre la portata della catena, la privazione in
/// battaglia, le mosse dell'ufficiale dette col loro senso, le reclute pronte che aprono un fronte. Un REGNO e un
/// FRONTE salvati con la build 38 si riaprono com'erano: gli schemi dei giornali non sono cambiati, i campi nuovi
/// sono facoltativi, e il fronte — nato con la seconda edizione — prosegue con le regole con cui è nato. I
/// fronti che nascono da qui in poi hanno la terza (`RegoleDiCampagna.edizioneCorrente`).
///
/// La fixture è scritta dal codice della build 38 (commit `bec49b6`, valori 0.21.0) eseguendo `CopioniBuild38`
/// nel pacchetto di allora, con le impronte che QUEL codice ha calcolato e l'ultima istantanea che il fronte ha
/// scattato. Non si rigenera col codice di oggi.
final class SalvataggiBuild38Test: XCTestCase {

    static let regno = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoBuild38")
    static var fronte: URL { regno.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")) }

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!
    private var fronti: [IdentificatoreDati: ScenarioCampagna]!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CopioniBuild38.valoriRegno(valori)
        fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
    }

    private func slot(istantanee: Bool) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-38-\(UUID().uuidString)")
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

    // MARK: - La fixture è quella della build 38

    func test_la_fixture_e_scritta_dalla_build_38_coi_valori_0_21_0_e_la_seconda_edizione() throws {
        XCTAssertTrue(try righe(Self.regno).first?.contains("\"versione_valori\":\"0.21.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"versione_valori\":\"0.21.0\"") == true)
        XCTAssertTrue(try righe(Self.fronte).first?.contains("\"edizione\":2") == true, "il fronte è nato con la seconda edizione")
        XCTAssertEqual(Giornale.schemaDelRegno(a: Self.regno.appendingPathComponent(SessioneRegno.nomeGiornale)), 5)
        XCTAssertEqual(FondazioneRegno.schemaCorrente, 5, "lo schema del giornale del regno non è cambiato")
        XCTAssertEqual(FondazioneCampagna.schemaCorrente, 9, "né quello del giornale di campagna")
        XCTAssertEqual(Fondazione.schemaCorrente, 2, "né quello di battaglia")
        XCTAssertFalse(try righe(Self.fronte).joined().contains("viveri"), "il codice di allora non conosceva i viveri")
    }

    // MARK: - Il regno e il fronte si riaprono com'erano

    func test_un_regno_e_un_fronte_della_build_38_si_riaprono_con_l_impronta_di_allora() async throws {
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

    func test_senza_la_0_21_0_fra_le_compatibili_le_partite_della_build_38_sarebbero_rifiutate() async throws {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        let manifest = copia.appendingPathComponent("manifest.json")
        var oggetto = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: manifest)) as? [String: Any])
        oggetto["versioni_compatibili"] = (oggetto["versioni_compatibili"] as? [String])?.filter { $0 != CopioniBuild38.versione }
        try JSONSerialization.data(withJSONObject: oggetto).write(to: manifest)
        let senza = try CaricatoreValori.carica(da: copia)
        let cartella = try slot(istantanee: true)
        XCTAssertThrowsError(try ripresa(delFronteIn: cartella, valori: senza))
        do {
            _ = try await ripreso(cartella, valori: senza)
            XCTFail("un regno della 0.21.0 non dovrebbe aprirsi senza la 0.21.0 fra le compatibili")
        } catch {}
    }

    // MARK: - Il fronte di allora prosegue con le sue regole

    func test_il_fronte_di_allora_prosegue_con_le_regole_con_cui_e_nato_senza_viveri_ne_mosse() async throws {
        let cartella = try slot(istantanee: true)
        let regno = try await ripreso(cartella)
        let fronte = try ripresa(delFronteIn: cartella)
        var stato = await fronte.stato
        XCTAssertTrue(stato.secondaEdizione)
        XCTAssertFalse(stato.terzaEdizione, "il fronte è nato prima: le regole nuove non lo toccano (00 §15)")
        let motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
        // Lupo è oltre la linea di mezzo della mappa, e la riserva avversaria nella metà del giocatore: con la
        // terza edizione conterebbero viveri. Qui no, nemmeno dopo altre giornate.
        let lupo = try XCTUnwrap(stato.gruppiOrdinati.first { $0.nome == "lupo" })
        XCTAssertFalse(stato.mappa.nellaMeta(di: .giocatore, lupo.posizione), "la fixture ha un gruppo oltre la propria metà")
        XCTAssertNil(motore.viveri(per: stato))
        let giorno = stato.giorno
        try await CopioniBuild38.chiudi(4, fronte)
        stato = await fronte.stato
        XCTAssertGreaterThan(stato.giorno, giorno)
        XCTAssertTrue(stato.gruppi.values.allSatisfy { $0.viveri == nil }, "nessun gruppo conta viveri")
        XCTAssertFalse(stato.registro.contains { if case .viveri = $0.fatto { return true } else { return false } })
        XCTAssertFalse(stato.registro.contains { if case .mossaAvversariaOsservata = $0.fatto { return true } else { return false } },
                       "né le mosse col loro senso entrano nel registro di un fronte di allora")
        XCTAssertTrue(stato.battaglieInSospeso.allSatisfy { $0.privazioneGiocatore == nil && $0.privazioneAvversario == nil })
        // Rigiocato dal giornale, il fronte proseguito è lo stesso.
        let improntaDopo = await fronte.impronta()
        let riletto = try ripresa(delFronteIn: cartella)
        let improntaRiletta = await riletto.impronta()
        XCTAssertEqual(improntaRiletta, improntaDopo)

        // In un fronte di allora la catena arriva dovunque, e la si taglia dovunque, com'era: Lupo, oltre la linea
        // di mezzo, non è «oltre la portata della catena».
        let lupoOra = try XCTUnwrap(stato.gruppiOrdinati.first { $0.nome == "lupo" })
        XCTAssertFalse(motore.oltreLaCatena(lupoOra, stato: stato))
        XCTAssertNil(motore.passaggioDellaCatena(di: lupoOra, verso: Cella(riga: lupoOra.posizione.riga + 2, colonna: lupoOra.posizione.colonna),
                                                 stato: stato))
        _ = regno
    }
}
