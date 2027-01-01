import XCTest
import Motore
import Dati
import Contenuti

/// I FRONTI DEL REGNO, rifatti sul regno vero (incarico 36; 01 §5.2.1.1, §5.6.9, §5.9.1.8.1; RDA-163;
/// S32a). Tre cose, ciascuna con il cancello che la rifiuta sbagliata: ogni fronte ha una mappa propria,
/// che nessuno scenario di prova usa; all'apertura di una campagna ciascuna parte sta nella propria metà
/// della mappa, per quante formazioni abbia; la casella di ogni formazione la dà una regola sola per le
/// due parti, e sul quartier generale comincia la formazione armata più numerosa. Che le mappe siano
/// equilibrate lo misura lo specchio (`BilanciamentoTest`).
final class FrontiDelRegnoTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    private func carica(da cartella: URL) throws -> ValoriRegno {
        try CaricatoreRegno.carica(da: cartella, archetipiNoti: Set(valori.archetipi.keys),
                                   miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti,
                                   mappeNote: Set(valoriCampagna.mappe.keys))
    }

    private func mappa(_ identificatore: IdentificatoreDati) throws -> MappaCampagna {
        let definizione = try XCTUnwrap(valoriCampagna.mappe[identificatore], identificatore)
        return MappaCampagna(definizione: definizione,
                             formato: try XCTUnwrap(valoriCampagna.formatiMappa[definizione.formato]))
    }

    // MARK: - Gli scenari del gioco e quelli delle prove stanno separati

    func test_incarico_36_ogni_fronte_ha_una_mappa_propria_che_nessuno_scenario_di_prova_usa() throws {
        let dati = try Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent("scenari-campagna.json"))
        let diProva = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        let mappeDiProva = Set(diProva.values.map(\.mappa))
        XCTAssertFalse(mappeDiProva.isEmpty)
        let mappeDeiFronti = valoriRegno.tuttiICampi.map(\.mappa)
        XCTAssertEqual(Set(mappeDeiFronti).count, mappeDeiFronti.count, "una mappa per fronte, e nessuna in comune")
        for fronte in valoriRegno.tuttiICampi {
            XCTAssertNotNil(valoriCampagna.mappe[fronte.mappa], "\(fronte.identificatore): la mappa esiste")
            XCTAssertFalse(mappeDiProva.contains(fronte.mappa),
                           "\(fronte.identificatore): la mappa di un fronte non è quella di una campagna di prova")
        }
        // Il regno del gioco nasce dai soli valori del regno: nessuno gli passa gli scenari di prova.
        let basi = MotoreRegno.basiDeiFronti(di: valoriRegno)
        XCTAssertEqual(Set(basi.keys), Set(valoriRegno.tuttiICampi.map(\.identificatore)))
        XCTAssertTrue(basi.values.allSatisfy { $0.gruppiGiocatore.isEmpty && $0.gruppiAvversario.isEmpty })
        XCTAssertEqual(try motore.statoIniziale().regnoAvversario?.regno.forze.formazioni.count,
                       valoriRegno.avversari.forzeIniziali.count + valoriRegno.avversari.riservaIniziale.count,
                       "le forze con cui il regno avversario comincia sono quelle che i valori dichiarano: i presidi e la riserva")
    }

    // MARK: - All'apertura ciascuno sta nella propria metà

    /// CHE LE MAPPE DEI FRONTI SIANO EQUILIBRATE — nessuna vinta o persa in partenza, e non per questo
    /// simili fra loro né simmetriche (precisazione del titolare del 27 dicembre 2026) — lo misura lo
    /// specchio, che gioca: il cancello è `BilanciamentoTest.test_nessun_fronte_e_vinto_o_perso_in_partenza`.
    /// Qui sta ciò che della geografia si può dire senza giocare: la metà di ciascuno.
    func test_incarico_36_la_meta_di_ciascuna_parte_sono_le_righe_dalla_parte_del_suo_quartier_generale() throws {
        for fronte in valoriRegno.fronti {
            let mappa = try mappa(fronte.mappa)
            let righe = mappa.griglia.righe
            XCTAssertEqual(righe % 2, 0, "\(fronte.identificatore): i formati hanno righe pari, e la linea di mezzo corre fra due righe")
            for casella in mappa.griglia.tutteLeCaselle {
                XCTAssertEqual(mappa.nellaMeta(di: .avversario, casella), casella.riga <= righe / 2, "\(casella)")
                XCTAssertEqual(mappa.nellaMeta(di: .giocatore, casella), casella.riga > righe / 2, "\(casella)")
            }
            XCTAssertTrue(mappa.nellaMeta(di: .giocatore, mappa.quartierGeneraleGiocatore))
            XCTAssertTrue(mappa.nellaMeta(di: .avversario, mappa.quartierGeneraleAvversario))
        }
    }

    /// Il caso che il motore delle corse ha trovato al decimo anno sul guado, quando era quattro per quattro
    /// (incarico 36): un regno cresciuto apriva la campagna con propri gruppi nella metà avversaria, fin sul
    /// quartier generale. Ora nessuna delle due parti comincia oltre la linea di mezzo, per quante
    /// formazioni abbia: le armate che non hanno una casella confluiscono, e gli atomi restano tutti.
    func test_incarico_36_un_regno_cresciuto_apre_la_campagna_nella_propria_meta() throws {
        let nomi = valoriRegno.nomiDelleUnita, interni = ForzeDelRegno.nomiInterni(40)
        func armate(_ quante: Int, _ nome: (Int) -> IdentificatoreDati) -> ForzeDelRegno {
            ForzeDelRegno.sciami(formazioni: (0..<quante).map {
                FormazioneDelRegno(nome: nome($0), categoria: .armato,
                                   composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6 + $0)])
            }, prossimoNome: quante)
        }
        // Una parte per volta ha venti formazioni e l'altra una: così i nomi dei gruppi bastano, e a decidere
        // quanti gruppi cominciano sono le caselle. Sull'istmo, sei per sei, la quattordicesima casella più
        // vicina al quartier generale è oltre la linea di mezzo: senza la regola della propria metà un gruppo
        // comincerebbe lì (mutazione vista fallire, `cancelli-visti-fallire/apertura-oltre-la-propria-meta.txt`).
        let casi: [(String, ForzeDelRegno, ForzeDelRegno)] = [
            ("tante al giocatore", armate(20) { nomi[$0] }, armate(1) { interni[$0] }),
            ("tante all'avversario", armate(1) { nomi[$0] }, armate(20) { interni[$0] }),
        ]
        var oltreLeCaselle = 0
        for fronte in valoriRegno.fronti {
            let mappa = try mappa(fronte.mappa)
            for (caso, mie, sue) in casi {
                let scenario = try PonteRegnoCampagna.scenario(
                    delFronte: MotoreRegno.base(del: fronte), forze: mie, avversarie: sue,
                    calendario: CalendarioDiCampagna(anno: 9, giornatePerStagione: valoriRegno.giornatePerStagione),
                    valori: valoriCampagna)
                XCTAssertTrue(scenario.gruppiGiocatore.allSatisfy { mappa.nellaMeta(di: .giocatore, $0.casella) },
                              "\(fronte.identificatore), \(caso): un gruppo del giocatore comincia oltre la linea di mezzo")
                XCTAssertTrue(scenario.gruppiAvversario.allSatisfy { mappa.nellaMeta(di: .avversario, $0.casella) },
                              "\(fronte.identificatore), \(caso): un gruppo avversario comincia oltre la linea di mezzo")
                func atomi(_ gruppi: [ScenarioCampagna.GruppoIniziale]) -> Int {
                    gruppi.reduce(0) { $0 + $1.composizione.reduce(0) { $0 + $1.atomi } }
                }
                XCTAssertEqual(atomi(scenario.gruppiGiocatore), mie.formazioni.reduce(0) { $0 + $1.atomiTotali },
                               "\(fronte.identificatore), \(caso): le formazioni confluiscono, gli atomi no")
                XCTAssertEqual(atomi(scenario.gruppiAvversario), sue.formazioni.reduce(0) { $0 + $1.atomiTotali },
                               "\(fronte.identificatore), \(caso)")
                let metaDelGiocatore = mappa.griglia.tutteLeCaselle.filter { mappa.nellaMeta(di: .giocatore, $0) }.count
                if scenario.gruppiGiocatore.count == metaDelGiocatore || scenario.gruppiAvversario.count == metaDelGiocatore {
                    oltreLeCaselle += 1
                }
                XCTAssertNoThrow(try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                           archetipiNoti: Set(valori.archetipi.keys)), fronte.identificatore)
            }
        }
        XCTAssertGreaterThan(oltreLeCaselle, 0, "in nessun caso le formazioni erano più delle caselle della propria metà: la prova non prova nulla")
    }

    // MARK: - La regola d'apertura (01 §5.2.1.1; S32a)

    private func formazione(_ nome: String, _ categoria: CategoriaFormazione, _ atomi: Int) -> FormazioneDelRegno {
        FormazioneDelRegno(nome: nome, categoria: categoria,
                           composizione: [Reparto(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    func test_01_5_2_1_1_la_prima_casella_va_alla_formazione_armata_piu_numerosa() {
        let caselle = (1...6).map { Cella(riga: 1, colonna: $0) }
        let esploratori = formazione("a", .ricognizione(competenza: 5), 3)
        let carri = formazione("b", .nonArmata(carico: 4, sogliaProtezione: 2), 40)
        let piccola = formazione("c", .armato, 6), grande = formazione("d", .armato, 18), pari = formazione("e", .armato, 18)
        // La ricognizione e le non armate non contano, per quanti atomi abbiano; a parità vale l'ordine.
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([esploratori, carri, piccola, grande, pari], caselle: caselle),
                       [caselle[1], caselle[2], caselle[3], caselle[0], caselle[4]])
        // Chi è già la prima non sposta nessuno.
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([grande, piccola, esploratori], caselle: caselle),
                       [caselle[0], caselle[1], caselle[2]])
        // Senza formazioni armate l'ordine resta com'è; chi non ha una casella resta senza.
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([esploratori, carri], caselle: [caselle[0]]), [caselle[0], nil])
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([], caselle: caselle), [])
    }

    func test_S32a_su_ogni_fronte_i_due_quartieri_generali_cominciano_con_la_formazione_armata_piu_numerosa() throws {
        var stato = try motore.statoIniziale()
        // Il caso che apriva il quartier generale scoperto: la formazione armata originaria di un fronte è
        // caduta, e il regno avversario ne ha reclutata un'altra, che nell'elenco viene dopo la ricognizione.
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let caduta = try XCTUnwrap(avversario.forze(sul: "guado").formazioni.first { $0.categoria.eArmata })
        var formazioni = avversario.regno.forze.formazioni.filter { $0.nome != caduta.nome }
        formazioni.append(FormazioneDelRegno(nome: "unita_300", categoria: .armato,
                                             composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6, leva: 1)]))
        formazioni.append(FormazioneDelRegno(nome: "unita_301", categoria: .armato,
                                             composizione: [Reparto(archetipo: "fanteria_pesante", atomi: 8, leva: 1)]))
        avversario.regno.forze = .sciami(formazioni: formazioni, prossimoNome: 0)
        avversario.presidi[caduta.nome] = nil
        avversario.presidi["unita_300"] = "guado"
        avversario.presidi["unita_301"] = "guado"
        stato.regnoAvversario = avversario
        XCTAssertFalse(avversario.forze(sul: "guado").formazioni[0].categoria.eArmata,
                       "la prima formazione del presidio non è armata: è il caso di S32a")

        for fronte in valoriRegno.fronti {
            let scenario = try PonteRegnoCampagna.scenario(
                delFronte: MotoreRegno.base(del: fronte), forze: stato.forze,
                avversarie: try XCTUnwrap(stato.regnoAvversario).forze(sul: fronte.identificatore),
                calendario: CalendarioDiCampagna(anno: 2, giornatePerStagione: valoriRegno.giornatePerStagione),
                valori: valoriCampagna)
            let campagna = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                     archetipiNoti: Set(valori.archetipi.keys))
            for parte in [Parte.giocatore, .avversario] {
                let armate = campagna.gruppi(di: parte).filter { $0.categoria.eArmata }
                let massimo = try XCTUnwrap(armate.map { $0.composizione.reduce(0) { $0 + $1.atomi } }.max())
                let sulQuartierGenerale = try XCTUnwrap(
                    campagna.occupante(di: campagna.mappa.quartierGenerale(di: parte), parte: parte),
                    "\(fronte.identificatore), \(parte): il quartier generale comincia senza nessuno")
                XCTAssertTrue(sulQuartierGenerale.categoria.eArmata,
                              "\(fronte.identificatore), \(parte): sul quartier generale comincia una formazione che non lo difende")
                XCTAssertEqual(sulQuartierGenerale.composizione.reduce(0) { $0 + $1.atomi }, massimo,
                               "\(fronte.identificatore), \(parte): non è la formazione armata più numerosa")
            }
            // L'ordine dei gruppi, e quindi dei loro identificatori, resta quello in cui il regno li conserva.
            XCTAssertEqual(scenario.gruppiGiocatore.compactMap(\.nome), stato.forze.formazioni.map(\.nome))
            // Ciascuno ha la propria casella, e nessuno nasce accanto al quartier generale dell'altro.
            let tutte = scenario.gruppiGiocatore.map(\.casella) + scenario.gruppiAvversario.map(\.casella)
            XCTAssertEqual(Set(tutte).count, tutte.count, fronte.identificatore)
        }
    }

    // MARK: - Il caricatore rifiuta i fronti e i presidi sbagliati

    /// Una copia dei valori di fabbrica con `regno.json` alterato.
    private func valoriAlterati(_ altera: (inout [String: Any]) -> Void) throws -> URL {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("fronti-36-\(UUID().uuidString)")
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: cartella)
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        let file = cartella.appendingPathComponent("regno.json")
        var regno = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        altera(&regno)
        try JSONSerialization.data(withJSONObject: regno).write(to: file)
        return cartella
    }

    private func rifiutato(_ voce: String, _ altera: (inout [String: Any]) -> Void,
                           file: StaticString = #filePath, line: UInt = #line) throws {
        let cartella = try valoriAlterati(altera)
        XCTAssertThrowsError(try carica(da: cartella), file: file, line: line) {
            let errore = $0 as? ErroreDati
            XCTAssertEqual(errore?.chiave, "errore.dati.regno_incoerente", file: file, line: line)
            XCTAssertEqual(errore?.voce, voce, file: file, line: line)
        }
    }

    func test_incarico_36_il_caricatore_rifiuta_i_fronti_e_i_presidi_incoerenti() throws {
        XCTAssertNoThrow(try carica(da: try valoriAlterati { _ in }), "la copia non alterata si carica")
        // Due fronti con la stessa mappa: ogni fronte ha la propria.
        try rifiutato("fronti") { regno in
            var fronti = regno["fronti"] as! [[String: Any]]
            fronti[1]["mappa"] = fronti[0]["mappa"]
            regno["fronti"] = fronti
        }
        // Una mappa che non esiste.
        try rifiutato("mappa_che_non_esiste") { regno in
            var fronti = regno["fronti"] as! [[String: Any]]
            fronti[0]["mappa"] = "mappa_che_non_esiste"
            regno["fronti"] = fronti
        }
        // Un presidio su un fronte che non esiste.
        try rifiutato("avversari.forze_iniziali") { regno in
            var avversari = regno["avversari"] as! [String: Any]
            var forze = avversari["forze_iniziali"] as! [[String: Any]]
            forze[0]["fronte"] = "fronte_che_non_esiste"
            avversari["forze_iniziali"] = forze
            regno["avversari"] = avversari
        }
        // Un fronte senza una formazione armata. SENZA IL MONDO la campagna non vi si potrebbe aprire, e il
        // caricatore lo rifiuta com'era. COL MONDO (incarico 38) la ragione è caduta: il territorio che nessuno
        // difende si prende senza campagna (progetto d'insieme §4.4.1), i valori si caricano, e il regno che ne
        // nasce lo fa.
        func senzaArmatiSullIstmo(_ regno: inout [String: Any]) {
            var avversari = regno["avversari"] as! [String: Any]
            var forze = avversari["forze_iniziali"] as! [[String: Any]]
            forze.removeAll { ($0["fronte"] as? String) == "istmo" && ($0["categoria"] as? String) == "armato" }
            avversari["forze_iniziali"] = forze
            regno["avversari"] = avversari
        }
        func senzaIlMondo(_ regno: inout [String: Any]) {
            regno.removeValue(forKey: "mondo")
            regno.removeValue(forKey: "altri_regni") // senza il mondo non c'è un regno dopo il primo (incarico 42)
            regno.removeValue(forKey: "patria") // né chi marci sulla patria (incarico 43)
            var avversari = regno["avversari"] as! [String: Any]
            avversari.removeValue(forKey: "soglia_del_contrattacco")
            regno["avversari"] = avversari
            regno["fronti"] = (regno["fronti"] as! [[String: Any]]).map { fronte in
                var nudo = fronte
                for chiave in ["genere", "accesso", "rendita"] { nudo.removeValue(forKey: chiave) }
                return nudo
            }
        }
        XCTAssertNoThrow(try carica(da: try valoriAlterati { senzaIlMondo(&$0) }), "senza il mondo, coi presidi interi, si carica")
        try rifiutato("avversari.forze_iniziali") { regno in
            senzaIlMondo(&regno)
            senzaArmatiSullIstmo(&regno)
        }
        let indifeso = MotoreRegno.delGioco(valori: try carica(da: try valoriAlterati { senzaArmatiSullIstmo(&$0) }))
        let nato = try indifeso.statoIniziale()
        XCTAssertTrue(indifeso.senzaDifesa("istmo", stato: nato))
        XCTAssertFalse(indifeso.senzaDifesa("guado", stato: nato))
        guard case .campagnaConclusa(let preso)? = indifeso.applica(.apriCampagna(fronte: "istmo"), stato: nato).1.first
        else { return XCTFail("col mondo, il fronte sul territorio indifeso si conclude aprendosi") }
        XCTAssertEqual(preso.senzaDifesa, true)
        // Un reparto di un archetipo ignoto.
        try rifiutato("avversari.forze_iniziali") { regno in
            var avversari = regno["avversari"] as! [String: Any]
            var forze = avversari["forze_iniziali"] as! [[String: Any]]
            forze[0]["composizione"] = [["archetipo": "archetipo_ignoto", "atomi": 6]]
            avversari["forze_iniziali"] = forze
            regno["avversari"] = avversari
        }
    }
}
