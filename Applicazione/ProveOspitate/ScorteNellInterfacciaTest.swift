import XCTest
import Dati
import Motore
import Sessione
import Segnali
@testable import WarSense

/// LE SCORTE E LE DERRATE ATTRAVERSO L'INTERFACCIA (01 §5.6.5.2; 02 §6.5.4.8; incarico 40; RDA-234): il comando della
/// patria com'è letto — costo, effetto, perché non si può —, l'acquisto che lo aggiorna sul posto senza spostare il
/// fuoco, i giorni in più che la casella di destinazione dichiara sul fronte che si apre dopo e su quello già aperto,
/// e l'inverno in cui il comando non c'è.
@MainActor
final class ScorteNellInterfacciaTest: XCTestCase {

    private var finestre: [UIWindow] = []

    override func tearDown() async throws {
        for f in finestre { f.isHidden = true; f.rootViewController = nil }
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

    private func attendi(_ che: String, giri: Int = 500, riga: UInt = #line, _ condizione: () -> Bool) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", line: riga)
    }

    private func lettura(_ schermata: UIViewController) -> [String] {
        schermata.view.layoutIfNeeded()
        return LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any).map { LettoreAccessibilita.etichetta(di: $0) }
    }

    private func comando(_ schermata: SchermataPatria, riga: UInt = #line) throws -> UIButton {
        try XCTUnwrap(schermata.corpoPerProva.arrangedSubviews.first { $0.accessibilityIdentifier == "patria.scorte" } as? UIButton,
                      "manca il comando delle scorte in \(lettura(schermata))", line: riga)
    }

    private func patria() async throws -> (SchermataPatria, Ambiente) {
        let ambiente = try Ambiente()
        let schermata = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        monta(schermata)
        try await attendi("la patria si carica") { self.lettura(schermata).contains("Riserve") }
        return (schermata, ambiente)
    }

    /// I giorni di viveri che la destinazione oltre i rifornimenti dichiara a un gruppo portato sulla linea di mezzo.
    private func giorniDichiarati(_ stato: StatoCampagna, _ ambiente: Ambiente) throws -> Int {
        let motore = MotoreCampagna(valori: ambiente.valori, valoriCampagna: ambiente.valoriCampagna)
        var stato = stato
        let id = try XCTUnwrap(stato.gruppi(di: .giocatore).first { $0.categoria.eArmata }).id
        for casella in stato.griglia.tutteLeCaselle where stato.mappa.nellaMeta(di: .giocatore, casella) {
            stato.gruppi[id]!.posizione = casella
            for vicina in stato.griglia.vicini(di: casella) {
                if case .esce(let giorni)? = motore.passaggioDellaCatena(di: stato.gruppi[id]!, verso: vicina, stato: stato) {
                    return giorni
                }
            }
        }
        XCTFail("nessuna casella oltre i rifornimenti")
        return 0
    }

    func test_le_scorte_si_leggono_si_comprano_e_valgono_sul_fronte_aperto_e_su_quello_che_si_apre() async throws {
        let (schermata, ambiente) = try await patria()
        let partita = schermata.partitaPerProva
        let scorte = try XCTUnwrap(ambiente.valoriRegno.scorte)
        let iniziale = await partita.stato
        let costo = try XCTUnwrap(partita.motore.costoDelleScorte(iniziale))[.denaro]
        let denaro = iniziale.riserve[.denaro]
        let pulsante = try comando(schermata)
        XCTAssertEqual(pulsante.accessibilityLabel,
                       "Compra scorte e derrate. Costa: monete di bronzo \(costo) su \(denaro). "
                       + "Fino all'inverno chi lascia i propri rifornimenti porta \(scorte.giorniDiViveri) giorni di viveri in più.")
        // Sta fra le campagne e l'attesa dell'inverno.
        let letti = lettura(schermata)
        let posto = try XCTUnwrap(letti.firstIndex(of: pulsante.accessibilityLabel ?? ""))
        XCTAssertEqual(letti[posto - 1], "Campagne")
        XCTAssertEqual(letti[posto + 1], "Attendi l'inverno")

        // Un fronte aperto PRIMA dell'acquisto.
        let aperta = try await partita.apriFronte(su: "guado")
        let guado = try XCTUnwrap(aperta.campagna)
        let autonomia = try XCTUnwrap(ambiente.valoriCampagna.viveri).autonomia
        let primaDellAcquisto = await guado.stato
        XCTAssertEqual(try giorniDichiarati(primaDellAcquisto, ambiente), autonomia)
        await schermata.aggiornaPerProva()

        // L'acquisto: il comando si aggiorna sul posto — è lo stesso elemento —, e dice che per quest'anno basta.
        let prima = try comando(schermata)
        prima.sendActions(for: .touchUpInside)
        try await attendi("l'acquisto si vede") { prima.accessibilityLabel?.contains("Non si può") == true }
        XCTAssertTrue(prima === (try comando(schermata)), "il comando non è stato rifatto: il fuoco resta dov'era")
        XCTAssertEqual(prima.accessibilityLabel,
                       "Compra scorte e derrate. Non si può: le hai già comprate quante volte si può in un anno. "
                       + "Le scorte di quest'anno ne danno già \(scorte.giorniDiViveri).")
        XCTAssertTrue(lettura(schermata).contains("monete di bronzo: \(denaro - costo)"), "\(lettura(schermata))")
        // Vale sul fronte già aperto, e rifiutarne un secondo dice il motivo.
        let dopoLAcquisto = await guado.stato
        XCTAssertEqual(try giorniDichiarati(dopoLAcquisto, ambiente), autonomia + scorte.giorniDiViveri)
        let secondo = try await partita.compraScorte()
        XCTAssertEqual(secondo.motivo, .scorteGiaComprate)
    }

    func test_senza_denaro_il_comando_dice_che_cosa_manca_e_d_inverno_non_c_e() async throws {
        let (schermata, ambiente) = try await patria()
        let traduttore = TraduttoreEventiRegno(testi: ambiente.testi)
        let scorte = try XCTUnwrap(ambiente.valoriRegno.scorte)
        XCTAssertEqual(traduttore.etichetta(delleScorte: scorte, comprate: 0, giorni: 0, costo: Riserve(["denaro": 10]),
                                            riserve: Riserve(["denaro": 3]), fase: .arcaica, verbosita: .sintetico),
                       "Compra scorte e derrate. Non si può ordinare: mancano monete di bronzo. Costa: monete di bronzo 10 su 3.")
        await schermata.eseguiPerProva(.attendiInverno)
        try await attendi("comincia l'inverno") { self.lettura(schermata).contains { $0.contains("inverno, schermata 1 di 4") } }
        XCTAssertNil(schermata.corpoPerProva.arrangedSubviews.first { $0.accessibilityIdentifier == "patria.scorte" })
    }
}
