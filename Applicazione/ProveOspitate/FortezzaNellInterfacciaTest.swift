import XCTest
import Dati
import Motore
import Segnali
import Sessione
@testable import WarSense

/// LA FORTEZZA E IL SUO ASSEDIO, attraverso l'interfaccia (01 §5.14, §8 bis; incarico 42; RDA-249–251): ciò che si sente
/// entrando su un fronte che ne ha una, sulla sua casella mentre la si blocca, quando la guarnigione sta per uscire, sulla
/// postazione che si rinforza; e in patria la voce dell'inverno, la scelta del territorio, la schermata delle campagne.
@MainActor
final class FortezzaNellInterfacciaTest: XCTestCase {

    private static let schermo = CGRect(x: 0, y: 0, width: 420, height: 912)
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
        try? FileManager.default.removeItem(at: Ambiente.cartellaValori)
        try await super.tearDown()
    }

    // MARK: - Attrezzi

    private func armato(_ riga: Int, _ colonna: Int, _ atomi: Int = 6) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    private func monta(_ schermata: UIViewController) {
        let finestra = UIWindow(frame: Self.schermo)
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        finestra.layoutIfNeeded()
        finestre.append(finestra)
    }

    private static let rocca = Cella(riga: 5, colonna: 5)

    /// La mappa di un fronte sul guado, nato con le regole di oggi, con una fortezza di quella parte.
    private func mappa(giocatore: [ScenarioCampagna.GruppoIniziale], avversario: [ScenarioCampagna.GruppoIniziale] = [],
                       di parte: Parte = .avversario, ufficiale: IdentificatoreDati = "ardan") async throws
        -> (SchermataMappaCampagna, Ambiente) {
        let ambiente = try Ambiente()
        let scenario = ScenarioCampagna(
            mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
            regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: RegoleDiCampagna.edizioneCorrente, ufficiale: ufficiale),
            fortezze: [Fortezza(riga: Self.rocca.riga, colonna: Self.rocca.colonna, parte: parte,
                                guarnigione: [Reparto(archetipo: "fanteria_leggera", atomi: 6)], giornatePerLaPresa: 1)])
        let schermata = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, scenario: scenario))
        monta(schermata)
        for _ in 0..<300 where schermata.elementiPerProva.isEmpty { try await Task.sleep(nanoseconds: 20_000_000) }
        try await Task.sleep(nanoseconds: 200_000_000)
        return (schermata, ambiente)
    }

    private func attendi(_ che: String, giri: Int = 500, file: StaticString = #filePath, line: UInt = #line,
                         _ condizione: () -> Bool) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    private func etichetta(_ schermata: SchermataMappaCampagna, _ casella: Cella) -> String {
        schermata.elementiPerProva[casella].map { LettoreAccessibilita.etichetta(di: $0) } ?? ""
    }

    private func mio(_ schermata: SchermataMappaCampagna, riga: UInt = #line) throws -> Gruppo {
        try XCTUnwrap(schermata.statoPerProva?.gruppi(di: .giocatore).first, line: riga)
    }

    /// Chiude la giornata del gruppo del giocatore con l'ordine di restare che il gioco gli dà.
    private func resta(_ schermata: SchermataMappaCampagna, riga: UInt = #line) async throws {
        let stato = try XCTUnwrap(schermata.statoPerProva, line: riga)
        let gruppo = try mio(schermata, riga: riga)
        let ordine = try XCTUnwrap(schermata.motorePerProva.ordineDiRestare(per: gruppo.id, parte: .giocatore, stato: stato), line: riga)
        await schermata.eseguiPerProva(ordine)
    }

    private func lettura(_ schermata: UIViewController) -> [String] {
        schermata.view.layoutIfNeeded()
        return LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any)
            .map { LettoreAccessibilita.etichetta(di: $0) }
    }

    private func premi(_ etichetta: String, in schermata: UIViewController,
                       file: StaticString = #filePath, line: UInt = #line) throws {
        let nodo = try XCTUnwrap(LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any)
            .first { LettoreAccessibilita.etichetta(di: $0) == etichetta },
                                 "manca «\(etichetta)» in \(lettura(schermata))", file: file, line: line)
        try XCTUnwrap(nodo as? UIControl, "«\(etichetta)» non è un comando", file: file, line: line)
            .sendActions(for: .touchUpInside)
    }

    private func detti(_ ambiente: Ambiente) -> [String] { ambiente.segnali.annunciPronunciati.map(\.testo) }

    /// Entrando si sente la fortezza; la sua casella dice di chi è, la guarnigione, il blocco e quanto è vicina la sortita;
    /// la vigilia la sortita si annuncia, e alla chiusura seguente nasce la battaglia, fuori dalle mura.
    func test_il_blocco_di_una_fortezza_avversaria_si_sente_fino_alla_sortita() async throws {
        let (schermata, ambiente) = try await mappa(giocatore: [armato(6, 5, 18)], avversario: [armato(1, 4, 12)])
        let apertura = detti(ambiente).joined(separator: " | ")
        XCTAssertTrue(apertura.contains("L'avversario ha una fortezza in riga 5, casella 5: vanno presi lei e il quartier generale"), apertura)
        XCTAssertTrue(etichetta(schermata, Self.rocca).contains("fortezza avversaria, con la guarnigione"), etichetta(schermata, Self.rocca))
        XCTAssertFalse(etichetta(schermata, Self.rocca).contains("bloccata"))
        ambiente.segnali.azzeraAnnunciPronunciati()
        var letture: [String] = []
        var giri = 0
        while schermata.statoPerProva?.battaglieInSospeso.isEmpty == true, giri < 12 {
            giri += 1
            try await resta(schermata)
            letture.append(etichetta(schermata, Self.rocca))
        }
        let frasi = detti(ambiente)
        XCTAssertEqual(frasi.filter { $0.hasPrefix("Blocchi la fortezza avversaria in riga 5, casella 5") }.count, 1, "\(frasi)")
        XCTAssertEqual(frasi.filter { $0.hasPrefix("Sortita imminente: ") }.count, 1)
        XCTAssertEqual(frasi.filter { $0.hasPrefix("La guarnigione della fortezza avversaria è uscita contro di te, in riga 6, casella 5") }.count, 1)
        XCTAssertTrue(letture.contains { $0.contains("bloccata, sortita imminente") }, "\(letture)")
        XCTAssertEqual(schermata.statoPerProva?.battaglieInSospeso.first?.casella, Cella(riga: 6, colonna: 5))
        print("FORTEZZA blocco: " + letture.joined(separator: " | "))
    }

    /// La propria fortezza, il rotore che porta a ciò che si difende e si prende, e la postazione che si rinforza.
    func test_la_propria_fortezza_il_rotore_e_la_postazione_rinforzata() async throws {
        let (schermata, ambiente) = try await mappa(giocatore: [armato(8, 5, 12)], avversario: [armato(1, 4, 12)], di: .giocatore)
        XCTAssertTrue(detti(ambiente).joined().contains("Hai una fortezza in riga 5, casella 5"))
        XCTAssertTrue(etichetta(schermata, Self.rocca).contains("tua fortezza, con la guarnigione"), etichetta(schermata, Self.rocca))
        XCTAssertTrue(etichetta(schermata, Cella(riga: 4, colonna: 4)).contains("in zona di rifornimento"))
        XCTAssertFalse(etichetta(schermata, Cella(riga: 3, colonna: 1)).contains("inesplorato"), "dalla fortezza si vede")
        XCTAssertTrue((schermata.view.accessibilityCustomRotors ?? []).contains { $0.name == "Quartieri generali e fortezze" })
        let gruppo = try mio(schermata)
        ambiente.segnali.azzeraAnnunciPronunciati()
        await schermata.eseguiPerProva(.rinforzo(gruppo: gruppo.id))
        try await attendi("la postazione si annuncia") { self.detti(ambiente).contains { $0.contains(" la postazione in riga 8, casella 5") } }
        XCTAssertTrue(etichetta(schermata, Cella(riga: 8, colonna: 5)).contains("postazione rinforzata"), etichetta(schermata, Cella(riga: 8, colonna: 5)))
    }

    /// D'inverno: la voce dice il costo e che si sceglie il territorio; l'elenco ha i territori; scelto uno il lavoro è
    /// ordinato; dalla seconda schermata la voce dice che l'inverno non basta più. E le campagne dicono dove sono le fortezze.
    func test_la_fortezza_in_patria_si_ordina_scegliendo_il_territorio() async throws {
        let ambiente = try Ambiente()
        let partita = try await PartitaRegno(nuovo: ambiente)
        let voce = try XCTUnwrap(partita.valori.voce("fortezza"))
        let testi = ambiente.testi, traduttore = TraduttoreEventiRegno(testi: testi)
        var stato = await partita.stato
        stato.territoriPresi = ["guado"]
        stato.opere = [OperaCostruita(opera: .fortezza, territorio: "capitale")]
        XCTAssertEqual(traduttore.etichetta(delTerritorio: try XCTUnwrap(partita.valori.fronte("guado")), fase: stato.fase).prefix(21), "Il territorio del gua")
        let riga = traduttore.territorio(try XCTUnwrap(partita.valori.fronte("capitale")), tuo: false, ufficiale: nil, raggiungibile: false,
                                         fortificato: stato.ce(.fortezza, su: "capitale"), fase: stato.fase)
        XCTAssertTrue(riga.contains("Vi ha una fortezza: per prenderlo vanno presi la fortezza e il quartier generale"), riga)
        // Senza un territorio la voce c'è e dice perché non si può ordinare: la schermata d'inverno di un regno nuovo.
        _ = try await partita.esegui(.attendiInverno)
        let patria = SchermataPatria(partita: partita)
        monta(patria)
        try await attendi("la patria d'inverno") { self.lettura(patria).contains { $0.hasPrefix("Fortezza. Non hai territori da fortificare") } }
        ambiente.segnali.azzeraAnnunciPronunciati()
        patria.scegliIlBersaglioPerProva(di: voce)
        try await attendi("il rifiuto") { self.detti(ambiente).contains { $0.hasPrefix("Non hai territori da fortificare") } }
    }
}
