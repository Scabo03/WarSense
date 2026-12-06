import XCTest
import Dati
import Motore
import Sessione
@testable import WarSense

/// Le prove del comportamento del fuoco e degli annunci (05 §14.4, incarico fase B):
/// automatiche, non per constatazione manuale. Ospitate nell'applicazione vera.
@MainActor
final class AnnunciEFuocoTest: XCTestCase {

    var ambiente: Ambiente!

    override func setUpWithError() throws {
        ambiente = try Ambiente()
    }

    private func statoDiProva() throws -> StatoBattaglia {
        let scenario = try PartitaCorrente.scenarioDiProva()
        return try FabbricaBattaglia.crea(scenario: scenario, valori: ambiente.valori).0
    }

    private func costruttore(_ stato: StatoBattaglia, _ verbosita: Verbosita) -> CostruttoreAnnunci {
        CostruttoreAnnunci(testi: ambiente.testi, motore: MotoreBattaglia(valori: ambiente.valori),
                           stato: stato, verbosita: verbosita)
    }

    // MARK: - Annunci di cella (02 §3)

    func test_02_3_2_testa_fissa_sempre_presente_mai_tagliata() throws {
        let stato = try statoDiProva()
        for verbosita in Verbosita.allCases {
            let c = costruttore(stato, verbosita)
            for cella in [Cella(riga: 1, colonna: 1), Cella(riga: 5, colonna: 5),
                          Cella(riga: 10, colonna: 10)] {
                let etichetta = c.etichettaCella(cella)
                let testa = ambiente.testi.frase("cella.testa", cella.riga, cella.colonna).testo
                XCTAssertTrue(etichetta.contains(testa),
                              "la testa fissa non si taglia mai (02 §3.9): \(etichetta)")
            }
        }
    }

    /// Con un elemento selezionato la cella comincia dalla sua posizione e chiude con la disponibilità
    /// (02 §3.3 dalla versione 2.8, incarico 29): la testa fissa resta in testa, il costo e il residuo —
    /// o il motivo chiuso — vengono dopo il contenuto, e non si tagliano. Fino alla versione 2.7 la
    /// disponibilità precedeva la testa; la prova verificava lo stesso, nell'ordine di allora.
    func test_02_3_3_con_selezione_la_cella_comincia_dalla_posizione_e_chiude_con_la_disponibilita() throws {
        var stato = try statoDiProva()
        stato.selezione[.giocatore] = 0
        for verbosita in Verbosita.allCases {
            let c = costruttore(stato, verbosita)
            // Cella valida della zona di schieramento: la testa, poi il costo e il residuo in coda.
            let valida = c.etichettaCella(Cella(riga: 10, colonna: 1))
            XCTAssertTrue(valida.hasPrefix(ambiente.testi.frase("cella.testa", 10, 1).testo),
                          "la testa apre l'annuncio (02 §3.3): \(valida)")
            let esito = try XCTUnwrap(MotoreBattaglia(valori: ambiente.valori)
                .valida(.piazza(cella: Cella(riga: 10, colonna: 1)), parte: .giocatore, stato: stato).costi)
            XCTAssertTrue(valida.hasSuffix(ambiente.testi.frase("cella.disponibile", Int(esito.volume),
                                                                Int(esito.residuoDopo)).testo),
                          "il costo e il residuo chiudono l'annuncio, a ogni verbosità: \(valida)")
            // Cella fuori zona: la testa, poi il motivo chiuso in coda (02 §3.5).
            let fuoriZona = c.etichettaCella(Cella(riga: 5, colonna: 1))
            XCTAssertTrue(fuoriZona.hasPrefix(ambiente.testi.frase("cella.testa", 5, 1).testo), fuoriZona)
            XCTAssertTrue(fuoriZona.hasSuffix(ambiente.testi.termine("cella.troppo_avanzata").testo),
                          "il motivo chiude l'annuncio: \(fuoriZona)")
            // L'ostacolo usa il suo termine chiuso (02 §3.5.1).
            let ostacolo = c.etichettaCella(Cella(riga: 5, colonna: 5))
            XCTAssertTrue(ostacolo.hasPrefix(ambiente.testi.frase("cella.testa", 5, 5).testo), ostacolo)
            XCTAssertTrue(ostacolo.hasSuffix(ambiente.testi.termine("cella.ostacolo").testo), ostacolo)
        }
    }

