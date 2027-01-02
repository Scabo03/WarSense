import XCTest
@testable import Dati
import Contenuti

/// Il caricamento dei valori del regno (05 §7.8; incarico 30): la copia di fabbrica è valida, e
/// ogni copia incoerente è respinta con un rapporto a chiavi di testo, mai applicata in silenzio.
/// Dalla seconda tappa (incarico 31) il caricatore legge anche le durate delle voci, le linguette,
/// il mantenimento e la lista chiusa dei nomi, e verifica i miglioramenti contro `miglioramenti.json`.
final class CaricamentoRegnoTest: XCTestCase {

    private var archetipi: Set<IdentificatoreDati> = []
    private var miglioramenti: Set<IdentificatoreDati> = []
    private var assetti = Assetti(taglie: [:])

    override func setUpWithError() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        archetipi = Set(valori.archetipi.keys)
        miglioramenti = Set(valori.miglioramenti.keys)
        assetti = valori.assetti
    }

    private func diFabbrica() throws -> [String: Any] {
        let dati = try Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent(CaricatoreRegno.nomeFile))
        return try XCTUnwrap(JSONSerialization.jsonObject(with: dati) as? [String: Any])
    }

    /// La lista chiusa dei nomi che sta accanto a `regno.json` nella cartella di prova (incarico 31):
    /// il caricatore la legge dallo stesso posto, sicché una prova che scrive `regno.json` in una
    /// cartella temporanea deve mettervi anche quella.
    private enum FileDeiNomi {
        /// La copia di fabbrica, com'è.
        case diFabbrica
        /// Un contenuto scritto dalla prova, per guastarlo di proposito.
        case scritto(String)
        /// Nessun file.
        case assente
    }

    /// Scrive una copia modificata in una cartella temporanea e la carica.
    private func carica(nomi: FileDeiNomi = .diFabbrica,
                        _ modifica: (inout [String: Any]) -> Void) throws -> ValoriRegno {
        var copia = try diFabbrica()
        modifica(&copia)
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("regno-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: cartella, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        try JSONSerialization.data(withJSONObject: copia)
            .write(to: cartella.appendingPathComponent(CaricatoreRegno.nomeFile))
        let fileDeiNomi = cartella.appendingPathComponent(CaricatoreRegno.fileDeiNomi)
        switch nomi {
        case .diFabbrica:
            try FileManager.default.copyItem(
                at: Contenuti.valoriDiFabbrica.appendingPathComponent(CaricatoreRegno.fileDeiNomi), to: fileDeiNomi)
        case .scritto(let contenuto):
            try contenuto.write(to: fileDeiNomi, atomically: true, encoding: .utf8)
        case .assente:
            break
        }
        return try CaricatoreRegno.carica(da: cartella, archetipiNoti: archetipi, miglioramentiNoti: miglioramenti, assetti: assetti)
    }

    private func attendiRifiuto(chiave: String, voce: String? = nil, fileAtteso: String? = nil,
                                nomi: FileDeiNomi = .diFabbrica, file: StaticString = #filePath,
                                line: UInt = #line, _ modifica: (inout [String: Any]) -> Void) {
        XCTAssertThrowsError(try carica(nomi: nomi, modifica), file: file, line: line) { errore in
            let dati = errore as? ErroreDati
            XCTAssertEqual(dati?.chiave, chiave, file: file, line: line)
            if let voce { XCTAssertEqual(dati?.voce, voce, file: file, line: line) }
            if let fileAtteso { XCTAssertEqual(dati?.file, fileAtteso, file: file, line: line) }
        }
    }

    func test_la_copia_di_fabbrica_si_carica_ed_e_coerente() throws {
        let valori = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                                miglioramentiNoti: miglioramenti, assetti: assetti)
        XCTAssertGreaterThanOrEqual(valori.giornatePerStagione, 1)
        XCTAssertEqual(valori.giornateOperative, valori.giornatePerStagione * 3,
                       "tre stagioni operative: primavera, estate, autunno (01 §5.9)")
        XCTAssertEqual(Set(valori.renditaAnnua.keys), Set(Risorsa.allCases.map(\.rawValue)),
                       "le risorse sono cinque e tutte dichiarate (01 §5.5.1)")
        XCTAssertFalse(valori.voci.isEmpty)
        XCTAssertFalse(valori.fronti.isEmpty)
        print("REGNO-VALORI giornate_per_stagione=\(valori.giornatePerStagione) voci=\(valori.voci.count) fronti=\(valori.fronti.count) formazioni_iniziali=\(valori.forzeIniziali.count)")
    }

    func test_01_5_5_1_una_risorsa_mancante_e_respinta() {
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "rendita_annua") {
            var rendita = $0["rendita_annua"] as! [String: Any]
            rendita.removeValue(forKey: "animali")
            $0["rendita_annua"] = rendita
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "dotazione_iniziale") {
            var dotazione = $0["dotazione_iniziale"] as! [String: Any]
            dotazione["uomini"] = -1
            $0["dotazione_iniziale"] = dotazione
        }
    }

    func test_01_5_9_il_calendario_e_il_riporto_fuori_intervallo_sono_respinti() {
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "giornate_per_stagione") {
            $0["giornate_per_stagione"] = 0
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "quota_riporto") {
            $0["quota_riporto"] = 1.5
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "costo_minimo") {
            $0["costo_minimo"] = 0
        }
    }

    func test_05_7_7_un_gancio_ignoto_e_respinto() {
        attendiRifiuto(chiave: "errore.dati.file_malformato") {
            var voci = $0["voci"] as! [[String: Any]]
            voci[0]["effetto"] = ["gancio": "gancio_inesistente", "archetipo": "fanteria_leggera", "atomi": 6]
            $0["voci"] = voci
        }
    }

    func test_le_voci_incoerenti_sono_respinte() {
        // Un archetipo che non esiste.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "leva_fanteria_leggera") {
            var voci = $0["voci"] as! [[String: Any]]
            voci[0]["effetto"] = ["gancio": "recluta_reparto", "archetipo": "archetipo_inesistente", "atomi": 6]
            $0["voci"] = voci
        }
        // Una voce che non costa nulla sarebbe il difetto sfruttabile di 00 §13.6.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "leva_fanteria_leggera") {
            var voci = $0["voci"] as! [[String: Any]]
            voci[0]["pesi"] = [String: Any]()
            $0["voci"] = voci
        }
        // Un peso su una risorsa che non esiste.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "leva_fanteria_leggera") {
            var voci = $0["voci"] as! [[String: Any]]
            voci[0]["pesi"] = ["denaro": 1, "risorsa_inesistente": 2]
            $0["voci"] = voci
        }
        // Due voci con lo stesso identificatore.
        attendiRifiuto(chiave: "errore.dati.identificatore_duplicato", voce: "leva_fanteria_leggera") {
            var voci = $0["voci"] as! [[String: Any]]
            voci.append(voci[0])
            $0["voci"] = voci
        }
    }

    func test_le_forze_iniziali_senza_formazione_armata_sono_respinte() {
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "forze_iniziali") {
            let forze = $0["forze_iniziali"] as! [[String: Any]]
            $0["forze_iniziali"] = forze.filter { ($0["categoria"] as? String) != "armato" }
        }
    }

    func test_il_file_mancante_e_dichiarato() {
        let vuota = FileManager.default.temporaryDirectory.appendingPathComponent("regno-vuoto-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: vuota, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: vuota) }
        XCTAssertThrowsError(try CaricatoreRegno.carica(da: vuota, archetipiNoti: archetipi,
                                                        miglioramentiNoti: miglioramenti, assetti: assetti)) {
            XCTAssertEqual(($0 as? ErroreDati)?.chiave, "errore.dati.file_mancante")
        }
    }

    // MARK: - Incarico 31: durate, linguette, mantenimento, miglioramenti, nomi

    /// La copia di fabbrica della seconda tappa: le durate delle voci, la scala che fa di una durata
    /// una stagione, le linguette, il mantenimento, e la lista chiusa dei nomi letta dal file che
    /// già la contiene.
    func test_incarico_31_la_copia_di_fabbrica_dichiara_durate_linguette_mantenimento_e_nomi() throws {
        let valori = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                                miglioramentiNoti: miglioramenti, assetti: assetti)
        XCTAssertEqual(valori.stazioniPerStagione, 4)
        XCTAssertEqual(valori.voci.map(\.identificatore),
                       ["leva_fanteria_leggera", "leva_fanteria_pesante", "leva_cavalleria_manovrata",
                        "addestramento_mirato", "mantenimento_addestramento",
                        "ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette",
                        "carico_animale", "corpo_permanente",
                        // La fase antica (incarico 42): cinque acquisizioni, e le due leve che danno.
                        "fionda_di_piombo", "macchina_da_tiro", "segnali_codificati", "macinatura_in_marcia", "moneta_coniata",
                        "leva_tiratori", "leva_macchina_tiro", "fortezza"])
        XCTAssertEqual(valori.voci.map(\.durata), [2, 4, 6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 5, 4])
        XCTAssertEqual(valori.voce("addestramento_mirato")?.effetto,
                       .miglioraReparto(miglioramento: "addestramento_mirato"))
        XCTAssertEqual(valori.voce("mantenimento_addestramento")?.effetto,
                       .mantieniMiglioramento(miglioramento: "addestramento_mirato"))
        XCTAssertEqual(valori.linguette.map(\.identificatore), ["lunghi", "medi", "brevi"])
        XCTAssertEqual(valori.linguette.map(\.durataMinima), [5, 3, 1])
        XCTAssertEqual(valori.mantenimento, ValoriMantenimento(quotaPerMisura: Scalato(millesimi: 1000), quotaMinima: 1),
                       "una moneta l'anno per atomo (incarico 37)")
        XCTAssertEqual(valori.durataMassima, 13,
                       "una stazione più tre stagioni di quattro: ordinata all'ultima stazione matura con l'inverno")
        // I nomi sono quelli del fronte, nello stesso ordine: la lista esiste in un posto solo.
        let nomiDelFronte = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica).nomiGruppi
        XCTAssertEqual(valori.nomiDelleUnita, nomiDelFronte)
        XCTAssertGreaterThanOrEqual(valori.nomiDelleUnita.count, valori.forzeIniziali.count)
        XCTAssertEqual(Array(valori.nomiDelleUnita.prefix(5)), ["corvo", "lupo", "falco", "orso", "cervo"])
    }

    /// I ganci d'effetto sono un insieme chiuso di tre (05 §7.7): ciascuno dice se porta con sé la
    /// misura o se la prende da un bersaglio, e che cosa fa alle forze.
    func test_incarico_31_i_tre_ganci_dichiarano_misura_bersaglio_e_specie() throws {
        let recluta = EffettoMilitare.reclutaReparto(archetipo: "fanteria_leggera", atomi: 6)
        let migliora = EffettoMilitare.miglioraReparto(miglioramento: "addestramento_mirato")
        let mantiene = EffettoMilitare.mantieniMiglioramento(miglioramento: "addestramento_mirato")
        XCTAssertEqual(recluta.misuraPropria, 6)
        XCTAssertNil(migliora.misuraPropria)
        XCTAssertNil(mantiene.misuraPropria)
        XCTAssertFalse(recluta.richiedeBersaglio)
        XCTAssertTrue(migliora.richiedeBersaglio)
        XCTAssertTrue(mantiene.richiedeBersaglio)
        XCTAssertEqual(recluta.specie, .recluta)
        XCTAssertEqual(migliora.specie, .migliora("addestramento_mirato"))
        XCTAssertEqual(mantiene.specie, .mantiene("addestramento_mirato"))
        XCTAssertEqual([recluta, migliora, mantiene].map(\.gancio),
                       ["recluta_reparto", "migliora_reparto", "mantieni_miglioramento"])
        // La codifica è quella del file: il gancio e i suoi campi, e si rilegge uguale.
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys]
        XCTAssertEqual(String(data: try codificatore.encode(migliora), encoding: .utf8),
                       #"{"gancio":"migliora_reparto","miglioramento":"addestramento_mirato"}"#)
        for effetto in [recluta, migliora, mantiene] {
            XCTAssertEqual(try JSONDecoder().decode(EffettoMilitare.self, from: try codificatore.encode(effetto)), effetto)
        }
    }

    /// REGOLA E, le linguette (01 §5.9.1.3): le voci si ripartiscono per durata, le più lunghe per
    /// prime, e ogni voce cade in una linguetta e in una sola.
    func test_incarico_31_le_linguette_ordinano_le_voci_per_durata_e_ogni_voce_cade_in_una() throws {
        let valori = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                                miglioramentiNoti: miglioramenti, assetti: assetti)
        let perLinguetta = valori.linguette.map { valori.voci(in: $0).map(\.identificatore) }
        XCTAssertEqual(perLinguetta, [["leva_cavalleria_manovrata", "leva_macchina_tiro"],
                                      ["leva_fanteria_pesante", "fortezza", "leva_tiratori"],
                                      ["leva_fanteria_leggera", "addestramento_mirato", "mantenimento_addestramento",
                        "ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette",
                        "carico_animale", "corpo_permanente",
                        "fionda_di_piombo", "macchina_da_tiro", "segnali_codificati", "macinatura_in_marcia", "moneta_coniata"]])
        XCTAssertEqual(perLinguetta.flatMap { $0 }.sorted(), valori.voci.map(\.identificatore).sorted(),
                       "ogni voce cade in una linguetta, e in una sola")
        for (indice, linguetta) in valori.linguette.enumerated() {
            for voce in valori.voci(in: linguetta) {
                XCTAssertEqual(valori.linguetta(di: voce), linguetta)
                XCTAssertGreaterThanOrEqual(voce.durata, linguetta.durataMinima)
                if indice > 0 { XCTAssertLessThan(voce.durata, valori.linguette[indice - 1].durataMinima) }
            }
            let durate = valori.voci(in: linguetta).map(\.durata)
            XCTAssertEqual(durate, durate.sorted(by: >), "dentro la linguetta, le più lunghe per prime")
        }
        XCTAssertEqual(valori.linguette.map(\.durataMinima), valori.linguette.map(\.durataMinima).sorted(by: >),
                       "le linguette stesse vanno dalla più lunga alla più breve")

        // Lo stesso su voci scritte qui in disordine: l'ordine dentro la linguetta è la durata, e a
        // parità di durata quello del file.
        let disordinate = try carica {
            var voci = $0["voci"] as! [[String: Any]]
            // Nell'ordine del file: leggera 1, pesante 13, cavalleria 3, poi i due miglioramenti (1 e 1).
            voci[0]["durata"] = 1
            voci[1]["durata"] = 13
            voci[2]["durata"] = 3
            $0["voci"] = voci
            $0["linguette"] = [["identificatore": "lunghi", "durata_minima": 3],
                               ["identificatore": "brevi", "durata_minima": 1]]
        }
        XCTAssertEqual(disordinate.linguette.map { disordinate.voci(in: $0).map(\.identificatore) },
                       [["leva_fanteria_pesante", "leva_macchina_tiro", "fortezza", "leva_cavalleria_manovrata", "leva_tiratori"],
                        ["leva_fanteria_leggera", "addestramento_mirato", "mantenimento_addestramento",
                        "ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette",
                        "carico_animale", "corpo_permanente",
                        "fionda_di_piombo", "macchina_da_tiro", "segnali_codificati", "macinatura_in_marcia", "moneta_coniata"]])
    }

    /// REGOLA G: una voce con durata zero, negativa od oltre la massima è respinta. La massima è
    /// quella che, ordinata all'ultima stazione, matura con l'inverno successivo.
    func test_incarico_31_una_durata_nulla_od_oltre_la_massima_e_respinta() throws {
        for durata in [0, -1, 14, 99] {
            attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "leva_fanteria_pesante") {
                var voci = $0["voci"] as! [[String: Any]]
                voci[1]["durata"] = durata
                $0["voci"] = voci
            }
        }
        // I due estremi ammessi si caricano: il cancello rifiuta ciò che sta fuori, non il bordo.
        for durata in [1, 13] {
            let valori = try carica {
                var voci = $0["voci"] as! [[String: Any]]
                voci[1]["durata"] = durata
                $0["voci"] = voci
            }
            XCTAssertEqual(valori.voce("leva_fanteria_pesante")?.durata, durata)
        }
        // La massima segue la scala delle stagioni: con due stazioni per stagione è sette.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "leva_cavalleria_manovrata") {
            $0["stazioni_per_stagione"] = 2
            var voci = $0["voci"] as! [[String: Any]]
            voci[2]["durata"] = 8
            $0["voci"] = voci
        }
        // Una voce senza durata non ha un valore sottinteso (00 §13.1): il file è malformato.
        attendiRifiuto(chiave: "errore.dati.file_malformato") {
            var voci = $0["voci"] as! [[String: Any]]
            voci[0].removeValue(forKey: "durata")
            $0["voci"] = voci
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente") { $0["stazioni_per_stagione"] = 0 }
    }

    /// REGOLA G: ciò che agisce su un reparto esistente dura una stazione, né più né meno; il
    /// miglioramento che nomina deve esistere.
    func test_incarico_31_un_miglioramento_con_durata_diversa_da_uno_o_ignoto_e_respinto() {
        for (indice, identificatore) in [(3, "addestramento_mirato"), (4, "mantenimento_addestramento")] {
            for durata in [2, 5] {
                attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: identificatore) {
                    var voci = $0["voci"] as! [[String: Any]]
                    voci[indice]["durata"] = durata
                    $0["voci"] = voci
                }
            }
            attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: identificatore) {
                var voci = $0["voci"] as! [[String: Any]]
                var effetto = voci[indice]["effetto"] as! [String: Any]
                effetto["miglioramento"] = "miglioramento_inesistente"
                voci[indice]["effetto"] = effetto
                $0["voci"] = voci
            }
        }
        // Il gancio senza il proprio campo è un file malformato, come ogni gancio incompleto.
        attendiRifiuto(chiave: "errore.dati.file_malformato") {
            var voci = $0["voci"] as! [[String: Any]]
            voci[3]["effetto"] = ["gancio": "migliora_reparto"]
            $0["voci"] = voci
        }
    }

    /// REGOLA G: ogni miglioramento che si può dare si deve poter mantenere, e viceversa.
    func test_incarico_31_un_miglioramento_che_si_da_e_non_si_mantiene_o_viceversa_e_respinto() throws {
        // Si può dare e non mantenere: sarebbe permanente.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "miglioramenti") {
            let voci = $0["voci"] as! [[String: Any]]
            $0["voci"] = voci.filter { ($0["identificatore"] as? String) != "mantenimento_addestramento" }
        }
        // Si può mantenere e non dare: la voce non avrebbe mai oggetto.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "miglioramenti") {
            let voci = $0["voci"] as! [[String: Any]]
            $0["voci"] = voci.filter { ($0["identificatore"] as? String) != "addestramento_mirato" }
        }
        // Senza l'uno e senza l'altro il regno è coerente: le sole leve.
        let soloLeve = try carica {
            let voci = $0["voci"] as! [[String: Any]]
            $0["voci"] = Array(voci.prefix(3))
            $0["acquisizioni"] = nil // e le acquisizioni vanno con le loro voci (incarico 41)
            $0["opere"] = nil // come le opere (incarico 42)
            $0["altri_regni"] = nil // e il regno lontano, che è forte in ciò che si acquisisce (incarico 43)
        }
        XCTAssertEqual(soloLeve.voci.count, 3)
    }

    /// I REGNI CHE VENGONO DOPO (incarico 42; RDA-253): ciascuno, da solo, è coerente come il primo; niente si ripete fra i
    /// regni; ciò che attacca è di un regno che viene prima. Guasti, ciascuno è respinto col suo nome.
    func test_i_regni_che_vengono_dopo_si_caricano_e_i_guasti_sono_respinti() throws {
        let fabbrica = try carica { _ in }
        XCTAssertEqual(fabbrica.altriRegni.map(\.identificatore), ["moldar", "vereth"])
        XCTAssertEqual(fabbrica.tuttiIFronti.count, 15)
        XCTAssertEqual(fabbrica.fronti(dopo: 0), fabbrica.fronti)
        XCTAssertEqual(fabbrica.fronti(dopo: 2), fabbrica.tuttiIFronti)
        XCTAssertEqual(fabbrica.frontiDelRegno(dopo: 1).map(\.identificatore), ["colline", "delta", "altopiano", "valico", "citta_alta"])
        XCTAssertEqual(fabbrica.ufficiale(del: "delta"), "maruk")
        XCTAssertNotNil(fabbrica.fronte("citta_alta"))
        func moldar(_ cambia: @escaping (inout [String: Any]) -> Void) -> (inout [String: Any]) -> Void {
            { copia in
                var regni = copia["altri_regni"] as! [[String: Any]]
                cambia(&regni[0])
                copia["altri_regni"] = regni
            }
        }
        func fronte(_ posto: Int, _ chiave: String, _ valore: Any) -> (inout [String: Any]) -> Void {
            moldar { var f = $0["fronti"] as! [[String: Any]]; f[posto][chiave] = valore; $0["fronti"] = f }
        }
        let incoerente = "errore.dati.regno_incoerente"
        attendiRifiuto(chiave: incoerente, voce: "altri_regni", fronte(0, "mappa", "fronte_guado"))
        attendiRifiuto(chiave: incoerente, voce: "moldar", fronte(4, "genere", "interno")) // senza capitale non finirebbe mai
        attendiRifiuto(chiave: incoerente, voce: "moldar", fronte(3, "accesso", ["guado"]))
        attendiRifiuto(chiave: incoerente, voce: "moldar", moldar { $0["attacca"] = ["colline"] }) // non è di chi viene prima
        attendiRifiuto(chiave: incoerente, voce: "moldar", moldar {
            var a = $0["avversari"] as! [String: Any]; a["forze_iniziali"] = [[String: Any]](); $0["avversari"] = a })
        attendiRifiuto(chiave: incoerente, voce: "altri_regni") { $0["altri_regni"] = ($0["altri_regni"] as! [Any]) + ($0["altri_regni"] as! [Any]) }
    }

    /// IL REGNO LONTANO E LA PATRIA (incarico 43; RDA-261, RDA-262): la specializzazione ha i cinque ambiti, ciascuno con le sue
    /// acquisizioni e una riserva coerente; la patria ha una mappa sua, e vi si arriva. Guasti, sono respinti.
    func test_il_regno_lontano_e_la_patria_si_caricano_e_i_guasti_sono_respinti() throws {
        let fabbrica = try carica { _ in }
        let lontano = try XCTUnwrap(fabbrica.regnoLontano)
        XCTAssertEqual(lontano.identificatore, "vereth")
        XCTAssertEqual(Set(try XCTUnwrap(lontano.specializzazione).ambiti.map(\.ambito)), Set(AmbitoDiAvanzamento.allCases))
        XCTAssertEqual(fabbrica.fronte("patria")?.mappa, "fronte_patria")
        XCTAssertEqual(fabbrica.tuttiICampi.count, 16)
        XCTAssertFalse(fabbrica.tuttiIFronti.contains { $0.identificatore == "patria" }, "la patria non è un territorio")
        // Chi è più debole dove: a parità il primo dopo l'ultima acquisizione, in giro; il primo dell'elenco per chi non ne ha.
        XCTAssertEqual(fabbrica.ambitoPiuDebole(con: nil), .montatureEMacchine)
        XCTAssertEqual(fabbrica.ambitoPiuDebole(con: ["cavalleria_montata"]), .armiEProtezioni)
        // Ciascuno dei cinque può toccare, con tre acquisizioni.
        let casi: [([IdentificatoreDati], AmbitoDiAvanzamento)] = [
            (["stazioni_e_staffette", "carico_animale", "corpo_permanente"], .montatureEMacchine),
            (["carico_animale", "stazioni_e_staffette", "cavalleria_montata"], .armiEProtezioni),
            (["corpo_permanente", "cavalleria_montata", "ferro_ordinario"], .logisticaEVie),
            (["cavalleria_montata", "ferro_ordinario", "carico_animale"], .comandoETrasmissione),
            (["ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette"], .economiaMilitare)]
        for (prese, atteso) in casi { XCTAssertEqual(fabbrica.ambitoPiuDebole(con: prese), atteso, "\(prese)") }
        XCTAssertEqual(fabbrica.ambitoPiuDebole(con: ["cavalleria_montata", "ferro_ordinario", "carico_animale", "stazioni_e_staffette"]), .economiaMilitare)
        func specializzazione(_ cambia: @escaping (inout [[String: Any]]) -> Void) -> (inout [String: Any]) -> Void {
            { copia in
                var regni = copia["altri_regni"] as! [[String: Any]]
                var sua = regni[1]["specializzazione"] as! [String: Any]
                var ambiti = sua["ambiti"] as! [[String: Any]]
                cambia(&ambiti)
                sua["ambiti"] = ambiti; regni[1]["specializzazione"] = sua; copia["altri_regni"] = regni
            }
        }
        let incoerente = "errore.dati.regno_incoerente"
        attendiRifiuto(chiave: incoerente, voce: "vereth", specializzazione { $0.removeLast() })
        attendiRifiuto(chiave: incoerente, voce: "vereth", specializzazione { $0[0]["acquisizioni"] = ["ferro_ordinario"] }) // di un altro ambito
        attendiRifiuto(chiave: incoerente, voce: "vereth", specializzazione {
            $0[0]["riserva"] = [["categoria": "armato", "composizione": [["archetipo": "macchina_tiro", "atomi": 5, "ripartizione": [5]]]]] })
        func patria(_ chiave: String, _ valore: Any) -> (inout [String: Any]) -> Void {
            { var p = $0["patria"] as! [String: Any]; p[chiave] = valore; $0["patria"] = p }
        }
        attendiRifiuto(chiave: incoerente, voce: "patria", patria("mappa", "fronte_guado"))
        attendiRifiuto(chiave: incoerente, voce: "patria", patria("giornate_di_viaggio", 0))
        attendiRifiuto(chiave: incoerente, voce: "patria", patria("dall_anno", 1))
        attendiRifiuto(chiave: incoerente, voce: "patria", patria("soglia", 1.5))
        attendiRifiuto(chiave: incoerente, voce: "vereth") { $0["patria"] = nil } // la sua dottrina la nomina
    }

    /// LE OPERE (incarico 42): una voce per opera, col suo nome; chi costruisce lo fa in un inverno intero; né voci senza i
    /// valori delle opere, né valori senza voci.
    func test_le_opere_incoerenti_sono_respinte() throws {
        let fabbrica = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                                  miglioramentiNoti: miglioramenti, assetti: assetti)
        XCTAssertEqual(fabbrica.voce("fortezza")?.effetto, .costruisci(opera: .fortezza))
        XCTAssertEqual(fabbrica.opere?.generiDelGoverno, [.interno, .capitale], "il confine resta campo aperto (RDA-250)")
        func voce(_ cambia: @escaping (inout [String: Any]) -> Void) -> (inout [String: Any]) -> Void {
            { dati in
                var voci = dati["voci"] as! [[String: Any]]
                let posto = voci.firstIndex { ($0["identificatore"] as? String) == "fortezza" }!
                cambia(&voci[posto])
                dati["voci"] = voci
            }
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fortezza", voce { $0["durata"] = 3 })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "rocca", voce { $0["identificatore"] = "rocca"; $0["durata"] = 1 })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "opere", voce { $0["identificatore"] = "rocca" })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "opere") {
            $0["voci"] = ($0["voci"] as! [[String: Any]]).filter { ($0["identificatore"] as? String) != "fortezza" }
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fortezza") { $0["opere"] = nil }
    }

    /// REGOLA G: le linguette vuote, non decrescenti, o senza la soglia uno in coda sono respinte.
    func test_incarico_31_le_linguette_vuote_non_decrescenti_o_senza_soglia_uno_sono_respinte() throws {
        func linguette(_ soglie: [(String, Int)]) -> [[String: Any]] {
            soglie.map { ["identificatore": $0.0, "durata_minima": $0.1] }
        }
        // Vuote.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "linguette") { $0["linguette"] = [[String: Any]]() }
        // Non decrescenti: crescenti, e a pari soglia.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "linguette") {
            $0["linguette"] = linguette([("lunghi", 3), ("medi", 5), ("brevi", 1)])
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "linguette") {
            $0["linguette"] = linguette([("lunghi", 5), ("medi", 5), ("brevi", 1)])
        }
        // Senza la soglia uno in coda: una voce di durata uno non cadrebbe in alcuna linguetta.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "linguette") {
            $0["linguette"] = linguette([("lunghi", 5), ("medi", 3), ("brevi", 2)])
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "linguette") {
            $0["linguette"] = linguette([("lunghi", 5), ("medi", 3), ("brevi", 0)])
        }
        // La soglia uno fuori dalla coda.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "linguette") {
            $0["linguette"] = linguette([("brevi", 1), ("medi", 3), ("lunghi", 5)])
        }
        // Due linguette con lo stesso identificatore.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "linguette") {
            $0["linguette"] = linguette([("lunghi", 5), ("lunghi", 3), ("brevi", 1)])
        }
        // Una sola linguetta, con la soglia uno, è coerente: contiene tutto.
        let una = try carica { $0["linguette"] = linguette([("brevi", 1)]) }
        XCTAssertEqual(una.voci(in: una.linguette[0]).count, una.voci.count)
        // Il campo mancante non ha un valore sottinteso.
        attendiRifiuto(chiave: "errore.dati.file_malformato") { $0.removeValue(forKey: "linguette") }
    }

    /// REGOLA G: il mantenimento con minimo zero è respinto (00 §13.6), e così la quota negativa.
    func test_incarico_31_il_mantenimento_con_minimo_zero_e_respinto() throws {
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mantenimento") {
            $0["mantenimento"] = ["quota_per_misura": 0.4, "quota_minima": 0]
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mantenimento") {
            $0["mantenimento"] = ["quota_per_misura": 0.4, "quota_minima": -1]
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mantenimento") {
            $0["mantenimento"] = ["quota_per_misura": -0.1, "quota_minima": 1]
        }
        attendiRifiuto(chiave: "errore.dati.file_malformato") { $0.removeValue(forKey: "mantenimento") }
        // La quota nulla col minimo uno è coerente: ogni reparto paga il minimo.
        let minima = try carica { $0["mantenimento"] = ["quota_per_misura": 0, "quota_minima": 1] }
        XCTAssertEqual(minima.mantenimento, ValoriMantenimento(quotaPerMisura: .zero, quotaMinima: 1))
    }

    // MARK: - Incarico 33: il regno avversario e le notizie

    /// La difficoltà generale (01 §14.1): la quota dell'entrata dell'avversario è positiva, e il campo
    /// non ha un valore sottinteso. La copia di fabbrica dichiara la parità.
    func test_incarico_33_la_quota_dell_entrata_avversaria_nulla_o_negativa_e_respinta() throws {
        XCTAssertEqual(try carica { _ in }.avversari.quotaEntrata, .uno, "di fabbrica la difficoltà è la parità")
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari") { $0["avversari"] = ["quota_entrata": 0] }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari") { $0["avversari"] = ["quota_entrata": -0.5] }
        attendiRifiuto(chiave: "errore.dati.file_malformato") { $0.removeValue(forKey: "avversari") }
        XCTAssertEqual(try carica { $0["avversari"] = ["quota_entrata": 0.5] }.avversari.quotaEntrata, Scalato(millesimi: 500))
    }

    /// I VALORI DEL PROGETTO D'INSIEME (incarico 37): la riserva del governo avversario e la sua quota, gli
    /// ufficiali dei fronti, le giornate di viaggio dalla patria, i nomi lasciati all'avversario. Di fabbrica
    /// si caricano; guasti, ciascuno è respinto con la propria voce.
    func test_incarico_37_la_riserva_gli_ufficiali_il_viaggio_e_i_nomi_dell_avversario_si_caricano_e_i_guasti_sono_respinti() throws {
        let fabbrica = try carica { _ in }
        XCTAssertEqual(fabbrica.avversari.quotaRiserva, Scalato(millesimi: 400), "quattro decimi di ciò che il regno ha in armi (RDA-274)")
        // Due formazioni (incarico 38): il corpo che attacca e la guardia che tiene il campo; trentasei atomi
        // in tutto, come quando era una sola.
        XCTAssertEqual(fabbrica.avversari.riservaIniziale.map { $0.composizione.reduce(0) { $0 + $1.atomi } }, [30, 6])
        XCTAssertEqual(fabbrica.avversari.ufficiali.map(\.fronte), ["guado", "istmo", "pianura_lunga", "selva", "capitale"],
                       "un ufficiale per territorio: i tre confini, l'interno, la capitale (incarico 38)")
        XCTAssertEqual(fabbrica.avversari.ufficiale(del: "guado"), "ardan")
        XCTAssertNil(fabbrica.avversari.ufficiale(del: "altrove"))
        XCTAssertEqual(fabbrica.giornateDiViaggio, 5)
        XCTAssertEqual(fabbrica.nomiPerLAvversario, 6)
        XCTAssertEqual(fabbrica.tettoDelleUnita, fabbrica.nomiDelleUnita.count - 6)
        func avversari(_ modifica: @escaping (inout [String: Any]) -> Void) -> (inout [String: Any]) -> Void {
            { copia in
                var a = copia["avversari"] as! [String: Any]
                modifica(&a)
                copia["avversari"] = a
            }
        }
        // La quota della riserva è una parte del tutto.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.quota_riserva", avversari { $0["quota_riserva"] = 1.5 })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.quota_riserva", avversari { $0["quota_riserva"] = -0.1 })
        // La riserva iniziale è fatta di formazioni coerenti: archetipi noti, sciami ammessi.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.riserva_iniziale", avversari {
            $0["riserva_iniziale"] = [["categoria": "armato", "composizione": [["archetipo": "ignoto", "atomi": 6]]]]
        })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.riserva_iniziale", avversari {
            $0["riserva_iniziale"] = [["categoria": "armato", "composizione": [["archetipo": "fanteria_leggera", "atomi": 18, "ripartizione": [5]]]]]
        })
        // Un ufficiale per fronte, di un fronte che esiste.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.ufficiali", avversari {
            $0["ufficiali"] = [["fronte": "altrove", "ufficiale": "ardan"]]
        })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.ufficiali", avversari {
            $0["ufficiali"] = [["fronte": "guado", "ufficiale": "ardan"], ["fronte": "guado", "ufficiale": "tisa"]]
        })
        // Il viaggio dura almeno una giornata.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "giornate_di_viaggio") { $0["giornate_di_viaggio"] = 0 }
        // I nomi lasciati all'avversario: non meno di quanti ne servono al fronte che ne chiede di più (due
        // formazioni non armate, un'armata, la riserva, le reclute dell'estate e dell'autunno), e non tanti
        // da togliere al regno i nomi delle formazioni con cui comincia.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "nomi_per_l_avversario") { $0["nomi_per_l_avversario"] = 5 }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "nomi_per_l_avversario") {
            $0["nomi_per_l_avversario"] = fabbrica.nomiDelleUnita.count - fabbrica.forzeIniziali.count + 1
        }
        XCTAssertEqual(try carica { $0["nomi_per_l_avversario"] = 7 }.nomiPerLAvversario, 7)
        XCTAssertNil(try carica { $0.removeValue(forKey: "nomi_per_l_avversario") }.tettoDelleUnita, "senza la voce, il tetto è la lista")
        // Un ufficiale che i valori del gioco non conoscono, quando il caricatore li riceve.
        XCTAssertThrowsError(try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                                        miglioramentiNoti: miglioramenti, assetti: assetti,
                                                        ufficialiNoti: ["ardan", "velko"])) {
            XCTAssertEqual(($0 as? ErroreDati)?.voce, "avversari.ufficiali")
        }
        XCTAssertNoThrow(try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                                    miglioramentiNoti: miglioramenti, assetti: assetti,
                                                    ufficialiNoti: ["ardan", "velko", "tisa", "odran", "sevra", "karsa",
                                                                    "dorva", "maruk", "ilven", "rasko", "ystra", "brannek",
                                                                    "ombrek", "tarsil", "ghevra", "noldis", "ursaka", "fedrak"]))
        // Anche l'ufficiale della riserva è uno di quelli che il gioco conosce (incarico 38).
        XCTAssertThrowsError(try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                                        miglioramentiNoti: miglioramenti, assetti: assetti,
                                                        ufficialiNoti: ["ardan", "velko", "tisa", "odran", "sevra"])) {
            XCTAssertEqual(($0 as? ErroreDati)?.voce, "avversari.ufficiale_della_riserva")
        }
    }

    // MARK: - Incarico 38: il mondo

    /// I VALORI DEL MONDO (progetto d'insieme §4, §5.2, §5.5; incarico 38): i territori col loro genere, da dove
    /// vi si arriva e la rendita; i fronti aperti insieme e lo scarto; la soglia del contrattacco e l'ufficiale
    /// della riserva; i tre livelli di difficoltà. Di fabbrica si caricano; guasti, ciascuno è respinto con la
    /// propria voce.
    func test_incarico_38_i_valori_del_mondo_si_caricano_e_i_guasti_sono_respinti() throws {
        let fabbrica = try carica { _ in }
        let mondo = try XCTUnwrap(fabbrica.mondo)
        XCTAssertEqual(mondo.frontiApertiMassimi, 3)
        XCTAssertEqual(mondo.scartoMassimoFraIFronti, 14, "due settimane (01 §5.6.9.1)")
        XCTAssertEqual(mondo.avvisoDelloScarto, 3, "il gioco avvisa tre giornate prima del blocco (01 §5.6.9.3)")
        XCTAssertEqual(fabbrica.fronti.map(\.identificatore), ["guado", "istmo", "pianura_lunga", "selva", "capitale"])
        XCTAssertEqual(fabbrica.fronti.map(\.genere), [.confine, .confine, .confine, .interno, .capitale])
        XCTAssertEqual(fabbrica.fronti.map { $0.accesso ?? [] }, [[], [], [], ["guado", "istmo", "pianura_lunga"], ["selva"]])
        XCTAssertEqual(fabbrica.fronti.map { $0.rendita?["denaro"] ?? 0 }, [45, 45, 45, 55, 90])
        XCTAssertEqual(fabbrica.premioCampagnaVinta, .zero, "con l'esito territoriale il premio della campagna vinta scompare")
        XCTAssertEqual(fabbrica.avversari.sogliaDelContrattacco, Scalato(millesimi: 250))
        XCTAssertEqual(fabbrica.avversari.ufficialeDellaRiserva, "karsa")
        XCTAssertEqual(fabbrica.difficolta.map(\.identificatore), ["facile", "media", "difficile"])
        XCTAssertEqual(fabbrica.difficoltaDiRiferimento, "media")
        XCTAssertEqual(fabbrica.quotaEntrata(alLivello: "facile"), Scalato(millesimi: 600))
        XCTAssertEqual(fabbrica.quotaEntrata(alLivello: "media"), .uno, "il livello di riferimento è la parità")
        XCTAssertEqual(fabbrica.quotaEntrata(alLivello: "difficile"), Scalato(millesimi: 1450))
        XCTAssertEqual(fabbrica.quotaEntrata(alLivello: nil), .uno, "senza livello vale la quota dei valori")

        func nelMondo(_ modifica: @escaping (inout [String: Any]) -> Void) -> (inout [String: Any]) -> Void {
            { copia in var m = copia["mondo"] as! [String: Any]; modifica(&m); copia["mondo"] = m }
        }
        func avversari(_ modifica: @escaping (inout [String: Any]) -> Void) -> (inout [String: Any]) -> Void {
            { copia in var a = copia["avversari"] as! [String: Any]; modifica(&a); copia["avversari"] = a }
        }
        func fronte(_ indice: Int, _ modifica: @escaping (inout [String: Any]) -> Void) -> (inout [String: Any]) -> Void {
            { copia in
                var fronti = copia["fronti"] as! [[String: Any]]
                modifica(&fronti[indice]); copia["fronti"] = fronti
            }
        }
        // I fronti aperti insieme sono almeno uno, e lo scarto almeno una giornata.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mondo.fronti_aperti_massimi", nelMondo { $0["fronti_aperti_massimi"] = 0 })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mondo.scarto_massimo_fra_i_fronti", nelMondo { $0["scarto_massimo_fra_i_fronti"] = 0 })
        // L'avviso precede il blocco di almeno una giornata, e non lo eguaglia.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mondo.avviso_dello_scarto", nelMondo { $0["avviso_dello_scarto"] = 0 })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mondo.avviso_dello_scarto", nelMondo { $0["avviso_dello_scarto"] = 14 })
        XCTAssertNil(try carica(nelMondo { $0.removeValue(forKey: "avviso_dello_scarto") }).mondo?.avvisoDelloScarto)
        // Ogni territorio ha una rendita per tutte e cinque le risorse, mai negativa, e un accesso fatto di
        // territori che esistono, diversi da lui e non ripetuti.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.rendita", fronte(0) { $0.removeValue(forKey: "rendita") })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.rendita", fronte(1) { $0["rendita"] = ["denaro": 45] })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.rendita", fronte(1) {
            $0["rendita"] = ["denaro": -1, "uomini": 5, "metalli": 7, "materiale": 7, "animali": 3]
        })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.accesso", fronte(3) { $0["accesso"] = ["altrove"] })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.accesso", fronte(3) { $0["accesso"] = ["selva"] })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.accesso", fronte(3) { $0["accesso"] = ["guado", "guado"] })
        // Il genere e l'accesso dicono la stessa cosa: un confine non ha accesso, e chi non è un confine ne ha uno.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.genere", fronte(0) { $0["accesso"] = ["istmo"] })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.genere", fronte(3) { $0.removeValue(forKey: "accesso") })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.genere", fronte(3) { $0.removeValue(forKey: "genere") })
        // A ogni territorio si arriva: due territori che si danno accesso l'un l'altro, e nessun confine verso di loro.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.accesso") { copia in
            var fronti = copia["fronti"] as! [[String: Any]]
            fronti[3]["accesso"] = ["capitale"]
            copia["fronti"] = fronti
        }
        // La capitale è una, e c'è.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.capitale", fronte(4) { $0["genere"] = "interno" })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "fronti.capitale", fronte(3) { $0["genere"] = "capitale" })
        // Col mondo la campagna vinta non ha premio: lo dà il territorio.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "premio_campagna_vinta") { $0["premio_campagna_vinta"] = 0.5 }
        // La soglia del contrattacco è una parte del tutto; chi contrattacca ha una riserva, un ufficiale che la
        // comanda, il mondo e le giornate di viaggio. Senza la soglia il regno avversario non contrattacca.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.soglia_del_contrattacco", avversari { $0["soglia_del_contrattacco"] = 1.5 })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.soglia_del_contrattacco", avversari { $0["soglia_del_contrattacco"] = -0.1 })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.soglia_del_contrattacco", avversari { $0.removeValue(forKey: "ufficiale_della_riserva") })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.soglia_del_contrattacco", avversari { $0.removeValue(forKey: "quota_riserva") })
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "avversari.soglia_del_contrattacco") { $0.removeValue(forKey: "giornate_di_viaggio") }
        XCTAssertNil(try carica(avversari { $0.removeValue(forKey: "soglia_del_contrattacco") }).avversari.sogliaDelContrattacco)
        // I livelli di difficoltà: nomi distinti, quote positive, e quello di riferimento è uno di loro e vale uno.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "difficolta") {
            $0["difficolta"] = [["identificatore": "media", "quota_entrata": 1], ["identificatore": "media", "quota_entrata": 1.2]]
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "difficolta") {
            $0["difficolta"] = [["identificatore": "media", "quota_entrata": 1], ["identificatore": "nulla", "quota_entrata": 0]]
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "difficolta_di_riferimento") { $0["difficolta_di_riferimento"] = "altra" }
        // Il livello di riferimento c'è se e solo se ci sono i livelli.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "difficolta_di_riferimento") { $0.removeValue(forKey: "difficolta") }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "difficolta_di_riferimento") { $0.removeValue(forKey: "difficolta_di_riferimento") }
        // SENZA IL MONDO nessun fronte porta le voci del territorio: sarebbero valori che nessuna regola legge.
        func senzaIlMondo(_ copia: inout [String: Any], coiTerritori: Bool) {
            copia.removeValue(forKey: "mondo")
            copia.removeValue(forKey: "altri_regni") // senza il mondo non c'è un regno dopo il primo (incarico 42)
            copia.removeValue(forKey: "patria") // né chi marci sulla patria (incarico 43)
            var a = copia["avversari"] as! [String: Any]
            a.removeValue(forKey: "soglia_del_contrattacco")
            copia["avversari"] = a
            guard !coiTerritori else { return }
            copia["fronti"] = (copia["fronti"] as! [[String: Any]]).map { fronte in
                var nudo = fronte
                for chiave in ["genere", "accesso", "rendita"] { nudo.removeValue(forKey: chiave) }
                return nudo
            }
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "mondo") { senzaIlMondo(&$0, coiTerritori: true) }
        // E allora il regno si carica com'era: una campagna per anno, nessun territorio che cambia padrone.
        let senza = try carica { senzaIlMondo(&$0, coiTerritori: false) }
        XCTAssertNil(senza.mondo)
        XCTAssertTrue(senza.fronti.allSatisfy { $0.genere == nil && $0.rendita == nil })
    }

    /// UNA NOTIZIA NON PUÒ ESSERE CERTA (01 §5.9.1.7): un livello col passo minore di due dichiarerebbe
    /// un numero solo, e il caricatore lo rifiuta col proprio errore. Gli altri guasti dei livelli —
    /// nessuno, il fondo che non comincia da zero, soglie non crescenti, passi che si allargano, una
    /// grandezza che si smette di dichiarare — sono incoerenze dei valori.
    func test_incarico_33_i_livelli_delle_notizie_certi_o_incoerenti_sono_respinti() throws {
        func notizie(_ livelli: [[String: Any]], _ modifica: @escaping (inout [String: Any]) -> Void = { _ in }) -> (inout [String: Any]) -> Void {
            { valori in
                var n = valori["notizie"] as! [String: Any]
                n["livelli"] = livelli
                modifica(&n)
                valori["notizie"] = n
            }
        }
        let fabbrica = try carica { _ in }.notizie
        XCTAssertEqual(fabbrica.livelli.map(\.passoMisura), [16, 12, 8, 6, 4])
        XCTAssertEqual(fabbrica.livelli.map(\.passoUnita), [nil, nil, 3, 2, 2])
        XCTAssertEqual(fabbrica.livelli.map(\.puntiMinimi), [0, 2, 4, 6, 9])
        // Certa: il passo uno, degli atomi o delle formazioni.
        attendiRifiuto(chiave: "errore.dati.notizia_certa", voce: "notizie.livelli",
                       notizie([["punti_minimi": 0, "passo_misura": 16], ["punti_minimi": 3, "passo_misura": 1]]))
        attendiRifiuto(chiave: "errore.dati.notizia_certa", voce: "notizie.livelli",
                       notizie([["punti_minimi": 0, "passo_misura": 16, "passo_unita": 1]]))
        attendiRifiuto(chiave: "errore.dati.notizia_certa", voce: "notizie.livelli",
                       notizie([["punti_minimi": 0, "passo_misura": 0]]))
        // Nessun livello; il fondo che non vale da zero punti; soglie non crescenti.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "notizie.livelli", notizie([]))
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "notizie.livelli",
                       notizie([["punti_minimi": 1, "passo_misura": 16]]))
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "notizie.livelli",
                       notizie([["punti_minimi": 0, "passo_misura": 16], ["punti_minimi": 0, "passo_misura": 8]]))
        // Un livello più alto con un passo più largo, o che smette di dichiarare le formazioni.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "notizie.livelli",
                       notizie([["punti_minimi": 0, "passo_misura": 8], ["punti_minimi": 2, "passo_misura": 16]]))
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "notizie.livelli",
                       notizie([["punti_minimi": 0, "passo_misura": 8, "passo_unita": 2], ["punti_minimi": 2, "passo_misura": 8]]))
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "notizie.livelli",
                       notizie([["punti_minimi": 0, "passo_misura": 8, "passo_unita": 2],
                                          ["punti_minimi": 2, "passo_misura": 8, "passo_unita": 3]]))
        // Un peso negativo.
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "notizie.punti",
                       notizie([["punti_minimi": 0, "passo_misura": 16]]) { $0["punti_per_torre"] = -1 })
        // Il campo mancante non ha un valore sottinteso.
        attendiRifiuto(chiave: "errore.dati.file_malformato") { $0.removeValue(forKey: "notizie") }
        // Un solo livello, col passo minimo, è coerente: le notizie hanno tutte la stessa precisione.
        let uno = try carica(notizie([["punti_minimi": 0, "passo_misura": 2]]))
        XCTAssertEqual(uno.notizie.livello(per: 99), 1)
    }

    /// La lista chiusa dei nomi (01 §5.6.0.4): mancante, malformata, con ripetizioni o più corta
    /// delle formazioni con cui il regno comincia, è dichiarata col nome del proprio file.
    func test_incarico_31_la_lista_dei_nomi_mancante_o_incoerente_e_respinta() throws {
        attendiRifiuto(chiave: "errore.dati.file_mancante", fileAtteso: CaricatoreRegno.fileDeiNomi, nomi: .assente) { _ in }
        attendiRifiuto(chiave: "errore.dati.file_malformato", fileAtteso: CaricatoreRegno.fileDeiNomi,
                       nomi: .scritto("non json")) { _ in }
        attendiRifiuto(chiave: "errore.dati.nomi_gruppi_incoerenti", fileAtteso: CaricatoreRegno.fileDeiNomi,
                       nomi: .scritto(#"{ "chiavi": ["corvo", "lupo", "falco", "orso", "cervo", "corvo"] }"#)) { _ in }
        // Cinque formazioni iniziali e quattro nomi: una nascerebbe senza nome.
        attendiRifiuto(chiave: "errore.dati.nomi_gruppi_incoerenti", fileAtteso: CaricatoreRegno.fileDeiNomi,
                       nomi: .scritto(#"{ "chiavi": ["corvo", "lupo", "falco", "orso"] }"#)) { _ in }
        // Cinque nomi bastano alle cinque formazioni con cui il regno comincia, dove i valori non ne lasciano
        // all'avversario; con i sei che gli lasciano i valori di fabbrica (incarico 37) ne servono undici.
        let cinque = #"{ "chiavi": ["corvo", "lupo", "falco", "orso", "cervo"] }"#
        let giusti = try carica(nomi: .scritto(cinque)) { $0.removeValue(forKey: "nomi_per_l_avversario") }
        XCTAssertEqual(giusti.nomiDelleUnita, ["corvo", "lupo", "falco", "orso", "cervo"])
        XCTAssertNil(giusti.tettoDelleUnita)
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "nomi_per_l_avversario", nomi: .scritto(cinque)) { _ in }
        let undici = #"{ "chiavi": ["corvo", "lupo", "falco", "orso", "cervo", "lince", "aquila", "volpe", "gufo", "tasso", "lontra"] }"#
        XCTAssertEqual(try carica(nomi: .scritto(undici)) { _ in }.tettoDelleUnita, 5)
    }

    // MARK: - Incarico 31: `miglioramenti.json`

    private func copiaDeiValoriCon(miglioramenti contenuto: String?) throws -> URL {
        let copia = FileManager.default.temporaryDirectory
            .appendingPathComponent("valori-miglioramenti-\(UUID().uuidString)")
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        let url = copia.appendingPathComponent("miglioramenti.json")
        if let contenuto {
            try contenuto.write(to: url, atomically: true, encoding: .utf8)
        } else {
            try FileManager.default.removeItem(at: url)
        }
        return copia
    }

    func test_incarico_31_i_miglioramenti_di_fabbrica_si_caricano_e_non_peggiorano() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(Set(valori.miglioramenti.keys), ["addestramento_mirato"])
        for (chiave, miglioramento) in valori.miglioramenti {
            XCTAssertEqual(miglioramento.identificatore, chiave)
            XCTAssertGreaterThanOrEqual(miglioramento.capacitaOffensiva, .uno, "un miglioramento non peggiora")
        }
        XCTAssertGreaterThan(try XCTUnwrap(valori.miglioramenti["addestramento_mirato"]).capacitaOffensiva, .uno,
                             "l'addestramento mirato accresce davvero la capacità offensiva")
        // Ogni miglioramento che il regno dà o mantiene è definito qui.
        let regno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: archetipi,
                                               miglioramentiNoti: Set(valori.miglioramenti.keys),
            assetti: valori.assetti)
        for voce in regno.voci {
            switch voce.effetto.specie {
            case .migliora(let chiave), .mantiene(let chiave): XCTAssertNotNil(valori.miglioramenti[chiave])
            case .recluta, .acquisisce, .costruisce: break
            }
        }
    }

    /// REGOLA G: `miglioramenti.json` con un coefficiente sotto uno è respinto.
    func test_incarico_31_un_coefficiente_di_miglioramento_sotto_uno_e_respinto() throws {
        for coefficiente in ["0.999", "0.5", "0", "-1"] {
            let copia = try copiaDeiValoriCon(
                miglioramenti: #"[ {"identificatore":"addestramento_mirato","capacita_offensiva":\#(coefficiente)} ]"#)
            XCTAssertThrowsError(try CaricatoreValori.carica(da: copia), "coefficiente \(coefficiente)") { errore in
                let dati = errore as? ErroreDati
                XCTAssertEqual(dati?.chiave, "errore.dati.miglioramento_incoerente")
                XCTAssertEqual(dati?.file, "miglioramenti.json")
                XCTAssertEqual(dati?.voce, "addestramento_mirato")
            }
        }
        // Il coefficiente uno è il bordo ammesso: non accresce, ma non peggiora.
        let neutro = try CaricatoreValori.carica(da: try copiaDeiValoriCon(
            miglioramenti: #"[ {"identificatore":"addestramento_mirato","capacita_offensiva":1} ]"#))
        XCTAssertEqual(neutro.miglioramenti["addestramento_mirato"]?.capacitaOffensiva, .uno)
        XCTAssertTrue(neutro.modificatiLocalmente, "il file cambiato dà la versione locale derivata (RDA-45)")
    }

    func test_incarico_31_miglioramenti_duplicati_malformati_o_mancanti_sono_respinti() throws {
        let duplicati = try copiaDeiValoriCon(miglioramenti: """
        [ {"identificatore":"addestramento_mirato","capacita_offensiva":1.2},
          {"identificatore":"addestramento_mirato","capacita_offensiva":1.5} ]
        """)
        XCTAssertThrowsError(try CaricatoreValori.carica(da: duplicati)) { errore in
            XCTAssertEqual((errore as? ErroreDati)?.chiave, "errore.dati.identificatore_duplicato")
            XCTAssertEqual((errore as? ErroreDati)?.file, "miglioramenti.json")
        }
        let malformato = try copiaDeiValoriCon(miglioramenti: #"[ {"identificatore":"addestramento_mirato"} ]"#)
        XCTAssertThrowsError(try CaricatoreValori.carica(da: malformato)) { errore in
            XCTAssertEqual((errore as? ErroreDati)?.chiave, "errore.dati.file_malformato")
            XCTAssertEqual((errore as? ErroreDati)?.file, "miglioramenti.json")
        }
        let mancante = try copiaDeiValoriCon(miglioramenti: nil)
        XCTAssertThrowsError(try CaricatoreValori.carica(da: mancante)) { errore in
            XCTAssertEqual((errore as? ErroreDati)?.chiave, "errore.dati.file_mancante")
            XCTAssertEqual((errore as? ErroreDati)?.file, "miglioramenti.json")
        }
    }

    /// REGOLA H, la versione: la 0.14.0 — quella della build 31 — sta fra le compatibili, perché le
    /// battaglie e le campagne salvate con quella si riaprano. La versione corrente la pretende
    /// `SalvataggiBuild32Test` (incarico 32).
    func test_incarico_31_la_versione_0_14_0_e_fra_le_compatibili() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(valori.versioneEffettiva, valori.versione, "la fabbrica coincide con le proprie impronte")
        XCTAssertTrue(valori.versioniCompatibili.contains("0.14.0"))
        XCTAssertFalse(valori.versioniCompatibili.contains(valori.versione),
                       "la versione corrente non si dichiara compatibile con sé stessa")
    }

    // MARK: - Gli assetti (incarico 33)

    /// Modifica la voce di una leva, per identificatore.
    private func conLaLeva(_ identificatore: String, atomi: Int) -> (inout [String: Any]) -> Void {
        { regno in
            var voci = regno["voci"] as! [[String: Any]]
            for i in voci.indices where voci[i]["identificatore"] as? String == identificatore {
                var effetto = voci[i]["effetto"] as! [String: Any]
                effetto["atomi"] = atomi
                voci[i]["effetto"] = effetto
            }
            regno["voci"] = voci
        }
    }

    /// Modifica il primo reparto della terza formazione iniziale: i ventiquattro fanti pesanti.
    private func conIPesanti(_ modifica: @escaping (inout [String: Any]) -> Void) -> (inout [String: Any]) -> Void {
        { regno in
            var forze = regno["forze_iniziali"] as! [[String: Any]]
            var composizione = forze[2]["composizione"] as! [[String: Any]]
            modifica(&composizione[0])
            forze[2]["composizione"] = composizione
            regno["forze_iniziali"] = forze
        }
    }

    /// SI RECLUTA PER ASSETTI (01 §4.7, §4.12): le leve di fabbrica danno ciascuna uno sciame di un assetto
    /// del proprio archetipo, e una leva la cui misura non è un assetto è rifiutata.
    func test_incarico_33_la_misura_di_una_leva_e_un_assetto_del_suo_archetipo() throws {
        let valori = try carica { _ in }
        for voce in valori.voci {
            guard case .reclutaReparto(let archetipo, let atomi) = voce.effetto else { continue }
            XCTAssertTrue(assetti.ammette(atomi, per: archetipo), voce.identificatore)
        }
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "leva_fanteria_leggera",
                       conLaLeva("leva_fanteria_leggera", atomi: 7))
        attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "leva_fanteria_pesante",
                       conLaLeva("leva_fanteria_pesante", atomi: 24))
        XCTAssertNoThrow(try carica(conLaLeva("leva_fanteria_pesante", atomi: 12)), "dodici è un assetto dei fanti pesanti")
    }

    /// Le forze con cui il regno comincia sono organizzate in patria (01 §4.1.1): la ripartizione dichiarata
    /// dev'essere ammessa dagli assetti, e ogni sua forma guasta è rifiutata.
    func test_incarico_33_la_ripartizione_delle_forze_iniziali_e_ammessa_dagli_assetti() throws {
        let valori = try carica { _ in }
        XCTAssertEqual(valori.forzeIniziali.map { $0.composizione.map(\.ripartizione) },
                       [[[6]], [[18], [8]], [[12, 12], [6, 6]], [nil], [nil]])
        for guasta: [Int] in [[24], [16, 12], [12, 8], [12], []] {
            attendiRifiuto(chiave: "errore.dati.regno_incoerente", voce: "forze_iniziali",
                           conIPesanti { $0["ripartizione"] = guasta })
        }
        XCTAssertNoThrow(try carica(conIPesanti { $0["ripartizione"] = [16, 8] }))
        XCTAssertNoThrow(try carica(conIPesanti { $0.removeValue(forKey: "ripartizione") }),
                         "senza ripartizione il reparto si raggruppa da sé")
    }

    /// Le chiavi di testo dei rifiuti nuovi esistono nella fabbrica dei testi (05 §7.8).
    func test_incarico_31_i_rifiuti_nuovi_hanno_la_propria_chiave_di_testo() throws {
        let testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        for chiave in ["errore.dati.regno_incoerente", "errore.dati.miglioramento_incoerente",
                       "errore.dati.nomi_gruppi_incoerenti", "errore.dati.identificatore_duplicato",
                       "errore.dati.file_mancante", "errore.dati.file_malformato"] {
            XCTAssertTrue(testi.esiste(chiave), "chiave mancante nei testi di fabbrica: \(chiave)")
        }
    }
}
