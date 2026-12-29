import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// L'INVERNO DELL'AVVERSARIO ATTRAVERSO LA SESSIONE (incarico 33): gli ordini del governo avversario stanno
/// nel giornale del regno, uno per riga, come i comandi del giocatore; rigiocare il giornale riproduce lo
/// stesso regno senza ricalcolarli; l'annullamento delle spese del giocatore non li tocca; la campagna che
/// il regno apre si trova davanti il presidio del regno avversario.
final class SessioneRegnoTerzaTappaTest: XCTestCase {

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
        // Le basi dei fronti del gioco: la mappa di ciascun fronte (incarico 36).
        fronti = MotoreRegno.basiDeiFronti(di: valoriRegno)
    }

    private func slot() throws -> URL {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("regno-33-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        return cartella
    }

    private func nuova(_ cartella: URL) async throws -> SessioneRegno {
        try await SessioneRegno(nuovo: valoriRegno, fronti: fronti, versioneValori: valori.versioneEffettiva,
                                versioneTesti: "0.1.1", cartella: cartella, seme: 7, identificatore: "prova-33")
    }

    private func ripresa(_ cartella: URL) async throws -> SessioneRegno {
        try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: fronti,
                                versioneValori: valori.versioneEffettiva,
                                versioniCompatibili: valori.versioniCompatibili)
    }

    private func righe(_ cartella: URL) throws -> [String] {
        try String(contentsOf: cartella.appendingPathComponent(SessioneRegno.nomeGiornale), encoding: .utf8)
            .split(separator: "\n").map(String.init)
    }

    func test_A_5_3_gli_ordini_del_governo_stanno_nel_giornale_e_il_regno_si_riprende_identico() async throws {
        let cartella = try slot()
        let sessione = try await nuova(cartella)
        var stato = await sessione.stato
        XCTAssertNotNil(stato.regnoAvversario, "il regno nasce col suo avversario")
        XCTAssertEqual(try righe(cartella).count, 1, "la sola fondazione")
        // L'inverno: dopo il comando del giocatore, gli ordini del governo, uno per riga.
        let (_, eventi) = try await sessione.esegui(.attendiInverno)
        XCTAssertTrue(eventi.contains { if case .notizieArrivate(let arrivo, _) = $0 { return arrivo == 1 } else { return false } })
        var giornale = try righe(cartella)
        XCTAssertTrue(giornale[1].contains(#""comandoRegno":{"comando":{"attendiInverno""#), giornale[1])
        let delGoverno = giornale.dropFirst(2)
        // Col mantenimento a una moneta per atomo (incarico 37) al governo resta di che pagare una leva.
        XCTAssertEqual(delGoverno.count, 1)
        XCTAssertTrue(delGoverno.allSatisfy { $0.contains(#""ordineDelGoverno""#) })
        XCTAssertTrue(giornale[2].contains(#""voce":"leva_fanteria_leggera""#), giornale[2])
        stato = await sessione.stato
        XCTAssertEqual(stato.regnoAvversario?.regno.lavori.count, 1)
        XCTAssertTrue(stato.lavori.isEmpty, "gli ordini del governo non sono lavori del giocatore")
        // Il giocatore ordina, annulla e azzera: le righe del governo restano dove sono.
        _ = try await sessione.esegui(.ordina(voce: "leva_fanteria_leggera", bersaglio: nil))
        _ = try await sessione.esegui(.ordina(voce: "leva_fanteria_pesante", bersaglio: nil))
        let ritirabili = await sessione.speseRitirabili
        XCTAssertEqual(ritirabili, 2, "si ritirano le sole spese del giocatore")
        try await sessione.annullaSpesa()
        let azzerate = try await sessione.azzeraSpese()
        XCTAssertEqual(azzerate, 1)
        giornale = try righe(cartella)
        XCTAssertEqual(giornale.count, 3, "la fondazione, l'inverno e l'ordine del governo")
        XCTAssertEqual(giornale.filter { $0.contains(#""ordineDelGoverno""#) }.count, 1)
        stato = await sessione.stato
        XCTAssertEqual(stato.regnoAvversario?.regno.lavori.count, 1, "l'annullamento non tocca ciò che il governo ha ordinato")
        do { try await sessione.annullaSpesa(); XCTFail("non c'è più nulla da ritirare") }
        catch let errore as SessioneRegno.ErroreSessione { XCTAssertEqual(errore, .nienteDaRitirare) }
        // Fino alla primavera, e un secondo inverno.
        for _ in 1...4 { _ = try await sessione.esegui(.prosegui) }
        _ = try await sessione.esegui(.attendiInverno)
        _ = try await sessione.esegui(.prosegui)
        let improntaViva = await sessione.impronta()
        stato = await sessione.stato
        XCTAssertEqual(stato.anno, 2)
        XCTAssertEqual(stato.notizie.map(\.arrivo), [2, 2, 2, 2, 2, 2], "una per territorio — sono cinque —, e la riserva")
        // Ripresa dal giornale: lo stesso stato, impronta per impronta.
        let ripresa = try await ripresa(cartella)
        let improntaRipresa = await ripresa.impronta()
        XCTAssertEqual(improntaRipresa, improntaViva, "rigiocare il giornale riproduce il regno e il suo avversario")
        let riletto = await ripresa.stato
        XCTAssertEqual(riletto.notizie, stato.notizie)
        XCTAssertEqual(riletto.regnoAvversario?.presidi, stato.regnoAvversario?.presidi)
    }

    /// Gli ordini del governo si RIGIOCANO come sono scritti: un giornale in cui un ordine non è più
    /// valido — una voce che il regno avversario non può pagare — è corrotto, e lo si dichiara.
    func test_05_6_3_un_ordine_del_governo_non_valido_nel_giornale_e_dichiarato() async throws {
        let cartella = try slot()
        let sessione = try await nuova(cartella)
        _ = try await sessione.esegui(.attendiInverno)
        let file = cartella.appendingPathComponent(SessioneRegno.nomeGiornale)
        var giornale = try righe(cartella)
        XCTAssertEqual(giornale.count, 3)
        // Si aggiungono a mano venti leve di cavalleria: il regno avversario non ha di che pagarle.
        let ultima = giornale.count
        for indice in 0..<20 {
            giornale.append(#"{"numero":\#(ultima + indice),"voce":{"ordineDelGoverno":{"ordine":{"voce":"leva_cavalleria_manovrata"}}}}"#)
        }
        try (giornale.joined(separator: "\n") + "\n").write(to: file, atomically: true, encoding: .utf8)
        do {
            _ = try await ripresa(cartella)
            XCTFail("un ordine che il governo non poteva dare non si applica")
        } catch let errore as SessioneRegno.ErroreSessione {
            guard case .giornaleCorrotto = errore else { return XCTFail("\(errore)") }
        }
    }

    /// LA CAMPAGNA CHE IL REGNO APRE SI TROVA DAVANTI IL PRESIDIO DEL REGNO AVVERSARIO (RDA-163), e dalla
    /// seconda edizione delle regole (progetto d'insieme §5.2, §5.4; incarico 37) l'ufficiale di quel fronte e
    /// la riserva che il governo avversario vi chiama: dopo un inverno le reclute sono andate alla riserva, e
    /// arrivano con lei dopo le giornate di viaggio.
    func test_RDA_163_la_campagna_aperta_dal_regno_trova_il_presidio_del_regno_avversario() async throws {
        let cartella = try slot()
        let sessione = try await nuova(cartella)
        _ = try await sessione.esegui(.attendiInverno)
        for _ in 1...4 { _ = try await sessione.esegui(.prosegui) }
        let stato = await sessione.stato
        XCTAssertEqual(stato.anno, 2)
        let presidio = try XCTUnwrap(stato.regnoAvversario).forze(sul: "guado")
        let aperta = try await sessione.apriCampagna(
            fronte: "guado", scenarioDelFronte: try XCTUnwrap(fronti["guado"]), valori: valori,
            valoriCampagna: valoriCampagna, versioneTesti: "0.1.1", cartellaDelRegno: cartella, seme: 9,
            identificatore: "campagna-33")
        XCTAssertTrue(aperta.esito.eValido)
        let campagna = try XCTUnwrap(aperta.campagna)
        let sulFronte = await campagna.stato
        let avversari = sulFronte.gruppiOrdinati.filter { $0.parte == .avversario }
        XCTAssertEqual(avversari.filter { $0.categoria.eArmata }.count, 1, "dalla prima giornata, il presidio")
        XCTAssertEqual(avversari.reduce(0) { $0 + $1.atomiTotali },
                       presidio.sulFronteInPrimavera.reduce(0) { $0 + $1.atomiTotali })
        XCTAssertEqual(sulFronte.regole?.edizione, RegoleDiCampagna.edizioneCorrente)
        XCTAssertEqual(sulFronte.regole?.ufficiale, "ardan", "l'ufficiale che i valori danno al fronte del guado")
        let inArrivo = (sulFronte.arriviInAttesa ?? []).filter { $0.diChi == .avversario }
        XCTAssertEqual(inArrivo.count, 1, "la riserva, chiamata all'apertura")
        XCTAssertEqual(inArrivo.first?.giorno, 6, "cinque giornate di viaggio")
        let riserva = try XCTUnwrap(stato.regnoAvversario).riserva
        XCTAssertGreaterThan(riserva.consistenzaInArmi.misura, 36, "con le reclute dell'inverno")
        XCTAssertEqual(inArrivo.first?.composizione.reduce(0) { $0 + $1.atomi }, riserva.consistenzaInArmi.misura)
        let dopo = await sessione.stato
        XCTAssertEqual(dopo.regnoAvversario?.regno.campagna, .aperta(fronte: "guado"))
    }
}
