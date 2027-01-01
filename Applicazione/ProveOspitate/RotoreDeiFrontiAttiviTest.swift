import XCTest
import Dati
import Motore
import Sessione
@testable import WarSense

/// IL ROTORE DEI FRONTI ATTIVI (02 §6.7, §7.3; incarico 39, chiude S36g), un livello sotto il gesto: si chiama
/// la ricerca che il rotore esegue quando VoiceOver lo scorre, e se ne controlla l'effetto — quale mappa è in
/// primo piano, dove va il fuoco — e l'annuncio. Dalla mappa di un fronte del regno il rotore porta direttamente
/// al fronte aperto successivo che non sia bloccato, senza fermarsi sulla schermata delle campagne; col fronte
/// unico, o con gli altri tutti bloccati, lo dichiara. Il gesto di fuga resta quello di sempre.
@MainActor
final class RotoreDeiFrontiAttiviTest: XCTestCase {

    private var finestre: [UIWindow] = []

    override func tearDown() async throws {
        for f in finestre {
            var presentata = f.rootViewController?.presentedViewController
            var catena: [UIViewController] = []
            while let p = presentata { catena.append(p); presentata = p.presentedViewController }
            for p in catena.reversed() { p.dismiss(animated: false) }
            f.isHidden = true
            f.rootViewController = nil
        }
        finestre = []
        try await super.tearDown()
    }

    private func monta(_ schermata: UIViewController) {
        let finestra = UIWindow(frame: CGRect(x: 0, y: 0, width: 420, height: 912))
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        finestra.layoutIfNeeded()
        finestre.append(finestra)
    }

