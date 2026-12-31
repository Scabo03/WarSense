import XCTest
@testable import Motore
import Dati
import Contenuti

/// LA QUARTA EDIZIONE DELLE REGOLE DI CAMPAGNA e lo stratega dell'incarico 40 (RDA-230–233): la sortita che non
/// scattava (S37a), la formazione che andava avanti e indietro (S37i), il fronte di difesa vuoto (S37h), la
/// composizione detta dopo l'avversario (S37j).
final class QuartaEdizioneTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    /// Il guado, otto per otto: il quartier generale avversario in riga 1, casella 4; quello del giocatore in
    /// riga 8, casella 5.
    private let suo = Cella(riga: 1, colonna: 4), mio = Cella(riga: 8, colonna: 5)

    private func gruppo(_ c: Cella, _ atomi: Int = 6, categoria: String = "armato") -> ScenarioCampagna.GruppoIniziale {
        .init(riga: c.riga, colonna: c.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)],
              categoria: categoria, competenza: categoria == "ricognizione" ? 5 : nil,
              carico: categoria == "non_armata" ? 4 : nil, sogliaProtezione: categoria == "non_armata" ? 2 : nil)
    }

    private func guado(_ giocatore: [ScenarioCampagna.GruppoIniziale], _ avversario: [ScenarioCampagna.GruppoIniziale],
                       ufficiale: IdentificatoreDati = "ardan", edizione: Int = RegoleDiCampagna.edizioneCorrente,
                       attaccante: Parte? = nil) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione,
                                                                ufficiale: ufficiale, attaccante: attaccante)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func sua(_ stato: StatoCampagna, _ casella: Cella, _ riga: UInt = #line) throws -> Gruppo {
        try XCTUnwrap(stato.occupante(di: casella, parte: .avversario), "nessun gruppo avversario in \(casella)", line: riga)
    }

    private func affama(_ stato: inout StatoCampagna, _ casella: Cella) throws {
        let id = try XCTUnwrap(stato.occupante(di: casella, parte: .giocatore)).id
        stato.gruppi[id]!.viveri = 0
        stato.gruppi[id]!.turniSenzaProvviste = 1
    }

    private func decide(_ stato: StatoCampagna, _ gruppo: Gruppo, _ riga: UInt = #line)
        throws -> (compito: StrategaDiFronte.Compito?, comando: ComandoCampagna, meta: Cella?) {
        let vista = motore.vistaAvversario(stato: stato)
        let s = try XCTUnwrap(vista.stratega, line: riga)
        let comando = StrategaDiFronte().comando(per: gruppo, vista: vista, stratega: s)
        XCTAssertNil(motore.valida(comando, parte: .avversario, stato: stato).motivo, "\(comando)", line: riga)
        var meta: Cella?
        if case .marcia(_, let a, _) = comando { meta = a }
        return (StrategaDiFronte().compito(per: gruppo, vista: vista, stratega: s), comando, meta)
    }

    private func esito(_ stato: StatoCampagna) throws -> StrategaDiFronte.EsitoDellaSortita {
        let vista = motore.vistaAvversario(stato: stato)
        return StrategaDiFronte().esitoDellaSortita(vista: vista, stratega: try XCTUnwrap(vista.stratega))
    }

    // MARK: - Chi non combatte fa strada

    /// Il caso della partita di attesa dell'incarico 39, secondo anno: l'assediante affamato sta nella casella di
    /// una formazione non armata avversaria, e chi presidia non può entrarvi (01 §5.6.0.2). Quella se ne va, e il
    /// giorno dopo la sortita si fa.
    func test_chi_non_combatte_lascia_la_casella_in_cui_e_entrato_l_assediante() throws {
        let accanto = Cella(riga: 1, colonna: 5)
        for categoria in ["non_armata", "ricognizione"] {
            var stato = try guado([gruppo(accanto)], [gruppo(suo, 12), gruppo(accanto, 4, categoria: categoria)])
            try affama(&stato, accanto)
            XCTAssertEqual(try esito(stato), .casellaSbarrata, categoria)
            XCTAssertNotEqual(try decide(stato, try sua(stato, suo)).compito, .sortita, categoria)
            let meta = try XCTUnwrap(try decide(stato, try sua(stato, accanto)).meta, "\(categoria): resta dov'è")
            XCTAssertNotEqual(meta, suo, "\(categoria): non ingombra il quartier generale")
            // Andata via lei, la via è libera.
            let id = try sua(stato, accanto).id
            stato.gruppi[id]!.posizione = meta
            XCTAssertEqual(try esito(stato), .nessuno, categoria)
            XCTAssertEqual(try decide(stato, try sua(stato, suo)).meta, accanto, categoria)
        }
        // Se nessuno le è entrato in casa resta dov'è: è una catena di approvvigionamento (01 §5.2).
        let quieta = try guado([gruppo(mio)], [gruppo(suo, 12), gruppo(accanto, 4, categoria: "non_armata")])
        XCTAssertEqual(try decide(quieta, try sua(quieta, accanto)).comando, .presidio(gruppo: try sua(quieta, accanto).id))
    }

    // MARK: - Perché la sortita non scatta

    /// Ogni motivo che la misura conta viene dalla stessa funzione che decide la sortita.
    func test_l_esito_della_sortita_dice_il_motivo_per_cui_chi_presidia_non_esce() throws {
        let accanto = Cella(riga: 2, colonna: 4)
        XCTAssertEqual(try esito(guado([gruppo(mio)], [gruppo(suo, 12)])), .nessunoInVista)
        XCTAssertEqual(try esito(guado([gruppo(accanto)], [gruppo(suo, 12)])), .tuttiSazi)
        XCTAssertEqual(try esito(guado([gruppo(accanto)], [gruppo(Cella(riga: 4, colonna: 4), 12)])), .nessunPresidio)
        var stato = try guado([gruppo(accanto)], [gruppo(suo, 12)])
        try affama(&stato, accanto)
        XCTAssertEqual(try esito(stato), .nessuno)
        let presidio = try sua(stato, suo).id
        stato.gruppi[presidio]!.turniSenzaProvviste = 1
        XCTAssertEqual(try esito(stato), .senzaProvviste)
        // Una minaccia sazia si tollera, due no (`minacce_sazie_tollerate`).
        var inDue = try guado([gruppo(accanto), gruppo(Cella(riga: 2, colonna: 5))], [gruppo(suo, 12)])
        try affama(&inDue, accanto)
        XCTAssertEqual(try esito(inDue), .nessuno)
        var inTre = try guado([gruppo(accanto), gruppo(Cella(riga: 2, colonna: 5)), gruppo(Cella(riga: 1, colonna: 6))],
                              [gruppo(suo, 12)])
        try affama(&inTre, accanto)
        XCTAssertEqual(try esito(inTre), .altreMinacce)
    }

    // MARK: - Chi copre

    /// Chi non presidia si mette a contatto con l'assediante, vi resta finché quello mangia, e lo colpisce quando ha
    /// fame; il prudente, che riunisce tutto al presidio, non va a cercare il contatto.
    func test_chi_copre_tiene_il_contatto_con_l_assediante_e_lo_colpisce_quando_ha_fame() throws {
        let accanto = Cella(riga: 2, colonna: 4), aContatto = Cella(riga: 2, colonna: 3), lontano = Cella(riga: 3, colonna: 3)
        var stato = try guado([gruppo(accanto)], [gruppo(suo, 12), gruppo(aContatto, 6)])
        let sazio = try decide(stato, try sua(stato, aContatto))
        XCTAssertEqual(sazio.compito, .tiene)
        XCTAssertNil(sazio.meta, "a contatto con un assediante sazio non si muove")
        try affama(&stato, accanto)
        let affamato = try decide(stato, try sua(stato, aContatto))
        XCTAssertEqual(affamato.compito, .sortita)
        XCTAssertEqual(affamato.meta, accanto)
        // Da più lontano gli si avvicina.
        let daLontano = try guado([gruppo(accanto)], [gruppo(suo, 12), gruppo(lontano, 6)])
        let passo = try decide(daLontano, try sua(daLontano, lontano))
        XCTAssertEqual(passo.compito, .copertura)
        let meta = try XCTUnwrap(passo.meta)
        XCTAssertLessThan(daLontano.griglia.distanza(meta, accanto), daLontano.griglia.distanza(lontano, accanto))
        // Il prudente riunisce.
        let prudente = try guado([gruppo(accanto)], [gruppo(suo, 12), gruppo(lontano, 6)], ufficiale: "velko")
        XCTAssertNotEqual(try decide(prudente, try sua(prudente, lontano)).compito, .tiene)
    }

    // MARK: - L'andirivieni (S37i)

    /// Il Motore ricorda l'ultimo passo dei gruppi armati avversari, e soltanto di loro; dice se è stato un
    /// ripensamento; e nelle campagne nate prima non lo ricorda.
    func test_l_ultimo_passo_si_ricorda_dalla_quarta_edizione_e_dice_il_ripensamento() throws {
        for edizione in [3, 4] {
            var stato = try guado([gruppo(mio)], [gruppo(suo, 12), gruppo(Cella(riga: 3, colonna: 4), 6)], edizione: edizione)
            let id = try sua(stato, Cella(riga: 3, colonna: 4)).id
            func marcia(_ a: Cella) {
                stato.gruppi[id]!.marcia = MarciaInCorso(destinazione: a, giorniTotali: 1, giorniCompiuti: 0)
                for altro in stato.gruppi.keys where altro != id { stato.gruppi[altro]!.azioneSpesa = true }
                _ = motore.chiudiLaGiornataSeServe(&stato)
            }
            marcia(Cella(riga: 4, colonna: 4))
            if edizione < 4 {
                XCTAssertNil(stato.gruppi[id]!.ultimoPasso, "un fronte della build 39 prosegue com'era")
                continue
            }
            XCTAssertEqual(stato.gruppi[id]!.ultimoPasso?.lasciata, Cella(riga: 3, colonna: 4))
            XCTAssertEqual(stato.gruppi[id]!.ultimoPasso?.ripensatoIl, nil)
            marcia(Cella(riga: 3, colonna: 4))
            let ripensato = try XCTUnwrap(stato.gruppi[id]!.ultimoPasso?.ripensatoIl, "è tornato dov'era")
            marcia(Cella(riga: 3, colonna: 3))
            XCTAssertEqual(stato.gruppi[id]!.ultimoPasso?.lasciata, Cella(riga: 3, colonna: 4))
            XCTAssertEqual(stato.gruppi[id]!.ultimoPasso?.ripensatoIl, ripensato, "un passo diverso non lo fa dimenticare")
            XCTAssertTrue(stato.gruppi(di: .giocatore).allSatisfy { $0.ultimoPasso == nil })
        }
    }

    /// Chi è già tornato sui suoi passi non torna di nuovo nella casella appena lasciata, finché lo stratega se ne
    /// ricorda; passata la memoria, può.
    func test_chi_ha_gia_ripensato_non_ripete_il_passo() throws {
        let qui = Cella(riga: 3, colonna: 5)
        var stato = try guado([gruppo(Cella(riga: 5, colonna: 1))], [gruppo(suo, 12), gruppo(qui, 6)])
        let id = try sua(stato, qui).id
        let prima = try XCTUnwrap(try decide(stato, stato.gruppi[id]!).meta, "l'intraprendente marcia sul quartier generale")
        stato.gruppi[id]!.ultimoPasso = .init(lasciata: prima, giorno: stato.giorno)
        XCTAssertEqual(try decide(stato, stato.gruppi[id]!).meta, prima, "un ripensamento solo è lecito")
        stato.gruppi[id]!.ultimoPasso = .init(lasciata: prima, giorno: stato.giorno, ripensatoIl: stato.giorno)
        XCTAssertNotEqual(try decide(stato, stato.gruppi[id]!).meta, prima, "il secondo è un andirivieni")
        // Anche quando il ripensamento è di giornate prima, e l'ultimo passo era un altro: a destra, ritorno, a sinistra.
        let intervallo = try XCTUnwrap(valoriCampagna.stratega?.giornateFraDueRipensamenti)
        stato.gruppi[id]!.ultimoPasso = .init(lasciata: prima, giorno: stato.giorno, ripensatoIl: stato.giorno - intervallo)
        XCTAssertNotEqual(try decide(stato, stato.gruppi[id]!).meta, prima, "non se ne dimentica al primo passo diverso")
        stato.gruppi[id]!.ultimoPasso = .init(lasciata: prima, giorno: stato.giorno, ripensatoIl: stato.giorno - intervallo - 1)
        XCTAssertEqual(try decide(stato, stato.gruppi[id]!).meta, prima, "e l'intervallo finisce")
    }

    /// L'irruente col bersaglio irraggiungibile — nella sua casella sta una formazione della sua parte — resta a
    /// tenerlo d'occhio: passava all'offensiva, se ne allontanava, e il giorno dopo tornava.
    func test_chi_non_puo_raggiungere_il_bersaglio_lo_tiene_d_occhio() throws {
        let accanto = Cella(riga: 1, colonna: 5), qui = Cella(riga: 2, colonna: 5)
        let stato = try guado([gruppo(accanto)], [gruppo(suo, 12), gruppo(accanto, 4, categoria: "non_armata"), gruppo(qui, 6)],
                              ufficiale: "tisa")
        let scelta = try decide(stato, try sua(stato, qui))
        XCTAssertEqual(scelta.compito, .tiene)
        XCTAssertNil(scelta.meta)
    }

    // MARK: - Il richiamo dell'avversario (S37h)

    private func contrattaccoBattuto(edizione: Int = RegoleDiCampagna.edizioneCorrente, attaccante: Parte? = .avversario,
                                     vinta: Bool = true, corpo: Int = 12, avversari: [Cella]) throws -> StatoCampagna {
        var stato = try guado([gruppo(mio, 12)], avversari.map { gruppo($0, $0 == suo ? 6 : corpo) }, ufficiale: "karsa",
                              edizione: edizione, attaccante: attaccante)
        motore.annota(.battagliaConclusa(casella: mio, giocatoreSconfitto: !vinta), in: &stato)
        return stato
    }

    private func chiudi(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        for id in stato.gruppi.keys { stato.gruppi[id]!.azioneSpesa = true }
        return motore.chiudiLaGiornataSeServe(&stato)
    }

    func test_il_governo_avversario_richiama_il_contrattacco_battuto_e_il_fronte_e_di_chi_ha_difeso() throws {
        var stato = try contrattaccoBattuto(avversari: [suo])
        let eventi = chiudi(&stato)
        XCTAssertEqual(stato.conclusione, ConclusioneCampagna(modo: .richiamo, vincitore: .giocatore, giorno: 1))
        XCTAssertTrue(eventi.contains(.campagnaConclusa(modo: .richiamo, vincitore: .giocatore)))
        XCTAssertFalse(eventi.contains(.giornataAperta(giorno: 2)), "conclusa la campagna non si apre un'altra giornata")
    }

    /// Il corpo ridotto a un pugno di uomini non è più un esercito: il governo lo richiama con la guardia, invece di
    /// mandarlo a riassaltare un quartier generale tenuto. La soglia è nei valori.
    func test_il_governo_avversario_richiama_anche_il_corpo_ridotto_a_un_pugno_di_uomini() throws {
        let volte = try XCTUnwrap(valoriCampagna.stratega?.corpoMinimoSullaGuardia)
        for (corpo, richiama) in [(6 * volte - 1, true), (6 * volte, false)] {
            var stato = try contrattaccoBattuto(corpo: corpo, avversari: [suo, Cella(riga: 3, colonna: 3)])
            _ = chiudi(&stato)
            XCTAssertEqual(stato.conclusione?.modo == .richiamo, richiama, "un corpo di \(corpo) atomi e una guardia di 6")
        }
    }

    func test_il_governo_avversario_non_richiama_chi_puo_ancora_attaccare_ne_chi_non_e_stato_battuto() throws {
        let casi: [(String, () throws -> StatoCampagna)] = [
            ("due gruppi armati", { try self.contrattaccoBattuto(avversari: [self.suo, Cella(riga: 3, colonna: 3)]) }),
            ("nessuna battaglia perduta", { try self.contrattaccoBattuto(vinta: false, avversari: [self.suo]) }),
            ("un fronte che ha aperto il giocatore", { try self.contrattaccoBattuto(attaccante: nil, avversari: [self.suo]) }),
            ("un fronte nato con la build 39", { try self.contrattaccoBattuto(edizione: 3, avversari: [self.suo]) }),
        ]
        for (nome, crea) in casi {
            var stato = try crea()
            _ = chiudi(&stato)
            XCTAssertNil(stato.conclusione, nome)
        }
        // Chi ha l'altra parte a contatto non si richiama, come il giocatore (01 §5.18.2).
        var aContatto = try contrattaccoBattuto(avversari: [suo])
        let mioGruppo = try XCTUnwrap(aContatto.gruppi(di: .giocatore).first).id
        aContatto.gruppi[mioGruppo]!.posizione = suo
        XCTAssertNotNil(motore.impedimentoDelRichiamo(aContatto, di: .avversario))
        _ = chiudi(&aContatto)
        XCTAssertNotEqual(aContatto.conclusione?.modo, .richiamo)
    }

    // MARK: - La casella contesa (S37j)

    /// La composizione è della propria formazione, e si dice con lei: prima di chi altro sta nella casella.
    func test_nella_casella_contesa_la_composizione_precede_la_formazione_avversaria() throws {
        let casella = Cella(riga: 2, colonna: 4)
        var stato = try guado([gruppo(casella, 9)], [gruppo(suo, 12), gruppo(casella, 22)])
        let id = try sua(stato, casella).id
        stato.gruppi[id]!.turniSenzaProvviste = 2; stato.gruppi[id]!.sostaDovuta = 2
        let voci = VistaCampagna(motore: motore, stato: stato, parte: .giocatore).vociDiCasella(casella)
        func posto(_ e: (VistaCampagna.VoceDiCasella) -> Bool) throws -> Int { try XCTUnwrap(voci.firstIndex(where: e)) }
        let mia = try posto { if case .occupante = $0 { return true }; return false }
        let composizione = try posto { if case .composizionePropria = $0 { return true }; return false }
        let avversaria = try posto { if case .occupanteAvversario = $0 { return true }; return false }
        let fame = try posto { $0 == .rifornimento(.inSosta(giorniDovuti: 2)) }
        XCTAssertLessThan(mia, composizione)
        XCTAssertLessThan(composizione, avversaria)
        XCTAssertEqual(fame, avversaria + 1, "la privazione è dell'avversaria, e le sta accanto")
    }
}
