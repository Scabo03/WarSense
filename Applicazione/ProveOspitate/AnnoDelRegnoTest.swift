import XCTest
import Dati
import Motore
import Sessione
@testable import WarSense

/// UN ANNO INTERO DEL REGNO attraverso l'interfaccia, coi valori veri (incarico 30): la patria, la
/// campagna dell'anno giocata giornata per giornata dal pannello dei gruppi, le battaglie aperte e
/// combattute sulla schermata di battaglia, la conclusione — per annientamento o per l'inverno — con
/// la sua dichiarazione, l'inverno con le leve ordinate dai pulsanti, la primavera, la campagna del
/// secondo anno con le reclute sulla mappa, e la ripresa dal giornale. È la prova che l'anello si
/// chiude giocando, e non soltanto al Motore.
@MainActor
final class AnnoDelRegnoTest: XCTestCase {

    private var finestra: UIWindow?

    override func tearDown() async throws {
        if let f = finestra {
            var catena: [UIViewController] = []
            var presentata = f.rootViewController?.presentedViewController
            while let p = presentata { catena.append(p); presentata = p.presentedViewController }
            for p in catena.reversed() { p.dismiss(animated: false) }
            f.isHidden = true
            f.rootViewController = nil
        }
        finestra = nil
        try await super.tearDown()
    }

