import XCTest
import UIKit
import Dati
import Motore
import Sessione
@testable import WarSense

/// LA MISURA DELLA MAPPA DI UN FRONTE (S33m; incarico 37, RDA-209).
///
/// Visto dal tester dell'incarico 36 sull'iPhone: del fronte del guado, otto per otto, si vedevano sei
/// colonne e parte della settima; le altre soltanto scorrendo
/// (`Incarichi/36-2026-12-27-prodotti/tester/iphone/partita-di-due-anni/schermate/campagna-anno-1-apertura.png`).
/// La mappa aveva un passo fisso di sessantaquattro punti: otto colonne fanno 536 punti, e lo schermo ne ha
/// 420.
///
/// Le regole che queste prove fanno rispettare (`VistaMappa.Geometria.adatta`):
/// 1. una mappa le cui colonne stanno tutte nella larghezza con caselle non sotto la dimensione minima
///    raccomandata per un bersaglio — quarantaquattro punti — sta TUTTA nella larghezza: è il caso dell'otto
///    per otto su ogni iPhone;
/// 2. nessuna casella scende mai sotto quel minimo: la mappa che per starci dovrebbe scendervi NON si
///    comprime, resta a misura piena e scorre (00 §10.4): è il dieci per dieci su un iPhone;
/// 3. dove la misura piena sta già nella larghezza — l'iPad, l'iPhone in orizzontale — nulla cambia;
/// 4. cambiata la larghezza, la mappa si ridispone e gli elementi accessibili restano gli stessi oggetti
///    (00 §11.1), ciascuno raggiungibile col dito nel punto in cui si vede (00 §1.2).
@MainActor
final class MisuraDellaMappaTest: XCTestCase {

    private var finestre: [UIWindow] = []

    override func tearDown() async throws {
        for f in finestre {
            f.rootViewController?.presentedViewController?.dismiss(animated: false)
            f.isHidden = true
            f.rootViewController = nil
        }
        finestre = []
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
        try? FileManager.default.removeItem(at: PartitaCampagna.cartellaCampagna)
        try await super.tearDown()
    }

    private func attendi(_ che: String, _ condizione: () -> Bool, giri: Int = 400,
                         file: StaticString = #filePath, line: UInt = #line) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    private func monta(_ schermata: UIViewController, _ misura: CGSize) -> UIWindow {
        let finestra = UIWindow(frame: CGRect(origin: .zero, size: misura))
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        finestra.layoutIfNeeded()
        finestre.append(finestra)
        return finestra
    }

    /// Le larghezze degli iPhone su cui il gioco si installa (iOS 17 e seguenti), in verticale, in punti:
    /// dal più stretto — 375, l'iPhone SE e i mini — all'iPhone Air dei simulatori di WarSense, 420, ai più
    /// larghi.
    private static let larghezzeDegliIPhone: [CGFloat] = [375, 390, 393, 402, 414, 420, 428, 430, 440]
    private static let altezza: CGFloat = 912

    /// La mappa del fronte del guado, otto per otto, aperta dalla patria di un regno nuovo in una finestra
    /// della misura data: la via per cui la apre chi gioca.
    private func fronteDelGuado(_ misura: CGSize) async throws -> (SchermataMappaCampagna, UIWindow) {
        let ambiente = try Ambiente()
        let patria = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        let finestra = monta(patria, misura)
        try await attendi("la patria si carica") {
            patria.view.layoutIfNeeded()
            return LettoreAccessibilita.ordineDiLettura(radice: patria.view as Any)
                .contains { LettoreAccessibilita.etichetta(di: $0) == "Riserve" }
        }
        // Dalla patria alle campagne, e da lì nel fronte: la via per cui la apre chi gioca (incarico 38).
        let (_, mappa) = try await FlussoDelMondo.apriUnFronte(da: patria, su: "guado")
        try await attendi("la mappa si carica") { !mappa.elementiPerProva.isEmpty && mappa.statoPerProva != nil }
        finestra.layoutIfNeeded()
        return (mappa, finestra)
    }

    private func ridimensiona(_ finestra: UIWindow, _ misura: CGSize) {
        finestra.frame = CGRect(origin: .zero, size: misura)
        finestra.setNeedsLayout()
        finestra.layoutIfNeeded()
        // Tutta la catena delle schermate presentate: la patria, le campagne, e sopra la mappa (incarico 38).
        var presentata = finestra.rootViewController?.presentedViewController
        while let schermata = presentata {
            schermata.view.setNeedsLayout()
            schermata.view.layoutIfNeeded()
            presentata = schermata.presentedViewController
        }
    }

