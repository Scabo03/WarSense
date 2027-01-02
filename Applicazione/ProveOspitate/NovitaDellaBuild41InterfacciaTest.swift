import XCTest
import Dati
import Motore
import Segnali
import Sessione
@testable import WarSense

/// CIÒ CHE LA BUILD 41 PORTA, ATTRAVERSO L'INTERFACCIA (incarico 41): la marcia forzata e il riposo (01 §5.6.4;
/// RDA-244), l'agguato che l'avversario non vede (progetto d'insieme §7.4; RDA-239), il meteo con la sua previsione
/// (§7.10; RDA-241) e le acquisizioni del regno (§6.5; RDA-245). Nella schermata vera, coi testi che VoiceOver legge.
@MainActor
final class NovitaDellaBuild41InterfacciaTest: XCTestCase {

    private var finestre: [UIWindow] = []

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

    private func attendi(_ che: String, giri: Int = 500, riga: UInt = #line, _ condizione: () -> Bool) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", line: riga)
    }

    private func lettura(_ schermata: UIViewController) -> [String] {
        schermata.view.layoutIfNeeded()
        return LettoreAccessibilita.ordineDiLettura(radice: schermata.view as Any).map { LettoreAccessibilita.etichetta(di: $0) }
    }

    private func mappa(semeDelMeteo: UInt64? = nil, pesante: Bool = false) async throws -> (SchermataMappaCampagna, Ambiente) {
        let ambiente = try Ambiente()
        var scenario = ScenarioCampagna(
            mappa: "fronte_guado",
            gruppiGiocatore: [.init(riga: 6, colonna: 5, composizione: pesante
                ? [.init(archetipo: "fanteria_pesante", atomi: 24), .init(archetipo: "cavalleria_manovrata", atomi: 24)]
                : [.init(archetipo: "fanteria_leggera", atomi: 6)])],
            gruppiAvversario: [], calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
            regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: RegoleDiCampagna.edizioneCorrente))
        if let semeDelMeteo { scenario = scenario.conIlMeteo(seme: semeDelMeteo) }
        let schermata = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, scenario: scenario))
        monta(schermata)
        try await attendi("la mappa si carica") { !schermata.elementiPerProva.isEmpty }
        try await Task.sleep(nanoseconds: 200_000_000)
        return (schermata, ambiente)
    }

    private func etichetta(_ schermata: SchermataMappaCampagna, _ casella: Cella) -> String {
        schermata.elementiPerProva[casella].map { LettoreAccessibilita.etichetta(di: $0) } ?? ""
    }

    private func mio(_ schermata: SchermataMappaCampagna, riga: UInt = #line) throws -> Gruppo {
        try XCTUnwrap(schermata.statoPerProva?.gruppi(di: .giocatore).first, line: riga)
    }

    /// Tocca la casella, aspetta il pannello e ne sceglie la voce, com'è scelta dal dito: il pannello si congeda, poi agisce.
    private func scegli(_ titolo: String, su casella: Cella, _ schermata: SchermataMappaCampagna, riga: UInt = #line) async throws {
        let cornice = schermata.grigliaPerProva.cornice(di: casella)
        XCTAssertTrue(schermata.grigliaPerProva.attivaAlTocco(in: CGPoint(x: cornice.midX, y: cornice.midY)), line: riga)
        try await attendi("il pannello si apre", riga: riga) { schermata.presentedViewController is PannelloAzioni }
        let voce = try XCTUnwrap(schermata.vociPannelloPerProva.first { $0.titolo == titolo },
                                 "manca «\(titolo)» fra \(schermata.vociPannelloPerProva.map(\.titolo))", line: riga)
        schermata.presentedViewController?.dismiss(animated: false)
        try await attendi("il pannello si congeda", riga: riga) { schermata.presentedViewController == nil }
        voce.esegui()
    }

    private func detti(_ ambiente: Ambiente) -> [String] { ambiente.segnali.annunciPronunciati.map(\.testo) }

    func test_la_marcia_forzata_arriva_oggi_stanca_e_il_riposo_la_toglie() async throws {
        let (schermata, ambiente) = try await mappa(pesante: true)
        let partenza = try mio(schermata).posizione
        ambiente.segnali.azzeraAnnunciPronunciati()
        try await scegli("Forza la marcia: arriva oggi dove servirebbero più giorni, e si stanca", su: partenza, schermata)
        let id = try mio(schermata).id
        try await attendi("la designazione comincia") {
            schermata.elementiPerProva.values.contains { LettoreAccessibilita.etichetta(di: $0).contains("raggiungibile oggi, invece che in") }
        }
        // Ogni destinazione offerta dice quanto si guadagna; quelle da un giorno solo non si offrono.
        let (meta, elemento) = try XCTUnwrap(schermata.elementiPerProva.filter {
            LettoreAccessibilita.etichetta(di: $0.value).contains("raggiungibile oggi, invece che in")
        }.min { ($0.key.riga, $0.key.colonna) < ($1.key.riga, $1.key.colonna) })
        let frase = LettoreAccessibilita.etichetta(di: elemento)
        XCTAssertNotNil(frase.range(of: #"raggiungibile oggi, invece che in ([2-9]|\d\d) giorni"#, options: .regularExpression), frase)
        let cornice = schermata.grigliaPerProva.cornice(di: meta)
        XCTAssertTrue(schermata.grigliaPerProva.attivaAlTocco(in: CGPoint(x: cornice.midX, y: cornice.midY)))
        // È il solo gruppo: ricevuto l'ordine la giornata si chiude, e la mattina dopo è già arrivato.
        try await attendi("il gruppo arriva") { schermata.statoPerProva?.gruppi[id]?.posizione == meta }
        try await attendi("si sente la marcia") { self.detti(ambiente).contains { $0.contains("forza la marcia e arriva oggi") } }
        XCTAssertTrue(detti(ambiente).contains { $0.contains("stanchezza lieve") }, "\(detti(ambiente))")
        try await attendi("la casella lo dice") { self.etichetta(schermata, meta).contains("stanchezza lieve") }
        print("BUILD 41 marcia forzata: «\(frase)» — «\(etichetta(schermata, meta))»")

        // IL RIPOSO: resta fermo, e la stanchezza passa.
        try await scegli("Riposa: resta fermo, e la stanchezza passa", su: meta, schermata)
        try await attendi("la stanchezza passa") { !self.etichetta(schermata, meta).contains("stanchezza") }
        XCTAssertEqual(schermata.statoPerProva?.gruppi[id]?.posizione, meta)
        // Riposato, il pannello non offre più il riposo.
        let qui = schermata.grigliaPerProva.cornice(di: meta)
        XCTAssertTrue(schermata.grigliaPerProva.attivaAlTocco(in: CGPoint(x: qui.midX, y: qui.midY)))
        try await attendi("il pannello si apre") { schermata.presentedViewController is PannelloAzioni }
        XCTAssertFalse(schermata.vociPannelloPerProva.contains { $0.titolo.hasPrefix("Riposa") })
    }

    /// LE MACCHINE (01 §5.7.1; incarico 43; RDA-266): marciando si logorano, la casella lo dice, e dal pannello si riparano. Il
    /// gruppo va avanti e indietro finché non sono logore; il seme è uno con cui, nel frattempo, non si guastano.
    func test_le_macchine_logore_si_sentono_e_si_riparano_dal_pannello() async throws {
        let ambiente = try Ambiente()
        for seme in UInt64(1)...6 {
            let partita = try await PartitaCampagna(nuova: ambiente, scenario: ScenarioCampagna(
                mappa: "fronte_guado",
                gruppiGiocatore: [.init(riga: 6, colonna: 5, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6),
                                                                            .init(archetipo: "macchina_tiro", atomi: 2)])],
                gruppiAvversario: [], calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: RegoleDiCampagna.edizioneCorrente)).conIlMeteo(seme: seme))
            var dette: [String] = []
            for _ in 0..<40 {
                let vista = await partita.vista, ora = await partita.stato
                guard let gruppo = ora.gruppi(di: .giocatore).first, partita.motore.statoDelleMacchine(di: gruppo, stato: ora) == .efficienti else { break }
                ambiente.segnali.azzeraAnnunciPronunciati()
                if gruppo.marcia == nil {
                    let meta = try XCTUnwrap(vista.destinazioniValide(per: gruppo.id).sorted().first { vista.costoInGiorni(da: gruppo.posizione, a: $0) == 1 })
                    _ = try await partita.esegui(try XCTUnwrap(vista.comandoDiMarcia(per: gruppo.id, a: meta)))
                }
                dette = detti(ambiente)
            }
            let stato = await partita.stato
            let gruppo = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
            guard partita.motore.statoDelleMacchine(di: gruppo, stato: stato) == .logore else { continue }
            XCTAssertTrue(dette.contains { $0.hasPrefix("Le macchine di ") && $0.contains("sono logore") }, "\(dette)")
            let schermata = SchermataMappaCampagna(partita: partita)
            monta(schermata)
            try await attendi("la mappa si carica") { !schermata.elementiPerProva.isEmpty }
            try await attendi("la casella lo dice") { self.etichetta(schermata, gruppo.posizione).contains("macchine logore") }
            print("BUILD 44 macchine: «\(etichetta(schermata, gruppo.posizione))»")
            try await scegli("Ripara le macchine: resta fermo, e tornano efficienti", su: gruppo.posizione, schermata)
            try await attendi("tornano efficienti") { !self.etichetta(schermata, gruppo.posizione).contains("macchine logore") }
            XCTAssertTrue(detti(ambiente).contains { $0.contains("sono di nuovo efficienti") }, "\(detti(ambiente))")
            return
        }
        XCTFail("con sei semi le macchine si sono sempre guastate prima di logorarsi")
    }

    func test_chi_si_mette_in_agguato_sente_quando_l_avversario_non_lo_vede_piu() async throws {
        let (schermata, _) = try await mappa()
        let qui = try mio(schermata).posizione, giorno = try XCTUnwrap(schermata.statoPerProva?.giorno)
        try await scegli("Mettiti in agguato: da domani l'avversario non ti vede, se l'ordine si rinnova", su: qui, schermata)
        try await attendi("la giornata si chiude") { (schermata.statoPerProva?.giorno ?? giorno) > giorno }
        // La mattina dopo è nascosto e senza ordine: la casella lo dice, e il pannello offre di restare.
        try await attendi("la casella lo dice") { self.etichetta(schermata, qui).contains("in attesa, ancora in agguato") }
        print("BUILD 41 agguato: «\(etichetta(schermata, qui))»")
        try await scegli("Resta in agguato: l'avversario continua a non vederti", su: qui, schermata)
        try await attendi("la seconda giornata si chiude") { (schermata.statoPerProva?.giorno ?? giorno) > giorno + 1 }
        XCTAssertTrue(etichetta(schermata, qui).contains("ancora in agguato"), etichetta(schermata, qui))
    }

    func test_il_tocco_magico_dice_la_pioggia_e_la_previsione() async throws {
        var previste = 0, piovose = 0
        for seme in UInt64(1)...4 {
            let (schermata, ambiente) = try await mappa(semeDelMeteo: seme)
            for _ in 0..<12 {
                let stato = try XCTUnwrap(schermata.statoPerProva)
                // Il tocco magico: lo stato, com'è pronunciato.
                XCTAssertTrue(schermata.accessibilityPerformMagicTap())
                try await attendi("lo stato si sente") { self.detti(ambiente).last?.contains("iorno \(stato.giorno)") == true }
                let riga = try XCTUnwrap(detti(ambiente).last)
                let meteo = try XCTUnwrap(stato.meteo)
                let piove = meteo.piove, domani = meteo.domani
                XCTAssertEqual(riga.contains("Piove."), piove, riga)
                XCTAssertEqual(riga.contains("Domani pioggia, possibilità"), domani != nil, riga)
                if piove { piovose += 1 }
                if domani != nil { previste += 1; if previste == 1 { print("BUILD 41 meteo: «\(riga)»") } }
                let gruppo = try mio(schermata)
                await schermata.eseguiPerProva(try XCTUnwrap(schermata.motorePerProva.ordineDiRestare(per: gruppo.id, parte: .giocatore, stato: stato)))
                try await attendi("la giornata si chiude") { schermata.statoPerProva?.giorno != stato.giorno }
            }
        }
        XCTAssertGreaterThan(previste, 0)
        XCTAssertGreaterThan(piovose, 0)
    }

    func test_un_acquisizione_si_ordina_d_inverno_e_la_patria_la_dice_dalla_primavera() async throws {
        let ambiente = try Ambiente()
        let schermata = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        monta(schermata)
        try await attendi("la patria si carica") { self.lettura(schermata).contains("Riserve") }
        func riga() -> UILabel? {
            schermata.corpoPerProva.arrangedSubviews.first { $0.accessibilityIdentifier == "patria.acquisizioni" } as? UILabel
        }
        func voce() -> UIButton? {
            schermata.corpoPerProva.arrangedSubviews.first { $0.accessibilityIdentifier == "voce.corpo_permanente" } as? UIButton
        }
        XCTAssertNotEqual(riga()?.isHidden, false, "finché il regno non ha niente non se ne parla")
        await schermata.eseguiPerProva(.attendiInverno)
        try await attendi("comincia l'inverno") { voce() != nil }
        let etichetta = try XCTUnwrap(voce()?.accessibilityLabel)
        XCTAssertTrue(etichetta.hasPrefix("Corpo permanente"), etichetta)
        XCTAssertTrue(etichetta.contains("Il mantenimento delle forze costa il 20 per cento in meno"), etichetta)
        print("BUILD 41 acquisizione: «\(etichetta)»")
        voce()?.sendActions(for: .touchUpInside)
        try await attendi("la voce dice che è ordinata") { voce()?.accessibilityLabel?.contains("Già ordinato in questo inverno") == true }
        for _ in 0..<4 { await schermata.eseguiPerProva(.prosegui) }
        try await attendi("la primavera la porta") { riga()?.isHidden == false }
        XCTAssertEqual(riga()?.text, "Acquisizioni del regno. Corpo permanente: Il mantenimento delle forze costa il 20 per cento in meno.")
        XCTAssertTrue(detti(ambiente).contains { $0.contains("Acquisizione compiuta: Corpo permanente") }, "\(detti(ambiente).suffix(4))")
    }
}
