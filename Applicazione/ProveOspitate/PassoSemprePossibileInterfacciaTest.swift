import XCTest
import Dati
import Motore
import Sessione
@testable import WarSense

/// IL PASSO CHE SPENDE TUTTO IL TURNO, com'è annunciato (01 §9.5.0.4; 02 §3.3.1, §9.2.3; incarico 33): la
/// cella lo dichiara al posto del costo e del residuo, prima della conferma, e la designazione ne dichiara la
/// conseguenza una volta sola. Ospitate nell'applicazione vera, sulla schermata vera.
@MainActor
final class PassoSemprePossibileInterfacciaTest: XCTestCase {

    var ambiente: Ambiente!

    override func setUpWithError() throws {
        ambiente = try Ambiente()
    }

    /// Lo scontro di chi porta il reparto ingombrante degli scenari: ventiquattro fanti pesanti e sei fanti
    /// leggeri, contro sei fanti leggeri.
    private func scenario() -> ScenarioBattaglia {
        ScenarioBattaglia(
            formato: "cento", caratteristica: "campo_aperto", ostacoli: [], primoOccupante: .giocatore, imboscata: false,
            deckGiocatore: [.init(archetipo: "fanteria_pesante", protezione: .antiSaturazione, atomi: 24, esemplari: 1),
                            .init(archetipo: "fanteria_leggera", protezione: .antiSaturazione, atomi: 6, esemplari: 1)],
            deckAvversario: [.init(archetipo: "fanteria_leggera", protezione: .antiSaturazione, atomi: 6, esemplari: 1)],
            ufficialeAvversario: "ufficiale_prova")
    }

    private func costruttore(_ stato: StatoBattaglia) -> CostruttoreAnnunci {
        CostruttoreAnnunci(testi: ambiente.testi, motore: MotoreBattaglia(valori: ambiente.valori),
                           stato: stato, verbosita: .normale)
    }

    /// Lo stato al secondo turno del giocatore: il reparto ingombrante in riga 10, cella 5, il volume intatto.
    private func statoConIlRepartoInCampo() throws -> (StatoBattaglia, Sciame) {
        let motore = MotoreBattaglia(valori: ambiente.valori)
        var stato = try FabbricaBattaglia.crea(scenario: scenario(), valori: ambiente.valori).0
        stato = motore.applica(.seleziona(indiceDeck: 0), parte: .giocatore, stato: stato).0
        stato = motore.applica(.piazza(cella: Cella(riga: 10, colonna: 5)), parte: .giocatore, stato: stato).0
        stato = motore.applica(.fineTurno, parte: .giocatore, stato: stato).0
        let tattico = TatticoBattaglia(motore: motore, ufficiale: try XCTUnwrap(ambiente.valori.ufficiali["ufficiale_prova"]),
                                       parte: .avversario)
        var passi = 0
        while stato.parteDiTurno == .avversario, stato.esito == nil, passi < 200 {
            passi += 1
            stato = motore.applica(tattico.prossimoComando(stato: stato), parte: .avversario, stato: stato).0
        }
        let pesante = try XCTUnwrap(stato.sciamiOrdinati.first { $0.parte == .giocatore && $0.archetipo == "fanteria_pesante" })
        return (stato, pesante)
    }

    // MARK: - La cella in designazione (02 §3.3.1)

    func test_02_3_3_1_la_cella_dichiara_il_passo_che_spende_tutto_il_turno_al_posto_del_costo_e_del_residuo() throws {
        let (stato, pesante) = try statoConIlRepartoInCampo()
        let motore = MotoreBattaglia(valori: ambiente.valori)
        let avanti = try XCTUnwrap(stato.griglia.vicini(di: pesante.posizione).filter { $0.riga == 9 }.sorted().first)
        let costi = try XCTUnwrap(motore.valida(.muovi(sciame: pesante.id, percorso: [avanti]), parte: .giocatore, stato: stato).costi)
        XCTAssertTrue(costi.tuttoIlTurno, "la premessa: il passo in avanti del reparto spende tutto il turno")
        let disponibile = try XCTUnwrap(stato.bilancio[.giocatore]).disponibile
        for verbosita in Verbosita.allCases {
            let c = CostruttoreAnnunci(testi: ambiente.testi, motore: motore, stato: stato, verbosita: verbosita)
            let etichetta = c.etichettaCella(avanti, designazione: .movimento(sciame: pesante.id))
            XCTAssertTrue(etichetta.hasPrefix(ambiente.testi.frase("cella.testa", avanti.riga, avanti.colonna).testo), etichetta)
            XCTAssertTrue(etichetta.hasSuffix(ambiente.testi.frase("cella.disponibile_tutto_il_turno", Int(disponibile)).testo),
                          "a ogni verbosità la cella chiude dichiarando che il passo costa tutto il volume del turno: \(etichetta)")
            XCTAssertFalse(etichetta.contains(ambiente.testi.frase("cella.disponibile", Int(disponibile), 0).testo),
                           "e non con la forma ordinaria del costo e del residuo: \(etichetta)")
            XCTAssertFalse(etichetta.contains(Testi.segnaposto), etichetta)
        }
    }

