import XCTest
@testable import Motore
import Dati
import Contenuti

/// LA FORTEZZA E IL SUO ASSEDIO (01 §5.14.3, §8 bis; incarico 42; RDA-250, RDA-251): la guarnigione che combatte dentro le
/// mura, la presa, il blocco, la sortita, ciò che la fortezza dà a chi la possiede.
final class FortezzaTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    private let suo = Cella(riga: 1, colonna: 4), mio = Cella(riga: 8, colonna: 5), rocca = Cella(riga: 5, colonna: 5)
    private let accanto = Cella(riga: 6, colonna: 5)

    private func gruppo(_ c: Cella, _ atomi: [Int] = [6], categoria: String = "armato") -> ScenarioCampagna.GruppoIniziale {
        .init(riga: c.riga, colonna: c.colonna,
              composizione: atomi.map { .init(archetipo: "fanteria_leggera", atomi: $0) },
              categoria: categoria, competenza: categoria == "ricognizione" ? 50 : nil)
    }

    private func guado(_ giocatore: [ScenarioCampagna.GruppoIniziale], _ avversario: [ScenarioCampagna.GruppoIniziale],
                       ufficiale: IdentificatoreDati = "ardan", di parte: Parte = .avversario, atomi: Int? = 6,
                       edizione: Int = RegoleDiCampagna.edizioneCorrente) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione,
                                                                ufficiale: ufficiale),
                                       fortezze: [Fortezza(riga: rocca.riga, colonna: rocca.colonna, parte: parte,
                                                           guarnigione: atomi.map { [Reparto(archetipo: "fanteria_leggera", atomi: $0)] },
                                                           giornatePerLaPresa: 1)]),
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

    /// Il gruppo entra nella fortezza, e la battaglia nasce alla chiusura in cui vi arriva.
    private func assalta(_ g: IdGruppo, _ stato: inout StatoCampagna, di parte: Parte = .giocatore) throws -> BattagliaInSospeso {
        let da = try XCTUnwrap(stato.gruppi[g]).posizione
        let costo = motore.costoInGiorni(da: da, a: rocca, parte: parte, stato: stato)
        giornata([(.marcia(gruppo: g, a: rocca, giorni: costo), parte)], &stato)
        while stato.battaglieInSospeso.isEmpty, stato.gruppi[g]?.posizione != rocca { giornata([], &stato) }
        return try XCTUnwrap(stato.battaglieInSospeso.first, "nessuna battaglia")
    }

    /// L'esito: vince una parte, e a ciascuna restano quegli uomini (nessuno: annientato).
    private func conclude(_ b: BattagliaInSospeso, vince: Parte, restano: [Parte: Int], _ stato: inout StatoCampagna) -> [EventoCampagna] {
        func uomini(_ p: Parte) -> [Reparto] { (restano[p] ?? 0) > 0 ? [Reparto(archetipo: "fanteria_leggera", atomi: restano[p]!)] : [] }
        func dove(_ p: Parte) -> Cella? {
            if uomini(p).isEmpty { return nil }
            return p == vince ? b.casella : PonteCampagnaBattaglia.caselleDiRipiegamento(per: p, da: b.casella, stato: stato).first ?? b.casella
        }
        return motore.applicaEsitoInCampagna(EsitoInCampagna(
            identificatore: b.identificatore, casella: b.casella, sconfitto: vince.avversaria, modo: .annientamento,
            gruppoGiocatore: b.gruppoGiocatore, gruppoAvversario: b.gruppoAvversario,
            composizioneGiocatore: uomini(.giocatore), composizioneAvversario: uomini(.avversario),
            posizioneGiocatore: dove(.giocatore), posizioneAvversario: dove(.avversario)), in: &stato)
    }

    private func fatti(_ eventi: [EventoCampagna]) -> [FattoDellaFortezza.Che] {
        eventi.compactMap { if case .fortezza(let f) = $0 { return f.che } else { return nil } }
    }

    // MARK: - L'assalto

    /// La guarnigione non è un gruppo finché nessuno entra; chi entra la trova dentro le mura; se la batte tiene la
    /// fortezza e la prende dopo la sua giornata; e la campagna non finisce, perché resta il quartier generale.
    func test_chi_entra_combatte_la_guarnigione_dietro_le_mura_e_poi_prende_la_fortezza() throws {
        var stato = try guado([gruppo(accanto, [18])], [gruppo(suo, [12])])
        XCTAssertEqual(stato.gruppi.count, 2, "la guarnigione non è un gruppo")
        XCTAssertTrue(stato.haLaGuarnigione(try XCTUnwrap(stato.fortezza(su: rocca))))
        let io = try id(stato, accanto, .giocatore)
        let b = try assalta(io, &stato)
        XCTAssertEqual(b.casella, rocca)
        XCTAssertEqual(b.primoOccupante, .avversario, "chi vi stava agisce per primo")
        XCTAssertEqual(b.riparoAvversario, .mura)
        XCTAssertNil(b.riparoGiocatore)
        let guarnigione = try XCTUnwrap(stato.gruppi[b.gruppoAvversario])
        XCTAssertEqual(guarnigione.dellaFortezza, rocca)
        XCTAssertEqual(guarnigione.atomiTotali, 6)
        var eventi = conclude(b, vince: .giocatore, restano: [.giocatore: 12], &stato)
        XCTAssertNil(stato.conclusione, "resta il quartier generale")
        XCTAssertEqual(stato.gruppi(di: .avversario).count, 1, "la guarnigione non c'è più")
        XCTAssertFalse(stato.haLaGuarnigione(stato.fortezza(su: rocca)!))
        for _ in 0..<2 where !stato.ePresa(stato.fortezza(su: rocca)!) { eventi += giornata([], &stato) }
        XCTAssertTrue(fatti(eventi).contains(.occupata(mancano: 1)))
        XCTAssertTrue(fatti(eventi).contains(.presa))
        XCTAssertTrue(stato.ePresa(stato.fortezza(su: rocca)!))
        XCTAssertNil(stato.conclusione)
        XCTAssertTrue(stato.fortezzeInFunzione(di: .avversario).isEmpty, "presa, non serve più a nessuno (01 §5.14.3.4)")
        XCTAssertTrue(stato.registro.contains { if case .fortezza(let f) = $0.fatto { return f.che == .presa } else { return false } })
    }

    /// Chi perde l'assalto ripiega, e la guarnigione torna dentro con chi le resta: il prossimo trova quelli.
    func test_la_guarnigione_che_respinge_l_assalto_resta_con_chi_le_e_rimasto() throws {
        var stato = try guado([gruppo(accanto, [18]), gruppo(mio, [6])], [gruppo(suo, [12])])
        let io = try id(stato, accanto, .giocatore)
        let b = try assalta(io, &stato)
        _ = conclude(b, vince: .avversario, restano: [.giocatore: 6, .avversario: 3], &stato)
        XCTAssertNil(stato.gruppi[b.gruppoAvversario], "torna a essere la guarnigione")
        XCTAssertEqual(stato.fortezza(su: rocca)?.guarnigione?.reduce(0) { $0 + $1.atomi }, 3)
        XCTAssertNotEqual(stato.gruppi[io]?.posizione, rocca)
    }

    /// Un gruppo nella propria fortezza la difende lui, dietro le stesse mura; se la perde, la guarnigione cade con lui.
    func test_un_gruppo_dentro_combatte_dietro_le_mura_al_posto_della_guarnigione() throws {
        var stato = try guado([gruppo(rocca, [12])], [gruppo(Cella(riga: 4, colonna: 5), [18]), gruppo(suo, [6])], di: .giocatore)
        let lui = try id(stato, Cella(riga: 4, colonna: 5), .avversario), io = try id(stato, rocca, .giocatore)
        let b = try assalta(lui, &stato, di: .avversario)
        XCTAssertEqual(b.gruppoGiocatore, io)
        XCTAssertEqual(b.riparoGiocatore, .mura)
        _ = conclude(b, vince: .avversario, restano: [.giocatore: 6, .avversario: 6], &stato)
        XCTAssertFalse(stato.haLaGuarnigione(stato.fortezza(su: rocca)!))
        XCTAssertNotNil(stato.gruppi[io], "ripiega come chiunque")
    }

    /// Chi non è armato non entra fra le mura di chi le difende, e nessuno vi stacca un distaccamento: si entra marciando.
    func test_nella_fortezza_nemica_si_entra_soltanto_marciando_armati() throws {
        let stato = try guado([gruppo(accanto, [6, 6]), gruppo(Cella(riga: 5, colonna: 6), categoria: "ricognizione")], [gruppo(suo)])
        let io = try id(stato, accanto, .giocatore), esploratori = try id(stato, Cella(riga: 5, colonna: 6), .giocatore)
        let costo = motore.costoInGiorni(da: Cella(riga: 5, colonna: 6), a: rocca, parte: .giocatore, stato: stato)
        XCTAssertEqual(motore.valida(.marcia(gruppo: esploratori, a: rocca, giorni: costo), parte: .giocatore, stato: stato).motivo, .fortezzaChiusa)
        XCTAssertEqual(motore.valida(.divisione(gruppo: io, repartiStaccati: [0], a: rocca), parte: .giocatore, stato: stato).motivo, .fortezzaChiusa)
        var senza = stato
        senza.fortezze![0].guarnigione = nil
        XCTAssertNil(motore.valida(.marcia(gruppo: esploratori, a: rocca, giorni: costo), parte: .giocatore, stato: senza).motivo)
    }

    /// Chi ha ancora una guarnigione non è annientato: il fronte continua (01 §5.14.3.3).
    func test_chi_ha_ancora_la_guarnigione_non_e_annientato() throws {
        for atomi in [6, nil] {
            var stato = try guado([gruppo(mio, [18])], [gruppo(Cella(riga: 7, colonna: 5), [6])], atomi: atomi)
            let lui = try id(stato, Cella(riga: 7, colonna: 5), .avversario)
            let costo = motore.costoInGiorni(da: Cella(riga: 7, colonna: 5), a: mio, parte: .avversario, stato: stato)
            giornata([(.marcia(gruppo: lui, a: mio, giorni: costo), .avversario)], &stato)
            while stato.battaglieInSospeso.isEmpty { giornata([], &stato) }
            _ = conclude(stato.battaglieInSospeso[0], vince: .giocatore, restano: [.giocatore: 12], &stato)
            XCTAssertEqual(stato.conclusione?.modo, atomi == nil ? .annientamento : nil)
        }
    }

    // MARK: - Il blocco e la sortita

    /// Chi le sta accanto la blocca: lo si dice una volta; la vigilia si annuncia la sortita; alla soglia dell'ufficiale la
    /// guarnigione esce contro il meno numeroso, fuori dalle mura.
    func test_la_guarnigione_bloccata_esce_alla_soglia_dell_ufficiale_e_combatte_allo_scoperto() throws {
        let ufficiale = "ardan", fama = try XCTUnwrap(valoriCampagna.stratega).fama(per: try XCTUnwrap(valori.ufficiali[IdentificatoreDati(ufficiale)]).propensioneAttacco)
        let soglia = try XCTUnwrap(valoriCampagna.fortezza?.sogliaDellaSortita(fama))
        let altrove = Cella(riga: 5, colonna: 6)
        var stato = try guado([gruppo(accanto, [18]), gruppo(altrove, [12])], [gruppo(suo, [12])], ufficiale: IdentificatoreDati(ufficiale))
        let minore = try id(stato, altrove, .giocatore)
        var detti: [(Int, FattoDellaFortezza.Che)] = []
        var termini: [MotoreCampagna.ImminenzaDellaSortita] = []
        for giro in 1...soglia {
            detti += fatti(giornata([], &stato)).map { (giro, $0) }
            if let t = motore.imminenzaDellaSortita(stato.fortezza(su: rocca)!, stato: stato), termini.last != t { termini.append(t) }
        }
        XCTAssertEqual(detti.filter { $0.1 == .bloccata }.map(\.0), [1])
        XCTAssertEqual(detti.filter { $0.1 == .sortitaImminente }.map(\.0), [soglia - 1])
        XCTAssertEqual(detti.filter { $0.1 == .sortita(contro: altrove) }.map(\.0), [soglia])
        XCTAssertEqual(termini, [.lontana, .vicina, .imminente].suffix(termini.count))
        let b = try XCTUnwrap(stato.battaglieInSospeso.first)
        XCTAssertEqual(b.casella, altrove)
        XCTAssertEqual(b.gruppoGiocatore, minore)
        XCTAssertNil(b.riparoAvversario, "fuori dalle mura")
        XCTAssertEqual(b.stanchezzaAvversario, soglia >= valoriCampagna.fortezza!.bloccoAlMalus ? 1 : nil)
        // Vinta la sortita rientra, e il blocco ricomincia da capo; perduta, la fortezza resta vuota.
        var vinta = stato
        _ = conclude(b, vince: .avversario, restano: [.avversario: 3], &vinta)
        XCTAssertEqual(vinta.fortezza(su: rocca)?.guarnigione?.first?.atomi, 3)
        XCTAssertTrue((vinta.fortezza(su: rocca)?.blocco ?? 0) <= 1)
        _ = conclude(b, vince: .giocatore, restano: [.giocatore: 9], &stato)
        XCTAssertFalse(stato.haLaGuarnigione(stato.fortezza(su: rocca)!))
    }

    /// La guarnigione del giocatore resiste e non esce da sé: decide lui chi mandare (RDA-251). Chi toglie il blocco lo azzera.
    func test_la_guarnigione_del_giocatore_non_esce_da_se_e_il_blocco_tolto_si_azzera() throws {
        let davanti = Cella(riga: 4, colonna: 5)
        var stato = try guado([gruppo(mio)], [gruppo(davanti, [12])], di: .giocatore)
        var detti: [FattoDellaFortezza.Che] = []
        for _ in 0..<12 { detti += fatti(giornata([], &stato)) }
        XCTAssertEqual(detti, [.bloccata])
        XCTAssertEqual(stato.fortezza(su: rocca)?.blocco, 12)
        stato.gruppi[try id(stato, davanti, .avversario)]!.posizione = Cella(riga: 3, colonna: 5)
        giornata([], &stato)
        XCTAssertNil(stato.fortezza(su: rocca)?.blocco)
    }

    // MARK: - Ciò che dà a chi la possiede

    /// Rifornisce chi le sta attorno finché nessuno la blocca, e chi vi è dentro sempre (01 §5.2.2.7, §5.14.3.6).
    func test_la_fortezza_rifornisce_attorno_finche_non_e_bloccata_e_dentro_sempre() throws {
        let attorno = Cella(riga: 4, colonna: 6)
        var stato = try guado([gruppo(attorno), gruppo(rocca)], [gruppo(suo)], di: .giocatore)
        let fuori = try id(stato, attorno, .giocatore), dentro = try id(stato, rocca, .giocatore)
        XCTAssertTrue(motore.rifornitoDallaFortezza(stato.gruppi[fuori]!, stato: stato))
        XCTAssertFalse(motore.oltreLaCatena(stato.gruppi[fuori]!, stato: stato))
        stato.gruppi[try id(stato, suo, .avversario)]!.posizione = Cella(riga: 4, colonna: 5)
        XCTAssertFalse(motore.rifornitoDallaFortezza(stato.gruppi[fuori]!, stato: stato))
        XCTAssertTrue(motore.rifornitoDallaFortezza(stato.gruppi[dentro]!, stato: stato))
        stato.quartieriGeneraliPresi = [rocca]
        XCTAssertFalse(motore.rifornitoDallaFortezza(stato.gruppi[dentro]!, stato: stato))
    }

    /// Dalla fortezza si vede tutta la mappa tranne le due righe del nemico, e chi sta lì sotto non si nasconde (01 §5.14.5).
    func test_dalla_fortezza_si_vede_la_mappa_e_nessuno_vi_si_nasconde_sotto() throws {
        let lontano = Cella(riga: 3, colonna: 1)
        var stato = try guado([gruppo(mio)], [gruppo(suo), gruppo(lontano)], di: .giocatore)
        XCTAssertTrue(motore.osservata(lontano, da: .giocatore, stato: stato))
        XCTAssertFalse(motore.osservata(Cella(riga: 2, colonna: 1), da: .giocatore, stato: stato))
        XCTAssertFalse(motore.osservata(mio, da: .avversario, stato: stato), "è soltanto di chi la possiede")
        XCTAssertEqual(motore.caselleOsservate(da: .giocatore, stato: stato).filter { $0.riga <= 2 }, [])
        let lui = try id(stato, lontano, .avversario)
        giornata([(.imboscata(gruppo: lui), .avversario)], &stato)
        giornata([(.imboscata(gruppo: lui), .avversario)], &stato)
        XCTAssertFalse(motore.eNascosto(stato.gruppi[lui]!, stato: stato))
        XCTAssertEqual(motore.conoscenza(di: lontano, per: .giocatore, stato: stato), .confermato)
        XCTAssertFalse(stato.registro.contains { $0.fatto == .formazioneAvversariaNascosta(casella: lontano) })
        stato.quartieriGeneraliPresi = [rocca]
        XCTAssertTrue(motore.eNascosto(stato.gruppi[lui]!, stato: stato), "perduta la fortezza, torna nascosto")
    }

    /// Chi arriva dalla patria entra nella fortezza (01 §5.14.3), se è libera e non bloccata; altrimenti al quartier generale.
    func test_chi_arriva_dalla_patria_entra_nella_fortezza() throws {
        var stato = try guado([gruppo(Cella(riga: 7, colonna: 5))], [gruppo(suo)], di: .giocatore)
        XCTAssertEqual(MotoreCampagna.casellaDiArrivo(stato), rocca)
        stato.gruppi[try id(stato, suo, .avversario)]!.posizione = Cella(riga: 4, colonna: 5)
        XCTAssertEqual(MotoreCampagna.casellaDiArrivo(stato), mio, "bloccata")
        XCTAssertEqual(MotoreCampagna.casellaDiArrivo(try guado([gruppo(Cella(riga: 7, colonna: 5))], [gruppo(suo)])), mio, "è dell'altro")
    }

    // MARK: - L'avversario

    /// Chi attacca va prima alla fortezza del giocatore, e poi al quartier generale.
    func test_l_offensiva_avversaria_punta_prima_alla_fortezza() throws {
        var stato = try guado([gruppo(mio)], [gruppo(suo, [12])], di: .giocatore)
        XCTAssertEqual(motore.vistaAvversario(stato: stato).obiettivo, rocca)
        XCTAssertEqual(motore.vistaAvversario(stato: stato).fortezze?.presidiata, true)
        stato.quartieriGeneraliPresi = [rocca]
        XCTAssertEqual(motore.vistaAvversario(stato: stato).obiettivo, mio)
    }

    /// Chi non presidia il quartier generale torna alla propria fortezza occupata, se arriva prima della presa; chi lo
    /// presidia resta. Con la guarnigione ancora viva, o con la fortezza già presa, non c'è nulla da riprendere.
    func test_l_avversario_riprende_la_sua_fortezza_occupata() throws {
        let vicino = Cella(riga: 4, colonna: 5)
        var stato = try guado([gruppo(accanto, [6])], [gruppo(suo, [12]), gruppo(vicino, [18])], atomi: nil)
        let io = try id(stato, accanto, .giocatore), loro = try id(stato, vicino, .avversario), presidio = try id(stato, suo, .avversario)
        XCTAssertNil(motore.vistaAvversario(stato: stato).fortezze?.propriaOccupata)
        _ = applica(.marcia(gruppo: io, a: rocca, giorni: motore.costoInGiorni(da: accanto, a: rocca, parte: .giocatore, stato: stato)), .giocatore, &stato)
        while stato.gruppi[io]?.posizione != rocca { giornata([], &stato) }
        XCTAssertEqual(motore.vistaAvversario(stato: stato).fortezze?.propriaOccupata?.casella, rocca)
        let vista = motore.vistaAvversario(stato: stato), ufficiale = try XCTUnwrap(vista.stratega), stratega = StrategaDiFronte()
        guard case .marcia(_, let meta, _) = stratega.comando(per: stato.gruppi[loro]!, vista: vista, stratega: ufficiale) else {
            return XCTFail("chi è accanto non torna alla fortezza")
        }
        XCTAssertEqual(meta, rocca)
        XCTAssertEqual(stratega.compito(per: stato.gruppi[loro]!, vista: vista, stratega: ufficiale), .soccorso)
        XCTAssertEqual(stratega.compito(per: stato.gruppi[presidio]!, vista: vista, stratega: ufficiale), .presidio)
    }

    /// Un fronte nato prima della sesta edizione non ha nulla di tutto questo, nemmeno con una fortezza nello scenario.
    func test_prima_della_sesta_edizione_la_fortezza_e_soltanto_un_secondo_quartier_generale() throws {
        let stato = try guado([gruppo(accanto)], [gruppo(suo)], edizione: 5)
        XCTAssertFalse(stato.haLaGuarnigione(stato.fortezza(su: rocca)!))
        XCTAssertTrue(stato.fortezzeInFunzione(di: .avversario).isEmpty)
        XCTAssertNil(motore.vistaAvversario(stato: stato).fortezze)
    }

    /// Le fortezze entrano nell'impronta e si ricodificano com'erano; quella senza guarnigione conserva la forma di prima.
    func test_la_fortezza_si_codifica_e_ha_la_sua_impronta() throws {
        let stato = try guado([gruppo(mio)], [gruppo(suo)])
        let riletto = try JSONDecoder().decode(StatoCampagna.self, from: JSONEncoder().encode(stato))
        XCTAssertEqual(riletto.impronta(), stato.impronta())
        var altro = stato
        altro.fortezze![0].blocco = 2
        XCTAssertNotEqual(altro.impronta(), stato.impronta())
        XCTAssertEqual(String(decoding: try JSONEncoder().encode(Fortezza(riga: 1, colonna: 2, parte: .giocatore)), as: UTF8.self).filter { $0 == ":" }.count, 3)
    }
}
