import XCTest
@testable import Motore
import Dati
import Contenuti

/// LA TARATURA DELLA BATTAGLIA A SCIAMI (incarico 44; RDA-267…270): la protezione è dell'archetipo, si arrende soltanto chi
/// sta perdendo e poi si ritira davvero, chi difende attende e chi attacca avanza insieme, chi tende un agguato ha scelto il
/// terreno. Le misure stanno in `Bilanciamento/`; qui si pretende la regola.
final class TaraturaDellaBattagliaTest: XCTestCase {

    private var valori: ValoriDiGioco!, campagna: ValoriCampagna!, motore: MotoreBattaglia!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        campagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreBattaglia(valori: valori)
    }

    private typealias Posto = (parte: Parte, archetipo: IdentificatoreDati, atomi: Int64, riga: Int, colonna: Int)

    /// Un campo già schierato, col volume di un turno pieno e tutti i reparti con l'azione da spendere.
    private func campo(turno: Parte, primo: Parte = .giocatore, giro: Int = 2, mazzo: [(Parte, IdentificatoreDati, Int64)] = [],
                       _ posti: [Posto]) throws -> StatoBattaglia {
        func elementi(_ parte: Parte) -> [ScenarioBattaglia.ElementoScenario] {
            let suoi = mazzo.filter { $0.0 == parte }
            return (suoi.isEmpty ? [(parte, "fanteria_leggera", 6)] : suoi).map {
                .init(archetipo: $0.1, protezione: .antiSaturazione, atomi: $0.2, esemplari: 1)
            }
        }
        var stato = try FabbricaBattaglia.crea(scenario: ScenarioBattaglia(
            formato: "cento", caratteristica: "campo_aperto", ostacoli: [], primoOccupante: primo, imboscata: false,
            deckGiocatore: elementi(.giocatore), deckAvversario: elementi(.avversario), ufficialeAvversario: "ufficiale_prova"),
            valori: valori).0
        for _ in Parte.allCases { stato = motore.applica(.fineTurno, parte: stato.parteDiTurno, stato: stato).0 }
        for parte in Parte.allCases where !mazzo.contains(where: { $0.0 == parte }) { stato.deck[parte] = []; stato.selezione[parte] = nil }
        for posto in posti {
            let id = IdSciame(stato.prossimoIdSciame)
            stato.prossimoIdSciame += 1
            let archetipo = try XCTUnwrap(valori.archetipi[posto.archetipo])
            stato.sciami[id] = Sciame(id: id, parte: posto.parte, archetipo: posto.archetipo, protezione: archetipo.protezione ?? .antiSaturazione,
                                      lettera: id.numero, atomiIniziali: posto.atomi, serbatoio: posto.atomi * archetipo.puntiVitaPerAtomo,
                                      munizioni: archetipo.dotazioneMunizioni, posizione: Cella(riga: posto.riga, colonna: posto.colonna),
                                      azioneSpesa: false, rinforzo: false)
            stato.forzeImpegnate[posto.parte, default: 0] += posto.atomi * archetipo.puntiVitaPerAtomo
        }
        let formato = try XCTUnwrap(valori.formati["cento"])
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

    private func tattico(_ parte: Parte, _ ufficiale: IdentificatoreDati = "ardan") throws -> TatticoBattaglia {
        TatticoBattaglia(motore: motore, ufficiale: try XCTUnwrap(valori.ufficiali[ufficiale]), parte: parte)
    }

    /// I comandi del tattico fino alla fine del turno.
    private func turno(_ stato: inout StatoBattaglia, _ tattico: TatticoBattaglia) -> [ComandoBattaglia] {
        let parte = stato.parteDiTurno
        var comandi: [ComandoBattaglia] = []
        while stato.parteDiTurno == parte, stato.esito == nil, comandi.count < 60 {
            let comando = tattico.prossimoComando(stato: stato)
            XCTAssertTrue(motore.valida(comando, parte: parte, stato: stato).eValido, "\(comando)")
            comandi.append(comando)
            stato = motore.applica(comando, parte: parte, stato: stato).0
        }
        return comandi
    }

    // MARK: - La protezione è dell'archetipo (RDA-267)

    func test_la_protezione_di_ciascun_archetipo_entra_in_battaglia_dall_ottava_edizione() throws {
        let leggera = try XCTUnwrap(valori.archetipi["fanteria_leggera"]?.protezione), pesante = try XCTUnwrap(valori.archetipi["fanteria_pesante"]?.protezione)
        XCTAssertNotEqual(leggera, pesante, "chi è protetto da una cosa non lo è dall'altra: è la scelta di chi schierare")
        let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto", protezione: .antiSaturazione,
                                                     ufficialeAvversario: "ardan", protezioni: valori.protezioniDegliArchetipi)
        for (edizione, attese) in [(8, [leggera, pesante]), (7, [.antiSaturazione, .antiSaturazione])] {
            let stato = try FabbricaCampagna.crea(
                scenario: ScenarioCampagna(mappa: "fronte_guado",
                                           gruppiGiocatore: [.init(riga: 4, colonna: 4, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6), .init(archetipo: "fanteria_pesante", atomi: 6)])],
                                           gruppiAvversario: [.init(riga: 1, colonna: 4, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6)])],
                                           calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                           regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan")),
                valori: campagna, archetipiNoti: Set(valori.archetipi.keys))
            let mio = try XCTUnwrap(stato.gruppi(di: .giocatore).first), suo = try XCTUnwrap(stato.gruppi(di: .avversario).first)
            let scenario = PonteCampagnaBattaglia.scenario(
                da: BattagliaInSospeso(identificatore: "prova", casella: mio.posizione, gruppoGiocatore: mio.id, gruppoAvversario: suo.id,
                                       primoOccupante: .giocatore, imboscante: nil, giorno: 1),
                stato: stato, modello: modello, assetti: valori.assetti)
            XCTAssertEqual(scenario.deckGiocatore.map(\.protezione), attese, "edizione \(edizione)")
        }
    }

    /// La scheda di chi si recluta nomina le specie contro cui serve poco: sono quelle la cui protezione para la sua arma.
    func test_contro_chi_un_reparto_e_poco_efficace() throws {
        let tutti = valori.archetipi.keys.sorted()
        var conUnaDebolezza = 0
        for chi in tutti {
            let a = try XCTUnwrap(valori.archetipi[chi]), deboli = motore.pocoEfficace(chi, contro: tutti)
            for altro in tutti {
                guard let protezione = valori.archetipi[altro]?.protezione.flatMap({ valori.protezioni[$0] }) else { XCTAssertFalse(deboli.contains(altro)); continue }
                XCTAssertEqual(deboli.contains(altro),
                               motore.efficacia(offesa: a.offesaTiro ?? a.offesaMischia, protezione: protezione) < valori.combattimento.sogliaPocoEfficace, "\(chi) contro \(altro)")
            }
            // La cavalleria da ricognizione guarda e non combatte: è la sola che serve poco contro chiunque.
            if chi != "cavalleria_ricognizione" { XCTAssertLessThan(deboli.count, tutti.count, "\(chi): non è poco efficace contro tutti") }
            if !deboli.isEmpty { conUnaDebolezza += 1 }
        }
        XCTAssertGreaterThan(conUnaDebolezza, 0)
    }

    // MARK: - La resa e la ritirata (RDA-268)

    /// Le stesse perdite, oltre la soglia: si arrende chi ha meno forze di quante ne vede, e non chi ne ha di più.
    func test_si_arrende_soltanto_chi_sta_perdendo() throws {
        for parte in Parte.allCases {
            let tattico = try tattico(parte)
            func stato(miei: Int64, suoi: Int64) throws -> StatoBattaglia {
                var s = try campo(turno: parte, [(parte, "fanteria_pesante", miei, parte == .giocatore ? 9 : 2, 3),
                                                 (parte.avversaria, "fanteria_pesante", suoi, parte == .giocatore ? 2 : 9, 8)])
                // Nove decimi di ciò che ha impiegato è già perduto: ogni ufficiale è oltre la propria soglia.
                let restano = s.forzeImpegnate[parte]!
                s.forzeImpegnate[parte] = restano * 10
                s.perditeSubite[parte] = restano * 9
                return s
            }
            XCTAssertEqual(tattico.prossimoComando(stato: try stato(miei: 6, suoi: 12)), .dichiaraResa, "\(parte)")
            XCTAssertNotEqual(tattico.prossimoComando(stato: try stato(miei: 12, suoi: 6)), .dichiaraResa, "\(parte): sta vincendo")
            XCTAssertNotEqual(tattico.prossimoComando(stato: try stato(miei: 6, suoi: 6)), .dichiaraResa, "\(parte): pari, si combatte ancora")
        }
    }

    /// Dichiarata la resa non si schiera il mazzo, non si avanza e non si ingaggia: si esce.
    func test_chi_si_e_arreso_si_ritira_e_non_manda_avanti_nessuno() throws {
        for parte in Parte.allCases {
            let indietro = parte == .giocatore ? 10 : 1, avanti = parte == .giocatore ? 6 : 5
            var stato = try campo(turno: parte, mazzo: [(parte, "fanteria_leggera", 12)],
                                  [(parte, "fanteria_pesante", 6, avanti, 5), (parte, "fanteria_leggera", 6, indietro, 2),
                                   (parte.avversaria, "fanteria_pesante", 12, parte == .giocatore ? 2 : 9, 9)])
            stato.resaDichiarataDa = parte
            let prima = stato.sciami.values.filter { $0.parte == parte }.map { stato.griglia.avanzamento(di: $0.posizione, per: parte) }.max()!
            let comandi = turno(&stato, try tattico(parte))
            for comando in comandi {
                switch comando {
                case .piazza, .seleziona, .ingaggia: XCTFail("\(parte): \(comando)")
                default: break
                }
            }
            XCTAssertTrue(comandi.contains { if case .ritiraUnita = $0 { return true } else { return false } }, "\(parte): \(comandi)")
            for mio in stato.sciami.values where mio.parte == parte {
                XCTAssertLessThanOrEqual(stato.griglia.avanzamento(di: mio.posizione, per: parte), prima, "nessuno è andato avanti")
            }
        }
    }

    // MARK: - Chi difende attende, chi attacca avanza insieme (RDA-270)

    func test_chi_occupava_la_casella_attende_finche_ha_pazienza_e_chi_attacca_avanza() throws {
        let base = try XCTUnwrap(valori.combattimento.turniDiAttesa)
        for parte in Parte.allCases {
            let posti: [Posto] = [(parte, "fanteria_pesante", 6, parte == .giocatore ? 9 : 2, 3), (parte.avversaria, "fanteria_pesante", 6, parte == .giocatore ? 2 : 9, 8)]
            func siMuove(primo: Parte, giro: Int = 2, _ ufficiale: IdentificatoreDati, tocca: (inout StatoBattaglia) -> Void = { _ in }) throws -> Bool {
                var stato = try campo(turno: parte, primo: primo, giro: giro, posti)
                tocca(&stato)
                return turno(&stato, try tattico(parte, ufficiale)).contains { if case .muovi = $0 { return true } else { return false } }
            }
            XCTAssertFalse(try siMuove(primo: parte, "velko"), "\(parte): chi occupava la casella tiene la posizione")
            XCTAssertTrue(try siMuove(primo: parte.avversaria, "velko"), "\(parte): chi attacca va avanti")
            XCTAssertTrue(try siMuove(primo: parte, giro: base + 1, "velko"), "\(parte): la pazienza finisce")
            XCTAssertTrue(try siMuove(primo: parte, "velko") { $0.perditeSubite[parte] = 1 }, "\(parte): colpito, risponde")
            // L'irruente ha meno pazienza del prudente: a un giro che il primo ha già esaurito, il secondo attende ancora.
            let pazienza = { (id: IdentificatoreDati) in Int((Scalato.uno - self.valori.ufficiali[id]!.propensioneAttacco).applicato(a: Int64(base))) }
            XCTAssertLessThan(pazienza("tisa"), pazienza("velko"))
            XCTAssertTrue(try siMuove(primo: parte, giro: pazienza("tisa") + 1, "tisa"))
            XCTAssertFalse(try siMuove(primo: parte, giro: pazienza("tisa") + 1, "velko"))
        }
    }

    /// La cavalleria non arriva sola: finché nessuno è a contatto non precede l'ultimo dei suoi di più di due righe.
    func test_chi_avanza_aspetta_i_suoi() throws {
        for parte in Parte.allCases {
            let riga = { (r: Int) in parte == .giocatore ? r : 11 - r }
            var stato = try campo(turno: parte, primo: parte.avversaria, [
                (parte, "cavalleria_manovrata", 6, riga(10), 3), (parte, "fanteria_pesante", 12, riga(10), 6),
                (parte.avversaria, "fanteria_pesante", 12, riga(1), 5)])
            let altro = try tattico(parte.avversaria, "velko"), mio = try tattico(parte)
            for _ in 0..<8 where stato.contatti.isEmpty {
                _ = turno(&stato, mio)
                let avanzamenti = stato.sciami.values.filter { $0.parte == parte }.map { stato.griglia.avanzamento(di: $0.posizione, per: parte) }
                if stato.contatti.isEmpty { XCTAssertLessThanOrEqual(avanzamenti.max()! - avanzamenti.min()!, 2, "\(parte): \(avanzamenti)") }
                _ = turno(&stato, altro)
            }
        }
    }

    // MARK: - L'agguato (RDA-269)

    /// Chi tendeva l'agguato combatte al riparo del terreno che ha scelto; chi vi cade è allo scoperto. Nelle campagne nate
    /// prima non c'era.
    func test_chi_tende_un_agguato_combatte_al_riparo() throws {
        let quota = try XCTUnwrap(valori.combattimento.riparo?.agguato)
        XCTAssertLessThan(quota, .uno)
        let motoreC = MotoreCampagna(valori: valori, valoriCampagna: campagna)
        for (edizione, atteso) in [(RegoleDiCampagna.edizioneCorrente, Riparo?.some(.agguato)), (7, nil)] {
            let qui = Cella(riga: 5, colonna: 4), accanto = Cella(riga: 4, colonna: 4)
            func gruppo(_ c: Cella) -> ScenarioCampagna.GruppoIniziale { .init(riga: c.riga, colonna: c.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 12)]) }
            var stato = try FabbricaCampagna.crea(
                scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: [gruppo(qui)], gruppiAvversario: [gruppo(accanto)],
                                           calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                           regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan")),
                valori: campagna, archetipiNoti: Set(valori.archetipi.keys))
            let mio = try XCTUnwrap(stato.gruppi(di: .giocatore).first).id, suo = try XCTUnwrap(stato.gruppi(di: .avversario).first).id
            func ordina(_ comando: ComandoCampagna, _ parte: Parte) {
                XCTAssertNil(motoreC.valida(comando, parte: parte, stato: stato).motivo, "\(comando)")
                stato = motoreC.applica(comando, parte: parte, stato: stato).0
            }
            // La prima giornata l'altro aspetta: l'agguato è teso quando arriva.
            ordina(.imboscata(gruppo: mio), .giocatore)
            ordina(.presidio(gruppo: suo), .avversario)
            for _ in 0..<6 where stato.battaglieInSospeso.isEmpty {
                if stato.gruppi[mio]?.haConclusoLaGiornata == false { ordina(.imboscata(gruppo: mio), .giocatore) }
                if stato.battaglieInSospeso.isEmpty, stato.gruppi[suo]?.haConclusoLaGiornata == false {
                    ordina(.marcia(gruppo: suo, a: qui, giorni: motoreC.costoInGiorni(da: accanto, a: qui, parte: .avversario, stato: stato)), .avversario)
                }
            }
            let battaglia = try XCTUnwrap(stato.battaglieInSospeso.first, "edizione \(edizione)")
            XCTAssertEqual(battaglia.imboscante, .giocatore)
            XCTAssertEqual(battaglia.riparoGiocatore, atteso, "edizione \(edizione)")
            XCTAssertNil(battaglia.riparoAvversario)
        }
    }
}