    private func scorrimento(di mappa: SchermataMappaCampagna) throws -> UIScrollView {
        try XCTUnwrap(mappa.grigliaPerProva.superview as? UIScrollView)
    }

    /// I difetti della mappa disposta in quella finestra, quando ci si aspetta che stia tutta nella larghezza.
    private func difettiDellaMappaCheStaNellaLarghezza(_ mappa: SchermataMappaCampagna, _ finestra: UIWindow,
                                                       dove: String) throws -> [String] {
        var difetti: [String] = []
        let scorre = try scorrimento(di: mappa)
        let larghezza = finestra.bounds.width
        if abs(scorre.bounds.width - larghezza) > 0.5 {
            difetti.append("\(dove): il riquadro della mappa è largo \(scorre.bounds.width) e non \(larghezza)")
        }
        if scorre.contentSize.width > scorre.bounds.width + 0.5 {
            difetti.append("\(dove): la mappa è larga \(scorre.contentSize.width) punti in un riquadro di \(scorre.bounds.width): scorre in orizzontale")
        }
        let minimo = VistaMappa.Geometria.bersaglioMinimo
        var cornici: [(Cella, CGRect)] = []
        for (casella, elemento) in mappa.elementiPerProva.sorted(by: { $0.key < $1.key }) {
            let cornice = elemento.accessibilityFrameInContainerSpace
            cornici.append((casella, cornice))
            if cornice.width < minimo || cornice.height < minimo {
                difetti.append("\(dove): la casella \(casella) è \(cornice.width) per \(cornice.height) punti: sotto il bersaglio minimo di \(minimo)")
            }
            let sulloSchermo = mappa.grigliaPerProva.convert(cornice, to: finestra)
            if sulloSchermo.minX < -0.5 || sulloSchermo.maxX > larghezza + 0.5 {
                difetti.append("\(dove): la casella \(casella) sta fra \(sulloSchermo.minX) e \(sulloSchermo.maxX) punti su \(larghezza): fuori dallo schermo")
            }
            // Il dito, nel centro della casella che si vede, trova quella casella (00 §1.2, RDA-78).
            if mappa.grigliaPerProva.elemento(sotto: CGPoint(x: cornice.midX, y: cornice.midY)) !== elemento {
                difetti.append("\(dove): il dito al centro della casella \(casella) non la trova")
            }
        }
        for (indice, prima) in cornici.enumerated() {
            for seconda in cornici[(indice + 1)...] where prima.1.insetBy(dx: 0.25, dy: 0.25).intersects(seconda.1) {
                difetti.append("\(dove): le caselle \(prima.0) e \(seconda.0) si sovrappongono")
            }
        }
        return difetti
    }

    // MARK: - 1 e 2. La regola, da sola

    /// La regola della misura per ogni mappa e ogni larghezza, a mezzi punti da 300 a 1400: mai una casella
    /// sotto il minimo; tutte le colonne nella larghezza ogni volta che ci possono stare col margine stretto;
    /// la misura piena quando ci sta, e quando non ci starebbe nemmeno al minimo.
    func test_S33m_la_regola_della_misura_tiene_tutte_le_colonne_nello_schermo_senza_scendere_sotto_il_bersaglio() {
        typealias Geometria = VistaMappa.Geometria
        var esaminate = 0, strette = 0, cheScorrono = 0
        for colonne in 4...10 {
            var larghezza: CGFloat = 300
            while larghezza <= 1400 {
                let geometria = Geometria.adatta(colonne: colonne, larghezza: larghezza)
                let dove = "\(colonne) colonne in \(larghezza) punti"
                esaminate += 1
                XCTAssertGreaterThanOrEqual(geometria.lato, Geometria.bersaglioMinimo, "\(dove): casella sotto il bersaglio minimo")
                XCTAssertLessThanOrEqual(geometria.lato, geometria.passo, "\(dove): le caselle si sovrappongono")
                XCTAssertLessThanOrEqual(geometria.passo, Geometria.piena.passo, "\(dove): mai più grande della misura piena")
                let ciStaPiena = Geometria.piena.larghezza(colonne: colonne) <= larghezza
                let ciPuoStare = Geometria.margineStretto * 2 + CGFloat(colonne) * Geometria.bersaglioMinimo <= larghezza
                if ciStaPiena {
                    XCTAssertEqual(geometria, .piena, "\(dove): la misura piena ci sta, e resta")
                } else if ciPuoStare {
                    strette += 1
                    XCTAssertLessThanOrEqual(geometria.larghezza(colonne: colonne), larghezza,
                                             "\(dove): le colonne possono stare nella larghezza senza scendere sotto il minimo, e ci stanno")
                    XCTAssertGreaterThan(geometria.larghezza(colonne: colonne), larghezza - CGFloat(colonne) / 2 - 0.01,
                                         "\(dove): la mappa stretta usa la larghezza che c'è, a meno dell'arrotondamento")
                } else {
                    cheScorrono += 1
                    XCTAssertEqual(geometria, .piena, "\(dove): non si comprime sotto il minimo: resta a misura piena e scorre (00 §10.4)")
                }
                larghezza += 0.5
            }
        }
        XCTAssertEqual(esaminate, 7 * 2201)
        XCTAssertGreaterThan(strette, 500, "il caso della mappa che si stringe è stato esaminato")
        XCTAssertGreaterThan(cheScorrono, 500, "e quello della mappa che non si comprime")
        // I due casi dell'incarico, detti per esteso.
        for larghezza in Self.larghezzeDegliIPhone {
            XCTAssertLessThanOrEqual(Geometria.adatta(colonne: 8, larghezza: larghezza).larghezza(colonne: 8), larghezza,
                                     "l'otto per otto sta nella larghezza di un iPhone di \(larghezza) punti")
            XCTAssertEqual(Geometria.adatta(colonne: 10, larghezza: larghezza), .piena,
                           "il dieci per dieci su un iPhone di \(larghezza) punti resta a misura piena e scorre")
        }
    }

