import XCTest
import Motore
import Dati
import Contenuti

/// I VIVERI E LA PRIVAZIONE IN BATTAGLIA (01 §5.6.5, §5.7, §5.8; progetto d'insieme §6.3, §7.8; cantiere 3;
/// incarico 39; RDA-225, RDA-226), sul Motore puro. Ciò che logora chi sta lontano dai propri rifornimenti:
/// oltre la propria metà della mappa un gruppo consuma i viveri che porta; finiti, è senza provviste, col
/// corso di sempre; la sosta con raccolta gliene ridà; e chi scende in battaglia senza provviste colpisce meno
/// e regge meno. Le campagne nate prima della terza edizione non ne sanno nulla. I numeri che non sono la
/// regola vengono dai valori di fabbrica.
final class ViveriTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!
    var regola: ValoriViveri!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
        regola = try XCTUnwrap(valoriCampagna.viveri, "i valori di fabbrica dichiarano i viveri")
    }

    // MARK: - Attrezzi

    static let leggera: [ScenarioCampagna.RepartoIniziale] = [.init(archetipo: "fanteria_leggera", atomi: 6)]
    static let pesante: [ScenarioCampagna.RepartoIniziale] = [.init(archetipo: "fanteria_pesante", atomi: 8)]

    /// Una campagna sulla pianura lunga, dieci per dieci: il quartier generale del giocatore è in riga 10,
    /// quello avversario in riga 1; la metà del giocatore sono le righe da 6 a 10.
    private func campagna(edizione: Int? = 3, giocatore: [(Int, Int)], avversario: [(Int, Int)] = [],
                          strutture: [Cella] = [],
                          categoria: String = "armato", competenza: Int? = nil) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(
                mappa: "pianura_lunga",
                gruppiGiocatore: giocatore.map { .init(riga: $0.0, colonna: $0.1, composizione: Self.leggera,
                                                       categoria: categoria, competenza: competenza) },
                gruppiAvversario: avversario.map { .init(riga: $0.0, colonna: $0.1, composizione: Self.leggera) },
                struttureDiRifornimento: strutture,
                // Le regole valgono in una campagna che dichiara un calendario.
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                regole: edizione.map { RegoleDiCampagna(giornatePerLaPresa: 3, edizione: $0) }),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    /// Chiude una giornata: ogni gruppo in attesa, delle due parti, riceve l'ordine di restare.
    @discardableResult
    private func chiudi(_ stato: inout StatoCampagna, riga: UInt = #line) -> [EventoCampagna] {
        let giorno = stato.giorno
        var eventi: [EventoCampagna] = []
        for parte in Parte.allCases {
            for gruppo in stato.gruppiInAttesa(di: parte) where stato.giorno == giorno {
                guard let ordine = motore.ordineDiRestare(per: gruppo.id, parte: parte, stato: stato) else {
                    XCTFail("nessun ordine di restare per \(gruppo.nome)", line: riga); continue
                }
                let (nuovo, ev) = motore.applica(ordine, parte: parte, stato: stato)
                stato = nuovo; eventi += ev
            }
        }
        XCTAssertEqual(stato.giorno, giorno + 1, "la giornata non si è chiusa", line: riga)
        return eventi
    }

    private func fattiDeiViveri(_ eventi: [EventoCampagna]) -> [String] {
        eventi.compactMap {
            if case .viveri(_, _, _, let fatto, let giorni) = $0 { return fatto.rawValue + ":" + String(giorni) }
            if case .rifornimentoInterrotto = $0 { return "interrotto" }
            if case .sostaDiRifornimento = $0 { return "sosta" }
            if case .rifornimentoRipreso = $0 { return "ripreso" }
            return nil
        }
    }

    private func mio(_ stato: StatoCampagna) throws -> Gruppo { try XCTUnwrap(stato.gruppi(di: .giocatore).first) }

    // MARK: - Dentro e oltre la portata della catena

    func test_nella_propria_meta_e_nelle_zone_nessun_gruppo_conta_viveri() throws {
        var stato = try campagna(giocatore: [(6, 5)])
        XCTAssertFalse(motore.oltreLaCatena(try mio(stato), stato: stato), "la riga 6 è nella metà del giocatore")
        for _ in 1...3 { XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), []) }
        XCTAssertNil(try mio(stato).viveri)
        XCTAssertNil(motore.statoDiRifornimento(di: try mio(stato), stato: stato), "il rifornito non si annuncia")
        // Oltre la linea di mezzo, accanto a una struttura di rifornimento: è una zona, e vale lo stesso.
        var inZona = try campagna(giocatore: [(3, 5)], strutture: [Cella(riga: 3, colonna: 6)])
        XCTAssertFalse(motore.oltreLaCatena(try mio(inZona), stato: inZona))
        XCTAssertEqual(fattiDeiViveri(chiudi(&inZona)), [])
        XCTAssertNil(try mio(inZona).viveri)
    }

    func test_oltre_la_propria_meta_un_giorno_di_viveri_per_giornata_e_il_gioco_lo_dice() throws {
        var stato = try campagna(giocatore: [(5, 5)])
        XCTAssertTrue(motore.oltreLaCatena(try mio(stato), stato: stato), "la riga 5 è oltre la linea di mezzo")
        // Ciò che una marcia cambia lo dichiara la destinazione, prima: nulla se resta oltre, il rientro se
        // torna nella propria metà; e chi è dentro e ne esce sente i giorni che porta.
        XCTAssertNil(motore.passaggioDellaCatena(di: try mio(stato), verso: Cella(riga: 4, colonna: 5), stato: stato))
        XCTAssertEqual(motore.passaggioDellaCatena(di: try mio(stato), verso: Cella(riga: 6, colonna: 5), stato: stato), .rientra)
        let dentro = try campagna(giocatore: [(6, 5)])
        XCTAssertEqual(motore.passaggioDellaCatena(di: try mio(dentro), verso: Cella(riga: 5, colonna: 5), stato: dentro),
                       .esce(giorniDiViveri: regola.autonomia))
        XCTAssertNil(motore.passaggioDellaCatena(di: try mio(dentro), verso: Cella(riga: 7, colonna: 5), stato: dentro))
        // La prima giornata chiusa oltre la catena: il gioco lo dice, coi giorni che restano.
        XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), ["oltre_la_catena:\(regola.autonomia - 1)"])
        XCTAssertEqual(try mio(stato).viveri, regola.autonomia - 1)
        XCTAssertEqual(motore.statoDiRifornimento(di: try mio(stato), stato: stato), .viveri(giorni: regola.autonomia - 1))
        if case .viveri(let gruppo, _, let fatto, let giorni)? = stato.registro.last?.fatto {
            XCTAssertEqual(gruppo, try mio(stato).nome); XCTAssertEqual(fatto, .oltreLaCatena)
            XCTAssertEqual(giorni, regola.autonomia - 1)
        } else { XCTFail("il fatto non è nel registro") }
        // Poi un giorno alla volta, in silenzio fino all'avviso; e a zero senza altro annuncio.
        var contati = regola.autonomia - 1
        while contati > 0 {
            let eventi = fattiDeiViveri(chiudi(&stato))
            contati -= 1
            XCTAssertEqual(try mio(stato).viveri, contati)
            XCTAssertEqual(eventi, contati == regola.avvisoAGiorni ? ["scarsi:\(contati)"] : [])
        }
        XCTAssertEqual(motore.statoDiRifornimento(di: try mio(stato), stato: stato), .viveri(giorni: 0))
        XCTAssertEqual(try mio(stato).privazione, 0, "ha mangiato anche oggi")
    }

    func test_finiti_i_viveri_il_corso_e_quello_di_sempre_e_la_sosta_da_la_raccolta() throws {
        var stato = try campagna(giocatore: [(5, 5)])
        let id = try mio(stato).id
        stato.gruppi[id]!.viveri = 0
        // Il primo giorno senza provviste.
        XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), ["finiti:0"])
        XCTAssertEqual(try mio(stato).turniSenzaProvviste, 1)
        XCTAssertEqual(motore.statoDiRifornimento(di: try mio(stato), stato: stato), .senzaProvviste(giorno: 1))
        // Il secondo, e la sosta imposta di due turni (01 §5.2.2.4).
        XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), ["sosta"])
        XCTAssertEqual(try mio(stato).turniSenzaProvviste, 2)
        XCTAssertEqual(try mio(stato).sostaDovuta, 2)
        XCTAssertFalse(motore.valida(.marcia(gruppo: id, a: Cella(riga: 4, colonna: 5), giorni: 1), parte: .giocatore,
                                     stato: stato).eValido, "chi deve rifornirsi non marcia")
        // Il primo turno di sosta: nulla cambia ancora. Il secondo: la raccolta.
        XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), [])
        XCTAssertEqual(try mio(stato).privazione, 2, "in sosta resta senza provviste finché non l'ha compiuta")
        XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), ["raccolti:\(regola.giorniDallaRaccolta)"])
        XCTAssertEqual(try mio(stato).viveri, regola.giorniDallaRaccolta)
        XCTAssertEqual(try mio(stato).turniSenzaProvviste, 0)
        XCTAssertEqual(try mio(stato).sostaDovuta, 0)
    }

    func test_la_sosta_con_raccolta_ordinata_al_primo_giorno_di_digiuno_dura_una_giornata() throws {
        var stato = try campagna(giocatore: [(5, 5)])
        let id = try mio(stato).id
        stato.gruppi[id]!.viveri = 0
        chiudi(&stato)
        XCTAssertEqual(try mio(stato).turniSenzaProvviste, 1)
        let (dopo, eventi) = motore.applica(.sostaConRaccolta(gruppo: id), parte: .giocatore, stato: stato)
        // È l'unico gruppo: la giornata si chiude con l'ordine, e la sosta è compiuta.
        XCTAssertEqual(fattiDeiViveri(eventi), ["sosta", "raccolti:\(regola.giorniDallaRaccolta)"])
        XCTAssertEqual(dopo.gruppi[id]?.viveri, regola.giorniDallaRaccolta)
        XCTAssertEqual(dopo.gruppi[id]?.privazione, 0)
    }

    func test_rientrato_nella_propria_meta_il_gruppo_e_rifornito() throws {
        var stato = try campagna(giocatore: [(5, 5)])
        let id = try mio(stato).id
        stato.gruppi[id]!.viveri = 4
        stato.gruppi[id]!.posizione = Cella(riga: 6, colonna: 5)
        XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), [], "tornare rifornito non si annuncia (02 §8.7)")
        XCTAssertNil(try mio(stato).viveri)
        // Chi rientra senza provviste lo sente: il rifornimento è ripreso.
        stato.gruppi[id]!.viveri = 0
        stato.gruppi[id]!.turniSenzaProvviste = 1
        XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), ["ripreso"])
        XCTAssertEqual(try mio(stato).privazione, 0)
        XCTAssertNil(try mio(stato).viveri)
    }

    func test_oltre_la_catena_non_c_e_una_catena_da_tagliare() throws {
        // Un gruppo avversario alle spalle del gruppo del giocatore, cioè dalla parte del suo quartier generale.
        let dentro = try campagna(giocatore: [(7, 5)], avversario: [(8, 5)])
        XCTAssertTrue(motore.rifornimentoTagliato(di: try mio(dentro), stato: dentro), "nella propria metà il taglio vale")
        let oltre = try campagna(giocatore: [(4, 5)], avversario: [(5, 5)])
        XCTAssertFalse(motore.rifornimentoTagliato(di: try mio(oltre), stato: oltre),
                       "oltre la portata della catena il gruppo vive dei suoi viveri")
        // Nelle campagne nate prima il taglio vale dovunque, com'era.
        let diPrima = try campagna(edizione: 2, giocatore: [(4, 5)], avversario: [(5, 5)])
        XCTAssertTrue(motore.rifornimentoTagliato(di: try mio(diPrima), stato: diPrima))
    }

    /// La regola del richiamo l'ha stabilita il titolare (01 §5.18.2): ci si ritira finché si può, e non
    /// quando si è già presi. I viveri non la toccano: chi ha il nemico alle spalle impedisce il richiamo anche
    /// oltre la portata della catena, dove non è più «tagliato» — e il motivo dice ciò che è.
    func test_oltre_la_catena_il_nemico_alle_spalle_impedisce_ancora_il_richiamo() throws {
        let oltre = try campagna(giocatore: [(4, 5)], avversario: [(5, 5)])
        let gruppo = try mio(oltre)
        XCTAssertFalse(motore.rifornimentoTagliato(di: gruppo, stato: oltre))
        XCTAssertTrue(motore.nemicoAlleSpalle(di: gruppo, stato: oltre))
        XCTAssertEqual(motore.impedimentoDelRichiamo(oltre),
                       .nemicoAlleSpalle(gruppo: gruppo.nome, casella: Cella(riga: 4, colonna: 5)))
        // Dentro la portata è il taglio dei rifornimenti, com'era.
        let dentro = try campagna(giocatore: [(7, 5)], avversario: [(8, 5)])
        XCTAssertEqual(motore.impedimentoDelRichiamo(dentro),
                       .rifornimentoTagliato(gruppo: try mio(dentro).nome, casella: Cella(riga: 7, colonna: 5)))
        // Nelle campagne nate prima la catena arriva dovunque, e il motivo è quello di allora.
        let diPrima = try campagna(edizione: 2, giocatore: [(4, 5)], avversario: [(5, 5)])
        XCTAssertEqual(motore.impedimentoDelRichiamo(diPrima),
                       .rifornimentoTagliato(gruppo: try mio(diPrima).nome, casella: Cella(riga: 4, colonna: 5)))
        // Senza nessuno alle spalle l'esercito si richiama, anche da oltre la portata.
        let libero = try campagna(giocatore: [(4, 5)], avversario: [(2, 5)])
        XCTAssertNil(motore.impedimentoDelRichiamo(libero))
    }

    func test_gli_esploratori_non_contano_viveri() throws {
        var stato = try campagna(giocatore: [(3, 5)], categoria: "ricognizione", competenza: 5)
        XCTAssertFalse(motore.oltreLaCatena(try mio(stato), stato: stato), "vivono di raccolta (01 §5.15)")
        chiudi(&stato)
        XCTAssertNil(try mio(stato).viveri)
    }

    // MARK: - Le campagne nate prima (00 §15)

    func test_una_campagna_della_seconda_edizione_non_ha_viveri_e_da_l_impronta_di_prima() throws {
        for edizione: Int? in [nil, 2] {
            var stato = try campagna(edizione: edizione, giocatore: [(3, 5)])
            XCTAssertNil(motore.viveri(per: stato))
            XCTAssertFalse(motore.oltreLaCatena(try mio(stato), stato: stato))
            for _ in 1...(regola.autonomia + 4) { XCTAssertEqual(fattiDeiViveri(chiudi(&stato)), []) }
            XCTAssertNil(try mio(stato).viveri)
            XCTAssertEqual(try mio(stato).privazione, 0)
            XCTAssertNil(motore.statoDiRifornimento(di: try mio(stato), stato: stato))
        }
        // Il campo nuovo, nullo, non entra né nella codifica né nell'impronta.
        let stato = try campagna(edizione: 2, giocatore: [(3, 5)])
        let codificato = String(decoding: try JSONEncoder().encode(try mio(stato)), as: UTF8.self)
        XCTAssertFalse(codificato.contains("viveri"))
        var conViveri = stato
        conViveri.gruppi[try mio(stato).id]!.viveri = 3
        XCTAssertNotEqual(conViveri.impronta(), stato.impronta(), "due gruppi con viveri diversi non sono lo stesso stato")
    }

    // MARK: - Dividersi e riunirsi non rifornisce nessuno

    func test_chi_si_divide_e_chi_si_riunisce_porta_con_se_la_fame() throws {
        var stato = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(
                mappa: "pianura_lunga",
                // Il terzo gruppo, a casa, non agisce: la giornata resta aperta, e ciò che si guarda è la sola
                // divisione e la sola riunione, prima che la fine giornata rifaccia i conti.
                gruppiGiocatore: [.init(riga: 4, colonna: 5, composizione: Self.leggera + Self.pesante),
                                  .init(riga: 4, colonna: 7, composizione: Self.leggera),
                                  .init(riga: 10, colonna: 6, composizione: Self.leggera)],
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: 3)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let ids = stato.gruppiOrdinati.map(\.id)
        stato.gruppi[ids[0]]!.viveri = 0
        stato.gruppi[ids[0]]!.turniSenzaProvviste = 1
        stato.gruppi[ids[1]]!.viveri = 6
        // La divisione: il distaccamento nasce affamato come il gruppo da cui si stacca.
        let divisione = ComandoCampagna.divisione(gruppo: ids[0], repartiStaccati: [1], a: Cella(riga: 4, colonna: 6))
        XCTAssertNil(motore.valida(divisione, parte: .giocatore, stato: stato).motivo)
        stato = motore.applica(divisione, parte: .giocatore, stato: stato).0
        let distaccamento = try XCTUnwrap(stato.gruppi.values.first { $0.posizione == Cella(riga: 4, colonna: 6) })
        XCTAssertEqual(distaccamento.turniSenzaProvviste, 1)
        XCTAssertEqual(distaccamento.viveri, 0)
        // La riunione col gruppo sazio: ne risulta un gruppo che ha la fame del peggio messo.
        let riunione = ComandoCampagna.riunione(gruppo: ids[1], con: distaccamento.id)
        XCTAssertNil(motore.valida(riunione, parte: .giocatore, stato: stato).motivo)
        stato = motore.applica(riunione, parte: .giocatore, stato: stato).0
        let riunito = try XCTUnwrap(stato.gruppi[ids[1]] ?? stato.gruppi[distaccamento.id])
        XCTAssertEqual(stato.giorno, 1, "la giornata è ancora aperta")
        XCTAssertEqual(riunito.turniSenzaProvviste, 1)
        XCTAssertEqual(riunito.viveri, 0)
    }

    // MARK: - La privazione in battaglia

    /// Il gruppo del giocatore entra nella casella di quello avversario, che è senza provviste.
    private func scontro(edizione: Int, digiuno: Int) throws -> (stato: StatoCampagna, battaglia: BattagliaInSospeso) {
        var stato = try campagna(edizione: edizione, giocatore: [(5, 5)], avversario: [(6, 5)])
        let assalitore = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        let affamato = try XCTUnwrap(stato.gruppi(di: .avversario).first)
        stato.gruppi[affamato.id]!.turniSenzaProvviste = digiuno
        stato.gruppi[affamato.id]!.viveri = edizione >= 3 ? 0 : nil
        let costo = motore.costoInGiorni(da: assalitore.posizione, a: affamato.posizione, stato: stato)
        let marcia = ComandoCampagna.marcia(gruppo: assalitore.id, a: affamato.posizione, giorni: costo)
        XCTAssertNil(motore.valida(marcia, parte: .giocatore, stato: stato).motivo)
        stato = motore.applica(marcia, parte: .giocatore, stato: stato).0
        var giri = 0
        while stato.battaglieInSospeso.isEmpty, giri < 6 {
            giri += 1
            for parte in Parte.allCases {
                for gruppo in stato.gruppiInAttesa(di: parte) where stato.battaglieInSospeso.isEmpty {
                    if let ordine = motore.ordineDiRestare(per: gruppo.id, parte: parte, stato: stato) {
                        stato = motore.applica(ordine, parte: parte, stato: stato).0
                    }
                }
            }
        }
        return (stato, try XCTUnwrap(stato.battaglieInSospeso.first, "la battaglia non è nata"))
    }

    func test_la_battaglia_nasce_con_la_privazione_dei_due_gruppi_e_la_porta_fino_al_danno() throws {
        let (stato, battaglia) = try scontro(edizione: 3, digiuno: 2)
        XCTAssertNil(battaglia.privazioneGiocatore, "chi attacca era rifornito")
        XCTAssertEqual(battaglia.privazioneAvversario, 2)
        let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto", protezione: .antiSaturazione,
                                                     ufficialeAvversario: valori.ufficiali.keys.sorted().first)
        let scenario = PonteCampagnaBattaglia.scenario(da: battaglia, stato: stato, modello: modello, assetti: valori.assetti)
        XCTAssertEqual(scenario.privazioneAvversario, 2)
        XCTAssertNil(scenario.privazioneGiocatore)
        let (nata, _) = try FabbricaBattaglia.crea(scenario: scenario, valori: valori)
        XCTAssertEqual(nata.privazione(di: .avversario), 2)
        XCTAssertEqual(nata.privazione(di: .giocatore), 0)

        // Il danno: lo stesso colpo, fra gli stessi due sciami, con e senza la privazione.
        let motoreB = MotoreBattaglia(valori: valori)
        let archetipo = try XCTUnwrap(valori.archetipi["fanteria_leggera"])
        func sciame(_ parte: Parte, _ id: Int) -> Sciame {
            Sciame(id: IdSciame(id), parte: parte, archetipo: "fanteria_leggera", protezione: .antiSaturazione, lettera: 1,
                   atomiIniziali: 6, serbatoio: 6 * archetipo.puntiVitaPerAtomo, munizioni: 0,
                   posizione: Cella(riga: 1, colonna: id), azioneSpesa: false, rinforzo: false)
        }
        let sazio = sciame(.giocatore, 1), affamato = sciame(.avversario, 2)
        var rifornita = nata
        rifornita.privazioneAvversario = nil
        func colpo(da a: Sciame, a b: Sciame, _ s: StatoBattaglia) -> Int64 {
            motoreB.danno(da: a, offesa: archetipo.offesaMischia, a: b, coefficiente: .uno, stato: s)
        }
        let gradino = try XCTUnwrap(valori.combattimento.privazione?.secondoGiorno)
        let pieno = colpo(da: sazio, a: affamato, rifornita)
        XCTAssertEqual(colpo(da: affamato, a: sazio, rifornita), pieno, "rifornite, le due parti si colpiscono allo stesso modo")
        XCTAssertEqual(colpo(da: sazio, a: affamato, nata),
                       gradino.subiti(sensibilita: archetipo.sensibilitaStanchezza).applicato(a: pieno),
                       "chi è senza provviste regge meno")
        XCTAssertEqual(colpo(da: affamato, a: sazio, nata),
                       gradino.offesa(sensibilita: archetipo.sensibilitaStanchezza).applicato(a: pieno),
                       "e colpisce meno")
        XCTAssertGreaterThan(colpo(da: sazio, a: affamato, nata), pieno)
        XCTAssertLessThan(colpo(da: affamato, a: sazio, nata), pieno)
        XCTAssertNotEqual(nata.impronta(), rifornita.impronta())
        XCTAssertNotNil(motoreB.privazione(di: .avversario, stato: nata))
        XCTAssertNil(motoreB.privazione(di: .giocatore, stato: nata))
    }

    func test_in_una_campagna_nata_prima_la_fame_non_entra_in_battaglia() throws {
        let (stato, battaglia) = try scontro(edizione: 2, digiuno: 2)
        XCTAssertNil(battaglia.privazioneAvversario)
        XCTAssertNil(battaglia.privazioneGiocatore)
        let codificata = String(decoding: try JSONEncoder().encode(battaglia), as: UTF8.self)
        XCTAssertFalse(codificata.contains("privazione"))
        let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto", protezione: .antiSaturazione,
                                                     ufficialeAvversario: valori.ufficiali.keys.sorted().first)
        let scenario = PonteCampagnaBattaglia.scenario(da: battaglia, stato: stato, modello: modello, assetti: valori.assetti)
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(scenario), as: UTF8.self).contains("privazione"))
    }

    // MARK: - Ciò che il giocatore viene a sapere

    func test_i_viveri_dell_avversario_non_raggiungono_il_giocatore() throws {
        var stato = try campagna(giocatore: [(10, 6)], avversario: [(7, 5)])
        // Il gruppo avversario in riga 7 è oltre la propria metà: conta viveri, ma il giocatore non lo sa.
        let voci = stato.registro.count
        let eventi = chiudi(&stato)
        let suo = try XCTUnwrap(stato.gruppi(di: .avversario).first)
        XCTAssertEqual(suo.viveri, regola.autonomia - 1, "la regola è una per le due parti")
        XCTAssertEqual(fattiDeiViveri(eventi), [], "nessun evento dei suoi viveri")
        XCTAssertEqual(stato.registro.count, voci, "e nessuna voce nel registro del giocatore")
    }

    // MARK: - Chi è senza provviste si vede, e lo stratega lo sa (RDA-227)

    /// Una campagna sul fronte del guado, otto per otto, con un ufficiale: il quartier generale del giocatore è
    /// in riga 8, casella 5; quello avversario in riga 1, casella 4; la metà dell'avversario sono le righe 1–4.
    private func guado(edizione: Int = 3, ufficiale: IdentificatoreDati = "ardan", giocatore: [Cella],
                       avversario: [Cella]) throws -> StatoCampagna {
        func armato(_ c: Cella) -> ScenarioCampagna.GruppoIniziale {
            .init(riga: c.riga, colonna: c.colonna, composizione: Self.leggera)
        }
        return try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: giocatore.map(armato),
                                       gruppiAvversario: avversario.map(armato),
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: ufficiale)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func ordineDelloStratega(_ stato: StatoCampagna, _ gruppo: Gruppo, riga: UInt = #line)
        throws -> (compito: StrategaDiFronte.Compito?, comando: ComandoCampagna) {
        let vista = motore.vistaAvversario(stato: stato)
        let s = try XCTUnwrap(vista.stratega, "la campagna non ha uno stratega", line: riga)
        let comando = StrategaDiFronte().comando(per: gruppo, vista: vista, stratega: s)
        XCTAssertNil(motore.valida(comando, parte: .avversario, stato: stato).motivo, "\(comando)", line: riga)
        return (StrategaDiFronte().compito(per: gruppo, vista: vista, stratega: s), comando)
    }

    func test_lo_stratega_ferma_a_raccogliere_chi_ha_finito_i_viveri() throws {
        // Un gruppo avversario oltre la propria metà, e uno che tiene il quartier generale.
        var stato = try guado(giocatore: [Cella(riga: 8, colonna: 5)],
                              avversario: [Cella(riga: 1, colonna: 4), Cella(riga: 6, colonna: 4)])
        let lontano = try XCTUnwrap(stato.gruppi(di: .avversario).first { $0.posizione.riga == 6 })
        XCTAssertTrue(motore.oltreLaCatena(lontano, stato: stato))
        stato.gruppi[lontano.id]!.viveri = 0
        stato.gruppi[lontano.id]!.turniSenzaProvviste = 1
        let scelta = try ordineDelloStratega(stato, try XCTUnwrap(stato.gruppi[lontano.id]))
        XCTAssertEqual(scelta.comando, .sostaConRaccolta(gruppo: lontano.id))
        XCTAssertNil(scelta.compito)
        // Rifornito, lo stesso gruppo ha il compito della sua dottrina.
        stato.gruppi[lontano.id]!.viveri = 4
        stato.gruppi[lontano.id]!.turniSenzaProvviste = 0
        XCTAssertNotEqual(try ordineDelloStratega(stato, try XCTUnwrap(stato.gruppi[lontano.id])).comando,
                          .sostaConRaccolta(gruppo: lontano.id))
    }

    func test_chi_presidia_esce_contro_chi_gli_sta_accanto_senza_provviste_e_soltanto_contro_lui() throws {
        let suoQuartierGenerale = Cella(riga: 1, colonna: 4), accanto = Cella(riga: 2, colonna: 4)
        func presidio(_ stato: StatoCampagna) throws -> Gruppo {
            try XCTUnwrap(stato.gruppi(di: .avversario).first { $0.posizione == suoQuartierGenerale })
        }
        func assediante(_ stato: StatoCampagna) throws -> Gruppo {
            try XCTUnwrap(stato.gruppi(di: .giocatore).first { $0.posizione == accanto })
        }
        func affama(_ stato: inout StatoCampagna) throws {
            let id = try assediante(stato).id
            stato.gruppi[id]!.viveri = 0
            stato.gruppi[id]!.turniSenzaProvviste = 1
        }
        // Chi assedia è rifornito: chi presidia tiene, com'era (progetto d'insieme §5.3).
        var stato = try guado(giocatore: [accanto], avversario: [suoQuartierGenerale])
        XCTAssertEqual(motore.vistaAvversario(stato: stato).stratega?.senzaProvviste, [])
        XCTAssertNotEqual(try ordineDelloStratega(stato, try presidio(stato)).compito, .sortita)
        // Ha finito i viveri: chi presidia lo vede, ed esce.
        try affama(&stato)
        XCTAssertEqual(motore.vistaAvversario(stato: stato).stratega?.senzaProvviste, [accanto])
        let sortita = try ordineDelloStratega(stato, try presidio(stato))
        XCTAssertEqual(sortita.compito, .sortita)
        if case .marcia(_, let meta, _) = sortita.comando { XCTAssertEqual(meta, accanto) } else { XCTFail("non marcia") }
        // Con un'altra formazione armata vicina e SAZIA esce lo stesso (incarico 40): i due gruppi di chi assedia
        // non hanno quasi mai fame insieme, e aspettando che l'avessero non usciva mai.
        let sazie = [Cella(riga: 2, colonna: 5), Cella(riga: 1, colonna: 6)]
        var inDue = try guado(giocatore: [accanto, sazie[0]], avversario: [suoQuartierGenerale])
        try affama(&inDue)
        XCTAssertEqual(try ordineDelloStratega(inDue, try presidio(inDue)).compito, .sortita)
        // Con DUE minacce sazie no: una gli prenderebbe il quartier generale mentre l'altra gli sbarra il ritorno.
        var inTre = try guado(giocatore: [accanto] + sazie, avversario: [suoQuartierGenerale])
        try affama(&inTre)
        XCTAssertNotEqual(try ordineDelloStratega(inTre, try presidio(inTre)).compito, .sortita)
        // Se una delle due è anch'essa senza provviste, di nuovo sì.
        let altra = try XCTUnwrap(inTre.gruppi(di: .giocatore).first { $0.posizione == sazie[0] })
        inTre.gruppi[altra.id]!.viveri = 0
        inTre.gruppi[altra.id]!.turniSenzaProvviste = 2
        XCTAssertEqual(try ordineDelloStratega(inTre, try presidio(inTre)).compito, .sortita)
        // Chi presidia ed è lui stesso senza provviste non esce.
        var affamati = stato
        affamati.gruppi[try presidio(stato).id]!.turniSenzaProvviste = 1
        XCTAssertNotEqual(try ordineDelloStratega(affamati, try presidio(affamati)).compito, .sortita)
        // In una campagna nata prima la fame dell'altro non si vede, e nessuno esce.
        var diPrima = try guado(edizione: 2, giocatore: [accanto], avversario: [suoQuartierGenerale])
        diPrima.gruppi[try assediante(diPrima).id]!.turniSenzaProvviste = 1
        XCTAssertEqual(motore.vistaAvversario(stato: diPrima).stratega?.senzaProvviste, [])
        XCTAssertNotEqual(try ordineDelloStratega(diPrima, try presidio(diPrima)).compito, .sortita)
    }

    func test_di_una_formazione_avversaria_che_si_osserva_si_sente_la_privazione_e_non_i_viveri() throws {
        // Il gruppo avversario è a due caselle da quello del giocatore: dentro il raggio di osservazione.
        let sua = Cella(riga: 6, colonna: 5)
        var stato = try guado(giocatore: [Cella(riga: 8, colonna: 5)], avversario: [Cella(riga: 1, colonna: 4), sua])
        let id = try XCTUnwrap(stato.gruppi(di: .avversario).first { $0.posizione == sua }).id
        func voci(_ stato: StatoCampagna) -> [VistaCampagna.VoceDiCasella] {
            VistaCampagna(motore: motore, stato: stato, parte: .giocatore).vociDiCasella(sua)
        }
        func rifornimento(_ stato: StatoCampagna) -> [StatoRifornimento] {
            voci(stato).compactMap { if case .rifornimento(let r) = $0 { return r } else { return nil } }
        }
        XCTAssertTrue(voci(stato).contains { if case .occupanteAvversario = $0 { return true } else { return false } },
                      "la formazione è osservata")
        // Sazia, coi suoi viveri contati: di lei non si dice nulla.
        stato.gruppi[id]!.viveri = 5
        XCTAssertEqual(rifornimento(stato), [])
        // Senza provviste: lo si sente, dopo la formazione.
        stato.gruppi[id]!.viveri = 0
        stato.gruppi[id]!.turniSenzaProvviste = 2
        XCTAssertEqual(rifornimento(stato), [.senzaProvviste(giorno: 2)])
        stato.gruppi[id]!.sostaDovuta = 2
        XCTAssertEqual(rifornimento(stato), [.inSosta(giorniDovuti: 2)])
        // Dove il giocatore non osserva, nulla: né la formazione né la sua fame.
        var lontana = stato
        lontana.gruppi[id]!.posizione = Cella(riga: 3, colonna: 5)
        XCTAssertEqual(VistaCampagna(motore: motore, stato: lontana, parte: .giocatore)
            .vociDiCasella(Cella(riga: 3, colonna: 5)).filter {
                if case .rifornimento = $0 { return true }
                if case .occupanteAvversario = $0 { return true }
                return false
            }, [])
    }

    // MARK: - I valori

    func test_i_valori_di_fabbrica_dichiarano_viveri_e_privazione_coerenti() throws {
        XCTAssertGreaterThanOrEqual(regola.autonomia, 1)
        XCTAssertLessThanOrEqual(regola.giorniDallaRaccolta, regola.autonomia)
        XCTAssertLessThan(regola.avvisoAGiorni, regola.autonomia)
        let privazione = try XCTUnwrap(valori.combattimento.privazione)
        XCTAssertLessThan(privazione.secondoGiorno.capacitaOffensiva, privazione.primoGiorno.capacitaOffensiva)
        XCTAssertGreaterThan(privazione.secondoGiorno.danniSubiti, privazione.primoGiorno.danniSubiti)
        XCTAssertNil(privazione.gradino(giorni: 0))
        XCTAssertEqual(privazione.gradino(giorni: 1), privazione.primoGiorno)
        XCTAssertEqual(privazione.gradino(giorni: 2), privazione.secondoGiorno)
        // La sensibilità modula lo scarto dall'unità: a zero la privazione non tocca il reparto.
        XCTAssertEqual(privazione.secondoGiorno.offesa(sensibilita: .zero), .uno)
        XCTAssertEqual(privazione.secondoGiorno.subiti(sensibilita: .zero), .uno)
        XCTAssertEqual(privazione.secondoGiorno.offesa(sensibilita: .uno), privazione.secondoGiorno.capacitaOffensiva)
        XCTAssertEqual(privazione.secondoGiorno.subiti(sensibilita: .uno), privazione.secondoGiorno.danniSubiti)
    }
}
