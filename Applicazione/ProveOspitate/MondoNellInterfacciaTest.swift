import XCTest
import Dati
import Motore
import Sessione
@testable import WarSense

/// IL MONDO ATTRAVERSO L'INTERFACCIA (01 §5.6.9.1, §5.6.9.3, §5.6.10; 02 §6.5.4; progetto d'insieme §4, §5.2,
/// §5.5; cantiere 2; incarico 38): la schermata delle campagne com'è letta, coi territori; due fronti nello
/// stesso anno, l'avviso e il blocco; la chiamata dalla patria; il territorio preso senza difesa e ciò che ne
/// viene; il fronte che l'avversario apre e che si difende chiamando; la difficoltà che si cambia d'inverno; la
/// ripresa dal giornale con più fronti aperti.
@MainActor
final class MondoNellInterfacciaTest: XCTestCase {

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

    private func attendi(_ che: String = "", giri: Int = 500, file: StaticString = #filePath, line: UInt = #line,
                         _ condizione: () -> Bool) async throws {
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

    private func patria(_ ambiente: Ambiente? = nil) async throws -> (SchermataPatria, Ambiente) {
        let ambiente = try ambiente ?? Ambiente()
        let schermata = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        monta(schermata)
        try await attendi("la patria si carica") { self.lettura(schermata).contains("Riserve") }
        return (schermata, ambiente)
    }

    /// L'ambiente coi valori del regno cambiati per la via che il gioco dà a chi li mette a punto: il file nella
    /// cartella Documenti (00 §15.4). La cartella si rimuove a fine prova.
    private func ambiente(conIlRegno modifica: (inout [String: Any]) -> Void) throws -> Ambiente {
        _ = try Ambiente()
        let url = Ambiente.cartellaValori.appendingPathComponent("regno.json")
        var valori = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        modifica(&valori)
        try JSONSerialization.data(withJSONObject: valori).write(to: url)
        let ambiente = try Ambiente()
        XCTAssertFalse(ambiente.ripiegoSuFabbrica, "i valori modificati in Documenti si caricano")
        return ambiente
    }

    /// Il regno in cui il guado non ha nulla in armi a difenderlo, e il governo avversario contrattacca anche
    /// con una riserva piccola: ciò che serve a vedere, senza giocare una campagna intera, il territorio preso
    /// senza difesa e il fronte che l'avversario apre per riprenderlo.
    private func ambienteColGuadoIndifeso() throws -> Ambiente {
        try ambiente { valori in
            var avversari = valori["avversari"] as! [String: Any]
            avversari["forze_iniziali"] = (avversari["forze_iniziali"] as! [[String: Any]]).filter {
                !($0["fronte"] as? String == "guado" && $0["categoria"] as? String == "armato")
            }
            avversari["soglia_del_contrattacco"] = 0.1
            valori["avversari"] = avversari
        }
    }

    /// Chiude una giornata sulla mappa e attende che il calendario del fronte sia avanzato.
    private func chiudi(_ mappa: SchermataMappaCampagna, finoA giorno: Int, riga: UInt = #line) async throws {
        mappa.chiudiGiornataPerProva()
        try await attendi("si arriva alla giornata \(giorno)", line: riga) { mappa.statoPerProva?.giorno == giorno }
        if mappa.statoPerProva?.giorno != giorno, let stato = mappa.statoPerProva {
            print("MONDO-NELL-INTERFACCIA giornata non raggiunta: giorno=\(stato.giorno) conclusione=\(String(describing: stato.conclusione)) "
                  + "in_sospeso=\(stato.battaglieInSospeso.count) bloccato=\(stato.eBloccato) limite=\(String(describing: stato.limiteDelGiorno)) "
                  + "gruppi=\(stato.gruppiOrdinati.map { "\($0.parte.rawValue):\($0.nome ?? "-")@\($0.posizione.riga),\($0.posizione.colonna)" })")
        }
    }

    // MARK: - 01 §5.6.10: la schermata delle campagne

    func test_01_5_6_10_la_schermata_delle_campagne_si_legge_in_ordine_e_dice_il_mondo() async throws {
        Fuoco.azzeraRegistro()
        let (schermata, ambiente) = try await patria()
        try premi("Campagne", in: schermata)
        let campagne = try await FlussoDelMondo.campagne(da: schermata)
        let rendita = "monete di bronzo 45, uomini 5, metalli 7, materiale da costruzione 7, animali 3"
        XCTAssertEqual(lettura(campagne), [
            "Campagne",
            // L'informazione di stato complessiva sta in testa (01 §5.6.10.1).
            "Campagna contro il regno avversario. Nessun fronte aperto",
            "Fronti dell'anno",
            "Nessun fronte aperto",
            "Apri un fronte",
            // IL MONDO (progetto d'insieme §4.1, §4.2, §5.4): di chi è ogni territorio, chi lo comanda e con che
            // fama, che cosa rende, come vi si arriva.
            "Territori",
            "Il territorio del guado è dell'avversario, e lo comanda Ardan, intraprendente. Rendita: " + rendita
                + ". È di confine: lo attacchi dalla patria",
            "Il territorio dell'istmo è dell'avversario, e lo comanda Velko, prudente. Rendita: " + rendita
                + ". È di confine: lo attacchi dalla patria",
            "Il territorio della pianura lunga è dell'avversario, e lo comanda Tisa, irruente. Rendita: " + rendita
                + ". È di confine: lo attacchi dalla patria",
            "Il territorio della selva è dell'avversario, e lo comanda Odran, intraprendente. Rendita: monete di bronzo 55, "
                + "uomini 7, metalli 8, materiale da costruzione 8, animali 3. Non lo puoi ancora attaccare: prima va preso "
                + "il territorio del guado, il territorio dell'istmo o il territorio della pianura lunga",
            "Il territorio della capitale è dell'avversario, e lo comanda Sevra, prudente. Rendita: monete di bronzo 90, "
                + "uomini 11, metalli 14, materiale da costruzione 14, animali 5. Non lo puoi ancora attaccare: prima va preso "
                + "il territorio della selva",
            "Torna in patria",
        ])
        // Ogni elemento è agganciabile: dentro lo schermo, o dentro la colonna che scorre.
        let schermo = try XCTUnwrap(campagne.view.window).bounds
        for nodo in LettoreAccessibilita.ordineDiLettura(radice: campagne.view as Any) {
            XCTAssertNil(LettoreAccessibilita.motivoNonAgganciabile(nodo, schermo: schermo),
                         "«\(LettoreAccessibilita.etichetta(di: nodo))»")
        }
        // Il tocco magico dà l'informazione di stato complessiva; il gesto di fuga risale in patria (02 §6.7).
        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertTrue(campagne.accessibilityPerformMagicTap())
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.last?.testo, "Campagna contro il regno avversario. Nessun fronte aperto")
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)
        XCTAssertNil(schermata.presentedViewController)
        XCTAssertEqual(LettoreAccessibilita.etichetta(di: try XCTUnwrap(Fuoco.ultimoBersaglio as? NSObject)), "Campagne",
                       "tornando, il fuoco è sul comando da cui si era partiti")
    }

    // MARK: - 01 §5.6.9.1, §5.6.9.3: due fronti, l'avviso e il blocco

    func test_01_5_6_9_due_fronti_nello_stesso_anno_l_avviso_il_blocco_e_lo_sblocco() async throws {
        let (schermata, ambiente) = try await patria()
        let scarto = try XCTUnwrap(ambiente.valoriRegno.mondo).scartoMassimoFraIFronti
        let avviso = try XCTUnwrap(ambiente.valoriRegno.mondo?.avvisoDelloScarto)
        // Falco resta in patria: col primo fronte partono gli altri; poi Falco apre il secondo da sola.
        await schermata.cambiaDestinazionePerProva(di: "falco")
        let (campagne, guado) = try await FlussoDelMondo.apriUnFronte(da: schermata, su: "guado")
        XCTAssertEqual(Set(guado.statoPerProva?.gruppi(di: .giocatore).map(\.nome) ?? []), ["corvo", "lupo", "orso", "cervo"])
        try await FlussoDelMondo.esci(dalla: guado, alle: campagne)
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)
        // In patria Falco è ancora un comando: la si destina a partire, col prossimo fronte.
        await schermata.cambiaDestinazionePerProva(di: "falco")
        let (_, istmo) = try await FlussoDelMondo.apriUnFronte(da: schermata, su: "istmo")
        XCTAssertEqual(istmo.statoPerProva?.gruppi(di: .giocatore).map(\.nome), ["falco"])
        XCTAssertEqual(istmo.statoPerProva?.giorno, 1)
        let aperti = try await schermata.partitaPerProva.frontiAperti()
        XCTAssertEqual(aperti.map(\.territorio), ["guado", "istmo"])

        // L'istmo va avanti da solo. Finché è lontano dal limite non dice nulla dello scarto; a tre giornate
        // dal blocco AVVISA, una volta per giornata; al limite si BLOCCA, e dice quale fronte è rimasto indietro.
        ambiente.segnali.azzeraAnnunciPronunciati()
        for giorno in 2...(scarto - avviso) { try await chiudi(istmo, finoA: giorno) }
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertFalse(ambiente.segnali.annunciPronunciati.contains { $0.testo.contains("si blocca") || $0.testo.hasPrefix("Fronte bloccato") },
                       "lontano dal limite la mappa non parla dello scarto: \(ambiente.segnali.annunciPronunciati.map(\.testo))")
        // Da qui le giornate si chiudono con l'ORDINE dato all'ultimo gruppo, che le chiude da sé (01 §5.6.0.6): è
        // il modo ordinario, e l'avviso e il blocco si sentono lo stesso, in coda ai fatti della giornata. Fino
        // all'incarico 38 li dichiarava soltanto il comando di chiusura (partita con VoiceOver: non si sentivano).
        let falco = try XCTUnwrap(istmo.statoPerProva?.gruppi(di: .giocatore).first)
        for avanti in (scarto - avviso)..<scarto {
            ambiente.segnali.azzeraAnnunciPronunciati()
            await istmo.eseguiPerProva(.presidio(gruppo: falco.id))
            XCTAssertEqual(istmo.statoPerProva?.giorno, avanti + 1, "l'ordine dell'unico gruppo chiude la giornata")
            let atteso = "Questo fronte è avanti di \(avanti) giornate sul fronte del guado: a \(scarto) si blocca"
            try await attendi("l'avviso a \(avanti) giornate") { ambiente.segnali.annunciPronunciati.contains { $0.testo == atteso } }
            let detti = ambiente.segnali.annunciPronunciati.map(\.testo)
            XCTAssertLessThan(try XCTUnwrap(detti.firstIndex { $0.contains("comincia il giorno \(avanti + 1)") }, "\(detti)"),
                              try XCTUnwrap(detti.firstIndex(of: atteso)), "l'avviso segue la chiusura della giornata: \(detti)")
        }
        ambiente.segnali.azzeraAnnunciPronunciati()
        await istmo.eseguiPerProva(.presidio(gruppo: falco.id))
        XCTAssertEqual(istmo.statoPerProva?.giorno, scarto + 1)
        let blocco = "Fronte bloccato: è avanti di \(scarto) giornate sul fronte del guado, che è rimasto indietro. "
            + "Porta avanti quello, e questo si sblocca"
        try await attendi("il blocco si dichiara") { ambiente.segnali.annunciPronunciati.contains { $0.testo == blocco } }
        XCTAssertEqual(istmo.statoPerProva?.eBloccato, true)
        XCTAssertEqual(istmo.scartoPerProva?.bloccato, true)
        // Sul fronte bloccato il pannello di un gruppo non offre ordini, e DICE PERCHÉ: la frase del blocco. Si
        // apriva con la sola voce di chiusura (partita con VoiceOver dell'incarico 38).
        let casella = try XCTUnwrap(istmo.elementiPerProva[falco.posizione])
        XCTAssertTrue(casella.accessibilityActivate())
        try await attendi("si apre il pannello del gruppo") { istmo.presentedViewController is PannelloAzioni }
        let pannello = try XCTUnwrap(istmo.presentedViewController as? PannelloAzioni)
        XCTAssertEqual(pannello.messaggio, blocco)
        XCTAssertEqual(pannello.voci.map(\.titolo), ["Chiudi il pannello"], "nessun ordine, e la sola uscita")
        pannello.dismiss(animated: false)
        try await attendi("il pannello si chiude") { istmo.presentedViewController == nil }
        // Bloccato: la giornata non si chiude, e il rifiuto dice la ragione — non è un malfunzionamento (02 §6.5.4.2).
        ambiente.segnali.azzeraAnnunciPronunciati()
        istmo.chiudiGiornataPerProva()
        try await attendi("il rifiuto dice il blocco") { ambiente.segnali.annunciPronunciati.contains { $0.testo == blocco } }
        XCTAssertEqual(istmo.statoPerProva?.giorno, scarto + 1, "sul fronte bloccato nessuna giornata si chiude")
        // L'informazione di stato della mappa lo dice in coda.
        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertTrue(istmo.accessibilityPerformMagicTap())
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.last?.testo
            .contains("Bloccato: è avanti di \(scarto) giornate sul fronte del guado, che è rimasto indietro") == true,
                      ambiente.segnali.annunciPronunciati.last?.testo ?? "")

        // La schermata delle campagne li mostra insieme: quale è bloccato, quale è rimasto indietro.
        let campagneAncora = try XCTUnwrap(schermata.presentedViewController as? SchermataCampagne)
        try await FlussoDelMondo.esci(dalla: istmo, alle: campagneAncora)
        var righe = lettura(campagneAncora)
        XCTAssertTrue(righe.contains("Campagna contro il regno avversario. 2 fronti aperti"), "\(righe)")
        XCTAssertTrue(righe.contains { $0.hasPrefix("Aperto il fronte del guado: primavera, giorno 1 di 90") && $0.hasSuffix("È il fronte più indietro") }, "\(righe)")
        XCTAssertTrue(righe.contains { $0.hasPrefix("Aperto il fronte dell'istmo: primavera, giorno \(scarto + 1) di 90")
            && $0.hasSuffix("Bloccato: è avanti di \(scarto) giornate sul fronte del guado, che è rimasto indietro") }, "\(righe)")
        // Entrando nel fronte bloccato, lo dichiara subito (01 §5.6.9.3).
        ambiente.segnali.azzeraAnnunciPronunciati()
        var mappa = try await FlussoDelMondo.entra(dalle: campagneAncora, nel: "istmo")
        try await attendi("entrando dichiara il blocco") { ambiente.segnali.annunciPronunciati.contains { $0.testo == blocco } }
        try await FlussoDelMondo.esci(dalla: mappa, alle: campagneAncora)

        // Portato avanti il guado di una giornata, l'istmo si sblocca.
        mappa = try await FlussoDelMondo.entra(dalle: campagneAncora, nel: "guado")
        try await chiudi(mappa, finoA: 2)
        try await FlussoDelMondo.esci(dalla: mappa, alle: campagneAncora)
        righe = lettura(campagneAncora)
        XCTAssertTrue(righe.contains { $0.hasPrefix("Aperto il fronte dell'istmo") && $0.hasSuffix("È avanti di \(scarto - 1) giornate sul fronte del guado, il più indietro") }, "\(righe)")
        mappa = try await FlussoDelMondo.entra(dalle: campagneAncora, nel: "istmo")
        XCTAssertEqual(mappa.statoPerProva?.eBloccato, false)
        try await chiudi(mappa, finoA: scarto + 2)

        // LA RIPRESA DAL GIORNALE: il regno ritrova i due fronti, ciascuno alla sua giornata, e il limite di ciascuno.
        let ripresa = try await PartitaRegno(riprendi: ambiente)
        let ripresi = try await ripresa.frontiAperti()
        XCTAssertEqual(ripresi.map(\.territorio), ["guado", "istmo"])
        let giornate = [await ripresi[0].partita.stato.giorno, await ripresi[1].partita.stato.giorno]
        XCTAssertEqual(giornate, [2, scarto + 2])
        let limite = await ripresi[1].partita.stato.limiteDelGiorno
        XCTAssertEqual(limite, 2 + scarto, "l'istmo è di nuovo al limite che il guado gli dà")
        // E la patria dice la data del più indietro, che è quella che comanda (01 §5.6.10.2).
        let patriaRipresa = SchermataPatria(partita: ripresa)
        monta(patriaRipresa)
        try await attendi("la patria ripresa dice la data del più indietro") {
            self.lettura(patriaRipresa).contains("Anno 1, primavera, giorno 2 di 90: è la data del fronte del guado, il più indietro")
        }
        XCTAssertTrue(lettura(patriaRipresa).contains("2 fronti aperti"))
    }

    // MARK: - Progetto d'insieme §5.2: la chiamata dalla patria

    func test_progetto_5_2_la_chiamata_dalla_patria_dalla_scelta_all_arrivo() async throws {
        let (schermata, ambiente) = try await patria()
        let viaggio = try XCTUnwrap(ambiente.valoriRegno.giornateDiViaggio)
        await schermata.cambiaDestinazionePerProva(di: "falco")
        let (campagne, mappa) = try await FlussoDelMondo.apriUnFronte(da: schermata, su: "istmo")
        try await chiudi(mappa, finoA: 2)
        try await FlussoDelMondo.esci(dalla: mappa, alle: campagne)

        // La scelta: le formazioni che sono in patria, ciascuna con ciò che ha.
        try premi("Chiama una formazione sul fronte dell'istmo", in: campagne)
        try await attendi("si apre la scelta della formazione") { campagne.sceltaPerProva != nil }
        let scelta = try XCTUnwrap(campagne.sceltaPerProva)
        scelta.loadViewIfNeeded()
        XCTAssertEqual(scelta.pulsantiVoci.map { $0.title(for: .normal) ?? "" },
                       ["Falco, gruppo armato: 24 atomi di fanteria pesante, 12 atomi di cavalleria manovrata. Resta in patria"])
        XCTAssertTrue(lettura(scelta).contains("Quale formazione chiami sul fronte dell'istmo?"))
        ambiente.segnali.azzeraAnnunciPronunciati()
        scelta.pulsantiVoci[0].sendActions(for: .touchUpInside)
        let annuncio = "Falco è chiamato sul fronte dell'istmo: arriva al quartier generale fra \(viaggio) giornate."
        try await attendi("la chiamata si annuncia") { ambiente.segnali.annunciPronunciati.contains { $0.testo == annuncio } }
        try await attendi("la scelta si chiude") { campagne.presentedViewController == nil }
        // La riga del fronte lo dice sul posto: chi è in viaggio, e quando arriva.
        try await attendi("la riga del fronte dice chi è in viaggio") {
            self.lettura(campagne).contains { $0.hasPrefix("Aperto il fronte dell'istmo")
                && $0.contains("In viaggio dalla patria: Falco, che vi arriva al giorno \(2 + viaggio)") }
        }
        // Chiamata una volta, non resta nessuno da chiamare: lo si dice, e nessuna scelta si apre.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Chiama una formazione sul fronte dell'istmo", in: campagne)
        try await attendi("non c'è nessuno da chiamare") {
            ambiente.segnali.annunciPronunciati.contains { $0.testo == "Nessuna formazione in patria da chiamare" }
        }
        XCTAssertNil(campagne.presentedViewController)
        // In patria la riga di Falco dice dov'è.
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)
        let rigaInViaggio = "Falco, gruppo armato: 24 atomi di fanteria pesante, 12 atomi di cavalleria manovrata. "
            + "In viaggio verso il fronte dell'istmo: vi arriva al giorno \(2 + viaggio)"
        try await attendi("la patria dice che Falco è in viaggio") { self.lettura(schermata).contains(rigaInViaggio) }
        // Chi è in viaggio non si destina più: il regno lo rifiuta col suo motivo.
        ambiente.segnali.azzeraAnnunciPronunciati()
        await schermata.cambiaDestinazionePerProva(di: "falco")
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.last?.testo, "la formazione non è in patria")

        // Le giornate del viaggio passano sulla mappa, e Falco arriva: l'arrivo si annuncia, e la mappa la porta.
        let campagneAncora = try await FlussoDelMondo.campagne(da: schermata)
        let fronte = try await FlussoDelMondo.entra(dalle: campagneAncora, nel: "istmo")
        ambiente.segnali.azzeraAnnunciPronunciati()
        for giorno in 3...(2 + viaggio) { try await chiudi(fronte, finoA: giorno) }
        let stato = try XCTUnwrap(fronte.statoPerProva)
        XCTAssertTrue(stato.gruppi(di: .giocatore).contains { $0.nome == "falco" }, "Falco è sul fronte")
        try await attendi("l'arrivo si annuncia") {
            ambiente.segnali.annunciPronunciati.contains { $0.testo.hasPrefix("Falco è arrivato dalla patria in riga ") }
        }
        try await FlussoDelMondo.esci(dalla: fronte, alle: campagneAncora)
        try await FlussoDelMondo.tornaInPatria(dalle: campagneAncora, patria: schermata)
        try await attendi("la patria dice che Falco è sul fronte") {
            self.lettura(schermata).contains { $0.hasPrefix("Falco, gruppo armato: ") && $0.contains(". Sul fronte dell'istmo, in riga ") }
        }
    }

    // MARK: - Progetto d'insieme §4.4.1, §5.2: il territorio preso, e il fronte che l'avversario apre

    func test_progetto_4_4_il_territorio_senza_difesa_e_preso_senza_mappa_e_la_rendita_ne_viene() async throws {
        let ambiente = try ambienteColGuadoIndifeso()
        let (schermata, _) = try await patria(ambiente)
        let campagne = try await FlussoDelMondo.campagne(da: schermata)
        ambiente.segnali.azzeraAnnunciPronunciati()
        await campagne.apriPerProva(su: "guado")
        // Nessuna mappa: il fronte si conclude aprendosi, con la sua dichiarazione di due voci.
        try await attendi("compare la dichiarazione") { campagne.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(campagne.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        XCTAssertEqual(lettura(dichiarazione), [
            "Fronte concluso",
            "Nessuno difendeva il territorio del guado: lo hai preso senza combattere",
            "Il territorio del guado è tuo dall'inverno, con la sua rendita",
            "Torna alle campagne",
        ])
        dichiarazione.chiudiTuttoPerProva()
        try await attendi("si torna alle campagne") { campagne.presentedViewController == nil }
        var righe = lettura(campagne)
        XCTAssertTrue(righe.contains("Nessuno difendeva il territorio del guado: lo hai preso senza combattere. "
                                     + "Il territorio del guado è tuo dall'inverno, con la sua rendita"), "\(righe)")
        // Fino all'inverno il territorio non è ancora del regno: la selva non si attacca ancora.
        XCTAssertTrue(righe.contains { $0.hasPrefix("Il territorio del guado è dell'avversario") }, "\(righe)")
        XCTAssertTrue(righe.contains { $0.hasPrefix("Il territorio della selva ") && $0.contains("Non lo puoi ancora attaccare") })
        // Le formazioni non sono partite: un altro fronte si può aprire nello stesso anno, e sul guado no.
        let stato = await schermata.partitaPerProva.stato
        XCTAssertTrue(stato.forze.formazioni.allSatisfy { $0.fronte == nil })
        let sulGuado = await schermata.partitaPerProva.anteprima(.apriCampagna(fronte: "guado"))
        XCTAssertEqual(sulGuado.motivo, .fronteGiaCombattuto)
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)

        // L'INVERNO: il territorio è del regno, e la sua rendita è nell'entrata.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("arriva l'inverno") { self.lettura(schermata).contains("Anno 1, inverno, schermata 1 di 4") }
        let annunci = ambiente.segnali.annunciPronunciati.map(\.testo)
        // Il territorio che cambia padrone si dice con l'inverno che lo cambia, in testa allo stesso annuncio:
        // l'entrata che segue ne dipende. Detto a parte, con VoiceOver arrivava dopo le notizie.
        XCTAssertTrue(annunci.contains { $0.hasPrefix("Il territorio del guado è tuo. Comincia l'inverno dell'anno 1. Entrate: "
                                                      + "monete di bronzo 245, uomini 29, metalli 37, materiale da costruzione 37, animali 15.") },
                      "\(annunci)")
        XCTAssertFalse(annunci.contains("Il territorio del guado è tuo."), "non anche a parte: \(annunci)")
        let primoDelleNotizie = try XCTUnwrap(annunci.firstIndex { $0.hasPrefix("Notizie sull'avversario") }, "\(annunci)")
        XCTAssertLessThan(try XCTUnwrap(annunci.firstIndex { $0.hasPrefix("Il territorio del guado è tuo.") }), primoDelleNotizie,
                          "il territorio prima delle notizie")
        XCTAssertTrue(lettura(schermata).contains("Territori presi: territorio del guado"), "\(lettura(schermata))")
        // Le notizie sono dei territori che l'avversario tiene ancora: quattro, e la riserva.
        XCTAssertEqual(lettura(schermata).filter { $0.hasPrefix("Sul fronte ") }.count, 4)
        XCTAssertFalse(lettura(schermata).contains { $0.hasPrefix("Sul fronte del guado") })
        // D'inverno le campagne mostrano il mondo com'è: il guado è tuo, e la selva ora si attacca.
        let dInverno = try await FlussoDelMondo.campagne(da: schermata)
        righe = lettura(dInverno)
        XCTAssertTrue(righe.contains("Il territorio del guado è tuo. Rendita: monete di bronzo 45, uomini 5, metalli 7, "
                                     + "materiale da costruzione 7, animali 3"), "\(righe)")
        XCTAssertTrue(righe.contains("Il territorio della selva è dell'avversario, e lo comanda Odran, intraprendente. Rendita: "
            + "monete di bronzo 55, uomini 7, metalli 8, materiale da costruzione 8, animali 3. Vi si arriva dal territorio del guado, "
            + "dal territorio dell'istmo o dal territorio della pianura lunga"), "\(righe)")
        XCTAssertFalse(righe.contains("Apri un fronte"), "d'inverno non si aprono fronti")
    }

    func test_progetto_5_2_il_fronte_che_l_avversario_apre_si_annuncia_e_si_difende_chiamando() async throws {
        let ambiente = try ambienteColGuadoIndifeso()
        let (schermata, _) = try await patria(ambiente)
        let viaggio = try XCTUnwrap(ambiente.valoriRegno.giornateDiViaggio)
        // Il primo anno: il guado preso senza difesa; poi l'inverno, fino alla primavera.
        var campagne = try await FlussoDelMondo.campagne(da: schermata)
        await campagne.apriPerProva(su: "guado")
        try await attendi("compare la dichiarazione") { campagne.presentedViewController is SchermataResoconto }
        (campagne.presentedViewController as? SchermataResoconto)?.chiudiTuttoPerProva()
        try await attendi("si torna alle campagne") { campagne.presentedViewController == nil }
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: schermata)
        await schermata.eseguiPerProva(.attendiInverno)
        for _ in 1..<MomentoDellAnno.stazioniInvernali { await schermata.eseguiPerProva(.prosegui) }
        ambiente.segnali.azzeraAnnunciPronunciati()
        await schermata.eseguiPerProva(.prosegui)

        // LA PRIMAVERA: il governo avversario apre il suo fronte contro il territorio perduto, e il gioco lo dice.
        let annuncio = "L'avversario marcia sul territorio del guado: vi arriva fra \(viaggio) giornate. Il fronte del guado è "
            + "aperto: per difenderlo chiama le formazioni dalla patria, che vi arrivano fra \(viaggio) giornate."
        try await attendi("il contrattacco si annuncia") { ambiente.segnali.annunciPronunciati.contains { $0.testo.contains(annuncio) } }
        try await attendi("la patria dice la data del fronte") { self.lettura(schermata).contains("Anno 2, primavera, giorno 1 di 90") }
        let letta = lettura(schermata)
        XCTAssertTrue(letta.contains("Un fronte aperto"), "\(letta)")
        let riga = "Aperto il fronte del guado: primavera, giorno 1 di 90. Lo ha aperto l'avversario: difendi il territorio del guado. "
            + "Nessuna tua formazione è sul fronte. L'esercito avversario è in marcia: arriva fra \(viaggio) giornate"
        XCTAssertTrue(letta.contains(riga), "\(letta)")
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("l'inverno non si attende") { ambiente.segnali.annunciPronunciati.contains { $0.testo == "c'è un fronte aperto" } }

        // Nelle campagne il fronte c'è, coi suoi comandi; e la mappa, vuota, lo dice.
        campagne = try await FlussoDelMondo.campagne(da: schermata)
        XCTAssertTrue(lettura(campagne).contains(riga), "\(lettura(campagne))")
        ambiente.segnali.azzeraAnnunciPronunciati()
        var mappa = try await FlussoDelMondo.entra(dalle: campagne, nel: "guado")
        XCTAssertEqual(mappa.statoPerProva?.gruppi.count, 0, "sul fronte non c'è ancora nessuno")
        XCTAssertEqual(mappa.statoPerProva?.attaccante, .avversario)
        // La previsione del meteo, se domani può piovere, sta fra la data e il giorno (01 §12.2.1; incarico 41).
        let previsione = try XCTUnwrap(mappa.statoPerProva?.meteo).domani.map { "Domani pioggia, possibilità \($0.rawValue). " } ?? ""
        let stato = "Anno 2, primavera, mancano 89 giornate all'inverno. \(previsione)Giorno 1. Nessuna tua formazione è su questo fronte. "
            + "L'esercito avversario è in marcia: arriva fra \(viaggio) giornate. Comanda l'avversario Karsa, ufficiale irruente"
        try await attendi("l'apertura dice lo stato del fronte vuoto") { ambiente.segnali.annunciPronunciati.contains { $0.testo == stato } }
        // Sul fronte vuoto la giornata si chiude col comando, una alla volta.
        try await chiudi(mappa, finoA: 2)
        try await FlussoDelMondo.esci(dalla: mappa, alle: campagne)

        // LA DIFESA: si chiama Lupo; arriva dopo le giornate di viaggio, e intanto l'avversario è arrivato.
        ambiente.segnali.azzeraAnnunciPronunciati()
        await campagne.chiamaPerProva("lupo", sul: "guado")
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.contains {
            $0.testo == "Lupo è chiamato sul fronte del guado: arriva al quartier generale fra \(viaggio) giornate." },
                      "\(ambiente.segnali.annunciPronunciati.map(\.testo))")
        // Gli altri possono aprire un fronte loro nello stesso anno: il regno lo ammette.
        let altrove = await schermata.partitaPerProva.anteprima(.apriCampagna(fronte: "istmo"))
        XCTAssertNil(altrove.motivo)
        mappa = try await FlussoDelMondo.entra(dalle: campagne, nel: "guado")
        // Finché sulla mappa non c'è nessuno, ogni giornata la chiude il comando: una alla volta.
        for giorno in 3...viaggio { try await chiudi(mappa, finoA: giorno) }
        // Chiusa l'ultima giornata vuota arriva l'esercito avversario. In quella giornata il giocatore non ha
        // nessuno da comandare: la conclude la mossa dell'avversario, e il fronte si ferma alla giornata in cui
        // arriva Lupo, che attende il suo ordine.
        try await chiudi(mappa, finoA: 2 + viaggio)
        let difeso = try XCTUnwrap(mappa.statoPerProva)
        XCTAssertFalse(difeso.gruppi(di: .avversario).isEmpty, "l'esercito avversario è arrivato alla giornata \(1 + viaggio)")
        XCTAssertEqual(difeso.gruppiInAttesa(di: .giocatore).map(\.nome), ["lupo"], "Lupo attende il suo ordine")
        XCTAssertTrue(difeso.gruppi(di: .giocatore).contains { $0.nome == "lupo" }, "e Lupo è arrivata al suo quartier generale")
        XCTAssertNil(difeso.conclusione)
    }

    // MARK: - Progetto d'insieme §5.5: la difficoltà

    func test_progetto_5_5_la_difficolta_si_legge_in_patria_e_si_cambia_d_inverno() async throws {
        let ambiente = try Ambiente()
        let schermata = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente, difficolta: "facile"))
        monta(schermata)
        try await attendi("la patria si carica") { self.lettura(schermata).contains("Riserve") }
        XCTAssertTrue(lettura(schermata).contains("Difficoltà facile"))
        XCTAssertFalse(lettura(schermata).contains("Cambia la difficoltà"), "fuori dall'inverno non si cambia")
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("arriva l'inverno") { self.lettura(schermata).contains("Anno 1, inverno, schermata 1 di 4") }
        // Al livello facile il regno avversario riceve otto decimi della rendita dei suoi territori.
        let avversario = await schermata.partitaPerProva.stato.regnoAvversario
        XCTAssertEqual(avversario?.regno.entrataDellAnno[.denaro], 196)
        try premi("Cambia la difficoltà", in: schermata)
        try await attendi("si apre la scelta") { schermata.presentedViewController is PannelloAzioni }
        let pannello = try XCTUnwrap(schermata.presentedViewController as? PannelloAzioni)
        XCTAssertEqual(pannello.titolo, "Con quale difficoltà?")
        XCTAssertEqual(pannello.voci.map(\.titolo), [
            "Difficoltà facile: il regno avversario riceve 70 centesimi della rendita dei suoi territori",
            "Difficoltà media: il regno avversario riceve 100 centesimi della rendita dei suoi territori",
            "Difficoltà difficile: il regno avversario riceve 145 centesimi della rendita dei suoi territori",
            "Chiudi il pannello"])
        ambiente.segnali.azzeraAnnunciPronunciati()
        pannello.attivaPerProva(2)
        try await attendi("il cambio si annuncia") {
            ambiente.segnali.annunciPronunciati.contains { $0.testo == "Difficoltà difficile, dall'entrata del prossimo inverno." }
        }
        try await attendi("la riga della patria cambia") { self.lettura(schermata).contains("Difficoltà difficile") }
        let cambiato = await schermata.partitaPerProva.stato
        XCTAssertEqual(cambiato.difficolta, "difficile")
        XCTAssertEqual(cambiato.regnoAvversario?.regno.entrataDellAnno[.denaro], 196, "l'entrata di quest'inverno è già arrivata")
        // La ripresa dal giornale ritrova il livello.
        let ripreso = await (try PartitaRegno(riprendi: ambiente)).stato
        XCTAssertEqual(ripreso.difficolta, "difficile")
    }

    // MARK: - Incarico 42: la fortezza in patria e il secondo regno (01 §5.14.2, §14.6.1; RDA-250, RDA-253, RDA-254)

    /// Un regno salvato con la capitale del primo appena presa: lo slot del gioco, con lo stato che il motore ammette.
    private func patriaAllaCadutaDellaCapitale() async throws -> (SchermataPatria, Ambiente) {
        try await patria(con: { stato in
            stato.territoriPresi = ["guado", "istmo", "pianura_lunga", "selva"]
            for territorio in stato.territoriPresi ?? [] {
                for nome in stato.regnoAvversario!.unita(sul: territorio) { stato.regnoAvversario!.presidi[nome] = nil }
            }
            let fronte = FronteDellAnno(territorio: "capitale", attaccante: .giocatore, giornoDiApertura: 1, esito: EsitoCampagna(
                fronte: "capitale", anno: 1, modo: .presa, vincitore: .giocatore, giornate: 40, battaglieVinte: 2, battagliePerse: 0,
                superstiti: stato.forze))
            stato.frontiDellAnno = [fronte]
            stato.regnoAvversario!.regno.frontiDellAnno = [fronte]
            stato.riserve = Riserve(["denaro": 400, "uomini": 60, "metalli": 60, "materiale": 90, "animali": 20])
        })
    }

    /// La patria di un regno salvato, con lo stato iniziale del gioco cambiato così.
    private func patria(con modifica: (inout StatoRegno) -> Void) async throws -> (SchermataPatria, Ambiente) {
        let ambiente = try Ambiente()
        var stato = try MotoreRegno.delGioco(valori: ambiente.valoriRegno).statoIniziale()
        modifica(&stato)
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
        try FileManager.default.createDirectory(at: PartitaRegno.cartellaRegno, withIntermediateDirectories: true)
        _ = try Giornale.nuovo(a: PartitaRegno.cartellaRegno.appendingPathComponent(SessioneRegno.nomeGiornale), fondazione: FondazioneRegno(
            versioneSchema: FondazioneRegno.schemaCorrente, versioneValori: ambiente.valori.versioneEffettiva,
            versioneTesti: ambiente.testi.versione, seme: 42, identificatore: "regno-avanzato", modalita: FondazioneRegno.modalitaASciami,
            statoIniziale: stato))
        let schermata = SchermataPatria(partita: try await PartitaRegno(riprendi: ambiente))
        monta(schermata)
        try await attendi("la patria si carica") { self.lettura(schermata).contains("Riserve") }
        return (schermata, ambiente)
    }

    // MARK: - Incarico 42: il passaggio alla fase antica (01 §2.6.3, §2.8.2.4; RDA-257, RDA-258)

    func test_il_passaggio_di_fase_ha_il_suo_riquadro_e_poi_si_ordinano_i_tiratori() async throws {
        let (schermata, ambiente) = try await patria(con: { stato in
            stato.acquisizioni = ["ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette", "carico_animale"]
            stato.riserve = Riserve(["denaro": 600, "uomini": 90, "metalli": 90, "materiale": 90, "animali": 60])
        })
        func detti() -> [String] { ambiente.segnali.annunciPronunciati.map(\.testo) }
        // Nella fase arcaica d'inverno non si legge nulla di ciò che verrà (01 §2.6.2.2).
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("l'inverno") { self.lettura(schermata).contains("Anno 1, inverno, schermata 1 di 4") }
        for voce in ["Fionda con proiettile di piombo", "Macchina da tiro", "Leva di tiratori", "Leva di macchine da tiro", "Moneta coniata"] {
            XCTAssertFalse(lettura(schermata).contains { $0.hasPrefix(voce) }, voce)
        }
        try premi(try XCTUnwrap(lettura(schermata).first { $0.hasPrefix("Corpo permanente. ") }), in: schermata)
        try await attendi("ordinato") { self.lettura(schermata).contains { $0.hasPrefix("Corpo permanente. Già ordinato") } }
        ambiente.segnali.azzeraAnnunciPronunciati()
        for _ in 0..<4 { await schermata.eseguiPerProva(.prosegui) }

        // IL RIQUADRO: si legge dall'alto, e la primavera aspetta che lo si chiuda.
        try await attendi("il riquadro") { schermata.presentedViewController is SchermataResoconto }
        let riquadro = try XCTUnwrap(schermata.presentedViewController as? SchermataResoconto)
        XCTAssertEqual(lettura(riquadro), [
            "Comincia la fase antica",
            "Il tuo regno è arrivato in fondo a ciò che sapeva fare, e comincia a fare cose diverse.",
            "D'inverno trovi acquisizioni nuove in questi ambiti: armi e protezioni, montature e macchine, comando e trasmissione, logistica e vie, economia militare.",
            "Anche i regni avversari possono avere capacità che prima non avevano.",
            "Le tue truppe restano quelle che sono. Cambia il metallo delle monete, non il loro numero.",
            "Prosegui"])
        XCTAssertFalse(detti().contains { $0.contains("Acquisizione compiuta") }, "si sentirebbe insieme al riquadro: \(detti())")
        riquadro.chiudiTuttoPerProva()
        try await attendi("la primavera, a riquadro chiuso") { detti().contains { $0.contains("Acquisizione compiuta: Corpo permanente") } }
        try await attendi("le monete della fase nuova") { self.lettura(schermata).contains { $0.hasPrefix("monete di elettro: ") } }
        let fase = await schermata.partitaPerProva.stato.fase
        XCTAssertEqual(fase, .antica)
        await schermata.eseguiPerProva(.attendiInverno)
        XCTAssertNil(schermata.presentedViewController, "il riquadro non torna")
        let etichetta = try XCTUnwrap(lettura(schermata).first { $0.hasPrefix("Fionda con proiettile di piombo. ") })
        XCTAssertTrue(etichetta.contains("D'inverno puoi ordinare leve di tiratori, che colpiscono da lontano finché hanno munizioni. Vale dalla primavera e per sempre."), etichetta)
        XCTAssertFalse(lettura(schermata).contains { $0.hasPrefix("Leva di tiratori") })
        for _ in 0..<4 { await schermata.eseguiPerProva(.prosegui) }

        // La ripresa dal giornale ritrova la fase, senza rifare il riquadro; con la fionda si ordinano i tiratori.
        let ripresa = await (try PartitaRegno(riprendi: ambiente)).stato
        XCTAssertEqual(ripresa.fase, .antica)
        let (altra, suo) = try await patria(con: { stato in
            stato.fase = .antica
            stato.acquisizioni = ["fionda_di_piombo", "macchina_da_tiro"]
            stato.riserve = Riserve(["denaro": 600, "uomini": 90, "metalli": 90, "materiale": 90, "animali": 60])
        })
        try premi("Attendi l'inverno", in: altra)
        try await attendi("l'inverno") { self.lettura(altra).contains("Anno 1, inverno, schermata 1 di 4") }
        suo.segnali.azzeraAnnunciPronunciati()
        try premi(try XCTUnwrap(lettura(altra).first { $0.hasPrefix("Leva di tiratori. ") }), in: altra)
        try await attendi("la leva") { self.lettura(altra).contains { $0.hasPrefix("Leva di tiratori, ") } }
        try premi(try XCTUnwrap(lettura(altra).first { $0.hasPrefix("Leva di macchine da tiro. ") }), in: altra)
        try await attendi("la leva") { self.lettura(altra).contains { $0.hasPrefix("Leva di macchine da tiro, ") } }
        for _ in 0..<4 { await altra.eseguiPerProva(.prosegui) }
        try await attendi("le reclute") { self.lettura(altra).contains { $0.contains("6 atomi di tiratori") } }
        XCTAssertTrue(lettura(altra).contains { $0.contains("2 atomi di macchina da tiro") }, "\(lettura(altra))")
    }

    // MARK: - Incarico 43: la patria attaccata, il regno lontano, la partita compiuta (RDA-261, RDA-262)

    /// Chi non ha preso nulla si vede arrivare l'avversario in casa, al terzo anno: si sente che cosa c'è in gioco, il fronte
    /// sta fra gli altri, chi si chiama arriva il giorno dopo, e l'esercito non si può richiamare.
    func test_l_avversario_marcia_sulla_patria_e_la_si_difende() async throws {
        let (schermata, ambiente) = try await patria(con: { stato in
            stato.anno = 2
            stato.regnoAvversario!.regno.anno = 2
        })
        func detti() -> [String] { ambiente.segnali.annunciPronunciati.map(\.testo) }
        await schermata.eseguiPerProva(.attendiInverno)
        for _ in 0..<4 { await schermata.eseguiPerProva(.prosegui) }
        try await attendi("la primavera") { detti().contains { $0.hasPrefix("L'avversario marcia sulla tua patria: vi arriva fra 5 giornate.") } }
        XCTAssertTrue(detti().contains { $0.hasSuffix("chi chiami a difenderla è già a casa, e arriva al quartier generale fra 1 giornata. Se cade, perdi il territorio che hai preso per ultimo, se ne hai.") })
        let campagne = try await FlussoDelMondo.campagne(da: schermata)
        let riga = try XCTUnwrap(lettura(campagne).first { $0.hasPrefix("Aperto il fronte della patria: ") }, "\(lettura(campagne))")
        XCTAssertTrue(riga.contains("Lo ha aperto l'avversario: difendi la patria. Nessuna tua formazione è sul fronte."), riga)
        XCTAssertFalse(lettura(campagne).contains { $0.hasPrefix("Il territorio della patria") }, "la patria non è un territorio")
        ambiente.segnali.azzeraAnnunciPronunciati()
        await campagne.chiamaPerProva("falco", sul: "patria")
        try await attendi("la chiamata") { detti().contains("Falco è chiamato sul fronte della patria: arriva al quartier generale fra 1 giornata.") }
        let mappa = try await FlussoDelMondo.entra(dalle: campagne, nel: "patria")
        try await attendi("l'apertura") { detti().contains { $0.hasPrefix("Mappa Patria, 8 righe per 8 caselle.") } }
        XCTAssertEqual(mappa.statoPerProva?.regole?.inPatria, true)
        XCTAssertTrue(lettura(mappa).contains { $0.hasSuffix("è già in patria, e questo fronte va difeso") }, "\(lettura(mappa))")
        try await chiudi(mappa, finoA: 2)
        XCTAssertEqual(mappa.statoPerProva?.gruppiOrdinati.filter { $0.parte == .giocatore }.map(\.nome), ["falco"])
    }

    /// Caduta l'ultima capitale il riquadro si legge dall'alto, e l'inverno aspetta che lo si chiuda; il regno continua.
    func test_la_partita_compiuta_ha_il_suo_riquadro_e_il_regno_continua() async throws {
        let (schermata, ambiente) = try await patria(con: { stato in
            let valori = try! Ambiente().valoriRegno
            stato.anno = 20
            stato.regniVinti = 2
            stato.notoDelLontano = .certa
            stato.specializzazione = .economiaMilitare
            stato.territoriPresi = valori.tuttiIFronti.map(\.identificatore).filter { $0 != "rocca" }
            stato.regnoAvversario!.identificatore = "vereth"
            stato.regnoAvversario!.presidi = [:]
            stato.frontiDellAnno = [FronteDellAnno(territorio: "rocca", attaccante: .giocatore, giornoDiApertura: 1, esito: EsitoCampagna(
                fronte: "rocca", anno: 20, modo: .presa, vincitore: .giocatore, giornate: 40, battaglieVinte: 2, battagliePerse: 0, superstiti: stato.forze))]
        })
        func detti() -> [String] { ambiente.segnali.annunciPronunciati.map(\.testo) }
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("il riquadro") { schermata.presentedViewController is SchermataResoconto }
        let riquadro = try XCTUnwrap(schermata.presentedViewController as? SchermataResoconto)
        XCTAssertEqual(lettura(riquadro), [
            "La partita è compiuta",
            "Anno 20: è caduta la capitale dell'ultimo regno che ti stava contro.",
            "Hai vinto 3 regni, e i loro territori sono tuoi.",
            "Il tuo regno continua: puoi restare a governarlo, oppure cominciarne un altro.",
            "Prosegui"])
        XCTAssertFalse(detti().contains { $0.contains("La capitale è caduta") }, "l'inverno aspetta: \(detti())")
        riquadro.chiudiTuttoPerProva()
        try await attendi("l'inverno, a riquadro chiuso") { detti().contains { $0.contains("La capitale è caduta: il regno avversario è vinto") } }
        try await attendi("la prima schermata") { self.lettura(schermata).contains("Anno 20, inverno, schermata 1 di 4") }
        for _ in 0..<4 { await schermata.eseguiPerProva(.prosegui) }
        XCTAssertNil(schermata.presentedViewController, "il riquadro non torna")
        XCTAssertTrue(lettura(schermata).contains { $0.hasPrefix("Anno 21, primavera") }, "\(lettura(schermata))")
    }

    func test_presa_la_capitale_si_sente_chi_confina_si_fortifica_e_in_primavera_arriva_l_attacco() async throws {
        let (schermata, ambiente) = try await patriaAllaCadutaDellaCapitale()
        func detti() -> [String] { ambiente.segnali.annunciPronunciati.map(\.testo) }
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Attendi l'inverno", in: schermata)
        try await attendi("l'inverno col regno di Moldar") { detti().contains { $0.hasPrefix("Ora confini col regno di Moldar") } }
        let frasi = detti()
        let vinto = try XCTUnwrap(frasi.firstIndex { $0.contains("il regno avversario è vinto") }, "\(frasi)")
        let confina = try XCTUnwrap(frasi.firstIndex { $0.hasPrefix("Ora confini col regno di Moldar") })
        XCTAssertLessThan(vinto, confina, "prima si vince, poi si sa chi viene dopo")
        try await attendi("le notizie dei suoi territori") { self.lettura(schermata).contains { $0.contains("colline") && $0.contains("Dorva") } }
        XCTAssertFalse(lettura(schermata).contains("Il regno avversario è vinto: non resta nessuno contro cui aprire un fronte"))

        // LA FORTEZZA: la voce dice il costo, si sceglie il territorio, il lavoro è ordinato.
        let etichetta = try XCTUnwrap(lettura(schermata).first { $0.hasPrefix("Fortezza. ") })
        XCTAssertTrue(etichetta.hasPrefix("Fortezza. Si sceglie il territorio. Costa: monete di bronzo 20 su "), etichetta)
        try premi(etichetta, in: schermata)
        try await attendi("si apre la scelta") { schermata.sceltaPerProva != nil }
        let scelta = try XCTUnwrap(schermata.sceltaPerProva)
        let voci = lettura(scelta)
        XCTAssertTrue(voci.contains("Su quale territorio?"), "\(voci)")
        let posto = try XCTUnwrap(ambiente.valoriRegno.fronti.firstIndex { $0.identificatore == "selva" })
        XCTAssertTrue(voci.contains { $0.hasPrefix("Il territorio della selva. Rendita: ") }, "\(voci)")
        ambiente.segnali.azzeraAnnunciPronunciati()
        scelta.scegliPerProva(posto)
        try await attendi("l'ordine si annuncia") { detti().contains("Fortezza ordinata per il territorio della selva: pronta in primavera.") }
        try await attendi("il lavoro è in elenco") { self.lettura(schermata).contains("Fortezza per il territorio della selva, pronta in primavera") }

        for _ in 0..<4 {
            ambiente.segnali.azzeraAnnunciPronunciati()
            await schermata.eseguiPerProva(.prosegui)
        }
        try await attendi("la fortezza è compiuta") { detti().contains("La fortezza nel territorio della selva è compiuta") }
        // Il suo governo attacca già adesso, e non la selva, che ora ha una fortezza.
        let stato = await schermata.partitaPerProva.stato
        XCTAssertEqual(stato.frontiAperti.map(\.territorio), ["pianura_lunga"])
        let campagne = try await FlussoDelMondo.campagne(da: schermata)
        let righe = lettura(campagne)
        let suoi = try XCTUnwrap(righe.firstIndex(of: "Territori del regno di Moldar"), "\(righe)")
        let vinti = try XCTUnwrap(righe.firstIndex(of: "Territori dei regni vinti"))
        let colline = try XCTUnwrap(righe.firstIndex { $0.contains("territorio delle colline") && $0.contains("Dorva") })
        let selva = try XCTUnwrap(righe.firstIndex { $0.hasPrefix("Il territorio della selva è tuo") })
        XCTAssertTrue(suoi < colline && colline < vinti && vinti < selva, "\(righe)")
        XCTAssertTrue(righe[selva].contains("Vi hai una fortezza"), righe[selva])
        print("SECONDO-REGNO campagne: " + righe.joined(separator: " | "))
    }
}
