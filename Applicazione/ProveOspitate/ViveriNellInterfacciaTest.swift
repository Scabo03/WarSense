import XCTest
import Dati
import Motore
import Segnali
import Sessione
@testable import WarSense

/// I VIVERI E LE RECLUTE CHE APRONO IL FRONTE, attraverso l'interfaccia (01 §5.6.5, §5.7, §5.8, §14.4; progetto
/// d'insieme §6.3, §7.8; cantiere 3 e coda del cantiere 2; incarico 39; RDA-224–227). Ciò che si sente: la
/// destinazione che fa uscire dalla portata dei rifornimenti lo dichiara prima della marcia; oltre, il gruppo dice
/// i giorni di viveri che gli restano, il gioco avvisa quando sono pochi e quando finiscono, e la sosta con
/// raccolta ne ridà; chi presidia esce contro chi gli sta accanto senza provviste, e la battaglia che ne nasce
/// dice all'apertura chi combatte affamato. E l'anno in cui il regno ha in armi le sole reclute, il fronte si apre.
///
/// Il fronte è quello del guado, otto per otto: il quartier generale del giocatore è in riga 8, casella 5, quello
/// avversario in riga 1, casella 4; la metà del giocatore sono le righe da 5 a 8.
@MainActor
final class ViveriNellInterfacciaTest: XCTestCase {

    private static let schermo = CGRect(x: 0, y: 0, width: 420, height: 912)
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

    private func armato(_ riga: Int, _ colonna: Int, _ atomi: Int = 6) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    private func monta(_ schermata: UIViewController) {
        let finestra = UIWindow(frame: Self.schermo)
        finestra.rootViewController = schermata
        finestra.makeKeyAndVisible()
        schermata.loadViewIfNeeded()
        finestra.layoutIfNeeded()
        finestre.append(finestra)
    }

