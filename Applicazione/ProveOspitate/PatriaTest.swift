import XCTest
import Dati
import Motore
import Sessione
@testable import WarSense

/// La patria e l'anno del regno attraverso l'interfaccia (incarico 30, prima tappa): la schermata
/// com'è letta, l'inverno con il costo sulla riserva e l'impossibilità dichiarata, il fuoco che non
/// si muove dopo una spesa, l'annullamento, la primavera con le reclute, la campagna aperta dalla
/// patria che si conclude e torna con la sua dichiarazione, la ripresa dal giornale.
@MainActor
final class PatriaTest: XCTestCase {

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

    @discardableResult
    private func monta(_ schermata: UIViewController) -> UIWindow {
        let finestra = UIWindow(frame: CGRect(x: 0, y: 0, width: 420, height: 912))
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        finestra.layoutIfNeeded()
        finestre.append(finestra)
        return finestra
    }

    private func attendi(_ che: String = "", _ condizione: () -> Bool, giri: Int = 400,
                         file: StaticString = #filePath, line: UInt = #line) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    /// Le etichette della schermata nell'ordine in cui la voce le percorre.
    private func lettura(_ schermata: UIViewController) -> [String] {
        schermata.view.layoutIfNeeded()
        return LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any)
            .map { LettoreAccessibilita.etichetta(di: $0) }
    }

