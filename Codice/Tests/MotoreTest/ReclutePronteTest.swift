import XCTest
import Motore
import Dati
import Contenuti

/// LE RECLUTE PRONTE APRONO IL FRONTE (incarico 39; RDA-224; chiude S36i), sul Motore puro. Fino alla build 38
/// un fronte si apriva soltanto con una formazione armata che c'era già: il regno che aveva perduto l'esercito
/// passava l'anno seguente con le reclute in armi in patria, senza poter aprire un fronte né difendere un
/// territorio. Qui: chi apre, dove sta sulla mappa, che cosa resta arrivo, chi si può chiamare. I numeri che non
/// sono la regola vengono dai valori di fabbrica.
final class ReclutePronteTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                 archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                 assetti: valori.assetti)
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    // MARK: - Attrezzi

    @discardableResult
    private func avanti(_ comando: ComandoRegno, _ stato: inout StatoRegno, riga: UInt = #line) -> [EventoRegno] {
        // Un comando respinto è un fallimento della prova, non un arresto del processo: le altre prove corrono.
        guard motore.valida(comando, stato: stato).eValido else {
            XCTFail("respinto: \(comando), \(String(describing: motore.valida(comando, stato: stato).motivo))", line: riga)
            return []
        }
        let (nuovo, eventi, _) = motore.applicaConIlGoverno(comando, stato: stato)
        stato = nuovo
        return eventi
    }

    private func recluta(_ nome: IdentificatoreDati, _ arrivo: Stagione?, atomi: Int = 6,
                         inPatria: Bool = false) -> FormazioneDelRegno {
        FormazioneDelRegno(nome: nome, categoria: .armato,
                           composizione: [Reparto(archetipo: "fanteria_leggera", atomi: atomi, leva: 1, ripartizione: [atomi])],
                           inPatria: inPatria, arrivo: arrivo)
    }

    /// Un regno del gioco che ha in armi soltanto le formazioni date.
    private func regno(con formazioni: [FormazioneDelRegno]) throws -> StatoRegno {
        var stato = try motore.statoIniziale()
        stato.forze = .sciami(formazioni: formazioni, prossimoNome: formazioni.count)
        return stato
    }

    private func scenario(_ territorio: IdentificatoreDati, _ stato: StatoRegno, giorno: Int? = nil) throws -> ScenarioCampagna {
        let fronte = try XCTUnwrap(valoriRegno.fronte(territorio))
        return try PonteRegnoCampagna.scenario(delFronte: MotoreRegno.base(del: fronte), fronte: territorio, regno: stato,
                                               valoriRegno: valoriRegno, valori: valoriCampagna, giorno: giorno)
    }

    // MARK: - Chi c'è a una giornata

    func test_la_recluta_c_e_dalla_prima_giornata_della_sua_stagione() {
        let perStagione = valoriRegno.giornatePerStagione
        XCTAssertTrue(recluta("cervo", nil).ePronta(alGiorno: 1, giornatePerStagione: perStagione), "chi c'era già c'è")
        XCTAssertTrue(recluta("cervo", .primavera).ePronta(alGiorno: 1, giornatePerStagione: perStagione))
        XCTAssertFalse(recluta("cervo", .estate).ePronta(alGiorno: perStagione, giornatePerStagione: perStagione))
        XCTAssertTrue(recluta("cervo", .estate).ePronta(alGiorno: perStagione + 1, giornatePerStagione: perStagione))
        XCTAssertFalse(recluta("cervo", .autunno).ePronta(alGiorno: 2 * perStagione, giornatePerStagione: perStagione))
        XCTAssertTrue(recluta("cervo", .autunno).ePronta(alGiorno: 2 * perStagione + 1, giornatePerStagione: perStagione))
        XCTAssertFalse(recluta("cervo", .inverno).ePronta(alGiorno: 3 * perStagione, giornatePerStagione: perStagione),
                       "chi matura con l'inverno non c'è nell'anno")
    }

    // MARK: - L'anno dopo un esercito perduto, per la via dei comandi

    func test_S36i_l_anno_dopo_un_esercito_perduto_il_fronte_si_apre_con_le_reclute_di_primavera() throws {
        var stato = try motore.statoIniziale()
        avanti(.apriCampagna(fronte: "guado"), &stato)
        // L'esercito è annientato: dal fronte non torna nessuno. All'avversario torna ciò che aveva.
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        let perduto = EsitoCampagna(
            fronte: "guado", anno: stato.anno, modo: .annientamento, vincitore: .avversario, giornate: 12,
            battaglieVinte: 0, battagliePerse: 1, superstiti: .vuote,
            superstitiAvversari: .sciami(formazioni: avversario.forze(sul: "guado").formazioni, prossimoNome: 0),
            conoscenza: .nessuna,
            riservaAvversaria: .sciami(formazioni: avversario.riservaPartita(per: "guado").formazioni, prossimoNome: 0))
        _ = motore.applicaEsito(perduto, in: &stato)
        XCTAssertTrue(stato.forze.formazioni.isEmpty, "non resta nessuno")
        avanti(.attendiInverno, &stato)
        // Alla prima schermata una leva leggera, pronta in primavera; la cavalleria è pronta in estate.
        avanti(.ordina(voce: "leva_fanteria_leggera", bersaglio: nil), &stato)
        avanti(.ordina(voce: "leva_cavalleria_manovrata", bersaglio: nil), &stato)
        XCTAssertEqual(stato.lavori.map(\.pronto), [.primavera, .estate])
        for _ in 1...MomentoDellAnno.stazioniInvernali { avanti(.prosegui, &stato) }
        XCTAssertEqual(stato.forze.formazioni.map(\.arrivo), [.primavera, .estate], "in armi ci sono le sole reclute")
        let diPrimavera = try XCTUnwrap(stato.forze.formazioni.first)
        let destate = try XCTUnwrap(stato.forze.formazioni.last)

        XCTAssertTrue(stato.forze.possonoCondurreCampagna)
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo,
                     "fino alla build 38: «nessun gruppo armato da mandare»")
        // Sulla mappa, dalla prima giornata, sta la recluta di primavera: sul quartier generale. Quella d'estate
        // resta un arrivo, alla prima giornata della sua stagione.
        let scenario = try scenario("guado", stato)
        XCTAssertEqual(scenario.gruppiGiocatore.map(\.nome), [diPrimavera.nome])
        let mappa = try XCTUnwrap(valoriCampagna.mappe[scenario.mappa])
        let formato = try XCTUnwrap(valoriCampagna.formatiMappa[mappa.formato])
        XCTAssertEqual(scenario.gruppiGiocatore.first?.casella,
                       MappaCampagna(definizione: mappa, formato: formato).quartierGenerale(di: .giocatore))
        XCTAssertEqual(scenario.arrivi.map(\.nome), [destate.nome])
        XCTAssertEqual(scenario.arrivi.map(\.giorno), [valoriRegno.giornatePerStagione + 1])
        XCTAssertFalse(scenario.nomiRiservati.contains(diPrimavera.nome))
        // La campagna nasce, e il gruppo c'è alla prima giornata.
        let nata = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                             archetipiNoti: Set(valori.archetipi.keys))
        XCTAssertEqual(nata.gruppi.values.filter { $0.parte == .giocatore }.map(\.nome), [diPrimavera.nome])

        // Aperto il fronte le due reclute sono su quel fronte; chi ne rientra c'è, e non è più in arrivo.
        avanti(.apriCampagna(fronte: "guado"), &stato)
        XCTAssertEqual(stato.forze.nomi(sulFronte: "guado"), [diPrimavera.nome, destate.nome])
        let rientro = EsitoCampagna(
            fronte: "guado", anno: stato.anno, modo: .inverno, vincitore: nil, giornate: valoriRegno.giornateOperative,
            battaglieVinte: 0, battagliePerse: 0,
            superstiti: .sciami(formazioni: [
                FormazioneDelRegno(nome: diPrimavera.nome, categoria: .armato, composizione: diPrimavera.composizione),
                FormazioneDelRegno(nome: destate.nome, categoria: .armato, composizione: destate.composizione),
            ], prossimoNome: 0),
            superstitiAvversari: .sciami(formazioni: try XCTUnwrap(stato.regnoAvversario).forze(sul: "guado").formazioni,
                                         prossimoNome: 0),
            conoscenza: .nessuna, riservaAvversaria: .vuote)
        _ = motore.applicaEsito(rientro, in: &stato)
        XCTAssertEqual(stato.forze.formazioni.map(\.arrivo), [nil, nil])
        XCTAssertEqual(stato.forze.formazioni.map(\.fronte), [nil, nil])
    }

    // MARK: - Chi apre

    func test_finche_parte_un_armata_che_c_era_le_reclute_entrano_come_arrivi_com_era() throws {
        let stato = try regno(con: [recluta("corvo", nil, atomi: 12), recluta("cervo", .primavera)])
        XCTAssertEqual(stato.forze.chiApre(alGiorno: 1, giornatePerStagione: valoriRegno.giornatePerStagione).map(\.nome),
                       ["corvo"])
        let scenario = try scenario("guado", stato)
        XCTAssertEqual(scenario.gruppiGiocatore.map(\.nome), ["corvo"])
        XCTAssertEqual(scenario.arrivi.map(\.nome), ["cervo"])
        XCTAssertEqual(scenario.arrivi.map(\.giorno), [1], "con la prima giornata, al quartier generale (01 §5.2.1)")
    }

    func test_le_sole_reclute_d_estate_non_aprono_in_primavera_e_aprono_dalla_loro_stagione() throws {
        let stato = try regno(con: [recluta("cervo", .estate), recluta("lince", .autunno)])
        let estate = valoriRegno.giornatePerStagione + 1
        XCTAssertFalse(stato.forze.possonoCondurreCampagna)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo, .nessunaForza)
        XCTAssertEqual(motore.valida(.apriFronte(territorio: "guado", giorno: estate - 1), stato: stato).motivo, .nessunaForza)
        XCTAssertNil(motore.valida(.apriFronte(territorio: "guado", giorno: estate), stato: stato).motivo)
        XCTAssertThrowsError(try scenario("guado", stato, giorno: 1)) {
            XCTAssertEqual($0 as? PonteRegnoCampagna.Errore, .nessunaFormazioneArmata)
        }
        let scenario = try scenario("guado", stato, giorno: estate)
        XCTAssertEqual(scenario.gruppiGiocatore.map(\.nome), ["cervo"], "chi è pronto a quella giornata")
        XCTAssertEqual(scenario.arrivi.map(\.nome), ["lince"])
        XCTAssertEqual(scenario.calendario?.giornoIniziale, estate)
    }

    func test_le_reclute_tenute_in_patria_e_la_ricognizione_non_aprono() throws {
        let esploratori = FormazioneDelRegno(nome: "falco", categoria: .ricognizione(competenza: 5),
                                             composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)])
        let stato = try regno(con: [recluta("cervo", .primavera, inPatria: true), esploratori])
        XCTAssertFalse(stato.forze.possonoCondurreCampagna)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo, .nessunaForza)
    }

    func test_piu_reclute_di_primavera_la_piu_numerosa_comincia_sul_quartier_generale() throws {
        let stato = try regno(con: [recluta("cervo", .primavera, atomi: 6), recluta("lince", .primavera, atomi: 12)])
        let scenario = try scenario("istmo", stato)
        XCTAssertEqual(Set(scenario.gruppiGiocatore.map(\.nome)), ["cervo", "lince"])
        XCTAssertTrue(scenario.arrivi.isEmpty)
        let mappa = try XCTUnwrap(valoriCampagna.mappe[scenario.mappa])
        let formato = try XCTUnwrap(valoriCampagna.formatiMappa[mappa.formato])
        let quartierGenerale = MappaCampagna(definizione: mappa, formato: formato).quartierGenerale(di: .giocatore)
        XCTAssertEqual(scenario.gruppiGiocatore.first { $0.casella == quartierGenerale }?.nome, "lince",
                       "la regola d'apertura è quella di ogni formazione (01 §5.2.1.1.1)")
    }

    // MARK: - La chiamata

    func test_la_recluta_di_primavera_si_puo_chiamare_su_un_fronte_aperto_quella_d_estate_no() throws {
        var stato = try regno(con: [recluta("corvo", nil, atomi: 12), recluta("cervo", .primavera, inPatria: true),
                                    recluta("lince", .estate, inPatria: true)])
        XCTAssertTrue(stato.forze.siPuoChiamare("cervo"))
        XCTAssertFalse(stato.forze.siPuoChiamare("lince"), "il regno non sa a che giornata è il fronte")
        avanti(.apriCampagna(fronte: "guado"), &stato)
        XCTAssertNil(motore.valida(.chiama(unita: "cervo", fronte: "guado"), stato: stato).motivo,
                     "fino alla build 38: respinta, la recluta non c'era ancora")
        XCTAssertEqual(motore.valida(.chiama(unita: "lince", fronte: "guado"), stato: stato).motivo, .unitaNonInPatria)
        let chiamata = try XCTUnwrap(PonteRegnoCampagna.chiamata(di: "cervo", forze: stato.forze, giornoDelFronte: 3,
                                                                 valoriRegno: valoriRegno, sul: "guado"))
        XCTAssertEqual(chiamata.giorno, 3 + (valoriRegno.giornateDiViaggio ?? 0))
        XCTAssertEqual(chiamata.composizione, recluta("cervo", .primavera).composizione)
        avanti(.chiama(unita: "cervo", fronte: "guado"), &stato)
        XCTAssertEqual(stato.forze.fronte(di: "cervo"), "guado")
    }
}