    /// La mappa di un fronte sul guado nato con la terza edizione delle regole, con quei gruppi.
    private func mappa(giocatore: [ScenarioCampagna.GruppoIniziale], avversario: [ScenarioCampagna.GruppoIniziale] = [],
                       edizione: Int = 3, ufficiale: IdentificatoreDati? = nil) async throws
        -> (SchermataMappaCampagna, Ambiente) {
        let ambiente = try Ambiente()
        let scenario = ScenarioCampagna(
            mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
            regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: ufficiale))
        let schermata = SchermataMappaCampagna(partita: try await PartitaCampagna(nuova: ambiente, scenario: scenario))
        monta(schermata)
        for _ in 0..<300 where schermata.elementiPerProva.isEmpty { try await Task.sleep(nanoseconds: 20_000_000) }
        try await Task.sleep(nanoseconds: 200_000_000)
        return (schermata, ambiente)
    }

    private func attendi(_ che: String, giri: Int = 500, file: StaticString = #filePath, line: UInt = #line,
                         _ condizione: () -> Bool) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    private func etichetta(_ schermata: SchermataMappaCampagna, _ casella: Cella) -> String {
        schermata.elementiPerProva[casella].map { LettoreAccessibilita.etichetta(di: $0) } ?? ""
    }

    private func mio(_ schermata: SchermataMappaCampagna, riga: UInt = #line) throws -> Gruppo {
        try XCTUnwrap(schermata.statoPerProva?.gruppi(di: .giocatore).first, line: riga)
    }

    /// Chiude la giornata del gruppo del giocatore con l'ordine di restare che il gioco gli dà.
    private func resta(_ schermata: SchermataMappaCampagna, riga: UInt = #line) async throws {
        let stato = try XCTUnwrap(schermata.statoPerProva, line: riga)
        let gruppo = try mio(schermata, riga: riga)
        let ordine = try XCTUnwrap(schermata.motorePerProva.ordineDiRestare(per: gruppo.id, parte: .giocatore, stato: stato), line: riga)
        await schermata.eseguiPerProva(ordine)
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

    // MARK: - La destinazione dichiara il passaggio della portata dei rifornimenti

    func test_la_destinazione_che_fa_uscire_dalla_portata_dei_rifornimenti_lo_dichiara_e_le_altre_no() async throws {
        let (schermata, _) = try await mappa(giocatore: [armato(5, 5)])
        let autonomia = try XCTUnwrap(schermata.motorePerProva.valoriCampagna.viveri?.autonomia)
        schermata.avviaDesignazionePerProva(gruppo: try mio(schermata).id)
        let oltre = etichetta(schermata, Cella(riga: 4, colonna: 5))
        XCTAssertTrue(oltre.hasSuffix(", oltre i rifornimenti, viveri per \(autonomia) giorni"), "«\(oltre)»")
        XCTAssertTrue(oltre.contains("raggiungibile in"), "il costo resta, e viene prima: «\(oltre)»")
        let diLato = etichetta(schermata, Cella(riga: 5, colonna: 4))
        XCTAssertTrue(diLato.contains("raggiungibile in"), "«\(diLato)»")
        XCTAssertFalse(diLato.contains("rifornimenti"), "chi resta nella propria metà non sente nulla: «\(diLato)»")
        print("VIVERI destinazione: «\(oltre)»")

        // Dal di là, la casella che riporta nella propria metà dice il rientro; le altre nulla.
        let (lontano, _) = try await mappa(giocatore: [armato(4, 5)])
        lontano.avviaDesignazionePerProva(gruppo: try mio(lontano).id)
        let rientro = etichetta(lontano, Cella(riga: 5, colonna: 5))
        XCTAssertTrue(rientro.hasSuffix(", di nuovo dentro i rifornimenti"), "«\(rientro)»")
        XCTAssertFalse(etichetta(lontano, Cella(riga: 3, colonna: 5)).contains("rifornimenti"))
        print("VIVERI rientro: «\(rientro)»")

        // In un fronte nato prima della terza edizione nessuna destinazione parla di rifornimenti.
        let (diPrima, _) = try await mappa(giocatore: [armato(5, 5)], edizione: 2)
        diPrima.avviaDesignazionePerProva(gruppo: try mio(diPrima).id)
        XCTAssertFalse(etichetta(diPrima, Cella(riga: 4, colonna: 5)).contains("rifornimenti"))
    }

    // MARK: - Oltre la portata: i giorni che restano, l'avviso, la fine, la raccolta

    func test_oltre_la_portata_dei_rifornimenti_i_viveri_si_sentono_finiscono_e_si_raccolgono() async throws {
        let (schermata, ambiente) = try await mappa(giocatore: [armato(4, 5)])
        let regola = try XCTUnwrap(schermata.motorePerProva.valoriCampagna.viveri)
        let traduttore = TraduttoreEventiCampagna(testi: ambiente.testi, parte: .giocatore)
        let gruppo = try mio(schermata)
        let qui = gruppo.posizione
        func frase(_ fatto: FattoDeiViveri, _ giorni: Int) throws -> String {
            try XCTUnwrap(traduttore.annuncio(per: .viveri(gruppo: gruppo.id, nome: gruppo.nome, casella: qui, fatto: fatto, giorni: giorni),
                                              verbosita: Impostazioni.verbosita)).testo
        }
        func detti() -> [String] { ambiente.segnali.annunciPronunciati.map(\.testo) }
        XCTAssertFalse(etichetta(schermata, qui).contains("viveri"), "prima della prima chiusura non conta ancora nulla")

        // LA PRIMA GIORNATA OLTRE LA CATENA: il gioco lo dice, e il gruppo dichiara i giorni che gli restano.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try await resta(schermata)
        let uscita = try frase(.oltreLaCatena, regola.autonomia - 1)
        XCTAssertTrue(detti().contains(uscita), "manca «\(uscita)» fra \(detti())")
        XCTAssertTrue(uscita.contains("è oltre la portata dei rifornimenti in riga 4, casella 5. Giorni di viveri: \(regola.autonomia - 1)"), "«\(uscita)»")
        XCTAssertTrue(etichetta(schermata, qui).contains("viveri per \(regola.autonomia - 1) giorni"), "«\(etichetta(schermata, qui))»")
        print("VIVERI uscita: «\(uscita)»; casella: «\(etichetta(schermata, qui))»")

        // GIORNO PER GIORNO fino all'avviso, e poi a zero.
        ambiente.segnali.azzeraAnnunciPronunciati()
        while (try mio(schermata).viveri ?? 0) > 0 { try await resta(schermata) }
        let avviso = try frase(.scarsi, regola.avvisoAGiorni)
        XCTAssertEqual(detti().filter { $0 == avviso }.count, 1, "l'avviso, una volta: \(detti())")
        XCTAssertTrue(avviso.contains("ha pochi viveri"), "«\(avviso)»")
        XCTAssertTrue(etichetta(schermata, qui).contains("viveri finiti"), "«\(etichetta(schermata, qui))»")
        print("VIVERI avviso: «\(avviso)»; casella: «\(etichetta(schermata, qui))»")

        // FINITI: il primo giorno senza provviste.
        ambiente.segnali.azzeraAnnunciPronunciati()
        try await resta(schermata)
        let finiti = try frase(.finiti, 0)
        XCTAssertTrue(detti().contains(finiti), "manca «\(finiti)» fra \(detti())")
        XCTAssertTrue(finiti.contains("ha finito i viveri in riga 4, casella 5: è senza provviste"), "«\(finiti)»")
        XCTAssertTrue(etichetta(schermata, qui).contains("senza provviste, primo giorno"), "«\(etichetta(schermata, qui))»")
        print("VIVERI finiti: «\(finiti)»; casella: «\(etichetta(schermata, qui))»")

        // LA SOSTA CON RACCOLTA, dal pannello del gruppo: una giornata, e i viveri della raccolta.
        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertTrue(schermata.attiva(qui))
        try await attendi("si apre il pannello del gruppo") { schermata.presentedViewController is PannelloAzioni }
        let sosta = ambiente.testi.frase("pannello.sosta").testo
        try XCTUnwrap(schermata.vociPannelloPerProva.first { $0.titolo == sosta }, "manca «\(sosta)»").esegui()
        try await attendi("la sosta è compiuta") { (try? self.mio(schermata).viveri) == regola.giorniDallaRaccolta }
        let raccolti = try frase(.raccolti, regola.giorniDallaRaccolta)
        try await attendi("la raccolta si annuncia") { detti().contains(raccolti) }
        XCTAssertTrue(raccolti.contains("ha raccolto viveri"), "«\(raccolti)»")
        XCTAssertTrue(etichetta(schermata, qui).contains("viveri per \(regola.giorniDallaRaccolta) giorni"), "«\(etichetta(schermata, qui))»")
        print("VIVERI raccolta: «\(raccolti)»; casella: «\(etichetta(schermata, qui))»")

        // NEL REGISTRO DEL FRONTE: i quattro fatti, col giorno.
        let registro = (schermata.statoPerProva?.registro ?? []).compactMap { voce -> String? in
            if case .viveri = voce.fatto { return traduttore.voceDiRegistro(voce).testo } else { return nil }
        }
        XCTAssertEqual(registro.count, 4, "\(registro)")
        XCTAssertTrue(registro[0].hasPrefix("Giorno 1: "), "\(registro)")
        XCTAssertTrue(registro[3].contains("ha raccolto viveri"), "\(registro)")
        print("VIVERI registro: \(registro)")
    }

    // MARK: - Chi assedia senza provviste è attaccato, e la battaglia lo dice

    func test_chi_presidia_esce_contro_chi_ha_finito_i_viveri_e_la_battaglia_dice_chi_combatte_senza_provviste() async throws {
        // Il gruppo del giocatore sta accanto al quartier generale avversario, che Ardan presidia. Resta lì
        // finché non ha finito i viveri: allora il presidio esce, e la battaglia nasce nella sua casella.
        let (schermata, ambiente) = try await mappa(giocatore: [armato(2, 4, 12)], avversario: [armato(1, 4, 12)],
                                                    ufficiale: "ardan")
        let regola = try XCTUnwrap(schermata.motorePerProva.valoriCampagna.viveri)
        var giornate = 0
        while schermata.statoPerProva?.battaglieInSospeso.isEmpty == true, giornate < regola.autonomia + 6,
              schermata.statoPerProva?.conclusione == nil {
            giornate += 1
            try await resta(schermata)
        }
        let battaglia = try XCTUnwrap(schermata.statoPerProva?.battaglieInSospeso.first,
                                      "nessuna sortita in \(giornate) giornate: \(schermata.statoPerProva?.gruppiOrdinati.map { "\($0.parte.rawValue)@\($0.posizione.riga),\($0.posizione.colonna) viveri=\(String(describing: $0.viveri)) digiuno=\($0.turniSenzaProvviste)" } ?? [])")
        XCTAssertGreaterThan(giornate, regola.autonomia, "finché aveva viveri nessuno è uscito")
        XCTAssertEqual(battaglia.casella, Cella(riga: 2, colonna: 4), "il presidio è uscito contro chi gli stava accanto")
        XCTAssertNotNil(battaglia.privazioneGiocatore)
        XCTAssertNil(battaglia.privazioneAvversario)

        ambiente.segnali.azzeraAnnunciPronunciati()
        XCTAssertTrue(schermata.attiva(battaglia.casella))
        try await attendi("si apre il pannello della casella contesa") { schermata.presentedViewController is PannelloAzioni }
        let apri = ambiente.testi.frase("pannello.apri_battaglia").testo
        try XCTUnwrap(schermata.vociPannelloPerProva.first { $0.titolo == apri }).esegui()
        try await attendi("si apre la schermata di battaglia", giri: 600) { schermata.presentedViewController is SchermataBattaglia }
        try await attendi("la battaglia si annuncia", giri: 600) {
            ambiente.segnali.annunciPronunciati.contains { $0.testo.hasPrefix("I tuoi combattono senza provviste") }
        }
        let detti = ambiente.segnali.annunciPronunciati.map(\.testo)
        let apertura = try XCTUnwrap(detti.firstIndex { $0.hasPrefix("Battaglia su") }, "\(detti)")
        let privazione = try XCTUnwrap(detti.firstIndex { $0.hasPrefix("I tuoi combattono senza provviste") }, "\(detti)")
        XCTAssertGreaterThan(privazione, apertura, "dopo l'annuncio d'apertura: \(detti)")
        XCTAssertTrue(detti[privazione].hasSuffix("colpiscono meno e reggono meno")
                      || detti[privazione].hasSuffix("colpiscono molto meno e reggono molto meno"), "«\(detti[privazione])»")
        XCTAssertFalse(detti.contains { $0.hasPrefix("L'avversario combatte senza provviste") }, "\(detti)")
        print("VIVERI battaglia dopo \(giornate) giornate: «\(detti[apertura])» … «\(detti[privazione])»")
    }

    // MARK: - S36i: l'anno delle sole reclute il fronte si apre

    /// Il regno tiene in patria ogni formazione armata che ha: è lo stato di chi, in armi da mandare, ha soltanto
    /// ciò che recluterà. Il primo anno non può aprire un fronte, e il gioco lo dice; d'inverno recluta; in
    /// primavera il fronte si apre con le reclute, che stanno sulla mappa dalla prima giornata. Fino alla build
    /// 38 anche allora il gioco rispondeva «nessun gruppo armato da mandare».
    func test_S36i_l_anno_delle_sole_reclute_il_fronte_si_apre_e_le_reclute_sono_sulla_mappa() async throws {
        let ambiente = try Ambiente()
        let regno = try await PartitaRegno(nuovo: ambiente)
        let patria = SchermataPatria(partita: regno)
        monta(patria)
        try await attendi("la patria si carica") { self.lettura(patria).contains("Riserve") }
        let veterani = await regno.stato.forze.formazioni.filter { $0.categoria.eArmata }.map(\.nome)
        XCTAssertFalse(veterani.isEmpty)
        for nome in veterani { await patria.eseguiPerProva(.destina(unita: nome, alFronte: false)) }

        // Senza nessuno in armi il fronte non si apre, e il motivo è quello di sempre (02 §6.5.4.6).
        let campagne = try await FlussoDelMondo.campagne(da: patria)
        ambiente.segnali.azzeraAnnunciPronunciati()
        try premi("Apri un fronte", in: campagne)
        try await attendi("il gioco dice perché non si apre") {
            ambiente.segnali.annunciPronunciati.contains { $0.testo.contains("nessun gruppo armato da mandare") }
        }
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: patria)

        // L'inverno: una leva leggera alla prima schermata, pronta in primavera.
        try premi("Attendi l'inverno", in: patria)
        try await attendi("arriva l'inverno") { self.lettura(patria).contains("Anno 1, inverno, schermata 1 di 4") }
        let leva = try XCTUnwrap(regno.valori.voce("leva_fanteria_leggera"))
        await patria.ordinaPerProva(leva, bersaglio: nil)
        for _ in 1...MomentoDellAnno.stazioniInvernali { await patria.eseguiPerProva(.prosegui) }
        let stato = await regno.stato
        XCTAssertEqual(stato.anno, 2)
        let partono = stato.forze.formazioni.filter { $0.categoria.eArmata && !$0.inPatria }
        XCTAssertEqual(partono.map(\.arrivo), [.primavera], "in armi, destinata a partire, c'è la sola recluta di primavera")
        XCTAssertEqual(Set(stato.forze.formazioni.filter(\.inPatria).map(\.nome)), Set(veterani), "i veterani restano in patria")
        let nome = try XCTUnwrap(partono.first?.nome)

        // In primavera il fronte si apre, e la recluta sta sul quartier generale dalla prima giornata.
        let (_, mappa) = try await FlussoDelMondo.apriUnFronte(da: patria, su: "guado")
        let sulFronte = try XCTUnwrap(mappa.statoPerProva?.gruppi(di: .giocatore).first { $0.categoria.eArmata },
                                      "nessun gruppo armato sul fronte")
        XCTAssertEqual(sulFronte.nome, nome)
        XCTAssertEqual(sulFronte.posizione, Cella(riga: 8, colonna: 5), "sul proprio quartier generale")
        XCTAssertEqual(mappa.statoPerProva?.giorno, 1)
        XCTAssertEqual(mappa.statoPerProva?.terzaEdizione, true, "i fronti del regno nascono con la terza edizione")
        let casella = etichetta(mappa, Cella(riga: 8, colonna: 5))
        XCTAssertTrue(casella.contains("gruppo armato") || casella.contains("in attesa"), "«\(casella)»")
        print("S36I fronte aperto con le reclute: «\(casella)»")
    }
}
