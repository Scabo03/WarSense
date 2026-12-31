import XCTest
@testable import Motore
import Dati
import Contenuti

/// LA QUINTA EDIZIONE DELLE REGOLE DI CAMPAGNA (progetto d'insieme §7.4; incarico 41; RDA-239): le decisioni delle
/// due parti sulla stessa situazione, e l'agguato che vale per tutte e due.
final class QuintaEdizioneTest: XCTestCase {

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

    // MARK: - L'avversario decide sulla situazione dell'apertura

    /// Nessun ordine che il giocatore dà nella giornata cambia ciò che l'avversario ne sa mentre decide: né un
    /// agguato, né una divisione, né una riunione. La vista prima degli ordini e quella dopo sono la stessa.
    func test_gli_ordini_della_giornata_non_cambiano_cio_su_cui_l_avversario_decide() throws {
        let davanti = Cella(riga: 3, colonna: 4), aLato = Cella(riga: 3, colonna: 5)
        let prova: [(String, (StatoCampagna) throws -> ComandoCampagna)] = [
            ("agguato", { .imboscata(gruppo: try self.id($0, davanti, .giocatore)) }),
            ("divisione", { .divisione(gruppo: try self.id($0, davanti, .giocatore), repartiStaccati: [1],
                                       a: Cella(riga: 3, colonna: 3)) }),
            ("riunione", { .riunione(gruppo: try self.id($0, davanti, .giocatore), con: try self.id($0, aLato, .giocatore)) }),
        ]
        for (nome, ordine) in prova {
            var stato = try guado([gruppo(davanti, [6, 6]), gruppo(aLato)], [gruppo(suo, [12]), gruppo(Cella(riga: 2, colonna: 4))])
            let prima = motore.vistaAvversario(stato: stato)
            XCTAssertEqual(prima.formazioniGiocatoreNote, [davanti, aLato], nome)
            _ = applica(try ordine(stato), .giocatore, &stato)
            let dopo = motore.vistaAvversario(stato: stato)
            XCTAssertEqual(dopo.formazioniGiocatoreNote, prima.formazioniGiocatoreNote, nome)
            XCTAssertEqual(dopo.presa?.armateNote, prima.presa?.armateNote, nome)
            XCTAssertEqual(dopo.stratega?.senzaProvviste, prima.stratega?.senzaProvviste, nome)
        }
    }

    /// Il giorno dopo le cose stanno come sono: il distaccamento si vede, chi si è riunito non c'è più.
    func test_all_apertura_seguente_l_avversario_vede_cio_che_gli_ordini_hanno_cambiato() throws {
        let davanti = Cella(riga: 3, colonna: 4), nuovo = Cella(riga: 3, colonna: 3)
        var stato = try guado([gruppo(davanti, [6, 6])], [gruppo(suo, [12]), gruppo(Cella(riga: 2, colonna: 4))])
        giornata([(.divisione(gruppo: try id(stato, davanti, .giocatore), repartiStaccati: [1], a: nuovo), .giocatore)], &stato)
        XCTAssertEqual(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote, [davanti, nuovo])
        _ = applica(.riunione(gruppo: try id(stato, davanti, .giocatore), con: try id(stato, nuovo, .giocatore)), .giocatore, &stato)
        XCTAssertEqual(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote, [davanti, nuovo], "oggi li sa ancora due")
        giornata([], &stato)
        XCTAssertEqual(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.count, 1)
        XCTAssertNil(stato.riunitiOggi)
    }

    // MARK: - Nascosto dalla giornata dopo, finché l'ordine si rinnova

    func test_chi_si_apposta_e_nascosto_dalla_giornata_dopo_e_finche_rinnova_l_ordine() throws {
        let davanti = Cella(riga: 3, colonna: 4)
        var stato = try guado([gruppo(davanti)], [gruppo(suo, [12]), gruppo(Cella(riga: 2, colonna: 4))])
        let g = try id(stato, davanti, .giocatore)
        func noto() -> Bool { motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.contains(davanti) }
        XCTAssertTrue(noto())
        giornata([(.imboscata(gruppo: g), .giocatore)], &stato)
        XCTAssertFalse(noto(), "dalla giornata dopo non lo vede")
        XCTAssertEqual(stato.gruppi[g]!.statoDichiarato, .inAttesaNascosto, "chi lo comanda sa che è ancora nascosto")
        XCTAssertNotNil(motore.vistaAvversario(stato: stato).stratega?.ricordate[davanti], "lo ricorda dov'era: la casella non è confermata, e non è vuota")
        giornata([(.imboscata(gruppo: g), .giocatore)], &stato)
        XCTAssertFalse(noto(), "l'ordine rinnovato lo tiene nascosto")
        _ = applica(.presidio(gruppo: g), .giocatore, &stato)
        XCTAssertFalse(noto(), "un ordine diverso non lo rivela a chi decide oggi")
        giornata([], &stato)
        XCTAssertTrue(noto(), "e lo rivela dalla giornata seguente")
        XCTAssertNil(stato.gruppi[g]!.nascostoDal)
    }

