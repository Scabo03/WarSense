import XCTest
import Dati
import Motore
import Segnali
import Sessione
@testable import WarSense

/// L'INVERNO DELL'AVVERSARIO ATTRAVERSO L'INTERFACCIA (01 §5.9.1.1, §5.9.1.6–§5.9.1.8, §14.7; 02 §6.5.8;
/// RDA-163; incarico 33): le notizie si annunciano a ogni schermata dell'inverno e con la primavera, stanno
/// sempre nello stesso posto della patria, entrano nel registro; e la campagna che si apre dalla patria si
/// trova davanti il presidio che il regno avversario ha su quel fronte. Ospitate nell'applicazione vera: la
/// patria è quella che il giocatore apre dall'avvio. I testi attesi sono ciò che VoiceOver pronuncia.
@MainActor
final class InvernoDegliAvversariInterfacciaTest: XCTestCase {

    /// L'intestazione dell'annuncio delle notizie, e la frase di un fronte in fila nell'annuncio ricavata dalla riga della
    /// patria (02 §6.5.8; incarico 34): l'annuncio dice una volta che cosa le notizie contano, e per ciascun fronte il
    /// livello e gli intervalli; la riga resta la frase intera.
    static let intestazioneDelleNotizie = "Notizie sull'avversario: atomi in armi, comprese le leve per la primavera."
    static func inFila(_ riga: String) -> String {
        riga.replacingOccurrences(of: #"l'avversario ha fra (\d+) e (\d+) atomi in armi, comprese le leve per la primavera"#,
                                  with: "fra $1 e $2", options: .regularExpression)
            // La riserva (incarico 37): la riga dice che accorre, l'annuncio soltanto il livello e l'intervallo.
            .replacingOccurrences(of: #"l'avversario tiene fra (\d+) e (\d+) atomi in armi, che accorrono sul fronte che attacchi"#,
                                  with: "fra $1 e $2", options: .regularExpression)
    }


    private var finestre: [UIWindow] = []

    override func setUp() async throws {
        try await super.setUp()
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
    }