    // MARK: - 1. L'otto per otto sull'iPhone

    /// Il fronte del guado aperto dalla patria sta tutto nella larghezza di ogni iPhone, in verticale: nessuna
    /// casella fuori dallo schermo, nessuna sotto il bersaglio minimo, e la mappa non scorre in orizzontale.
    /// Sull'iPhone Air dei simulatori si vedono anche tutte le otto righe.
    func test_S33m_l_otto_per_otto_del_guado_sta_nella_larghezza_dell_iphone_con_bersagli_non_sotto_il_minimo() async throws {
        let (mappa, finestra) = try await fronteDelGuado(CGSize(width: 420, height: Self.altezza))
        let griglia = try XCTUnwrap(mappa.statoPerProva?.griglia)
        XCTAssertEqual([griglia.righe, griglia.colonne], [8, 8], "il fronte del guado è otto per otto")
        XCTAssertEqual(mappa.elementiPerProva.count, 64)
        let identita = mappa.elementiPerProva.mapValues { ObjectIdentifier($0) }
        var difetti: [String] = []
        for larghezza in Self.larghezzeDegliIPhone {
            ridimensiona(finestra, CGSize(width: larghezza, height: Self.altezza))
            let dove = "guado 8 per 8, iPhone largo \(Int(larghezza))"
            difetti += try difettiDellaMappaCheStaNellaLarghezza(mappa, finestra, dove: dove)
            let geometria = mappa.grigliaPerProva.geometria
            print("MISURA-DELLA-MAPPA \(dove): passo \(geometria.passo), lato \(geometria.lato), margine \(geometria.margine), "
                  + "mappa larga \(try scorrimento(di: mappa).contentSize.width) su \(larghezza)")
        }
        XCTAssertEqual(difetti, [], difetti.joined(separator: "\n"))
        XCTAssertEqual(mappa.elementiPerProva.mapValues { ObjectIdentifier($0) }, identita,
                       "ridisposta la mappa, gli elementi accessibili sono gli stessi oggetti (00 §11.1, RDA-03)")

        // Sull'iPhone Air, a testo predefinito, la mappa sta nello schermo anche in altezza: otto righe.
        ridimensiona(finestra, CGSize(width: 420, height: Self.altezza))
        let scorre = try scorrimento(di: mappa)
        XCTAssertLessThanOrEqual(scorre.contentSize.height, scorre.bounds.height + 0.5,
                                 "sull'iPhone Air le otto righe stanno nel riquadro della mappa: \(scorre.contentSize.height) su \(scorre.bounds.height)")
    }

    // MARK: - 2. Il dieci per dieci non si comprime