    /// Chi paga il proprio passo sente il costo e il residuo, come sempre.
    func test_02_3_3_chi_paga_il_proprio_passo_sente_il_costo_e_il_residuo() throws {
        let motore = MotoreBattaglia(valori: ambiente.valori)
        var (stato, _) = try statoConIlRepartoInCampo()
        stato = motore.applica(.seleziona(indiceDeck: 1), parte: .giocatore, stato: stato).0
        stato = motore.applica(.piazza(cella: Cella(riga: 10, colonna: 2)), parte: .giocatore, stato: stato).0
        stato = motore.applica(.fineTurno, parte: .giocatore, stato: stato).0
        stato = motore.applica(.fineTurno, parte: .avversario, stato: stato).0
        let leggera = try XCTUnwrap(stato.sciamiOrdinati.first { $0.parte == .giocatore && $0.archetipo == "fanteria_leggera" })
        let avanti = try XCTUnwrap(stato.griglia.vicini(di: leggera.posizione).filter { $0.riga == 9 }.sorted().first)
        let costi = try XCTUnwrap(motore.valida(.muovi(sciame: leggera.id, percorso: [avanti]), parte: .giocatore, stato: stato).costi)
        XCTAssertFalse(costi.tuttoIlTurno)
        let etichetta = costruttore(stato).etichettaCella(avanti, designazione: .movimento(sciame: leggera.id))
        XCTAssertTrue(etichetta.hasSuffix(ambiente.testi.frase("cella.disponibile", Int(costi.volume), Int(costi.residuoDopo)).testo), etichetta)
    }

    // MARK: - L'annuncio della designazione (02 §9.2.3)

    func test_02_9_2_3_la_designazione_dichiara_una_volta_la_conseguenza_del_passo_che_spende_il_turno() throws {
        let motore = MotoreBattaglia(valori: ambiente.valori)
        var (stato, pesante) = try statoConIlRepartoInCampo()
        XCTAssertEqual(costruttore(stato).annuncioDesignazioneMovimento(per: pesante.id).testo,
                       ambiente.testi.frase("pannello.designazione_avviata_tutto_il_turno").testo)
        // Il reparto leggero, nello stesso campo, sente l'annuncio di sempre.
        stato = motore.applica(.seleziona(indiceDeck: 1), parte: .giocatore, stato: stato).0
        stato = motore.applica(.piazza(cella: Cella(riga: 10, colonna: 2)), parte: .giocatore, stato: stato).0
        stato = motore.applica(.fineTurno, parte: .giocatore, stato: stato).0
        stato = motore.applica(.fineTurno, parte: .avversario, stato: stato).0
        let leggera = try XCTUnwrap(stato.sciamiOrdinati.first { $0.parte == .giocatore && $0.archetipo == "fanteria_leggera" })
        XCTAssertEqual(costruttore(stato).annuncioDesignazioneMovimento(per: leggera.id).testo,
                       ambiente.testi.frase("pannello.designazione_avviata").testo)
        XCTAssertNotEqual(ambiente.testi.frase("pannello.designazione_avviata_tutto_il_turno").testo,
                          ambiente.testi.frase("pannello.designazione_avviata").testo)
        XCTAssertFalse(ambiente.testi.frase("pannello.designazione_avviata_tutto_il_turno").testo.contains(Testi.segnaposto))
    }

    // MARK: - La schermata vera

