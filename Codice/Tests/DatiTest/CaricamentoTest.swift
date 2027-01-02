import XCTest
import Dati
import Contenuti

/// Collaudo dei Dati (05 §14.3): la copia di fabbrica è sempre valida,
/// i file malformati sono respinti con la chiave giusta, la modifica locale
/// produce la versione derivata (RDA-45), i testi di fabbrica sono completi.
final class CaricamentoTest: XCTestCase {

    func test_fabbrica_sempre_valida() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(valori.versione, valori.versioneEffettiva)
        XCTAssertFalse(valori.modificatiLocalmente)
        XCTAssertEqual(valori.archetipi.count, 9, "Nove archetipi definitivi (01 §3.2.3)")
        XCTAssertNotNil(valori.formati["cento"])
        XCTAssertNotNil(valori.formati["quindici"])
    }

    func test_scalato_e_aritmetica_a_virgola_fissa() throws {
        // 1,3 × 200 = 260, senza virgola mobile (RDA-44).
        let coefficiente = Scalato(millesimi: 1300)
        XCTAssertEqual(coefficiente.applicato(a: 200), 260)
        // Troncamento per difetto: 0,999 × 100 = 99 (00 §13.5).
        XCTAssertEqual(Scalato(millesimi: 999).applicato(a: 100), 99)
        // 0,3 + 0,3 + 0,3 + 0,1 = 1,0 esatto: niente errori di rappresentazione.
        let somma = Scalato(millesimi: 300) + Scalato(millesimi: 300) + Scalato(millesimi: 300) + Scalato(millesimi: 100)
        XCTAssertEqual(somma, .uno)
    }

    func test_file_malformato_respinto_con_chiave() throws {
        let copia = try copiaDiLavoro()
        try Data("non json".utf8).write(to: copia.appendingPathComponent("archetipi.json"))
        XCTAssertThrowsError(try CaricatoreValori.carica(da: copia)) { errore in
            let e = errore as? ErroreDati
            XCTAssertEqual(e?.chiave, "errore.dati.file_malformato")
            XCTAssertEqual(e?.file, "archetipi.json")
        }
    }

    func test_01_3_4_1_vincolo_tiro_in_blocco_respinto() throws {
        let copia = try copiaDiLavoro()
        let url = copia.appendingPathComponent("archetipi.json")
        var testo = try String(contentsOf: url, encoding: .utf8)
        // Un tiratore senza gittata è incoerente: il tiro è un blocco unico
        // (proiettile, offesa, gittata, dotazione: 01 §3.3.1, §3.4.1 versione 3.3).
        testo = testo.replacingOccurrences(
            of: "\"capacita_offensiva_per_atomo\":12,\"gittata\":6",
            with: "\"capacita_offensiva_per_atomo\":12,\"gittata\":0")
        try testo.write(to: url, atomically: true, encoding: .utf8)
        XCTAssertThrowsError(try CaricatoreValori.carica(da: copia)) { errore in
            XCTAssertEqual((errore as? ErroreDati)?.chiave, "errore.dati.tiro_incoerente")
        }
    }

    /// Il riparo (incarico 42): toglie danni e non li annulla, e le mura riparano più di una postazione di campo.
    func test_il_riparo_incoerente_e_respinto() throws {
        let fabbrica = try XCTUnwrap(CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica).combattimento.riparo)
        XCTAssertLessThan(fabbrica.mura, fabbrica.campo)
        for guasto in ["\"campo\":1,\"mura\":0.65", "\"campo\":0.6,\"mura\":0.65", "\"campo\":0.9,\"mura\":0"] {
            let copia = try copiaDiLavoro()
            let url = copia.appendingPathComponent("combattimento.json")
            var testo = try String(contentsOf: url, encoding: .utf8)
            testo = testo.replacingOccurrences(of: "\"riparo\":\\{[^}]*\\}", with: "\"riparo\":{\(guasto)}", options: .regularExpression)
            XCTAssertTrue(testo.contains(guasto))
            try testo.write(to: url, atomically: true, encoding: .utf8)
            XCTAssertThrowsError(try CaricatoreValori.carica(da: copia), guasto) { errore in
                XCTAssertEqual((errore as? ErroreDati)?.chiave, "errore.dati.soglia_fuori_intervallo")
            }
        }
    }

    /// La fortezza (incarico 42; RDA-250): senza guarnigione, senza giornate, o con una sortita prima della seconda non si carica.
    func test_la_fortezza_incoerente_e_respinta() throws {
        XCTAssertNotNil(try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica).fortezza)
        let guasti: [(String, (inout [String: Any]) -> Void)] = [
            ("nessuna guarnigione", { $0["guarnigione"] = [Any]() }),
            ("una guarnigione vuota", { $0["guarnigione"] = [["archetipo": "fanteria_leggera", "atomi": 0] as [String: Any]] }),
            ("una presa senza giornate", { $0["giornate_per_la_presa"] = 0 }),
            ("un blocco senza giornate", { $0["blocco_al_malus"] = 0 }),
            ("una sortita il primo giorno", { $0["sortita"] = ["prudente": 8, "intraprendente": 6, "irruente": 1] }),
            ("una fama senza sortita", { $0["sortita"] = ["prudente": 8, "intraprendente": 6] }),
        ]
        for (nome, guasto) in guasti {
            try rifiuta("fortezza-campagna.json", guasto, chiave: "errore.dati.fortezza_incoerente", nome)
        }
    }

    /// Il sito della fortezza sta verso il centro: non nelle due righe di un quartier generale, e non fuori dalla mappa.
    func test_il_sito_della_fortezza_fuori_dal_centro_e_respinto() throws {
        for (riga, colonna) in [(2, 4), (7, 4), (5, 9), (0, 4)] {
            try rifiuta("Mappe/fronte-guado.json", { $0["piazzaforte"] = ["riga": riga, "colonna": colonna] },
                        chiave: "errore.dati.piazzaforte_incoerente", "riga \(riga), casella \(colonna)")
        }
    }

    private func rifiuta(_ file: String, _ guasto: (inout [String: Any]) -> Void, chiave: String, _ nome: String) throws {
        let copia = try copiaDiLavoro()
        let url = copia.appendingPathComponent(file)
        var dati = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        guasto(&dati)
        try JSONSerialization.data(withJSONObject: dati).write(to: url)
        XCTAssertThrowsError(try CaricatoreCampagna.carica(da: copia), nome) { errore in
            XCTAssertEqual((errore as? ErroreDati)?.chiave, chiave, nome)
        }
    }

    /// Un terreno dà un campo solo, e il terreno aperto nessuno (incarico 42; RDA-252).
    func test_due_campi_per_lo_stesso_terreno_sono_respinti() throws {
        for terreni in ["[\"bosco\"]", "[\"aperto\"]"] {
            let copia = try copiaDiLavoro()
            let url = copia.appendingPathComponent("caratteristiche-campo.json")
            let testo = try String(contentsOf: url, encoding: .utf8).replacingOccurrences(of: "[\"acqua\"]", with: terreni)
            try testo.write(to: url, atomically: true, encoding: .utf8)
            XCTAssertThrowsError(try CaricatoreValori.carica(da: copia)) { XCTAssertEqual(($0 as? ErroreDati)?.voce, "terreni") }
        }
    }

    func test_modifica_locale_produce_versione_derivata() throws {
        let copia = try copiaDiLavoro()
        let url = copia.appendingPathComponent("combattimento.json")
        var testo = try String(contentsOf: url, encoding: .utf8)
        testo = testo.replacingOccurrences(of: "0.15", with: "0.2")
        try testo.write(to: url, atomically: true, encoding: .utf8)
        let valori = try CaricatoreValori.carica(da: copia)
        XCTAssertTrue(valori.modificatiLocalmente)
        XCTAssertTrue(valori.versioneEffettiva.hasPrefix(valori.versione + "+"),
                      "Versione base più suffisso dalle impronte (RDA-45)")
    }

    func test_testi_di_fabbrica_completi_per_le_chiavi_di_errore() throws {
        let testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        // Ogni chiave di ErroreDati usata dal caricatore deve esistere nella fabbrica (05 §7.8).
        let chiavi = ["errore.dati.file_mancante", "errore.dati.file_malformato",
                      "errore.dati.identificatore_duplicato", "errore.dati.elenco_vuoto",
                      "errore.dati.valore_non_positivo",
                      "errore.dati.tiro_incoerente", "errore.dati.soglia_fuori_intervallo",
                      "errore.dati.elite_di_fase_duplicata",
                      "errore.dati.protezione_mancante", "errore.dati.formato_incoerente",
                      "errore.dati.minimi_sotto_uno", "errore.dati.efficacia_minima_nulla",
                      "errore.testi.manifest_mancante", "errore.testi.manifest_malformato",
                      "errore.testi.lingua_assente", "errore.testi.pacchetto_illeggibile",
                      "errore.testi.file_mancante", "errore.testi.impronta_discorde"]
        for chiave in chiavi {
            XCTAssertTrue(testi.esiste(chiave), "Chiave mancante nei testi di fabbrica: \(chiave)")
        }
    }

    func test_testi_frase_con_lingua_e_plurale() throws {
        let testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        let frase = testi.frase("battaglia.turno", 3)
        XCTAssertEqual(frase.testo, "Turno 3")
        XCTAssertEqual(frase.lingua, "it")
        XCTAssertEqual(testi.frase("battaglia.atomi_presenti", 1).testo, "1 atomo")
        XCTAssertEqual(testi.frase("battaglia.atomi_presenti", 5).testo, "5 atomi")
        XCTAssertEqual(testi.termine("cella.troppo_avanzata").testo, "troppo avanzata")
    }

    // MARK: - 05 §7.2 — il manifest dei testi è confrontato, come quello dei valori

    /// La copia di fabbrica dei testi coincide con le proprie impronte: `Testi.carica`
    /// non rifiuta la fabbrica. È la prova che fallisce se un file di testo è alterato
    /// senza rigenerare il manifest — il caso che l'incarico chiede di provocare. Non
    /// rigenera nulla: legge il manifest e i file committati, sicché il controllo non
    /// è vacuo (se li rigenerasse, coinciderebbero sempre).
    func test_05_7_2_testi_di_fabbrica_coincidono_con_le_impronte() throws {
        XCTAssertNoThrow(try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it"),
                         "la fabbrica dei testi non coincide con il proprio manifest: "
                         + "un file è stato modificato senza rieseguire rigenera-impronte")
    }

    /// Un file di testo modificato senza rigenerare il manifest è respinto con la
    /// chiave dichiarata. Modellata su `test_01_3_4_1_vincolo_tiro_in_blocco_respinto`
    /// e `test_file_malformato_respinto_con_chiave` dei valori.
    func test_05_7_2_testo_alterato_senza_rigenerare_respinto() throws {
        let copia = try copiaTestiDiLavoro()
        let url = copia.appendingPathComponent("it.lproj/Vocabolario.strings")
        var testo = try String(contentsOf: url, encoding: .utf8)
        testo += "\n/* byte in più senza rigenerare il manifest */\n"
        try testo.write(to: url, atomically: true, encoding: .utf8)
        XCTAssertThrowsError(try Testi.carica(albero: copia, lingua: "it")) { errore in
            let e = errore as? ErroreDati
            XCTAssertEqual(e?.chiave, "errore.testi.impronta_discorde")
            XCTAssertEqual(e?.file, "it.lproj/Vocabolario.strings")
        }
    }

    /// Un file elencato nel manifest ma assente è respinto con la propria chiave.
    func test_05_7_2_testo_mancante_respinto() throws {
        let copia = try copiaTestiDiLavoro()
        try FileManager.default.removeItem(
            at: copia.appendingPathComponent("it.lproj/Vocabolario.strings"))
        XCTAssertThrowsError(try Testi.carica(albero: copia, lingua: "it")) { errore in
            XCTAssertEqual((errore as? ErroreDati)?.chiave, "errore.testi.file_mancante")
        }
    }

    /// La discordanza di un'impronta DICHIARA la causa e il comando che la rigenera
    /// (RDA-105): fino a questa versione il fallimento era la sola riga opaca del
    /// riflesso del tipo, e una modifica di Contenuti senza rigenerare faceva fallire
    /// in massa prove che sembravano regressioni. La descrizione — quella che il
    /// collaudo stampa risalendo l'errore — nomina `rigenera-impronte`. Il controllo
    /// resta un rifiuto: qui si prova soltanto ciò che il rifiuto dice.
    func test_05_7_2_l_errore_di_impronta_dichiara_il_comando_che_la_rigenera() throws {
        let copia = try copiaTestiDiLavoro()
        let url = copia.appendingPathComponent("it.lproj/Vocabolario.strings")
        try (try String(contentsOf: url, encoding: .utf8) + "\n/* divergenza */\n")
            .write(to: url, atomically: true, encoding: .utf8)
        XCTAssertThrowsError(try Testi.carica(albero: copia, lingua: "it")) { errore in
            let descrizione = String(describing: errore)
            XCTAssertTrue(descrizione.contains("rigenera-impronte"),
                          "la descrizione non nomina il comando che rigenera: «\(descrizione)»")
            XCTAssertTrue(descrizione.contains("Vocabolario.strings"),
                          "la descrizione non nomina il file divergente: «\(descrizione)»")
        }
    }

    /// Il rifiuto non lascia il caricamento senza testi: chi carica (Servizi, 05 §7.1)
    /// ripiega sulla fabbrica, che è sempre coerente. Qui il ripiego è riprodotto: al
    /// rifiuto della copia divergente segue il caricamento della fabbrica, che dà un
    /// pacchetto funzionante — nessuna schermata resterebbe senza testi.
    func test_05_7_1_al_rifiuto_segue_il_ripiego_sulla_fabbrica() throws {
        let copia = try copiaTestiDiLavoro()
        let url = copia.appendingPathComponent("it.lproj/Annunci.strings")
        try (try String(contentsOf: url, encoding: .utf8) + "\n// divergenza\n")
            .write(to: url, atomically: true, encoding: .utf8)
        let testi: Testi
        do { testi = try Testi.carica(albero: copia, lingua: "it") }
        catch { testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it") }
        XCTAssertEqual(testi.frase("battaglia.turno", 3).testo, "Turno 3",
                       "dopo il ripiego i testi funzionano")
    }

    private func copiaTestiDiLavoro() throws -> URL {
        let copia = FileManager.default.temporaryDirectory
            .appendingPathComponent("testi-prova-\(UUID().uuidString)")
        try FileManager.default.copyItem(at: Contenuti.testiDiFabbrica, to: copia)
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        return copia
    }

    private func copiaDiLavoro() throws -> URL {
        let copia = FileManager.default.temporaryDirectory
            .appendingPathComponent("valori-prova-\(UUID().uuidString)")
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        return copia
    }

    /// Chi sta perdendo e chi attende (incarico 44): una quota fra zero e uno, una pazienza che finisce. I valori di prima
    /// non li hanno, e si caricano.
    func test_incarico_44_la_resa_e_l_attesa_si_caricano_e_i_guasti_sono_respinti() throws {
        let fabbrica = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertNotNil(fabbrica.combattimento.quotaDiChiStaPerdendo)
        XCTAssertNotNil(fabbrica.combattimento.turniDiAttesa)
        for (chiave, valore, errore) in [("quota_di_chi_sta_perdendo", 0.0, "errore.dati.soglia_fuori_intervallo"),
                                         ("quota_di_chi_sta_perdendo", 1.2, "errore.dati.soglia_fuori_intervallo"),
                                         ("turni_di_attesa", 0.0, "errore.dati.valore_non_positivo")] {
            let copia = try copiaDiLavoro(), url = copia.appendingPathComponent("combattimento.json")
            var campi = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
            XCTAssertNotNil(campi[chiave])
            campi[chiave] = chiave == "turni_di_attesa" ? Int(valore) : valore
            try JSONSerialization.data(withJSONObject: campi).write(to: url)
            XCTAssertThrowsError(try CaricatoreValori.carica(da: copia), chiave) { XCTAssertEqual(($0 as? ErroreDati)?.chiave, errore, chiave) }
        }
    }
}
