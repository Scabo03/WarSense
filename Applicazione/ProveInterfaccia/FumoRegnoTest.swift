import XCTest

/// Fumo dell'interfaccia del regno (05 §14.4; incarico 30), gemello di quelli dello scontro e della
/// mappa: qui risponde il servizio di accessibilità VERO del simulatore, e ciò che si prova è il
/// comportamento col tocco vero — il tocco apre la patria, l'inverno arriva, la leva si ordina e la
/// riserva scende, la primavera comincia, dalle campagne si apre un fronte e si torna in patria —, non la
/// sola geometria, che le prove ospitate già coprono (`PatriaTest`, `AnnoDelRegnoTest`,
/// `MondoNellInterfacciaTest`).
final class FumoRegnoTest: XCTestCase {

    override func tearDownWithError() throws {
        XCUIDevice.shared.orientation = .portrait
    }

    private func elemento(_ app: XCUIApplication, cheComincia prefisso: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", prefisso)).firstMatch
    }

    /// Il regno nuovo nasce scegliendo la difficoltà (progetto d'insieme §5.5; incarico 38): tre livelli, e
    /// ciascuno dice ciò che fa.
    private func nasceIlRegno(_ app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let nuovo = app.buttons["Nuovo regno"]
        XCTAssertTrue(nuovo.waitForExistence(timeout: 15), "l'avvio espone l'ingresso al regno", file: file, line: line)
        nuovo.tap()
        XCTAssertTrue(app.staticTexts["Con quale difficoltà?"].waitForExistence(timeout: 10),
                      "il regno nuovo chiede la difficoltà", file: file, line: line)
        for livello in ["facile", "media", "difficile"] {
            XCTAssertTrue(elemento(app, cheComincia: "Difficoltà \(livello): il regno avversario riceve ").exists,
                          livello, file: file, line: line)
        }
        elemento(app, cheComincia: "Difficoltà media: ").tap()
    }