    private func elemento(_ etichetta: String, in schermata: UIViewController,
                          file: StaticString = #filePath, line: UInt = #line) throws -> NSObject {
        try XCTUnwrap(LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any)
            .first { LettoreAccessibilita.etichetta(di: $0) == etichetta },
                      "manca «\(etichetta)» in \(lettura(schermata))", file: file, line: line)
    }

    private func premi(_ etichetta: String, in schermata: UIViewController,
                       file: StaticString = #filePath, line: UInt = #line) throws {
        let pulsante = try XCTUnwrap(try elemento(etichetta, in: schermata, file: file, line: line) as? UIControl,
                                     "«\(etichetta)» non è un comando", file: file, line: line)
        pulsante.sendActions(for: .touchUpInside)
    }

    /// Una patria nuova, montata e caricata.
    private func patria(_ ambiente: Ambiente? = nil) async throws -> (SchermataPatria, Ambiente) {
        let ambiente = try ambiente ?? Ambiente()
        let schermata = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        monta(schermata)
        try await attendi("la patria si carica") { self.lettura(schermata).contains("Riserve") }
        return (schermata, ambiente)
    }

    /// L'ambiente con stagioni di una giornata sola. I valori si cambiano per la via che il gioco
    /// dà a chi li mette a punto — il file nella cartella Documenti (00 §15.4) —, non per un canale
    /// di prova; la cartella si rimuove a fine prova, e il prossimo avvio la ricopia dalla fabbrica.
    private func ambienteConStagioniDiUnaGiornata() throws -> Ambiente {
        _ = try Ambiente()
        let url = Ambiente.cartellaValori.appendingPathComponent("regno.json")
        var valori = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        valori["giornate_per_stagione"] = 1
        try JSONSerialization.data(withJSONObject: valori).write(to: url)
        addTeardownBlock { try? FileManager.default.removeItem(at: Ambiente.cartellaValori) }
        let ambiente = try Ambiente()
        XCTAssertEqual(ambiente.valoriRegno.giornatePerStagione, 1)
        XCTAssertFalse(ambiente.ripiegoSuFabbrica, "i valori modificati in Documenti si caricano")
        return ambiente
    }

    // MARK: - La patria com'è letta (00 §11.5, 02 §8.7.2)

    func test_01_5_6_10_la_patria_si_legge_in_ordine_data_riserve_forze_comandi() async throws {
        Fuoco.azzeraRegistro()
        let (schermata, _) = try await patria()
        XCTAssertEqual(lettura(schermata), [
            "Patria",
            "Anno 1, primavera",
            "Nessun fronte aperto quest'anno",
            "Riserve",
            "monete di bronzo: 20", "uomini: 2", "metalli: 3", "materiale da costruzione: 3", "animali: 1",
            "Forze",
            "Corvo, gruppo armato: 6 atomi di fanteria leggera. Parte col prossimo fronte",
            "Lupo, gruppo armato: 18 atomi di fanteria leggera, 8 atomi di fanteria pesante. Parte col prossimo fronte",
            "Falco, gruppo armato: 24 atomi di fanteria pesante, 12 atomi di cavalleria manovrata. Parte col prossimo fronte",
            "Orso, formazione di ricognizione: 3 atomi di fanteria leggera. Parte col prossimo fronte",
            "Cervo, formazione non armata: 4 atomi di fanteria leggera. Parte col prossimo fronte",
            // IL MONDO (progetto d'insieme §4.4, §5.5; incarico 38): ciò che il regno possiede oltre la patria, e
            // il livello di difficoltà. I fronti dell'anno hanno la loro sezione quando ce ne sono.
            "Territori",
            "Nessun territorio preso: hai la sola patria",
            "Difficoltà media",
            // Le notizie sull'avversario stanno sempre qui, dopo le forze e prima dei comandi (02 §6.5.8;
            // incarico 33): il primo anno, prima dell'inverno, non ne sono ancora arrivate.
            "Notizie sull'avversario",
            "Nessuna notizia sull'avversario: arrivano con l'inverno",
            // I fronti si aprono dalla schermata delle campagne (01 §5.6.10): la patria vi porta.
            "Campagne",
            "Compra scorte e derrate. Costa: monete di bronzo 10 su 20. Fino all'inverno chi lascia i propri rifornimenti porta 5 giorni di viveri in più.",
            "Attendi l'inverno",
            "Registro della patria",
            "Torna all'inizio",
        ])
        // Ogni elemento è agganciabile: dentro lo schermo, o dentro la colonna che scorre.
        let schermo = try XCTUnwrap(schermata.view.window).bounds
        for nodo in LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any) {
            XCTAssertNil(LettoreAccessibilita.motivoNonAgganciabile(nodo, schermo: schermo),
                         "«\(LettoreAccessibilita.etichetta(di: nodo))»")
        }
        // Il fuoco d'apertura va al titolo, alla comparsa.
        XCTAssertEqual(Fuoco.registro, [.schermataAperta])
        XCTAssertEqual(LettoreAccessibilita.etichetta(di: try XCTUnwrap(Fuoco.ultimoBersaglio as? NSObject)), "Patria")
        // Il tocco magico dà l'informazione di stato; il gesto di fuga risale.
        XCTAssertEqual(schermata.informazioneDiStatoPerProva(), "Anno 1, primavera. Nessun fronte aperto quest'anno")
        var uscito = false
        schermata.alTermine = { uscito = true }
        XCTAssertTrue(schermata.accessibilityPerformEscape())
        XCTAssertTrue(uscito)
    }

    // MARK: - L'inverno (01 §5.9.1, 02 §8.7)

    func test_01_5_9_l_inverno_il_costo_sulla_riserva_la_spesa_e_il_fuoco_che_non_si_muove() async throws {
        let (schermata, ambiente) = try await patria()
        ambiente.segnali.azzeraAnnunciPronunciati()
        Fuoco.azzeraRegistro()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("arriva l'inverno") { self.lettura(schermata).contains("Anno 1, inverno, schermata 1 di 4") }
        // Le notizie sull'avversario stanno fra le forze e i lavori, sotto la propria intestazione: le
        // prova `InvernoDegliAvversariInterfacciaTest`; qui si legge tutto il resto, nell'ordine.
        let letta = lettura(schermata)
        XCTAssertEqual(letta.filter { $0.hasPrefix("Sul fronte ") }.count, 5, "una notizia per territorio: sono cinque (incarico 38)")
        XCTAssertEqual(letta.filter { $0.hasPrefix("In riserva, ") }.count, 1, "la riserva ha la sua notizia (incarico 37)")
        XCTAssertEqual(letta.filter { !$0.hasPrefix("Sul fronte ") && !$0.hasPrefix("In riserva, ") && $0 != "Notizie sull'avversario" }, [
            "Patria",
            "Anno 1, inverno, schermata 1 di 4",
            "Quest'anno nessun fronte",
            "Riserve",
            "monete di bronzo: 145", "uomini: 26", "metalli: 33", "materiale da costruzione: 33", "animali: 13",
            // Il mantenimento che il gioco ha prelevato da sé, dichiarato nella prima schermata
            // (01 §4.14.1.1): 75 monete per i 75 atomi dei sette reparti, una per atomo (incarico 37).
            "Mantenimento dell'esercito, prelevato all'inizio dell'inverno: monete di bronzo 75",
            "Forze",
            "Corvo, gruppo armato: 6 atomi di fanteria leggera. Parte col prossimo fronte",
            "Lupo, gruppo armato: 18 atomi di fanteria leggera, 8 atomi di fanteria pesante. Parte col prossimo fronte",
            "Falco, gruppo armato: 24 atomi di fanteria pesante, 12 atomi di cavalleria manovrata. Parte col prossimo fronte",
            "Orso, formazione di ricognizione: 3 atomi di fanteria leggera. Parte col prossimo fronte",
            "Cervo, formazione non armata: 4 atomi di fanteria leggera. Parte col prossimo fronte",
            "Territori",
            "Nessun territorio preso: hai la sola patria",
            "Difficoltà media",
            "Lavori da ordinare",
            // Le linguette, dalla più lunga alla più breve (01 §5.9.1.3); ogni voce dichiara quando
            // sarà pronta, non quanto dura (01 §5.9.1.4).
            "Lavori lunghi",
            "Leva di cavalleria manovrata. Costa: monete di bronzo 72 su 145, uomini 6 su 26, metalli 6 su 33, animali 6 su 13. 6 atomi, pronta in estate.",
            "Lavori di media durata",
            "Leva di fanteria pesante. Costa: monete di bronzo 64 su 145, uomini 8 su 26, metalli 16 su 33. 8 atomi, pronta in primavera.",
            // La fortezza (01 §5.14.3.7; incarico 42): senza un territorio preso dice perché non si può.
            "Fortezza. Non hai territori da fortificare: se ne prendono combattendo. Costa: monete di bronzo 30 su 145, materiale da costruzione 30 su 33. Sul fronte di quel territorio avrai un secondo quartier generale verso il centro della mappa, con una sua guarnigione dentro le mura: chi ti attacca deve prenderli tutti e due. Pronta in primavera, resta per sempre al territorio.",
            "Lavori brevi",
            "Leva di fanteria leggera. Costa: monete di bronzo 30 su 145, uomini 6 su 26, metalli 3 su 33. 6 atomi, pronta in primavera.",
            "Addestramento mirato. Si sceglie il reparto. Accresce la capacità offensiva del reparto, pronto in primavera.",
            "Mantenimento dell'addestramento mirato. Nessun reparto disponibile. Conserva il miglioramento del reparto per un altro anno, pronto in primavera.",
            // Le acquisizioni della fase arcaica (01 §2.8.2.3; incarico 41), dopo le voci che c'erano.
            "Ferro come materiale ordinario. Costa: monete di bronzo 40 su 145, metalli 4 su 33, materiale da costruzione 9 su 33. Ogni leva costa il 50 per cento di metalli in meno. Vale dalla primavera e per sempre.",
            "Cavalleria montata. Costa: monete di bronzo 40 su 145, animali 4 su 13. La leva di cavalleria costa il 25 per cento in meno. Vale dalla primavera e per sempre.",
            "Rete di stazioni e staffette. Costa: monete di bronzo 35 su 145, materiale da costruzione 11 su 33, animali 2 su 13. Chi chiami dalla patria arriva 2 giornate prima. Vale dalla primavera e per sempre.",
            "Carico animale migliorato. Costa: monete di bronzo 35 su 145, animali 4 su 13. Chi lascia i propri rifornimenti porta 3 giorni di viveri in più. Vale dalla primavera e per sempre.",
            "Corpo permanente. Costa: monete di bronzo 45 su 145. Il mantenimento delle forze costa il 20 per cento in meno. Vale dalla primavera e per sempre.",
            "Lavori ordinati",
            "Nessun lavoro ordinato in questo inverno",
            "Annulla l'ultima spesa",
            "Azzera le spese di questa schermata",
            // La difficoltà si cambia d'inverno (progetto d'insieme §5.5); le campagne, d'inverno, vengono dopo i lavori.
            "Cambia la difficoltà",
            "Prosegui alla schermata 2 di 4",
            "Campagne",
            "Registro della patria",
            "Torna all'inizio",
        ])
        // L'inverno si annuncia, e subito dopo le notizie che arrivano con la prima schermata (incarico 33).
        let annunciDellInverno = ambiente.segnali.annunciPronunciati.map(\.testo)
        XCTAssertEqual(annunciDellInverno.first,
            "Comincia l'inverno dell'anno 1. Entrate: monete di bronzo 200, uomini 24, metalli 30, "
            + "materiale da costruzione 30, animali 12. Mantenimento dell'esercito: monete di bronzo 75.")
        XCTAssertEqual(annunciDellInverno.count, 2, "\(annunciDellInverno)")
        XCTAssertTrue(annunciDellInverno.last?.hasPrefix("Notizie sull'avversario: atomi in armi, comprese le leve per la primavera. ") == true)
        // L'inverno è una schermata nuova: il fuoco va in testa, alla data.
        XCTAssertEqual(Fuoco.registro, [.schermataAperta])
        XCTAssertEqual(LettoreAccessibilita.etichetta(di: try XCTUnwrap(Fuoco.ultimoBersaglio as? NSObject)),
                       "Anno 1, inverno, schermata 1 di 4")

        // Una spesa: gli elementi restano gli stessi, si aggiornano sul posto, e il fuoco non si muove.
        let pesante = "Leva di fanteria pesante. Costa: monete di bronzo 64 su 145, uomini 8 su 26, metalli 16 su 33. 8 atomi, pronta in primavera."
        let pulsantePrima = try elemento(pesante, in: schermata)
        let riservaPrima = try elemento("metalli: 33", in: schermata)
        Fuoco.azzeraRegistro()
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi(pesante, in: schermata)
        try await attendi("la spesa si vede") { self.lettura(schermata).contains("metalli: 17") }
        XCTAssertEqual(Fuoco.registro, [], "aggiornato un valore in una schermata di gestione, il fuoco non si muove (00 §11.3)")
        XCTAssertTrue(try elemento("metalli: 17", in: schermata) === riservaPrima, "l'elemento è lo stesso, aggiornato sul posto")
        let pesanteDopo = "Leva di fanteria pesante. Costa: monete di bronzo 64 su 81, uomini 8 su 18, metalli 16 su 17. 8 atomi, pronta in primavera."
        XCTAssertTrue(try elemento(pesanteDopo, in: schermata) === pulsantePrima)
        XCTAssertTrue(lettura(schermata).contains("Leva di fanteria pesante, pronta in primavera"))
        XCTAssertFalse(lettura(schermata).contains("Nessun lavoro ordinato in questo inverno"))
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo),
                       ["Leva di fanteria pesante ordinata: pronta in primavera."])

        // Una seconda leva pesante: poi né le monete né i metalli bastano più, e la voce lo dice prontamente
        // (col mantenimento a una moneta per atomo restano 17 monete: incarico 37).
        try premi(pesanteDopo, in: schermata)
        try await attendi("la seconda spesa si vede") { self.lettura(schermata).contains("metalli: 1") }
        let impedita = "Leva di fanteria pesante. Non si può ordinare: mancano monete di bronzo, mancano metalli. "
            + "Costa: monete di bronzo 64 su 17, uomini 8 su 10, metalli 16 su 1. 8 atomi, pronta in primavera."
        XCTAssertTrue(lettura(schermata).contains(impedita), "\(lettura(schermata))")
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi(impedita, in: schermata)
        try await attendi("il rifiuto si annuncia") { !ambiente.segnali.annunciPronunciati.isEmpty }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo), ["Non si può ordinare: mancano monete di bronzo, mancano metalli."])
        XCTAssertTrue(lettura(schermata).contains("metalli: 1"), "un comando respinto non cambia nulla")

        // L'annullamento ritira l'ultima spesa; l'azzeramento tutte quelle della schermata.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Annulla l'ultima spesa", in: schermata)
        try await attendi("l'annullamento si vede") { self.lettura(schermata).contains("metalli: 17") }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo),
                       ["Leva di fanteria pesante: ordine annullato, risorse restituite."])
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Azzera le spese di questa schermata", in: schermata)
        try await attendi("l'azzeramento si vede") { self.lettura(schermata).contains("metalli: 33") }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo), ["Spese della schermata azzerate: 1 ordine ritirato"])
        XCTAssertTrue(lettura(schermata).contains("Nessun lavoro ordinato in questo inverno"))
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Annulla l'ultima spesa", in: schermata)
        try await attendi("il vuoto si dichiara") { !ambiente.segnali.annunciPronunciati.isEmpty }
        try premi("Azzera le spese di questa schermata", in: schermata)
        try await attendi("il vuoto si dichiara") { ambiente.segnali.annunciPronunciati.count == 2 }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo),
                       ["Nessuna spesa da annullare in questa schermata", "Nessuna spesa da azzerare in questa schermata"])
        XCTAssertEqual(Fuoco.registro, [], "né la spesa né l'annullamento spostano il fuoco")
    }

    func test_01_5_9_1_le_quattro_schermate_e_la_primavera_con_le_reclute() async throws {
        let (schermata, ambiente) = try await patria()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("arriva l'inverno") { self.lettura(schermata).contains("Prosegui alla schermata 2 di 4") }
        try premi("Leva di fanteria leggera. Costa: monete di bronzo 30 su 145, uomini 6 su 26, metalli 3 su 33. 6 atomi, pronta in primavera.", in: schermata)
        try await attendi("la leva si vede") { self.lettura(schermata).contains("uomini: 20") }
        /// Le voci da ordinare, per nome e nell'ordine in cui si leggono; e, per le tre leve, la
        /// stagione in cui la voce dichiara che sarà pronta.
        func voci() -> [String] {
            lettura(schermata).filter { $0.contains("pronta in ") || $0.contains("pronto in ") }
                .filter { !$0.contains(", pronta in") || $0.contains("Costa:") }
                .filter { $0.contains(". ") }
                .map { String($0.prefix(while: { $0 != "." })) }
        }
        func pronta(_ leva: String) throws -> String {
            let voce = try XCTUnwrap(lettura(schermata).first { $0.hasPrefix(leva + ". ") }, leva)
            return String(try XCTUnwrap(voce.components(separatedBy: "pronta in ").last).dropLast())
        }
        let vociDellaPrima = voci()
        XCTAssertEqual(vociDellaPrima, ["Leva di cavalleria manovrata", "Leva di fanteria pesante",
                                        "Leva di fanteria leggera", "Addestramento mirato",
                                        "Mantenimento dell'addestramento mirato"])
        // Con la mantenimento prelevato soltanto nella prima schermata.
        XCTAssertTrue(lettura(schermata).contains { $0.hasPrefix("Mantenimento dell'esercito, prelevato") })
        // Quando sarà pronto ciò che si ordina, schermata per schermata (01 §5.9.1.3, §5.9.1.4): chi
        // ordina tardi una cosa lunga la riceve a campagna aperta.
        let attese: [Int: [String]] = [1: ["estate", "primavera", "primavera"], 2: ["estate", "estate", "primavera"],
                                       3: ["estate", "estate", "primavera"], 4: ["autunno", "estate", "estate"]]
        func stagioniDichiarate() throws -> [String] {
            [try pronta("Leva di cavalleria manovrata"), try pronta("Leva di fanteria pesante"),
             try pronta("Leva di fanteria leggera")]
        }
        XCTAssertEqual(try stagioniDichiarate(), attese[1])

        for stazione in 2...4 {
            ambiente.segnali.azzeraAnnunciPronunciati()
            Fuoco.azzeraRegistro()
            try premi("Prosegui alla schermata \(stazione) di 4", in: schermata)
            try await attendi("si apre la schermata \(stazione)") {
                self.lettura(schermata).contains("Anno 1, inverno, schermata \(stazione) di 4")
            }
            // La schermata si annuncia, e subito dopo le notizie che vi arrivano (01 §5.9.1.1; incarico 33).
            let annunci = ambiente.segnali.annunciPronunciati.map(\.testo)
            XCTAssertEqual(annunci.first, "Inverno, schermata \(stazione) di 4")
            XCTAssertEqual(annunci.count, 2, "\(annunci)")
            XCTAssertTrue(annunci.last?.hasPrefix("Notizie sull'avversario: atomi in armi, comprese le leve per la primavera. Sul fronte del guado, ") == true, "\(annunci)")
            // La struttura non cambia da una schermata all'altra (01 §5.9.1.3): le stesse voci, tutte,
            // nello stesso ordine; cambia soltanto, con la schermata, quando ciascuna sarà pronta.
            XCTAssertEqual(voci(), vociDellaPrima)
            XCTAssertEqual(try stagioniDichiarate(), attese[stazione], "schermata \(stazione)")
            XCTAssertFalse(lettura(schermata).contains { $0.hasPrefix("Mantenimento dell'esercito, prelevato") },
                           "il mantenimento lo dichiara la prima schermata soltanto")
            XCTAssertTrue(lettura(schermata).contains("Leva di fanteria leggera, pronta in primavera"),
                          "il lavoro ordinato resta in elenco per tutto l'inverno")
            // Il fuoco: la schermata è la stessa finché il momento dell'anno non cambia.
            XCTAssertEqual(Fuoco.registro, [])
        }
        XCTAssertTrue(lettura(schermata).contains("Prosegui alla primavera"))

        ambiente.segnali.azzeraAnnunciPronunciati()
        Fuoco.azzeraRegistro()
        try premi("Prosegui alla primavera", in: schermata)
        try await attendi("comincia la primavera") { self.lettura(schermata).contains("Anno 2, primavera") }
        let diPrimavera = ambiente.segnali.annunciPronunciati.map(\.testo)
        // L'annuncio dice le reclute in fila, una frase breve ciascuna (S33l; incarico 37): dove e come
        // entrano lo dicono per intero la riga della formazione e il registro, qui sotto.
        XCTAssertEqual(diPrimavera.first,
            "Comincia la primavera dell'anno 2. Il riporto ha tolto: monete di bronzo 95, uomini 18, metalli 27, "
            + "materiale da costruzione 30, animali 12. Reclute dell'inverno. Lince, 6 atomi di fanteria leggera: "
            + "al fronte in primavera.")
        // Con la primavera arrivano le notizie più nitide (01 §5.9.1.1; incarico 33).
        XCTAssertEqual(diPrimavera.count, 2, "\(diPrimavera)")
        XCTAssertTrue(diPrimavera.last?.hasPrefix("Notizie sull'avversario: atomi in armi, comprese le leve per la primavera. ") == true)
        let letta = lettura(schermata)
        XCTAssertTrue(letta.contains("monete di bronzo: 20"), "avanza un decimo dell'entrata dell'anno (01 §5.5.1.4): \(letta)")
        XCTAssertTrue(letta.contains("uomini: 2"))
        // Le reclute sono una formazione nuova, in coda, col proprio nome; dichiara dove e come
        // entra (incarico 31). Le altre conservano il nome che avevano.
        XCTAssertEqual(letta.filter { $0.contains(", gruppo armato") }, [
            "Corvo, gruppo armato: 6 atomi di fanteria leggera. Parte col prossimo fronte",
            "Lupo, gruppo armato: 18 atomi di fanteria leggera, 8 atomi di fanteria pesante. Parte col prossimo fronte",
            "Falco, gruppo armato: 24 atomi di fanteria pesante, 12 atomi di cavalleria manovrata. Parte col prossimo fronte",
            "Lince, gruppo armato, reclute dell'inverno: 6 atomi di fanteria leggera. Entra sul fronte in primavera, al quartier generale o nella casella libera più vicina",
        ])
        XCTAssertTrue(letta.contains("Campagne"))
        XCTAssertEqual(Fuoco.registro, [.schermataAperta], "la primavera è una schermata nuova")

        // Il registro della patria: i fatti che il giocatore non ha deciso, dal più recente.
        try premi("Registro della patria", in: schermata)
        let registro = try XCTUnwrap(schermata.presentedViewController as? SchermataRegistro)
        registro.loadViewIfNeeded()
        // Le notizie sull'avversario vi entrano anch'esse (incarico 33): le prova `InvernoDegliAvversariInterfacciaTest`.
        XCTAssertEqual(lettura(registro).filter { !$0.contains(": Sul fronte ") && !$0.contains(": In riserva, ") }, [
            "Registro della patria",
            "Anno 2, primavera: Lince nasce dalle reclute dell'inverno, con 6 atomi di fanteria leggera, ed entra sul fronte in primavera, al quartier generale o nella casella libera più vicina",
            "Anno 2, primavera: comincia la primavera; il riporto ha tolto ciò che eccedeva",
            "Anno 1, inverno: prelevato il mantenimento dell'esercito, monete di bronzo 75",
            "Anno 1, inverno: comincia l'inverno e arriva l'entrata dell'anno",
            "Chiudi il registro",
        ])
    }

    // MARK: - Il fronte aperto dalle campagne (RDA-162, RDA-164; 01 §5.6.10; incarico 38)

    /// Fino alla build 37 la campagna dell'anno si apriva dalla patria. Col mondo (progetto d'insieme §4.3.1;
    /// incarico 38) la patria porta alla schermata delle campagne, e da lì si apre un fronte contro un
    /// territorio e vi si entra: sono i tre livelli di 01 §5.6.10.
    func test_il_fronte_si_apre_dalle_campagne_dichiara_la_stagione_e_torna_alle_campagne() async throws {
        let (schermata, ambiente) = try await patria()
        try premi("Campagne", in: schermata)
        let campagne = try await FlussoDelMondo.campagne(da: schermata)
        try premi("Apri un fronte", in: campagne)
        try await attendi("si apre la scelta del territorio") { campagne.presentedViewController is PannelloAzioni }
        let pannello = try XCTUnwrap(campagne.presentedViewController as? PannelloAzioni)
        XCTAssertEqual(pannello.titolo, "Contro quale territorio?")
        // I tre confini: all'interno e alla capitale non si arriva ancora (progetto d'insieme §4.2). Ogni voce
        // dice la mappa e chi comanda il territorio, con la fama che ha (§5.4): le notizie non sono ancora
        // arrivate, e non le dice.
        XCTAssertEqual(pannello.voci.map(\.titolo), [
            "Il territorio del guado, mappa 8 per 8. Lo comanda Ardan, intraprendente",
            "Il territorio dell'istmo, mappa 6 per 6. Lo comanda Velko, prudente",
            "Il territorio della pianura lunga, mappa 10 per 10. Lo comanda Tisa, irruente",
            "Chiudi il pannello"])
        pannello.dismiss(animated: false)
        try await attendi("il pannello si chiude") { campagne.presentedViewController == nil }

        ambiente.segnali.azzeraAnnunciPronunciati()
        let mappa = try await FlussoDelMondo.apriUnFronte(dalle: campagne, su: "istmo")
        let stato = try XCTUnwrap(mappa.statoPerProva)
        XCTAssertEqual(stato.calendario, CalendarioDiCampagna(anno: 1, giornatePerStagione: 30))
        XCTAssertEqual(stato.gruppi(di: .giocatore).count, 5, "partono tutte le formazioni del regno")
        // Sul fronte ogni gruppo porta il nome che la formazione ha in patria (incarico 31).
        XCTAssertEqual(stato.gruppiOrdinati.filter { $0.parte == .giocatore }.map(\.nome),
                       ["corvo", "lupo", "falco", "orso", "cervo"])
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.map(\.testo).contains("Aperto il fronte dell'istmo"))
        // Il comando d'uscita dice dove porta, e l'informazione di stato dichiara la data.
        XCTAssertTrue(lettura(mappa).contains("Torna alle campagne"))
        XCTAssertFalse(lettura(mappa).contains("Torna all'inizio"))
        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertTrue(mappa.accessibilityPerformMagicTap())
        // In coda, chi comanda il fronte avversario e la fama che ha (progetto d'insieme §5.4; incarico 37). Dopo la
        // data, la previsione del meteo se domani può piovere (01 §12.2.1; incarico 41): viene dal seme della partita.
        let previsione = try XCTUnwrap(stato.meteo).domani.map { "Domani pioggia, possibilità \($0.rawValue). " } ?? ""
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.last?.testo,
                       "Anno 1, primavera, mancano 89 giornate all'inverno. \(previsione)Giorno 1. Nessun gruppo ha ancora agito, sono 5"
                       + ". Comanda l'avversario Velko, ufficiale prudente")
        XCTAssertEqual(stato.regole?.ufficiale, "velko")
        XCTAssertEqual(stato.regole?.edizione, RegoleDiCampagna.edizioneCorrente)

        // Una giornata, poi il ritorno alle campagne: la riga del fronte dice la sua data.
        mappa.chiudiGiornataPerProva()
        try await attendi("la giornata si chiude") { mappa.statoPerProva?.giorno == 2 }
        mappa.dismiss(animated: false)
        await campagne.tornatoPerProva(dal: "istmo")
        let delleCampagne = lettura(campagne)
        XCTAssertTrue(delleCampagne.contains { $0.hasPrefix("Aperto il fronte dell'istmo: primavera, giorno 2 di 90") }, "\(delleCampagne)")
        XCTAssertTrue(delleCampagne.contains("Entra nel fronte dell'istmo"))
        XCTAssertTrue(delleCampagne.contains("Chiama una formazione sul fronte dell'istmo"))
        // E in patria: la data è quella del fronte, il fronte è nei fronti dell'anno, e l'inverno non si attende.
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)
        try await attendi("la patria si rilegge") { self.lettura(schermata).contains("Anno 1, primavera, giorno 2 di 90") }
        let letta = lettura(schermata)
        XCTAssertTrue(letta.contains("Un fronte aperto"), "\(letta)")
        XCTAssertTrue(letta.contains { $0.hasPrefix("Aperto il fronte dell'istmo: primavera, giorno 2 di 90") }, "\(letta)")
        XCTAssertTrue(letta.contains("Campagne"))
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("il rifiuto si annuncia") { !ambiente.segnali.annunciPronunciati.isEmpty }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo), ["c'è un fronte aperto"],
                       "l'inverno non arriva finché un fronte è aperto")
        XCTAssertTrue(lettura(schermata).contains("Anno 1, primavera, giorno 2 di 90"))

        // La ripresa dal giornale: il regno dichiara il fronte aperto e lo ritrova allo stesso giorno.
        let ripresa = SchermataPatria(partita: try await PartitaRegno(riprendi: ambiente))
        monta(ripresa)
        try await attendi("la patria ripresa si carica") { self.lettura(ripresa).contains("Anno 1, primavera, giorno 2 di 90") }
        XCTAssertTrue(lettura(ripresa).contains { $0.hasPrefix("Aperto il fronte dell'istmo: primavera, giorno 2 di 90") })
        let giornoRipreso = await (try FlussoDelMondo.partita(delFronte: "istmo", in: ripresa.partitaPerProva)).stato.giorno
        XCTAssertEqual(giornoRipreso, 2)
    }

    func test_il_fronte_che_l_inverno_conclude_torna_con_la_dichiarazione_e_il_bilancio_ne_nasce() async throws {
        let ambiente = try ambienteConStagioniDiUnaGiornata()
        let (schermata, _) = try await patria(ambiente)
        let (campagne, mappa) = try await FlussoDelMondo.apriUnFronte(da: schermata, su: "pianura_lunga")
        XCTAssertEqual(mappa.statoPerProva?.calendario?.ultimaGiornata, 3)

        ambiente.segnali.azzeraAnnunciPronunciati()
        for giorno in 1...3 {
            mappa.chiudiGiornataPerProva()
            try await attendi("si chiude la giornata \(giorno)") {
                giorno < 3 ? mappa.statoPerProva?.giorno == giorno + 1 : mappa.statoPerProva?.conclusione != nil
            }
        }
        XCTAssertEqual(mappa.statoPerProva?.conclusione, ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: 3))
        let annunci = ambiente.segnali.annunciPronunciati.map(\.testo)
        XCTAssertTrue(annunci.contains("Nuova stagione: estate"), "\(annunci)")
        XCTAssertTrue(annunci.contains("Nuova stagione: autunno"))
        XCTAssertTrue(annunci.contains("È arrivato l'inverno: il fronte è concluso, senza vincitore"))

        // La mappa si chiude da sé e la schermata delle campagne mostra la dichiarazione di conclusione (05 §9.3):
        // fra l'esito e la durata dice ciò che il fronte ha fatto del territorio (progetto d'insieme §4.4).
        try await attendi("compare la dichiarazione di conclusione") { campagne.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(campagne.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        XCTAssertEqual(lettura(dichiarazione), [
            "Fronte concluso",
            "L'inverno ha interrotto la guerra sul fronte della pianura lunga: nessun vincitore",
            "Il territorio della pianura lunga resta all'avversario",
            "Durata: 3 giornate",
            "Battaglie vinte: 0. Battaglie perse: 0",
            "Rientrano in patria: 5 formazioni",
            "Nessun premio: quest'inverno arriva la sola rendita",
            "Torna alle campagne",
        ])
        // Lo slot del fronte ha esaurito il suo compito: l'esito vive nel giornale del regno.
        XCTAssertFalse(FileManager.default.fileExists(atPath: PartitaRegno.cartella(delFronte: "pianura_lunga").path))

        // La dichiarazione prende il fuoco sul proprio titolo, alla comparsa (02 §2.9; incarico 32).
        try await attendi("il fuoco va sul titolo della dichiarazione") {
            Fuoco.registro.last == .schermataAperta && (Fuoco.ultimoBersaglio as? UILabel)?.text == "Fronte concluso"
        }
        Fuoco.azzeraRegistro()
        dichiarazione.chiudiTuttoPerProva()
        try await attendi("si torna alle campagne") { campagne.presentedViewController == nil }
        // Congedata la dichiarazione il fuoco torna in testa alla schermata delle campagne.
        try await attendi("il fuoco torna in testa") { Fuoco.registro == [.schermataAperta] }
        XCTAssertEqual((Fuoco.ultimoBersaglio as? UILabel)?.text, "Campagne")
        let delleCampagne = lettura(campagne)
        XCTAssertTrue(delleCampagne.contains("Interrotto dall'inverno il fronte della pianura lunga, senza vincitore. "
                                             + "Il territorio della pianura lunga resta all'avversario"), "\(delleCampagne)")
        XCTAssertFalse(delleCampagne.contains("Entra nel fronte della pianura lunga"))

        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)
        try await attendi("la patria si rilegge") { self.lettura(schermata).contains("Anno 1, autunno") }
        let letta = lettura(schermata)
        XCTAssertTrue(letta.contains("Interrotto dall'inverno il fronte della pianura lunga, senza vincitore. "
                                     + "Il territorio della pianura lunga resta all'avversario"), "\(letta)")
        XCTAssertTrue(letta.contains("Attendi l'inverno"))

        // L'inverno: il bilancio nasce dall'esito — qui, senza vittorie, la sola rendita.
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("arriva l'inverno") { self.lettura(schermata).contains("Anno 1, inverno, schermata 1 di 4") }
        XCTAssertTrue(lettura(schermata).contains("monete di bronzo: 145"), "la rendita meno il mantenimento")
        try premi("Registro della patria", in: schermata)
        let registro = try XCTUnwrap(schermata.presentedViewController as? SchermataRegistro)
        registro.loadViewIfNeeded()
        XCTAssertEqual(Array(lettura(registro).dropFirst().filter { !$0.contains(": Sul fronte ") && !$0.contains(": In riserva, ") }.prefix(3)), [
            "Anno 1, inverno: prelevato il mantenimento dell'esercito, monete di bronzo 75",
            "Anno 1, inverno: comincia l'inverno e arriva l'entrata dell'anno",
            "Anno 1, autunno: interrotto dall'inverno il fronte della pianura lunga",
        ])
    }

    func test_il_fronte_concluso_a_gioco_chiuso_porta_l_esito_in_patria_alla_ripresa() async throws {
        let ambiente = try ambienteConStagioniDiUnaGiornata()
        let regno = try await PartitaRegno(nuovo: ambiente)
        let aperta = try await regno.apriFronte(su: "pianura_lunga")
        let campagna = try XCTUnwrap(aperta.campagna)
        for _ in 1...3 { try await campagna.chiudiGiornata() }
        let conclusa = await campagna.stato.conclusione
        XCTAssertNotNil(conclusa)
        // Il gioco si chiude qui: il fronte è concluso nel suo giornale, l'esito non è in patria.
        let statoPrima = await regno.stato
        XCTAssertEqual(statoPrima.frontiAperti.map(\.territorio), ["pianura_lunga"])

        // Alla ripresa la patria porta l'esito nel regno e lo dichiara: è la sola conclusione che si dichiara
        // in patria e non nella schermata delle campagne, da cui di norma si entra nel fronte.
        let ripresa = SchermataPatria(partita: try await PartitaRegno(riprendi: ambiente))
        monta(ripresa)
        try await attendi("alla ripresa compare la dichiarazione") { ripresa.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(ripresa.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        XCTAssertEqual(lettura(dichiarazione).first, "Fronte concluso")
        XCTAssertEqual(lettura(dichiarazione).last, "Torna in patria")
        let statoDopo = await ripresa.partitaPerProva.stato
        XCTAssertTrue(statoDopo.frontiAperti.isEmpty)
        XCTAssertEqual(statoDopo.frontiDellAnno.map { $0.esito?.modo }, [.inverno])
        XCTAssertFalse(FileManager.default.fileExists(atPath: PartitaRegno.cartella(delFronte: "pianura_lunga").path))
    }

    // MARK: - Il regno salvato con la build 31 (00 §15.2; incarico 31)

    /// Un regno salvato con la build 31 non si riapre — lo schema del suo giornale è passato da 1 a
    /// 2 —, e l'avvio lo DICE: prima della correzione «Riprendi il regno» non faceva nulla, in
    /// silenzio, e il file veniva troncato. La fixture è il giornale d'oro del regno com'era alla
    /// build 31 (`Codice/Tests/SessioneTest/SalvataggioRegnoBuild31/giornale.jsonl`).
    func test_incarico_31_un_regno_della_build_31_non_si_riapre_e_l_avvio_lo_dichiara() async throws {
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("Codice/Tests/SessioneTest/SalvataggioRegnoBuild31/giornale.jsonl")
        let salvato = try Data(contentsOf: fixture)
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
        try FileManager.default.createDirectory(at: PartitaRegno.cartellaRegno, withIntermediateDirectories: true)
        let giornale = PartitaRegno.cartellaRegno.appendingPathComponent(SessioneRegno.nomeGiornale)
        try salvato.write(to: giornale)
        addTeardownBlock { try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno) }

        let ambiente = try Ambiente()
        let avvio = SchermataAvvio(ambiente: ambiente)
        monta(avvio)
        avvio.viewWillAppear(false)
        XCTAssertEqual(Array(lettura(avvio).prefix(3)), ["WarSense", "Riprendi il regno", "Nuovo regno"])
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Riprendi il regno", in: avvio)
        try await attendi("l'incompatibilità si dichiara") { !ambiente.segnali.annunciPronunciati.isEmpty }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo),
                       ["Il regno salvato è di un formato precedente e non può essere aperto"])
        XCTAssertNil(avvio.presentedViewController, "il regno incompatibile non si apre")
        XCTAssertEqual(try Data(contentsOf: giornale), salvato, "il giornale rifiutato resta com'era")

        // «Nuovo regno» resta la via: ne comincia uno, al posto di quello che non si può aprire. Nasce a un
        // livello di difficoltà, che si sceglie qui (progetto d'insieme §5.5; incarico 38): ogni voce dice che
        // cosa il livello fa.
        try premi("Nuovo regno", in: avvio)
        try await attendi("si apre la scelta della difficoltà") { avvio.presentedViewController is PannelloAzioni }
        let scelta = try XCTUnwrap(avvio.presentedViewController as? PannelloAzioni)
        XCTAssertEqual(scelta.titolo, "Con quale difficoltà?")
        XCTAssertEqual(scelta.voci.map(\.titolo), [
            "Difficoltà facile: il regno avversario riceve 70 centesimi della rendita dei suoi territori",
            "Difficoltà media: il regno avversario riceve 100 centesimi della rendita dei suoi territori",
            "Difficoltà difficile: il regno avversario riceve 145 centesimi della rendita dei suoi territori",
            "Chiudi il pannello"])
        scelta.attivaPerProva(2)
        try await attendi("si apre la patria") { avvio.presentedViewController is SchermataPatria }
        let patria = try XCTUnwrap(avvio.presentedViewController as? SchermataPatria)
        try await attendi("la patria nuova si carica") { self.lettura(patria).contains("Anno 1, primavera") }
        XCTAssertTrue(lettura(patria).contains("Difficoltà difficile"), "il regno è nato al livello scelto, e la patria lo dice")
        XCTAssertEqual(Giornale.schemaDelRegno(a: giornale), FondazioneRegno.schemaCorrente, "il regno nuovo ha lo schema di oggi")
    }

    // MARK: - L'avvio

    /// LE VOCI D'AVVIO DEI FRONTI DI PROVA DICONO «FRONTE» (incarico 39, chiude S36a; RDA-220): aprono un fronte
    /// solo, fuori dal regno, e nessuna voce dell'avvio dice più «campagna» per ciò che è un fronte — né le tre
    /// che lo aprono, né la ripresa, né i due rifiuti di un salvataggio che non si può riaprire.
    func test_incarico_39_le_voci_d_avvio_dei_fronti_di_prova_dicono_fronte() async throws {
        try? FileManager.default.removeItem(at: PartitaCampagna.cartellaCampagna)
        let ambiente = try Ambiente()
        let avvio = SchermataAvvio(ambiente: ambiente)
        monta(avvio)
        avvio.viewWillAppear(false)
        var voci = lettura(avvio)
        for formato in ["piccola", "media", "grande"] {
            XCTAssertTrue(voci.contains("Nuovo fronte di prova, mappa \(formato)"), "\(voci)")
        }
        XCTAssertFalse(voci.contains("Riprendi il fronte di prova in corso"), "nessun fronte di prova in corso: \(voci)")
        XCTAssertEqual(voci.filter { $0.lowercased().contains("campagn") }, [], "l'avvio non dice «campagna»")

        _ = try await PartitaCampagna(nuova: ambiente, taglia: .piccola)
        avvio.viewWillAppear(false)
        voci = lettura(avvio)
        XCTAssertTrue(voci.contains("Riprendi il fronte di prova in corso"), "\(voci)")
        XCTAssertEqual(voci.filter { $0.lowercased().contains("campagn") }, [], "l'avvio non dice «campagna»")
        // Il salvataggio che non si può riaprire lo dice con le stesse parole.
        let rifiuti = [ambiente.testi.frase("campagna.slot_incompatibile", "0.20.0", "0.21.0").testo,
                       ambiente.testi.frase("campagna.slot_schema_incompatibile").testo]
        for rifiuto in rifiuti {
            XCTAssertTrue(rifiuto.contains("fronte di prova"), "«\(rifiuto)»")
            XCTAssertFalse(rifiuto.lowercased().contains("campagn"), "«\(rifiuto)»")
        }
        try? FileManager.default.removeItem(at: PartitaCampagna.cartellaCampagna)
    }

    func test_l_avvio_offre_il_regno_in_testa_e_la_ripresa_quando_ce_n_e_uno() async throws {
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
        let ambiente = try Ambiente()
        let avvio = SchermataAvvio(ambiente: ambiente)
        monta(avvio)
        avvio.viewWillAppear(false)
        let senza = lettura(avvio)
        XCTAssertEqual(Array(senza.prefix(2)), ["WarSense", "Nuovo regno"])
        XCTAssertFalse(senza.contains("Riprendi il regno"))
        XCTAssertTrue(senza.contains("Nuovo fronte di prova, mappa piccola"), "le campagne di prova restano")

        _ = try await PartitaRegno(nuovo: ambiente)
        avvio.viewWillAppear(false)
        XCTAssertEqual(Array(lettura(avvio).prefix(3)), ["WarSense", "Riprendi il regno", "Nuovo regno"])

        try premi("Riprendi il regno", in: avvio)
        try await attendi("si apre la patria") { avvio.presentedViewController is SchermataPatria }
    }
}