    /// Lo stesso per il giocatore: la formazione avversaria che si apposta davanti a lui sparisce dalla mappa, e
    /// il gioco lo dice; quando smette ricompare, e il gioco dice anche quello.
    func test_la_formazione_avversaria_che_si_nasconde_e_quella_che_ricompare_si_dicono() throws {
        let sua = Cella(riga: 3, colonna: 4), io = Cella(riga: 4, colonna: 4)
        var stato = try guado([gruppo(io)], [gruppo(suo, [12]), gruppo(sua)])
        let a = try id(stato, sua, .avversario)
        XCTAssertEqual(motore.conoscenza(di: sua, per: .giocatore, stato: stato), .confermato)
        let nascosta = motore.proiettaPerIlGiocatore(giornata([(.imboscata(gruppo: a), .avversario)], &stato), stato: stato)
        XCTAssertTrue(nascosta.contains(.formazioneAvversariaNascosta(casella: sua)))
        XCTAssertNotEqual(motore.conoscenza(di: sua, per: .giocatore, stato: stato), .confermato, "di giorno, mentre il giocatore ordina, non la vede")
        XCTAssertTrue(stato.registro.contains { $0.fatto == .formazioneAvversariaNascosta(casella: sua) })
        let ancora = giornata([(.imboscata(gruppo: a), .avversario)], &stato)
        XCTAssertFalse(ancora.contains(.formazioneAvversariaNascosta(casella: sua)), "si dice una volta sola")
        let ricompare = giornata([(.presidio(gruppo: a), .avversario)], &stato)
        XCTAssertTrue(ricompare.contains(.formazioneAvversariaAvvistata(casella: sua)))
        XCTAssertEqual(motore.conoscenza(di: sua, per: .giocatore, stato: stato), .confermato)
        // Chi parte da un agguato arriva come un avvistamento: dov'era, il giocatore non lo vedeva.
        giornata([(.imboscata(gruppo: a), .avversario)], &stato)
        let verso = Cella(riga: 3, colonna: 5)
        let costo = motore.costoInGiorni(da: sua, a: verso, parte: .avversario, stato: stato)
        var parte = applica(.marcia(gruppo: a, a: verso, giorni: costo), .avversario, &stato)
        while stato.gruppi[a]!.posizione == sua { parte = giornata([], &stato) }
        parte += []
        XCTAssertFalse(stato.registro.contains { if case .mossaAvversariaOsservata(let m) = $0.fatto { return m.da == sua } else { return false } })
    }

    // MARK: - Lo scatto

    /// Il caso della partita d'attesa sull'istmo (incarico 41; RDA-248): chi assedia alterna l'agguato e un ordine che lo
    /// lascia vedere. Il presidio che si è appostato vi resta, perché si ricorda chi aveva accanto: prima si rialzava
    /// ogni volta che lo perdeva di vista, e ogni giornata si sentiva l'annuncio opposto a quello di ieri.
    func test_chi_si_e_appostato_vi_resta_finche_si_ricorda_chi_aveva_accanto() throws {
        let accanto = Cella(riga: 2, colonna: 4)
        // Velko, prudente, è l'ufficiale di quella partita, ed è incline all'agguato.
        var stato = try guado([gruppo(accanto, [12, 12])], [gruppo(suo, [12])], ufficiale: "velko")
        let io = try id(stato, accanto, .giocatore), lui = try id(stato, suo, .avversario)
        func suoOrdine() throws -> ComandoCampagna {
            let vista = motore.vistaAvversario(stato: stato)
            return StrategaDiFronte().comando(per: stato.gruppi[lui]!, vista: vista, stratega: try XCTUnwrap(vista.stratega))
        }
        var detti: [EventoCampagna] = []
        for giro in 0..<6 {
            let mio: ComandoCampagna = giro.isMultiple(of: 2) ? .imboscata(gruppo: io) : .presidio(gruppo: io)
            XCTAssertEqual(try suoOrdine(), .imboscata(gruppo: lui), "giornata \(stato.giorno)")
            detti += motore.proiettaPerIlGiocatore(giornata([(mio, .giocatore), (try suoOrdine(), .avversario)], &stato), stato: stato)
        }
        XCTAssertEqual(detti.filter { $0 == .formazioneAvversariaNascosta(casella: suo) }.count, 1, "si è nascosto una volta")
        XCTAssertFalse(detti.contains(.formazioneAvversariaAvvistata(casella: suo)), "e non è più ricomparso")
        // Chi non è in agguato non vi si mette per un ricordo: conta chi vede.
        stato.gruppi[lui]!.nascostoDal = nil
        stato.gruppi[io]!.posizione = Cella(riga: 6, colonna: 5)
        XCTAssertEqual(try suoOrdine(), .presidio(gruppo: lui))
    }

