import XCTest
import Motore
import Dati
import Contenuti

/// L'INVERNO DEGLI AVVERSARI (terza tappa del piano del regno; 01 §5.9.1.6–§5.9.1.8, §14.1, §14.7; A §5.3,
/// §5.4; RDA-163; decisione del titolare del 4 dicembre 2026; incarico 33), sul Motore puro: c'è un regno
/// avversario, uno, con le regole del giocatore e un presidio per fronte; il suo governo ordina per comandi
/// ordinari; in primavera il fronte si trova davanti il presidio che quel regno vi ha; fra una schermata e
/// l'altra dell'inverno arrivano notizie mai certe. Ogni prova cita la regola che verifica.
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
        // Anni di pace: chi marcia sulla patria (incarico 43) ha le sue prove in `PatriaAttaccataTest`.
        valoriRegno.patria = nil
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    private func atomiArmati(_ forze: ForzeDelRegno) -> Int {
        forze.formazioni.filter { $0.categoria.eArmata }.reduce(0) { $0 + $1.atomiTotali }
    }

    /// Applica il comando e, se apre una schermata, gli ordini del governo avversario.
    private func avanti(_ comando: ComandoRegno, _ stato: inout StatoRegno) -> ([EventoRegno], [OrdineDelGoverno]) {
        let (nuovo, eventi, ordini) = motore.applicaConIlGoverno(comando, stato: stato)
        stato = nuovo
        return (eventi, ordini)
    }

    /// Porta il regno, senza campagna, dalla primavera alla primavera successiva.
    private func unAnnoDiPace(_ stato: inout StatoRegno) {
        _ = avanti(.attendiInverno, &stato)
        for _ in 1...MomentoDellAnno.stazioniInvernali { _ = avanti(.prosegui, &stato) }
    }

    /// I territori del regno avversario: i tre confini, l'interno e la capitale (progetto d'insieme §4.2).
    private let fronti: [IdentificatoreDati] = ["guado", "istmo", "pianura_lunga", "selva", "capitale"]

    /// Gli atomi armati del presidio di ciascun fronte, com'è in primavera.
    private func presidi(_ stato: StatoRegno) throws -> [Int] {
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        return fronti.map { avversario.forze(sul: $0).consistenzaInPrimavera.misura }
    }

    // MARK: - 01 §5.9.1.8: un regno avversario, con le regole del giocatore e un presidio per fronte

    func test_01_5_9_1_8_il_regno_avversario_e_uno_con_la_dotazione_del_giocatore_e_un_presidio_per_fronte() throws {
        let stato = try motore.statoIniziale()
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(avversario.regno.riserve, stato.riserve, "le stesse cinque risorse, la stessa dotazione")
        XCTAssertEqual(avversario.regno.anno, 1)
        XCTAssertEqual(avversario.regno.momento, .operativo)
        XCTAssertTrue(avversario.conoscenza.isEmpty)
        XCTAssertNil(avversario.regno.regnoAvversario, "il regno avversario non ha un avversario proprio")
        XCTAssertTrue(avversario.regno.registro.isEmpty)
        // Le sue forze sono quelle che i valori del regno dichiarano: quindici formazioni, tre per territorio —
        // i tre confini, la selva, la capitale (incarico 38) —, ciascuna a presidio del proprio; e la RISERVA,
        // che non presidia alcun fronte ed è tenuta in patria (progetto d'insieme §5.2; incarico 37). La riserva
        // è in due formazioni, il corpo e la guardia del campo (incarico 38): gli stessi trentasei atomi.
        XCTAssertEqual(avversario.regno.forze.formazioni.count, 17)
        XCTAssertEqual(avversario.riserva.formazioni.count, 2)
        XCTAssertEqual(avversario.riserva.consistenzaInArmi.misura, 36)
        XCTAssertTrue(avversario.riserva.formazioni.allSatisfy(\.inPatria))
        XCTAssertEqual(Set(avversario.presidi.keys),
                       Set(avversario.regno.forze.nomiDelleUnita).subtracting(avversario.riserva.nomiDelleUnita),
                       "ogni unità presidia un fronte, salvo la riserva")
        for fronte in fronti { XCTAssertEqual(avversario.unita(sul: fronte).count, 3, fronte) }
        let istmo = avversario.forze(sul: "istmo")
        XCTAssertEqual(istmo.formazioni.map(\.categoria),
                       [.armato, .ricognizione(competenza: 5), .nonArmata(carico: 4, sogliaProtezione: 2)])
        XCTAssertEqual(istmo.formazioni[0].composizione,
                       [Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12]),
                        Reparto(archetipo: "cavalleria_manovrata", atomi: 12, ripartizione: [6, 6])],
                       "organizzate in patria, come quelle del giocatore (incarico 37)")
        XCTAssertEqual(try presidi(stato), [26, 36, 22, 30, 36])
        XCTAssertTrue(stato.notizie.isEmpty, "le notizie arrivano con l'inverno")
        // I nomi delle sue unità sono interni: nessuno è un nome parlato della lista chiusa.
        XCTAssertTrue(Set(avversario.regno.forze.nomiDelleUnita).isDisjoint(with: valoriRegno.nomiDelleUnita))
    }

    func test_00_15_un_regno_senza_scenari_dei_fronti_non_ha_avversario_e_si_codifica_come_prima() throws {
        let senza = try MotoreRegno(valori: valoriRegno).statoIniziale()
        XCTAssertNil(senza.regnoAvversario)
        let testo = String(decoding: try JSONEncoder().encode(senza), as: UTF8.self)
        XCTAssertFalse(testo.contains("regniAvversari") || testo.contains("ultimeNotizie"),
                       "lo stato senza avversario non ne porta il campo: le righe di fondazione scritte prima si rileggono")
        // E l'impronta di uno stato senza avversario è quella di sempre: i campi nuovi vi entrano solo se ci sono.
        var con = senza
        con.regnoAvversario = try motore.statoIniziale().regnoAvversario
        XCTAssertNotEqual(con.impronta(), senza.impronta(), "l'avversario, quando c'è, entra nell'impronta")
        var spostato = con
        let nome = try XCTUnwrap(spostato.regnoAvversario?.unita(sul: "guado").first)
        spostato.regnoAvversario?.presidi[nome] = "istmo"
        XCTAssertNotEqual(spostato.impronta(), con.impronta(), "e così il fronte che ciascuna unità presidia")
        con.regnoAvversario = nil
        XCTAssertEqual(con.impronta(), senza.impronta())
        let riletto = try JSONDecoder().decode(StatoRegno.self, from: try JSONEncoder().encode(try motore.statoIniziale()))
        XCTAssertEqual(riletto.impronta(), try motore.statoIniziale().impronta(), "lo stato con l'avversario si codifica e si rilegge")
    }

    // MARK: - RDA-163: in primavera il fronte si trova davanti il presidio del regno avversario

    /// Rifatto nell'incarico 36. Fino alla build 35 il primo anno ogni fronte era, gruppo per gruppo e
    /// casella per casella, lo scenario di prova a cui rimandava. Ora il fronte è un luogo — la sua mappa —
    /// e ciò che vi si trova sono le forze che i valori del regno dichiarano per il regno avversario su
    /// quel fronte, nelle caselle che dà la regola d'apertura.
    func test_RDA_163_il_primo_anno_il_fronte_trova_le_forze_che_il_regno_avversario_dichiara() throws {
        let stato = try motore.statoIniziale()
        let calendario = CalendarioDiCampagna(anno: 1, giornatePerStagione: valoriRegno.giornatePerStagione)
        for fronte in valoriRegno.fronti {
            let base = MotoreRegno.base(del: fronte)
            XCTAssertTrue(base.gruppiGiocatore.isEmpty && base.gruppiAvversario.isEmpty && base.forzeNemiche.isEmpty,
                          "\(fronte.identificatore): la base di un fronte del gioco è la sola mappa")
            XCTAssertEqual(base.mappa, fronte.mappa)
            let scenario = try PonteRegnoCampagna.scenario(
                delFronte: base, forze: stato.forze, avversarie: stato.regnoAvversario?.forze(sul: fronte.identificatore),
                calendario: calendario, valori: valoriCampagna)
            let dichiarate = valoriRegno.avversari.forzeIniziali.filter { $0.fronte == fronte.identificatore }
            XCTAssertFalse(dichiarate.isEmpty, fronte.identificatore)
            XCTAssertEqual(scenario.gruppiAvversario.map(\.categoria), dichiarate.map(\.formazione.categoria),
                           "\(fronte.identificatore): le formazioni dichiarate, nel loro ordine")
            XCTAssertEqual(scenario.gruppiAvversario.map { $0.composizione.map(\.atomi) },
                           dichiarate.map { $0.formazione.composizione.map(\.atomi) })
            XCTAssertEqual(scenario.gruppiAvversario.map { $0.composizione.map(\.archetipo) },
                           dichiarate.map { $0.formazione.composizione.map(\.archetipo) })
            // Senza un regno avversario la base di un fronte del gioco non ha contro chi combattere.
            XCTAssertThrowsError(try PonteRegnoCampagna.scenario(delFronte: base, forze: stato.forze,
                                                                 calendario: calendario, valori: valoriCampagna)) {
                XCTAssertEqual($0 as? PonteRegnoCampagna.Errore, .fronteSenzaAvversarioArmato)
            }
            XCTAssertNoThrow(try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                       archetipiNoti: Set(valori.archetipi.keys)), fronte.identificatore)
        }
    }

    func test_RDA_163_dopo_un_inverno_il_fronte_rinforzato_si_trova_davanti_il_presidio_con_le_sue_reclute() throws {
        var stato = try motore.statoIniziale()
        unAnnoDiPace(&stato)
        XCTAssertEqual(stato.anno, 2)
        // Le leve pronte in primavera — dodici fanti leggeri — sono una formazione nuova. Il governo le tiene
        // in riserva, che è sotto la sua quota (progetto d'insieme §5.2); qui le si destina al guado, come
        // farebbe a riserva piena, per guardare che cosa il fronte si trova davanti.
        XCTAssertEqual(try presidi(stato), [26, 36, 22, 30, 36])
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let nuova = try XCTUnwrap(avversario.riserva.formazioni.first { $0.arrivo == .primavera })
        XCTAssertEqual(nuova.atomiTotali, 12)
        avversario.presidi[nuova.nome] = "guado"
        avversario.regno.forze = avversario.regno.forze.destinando(nuova.nome, alFronte: true)
        stato.regnoAvversario = avversario
        XCTAssertEqual(try presidi(stato), [38, 36, 22, 30, 36])
        let guado = avversario.forze(sul: "guado")
        XCTAssertEqual(guado.sulFronteInPrimavera.filter { $0.categoria.eArmata }.count, 2,
                       "una formazione armata in più: è la leva di RDA-163")
        let base = try XCTUnwrap(scenari["campagna_piccola"])
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: base, forze: stato.forze, avversarie: guado,
            calendario: CalendarioDiCampagna(anno: 2, giornatePerStagione: valoriRegno.giornatePerStagione),
            valori: valoriCampagna)
        XCTAssertEqual(scenario.gruppiAvversario.count, 4)
        XCTAssertEqual(scenario.gruppiAvversario.map { $0.composizione.reduce(0) { $0 + $1.atomi } }, [26, 3, 4, 12],
                       "ogni formazione col proprio conto di atomi")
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
        XCTAssertTrue(campagna.gruppiOrdinati.allSatisfy { valoriRegno.nomiDelleUnita.contains($0.nome) },
                      "sul fronte i gruppi avversari hanno un nome della lista chiusa, non quello interno")
    }

    func test_01_5_9_1_8_la_cassa_e_una_e_la_riserva_tende_alla_sua_quota_di_cio_che_il_regno_ha_in_armi() throws {
        var stato = try motore.statoIniziale()
        let quota = try XCTUnwrap(valoriRegno.avversari.quotaRiserva)
        struct Vista { let presidi: [Int]; let riserva: Int; let totale: Int }
        func guarda() throws -> Vista {
            let a = try XCTUnwrap(stato.regnoAvversario)
            return Vista(presidi: try presidi(stato), riserva: a.riserva.consistenzaInArmi.misura,
                         totale: a.regno.forze.consistenzaInArmi.misura)
        }
        var visti = [try guarda()]
        for _ in 1...4 { unAnnoDiPace(&stato); visti.append(try guarda()) }
        // All'inizio la riserva è sotto la sua quota di ciò che il regno ha in armi: ciò che si recluta va a
        // lei, e i fronti restano com'erano (progetto d'insieme §5.2; incarico 37). Nulla cala.
        XCTAssertLessThan(Int64(visti[0].riserva) * Scalato.fattore, quota.grezzo * Int64(visti[0].totale))
        for (prima, dopo) in zip(visti, visti.dropFirst()) {
            XCTAssertTrue(zip(prima.presidi, dopo.presidi).allSatisfy { $0.1 >= $0.0 })
            XCTAssertGreaterThanOrEqual(dopo.riserva, prima.riserva)
            XCTAssertGreaterThan(dopo.totale, prima.totale, "ogni inverno il regno recluta")
            if Int64(dopo.riserva) * Scalato.fattore < quota.grezzo * Int64(dopo.totale) {
                XCTAssertEqual(dopo.presidi, prima.presidi, "finché la riserva è sotto la quota i fronti non crescono")
            }
        }
        XCTAssertGreaterThan(visti.last!.riserva, visti.first!.riserva)
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(Set(avversario.presidi.keys),
                       Set(avversario.regno.forze.nomiDelleUnita).subtracting(avversario.riserva.nomiDelleUnita))
        // Una cassa sola: ciò che il regno intero è cresciuto in quattro anni di pace non è tre volte ciò che
        // crescerebbe un regno con un fronte.
        let cresciuto = visti.last!.totale - visti.first!.totale
        XCTAssertGreaterThan(cresciuto, 20)
        XCTAssertLessThan(cresciuto, 120, "non tre volte tanto: i fronti sono tre, il regno è uno")
        // Raggiunta la quota, ciò che si recluta va al fronte più debole: lo si vede su un regno i cui presidi
        // sono piccoli, sicché la riserva con cui comincia è già oltre la metà di ciò che ha in armi.
        var pieno = try motore.statoIniziale()
        var a = try XCTUnwrap(pieno.regnoAvversario)
        let tenute = a.regno.forze.formazioni.map { formazione -> FormazioneDelRegno in
            guard formazione.categoria.eArmata, !formazione.inPatria else { return formazione }
            var piccola = formazione
            piccola.composizione = [Reparto(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6])]
            return piccola
        }
        let seconda = FormazioneDelRegno(nome: motore.nomiAvversari[60], categoria: .armato,
                                         composizione: [Reparto(archetipo: "fanteria_pesante", atomi: 32, ripartizione: [16, 16])],
                                         inPatria: true)
        a.regno.forze = .sciami(formazioni: tenute + [seconda], prossimoNome: 0)
        pieno.regnoAvversario = a
        let riservaPiena = a.riserva.consistenzaInArmi.misura
        XCTAssertEqual(riservaPiena, 68)
        let primaDelleLeve = try presidi(pieno)
        XCTAssertEqual(primaDelleLeve, [6, 6, 6, 6, 6])
        unAnnoDiPace(&pieno)
        let dopoLeLeve = try presidi(pieno)
        XCTAssertGreaterThanOrEqual(zip(primaDelleLeve, dopoLeLeve).filter { $0.0 != $0.1 }.count, 1, "crescono i fronti")
        XCTAssertGreaterThan(dopoLeLeve[0], primaDelleLeve[0], "il più debole; a parità il primo nell'ordine dei fronti")
        XCTAssertEqual(try XCTUnwrap(pieno.regnoAvversario).riserva.consistenzaInArmi.misura, riservaPiena, "la riserva resta com'era")
    }

    func test_RDA_163_un_fronte_senza_presidio_in_armi_non_si_apre() throws {
        var stato = try motore.statoIniziale()
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo)
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let armata = try XCTUnwrap(avversario.forze(sul: "guado").formazioni.first { $0.categoria.eArmata })
        avversario.regno.forze = .sciami(formazioni: avversario.regno.forze.formazioni.filter { $0.nome != armata.nome },
                                         prossimoNome: 0)
        avversario.presidi[armata.nome] = nil
        stato.regnoAvversario = avversario
        // COL MONDO (progetto d'insieme §4.4.1; incarico 38; chiude S35i) il fronte si apre, e non diventa una
        // campagna: il territorio che nessuno difende è preso. Fino alla build 37 l'apertura era rifiutata,
        // perché una campagna contro nessuno si sarebbe vinta senza combattere, col suo premio; e un fronte
        // rimasto senza presidio era un fronte che non si poteva più attaccare.
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "guado"), stato: stato).motivo)
        XCTAssertTrue(motore.senzaDifesa("guado", stato: stato))
        XCTAssertFalse(motore.senzaDifesa("istmo", stato: stato))
        var preso = stato
        let eventi = avanti(.apriCampagna(fronte: "guado"), &preso).0
        guard case .campagnaConclusa(let esito)? = eventi.first else { return XCTFail("il fronte si conclude all'apertura") }
        XCTAssertEqual(esito.senzaDifesa, true)
        XCTAssertEqual([esito.modo, esito.vincitore == .giocatore ? .presa : .inverno], [.presa, .presa])
        XCTAssertTrue(preso.frontiAperti.isEmpty, "nessuna campagna è aperta")
        XCTAssertTrue(preso.forze.formazioni.allSatisfy { $0.fronte == nil }, "nessuno è partito")
        XCTAssertTrue(try XCTUnwrap(preso.regnoAvversario).unita(sul: "guado").isEmpty, "chi vi stava senza armi torna alla riserva")
        XCTAssertEqual(preso.registro.last?.fatto, .territorioSenzaDifesa(territorio: "guado"))
        _ = avanti(.attendiInverno, &preso)
        XCTAssertEqual(preso.territoriPresi, ["guado"], "con l'inverno il territorio è del regno")
        XCTAssertNil(motore.valida(.apriCampagna(fronte: "istmo"), stato: stato).motivo, "gli altri fronti restano")
        // E il ponte lo rifiuta per conto proprio.
        XCTAssertThrowsError(try PonteRegnoCampagna.scenario(
            delFronte: try XCTUnwrap(scenari["campagna_piccola"]), forze: stato.forze,
            avversarie: avversario.forze(sul: "guado"),
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30), valori: valoriCampagna)) {
            XCTAssertEqual($0 as? PonteRegnoCampagna.Errore, .fronteSenzaAvversarioArmato)
        }
    }

    func test_01_5_6_0_4_quando_i_nomi_non_bastano_confluiscono_le_armate_e_gli_atomi_restano() throws {
        let stato = try motore.statoIniziale()
        // Un presidio avversario con venti formazioni armate da tre atomi: più dei nomi che restano.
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

    /// Sulla mappa più piccola — sedici caselle — un presidio di quindici formazioni non entra: le armate
    /// confluiscono finché le caselle bastano, gli atomi restano, e nessun gruppo avversario nasce in una
    /// casella che il giocatore occupa.
    func test_01_5_6_0_2_quando_le_caselle_non_bastano_le_armate_avversarie_confluiscono_e_non_entrano_in_quelle_del_giocatore() throws {
        let stato = try motore.statoIniziale()
        let nomi = ForzeDelRegno.nomiInterni(40)
        let tante = ForzeDelRegno.sciami(formazioni: (0..<15).map {
            FormazioneDelRegno(nome: nomi[$0], categoria: .armato,
                               composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)])
        }, prossimoNome: 15)
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: try XCTUnwrap(scenari["campagna_piccola"]), forze: stato.forze, avversarie: tante,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30), valori: valoriCampagna)
        let sue = scenario.gruppiAvversario.map(\.casella), mie = scenario.gruppiGiocatore.map(\.casella)
        XCTAssertEqual(mie.count, 5)
        XCTAssertLessThanOrEqual(sue.count, 16 - mie.count, "una casella per gruppo, fra quelle che il giocatore non occupa")
        XCTAssertEqual(Set(sue).count, sue.count)
        XCTAssertTrue(Set(sue).isDisjoint(with: mie), "nessun gruppo avversario nasce in una casella del giocatore")
        XCTAssertEqual(scenario.gruppiAvversario.reduce(0) { $0 + $1.composizione.reduce(0) { $0 + $1.atomi } }, 45,
                       "le formazioni confluiscono, gli atomi no")
        XCTAssertNoThrow(try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                   archetipiNoti: Set(valori.archetipi.keys)))
    }

    // MARK: - 01 §14.7: l'inverno vale anche per l'avversario

    func test_01_14_7_d_inverno_il_regno_avversario_riceve_l_entrata_paga_il_mantenimento_e_ordina() throws {
        var stato = try motore.statoIniziale()
        let prima = stato
        let (_, ordini) = avanti(.attendiInverno, &stato)
        let entrata = motore.entrata(dopo: nil)
        // COL MONDO (progetto d'insieme §4.4.1; incarico 38) la rendita di un regno avversario è la somma di
        // quelle dei territori che tiene: la regola è quella del giocatore, che ha la rendita di ciò che possiede.
        let sua = motore.renditaAvversaria(prima)
        XCTAssertEqual(sua, Riserve(["denaro": 280, "uomini": 33, "metalli": 43, "materiale": 43, "animali": 17]),
                       "tre confini, la selva e la capitale")
        let era = try XCTUnwrap(prima.regnoAvversario), avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(avversario.regno.momento, .inverno(stazione: 1))
        XCTAssertEqual(avversario.regno.entrataDellAnno, sua, "la rendita dei suoi territori, per una quota che di riferimento è uno")
        XCTAssertEqual(avversario.regno.mantenimento[.denaro], 221,
                       "mantiene tutto ciò che tiene in armi e non, sui cinque territori e in riserva: una moneta per atomo (incarico 37)")
        XCTAssertEqual(ordini.map(\.voce), ["leva_fanteria_leggera"],
                       "ogni voce che può pagare, una volta, nell'ordine dei valori: pagato il mantenimento gli resta la leva leggera")
        XCTAssertEqual(avversario.regno.lavori.map(\.voce), ordini.map(\.voce), "ogni ordine è un lavoro del suo regno")
        // Il conto torna: ciò che aveva, più l'entrata, meno il mantenimento, meno i lavori.
        let speso = avversario.regno.lavori.reduce(Riserve.vuote) { $0 + $1.costo }
        XCTAssertEqual(avversario.regno.riserve, era.regno.riserve + sua - avversario.regno.mantenimento - speso)
        XCTAssertTrue(Risorsa.allCases.allSatisfy { avversario.regno.riserve[$0] >= 0 }, "il governo non va in debito")
        XCTAssertTrue(avversario.regno.registro.isEmpty, "il registro del regno avversario non lo legge nessuno")
        // Il giocatore non ha speso nulla di suo per gli ordini dell'altro.
        XCTAssertEqual(stato.riserve, prima.riserve + entrata - stato.mantenimento)
        XCTAssertTrue(stato.lavori.isEmpty)
    }

    func test_A_5_3_gli_ordini_del_governo_sono_comandi_ordinari_validi_e_deterministici() throws {
        var stato = try motore.statoIniziale()
        let (aperto, _) = motore.applica(.attendiInverno, stato: stato)
        let ordini = motore.ordiniDelGoverno(stato: aperto)
        XCTAssertEqual(ordini, motore.ordiniDelGoverno(stato: aperto), "funzione dello stato: nessuna estrazione")
        XCTAssertFalse(ordini.isEmpty)
        // Ciascuno è valido nel momento in cui tocca a lui, e porta al regno avversario ciò che il comando
        // del giocatore porterebbe al suo.
        stato = aperto
        for ordine in ordini {
            XCTAssertTrue(motore.valida(ordine, stato: stato), "\(ordine)")
            let era = try XCTUnwrap(stato.regnoAvversario).regno
            let atteso = motore.applica(ordine.comando, stato: era).0
            motore.applica(ordine, in: &stato)
            XCTAssertEqual(try XCTUnwrap(stato.regnoAvversario).regno, atteso)
        }
        // Un governo che ha reparti addestrati li conserva PER PRIMI, uno per uno: chi non paga il
        // mantenimento perde il miglioramento (01 §4.14).
        var ricco = aperto
        var formazioni = try XCTUnwrap(ricco.regnoAvversario).regno.forze.formazioni
        formazioni[0].composizione = formazioni[0].composizione.map { $0.con(miglioramento: "addestramento_mirato") }
        ricco.regnoAvversario?.regno.forze = .sciami(formazioni: formazioni, prossimoNome: formazioni.count)
        let conservati = motore.ordiniDelGoverno(stato: ricco)
        XCTAssertEqual(Array(conservati.prefix(2)).map(\.voce), ["mantenimento_addestramento", "mantenimento_addestramento"])
        XCTAssertEqual(Array(conservati.prefix(2)).map(\.bersaglio?.elemento), [0, 1], "un ordine per ciascun reparto addestrato")
        // Un ordine che il regno non può pagare non è valido; senza regno avversario nessun ordine lo è.
        var povero = stato
        povero.regnoAvversario?.regno.riserve = .vuote
        XCTAssertFalse(motore.valida(OrdineDelGoverno(voce: "leva_fanteria_leggera"), stato: povero))
        XCTAssertFalse(motore.valida(OrdineDelGoverno(voce: "leva_fanteria_leggera"),
                                     stato: try MotoreRegno(valori: valoriRegno).statoIniziale()))
        // Fuori dall'inverno il governo non ordina.
        XCTAssertTrue(motore.ordiniDelGoverno(stato: try motore.statoIniziale()).isEmpty)
        // Nell'ultima schermata spende ciò che resta, finché nessuna voce è più ordinabile.
        var ultima = aperto
        ultima.momento = .inverno(stazione: 4)
        ultima.regnoAvversario?.regno.momento = .inverno(stazione: 4)
        ultima.regnoAvversario?.regno.riserve = Riserve(["denaro": 1000, "uomini": 20, "metalli": 100, "materiale": 0, "animali": 0])
        let finali = motore.ordiniDelGoverno(stato: ultima)
        for ordine in finali { motore.applica(ordine, in: &ultima) }
        XCTAssertGreaterThan(finali.count, 2)
        XCTAssertTrue(motore.ordiniDelGoverno(stato: ultima).allSatisfy { _ in false }, "non resta nulla di ordinabile")
    }

    func test_01_14_7_in_primavera_le_reclute_avversarie_entrano_presidiano_un_fronte_e_l_anno_avanza() throws {
        var stato = try motore.statoIniziale()
        unAnnoDiPace(&stato)
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(avversario.regno.anno, 2)
        XCTAssertEqual(avversario.regno.momento, .operativo)
        XCTAssertEqual(avversario.regno.campagna, .nonAperta)
        XCTAssertTrue(avversario.regno.lavori.isEmpty)
        XCTAssertTrue(avversario.conoscenza.isEmpty)
        XCTAssertEqual(avversario.regno.forze.formazioni.count, 18, "le diciassette con cui comincia e una formazione di reclute, quella di primavera")
        XCTAssertEqual(Set(avversario.presidi.keys),
                       Set(avversario.regno.forze.nomiDelleUnita).subtracting(avversario.riserva.nomiDelleUnita),
                       "ogni unità presidia un fronte, oppure è della riserva")
        XCTAssertEqual(avversario.riserva.formazioni.count, 3, "le reclute vanno alla riserva, che è sotto la sua quota")
        // Il riporto vale anche per lui (01 §5.5.1.4).
        let tetto = motore.tettoDelRiporto(entrata: motore.renditaAvversaria(stato))
        XCTAssertTrue(Risorsa.allCases.allSatisfy { avversario.regno.riserve[$0] <= tetto[$0] })
        // Un secondo inverno: le reclute dell'estate ci sono, e il governo ordina ancora.
        _ = avanti(.attendiInverno, &stato)
        avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertTrue(avversario.regno.forze.formazioni.allSatisfy { $0.arrivo == nil }, "con l'inverno gli arrivi sono giunti")
        XCTAssertFalse(avversario.regno.lavori.isEmpty)
        XCTAssertEqual(try presidi(stato), [26, 36, 22, 30, 36], "i confini restano com'erano: la riserva era sotto la sua quota")
        XCTAssertGreaterThan(avversario.riserva.consistenzaInArmi.misura, 36)
    }

    func test_01_14_1_la_difficolta_agisce_sull_entrata_dell_avversario_e_su_nient_altro() throws {
        // I TRE LIVELLI (progetto d'insieme §5.5; incarico 38): la quota dell'entrata che il regno avversario
        // riceve, e nient'altro. Il livello è del regno dalla nascita.
        func regno(_ livello: IdentificatoreDati?) throws -> StatoRegno {
            motore.applica(.attendiInverno, stato: try motore.statoIniziale(difficolta: livello)).0
        }
        let facile = try regno("facile"), media = try regno("media"), difficile = try regno("difficile")
        XCTAssertEqual(try regno(nil).impronta(), media.impronta(), "senza dirlo il regno nasce al livello di riferimento")
        XCTAssertEqual(facile.entrataDellAnno, media.entrataDellAnno, "l'entrata del giocatore non cambia")
        XCTAssertEqual(difficile.entrataDellAnno, media.entrataDellAnno)
        let f = try XCTUnwrap(facile.regnoAvversario), m = try XCTUnwrap(media.regnoAvversario), d = try XCTUnwrap(difficile.regnoAvversario)
        for risorsa in Risorsa.allCases {
            let rendita = m.regno.entrataDellAnno[risorsa]
            XCTAssertEqual(f.regno.entrataDellAnno[risorsa], rendita * 65 / 100, "\(risorsa): sessantacinque centesimi, troncati (RDA-274)")
            XCTAssertEqual(d.regno.entrataDellAnno[risorsa], rendita * 145 / 100, "\(risorsa): uno e quarantacinque centesimi, troncati (RDA-246)")
        }
        XCTAssertEqual(m.regno.entrataDellAnno[.denaro], 280)
        XCTAssertEqual([f.regno.entrataDellAnno[.denaro], d.regno.entrataDellAnno[.denaro]], [182, 406])
        let nascita = try ["facile", "media", "difficile"].map { try motore.statoIniziale(difficolta: $0).regnoAvversario?.regno.forze }
        XCTAssertEqual(Set(nascita).count, 1, "le forze con cui comincia non dipendono dalla difficoltà")
        // Al livello facile l'entrata del primo inverno non paga tutto l'esercito, e il regno scioglie i reparti
        // reclutati per ultimi, con la regola di tutti (01 §4.14.1.1): sono della RISERVA in patria, e i presidi dei
        // territori restano quelli della media (incarico 40).
        let sulCampo = { (r: RegnoAvversario) in r.regno.forze.formazioni.filter { !$0.inPatria } }
        XCTAssertEqual(sulCampo(f), sulCampo(m), "i presidi non cambiano")
        let inPatria = { (r: RegnoAvversario) in r.regno.forze.formazioni.filter(\.inPatria).reduce(0) { $0 + $1.atomiTotali } }
        XCTAssertEqual([inPatria(f), inPatria(m)], [0, 36], "della riserva scioglie ciò che non può pagare")
        XCTAssertEqual(d.regno.forze, m.regno.forze)
        XCTAssertEqual(d.regno.mantenimento, m.regno.mantenimento, "né il mantenimento")
        XCTAssertLessThan(f.regno.mantenimento[.denaro], m.regno.mantenimento[.denaro], "chi ha sciolto dei reparti ne paga di meno")
        XCTAssertEqual(d.regno.mantenimento, m.regno.mantenimento)
        // Un livello che i valori non dichiarano non fa nascere un regno.
        XCTAssertThrowsError(try motore.statoIniziale(difficolta: "impossibile"))
        // D'INVERNO SI PUÒ CAMBIARE, con effetto dall'entrata seguente; fuori dall'inverno no.
        var stato = try motore.statoIniziale()
        XCTAssertEqual(motore.valida(.scegliDifficolta(livello: "difficile"), stato: stato).motivo, .nonEInverno)
        _ = avanti(.attendiInverno, &stato)
        XCTAssertEqual(motore.valida(.scegliDifficolta(livello: "impossibile"), stato: stato).motivo, .livelloIgnoto)
        let (eventi, _) = avanti(.scegliDifficolta(livello: "difficile"), &stato)
        XCTAssertEqual(eventi, [.difficoltaScelta(livello: "difficile")])
        XCTAssertEqual(stato.difficolta, "difficile")
        XCTAssertEqual(stato.regnoAvversario?.regno.entrataDellAnno[.denaro], 280, "l'entrata di quest'inverno è già arrivata")
        for _ in 1...MomentoDellAnno.stazioniInvernali { _ = avanti(.prosegui, &stato) }
        _ = avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.regnoAvversario?.regno.entrataDellAnno[.denaro], 406, "dall'entrata seguente vale la quota nuova")
    }

    // MARK: - Il ritorno: dopo la campagna il presidio è ciò che il fronte restituisce

    private func esito(fronte: IdentificatoreDati, anno: Int = 1, vince parte: Parte?, modo: ConclusioneCampagna.Modo,
                       tornano: [FormazioneDelRegno], suoi: [FormazioneDelRegno], vinte: Int = 1, perse: Int = 2,
                       conoscenza: ConoscenzaDelFronte = .nessuna) -> EsitoCampagna {
        EsitoCampagna(fronte: fronte, anno: anno, modo: modo, vincitore: parte, giornate: 12,
                      battaglieVinte: vinte, battagliePerse: perse,
                      superstiti: .sciami(formazioni: tornano, prossimoNome: 0),
                      superstitiAvversari: .sciami(formazioni: suoi, prossimoNome: 0), conoscenza: conoscenza)
    }

    func test_01_5_9_1_8_dopo_la_campagna_il_presidio_e_cio_che_il_fronte_restituisce_e_gli_altri_restano() throws {
        var stato = try motore.statoIniziale()
        stato = motore.applica(.apriCampagna(fronte: "istmo"), stato: stato).0
        XCTAssertEqual(stato.regnoAvversario?.regno.campagna, .aperta(fronte: "istmo"))
        let prima = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(prima.riservaSulFronte, "istmo", "la riserva è accorsa al fronte che si è aperto (progetto d'insieme §5.2)")
        // L'avversario perde la cavalleria e metà della fanteria; gli restano gli esploratori. L'inverno
        // interrompe la campagna: il territorio resta suo, e con esso il presidio.
        let suoi = [FormazioneDelRegno(nome: "falco", categoria: .armato,
                                       composizione: [Reparto(archetipo: "fanteria_pesante", atomi: 12)]),
                    FormazioneDelRegno(nome: "aquila", categoria: .ricognizione(competenza: 5),
                                       composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)])]
        let conoscenza = ConoscenzaDelFronte(penetrazione: 60, conquista: false, ricognizione: 1, torri: 0)
        let riportato = esito(fronte: "istmo", vince: nil, modo: .inverno,
                              tornano: stato.forze.formazioni, suoi: suoi, conoscenza: conoscenza)
        _ = motore.applicaEsito(riportato, in: &stato)
        let dopo = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(dopo.forze(sul: "istmo").formazioni.map(\.composizione), suoi.map(\.composizione))
        XCTAssertEqual(dopo.forze(sul: "guado"), prima.forze(sul: "guado"), "gli altri presidi restano com'erano")
        XCTAssertEqual(dopo.forze(sul: "pianura_lunga"), prima.forze(sul: "pianura_lunga"))
        XCTAssertEqual(dopo.forze(sul: "selva"), prima.forze(sul: "selva"))
        XCTAssertEqual(dopo.forze(sul: "capitale"), prima.forze(sul: "capitale"))
        XCTAssertEqual(Set(dopo.presidi.keys),
                       Set(dopo.regno.forze.nomiDelleUnita).subtracting(dopo.riserva.nomiDelleUnita),
                       "nessun nome resta a presidiare senza unità")
        XCTAssertEqual(dopo.riserva, prima.riserva, "un esito che non porta la riserva non la tocca")
        XCTAssertNil(dopo.riservaSulFronte, "concluso il fronte la riserva è di nuovo in patria")
        XCTAssertTrue(Set(dopo.regno.forze.nomiDelleUnita).isDisjoint(with: ["falco", "aquila"]),
                      "chi rientra riprende un nome interno: quelli del fronte non entrano nel suo regno")
        XCTAssertEqual(dopo.conoscenza, ["istmo": conoscenza], "ciò che la campagna ha fatto sapere vale per l'inverno che segue")
        // L'esito visto dalla sua parte: nessuno ha vinto la campagna, ha vinto le battaglie che il giocatore ha perso.
        let suo = try XCTUnwrap(dopo.regno.campagna.esito)
        XCTAssertNil(suo.vincitore)
        XCTAssertFalse(suo.vinta)
        XCTAssertEqual([suo.battaglieVinte, suo.battagliePerse], [2, 1])
        // E d'inverno la sua entrata è quella che la regola del giocatore dà a quell'esito: la rendita di ciò che
        // possiede e due premi, che valgono a chiunque quanto valgono al giocatore.
        _ = avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.territoriPresi, [], "l'inverno che interrompe non cambia padrone a nessun territorio")
        XCTAssertEqual(stato.regnoAvversario?.regno.entrataDellAnno[.denaro], 320,
                       "duecentottanta di rendita dei cinque territori e venti per ciascuna delle due battaglie vinte")
        // Ciò che la campagna ha fatto sapere vale per l'inverno che la segue — la notizia sull'istmo è già
        // più precisa del fondo alla prima schermata —, e con la primavera non vale più: «in quella campagna»
        // (01 §5.9.1.7).
        XCTAssertGreaterThan(try XCTUnwrap(stato.notizia(di: "istmo")).livello, 1)
        XCTAssertEqual(try XCTUnwrap(stato.notizia(di: "guado")).livello, 1)
        for _ in 1...4 { _ = avanti(.prosegui, &stato) }
        XCTAssertEqual(stato.regnoAvversario?.conoscenza, [:], "con la primavera ciò che quella campagna aveva fatto sapere non vale più")
        _ = avanti(.attendiInverno, &stato)
        XCTAssertEqual(try XCTUnwrap(stato.notizia(di: "istmo")).livello, 1, "l'inverno dopo, senza campagna, torna il fondo")
    }

    func test_01_5_9_1_8_l_avversario_che_vince_la_campagna_ne_ha_il_premio_come_lo_avrebbe_il_giocatore() throws {
        var stato = try motore.statoIniziale()
        stato = motore.applica(.apriCampagna(fronte: "guado"), stato: stato).0
        let suoi = try XCTUnwrap(stato.regnoAvversario).forze(sul: "guado").formazioni
        _ = motore.applicaEsito(esito(fronte: "guado", vince: .avversario, modo: .presa, tornano: [], suoi: suoi,
                                      vinte: 0, perse: 1), in: &stato)
        _ = avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.regnoAvversario?.regno.entrataDellAnno[.denaro], 300,
                       "la rendita dei cinque territori e un premio di battaglia: con l'esito territoriale la campagna vinta non ha più un premio suo (progetto d'insieme §4.4)")
        XCTAssertEqual(stato.entrataDellAnno[.denaro], 200, "il giocatore che ha perso ha la sola rendita")
        XCTAssertEqual(stato.territoriPresi, [], "chi attaccava e ha perduto non cambia nulla")
    }

    /// Dalla seconda edizione delle regole (progetto d'insieme §5.2; incarico 37; chiude S31m) le reclute
    /// avversarie d'estate e d'autunno raggiungono il fronte nell'anno, con la regola del giocatore; e la riserva
    /// che il governo chiama all'apertura arriva dopo le giornate di viaggio, riunita in una formazione sola.
    func test_progetto_5_2_la_riserva_e_le_reclute_d_estate_dell_avversario_arrivano_a_campagna_aperta() throws {
        var stato = try motore.statoIniziale()
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let nome = motore.nomiAvversari[50]
        let estiva = FormazioneDelRegno(nome: nome, categoria: .armato,
                                        composizione: [Reparto(archetipo: "cavalleria_manovrata", atomi: 6, leva: 1, ripartizione: [6])],
                                        arrivo: .estate)
        avversario.regno.forze = .sciami(formazioni: avversario.regno.forze.formazioni + [estiva], prossimoNome: 0)
        avversario.presidi[nome] = "guado"
        stato.regnoAvversario = avversario
        let fronte = try XCTUnwrap(valoriRegno.fronte("guado"))
        let scenario = try PonteRegnoCampagna.scenario(delFronte: MotoreRegno.base(del: fronte), fronte: "guado",
                                                       regno: stato, valoriRegno: valoriRegno, valori: valoriCampagna)
        XCTAssertEqual(scenario.regole?.edizione, RegoleDiCampagna.edizioneCorrente)
        XCTAssertEqual(scenario.regole?.ufficiale, valoriRegno.avversari.ufficiale(del: "guado"))
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        XCTAssertEqual(scenario.arriviAvversari.map(\.giorno).sorted(), [viaggio + 1, valoriRegno.giornatePerStagione + 1])
        let riserva = try XCTUnwrap(scenario.arriviAvversari.first { $0.riserva == true })
        XCTAssertEqual(riserva.giorno, viaggio + 1, "la riserva è chiamata all'apertura, e viaggia")
        XCTAssertEqual(riserva.composizione.reduce(0) { $0 + $1.atomi }, 36, "tutta la riserva in armi, in una formazione")
        XCTAssertEqual(scenario.gruppiAvversario.filter { $0.categoria == "armato" }.map { $0.composizione.reduce(0) { $0 + $1.atomi } },
                       [26], "sul fronte dalla prima giornata c'è il presidio di primavera, e nient'altro")
        // La campagna nasce; alla sesta giornata la riserva è un gruppo avversario accanto al suo quartier generale.
        var campagna = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        XCTAssertEqual(campagna.arriviInAttesa?.filter { $0.diChi == .avversario }.count, 2)
        XCTAssertEqual(campagna.riservaAvversaria?.count, 1)
        campagna.giorno = viaggio + 1
        _ = MotoreCampagna.consegnaGliArrivi(&campagna)
        let arrivata = try XCTUnwrap(campagna.gruppi.values.first { $0.nome == campagna.riservaAvversaria?.first })
        XCTAssertEqual(arrivata.parte, .avversario)
        XCTAssertEqual(arrivata.atomiTotali, 36)
        XCTAssertLessThanOrEqual(campagna.griglia.distanza(arrivata.posizione, campagna.mappa.quartierGenerale(di: .avversario)), 2)
        XCTAssertEqual(campagna.arriviInAttesa?.count, 1, "le reclute d'estate attendono la loro stagione")
        // A campagna conclusa la riserva torna riserva, e le reclute mai giunte tornano al presidio.
        campagna.conclusione = ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: 90)
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: campagna, fronte: "guado", assetti: valori.assetti))
        XCTAssertEqual(esito.riservaAvversaria?.consistenzaInArmi.misura, 36)
        stato = motore.applica(.apriCampagna(fronte: "guado"), stato: stato).0
        let prima = try XCTUnwrap(stato.regnoAvversario)
        _ = motore.applicaEsito(esito, in: &stato)
        let dopo = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(dopo.riserva.consistenzaInArmi.misura, 36, "ciò che resta della riserva torna alla riserva")
        XCTAssertEqual(dopo.forze(sul: "guado").consistenzaInArmi.misura, 26 + 6, "il presidio riprende le sue, reclute comprese")
        XCTAssertEqual(dopo.regno.forze.consistenzaInArmi.misura, prima.regno.forze.consistenzaInArmi.misura)
        XCTAssertEqual(dopo.forze(sul: "istmo"), prima.forze(sul: "istmo"))
    }

    /// I NOMI DELLA LISTA CHIUSA BASTANO SEMPRE ALL'AVVERSARIO (01 §5.6.0.4; incarico 37). Il regno del
    /// giocatore non prende mai gli ultimi nomi che i valori lasciano all'avversario: raggiunto il tetto le
    /// reclute confluiscono, e la campagna nasce anche se il giocatore tiene in patria tutte le sue unità tranne
    /// una. Il guasto di proposito è il regno di prima, senza il tetto: ventuno unità, venti in patria, e al
    /// presidio, alla ricognizione, alla formazione non armata e alla riserva dell'avversario restano tre nomi
    /// — è la corsa `diretto:42:quanti_gruppi:tre` del bilanciamento, che si fermava alla nascita della campagna.
    func test_incarico_37_i_nomi_della_lista_chiusa_bastano_sempre_all_avversario() throws {
        let stato = try motore.statoIniziale()
        let lasciati = try XCTUnwrap(valoriRegno.nomiPerLAvversario)
        let tetto = try XCTUnwrap(valoriRegno.tettoDelleUnita)
        XCTAssertEqual(tetto, valoriRegno.nomiDelleUnita.count - lasciati)
        let leggera = Reparto(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6])
        /// Un regno di tante unità armate, tutte in patria tranne la prima.
        func regno(di quante: Int) -> ForzeDelRegno {
            .sciami(formazioni: valoriRegno.nomiDelleUnita.prefix(quante).enumerated().map { indice, nome in
                FormazioneDelRegno(nome: nome, categoria: .armato, composizione: [leggera], inPatria: indice > 0)
            }, prossimoNome: quante)
        }
        let fronte = try XCTUnwrap(valoriRegno.fronte("guado"))
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        func scenario(_ forze: ForzeDelRegno, lasciati: Int?) throws -> ScenarioCampagna {
            try PonteRegnoCampagna.scenario(
                delFronte: MotoreRegno.base(del: fronte), forze: forze, avversarie: avversario.forze(sul: "guado"),
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: valoriRegno.giornatePerStagione),
                valori: valoriCampagna, edizione: RegoleDiCampagna.edizioneCorrente,
                ufficiale: valoriRegno.avversari.ufficiale(del: "guado"), riserva: avversario.riserva,
                giornateDiViaggio: valoriRegno.giornateDiViaggio, nomiPerLAvversario: lasciati)
        }
        let archetipi = Set(valori.archetipi.keys)

        // Al tetto la campagna nasce: l'avversario ha i suoi quattro nomi, e quelli che non usa restano riservati.
        let alTetto = try scenario(regno(di: tetto), lasciati: lasciati)
        XCTAssertEqual(alTetto.gruppiAvversario.count + alTetto.arriviAvversari.count, 4)
        XCTAssertEqual(alTetto.nomiRiservati.count, (tetto - 1) + (lasciati - 4), "le unità in patria, e i nomi lasciati che quest'anno non servono")
        let campagna = try FabbricaCampagna.crea(scenario: alTetto, valori: valoriCampagna, archetipiNoti: archetipi)
        XCTAssertEqual(campagna.gruppi(di: .avversario).count, 3)
        XCTAssertEqual(campagna.arriviInAttesa?.filter { $0.diChi == .avversario }.count, 1)
        let nomiSulFronte = campagna.gruppiOrdinati.map(\.nome) + (campagna.arriviInAttesa ?? []).map(\.nome)
        XCTAssertEqual(Set(nomiSulFronte).count, nomiSulFronte.count)
        XCTAssertTrue(Set(nomiSulFronte).isDisjoint(with: alTetto.nomiRiservati))
        // E sul fronte il giocatore non può più dividere: nessun nome è libero per un gruppo che nasce.
        XCTAssertNil(MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna).prossimoNomeLibero(campagna))

        // Raggiunto il tetto le reclute confluiscono nell'ultima formazione armata; un'unità sotto, nascono.
        let leva: [(effetto: EffettoMilitare, pronto: Stagione)] = [(.reclutaReparto(archetipo: "fanteria_leggera", atomi: 6), .primavera)]
        let piena = regno(di: tetto).dopoLaPrimavera(reclute: leva, miglioramenti: [], mantenuti: [], anno: 2,
                                                    nomi: valoriRegno.nomiDelleUnita, tetto: tetto)
        XCTAssertEqual(piena.forze.formazioni.count, tetto)
        XCTAssertEqual(piena.ingressi.map(\.confluite), [true])
        XCTAssertEqual(piena.forze.formazioni.last?.atomiTotali, 12)
        let quasi = regno(di: tetto - 1).dopoLaPrimavera(reclute: leva, miglioramenti: [], mantenuti: [], anno: 2,
                                                        nomi: valoriRegno.nomiDelleUnita, tetto: tetto)
        XCTAssertEqual(quasi.forze.formazioni.count, tetto)
        XCTAssertEqual(quasi.ingressi.map(\.confluite), [false])

        // IL GUASTO DI PROPOSITO: il regno di prima, senza tetto, con ventuno unità.
        let troppe = regno(di: valoriRegno.nomiDelleUnita.count - 3)
        XCTAssertThrowsError(try FabbricaCampagna.crea(scenario: try scenario(troppe, lasciati: nil), valori: valoriCampagna,
                                                       archetipiNoti: archetipi)) {
            XCTAssertEqual($0 as? FabbricaCampagna.ErroreScenario, .nomiInsufficienti(richiesti: 4, disponibili: 3))
        }
    }

    // MARK: - 01 §5.9.1.7 e la decisione del 4 dicembre: le notizie

    func test_01_5_9_1_1_le_notizie_arrivano_a_ogni_schermata_e_con_la_primavera_una_per_fronte() throws {
        var stato = try motore.statoIniziale()
        var arrivi: [Int] = []
        func raccogli(_ eventi: [EventoRegno]) {
            for evento in eventi {
                if case .notizieArrivate(let arrivo, let notizie) = evento {
                    arrivi.append(arrivo)
                    XCTAssertEqual(notizie.map(\.fronte), fronti + [Notizia.riserva], "una per fronte, e la riserva")
                    XCTAssertTrue(notizie.allSatisfy { $0.arrivo == arrivo })
                    XCTAssertEqual(stato.notizie, notizie, "le ultime notizie restano nello stato")
                }
            }
        }
        raccogli(avanti(.attendiInverno, &stato).0)
        for _ in 1...4 { raccogli(avanti(.prosegui, &stato).0) }
        XCTAssertEqual(arrivi, [1, 2, 3, 4, 5], "una per schermata, e quelle più nitide con la primavera (01 §5.9.1.1)")
        XCTAssertEqual(stato.momento, .operativo)
        XCTAssertEqual(stato.notizie.map(\.arrivo), [5, 5, 5, 5, 5, 5], "in primavera restano le ultime: è su quelle che si sceglie il fronte")
        // Ogni notizia è nel registro della patria: trenta in un inverno, sei per arrivo.
        let nelRegistro = stato.registro.compactMap { voce -> Notizia? in
            if case .notiziaArrivata(let notizia) = voce.fatto { return notizia } else { return nil }
        }
        XCTAssertEqual(nelRegistro.map(\.arrivo), (1...5).flatMap { Array(repeating: $0, count: 6) })
        // Le notizie di primavera dicono ciò che il fronte trova davvero: nulla può più cambiare.
        for (notizia, veri) in zip(stato.notizie, try presidi(stato)) { XCTAssertTrue(notizia.misura.contiene(veri), "\(notizia)") }
        // Un regno senza avversario non riceve notizie.
        let solo = MotoreRegno(valori: valoriRegno)
        let (dopo, eventi) = solo.applica(.attendiInverno, stato: try solo.statoIniziale())
        XCTAssertFalse(eventi.contains { if case .notizieArrivate = $0 { return true } else { return false } })
        XCTAssertTrue(dopo.notizie.isEmpty)
    }

    func test_01_5_9_1_7_una_notizia_non_e_mai_un_numero_solo_e_contiene_cio_che_descrive() throws {
        var stato = try motore.statoIniziale()
        var viste = 0
        /// Ciò che il regno avversario avrà su ciascun fronte in primavera per come stanno le cose, contato
        /// qui: il presidio, più le leve pronte in primavera sul fronte dove è più debole.
        /// Ultima la riserva: ciò che è tenuto in patria in armi, più le leve che vi andranno — tutte, finché
        /// la riserva è sotto la sua quota di ciò che il regno ha in armi (progetto d'insieme §5.2).
        func attesi(_ avversario: RegnoAvversario) -> [Int] {
            var atomi = fronti.map { avversario.forze(sul: $0).consistenzaInPrimavera.misura }
            var riserva = avversario.riserva.consistenzaInArmi.misura
            let quota = valoriRegno.avversari.quotaRiserva!
            var perStagione: [(Stagione, Int)] = []
            for stagione in Stagione.allCases {
                var leve = 0
                for lavoro in avversario.regno.lavori where lavoro.pronto == stagione {
                    if case .reclutaReparto(_, let reclutati) = lavoro.effetto { leve += reclutati }
                }
                if leve > 0 { perStagione.append((stagione, leve)) }
            }
            let totale = avversario.regno.forze.consistenzaInArmi.misura + perStagione.reduce(0) { $0 + $1.1 }
            for (stagione, leve) in perStagione {
                if Int64(riserva) * Scalato.fattore < quota.grezzo * Int64(totale) {
                    riserva += leve
                } else if stagione == .primavera, let debole = atomi.indices.min(by: { atomi[$0] < atomi[$1] }) {
                    atomi[debole] += leve
                }
            }
            return atomi + [riserva]
        }
        func controlla(_ avversario: RegnoAvversario?, _ notizie: [Notizia]) throws {
            let veri = attesi(try XCTUnwrap(avversario))
            XCTAssertEqual(notizie.count, 6)
            for (notizia, vero) in zip(notizie, veri) {
                XCTAssertTrue(notizia.misura.contiene(vero), "\(notizia): \(vero)")
                XCTAssertGreaterThanOrEqual(notizia.misura.ampiezza, ValoriNotizie.passoMinimo)
                if let unita = notizia.unita { XCTAssertGreaterThanOrEqual(unita.ampiezza, 1, "almeno due valori possibili") }
                viste += 1
            }
        }
        for anno in 1...3 {
            var aperto = motore.applica(.attendiInverno, stato: stato).0
            try controlla(aperto.regnoAvversario, aperto.notizie)
            for ordine in motore.ordiniDelGoverno(stato: aperto) { motore.applica(ordine, in: &aperto) }
            stato = aperto
            for stazione in 1...4 {
                let prima = stato
                aperto = motore.applica(.prosegui, stato: stato).0
                // Le notizie di primavera descrivono l'avversario com'era alla fine dell'inverno.
                try controlla(stazione == 4 ? prima.regnoAvversario : aperto.regnoAvversario, aperto.notizie)
                for ordine in motore.ordiniDelGoverno(stato: aperto) { motore.applica(ordine, in: &aperto) }
                stato = aperto
            }
            XCTAssertEqual(stato.anno, anno + 1)
        }
        XCTAssertEqual(viste, 90, "tre inverni, cinque arrivi, cinque territori e la riserva")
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
        // Sullo stesso presidio, la notizia più precisa sta dentro la più vaga; e la precisione di un
        // fronte non tocca gli altri.
        let stato = motore.applica(.attendiInverno, stato: try motore.statoIniziale()).0
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let vaga = motore.notizia(su: avversario, fronte: "istmo", arrivo: 1)
        let altrove = motore.notizia(su: avversario, fronte: "guado", arrivo: 4)
        avversario.conoscenza["istmo"] = ConoscenzaDelFronte(penetrazione: 100, conquista: true, ricognizione: 2, torri: 3)
        let precisa = motore.notizia(su: avversario, fronte: "istmo", arrivo: 4)
        XCTAssertEqual(motore.notizia(su: avversario, fronte: "guado", arrivo: 4), altrove)
        XCTAssertEqual(vaga.livello, 1)
        XCTAssertNil(vaga.unita, "il fondo non dice in quante formazioni")
        XCTAssertEqual(precisa.livello, n.livelli.count)
        XCTAssertNotNil(precisa.unita)
        XCTAssertLessThan(precisa.misura.ampiezza, vaga.misura.ampiezza)
        XCTAssertEqual(vaga.misura, IntervalloDiNotizia(minimo: 32, massimo: 48), "trentasei atomi, col passo del fondo")
        XCTAssertEqual(precisa.misura, IntervalloDiNotizia(minimo: 36, massimo: 40))
        XCTAssertEqual(precisa.unita, IntervalloDiNotizia(minimo: 1, massimo: 2))
    }

    func test_01_5_9_1_6_le_notizie_non_dicono_l_addestramento() throws {
        // Due regni avversari uguali in tutto, salvo che uno ha addestrato un reparto e sta pagando per
        // addestrarne un altro: le notizie su di loro sono le stesse, a ogni arrivo e a ogni precisione.
        let stato = motore.applica(.attendiInverno, stato: try motore.statoIniziale()).0
        let ordinario = try XCTUnwrap(stato.regnoAvversario)
        var addestrato = ordinario
        var formazioni = addestrato.regno.forze.formazioni
        formazioni[0].composizione[0] = formazioni[0].composizione[0].con(miglioramento: "addestramento_mirato")
        addestrato.regno.forze = .sciami(formazioni: formazioni, prossimoNome: formazioni.count)
        addestrato.regno.lavori = [LavoroOrdinato(
            voce: "addestramento_mirato", costo: Riserve(["denaro": 100]), stazione: 1,
            effetto: .miglioraReparto(miglioramento: "addestramento_mirato"), pronto: .primavera,
            bersaglio: BersaglioMilitare(unita: formazioni[0].nome, elemento: 1))]
        for arrivo in 1...5 {
            for conoscenza in [ConoscenzaDelFronte.nessuna, ConoscenzaDelFronte(penetrazione: 100, conquista: true, ricognizione: 2, torri: 3)] {
                var a = ordinario, b = addestrato
                for fronte in fronti { a.conoscenza[fronte] = conoscenza; b.conoscenza[fronte] = conoscenza }
                for fronte in fronti {
                    XCTAssertEqual(motore.notizia(su: a, fronte: fronte, arrivo: arrivo),
                                   motore.notizia(su: b, fronte: fronte, arrivo: arrivo))
                }
            }
        }
    }

    func test_01_5_9_1_7_la_notizia_dice_l_avversario_com_era_quando_e_partita() throws {
        // Aperto l'inverno, le notizie arrivano prima che il governo ordini: non contengono ciò che
        // ordinerà, ed è per questo che le prime sono le meno attendibili.
        let aperto = motore.applica(.attendiInverno, stato: try motore.statoIniziale()).0
        let prima = try XCTUnwrap(aperto.notizia(di: "guado"))
        XCTAssertTrue(prima.misura.contiene(26), "ciò che aveva all'arrivo dell'inverno")
        var conGliOrdini = aperto
        for ordine in motore.ordiniDelGoverno(stato: aperto) { motore.applica(ordine, in: &conGliOrdini) }
        XCTAssertEqual(conGliOrdini.notizia(di: "guado"), prima, "gli ordini non riscrivono la notizia già arrivata")
        // Alla seconda schermata la notizia conta le leve pronte in primavera che il governo ha ordinato
        // alla prima, sul fronte dove andranno: il guado, il più debole.
        let seconda = motore.applica(.prosegui, stato: conGliOrdini).0
        XCTAssertTrue(try XCTUnwrap(seconda.notizia(di: "guado")).misura.contiene(26), "il presidio che ha")
        let riserva = try XCTUnwrap(seconda.notizia(di: Notizia.riserva))
        XCTAssertTrue(riserva.eDellaRiserva)
        XCTAssertTrue(riserva.misura.contiene(36 + 6), "la riserva che ha, e la leva leggera ordinata alla prima schermata")
        XCTAssertTrue(try XCTUnwrap(seconda.notizia(di: "pianura_lunga")).misura.contiene(26), "gli altri fronti non crescono")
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
        // La penetrazione è dei gruppi ARMATI: gli esploratori che si spingono fino al quartier generale
        // avversario non penetrano il fronte, lo esplorano.
        let esploratori = try XCTUnwrap(stato.gruppiOrdinati.first { $0.parte == .giocatore && $0.categoria.eRicognizione })
        let dovErano = esploratori.posizione
        stato.gruppi[esploratori.id]!.posizione = altrui
        XCTAssertEqual(PonteRegnoCampagna.esito(da: stato, fronte: "pianura_lunga")?.conoscenza?.penetrazione,
                       (intera - intera / 2) * 100 / intera)
        stato.gruppi[esploratori.id]!.posizione = dovErano
        // La conquista è del giocatore: se il quartier generale lo prende l'avversario, non c'è.
        stato.conclusione = ConclusioneCampagna(modo: .presa, vincitore: .avversario, giorno: 6)
        XCTAssertEqual(PonteRegnoCampagna.esito(da: stato, fronte: "pianura_lunga")?.conoscenza?.conquista, false)
        stato.conclusione = ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: 6)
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