    override func tearDown() async throws {
        for f in finestre {
            var catena: [UIViewController] = []
            var presentata = f.rootViewController?.presentedViewController
            while let p = presentata { catena.append(p); presentata = p.presentedViewController }
            for p in catena.reversed() { p.dismiss(animated: false) }
            f.isHidden = true
            f.rootViewController = nil
        }
        finestre = []
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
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

    private func attendi(_ che: String, _ condizione: () -> Bool, giri: Int = 400,
                         file: StaticString = #filePath, line: UInt = #line) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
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

    private func patria() async throws -> (SchermataPatria, Ambiente) {
        let ambiente = try Ambiente()
        let schermata = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        monta(schermata)
        try await attendi("la patria si carica") { self.lettura(schermata).contains("Riserve") }
        return (schermata, ambiente)
    }

    /// Le righe delle notizie come la patria le mostra, nell'ordine in cui si leggono: una per fronte, e
    /// in coda la riserva (incarico 37).
    private func notizie(_ schermata: UIViewController) -> [String] {
        lettura(schermata).filter { $0.hasPrefix("Sul fronte ") || $0.hasPrefix("In riserva, ") }
    }

    private let accorre = ", che accorrono sul fronte che attacchi"

    private let coda = ", comprese le leve per la primavera"

    func test_02_6_5_8_le_notizie_si_annunciano_a_ogni_schermata_stanno_in_patria_ed_entrano_nel_registro() async throws {
        let (schermata, ambiente) = try await patria()
        XCTAssertEqual(notizie(schermata), [], "prima dell'inverno non ne sono arrivate")
        XCTAssertTrue(lettura(schermata).contains("Nessuna notizia sull'avversario: arrivano con l'inverno"))

        // La prima schermata dell'inverno: il fondo che arriva a chiunque, per voci corse, già utile.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("arriva l'inverno") { self.lettura(schermata).contains("Anno 1, inverno, schermata 1 di 4") }
        let prime = [
            "Sul fronte del guado, per voci corse: l'avversario ha fra 16 e 32 atomi in armi" + coda,
            "Sul fronte dell'istmo, per voci corse: l'avversario ha fra 32 e 48 atomi in armi" + coda,
            "Sul fronte della pianura lunga, per voci corse: l'avversario ha fra 16 e 32 atomi in armi" + coda,
            "In riserva, per voci corse: l'avversario tiene fra 32 e 48 atomi in armi" + accorre,
        ]
        try await attendi("le notizie si vedono") { self.notizie(schermata) == prime }
        let annunci = ambiente.segnali.annunciPronunciati.map(\.testo)
        XCTAssertEqual(annunci.last, Self.intestazioneDelleNotizie + " " + prime.map { Self.inFila($0) + "." }.joined(separator: " "),
                       "l'annuncio dice le stesse frasi che la patria mostra")
        XCTAssertTrue(annunci.first?.hasPrefix("Comincia l'inverno dell'anno 1.") == true, "dopo l'annuncio dell'inverno: \(annunci)")
        // Stanno dopo le forze e prima dei lavori da ordinare, sotto la propria intestazione.
        let letta = lettura(schermata)
        let intestazione = try XCTUnwrap(letta.firstIndex(of: "Notizie sull'avversario"))
        XCTAssertEqual(Array(letta[(intestazione + 1)...(intestazione + 4)]), prime)
        XCTAssertLessThan(try XCTUnwrap(letta.firstIndex(of: "Forze")), intestazione)
        XCTAssertGreaterThan(try XCTUnwrap(letta.firstIndex(of: "Lavori da ordinare")), intestazione)
        XCTAssertFalse(letta.contains("Nessuna notizia sull'avversario: arrivano con l'inverno"))

        // Di schermata in schermata le notizie cambiano sul posto, e il fuoco non si muove.
        var viste: [[String]] = [prime]
        for stazione in 2...4 {
            ambiente.segnali.azzeraAnnunciPronunciati()
            Fuoco.azzeraRegistro()
            try premi("Prosegui alla schermata \(stazione) di 4", in: schermata)
            try await attendi("si apre la schermata \(stazione)") {
                self.lettura(schermata).contains("Anno 1, inverno, schermata \(stazione) di 4")
            }
            try await attendi("arrivano le notizie della schermata \(stazione)") {
                ambiente.segnali.annunciPronunciati.contains { $0.testo.hasPrefix("Notizie sull'avversario:") }
            }
            let righe = notizie(schermata)
            XCTAssertEqual(righe.count, 4)
            XCTAssertEqual(ambiente.segnali.annunciPronunciati.last?.testo,
                           Self.intestazioneDelleNotizie + " " + righe.map { Self.inFila($0) + "." }.joined(separator: " "))
            XCTAssertEqual(Fuoco.registro, [], "le notizie si accodano: non rubano il fuoco")
            viste.append(righe)
        }
        // Le leve che il governo avversario ordina vanno alla riserva, che è sotto la sua quota (progetto
        // d'insieme §5.2): i fronti restano com'erano, ed è la riserva a crescere. Alla terza schermata il
        // passo si stringe.
        XCTAssertEqual(viste[1], prime)
        XCTAssertEqual(viste[2], [
            "Sul fronte del guado, per notizie incerte: l'avversario ha fra 24 e 36 atomi in armi" + coda,
            "Sul fronte dell'istmo, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi" + coda,
            "Sul fronte della pianura lunga, per notizie incerte: l'avversario ha fra 24 e 36 atomi in armi" + coda,
            "In riserva, per notizie incerte: l'avversario tiene fra 48 e 60 atomi in armi" + accorre,
        ])

        // La primavera: le notizie più nitide, che restano in patria mentre si sceglie il fronte.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Prosegui alla primavera", in: schermata)
        try await attendi("comincia la primavera") { self.lettura(schermata).contains("Anno 2, primavera") }
        let diPrimavera = [
            "Sul fronte del guado, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi" + coda + "; le formazioni armate sono fra 1 e 3",
            "Sul fronte dell'istmo, per notizie attendibili: l'avversario ha fra 32 e 40 atomi in armi" + coda + "; le formazioni armate sono fra 1 e 3",
            "Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi" + coda + "; le formazioni armate sono fra 1 e 3",
            "In riserva, per notizie attendibili: l'avversario tiene fra 48 e 56 atomi in armi" + accorre + "; le formazioni armate sono fra 1 e 3",
        ]
        try await attendi("le notizie di primavera si vedono") { self.notizie(schermata) == diPrimavera }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.last?.testo,
                       Self.intestazioneDelleNotizie + " " + diPrimavera.map { Self.inFila($0) + "." }.joined(separator: " "))
        let inPrimavera = lettura(schermata)
        XCTAssertLessThan(try XCTUnwrap(inPrimavera.firstIndex(of: "Notizie sull'avversario")),
                          try XCTUnwrap(inPrimavera.firstIndex(of: "Apri la campagna")),
                          "si leggono prima di scegliere il fronte")
        // Nessuna riga dice un numero solo, e ogni riga è un elemento agganciabile.
        let schermo = try XCTUnwrap(schermata.view.window).bounds
        for nodo in LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any)
        where LettoreAccessibilita.etichetta(di: nodo).hasPrefix("Sul fronte ") || LettoreAccessibilita.etichetta(di: nodo).hasPrefix("In riserva, ") {
            XCTAssertNil(LettoreAccessibilita.motivoNonAgganciabile(nodo, schermo: schermo))
        }

        // Il registro della patria le conserva tutte: venti in un inverno — tre fronti e la riserva, a ogni
        // arrivo —, dal più recente.
        try premi("Registro della patria", in: schermata)
        let registro = try XCTUnwrap(schermata.presentedViewController as? SchermataRegistro)
        registro.loadViewIfNeeded()
        let nelRegistro = lettura(registro).filter { $0.contains(": Sul fronte ") || $0.contains(": In riserva, ") }
        XCTAssertEqual(nelRegistro.count, 20)
        XCTAssertEqual(Array(nelRegistro.prefix(4)), diPrimavera.reversed().map { "Anno 2, primavera: " + $0 })
        XCTAssertEqual(nelRegistro.last, "Anno 1, inverno: " + prime[0])
    }

