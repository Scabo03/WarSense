import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// IL MONDO ATTRAVERSO LE SESSIONI (progetto d'insieme §4.3.1, §5.2, §8.1; incarico 38): ogni fronte ha il suo
/// slot e il suo giornale; il limite del calendario e la chiamata dalla patria sono righe del giornale del
/// fronte, e rigiocarlo riproduce il fronte; il regno e i fronti, ripresi dai giornali, sono quelli lasciati; ciò
/// che un'interruzione lascia a metà fra il regno e un fronte si ricompone alla ripresa.
final class SessioneDelMondoTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var fronti: [IdentificatoreDati: ScenarioCampagna]!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                 archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                 assetti: valori.assetti)
        fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
    }

    // MARK: - Attrezzi

    private func slot() throws -> URL {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("mondo-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        return cartella
    }

    private func nuovo(_ cartella: URL, difficolta: IdentificatoreDati? = nil) async throws -> SessioneRegno {
        try await SessioneRegno(nuovo: valoriRegno, fronti: fronti, versioneValori: valori.versioneEffettiva,
                                versioneTesti: "0.1.1", cartella: cartella, seme: 7, identificatore: "mondo",
                                difficolta: difficolta)
    }

    private func ripreso(_ cartella: URL) async throws -> SessioneRegno {
        try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: fronti,
                                versioneValori: valori.versioneEffettiva,
                                versioniCompatibili: valori.versioniCompatibili)
    }

    private func ripresa(delFronte territorio: IdentificatoreDati, in cartella: URL) throws -> SessioneCampagna {
        try SessioneCampagna(riprendi: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: territorio)),
                             valori: valori, valoriCampagna: valoriCampagna)
    }

    private func righe(_ cartella: URL, fronte: IdentificatoreDati? = nil) throws -> [String] {
        let url = fronte.map { cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: $0)) } ?? cartella
        return try String(contentsOf: url.appendingPathComponent(SessioneRegno.nomeGiornale), encoding: .utf8)
            .split(separator: "\n").map(String.init)
    }

    @discardableResult
    private func esegui(_ regno: SessioneRegno, _ comando: ComandoRegno, riga: UInt = #line) async throws -> [EventoRegno] {
        let (esito, eventi) = try await regno.esegui(comando)
        XCTAssertNil(esito.motivo, "\(comando)", line: riga)
        return eventi
    }

    /// Apre un fronte su quel territorio, alla giornata data, e ne restituisce la Sessione.
    private func apri(_ regno: SessioneRegno, _ territorio: IdentificatoreDati, in cartella: URL, giorno: Int? = nil,
                      riga: UInt = #line) async throws -> SessioneCampagna {
        let aperta = try await regno.apriCampagna(
            fronte: territorio, scenarioDelFronte: try XCTUnwrap(fronti[territorio]), valori: valori,
            valoriCampagna: valoriCampagna, versioneTesti: "0.1.1", cartellaDelRegno: cartella, seme: 11,
            identificatore: "fronte-" + territorio, giorno: giorno)
        XCTAssertNil(aperta.esito.motivo, "il fronte \(territorio) dovrebbe aprirsi", line: riga)
        return try XCTUnwrap(aperta.campagna, line: riga)
    }

    /// Il regno con due fronti aperti: il guado con la sola Lupo, alla prima giornata, e l'istmo con Falco.
    private func conDueFronti(_ cartella: URL) async throws -> (regno: SessioneRegno, guado: SessioneCampagna, istmo: SessioneCampagna) {
        let regno = try await nuovo(cartella)
        for nome in await regno.stato.forze.formazioni.map(\.nome) where nome != "lupo" {
            try await esegui(regno, .destina(unita: nome, alFronte: false))
        }
        let guado = try await apri(regno, "guado", in: cartella, giorno: 1)
        try await esegui(regno, .destina(unita: "falco", alFronte: true))
        let istmo = try await apri(regno, "istmo", in: cartella, giorno: 1)
        return (regno, guado, istmo)
    }

    /// L'esito di un fronte concluso dall'inverno, scritto a mano: chi vi era torna com'era.
    private func interrotto(_ territorio: IdentificatoreDati, _ stato: StatoRegno, giornate: Int) throws -> EsitoCampagna {
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        let tornano = stato.forze.formazioni.filter { $0.fronte == territorio }.map {
            FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione)
        }
        let riserva = avversario.riservaSulFronte == territorio ? avversario.riservaPartita(per: territorio).formazioni : []
        return EsitoCampagna(fronte: territorio, anno: stato.anno, modo: .inverno, vincitore: nil, giornate: giornate,
                             battaglieVinte: 0, battagliePerse: 0, superstiti: .sciami(formazioni: tornano, prossimoNome: 0),
                             superstitiAvversari: .sciami(formazioni: avversario.forze(sul: territorio).formazioni, prossimoNome: 0),
                             conoscenza: .nessuna, riservaAvversaria: .sciami(formazioni: riserva, prossimoNome: 0))
    }

    // MARK: - §8.1: uno slot per fronte

    func test_progetto_8_1_ogni_fronte_ha_il_suo_slot_e_il_regno_ripreso_li_ritrova_com_erano() async throws {
        let cartella = try slot()
        let (regno, guado, _) = try await conDueFronti(cartella)
        for territorio in ["guado", "istmo"] {
            XCTAssertTrue(FileManager.default.fileExists(
                atPath: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: territorio))
                    .appendingPathComponent("giornale.jsonl").path), territorio)
        }
        XCTAssertEqual(SessioneRegno.cartella(delFronte: "guado"), "fronti/guado")
        XCTAssertFalse(FileManager.default.fileExists(
            atPath: cartella.appendingPathComponent(SessioneRegno.cartellaCampagnaFinoAllaBuild37).path),
                       "lo slot della sola campagna dell'anno non esiste più")
        // Sul guado è partita Lupo, sull'istmo Falco: ciascun fronte ha i suoi, e tiene da parte i nomi degli altri.
        var delGuado = await guado.stato
        XCTAssertEqual(delGuado.gruppiOrdinati.filter { $0.parte == .giocatore }.map(\.nome), ["lupo"])
        XCTAssertTrue((delGuado.nomiRiservati ?? []).contains("falco"))
        var stato = await regno.stato
        XCTAssertEqual(stato.frontiAperti.map(\.territorio), ["guado", "istmo"])
        XCTAssertEqual(stato.forze.nomi(sulFronte: "guado"), ["lupo"])
        XCTAssertEqual(stato.forze.nomi(sulFronte: "istmo"), ["falco"])
        // La riserva avversaria è accorsa al primo: il guado l'attende, l'istmo no (progetto d'insieme §5.2).
        XCTAssertFalse((delGuado.riservaAvversaria ?? []).isEmpty)
        // Un fronte che si apre più tardi comincia dalla giornata più avanzata che il regno ha raggiunto.
        for _ in 1...3 { try await guado.chiudiGiornata() }
        delGuado = await guado.stato
        XCTAssertEqual(delGuado.giorno, 4)
        let giorno = await regno.giornoDiApertura(giornate: ["guado": delGuado.giorno, "istmo": 1])
        XCTAssertEqual(giorno, 4)
        try await esegui(regno, .destina(unita: "corvo", alFronte: true))
        let pianura = try await apri(regno, "pianura_lunga", in: cartella, giorno: giorno)
        let dellaPianura = await pianura.stato
        XCTAssertEqual(dellaPianura.giorno, 4, "il calendario del fronte nuovo parte dalla giornata con cui si apre")
        XCTAssertEqual(dellaPianura.calendario?.giornoIniziale, 4)
        XCTAssertEqual(dellaPianura.data?.giornateOperative, valoriRegno.giornateOperative)
        // LA RIPRESA: il regno dal suo giornale, e ciascun fronte dal proprio, sono quelli lasciati.
        let improntaDelRegno = await regno.impronta()
        let ripreso = try await ripreso(cartella)
        let improntaRipresa = await ripreso.impronta()
        XCTAssertEqual(improntaRipresa, improntaDelRegno)
        stato = await ripreso.stato
        XCTAssertEqual(stato.frontiAperti.map(\.territorio), ["guado", "istmo", "pianura_lunga"])
        XCTAssertEqual(stato.frontiAperti.map(\.giornoDiApertura), [1, 1, 4])
        for (territorio, sessione) in [("guado", guado), ("pianura_lunga", pianura)] {
            let viva = await sessione.impronta()
            let dalGiornale = await try ripresa(delFronte: territorio, in: cartella).impronta()
            XCTAssertEqual(dalGiornale, viva, territorio)
        }
    }

    // MARK: - §4.3.1 e 01 §5.6.9.1: lo scarto fra i calendari

    func test_01_5_6_9_1_il_fronte_che_raggiunge_lo_scarto_si_blocca_e_il_limite_sta_nel_suo_giornale() async throws {
        let cartella = try slot()
        let (regno, guado, istmo) = try await conDueFronti(cartella)
        let scarto = try XCTUnwrap(valoriRegno.mondo).scartoMassimoFraIFronti
        /// Chi tiene i fronti: legge le giornate, chiede al regno i limiti, li impone.
        func imponi() async throws {
            let giornate = ["guado": await guado.stato.giorno, "istmo": await istmo.stato.giorno]
            let limiti = await regno.limitiDeiFronti(giornate: giornate)
            XCTAssertEqual(limiti, ["guado": giornate["istmo"]! + scarto, "istmo": giornate["guado"]! + scarto])
            try await guado.imponi(limite: limiti["guado"])
            try await istmo.imponi(limite: limiti["istmo"])
        }
        try await imponi()
        // L'istmo va avanti da solo, una giornata alla volta, finché è avanti di quattordici sul guado.
        for attesa in 2...(1 + scarto) {
            try await istmo.chiudiGiornata()
            let giorno = await istmo.stato.giorno
            XCTAssertEqual(giorno, attesa)
        }
        var bloccato = await istmo.stato
        XCTAssertEqual(bloccato.giorno, 1 + scarto)
        XCTAssertEqual(bloccato.limiteDelGiorno, 1 + scarto)
        XCTAssertTrue(bloccato.eBloccato, "il fronte che raggiunge il vantaggio massimo si blocca")
        // Bloccato: la giornata non si chiude, e nessun ordine vi si dà; e il rifiuto è dichiarato come tale.
        do { try await istmo.chiudiGiornata(); XCTFail("sul fronte bloccato la giornata non si chiude") }
        catch SessioneCampagna.ErroreSessione.fronteBloccato {}
        let falco = try XCTUnwrap(bloccato.gruppiOrdinati.first { $0.parte == .giocatore })
        let (esito, eventi) = try await istmo.esegui(.presidio(gruppo: falco.id), parte: .giocatore)
        XCTAssertEqual(esito.motivo, .fronteBloccato)
        XCTAssertTrue(eventi.isEmpty)
        // Il limite è una riga del giornale del fronte: rigiocarlo ritrova il fronte bloccato alla stessa giornata.
        XCTAssertEqual(try righe(cartella, fronte: "istmo").filter { $0.contains(#""limiteDelCalendario""#) }.count, 1)
        let improntaBloccata = await istmo.impronta()
        let dalGiornale = try ripresa(delFronte: "istmo", in: cartella)
        let improntaRipresa = await dalGiornale.impronta()
        XCTAssertEqual(improntaRipresa, improntaBloccata)
        let ripreso = await dalGiornale.stato
        XCTAssertTrue(ripreso.eBloccato)
        // Il guado, che è rimasto indietro, non è bloccato: c'è sempre un fronte su cui agire. Portato avanti
        // di una giornata, il limite dell'istmo sale, e l'istmo si sblocca.
        let rimasto = await regno.stato
        let motore = MotoreRegno(valori: valoriRegno, fronti: fronti)
        XCTAssertEqual(motore.fronteRimastoIndietro(rispetto: "istmo", stato: rimasto,
                                                    giornate: ["guado": 1, "istmo": 1 + scarto]), "guado")
        let delGuado = await guado.stato
        XCTAssertFalse(delGuado.eBloccato)
        try await guado.chiudiGiornata()
        try await imponi()
        bloccato = await istmo.stato
        XCTAssertEqual(bloccato.limiteDelGiorno, 2 + scarto)
        XCTAssertFalse(bloccato.eBloccato)
        try await istmo.chiudiGiornata()
        let avanti = await istmo.stato.giorno
        XCTAssertEqual(avanti, 2 + scarto)
        // L'istmo è avanzato, e il limite del guado è salito con lui: una riga. Imporre lo stesso limite non ne
        // scrive un'altra.
        try await imponi()
        let primaDelLimiteUguale = try righe(cartella, fronte: "guado").count
        try await imponi()
        XCTAssertEqual(try righe(cartella, fronte: "guado").count, primaDelLimiteUguale)
        // Concluso un fronte, l'altro non ha più limite.
        _ = try await regno.concludiCampagna(try interrotto("guado", await regno.stato, giornate: 2))
        let soli = await regno.limitiDeiFronti(giornate: ["istmo": avanti])
        XCTAssertEqual(soli, [:])
        try await istmo.imponi(limite: nil)
        let libero = await istmo.stato
        XCTAssertNil(libero.limiteDelGiorno)
    }

    // MARK: - 01 §5.6.5.2: le scorte e le derrate (incarico 40)

    /// Il regno le compra e le registra; il fronte già aperto le riceve con una riga del proprio giornale, una volta
    /// sola; il fronte che si apre dopo nasce con esse. Riaperti, regno e fronti sono quelli lasciati.
    func test_01_5_6_5_2_le_scorte_passano_dal_regno_ai_fronti_aperti_e_a_quelli_che_si_aprono() async throws {
        let cartella = try slot()
        let regno = try await nuovo(cartella)
        let motoreRegno = MotoreRegno(valori: valoriRegno, fronti: fronti)
        try await esegui(regno, .destina(unita: "falco", alFronte: false))
        let guado = try await apri(regno, "guado", in: cartella)
        let prima = await guado.stato.scorte
        XCTAssertNil(prima)
        let (esito, eventi) = try await regno.esegui(.compraScorte)
        XCTAssertNil(esito.motivo)
        let dopoLAcquisto = await regno.stato
        let giorni = try XCTUnwrap(motoreRegno.giorniDelleScorte(dopoLAcquisto))
        XCTAssertEqual(eventi.count, 1)
        let primaVolta = try await guado.imponi(scorte: giorni), secondaVolta = try await guado.imponi(scorte: giorni)
        XCTAssertTrue(primaVolta)
        XCTAssertFalse(secondaVolta, "le stesse scorte non scrivono un'altra riga")
        XCTAssertEqual(try righe(cartella, fronte: "guado").filter { $0.contains(#""scorteDallaPatria""#) }.count, 1)
        XCTAssertTrue(try XCTUnwrap(try righe(cartella).last).contains("compraScorte"))
        // Il fronte che si apre dopo le ha dalla nascita.
        try await esegui(regno, .destina(unita: "falco", alFronte: true))
        let istmo = try await apri(regno, "istmo", in: cartella)
        let dellIstmo = await istmo.stato
        XCTAssertEqual(dellIstmo.regole?.scorte, giorni)
        XCTAssertEqual(dellIstmo.scorte, giorni)
        // Riaperti dal giornale, sono gli stessi.
        for (territorio, viva) in [("guado", guado), ("istmo", istmo)] {
            let slotDelFronte = cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: territorio))
            for file in try FileManager.default.contentsOfDirectory(at: slotDelFronte, includingPropertiesForKeys: nil)
            where file.lastPathComponent.hasPrefix("istantanea-") { try FileManager.default.removeItem(at: file) }
            let riaperta = try SessioneCampagna(riprendi: slotDelFronte, valori: valori, valoriCampagna: valoriCampagna)
            let dalGiornale = await riaperta.impronta(), dalVivo = await viva.impronta()
            XCTAssertEqual(dalGiornale, dalVivo, territorio)
        }
    }

    // MARK: - §5.2: la chiamata dalla patria

    func test_progetto_5_2_la_chiamata_dalla_patria_passa_dal_fronte_al_regno_e_arriva_dopo_il_viaggio() async throws {
        let cartella = try slot()
        let regno = try await nuovo(cartella)
        try await esegui(regno, .destina(unita: "falco", alFronte: false))
        let istmo = try await apri(regno, "istmo", in: cartella)
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        // Chi è già sul fronte non si chiama, e non resta alcuna riga, né nel regno né sul fronte.
        let righeDelRegno = try righe(cartella).count, righeDelFronte = try righe(cartella, fronte: "istmo").count
        let rifiutata = try await regno.chiama("lupo", sul: "istmo", campagna: istmo)
        XCTAssertEqual(rifiutata.esito.motivo, .unitaNonInPatria)
        XCTAssertEqual(try righe(cartella).count, righeDelRegno)
        XCTAssertEqual(try righe(cartella, fronte: "istmo").count, righeDelFronte)
        // Due giornate dopo l'apertura il giocatore chiama Falco, che era tenuta in patria.
        try await istmo.chiudiGiornata()
        try await istmo.chiudiGiornata()
        let chiamata = try await regno.chiama("falco", sul: "istmo", campagna: istmo)
        XCTAssertNil(chiamata.esito.motivo)
        XCTAssertEqual(chiamata.eventi, [.unitaChiamata(unita: "falco", fronte: "istmo", giornateDiViaggio: viaggio)])
        var fronte = await istmo.stato
        let attesa = try XCTUnwrap((fronte.arriviInAttesa ?? []).first { $0.nome == "falco" })
        XCTAssertEqual(attesa.giorno, 3 + viaggio, "arriva dopo le giornate di viaggio, contate dalla giornata della chiamata")
        XCTAssertEqual(attesa.chiamato, true)
        XCTAssertEqual(attesa.diChi, .giocatore)
        var stato = await regno.stato
        XCTAssertEqual(stato.forze.formazione("falco")?.fronte, "istmo")
        // Prima il fronte, poi il regno: le due righe ci sono, ciascuna nel suo giornale.
        XCTAssertEqual(try righe(cartella, fronte: "istmo").filter { $0.contains(#""chiamataDallaPatria""#) }.count, 1)
        let ultima = try XCTUnwrap(try righe(cartella).last)
        XCTAssertTrue(ultima.contains(#""chiama":{"fronte":"istmo","unita":"falco"}"#), ultima)
        // Una seconda chiamata della stessa formazione è rifiutata: non è più in patria.
        let doppia = try await regno.chiama("falco", sul: "istmo", campagna: istmo)
        XCTAssertEqual(doppia.esito.motivo, .unitaNonInPatria)
        // Le giornate del viaggio passano, e Falco è al quartier generale, o nella casella libera più vicina.
        for _ in 1...viaggio { try await istmo.chiudiGiornata() }
        fronte = await istmo.stato
        XCTAssertEqual(fronte.giorno, 3 + viaggio)
        let arrivata = try XCTUnwrap(fronte.gruppiOrdinati.first { $0.parte == .giocatore && $0.nome == "falco" })
        // «Al quartier generale, o nella casella libera più vicina» (01 §5.2.1): nessuna casella più vicina è libera.
        let qg = fronte.mappa.quartierGeneraleGiocatore
        let distanza = fronte.griglia.distanza(arrivata.posizione, qg)
        for casella in fronte.griglia.tutteLeCaselle where fronte.griglia.distanza(casella, qg) < distanza {
            XCTAssertNotNil(fronte.occupante(di: casella), "la casella \(casella) è più vicina al quartier generale, ed è libera")
        }
        XCTAssertFalse((fronte.arriviInAttesa ?? []).contains { $0.nome == "falco" })
        XCTAssertTrue(fronte.registro.contains { if case .arrivoDallaPatria(let gruppo, _) = $0.fatto { return gruppo == "falco" } else { return false } })
        // La ripresa: il fronte dal suo giornale e il regno dal suo sono quelli lasciati.
        let improntaDelFronte = await istmo.impronta(), improntaDelRegno = await regno.impronta()
        let fronteRipreso = await try ripresa(delFronte: "istmo", in: cartella).impronta()
        let regnoRipreso = await try ripreso(cartella).impronta()
        XCTAssertEqual(fronteRipreso, improntaDelFronte)
        XCTAssertEqual(regnoRipreso, improntaDelRegno)
        // Concluso il fronte, Falco rientra, ed è ancora una formazione che il giocatore tiene in patria.
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: fronte.conclusaDallInvernoPerProva(), fronte: "istmo",
                                                           assetti: valoriRegno.assetti))
        _ = try await regno.concludiCampagna(esito)
        stato = await regno.stato
        XCTAssertNil(stato.forze.formazione("falco")?.fronte)
        XCTAssertEqual(stato.forze.formazione("falco")?.inPatria, true)
        XCTAssertEqual(stato.forze.formazione("falco")?.composizione, attesa.composizione)
    }

    func test_progetto_5_2_la_chiamata_rimasta_a_meta_si_completa_alla_ripresa() async throws {
        let cartella = try slot()
        let regno = try await nuovo(cartella)
        try await esegui(regno, .destina(unita: "falco", alFronte: false))
        let istmo = try await apri(regno, "istmo", in: cartella)
        // L'INTERRUZIONE fra i due passi: il fronte ha accolto la chiamata, il regno non l'ha registrata.
        var stato = await regno.stato
        let chiamata = try XCTUnwrap(PonteRegnoCampagna.chiamata(di: "falco", forze: stato.forze, giornoDelFronte: 1,
                                                                 valoriRegno: valoriRegno, sul: "istmo"))
        let accolta = try await istmo.accogli(chiamata)
        XCTAssertTrue(accolta)
        XCTAssertNil(stato.forze.formazione("falco")?.fronte, "il regno la crede ancora in patria")
        // Chi riprende lo vede e completa: mai una formazione che un fronte attende e il regno crede in patria.
        let completate = try await regno.completaLeChiamate(sul: "istmo", campagna: await istmo.stato)
        XCTAssertEqual(completate, 1)
        stato = await regno.stato
        XCTAssertEqual(stato.forze.formazione("falco")?.fronte, "istmo")
        let ancora = try await regno.completaLeChiamate(sul: "istmo", campagna: await istmo.stato)
        XCTAssertEqual(ancora, 0, "completare due volte non fa nulla")
        // Il fronte non accoglie due volte lo stesso nome.
        let doppia = try await istmo.accogli(chiamata)
        XCTAssertFalse(doppia)
    }

    // MARK: - §5.2: la riserva che torna, ed è chiamata all'altro fronte

    func test_progetto_5_2_la_riserva_richiamata_arriva_all_altro_fronte_dopo_il_viaggio() async throws {
        let cartella = try slot()
        let (regno, _, istmo) = try await conDueFronti(cartella)
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        var delFronte = await istmo.stato
        XCTAssertTrue((delFronte.riservaAvversaria ?? []).isEmpty, "all'apertura la riserva era sul guado")
        // Finché la riserva è sul guado, non c'è nulla da consegnare all'istmo.
        let prematura = try await regno.consegnaLaRiserva(sul: "istmo", campagna: istmo)
        XCTAssertFalse(prematura)
        // L'istmo avanza di tre giornate; poi il guado si conclude, e il governo richiama la riserva all'istmo.
        for _ in 1...3 { try await istmo.chiudiGiornata() }
        let eventi = try await regno.concludiCampagna(try interrotto("guado", await regno.stato, giornate: 3))
        XCTAssertTrue(eventi.contains(.riservaAvversariaChiamata(territorio: "istmo")))
        let consegnata = try await regno.consegnaLaRiserva(sul: "istmo", campagna: istmo)
        XCTAssertTrue(consegnata)
        delFronte = await istmo.stato
        let attesa = try XCTUnwrap((delFronte.arriviInAttesa ?? []).first { $0.diChi == .avversario && $0.chiamato == true })
        XCTAssertEqual(attesa.giorno, 4 + viaggio)
        XCTAssertEqual(delFronte.riservaAvversaria, [attesa.nome], "il fronte sa che chi arriva è la riserva: tornerà riserva")
        let stato = await regno.stato
        let richiamata = try XCTUnwrap(stato.regnoAvversario).riservaPartita(per: "istmo").consistenzaInArmi.misura
        XCTAssertEqual(attesa.composizione.reduce(0) { $0 + $1.atomi }, richiamata)
        // Consegnarla due volte non la raddoppia: chi riprende dopo un'interruzione può richiamarla senza danno.
        let doppia = try await regno.consegnaLaRiserva(sul: "istmo", campagna: istmo)
        XCTAssertFalse(doppia)
        XCTAssertEqual(try righe(cartella, fronte: "istmo").filter { $0.contains(#""chiamataDallaPatria""#) }.count, 1)
        // E arriva: dopo le giornate di viaggio l'avversario ha sul fronte un gruppo armato in più.
        let prima = delFronte.gruppi(di: .avversario).filter { $0.categoria.eArmata }.count
        for _ in 1...viaggio { try await istmo.chiudiGiornata() }
        delFronte = await istmo.stato
        XCTAssertGreaterThanOrEqual(delFronte.giorno, 4 + viaggio)
        if delFronte.conclusione == nil {
            XCTAssertGreaterThan(delFronte.gruppi(di: .avversario).filter { $0.categoria.eArmata }.count
                                 + (delFronte.registro.contains { if case .battagliaConclusa = $0.fatto { return true } else { return false } } ? 1 : 0),
                                 prima - 1)
            XCTAssertFalse((delFronte.arriviInAttesa ?? []).contains { $0.nome == attesa.nome })
        }
        let viva = await istmo.impronta()
        let dalGiornale = await try ripresa(delFronte: "istmo", in: cartella).impronta()
        XCTAssertEqual(dalGiornale, viva)
    }

    // MARK: - §5.2, §4.4.2: il fronte che l'avversario apre

    func test_progetto_5_2_il_fronte_aperto_dall_avversario_nasce_vuoto_e_si_difende_chiamando() async throws {
        let cartella = try slot()
        let regno = try await nuovo(cartella)
        // Il primo anno: il giocatore prende il guado; il presidio e la riserva sopravvivono, e sono la riserva.
        try await esegui(regno, .apriCampagna(fronte: "guado"))
        var stato = await regno.stato
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        let tornano = stato.forze.formazioni.filter { $0.fronte == "guado" }.map {
            FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione)
        }
        _ = try await regno.concludiCampagna(EsitoCampagna(
            fronte: "guado", anno: 1, modo: .presa, vincitore: .giocatore, giornate: 20, battaglieVinte: 1, battagliePerse: 0,
            superstiti: .sciami(formazioni: tornano, prossimoNome: 0),
            superstitiAvversari: .sciami(formazioni: avversario.forze(sul: "guado").formazioni, prossimoNome: 0),
            conoscenza: .nessuna,
            riservaAvversaria: .sciami(formazioni: avversario.riservaPartita(per: "guado").formazioni, prossimoNome: 0)))
        try await esegui(regno, .attendiInverno)
        var eventi: [EventoRegno] = []
        for _ in 1...MomentoDellAnno.stazioniInvernali { eventi = try await esegui(regno, .prosegui) }
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        XCTAssertTrue(eventi.contains(.fronteApertoDallAvversario(territorio: "guado", giornateDiViaggio: viaggio, diChiSiChiama: viaggio)),
                      "con la primavera il governo avversario contrattacca il territorio perduto")
        stato = await regno.stato
        XCTAssertEqual(stato.territoriPresi, ["guado"])
        XCTAssertEqual(stato.frontiAperti.map(\.attaccante), [.avversario])
        // Lo slot non c'è: nessuno ha aperto il fronte dall'interfaccia. Nasce da ciò che il regno sa.
        XCTAssertFalse(FileManager.default.fileExists(
            atPath: cartella.appendingPathComponent(SessioneRegno.cartella(delFronte: "guado")).path))
        let nato = try await regno.nasceIlFronte("guado", scenarioDelFronte: try XCTUnwrap(fronti["guado"]), valori: valori,
                                                 valoriCampagna: valoriCampagna, versioneTesti: "0.1.1",
                                                 cartellaDelRegno: cartella, seme: 3, identificatore: "contrattacco")
        let guado = try XCTUnwrap(nato)
        var fronte = await guado.stato
        XCTAssertEqual(fronte.attaccante, .avversario)
        XCTAssertEqual(fronte.regole?.ufficiale, "karsa", "lo comanda l'ufficiale della riserva")
        XCTAssertTrue(fronte.gruppi.isEmpty, "all'inizio non c'è nessuno: l'esercito avversario è in marcia, e il giocatore non tiene presidi")
        let inMarcia = (fronte.arriviInAttesa ?? []).filter { $0.diChi == .avversario }
        XCTAssertFalse(inMarcia.isEmpty)
        XCTAssertTrue(inMarcia.allSatisfy { $0.giorno == 1 + viaggio }, "paga le giornate di viaggio, come ogni riserva che accorre")
        XCTAssertEqual(Set(fronte.riservaAvversaria ?? []), Set(inMarcia.map(\.nome)))
        let cheAttacca = try XCTUnwrap(stato.regnoAvversario).riservaPartita(per: "guado").consistenzaInArmi.misura
        XCTAssertEqual(inMarcia.reduce(0) { $0 + $1.composizione.reduce(0) { $0 + $1.atomi } }, cheAttacca)
        // Il giocatore chiama Lupo alla prima giornata: arriva insieme all'avversario.
        let chiamata = try await regno.chiama("lupo", sul: "guado", campagna: guado)
        XCTAssertNil(chiamata.esito.motivo)
        // Sul fronte vuoto la giornata si chiude col comando, una alla volta, finché qualcuno arriva.
        for attesa in 2...(1 + viaggio) {
            try await guado.chiudiGiornata()
            let giorno = await guado.stato.giorno
            XCTAssertEqual(giorno, attesa, "una giornata per chiusura: fra una e l'altra si possono chiamare altre formazioni")
        }
        fronte = await guado.stato
        XCTAssertEqual(fronte.gruppiOrdinati.filter { $0.parte == .giocatore }.map(\.nome), ["lupo"])
        XCTAssertFalse(fronte.gruppi(di: .avversario).isEmpty, "l'esercito avversario è arrivato")
        XCTAssertNil(fronte.conclusione)
        // La guardia del campo: se l'esercito ha più di una formazione, la minore tiene il suo quartier generale.
        let armati = fronte.gruppi(di: .avversario).filter { $0.categoria.eArmata }
        if armati.count >= 2 {
            XCTAssertTrue(armati.contains { $0.posizione == fronte.mappa.quartierGeneraleAvversario })
        }
        // Il fronte ripreso dal suo giornale è quello lasciato; e uno slot perduto rinasce da ciò che il regno sa,
        // con chi vi era stato chiamato fra chi vi è.
        let viva = await guado.impronta()
        let dalGiornale = await try ripresa(delFronte: "guado", in: cartella).impronta()
        XCTAssertEqual(dalGiornale, viva)
    }

    // MARK: - §5.5: la difficoltà attraverso la Sessione

    func test_progetto_5_5_il_livello_sta_nella_fondazione_e_il_cambio_d_inverno_e_una_riga_del_giornale() async throws {
        let cartella = try slot()
        let regno = try await nuovo(cartella, difficolta: "difficile")
        var stato = await regno.stato
        XCTAssertEqual(stato.difficolta, "difficile")
        XCTAssertTrue(try righe(cartella)[0].contains(#""difficolta":"difficile""#))
        // Un livello che i valori non dichiarano non fa nascere il regno, e non lascia uno slot.
        let altra = try slot()
        do { _ = try await nuovo(altra, difficolta: "impossibile"); XCTFail("il livello non esiste") }
        catch let errore as MotoreRegno.ErroreDiNascita { XCTAssertEqual(errore, .livelloIgnoto("impossibile")) }
        XCTAssertFalse(FileManager.default.fileExists(atPath: altra.path))
        // Fuori dall'inverno non si cambia; d'inverno sì, ed è una riga.
        let (rifiuto, _) = try await regno.esegui(.scegliDifficolta(livello: "facile"))
        XCTAssertEqual(rifiuto.motivo, .nonEInverno)
        try await esegui(regno, .attendiInverno)
        let eventi = try await esegui(regno, .scegliDifficolta(livello: "facile"))
        XCTAssertEqual(eventi, [.difficoltaScelta(livello: "facile")])
        XCTAssertTrue(try righe(cartella).contains { $0.contains(#""scegliDifficolta":{"livello":"facile"}"#) })
        stato = await regno.stato
        XCTAssertEqual(stato.difficolta, "facile")
        let improntaViva = await regno.impronta()
        let ripresa = await try ripreso(cartella).impronta()
        XCTAssertEqual(ripresa, improntaViva)
    }
}

private extension StatoCampagna {
    /// Lo stesso stato, concluso dall'inverno alla giornata in corso: ciò che serve a ricavarne l'esito senza
    /// giocare l'anno intero.
    func conclusaDallInvernoPerProva() -> StatoCampagna {
        var conclusa = self
        conclusa.conclusione = ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: giorno)
        return conclusa
    }
}