    /// L'agguato coglie di sorpresa chi non poteva vederlo: chi entra in una casella dove l'altro si è appostato
    /// OGGI lo vedeva stamattina, e lo scontro è quello ordinario. Vale per le due parti.
    func test_l_agguato_scatta_soltanto_su_chi_non_poteva_vederlo() throws {
        for parte in [Parte.giocatore, .avversario] {
            for giorniPrima in [0, 1] {
                let appostato = Cella(riga: 4, colonna: 4), chiEntra = Cella(riga: 5, colonna: 4)
                let mie = parte == .giocatore ? [gruppo(appostato)] : [gruppo(chiEntra)]
                let sue = parte == .giocatore ? [gruppo(chiEntra)] : [gruppo(appostato)]
                var stato = try guado(mie, sue)
                let a = try id(stato, appostato, parte), b = try id(stato, chiEntra, parte.avversaria)
                for _ in 0..<giorniPrima { giornata([(.imboscata(gruppo: a), parte)], &stato) }
                let costo = motore.costoInGiorni(da: chiEntra, a: appostato, parte: parte.avversaria, stato: stato)
                var ordini: [(ComandoCampagna, Parte)] = [
                    (.imboscata(gruppo: a), parte), (.marcia(gruppo: b, a: appostato, giorni: costo), parte.avversaria)]
                if parte == .avversario { ordini.reverse() }
                var eventi = giornata(ordini, &stato)
                while stato.battaglieInSospeso.isEmpty { eventi = giornata([(.imboscata(gruppo: a), parte)], &stato) }
                let sorpresa = giorniPrima > 0 || costo > 1
                XCTAssertEqual(stato.battaglieInSospeso.first?.daImboscata, sorpresa, "\(parte) \(giorniPrima) \(costo) \(eventi)")
            }
        }
    }

    /// Gli esploratori scoprono chi è nascosto, e la scoperta dura finché resta lì.
    func test_gli_esploratori_scoprono_l_agguato_e_la_scoperta_resta() throws {
        let sua = Cella(riga: 4, colonna: 4), io = Cella(riga: 5, colonna: 4)
        var stato = try guado([gruppo(io, categoria: "ricognizione"), gruppo(mio)], [gruppo(suo, [12]), gruppo(sua)])
        let a = try id(stato, sua, .avversario), e = try id(stato, io, .giocatore)
        giornata([(.imboscata(gruppo: a), .avversario)], &stato)
        XCTAssertNotEqual(motore.conoscenza(di: sua, per: .giocatore, stato: stato), .confermato)
        let esplora = applica(.esplorazione(gruppo: e), .giocatore, &stato)
        XCTAssertTrue(esplora.contains(.imboscataScoperta(parte: .giocatore, casella: sua)))
        XCTAssertEqual(motore.conoscenza(di: sua, per: .giocatore, stato: stato), .confermato)
        giornata([(.imboscata(gruppo: a), .avversario)], &stato)
        XCTAssertEqual(motore.conoscenza(di: sua, per: .giocatore, stato: stato), .confermato, "scoperto, resta scoperto")
        giornata([(.presidio(gruppo: a), .avversario)], &stato)
        XCTAssertNil(stato.imboscateScoperte[.giocatore])
    }

    // MARK: - Le campagne nate prima

    /// Una campagna della quarta edizione prosegue com'era: l'agguato nasconde da subito e si perde ogni mattina.
    func test_una_campagna_nata_prima_prosegue_con_l_agguato_di_allora() throws {
        let davanti = Cella(riga: 3, colonna: 4)
        var stato = try guado([gruppo(davanti, [6, 6])], [gruppo(suo, [12]), gruppo(Cella(riga: 2, colonna: 4))], edizione: 4)
        let g = try id(stato, davanti, .giocatore)
        _ = applica(.imboscata(gruppo: g), .giocatore, &stato)
        XCTAssertTrue(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.isEmpty)
        XCTAssertNil(stato.gruppi[g]!.nascostoDal)
        giornata([], &stato)
        XCTAssertEqual(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote, [davanti])
    }
}
