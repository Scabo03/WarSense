import XCTest
import Motore
import Dati
import Contenuti

/// IL MONDO (progetto d'insieme §4, §5.2, §5.5; cantiere 2; incarico 38), sul Motore puro: i territori cambiano
/// padrone e danno la rendita, l'anno ha più fronti con lo scarto fra i calendari, la riserva avversaria va al
/// primo fronte e torna, il governo avversario contrattacca un territorio preso, il giocatore chiama le
/// formazioni dalla patria. Ogni prova cita la regola che verifica; i numeri che non sono la regola vengono dai
/// valori di fabbrica, letti qui e non ripetuti.
final class MondoDelRegnoTest: XCTestCase {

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

    /// Applica il comando e, se apre una schermata, gli ordini del governo avversario.
    @discardableResult
    private func avanti(_ comando: ComandoRegno, _ stato: inout StatoRegno, riga: UInt = #line) -> [EventoRegno] {
        XCTAssertNil(motore.valida(comando, stato: stato).motivo, "\(comando)", line: riga)
        let (nuovo, eventi, _) = motore.applicaConIlGoverno(comando, stato: stato)
        stato = nuovo
        return eventi
    }

    private func finoAllaPrimavera(_ stato: inout StatoRegno) {
        for _ in 1...MomentoDellAnno.stazioniInvernali { avanti(.prosegui, &stato) }
    }