    /// La griglia da cento caselle non viene compressa dentro lo schermo di un iPhone (00 §10.4): resta a
    /// misura piena, con le caselle di sessanta punti, e scorre; il fuoco che arriva su una casella fuori
    /// vista la porta in vista.
    func test_00_10_4_il_dieci_per_dieci_non_si_comprime_sull_iphone_e_scorre() async throws {
        let ambiente = try Ambiente()
        let mappa = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, taglia: .grande))
        let finestra = monta(mappa, CGSize(width: 420, height: Self.altezza))
        try await attendi("la mappa si carica") { !mappa.elementiPerProva.isEmpty && mappa.statoPerProva != nil }
        let griglia = try XCTUnwrap(mappa.statoPerProva?.griglia)
        XCTAssertEqual([griglia.righe, griglia.colonne], [10, 10])
        for larghezza in Self.larghezzeDegliIPhone {
            ridimensiona(finestra, CGSize(width: larghezza, height: Self.altezza))
            let scorre = try scorrimento(di: mappa)
            XCTAssertEqual(mappa.grigliaPerProva.geometria, .piena, "iPhone largo \(larghezza): la mappa resta a misura piena")
            XCTAssertGreaterThan(scorre.contentSize.width, scorre.bounds.width, "iPhone largo \(larghezza): la mappa scorre")
            XCTAssertTrue(mappa.elementiPerProva.values.allSatisfy {
                $0.accessibilityFrameInContainerSpace.width >= 60 && $0.accessibilityFrameInContainerSpace.height >= 60
            }, "iPhone largo \(larghezza): le caselle hanno la misura piena")
        }
        // Il fuoco su una casella dell'ultima colonna la porta in vista.
        ridimensiona(finestra, CGSize(width: 420, height: Self.altezza))
        let scorre = try scorrimento(di: mappa)
        scorre.contentOffset = .zero
        let ultima = Cella(riga: 1, colonna: 10)
        let cornice = try XCTUnwrap(mappa.elementiPerProva[ultima]).accessibilityFrameInContainerSpace
        XCTAssertFalse(scorre.bounds.contains(cornice), "la premessa: l'ultima colonna è fuori vista")
        mappa.fuocoArrivato(su: ultima)
        XCTAssertTrue(scorre.bounds.insetBy(dx: -0.5, dy: -0.5).contains(cornice),
                      "il fuoco che arriva su una casella non visibile fa scorrere la vista (00 §10.4)")
    }

    // MARK: - 3 e 4. Dove la misura piena ci sta, e la rotazione

    /// In orizzontale e sull'iPad l'otto per otto sta già nella larghezza a misura piena: nulla cambia. E
    /// tornando in verticale la mappa si stringe di nuovo, con gli stessi elementi.
    func test_S33m_in_orizzontale_e_sull_ipad_la_mappa_resta_a_misura_piena_e_ruotando_si_ridispone() async throws {
        let (mappa, finestra) = try await fronteDelGuado(CGSize(width: 420, height: Self.altezza))
        let identita = mappa.elementiPerProva.mapValues { ObjectIdentifier($0) }
        XCTAssertNotEqual(mappa.grigliaPerProva.geometria, .piena, "in verticale sull'iPhone la mappa è stretta")
        var difetti = try difettiDellaMappaCheStaNellaLarghezza(mappa, finestra, dove: "iPhone in verticale")

        for (nome, misura) in [("iPhone in orizzontale", CGSize(width: Self.altezza, height: 420)),
                               ("iPad Pro 13 in verticale", CGSize(width: 1032, height: 1376)),
                               ("iPad Pro 13 in orizzontale", CGSize(width: 1376, height: 1032))] {
            ridimensiona(finestra, misura)
            XCTAssertEqual(mappa.grigliaPerProva.geometria, .piena, "\(nome): la misura piena ci sta, e resta")
            difetti += try difettiDellaMappaCheStaNellaLarghezza(mappa, finestra, dove: nome)
            XCTAssertTrue(mappa.elementiPerProva.values.allSatisfy { $0.accessibilityFrameInContainerSpace.width == 60 }, nome)
        }
        ridimensiona(finestra, CGSize(width: 420, height: Self.altezza))
        XCTAssertNotEqual(mappa.grigliaPerProva.geometria, .piena, "tornati in verticale la mappa si stringe di nuovo")
        difetti += try difettiDellaMappaCheStaNellaLarghezza(mappa, finestra, dove: "iPhone di nuovo in verticale")
        XCTAssertEqual(difetti, [], difetti.joined(separator: "\n"))
        XCTAssertEqual(mappa.elementiPerProva.mapValues { ObjectIdentifier($0) }, identita,
                       "ruotando, gli elementi accessibili restano gli stessi oggetti (00 §11.1)")
    }
}