    @MainActor
    func test_dalla_patria_all_inverno_alla_primavera_e_alla_campagna() throws {
        let app = XCUIApplication()
        app.launch()

        nasceIlRegno(app)

        // La patria: la data, le riserve voce per voce, le forze, i comandi dell'anno.
        XCTAssertTrue(app.staticTexts["Patria"].waitForExistence(timeout: 10), "si apre la patria")
        XCTAssertTrue(app.staticTexts["Anno 1, primavera"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["monete di bronzo: 20"].exists, "il riquadro delle riserve, voce per voce")
        XCTAssertTrue(elemento(app, cheComincia: "Corvo, gruppo armato: ").exists,
                      "le forze del regno, ciascuna col suo nome")
        XCTAssertTrue(app.staticTexts["Difficoltà media"].exists, "la patria dice la difficoltà scelta")
        XCTAssertTrue(app.buttons["Campagne"].exists, "i fronti si aprono dalla schermata delle campagne")

        // Chi parte si sceglie col dito (incarico 31): toccata, la formazione resta in patria; toccata
        // di nuovo, riparte. La riga dice sempre dove va.
        let cervo = elemento(app, cheComincia: "Cervo, formazione non armata: ")
        XCTAssertTrue(cervo.exists)
        XCTAssertTrue(cervo.label.hasSuffix("Parte col prossimo fronte"), cervo.label)
        cervo.tap()
        XCTAssertTrue(elemento(app, cheComincia: "Cervo, formazione non armata: 4 atomi di fanteria leggera. Resta in patria")
            .waitForExistence(timeout: 5), "la formazione toccata resta in patria")
        elemento(app, cheComincia: "Cervo, formazione non armata: ").tap()
        XCTAssertTrue(elemento(app, cheComincia: "Cervo, formazione non armata: 4 atomi di fanteria leggera. Parte col prossimo fronte")
            .waitForExistence(timeout: 5), "toccata di nuovo, riparte")

        // L'inverno arriva col suo comando, e il bilancio nasce.
        app.buttons["Attendi l'inverno"].tap()
        XCTAssertTrue(app.staticTexts["Anno 1, inverno, schermata 1 di 4"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["monete di bronzo: 145"].waitForExistence(timeout: 5),
                      "l'entrata dell'anno si aggiunge alle riserve, e il mantenimento ne esce")
        XCTAssertTrue(app.staticTexts["Mantenimento dell'esercito, prelevato all'inizio dell'inverno: monete di bronzo 75"].exists,
                      "la prima schermata dichiara il mantenimento (01 §4.14.1.1)")
        // Le linguette, per durata: le più lunghe per prime (01 §5.9.1.3).
        for linguetta in ["Lavori lunghi", "Lavori di media durata", "Lavori brevi"] {
            XCTAssertTrue(app.staticTexts[linguetta].exists, linguetta)
        }

        // Una leva: il costo è dichiarato sulla riserva, e ordinandola la riserva scende.
        let leva = elemento(app, cheComincia: "Leva di fanteria leggera. Costa: monete di bronzo 30 su 145")
        XCTAssertTrue(leva.waitForExistence(timeout: 5), "la voce dichiara quanto costa su quanto se ne possiede")
        leva.tap()
        XCTAssertTrue(app.staticTexts["monete di bronzo: 115"].waitForExistence(timeout: 5),
                      "la spesa si vede nella riserva")
        XCTAssertTrue(app.staticTexts["Leva di fanteria leggera, pronta in primavera"].waitForExistence(timeout: 5),
                      "il lavoro ordinato entra in elenco")

        // L'annullamento restituisce le risorse; poi la leva si riordina.
        app.buttons["Annulla l'ultima spesa"].tap()
        XCTAssertTrue(app.staticTexts["monete di bronzo: 145"].waitForExistence(timeout: 5))
        elemento(app, cheComincia: "Leva di fanteria leggera. Costa: monete di bronzo 30 su 145").tap()
        XCTAssertTrue(app.staticTexts["monete di bronzo: 115"].waitForExistence(timeout: 5))

        // L'addestramento mirato si ordina su un reparto scelto da un elenco (01 §4.13): ogni
        // scelta dichiara il proprio costo sulla riserva.
        elemento(app, cheComincia: "Addestramento mirato. Si sceglie il reparto.").tap()
        XCTAssertTrue(app.staticTexts["Per quale reparto?"].waitForExistence(timeout: 5), "si apre la scelta del reparto")
        let reparto = elemento(app, cheComincia: "Lupo: 8 atomi di fanteria pesante. Costa: monete di bronzo 100 su 115")
        XCTAssertTrue(reparto.waitForExistence(timeout: 5), "la scelta dichiara il costo sulla riserva")
        reparto.tap()
        XCTAssertTrue(app.staticTexts["monete di bronzo: 15"].waitForExistence(timeout: 5),
                      "scelto il reparto, il lavoro è ordinato e pagato")
        XCTAssertTrue(app.staticTexts["Addestramento mirato per 8 atomi di fanteria pesante di Lupo, pronto in primavera"]
            .waitForExistence(timeout: 5))

        // Le quattro schermate, poi la primavera con le reclute.
        for stazione in 2...4 {
            let prosegui = app.buttons["Prosegui alla schermata \(stazione) di 4"]
            XCTAssertTrue(prosegui.waitForExistence(timeout: 5))
            prosegui.tap()
            XCTAssertTrue(app.staticTexts["Anno 1, inverno, schermata \(stazione) di 4"].waitForExistence(timeout: 5))
        }
        app.buttons["Prosegui alla primavera"].tap()
        XCTAssertTrue(app.staticTexts["Anno 2, primavera"].waitForExistence(timeout: 5), "comincia la primavera")
        // Pagati il mantenimento, la leva e l'addestramento restano 15 monete: meno del decimo dell'entrata, e
        // il riporto non toglie nulla (incarico 37; il tetto del riporto lo prova `PatriaTest`).
        XCTAssertTrue(app.staticTexts["monete di bronzo: 15"].waitForExistence(timeout: 5),
                      "ciò che resta sta sotto il decimo dell'entrata dell'anno, e passa alla primavera")
        // Le formazioni hanno i nomi di prima; le reclute ne hanno uno nuovo e dicono dove entrano; il
        // reparto addestrato lo dichiara.
        XCTAssertTrue(elemento(app, cheComincia: "Lince, gruppo armato, reclute dell'inverno: 6 atomi di fanteria leggera. Entra sul fronte in primavera").exists)
        XCTAssertTrue(elemento(app, cheComincia: "Lupo, gruppo armato: 18 atomi di fanteria leggera, 8 atomi di fanteria pesante con addestramento mirato").exists)

        // LE CAMPAGNE (01 §5.6.10; incarico 38): dalla patria alla schermata delle campagne, dove stanno i fronti
        // dell'anno e i territori; di lì si apre un fronte scegliendo il territorio, e dalla mappa vi si torna.
        app.buttons["Campagne"].tap()
        XCTAssertTrue(app.staticTexts["Campagna contro il regno avversario. Nessun fronte aperto"].waitForExistence(timeout: 5),
                      "la schermata delle campagne dice lo stato complessivo")
        XCTAssertTrue(elemento(app, cheComincia: "Il territorio della capitale è dell'avversario, e lo comanda Sevra, prudente").exists,
                      "i territori del mondo, ciascuno con chi lo comanda")
        app.buttons["Apri un fronte"].tap()
        XCTAssertTrue(app.staticTexts["Contro quale territorio?"].waitForExistence(timeout: 5), "si apre la scelta del territorio")
        // I tre confini: la voce dice la mappa, chi comanda e, in primavera, la notizia che se ne ha.
        let fronte = elemento(app, cheComincia: "Il territorio del guado, mappa 8 per 8. Lo comanda Ardan, intraprendente")
        XCTAssertTrue(fronte.waitForExistence(timeout: 5), "la scelta del territorio, una voce per territorio")
        XCTAssertFalse(elemento(app, cheComincia: "Il territorio della selva, mappa").exists,
                       "all'interno non si arriva finché non si è preso un confine")
        fronte.tap()
        let primaCasella = elemento(app, cheComincia: "riga 1, casella 1")
        XCTAssertTrue(primaCasella.waitForExistence(timeout: 10), "si entra nella mappa del fronte")
        let torna = app.buttons["Torna alle campagne"]
        XCTAssertTrue(torna.waitForExistence(timeout: 5), "il comando d'uscita dice dove porta")
        torna.tap()
        XCTAssertTrue(app.buttons["Entra nel fronte del guado"].waitForExistence(timeout: 5),
                      "le campagne dichiarano il fronte aperto")
        XCTAssertTrue(app.buttons["Chiama una formazione sul fronte del guado"].exists, "e vi si chiama dalla patria")
        XCTAssertTrue(app.staticTexts["Campagna contro il regno avversario. Un fronte aperto"].exists)
        app.buttons["Torna in patria"].tap()
        XCTAssertTrue(app.staticTexts["Anno 2, primavera, giorno 1 di 90"].waitForExistence(timeout: 5),
                      "col fronte aperto la data è quella del fronte")
        XCTAssertTrue(app.staticTexts["Un fronte aperto"].exists, "la patria dichiara il fronte aperto")
    }

    /// In ORIZZONTALE e a TESTO MASSIMO, col tocco vero: la patria d'inverno si percorre fino
    /// all'ultimo comando, una leva si ordina, la schermata successiva si apre e si torna all'inizio.
    /// Il tocco di XCUITest porta in vista l'elemento con l'azione di scorrimento d'accessibilità,
    /// come VoiceOver: dove non ci riuscisse la prova fallirebbe con «Failed to scroll to visible».
    /// Il pilota con VoiceOver legge la patria in orizzontale ma non vi sa attivare nulla (il doppio
    /// tocco sintetico arriva soltanto in verticale): questa prova copre l'attivazione col dito.
    @MainActor
    func test_in_orizzontale_a_testo_massimo_l_inverno_si_percorre_e_la_leva_si_ordina() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName",
                                "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()

        nasceIlRegno(app)
        let inverno = app.buttons["Attendi l'inverno"]
        XCTAssertTrue(inverno.waitForExistence(timeout: 10), "il comando dell'inverno esiste")
        inverno.tap()
        XCTAssertTrue(app.staticTexts["Anno 1, inverno, schermata 1 di 4"].waitForExistence(timeout: 5))

        let leva = elemento(app, cheComincia: "Leva di cavalleria manovrata. Costa: monete di bronzo 72 su 145")
        XCTAssertTrue(leva.waitForExistence(timeout: 5), "la voce esiste con il costo sulla riserva")
        leva.tap()
        XCTAssertTrue(app.staticTexts["animali: 7"].waitForExistence(timeout: 5), "la spesa si vede nella riserva")

        // La scelta del reparto, in orizzontale e a testo massimo: si apre, la scelta si tocca, si torna.
        elemento(app, cheComincia: "Addestramento mirato. Si sceglie il reparto.").tap()
        XCTAssertTrue(app.staticTexts["Per quale reparto?"].waitForExistence(timeout: 5))
        let reparto = elemento(app, cheComincia: "Cervo: 4 atomi di fanteria leggera. Costa: monete di bronzo 50 su 73")
        XCTAssertTrue(reparto.waitForExistence(timeout: 5), "l'ultima scelta dell'elenco esiste")
        reparto.tap()
        XCTAssertTrue(app.staticTexts["monete di bronzo: 23"].waitForExistence(timeout: 5),
                      "la scelta in fondo all'elenco si raggiunge e si ordina")

        let prosegui = app.buttons["Prosegui alla schermata 2 di 4"]
        XCTAssertTrue(prosegui.waitForExistence(timeout: 5))
        prosegui.tap()
        XCTAssertTrue(app.staticTexts["Anno 1, inverno, schermata 2 di 4"].waitForExistence(timeout: 5))

        let torna = app.buttons["Torna all'inizio"]
        XCTAssertTrue(torna.waitForExistence(timeout: 5), "l'ultimo comando della colonna esiste")
        torna.tap()
        XCTAssertTrue(app.buttons["Riprendi il regno"].waitForExistence(timeout: 10),
                      "tornati all'inizio, il regno in corso si può riprendere")
    }
}