    private func attendi(_ che: String, _ condizione: () -> Bool, giri: Int = 600,
                         file: StaticString = #filePath, line: UInt = #line) async throws {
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
            .first { LettoreAccessibilita.etichetta(di: $0) == etichetta } as? UIControl,
                                 "manca il comando «\(etichetta)» in \(lettura(schermata))", file: file, line: line)
        nodo.sendActions(for: .touchUpInside)
    }

    /// Gioca la campagna aperta sulla mappa fino alla sua conclusione: ogni battaglia in sospeso si
    /// apre e si combatte dalla catena dello schermo; ogni gruppo in attesa riceve un ordine valido
    /// — un armato marcia verso l'armato avversario più vicino, gli altri restano. Ritorna quante
    /// battaglie sono state combattute.
    private func giocaLaCampagna(_ mappa: SchermataMappaCampagna, ambiente: Ambiente) async throws -> Int {
        let motore = mappa.motorePerProva
        let guida = PassaggioBattagliaInterfacciaTest()
        func dist(_ a: Cella, _ b: Cella) -> Int { abs(a.riga - b.riga) + abs(a.colonna - b.colonna) }
        var battaglie = 0
        var passi = 0
        while let s = mappa.statoPerProva, s.conclusione == nil {
            passi += 1
            guard passi < 4000 else { XCTFail("la campagna non si conclude: giorno \(s.giorno)"); break }
            if let b = s.battaglieInSospeso.first {
                try await guida.apriCombattiEtornaDalloSchermo(mappa, battaglia: b, ambiente: ambiente)
                battaglie += 1
                if mappa.statoPerProva?.battaglieInSospeso.contains(where: { $0.identificatore == b.identificatore }) == true {
                    XCTFail("la battaglia in riga \(b.casella.riga) casella \(b.casella.colonna) è conclusa ma resta in sospeso")
                    break
                }
                continue
            }
            guard let g = s.gruppiInAttesa(di: .giocatore).first else {
                // Nessuno attende e la giornata non si è chiusa: la chiude il tasto del giocatore.
                mappa.chiudiGiornataPerProva()
                try await Task.sleep(nanoseconds: 60_000_000)
                continue
            }
            func valido(_ c: ComandoCampagna) -> Bool { motore.valida(c, parte: .giocatore, stato: s).eValido }
            var ordine: ComandoCampagna = .sostaConRaccolta(gruppo: g.id)
            if valido(.presidio(gruppo: g.id)) { ordine = .presidio(gruppo: g.id) }
            if g.categoria.eArmata,
               let bersaglio = s.gruppi(di: .avversario).filter({ $0.categoria.eArmata })
                .min(by: { dist(g.posizione, $0.posizione) < dist(g.posizione, $1.posizione) }) {
                let dest = VistaCampagna(motore: motore, stato: s, parte: .giocatore).destinazioniValide(per: g.id)
                if let meta = dest.first(where: { $0 == bersaglio.posizione })
                    ?? dest.min(by: { dist($0, bersaglio.posizione) < dist($1, bersaglio.posizione) }) {
                    let marcia = ComandoCampagna.marcia(gruppo: g.id, a: meta,
                                                        giorni: motore.costoInGiorni(da: g.posizione, a: meta, stato: s))
                    if valido(marcia) { ordine = marcia }
                }
            }
            await mappa.eseguiPerProva(ordine)
        }
        return battaglie
    }

    func test_un_anno_intero_del_regno_dalla_patria_alla_seconda_primavera() async throws {
        let ambiente = try Ambiente()
        let giornateOperative = ambiente.valoriRegno.giornateOperative
        let patria = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        let f = UIWindow(frame: CGRect(x: 0, y: 0, width: 420, height: 912))
        f.rootViewController = patria
        f.makeKeyAndVisible()
        patria.loadViewIfNeeded()
        finestra = f
        try await attendi("la patria si carica") { self.lettura(patria).contains("Campagne") }
        let formazioniIniziali = await patria.partitaPerProva.stato.forze.numeroDiUnita

        // 1. Il fronte dell'anno, sul guado: dalla patria alle campagne, e da lì nel fronte (01 §5.6.10; incarico 38).
        let (campagne, mappa) = try await FlussoDelMondo.apriUnFronte(da: patria, su: "guado")
        XCTAssertEqual(mappa.statoPerProva?.gruppi(di: .giocatore).count, formazioniIniziali)
        let battaglie = try await giocaLaCampagna(mappa, ambiente: ambiente)
        let conclusione = try XCTUnwrap(mappa.statoPerProva?.conclusione, "il fronte si conclude")
        XCTAssertLessThanOrEqual(conclusione.giorno, giornateOperative)

        // 2. La dichiarazione di conclusione, nella schermata delle campagne da cui si era entrati.
        try await attendi("compare la dichiarazione di conclusione") { campagne.presentedViewController is SchermataResoconto }
        let dichiarazione = try XCTUnwrap(campagne.presentedViewController as? SchermataResoconto)
        dichiarazione.loadViewIfNeeded()
        let voci = lettura(dichiarazione)
        XCTAssertEqual(voci.first, "Fronte concluso")
        XCTAssertEqual(voci.last, "Torna alle campagne")
        // Otto voci — fra l'esito e la durata, ciò che il fronte ha fatto del territorio (progetto d'insieme
        // §4.4; incarico 38) —, più una per ogni gruppo i cui superstiti sono rientrati in patria perché non
        // formavano più uno sciame (01 §4.10.2): con la riserva che accorre (incarico 37) il fronte costa più
        // uomini, e quelle voci ci sono.
        let rientri = voci.filter { $0.contains(" è rientrato in patria con ") }.count
        // E una per ogni gruppo di feriti che guarisce (01 §15.2.5.1; incarico 41).
        let feriti = voci.filter { $0.contains(" feriti ") || $0.hasPrefix("Feriti di ") || $0.contains("si ricompone con chi ne torna: ") }.count
        XCTAssertEqual(voci.count, 8 + rientri + feriti, "\(voci)")
        XCTAssertTrue(voci[2].hasPrefix("Il territorio del guado "), "\(voci)")
        dichiarazione.chiudiTuttoPerProva()
        try await attendi("si torna alle campagne") { campagne.presentedViewController == nil }
        try await FlussoDelMondo.tornaInPatria(dalle: campagne, patria: patria)
        var stato = await patria.partitaPerProva.stato
        // LA PATRIA ELENCA LE FORMAZIONI CHE IL REGNO HA, E NESSUN'ALTRA (incarico 38): chi è caduto sul fronte non
        // vi resta scritto. Col mondo le righe non si rifacevano più a fronte concluso, e la riga di una formazione
        // annientata restava sullo schermo.
        let formazioniLette = patria.corpoPerProva.arrangedSubviews.compactMap(\.accessibilityIdentifier)
            .filter { $0.hasPrefix("formazione.") }.map { String($0.dropFirst("formazione.".count)) }
        XCTAssertEqual(formazioniLette, stato.forze.formazioni.map(\.nome), "le righe delle forze dopo il fronte")
        print("ANNO-DEL-REGNO-38 formazioni_prima=\(formazioniIniziali) formazioni_dopo_il_fronte=\(stato.forze.formazioni.count)")
        let esito = try XCTUnwrap(stato.frontiDellAnno.first { $0.territorio == "guado" }?.esito)
        XCTAssertTrue(stato.frontiAperti.isEmpty)
        XCTAssertEqual(esito.modo, conclusione.modo)
        XCTAssertEqual(esito.battaglieVinte + esito.battagliePerse, battaglie,
                       "le battaglie combattute sullo schermo sono quelle che l'esito porta in patria")
        let rientrate = stato.forze.numeroDiUnita

        // 3. L'inverno: le leve dai pulsanti, finché una voce si può pagare; poi le quattro schermate.
        try premi("Attendi l'inverno", in: patria)
        try await attendi("arriva l'inverno") { self.lettura(patria).contains("Anno 1, inverno, schermata 1 di 4") }
        var leve = 0
        while leve < 40 {
            var ordinata = false
            // Le leve: le voci che non chiedono un reparto su cui agire (le altre le percorre
            // `SecondaTappaDelRegnoTest`).
            for voce in ambiente.valoriRegno.voci where !voce.effetto.richiedeBersaglio {
                // Le acquisizioni (incarico 41) le percorre `NovitaDellaBuild41InterfacciaTest`.
                if case .acquisisci = voce.effetto { continue }
                guard await patria.partitaPerProva.anteprima(.ordina(voce: voce.identificatore, bersaglio: nil)).eValido else { continue }
                let pulsante = try XCTUnwrap(patria.corpoPerProva.arrangedSubviews
                    .first { $0.accessibilityIdentifier == "voce." + voce.identificatore } as? UIControl)
                let prima = await patria.partitaPerProva.stato.lavori.count
                pulsante.sendActions(for: .touchUpInside)
                for _ in 0..<200 {
                    if await patria.partitaPerProva.stato.lavori.count > prima { break }
                    try await Task.sleep(nanoseconds: 10_000_000)
                }
                leve += 1
                ordinata = true
            }
            if !ordinata { break }
        }
        XCTAssertGreaterThan(leve, 0, "con l'entrata dell'anno almeno una leva si può pagare")
        for stazione in 2...MomentoDellAnno.stazioniInvernali {
            try premi("Prosegui alla schermata \(stazione) di 4", in: patria)
            try await attendi("si apre la schermata \(stazione)") {
                self.lettura(patria).contains("Anno 1, inverno, schermata \(stazione) di 4")
            }
        }
        // Le leve maturano in stagioni diverse secondo la durata (01 §5.9.1.4): le reclute formano
        // una formazione nuova per ciascuna stagione, con un reparto per leva (incarico 31).
        let stagioni = Set(await patria.partitaPerProva.stato.lavori.map(\.pronto))
        let nomiPrima = await patria.partitaPerProva.stato.forze.formazioni.map(\.nome)
        try premi("Prosegui alla primavera", in: patria)
        // Se l'avversario apre con la primavera il suo fronte contro il territorio preso (progetto d'insieme
        // §5.2; incarico 38), la data della patria è già quella di quel fronte: «Anno 2, primavera, giorno 1 di 90».
        try await attendi("comincia la primavera") { self.lettura(patria).contains { $0.hasPrefix("Anno 2, primavera") } }
        stato = await patria.partitaPerProva.stato
        XCTAssertEqual(stato.forze.formazioni.count, rientrate + stagioni.count,
                       "le reclute sono una formazione nuova per ciascuna stagione in cui maturano")
        let nuove = stato.forze.formazioni.suffix(stagioni.count)
        XCTAssertEqual(nuove.reduce(0) { $0 + $1.composizione.count }, leve, "un reparto per leva")
        XCTAssertEqual(Set(nuove.compactMap(\.arrivo)), stagioni, "ciascuna dichiara la stagione in cui entra")
        XCTAssertEqual(Array(stato.forze.formazioni.map(\.nome).prefix(nomiPrima.count)), nomiPrima,
                       "le formazioni che c'erano conservano il nome e il posto")

        // 4. Il fronte del secondo anno porta con sé anche le reclute. Se il primo anno ha dato il territorio del
        // guado, con questa primavera l'avversario può avere aperto il suo fronte per riprenderlo (progetto
        // d'insieme §5.2; incarico 38): il fronte del giocatore si apre lo stesso, e parte chi è in patria.
        let (_, seconda) = try await FlussoDelMondo.apriUnFronte(da: patria, su: "istmo")
        XCTAssertEqual(seconda.statoPerProva?.calendario?.anno, 2)
        // Sul fronte, dalla prima giornata: chi c'era e le reclute pronte in primavera, ciascuno col
        // nome che ha in patria; le reclute che maturano più tardi sono arrivi in attesa.
        // Chi è tenuto in patria non parte: vi sono i superstiti rientrati che non formano più uno sciame e
        // sono rimasti una formazione a sé (01 §4.10.2.1).
        let partono = stato.forze.formazioni.filter { !$0.inPatria }
        let subito = partono.filter { $0.arrivo == nil || $0.arrivo == .primavera }.map(\.nome)
        let dopo = partono.filter { $0.arrivo == .estate || $0.arrivo == .autunno }.map(\.nome)
        XCTAssertEqual(Set(seconda.statoPerProva?.gruppi(di: .giocatore).map(\.nome) ?? []), Set(subito))
        // Fra chi è atteso c'è anche la riserva avversaria (incarico 37): qui si guardano gli arrivi del giocatore.
        XCTAssertEqual(seconda.statoPerProva?.arriviInAttesa?.filter { $0.diChi == .giocatore }.map(\.nome) ?? [], dopo)

        // 5. La ripresa dal giornale dà lo stesso regno.
        let impronta = await patria.partitaPerProva.stato.impronta()
        let ripreso = await (try PartitaRegno(riprendi: ambiente)).stato
        XCTAssertEqual(ripreso.impronta(), impronta)

        print("ANNO-DEL-REGNO-30 fronte=guado conclusione=\(conclusione.modo.rawValue) vincitore=\(conclusione.vincitore?.rawValue ?? "nessuno") giornate=\(conclusione.giorno) battaglie=\(battaglie) vinte=\(esito.battaglieVinte) perse=\(esito.battagliePerse) formazioni_partite=\(formazioniIniziali) rientrate=\(rientrate) leve=\(leve) formazioni_anno_2=\(stato.forze.formazioni.count)")
    }

    /// La battaglia di un fronte del regno vive TRE slot sotto: regno, fronte, battaglia
    /// (RDA-162; dall'incarico 38 il fronte ha lo slot del proprio territorio, `fronti/<territorio>`). Chiusa l'applicazione a battaglia aperta, il regno si riprende identico, la
    /// campagna è quella, la battaglia si riprende identica dal proprio slot; combattuta, l'esito
    /// torna nella campagna e sopravvive a un altro riavvio (05 §6.1, §6.3).
    func test_la_battaglia_di_una_campagna_del_regno_si_riprende_dopo_un_riavvio() async throws {
        let ambiente = try Ambiente()
        let patria = SchermataPatria(partita: try await PartitaRegno(nuovo: ambiente))
        let f = UIWindow(frame: CGRect(x: 0, y: 0, width: 420, height: 912))
        f.rootViewController = patria
        f.makeKeyAndVisible()
        patria.loadViewIfNeeded()
        finestra = f
        try await attendi("la patria si carica") { self.lettura(patria).contains("Campagne") }
        let (_, mappa) = try await FlussoDelMondo.apriUnFronte(da: patria, su: "guado")
        let guida = PassaggioBattagliaInterfacciaTest()
        let battaglia = try await guida.portaAContatto(mappa)

        // «Spegni» a battaglia appena aperta.
        var aperta: PartitaCorrente? = try await mappa.partitaPerProva.apriBattaglia(battaglia)
        let improntaBattaglia = await aperta!.stato.impronta()
        let improntaCampagna = await mappa.partitaPerProva.stato.impronta()
        let improntaRegno = await patria.partitaPerProva.stato.impronta()
        aperta = nil
        let slotBattaglia = PartitaRegno.cartella(delFronte: "guado").appendingPathComponent("battaglie")
            .appendingPathComponent(battaglia.identificatore)
        XCTAssertTrue(FileManager.default.fileExists(atPath: slotBattaglia.appendingPathComponent("giornale.jsonl").path),
                      "la battaglia ha il proprio slot dentro quello della campagna, dentro quello del regno")

        // «Riapri»: regno, campagna e battaglia dai tre slot annidati.
        let regno = try await PartitaRegno(riprendi: ambiente)
        let improntaRegnoRipreso = await regno.stato.impronta()
        XCTAssertEqual(improntaRegnoRipreso, improntaRegno, "il regno si riprende identico")
        let campagna = try await FlussoDelMondo.partita(delFronte: "guado", in: regno)
        let statoCampagna = await campagna.stato
        XCTAssertEqual(statoCampagna.impronta(), improntaCampagna, "la campagna si riprende identica")
        let inSospeso = try XCTUnwrap(statoCampagna.battaglieInSospeso.first, "la battaglia è ancora in sospeso")
        XCTAssertEqual(inSospeso.identificatore, battaglia.identificatore)
        let ripresa = try await campagna.apriBattaglia(inSospeso)
        let improntaRipresa = await ripresa.stato.impronta()
        XCTAssertEqual(improntaRipresa, improntaBattaglia, "la battaglia si riprende identica dal proprio slot")

        // Combattuta, l'esito torna nella campagna e sopravvive a un altro riavvio.
        let finale = try await guida.combattiAConclusione(ripresa, ambiente: ambiente)
        let esito = await campagna.esitoDiRitorno(inSospeso, statoBattaglia: finale)
        try await campagna.concludiBattaglia(inSospeso, esito: esito)
        let dopoLaBattaglia = await campagna.stato
        XCTAssertFalse(FileManager.default.fileExists(atPath: slotBattaglia.path),
                       "lo slot della battaglia si rimuove quando l'esito è nel giornale della campagna")
        let regnoDiNuovo = try await PartitaRegno(riprendi: ambiente)
        let ritrovata = try await FlussoDelMondo.partita(delFronte: "guado", in: regnoDiNuovo)
        let statoDiNuovo = await ritrovata.stato
        XCTAssertEqual(statoDiNuovo.impronta(), dopoLaBattaglia.impronta(), "l'esito sopravvive al riavvio")
        // Quella battaglia non è più in sospeso. Un'altra può esserlo: col meteo (incarico 41) due gruppi arrivano a
        // contatto in giorni che dipendono dal seme della partita, e due battaglie possono nascere insieme.
        XCTAssertFalse(statoDiNuovo.battaglieInSospeso.contains { $0.identificatore == battaglia.identificatore })
        XCTAssertTrue(statoDiNuovo.registro.contains {
            if case .battagliaConclusa(let casella, _) = $0.fatto { return casella == battaglia.casella }
            return false
        }, "la battaglia conclusa è nel registro della campagna anche dopo il riavvio")
        var esitoInPatria = "campagna ancora aperta"
        if statoDiNuovo.conclusione != nil {
            // La battaglia ha tolto a una parte l'ultimo gruppo armato: alla ripresa l'esito arriva in patria.
            let riportati = try await regnoDiNuovo.riportaGliEsiti()
            XCTAssertEqual(riportati.map(\.esito.fronte), ["guado"])
            let esitoCampagna = try XCTUnwrap(riportati.first?.esito, "il fronte concluso porta l'esito in patria alla ripresa")
            XCTAssertEqual(esitoCampagna.battaglieVinte + esitoCampagna.battagliePerse, 1)
            esitoInPatria = "campagna conclusa: \(esitoCampagna.modo.rawValue)"
        }
        print("RIPRESA-BATTAGLIA-DEL-REGNO-30 giorno=\(statoCampagna.giorno) casella=riga \(battaglia.casella.riga) casella \(battaglia.casella.colonna) sconfitto=\(esito.sconfitto.rawValue) dopo=\(esitoInPatria)")
    }
}
