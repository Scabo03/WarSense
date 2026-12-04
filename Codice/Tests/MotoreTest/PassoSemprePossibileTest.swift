import XCTest
import Motore
import Dati
import Contenuti

/// IL PASSO SEMPRE POSSIBILE (01 §9.5.0.4; decisione del titolare del 25 novembre 2026, incarico 33): un
/// reparto può sempre fare un passo di una cella spendendo tutto il volume del turno, anche quando il passo
/// costerebbe più del volume disponibile. Un reparto troppo ingombrante si muove lento, ma non resta
/// immobile. Vale identica per le due parti, e il tattico la usa.
final class PassoSemprePossibileTest: XCTestCase {

    private func valori() throws -> ValoriDiGioco { try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica) }

    private func battaglia(_ valori: ValoriDiGioco, giocatore: [(String, Int64)], avversario: [(String, Int64)],
                           primo: Parte = .giocatore, ostacoli: [Cella] = []) throws -> StatoBattaglia {
        func mazzo(_ elementi: [(String, Int64)]) -> [ScenarioBattaglia.ElementoScenario] {
            elementi.map { .init(archetipo: $0.0, protezione: .antiSaturazione, atomi: $0.1, esemplari: 1) }
        }
        return try FabbricaBattaglia.crea(scenario: ScenarioBattaglia(
            formato: "cento", caratteristica: "campo_aperto", ostacoli: ostacoli, primoOccupante: primo, imboscata: false,
            deckGiocatore: mazzo(giocatore), deckAvversario: mazzo(avversario), ufficialeAvversario: "ufficiale_prova"),
            valori: valori).0
    }

    /// Un campo già schierato, dal secondo turno di ciascuno in poi: nessuna riserva, il volume di un turno
    /// pieno col riporto, tutti i reparti con l'azione da spendere.
    private func campo(_ valori: ValoriDiGioco, turno: Parte, giro: Int = 8, ostacoli: [Cella] = [],
                       _ posti: [(parte: Parte, archetipo: String, atomi: Int64, riga: Int, colonna: Int)]) throws -> StatoBattaglia {
        var stato = try battaglia(valori, giocatore: [("fanteria_leggera", 6)], avversario: [("fanteria_leggera", 6)],
                                  ostacoli: ostacoli)
        let formato = try XCTUnwrap(valori.formati["cento"])
        let motore = MotoreBattaglia(valori: valori)
        for _ in Parte.allCases { stato = motore.applica(.fineTurno, parte: stato.parteDiTurno, stato: stato).0 }
        stato.deck = [.giocatore: [], .avversario: []]
        stato.selezione = [:]
        for posto in posti {
            let id = IdSciame(stato.prossimoIdSciame)
            stato.prossimoIdSciame += 1
            let archetipo = try XCTUnwrap(valori.archetipi[IdentificatoreDati(stringLiteral: posto.archetipo)])
            stato.sciami[id] = Sciame(id: id, parte: posto.parte, archetipo: IdentificatoreDati(stringLiteral: posto.archetipo),
                                      protezione: .antiSaturazione, lettera: id.numero, atomiIniziali: posto.atomi,
                                      serbatoio: posto.atomi * archetipo.puntiVitaPerAtomo, munizioni: archetipo.dotazioneMunizioni,
                                      posizione: Cella(riga: posto.riga, colonna: posto.colonna), azioneSpesa: false, rinforzo: false)
            stato.forzeImpegnate[posto.parte, default: 0] += posto.atomi * archetipo.puntiVitaPerAtomo
        }
        stato.giro = giro
        stato.parteDiTurno = turno
        stato.turniGiocati = [.giocatore: giro, .avversario: giro]
        for parte in Parte.allCases {
            stato.bilancio[parte]?.baseTurno = formato.budgetVolumeBase
            stato.bilancio[parte]?.riportoEntrante = formato.quotaRiporto.applicato(a: formato.budgetVolumeBase)
            stato.bilancio[parte]?.spesa = 0
        }
        return stato
    }

    private func tattici(_ motore: MotoreBattaglia) throws -> [Parte: TatticoBattaglia] {
        let ufficiale = try XCTUnwrap(motore.valori.ufficiali["ufficiale_prova"])
        return [.giocatore: TatticoBattaglia(motore: motore, ufficiale: ufficiale, parte: .giocatore),
                .avversario: TatticoBattaglia(motore: motore, ufficiale: ufficiale, parte: .avversario)]
    }

    private func sciame(_ stato: StatoBattaglia, _ parte: Parte, _ archetipo: String) throws -> Sciame {
        try XCTUnwrap(stato.sciamiOrdinati.first { $0.parte == parte && $0.archetipo == IdentificatoreDati(stringLiteral: archetipo) })
    }

    // MARK: - La regola

    /// Ventiquattro fanti pesanti: il passo in avanti costa 380 e il turno pieno ne ha 330. A volume intatto
    /// il passo è ammesso, costa tutto il volume del turno e lo dichiara; applicato, non resta nulla.
    func test_01_9_5_0_4_un_reparto_troppo_ingombrante_fa_un_passo_spendendo_tutto_il_volume_del_turno() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let stato = try campo(motore.valori, turno: .giocatore, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.avversario, "fanteria_leggera", 6, 1, 5)])
        let pesante = try sciame(stato, .giocatore, "fanteria_pesante")
        let avanti = Cella(riga: 9, colonna: 5)
        let ordinario = motore.costo(archetipo: pesante.archetipo, atomi: pesante.atomiIniziali, cella: avanti,
                                     parte: .giocatore, stato: stato)
        let disponibile = try XCTUnwrap(stato.bilancio[.giocatore]).disponibile
        XCTAssertGreaterThan(ordinario, disponibile, "la premessa: il passo costa più del volume del turno")

        let comando = ComandoBattaglia.muovi(sciame: pesante.id, percorso: [avanti])
        let costi = try XCTUnwrap(motore.valida(comando, parte: .giocatore, stato: stato).costi,
                                  "il passo è sempre possibile a volume intatto")
        XCTAssertEqual(costi.volume, disponibile, "costa tutto il volume del turno, riporto compreso")
        XCTAssertEqual(costi.residuoDopo, 0)
        XCTAssertTrue(costi.tuttoIlTurno, "e lo dichiara prima della conferma")

        let (dopo, eventi) = motore.applica(comando, parte: .giocatore, stato: stato)
        XCTAssertEqual(dopo.sciami[pesante.id]?.posizione, avanti)
        XCTAssertEqual(dopo.bilancio[.giocatore]?.disponibile, 0)
        XCTAssertTrue(eventi.contains { evento in
            if case .spostamentoEseguito(_, let id, _, _, let a, let costo, let residuo) = evento {
                return id == pesante.id && a == avanti && costo == disponibile && residuo == 0
            }
            return false
        })
    }

    /// La regola vale identica per le due parti.
    func test_01_9_5_0_4_la_regola_vale_identica_per_l_avversario() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let stato = try campo(motore.valori, turno: .avversario, [
            (.giocatore, "fanteria_leggera", 6, 10, 5), (.avversario, "fanteria_pesante", 24, 1, 5)])
        let pesante = try sciame(stato, .avversario, "fanteria_pesante")
        let comando = ComandoBattaglia.muovi(sciame: pesante.id, percorso: [Cella(riga: 2, colonna: 5)])
        let costi = try XCTUnwrap(motore.valida(comando, parte: .avversario, stato: stato).costi)
        XCTAssertTrue(costi.tuttoIlTurno)
        XCTAssertEqual(costi.volume, stato.bilancio[.avversario]?.disponibile)
        XCTAssertEqual(costi.residuoDopo, 0)
    }

    /// Il passo che spende tutto il turno vuole il volume del turno intatto: speso anche poco, non si offre
    /// più, e il motivo è quello di sempre.
    func test_01_9_5_0_4_speso_anche_poco_il_passo_di_tutto_il_turno_non_c_e_piu() throws {
        let motore = MotoreBattaglia(valori: try valori())
        var stato = try campo(motore.valori, turno: .giocatore, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.giocatore, "fanteria_leggera", 6, 10, 2),
            (.avversario, "fanteria_leggera", 6, 1, 5)])
        let pesante = try sciame(stato, .giocatore, "fanteria_pesante")
        let leggera = try sciame(stato, .giocatore, "fanteria_leggera")
        stato = motore.applica(.muovi(sciame: leggera.id, percorso: [Cella(riga: 9, colonna: 2)]),
                               parte: .giocatore, stato: stato).0
        XCTAssertGreaterThan(try XCTUnwrap(stato.bilancio[.giocatore]).spesa, 0)
        let esito = motore.valida(.muovi(sciame: pesante.id, percorso: [Cella(riga: 9, colonna: 5)]),
                                  parte: .giocatore, stato: stato)
        XCTAssertEqual(esito.motivo, .volumeInsufficiente)
    }

    /// Dopo il passo che ha speso tutto il turno, in quel turno non si sposta né si schiera altro; l'ingaggio,
    /// che non costa volume (01 §9.5.0.1), resta. Al turno dopo non c'è riporto.
    func test_01_9_5_0_4_dopo_il_passo_non_si_sposta_ne_si_schiera_altro_e_non_resta_riporto() throws {
        let motore = MotoreBattaglia(valori: try valori())
        var stato = try campo(motore.valori, turno: .giocatore, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.giocatore, "fanteria_leggera", 6, 4, 2),
            (.avversario, "fanteria_leggera", 6, 3, 2)])
        stato.deck[.giocatore] = [ElementoDeck(archetipo: "fanteria_leggera", protezione: .antiSaturazione, atomi: 1, esemplari: 1)]
        stato.selezione[.giocatore] = 0
        let pesante = try sciame(stato, .giocatore, "fanteria_pesante")
        let leggera = try sciame(stato, .giocatore, "fanteria_leggera")
        let nemico = try sciame(stato, .avversario, "fanteria_leggera")
        XCTAssertTrue(motore.valida(.piazza(cella: Cella(riga: 10, colonna: 1)), parte: .giocatore, stato: stato).eValido,
                      "la premessa: prima del passo si può schierare")
        stato = motore.applica(.muovi(sciame: pesante.id, percorso: [Cella(riga: 9, colonna: 5)]),
                               parte: .giocatore, stato: stato).0
        XCTAssertFalse(motore.valida(.piazza(cella: Cella(riga: 10, colonna: 1)), parte: .giocatore, stato: stato).eValido)
        XCTAssertEqual(motore.valida(.muovi(sciame: leggera.id, percorso: [Cella(riga: 5, colonna: 2)]),
                                     parte: .giocatore, stato: stato).motivo, .volumeInsufficiente)
        XCTAssertTrue(motore.valida(.ingaggia(sciame: leggera.id, bersaglio: nemico.id), parte: .giocatore, stato: stato).eValido,
                      "l'ingaggio non costa volume")
        stato = motore.applica(.fineTurno, parte: .giocatore, stato: stato).0
        XCTAssertEqual(stato.bilancio[.giocatore]?.riportoEntrante, 0)
    }

    /// Chi può pagare il passo paga il costo ordinario, come sempre, e non spende tutto il turno.
    func test_01_9_5_0_4_chi_puo_pagare_paga_il_costo_ordinario() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let stato = try campo(motore.valori, turno: .giocatore, [
            (.giocatore, "fanteria_pesante", 8, 10, 5), (.avversario, "fanteria_leggera", 6, 1, 5)])
        let pesante = try sciame(stato, .giocatore, "fanteria_pesante")
        let avanti = Cella(riga: 9, colonna: 5)
        let costi = try XCTUnwrap(motore.valida(.muovi(sciame: pesante.id, percorso: [avanti]), parte: .giocatore, stato: stato).costi)
        XCTAssertFalse(costi.tuttoIlTurno)
        XCTAssertEqual(costi.volume, motore.costo(archetipo: pesante.archetipo, atomi: pesante.atomiIniziali, cella: avanti,
                                                  parte: .giocatore, stato: stato))
        XCTAssertEqual(costi.residuoDopo, try XCTUnwrap(stato.bilancio[.giocatore]).disponibile - costi.volume)
    }

    /// La regola dà UN passo: lo spostamento di due celle (01 §9.5.0.3) resta quello che il volume paga.
    func test_01_9_5_0_4_il_passo_e_di_una_cella_soltanto() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let stato = try campo(motore.valori, turno: .giocatore, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.avversario, "fanteria_leggera", 6, 1, 5)])
        let pesante = try sciame(stato, .giocatore, "fanteria_pesante")
        let vista = VistaBattaglia(motore: motore, stato: stato, parte: .giocatore)
        let dueCelle = try XCTUnwrap(vista.percorsoMovimento(da: pesante.id, a: Cella(riga: 8, colonna: 5)))
        XCTAssertEqual(dueCelle.count, 2)
        XCTAssertEqual(motore.valida(.muovi(sciame: pesante.id, percorso: dueCelle), parte: .giocatore, stato: stato).motivo,
                       .volumeInsufficiente)
        XCTAssertTrue(vista.esisteDestinazione(per: pesante.id), "lo spostamento si offre: una cella è raggiungibile")
    }

    /// Il passo è una cella adiacente LIBERA: la regola toglie il limite del volume, non gli altri.
    func test_01_9_5_0_4_il_passo_non_entra_in_una_cella_occupata_ne_in_un_ostacolo() throws {
        let motore = MotoreBattaglia(valori: try valori())
        // Le due celle davanti al reparto, sulla riga 9: una occupata da un proprio reparto, l'altra un ostacolo.
        let davanti = Griglia(righe: 10, colonne: 10).vicini(di: Cella(riga: 10, colonna: 5)).filter { $0.riga == 9 }.sorted()
        XCTAssertEqual(davanti.count, 2)
        let stato = try campo(motore.valori, turno: .giocatore, ostacoli: [davanti[1]], [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.giocatore, "fanteria_leggera", 6, davanti[0].riga, davanti[0].colonna),
            (.avversario, "fanteria_leggera", 6, 1, 5)])
        let pesante = try sciame(stato, .giocatore, "fanteria_pesante")
        XCTAssertEqual(motore.valida(.muovi(sciame: pesante.id, percorso: [davanti[0]]),
                                     parte: .giocatore, stato: stato).motivo, .occupata)
        XCTAssertEqual(motore.valida(.muovi(sciame: pesante.id, percorso: [davanti[1]]),
                                     parte: .giocatore, stato: stato).motivo, .ostacolo)
        // Di lato la cella è libera, e il passo c'è.
        XCTAssertEqual(motore.valida(.muovi(sciame: pesante.id, percorso: [Cella(riga: 10, colonna: 4)]),
                                     parte: .giocatore, stato: stato).costi?.tuttoIlTurno, true)
    }

    /// La designazione di uno spostamento sa se un passo del reparto spende tutto il turno, per dichiararne la
    /// conseguenza una volta sola (02 §9.2.3): vero per il reparto ingombrante a volume intatto, falso per chi
    /// paga il proprio passo e falso per l'ingombrante quando il volume non è più intatto.
    func test_02_9_2_3_la_vista_dice_se_un_passo_del_reparto_spende_tutto_il_turno() throws {
        let motore = MotoreBattaglia(valori: try valori())
        var stato = try campo(motore.valori, turno: .giocatore, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.giocatore, "fanteria_leggera", 6, 10, 2),
            (.avversario, "fanteria_leggera", 6, 1, 5)])
        let pesante = try sciame(stato, .giocatore, "fanteria_pesante")
        let leggera = try sciame(stato, .giocatore, "fanteria_leggera")
        var vista = VistaBattaglia(motore: motore, stato: stato, parte: .giocatore)
        XCTAssertTrue(vista.unPassoSpendeTuttoIlTurno(per: pesante.id))
        XCTAssertFalse(vista.unPassoSpendeTuttoIlTurno(per: leggera.id))
        stato = motore.applica(.muovi(sciame: leggera.id, percorso: [Cella(riga: 9, colonna: 2)]), parte: .giocatore, stato: stato).0
        vista = VistaBattaglia(motore: motore, stato: stato, parte: .giocatore)
        XCTAssertFalse(vista.unPassoSpendeTuttoIlTurno(per: pesante.id), "speso del volume, il passo non c'è più")
        XCTAssertFalse(vista.esisteDestinazione(per: pesante.id), "e lo spostamento non si offre")
    }

    // MARK: - Il tattico la sa usare

    /// Due schieramenti di ventiquattro fanti pesanti e dodici cavalieri: fino alla build 33 non potevano
    /// incontrarsi e l'avversario se ne andava senza che nessuno perdesse un uomo. Ora avanzano un passo per
    /// turno, si incontrano e combattono; nessuno esce per uno stallo.
    func test_01_9_5_0_4_due_schieramenti_ingombranti_si_incontrano_e_combattono() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let pesanti: [(String, Int64)] = [("fanteria_pesante", 24), ("cavalleria_manovrata", 12)]
        for primo in Parte.allCases {
            var stato = try battaglia(motore.valori, giocatore: pesanti, avversario: pesanti, primo: primo)
            let tattici = try tattici(motore)
            var passi = 0, usciteDalloStallo = 0
            while stato.esito == nil, stato.giro <= 400, passi < 40_000 {
                passi += 1
                let decisione = tattici[stato.parteDiTurno]!.decisione(stato: stato)
                if decisione.perStallo { usciteDalloStallo += 1 }
                XCTAssertTrue(motore.valida(decisione.comando, parte: stato.parteDiTurno, stato: stato).eValido, "\(decisione.comando)")
                stato = motore.applica(decisione.comando, parte: stato.parteDiTurno, stato: stato).0
            }
            let esito = try XCTUnwrap(stato.esito, "\(primo): la battaglia si conclude")
            XCTAssertEqual(usciteDalloStallo, 0, "\(primo): nessuno stallo")
            XCTAssertGreaterThan(stato.perditeSubite[.giocatore] ?? 0, 0, "\(primo): si è combattuto")
            XCTAssertGreaterThan(stato.perditeSubite[.avversario] ?? 0, 0, "\(primo): si è combattuto")
            XCTAssertLessThan(esito.turni, 60, "\(primo)")
        }
    }

    /// Il tattico tiene il passo che spende tutto il turno per ultimo: finché un altro reparto può avanzare
    /// pagando il proprio passo, muove quello, e il reparto ingombrante aspetta; quando nient'altro si può
    /// muovere, lo fa avanzare.
    func test_01_14_2_il_tattico_spende_tutto_il_turno_in_un_passo_soltanto_quando_non_ha_altro_da_muovere() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let tattico = try XCTUnwrap(try tattici(motore)[.avversario])
        // Il reparto ingombrante ha l'identificatore più basso: senza la regola del tattico muoverebbe per primo.
        var stato = try campo(motore.valori, turno: .avversario, [
            (.avversario, "fanteria_pesante", 24, 1, 5), (.avversario, "fanteria_leggera", 6, 1, 7),
            (.giocatore, "fanteria_leggera", 6, 10, 5)])
        let pesante = try sciame(stato, .avversario, "fanteria_pesante")
        let leggera = try sciame(stato, .avversario, "fanteria_leggera")
        guard case .muovi(let chi, _) = tattico.prossimoComando(stato: stato) else {
            return XCTFail("il tattico muove un reparto")
        }
        XCTAssertEqual(chi, leggera.id, "prima chi può pagare il proprio passo")
        stato = motore.applica(tattico.prossimoComando(stato: stato), parte: .avversario, stato: stato).0
        XCTAssertEqual(tattico.prossimoComando(stato: stato), .fineTurno, "speso del volume, l'ingombrante aspetta")

        // Nessun altro reparto da muovere: l'ingombrante avanza spendendo il turno.
        let solo = try campo(motore.valori, turno: .avversario, [
            (.avversario, "fanteria_pesante", 24, 1, 5), (.giocatore, "fanteria_leggera", 6, 10, 5)])
        let unico = try sciame(solo, .avversario, "fanteria_pesante")
        guard case .muovi(let mosso, let percorso) = tattico.prossimoComando(stato: solo) else {
            return XCTFail("il tattico fa avanzare il reparto ingombrante")
        }
        XCTAssertEqual(mosso, unico.id)
        XCTAssertEqual(percorso.count, 1)
        XCTAssertTrue(try XCTUnwrap(motore.valida(.muovi(sciame: mosso, percorso: percorso), parte: .avversario, stato: solo).costi).tuttoIlTurno)
        _ = pesante
    }

    /// Chi si ritira e deve riportare alla propria riga più arretrata un reparto ingombrante (01 §10.7.1) lo fa
    /// con la stessa regola: fino alla build 33 quel reparto restava dov'era.
    func test_01_10_7_1_l_avversario_che_si_ritira_riporta_indietro_anche_il_reparto_ingombrante() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let tattico = try XCTUnwrap(try tattici(motore)[.avversario])
        var stato = try campo(motore.valori, turno: .avversario, [
            (.avversario, "fanteria_pesante", 24, 2, 5), (.giocatore, "fanteria_leggera", 6, 10, 5)])
        stato.resaDichiarataDa = .avversario
        let pesante = try sciame(stato, .avversario, "fanteria_pesante")
        guard case .muovi(let mosso, let percorso) = tattico.prossimoComando(stato: stato) else {
            return XCTFail("il reparto lontano dalla riga più arretrata vi torna")
        }
        XCTAssertEqual(mosso, pesante.id)
        XCTAssertEqual(percorso.map(\.riga), [1], "un passo indietro, verso la propria riga più arretrata")
    }

    // MARK: - La rete di sicurezza: lo stallo (01 §10.7.1)

    /// Con il passo sempre possibile due reparti ingombranti non sono più in stallo: nessuna funzione lo dice,
    /// e nessuno dei due tattici si arrende.
    func test_01_10_7_1_due_reparti_ingombranti_non_sono_piu_in_stallo() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let stato = try campo(motore.valori, turno: .avversario, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.avversario, "fanteria_pesante", 24, 1, 5)])
        XCTAssertFalse(motore.nessunoPuoAvvicinarsi(stato))
        let decisione = try XCTUnwrap(try tattici(motore)[.avversario]).decisione(stato: stato)
        XCTAssertFalse(decisione.perStallo)
        XCTAssertNotEqual(decisione.comando, .dichiaraResa)
    }

    /// La rete resta: quando davvero nessuno può avvicinarsi né colpire — qui un muro di ostacoli da un bordo
    /// all'altro — è ancora l'avversario a uscirne, e la battaglia si conclude senza perdite.
    func test_01_10_7_1_dietro_un_muro_di_ostacoli_lo_stallo_c_e_ancora_e_l_avversario_si_ritira() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let muro = (1...10).map { Cella(riga: 5, colonna: $0) }
        var stato = try campo(motore.valori, turno: .avversario, ostacoli: muro, [
            (.giocatore, "fanteria_leggera", 6, 6, 5), (.avversario, "fanteria_leggera", 6, 4, 5)])
        XCTAssertTrue(motore.nessunoPuoAvvicinarsi(stato), "il muro separa i due reparti")
        let tattici = try tattici(motore)
        XCTAssertTrue(tattici[.avversario]!.decisione(stato: stato).perStallo)
        var passi = 0
        while stato.esito == nil, passi < 4_000 {
            passi += 1
            let comando = tattici[stato.parteDiTurno]!.prossimoComando(stato: stato)
            stato = motore.applica(comando, parte: stato.parteDiTurno, stato: stato).0
        }
        let esito = try XCTUnwrap(stato.esito)
        XCTAssertEqual(esito.sconfitto, .avversario)
        XCTAssertEqual(esito.modo, .ritirataCompiuta)
        XCTAssertEqual(stato.perditeSubite.values.reduce(0, +), 0)
    }
}