    private func attendi(_ che: String, giri: Int = 500, file: StaticString = #filePath, line: UInt = #line,
                         _ condizione: () -> Bool) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    private func patria() async throws -> (SchermataPatria, Ambiente) {
        let ambiente = try Ambiente()
        let schermata = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        monta(schermata)
        try await attendi("la patria si carica") {
            LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any)
                .contains { LettoreAccessibilita.etichetta(di: $0) == "Riserve" }
        }
        return (schermata, ambiente)
    }

    private func rotore(_ mappa: SchermataMappaCampagna, _ ambiente: Ambiente,
                        file: StaticString = #filePath, line: UInt = #line) throws -> UIAccessibilityCustomRotor {
        try XCTUnwrap((mappa.view.accessibilityCustomRotors ?? []).first { $0.name == ambiente.testi.frase("rotore.fronti_attivi").testo },
                      "la mappa non ha il rotore dei fronti attivi", file: file, line: line)
    }

    /// Scorre il rotore come fa VoiceOver, dall'elemento su cui il fuoco sta: la casella del primo gruppo.
    @discardableResult
    private func scorri(_ mappa: SchermataMappaCampagna, _ ambiente: Ambiente, avanti: Bool = true,
                        file: StaticString = #filePath, line: UInt = #line) throws -> UIAccessibilityCustomRotorItemResult? {
        let casella = try XCTUnwrap(mappa.statoPerProva?.gruppi(di: .giocatore).first?.posizione, file: file, line: line)
        let richiesta = UIAccessibilityCustomRotorSearchPredicate()
        richiesta.searchDirection = avanti ? .next : .previous
        richiesta.currentItem = UIAccessibilityCustomRotorItemResult(
            targetElement: try XCTUnwrap(mappa.elementiPerProva[casella], file: file, line: line), targetRange: nil)
        return try rotore(mappa, ambiente, file: file, line: line).itemSearchBlock(richiesta)
    }

    /// La mappa che la schermata delle campagne ha in primo piano, caricata.
    private func mappaInPrimoPiano(_ campagne: SchermataCampagne, diversaDa altra: SchermataMappaCampagna? = nil,
                                   file: StaticString = #filePath, line: UInt = #line) async throws -> SchermataMappaCampagna {
        try await attendi("un'altra mappa viene in primo piano", file: file, line: line) {
            guard let mappa = campagne.presentedViewController as? SchermataMappaCampagna else { return false }
            return mappa !== altra && !mappa.elementiPerProva.isEmpty
        }
        let mappa = try XCTUnwrap(campagne.presentedViewController as? SchermataMappaCampagna, file: file, line: line)
        try await Task.sleep(nanoseconds: 300_000_000)
        return mappa
    }

    // MARK: - Due fronti: il passaggio diretto, il blocco

    func test_02_7_3_il_rotore_dei_fronti_attivi_porta_al_fronte_successivo_non_bloccato() async throws {
        let (schermata, ambiente) = try await patria()
        let scarto = try XCTUnwrap(ambiente.valoriRegno.mondo).scartoMassimoFraIFronti
        // Falco resta in patria: col primo fronte partono gli altri; poi Falco apre il secondo da sola.
        await schermata.cambiaDestinazionePerProva(di: "falco")
        let (campagne, guado) = try await FlussoDelMondo.apriUnFronte(da: schermata, su: "guado")
        try await FlussoDelMondo.esci(dalla: guado, alle: campagne)
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)
        await schermata.cambiaDestinazionePerProva(di: "falco")
        let (_, istmo) = try await FlussoDelMondo.apriUnFronte(da: schermata, su: "istmo")
        let campagneAncora = try XCTUnwrap(schermata.presentedViewController as? SchermataCampagne)
        try await Task.sleep(nanoseconds: 400_000_000) // la mappa legge lo scarto entrando

        // LA MAPPA DI UN FRONTE DEL REGNO HA IL ROTORE, in coda agli altri sette (02 §7.3).
        let nomi = (istmo.view.accessibilityCustomRotors ?? []).map(\.name)
        XCTAssertEqual(nomi.count, 8, "\(nomi)")
        XCTAssertEqual(nomi.last, "Fronti attivi")

        // DALL'ISTMO AL GUADO, direttamente: la mappa dell'istmo si congeda, quella del guado compare, prende il
        // fuoco d'apertura e si annuncia; la schermata delle campagne non si è mai fermata in primo piano.
        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertNotNil(try scorri(istmo, ambiente), "con un altro fronte aperto il rotore non segnala la fine di un elenco")
        var mappa = try await mappaInPrimoPiano(campagneAncora, diversaDa: istmo)
        XCTAssertEqual(mappa.statoPerProva?.mappa.identificatore, "fronte_guado")
        XCTAssertEqual(Fuoco.registro.last, .schermataAperta, "il fuoco è quello d'apertura della mappa nuova")
        let primo = try XCTUnwrap(mappa.statoPerProva?.gruppiInAttesa(di: .giocatore).first?.posizione)
        XCTAssertTrue(Fuoco.ultimoBersaglio === mappa.elementiPerProva[primo], "sul primo gruppo che attende una decisione")
        var detti = ambiente.segnali.annunciPronunciati.map(\.testo)
        XCTAssertTrue(detti.contains { $0.hasPrefix("Mappa Guado, 8 righe per 8 caselle") }, "arrivando dice dove si è: \(detti)")
        print("ROTORE-DEI-FRONTI dall'istmo al guado: \(detti)")

        // E DAL GUADO ALL'ISTMO, all'indietro: con due fronti il precedente e il successivo sono lo stesso.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try scorri(mappa, ambiente, avanti: false)
        let dinuovoIstmo = try await mappaInPrimoPiano(campagneAncora, diversaDa: mappa)
        XCTAssertEqual(dinuovoIstmo.statoPerProva?.mappa.identificatore, "fronte_istmo")
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.contains { $0.testo.hasPrefix("Mappa Istmo") },
                      "\(ambiente.segnali.annunciPronunciati.map(\.testo))")

        // L'ISTMO VA AVANTI FINO A BLOCCARSI. Bloccato, il rotore porta ancora al guado, che non lo è.
        for giorno in 2...(scarto + 1) {
            dinuovoIstmo.chiudiGiornataPerProva()
            try await attendi("l'istmo arriva al giorno \(giorno)") { dinuovoIstmo.statoPerProva?.giorno == giorno }
        }
        try await attendi("l'istmo si dichiara bloccato") { dinuovoIstmo.scartoPerProva?.bloccato == true }
        try scorri(dinuovoIstmo, ambiente)
        mappa = try await mappaInPrimoPiano(campagneAncora, diversaDa: dinuovoIstmo)
        XCTAssertEqual(mappa.statoPerProva?.mappa.identificatore, "fronte_guado")

        // DAL GUADO NON SI PASSA: l'altro fronte è bloccato, e il rotore lo dice. La mappa resta quella, e il
        // fuoco non si muove.
        try await Task.sleep(nanoseconds: 400_000_000)
        ambiente.segnali.azzeraAnnunciPronunciati()
        let movimenti = Fuoco.registro.count
        try scorri(mappa, ambiente)
        let rifiuto = "Nessun fronte in cui passare: ogni altro fronte aperto è bloccato"
        try await attendi("il rotore dice che l'altro fronte è bloccato") {
            ambiente.segnali.annunciPronunciati.contains { $0.testo == rifiuto }
        }
        try await attendi("il passaggio è concluso") { !mappa.passaggioInCorsoPerProva }
        XCTAssertTrue(campagneAncora.presentedViewController === mappa, "si resta sul guado")
        XCTAssertEqual(Fuoco.registro.count, movimenti, "il rifiuto non sposta il fuoco")
        detti = ambiente.segnali.annunciPronunciati.map(\.testo)
        print("ROTORE-DEI-FRONTI dal guado, con l'istmo bloccato: \(detti)")

        // IL GESTO DI FUGA RESTA QUELLO DI SEMPRE (02 §6.7): risale di un livello, alle campagne.
        XCTAssertTrue(mappa.accessibilityPerformEscape())
        try await attendi("si torna alle campagne") { campagneAncora.presentedViewController == nil }
    }

    // MARK: - Il fronte unico, e le campagne di prova

    func test_02_7_3_col_fronte_unico_il_rotore_lo_dice_e_le_campagne_di_prova_non_lo_hanno() async throws {
        let (schermata, ambiente) = try await patria()
        let (campagne, guado) = try await FlussoDelMondo.apriUnFronte(da: schermata, su: "guado")
        try await Task.sleep(nanoseconds: 400_000_000)
        ambiente.segnali.azzeraAnnunciPronunciati()
        let movimenti = Fuoco.registro.count
        XCTAssertNil(try scorri(guado, ambiente), "col fronte unico il rotore non ha dove portare")
        try await attendi("il rotore dice che il fronte è il solo aperto") {
            ambiente.segnali.annunciPronunciati.contains { $0.testo == "Questo è il solo fronte aperto" }
        }
        try await attendi("il passaggio è concluso") { !guado.passaggioInCorsoPerProva }
        XCTAssertTrue(campagne.presentedViewController === guado)
        XCTAssertEqual(Fuoco.registro.count, movimenti)

        // Una campagna di prova apre un fronte solo, fuori dal regno: la sua mappa non offre un rotore che non
        // potrebbe portare da nessuna parte (02 §7.3), e ha i sei di sempre.
        let prova = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, taglia: .piccola))
        monta(prova)
        try await attendi("la mappa di prova si carica") { !prova.elementiPerProva.isEmpty }
        let nomi = (prova.view.accessibilityCustomRotors ?? []).map(\.name)
        XCTAssertEqual(nomi.count, 7, "\(nomi)")
        XCTAssertFalse(nomi.contains("Fronti attivi"))
    }
}
