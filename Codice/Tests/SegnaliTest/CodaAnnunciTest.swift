import XCTest
@testable import Segnali
import Motore
import Dati

/// La coda degli annunci (05 §10.7, §11.6): l'ordine, l'interruzione, e la conclusione tardiva
/// dell'annuncio interrotto, che non deve far avanzare la coda (incarico 30).
final class CodaAnnunciTest: XCTestCase {

    /// Nelle prove l'annuncio è il suo stesso testo.
    private func accoda(_ coda: inout CodaAnnunci<String>, _ testo: String, interrompente: Bool = false) -> String? {
        coda.accoda(testo, testo: testo, interrompente: interrompente)
    }

    func test_05_11_6_un_annuncio_alla_volta_nell_ordine_di_arrivo() {
        var coda = CodaAnnunci<String>()
        XCTAssertEqual(accoda(&coda, "primo"), "primo", "a coda vuota l'annuncio si pronuncia subito")
        XCTAssertNil(accoda(&coda, "secondo"), "mentre un annuncio è in corso il successivo attende")
        XCTAssertNil(accoda(&coda, "terzo"))
        XCTAssertEqual(coda.concluso(testo: "primo"), "secondo")
        XCTAssertEqual(coda.concluso(testo: "secondo"), "terzo")
        XCTAssertNil(coda.concluso(testo: "terzo"))
        XCTAssertNil(coda.inCorso)
        XCTAssertTrue(coda.inAttesa.isEmpty)
    }

