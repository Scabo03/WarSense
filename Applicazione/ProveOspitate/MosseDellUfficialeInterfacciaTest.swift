import XCTest
import Dati
import Motore
import Segnali
import Sessione
@testable import WarSense

/// L'UFFICIALE CHE SI SENTE (01 §14.5; progetto d'insieme §5.4; incarico 39, chiude S36b), attraverso
/// l'interfaccia: le sue mosse dette col loro senso — nell'annuncio della giornata e nel registro del fronte,
/// la cui voce porta il fuoco sul luogo —, e la sua presentazione prima di ogni battaglia, dopo l'annuncio
/// d'apertura. Il fronte è quello del guado, con le regole della terza edizione e Ardan al comando: il
/// quartier generale del giocatore è in riga 8, casella 5, quello avversario in riga 1, casella 4.
@MainActor
final class MosseDellUfficialeInterfacciaTest: XCTestCase {

    private static let schermo = CGRect(x: 0, y: 0, width: 420, height: 912)

    private func armato(_ riga: Int, _ colonna: Int, _ atomi: Int = 6) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    /// La mappa di un fronte sul guado, con quei gruppi, nata con l'edizione delle regole data e quell'ufficiale.
    private func mappa(giocatore: [ScenarioCampagna.GruppoIniziale], avversario: [ScenarioCampagna.GruppoIniziale],
                       edizione: Int = 3, ufficiale: IdentificatoreDati? = "ardan") async throws
        -> (SchermataMappaCampagna, Ambiente) {
        let ambiente = try Ambiente()
        let scenario = ScenarioCampagna(
            mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
            regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: ufficiale))
        let schermata = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, scenario: scenario))
        let finestra = UIWindow(frame: Self.schermo)
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        for _ in 0..<300 where schermata.elementiPerProva.isEmpty { try await Task.sleep(nanoseconds: 20_000_000) }
        try await Task.sleep(nanoseconds: 200_000_000)
        addTeardownBlock { @MainActor in
            var presentata = schermata.presentedViewController
            var catena: [UIViewController] = []
            while let p = presentata { catena.append(p); presentata = p.presentedViewController }
            for p in catena.reversed() { p.dismiss(animated: false) }
            finestra.isHidden = true
            finestra.rootViewController = nil
        }
        return (schermata, ambiente)
    }

    private func attendi(_ che: String, giri: Int = 400, file: StaticString = #filePath, line: UInt = #line,
                         _ condizione: () -> Bool) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    private func mosse(_ stato: StatoCampagna?) -> [(voce: VoceRegistro, mossa: MossaOsservata)] {
        (stato?.registro ?? []).compactMap { voce in
            if case .mossaAvversariaOsservata(let mossa) = voce.fatto { return (voce, mossa) } else { return nil }
        }
    }

    // MARK: - Le mosse dette col loro senso

    /// Il gruppo del giocatore sta in riga 3, casella 6 e osserva la formazione avversaria in riga 2, casella 5,
    /// che non presidia nulla: Ardan, intraprendente, la manda sul quartier generale del giocatore. Chi ascolta
    /// sente la mossa col suo senso e con chi la ordina, la ritrova nel registro del fronte, e dalla voce del
    /// registro va sul luogo.
    func test_01_14_5_la_mossa_dell_ufficiale_si_sente_col_suo_senso_e_sta_nel_registro() async throws {
        let (schermata, ambiente) = try await mappa(giocatore: [armato(3, 6)],
                                                    avversario: [armato(1, 4, 12), armato(2, 5)])
        let traduttore = TraduttoreEventiCampagna(testi: ambiente.testi, parte: .giocatore)
        XCTAssertEqual(schermata.statoPerProva?.terzaEdizione, true)
        ambiente.segnali.azzeraAnnunciPronunciati()
        // Il giocatore resta dov'è, e la giornata si chiude con la mossa dell'avversario; se la marcia è di più
        // giornate la si attende.
        let mio = try XCTUnwrap(schermata.statoPerProva?.gruppi(di: .giocatore).first)
        for _ in 0..<5 where mosse(schermata.statoPerProva).isEmpty {
            await schermata.eseguiPerProva(.presidio(gruppo: mio.id))
        }
        let prima = try XCTUnwrap(mosse(schermata.statoPerProva).first, "nessuna mossa osservata: \(schermata.statoPerProva?.registro.map(\.fatto) ?? [])")
        XCTAssertEqual(prima.mossa.ufficiale, "ardan")
        XCTAssertEqual(prima.mossa.da, Cella(riga: 2, colonna: 5), "la formazione che il giocatore vedeva")

        // CIÒ CHE SI SENTE: la frase della mossa, col nome di chi comanda in testa.
        let attesa = try XCTUnwrap(traduttore.annuncio(per: .mossaAvversariaOsservata(prima.mossa), verbosita: Impostazioni.verbosita)).testo
        let detti = ambiente.segnali.annunciPronunciati.map(\.testo)
        XCTAssertTrue(detti.contains(attesa), "manca «\(attesa)» fra \(detti)")
        XCTAssertTrue(attesa.hasPrefix("Ardan "), "«\(attesa)»")
        XCTAssertFalse(detti.contains { $0.hasPrefix("Formazione avversaria avvistata") && $0.contains("riga \(prima.mossa.luogo.riga), casella \(prima.mossa.luogo.colonna)") },
                       "la mossa prende il posto dell'avvistamento, non lo raddoppia: \(detti)")
        print("MOSSE-DELL-UFFICIALE sentita: «\(attesa)»")

        // NEL REGISTRO DEL FRONTE: la stessa mossa, col giorno, e la voce porta il fuoco sul luogo.
        schermata.apriRegistroPerProva()
        try await attendi("si apre il registro") { schermata.presentedViewController is SchermataRegistro }
        let registro = try XCTUnwrap(schermata.presentedViewController as? SchermataRegistro)
        registro.loadViewIfNeeded()
        registro.view.layoutIfNeeded()
        let frase = traduttore.voceDiRegistro(prima.voce).testo
        XCTAssertTrue(frase.hasPrefix("Giorno \(prima.voce.giorno): Ardan "), "«\(frase)»")
        let voce = try XCTUnwrap(LettoreAccessibilita.ordineDiLettura(radice: registro.view as Any)
            .first { LettoreAccessibilita.etichetta(di: $0) == frase },
                                 "manca «\(frase)» nel registro: \(LettoreAccessibilita.ordineDiLettura(radice: registro.view as Any).map { LettoreAccessibilita.etichetta(di: $0) })")
        print("MOSSE-DELL-UFFICIALE nel registro: «\(frase)»")
        try XCTUnwrap(voce as? UIControl, "la voce di una mossa ha un luogo, ed è un comando").sendActions(for: .touchUpInside)
        try await attendi("il registro si chiude") { schermata.presentedViewController == nil }
        XCTAssertTrue(Fuoco.ultimoBersaglio === schermata.elementiPerProva[prima.mossa.luogo],
                      "la voce porta il fuoco in \(prima.mossa.luogo)")
    }

    /// Lo stesso fronte nato con la seconda edizione delle regole — una partita cominciata con la build 38 — non
    /// dice le mosse: resta l'avvistamento, quando la formazione è in vista, e il registro è quello di prima.
    func test_00_15_un_fronte_nato_prima_non_dice_le_mosse() async throws {
        let (schermata, ambiente) = try await mappa(giocatore: [armato(3, 6)], avversario: [armato(1, 4, 12), armato(2, 5)],
                                                    edizione: 2)
        ambiente.segnali.azzeraAnnunciPronunciati()
        let mio = try XCTUnwrap(schermata.statoPerProva?.gruppi(di: .giocatore).first)
        for _ in 0..<5 { await schermata.eseguiPerProva(.presidio(gruppo: mio.id)) }
        XCTAssertTrue(mosse(schermata.statoPerProva).isEmpty)
        XCTAssertFalse(ambiente.segnali.annunciPronunciati.contains { $0.testo.hasPrefix("Ardan ") },
                       "\(ambiente.segnali.annunciPronunciati.map(\.testo))")
    }

    // MARK: - La presentazione prima della battaglia

    /// Porta il gruppo del giocatore nel quartier generale avversario, che il presidio non lascia, e apre la
    /// battaglia dal pannello della casella: ciò che la schermata di battaglia dice aprendosi.
    private func apriLaBattagliaSulQuartierGenerale(_ schermata: SchermataMappaCampagna, _ ambiente: Ambiente,
                                                    file: StaticString = #filePath, line: UInt = #line) async throws -> [String] {
        let suo = Cella(riga: 1, colonna: 4)
        let mio = try XCTUnwrap(schermata.statoPerProva?.gruppi(di: .giocatore).first, file: file, line: line)
        let costo = schermata.motorePerProva.costoInGiorni(da: mio.posizione, a: suo, stato: try XCTUnwrap(schermata.statoPerProva))
        await schermata.eseguiPerProva(.marcia(gruppo: mio.id, a: suo, giorni: costo))
        for _ in 0..<4 where schermata.statoPerProva?.battaglieInSospeso.isEmpty == true {
            guard let attesa = schermata.statoPerProva?.gruppiInAttesa(di: .giocatore).first else { break }
            await schermata.eseguiPerProva(.presidio(gruppo: attesa.id))
        }
        let battaglia = try XCTUnwrap(schermata.statoPerProva?.battaglieInSospeso.first, "nessuna battaglia in sospeso", file: file, line: line)
        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertTrue(schermata.attiva(battaglia.casella), file: file, line: line)
        try await attendi("si apre il pannello della casella contesa", file: file, line: line) { schermata.presentedViewController is PannelloAzioni }
        let apri = ambiente.testi.frase("pannello.apri_battaglia").testo
        let voce = try XCTUnwrap(schermata.vociPannelloPerProva.first { $0.titolo == apri }, file: file, line: line)
        voce.esegui()
        try await attendi("si apre la schermata di battaglia", giri: 600, file: file, line: line) { schermata.presentedViewController is SchermataBattaglia }
        try await attendi("la battaglia si annuncia", giri: 600, file: file, line: line) {
            ambiente.segnali.annunciPronunciati.contains { $0.testo.hasPrefix("Battaglia su") }
        }
        try await Task.sleep(nanoseconds: 300_000_000)
        return ambiente.segnali.annunciPronunciati.map(\.testo)
    }

    func test_01_14_5_prima_della_battaglia_l_ufficiale_e_presentato_dopo_l_annuncio_d_apertura() async throws {
        let (schermata, ambiente) = try await mappa(giocatore: [armato(2, 4, 12)], avversario: [armato(1, 4, 12)])
        let detti = try await apriLaBattagliaSulQuartierGenerale(schermata, ambiente)
        let presentazione = "Comanda l'avversario Ardan, ufficiale intraprendente. È la prima battaglia su questo fronte"
        let apertura = try XCTUnwrap(detti.firstIndex { $0.hasPrefix("Battaglia su") }, "\(detti)")
        XCTAssertEqual(detti.firstIndex(of: presentazione), apertura + 1,
                       "la presentazione segue l'annuncio d'apertura: \(detti)")
        XCTAssertEqual(detti.filter { $0 == presentazione }.count, 1, "una volta sola: \(detti)")
        print("MOSSE-DELL-UFFICIALE presentazione: «\(detti[apertura])» poi «\(presentazione)»")
    }

    /// Un fronte nato con la seconda edizione delle regole ha già il suo ufficiale: la presentazione non cambia
    /// lo stato, e vale anche per chi ha una partita cominciata prima. Senza ufficiale non si dice nulla.
    func test_01_14_5_la_presentazione_vale_per_ogni_fronte_con_un_ufficiale_e_tace_senza() async throws {
        let (conTisa, ambienteTisa) = try await mappa(giocatore: [armato(2, 4, 12)], avversario: [armato(1, 4, 12)],
                                                      edizione: 2, ufficiale: "tisa")
        let detti = try await apriLaBattagliaSulQuartierGenerale(conTisa, ambienteTisa)
        XCTAssertTrue(detti.contains("Comanda l'avversario Tisa, ufficiale irruente. È la prima battaglia su questo fronte"), "\(detti)")
        conTisa.presentedViewController?.dismiss(animated: false)
        try await attendi("la battaglia si congeda") { conTisa.presentedViewController == nil }

        let (senza, ambienteSenza) = try await mappa(giocatore: [armato(2, 4, 12)], avversario: [armato(1, 4, 12)], ufficiale: nil)
        let altri = try await apriLaBattagliaSulQuartierGenerale(senza, ambienteSenza)
        XCTAssertTrue(altri.contains { $0.hasPrefix("Battaglia su") }, "\(altri)")
        XCTAssertFalse(altri.contains { $0.hasPrefix("Comanda l'avversario") }, "senza ufficiale non si presenta nessuno: \(altri)")
    }
}
