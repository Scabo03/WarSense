import XCTest
import Dati
import Motore
import Segnali
import Sessione
@testable import WarSense

/// IL RIORDINO DEGLI ASSETTI ATTRAVERSO L'INTERFACCIA (01 §4.8, §5.6.8.1; 02 §10.3.1; incarico 33): il pannello
/// della casella lo offre, la schermata di ridistribuzione lo raccoglie riga per riga, la conferma lo esegue e
/// il fuoco torna sulla casella del gruppo. Ospitate nell'applicazione vera, sulla campagna di prova media —
/// quella col gruppo di ventiquattro fanti pesanti e dodici cavalieri.
@MainActor
final class RiordinoInterfacciaTest: XCTestCase {

    private func mappaAperta(taglia: PartitaCampagna.Taglia = .media) async throws
        -> (SchermataMappaCampagna, UIWindow, Ambiente) {
        let ambiente = try Ambiente()
        let partita = try await PartitaCampagna(nuova: ambiente, taglia: taglia)
        let schermata = SchermataMappaCampagna(partita: partita)
        let finestra = UIWindow(frame: UIScreen.main.bounds)
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        for _ in 0..<200 where schermata.elementiPerProva.isEmpty {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        try await Task.sleep(nanoseconds: 200_000_000)
        finestra.layoutIfNeeded()
        addTeardownBlock { @MainActor in
            schermata.presentedViewController?.dismiss(animated: false)
            finestra.isHidden = true
            finestra.rootViewController = nil
        }
        return (schermata, finestra, ambiente)
    }

    /// Il gruppo pesante: ventiquattro fanti pesanti e dodici cavalieri.
    private func gruppoPesante(_ stato: StatoCampagna) throws -> Gruppo {
        try XCTUnwrap(stato.gruppi(di: .giocatore).first { gruppo in
            gruppo.composizione.contains { $0.archetipo == "fanteria_pesante" && $0.atomi == 24 }
        }, "la campagna media ha il gruppo pesante")
    }

    /// Apre il pannello della casella del gruppo e, dalla voce «Riordina gli assetti», la schermata.
    private func apriIlRiordino(_ schermata: SchermataMappaCampagna, _ gruppo: Gruppo, _ testi: Testi) async throws -> SchermataRiordino {
        XCTAssertTrue(schermata.attiva(gruppo.posizione), "la casella di un proprio gruppo si attiva")
        try await Task.sleep(nanoseconds: 100_000_000)
        let voce = try XCTUnwrap(schermata.vociPannelloPerProva.first { $0.titolo == testi.frase("pannello.riordina").testo },
                                 "il pannello offre il riordino: \(schermata.vociPannelloPerProva.map(\.titolo))")
        Fuoco.azzeraRegistro()
        voce.esegui()
        for _ in 0..<400 where !(schermata.presentedViewController is SchermataRiordino) || Fuoco.registro.isEmpty {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        let riordino = try XCTUnwrap(schermata.presentedViewController as? SchermataRiordino)
        riordino.loadViewIfNeeded()
        return riordino
    }

    // MARK: - Il pannello (02 §9.5)

    func test_02_9_5_il_pannello_offre_il_riordino_a_chi_ha_una_scelta_da_fare_e_non_a_chi_ha_agito() async throws {
        let (schermata, _, ambiente) = try await mappaAperta()
        let stato = try XCTUnwrap(schermata.statoPerProva)
        let testi = ambiente.testi
        let riordina = testi.frase("pannello.riordina").testo
        let pesante = try gruppoPesante(stato)
        XCTAssertTrue(schermata.attiva(pesante.posizione))
        try await Task.sleep(nanoseconds: 100_000_000)
        let titoli = schermata.vociPannelloPerProva.map(\.titolo)
        XCTAssertTrue(titoli.contains(riordina), "\(titoli)")
        // Dopo la divisione e prima della riunione, nell'ordine fisso del pannello.
        if let dividi = titoli.firstIndex(of: testi.frase("pannello.dividi").testo) {
            XCTAssertEqual(titoli.firstIndex(of: riordina), dividi + 1)
        }
        schermata.presentedViewController?.dismiss(animated: false)
        try await Task.sleep(nanoseconds: 100_000_000)
        // Chi ha già agito non lo vede offerto.
        await schermata.eseguiPerProva(.presidio(gruppo: pesante.id))
        try await Task.sleep(nanoseconds: 200_000_000)
        XCTAssertTrue(schermata.attiva(pesante.posizione))
        try await Task.sleep(nanoseconds: 100_000_000)
        XCTAssertFalse(schermata.vociPannelloPerProva.map(\.titolo).contains(riordina))
    }

    // MARK: - La schermata (02 §10.3.1)

    func test_02_10_3_1_la_schermata_ha_un_intestazione_per_reparto_una_riga_per_taglia_e_una_di_stato() async throws {
        let (schermata, _, ambiente) = try await mappaAperta()
        let testi = ambiente.testi
        let pesante = try gruppoPesante(try XCTUnwrap(schermata.statoPerProva))
        let riordino = try await apriIlRiordino(schermata, pesante, testi)
        // Il fuoco d'apertura è sul titolo (02 §5.7).
        XCTAssertEqual(Fuoco.registro.last, .schermataAperta)
        XCTAssertTrue(Fuoco.ultimoBersaglio === riordino.titoloPerProva)
        XCTAssertEqual((riordino.titoloPerProva as? UILabel)?.text,
                       testi.frase("riordino.titolo", soggetto: testi.soggetto(.gruppo, pesante.nome)).testo)
        XCTAssertEqual((riordino.titoloPerProva as? UILabel)?.accessibilityTraits.contains(.header), true)
        // Due reparti: i fanti pesanti e i cavalieri, ciascuno con la propria intestazione.
        let traduttore = TraduttoreEventiRegno(testi: testi)
        XCTAssertEqual(riordino.intestazioniReparto.map(\.text), pesante.composizione.map { traduttore.reparto($0) })
        XCTAssertTrue(riordino.intestazioniReparto.allSatisfy { $0.accessibilityTraits.contains(.header) },
                      "il rotore delle intestazioni porta da un reparto all'altro")
        // Le taglie fra cui si sceglie, dalla più grande: sedici, dodici e otto per i fanti; nove e sei per
        // i cavalieri. La minima non è una riga: vi si raggruppa da sé ciò che non si sceglie.
        XCTAssertEqual(riordino.righeTaglia.map { $0.accessibilityLabel ?? "" }, [
            testi.frase("riordino.taglia", 16, 0).testo, testi.frase("riordino.taglia", 12, 0).testo,
            testi.frase("riordino.taglia", 8, 0).testo,
            testi.frase("riordino.taglia", 9, 0).testo, testi.frase("riordino.taglia", 6, 0).testo])
        XCTAssertEqual(riordino.righeTaglia.first?.accessibilityLabel, "Sciami da 16 atomi: nessuno")
        XCTAssertTrue(riordino.righeTaglia.allSatisfy { $0.accessibilityHint == testi.frase("riordino.suggerimento_taglia").testo })
        // Le righe di stato: il gruppo non ha mai riordinato, e tutto è nella taglia minima.
        XCTAssertEqual(riordino.righeDiStato.map(\.text), [
            testi.frase("riordino.resto", 6, 4, 0).testo, testi.frase("riordino.resto", 4, 3, 0).testo])
        XCTAssertEqual(riordino.righeDiStato.first?.text, "Il resto: 6 sciami da 4 atomi. Nessun atomo resta fuori")
        for testo in riordino.righeTaglia.compactMap(\.accessibilityLabel) + riordino.righeDiStato.compactMap(\.text) {
            XCTAssertFalse(testo.contains(Testi.segnaposto), testo)
        }
    }

    func test_02_10_3_1_attivare_la_riga_di_una_taglia_ne_cambia_il_numero_e_la_riga_di_stato_lo_segue() async throws {
        let (schermata, _, ambiente) = try await mappaAperta()
        let testi = ambiente.testi
        let pesante = try gruppoPesante(try XCTUnwrap(schermata.statoPerProva))
        let riordino = try await apriIlRiordino(schermata, pesante, testi)
        let daDodici = riordino.righeTaglia[1], daSedici = riordino.righeTaglia[0], daOtto = riordino.righeTaglia[2]
        ambiente.segnali.azzeraAnnunciPronunciati()
        Fuoco.azzeraRegistro()

        daDodici.sendActions(for: .touchUpInside)
        XCTAssertEqual(daDodici.accessibilityLabel, "Sciami da 12 atomi: 1")
        XCTAssertEqual(riordino.righeDiStato[0].text, "Il resto: 3 sciami da 4 atomi. Nessun atomo resta fuori")
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.last?.testo, riordino.righeDiStato[0].text,
                       "la riga di stato si annuncia: chi ascolta sa che cosa la scelta ha lasciato")
        daDodici.sendActions(for: .touchUpInside)
        XCTAssertEqual(daDodici.accessibilityLabel, "Sciami da 12 atomi: 2")
        XCTAssertEqual(riordino.righeDiStato[0].text, "Il resto: nessuno sciame da 4 atomi. Nessun atomo resta fuori")
        // Un terzo non ci sta: si riparte da nessuno.
        daDodici.sendActions(for: .touchUpInside)
        XCTAssertEqual(daDodici.accessibilityLabel, "Sciami da 12 atomi: nessuno")
        XCTAssertEqual(riordino.righeDiStato[0].text, "Il resto: 6 sciami da 4 atomi. Nessun atomo resta fuori")
        // Uno da sedici e uno da otto: non resta nulla per la taglia minima, e un altro da otto non ci sta.
        daSedici.sendActions(for: .touchUpInside)
        daOtto.sendActions(for: .touchUpInside)
        XCTAssertEqual(daSedici.accessibilityLabel, "Sciami da 16 atomi: 1")
        XCTAssertEqual(daOtto.accessibilityLabel, "Sciami da 8 atomi: 1")
        XCTAssertEqual(riordino.righeDiStato[0].text, "Il resto: nessuno sciame da 4 atomi. Nessun atomo resta fuori")
        daOtto.sendActions(for: .touchUpInside)
        XCTAssertEqual(daOtto.accessibilityLabel, "Sciami da 8 atomi: nessuno")
        XCTAssertEqual(riordino.righeDiStato[0].text, "Il resto: 2 sciami da 4 atomi. Nessun atomo resta fuori")
        // I cavalieri non sono stati toccati, e il fuoco non si è mai mosso (00 §11.3).
        XCTAssertEqual(riordino.righeDiStato[1].text, "Il resto: 4 sciami da 3 atomi. Nessun atomo resta fuori")
        XCTAssertTrue(Fuoco.registro.isEmpty, "una scelta non sposta il fuoco")
    }

    func test_02_10_3_1_la_conferma_senza_cambiamenti_lo_dichiara_e_non_spende_la_giornata() async throws {
        let (schermata, _, ambiente) = try await mappaAperta()
        let testi = ambiente.testi
        let pesante = try gruppoPesante(try XCTUnwrap(schermata.statoPerProva))
        let riordino = try await apriIlRiordino(schermata, pesante, testi)
        ambiente.segnali.azzeraAnnunciPronunciati()
        riordino.rigaConferma?.sendActions(for: .touchUpInside)
        try await Task.sleep(nanoseconds: 200_000_000)
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo), [testi.frase("riordino.nessun_cambiamento").testo])
        XCTAssertTrue(schermata.presentedViewController is SchermataRiordino, "la schermata resta aperta")
        XCTAssertEqual(schermata.statoPerProva?.gruppi[pesante.id]?.azioneSpesa, false)
    }

    func test_01_5_6_8_1_la_conferma_riordina_il_gruppo_spende_la_giornata_e_riporta_il_fuoco_sulla_casella() async throws {
        let (schermata, _, ambiente) = try await mappaAperta()
        let testi = ambiente.testi
        let pesante = try gruppoPesante(try XCTUnwrap(schermata.statoPerProva))
        let riordino = try await apriIlRiordino(schermata, pesante, testi)
        // Due sciami da dodici fanti, due da sei cavalieri.
        riordino.righeTaglia[1].sendActions(for: .touchUpInside)
        riordino.righeTaglia[1].sendActions(for: .touchUpInside)
        riordino.righeTaglia[4].sendActions(for: .touchUpInside)
        riordino.righeTaglia[4].sendActions(for: .touchUpInside)
        XCTAssertEqual(riordino.righeDiStato[1].text, "Il resto: nessuno sciame da 3 atomi. Nessun atomo resta fuori")
        ambiente.segnali.azzeraAnnunciPronunciati()
        Fuoco.azzeraRegistro()
        riordino.rigaConferma?.sendActions(for: .touchUpInside)
        for _ in 0..<200 where schermata.statoPerProva?.gruppi[pesante.id]?.azioneSpesa != true {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        try await Task.sleep(nanoseconds: 200_000_000)
        let gruppo = try XCTUnwrap(schermata.statoPerProva?.gruppi[pesante.id])
        XCTAssertEqual(gruppo.composizione.map(\.ripartizione), [[12, 12], [6, 6]])
        XCTAssertEqual(gruppo.atomiTotali, pesante.atomiTotali)
        XCTAssertTrue(gruppo.azioneSpesa, "il riordino spende la giornata")
        XCTAssertNil(schermata.presentedViewController, "la schermata si è congedata")
        // Il fuoco torna sulla casella del gruppo, e l'annuncio dice ciò che il riordino ha dato.
        XCTAssertEqual(Fuoco.registro.first, .schermataChiusa)
        XCTAssertTrue(Fuoco.ultimoBersaglio === schermata.elementiPerProva[pesante.posizione])
        let atteso = testi.frase("campagna.assetti_riordinati", soggetto: testi.soggetto(.gruppo, pesante.nome),
                                 verbosita: .normale, 4, 0).testo
        XCTAssertFalse(atteso.contains(Testi.segnaposto))
        XCTAssertTrue(atteso.hasSuffix("riordina gli assetti: 4 sciami, nessun atomo fuori"), atteso)
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.map(\.testo).contains(atteso),
                      "\(ambiente.segnali.annunciPronunciati.map(\.testo))")
    }

    func test_02_5_1_annullare_il_riordino_non_cambia_nulla_e_riporta_il_fuoco_sulla_casella() async throws {
        let (schermata, _, ambiente) = try await mappaAperta()
        let testi = ambiente.testi
        let pesante = try gruppoPesante(try XCTUnwrap(schermata.statoPerProva))
        for conIlGestoDiFuga in [false, true] {
            let riordino = try await apriIlRiordino(schermata, pesante, testi)
            riordino.righeTaglia[1].sendActions(for: .touchUpInside)
            Fuoco.azzeraRegistro()
            if conIlGestoDiFuga {
                XCTAssertTrue(riordino.accessibilityPerformEscape())
            } else {
                riordino.rigaAnnulla?.sendActions(for: .touchUpInside)
            }
            for _ in 0..<200 where schermata.presentedViewController != nil {
                try await Task.sleep(nanoseconds: 20_000_000)
            }
            XCTAssertNil(schermata.presentedViewController)
            XCTAssertEqual(schermata.statoPerProva?.gruppi[pesante.id], pesante, "nulla è cambiato")
            XCTAssertEqual(Fuoco.registro.last, .schermataChiusa)
            XCTAssertTrue(Fuoco.ultimoBersaglio === schermata.elementiPerProva[pesante.posizione])
        }
    }

    // MARK: - Il deck della battaglia dice gli sciami (02 §8.2)

    /// Il gruppo riordinato scende in battaglia negli sciami scelti, e ogni tessera del deck dice gli atomi
    /// dello sciame, il volume e quanti esemplari ce ne sono.
    func test_02_8_2_ogni_elemento_del_deck_e_uno_sciame_con_i_suoi_atomi_il_volume_e_gli_esemplari() throws {
        let ambiente = try Ambiente()
        let scenario = ScenarioBattaglia(
            formato: "cento", caratteristica: "campo_aperto", ostacoli: [], primoOccupante: .giocatore, imboscata: false,
            deckGiocatore: [.init(archetipo: "fanteria_pesante", protezione: .antiSaturazione, atomi: 12, esemplari: 2),
                            .init(archetipo: "cavalleria_manovrata", protezione: .antiSaturazione, atomi: 6, esemplari: 2)],
            deckAvversario: [.init(archetipo: "fanteria_leggera", protezione: .antiSaturazione, atomi: 3, esemplari: 2)],
            ufficialeAvversario: "ufficiale_prova")
        let stato = try FabbricaBattaglia.crea(scenario: scenario, valori: ambiente.valori).0
        let costruttore = CostruttoreAnnunci(testi: ambiente.testi, motore: MotoreBattaglia(valori: ambiente.valori),
                                             stato: stato, verbosita: .normale)
        XCTAssertEqual(costruttore.valoreElementoDeck(indice: 0), "12 atomi, volume 168, 2 esemplari")
        XCTAssertEqual(costruttore.valoreElementoDeck(indice: 1), "6 atomi, volume 180, 2 esemplari")
    }
}
