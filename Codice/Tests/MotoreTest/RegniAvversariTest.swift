import XCTest
import Motore
import Dati
import Contenuti

/// L'INVERNO DEGLI AVVERSARI (terza tappa del piano del regno; 01 §5.9.1.6–§5.9.1.8, §14.1, §14.7; A §5.3,
/// §5.4; RDA-163; decisione del titolare del 4 dicembre 2026; incarico 33), sul Motore puro: ogni fronte ha
/// di fronte un regno avversario con le regole del giocatore; il suo governo ordina per comandi ordinari; in
/// primavera il fronte si trova davanti le forze che quel regno ha; fra una schermata e l'altra dell'inverno
/// arrivano notizie mai certe. Ogni prova cita la regola che verifica.
final class RegniAvversariTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var scenari: [String: ScenarioCampagna]!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                 archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                 assetti: valori.assetti)
        let dati = try Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent("scenari-campagna.json"))
        scenari = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        motore = MotoreRegno(valori: valoriRegno, fronti: MotoreRegno.fronti(di: valoriRegno, scenari: scenari))
    }

    private func atomiArmati(_ forze: ForzeDelRegno) -> Int {
        forze.formazioni.filter { $0.categoria.eArmata }.reduce(0) { $0 + $1.atomiTotali }
    }

    /// Applica il comando e, se apre una schermata, gli ordini dei governi.
    private func avanti(_ comando: ComandoRegno, _ stato: inout StatoRegno) -> ([EventoRegno], [OrdineDelGoverno]) {
        let (nuovo, eventi, ordini) = motore.applicaConIGoverni(comando, stato: stato)
        stato = nuovo
        return (eventi, ordini)
    }

    /// Porta il regno, senza campagna, dalla primavera alla primavera successiva.
    private func unAnnoDiPace(_ stato: inout StatoRegno) {
        _ = avanti(.attendiInverno, &stato)
        for _ in 1...MomentoDellAnno.stazioniInvernali { _ = avanti(.prosegui, &stato) }
    }

    // MARK: - 01 §5.9.1.8: un regno avversario per fronte, con le regole del giocatore

    func test_01_5_9_1_8_ogni_fronte_ha_un_regno_avversario_con_la_dotazione_del_giocatore_e_le_forze_del_suo_scenario() throws {
        let stato = try motore.statoIniziale()
        XCTAssertEqual(stato.avversari.map(\.fronte), ["guado", "istmo", "pianura_lunga"], "nell'ordine dei fronti")
        for avversario in stato.avversari {
            XCTAssertEqual(avversario.regno.riserve, stato.riserve, "le stesse cinque risorse, la stessa dotazione")
            XCTAssertEqual(avversario.regno.anno, 1)
            XCTAssertEqual(avversario.regno.momento, .operativo)
            XCTAssertEqual(avversario.conoscenza, .nessuna)
            XCTAssertTrue(avversario.regno.avversari.isEmpty, "un regno avversario non ha avversari propri")
            XCTAssertTrue(avversario.regno.registro.isEmpty)
        }
        // Le forze sono i gruppi che lo scenario del fronte dà all'avversario, nel suo ordine.
        let istmo = try XCTUnwrap(stato.avversario(di: "istmo"))
        XCTAssertEqual(istmo.regno.forze.formazioni.map(\.categoria),
                       [.armato, .ricognizione(competenza: 5), .nonArmata(carico: 4, sogliaProtezione: 2)])
        XCTAssertEqual(istmo.regno.forze.formazioni[0].composizione,
                       [Reparto(archetipo: "fanteria_pesante", atomi: 24), Reparto(archetipo: "cavalleria_manovrata", atomi: 12)])
        XCTAssertEqual(stato.avversari.map { atomiArmati($0.regno.forze) }, [26, 36, 26])
        XCTAssertTrue(stato.notizie.isEmpty, "le notizie arrivano con l'inverno")
    }

    func test_00_15_un_regno_senza_scenari_dei_fronti_non_ha_avversari_e_si_codifica_come_prima() throws {
        let senza = try MotoreRegno(valori: valoriRegno).statoIniziale()
        XCTAssertTrue(senza.avversari.isEmpty)
        let testo = String(decoding: try JSONEncoder().encode(senza), as: UTF8.self)
        XCTAssertFalse(testo.contains("regniAvversari") || testo.contains("ultimeNotizie"),
                       "lo stato senza avversari non ne porta il campo: le righe di fondazione scritte prima si rileggono")
        // E l'impronta di uno stato senza avversari è quella di sempre: i campi nuovi vi entrano solo se ci sono.
        var con = senza
        con.avversari = try motore.statoIniziale().avversari
        XCTAssertNotEqual(con.impronta(), senza.impronta(), "gli avversari, quando ci sono, entrano nell'impronta")
        con.avversari = []
        XCTAssertEqual(con.impronta(), senza.impronta())
        let riletto = try JSONDecoder().decode(StatoRegno.self, from: try JSONEncoder().encode(try motore.statoIniziale()))
        XCTAssertEqual(riletto.impronta(), try motore.statoIniziale().impronta(), "lo stato con gli avversari si codifica e si rilegge")
        XCTAssertEqual(riletto.avversari.map(\.fronte), ["guado", "istmo", "pianura_lunga"])
    }

    // MARK: - RDA-163: in primavera il fronte si trova davanti le forze del regno avversario

    func test_RDA_163_il_primo_anno_il_fronte_e_lo_scenario_di_sempre() throws {
        let stato = try motore.statoIniziale()
        let calendario = CalendarioDiCampagna(anno: 1, giornatePerStagione: valoriRegno.giornatePerStagione)
        for fronte in valoriRegno.fronti {
            let base = try XCTUnwrap(scenari[fronte.scenario])
            let conIlRegno = try PonteRegnoCampagna.scenario(
                delFronte: base, forze: stato.forze, avversarie: stato.avversario(di: fronte.identificatore)?.regno.forze,
                calendario: calendario, valori: valoriCampagna)
            let comera = try PonteRegnoCampagna.scenario(delFronte: base, forze: stato.forze,
                                                          calendario: calendario, valori: valoriCampagna)
            XCTAssertEqual(conIlRegno, comera, "\(fronte.identificatore): il primo anno nulla cambia per chi gioca")
            XCTAssertEqual(conIlRegno.gruppiAvversario, base.gruppiAvversario)
        }
    }

    func test_RDA_163_dopo_un_inverno_il_fronte_trova_le_forze_che_il_regno_avversario_ha() throws {
        var stato = try motore.statoIniziale()
        unAnnoDiPace(&stato)
        XCTAssertEqual(stato.anno, 2)
        let guado = try XCTUnwrap(stato.avversario(di: "guado"))
        let inPrimavera = guado.regno.forze.sulFronteInPrimavera
        XCTAssertGreaterThan(atomiArmati(.sciami(formazioni: inPrimavera, prossimoNome: 0)), 26, "ha reclutato")
        XCTAssertEqual(inPrimavera.filter { $0.categoria.eArmata }.count, 2,
                       "le reclute pronte in primavera sono una formazione armata in più: è la leva di RDA-163")
        let base = try XCTUnwrap(scenari["campagna_piccola"])
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: base, forze: stato.forze, avversarie: guado.regno.forze,
            calendario: CalendarioDiCampagna(anno: 2, giornatePerStagione: valoriRegno.giornatePerStagione),
            valori: valoriCampagna)
        XCTAssertEqual(scenario.gruppiAvversario.count, inPrimavera.count)
        XCTAssertEqual(scenario.gruppiAvversario.map { $0.composizione.reduce(0) { $0 + $1.atomi } },
                       inPrimavera.map(\.atomiTotali), "ogni formazione col proprio conto di atomi")
        XCTAssertEqual(Array(scenario.gruppiAvversario.prefix(3)).map(\.casella), base.gruppiAvversario.map(\.casella),
                       "le formazioni di sempre nelle caselle dello scenario")
        XCTAssertTrue(scenario.gruppiAvversario.allSatisfy { $0.nome == nil }, "il nome di un gruppo avversario non si dichiara")
        XCTAssertEqual(Set(scenario.gruppiAvversario.map(\.casella)).count, scenario.gruppiAvversario.count)
        XCTAssertTrue(Set(scenario.gruppiAvversario.map(\.casella)).isDisjoint(with: scenario.gruppiGiocatore.map(\.casella)))
        // E la fabbrica della campagna lo accetta: la campagna nasce.
        let campagna = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                 archetipiNoti: Set(valori.archetipi.keys))
        XCTAssertEqual(campagna.gruppiOrdinati.filter { $0.parte == .avversario && $0.categoria.eArmata }.count, 2)
        XCTAssertEqual(Set(campagna.gruppiOrdinati.map(\.nome)).count, campagna.gruppiOrdinati.count,
                       "un nome non si riusa fra le parti (01 §5.6.0.4)")
    }

    func test_RDA_163_un_fronte_senza_forze_avversarie_in_armi_non_si_apre() throws {
        var stato = try motore.statoIniziale()
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo)
        let indice = try XCTUnwrap(stato.avversari.firstIndex { $0.fronte == "guado" })
        stato.avversari[indice].regno.forze = .sciami(
            formazioni: stato.avversari[indice].regno.forze.formazioni.filter { !$0.categoria.eArmata }, prossimoNome: 0)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo, .fronteSenzaAvversario,
                       "una campagna contro nessuno si vincerebbe senza combattere, col suo premio")
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "istmo"), stato: stato).motivo, "gli altri fronti restano")
        // E il ponte lo rifiuta per conto proprio.
        XCTAssertThrowsError(try PonteRegnoCampagna.scenario(
            delFronte: try XCTUnwrap(scenari["campagna_piccola"]), forze: stato.forze,
            avversarie: stato.avversari[indice].regno.forze,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30), valori: valoriCampagna)) {
            XCTAssertEqual($0 as? PonteRegnoCampagna.Errore, .fronteSenzaAvversarioArmato)
        }
    }

    func test_01_5_6_0_4_quando_i_nomi_non_bastano_confluiscono_le_armate_e_gli_atomi_restano() throws {
        let stato = try motore.statoIniziale()
        // Un regno avversario con venti formazioni armate da tre atomi: più dei nomi che restano.
        let nomi = valoriRegno.nomiDelleUnita
        let tante = ForzeDelRegno.sciami(formazioni: (0..<20).map {
            FormazioneDelRegno(nome: nomi[$0], categoria: .armato,
                               composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)])
        }, prossimoNome: 20)
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: try XCTUnwrap(scenari["campagna_grande"]), forze: stato.forze, avversarie: tante,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30), valori: valoriCampagna)
        XCTAssertLessThanOrEqual(scenario.gruppiGiocatore.count + scenario.gruppiAvversario.count, nomi.count)
        XCTAssertEqual(scenario.gruppiAvversario.reduce(0) { $0 + $1.composizione.reduce(0) { $0 + $1.atomi } }, 60,
                       "le formazioni confluiscono, gli atomi no")
        XCTAssertEqual(scenario.gruppiGiocatore.count, stato.forze.formazioni.count,
                       "confluiscono per prime le armate di chi ne ha di più")
        XCTAssertNoThrow(try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                   archetipiNoti: Set(valori.archetipi.keys)))
    }

    // MARK: - 01 §14.7: l'inverno vale anche per gli avversari

    func test_01_14_7_d_inverno_ogni_regno_avversario_riceve_l_entrata_paga_il_mantenimento_e_ordina() throws {
        var stato = try motore.statoIniziale()
        let prima = stato
        let (_, ordini) = avanti(.attendiInverno, &stato)
        let entrata = motore.entrata(dopo: nil)
        for avversario in stato.avversari {
            let era = try XCTUnwrap(prima.avversario(di: avversario.fronte))
            XCTAssertEqual(avversario.regno.momento, .inverno(stazione: 1))
            XCTAssertEqual(avversario.regno.entrataDellAnno, entrata, "la stessa rendita del giocatore: la difficoltà è la parità")
            XCTAssertGreaterThan(avversario.regno.mantenimento[.denaro], 0, "mantiene ciò che tiene in armi, come il giocatore")
            let suoi = ordini.filter { $0.fronte == avversario.fronte }
            XCTAssertFalse(suoi.isEmpty, "\(avversario.fronte): il governo ordina")
            XCTAssertEqual(avversario.regno.lavori.map(\.voce), suoi.map(\.voce), "ogni ordine è un lavoro del suo regno")
            // Il conto torna: ciò che aveva, più l'entrata, meno il mantenimento, meno i lavori.
            let speso = avversario.regno.lavori.reduce(Riserve.vuote) { $0 + $1.costo }
            XCTAssertEqual(avversario.regno.riserve, era.regno.riserve + entrata - avversario.regno.mantenimento - speso)
            XCTAssertTrue(Risorsa.allCases.allSatisfy { avversario.regno.riserve[$0] >= 0 }, "nessun governo va in debito")
            XCTAssertTrue(avversario.regno.registro.isEmpty, "il registro di un regno avversario non lo legge nessuno")
        }
        // Il giocatore non ha speso nulla di suo per gli ordini degli altri.
        XCTAssertEqual(stato.riserve, prima.riserve + entrata - stato.mantenimento)
        XCTAssertTrue(stato.lavori.isEmpty)
    }

    func test_A_5_3_gli_ordini_dei_governi_sono_comandi_ordinari_validi_e_deterministici() throws {
        var stato = try motore.statoIniziale()
        let (aperto, _) = motore.applica(.attendiInverno, stato: stato)
        let ordini = motore.ordiniDeiGoverni(stato: aperto)
        XCTAssertEqual(ordini, motore.ordiniDeiGoverni(stato: aperto), "funzione dello stato: nessuna estrazione")
        // Ciascuno è valido nel momento in cui tocca a lui, e porta al suo regno ciò che il comando del
        // giocatore porterebbe al suo.
        stato = aperto
        for ordine in ordini {
            XCTAssertTrue(motore.valida(ordine, stato: stato), "\(ordine)")
            let era = try XCTUnwrap(stato.avversario(di: ordine.fronte)).regno
            let atteso = motore.applica(ordine.comando, stato: era).0
            motore.applica(ordine, in: &stato)
            XCTAssertEqual(try XCTUnwrap(stato.avversario(di: ordine.fronte)).regno, atteso)
        }
        // Nella prima schermata ogni governo ordina ciascuna voce che può pagare, una volta, nell'ordine dei
        // valori: le tre leve. L'addestramento del suo reparto più grosso costa più di ciò che gli resta.
        let delGuado = ordini.filter { $0.fronte == "guado" }.map(\.voce)
        XCTAssertEqual(delGuado, ["leva_fanteria_leggera", "leva_fanteria_pesante", "leva_cavalleria_manovrata"])
        // Un governo che ha un reparto addestrato lo conserva PER PRIMO, e lo fa per ciascuno: chi non
        // paga il mantenimento perde il miglioramento (01 §4.14).
        var ricco = aperto
        let guado = try XCTUnwrap(ricco.avversari.firstIndex { $0.fronte == "guado" })
        var formazioni = ricco.avversari[guado].regno.forze.formazioni
        formazioni[0].composizione = formazioni[0].composizione.map { $0.con(miglioramento: "addestramento_mirato") }
        ricco.avversari[guado].regno.forze = .sciami(formazioni: formazioni, prossimoNome: formazioni.count)
        let conservati = motore.ordiniDeiGoverni(stato: ricco).filter { $0.fronte == "guado" }
        XCTAssertEqual(Array(conservati.prefix(2)).map(\.voce), ["mantenimento_addestramento", "mantenimento_addestramento"])
        XCTAssertEqual(Array(conservati.prefix(2)).map(\.bersaglio?.elemento), [0, 1], "un ordine per ciascun reparto addestrato")
        // Un ordine per un fronte che non c'è, o che il regno non può pagare, non è valido.
        XCTAssertFalse(motore.valida(OrdineDelGoverno(fronte: "nessuno", voce: "leva_fanteria_leggera"), stato: stato))
        var povero = stato
        let indice = try XCTUnwrap(povero.avversari.firstIndex { $0.fronte == "guado" })
        povero.avversari[indice].regno.riserve = .vuote
        XCTAssertFalse(motore.valida(OrdineDelGoverno(fronte: "guado", voce: "leva_fanteria_leggera"), stato: povero))
        // Fuori dall'inverno i governi non ordinano.
        XCTAssertTrue(motore.ordiniDeiGoverni(stato: try motore.statoIniziale()).isEmpty)
    }

    func test_01_14_7_in_primavera_le_reclute_avversarie_entrano_e_l_anno_avanza_per_tutti() throws {
        var stato = try motore.statoIniziale()
        unAnnoDiPace(&stato)
        for avversario in stato.avversari {
            XCTAssertEqual(avversario.regno.anno, 2)
            XCTAssertEqual(avversario.regno.momento, .operativo)
            XCTAssertEqual(avversario.regno.campagna, .nonAperta)
            XCTAssertTrue(avversario.regno.lavori.isEmpty)
            XCTAssertEqual(avversario.conoscenza, .nessuna)
            // Il riporto vale anche per lui (01 §5.5.1.4).
            let tetto = motore.tettoDelRiporto(entrata: motore.entrata(dopo: nil))
            XCTAssertTrue(Risorsa.allCases.allSatisfy { avversario.regno.riserve[$0] <= tetto[$0] })
        }
        // Un secondo inverno: le reclute dell'estate ci sono, e i governi ordinano ancora.
        _ = avanti(.attendiInverno, &stato)
        let guado = try XCTUnwrap(stato.avversario(di: "guado"))
        XCTAssertTrue(guado.regno.forze.formazioni.allSatisfy { $0.arrivo == nil }, "con l'inverno gli arrivi sono giunti")
        XCTAssertFalse(guado.regno.lavori.isEmpty)
        XCTAssertGreaterThan(atomiArmati(guado.regno.forze), 26 + 6 + 8, "le due leve di primavera e la cavalleria dell'estate")
    }

    func test_01_14_1_la_difficolta_agisce_sull_entrata_degli_avversari_e_su_nient_altro() throws {
        func regno(quota: Scalato) throws -> StatoRegno {
            let valori = ValoriRegno(
                giornatePerStagione: valoriRegno.giornatePerStagione, quotaRiporto: valoriRegno.quotaRiporto,
                dotazioneIniziale: valoriRegno.dotazioneIniziale, renditaAnnua: valoriRegno.renditaAnnua,
                premioBattagliaVinta: valoriRegno.premioBattagliaVinta, premioCampagnaVinta: valoriRegno.premioCampagnaVinta,
                baseLeva: valoriRegno.baseLeva, costoMinimo: valoriRegno.costoMinimo, voci: valoriRegno.voci,
                fronti: valoriRegno.fronti, faseIniziale: valoriRegno.faseIniziale, forzeIniziali: valoriRegno.forzeIniziali,
                stazioniPerStagione: valoriRegno.stazioniPerStagione, linguette: valoriRegno.linguette,
                mantenimento: valoriRegno.mantenimento, nomiDelleUnita: valoriRegno.nomiDelleUnita,
                avversari: ValoriAvversari(quotaEntrata: quota), notizie: valoriRegno.notizie)
            let m = MotoreRegno(valori: valori, fronti: MotoreRegno.fronti(di: valori, scenari: scenari))
            return m.applica(.attendiInverno, stato: try m.statoIniziale()).0
        }
        let pari = try regno(quota: .uno), meta = try regno(quota: Scalato(millesimi: 500))
        XCTAssertEqual(pari.entrataDellAnno, meta.entrataDellAnno, "l'entrata del giocatore non cambia")
        for (a, b) in zip(pari.avversari, meta.avversari) {
            for risorsa in Risorsa.allCases {
                XCTAssertEqual(b.regno.entrataDellAnno[risorsa], a.regno.entrataDellAnno[risorsa] / 2, "\(risorsa)")
            }
            XCTAssertEqual(a.regno.forze, b.regno.forze, "le forze con cui comincia non dipendono dalla difficoltà")
            XCTAssertEqual(a.regno.mantenimento, b.regno.mantenimento, "né il mantenimento")
        }
    }

    // MARK: - Il ritorno: dopo la campagna il regno avversario ha ciò che il fronte gli restituisce

    private func esito(fronte: IdentificatoreDati, anno: Int = 1, vince parte: Parte?, modo: ConclusioneCampagna.Modo,
                       tornano: [FormazioneDelRegno], suoi: [FormazioneDelRegno], vinte: Int = 1, perse: Int = 2,
                       conoscenza: ConoscenzaDelFronte = .nessuna) -> EsitoCampagna {
        EsitoCampagna(fronte: fronte, anno: anno, modo: modo, vincitore: parte, giornate: 12,
                      battaglieVinte: vinte, battagliePerse: perse,
                      superstiti: .sciami(formazioni: tornano, prossimoNome: 0),
                      superstitiAvversari: .sciami(formazioni: suoi, prossimoNome: 0), conoscenza: conoscenza)
    }

    func test_01_5_9_1_8_dopo_la_campagna_il_regno_avversario_ha_cio_che_il_fronte_gli_restituisce() throws {
        var stato = try motore.statoIniziale()
        stato = motore.applica(.apriCampagna(fronte: "istmo"), stato: stato).0
        XCTAssertEqual(stato.avversario(di: "istmo")?.regno.campagna, .aperta(fronte: "istmo"))
        XCTAssertEqual(stato.avversario(di: "guado")?.regno.campagna, .nonAperta)
        // L'avversario perde la cavalleria e metà della fanteria; gli restano gli esploratori.
        let suoi = [FormazioneDelRegno(nome: "falco", categoria: .armato,
                                       composizione: [Reparto(archetipo: "fanteria_pesante", atomi: 12)]),
                    FormazioneDelRegno(nome: "aquila", categoria: .ricognizione(competenza: 5),
                                       composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)])]
        let conoscenza = ConoscenzaDelFronte(penetrazione: 60, conquista: false, ricognizione: 1, torri: 0)
        let riportato = esito(fronte: "istmo", vince: .giocatore, modo: .annientamento,
                              tornano: stato.forze.formazioni, suoi: suoi, conoscenza: conoscenza)
        _ = motore.applicaEsito(riportato, in: &stato)
        let istmo = try XCTUnwrap(stato.avversario(di: "istmo"))
        XCTAssertEqual(istmo.regno.forze.formazioni.map(\.composizione), suoi.map(\.composizione))
        XCTAssertEqual(istmo.regno.forze.formazioni.map(\.nome), Array(valoriRegno.nomiDelleUnita.prefix(2)),
                       "i nomi sono interni al suo regno: si riassegnano per posizione")
        XCTAssertEqual(istmo.conoscenza, conoscenza, "ciò che la campagna ha fatto sapere vale per l'inverno che segue")
        // L'esito visto dalla sua parte: ha perso la campagna, ha vinto le battaglie che il giocatore ha perso.
        let suo = try XCTUnwrap(istmo.regno.campagna.esito)
        XCTAssertEqual(suo.vincitore, .avversario)
        XCTAssertFalse(suo.vinta)
        XCTAssertEqual([suo.battaglieVinte, suo.battagliePerse], [2, 1])
        // E d'inverno la sua entrata è quella che la regola del giocatore dà a quell'esito: la rendita e due premi.
        _ = avanti(.attendiInverno, &stato)
        let dopo = try XCTUnwrap(stato.avversario(di: "istmo"))
        XCTAssertEqual(dopo.regno.entrataDellAnno, motore.entrata(dopo: suo))
        XCTAssertEqual(dopo.regno.entrataDellAnno[.denaro], 240, "duecento di rendita e venti per ciascuna delle due battaglie vinte")
        XCTAssertEqual(stato.avversario(di: "guado")?.regno.entrataDellAnno[.denaro], 200, "chi non ha combattuto ha la sola rendita")
    }

    func test_01_5_9_1_8_l_avversario_che_vince_la_campagna_ne_ha_il_premio_come_lo_avrebbe_il_giocatore() throws {
        var stato = try motore.statoIniziale()
        stato = motore.applica(.apriCampagna(fronte: "guado"), stato: stato).0
        let suoi = try XCTUnwrap(stato.avversario(di: "guado")).regno.forze.formazioni
        _ = motore.applicaEsito(esito(fronte: "guado", vince: .avversario, modo: .presa, tornano: [], suoi: suoi,
                                      vinte: 0, perse: 1), in: &stato)
        _ = avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.avversario(di: "guado")?.regno.entrataDellAnno[.denaro], 320,
                       "la rendita, un premio di battaglia e il premio della campagna vinta")
        XCTAssertEqual(stato.entrataDellAnno[.denaro], 200, "il giocatore che ha perso ha la sola rendita")
    }

    func test_le_reclute_avversarie_dell_estate_non_raggiungono_il_fronte_nell_anno_e_ci_sono_l_anno_dopo() throws {
        var stato = try motore.statoIniziale()
        unAnnoDiPace(&stato)
        let guado = try XCTUnwrap(stato.avversario(di: "guado"))
        let inEstate = guado.regno.forze.formazioni.filter { $0.arrivo == .estate }
        XCTAssertEqual(inEstate.count, 1, "la cavalleria ordinata d'inverno matura in estate (01 §5.9.1.3)")
        XCTAssertFalse(guado.regno.forze.sulFronteInPrimavera.contains { $0.arrivo == .estate },
                       "non è sul fronte in primavera (scostamento S31m)")
        // La campagna dell'anno: tornano le formazioni che c'erano; quella dell'estate resta nel suo regno.
        stato = motore.applica(.apriCampagna(fronte: "guado"), stato: stato).0
        let tornano = guado.regno.forze.sulFronteInPrimavera
        _ = motore.applicaEsito(esito(fronte: "guado", anno: 2, vince: nil, modo: .inverno,
                                      tornano: stato.forze.formazioni, suoi: tornano), in: &stato)
        let dopo = try XCTUnwrap(stato.avversario(di: "guado"))
        XCTAssertEqual(dopo.regno.forze.formazioni.reduce(0) { $0 + $1.atomiTotali },
                       tornano.reduce(0) { $0 + $1.atomiTotali } + inEstate[0].atomiTotali)
        XCTAssertEqual(dopo.regno.forze.formazioni.last?.arrivo, .estate)
        XCTAssertEqual(Set(dopo.regno.forze.formazioni.map(\.nome)).count, dopo.regno.forze.formazioni.count)
        _ = avanti(.attendiInverno, &stato)
        XCTAssertTrue(try XCTUnwrap(stato.avversario(di: "guado")).regno.forze.formazioni.allSatisfy { $0.arrivo == nil })
    }

    // MARK: - 01 §5.9.1.7 e la decisione del 4 dicembre: le notizie

    func test_01_5_9_1_1_le_notizie_arrivano_a_ogni_schermata_e_con_la_primavera_una_per_fronte() throws {
        var stato = try motore.statoIniziale()
        var arrivi: [Int] = []
        func raccogli(_ eventi: [EventoRegno]) {
            for evento in eventi {
                if case .notizieArrivate(let arrivo, let notizie) = evento {
                    arrivi.append(arrivo)
                    XCTAssertEqual(notizie.map(\.fronte), ["guado", "istmo", "pianura_lunga"])
                    XCTAssertTrue(notizie.allSatisfy { $0.arrivo == arrivo })
                    XCTAssertEqual(stato.notizie, notizie, "le ultime notizie restano nello stato")
                }
            }
        }
        raccogli(avanti(.attendiInverno, &stato).0)
        for _ in 1...4 { raccogli(avanti(.prosegui, &stato).0) }
        XCTAssertEqual(arrivi, [1, 2, 3, 4, 5], "una per schermata, e quelle più nitide con la primavera (01 §5.9.1.1)")
        XCTAssertEqual(stato.momento, .operativo)
        XCTAssertEqual(stato.notizie.map(\.arrivo), [5, 5, 5], "in primavera restano le ultime: è su quelle che si sceglie il fronte")
        // Ogni notizia è nel registro della patria: quindici in un inverno, tre per arrivo.
        let nelRegistro = stato.registro.compactMap { voce -> Notizia? in
            if case .notiziaArrivata(let notizia) = voce.fatto { return notizia } else { return nil }
        }
        XCTAssertEqual(nelRegistro.map(\.arrivo), [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5])
        // Un regno senza avversari non riceve notizie.
        var senza = try MotoreRegno(valori: valoriRegno).statoIniziale()
        let (dopo, eventi) = MotoreRegno(valori: valoriRegno).applica(.attendiInverno, stato: senza)
        senza = dopo
        XCTAssertFalse(eventi.contains { if case .notizieArrivate = $0 { return true } else { return false } })
        XCTAssertTrue(senza.notizie.isEmpty)
    }

    func test_01_5_9_1_7_una_notizia_non_e_mai_un_numero_solo_e_contiene_cio_che_descrive() throws {
        var stato = try motore.statoIniziale()
        var viste = 0
        func controlla(_ avversari: [RegnoAvversario], _ notizie: [Notizia]) throws {
            for notizia in notizie {
                let avversario = try XCTUnwrap(avversari.first { $0.fronte == notizia.fronte })
                var atomi = avversario.regno.forze.sulFronteInPrimavera.filter { $0.categoria.eArmata }
                    .reduce(0) { $0 + $1.atomiTotali }
                for lavoro in avversario.regno.lavori where lavoro.pronto == .primavera {
                    if case .reclutaReparto(_, let reclutati) = lavoro.effetto { atomi += reclutati }
                }
                XCTAssertTrue(notizia.misura.contiene(atomi), "\(notizia): \(atomi)")
                XCTAssertGreaterThanOrEqual(notizia.misura.ampiezza, ValoriNotizie.passoMinimo)
                if let unita = notizia.unita { XCTAssertGreaterThanOrEqual(unita.ampiezza, 1, "almeno due valori possibili") }
                viste += 1
            }
        }
        for anno in 1...3 {
            let primaDellInverno = stato
            _ = primaDellInverno
            var (aperto, eventi) = motore.applica(.attendiInverno, stato: stato)
            try controlla(aperto.avversari, aperto.notizie)
            for ordine in motore.ordiniDeiGoverni(stato: aperto) { motore.applica(ordine, in: &aperto) }
            stato = aperto
            for stazione in 1...4 {
                let prima = stato
                (aperto, eventi) = motore.applica(.prosegui, stato: stato)
                _ = eventi
                // Le notizie di primavera descrivono gli avversari com'erano alla fine dell'inverno.
                try controlla(stazione == 4 ? prima.avversari : aperto.avversari, aperto.notizie)
                for ordine in motore.ordiniDeiGoverni(stato: aperto) { motore.applica(ordine, in: &aperto) }
                stato = aperto
            }
            XCTAssertEqual(stato.anno, anno + 1)
        }
        XCTAssertEqual(viste, 45, "tre inverni, cinque arrivi, tre fronti")
    }

    func test_decisione_del_4_dicembre_la_precisione_cresce_con_l_inverno_e_piu_in_fretta_con_cio_che_la_campagna_ha_fatto_sapere() throws {
        let n = valoriRegno.notizie
        func punti(_ arrivo: Int, _ conoscenza: ConoscenzaDelFronte = .nessuna) -> Int {
            motore.punti(arrivo: arrivo, conoscenza: conoscenza)
        }
        // Il fondo che arriva a chiunque: zero punti, il primo livello.
        XCTAssertEqual(punti(1), 0)
        XCTAssertEqual(n.livello(per: 0), 1)
        // L'inverno che avanza aggiunge un punto per arrivo.
        XCTAssertEqual((1...5).map { punti($0) }, [0, 1, 2, 3, 4])
        // Ciò che la campagna ha fatto sapere vale più di una schermata, ciascuna cosa per conto suo.
        XCTAssertEqual(punti(1, ConoscenzaDelFronte(penetrazione: 100)), n.puntiPerPenetrazione)
        XCTAssertEqual(punti(1, ConoscenzaDelFronte(penetrazione: 50)), n.puntiPerPenetrazione / 2)
        XCTAssertEqual(punti(1, ConoscenzaDelFronte(conquista: true)), n.puntiPerConquista)
        XCTAssertEqual(punti(1, ConoscenzaDelFronte(ricognizione: 1)), n.puntiPerRicognizione)
        XCTAssertEqual(punti(1, ConoscenzaDelFronte(ricognizione: 9)), n.puntiPerRicognizione * n.massimoRicognizione, "fino al massimo")
        XCTAssertEqual(punti(1, ConoscenzaDelFronte(torri: 1)), n.puntiPerTorre)
        XCTAssertEqual(punti(1, ConoscenzaDelFronte(torri: 9)), n.puntiPerTorre * n.massimoTorri)
        for peso in [n.puntiPerPenetrazione, n.puntiPerConquista, n.puntiPerRicognizione, n.puntiPerTorre] {
            XCTAssertGreaterThan(peso, n.puntiPerArrivo, "cresce più in fretta che col solo passare dell'inverno")
        }
        XCTAssertEqual(punti(3, ConoscenzaDelFronte(penetrazione: 100, conquista: true, ricognizione: 1, torri: 2)),
                       2 + n.puntiPerPenetrazione + n.puntiPerConquista + n.puntiPerRicognizione + 2 * n.puntiPerTorre)
        // Il livello sale coi punti, e il passo si stringe senza mai arrivare a un numero solo.
        let livelli = (0...20).map { n.livello(per: $0) }
        XCTAssertEqual(livelli, livelli.sorted())
        XCTAssertEqual(livelli.first, 1)
        XCTAssertEqual(livelli.last, n.livelli.count)
        XCTAssertTrue(n.livelli.allSatisfy { $0.passoMisura >= ValoriNotizie.passoMinimo })
        // Sullo stesso regno, la notizia più precisa sta dentro la più vaga.
        let stato = motore.applica(.attendiInverno, stato: try motore.statoIniziale()).0
        var avversario = try XCTUnwrap(stato.avversario(di: "istmo"))
        let vaga = motore.notizia(su: avversario, arrivo: 1)
        avversario.conoscenza = ConoscenzaDelFronte(penetrazione: 100, conquista: true, ricognizione: 2, torri: 3)
        let precisa = motore.notizia(su: avversario, arrivo: 4)
        XCTAssertEqual(vaga.livello, 1)
        XCTAssertNil(vaga.unita, "il fondo non dice in quante formazioni")
        XCTAssertEqual(precisa.livello, n.livelli.count)
        XCTAssertNotNil(precisa.unita)
        XCTAssertLessThan(precisa.misura.ampiezza, vaga.misura.ampiezza)
        XCTAssertEqual(vaga.misura, IntervalloDiNotizia(minimo: 24, massimo: 48), "trentasei atomi, col passo del fondo")
        XCTAssertEqual(precisa.misura, IntervalloDiNotizia(minimo: 36, massimo: 40))
        XCTAssertEqual(precisa.unita, IntervalloDiNotizia(minimo: 1, massimo: 2))
    }

    func test_01_5_9_1_6_le_notizie_non_dicono_l_addestramento() throws {
        // Due regni avversari uguali in tutto, salvo che uno ha addestrato un reparto e sta pagando per
        // conservarlo: le notizie su di loro sono le stesse, a ogni arrivo e a ogni precisione.
        var stato = motore.applica(.attendiInverno, stato: try motore.statoIniziale()).0
        let indice = try XCTUnwrap(stato.avversari.firstIndex { $0.fronte == "istmo" })
        let ordinario = stato.avversari[indice]
        var addestrato = ordinario
        var formazioni = addestrato.regno.forze.formazioni
        formazioni[0].composizione[0] = formazioni[0].composizione[0].con(miglioramento: "addestramento_mirato")
        addestrato.regno.forze = .sciami(formazioni: formazioni, prossimoNome: formazioni.count)
        addestrato.regno.lavori = [LavoroOrdinato(
            voce: "addestramento_mirato", costo: Riserve(["denaro": 100]), stazione: 1,
            effetto: .miglioraReparto(miglioramento: "addestramento_mirato"), pronto: .primavera,
            bersaglio: BersaglioMilitare(unita: formazioni[0].nome, elemento: 1))]
        stato.avversari[indice] = addestrato
        for arrivo in 1...5 {
            for conoscenza in [ConoscenzaDelFronte.nessuna, ConoscenzaDelFronte(penetrazione: 100, conquista: true, ricognizione: 2, torri: 3)] {
                var a = ordinario, b = addestrato
                a.conoscenza = conoscenza; b.conoscenza = conoscenza
                XCTAssertEqual(motore.notizia(su: a, arrivo: arrivo), motore.notizia(su: b, arrivo: arrivo))
            }
        }
    }

    func test_01_5_9_1_7_la_notizia_dice_gli_avversari_com_erano_quando_e_partita() throws {
        // Aperto l'inverno, le notizie arrivano prima che i governi ordinino: non contengono ciò che
        // ordineranno, ed è per questo che le prime sono le meno attendibili.
        let aperto = motore.applica(.attendiInverno, stato: try motore.statoIniziale()).0
        let prima = try XCTUnwrap(aperto.notizia(di: "guado"))
        XCTAssertTrue(prima.misura.contiene(26), "ciò che aveva all'arrivo dell'inverno")
        var conGliOrdini = aperto
        for ordine in motore.ordiniDeiGoverni(stato: aperto) { motore.applica(ordine, in: &conGliOrdini) }
        XCTAssertEqual(conGliOrdini.notizia(di: "guado"), prima, "gli ordini non riscrivono la notizia già arrivata")
        // Alla seconda schermata la notizia conta le leve pronte in primavera che ha ordinato alla prima.
        let seconda = motore.applica(.prosegui, stato: conGliOrdini).0
        let attesi = 26 + 6 + 8
        XCTAssertTrue(try XCTUnwrap(seconda.notizia(di: "guado")).misura.contiene(attesi),
                      "le forze che ha, la leva leggera e la pesante; la cavalleria matura in estate e non c'è")
    }

    func test_gli_intervalli_delle_notizie_hanno_il_passo_dichiarato_e_contengono_il_valore() {
        for passo in [2, 3, 4, 8, 12, 16, 24] {
            for valore in 0...130 {
                let daZero = MotoreRegno.intervallo(valore, passo: passo, daUno: false)
                XCTAssertTrue(daZero.contiene(valore))
                XCTAssertEqual(daZero.ampiezza, passo)
                XCTAssertEqual(daZero.minimo % passo, 0)
                let daUno = MotoreRegno.intervallo(valore, passo: passo, daUno: true)
                XCTAssertTrue(daUno.contiene(valore))
                XCTAssertEqual(daUno.ampiezza, passo - 1)
                XCTAssertGreaterThanOrEqual(daUno.ampiezza, 1)
            }
        }
        // Un passo dichiarato sotto il minimo non dà mai un numero solo.
        XCTAssertEqual(MotoreRegno.intervallo(7, passo: 1, daUno: false).ampiezza, ValoriNotizie.passoMinimo)
        XCTAssertEqual(MotoreRegno.intervallo(3, passo: 2, daUno: true), IntervalloDiNotizia(minimo: 3, massimo: 4))
        XCTAssertEqual(MotoreRegno.intervallo(0, passo: 2, daUno: true), IntervalloDiNotizia(minimo: 0, massimo: 1))
    }

    // MARK: - Il ponte: l'esito porta al regno le forze avversarie e ciò che la campagna ha fatto sapere

    func test_l_esito_della_campagna_porta_i_superstiti_avversari_e_la_conoscenza_del_fronte() throws {
        let scenario = ScenarioCampagna(
            mappa: "pianura_lunga",
            gruppiGiocatore: [.init(riga: 10, colonna: 5, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6)]),
                              .init(riga: 10, colonna: 6, composizione: [.init(archetipo: "fanteria_leggera", atomi: 3)],
                                    categoria: "ricognizione", competenza: 5)],
            gruppiAvversario: [.init(riga: 1, colonna: 5, composizione: [.init(archetipo: "fanteria_pesante", atomi: 8)]),
                               .init(riga: 1, colonna: 4, composizione: [.init(archetipo: "fanteria_leggera", atomi: 4)],
                                     categoria: "non_armata", carico: 4, sogliaProtezione: 2)],
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 2))
        var stato = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                              archetipiNoti: Set(valori.archetipi.keys))
        // Il gruppo armato del giocatore è a metà strada fra i due quartieri generali.
        let proprio = stato.mappa.quartierGenerale(di: .giocatore), altrui = stato.mappa.quartierGenerale(di: .avversario)
        let armato = try XCTUnwrap(stato.gruppiOrdinati.first { $0.parte == .giocatore && $0.categoria.eArmata })
        let intera = stato.griglia.distanza(proprio, altrui)
        let aMeta = try XCTUnwrap(stato.griglia.tutteLeCaselle.first {
            stato.griglia.distanza($0, altrui) == intera / 2 && stato.occupante(di: $0) == nil })
        stato.gruppi[armato.id]!.posizione = aMeta
        stato.conclusione = ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: 6)
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: stato, fronte: "pianura_lunga"))
        XCTAssertEqual(esito.superstitiAvversari?.formazioni.map(\.categoria), [.armato, .nonArmata(carico: 4, sogliaProtezione: 2)])
        XCTAssertEqual(esito.superstitiAvversari?.formazioni.map(\.atomiTotali), [8, 4], "di ogni categoria")
        XCTAssertEqual(esito.conoscenza, ConoscenzaDelFronte(penetrazione: (intera - intera / 2) * 100 / intera,
                                                             conquista: false, ricognizione: 1, torri: 0))
        // Chi non ha lasciato il proprio quartier generale non ha penetrato nulla; chi ha preso quello
        // avversario lo ha penetrato tutto, e l'ha conquistato.
        stato.gruppi[armato.id]!.posizione = proprio
        XCTAssertEqual(PonteRegnoCampagna.esito(da: stato, fronte: "pianura_lunga")?.conoscenza?.penetrazione, 0)
        stato.gruppi[armato.id]!.posizione = altrui
        stato.conclusione = ConclusioneCampagna(modo: .presa, vincitore: .giocatore, giorno: 6)
        let presa = try XCTUnwrap(PonteRegnoCampagna.esito(da: stato, fronte: "pianura_lunga")).conoscenza
        XCTAssertEqual(presa, ConoscenzaDelFronte(penetrazione: 100, conquista: true, ricognizione: 1, torri: 0))
        // Gli esploratori perduti non contano, e senza armati la penetrazione è nulla.
        for gruppo in stato.gruppiOrdinati where gruppo.parte == .giocatore { stato.gruppi[gruppo.id] = nil }
        XCTAssertEqual(PonteRegnoCampagna.esito(da: stato, fronte: "pianura_lunga")?.conoscenza,
                       ConoscenzaDelFronte(penetrazione: 0, conquista: true, ricognizione: 0, torri: 0))
        // L'esito con gli avversari si codifica e si rilegge; quello di prima, senza, resta com'era.
        let riga = try JSONEncoder().encode(esito)
        XCTAssertEqual(try JSONDecoder().decode(EsitoCampagna.self, from: riga), esito)
        let senza = EsitoCampagna(fronte: "guado", anno: 1, modo: .inverno, vincitore: nil, giornate: 3,
                                  battaglieVinte: 0, battagliePerse: 0, superstiti: .vuote)
        let testo = String(decoding: try JSONEncoder().encode(senza), as: UTF8.self)
        XCTAssertFalse(testo.contains("superstitiAvversari") || testo.contains("conoscenza"))
    }
}
