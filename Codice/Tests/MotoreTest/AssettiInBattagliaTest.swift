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

    /// Due reparti della stessa specie — dopo una riunione — tornano come un totale solo, che si raggruppa
    /// da sé: la ripartizione era di ciascuno dei due, non del totale.
    func test_01_15_7_due_reparti_della_stessa_specie_tornano_come_un_totale_raggruppato_da_se() throws {
        let (stato, battaglia) = try campagna(
            mio: [Reparto(archetipo: "fanteria_pesante", atomi: 12, ripartizione: [12]),
                  Reparto(archetipo: "fanteria_pesante", atomi: 12, ripartizione: [12])],
            suo: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])
        let esito = try ritorno(stato, battaglia, sconfitto: .avversario)
        XCTAssertEqual(esito.composizione(di: .giocatore), [Reparto(archetipo: "fanteria_pesante", atomi: 24)])
    }
}