    func test_05_10_7_l_esito_chiesto_dal_giocatore_supera_cio_che_attende() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "fatto di ieri")
        _ = accoda(&coda, "altro fatto di ieri")
        _ = accoda(&coda, "comincia il giorno 12")
        XCTAssertEqual(accoda(&coda, "giornata chiusa", interrompente: true), "giornata chiusa",
                       "l'interrompente si pronuncia subito")
        XCTAssertTrue(coda.inAttesa.isEmpty, "ciò che attendeva è superato: resta nel registro (00 §6.4)")
        XCTAssertEqual(coda.inCorso, "giornata chiusa")
        XCTAssertNil(accoda(&coda, "fatto di oggi"), "i fatti che seguono si accodano dietro l'esito")
        XCTAssertEqual(coda.inAttesa.map(\.testo), ["fatto di oggi"])
    }

    /// Il difetto che la corsa col tester avrebbe mostrato dopo la correzione della chiusura: la
    /// conclusione dell'annuncio interrotto arriva dopo, e senza questa regola farebbe partire il
    /// fatto di fondo successivo sopra l'esito appena chiesto.
    func test_la_conclusione_tardiva_dell_annuncio_interrotto_non_fa_avanzare_la_coda() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "fatto di ieri")
        _ = accoda(&coda, "giornata chiusa", interrompente: true)
        _ = accoda(&coda, "fatto di oggi")
        XCTAssertNil(coda.concluso(testo: "fatto di ieri"),
                     "la conclusione dell'annuncio interrotto non fa partire il successivo")
        XCTAssertEqual(coda.inCorso, "giornata chiusa", "l'esito chiesto resta l'annuncio in corso")
        XCTAssertEqual(coda.concluso(testo: "giornata chiusa"), "fatto di oggi",
                       "conclusa la conferma, il fatto di oggi si pronuncia")
        XCTAssertTrue(coda.interrotti.isEmpty)
    }

    // MARK: - Ciò che non serve più non si dice (incarico 43; RDA-260)

    /// La partita A dell'incarico 42, chiusura delle 08:33: tre istruzioni da nove secondi e le conferme delle marce
    /// davanti a «Giornata conclusa», che il tester non ha sentito in quaranta secondi.
    func test_02_2_7_4_l_istruzione_eseguita_esce_dalla_coda() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "Aquila marcia")
        XCTAssertNil(coda.accoda("Scegli la casella", testo: "Scegli la casella", interrompente: false, istruzione: true))
        XCTAssertNil(coda.istruzioneCompiuta(), "la voce sta dicendo altro, e continua")
        XCTAssertNil(accoda(&coda, "Corvo marcia"))
        XCTAssertNil(accoda(&coda, "Giornata conclusa"))
        XCTAssertEqual(coda.inAttesa.map(\.testo), ["Corvo marcia", "Giornata conclusa"])
        XCTAssertEqual(coda.inCorso, "Aquila marcia")
    }

    func test_02_2_7_4_l_istruzione_che_la_voce_sta_dicendo_cede_il_posto() {
        var coda = CodaAnnunci<String>()
        XCTAssertEqual(coda.accoda("Scegli la casella", testo: "Scegli la casella", interrompente: false, istruzione: true), "Scegli la casella")
        XCTAssertNil(coda.istruzioneCompiuta(), "nulla attendeva")
        XCTAssertEqual(accoda(&coda, "Corvo marcia"), "Corvo marcia", "la conferma dell'ordine esce subito")
        XCTAssertNil(coda.concluso(testo: "Scegli la casella"), "la conclusione tardiva dell'istruzione non conta")
        XCTAssertEqual(coda.inCorso, "Corvo marcia")
        // Un fatto non è un'istruzione: chi finisce una designazione non lo taglia.
        XCTAssertNil(coda.istruzioneCompiuta())
        XCTAssertEqual(coda.inCorso, "Corvo marcia")
    }

    /// La quarta chiusura della partita A, 09:30: dodici fatti della battaglia letti sulla mappa.
    func test_02_2_7_4_chi_lascia_una_battaglia_si_lascia_dietro_la_sua_voce() {
        var coda = CodaAnnunci<String>()
        for fatto in ["Turno 9", "si sposta", "Turno 10"] { _ = accoda(&coda, fatto) }
        coda.lasciaIndietro()
        XCTAssertTrue(coda.inAttesa.isEmpty)
        XCTAssertEqual(accoda(&coda, "Hai vinto la battaglia"), "Hai vinto la battaglia")
        XCTAssertNil(coda.concluso(testo: "Turno 9"))
        XCTAssertEqual(coda.inCorso, "Hai vinto la battaglia")
    }

    // MARK: - Chi interrompe non sa quando ha finito (incarico 43; RDA-265)

    private let marcia = "Corvo marcia verso riga 6, casella 3, 1 giorno al termine"

    /// Una coda che ha già sentito la voce arrivare in fondo a una frase: 57 caratteri in 4,25 secondi (misurato).
    private func codaColRitmo() -> CodaAnnunci<String> {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, marcia); coda.consegnato()
        _ = coda.concluso(testo: marcia, durata: 4.25, riuscito: true)
        return coda
    }

    /// La sequenza misurata con la copia strumentata, al secondo giorno dell'andirivieni: la conferma della marcia esce mentre
    /// la voce dice l'istruzione, e la sua conclusione non arriva più. Con la chiusura dietro erano diciannove secondi.
    func test_05_11_6_2_di_chi_esce_sopra_un_altro_si_stima_la_fine() {
        var coda = codaColRitmo()
        _ = coda.accoda("Scegli la casella", testo: "Scegli la casella", interrompente: false, istruzione: true); coda.consegnato(protetto: true)
        XCTAssertFalse(coda.sovrapposto, "nessuno parlava")
        XCTAssertEqual(coda.attesaDellaFine(), CodaAnnunci<String>.attesaMassima("Scegli la casella"))
        XCTAssertNil(coda.istruzioneCompiuta())
        XCTAssertEqual(accoda(&coda, marcia), marcia); coda.consegnato()
        XCTAssertTrue(coda.sovrapposto)
        XCTAssertNil(accoda(&coda, "Giornata conclusa"))
        XCTAssertNil(coda.concluso(testo: "Scegli la casella", durata: 0.03, riuscito: false), "è quella dell'interrotto")
        XCTAssertEqual(coda.attesaDellaFine(), 4.25 + CodaAnnunci<String>.margine, accuracy: 0.01)
        XCTAssertEqual(coda.maiConcluso(turno: coda.turno)?.annuncio, "Giornata conclusa")
    }

    /// Se la notifica arriva lo stesso vale lei, e il controllo che scade dopo non tocca chi è venuto dopo.
    func test_05_11_6_2_se_la_conclusione_arriva_la_stima_non_serve() {
        var coda = codaColRitmo()
        _ = accoda(&coda, "stato"); coda.consegnato()
        XCTAssertEqual(accoda(&coda, marcia, interrompente: true), marcia); coda.consegnato()
        let turno = coda.turno
        _ = accoda(&coda, "Giornata conclusa")
        XCTAssertEqual(coda.concluso(testo: marcia, durata: 4.2, riuscito: true)?.annuncio, "Giornata conclusa"); coda.consegnato()
        XCTAssertFalse(coda.sovrapposto, "chi lo precedeva è arrivato in fondo")
        XCTAssertNil(coda.maiConcluso(turno: turno))
        XCTAssertEqual(coda.inCorso, "Giornata conclusa")
    }

    /// Il ritmo è quello della voce di chi gioca, il più lento degli ultimi; senza ritmo si aspetta come prima; e di chi è
    /// uscito sopra un altro la durata non insegna nulla, perché la sua conclusione arriva quando capita.
    func test_05_11_6_2_il_ritmo_si_impara_soltanto_da_chi_arriva_in_fondo() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "stato"); coda.consegnato()
        _ = accoda(&coda, marcia, interrompente: true); coda.consegnato()
        XCTAssertEqual(coda.attesaDellaFine(), CodaAnnunci<String>.attesaMassima(marcia), "il ritmo non si conosce ancora")
        _ = coda.concluso(testo: marcia, durata: 16.8, riuscito: true)
        _ = accoda(&coda, marcia); coda.consegnato()
        _ = coda.concluso(testo: marcia, durata: 2, riuscito: false)
        for durata in [5.7, 4.25] {
            _ = accoda(&coda, marcia); coda.consegnato()
            _ = coda.concluso(testo: marcia, durata: durata, riuscito: true)
        }
        _ = accoda(&coda, "stato"); coda.consegnato()
        _ = accoda(&coda, marcia, interrompente: true); coda.consegnato()
        XCTAssertEqual(coda.attesaDellaFine(), 5.7 + CodaAnnunci<String>.margine, accuracy: 0.01)
        _ = coda.concluso(testo: marcia, durata: 4, riuscito: true)
        for _ in 0..<CodaAnnunci<String>.annunciDelRitmo {
            _ = accoda(&coda, marcia); coda.consegnato()
            _ = coda.concluso(testo: marcia, durata: 1.14, riuscito: true)
        }
        _ = accoda(&coda, "stato"); coda.consegnato()
        _ = accoda(&coda, marcia, interrompente: true); coda.consegnato()
        XCTAssertEqual(coda.attesaDellaFine(), 1.14 + CodaAnnunci<String>.margine, accuracy: 0.01, "la voce è stata resa più rapida")
    }

    func test_chiusure_ripetute_non_lasciano_indietro_la_coda() {
        var coda = CodaAnnunci<String>()
        // Trenta chiusure di fila, ciascuna con due fatti di fondo, senza che nulla finisca di essere detto.
        for giorno in 1...30 {
            XCTAssertEqual(accoda(&coda, "giornata \(giorno) chiusa", interrompente: true), "giornata \(giorno) chiusa")
            _ = accoda(&coda, "fatto del giorno \(giorno)")
            _ = accoda(&coda, "comincia il giorno \(giorno + 1)")
        }
        XCTAssertEqual(coda.inCorso, "giornata 30 chiusa")
        XCTAssertEqual(coda.inAttesa.map(\.testo), ["fatto del giorno 30", "comincia il giorno 31"],
                       "in attesa restano i soli fatti dell'ultima giornata")
        XCTAssertLessThanOrEqual(coda.interrotti.count, CodaAnnunci<String>.tettoDegliInterrotti,
                                 "gli interrotti ricordati non crescono oltre il tetto")
    }

    /// Nessun caso ferma la coda: una conclusione senza testo, o con un testo che la coda non
    /// riconosce, vale come quella dell'annuncio in corso; e due annunci dallo stesso testo non la
    /// confondono.
    func test_nessuna_conclusione_ferma_la_coda() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "primo")
        _ = accoda(&coda, "secondo")
        XCTAssertEqual(coda.concluso(testo: nil), "secondo", "senza testo: è quella dell'annuncio in corso")
        _ = accoda(&coda, "terzo")
        XCTAssertEqual(coda.concluso(testo: "testo che il sistema ha cambiato"), "terzo",
                       "un testo non riconosciuto: è quella dell'annuncio in corso")
        XCTAssertNil(coda.concluso(testo: "terzo"))

        // Lo stesso testo interrotto e poi in corso: la conclusione vale per quello in corso.
        _ = accoda(&coda, "giornata chiusa")
        _ = accoda(&coda, "giornata chiusa", interrompente: true)
        _ = accoda(&coda, "fatto")
        XCTAssertEqual(coda.concluso(testo: "giornata chiusa"), "fatto",
                       "a testi uguali la coda avanza: non resta mai ferma")
    }

    func test_05_11_6_la_conclusione_della_campagna_supera_e_ogni_altro_evento_si_accoda() {
        XCTAssertTrue(TraduttoreEventiCampagna.supera(.campagnaConclusa(modo: .inverno, vincitore: nil)))
        XCTAssertTrue(TraduttoreEventiCampagna.supera(.campagnaConclusa(modo: .annientamento, vincitore: .giocatore)))
        XCTAssertFalse(TraduttoreEventiCampagna.supera(.stagioneCambiata(stagione: .estate)))
        XCTAssertFalse(TraduttoreEventiCampagna.supera(
            .presidioOrdinato(gruppo: IdGruppo(2), nome: "lupo", casella: Cella(riga: 10, colonna: 5))))
        XCTAssertFalse(TraduttoreEventiCampagna.supera(
            .rifornimentoInterrotto(gruppo: IdGruppo(1), nome: "corvo", casella: Cella(riga: 5, colonna: 5))))
    }

    /// Acceso il lettore di schermo, la coda riparte vuota (incarico 32): ciò che era stato consegnato
    /// a lettore spento non conclude mai, e terrebbe indietro tutto ciò che segue.
    func test_svuotata_la_coda_riparte() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "detto a lettore spento")
        XCTAssertNil(accoda(&coda, "fermo dietro il primo"))
        _ = accoda(&coda, "interrompente a lettore spento", interrompente: true)
        coda.svuota()
        XCTAssertEqual(accoda(&coda, "il primo che si sente"), "il primo che si sente")
        XCTAssertTrue(coda.inAttesa.isEmpty)
        XCTAssertTrue(coda.interrotti.isEmpty)
    }

    // MARK: - La finestra del fuoco (incarico 32, RDA-183)

    func test_la_finestra_resta_aperta_per_il_tempo_in_cui_il_fuoco_puo_arrivare() {
        var finestra = FinestraDelFuoco()
        XCTAssertFalse(finestra.eAperta(a: 10), "nessuna richiesta: chiusa")
        finestra.chiesto(a: 10)
        XCTAssertTrue(finestra.eAperta(a: 10))
        // VoiceOver applica lo spostamento 0,77–0,80 s dopo la richiesta (misurato sui simulatori).
        XCTAssertTrue(finestra.eAperta(a: 10.8))
        XCTAssertTrue(finestra.eAperta(a: 10 + FinestraDelFuoco.durata))
        XCTAssertFalse(finestra.eAperta(a: 10.01 + FinestraDelFuoco.durata))
        finestra.chiesto(a: 20)
        XCTAssertTrue(finestra.eAperta(a: 21), "una richiesta nuova la riapre")
        XCTAssertFalse(finestra.eAperta(a: 19.9), "un istante di prima della richiesta non vi cade")
    }

    /// L'annuncio ACCODATO mentre la finestra è aperta esce a priorità alta anche se esce dopo che si è chiusa
    /// (incarico 34; RDA-201): è uno dei fatti della stessa azione, accodato dietro un annuncio lungo che
    /// accompagna il cambio di schermata. Quando quello finisce VoiceOver legge l'elemento su cui il fuoco è
    /// arrivato, e a priorità predefinita quella lettura taglierebbe il secondo prima che cominci: le notizie
    /// dietro l'annuncio dell'inverno cominciato e della primavera, che il tester non ha mai sentito. Resta alto
    /// l'annuncio accodato prima e uscito a finestra aperta (RDA-183); resta predefinito quello accodato e uscito
    /// a finestra chiusa.
    func test_02_5_5_1_l_annuncio_accodato_a_finestra_aperta_esce_alto_anche_dopo() {
        var finestra = FinestraDelFuoco()
        finestra.chiesto(a: 10)
        // Ciò che conta è se la finestra era aperta QUANDO l'annuncio è entrato in coda: lo si decide allora, perché
        // dopo il gioco chiede il fuoco ancora — la conferma alla comparsa della schermata (RDA-192) — e la finestra
        // ricorda soltanto l'ultima richiesta. Misurato: decidendolo all'uscita con l'istante d'ingresso, le notizie
        // della primavera uscivano ordinarie lo stesso.
        let conLInverno = finestra.eAperta(a: 10.1)
        finestra.chiesto(a: 10.9)
        XCTAssertTrue(finestra.alta(apertaAllIngresso: conLInverno, esceA: 24.3),
                      "accodato con l'inverno, esce dopo l'annuncio lungo e dopo la conferma del fuoco")
        XCTAssertTrue(finestra.alta(apertaAllIngresso: finestra.eAperta(a: 9), esceA: 11.5),
                      "accodato prima, esce mentre il fuoco arriva")
        XCTAssertFalse(finestra.alta(apertaAllIngresso: finestra.eAperta(a: 15), esceA: 16), "accodato e uscito a finestra chiusa")
        XCTAssertFalse(FinestraDelFuoco().alta(apertaAllIngresso: false, esceA: 2), "senza richieste del fuoco, mai")
    }

    // MARK: - La conferma del fuoco (incarico 32, RDA-192)

    /// VoiceOver ha portato il fuoco su un altro elemento della schermata: la richiesta si rinnova, una volta
    /// sola, e poi chi si muove è chi gioca.
    func test_02_5_7_la_richiesta_perduta_si_rinnova_una_volta_sola() {
        var conferma = ConfermaDelFuoco()
        XCTAssertFalse(conferma.raggiunto(bersaglio: false, a: 5), "nessuna richiesta: non c'è nulla da rinnovare")
        conferma.chiesto(a: 10)
        XCTAssertTrue(conferma.raggiunto(bersaglio: false, a: 10.8))
        XCTAssertFalse(conferma.raggiunto(bersaglio: false, a: 11.6), "rinnovata una volta, non due")
        conferma.chiesto(a: 20)
        XCTAssertTrue(conferma.raggiunto(bersaglio: false, a: 20.8), "una richiesta nuova ricomincia")
    }

    /// Arrivato il fuoco dove il gioco l'ha chiesto, uno scorrimento di chi gioca non si contrasta.
    func test_02_5_7_arrivato_il_fuoco_chi_si_muove_e_chi_gioca() {
        var conferma = ConfermaDelFuoco()
        conferma.chiesto(a: 10)
        XCTAssertFalse(conferma.raggiunto(bersaglio: true, a: 10.8))
        XCTAssertFalse(conferma.raggiunto(bersaglio: false, a: 11), "lo scorrimento all'elemento dopo")
    }

    /// Finché la richiesta è in viaggio, ciò che riceve il fuoco non la conferma e non la smentisce: il sistema
    /// può passare dall'elemento chiesto e poi applicarla su un altro, o passare da un altro e applicarla bene.
    func test_02_5_7_finche_la_richiesta_e_in_viaggio_il_fuoco_non_conta() {
        var conferma = ConfermaDelFuoco()
        conferma.chiesto(a: 10)
        XCTAssertFalse(conferma.raggiunto(bersaglio: true, a: 10.07), "il sistema passa dall'elemento chiesto")
        XCTAssertTrue(conferma.raggiunto(bersaglio: false, a: 10.8), "e la applica su un altro: si rinnova")
        conferma.chiesto(a: 20)
        XCTAssertFalse(conferma.raggiunto(bersaglio: false, a: 20.03), "il sistema passa da un altro elemento")
        XCTAssertFalse(conferma.raggiunto(bersaglio: true, a: 20.9), "e la applica dove il gioco l'ha chiesta")
        XCTAssertFalse(conferma.raggiunto(bersaglio: false, a: 21.2), "poi chi si muove è chi gioca")
        conferma.chiesto(a: 30)
        XCTAssertTrue(conferma.raggiunto(bersaglio: false, a: 30 + ConfermaDelFuoco.viaggio))
    }

    /// Passato il tempo in cui la richiesta può ancora arrivare, il fuoco è di chi gioca.
    func test_02_5_7_passato_il_tempo_la_richiesta_non_si_rinnova() {
        var conferma = ConfermaDelFuoco()
        conferma.chiesto(a: 10)
        XCTAssertTrue(conferma.raggiunto(bersaglio: false, a: 10 + FinestraDelFuoco.durata))
        conferma.chiesto(a: 20)
        XCTAssertFalse(conferma.raggiunto(bersaglio: false, a: 20.01 + FinestraDelFuoco.durata))
        XCTAssertFalse(conferma.raggiunto(bersaglio: false, a: 20.02 + FinestraDelFuoco.durata))
    }

    /// Gli eventi a cui segue un'altra schermata, e nessun altro.
    func test_gli_eventi_che_cambiano_schermata() {
        XCTAssertTrue(TraduttoreEventiCampagna.cambiaSchermata(.campagnaConclusa(modo: .inverno, vincitore: nil)))
        XCTAssertFalse(TraduttoreEventiCampagna.cambiaSchermata(.giornataAperta(giorno: 2)))
        XCTAssertFalse(TraduttoreEventiCampagna.cambiaSchermata(.battagliaInnescata(casella: Cella(riga: 1, colonna: 1), daImboscata: false)),
                       "una battaglia in sospeso non porta altrove: il passaggio lo decide il giocatore (02 §5.6)")
        XCTAssertTrue(TraduttoreEventi.cambiaSchermata(.battagliaConclusa(EsitoBattaglia(sconfitto: .avversario, modo: .annientamento, turni: 3))))
        XCTAssertFalse(TraduttoreEventi.cambiaSchermata(.turnoIniziato(parte: .giocatore, numeroGiro: 2)))
        XCTAssertTrue(TraduttoreEventiRegno.cambiaSchermata(.campagnaAperta(fronte: "guado")))
        XCTAssertTrue(TraduttoreEventiRegno.cambiaSchermata(.invernoCominciato(anno: 1, entrata: .vuote, mantenimento: .vuote, sciolti: [])))
        XCTAssertTrue(TraduttoreEventiRegno.cambiaSchermata(.primaveraCominciata(anno: 2, perduto: .vuote, ingressi: [], migliorati: [], miglioramentiPerduti: [])))
        XCTAssertFalse(TraduttoreEventiRegno.cambiaSchermata(.stazioneAperta(stazione: 2)),
                       "fra le schermate dell'inverno gli elementi si aggiornano sul posto e il fuoco resta (02 §8.7.3)")
        XCTAssertFalse(TraduttoreEventiRegno.cambiaSchermata(.unitaDestinata(unita: "lupo", alFronte: true)))
    }

    // MARK: - L'annuncio caduto (incarico 41; RDA-240)

    /// La chiusura che apre l'estate, com'è stata registrata: «Giornata conclusa» esce mentre VoiceOver comincia a
    /// leggere la casella, e cade in cinque centesimi. Si dice di nuovo, prima di ciò che la segue.
    func test_l_annuncio_caduto_si_dice_di_nuovo_prima_di_cio_che_lo_segue() throws {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "Corvo presidia"); coda.consegnato()
        _ = accoda(&coda, "Giornata conclusa: comincia il giorno 31")
        _ = accoda(&coda, "Nuova stagione: estate")
        // La conferma è stata tagliata dopo un secondo: la frase dopo aspetta un respiro.
        let prima = try XCTUnwrap(coda.concluso(testo: "Corvo presidia", durata: 1.07, riuscito: false))
        XCTAssertEqual(prima.annuncio, "Giornata conclusa: comincia il giorno 31")
        XCTAssertGreaterThan(prima.dopo, 0)
        XCTAssertTrue(coda.aspettaDiUscire)
        coda.consegnato()
        let diNuovo = try XCTUnwrap(coda.concluso(testo: prima.annuncio, durata: 0.05, riuscito: false))
        XCTAssertEqual(diNuovo.annuncio, prima.annuncio, "caduta: si dice di nuovo")
        XCTAssertGreaterThan(diNuovo.dopo, 0)
        coda.consegnato()
        let poi = try XCTUnwrap(coda.concluso(testo: prima.annuncio, durata: 2.9, riuscito: true))
        XCTAssertEqual(poi.annuncio, "Nuova stagione: estate")
        XCTAssertEqual(poi.dopo, 0, "detta fino in fondo: la frase dopo esce subito")
    }

    /// Chi la notifica dà per riuscito dopo quasi nulla è caduto lo stesso; e nessun annuncio ferma la coda: dopo le
    /// ripetizioni si passa oltre.
    func test_un_annuncio_che_cade_sempre_non_ferma_la_coda() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "primo"); _ = accoda(&coda, "secondo")
        for _ in 0..<CodaAnnunci<String>.ripetizioni {
            XCTAssertEqual(coda.concluso(testo: "primo", durata: 0.0, riuscito: true)?.annuncio, "primo")
        }
        XCTAssertEqual(coda.concluso(testo: "primo", durata: 0.0, riuscito: true)?.annuncio, "secondo")
        XCTAssertEqual(coda.inCorso, "secondo")
    }

    /// L'annuncio che chi gioca interrompe, muovendosi dopo averne sentito l'inizio, non si ripete.
    func test_l_annuncio_interrotto_da_chi_gioca_non_si_ripete() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "una frase lunga"); _ = accoda(&coda, "la frase dopo")
        XCTAssertEqual(coda.concluso(testo: "una frase lunga", durata: 1.4, riuscito: false)?.annuncio, "la frase dopo")
    }

    /// L'esito chiesto da chi gioca supera anche chi aspetta di uscire: la consegna rimandata non vale più, e chi non
    /// era ancora uscito non lascia una conclusione da aspettare.
    func test_l_esito_supera_chi_aspetta_di_uscire() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "fatto"); coda.consegnato()
        XCTAssertNotNil(coda.concluso(testo: "fatto", durata: 0.05, riuscito: false))
        let turno = coda.turno
        XCTAssertEqual(accoda(&coda, "esito", interrompente: true), "esito")
        XCTAssertNotEqual(coda.turno, turno, "chi aveva rimandato la consegna se ne accorge")
        XCTAssertFalse(coda.aspettaDiUscire)
        XCTAssertTrue(coda.interrotti.isEmpty)
        // La conclusione tardiva di un annuncio interrotto davvero non fa ripetere né avanzare nulla.
        coda.consegnato()
        _ = accoda(&coda, "esito nuovo", interrompente: true)
        XCTAssertNil(coda.concluso(testo: "esito", durata: 0.1, riuscito: false))
        XCTAssertEqual(coda.inCorso, "esito nuovo")
    }

    /// Lo stato chiesto due volte di fila: la conclusione del primo, che ha lo stesso testo, non fa ripetere il secondo.
    func test_lo_stesso_testo_chiesto_due_volte_non_si_ripete() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "Giorno 1", interrompente: true); coda.consegnato()
        _ = accoda(&coda, "Giorno 1", interrompente: true); coda.consegnato()
        XCTAssertNil(coda.concluso(testo: "Giorno 1", durata: 0.0, riuscito: false))
        XCTAssertEqual(coda.inCorso, "Giorno 1")
        XCTAssertNil(coda.concluso(testo: "Giorno 1", durata: 4, riuscito: true))
        XCTAssertNil(coda.inCorso)
    }

    // MARK: - L'annuncio di cui non si sa più nulla (incarico 41; RDA-247)

    /// La sequenza misurata: lo stato chiesto col tocco magico, il fuoco che si sposta e lo taglia, nessuna notifica; poi
    /// gli ordini e la chiusura della giornata. Prima restavano fermi finché qualcosa non interrompeva.
    func test_un_annuncio_tagliato_senza_notifica_non_ferma_la_coda() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "stato", interrompente: true); coda.consegnato()
        let turno = coda.turno
        XCTAssertTrue(coda.fuocoArrivato(dopo: 5.7, chiestoDalGioco: true), "a priorità predefinita la lettura taglia")
        XCTAssertNil(accoda(&coda, "Corvo presidia"))
        XCTAssertNil(accoda(&coda, "Giornata conclusa"))
        let uscita = coda.maiConcluso(turno: turno)
        XCTAssertEqual(uscita?.annuncio, "Corvo presidia")
        XCTAssertEqual(uscita?.dopo, 0)
        coda.consegnato()
        // La notifica arriva tardi, appena il seguente è uscito: non lo fa passare per caduto e non fa avanzare la coda.
        XCTAssertNil(coda.concluso(testo: "stato", durata: 0.01, riuscito: false))
        XCTAssertEqual(coda.inCorso, "Corvo presidia")
        XCTAssertEqual(coda.concluso(testo: "Corvo presidia", durata: 2, riuscito: true)?.annuncio, "Giornata conclusa")
    }

    func test_se_la_notifica_arriva_il_controllo_non_fa_nulla() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "stato"); coda.consegnato()
        _ = accoda(&coda, "Giornata conclusa")
        let turno = coda.turno
        XCTAssertTrue(coda.fuocoArrivato(dopo: 3, chiestoDalGioco: false))
        XCTAssertEqual(coda.concluso(testo: "stato", durata: 3.1, riuscito: false)?.annuncio, "Giornata conclusa")
        coda.consegnato()
        XCTAssertNil(coda.maiConcluso(turno: turno))
        XCTAssertEqual(coda.inCorso, "Giornata conclusa")
    }

    /// A priorità alta la lettura di ciò che compare da sé non taglia l'annuncio; il gesto di chi gioca sì.
    func test_l_annuncio_protetto_lo_taglia_soltanto_chi_gioca() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "Giornata conclusa"); coda.consegnato(protetto: true)
        XCTAssertFalse(coda.fuocoArrivato(dopo: 0.8, chiestoDalGioco: true))
        XCTAssertTrue(coda.fuocoArrivato(dopo: 1.2, chiestoDalGioco: false))
        XCTAssertFalse(coda.fuocoArrivato(dopo: 1.6, chiestoDalGioco: false), "un controllo basta")
    }

    func test_chi_e_tagliato_appena_cominciato_si_dice_di_nuovo_al_piu_due_volte() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "Giornata conclusa"); coda.consegnato()
        _ = accoda(&coda, "Nuova stagione: estate")
        for _ in 0..<2 {
            XCTAssertTrue(coda.fuocoArrivato(dopo: 0.1, chiestoDalGioco: true))
            XCTAssertEqual(coda.maiConcluso(turno: coda.turno)?.annuncio, "Giornata conclusa")
            coda.consegnato()
        }
        XCTAssertTrue(coda.fuocoArrivato(dopo: 0.1, chiestoDalGioco: true))
        XCTAssertEqual(coda.maiConcluso(turno: coda.turno)?.annuncio, "Nuova stagione: estate")
    }

    /// La rete di sicurezza: anche senza alcuno spostamento del fuoco nessun annuncio ferma la coda per sempre; e aspetta
    /// molto più di quanto una frase dura, perché una voce lenta non sia tagliata.
    func test_un_annuncio_mai_concluso_si_da_per_finito() {
        var coda = CodaAnnunci<String>()
        _ = accoda(&coda, "stato"); coda.consegnato()
        let turno = coda.turno
        XCTAssertNil(coda.maiConcluso(turno: turno), "niente aspettava, e la coda è libera")
        XCTAssertNil(coda.inCorso)
        XCTAssertEqual(accoda(&coda, "Giornata conclusa"), "Giornata conclusa", "il seguente esce subito")
        XCTAssertNil(coda.maiConcluso(turno: turno), "un controllo vecchio non tocca chi è venuto dopo")
        XCTAssertEqual(coda.inCorso, "Giornata conclusa")
        // Centosettantadue caratteri durano una dozzina di secondi alla voce predefinita (misurato).
        XCTAssertGreaterThan(CodaAnnunci<String>.attesaMassima(String(repeating: "a", count: 172)), 40)
    }
}