    func test_02_3_10_nel_sintetico_la_cella_vuota_e_poche_parole() throws {
        let stato = try statoDiProva()
        let sintetico = costruttore(stato, .sintetico).etichettaCella(Cella(riga: 7, colonna: 3))
        XCTAssertEqual(sintetico, ambiente.testi.frase("cella.testa", 7, 3).testo,
                       "cella vuota nel sintetico: la sola testa (02 §3.10)")
        let normale = costruttore(stato, .normale).etichettaCella(Cella(riga: 7, colonna: 3))
        XCTAssertTrue(normale.count > sintetico.count,
                      "i livelli tagliano dalla coda (00 §9.5)")
    }

    func test_01_15_3_1_il_resoconto_ha_le_voci_in_ordine_fisso() throws {
        var stato = try statoDiProva()
        stato.esito = EsitoBattaglia(sconfitto: .avversario, modo: .annientamento, turni: 12)
        let voci = costruttore(stato, .normale).vociResoconto()
        XCTAssertEqual(voci.count, 7, "le voci del resoconto applicabili allo scontro singolo")
        XCTAssertTrue(voci[0].contains(ambiente.testi.frase("resoconto.modo_annientamento").testo),
                      "la prima voce è l'esito (01 §15.3.1)")
        for voce in voci {
            XCTAssertFalse(voce.contains(Testi.segnaposto), "chiave irrisolta: \(voce)")
        }
    }

    /// La sconfitta dice chi si è ritirato o è stato annientato (incarico 34): fino alla build 34 il resoconto diceva
    /// «Sconfitta: si è ritirato», una frase senza soggetto, che il tester ha sentito alla fine di una battaglia persa
    /// con la resa. Il soggetto sono le forze del giocatore, al femminile plurale, che non presume il genere di chi gioca.
    func test_01_15_3_1_la_sconfitta_dice_chi_si_e_ritirato() throws {
        var stato = try statoDiProva()
        stato.esito = EsitoBattaglia(sconfitto: .giocatore, modo: .ritirataCompiuta, turni: 25)
        XCTAssertEqual(costruttore(stato, .normale).vociResoconto().first, "Sconfitta: le tue forze si sono ritirate")
        stato.esito = EsitoBattaglia(sconfitto: .giocatore, modo: .annientamento, turni: 9)
        XCTAssertEqual(costruttore(stato, .normale).vociResoconto().first, "Sconfitta: le tue forze sono state annientate")
        // la vittoria resta com'era: il soggetto è l'avversario
        stato.esito = EsitoBattaglia(sconfitto: .avversario, modo: .ritirataCompiuta, turni: 12)
        XCTAssertEqual(costruttore(stato, .normale).vociResoconto().first, "Vittoria: l'avversario si è ritirato")
    }

    // MARK: - Elementi persistenti e fuoco (00 §11, RDA-03)