    /// L'esito di un fronte: chi vi era del giocatore torna com'era; dell'avversario torna ciò che si dice.
    private func esito(_ territorio: IdentificatoreDati, _ stato: StatoRegno, modo: ConclusioneCampagna.Modo,
                       vince: Parte?, giornate: Int = 20, restaIlPresidio: Bool = true, vinte: Int = 0,
                       tornaLaRiserva: Bool = true) throws -> EsitoCampagna {
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        let tornano = stato.forze.formazioni.filter { $0.fronte == territorio }.map {
            FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione)
        }
        let attaccava = stato.fronteAperto(su: territorio)?.attaccante
        let presidio = attaccava == .giocatore && restaIlPresidio ? avversario.forze(sul: territorio).formazioni : []
        let riserva = avversario.riservaSulFronte == territorio && tornaLaRiserva
            ? avversario.riservaPartita(per: territorio).formazioni : []
        return EsitoCampagna(fronte: territorio, anno: stato.anno, modo: modo, vincitore: vince, giornate: giornate,
                             battaglieVinte: vinte, battagliePerse: 0,
                             superstiti: .sciami(formazioni: tornano, prossimoNome: 0),
                             superstitiAvversari: .sciami(formazioni: presidio, prossimoNome: 0),
                             conoscenza: .nessuna,
                             riservaAvversaria: .sciami(formazioni: riserva, prossimoNome: 0))
    }

    /// Il giocatore apre un fronte e lo decide prendendo il quartier generale: tornano i suoi; dell'avversario
    /// sopravvivono il presidio e la riserva che vi era accorsa, che da ora sono la sua riserva.
    private func prendi(_ territorio: IdentificatoreDati, _ stato: inout StatoRegno, giornate: Int = 20,
                        riga: UInt = #line) throws {
        avanti(.apriCampagna(fronte: territorio), &stato, riga: riga)
        let vinto = try esito(territorio, stato, modo: .presa, vince: .giocatore, giornate: giornate)
        _ = motore.applicaEsito(vinto, in: &stato)
    }

    private func rendita(_ territorio: IdentificatoreDati) -> Riserve {
        Riserve(valoriRegno.fronte(territorio)?.rendita ?? [:])
    }

    // MARK: - §4.1, §4.2: i territori, e come vi si arriva

    func test_progetto_4_2_alla_nascita_il_regno_non_ha_territori_e_attacca_i_soli_confini() throws {
        let stato = try motore.statoIniziale()
        XCTAssertEqual(stato.territoriPresi, [], "la patria non è un territorio: il regno comincia senza averne presi")
        XCTAssertEqual(motore.territoriAvversari(stato).map(\.identificatore), ["guado", "istmo", "pianura_lunga", "selva", "capitale"])
        XCTAssertEqual(motore.territoriAttaccabili(stato).map(\.identificatore), ["guado", "istmo", "pianura_lunga"],
                       "i tre confini: all'interno si arriva da un confine, alla capitale dall'interno")
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "selva"), stato: stato).motivo, .territorioNonRaggiungibile)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "capitale"), stato: stato).motivo, .territorioNonRaggiungibile)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "altrove"), stato: stato).motivo, .fronteIgnoto)
        XCTAssertEqual(motore.rendita(di: stato), Riserve(valoriRegno.renditaAnnua), "senza territori, la sola patria")
        XCTAssertEqual(stato.difficolta, "media", "il livello di riferimento")
    }

    func test_progetto_4_4_1_il_territorio_passa_con_l_inverno_e_l_interno_non_si_attacca_nello_stesso_anno() throws {
        var stato = try motore.statoIniziale()
        try prendi("guado", &stato)
        // Il fronte è deciso, ma il territorio non è ancora del regno: passa con l'inverno.
        XCTAssertEqual(stato.territoriPresi, [])
        XCTAssertFalse(stato.possiede("guado"))
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "selva"), stato: stato).motivo, .territorioNonRaggiungibile,
                       "fino all'inverno il territorio vinto non confina ancora")
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo, .fronteGiaCombattuto,
                       "su un territorio si apre al più un fronte per anno")
        let eventi = avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.territoriPresi, ["guado"])
        XCTAssertTrue(eventi.contains(.territoriCambiati(presi: ["guado"], perduti: [], regnoVinto: false)))
        XCTAssertTrue(stato.registro.contains { $0.fatto == .territorioPreso(territorio: "guado") })
        // La rendita è già quella del territorio: il possesso cambia PRIMA che l'entrata si calcoli.
        XCTAssertEqual(stato.entrataDellAnno, Riserve(valoriRegno.renditaAnnua) + rendita("guado"))
        XCTAssertEqual(motore.rendita(di: stato), Riserve(valoriRegno.renditaAnnua) + rendita("guado"))
        XCTAssertEqual(motore.renditaAvversaria(stato),
                       ["istmo", "pianura_lunga", "selva", "capitale"].reduce(Riserve.vuote) { $0 + rendita($1) },
                       "il regno avversario ha la rendita dei territori che tiene, e nient'altro")
        XCTAssertEqual(stato.regnoAvversario?.regno.entrataDellAnno, motore.renditaAvversaria(stato))
        finoAllaPrimavera(&stato)
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "selva"), stato: stato).motivo, "dall'anno dopo l'interno si attacca")
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo, .territorioProprio)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "capitale"), stato: stato).motivo, .territorioNonRaggiungibile)
    }

    func test_progetto_4_4_soltanto_chi_decide_il_fronte_attaccando_ha_il_territorio() throws {
        // L'inverno, il fronte perduto e il richiamo non cambiano nulla per chi attaccava (01 §5.18.1, §5.18.2).
        for (modo, vince) in [(ConclusioneCampagna.Modo.inverno, Parte?.none), (.annientamento, .avversario),
                              (.presa, .avversario), (.richiamo, .avversario)] {
            var stato = try motore.statoIniziale()
            avanti(.apriCampagna(fronte: "istmo"), &stato)
            _ = motore.applicaEsito(try esito("istmo", stato, modo: modo, vince: vince), in: &stato)
            let eventi = avanti(.attendiInverno, &stato)
            XCTAssertEqual(stato.territoriPresi, [], "\(modo)")
            XCTAssertFalse(eventi.contains { if case .territoriCambiati = $0 { return true } else { return false } }, "\(modo)")
            XCTAssertEqual(stato.entrataDellAnno, Riserve(valoriRegno.renditaAnnua), "\(modo): nessun premio della campagna, e nessun territorio")
        }
        // La presa e l'annientamento, per chi attaccava, lo danno.
        for modo in [ConclusioneCampagna.Modo.presa, .annientamento] {
            var stato = try motore.statoIniziale()
            avanti(.apriCampagna(fronte: "istmo"), &stato)
            _ = motore.applicaEsito(try esito("istmo", stato, modo: modo, vince: .giocatore, restaIlPresidio: false), in: &stato)
            avanti(.attendiInverno, &stato)
            XCTAssertEqual(stato.territoriPresi, ["istmo"], "\(modo)")
        }
    }

    func test_progetto_4_4_i_premi_delle_battaglie_restano_e_valgono_lo_stesso_a_chiunque() throws {
        var stato = try motore.statoIniziale()
        avanti(.apriCampagna(fronte: "guado"), &stato)
        _ = motore.applicaEsito(try esito("guado", stato, modo: .inverno, vince: nil, vinte: 3), in: &stato)
        avanti(.attendiInverno, &stato)
        // Un decimo della rendita della patria per battaglia vinta, risorsa per risorsa, troncato (00 §13.5).
        for risorsa in Risorsa.allCases {
            let base = valoriRegno.renditaAnnua[risorsa.rawValue] ?? 0
            XCTAssertEqual(stato.entrataDellAnno[risorsa],
                           base + Int(valoriRegno.premioBattagliaVinta.applicato(a: Int64(base * 3))), "\(risorsa)")
        }
    }

    // MARK: - §4.2: la capitale

    /// L'ULTIMO regno: qui, un mondo che ne ha uno solo. Chi viene dopo è in `SecondoRegnoTest` (incarico 42).
    func test_progetto_4_2_presa_la_capitale_il_regno_avversario_e_vinto() throws {
        valoriRegno.altriRegni = []
        motore = MotoreRegno.delGioco(valori: valoriRegno)
        var stato = try motore.statoIniziale()
        try prendi("guado", &stato)
        avanti(.attendiInverno, &stato); finoAllaPrimavera(&stato)
        // Il contrattacco dell'avversario, se c'è, si chiude senza cambiare nulla: qui si guarda la capitale.
        func respingi(_ stato: inout StatoRegno) throws {
            for fronte in stato.frontiAperti where fronte.attaccante == .avversario {
                _ = motore.applicaEsito(try esito(fronte.territorio, stato, modo: .annientamento, vince: .giocatore, giornate: 10,
                                                  tornaLaRiserva: false), in: &stato)
            }
        }
        try respingi(&stato)
        try prendi("selva", &stato, giornate: 90)
        avanti(.attendiInverno, &stato); finoAllaPrimavera(&stato)
        try respingi(&stato)
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "capitale"), stato: stato).motivo)
        try prendi("capitale", &stato, giornate: 90)
        XCTAssertNotEqual(stato.regnoAvversario?.eVinto, true, "vinto il fronte, il regno cade con l'inverno")
        let eventi = avanti(.attendiInverno, &stato)
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertTrue(avversario.eVinto)
        XCTAssertEqual(Set(stato.territoriPresi ?? []), ["guado", "istmo", "pianura_lunga", "selva", "capitale"],
                       "i territori che gli restavano passano al giocatore")
        XCTAssertTrue(avversario.regno.forze.formazioni.isEmpty, "ciò che aveva in armi si scioglie")
        XCTAssertTrue(avversario.presidi.isEmpty)
        XCTAssertTrue(stato.notizie.isEmpty, "di un regno vinto non arrivano notizie")
        XCTAssertTrue(eventi.contains { if case .territoriCambiati(_, _, let vinto) = $0 { return vinto } else { return false } })
        XCTAssertTrue(stato.registro.contains { $0.fatto == .regnoAvversarioVinto })
        XCTAssertEqual(motore.renditaAvversaria(stato), .vuote)
        XCTAssertEqual(motore.rendita(di: stato), valoriRegno.fronti.reduce(Riserve(valoriRegno.renditaAnnua)) { $0 + rendita($1.identificatore) })
        // Finché il mondo ha un regno solo non resta nessuno contro cui aprire un fronte, e il regno si gioca ancora.
        finoAllaPrimavera(&stato)
        XCTAssertTrue(motore.territoriAttaccabili(stato).isEmpty)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "istmo"), stato: stato).motivo, .territorioProprio)
        XCTAssertNil(motore.contrattacco(stato), "un regno vinto non contrattacca")
        XCTAssertNil(motore.valida(.attendiInverno, stato: stato).motivo)
    }

    // MARK: - §4.3.1: i fronti dell'anno

    func test_progetto_4_3_1_un_fronte_si_apre_alla_giornata_piu_avanzata_e_mai_a_una_piu_arretrata() throws {
        var stato = try motore.statoIniziale()
        XCTAssertEqual(stato.giornoDellaProssimaApertura, 1)
        // Il primo fronte, con la sola formazione più grande: le altre restano, e partiranno col secondo.
        for formazione in stato.forze.formazioni where formazione.nome != "lupo" {
            avanti(.destina(unita: formazione.nome, alFronte: false), &stato)
        }
        avanti(.apriFronte(territorio: "guado", giorno: 1), &stato)
        XCTAssertEqual(stato.forze.nomi(sulFronte: "guado"), ["lupo"], "parte chi era in patria e destinato a partire")
        XCTAssertEqual(stato.frontiAperti.map(\.territorio), ["guado"])
        XCTAssertEqual(motore.valida(.apriFronte(territorio: "guado", giorno: 5), stato: stato).motivo, .campagnaAperta,
                       "su quel territorio un fronte è già aperto")
        XCTAssertEqual(motore.valida(.apriFronte(territorio: "istmo", giorno: 5), stato: stato).motivo, .nessunaForza,
                       "nessuna formazione in armi è in patria e destinata a partire")
        // Il secondo fronte, alla giornata che chi tiene i fronti ha letto sul primo.
        avanti(.destina(unita: "falco", alFronte: true), &stato)
        XCTAssertEqual(motore.giornoDiApertura(stato, giornate: ["guado": 17]), 17)
        XCTAssertEqual(motore.valida(.apriFronte(territorio: "istmo", giorno: valoriRegno.giornateOperative + 1), stato: stato).motivo,
                       .nonRestanoGiornate)
        avanti(.apriFronte(territorio: "istmo", giorno: 17), &stato)
        XCTAssertEqual(stato.forze.nomi(sulFronte: "istmo"), ["falco"])
        XCTAssertEqual(stato.forze.nomi(sulFronte: "guado"), ["lupo"], "chi è su un fronte non passa a un altro")
        XCTAssertEqual(stato.giornoDellaProssimaApertura, 17)
        XCTAssertEqual(motore.valida(.apriFronte(territorio: "pianura_lunga", giorno: 10), stato: stato).motivo, .giornoArretrato,
                       "nessuna formazione torna indietro nel tempo passando da un fronte all'altro")
        // Concluso un fronte alla giornata quaranta, il prossimo si apre dalla quarantunesima.
        _ = motore.applicaEsito(try esito("guado", stato, modo: .inverno, vince: nil, giornate: 40), in: &stato)
        XCTAssertEqual(stato.giornoDellaProssimaApertura, 41)
        XCTAssertEqual(stato.forze.formazione("lupo")?.fronte, nil, "chi rientra è di nuovo in patria")
        XCTAssertEqual(motore.valida(.attendiInverno, stato: stato).motivo, .campagnaAperta, "l'inverno non arriva finché un fronte è aperto")
    }

    func test_progetto_4_3_1_i_fronti_aperti_insieme_sono_al_piu_quanti_i_valori_dicono() throws {
        var stato = try motore.statoIniziale()
        let massimi = try XCTUnwrap(valoriRegno.mondo).frontiApertiMassimi
        XCTAssertEqual(massimi, 3)
        // Tre fronti con tre formazioni, una per fronte; al quarto il regno rifiuta. Il regno di fabbrica ha tre
        // confini: per tentare il quarto se ne prende prima uno, sicché l'interno confini.
        try prendi("pianura_lunga", &stato)
        avanti(.attendiInverno, &stato); finoAllaPrimavera(&stato)
        for fronte in stato.frontiAperti where fronte.attaccante == .avversario {
            _ = motore.applicaEsito(try esito(fronte.territorio, stato, modo: .inverno, vince: nil, giornate: 1), in: &stato)
        }
        let armate = stato.forze.formazioni.filter { $0.categoria.eArmata && $0.arrivo == nil }.map(\.nome)
        XCTAssertGreaterThanOrEqual(armate.count, 2)
        for nome in stato.forze.formazioni.map(\.nome) { avanti(.destina(unita: nome, alFronte: false), &stato) }
        var aperti = 0
        for territorio in ["guado", "istmo", "selva"] {
            // Una formazione in armi per fronte, finché ce ne sono; poi l'ultima che resta viene riusata a vuoto.
            guard aperti < armate.count else { break }
            avanti(.destina(unita: armate[aperti], alFronte: true), &stato)
            avanti(.apriFronte(territorio: territorio, giorno: stato.giornoDellaProssimaApertura), &stato)
            aperti += 1
        }
        XCTAssertEqual(stato.frontiAperti.count, aperti)
        if aperti == massimi {
            XCTAssertEqual(motore.valida(.apriCampagna(fronte: "capitale"), stato: stato).motivo, .territorioNonRaggiungibile)
        }
        // Con un fronte in più aperto a mano la regola si vede da sola: il motivo è il tetto dei fronti aperti.
        var pieno = stato
        while pieno.frontiAperti.count < massimi {
            pieno.frontiDellAnno.append(FronteDellAnno(territorio: "finto_\(pieno.frontiAperti.count)", attaccante: .giocatore, giornoDiApertura: 1))
        }
        let libero = try XCTUnwrap(["guado", "istmo", "selva"].first { t in !pieno.frontiDellAnno.contains { $0.territorio == t } } ?? "selva")
        if !pieno.frontiDellAnno.contains(where: { $0.territorio == libero }) {
            XCTAssertEqual(motore.valida(.apriCampagna(fronte: libero), stato: pieno).motivo, .troppiFrontiAperti)
        }
    }

    func test_01_5_6_9_1_il_limite_di_un_fronte_e_lo_scarto_sul_piu_arretrato_degli_altri() throws {
        let scarto = try XCTUnwrap(valoriRegno.mondo).scartoMassimoFraIFronti
        XCTAssertEqual(motore.limitiDeiFronti(giornate: ["guado": 30]), [:], "il fronte che è solo non ha limite")
        XCTAssertEqual(motore.limitiDeiFronti(giornate: [:]), [:])
        XCTAssertEqual(motore.limitiDeiFronti(giornate: ["guado": 10, "istmo": 30]),
                       ["guado": 30 + scarto, "istmo": 10 + scarto])
        // Con tre fronti il limite di ciascuno lo dà il più arretrato DEGLI ALTRI: il più arretrato di tutti
        // non è mai bloccato, e c'è sempre un fronte su cui agire.
        let limiti = motore.limitiDeiFronti(giornate: ["guado": 5, "istmo": 12, "selva": 40])
        XCTAssertEqual(limiti, ["guado": 12 + scarto, "istmo": 5 + scarto, "selva": 5 + scarto])
        XCTAssertGreaterThan(try XCTUnwrap(limiti["guado"]), 5)
        // Il fronte rimasto indietro è ciò che un fronte bloccato dichiara (01 §5.6.9.3).
        var stato = try motore.statoIniziale()
        stato.frontiDellAnno = [FronteDellAnno(territorio: "guado", attaccante: .giocatore, giornoDiApertura: 1),
                                FronteDellAnno(territorio: "istmo", attaccante: .giocatore, giornoDiApertura: 1),
                                FronteDellAnno(territorio: "selva", attaccante: .giocatore, giornoDiApertura: 1)]
        XCTAssertEqual(motore.fronteRimastoIndietro(rispetto: "selva", stato: stato, giornate: ["guado": 5, "istmo": 12, "selva": 40]), "guado")
        XCTAssertEqual(motore.fronteRimastoIndietro(rispetto: "guado", stato: stato, giornate: ["guado": 5, "istmo": 12, "selva": 40]), "istmo")
        XCTAssertNil(motore.fronteRimastoIndietro(rispetto: "guado", stato: stato, giornate: ["guado": 5]))
        // Senza il mondo non c'è limite: l'anno ha un fronte solo.
        let senza = MotoreRegno(valori: ValoriRegno(
            giornatePerStagione: valoriRegno.giornatePerStagione, quotaRiporto: valoriRegno.quotaRiporto,
            dotazioneIniziale: valoriRegno.dotazioneIniziale, renditaAnnua: valoriRegno.renditaAnnua,
            premioBattagliaVinta: valoriRegno.premioBattagliaVinta, premioCampagnaVinta: valoriRegno.premioCampagnaVinta,
            baseLeva: valoriRegno.baseLeva, costoMinimo: valoriRegno.costoMinimo, voci: valoriRegno.voci,
            fronti: valoriRegno.fronti, faseIniziale: valoriRegno.faseIniziale, forzeIniziali: valoriRegno.forzeIniziali,
            stazioniPerStagione: valoriRegno.stazioniPerStagione, linguette: valoriRegno.linguette,
            mantenimento: valoriRegno.mantenimento, nomiDelleUnita: valoriRegno.nomiDelleUnita,
            avversari: ValoriAvversari(quotaEntrata: .uno, forzeIniziali: []), notizie: valoriRegno.notizie))
        XCTAssertEqual(senza.limitiDeiFronti(giornate: ["guado": 10, "istmo": 30]), [:])
    }

    // MARK: - §4.4.1: il territorio senza difesa

    func test_progetto_4_4_1_il_territorio_che_nessuno_difende_e_preso_senza_una_campagna() throws {
        var stato = try motore.statoIniziale()
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        // Il presidio dell'istmo perde chi ha in armi: restano la ricognizione e i non armati.
        let armate = avversario.forze(sul: "istmo").formazioni.filter { $0.categoria.eArmata }.map(\.nome)
        avversario.regno.forze = .sciami(formazioni: avversario.regno.forze.formazioni.filter { !armate.contains($0.nome) },
                                         prossimoNome: 0)
        for nome in armate { avversario.presidi[nome] = nil }
        stato.regnoAvversario = avversario
        XCTAssertTrue(motore.senzaDifesa("istmo", stato: stato))
        let prima = stato
        let eventi = avanti(.apriCampagna(fronte: "istmo"), &stato)
        guard case .campagnaConclusa(let preso)? = eventi.first else { return XCTFail("il fronte si conclude aprendosi") }
        XCTAssertEqual(preso.senzaDifesa, true)
        XCTAssertEqual(preso.modo, .presa)
        XCTAssertEqual(preso.vincitore, .giocatore)
        XCTAssertEqual(preso.superstiti, .vuote, "nessuno era partito")
        XCTAssertTrue(stato.frontiAperti.isEmpty)
        XCTAssertEqual(stato.forze, prima.forze, "le forze restano dov'erano: nessuna campagna è nata")
        XCTAssertNil(stato.regnoAvversario?.riservaSulFronte, "la riserva non accorre a un fronte che non c'è")
        XCTAssertTrue(try XCTUnwrap(stato.regnoAvversario).unita(sul: "istmo").isEmpty)
        // Si può aprire un altro fronte nello stesso anno, alla stessa giornata: le formazioni non sono partite.
        XCTAssertEqual(stato.giornoDellaProssimaApertura, 2)
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo)
        avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.territoriPresi, ["istmo"])
        XCTAssertTrue(stato.registro.contains { $0.fatto == .territorioSenzaDifesa(territorio: "istmo") })
    }

    // MARK: - §5.2: la riserva che accorre, e torna

    func test_progetto_5_2_la_riserva_va_al_primo_fronte_e_concluso_quello_e_chiamata_all_altro() throws {
        var stato = try motore.statoIniziale()
        for formazione in stato.forze.formazioni where formazione.nome != "lupo" {
            avanti(.destina(unita: formazione.nome, alFronte: false), &stato)
        }
        avanti(.apriFronte(territorio: "guado", giorno: 1), &stato)
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(avversario.riservaSulFronte, "guado", "la riserva è una, e va al primo fronte che si apre")
        XCTAssertFalse((avversario.riservaPartita ?? []).isEmpty)
        XCTAssertEqual(avversario.riservaPartita(per: "guado").consistenzaInArmi.misura, avversario.riserva.consistenzaInArmi.misura)
        // Il secondo fronte non la trova: è sul primo, e vi resta finché è aperto. È ciò che dà senso all'aprirne due.
        avanti(.destina(unita: "falco", alFronte: true), &stato)
        avanti(.apriFronte(territorio: "istmo", giorno: 4), &stato)
        avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(avversario.riservaSulFronte, "guado")
        XCTAssertTrue(avversario.riservaPartita(per: "istmo").formazioni.isEmpty)
        XCTAssertTrue(avversario.riservaChePuoAccorrere.formazioni.isEmpty, "finché è su un fronte non accorre altrove")
        // Concluso il primo, ciò che ne resta torna riserva, e il governo la chiama all'altro fronte aperto.
        let eventi = motore.applicaEsito(try esito("guado", stato, modo: .inverno, vince: nil, giornate: 30), in: &stato)
        XCTAssertTrue(eventi.contains(.riservaAvversariaChiamata(territorio: "istmo")))
        avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(avversario.riservaSulFronte, "istmo")
        XCTAssertFalse(avversario.riservaPartita(per: "istmo").formazioni.isEmpty)
        // Concluso anche quello, la riserva è in patria, e nessuno la chiama.
        let ultimi = motore.applicaEsito(try esito("istmo", stato, modo: .inverno, vince: nil, giornate: 60), in: &stato)
        XCTAssertFalse(ultimi.contains { if case .riservaAvversariaChiamata = $0 { return true } else { return false } })
        XCTAssertNil(stato.regnoAvversario?.riservaSulFronte)
        XCTAssertNil(stato.regnoAvversario?.riservaPartita)
    }

    func test_progetto_5_2_perduto_un_territorio_cio_che_resta_del_presidio_torna_riserva() throws {
        var stato = try motore.statoIniziale()
        avanti(.apriCampagna(fronte: "guado"), &stato)
        let prima = try XCTUnwrap(stato.regnoAvversario)
        let riservaDiPrima = prima.riserva.formazioni.count
        // Il giocatore decide il fronte per presa: il presidio sopravvive, ma non ha più un territorio.
        let vinto = try esito("guado", stato, modo: .presa, vince: .giocatore, restaIlPresidio: true)
        let tornati = try XCTUnwrap(vinto.superstitiAvversari).formazioni.count
        XCTAssertGreaterThan(tornati, 0)
        _ = motore.applicaEsito(vinto, in: &stato)
        let dopo = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertTrue(dopo.unita(sul: "guado").isEmpty, "nessuno presidia più il territorio perduto")
        XCTAssertEqual(dopo.riserva.formazioni.count, riservaDiPrima + tornati, "chi vi stava è della riserva")
        XCTAssertTrue(dopo.riserva.formazioni.allSatisfy(\.inPatria))
        XCTAssertEqual(Set(dopo.presidi.keys), Set(dopo.regno.forze.nomiDelleUnita).subtracting(dopo.riserva.nomiDelleUnita))
        // E le notizie dell'inverno sono dei soli territori che tiene, più la riserva.
        avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.notizie.map(\.fronte), ["istmo", "pianura_lunga", "selva", "capitale", Notizia.riserva])
    }

    // MARK: - §5.2: il contrattacco

    /// Il regno col guado preso, alla fine dell'inverno che segue: il momento in cui il governo decide.
    private func colGuadoPreso() throws -> StatoRegno {
        var stato = try motore.statoIniziale()
        try prendi("guado", &stato)
        avanti(.attendiInverno, &stato)
        for _ in 1..<MomentoDellAnno.stazioniInvernali { avanti(.prosegui, &stato) }
        return stato
    }

    func test_progetto_5_2_il_governo_contrattacca_il_territorio_perduto_per_ultimo_se_la_riserva_basta() throws {
        var stato = try colGuadoPreso()
        let soglia = try XCTUnwrap(valoriRegno.avversari.sogliaDelContrattacco)
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        // La regola, ricontata qui: la riserva che può muovere contro la soglia di tutto ciò che ha in armi.
        let riserva = Int64(avversario.riservaChePuoAccorrere.consistenzaInArmi.misura)
        let totale = Int64(avversario.regno.forze.consistenzaInArmi.misura)
        XCTAssertGreaterThanOrEqual(riserva * Scalato.fattore, soglia.grezzo * totale, "coi valori di fabbrica la riserva basta")
        // La decisione è della primavera: la si guarda sullo stato che la primavera lascia.
        let primaDellaPrimavera = stato
        let eventi = avanti(.prosegui, &stato)
        XCTAssertEqual(stato.momento, .operativo)
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        XCTAssertTrue(eventi.contains(.fronteApertoDallAvversario(territorio: "guado", giornateDiViaggio: viaggio, diChiSiChiama: viaggio)))
        // Con le staffette compiute in quella stessa primavera chi si chiama arriva prima, e il fatto lo porta (incarico 41).
        var conLeStaffette = primaDellaPrimavera
        conLeStaffette.riserve = Riserve(Dictionary(uniqueKeysWithValues: Risorsa.allCases.map { ($0.rawValue, 1000) }))
        XCTAssertTrue(motore.valida(.ordina(voce: "stazioni_e_staffette", bersaglio: nil), stato: conLeStaffette).eValido)
        conLeStaffette = motore.applica(.ordina(voce: "stazioni_e_staffette", bersaglio: nil), stato: conLeStaffette).0
        XCTAssertTrue(motore.applica(.prosegui, stato: conLeStaffette).1.contains(
            .fronteApertoDallAvversario(territorio: "guado", giornateDiViaggio: viaggio, diChiSiChiama: viaggio - 2)))
        XCTAssertEqual(stato.frontiAperti, [FronteDellAnno(territorio: "guado", attaccante: .avversario, giornoDiApertura: 1)])
        XCTAssertEqual(stato.regnoAvversario?.riservaSulFronte, "guado", "l'esercito che attacca è la riserva")
        XCTAssertTrue(stato.registro.contains { $0.fatto == .fronteApertoDallAvversario(territorio: "guado") })
        XCTAssertTrue(stato.forze.formazioni.allSatisfy { $0.fronte == nil }, "nessuna formazione del giocatore vi è: non tiene presidi")
        XCTAssertEqual(motore.valida(.attendiInverno, stato: stato).motivo, .campagnaAperta)
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo, .territorioProprio)
        // Il giocatore può aprire un fronte suo nello stesso anno; la riserva non vi accorre: è al contrattacco.
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "istmo"), stato: stato).motivo)
        var conDue = stato
        avanti(.apriCampagna(fronte: "istmo"), &conDue)
        XCTAssertEqual(conDue.regnoAvversario?.riservaSulFronte, "guado")
        XCTAssertTrue(try XCTUnwrap(conDue.regnoAvversario).riservaPartita(per: "istmo").formazioni.isEmpty)
    }

    func test_progetto_5_2_sotto_la_soglia_il_governo_non_contrattacca() throws {
        var stato = try colGuadoPreso()
        // La riserva ridotta a un atomo: sotto ogni soglia che non sia zero.
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let dellaRiserva = Set(avversario.riserva.nomiDelleUnita)
        avversario.regno.forze = .sciami(formazioni: avversario.regno.forze.formazioni.compactMap { formazione in
            guard dellaRiserva.contains(formazione.nome), formazione.categoria.eArmata else { return formazione }
            guard formazione.nome == dellaRiserva.sorted().first else { return nil }
            var piccola = formazione
            piccola.composizione = [Reparto(archetipo: "fanteria_leggera", atomi: 1)]
            return piccola
        }, prossimoNome: 0)
        avversario.regno.lavori = []
        stato.regnoAvversario = avversario
        XCTAssertNil(motore.contrattacco(stato))
        let eventi = avanti(.prosegui, &stato)
        XCTAssertTrue(stato.frontiAperti.isEmpty)
        XCTAssertFalse(eventi.contains { if case .fronteApertoDallAvversario = $0 { return true } else { return false } })
        // E senza territori presi non c'è nulla da contrattaccare, per quanto grande sia la riserva.
        XCTAssertNil(motore.contrattacco(try motore.statoIniziale()))
    }

    /// Il governo contrattacca soltanto se può lasciare una guardia al campo: con tutta la riserva in una sola
    /// unità, per quanto grande, il campo resterebbe vuoto a chi lo aggira (misura dell'incarico 38).
    func test_incarico_38_il_governo_non_contrattacca_con_una_sola_unita_in_armi() throws {
        var stato = try colGuadoPreso()
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let dellaRiserva = Set(avversario.riserva.nomiDelleUnita)
        let armate = avversario.regno.forze.formazioni.filter { dellaRiserva.contains($0.nome) && $0.categoria.eArmata }
        XCTAssertGreaterThanOrEqual(armate.count, 2, "di fabbrica la riserva ha il corpo e la guardia")
        XCTAssertEqual(motore.contrattacco(stato), "guado")
        let prima = avversario.riservaChePuoAccorrere.consistenzaInArmi
        // Tutta quella forza in una sola unità: la soglia è superata come prima, e nessuno farebbe la guardia.
        avversario.regno.forze = .sciami(formazioni: avversario.regno.forze.formazioni.compactMap { formazione in
            guard armate.contains(where: { $0.nome == formazione.nome }) else { return formazione }
            guard formazione.nome == armate[0].nome else { return nil }
            var unica = formazione
            unica.composizione = armate.flatMap(\.composizione)
            return unica
        }, prossimoNome: 0)
        // Nessuna leva in corso: in primavera non nasce una seconda unità.
        avversario.regno.lavori = []
        stato.regnoAvversario = avversario
        let dopo = avversario.riservaChePuoAccorrere.consistenzaInArmi
        XCTAssertEqual(dopo.misura, prima.misura, "la forza è la stessa")
        XCTAssertEqual(dopo.unita, 1)
        XCTAssertNil(motore.contrattacco(stato), "una sola unità in armi non lascia una guardia: nessun contrattacco")
        let eventi = avanti(.prosegui, &stato)
        XCTAssertTrue(stato.frontiAperti.isEmpty)
        XCTAssertFalse(eventi.contains { if case .fronteApertoDallAvversario = $0 { return true } else { return false } })
    }

    func test_progetto_4_4_1_il_contrattacco_vinto_toglie_il_territorio_e_ne_resta_un_presidio() throws {
        var stato = try colGuadoPreso()
        avanti(.prosegui, &stato)
        let attaccava = try XCTUnwrap(stato.regnoAvversario).riservaPartita(per: "guado").consistenzaInArmi.misura
        XCTAssertGreaterThan(attaccava, 0)
        // L'avversario prende il quartier generale: nessuno del giocatore vi era.
        _ = motore.applicaEsito(try esito("guado", stato, modo: .presa, vince: .avversario, giornate: 12), in: &stato)
        XCTAssertEqual(stato.territoriPresi, ["guado"], "fino all'inverno il territorio è ancora del giocatore")
        let dopo = try XCTUnwrap(stato.regnoAvversario)
        // Dalla quarta edizione (incarico 44; RDA-273) vi resta la formazione minore, e il resto torna riserva.
        let presidio = dopo.forze(sul: "guado").consistenzaInArmi
        XCTAssertEqual(presidio.unita, 1)
        XCTAssertLessThan(presidio.misura, attaccava)
        XCTAssertEqual(presidio.misura + dopo.riserva.consistenzaInArmi.misura, attaccava, "nessuno si perde per strada")
        XCTAssertNil(dopo.riservaSulFronte)
        let eventi = avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.territoriPresi, [])
        XCTAssertTrue(eventi.contains(.territoriCambiati(presi: [], perduti: ["guado"], regnoVinto: false)))
        XCTAssertTrue(stato.registro.contains { $0.fatto == .territorioPerduto(territorio: "guado") })
        XCTAssertEqual(stato.entrataDellAnno, Riserve(valoriRegno.renditaAnnua), "la rendita del territorio perduto non arriva più")
        XCTAssertEqual(motore.renditaAvversaria(stato), valoriRegno.fronti.reduce(Riserve.vuote) { $0 + rendita($1.identificatore) })
    }

    func test_progetto_4_4_1_il_contrattacco_respinto_o_interrotto_dall_inverno_non_cambia_nulla() throws {
        for (modo, vince) in [(ConclusioneCampagna.Modo.annientamento, Parte?.some(.giocatore)), (.presa, .giocatore), (.inverno, nil)] {
            var stato = try colGuadoPreso()
            avanti(.prosegui, &stato)
            let riservaDiPrima = try XCTUnwrap(stato.regnoAvversario).riservaPartita(per: "guado").consistenzaInArmi.misura
            _ = motore.applicaEsito(try esito("guado", stato, modo: modo, vince: vince, giornate: 30), in: &stato)
            let dopo = try XCTUnwrap(stato.regnoAvversario)
            XCTAssertTrue(dopo.unita(sul: "guado").isEmpty, "\(modo): il territorio resta del giocatore, e nessuno lo presidia per l'avversario")
            XCTAssertEqual(dopo.riserva.consistenzaInArmi.misura, riservaDiPrima, "\(modo): ciò che resta torna riserva")
            avanti(.attendiInverno, &stato)
            XCTAssertEqual(stato.territoriPresi, ["guado"], "\(modo)")
        }
        // Il richiamo dell'esercito, per chi difende, conta come perdere (01 §5.18.2).
        var stato = try colGuadoPreso()
        avanti(.prosegui, &stato)
        _ = motore.applicaEsito(try esito("guado", stato, modo: .richiamo, vince: .avversario, giornate: 9), in: &stato)
        avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.territoriPresi, [])
    }

    // MARK: - §5.2: la chiamata dalla patria

    func test_progetto_5_2_la_chiamata_dalla_patria_manda_su_un_fronte_aperto_chi_e_in_patria() throws {
        var stato = try motore.statoIniziale()
        XCTAssertEqual(motore.valida(.chiama(unita: "lupo", fronte: "guado"), stato: stato).motivo, .fronteNonAperto)
        avanti(.destina(unita: "falco", alFronte: false), &stato)
        avanti(.apriCampagna(fronte: "guado"), &stato)
        XCTAssertEqual(motore.valida(.chiama(unita: "lupo", fronte: "guado"), stato: stato).motivo, .unitaNonInPatria,
                       "chi è già su un fronte non si chiama")
        XCTAssertEqual(motore.valida(.chiama(unita: "ignota", fronte: "guado"), stato: stato).motivo, .unitaIgnota)
        XCTAssertEqual(motore.valida(.chiama(unita: "falco", fronte: "istmo"), stato: stato).motivo, .fronteNonAperto)
        let prima = stato
        let eventi = avanti(.chiama(unita: "falco", fronte: "guado"), &stato)
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        XCTAssertEqual(eventi, [.unitaChiamata(unita: "falco", fronte: "guado", giornateDiViaggio: viaggio)])
        XCTAssertEqual(stato.forze.formazione("falco")?.fronte, "guado")
        XCTAssertEqual(stato.forze.formazione("falco")?.inPatria, true, "resta una formazione che il giocatore tiene in patria: vi torna")
        XCTAssertEqual(stato.riserve, prima.riserve, "chiamare non costa")
        // Rientra col fronte, tenuta in patria come prima.
        _ = motore.applicaEsito(try esito("guado", stato, modo: .inverno, vince: nil, giornate: 90), in: &stato)
        XCTAssertNil(stato.forze.formazione("falco")?.fronte)
        XCTAssertEqual(stato.forze.formazione("falco")?.inPatria, true)
        // D'inverno non si chiama nessuno.
        avanti(.attendiInverno, &stato)
        XCTAssertEqual(motore.valida(.chiama(unita: "falco", fronte: "guado"), stato: stato).motivo, .eInverno)
    }

    func test_progetto_4_4_2_il_contrattacco_si_difende_chiamando_e_chi_non_e_chiamato_non_si_perde() throws {
        var stato = try colGuadoPreso()
        avanti(.prosegui, &stato)
        let prima = stato.forze
        // Nessuno è chiamato, e il fronte si conclude: nessuna formazione del regno cambia.
        var indifeso = stato
        _ = motore.applicaEsito(try esito("guado", indifeso, modo: .presa, vince: .avversario, giornate: 12), in: &indifeso)
        XCTAssertEqual(indifeso.forze, prima, "chi non era sul fronte non si perde: è il difetto che la sonda ha trovato")
        // Una formazione è chiamata: è su quel fronte, e le altre possono ancora aprire un fronte loro.
        avanti(.chiama(unita: "lupo", fronte: "guado"), &stato)
        XCTAssertEqual(stato.forze.nomi(sulFronte: "guado"), ["lupo"])
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "istmo"), stato: stato).motivo)
        avanti(.apriCampagna(fronte: "istmo"), &stato)
        XCTAssertFalse(stato.forze.nomi(sulFronte: "istmo").contains("lupo"))
        XCTAssertEqual(stato.frontiAperti.map(\.territorio), ["guado", "istmo"])
    }

    // MARK: - §5.5: la difficoltà nello stato

    func test_progetto_5_5_il_livello_e_del_regno_e_si_ricorda_nello_stato_e_nell_impronta() throws {
        let facile = try motore.statoIniziale(difficolta: "facile")
        let media = try motore.statoIniziale(difficolta: "media")
        XCTAssertEqual(facile.difficolta, "facile")
        XCTAssertNotEqual(facile.impronta(), media.impronta(), "due regni che differiscono per il livello non hanno la stessa impronta")
        XCTAssertEqual(motore.quotaAvversaria(facile), valoriRegno.quotaEntrata(alLivello: "facile"))
        XCTAssertEqual(motore.quotaAvversaria(media), .uno)
        // Lo stato si codifica e si rilegge col livello, coi territori e coi fronti.
        var stato = try colGuadoPreso()
        avanti(.prosegui, &stato)
        avanti(.apriCampagna(fronte: "istmo"), &stato)
        let dati = try JSONEncoder().encode(stato)
        let riletto = try JSONDecoder().decode(StatoRegno.self, from: dati)
        // L'uguaglianza che conta è quella dell'impronta: le riserve rilette non portano le risorse a zero.
        XCTAssertEqual(riletto.impronta(), stato.impronta())
        XCTAssertEqual(riletto.frontiDellAnno, stato.frontiDellAnno)
        XCTAssertEqual(riletto.frontiDellAnno.map(\.attaccante), [.avversario, .giocatore])
        XCTAssertEqual(riletto.territoriPresi, ["guado"])
        XCTAssertEqual(riletto.difficolta, "media")
        XCTAssertEqual(riletto.forze, stato.forze, "con le formazioni che sono su un fronte")
        XCTAssertEqual(riletto.regnoAvversario?.riservaSulFronte, "guado")
        let testo = try XCTUnwrap(String(data: dati, encoding: .utf8))
        XCTAssertTrue(testo.contains("\"frontiDellAnno\""), "due fronti non si dicono con la sola campagna dell'anno")
        // Uno stato che si può dire nella forma di prima si scrive com'era (00 §15).
        let nuovo = try String(data: JSONEncoder().encode(try motore.statoIniziale()), encoding: .utf8)
        XCTAssertEqual(nuovo?.contains("\"frontiDellAnno\""), false)
        XCTAssertEqual(nuovo?.contains("\"campagna\""), true)
    }

    // MARK: - I gruppi che confluiscono e il regno che si riprende (incarico 44; RDA-272, RDA-273)

    /// Chi non arriva a uno sciame di nessuna specie passa a un altro: nessun uomo si perde, il suo nome torna libero, e chi
    /// non è armato resta com'è.
    func test_i_gruppi_che_non_formano_uno_sciame_passano_a_un_altro_senza_perdere_nessuno() throws {
        let assetti = try XCTUnwrap(valoriRegno.assetti)
        let minima = try XCTUnwrap(assetti.tagliaMinima(di: "fanteria_leggera"))
        XCTAssertGreaterThan(minima, 1)
        func unita(_ nome: String, _ atomi: Int, _ categoria: CategoriaFormazione = .armato, _ archetipo: IdentificatoreDati = "fanteria_leggera") -> FormazioneDelRegno {
            FormazioneDelRegno(nome: IdentificatoreDati(stringLiteral: nome), categoria: categoria, composizione: [Reparto(archetipo: archetipo, atomi: atomi)])
        }
        func conta(_ f: ForzeDelRegno) -> Int { f.formazioni.reduce(0) { $0 + $1.atomiTotali } }
        let forze = ForzeDelRegno.sciami(formazioni: [unita("a", 18), unita("b", minima - 1), unita("c", 24, .armato, "fanteria_pesante"),
                                                      unita("d", minima - 1), unita("e", 1, .ricognizione(competenza: 5))], prossimoNome: 9)
        let (dopo, accorpati) = forze.accorpandoIPochi(assetti: assetti)
        XCTAssertEqual(accorpati.map(\.unita), ["b", "d"])
        XCTAssertEqual(accorpati.map(\.accoltaDa), ["a", "a"], "chi ha più uomini della loro specie, e non il più numeroso")
        XCTAssertEqual(dopo.formazioni.map(\.nome), ["a", "c", "e"])
        XCTAssertEqual(conta(dopo), conta(forze))
        // Due pochi insieme fanno uno sciame: il primo passa al secondo, e quello resta.
        let soli = ForzeDelRegno.sciami(formazioni: [unita("a", minima - 1), unita("b", minima - 1)], prossimoNome: 9)
        let insieme = soli.accorpandoIPochi(assetti: assetti)
        XCTAssertEqual(insieme.forze.formazioni.count, 1)
        XCTAssertEqual(conta(insieme.forze), conta(soli))
        // Chi non ha nessun altro resta com'è.
        let uno = ForzeDelRegno.sciami(formazioni: [unita("a", 1)], prossimoNome: 9)
        XCTAssertEqual(uno.accorpandoIPochi(assetti: assetti).forze, uno)
        XCTAssertTrue(uno.accorpandoIPochi(assetti: assetti).accorpati.isEmpty)
    }

    /// All'inizio dell'inverno, dalla quarta edizione del regno, e con la frase che lo dice; un regno nato prima non cambia.
    func test_con_l_inverno_il_gruppo_ridotto_a_pochi_confluisce_e_si_dice() throws {
        for (edizione, accade) in [(StatoRegno.edizioneCorrente, true), (3, false)] {
            var stato = try motore.statoIniziale()
            stato.edizione = edizione
            var formazioni = stato.forze.formazioni
            let armati = formazioni.indices.filter { formazioni[$0].categoria.eArmata }
            guard armati.count >= 2 else { return XCTFail("servono due gruppi armati") }
            let pochi = formazioni[armati[0]].nome
            formazioni[armati[0]].composizione = [Reparto(archetipo: "fanteria_leggera", atomi: 1)]
            stato.forze = .sciami(formazioni: formazioni, prossimoNome: 40)
            let eventi = avanti(.attendiInverno, &stato)
            let accorpati = eventi.compactMap { if case .unitaAccorpate(let a) = $0 { return a } else { return nil } }.flatMap { $0 }
            XCTAssertEqual(accorpati.map(\.unita), accade ? [pochi] : [], "edizione \(edizione)")
            XCTAssertEqual(stato.forze.formazioni.contains { $0.nome == pochi }, !accade)
            XCTAssertEqual(stato.registro.contains { if case .unitaAccorpata = $0.fatto { return true } else { return false } }, accade)
        }
    }

    /// LA STRADA DELLA CAPITALE: perduti un confine e poi l'interno e un altro confine, il governo riprende l'interno.
    func test_il_governo_riprende_per_primo_l_interno() throws {
        var stato = try motore.statoIniziale()
        let interno = try XCTUnwrap(valoriRegno.fronti.first { $0.genere == .interno }).identificatore
        let confini = valoriRegno.fronti.filter { $0.genere != .interno && $0.identificatore != "capitale" }.map(\.identificatore)
        stato.territoriPresi = [confini[0], interno, confini[1]]
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), interno)
        stato.edizione = 3
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), confini[1], "prima riprendeva l'ultimo perduto")
        stato.edizione = StatoRegno.edizioneCorrente
        stato.territoriPresi = [confini[0], confini[1]]
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), confini[1], "senza l'interno, l'ultimo perduto")
    }

    /// CHI NON PUÒ PAGARE SI ASSOTTIGLIA (RDA-274): fra reparti della stessa leva se ne va uno della formazione più numerosa, e
    /// non il fondo dell'elenco. L'anno di leva viene prima, come sempre.
    func test_a_parita_di_leva_si_scioglie_un_reparto_della_formazione_piu_numerosa() throws {
        func unita(_ nome: String, _ reparti: [(Int, Int?)]) -> FormazioneDelRegno {
            FormazioneDelRegno(nome: IdentificatoreDati(stringLiteral: nome), categoria: .armato,
                               composizione: reparti.map { Reparto(archetipo: "fanteria_leggera", atomi: $0.0, leva: $0.1) })
        }
        let forze = ForzeDelRegno.sciami(formazioni: [unita("a", [(18, nil), (12, nil)]), unita("b", [(12, nil)]), unita("c", [(6, nil)])], prossimoNome: 9)
        let quota = forze.quotaDiMantenimento(valori: valoriRegno.mantenimento)
        func sciolti(_ f: ForzeDelRegno, meno: Int, nuova: Bool) -> [IdentificatoreDati] {
            f.mantenute(con: f.quotaDiMantenimento(valori: valoriRegno.mantenimento) - meno, valori: valoriRegno.mantenimento, dallaPiuNumerosa: nuova).sciolti.map(\.unita)
        }
        XCTAssertEqual(sciolti(forze, meno: 1, nuova: true), ["a"])
        XCTAssertEqual(sciolti(forze, meno: 13, nuova: true), ["a", "a"], "tolti dodici, la più numerosa è ancora lei")
        XCTAssertEqual(sciolti(forze, meno: 1, nuova: false), ["c"], "prima si cominciava dal fondo")
        XCTAssertEqual(forze.mantenute(con: quota, valori: valoriRegno.mantenimento, dallaPiuNumerosa: true).sciolti, [])
        let conReclute = ForzeDelRegno.sciami(formazioni: [unita("a", [(30, nil)]), unita("b", [(6, 2)])], prossimoNome: 9)
        XCTAssertEqual(sciolti(conReclute, meno: 1, nuova: true), ["b"], "l'ultima leva va per prima")
    }
}
