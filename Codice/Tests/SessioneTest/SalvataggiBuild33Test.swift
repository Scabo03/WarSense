import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// LE PARTITE SALVATE CON LA BUILD 33 (00 §15; incarico 33; RDA-199). La build 34 porta i valori alla 0.17.0:
/// il passo sempre possibile, gli assetti e il riordino, l'inverno dell'avversario. Uno SCONTRO e una
/// CAMPAGNA salvati con la build 33 si riaprono com'erano e proseguono con le regole nuove: gli schemi dei
/// loro giornali non sono cambiati. Un REGNO no: il suo giornale è passato dallo schema 2 al 3 — si recluta
/// per assetti, e il regno nasce col regno avversario —, e rigiocarlo darebbe una storia diversa da quella
/// lasciata; è dichiarato di un formato precedente, non si apre, e il file resta com'era.
///
/// Le fixture sono i giornali scritti dal codice della build 33 (commit `c5bcb09`, valori 0.16.0) eseguendo
/// `CopioniBuild33` nel pacchetto di allora, con l'impronta che QUEL codice ha calcolato e l'ultima istantanea
/// che ha scattato. Non si rigenerano col codice di oggi.
final class SalvataggiBuild33Test: XCTestCase {

    private static func fixture(_ nome: String) -> URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent(nome)
    }
    static let campagna = fixture("SalvataggioCampagnaBuild33")
    static let regno = fixture("SalvataggioRegnoBuild33")
    static let inRitirata = fixture("SalvataggioBattagliaBuild33InRitirata")
    static let inCorso = fixture("SalvataggioBattagliaBuild33InCorso")
    static let primoTurno = fixture("SalvataggioBattagliaBuild33ChiusaAlPrimoComando")

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
    }

    private func slot(_ fixture: URL, istantanee: Bool) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-33-\(UUID().uuidString)")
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

    // MARK: - Le versioni (RDA-199; dalla build 35, RDA-200; dalla build 36, RDA-206; dalla build 37, RDA-212)

    /// Alla build 37 (incarico 37) i valori salgono a 0.20.0 — lo stratega di fronte, la riserva del governo
    /// avversario, il passo delle colonne, il mantenimento a una moneta per atomo —, con la 0.19.0 della build
    /// 36, la 0.18.0 della build 35, la 0.17.0 della build 34 e la 0.16.0 della build 33 fra le compatibili:
    /// una battaglia e una campagna in corso proseguono con le regole con cui sono nate. Gli schemi dei
    /// giornali di battaglia e di campagna non cambiano; quello del regno sale a 4 (si veda
    /// `SalvataggioRegnoSchema3Test`).
    ///
    /// Alla build 38 (incarico 38) i valori sono alla 0.21.0, con la 0.20.0 della build 37 fra le compatibili:
    /// il mondo cambia il regno, e non le battaglie né le campagne in corso. Lo schema del regno sale a 5 (si
    /// veda `SalvataggioRegnoSchema4Test`).
    ///
    /// Alla build 39 (incarico 39; RDA-228) i valori sono alla 0.22.0, con la 0.21.0 della build 38 fra le
    /// compatibili: i viveri, la privazione in battaglia e le mosse dette col loro senso valgono per i fronti
    /// che nascono da qui in poi, con la terza edizione delle regole; un regno, un fronte e una battaglia in
    /// corso proseguono con le regole con cui sono nati. Gli schemi non cambiano: i campi nuovi sono facoltativi.
    ///
    /// Alla build 40 (incarico 40; RDA-237) i valori sono alla 0.23.0, con la 0.22.0 della build 39 fra le
    /// compatibili: la quarta edizione delle regole di campagna, le scorte, la ritirata degli ufficiali secondo la
    /// fama. Gli schemi non cambiano: i campi e le righe nuove sono facoltativi (`SalvataggiBuild39Test`).
    ///
    /// Alla build 41 (incarico 41; RDA-242) i valori sono alla 0.24.0, con la 0.23.0 della build 40 fra le
    /// compatibili: la quinta edizione delle regole di campagna — l'avversario che decide sulla situazione
    /// dell'apertura, l'agguato che nasconde dalla giornata dopo, il meteo. Gli schemi non cambiano
    /// (`SalvataggiBuild40Test`).
    /// Dalla build 42 (incarico 42; RDA-255) i valori sono alla 0.25.0: la postazione rinforzata, la fortezza e il suo assedio,
    /// il campo dalla casella, il secondo regno. Gli schemi non cambiano (`SalvataggiBuild41Test`).
    /// Dalla build 43 (incarico 43; RDA-263) i valori sono alla 0.26.0: il regno lontano, l'attacco alla patria, i feriti. Gli
    /// schemi non cambiano (`SalvataggiBuild42Test`).
    /// Dalla build 44 (incarico 43; RDA-266) i valori sono alla 0.27.0: i guasti delle macchine. Gli schemi non cambiano
    /// (`SalvataggiBuild43Test`).
    /// Dalla build 45 (incarico 44; RDA-275) i valori sono alla 0.28.0: la taratura della battaglia. Gli schemi non cambiano
    /// (`SalvataggiBuild44Test`).
    func test_incarico_44_alla_build_45_i_valori_sono_0_28_0_e_gli_schemi_2_9_e_5() throws {
        XCTAssertEqual(valori.versione, "0.28.0")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.27.0"), "la 0.27.0 della build 44 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.26.0"), "la 0.26.0 della build 43 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.25.0"), "la 0.25.0 della build 42 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.24.0"), "la 0.24.0 della build 41 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.23.0"), "la 0.23.0 della build 40 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.22.0"), "la 0.22.0 della build 39 è fra le compatibili")
        XCTAssertEqual(valori.versioneEffettiva, valori.versione, "la fabbrica coincide con le proprie impronte")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.21.0"), "la 0.21.0 della build 38 è fra le compatibili")
        XCTAssertEqual(RegoleDiCampagna.edizioneCorrente, 8, "i fronti nuovi nascono con l'ottava edizione delle regole")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.20.0"), "la 0.20.0 della build 37 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.19.0"), "la 0.19.0 della build 36 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.18.0"), "la 0.18.0 della build 35 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.17.0"), "la 0.17.0 della build 34 è fra le compatibili")
        XCTAssertTrue(valori.versioniCompatibili.contains(CopioniBuild33.versione), "la 0.16.0 della build 33 è fra le compatibili")
        XCTAssertFalse(valori.versioniCompatibili.contains(valori.versione), "la versione corrente non si dichiara compatibile con sé stessa")
        XCTAssertEqual(Fondazione.schemaCorrente, 2, "lo schema del giornale di battaglia non è cambiato")
        XCTAssertEqual(FondazioneCampagna.schemaCorrente, 9, "né quello del giornale di campagna")
        XCTAssertEqual(FondazioneRegno.schemaCorrente, 5, "quello del regno è salito: il mondo")
        for fixture in [Self.campagna, Self.regno, Self.regno.appendingPathComponent(SessioneRegno.cartellaCampagnaFinoAllaBuild37),
                        Self.inRitirata, Self.inCorso, Self.primoTurno] {
            XCTAssertTrue(try righe(fixture).first?.contains("\"versione_valori\":\"0.16.0\"") == true, fixture.lastPathComponent)
        }
        XCTAssertEqual(Giornale.schemaDelRegno(a: Self.regno.appendingPathComponent(SessioneRegno.nomeGiornale)), 2,
                       "la fixture del regno è di schema 2, com'era alla build 33")
    }

    func test_incarico_33_senza_la_0_16_0_fra_le_compatibili_le_partite_della_build_33_sarebbero_rifiutate() async throws {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        let manifest = copia.appendingPathComponent("manifest.json")
        var oggetto = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: manifest)) as? [String: Any])
        oggetto["versioni_compatibili"] = (oggetto["versioni_compatibili"] as? [String])?.filter { $0 != CopioniBuild33.versione }
        try JSONSerialization.data(withJSONObject: oggetto).write(to: manifest)
        let senza = try CaricatoreValori.carica(da: copia)
        XCTAssertThrowsError(try SessioneCampagna(riprendi: try slot(Self.campagna, istantanee: true), valori: senza, valoriCampagna: valoriCampagna))
        XCTAssertThrowsError(try SessioneBattaglia(riprendi: try slot(Self.inCorso, istantanee: true), valori: senza))
    }

    // MARK: - La campagna

    /// Una campagna della build 33 si riapre com'era — l'impronta è quella che il codice di allora ha
    /// calcolato — e prosegue: le giornate si chiudono, e i suoi gruppi, che non hanno mai avuto una
    /// ripartizione, si raggruppano da sé e si possono RIORDINARE (01 §4.8, §4.11).
    func test_incarico_33_una_campagna_della_build_33_si_riapre_com_era_e_prosegue_con_gli_assetti() async throws {
        for istantanee in [true, false] {
            let cartella = try slot(Self.campagna, istantanee: istantanee)
            let prima = try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl"))
            let sessione = try SessioneCampagna(riprendi: cartella, valori: valori, valoriCampagna: valoriCampagna)
            let impronta = await sessione.impronta()
            XCTAssertEqual(impronta, try self.impronta(Self.campagna), "istantanee \(istantanee)")
            XCTAssertEqual(try Data(contentsOf: cartella.appendingPathComponent("giornale.jsonl")), prima, "riaprire non riscrive")
            let stato = await sessione.stato
            XCTAssertTrue(stato.gruppi.values.allSatisfy { $0.composizione.allSatisfy { $0.ripartizione == nil } },
                          "nessun reparto di allora ha una ripartizione: si raggruppano da sé")
            // Il comando nuovo vale su una campagna di allora.
            let motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
            let vista = VistaCampagna(motore: motore, stato: stato, parte: .giocatore)
            if let gruppo = stato.gruppiInAttesa(di: .giocatore).first(where: { vista.puoRiordinare(per: $0.id) }) {
                let reparti = vista.repartiDaRiordinare(per: gruppo.id)
                let inGrande = reparti.map { reparto -> [Int] in
                    guard let taglia = reparto.taglieDaScegliere.first else { return vista.ripartizione(scelte: [:], di: reparto.reparto) }
                    return vista.ripartizione(scelte: [taglia: 1], di: reparto.reparto)
                }
                let comando = try XCTUnwrap(vista.comandoDiRiordino(per: gruppo.id, ripartizioni: inGrande))
                let esito = try await sessione.esegui(comando, parte: .giocatore)
                XCTAssertTrue(esito.esito.eValido, "il riordino vale su una campagna salvata con la build 33")
            } else {
                XCTFail("la campagna della build 33 non ha un gruppo che possa riordinare: la prova non prova nulla")
            }
            try await CopioniBuild33.chiudi(2, sessione)
            let dopo = await sessione.stato.giorno
            XCTAssertEqual(dopo, stato.giorno + 2)
            // E il giornale così proseguito si riprende.
            let ripresa = try SessioneCampagna(riprendi: cartella, valori: valori, valoriCampagna: valoriCampagna)
            let improntaRipresa = await ripresa.impronta(), improntaViva = await sessione.impronta()
            XCTAssertEqual(improntaRipresa, improntaViva)
        }
    }

    /// Lo stesso copione, giocato oggi, scrive lo stesso giornale della build 33 — la condotta
    /// dell'avversario compresa — e arriva alla stessa impronta: le campagne di prova non sono cambiate.
    /// Cambia soltanto la versione dei valori nell'atto di fondazione.
    func test_incarico_33_il_copione_di_campagna_giocato_oggi_da_il_giornale_della_build_33() async throws {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("campagna-oggi-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        let sessione = try await CopioniBuild33.campagna(in: cartella, valori: valori, valoriCampagna: valoriCampagna)
        let impronta = await sessione.impronta()
        XCTAssertEqual(impronta, try self.impronta(Self.campagna))
        let oggi = try righe(cartella), allora = try righe(Self.campagna)
        XCTAssertEqual(oggi.first?.replacingOccurrences(of: "\"versione_valori\":\"\(valori.versione)\"", with: "\"versione_valori\":\"0.16.0\""), allora.first)
        XCTAssertEqual(Array(oggi.dropFirst()), Array(allora.dropFirst()))
    }

    // MARK: - Gli scontri

    func test_incarico_33_uno_scontro_in_corso_della_build_33_si_riapre_com_era_e_prosegue() async throws {
        for istantanee in [true, false] {
            let cartella = try slot(Self.inCorso, istantanee: istantanee)
            let sessione = try SessioneBattaglia(riprendi: cartella, valori: valori)
            let impronta = await sessione.impronta()
            XCTAssertEqual(impronta, try self.impronta(Self.inCorso), "istantanee \(istantanee)")
            var stato = await sessione.stato
            XCTAssertNil(stato.esito)
            // Prosegue: chi è di turno lo chiude, e il giornale così proseguito si riprende.
            let esito = try await sessione.esegui(.fineTurno, parte: stato.parteDiTurno)
            XCTAssertTrue(esito.esito.eValido)
            stato = await sessione.stato
            let ripresa = try SessioneBattaglia(riprendi: cartella, valori: valori)
            let improntaRipresa = await ripresa.impronta()
            XCTAssertEqual(improntaRipresa, stato.impronta())
        }
    }

    func test_incarico_33_gli_scontri_lasciati_in_ritirata_e_al_primo_turno_si_riaprono_com_erano() async throws {
        for fixture in [Self.inRitirata, Self.primoTurno] {
            for istantanee in [true, false] {
                let sessione = try SessioneBattaglia(riprendi: try slot(fixture, istantanee: istantanee), valori: valori)
                let impronta = await sessione.impronta()
                XCTAssertEqual(impronta, try self.impronta(fixture), "\(fixture.lastPathComponent), istantanee \(istantanee)")
                let stato = await sessione.stato
                XCTAssertNil(stato.esito)
            }
        }
    }

    // MARK: - Il regno

    /// Un regno della build 33 è DICHIARATO di un formato precedente e non si apre; il suo giornale resta byte
    /// per byte com'era (00 §15.2). La campagna dell'anno, nel suo slot annidato, non ha cambiato schema.
    func test_incarico_33_un_regno_della_build_33_e_dichiarato_di_un_formato_precedente_e_resta_com_era() async throws {
        for istantanee in [true, false] {
            let cartella = try slot(Self.regno, istantanee: istantanee)
            let giornale = cartella.appendingPathComponent(SessioneRegno.nomeGiornale)
            let prima = try Data(contentsOf: giornale)
            XCTAssertGreaterThan(prima.count, 1000, "la fixture non è vuota")
            do {
                _ = try SessioneRegno(riprendi: cartella, valori: try CopioniBuild33.valoriRegno(valori),
                                      versioneValori: valori.versioneEffettiva, versioniCompatibili: valori.versioniCompatibili)
                XCTFail("un regno di schema 2 non deve riaprirsi: proseguirebbe con regole diverse (00 §15.2)")
            } catch let errore as SessioneRegno.ErroreSessione {
                XCTAssertEqual(errore, .schemaIncompatibile(atteso: FondazioneRegno.schemaCorrente, trovato: 2),
                               "l'incompatibilità si dichiara come tale, perché l'avvio la sappia dire")
            } catch {
                XCTFail("la ripresa fallisce con un errore che l'avvio non sa dichiarare: \(error)")
            }
            XCTAssertEqual(try Data(contentsOf: giornale), prima, "il giornale rifiutato resta com'era: non lo si tronca")
            let campagna = try SessioneCampagna(riprendi: cartella.appendingPathComponent(SessioneRegno.cartellaCampagnaFinoAllaBuild37),
                                                valori: valori, valoriCampagna: valoriCampagna)
            let improntaDellaCampagna = await campagna.impronta()
            XCTAssertEqual(improntaDellaCampagna, try impronta(Self.regno.appendingPathComponent(SessioneRegno.cartellaCampagnaFinoAllaBuild37)),
                           "istantanee \(istantanee): il giornale della campagna dell'anno non ha cambiato schema")
        }
    }
}
