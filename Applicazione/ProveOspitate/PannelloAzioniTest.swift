import XCTest
import Dati
import Motore
import Sessione
@testable import WarSense

/// Le prove del pannello delle azioni (02 §9.2.1, RDA-49): il pannello si
/// congeda da solo al tocco di una voce, e la chiusura della voce corre DOPO quel
/// congedo. La prova riproduce la sequenza reale del dispositivo, che il primo
/// collaudo sul campo ha mostrato capace di congedare la schermata dello scontro.
///
/// Dall'incarico 37 il pannello è quello del gioco (`PannelloAzioni`, RDA-208) e non più un avviso di
/// sistema, che VoiceOver annunciava «Avviso»: le prove in fondo ne fissano la forma per chi ascolta —
/// il titolo che è un'intestazione e prende il fuoco, il messaggio, le voci che sono comandi nell'ordine
/// dell'elenco, ciò che sta sotto che non si raggiunge, il gesto di fuga, il fuoco che torna da dove si
/// era partiti —, sulla battaglia, sulla mappa e in patria, che usano lo stesso.
@MainActor
final class PannelloAzioniTest: XCTestCase {

    private var finestra: UIWindow!
    private var radice: UIViewController!

    override func setUp() {
        super.setUp()
        radice = UIViewController()
        finestra = UIWindow(frame: UIScreen.main.bounds)
        finestra.rootViewController = radice
        finestra.makeKeyAndVisible()
    }

