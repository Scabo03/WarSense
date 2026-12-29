import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 32 SI RIAPRONO (00 §15; incarico 32). La build 33 porta i valori alla
/// 0.16.0: la presa del quartier generale, la casella d'arrivo dalla patria, il budget del primo turno, le
/// unità evacuate che tornano. Una campagna nata prima non dichiara regole e continua com'era; un regno
/// continua, e la sua PROSSIMA campagna nasce con le regole nuove; uno scontro si riapre, e quello che un
/// difetto aveva chiuso al primo comando torna da giocare.
///
/// Le fixture sono i giornali scritti dal codice della build 32 (commit `06dee59`, valori 0.15.0) eseguendo
/// `CopioniBuild32`, con l'impronta che QUEL codice ha calcolato e l'ultima istantanea che ha scattato. Non si
/// rigenerano col codice di oggi.
final class SalvataggiBuild32Test: XCTestCase {

    private static func fixture(_ nome: String) -> URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent(nome)
    }
    static let campagna = fixture("SalvataggioCampagnaBuild32")
    static let regno = fixture("SalvataggioRegnoBuild32")
    static let inRitirata = fixture("SalvataggioBattagliaBuild32InRitirata")
    static let inCorso = fixture("SalvataggioBattagliaBuild32InCorso")
    static let chiusaAlPrimoComando = fixture("SalvataggioBattagliaBuild32ChiusaAlPrimoComando")

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
    }

    // MARK: - Attrezzi

    /// Copia una fixture in uno slot di lavoro, come un salvataggio trovato sull'apparecchio: con le
    /// istantanee o senza.
    private func slot(_ fixture: URL, istantanee: Bool) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-32-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        try FileManager.default.copyItem(at: fixture, to: url)
        if !istantanee {
            for caso in FileManager.default.enumerator(at: url, includingPropertiesForKeys: nil)?.allObjects as? [URL] ?? []
            where caso.lastPathComponent.hasPrefix("istantanea-") { try FileManager.default.removeItem(at: caso) }
        }
        return url
    }

    private func impronta(_ fixture: URL) throws -> String {
        try String(contentsOf: fixture.appendingPathComponent("impronta.txt"), encoding: .utf8)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func righe(_ url: URL) throws -> [String] {
        try String(contentsOf: url.appendingPathComponent("giornale.jsonl"), encoding: .utf8).split(separator: "\n").map(String.init)
    }

    private func riprendiRegno(_ cartella: URL) throws -> SessioneRegno {
        try SessioneRegno(riprendi: cartella, valori: try CopioniBuild32.valoriRegno(valori), versioneValori: valori.versioneEffettiva,
                          versioniCompatibili: valori.versioniCompatibili)
    }

    private func riprendiCampagna(_ cartella: URL) throws -> SessioneCampagna {
        try SessioneCampagna(riprendi: cartella, valori: valori, valoriCampagna: valoriCampagna)
    }

    // MARK: - Le versioni

    /// La versione corrente e gli schemi li pretende la prova dei salvataggi della build più recente
    /// (`SalvataggiBuild33Test`, dall'incarico 33): qui resta che la 0.15.0 è fra le compatibili.
    func test_incarico_32_la_0_15_0_e_fra_le_compatibili() throws {
        XCTAssertEqual(valori.versioneEffettiva, valori.versione, "la fabbrica coincide con le proprie impronte")
        XCTAssertTrue(valori.versioniCompatibili.contains(CopioniBuild32.versione))
        XCTAssertFalse(valori.versioniCompatibili.contains(valori.versione), "la versione corrente non si dichiara compatibile con sé stessa")
        for fixture in [Self.campagna, Self.regno, Self.regno.appendingPathComponent(SessioneRegno.cartellaCampagnaFinoAllaBuild37),
                        Self.inRitirata, Self.inCorso, Self.chiusaAlPrimoComando] {
            XCTAssertTrue(try righe(fixture).first?.contains("\"versione_valori\":\"0.15.0\"") == true, fixture.path)
        }
    }

    func test_incarico_32_senza_la_0_15_0_fra_le_compatibili_le_partite_della_build_32_sarebbero_rifiutate() async throws {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        let manifest = copia.appendingPathComponent("manifest.json")
        var oggetto = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: manifest)) as? [String: Any])
        oggetto["versioni_compatibili"] = (oggetto["versioni_compatibili"] as? [String])?.filter { $0 != CopioniBuild32.versione }
        try JSONSerialization.data(withJSONObject: oggetto).write(to: manifest)
        let senza = try CaricatoreValori.carica(da: copia)
        XCTAssertThrowsError(try SessioneCampagna(riprendi: try slot(Self.campagna, istantanee: true), valori: senza, valoriCampagna: valoriCampagna))
        XCTAssertThrowsError(try SessioneBattaglia(riprendi: try slot(Self.inCorso, istantanee: true), valori: senza))
        XCTAssertThrowsError(try SessioneRegno(riprendi: try slot(Self.regno, istantanee: true), valori: try CopioniBuild32.valoriRegno(valori),
                                               versioneValori: senza.versioneEffettiva, versioniCompatibili: senza.versioniCompatibili))
    }

    // MARK: - La campagna di prova

    func test_incarico_32_una_campagna_di_prova_della_build_32_si_riapre_com_era_e_continua() async throws {
        for istantanee in [true, false] {
            let cartella = try slot(Self.campagna, istantanee: istantanee)
            let prima = try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl"))
            let sessione = try riprendiCampagna(cartella)
            let impronta = await sessione.impronta()
            XCTAssertEqual(impronta, try self.impronta(Self.campagna), "istantanee \(istantanee)")
            XCTAssertEqual(try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl")), prima, "riaprire non riscrive")
            let stato = await sessione.stato
            XCTAssertNil(stato.regole, "una campagna di prova non dichiara regole")
            XCTAssertNil(stato.occupazioni)
            try await CopioniBuild32.chiudi(2, sessione)
            let dopo = await sessione.stato.giorno
            XCTAssertEqual(dopo, stato.giorno + 2)
        }
    }

    /// Le campagne di prova sono quelle della build 32: lo stesso copione, giocato oggi, scrive lo stesso
    /// giornale — la condotta dell'avversario compresa — e arriva alla stessa impronta. Cambia soltanto la
    /// versione dei valori nell'atto di fondazione.
    func test_incarico_32_il_copione_di_campagna_giocato_oggi_da_il_giornale_della_build_32() async throws {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("campagna-oggi-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        let sessione = try await CopioniBuild32.campagna(in: cartella, valori: valori, valoriCampagna: valoriCampagna)
        let impronta = await sessione.impronta()
        XCTAssertEqual(impronta, try self.impronta(Self.campagna))
        let oggi = try righe(cartella), allora = try righe(Self.campagna)
        XCTAssertEqual(oggi.first?.replacingOccurrences(of: "\"versione_valori\":\"\(valori.versione)\"", with: "\"versione_valori\":\"0.15.0\""), allora.first)
        XCTAssertEqual(Array(oggi.dropFirst()), Array(allora.dropFirst()))
    }

    // MARK: - Il regno

    /// Il regno della build 32, al secondo anno, con la campagna in corso. Con la build 33 si riapriva; dalla
    /// build 34 (incarico 33) il giornale del regno è allo schema 3 — si recluta per assetti, e il regno
    /// avversario ha il proprio inverno —, e un regno di schema 2, rigiocato, darebbe una storia diversa da
    /// quella lasciata: è DICHIARATO di un formato precedente e non si apre, e il suo giornale resta byte per
    /// byte com'era (00 §15.2). La campagna dell'anno, nel suo slot annidato, non ha cambiato schema: il suo
    /// giornale si decodifica ancora e dà l'impronta di allora.
    func test_incarico_33_un_regno_della_build_32_e_dichiarato_di_un_formato_precedente_e_resta_com_era() async throws {
        for istantanee in [true, false] {
            let cartella = try slot(Self.regno, istantanee: istantanee)
            let giornale = cartella.appendingPathComponent(SessioneRegno.nomeGiornale)
            let prima = try Data(contentsOf: giornale)
            do {
                _ = try riprendiRegno(cartella)
                XCTFail("un regno di schema 2 non deve riaprirsi: proseguirebbe con regole diverse (00 §15.2)")
            } catch let errore as SessioneRegno.ErroreSessione {
                XCTAssertEqual(errore, .schemaIncompatibile(atteso: FondazioneRegno.schemaCorrente, trovato: 2),
                               "l'incompatibilità si dichiara come tale, perché l'avvio la sappia dire")
            } catch {
                XCTFail("la ripresa fallisce con un errore che l'avvio non sa dichiarare: \(error)")
            }
            XCTAssertEqual(try Data(contentsOf: giornale), prima, "il giornale rifiutato resta com'era: non lo si tronca")
            let campagna = try riprendiCampagna(cartella.appendingPathComponent(SessioneRegno.cartellaCampagnaFinoAllaBuild37))
            let improntaDellaCampagna = await campagna.impronta()
            XCTAssertEqual(improntaDellaCampagna, try impronta(Self.regno.appendingPathComponent(SessioneRegno.cartellaCampagnaFinoAllaBuild37)),
                           "istantanee \(istantanee): il giornale della campagna dell'anno non ha cambiato schema")
        }
    }

    // MARK: - Le battaglie

    func test_incarico_32_uno_scontro_in_corso_della_build_32_si_riapre_com_era() async throws {
        for istantanee in [true, false] {
            let sessione = try SessioneBattaglia(riprendi: try slot(Self.inCorso, istantanee: istantanee), valori: valori)
            let impronta = await sessione.impronta()
            XCTAssertEqual(impronta, try self.impronta(Self.inCorso), "istantanee \(istantanee)")
            let stato = await sessione.stato
            XCTAssertNil(stato.esito)
            XCTAssertNil(stato.sciamiEvacuati)
        }
    }

    /// Uno scontro lasciato a metà della ritirata: si riapre con chi è in campo com'era, e chi era già uscito
    /// è salvo con gli atomi che aveva, anche quando l'istantanea della build 32 ne conservava il solo numero.
    func test_incarico_32_uno_scontro_lasciato_in_ritirata_conserva_chi_era_gia_uscito() async throws {
        for istantanee in [true, false] {
            let cartella = try slot(Self.inRitirata, istantanee: istantanee)
            let sessione = try SessioneBattaglia(riprendi: cartella, valori: valori)
            let stato = await sessione.stato
            XCTAssertNil(stato.esito)
            XCTAssertEqual(stato.resaDichiarataDa, .giocatore)
            XCTAssertEqual(stato.evacuati[.giocatore], [IdSciame(1)])
            XCTAssertEqual(stato.sciamiEvacuati?.map(\.id), [IdSciame(1)], "istantanee \(istantanee)")
            XCTAssertEqual(stato.sciamiEvacuati?.first?.atomiIniziali, 6)
            XCTAssertTrue(stato.conosceGliEvacuati)
            XCTAssertEqual(stato.sciami.values.filter { $0.parte == .giocatore }.count, 2, "gli altri sono ancora in campo")
            // Senza la parte nuova lo stato è quello che la build 32 ha lasciato.
            var comAllora = stato
            comAllora.sciamiEvacuati = nil
            XCTAssertEqual(comAllora.impronta(), try self.impronta(Self.inRitirata), "istantanee \(istantanee)")
            XCTAssertFalse(comAllora.conosceGliEvacuati, "l'istantanea di allora non basta: si scala alla precedente")
        }
    }

    /// Il difetto del budget del primo turno (01 §9.3): la build 32 chiudeva questo scontro appena il
    /// giocatore sceglieva un reparto, e lo dava perso con le forze intatte. Riaperto, torna da giocare.
    func test_incarico_32_uno_scontro_che_la_build_32_chiudeva_al_primo_comando_torna_da_giocare() async throws {
        for istantanee in [true, false] {
            let sessione = try SessioneBattaglia(riprendi: try slot(Self.chiusaAlPrimoComando, istantanee: istantanee), valori: valori)
            var stato = await sessione.stato
            XCTAssertNil(stato.esito)
            XCTAssertNotEqual(stato.impronta(), try impronta(Self.chiusaAlPrimoComando), "allora era concluso")
            XCTAssertEqual(stato.parteDiTurno, .giocatore)
            let motore = MotoreBattaglia(valori: valori)
            let cella = try XCTUnwrap(stato.griglia.tutteLeCelle.first { motore.valida(.piazza(cella: $0), parte: .giocatore, stato: stato).eValido })
            let esito = try await sessione.esegui(.piazza(cella: cella), parte: .giocatore)
            XCTAssertTrue(esito.esito.eValido)
            stato = await sessione.stato
            XCTAssertNil(stato.esito)
            XCTAssertEqual(stato.sciami.count, 1)
        }
    }
}
