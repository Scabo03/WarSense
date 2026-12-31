import XCTest
import UIKit
import Dati
import Motore
import Sessione
import Segnali
import Contenuti
@testable import WarSense

/// La presa del quartier generale e il richiamo dell'esercito attraverso l'interfaccia (01 §5.18.2, §5.18.3;
/// 02 §6.5.5, §6.5.6; incarico 32): ciò che la mappa dice a ogni passo, dove lo dice, il comando di richiamo
/// con il suo perché, e la patria che ne dichiara l'esito.
@MainActor
final class CompletamentoDellaCampagnaTest: XCTestCase {

    private var finestra: UIWindow?

    override func tearDown() async throws {
        finestra?.isHidden = true
        finestra = nil
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
        try? FileManager.default.removeItem(at: Ambiente.cartellaValori)
        try await super.tearDown()
    }

    private func monta(_ controllore: UIViewController) {
        let finestra = UIWindow(frame: CGRect(x: 0, y: 0, width: 420, height: 912))
        finestra.rootViewController = controllore
        finestra.makeKeyAndVisible()
        controllore.loadViewIfNeeded()
        controllore.view.layoutIfNeeded()
        self.finestra = finestra
    }

    private func attendi(_ che: String = "", _ condizione: () -> Bool, giri: Int = 500,
                         file: StaticString = #filePath, line: UInt = #line) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    private func lettura(_ schermata: UIViewController) -> [String] {
        schermata.view.layoutIfNeeded()
        return LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any).map { LettoreAccessibilita.etichetta(di: $0) }
    }

    private func premi(_ prefisso: String, in schermata: UIViewController,
                       file: StaticString = #filePath, line: UInt = #line) throws {
        let elemento = try XCTUnwrap(LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any)
            .first { LettoreAccessibilita.etichetta(di: $0).hasPrefix(prefisso) }, "manca «\(prefisso)» in \(lettura(schermata))",
                                     file: file, line: line)
        try XCTUnwrap(elemento as? UIControl, file: file, line: line).sendActions(for: .touchUpInside)
    }

    /// La patria di un regno con la campagna aperta sul guado, nella situazione che la prova vuole: il
    /// giocatore sul quartier generale avversario, riga 1 casella 2, e l'avversario lontano, dove il test lo
    /// vuole. Fino alla build 35 la si otteneva alterando lo scenario di prova a cui il fronte rimandava;
    /// dall'incarico 36 i fronti del regno non leggono più gli scenari di prova, e le caselle le dà la regola
    /// d'apertura. La situazione si prepara allora per le due vie che restano. Le FORZE avversarie sono
    /// quelle che il regno dichiara per il guado, messe a punto nella cartella Documenti come farebbe chi le
    /// tara (00 §15.4). Le CASELLE sono quelle di un SALVATAGGIO: il regno e la campagna dell'anno si
    /// scrivono su disco con le Sessioni, dando al fronte una base che dichiara le caselle delle due parti
    /// sulla mappa di prova del guado, e l'app li riprende come riprende ogni partita salvata.
    private func campagna(avversario: [[String: Any]], giocatore: [[Int]] = [[1, 2], [4, 2], [4, 3], [4, 4], [4, 1]])
        async throws -> (SchermataCampagne, SchermataMappaCampagna, Ambiente) {
        _ = try Ambiente()
        let url = Ambiente.cartellaValori.appendingPathComponent("regno.json")
        var regno = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        var avversari = try XCTUnwrap(regno["avversari"] as? [String: Any])
        let altrove = try XCTUnwrap(avversari["forze_iniziali"] as? [[String: Any]]).filter { ($0["fronte"] as? String) != "guado" }
        avversari["forze_iniziali"] = avversario.map { gruppo -> [String: Any] in
            ["fronte": "guado", "categoria": "armato", "composizione": gruppo["composizione"] as Any]
        } + altrove
        // La situazione preparata non ha la riserva che accorre (incarico 37): il regno avversario di queste
        // prove non ne tiene, sicché sul fronte c'è ciò che la prova dichiara e nient'altro.
        avversari["riserva_iniziale"] = [[String: Any]]()
        regno["avversari"] = avversari
        try JSONSerialization.data(withJSONObject: regno).write(to: url)
        let ambiente = try Ambiente()
        XCTAssertFalse(ambiente.ripiegoSuFabbrica, "i valori messi a punto si caricano")
        let reparti: [ScenarioCampagna.RepartoIniziale] = [.init(archetipo: "fanteria_leggera", atomi: 6)]
        let base = ScenarioCampagna(
            mappa: "guado",
            gruppiGiocatore: giocatore.map { .init(riga: $0[0], colonna: $0[1], composizione: reparti) },
            gruppiAvversario: try avversario.map {
                .init(riga: try XCTUnwrap($0["riga"] as? Int), colonna: try XCTUnwrap($0["colonna"] as? Int), composizione: reparti)
            })
        try? FileManager.default.removeItem(at: PartitaRegno.cartellaRegno)
        let sessione = try SessioneRegno(
            nuovo: ambiente.valoriRegno, fronti: MotoreRegno.basiDeiFronti(di: ambiente.valoriRegno),
            versioneValori: ambiente.valori.versioneEffettiva, versioneTesti: ambiente.testi.versione,
            cartella: PartitaRegno.cartellaRegno, seme: 36, identificatore: "completamento-della-campagna")
        let aperta = try await sessione.apriCampagna(
            fronte: "guado", scenarioDelFronte: base, valori: ambiente.valori, valoriCampagna: ambiente.valoriCampagna,
            versioneTesti: ambiente.testi.versione, cartellaDelRegno: PartitaRegno.cartellaRegno, seme: 37,
            identificatore: "completamento-della-campagna-fronte")
        XCTAssertTrue(aperta.esito.eValido, "la campagna si apre: \(String(describing: aperta.esito.motivo))")
        let patria = SchermataPatria(partita: try await PartitaRegno(riprendi: ambiente))
        monta(patria)
        try await attendi("la patria si carica") { self.lettura(patria).contains("Riserve") }
        // Dalla patria alle campagne, e di lì nel fronte (01 §5.6.10; incarico 38): la dichiarazione di
        // conclusione compare sopra la schermata delle campagne, da cui si era entrati.
        let campagne = try await FlussoDelMondo.campagne(da: patria)
        let mappa = try await FlussoDelMondo.entra(dalle: campagne, nel: "guado")
        try await attendi("la mappa si carica") { !mappa.elementiPerProva.isEmpty && mappa.statoPerProva != nil }
        return (campagne, mappa, ambiente)
    }

    private func armato(_ riga: Int, _ colonna: Int) -> [String: Any] {
        ["riga": riga, "colonna": colonna, "composizione": [["archetipo": "fanteria_leggera", "atomi": 6]]]
    }

    private func chiudiUnaGiornata(_ mappa: SchermataMappaCampagna) async throws {
        let giorno = mappa.statoPerProva?.giorno
        mappa.chiudiGiornataPerProva()
        try await attendi("la giornata si chiude") {
            mappa.statoPerProva?.giorno != giorno || mappa.statoPerProva?.conclusione != nil
        }
    }

    // MARK: - La presa

    /// Il giocatore tiene il quartier generale avversario: a ogni chiusura la mappa lo dice, nell'annuncio,
    /// nella casella e nell'informazione di stato; alla terza la campagna è vinta, e la patria lo dichiara.
    func test_01_5_18_3_il_giocatore_prende_il_quartier_generale_e_ogni_passo_si_sente() async throws {
        // L'avversario sa che il proprio è occupato e vi torna, ma è all'altro capo della mappa e non arriva
        // in tempo.
        let (campagne, mappa, ambiente) = try await campagna(
            avversario: [armato(4, 4)], giocatore: [[1, 2], [4, 1], [3, 1], [2, 1], [1, 1]])
        let suo = Cella(riga: 1, colonna: 2)
        let attesi = [
            "Occupi il quartier generale avversario, in riga 1, casella 2: se lo tieni sarà preso fra 3 giornate",
            "Tieni il quartier generale avversario: sarà preso fra 2 giornate",
            "Tieni il quartier generale avversario: sarà preso fra 1 giornata",
        ]
        for (indice, atteso) in attesi.enumerated() {
            let mancano = 3 - indice
            ambiente.segnali.azzeraAnnunciPronunciati()
            try await chiudiUnaGiornata(mappa)
            XCTAssertEqual(mappa.statoPerProva?.battaglieInSospeso, [])
            let detti = ambiente.segnali.annunciPronunciati.map(\.testo)
            XCTAssertTrue(detti.contains(atteso), "\(detti)")
            // La casella del quartier generale porta le giornate che mancano, a voce e a schermo.
            let etichetta = LettoreAccessibilita.etichetta(di: try XCTUnwrap(mappa.elementiPerProva[suo]))
            let giornate = mancano == 1 ? "1 giornata" : "\(mancano) giornate"
            XCTAssertTrue(etichetta.contains("quartier generale avversario, occupato, sarà preso fra \(giornate)"), etichetta)
            // L'informazione di stato lo dice, in coda.
            ambiente.segnali.azzeraAnnunciPronunciati()
            XCTAssertTrue(mappa.accessibilityPerformMagicTap())
            let stato = ambiente.segnali.annunciPronunciati.last?.testo ?? ""
            // In coda allo stato, dopo la presa in corso, chi comanda il fronte avversario (incarico 37).
            XCTAssertTrue(stato.hasSuffix(". Occupi il quartier generale avversario, sarà preso fra \(giornate)"
                                          + ". Comanda l'avversario Ardan, ufficiale intraprendente"), stato)
        }
        ambiente.segnali.azzeraAnnunciPronunciati()
        mappa.chiudiGiornataPerProva()
        try await attendi("la campagna si conclude") { mappa.statoPerProva?.conclusione != nil }
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.map(\.testo)
            .contains("Fronte concluso: il quartier generale avversario è caduto. Hai vinto"))
        try await attendi("compare la dichiarazione di conclusione") { campagne.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(campagne.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        XCTAssertTrue(lettura(dichiarazione).contains("Vittoria: il quartier generale avversario sul fronte del guado è caduto"))
    }

    /// L'avversario prende il quartier generale del giocatore, che è lontano e non lo osserva: lo sente dal
    /// primo giorno, lo vede sulla casella e nel registro, e alla terza giornata la campagna è perduta.
    func test_01_5_18_3_3_il_difensore_sa_sempre_che_il_proprio_quartier_generale_e_occupato() async throws {
        let (campagne, mappa, ambiente) = try await campagna(
            avversario: [armato(4, 2)], giocatore: [[1, 4], [2, 4], [1, 3], [2, 3], [1, 1]])
        let mio = Cella(riga: 4, colonna: 2)
        ambiente.segnali.azzeraAnnunciPronunciati()
        try await chiudiUnaGiornata(mappa)
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.map(\.testo).contains(
            "L'avversario occupa il tuo quartier generale, in riga 4, casella 2: se non lo scacci sarà preso fra 3 giornate"))
        var etichetta = LettoreAccessibilita.etichetta(di: try XCTUnwrap(mappa.elementiPerProva[mio]))
        XCTAssertTrue(etichetta.contains("formazione avversaria, tuo quartier generale, occupato, sarà preso fra 3 giornate"), etichetta)
        XCTAssertFalse(etichetta.contains("inesplorato"), "lo sa, anche senza osservarlo: \(etichetta)")
        mappa.apriRegistroPerProva()
        try await attendi("si apre il registro") { mappa.presentedViewController is SchermataRegistro }
        let registro = try XCTUnwrap(mappa.presentedViewController as? SchermataRegistro)
        registro.loadViewIfNeeded()
        XCTAssertTrue(lettura(registro).contains("Giorno 1: l'avversario occupa il tuo quartier generale in riga 4, casella 2"),
                      "\(lettura(registro))")
        registro.dismiss(animated: false)
        try await attendi("il registro si chiude") { mappa.presentedViewController == nil }
        for mancano in [2, 1] {
            ambiente.segnali.azzeraAnnunciPronunciati()
            try await chiudiUnaGiornata(mappa)
            let giornate = mancano == 1 ? "1 giornata" : "\(mancano) giornate"
            XCTAssertTrue(ambiente.segnali.annunciPronunciati.map(\.testo)
                .contains("Il tuo quartier generale è ancora occupato: sarà preso fra \(giornate)"))
            etichetta = LettoreAccessibilita.etichetta(di: try XCTUnwrap(mappa.elementiPerProva[mio]))
            XCTAssertTrue(etichetta.contains("occupato, sarà preso fra \(giornate)"), etichetta)
        }
        ambiente.segnali.azzeraAnnunciPronunciati()
        mappa.chiudiGiornataPerProva()
        try await attendi("la campagna si conclude") { mappa.statoPerProva?.conclusione != nil }
        XCTAssertTrue(ambiente.segnali.annunciPronunciati.map(\.testo)
            .contains("Fronte concluso: il tuo quartier generale è caduto. Hai perso"))
        try await attendi("compare la dichiarazione di conclusione") { campagne.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(campagne.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        let letta = lettura(dichiarazione)
        XCTAssertTrue(letta.contains("Sconfitta: il tuo quartier generale sul fronte del guado è caduto"), "\(letta)")
        XCTAssertTrue(letta.contains("Rientrano in patria: 5 formazioni"), "i superstiti tornano tutti: \(letta)")
        XCTAssertTrue(letta.contains("Nessun premio: quest'inverno arriva la sola rendita"), "\(letta)")
        dichiarazione.chiudiTuttoPerProva()
        try await attendi("si torna alle campagne") { campagne.presentedViewController == nil }
        XCTAssertTrue(lettura(campagne).contains { $0.hasPrefix("Perduto il fronte del guado") }, "\(lettura(campagne))")
    }

    // MARK: - Il nesso fra l'ultima battaglia e la conclusione (S33k; incarico 37)

    /// L'esito di una battaglia come il ponte lo riporta quando il gruppo del giocatore è ANNIENTATO e a
    /// quello avversario, che ha vinto, restano due fanti leggeri: non bastano a formare uno sciame, sicché
    /// la formazione lascia il fronte e rientra nel suo regno (01 §4.10.2). È la partita del tester
    /// dell'incarico 36 (`Incarichi/36-2026-12-27-prodotti/tester/iphone/partita-di-due-anni/`). Combattendo
    /// non la si ottiene a comando: l'esito si consegna alla mappa per la via del ritorno dalla battaglia.
    private func battagliaPersaControChiNonFormaPiuUnoSciame(_ battaglia: BattagliaInSospeso) -> EsitoInCampagna {
        EsitoInCampagna(
            identificatore: battaglia.identificatore, casella: battaglia.casella, sconfitto: .giocatore,
            modo: .annientamento, gruppoGiocatore: battaglia.gruppoGiocatore, gruppoAvversario: battaglia.gruppoAvversario,
            composizioneGiocatore: [], composizioneAvversario: [], posizioneGiocatore: nil, posizioneAvversario: nil,
            dispersiAvversario: 2, rientratiAvversario: [Reparto(archetipo: "fanteria_leggera", atomi: 2)])
    }

    private static let nessoSullaMappa = "Fronte concluso: hai perso la battaglia, ma la formazione avversaria ne esce "
        + "con 2 atomi, che non bastano a formare uno sciame, e rientra nel suo regno. L'avversario non ha più gruppi armati: hai vinto"
    private static let conclusioneSenzaNesso = "Fronte concluso: l'avversario non ha più gruppi armati. Hai vinto"

    /// Una battaglia PERSA che chiude la campagna con una VITTORIA. Fino alla build 36 si sentiva «Sconfitta:
    /// le tue forze sono state annientate» nel resoconto della battaglia e, tornati sulla mappa, «Campagna
    /// conclusa: l'avversario non ha più gruppi armati. Hai vinto»; la dichiarazione: «Vittoria: l'avversario
    /// non ha più gruppi armati sul fronte del guado» e «Battaglie vinte: 0. Battaglie perse: 1». Ora la
    /// frase della conclusione, sulla mappa e in patria, dice le due cose e ciò che le lega.
    func test_S33k_la_battaglia_persa_che_vince_la_campagna_dice_il_nesso_sulla_mappa_e_in_patria() async throws {
        let (campagne, mappa, ambiente) = try await campagna(avversario: [armato(2, 2)], giocatore: [[4, 2], [4, 3], [4, 4], [4, 1], [3, 1]])
        let battaglia = try await PassaggioBattagliaInterfacciaTest().portaAContatto(mappa)
        let prima = try XCTUnwrap(mappa.statoPerProva)
        XCTAssertEqual(prima.gruppiArmati(di: .avversario), 1, "quello della battaglia è l'ultimo gruppo armato avversario")
        XCTAssertGreaterThan(prima.gruppiArmati(di: .giocatore), 1, "al giocatore ne restano altri")

        ambiente.segnali.azzeraAnnunciPronunciati()
        await mappa.riportaPerProva(battagliaPersaControChiNonFormaPiuUnoSciame(battaglia), di: battaglia)
        try await attendi("la campagna si conclude") { mappa.statoPerProva?.conclusione != nil }
        XCTAssertEqual(mappa.statoPerProva?.conclusione?.vincitore, .giocatore, "la campagna è vinta")
        XCTAssertEqual(mappa.statoPerProva?.registro.compactMap { voce -> Bool? in
            if case .battagliaConclusa(_, let sconfitto) = voce.fatto { return sconfitto } else { return nil }
        }, [true], "e la sola battaglia combattuta è perduta")

        // Sulla mappa: i tre fatti dell'azione, e la conclusione — che supera gli altri due — dice il nesso.
        let detti = ambiente.segnali.annunciPronunciati.map(\.testo)
        XCTAssertEqual(detti.last, Self.nessoSullaMappa, "\(detti)")
        XCTAssertFalse(detti.contains(Self.conclusioneSenzaNesso),
                       "la frase che dichiara la sola vittoria non si sente più dopo una battaglia perduta: \(detti)")
        XCTAssertEqual(detti.filter { $0.hasPrefix("Fronte concluso") }.count, 1, "la conclusione si dice una volta: \(detti)")

        // In patria: la prima voce della dichiarazione dice lo stesso nesso, e i conti non lo contraddicono più.
        try await attendi("compare la dichiarazione di conclusione") { campagne.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(campagne.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        let letta = lettura(dichiarazione)
        XCTAssertTrue(letta.contains("Vittoria: hai perso l'ultima battaglia, ma la formazione avversaria ne è uscita con 2 atomi, "
                                     + "che non bastavano a formare uno sciame, ed è rientrata nel suo regno. "
                                     + "L'avversario non ha più gruppi armati sul fronte del guado"), "\(letta)")
        XCTAssertFalse(letta.contains("Vittoria: l'avversario non ha più gruppi armati sul fronte del guado"), "\(letta)")
        XCTAssertTrue(letta.contains { $0.contains("Battaglie perse: 1") }, "la battaglia perduta resta nei conti: \(letta)")
        dichiarazione.chiudiTuttoPerProva()
        try await attendi("si torna alle campagne") { campagne.presentedViewController == nil }
        // IN PATRIA NON RESTA SCRITTO CHI È CADUTO (incarico 38): le righe delle forze sono quelle delle formazioni
        // che il regno ha dopo il fronte. Col mondo il corpo della patria non si rifaceva più a fronte concluso, e
        // la riga della formazione annientata restava sullo schermo col testo di prima.
        let patria = try XCTUnwrap(campagne.presentingViewController as? SchermataPatria)
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: patria)
        let forze = await patria.partitaPerProva.stato.forze
        let lette = patria.corpoPerProva.arrangedSubviews.compactMap(\.accessibilityIdentifier)
            .filter { $0.hasPrefix("formazione.") }.map { String($0.dropFirst("formazione.".count)) }
        XCTAssertEqual(lette, forze.formazioni.map(\.nome), "le righe delle forze dopo il fronte")
        // Chi ha perso quella battaglia non è tornato: di lui restano al più i feriti che guariscono (01 §15.2.5.1;
        // incarico 41), che lo rifanno col suo nome o che un'altra formazione accoglie.
        let perduto = try XCTUnwrap(prima.gruppi[battaglia.gruppoGiocatore])
        let atomi = perduto.composizione.reduce(0) { $0 + $1.atomi }
        let quota = try XCTUnwrap(ambiente.valoriCampagna.feriti).quotaDeiPerduti
        let rifatto = Int64(forze.formazioni.first { $0.nome == perduto.nome }?.composizione.reduce(0) { $0 + $1.atomi } ?? 0)
        XCTAssertLessThanOrEqual(rifatto, quota.applicato(a: Int64(atomi)), "del gruppo distrutto restano soltanto i feriti")
        XCTAssertLessThanOrEqual(forze.formazioni.count, 5)
    }

    /// La stessa campagna RIPRESA dopo la conclusione, quando l'esito non era ancora arrivato in patria: i
    /// fatti dell'azione non ci sono più, e il nesso si legge sullo stato. Lo stato dice che una formazione
    /// avversaria ha lasciato il fronte ma non in quale battaglia: la dichiarazione dice il nesso senza il
    /// perché, che potrebbe essere falso.
    func test_S33k_alla_ripresa_la_dichiarazione_dice_il_nesso_letto_sullo_stato() async throws {
        let (campagne, mappa, ambiente) = try await campagna(avversario: [armato(2, 2)], giocatore: [[4, 2], [4, 3], [4, 4], [4, 1], [3, 1]])
        let battaglia = try await PassaggioBattagliaInterfacciaTest().portaAContatto(mappa)
        // L'esito arriva alla Sessione e al disco, e l'app si chiude prima che la mappa e la patria lo vedano.
        _ = try await mappa.partitaPerProva.concludiBattaglia(battaglia, esito: battagliaPersaControChiNonFormaPiuUnoSciame(battaglia))
        campagne.presentingViewController?.dismiss(animated: false)
        finestra?.isHidden = true
        try await Task.sleep(nanoseconds: 200_000_000)

        let ripresa = SchermataPatria(partita: try await PartitaRegno(riprendi: ambiente))
        monta(ripresa)
        try await attendi("alla ripresa compare la dichiarazione di conclusione") { ripresa.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(ripresa.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        let letta = lettura(dichiarazione)
        XCTAssertTrue(letta.contains("Vittoria: hai perso l'ultima battaglia, ma dopo di essa l'avversario non ha più gruppi armati sul fronte del guado"),
                      "\(letta)")
        XCTAssertFalse(letta.contains("Vittoria: l'avversario non ha più gruppi armati sul fronte del guado"), "\(letta)")
        dichiarazione.chiudiTuttoPerProva()
        try await attendi("si torna in patria") { ripresa.presentedViewController == nil }
    }

    // MARK: - Il richiamo

    /// Il comando sta fra i comandi della mappa, chiede conferma, e conclude la campagna: conta come perduta
    /// e le formazioni rientrano tutte.
    func test_01_5_18_2_il_richiamo_chiede_conferma_e_riporta_l_esercito_in_patria() async throws {
        let (campagne, mappa, ambiente) = try await campagna(avversario: [armato(1, 2)], giocatore: [[4, 2], [4, 3], [4, 4], [4, 1], [3, 1]])
        XCTAssertTrue(lettura(mappa).contains("Richiama l'esercito in patria"))
        // Si rinuncia: nulla cambia.
        try premi("Richiama l'esercito in patria", in: mappa)
        try await attendi("si chiede conferma") { mappa.presentedViewController is PannelloAzioni }
        let pannello = try XCTUnwrap(mappa.presentedViewController as? PannelloAzioni)
        XCTAssertEqual(pannello.titolo, "Richiamare l'esercito in patria?")
        XCTAssertEqual(pannello.messaggio, "La campagna si conclude e conta come perduta. I superstiti tornano tutti in patria")
        XCTAssertEqual(mappa.vociPannelloPerProva.map(\.titolo), ["Conferma il richiamo", "Rinuncia"])
        mappa.vociPannelloPerProva[1].esegui()
        pannello.dismiss(animated: false)
        try await attendi("il pannello si chiude") { mappa.presentedViewController == nil }
        XCTAssertNil(mappa.statoPerProva?.conclusione)
        // Si conferma.
        try premi("Richiama l'esercito in patria", in: mappa)
        try await attendi("si chiede conferma di nuovo") { mappa.presentedViewController is PannelloAzioni }
        ambiente.segnali.azzeraAnnunciPronunciati()
        mappa.vociPannelloPerProva[0].esegui()
        mappa.presentedViewController?.dismiss(animated: false)
        try await attendi("compare la dichiarazione di conclusione") { campagne.presentedViewController is SchermataResoconto }
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo).first,
                       "Fronte concluso: hai richiamato l'esercito in patria. Conta come perduto")
        let dichiarazione = try XCTUnwrap(campagne.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        let letta = lettura(dichiarazione)
        XCTAssertTrue(letta.contains("Hai richiamato l'esercito dal fronte del guado: il fronte conta come perduto"), "\(letta)")
        XCTAssertTrue(letta.contains("Rientrano in patria: 5 formazioni"), "\(letta)")
        dichiarazione.chiudiTuttoPerProva()
        try await attendi("si torna alle campagne") { campagne.presentedViewController == nil }
        XCTAssertTrue(lettura(campagne).contains { $0.hasPrefix("Perduto il fronte del guado: esercito richiamato in patria") },
                      "\(lettura(campagne))")
    }

    /// Quando non si può, il comando lo dice nella propria etichetta e quando lo si attiva, con il gruppo e il
    /// luogo, e nessun pannello si apre.
    func test_02_6_5_5_il_richiamo_impedito_dichiara_il_perche() async throws {
        let (_, mappa, ambiente) = try await campagna(avversario: [armato(3, 2)], giocatore: [[2, 2], [4, 4], [4, 1], [3, 4], [1, 4]])
        let nome = try XCTUnwrap(mappa.statoPerProva?.occupante(di: Cella(riga: 2, colonna: 2))?.nome).capitalized
        // Il gruppo avanzato ha l'avversario alle spalle OLTRE la portata dei propri rifornimenti (la metà
        // avversaria del guado): nei fronti della terza edizione là non c'è una catena da tagliare, il richiamo
        // resta impedito come il titolare ha stabilito (01 §5.18.2), e il motivo dice ciò che è (incarico 39).
        let motivo = "\(nome) ha l'avversario alle spalle in riga 2, casella 2"
        XCTAssertTrue(lettura(mappa).contains("Richiama l'esercito in patria, adesso non si può: \(motivo)"), "\(lettura(mappa))")
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Richiama l'esercito in patria", in: mappa)
        XCTAssertEqual(ambiente.segnali.annunciPronunciati.map(\.testo), ["L'esercito non si può richiamare: \(motivo)"])
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertNil(mappa.presentedViewController)
        XCTAssertNil(mappa.statoPerProva?.conclusione)
    }

    /// Le campagne di prova non hanno una patria a cui tornare: il comando non c'è.
    func test_01_5_18_2_le_campagne_di_prova_non_hanno_il_richiamo() async throws {
        let ambiente = try Ambiente()
        let mappa = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, taglia: .piccola))
        monta(mappa)
        try await attendi("la mappa si carica") { !mappa.elementiPerProva.isEmpty }
        XCTAssertFalse(lettura(mappa).contains { $0.hasPrefix("Richiama l'esercito") }, "\(lettura(mappa))")
        try? FileManager.default.removeItem(at: PartitaCampagna.cartellaCampagna)
    }
}