    private func attendi(_ descrizione: String,
                         _ condizione: @MainActor () -> Bool) async throws {
        for _ in 0..<250 where !condizione() {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        XCTAssertTrue(condizione(), "attesa scaduta: \(descrizione)")
    }

    /// Apre lo scontro come nell'uso vero (schermata presentata dalla radice),
    /// piazza una truppa e passa un turno perché l'azione torni disponibile (01 §8.1.2).
    private func schermataConTruppaPronta(_ ambiente: Ambiente) async throws
        -> (SchermataBattaglia, PartitaCorrente, Cella) {
        let partita = try await PartitaCorrente(nuova: ambiente)
        let schermata = SchermataBattaglia(partita: partita)
        schermata.modalPresentationStyle = .fullScreen
        radice.present(schermata, animated: false)
        try await attendi("creazione degli elementi") { !schermata.elementiPerProva.isEmpty }

        let cella = Cella(riga: 10, colonna: 1)
        _ = try await partita.esegui(.seleziona(indiceDeck: 0))
        _ = try await partita.esegui(.piazza(cella: cella))
        _ = try await partita.esegui(.deseleziona)
        _ = try await partita.esegui(.fineTurno) // l'avversario agisce, l'azione torna
        let stato = await partita.stato
        XCTAssertEqual(stato.parteDiTurno, .giocatore)
        try await Task.sleep(nanoseconds: 200_000_000)
        return (schermata, partita, cella)
    }

    func test_02_9_2_1_la_voce_del_pannello_agisce_e_lo_scontro_prosegue() async throws {
        let ambiente = try Ambiente()
        let (schermata, partita, cella) = try await schermataConTruppaPronta(ambiente)

        XCTAssertTrue(schermata.attiva(cella), "l'attivazione della propria truppa apre il pannello")
        try await attendi("apertura del pannello") {
            schermata.presentedViewController is PannelloAzioni
        }
        let pannello = schermata.presentedViewController as! PannelloAzioni
        let titoloDesigna = ambiente.testi.frase("pannello.designa_movimento").testo
        guard let voce = schermata.vociPannelloPerProva.first(where: { $0.titolo == titoloDesigna }) else {
            XCTFail("il pannello offre la designazione del movimento (02 §9.2.1)")
            return
        }

        // La sequenza reale del tocco: il pannello si congeda, POI esegue la voce.
        pannello.dismiss(animated: false)
        try await attendi("congedo automatico del pannello") {
            schermata.presentedViewController == nil
        }
        Fuoco.azzeraRegistro()
        voce.esegui()
        try await Task.sleep(nanoseconds: 500_000_000)

        // Lo scontro prosegue: la schermata resta presentata, non si torna all'avvio.
        XCTAssertNotNil(schermata.presentingViewController,
                        "la voce non congeda la schermata dello scontro (02 §9.2.1, 00 §1.2)")
        // Il fuoco è tornato alla cella d'origine su richiesta (05 §10.3).
        XCTAssertEqual(schermata.registroFuocoPerProva, [.richiesto],
                       "alla chiusura del pannello il fuoco torna alla cella d'origine")

        // La designazione è davvero attiva: l'attivazione della destinazione muove.
        let destinazione = Cella(riga: 10, colonna: 2)
        XCTAssertTrue(schermata.attiva(destinazione), "la destinazione designata si conferma")
        var mosso = false
        for _ in 0..<100 where !mosso {
            let stato = await partita.stato
            mosso = stato.occupante(di: destinazione)?.parte == .giocatore
            if !mosso { try await Task.sleep(nanoseconds: 20_000_000) }
        }
        XCTAssertTrue(mosso, "il movimento designato è eseguito (02 §9.2.1)")
    }

    /// Il comando del pannello che CONCLUDE la battaglia — qui l'evacuazione dell'ultima unità — non riporta il
    /// fuoco sulla cella, che sta per sparire: va al titolo del resoconto, e in nessun altro posto (02 §5.7;
    /// incarico 32). Un comando che non la conclude riporta il fuoco sulla cella, come sempre.
    func test_02_5_7_l_evacuazione_che_conclude_la_battaglia_porta_il_fuoco_al_resoconto() async throws {
        let ambiente = try Ambiente()
        let (schermata, partita, cella) = try await schermataConTruppaPronta(ambiente)
        var giri = 0
        while giri < 12, !(await partita.anteprima(.dichiaraResa)).eValido {
            _ = try await partita.esegui(.fineTurno)
            giri += 1
        }
        _ = try await partita.esegui(.dichiaraResa)
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertTrue(schermata.attiva(cella))
        try await attendi("apertura del pannello") { schermata.presentedViewController is PannelloAzioni }
        let voce = try XCTUnwrap(schermata.vociPannelloPerProva.first { $0.titolo.hasPrefix("Evacua questa unità") },
                                 "il pannello offre l'evacuazione: \(schermata.vociPannelloPerProva.map(\.titolo))")
        schermata.presentedViewController?.dismiss(animated: false)
        try await attendi("congedo automatico del pannello") { schermata.presentedViewController == nil }
        Fuoco.azzeraRegistro()
        voce.esegui()
        var visti: [Fuoco.Movimento] = []
        let limite = Date().addingTimeInterval(4)
        while Date() < limite {
            for movimento in Fuoco.registro where !visti.contains(movimento) { visti.append(movimento) }
            if schermata.presentedViewController is SchermataResoconto, !Fuoco.registro.isEmpty { break }
            await Task.yield()
        }
        XCTAssertTrue(schermata.presentedViewController is SchermataResoconto, "l'ultima unità è fuori: la battaglia è conclusa")
        XCTAssertEqual(visti, [.schermataAperta], "nessuno spostamento verso la cella")
        XCTAssertEqual((Fuoco.ultimoBersaglio as? UILabel)?.text, ambiente.testi.frase("resoconto.titolo").testo)
    }

    func test_02_9_5_lo_spostamento_non_si_offre_senza_alcuna_destinazione() async throws {
        let ambiente = try Ambiente()
        let partita = try await PartitaCorrente(nuova: ambiente)
        let schermata = SchermataBattaglia(partita: partita)
        schermata.modalPresentationStyle = .fullScreen
        radice.present(schermata, animated: false)
        try await attendi("creazione degli elementi") { !schermata.elementiPerProva.isEmpty }

        // L'angolo (10,1) circondato dai propri: (10,2), (9,1), (9,2) occupate.
        // Nessuna destinazione esiste, nemmeno a due celle: le intermedie sono piene.
        _ = try await partita.esegui(.seleziona(indiceDeck: 0))
        _ = try await partita.esegui(.piazza(cella: Cella(riga: 10, colonna: 1)))
        _ = try await partita.esegui(.piazza(cella: Cella(riga: 10, colonna: 2)))
        _ = try await partita.esegui(.piazza(cella: Cella(riga: 9, colonna: 1)))
        _ = try await partita.esegui(.seleziona(indiceDeck: 1))
        _ = try await partita.esegui(.piazza(cella: Cella(riga: 9, colonna: 2)))
        _ = try await partita.esegui(.deseleziona)
        _ = try await partita.esegui(.fineTurno) // l'azione torna al turno nuovo
        try await Task.sleep(nanoseconds: 200_000_000)

        XCTAssertTrue(schermata.attiva(Cella(riga: 10, colonna: 1)))
        try await attendi("apertura del pannello") {
            schermata.presentedViewController is PannelloAzioni
        }
        let titoli = schermata.vociPannelloPerProva.map(\.titolo)
        let titoloDesigna = ambiente.testi.frase("pannello.designa_movimento").testo
        XCTAssertFalse(titoli.contains(titoloDesigna),
                       "l'azione impossibile in ogni sua forma non si offre (02 §9.5)")
        XCTAssertTrue(titoli.contains(ambiente.testi.frase("pannello.chiudi").testo))

        // Il reparto con destinazioni, invece, la offre: la regola non si estende oltre.
        schermata.presentedViewController?.dismiss(animated: false)
        try await attendi("congedo del pannello") { schermata.presentedViewController == nil }
        XCTAssertTrue(schermata.attiva(Cella(riga: 9, colonna: 2)))
        try await attendi("apertura del secondo pannello") {
            schermata.presentedViewController is PannelloAzioni
        }
        XCTAssertTrue(schermata.vociPannelloPerProva.map(\.titolo).contains(titoloDesigna),
                      "chi ha destinazioni conserva l'azione di spostamento")
        schermata.presentedViewController?.dismiss(animated: false)
        try await attendi("congedo finale") { schermata.presentedViewController == nil }
    }

    /// Il disingaggio su ordine (incarico 10, RDA-89) NON si offre per un reparto ordinario:
    /// è riservato all'elitario a contatto e l'azione impossibile non si offre (02 §9.5). Il
    /// deck di prova non contiene l'elitario, quindi il caso positivo è provato al Motore
    /// (`DisingaggioElitarioTest`) e il pannello offre la voce solo se `motore.valida` è
    /// valido; qui si accerta che per un reparto ordinario non compaia mai.
    func test_incarico10_il_disingaggio_su_ordine_non_si_offre_a_reparto_ordinario() async throws {
        let ambiente = try Ambiente()
        let (schermata, _, cella) = try await schermataConTruppaPronta(ambiente)
        XCTAssertTrue(schermata.attiva(cella))
        try await attendi("apertura del pannello") {
            schermata.presentedViewController is PannelloAzioni
        }
        let titoli = schermata.vociPannelloPerProva.map(\.titolo)
        XCTAssertFalse(titoli.contains(ambiente.testi.frase("pannello.disingaggia").testo),
                       "un reparto ordinario non ha il disingaggio su ordine (RDA-89)")
        schermata.presentedViewController?.dismiss(animated: false)
        try await attendi("congedo del pannello") { schermata.presentedViewController == nil }
    }

    func test_02_9_2_1_anche_la_chiusura_del_pannello_non_congeda_la_schermata() async throws {
        let ambiente = try Ambiente()
        let (schermata, _, cella) = try await schermataConTruppaPronta(ambiente)

        XCTAssertTrue(schermata.attiva(cella))
        try await attendi("apertura del pannello") {
            schermata.presentedViewController is PannelloAzioni
        }
        let pannello = schermata.presentedViewController as! PannelloAzioni
        let titoloChiudi = ambiente.testi.frase("pannello.chiudi").testo
        guard let voce = schermata.vociPannelloPerProva.first(where: { $0.titolo == titoloChiudi }) else {
            XCTFail("il pannello offre la voce di chiusura")
            return
        }
        pannello.dismiss(animated: false)
        try await attendi("congedo automatico del pannello") {
            schermata.presentedViewController == nil
        }
        voce.esegui()
        try await Task.sleep(nanoseconds: 500_000_000)
        XCTAssertNotNil(schermata.presentingViewController,
                        "la chiusura del pannello non congeda la schermata dello scontro")
    }

    // MARK: - Il pannello del gioco, uno per tutte le schermate (00 §7; incarico 37, RDA-208)

    private func lettura(_ pannello: PannelloAzioni) -> [NSObject] {
        pannello.view.layoutIfNeeded()
        return LettoreAccessibilita.ordineDiLettura(radice: pannello.view as Any)
    }

    /// La forma del pannello per chi ascolta, uguale su ogni schermata: prima il titolo, che è
    /// un'intestazione; poi il messaggio, se c'è, che è testo; poi le voci, che sono comandi,
    /// nell'ordine dell'elenco. Nulla di ciò che sta sotto il pannello è raggiungibile.
    private func controllaLaForma(_ pannello: PannelloAzioni, voci attese: [String], dove: String,
                                  file: StaticString = #filePath, line: UInt = #line) {
        let elementi = lettura(pannello)
        var attesi = [pannello.titolo]
        if let messaggio = pannello.messaggio, !messaggio.isEmpty { attesi.append(messaggio) }
        attesi += attese
        XCTAssertEqual(elementi.map { LettoreAccessibilita.etichetta(di: $0) }, attesi,
                       "\(dove): si leggono il titolo, il messaggio e le voci, in quest'ordine", file: file, line: line)
        guard elementi.count == attesi.count else { return }
        XCTAssertTrue(elementi[0].accessibilityTraits.contains(.header),
                      "\(dove): il titolo è un'intestazione", file: file, line: line)
        XCTAssertFalse(elementi[0].accessibilityTraits.contains(.button), file: file, line: line)
        for (indice, elemento) in elementi.enumerated().dropFirst(attesi.count - attese.count) {
            XCTAssertTrue(elemento.accessibilityTraits.contains(.button),
                          "\(dove): la voce «\(attesi[indice])» è un comando", file: file, line: line)
            XCTAssertTrue(LettoreAccessibilita.eInterattivo(elemento), file: file, line: line)
        }
        if attesi.count - attese.count == 2 {
            XCTAssertTrue(elementi[1].accessibilityTraits.contains(.staticText),
                          "\(dove): il messaggio è testo", file: file, line: line)
        }
        XCTAssertTrue(pannello.view.accessibilityViewIsModal,
                      "\(dove): ciò che sta sotto il pannello non si raggiunge finché è aperto", file: file, line: line)
        XCTAssertFalse(pannello is UIAlertController, file: file, line: line)
    }

    /// Sulla battaglia: il pannello è quello del gioco, prende il fuoco sul titolo alla comparsa e una
    /// volta sola, e la voce attivata dal suo COMANDO — non dalla chiusura chiamata a mano — lo congeda e
    /// poi agisce, riportando il fuoco sulla cella da cui si era partiti.
    func test_incarico_37_il_pannello_della_battaglia_e_quello_del_gioco_col_titolo_a_fuoco_e_le_voci_che_sono_comandi() async throws {
        let ambiente = try Ambiente()
        let (schermata, partita, cella) = try await schermataConTruppaPronta(ambiente)
        Fuoco.azzeraRegistro()
        XCTAssertTrue(schermata.attiva(cella))
        try await attendi("apertura del pannello") { schermata.presentedViewController is PannelloAzioni }
        XCTAssertFalse(schermata.presentedViewController is UIAlertController,
                       "il pannello non è un avviso di sistema: VoiceOver lo annuncerebbe «Avviso»")
        let pannello = try XCTUnwrap(schermata.presentedViewController as? PannelloAzioni)
        XCTAssertEqual(pannello.titolo, ambiente.testi.frase("pannello.titolo", cella.riga, cella.colonna).testo)
        controllaLaForma(pannello, voci: schermata.vociPannelloPerProva.map(\.titolo), dove: "battaglia")
        XCTAssertEqual(schermata.vociPannelloPerProva.last?.stile, .congedo, "l'ultima voce chiude il pannello")

        // Il fuoco d'apertura: sul titolo, alla comparsa e una volta sola (02 §5.7).
        try await attendi("il fuoco va sul titolo") { Fuoco.registro == [.schermataAperta] }
        XCTAssertTrue(Fuoco.ultimoBersaglio === pannello.etichettaTitoloPerProva)
        pannello.viewDidAppear(false)
        XCTAssertEqual(Fuoco.registro, [.schermataAperta], "il fuoco d'apertura si porta una volta sola")

        // Il comando della voce, come il doppio tocco: il pannello si congeda, POI la voce agisce.
        let titoloDesigna = ambiente.testi.frase("pannello.designa_movimento").testo
        let indice = try XCTUnwrap(pannello.voci.firstIndex { $0.titolo == titoloDesigna })
        Fuoco.azzeraRegistro()
        pannello.pulsantiVoci[indice].sendActions(for: .touchUpInside)
        try await attendi("il pannello si congeda da sé") { schermata.presentedViewController == nil }
        try await attendi("il fuoco torna alla cella") { Fuoco.registro == [.richiesto] }
        XCTAssertTrue(Fuoco.ultimoBersaglio === schermata.elementiPerProva[cella],
                      "chiuso il pannello il fuoco torna alla cella da cui si era partiti (05 §10.3)")
        XCTAssertNotNil(schermata.presentingViewController, "la voce non congeda la schermata dello scontro")
        // La designazione è attiva: la voce ha agito davvero.
        let destinazione = Cella(riga: 10, colonna: 2)
        XCTAssertTrue(schermata.attiva(destinazione))
        var mosso = false
        for _ in 0..<100 where !mosso {
            let stato = await partita.stato
            mosso = stato.occupante(di: destinazione)?.parte == .giocatore
            if !mosso { try await Task.sleep(nanoseconds: 20_000_000) }
        }
        XCTAssertTrue(mosso, "il movimento designato dal comando del pannello è eseguito")
    }

    /// Il gesto di fuga risale di un livello, dal pannello alla griglia (02 §6.7): attiva la voce di
    /// congedo, il pannello si chiude senza agire e il fuoco torna alla cella. Il tocco magico, dal
    /// pannello, dà l'informazione di stato della schermata da cui il pannello è nato.
    func test_02_6_7_dal_pannello_il_gesto_di_fuga_torna_alla_griglia_e_il_tocco_magico_da_lo_stato() async throws {
        let ambiente = try Ambiente()
        let (schermata, partita, cella) = try await schermataConTruppaPronta(ambiente)
        Fuoco.azzeraRegistro()
        XCTAssertTrue(schermata.attiva(cella))
        try await attendi("apertura del pannello") { schermata.presentedViewController is PannelloAzioni }
        let pannello = try XCTUnwrap(schermata.presentedViewController as? PannelloAzioni)
        try await attendi("il fuoco d'apertura") { Fuoco.registro == [.schermataAperta] }
        XCTAssertTrue(Fuoco.ultimoBersaglio === pannello.etichettaTitoloPerProva)

        ambiente.segnali.azzeraAnnunciPronunciati()
        let movimenti = Fuoco.registro.count
        XCTAssertTrue(pannello.accessibilityPerformMagicTap(), "il tocco magico vale anche col pannello aperto")
        let stato = try XCTUnwrap(ambiente.segnali.annunciPronunciati.last?.testo)
        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertTrue(schermata.accessibilityPerformMagicTap())
        XCTAssertEqual(stato, ambiente.segnali.annunciPronunciati.last?.testo,
                       "è l'informazione di stato della battaglia, la stessa che dà la schermata")
        XCTAssertEqual(Fuoco.registro.count, movimenti, "il tocco magico non sposta il fuoco")
        XCTAssertTrue(schermata.presentedViewController === pannello, "e non chiude il pannello")

        let prima = await partita.stato
        Fuoco.azzeraRegistro()
        XCTAssertTrue(pannello.accessibilityPerformEscape(), "il gesto di fuga chiude il pannello")
        try await attendi("il pannello si chiude") { schermata.presentedViewController == nil }
        try await attendi("il fuoco torna alla cella: \(Fuoco.registro)") { Fuoco.registro == [.richiesto] }
        XCTAssertTrue(Fuoco.ultimoBersaglio === schermata.elementiPerProva[cella])
        XCTAssertNotNil(schermata.presentingViewController, "il gesto di fuga non congeda la schermata dello scontro")
        let dopo = await partita.stato
        XCTAssertEqual(prima.impronta(), dopo.impronta(), "il gesto di fuga non dà alcun ordine")
    }

    private func mappaAperta(_ ambiente: Ambiente) async throws -> SchermataMappaCampagna {
        let schermata = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, taglia: .piccola))
        schermata.modalPresentationStyle = .fullScreen
        radice.present(schermata, animated: false)
        try await attendi("la mappa si carica") { !schermata.elementiPerProva.isEmpty && schermata.statoPerProva != nil }
        try await Task.sleep(nanoseconds: 200_000_000)
        return schermata
    }

    /// Sulla mappa di un fronte: lo STESSO pannello. Il titolo dice il gruppo e prende il fuoco; il gesto di
    /// fuga lo chiude senza dare ordini e riporta il fuoco sulla casella. (La conferma del richiamo, col
    /// messaggio che ne dice la conseguenza, è provata sulla campagna di un regno in
    /// `CompletamentoDellaCampagnaTest`; la forma del pannello col messaggio, qui sotto.)
    func test_incarico_37_il_pannello_della_mappa_e_quello_del_gioco_e_il_gesto_di_fuga_torna_alla_casella() async throws {
        let ambiente = try Ambiente()
        let schermata = try await mappaAperta(ambiente)
        let gruppo = try XCTUnwrap(schermata.statoPerProva?.gruppiInAttesa(di: .giocatore).first)

        // Il pannello di un gruppo.
        Fuoco.azzeraRegistro()
        XCTAssertTrue(schermata.attiva(gruppo.posizione))
        try await attendi("apertura del pannello") { schermata.presentedViewController is PannelloAzioni }
        var pannello = try XCTUnwrap(schermata.presentedViewController as? PannelloAzioni)
        XCTAssertFalse(schermata.presentedViewController is UIAlertController)
        controllaLaForma(pannello, voci: schermata.vociPannelloPerProva.map(\.titolo), dove: "mappa, gruppo")
        XCTAssertGreaterThan(pannello.voci.count, 2, "il gruppo ha degli ordini: \(pannello.voci.map(\.titolo))")
        try await attendi("il fuoco va sul titolo") { Fuoco.registro == [.schermataAperta] }
        XCTAssertTrue(Fuoco.ultimoBersaglio === pannello.etichettaTitoloPerProva)
        Fuoco.azzeraRegistro()
        XCTAssertTrue(pannello.accessibilityPerformEscape())
        try await attendi("il pannello si chiude") { schermata.presentedViewController == nil }
        try await attendi("il fuoco torna alla casella") { Fuoco.registro == [.richiesto] }
        XCTAssertTrue(Fuoco.ultimoBersaglio === schermata.elementiPerProva[gruppo.posizione],
                      "il fuoco torna alla casella del gruppo")
        XCTAssertEqual(schermata.statoPerProva?.gruppi[gruppo.id]?.azioneSpesa, false, "nessun ordine è stato dato")

        // Riaperto, il pannello è un altro, e una voce data col suo comando agisce: il presidio.
        XCTAssertTrue(schermata.attiva(gruppo.posizione))
        try await attendi("il pannello si riapre") { schermata.pannelloAperto != nil && schermata.pannelloAperto !== pannello }
        pannello = try XCTUnwrap(schermata.pannelloAperto)
        let presidio = try XCTUnwrap(pannello.voci.firstIndex { $0.titolo == ambiente.testi.frase("pannello.presidio").testo },
                                     "il pannello offre il presidio: \(pannello.voci.map(\.titolo))")
        pannello.pulsantiVoci[presidio].sendActions(for: .touchUpInside)
        try await attendi("il presidio è ordinato") { schermata.statoPerProva?.gruppi[gruppo.id]?.azioneSpesa == true }
        XCTAssertNil(schermata.presentedViewController, "il pannello si è congedato da sé")
    }

    /// La scelta di dove ripiegare (01 §10.6): lo sconfitto DEVE scegliere, sicché il pannello non ha una
    /// voce di congedo e il gesto di fuga non lo chiude.
    func test_incarico_37_la_scelta_del_ripiegamento_non_si_lascia_col_gesto_di_fuga() async throws {
        let pannello = PannelloAzioni(titolo: "Scegli dove ripiegare", voci: [
            VocePannello(titolo: "In riga 3, casella 2", stile: .ordinaria) {},
            VocePannello(titolo: "In riga 4, casella 1", stile: .ordinaria) {},
        ])
        radice.present(pannello, animated: false)
        try await attendi("il pannello compare") { self.radice.presentedViewController === pannello }
        controllaLaForma(pannello, voci: ["In riga 3, casella 2", "In riga 4, casella 1"], dove: "ripiegamento")
        XCTAssertFalse(pannello.accessibilityPerformEscape(), "senza una voce di congedo il gesto di fuga non esce")
        try await Task.sleep(nanoseconds: 200_000_000)
        XCTAssertTrue(radice.presentedViewController === pannello, "il pannello resta")
        pannello.dismiss(animated: false)
        try await attendi("congedo finale") { self.radice.presentedViewController == nil }
    }

    /// L'ordine fra il congedo del pannello e ciò che la voce fa: quando la voce agisce il pannello non
    /// c'è già più, come con l'avviso di sistema. Chi apre il pannello vi fa conto, perché di lì chiede il
    /// fuoco o presenta la schermata che segue.
    func test_incarico_37_attivata_una_voce_il_pannello_si_congeda_e_poi_la_voce_agisce_una_volta() async throws {
        var visto: [Bool] = []
        var pannello: PannelloAzioni!
        pannello = PannelloAzioni(titolo: "Titolo", messaggio: "Messaggio", voci: [
            VocePannello(titolo: "Agisci", stile: .ordinaria) { [unowned self] in
                visto.append(self.radice.presentedViewController == nil)
            },
            VocePannello(titolo: "Chiudi il pannello", stile: .congedo) {},
        ])
        radice.present(pannello, animated: false)
        try await attendi("il pannello compare") { self.radice.presentedViewController === pannello }
        controllaLaForma(pannello, voci: ["Agisci", "Chiudi il pannello"], dove: "pannello con messaggio")
        pannello.pulsantiVoci[0].sendActions(for: .touchUpInside)
        // Un secondo tocco mentre il pannello si congeda non agisce un'altra volta.
        pannello.pulsantiVoci[0].sendActions(for: .touchUpInside)
        try await attendi("la voce agisce") { !visto.isEmpty }
        try await Task.sleep(nanoseconds: 200_000_000)
        XCTAssertEqual(visto, [true], "la voce agisce una volta sola, a pannello congedato")
    }
}