    /// Sulla schermata della battaglia: il pannello del reparto ingombrante offre lo spostamento, la
    /// designazione annuncia la conseguenza, la cella dichiara il passo, e la conferma lo esegue — il reparto
    /// è una riga più avanti e il volume del turno è finito.
    func test_01_9_5_0_4_sulla_schermata_il_reparto_ingombrante_fa_il_passo_e_il_volume_del_turno_finisce() async throws {
        let radice = UIViewController()
        let finestra = UIWindow(frame: UIScreen.main.bounds)
        finestra.rootViewController = radice
        finestra.makeKeyAndVisible()

        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("passo-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        let partita = try await PartitaCorrente(daCampagna: ambiente, scenario: scenario(), cartella: cartella,
                                                identificatore: "passo-sempre-possibile")
        let schermata = SchermataBattaglia(partita: partita)
        schermata.modalPresentationStyle = .fullScreen
        radice.present(schermata, animated: false)
        for _ in 0..<250 where schermata.elementiPerProva.isEmpty {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        let partenza = Cella(riga: 10, colonna: 5)
        _ = try await partita.esegui(.seleziona(indiceDeck: 0))
        _ = try await partita.esegui(.piazza(cella: partenza))
        _ = try await partita.esegui(.fineTurno)
        var stato = await partita.stato
        for _ in 0..<250 where stato.parteDiTurno != .giocatore {
            try await Task.sleep(nanoseconds: 20_000_000)
            stato = await partita.stato
        }
        XCTAssertEqual(stato.parteDiTurno, .giocatore, "il turno è tornato al giocatore")
        try await Task.sleep(nanoseconds: 300_000_000)
        let pesante = try XCTUnwrap(stato.occupante(di: partenza))
        let disponibile = try XCTUnwrap(stato.bilancio[.giocatore]).disponibile

        XCTAssertTrue(schermata.attiva(partenza), "l'attivazione del proprio reparto apre il pannello")
        for _ in 0..<250 where !(schermata.presentedViewController is UIAlertController) {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        let voce = try XCTUnwrap(schermata.vociPannelloPerProva.first {
            $0.titolo == self.ambiente.testi.frase("pannello.designa_movimento").testo
        }, "lo spostamento si offre: \(schermata.vociPannelloPerProva.map(\.titolo))")
        Fuoco.azzeraRegistro()
        ambiente.segnali.azzeraAnnunciPronunciati()
        voce.esegui()
        for _ in 0..<250 where schermata.presentedViewController is UIAlertController {
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo),
                       [ambiente.testi.frase("pannello.designazione_avviata_tutto_il_turno").testo],
                       "la designazione dichiara, una volta, che il passo spende tutto il turno")

        // La cella davanti, letta dall'elemento accessibile della schermata.
        let avanti = try XCTUnwrap(stato.griglia.vicini(di: partenza).filter { $0.riga == 9 }.sorted().first)
        let elemento = try XCTUnwrap(schermata.elementiPerProva[avanti])
        let etichetta = try XCTUnwrap(elemento.accessibilityLabel)
        XCTAssertTrue(etichetta.hasSuffix(ambiente.testi.frase("cella.disponibile_tutto_il_turno", Int(disponibile)).testo),
                      "la cella di destinazione dichiara il passo che spende tutto il turno: \(etichetta)")

        // La conferma: il reparto avanza, e il volume del turno è finito.
        XCTAssertTrue(schermata.attiva(avanti))
        for _ in 0..<250 {
            stato = await partita.stato
            if stato.sciami[pesante.id]?.posizione == avanti { break }
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        XCTAssertEqual(stato.sciami[pesante.id]?.posizione, avanti)
        XCTAssertEqual(stato.bilancio[.giocatore]?.disponibile, 0)
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.map(\.testo).contains(
                          ambiente.testi.frase("battaglia.spostamento", avanti.riga, avanti.colonna, Int(disponibile), 0).testo),
                      "la conferma dice il costo e che non resta volume: \(ambiente.segnali.annunciPronunciati.map(\.testo))")
        // Speso il turno, lo spostamento non si offre più ad alcun reparto.
        let vista = VistaBattaglia(motore: MotoreBattaglia(valori: ambiente.valori), stato: stato, parte: .giocatore)
        XCTAssertFalse(vista.esisteDestinazione(per: pesante.id))
    }
}
