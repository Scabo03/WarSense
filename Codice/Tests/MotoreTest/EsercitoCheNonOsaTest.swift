import XCTest
@testable import Motore
import Dati
import Contenuti

/// L'ESERCITO CHE NON OSA (progetto d'insieme §5.2; incarico 42; RDA-259): chi è venuto ad attaccare e non combatte si ritira,
/// invece di girare attorno a chi difende fino all'inverno. L'ha trovato il tester: 180 giornate senza una battaglia.
final class EsercitoCheNonOsaTest: XCTestCase {

    private var valori: ValoriDiGioco!
    private var campagna: ValoriCampagna!
    private var motore: MotoreCampagna!
    private var quante = 0

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        campagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: campagna)
        quante = try XCTUnwrap(campagna.stratega?.giornateSenzaBattaglia)
    }

    private func gruppo(_ riga: Int, _ colonna: Int, _ atomi: Int) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    private func fronte(edizione: Int = RegoleDiCampagna.edizioneCorrente, attaccante: Parte = .avversario) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: [gruppo(8, 5, 18)],
                                       gruppiAvversario: [gruppo(1, 4, 6), gruppo(3, 4, 18)],
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "brannek", attaccante: attaccante)),
            valori: campagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    /// Chiude giornate in cui nessuno si muove, finché il fronte si conclude o il giorno arriva.
    private func aspetta(_ stato: inout StatoCampagna, finoA giorno: Int) {
        while stato.conclusione == nil, stato.giorno < giorno {
            for g in stato.gruppiOrdinati where stato.conclusione == nil && stato.gruppi[g.id]?.haConclusoLaGiornata == false {
                // Chi è rimasto senza viveri deve sostare: il presidio non gli è più permesso.
                let fermo = ComandoCampagna.presidio(gruppo: g.id)
                let comando = motore.valida(fermo, parte: g.parte, stato: stato).motivo == nil ? fermo : .sostaConRaccolta(gruppo: g.id)
                stato = motore.applica(comando, parte: g.parte, stato: stato).0
            }
        }
    }

    func test_dopo_le_giornate_dei_valori_senza_una_battaglia_il_governo_lo_richiama() throws {
        var stato = try fronte()
        aspetta(&stato, finoA: quante)
        XCTAssertNil(stato.conclusione, "fino al giorno \(quante) c'è ancora")
        aspetta(&stato, finoA: 90)
        let fine = try XCTUnwrap(stato.conclusione)
        XCTAssertEqual(fine.modo, .richiamo)
        XCTAssertEqual(fine.vincitore, .giocatore, "il fronte è di chi ha difeso")
        XCTAssertEqual(fine.giorno, quante)
    }

    /// Le caselle della partita del tester (incarico 42): otto gruppi fermi attorno al quartier generale, e l'esercito di Brannek
    /// nelle caselle in cui il diario lo vede dopo il giorno 25. Da quelle il governo lo richiama; da 8,6, dove ha un gruppo
    /// avversario alle spalle, no: ci si ritira finché si può (01 §5.18.2), e aspetta di esserne uscito.
    func test_dalle_caselle_della_partita_del_tester_il_governo_lo_richiama() throws {
        let fermi = [(8, 5, 2), (9, 4, 3), (9, 5, 20), (10, 3, 11), (10, 4, 30), (10, 5, 30), (10, 6, 16), (10, 7, 3)]
        for (riga, colonna, libero) in [(7, 4, true), (7, 5, true), (7, 6, true), (8, 6, false)] {
            var stato = try FabbricaCampagna.crea(
                scenario: ScenarioCampagna(mappa: "fronte_pianura_lunga", gruppiGiocatore: fermi.map { gruppo($0.0, $0.1, $0.2) },
                                           gruppiAvversario: [gruppo(1, 5, 18), gruppo(riga, colonna, 42)],
                                           calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                           regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: RegoleDiCampagna.edizioneCorrente,
                                                                    ufficiale: "brannek", attaccante: .avversario)),
                valori: campagna, archetipiNoti: Set(valori.archetipi.keys))
            XCTAssertEqual(motore.impedimentoDelRichiamo(stato, di: .avversario) == nil, libero, "riga \(riga), casella \(colonna)")
            aspetta(&stato, finoA: quante + 5)
            XCTAssertEqual(stato.conclusione?.modo, libero ? .richiamo : nil, "riga \(riga), casella \(colonna)")
            if libero { XCTAssertEqual(stato.conclusione?.giorno, quante) }
        }
    }

    /// Una battaglia fa ricominciare il conto.
    func test_il_conto_riparte_dall_ultima_battaglia() throws {
        var stato = try fronte()
        aspetta(&stato, finoA: 10)
        stato.registro.append(VoceRegistro(numero: 99, giorno: 10, fatto: .battagliaConclusa(casella: Cella(riga: 4, colonna: 4), giocatoreSconfitto: true)))
        aspetta(&stato, finoA: 90)
        // Dall'ottava edizione (incarico 44; RDA-271) chi resta fermo si richiama dopo le poche giornate dei valori.
        XCTAssertEqual(stato.conclusione?.giorno, 10 + (try XCTUnwrap(campagna.stratega?.giornateFermo)))
        XCTAssertEqual(stato.conclusione?.modo, .richiamo)
    }

    /// CHI STA FERMO (incarico 44; RDA-271; chiude S41a): l'esercito che ha marciato e poi si ferma davanti a chi difende è
    /// richiamato dopo cinque giornate senza un passo e senza una battaglia, e non dopo venticinque. Finché qualcuno è in
    /// marcia il conto non corre; nei fronti nati prima dell'ottava edizione vale la regola di allora.
    func test_chi_ha_marciato_e_poi_sta_fermo_si_richiama_dopo_poche_giornate() throws {
        let fermo = try XCTUnwrap(campagna.stratega?.giornateFermo)
        for (edizione, atteso) in [(RegoleDiCampagna.edizioneCorrente, 4 + fermo), (7, quante)] {
            var stato = try fronte(edizione: edizione)
            let esercito = try XCTUnwrap(stato.gruppi(di: .avversario).first { $0.atomiTotali == 18 })
            stato.gruppi[esercito.id]!.ultimoPasso = Gruppo.UltimoPasso(lasciata: Cella(riga: 2, colonna: 4), giorno: 4)
            aspetta(&stato, finoA: 90)
            XCTAssertEqual(stato.conclusione?.modo, .richiamo)
            XCTAssertEqual(stato.conclusione?.giorno, atteso, "edizione \(edizione)")
        }
    }

    /// CHI È CHIUSO NEL PROPRIO CAMPO (incarico 44; RDA-271): un esercito battuto che ha i nemici alle spalle non si potrebbe
    /// richiamare, e restava lì fino all'inverno. Passate più giornate il suo governo lo perde comunque.
    func test_chi_e_chiuso_nel_proprio_campo_non_resta_li_fino_all_inverno() throws {
        let chiuso = try XCTUnwrap(campagna.stratega?.giornateChiusoNelCampo)
        var stato = try fronte()
        // L'esercito nella casella accanto al quartier generale del giocatore, e un gruppo del giocatore alle sue spalle.
        let esercito = try XCTUnwrap(stato.gruppi(di: .avversario).first { $0.atomiTotali == 18 }), mio = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        stato.gruppi[esercito.id]!.posizione = Cella(riga: 5, colonna: 4)
        stato.gruppi[mio.id]!.posizione = Cella(riga: 4, colonna: 4)
        stato.gruppi[esercito.id]!.ultimoPasso = Gruppo.UltimoPasso(lasciata: Cella(riga: 5, colonna: 3), giorno: 3)
        XCTAssertNotNil(motore.impedimentoDelRichiamo(stato, di: .avversario), "è la premessa: non si può richiamare")
        aspetta(&stato, finoA: 90)
        XCTAssertEqual(stato.conclusione?.modo, .richiamo)
        XCTAssertEqual(stato.conclusione?.giorno, 3 + chiuso)
    }

    /// Un fronte che nessuno difende non si abbandona: una colonna grande può metterci più di venticinque giornate ad arrivare.
    func test_chi_marcia_su_un_fronte_indifeso_non_si_richiama() throws {
        var stato = try fronte()
        for g in stato.gruppi(di: .giocatore) { stato.gruppi[g.id] = nil }
        aspetta(&stato, finoA: quante + 20)
        XCTAssertNil(stato.conclusione)
    }

    /// Non vale quando è il giocatore ad attaccare, né nei fronti nati prima della sesta edizione.
    func test_non_vale_per_chi_attacca_il_giocatore_ne_nei_fronti_nati_prima() throws {
        for (edizione, attaccante) in [(5, Parte.avversario), (RegoleDiCampagna.edizioneCorrente, .giocatore)] {
            var stato = try fronte(edizione: edizione, attaccante: attaccante)
            aspetta(&stato, finoA: quante + 20)
            XCTAssertNil(stato.conclusione, "edizione \(edizione), attacca \(attaccante)")
        }
    }
}
