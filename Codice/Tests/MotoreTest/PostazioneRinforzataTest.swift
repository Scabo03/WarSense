import XCTest
@testable import Motore
import Dati
import Contenuti

/// LA SESTA EDIZIONE DELLE REGOLE DI CAMPAGNA, LA POSTAZIONE RINFORZATA (01 §5.14.1; incarico 42; RDA-249): chi sta
/// fermo una giornata a lavorare è difeso da quella dopo, finché non si sposta.
final class PostazioneRinforzataTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    private let suo = Cella(riga: 1, colonna: 4), mio = Cella(riga: 8, colonna: 5)

    private func gruppo(_ c: Cella, _ atomi: [Int] = [6], categoria: String = "armato") -> ScenarioCampagna.GruppoIniziale {
        .init(riga: c.riga, colonna: c.colonna,
              composizione: atomi.map { .init(archetipo: "fanteria_leggera", atomi: $0) },
              categoria: categoria, competenza: categoria == "ricognizione" ? 50 : nil)
    }

    private func guado(_ giocatore: [ScenarioCampagna.GruppoIniziale], _ avversario: [ScenarioCampagna.GruppoIniziale],
                       ufficiale: IdentificatoreDati = "ardan",
                       edizione: Int = RegoleDiCampagna.edizioneCorrente) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione,
                                                                ufficiale: ufficiale)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func id(_ stato: StatoCampagna, _ casella: Cella, _ parte: Parte, _ riga: UInt = #line) throws -> IdGruppo {
        try XCTUnwrap(stato.occupante(di: casella, parte: parte), "nessuno in \(casella)", line: riga).id
    }

    private func applica(_ comando: ComandoCampagna, _ parte: Parte, _ stato: inout StatoCampagna,
                         _ riga: UInt = #line) -> [EventoCampagna] {
        XCTAssertNil(motore.valida(comando, parte: parte, stato: stato).motivo, "\(comando)", line: riga)
        let (nuovo, eventi) = motore.applica(comando, parte: parte, stato: stato)
        stato = nuovo
        return eventi
    }

    /// Chiude la giornata: gli ordini dati, e il presidio per chi non ne ha ricevuto.
    @discardableResult
    private func giornata(_ ordini: [(ComandoCampagna, Parte)], _ stato: inout StatoCampagna, _ riga: UInt = #line) -> [EventoCampagna] {
        let giorno = stato.giorno
        var eventi: [EventoCampagna] = []
        for (comando, parte) in ordini { eventi += applica(comando, parte, &stato, riga) }
        for parte in [Parte.giocatore, .avversario] {
            for g in stato.gruppiOrdinati where g.parte == parte && stato.giorno == giorno
                && stato.gruppi[g.id]?.haConclusoLaGiornata == false {
                eventi += applica(.presidio(gruppo: g.id), parte, &stato, riga)
            }
        }
        XCTAssertEqual(stato.giorno, giorno + 1, line: riga)
        return eventi
    }

    private let davanti = Cella(riga: 3, colonna: 4), accanto = Cella(riga: 2, colonna: 4)

    /// Da domani, e non da oggi: chi assalta subito trova la postazione ancora da finire. Spostarsi la perde.
    func test_la_postazione_vale_dalla_giornata_dopo_e_si_lascia_spostandosi() throws {
        for parte in Parte.allCases {
            let casella = parte == .giocatore ? mio : suo
            var stato = try guado([gruppo(mio)], [gruppo(suo)])
            let g = try id(stato, casella, parte)
            giornata([(.rinforzo(gruppo: g), parte)], &stato)
            XCTAssertEqual(stato.gruppi[g]?.rinforzatoDal, 1)
            XCTAssertEqual(motore.riparo(di: stato.gruppi[g]!, stato: stato), .campo, "\(parte)")
            var diOggi = stato
            diOggi.gruppi[g]!.rinforzatoDal = stato.giorno
            XCTAssertNil(motore.riparo(di: diOggi.gruppi[g]!, stato: diOggi), "il giorno in cui vi lavora non ripara")
            XCTAssertEqual(motore.valida(.rinforzo(gruppo: g), parte: parte, stato: stato).motivo, .giaRinforzata)
            giornata([(.presidio(gruppo: g), parte)], &stato)
            XCTAssertNotNil(motore.riparo(di: stato.gruppi[g]!, stato: stato), "restando la conserva")
            let verso = try XCTUnwrap(stato.griglia.vicini(di: casella).first)
            let costo = motore.costoInGiorni(da: casella, a: verso, parte: parte, stato: stato)
            giornata([(.marcia(gruppo: g, a: verso, giorni: costo), parte)], &stato)
            while stato.gruppi[g]!.posizione == casella { giornata([], &stato) }
            XCTAssertNil(stato.gruppi[g]?.rinforzatoDal)
            XCTAssertNil(motore.riparo(di: stato.gruppi[g]!, stato: stato), "spostandosi la perde")
        }
    }

    func test_chi_non_e_armato_non_rinforza_e_le_campagne_di_prima_non_hanno_l_ordine() throws {
        let stato = try guado([gruppo(mio), gruppo(davanti, categoria: "ricognizione")], [gruppo(suo)])
        let r = try id(stato, davanti, .giocatore)
        XCTAssertNotNil(motore.valida(.rinforzo(gruppo: r), parte: .giocatore, stato: stato).motivo)
        let diPrima = try guado([gruppo(mio)], [gruppo(suo)], edizione: 5)
        XCTAssertNotNil(motore.valida(.rinforzo(gruppo: try id(diPrima, mio, .giocatore)), parte: .giocatore, stato: diPrima).motivo)
        XCTAssertFalse(motore.vistaAvversario(stato: diPrima).rinforza)
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(diPrima), as: UTF8.self).contains("rinforzatoDal"))
    }

    /// Il riparo arriva fino al colpo: chi sta nella postazione subisce la quota che i valori dichiarano, chi la
    /// assalta colpisce come sempre ed è colpito come sempre. Vale per le due parti.
    func test_la_battaglia_nasce_col_riparo_di_chi_difende_e_lo_porta_fino_al_danno() throws {
        let quote = try XCTUnwrap(valori.combattimento.riparo)
        XCTAssertLessThan(quote.mura, quote.campo)
        for parte in Parte.allCases {
            let miei = parte == .giocatore ? accanto : davanti, suoi = parte == .giocatore ? davanti : accanto
            var stato = try guado([gruppo(miei, [6, 6])], [gruppo(suoi, [6, 6])])
            let fermo = parte == .giocatore ? miei : suoi, muove = parte == .giocatore ? suoi : miei
            let g = try id(stato, fermo, parte), altro = try id(stato, muove, parte.avversaria)
            giornata([(.rinforzo(gruppo: g), parte)], &stato)
            let costo = motore.costoInGiorni(da: muove, a: fermo, parte: parte.avversaria, stato: stato)
            giornata([(.marcia(gruppo: altro, a: fermo, giorni: costo), parte.avversaria)], &stato)
            while stato.battaglieInSospeso.isEmpty { giornata([], &stato) }
            let battaglia = try XCTUnwrap(stato.battaglieInSospeso.first)
            XCTAssertEqual(parte == .giocatore ? battaglia.riparoGiocatore : battaglia.riparoAvversario, .campo)
            XCTAssertNil(parte == .giocatore ? battaglia.riparoAvversario : battaglia.riparoGiocatore)
            let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto", protezione: .antiSaturazione,
                                                         ufficialeAvversario: valori.ufficiali.keys.sorted().first)
            let scenario = PonteCampagnaBattaglia.scenario(da: battaglia, stato: stato, modello: modello, assetti: valori.assetti)
            let (nata, _) = try FabbricaBattaglia.crea(scenario: scenario, valori: valori)
            XCTAssertEqual(nata.riparo(di: parte), .campo)
            XCTAssertNil(nata.riparo(di: parte.avversaria))

            let motoreB = MotoreBattaglia(valori: valori), archetipo = try XCTUnwrap(valori.archetipi["fanteria_leggera"])
            func sciame(_ parte: Parte) -> Sciame {
                Sciame(id: IdSciame(parte == .giocatore ? 1 : 2), parte: parte, archetipo: "fanteria_leggera",
                       protezione: .antiSaturazione, lettera: 1, atomiIniziali: 6, serbatoio: 6 * archetipo.puntiVitaPerAtomo,
                       munizioni: 0, posizione: Cella(riga: 1, colonna: 1), azioneSpesa: false, rinforzo: false)
            }
            var scoperta = nata
            scoperta.riparoGiocatore = nil; scoperta.riparoAvversario = nil
            func colpo(su chi: Parte, _ s: StatoBattaglia) -> Int64 {
                motoreB.danno(da: sciame(chi.avversaria), offesa: archetipo.offesaMischia, a: sciame(chi), coefficiente: .uno, stato: s)
            }
            XCTAssertEqual(colpo(su: parte, nata), quote.campo.applicato(a: colpo(su: parte, scoperta)))
            XCTAssertEqual(colpo(su: parte.avversaria, nata), colpo(su: parte.avversaria, scoperta))
            XCTAssertNotEqual(nata.impronta(), scoperta.impronta(), "due battaglie con ripari diversi non sono lo stesso stato")

            // Le mura riparano dalla fanteria e dai tiratori, e non dalla macchina da tiro; la postazione di campo da tutti
            // (RDA-258).
            var murata = nata
            if parte == .giocatore { murata.riparoGiocatore = .mura } else { murata.riparoAvversario = .mura }
            func tiro(di quale: IdentificatoreDati, _ s: StatoBattaglia) throws -> Int64 {
                let chi = try XCTUnwrap(valori.archetipi[quale])
                let tiratore = Sciame(id: IdSciame(3), parte: parte.avversaria, archetipo: quale, protezione: .antiSaturazione, lettera: 2,
                                      atomiIniziali: 2, serbatoio: 2 * chi.puntiVitaPerAtomo, munizioni: 1,
                                      posizione: Cella(riga: 1, colonna: 2), azioneSpesa: false, rinforzo: false)
                return motoreB.danno(da: tiratore, offesa: try XCTUnwrap(chi.offesaTiro), a: sciame(parte), coefficiente: .uno, stato: s)
            }
            XCTAssertEqual(try tiro(di: "macchina_tiro", murata), try tiro(di: "macchina_tiro", scoperta))
            XCTAssertLessThan(try tiro(di: "macchina_tiro", nata), try tiro(di: "macchina_tiro", scoperta))
            XCTAssertEqual(try tiro(di: "tiratori", murata), quote.mura.applicato(a: try tiro(di: "tiratori", scoperta)))
        }
    }

    /// Il presidio lavora alla postazione quando si vede qualcuno accanto, una volta; da lontano non lo fa; chi è
    /// incline all'agguato si apposta.
    func test_il_presidio_avversario_rinforza_quando_si_vede_qualcuno_accanto() throws {
        func ordine(_ dove: Cella, _ ufficiale: IdentificatoreDati, rinforzata: Bool = false) throws -> ComandoCampagna {
            var stato = try guado([gruppo(dove)], [gruppo(suo, [12, 12, 12])], ufficiale: ufficiale)
            let g = try id(stato, suo, .avversario)
            if rinforzata { stato.gruppi[g]!.rinforzatoDal = 0 }
            let vista = motore.vistaAvversario(stato: stato)
            let comando = StrategaDiFronte().comando(per: stato.gruppi[g]!, vista: vista, stratega: try XCTUnwrap(vista.stratega))
            switch comando { case .rinforzo: return .rinforzo(gruppo: g); default: return comando }
        }
        let soglia = try XCTUnwrap(valoriCampagna.stratega).sogliaImboscata
        let scava = try XCTUnwrap(valori.ufficiali.keys.sorted().first { valori.ufficiali[$0]!.propensioneImboscata < soglia
            && (try? ordine(accanto, $0)).map { if case .rinforzo = $0 { return true } else { return false } } == true })
        if case .rinforzo = try ordine(accanto, scava, rinforzata: true) { XCTFail("la postazione c'è già") }
        if case .rinforzo = try ordine(Cella(riga: 5, colonna: 5), scava) { XCTFail("da lontano non vi lavora") }
        if case .imboscata = try ordine(accanto, "velko") {} else { XCTFail("Velko si apposta") }
    }

    /// Chi si divide lascia da tutte e due le parti chi può combattere (incarico 42; S31j): un uomo solo non è un gruppo.
    func test_la_divisione_non_stacca_chi_non_forma_uno_sciame() throws {
        let verso = Cella(riga: 7, colonna: 5)
        for (atomi, edizione, valida) in [([12, 1], 6, false), ([12, 3], 6, true), ([12, 1], 5, true)] {
            let stato = try guado([gruppo(mio, atomi)], [gruppo(suo)], edizione: edizione)
            for staccato in 0...1 {
                let comando = ComandoCampagna.divisione(gruppo: try id(stato, mio, .giocatore), repartiStaccati: [staccato], a: verso)
                XCTAssertEqual(motore.valida(comando, parte: .giocatore, stato: stato).motivo, valida ? nil : .divisioneImpropria)
            }
        }
    }

    // MARK: - Il campo dalla casella (01 §5.9.4, §7.4; RDA-252)

    /// Nel bosco si combatte sul terreno rotto, nell'acqua sul guado, all'aperto sul campo del modello; un fronte di prima
    /// combatte dove combatteva.
    func test_il_campo_di_battaglia_lo_da_il_terreno_della_casella() throws {
        let daiTerreni = valori.caratteristicheDaiTerreni
        XCTAssertEqual(daiTerreni, [.bosco: "terreno_rotto", .acqua: "guado"])
        let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto", protezione: .antiSaturazione, daiTerreni: daiTerreni)
        let stato = try guado([gruppo(mio)], [gruppo(suo)]), diPrima = try guado([gruppo(mio)], [gruppo(suo)], edizione: 5)
        for (casella, attesa) in [(Cella(riga: 3, colonna: 2), "terreno_rotto"), (Cella(riga: 4, colonna: 4), "guado"), (mio, "campo_aperto")] {
            XCTAssertEqual(PonteCampagnaBattaglia.caratteristica(di: casella, stato: stato, modello: modello), IdentificatoreDati(attesa))
            XCTAssertEqual(PonteCampagnaBattaglia.caratteristica(di: casella, stato: diPrima, modello: modello), "campo_aperto")
        }
        // Costa di più muoversi, e nell'acqua più che nel bosco.
        let costo = { (c: IdentificatoreDati) in self.valori.caratteristiche[c]?.modificatori[.coefficienteCostoMovimento] ?? .uno }
        XCTAssertLessThan(costo("campo_aperto"), costo("terreno_rotto"))
        XCTAssertLessThan(costo("terreno_rotto"), costo("guado"))
    }
}