    func test_00_11_1_elementi_persistenti_e_fuoco_mai_mosso_senza_richiesta() async throws {
        // Il registro del fuoco è del processo: si azzera PRIMA di aprire la schermata, così che
        // lo spostamento d'apertura letto sotto sia di questa schermata e non di una prova
        // precedente (incarico 27).
        Fuoco.azzeraRegistro()
        let partita = try await PartitaCorrente(nuova: ambiente)
        let schermata = SchermataBattaglia(partita: partita)
        let finestra = UIWindow(frame: UIScreen.main.bounds)
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        try await attendiApertura(schermata)
        XCTAssertEqual(schermata.elementiPerProva.count, 100, "una griglia da cento celle")

        // Identità: gli elementi si creano una volta sola (05 §10.1).
        let identitaPrima = schermata.elementiPerProva.mapValues { ObjectIdentifier($0) }
        XCTAssertEqual(schermata.registroFuocoPerProva.last, .schermataAperta,
                       "l'unico movimento del fuoco è l'apertura della schermata (02 §2.9)")
        Fuoco.azzeraRegistro()

        // Una sequenza di gioco vera: selezione e piazzamento.
        _ = try await partita.esegui(.seleziona(indiceDeck: 0))
        _ = try await partita.esegui(.piazza(cella: Cella(riga: 10, colonna: 1)))
        try await Task.sleep(nanoseconds: 200_000_000) // l'aggiornamento è sul posto

        let identitaDopo = schermata.elementiPerProva.mapValues { ObjectIdentifier($0) }
        XCTAssertEqual(identitaPrima, identitaDopo,
                       "gli elementi non si ricreano mai durante l'uso (00 §11.1, RDA-03)")
        XCTAssertTrue(schermata.registroFuocoPerProva.isEmpty,
                       "dopo il piazzamento il fuoco resta dove l'utente lo ha lasciato (00 §11.3)")

        // L'etichetta della cella piazzata è stata aggiornata sul posto, con la
        // lettera in posizione fissa dopo il nome (01 §9.4.3, 02 §3.8.1).
        let etichetta = schermata.elementiPerProva[Cella(riga: 10, colonna: 1)]?.accessibilityLabel ?? ""
        let nomeConLettera = ambiente.testi.nomeIsolato(ambiente.testi.soggetto(.unita, "fanteria_leggera")).testo
            + " " + ambiente.testi.termine("lettera.1").testo
        XCTAssertTrue(etichetta.contains(nomeConLettera),
                      "aggiornamento sul posto con la lettera: \(etichetta)")
    }

    func test_00_11_3_esaurimento_del_deck_senza_spostare_il_fuoco() async throws {
        Fuoco.azzeraRegistro()
        let partita = try await PartitaCorrente(nuova: ambiente)
        let schermata = SchermataBattaglia(partita: partita)
        let finestra = UIWindow(frame: UIScreen.main.bounds)
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        try await attendiApertura(schermata)
        // Esaurisce l'elemento con due esemplari (i tiratori, indice 2).
        Fuoco.azzeraRegistro()
        _ = try await partita.esegui(.seleziona(indiceDeck: 2))
        _ = try await partita.esegui(.piazza(cella: Cella(riga: 10, colonna: 4)))
        _ = try await partita.esegui(.piazza(cella: Cella(riga: 10, colonna: 5)))
        try await Task.sleep(nanoseconds: 200_000_000)
        let stato = await partita.stato
        XCTAssertNil(stato.selezione[.giocatore], "deselezione automatica (01 §8.4)")
        XCTAssertTrue(schermata.registroFuocoPerProva.isEmpty,
                       "l'esaurimento non muove il fuoco (00 §11.3, 02 §5.3)")
    }

    /// Attende che l'apertura della schermata sia CONCLUSA: gli elementi creati E lo spostamento
    /// del fuoco d'apertura avvenuto. `SchermataBattaglia.avvia()` crea gli elementi, poi passa da
    /// un punto di sospensione (`await partita.eventiIniziali`) e SOLO DOPO sposta il fuoco
    /// d'apertura. Fino all'incarico 26 queste prove attendevano i soli elementi: su una macchina
    /// lenta leggevano il registro a metà dell'apertura, e la 00_11_1 trovava il registro vuoto
    /// mentre la 00_11_3 vedeva arrivare lo spostamento d'apertura DOPO averlo azzerato. È il rosso
    /// dell'integrazione continua dal 2026-08-07, riprodotto con lo strumentario di agosto
    /// (incarico 27). Le asserzioni non cambiano; cambia soltanto il momento in cui si guardano.
    private func attendiApertura(_ schermata: SchermataBattaglia) async throws {
        for _ in 0..<250 where schermata.elementiPerProva.isEmpty
            || !schermata.registroFuocoPerProva.contains(.schermataAperta) {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
    }
}