    /// LA CAMPAGNA APERTA DALLA PATRIA TROVA IL PRESIDIO DEL REGNO AVVERSARIO (RDA-163), E LA RISERVA CHE ACCORRE
    /// (progetto d'insieme §5.2; incarico 37): dopo un inverno le leve del governo avversario sono andate alla
    /// riserva; sul guado c'è dalla prima giornata il presidio di sempre, e la riserva — con le reclute — è
    /// attesa alla sesta, riunita in una formazione. La campagna dichiara l'ufficiale del fronte.
    func test_RDA_163_dopo_un_inverno_la_campagna_del_guado_trova_il_presidio_e_attende_la_riserva() async throws {
        let (schermata, _) = try await patria()
        await schermata.eseguiPerProva(.attendiInverno)
        for _ in 1...4 { await schermata.eseguiPerProva(.prosegui) }
        try await attendi("comincia la primavera") { self.lettura(schermata).contains("Anno 2, primavera") }
        XCTAssertTrue(notizie(schermata)[0].contains("fra 24 e 32 atomi in armi"), "la notizia lo aveva detto: \(notizie(schermata))")
        XCTAssertTrue(notizie(schermata)[3].contains("tiene fra 48 e 56 atomi in armi"), "e così la riserva: \(notizie(schermata))")
        await schermata.apriLaCampagnaPerProva(sul: "guado")
        try await attendi("si apre il fronte") { schermata.presentedViewController is SchermataMappaCampagna }
        let mappa = try XCTUnwrap(schermata.presentedViewController as? SchermataMappaCampagna)
        try await attendi("la mappa si carica") { mappa.statoPerProva != nil }
        let stato = try XCTUnwrap(mappa.statoPerProva)
        let avversari = stato.gruppiOrdinati.filter { $0.parte == .avversario }
        XCTAssertEqual(avversari.filter { $0.categoria.eArmata }.map(\.atomiTotali), [26], "il presidio di sempre")
        XCTAssertEqual(avversari.count, 3, "con gli esploratori e la formazione non armata")
        let inArrivo = (stato.arriviInAttesa ?? []).filter { $0.diChi == .avversario }
        XCTAssertEqual(inArrivo.map(\.giorno), [6], "la riserva viaggia cinque giornate")
        XCTAssertEqual(inArrivo.first?.composizione.reduce(0) { $0 + $1.atomi }, 48,
                       "i trentasei con cui il regno comincia e le due leve dell'inverno")
        XCTAssertEqual(stato.regole?.ufficiale, "ardan")
        XCTAssertEqual(stato.regole?.edizione, RegoleDiCampagna.edizioneCorrente)
        let nomi = stato.gruppiOrdinati.map(\.nome) + (stato.arriviInAttesa ?? []).map(\.nome)
        XCTAssertEqual(Set(nomi).count, nomi.count)
    }
}
