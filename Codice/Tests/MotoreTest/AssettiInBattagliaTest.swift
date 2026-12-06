import XCTest
import Motore
import Dati
import Contenuti

/// GLI ASSETTI NEL PASSAGGIO FRA CAMPAGNA E BATTAGLIA (01 §4.7–§4.11, §8.3, §15.7; incarico 33): un gruppo
/// scende in battaglia negli sciami in cui i suoi reparti sono ripartiti, i resti non scendono, e al ritorno
/// i totali si aggiornano con le perdite.
final class AssettiInBattagliaTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreBattaglia!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreBattaglia(valori: valori)
    }

    private let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto",
                                                         protezione: .antiSaturazione, ufficialeAvversario: "ufficiale_prova")

    /// Il gruppo pesante degli scenari: ventiquattro fanti pesanti e dodici cavalieri (RDA-191).
    private let pesante = [Reparto(archetipo: "fanteria_pesante", atomi: 24), Reparto(archetipo: "cavalleria_manovrata", atomi: 12)]

    /// Due gruppi nella stessa casella dell'istmo, con la battaglia in sospeso.
    private func campagna(mio: [Reparto], suo: [Reparto], primo: Parte = .giocatore) throws -> (StatoCampagna, BattagliaInSospeso) {
        var stato = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(
                mappa: "istmo",
                gruppiGiocatore: [.init(riga: 5, colonna: 4, composizione: mio.map(ScenarioCampagna.RepartoIniziale.init))],
                gruppiAvversario: [.init(riga: 1, colonna: 3, composizione: suo.map(ScenarioCampagna.RepartoIniziale.init))]),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let casella = Cella(riga: 3, colonna: 3)
        for id in stato.gruppi.keys { stato.gruppi[id]!.posizione = casella }
        let battaglia = BattagliaInSospeso(identificatore: "prova", casella: casella,
                                           gruppoGiocatore: stato.gruppi(di: .giocatore)[0].id,
                                           gruppoAvversario: stato.gruppi(di: .avversario)[0].id,
                                           primoOccupante: primo, imboscante: nil, giorno: 1)
        stato.battaglieInSospeso = [battaglia]
        return (stato, battaglia)
    }

    private func scenario(_ stato: StatoCampagna, _ battaglia: BattagliaInSospeso) -> ScenarioBattaglia {
        PonteCampagnaBattaglia.scenario(da: battaglia, stato: stato, modello: modello, assetti: valori.assetti)
    }

    private func forma(_ deck: [ScenarioBattaglia.ElementoScenario]) -> [String] {
        deck.map { "\($0.archetipo):\($0.atomi)x\($0.esemplari)" }
    }

    // MARK: - L'andata: il deck sono gli sciami

    func test_01_4_11_un_gruppo_che_non_ha_riordinato_scende_negli_sciami_dell_assetto_piu_piccolo() throws {
        let (stato, battaglia) = try campagna(mio: pesante, suo: [Reparto(archetipo: "fanteria_leggera", atomi: 18),
                                                                   Reparto(archetipo: "fanteria_pesante", atomi: 8)])
        let s = scenario(stato, battaglia)
        XCTAssertEqual(forma(s.deckGiocatore), ["fanteria_pesante:4x6", "cavalleria_manovrata:3x4"])
        XCTAssertEqual(forma(s.deckAvversario), ["fanteria_leggera:3x6", "fanteria_pesante:4x2"], "la regola è una per le due parti")
    }

    func test_01_4_9_un_gruppo_riordinato_scende_negli_sciami_della_propria_ripartizione() throws {
        let (stato, battaglia) = try campagna(
            mio: [Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 8, 4]),
                  Reparto(archetipo: "cavalleria_manovrata", atomi: 12, ripartizione: [6, 6])],
            suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        XCTAssertEqual(forma(scenario(stato, battaglia).deckGiocatore),
                       ["fanteria_pesante:12x1", "fanteria_pesante:8x1", "fanteria_pesante:4x1", "cavalleria_manovrata:6x2"],
                       "un elemento per reparto e per taglia, dalla più grande, con gli esemplari della ripartizione")
    }

    /// Gli sciami si formano sui TOTALI per specie (01 §4.9): due reparti della stessa specie — due leve
    /// dello stesso anno, due gruppi riuniti — sono un totale solo. Sette e sette fanti pesanti non sono
    /// due sciami da quattro con sei fuori: sono quattordici, cioè tre sciami da quattro e due fuori. E il
    /// totale conserva gli sciami che i reparti avevano, quando messi insieme sono una ripartizione ammessa.
    func test_01_4_9_gli_sciami_si_formano_sui_totali_per_specie_e_non_reparto_per_reparto() throws {
        let (stato, battaglia) = try campagna(
            mio: [Reparto(archetipo: "fanteria_pesante", atomi: 7), Reparto(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6]),
                  Reparto(archetipo: "fanteria_pesante", atomi: 7), Reparto(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6])],
            suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        XCTAssertEqual(forma(scenario(stato, battaglia).deckGiocatore), ["fanteria_pesante:4x3", "fanteria_leggera:6x2"],
                       "nell'ordine in cui le specie compaiono; le due leve da sei restano due sciami da sei")
        let regole = RegoleDegliAssetti(valori.assetti)
        let totali = regole.totali(di: stato.gruppi[battaglia.gruppoGiocatore]!.composizione)
        XCTAssertEqual(totali, [Reparto(archetipo: "fanteria_pesante", atomi: 14),
                                Reparto(archetipo: "fanteria_leggera", atomi: 12, ripartizione: [6, 6])])
        XCTAssertEqual(totali.map(regole.resti), [2, 0], "i resti di una specie non bastano mai a un assetto")
        // Una specie che ha migliorato una parte dei suoi è due specie: non si sommano.
        let distinte = regole.totali(di: [Reparto(archetipo: "fanteria_pesante", atomi: 7),
                                           Reparto(archetipo: "fanteria_pesante", atomi: 7, miglioramento: "addestramento_mirato")])
        XCTAssertEqual(distinte.map(\.atomi), [7, 7])
        // Gli sciami di due reparti che insieme non sono una ripartizione ammessa — uno sciame da otto e un
        // reparto di sette lasciato a sé, cioè uno da quattro e tre fuori, che con gli altri fanno… — si
        // rifanno da sé sul totale.
        let rifatti = regole.totali(di: [Reparto(archetipo: "fanteria_pesante", atomi: 11, ripartizione: [8]),
                                          Reparto(archetipo: "fanteria_pesante", atomi: 7)])
        XCTAssertEqual(rifatti, [Reparto(archetipo: "fanteria_pesante", atomi: 18)],
                       "otto più quattro lascerebbero fuori sei atomi, che bastano a uno sciame: il totale si raggruppa da sé")
        XCTAssertEqual(regole.effettiva(rifatti[0]), [4, 4, 4, 4])
    }

    func test_01_4_10_i_resti_non_scendono_in_campo() throws {
        let (stato, battaglia) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 23),
                                                    Reparto(archetipo: "cavalleria_manovrata", atomi: 2)],
                                              suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let s = scenario(stato, battaglia)
        XCTAssertEqual(forma(s.deckGiocatore), ["fanteria_pesante:4x5"], "tre fanti e due cavalieri restano fuori")
        XCTAssertEqual(s.deckGiocatore.reduce(0) { $0 + Int($1.atomi) * $1.esemplari }, 20)
    }

    // MARK: - Il gruppo pesante della mappa media non resta più fermo per la sua mole

    /// Fino alla build 33 il gruppo di ventiquattro fanti pesanti e dodici cavalieri schierava un reparto
    /// solo, nel primo turno, e non poteva fare un passo (RDA-191). Con gli assetti ogni suo sciame scende in
    /// campo in qualunque turno e avanza pagando il proprio passo, senza la regola del passo che spende il
    /// turno; e lo stesso vale comunque sia stato riordinato.
    func test_01_4_7_ogni_sciame_del_gruppo_pesante_scende_in_campo_e_avanza_col_volume_di_un_turno() throws {
        let formato = try XCTUnwrap(valori.formati["cento"])
        let regole = RegoleDegliAssetti(valori.assetti)
        for composizione in [pesante,
                             [Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [16, 8]),
                              Reparto(archetipo: "cavalleria_manovrata", atomi: 12, ripartizione: [9, 3])],
                             [Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12]),
                              Reparto(archetipo: "cavalleria_manovrata", atomi: 12, ripartizione: [6, 6])]] {
            XCTAssertEqual(regole.schierabili(composizione), 36, "nessun atomo resta fuori")
            let (stato, battaglia) = try campagna(mio: composizione, suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
            var sb = try FabbricaBattaglia.crea(scenario: scenario(stato, battaglia), valori: valori).0
            // Dal secondo turno in poi, col solo volume base: ogni elemento del mazzo si piazza.
            sb = motore.applica(.fineTurno, parte: .giocatore, stato: sb).0
            sb = motore.applica(.fineTurno, parte: .avversario, stato: sb).0
            XCTAssertEqual(sb.bilancio[.giocatore]?.baseTurno, formato.budgetVolumeBase)
            for (indice, elemento) in (sb.deck[.giocatore] ?? []).enumerated() {
                var prova = sb
                prova.bilancio[.giocatore]?.riportoEntrante = 0
                prova = motore.applica(.seleziona(indiceDeck: indice), parte: .giocatore, stato: prova).0
                let cella = Cella(riga: 10, colonna: 5)
                XCTAssertTrue(motore.valida(.piazza(cella: cella), parte: .giocatore, stato: prova).eValido,
                              "\(elemento.archetipo) da \(elemento.atomi): si piazza col volume base")
                prova = motore.applica(.piazza(cella: cella), parte: .giocatore, stato: prova).0
                // Il turno dopo, col solo volume base, fa un passo in avanti pagandolo.
                prova = motore.applica(.fineTurno, parte: .giocatore, stato: prova).0
                prova = motore.applica(.fineTurno, parte: .avversario, stato: prova).0
                prova.bilancio[.giocatore]?.riportoEntrante = 0
                let sciame = try XCTUnwrap(prova.sciamiOrdinati.first { $0.parte == .giocatore })
                let avanti = try XCTUnwrap(prova.griglia.vicini(di: sciame.posizione).filter { $0.riga == 9 }.sorted().first)
                let costi = try XCTUnwrap(motore.valida(.muovi(sciame: sciame.id, percorso: [avanti]), parte: .giocatore, stato: prova).costi,
                                          "\(elemento.archetipo) da \(elemento.atomi): avanza")
                XCTAssertFalse(costi.tuttoIlTurno, "\(elemento.archetipo) da \(elemento.atomi): paga il proprio passo, non spende il turno")
            }
        }
    }

    /// Due gruppi pesanti, uno contro l'altro, coi due tattici: tutti gli sciami scendono in campo, la
    /// battaglia si combatte e si conclude, nessuno esce per uno stallo e nessun passo spende il turno intero.
    func test_01_4_7_due_gruppi_pesanti_si_combattono_senza_stallo_e_senza_passi_che_spendono_il_turno() throws {
        for primo in Parte.allCases {
            let (stato, battaglia) = try campagna(mio: pesante, suo: pesante, primo: primo)
            var sb = try FabbricaBattaglia.crea(scenario: scenario(stato, battaglia), valori: valori).0
            let ufficiale = try XCTUnwrap(valori.ufficiali["ufficiale_prova"])
            let tattici: [Parte: TatticoBattaglia] = [
                .giocatore: TatticoBattaglia(motore: motore, ufficiale: ufficiale, parte: .giocatore),
                .avversario: TatticoBattaglia(motore: motore, ufficiale: ufficiale, parte: .avversario)]
            var passi = 0, stalli = 0, passiDiTuttoIlTurno = 0
            var scesi: [Parte: Set<IdSciame>] = [:]
            while sb.esito == nil, sb.giro <= 400, passi < 40_000 {
                passi += 1
                let parte = sb.parteDiTurno
                let decisione = tattici[parte]!.decisione(stato: sb)
                if decisione.perStallo { stalli += 1 }
                if case .muovi = decisione.comando,
                   motore.valida(decisione.comando, parte: parte, stato: sb).costi?.tuttoIlTurno == true { passiDiTuttoIlTurno += 1 }
                sb = motore.applica(decisione.comando, parte: parte, stato: sb).0
                for sciame in sb.sciami.values { scesi[sciame.parte, default: []].insert(sciame.id) }
            }
            XCTAssertNotNil(sb.esito, "\(primo): la battaglia si conclude")
            XCTAssertEqual(stalli, 0, "\(primo)")
            XCTAssertEqual(passiDiTuttoIlTurno, 0, "\(primo): nessuno sciame è troppo ingombrante")
            XCTAssertEqual(scesi[.giocatore]?.count, 10, "\(primo): sei sciami di fanti e quattro di cavalieri")
            XCTAssertEqual(scesi[.avversario]?.count, 10, "\(primo)")
            XCTAssertGreaterThan(sb.perditeSubite[.giocatore] ?? 0, 0, "\(primo)")
            XCTAssertGreaterThan(sb.perditeSubite[.avversario] ?? 0, 0, "\(primo)")
        }
    }

    // MARK: - Il ritorno: i totali, i resti, la ripartizione

    /// Chiude la battaglia com'è, con l'esito dato, e ne ricava il ritorno in campagna.
    private func ritorno(_ stato: StatoCampagna, _ battaglia: BattagliaInSospeso, sconfitto: Parte,
                         modifica: (inout StatoBattaglia) -> Void = { _ in }) throws -> EsitoInCampagna {
        var sb = try FabbricaBattaglia.crea(scenario: scenario(stato, battaglia), valori: valori).0
        modifica(&sb)
        sb.esito = EsitoBattaglia(sconfitto: sconfitto, modo: .ritirataCompiuta, turni: 3)
        return PonteCampagnaBattaglia.esito(da: sb, per: battaglia, stato: stato, valori: valori)
    }

    func test_01_4_10_i_resti_tornano_nei_totali_con_chi_ha_ancora_qualcosa_di_schierabile() throws {
        let (stato, battaglia) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 23)],
                                              suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        // Il giocatore perde uno dei suoi cinque sciami: tornano sedici atomi degli sciami e i tre resti.
        let esito = try ritorno(stato, battaglia, sconfitto: .avversario) { sb in sb.deck[.giocatore]![0].esemplari = 4 }
        XCTAssertEqual(esito.composizione(di: .giocatore), [Reparto(archetipo: "fanteria_pesante", atomi: 19)])
        // Con diciannove atomi: quattro sciami da quattro, e tre fuori.
        let regole = RegoleDegliAssetti(valori.assetti)
        XCTAssertEqual(regole.effettiva(esito.composizione(di: .giocatore)[0]), [4, 4, 4, 4])
        XCTAssertEqual(regole.resti(esito.composizione(di: .giocatore)[0]), 3)
    }

    /// Chi non ha più nulla di ciò che era schierabile è annientato, e i suoi resti con lui: i resti non
    /// tengono in vita un gruppo che non può più formare uno sciame.
    func test_01_15_2_3_chi_perde_tutti_gli_sciami_e_annientato_con_i_suoi_resti() throws {
        let (stato, battaglia) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 23)],
                                              suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let esito = try ritorno(stato, battaglia, sconfitto: .giocatore) { sb in sb.deck[.giocatore] = [] }
        XCTAssertEqual(esito.composizione(di: .giocatore), [], "tre fanti di guardia non sono un gruppo")
        XCTAssertNil(esito.posizione(di: .giocatore))
        XCTAssertNil(esito.dispersi(di: .giocatore), "nessuno è tornato dal campo: è un annientamento, non una dispersione")
        XCTAssertNil(esito.dispersi(di: .avversario))
    }

    /// Chi torna dalla battaglia con atomi che non bastano più a formare nemmeno uno sciame lascia la mappa:
    /// non resta sulla mappa un gruppo armato che non può combattere. I suoi uomini però non sono perduti
    /// (01 §4.10.2, decisione del titolare del 5 dicembre 2026; incarico 34): l'esito porta i loro reparti,
    /// coi loro tratti, perché rientrino in patria.
    func test_01_4_10_2_chi_torna_senza_atomi_a_sufficienza_per_uno_sciame_lascia_la_mappa_e_i_suoi_uomini_rientrano() throws {
        let (stato, battaglia) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 8)],
                                              suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        // Al giocatore resta in campo uno sciame ridotto a tre atomi: meno dell'assetto più piccolo, quattro.
        func esito(atomiRimasti: Int64, sconfitto: Parte) throws -> EsitoInCampagna {
            try ritorno(stato, battaglia, sconfitto: sconfitto) { sb in
                sb.deck[.giocatore] = []
                sb.sciami[IdSciame(90)] = Sciame(id: IdSciame(90), parte: .giocatore, archetipo: "fanteria_pesante",
                                                 protezione: .antiSaturazione, lettera: 1, atomiIniziali: 4,
                                                 serbatoio: atomiRimasti * 140, munizioni: 0,
                                                 posizione: Cella(riga: 10, colonna: 5), azioneSpesa: false, rinforzo: false)
            }
        }
        XCTAssertEqual(try esito(atomiRimasti: 3, sconfitto: .giocatore).composizione(di: .giocatore), [])
        XCTAssertEqual(try esito(atomiRimasti: 3, sconfitto: .avversario).composizione(di: .giocatore), [],
                       "vale anche per chi ha vinto: tre fanti non sono un gruppo")
        XCTAssertNil(try esito(atomiRimasti: 3, sconfitto: .avversario).posizione(di: .giocatore))
        // L'esito DICHIARA la dispersione, con quanti erano: la campagna lo dirà a chi gioca.
        XCTAssertEqual(try esito(atomiRimasti: 3, sconfitto: .giocatore).dispersi(di: .giocatore), 3)
        XCTAssertEqual(try esito(atomiRimasti: 3, sconfitto: .avversario).dispersi(di: .giocatore), 3)
        XCTAssertNil(try esito(atomiRimasti: 3, sconfitto: .avversario).dispersi(di: .avversario))
        // E porta i loro REPARTI, che rientrano in patria: la composizione è vuota, gli uomini no.
        XCTAssertEqual(try esito(atomiRimasti: 3, sconfitto: .giocatore).rientrati(di: .giocatore),
                       [Reparto(archetipo: "fanteria_pesante", atomi: 3)])
        XCTAssertEqual(try esito(atomiRimasti: 3, sconfitto: .avversario).rientrati(di: .giocatore),
                       [Reparto(archetipo: "fanteria_pesante", atomi: 3)], "anche per chi ha vinto")
        XCTAssertNil(try esito(atomiRimasti: 3, sconfitto: .avversario).rientrati(di: .avversario))
        XCTAssertEqual(try esito(atomiRimasti: 4, sconfitto: .giocatore).composizione(di: .giocatore),
                       [Reparto(archetipo: "fanteria_pesante", atomi: 4)], "quattro bastano a uno sciame")
        XCTAssertNil(try esito(atomiRimasti: 4, sconfitto: .giocatore).dispersi(di: .giocatore))
        XCTAssertNil(try esito(atomiRimasti: 4, sconfitto: .giocatore).rientrati(di: .giocatore))
        // Coi loro TRATTI: il miglioramento e l'anno di leva restano, perché in patria il mantenimento e i
        // miglioramenti li distinguono; la ripartizione no, perché quegli atomi non formano uno sciame.
        let (veterani, quarta) = try campagna(
            mio: [Reparto(archetipo: "fanteria_pesante", atomi: 8, miglioramento: "addestramento_mirato", leva: 2,
                          ripartizione: [8])],
            suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let coiTratti = try ritorno(veterani, quarta, sconfitto: .giocatore) { sb in
            sb.deck[.giocatore] = []
            sb.sciami[IdSciame(90)] = Sciame(id: IdSciame(90), parte: .giocatore, archetipo: "fanteria_pesante",
                                             protezione: .antiSaturazione, lettera: 1, atomiIniziali: 8,
                                             serbatoio: 2 * 140, munizioni: 0,
                                             posizione: Cella(riga: 10, colonna: 5), azioneSpesa: false, rinforzo: false,
                                             miglioramento: "addestramento_mirato", leva: 2)
        }
        XCTAssertEqual(coiTratti.composizione(di: .giocatore), [])
        XCTAssertEqual(coiTratti.rientrati(di: .giocatore),
                       [Reparto(archetipo: "fanteria_pesante", atomi: 2, miglioramento: "addestramento_mirato", leva: 2)])
        // Chi ha un altro reparto che forma sciami conserva anche i pochi dell'altro, come resti.
        let (misto, altra) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 8),
                                                Reparto(archetipo: "fanteria_leggera", atomi: 6)],
                                          suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let tornato = try ritorno(misto, altra, sconfitto: .avversario) { sb in
            sb.deck[.giocatore] = sb.deck[.giocatore]!.filter { $0.archetipo == "fanteria_leggera" }
            sb.sciami[IdSciame(90)] = Sciame(id: IdSciame(90), parte: .giocatore, archetipo: "fanteria_pesante",
                                             protezione: .antiSaturazione, lettera: 1, atomiIniziali: 4,
                                             serbatoio: 2 * 140, munizioni: 0,
                                             posizione: Cella(riga: 10, colonna: 5), azioneSpesa: false, rinforzo: false)
        }
        XCTAssertEqual(tornato.composizione(di: .giocatore), [Reparto(archetipo: "fanteria_leggera", atomi: 6),
                                                              Reparto(archetipo: "fanteria_pesante", atomi: 2)])
        XCTAssertNil(tornato.dispersi(di: .giocatore))
        XCTAssertNil(tornato.rientrati(di: .giocatore), "chi resta un gruppo tiene con sé i propri resti")
        // I superstiti si contano coi resti: uno sciame ridotto a un atomo e tre atomi rimasti fuori sono
        // quattro, e bastano a uno sciame.
        let (coiResti, terza) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 7)],
                                             suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let insieme = try ritorno(coiResti, terza, sconfitto: .avversario) { sb in
            sb.deck[.giocatore] = []
            sb.sciami[IdSciame(90)] = Sciame(id: IdSciame(90), parte: .giocatore, archetipo: "fanteria_pesante",
                                             protezione: .antiSaturazione, lettera: 1, atomiIniziali: 4,
                                             serbatoio: 1 * 140, munizioni: 0,
                                             posizione: Cella(riga: 10, colonna: 5), azioneSpesa: false, rinforzo: false)
        }
        XCTAssertEqual(insieme.composizione(di: .giocatore), [Reparto(archetipo: "fanteria_pesante", atomi: 4)])
        XCTAssertNil(insieme.dispersi(di: .giocatore))
    }

    /// La campagna applica il ritorno in patria dicendolo (01 §4.10.2; decisione del titolare del 5 dicembre
    /// 2026; incarico 34): il gruppo lascia subito la mappa, un evento lo dichiara dopo l'esito della battaglia
    /// col nome, gli atomi e il ritorno, quello di un gruppo del giocatore entra nel registro, e i suoi uomini
    /// restano nello stato della campagna fino alla conclusione, quando tornano coi superstiti.
    func test_01_4_10_2_il_ritorno_in_patria_si_dichiara_dopo_l_esito_e_quello_dei_propri_entra_nel_registro() throws {
        let (stato, battaglia) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 8)],
                                              suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let campagna = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
        let mio = stato.gruppi[battaglia.gruppoGiocatore]!, suo = stato.gruppi[battaglia.gruppoAvversario]!
        func applica(_ esito: EsitoInCampagna) -> (StatoCampagna, [EventoCampagna]) {
            var dopo = stato
            let eventi = campagna.applicaEsitoInCampagna(esito, in: &dopo)
            return (dopo, eventi)
        }
        func ritorni(_ eventi: [EventoCampagna]) -> [EventoCampagna] {
            eventi.filter { if case .superstitiRientrati = $0 { return true } else { return false } }
        }
        func esito(mioRimasti: Int64, suoiRimasti: Int64) throws -> EsitoInCampagna {
            try ritorno(stato, battaglia, sconfitto: .avversario) { sb in
                sb.deck[.giocatore] = []; sb.deck[.avversario] = []
                sb.sciami[IdSciame(90)] = Sciame(id: IdSciame(90), parte: .giocatore, archetipo: "fanteria_pesante",
                                                 protezione: .antiSaturazione, lettera: 1, atomiIniziali: 4,
                                                 serbatoio: mioRimasti * 140, munizioni: 0,
                                                 posizione: Cella(riga: 10, colonna: 5), azioneSpesa: false, rinforzo: false)
                if suoiRimasti > 0 {
                    sb.sciamiEvacuati = [Sciame(id: IdSciame(91), parte: .avversario, archetipo: "fanteria_leggera",
                                                protezione: .antiSaturazione, lettera: 1, atomiIniziali: 3,
                                                serbatoio: suoiRimasti * 100, munizioni: 0,
                                                posizione: Cella(riga: 1, colonna: 5), azioneSpesa: false, rinforzo: false)]
                }
            }
        }
        // Il giocatore vince con tre fanti pesanti: lascia la mappa e rientra in patria, e lo si dice dopo l'esito.
        let (dopo, eventi) = applica(try esito(mioRimasti: 3, suoiRimasti: 3))
        XCTAssertNil(dopo.gruppi[mio.id], "lascia subito la mappa")
        XCTAssertNotNil(dopo.gruppi[suo.id], "tre fanti leggeri sono uno sciame: l'avversario ripiega")
        XCTAssertEqual(Array(eventi.prefix(2)), [
            .battagliaConclusa(casella: battaglia.casella, giocatoreSconfitto: false),
            .superstitiRientrati(gruppo: mio.id, nome: mio.nome, parte: .giocatore, casella: battaglia.casella, atomi: 3)])
        XCTAssertEqual(dopo.registro.map(\.fatto), [
            .battagliaConclusa(casella: battaglia.casella, giocatoreSconfitto: false),
            .superstitiRientrati(gruppo: mio.nome, casella: battaglia.casella, atomi: 3)])
        // I suoi uomini non sono perduti: restano nella campagna, col nome del gruppo e i loro tratti, finché
        // la conclusione non li riporta al regno coi superstiti.
        XCTAssertEqual(dopo.rientratiInPatria, [
            RientroInPatria(parte: .giocatore, nome: mio.nome, categoria: .armato,
                            composizione: [Reparto(archetipo: "fanteria_pesante", atomi: 3)])])
        XCTAssertNotEqual(dopo.impronta(), {
            var senza = dopo; senza.rientratiInPatria = nil; return senza.impronta() }(),
            "due campagne che differiscono per gli uomini che rientrano non sono lo stesso stato")
        // I superstiti avversari troppo pochi: l'evento c'è e arriva al giocatore, il registro non lo annota, e
        // i suoi uomini rientrano nel suo regno.
        let (dopoSuo, eventiSuo) = applica(try esito(mioRimasti: 4, suoiRimasti: 2))
        XCTAssertNil(dopoSuo.gruppi[suo.id])
        XCTAssertEqual(ritorni(eventiSuo), [
            .superstitiRientrati(gruppo: suo.id, nome: suo.nome, parte: .avversario, casella: battaglia.casella, atomi: 2)])
        XCTAssertEqual(ritorni(campagna.proiettaPerIlGiocatore(eventiSuo, stato: dopoSuo)).count, 1,
                       "un gruppo avversario non sparisce in silenzio davanti al giocatore")
        XCTAssertEqual(dopoSuo.registro.map(\.fatto), [.battagliaConclusa(casella: battaglia.casella, giocatoreSconfitto: false)])
        XCTAssertEqual(dopoSuo.rientratiInPatria, [
            RientroInPatria(parte: .avversario, nome: suo.nome, categoria: .armato,
                            composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 2)])])
        // Chi è annientato sul campo non rientra: nessun evento in più, nessun uomo da riportare.
        let (dopoAnnientato, eventiAnnientato) = applica(try esito(mioRimasti: 4, suoiRimasti: 0))
        XCTAssertEqual(ritorni(eventiAnnientato), [])
        XCTAssertNil(dopoAnnientato.rientratiInPatria)
        // E l'esito si rigioca: la riga del giornale porta i reparti, e una riga senza ritorno non porta nulla.
        let riga = try JSONEncoder().encode(try esito(mioRimasti: 3, suoiRimasti: 3))
        let riletta = try JSONDecoder().decode(EsitoInCampagna.self, from: riga)
        XCTAssertEqual(riletta.dispersi(di: .giocatore), 3)
        XCTAssertEqual(riletta.rientrati(di: .giocatore), [Reparto(archetipo: "fanteria_pesante", atomi: 3)])
        let senza = String(decoding: try JSONEncoder().encode(try esito(mioRimasti: 4, suoiRimasti: 3)), as: UTF8.self)
        XCTAssertFalse(senza.contains("dispersi") || senza.contains("rientrati"),
                       "senza ritorno la riga è quella di sempre, campo per campo")
    }

    /// Una riga di esito scritta dalla build 34, quando i superstiti troppo pochi si disperdevano, porta il solo
    /// numero dei dispersi e non i loro reparti: rigiocata, dà la campagna di allora — il gruppo lascia la
    /// mappa, il registro dice che si è disperso, e nessun uomo resta da riportare —, sicché un giornale della
    /// build 34 si rigioca identico (lo schema del giornale di campagna resta 9).
    func test_01_4_10_2_una_riga_della_build_34_senza_i_reparti_si_rigioca_com_era() throws {
        let (stato, battaglia) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 8)],
                                              suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let mio = stato.gruppi[battaglia.gruppoGiocatore]!, suo = stato.gruppi[battaglia.gruppoAvversario]!
        let rigaDellaBuild34 = EsitoInCampagna(
            identificatore: battaglia.identificatore, casella: battaglia.casella, sconfitto: .avversario,
            modo: .ritirataCompiuta, gruppoGiocatore: mio.id, gruppoAvversario: suo.id,
            composizioneGiocatore: [], composizioneAvversario: [Reparto(archetipo: "fanteria_leggera", atomi: 3)],
            posizioneGiocatore: nil, posizioneAvversario: battaglia.casella, dispersiGiocatore: 3)
        var dopo = stato
        let eventi = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna).applicaEsitoInCampagna(rigaDellaBuild34, in: &dopo)
        XCTAssertNil(dopo.gruppi[mio.id])
        XCTAssertEqual(dopo.registro.map(\.fatto), [
            .battagliaConclusa(casella: battaglia.casella, giocatoreSconfitto: false),
            .superstitiDispersi(gruppo: mio.nome, casella: battaglia.casella)])
        XCTAssertNil(dopo.rientratiInPatria, "la build 34 non li riportava")
        XCTAssertFalse(eventi.contains { if case .superstitiRientrati = $0 { return true } else { return false } })
    }

    /// Un gruppo che non può formare nemmeno uno sciame, costretto a battaglia, è annientato al primo
    /// comando: non ha nulla da schierare.
    func test_01_4_10_un_gruppo_di_soli_resti_costretto_a_battaglia_e_annientato() throws {
        let (stato, battaglia) = try campagna(mio: [Reparto(archetipo: "fanteria_pesante", atomi: 3)],
                                              suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)], primo: .avversario)
        var sb = try FabbricaBattaglia.crea(scenario: scenario(stato, battaglia), valori: valori).0
        XCTAssertEqual(sb.deck[.giocatore], [])
        sb = motore.applica(.seleziona(indiceDeck: 0), parte: .avversario, stato: sb).0
        XCTAssertEqual(sb.esito, EsitoBattaglia(sconfitto: .giocatore, modo: .annientamento, turni: 1))
        let esito = PonteCampagnaBattaglia.esito(da: sb, per: battaglia, stato: stato, valori: valori)
        XCTAssertEqual(esito.composizione(di: .giocatore), [])
        XCTAssertEqual(esito.composizione(di: .avversario), [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
    }

    /// Uno sciame ridotto non conserva identità fra una battaglia e l'altra (01 §4.11): il reparto che ha
    /// perso atomi torna a raggrupparsi da sé; quello che non ne ha persi conserva la propria ripartizione.
    func test_01_4_11_chi_ha_perso_atomi_si_raggruppa_da_se_e_chi_non_ne_ha_persi_conserva_la_ripartizione() throws {
        let (stato, battaglia) = try campagna(
            mio: [Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12]),
                  Reparto(archetipo: "cavalleria_manovrata", atomi: 12, ripartizione: [6, 6])],
            suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        // Va perduto uno dei due sciami di cavalleria; la fanteria è intatta.
        let esito = try ritorno(stato, battaglia, sconfitto: .avversario) { sb in
            let indice = sb.deck[.giocatore]!.firstIndex { $0.archetipo == "cavalleria_manovrata" }!
            sb.deck[.giocatore]![indice].esemplari = 1
        }
        XCTAssertEqual(esito.composizione(di: .giocatore), [
            Reparto(archetipo: "cavalleria_manovrata", atomi: 6),
            Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12])])
        XCTAssertEqual(RegoleDegliAssetti(valori.assetti).effettiva(esito.composizione(di: .giocatore)[0]), [3, 3],
                       "sei cavalieri, raggruppati nell'assetto più piccolo")
    }

    /// Due reparti della stessa specie — dopo una riunione — tornano come un totale solo, coi loro sciami se
    /// nessuno è stato ridotto, e raggruppati da sé se il totale ha perso atomi.
    func test_01_15_7_due_reparti_della_stessa_specie_tornano_come_un_totale_solo() throws {
        let (stato, battaglia) = try campagna(
            mio: [Reparto(archetipo: "fanteria_pesante", atomi: 12, ripartizione: [12]),
                  Reparto(archetipo: "fanteria_pesante", atomi: 12, ripartizione: [12])],
            suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        XCTAssertEqual(forma(scenario(stato, battaglia).deckGiocatore), ["fanteria_pesante:12x2"])
        let intatto = try ritorno(stato, battaglia, sconfitto: .avversario)
        XCTAssertEqual(intatto.composizione(di: .giocatore), [Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12])])
        let ridotto = try ritorno(stato, battaglia, sconfitto: .avversario) { sb in sb.deck[.giocatore]![0].esemplari = 1 }
        XCTAssertEqual(ridotto.composizione(di: .giocatore), [Reparto(archetipo: "fanteria_pesante", atomi: 12)])
    }
}
