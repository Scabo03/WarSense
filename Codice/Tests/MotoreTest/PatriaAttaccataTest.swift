import XCTest
import Motore
import Dati
import Contenuti

/// L'ATTACCO ALLA PATRIA (progetto d'insieme §5.2; incarico 43; RDA-261; chiude S40g). Un governo avversario può marciare sulla
/// patria del giocatore. Chi la difende è già a casa; se cade, con l'inverno passa all'avversario il territorio preso per ultimo,
/// e la rendita della patria resta (01 §5.5.1.6, decisione del titolare).
final class PatriaAttaccataTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    @discardableResult
    private func avanti(_ comando: ComandoRegno, _ stato: inout StatoRegno, riga: UInt = #line) -> [EventoRegno] {
        XCTAssertNil(motore.valida(comando, stato: stato).motivo, "\(comando)", line: riga)
        let (nuovo, eventi, _) = motore.applicaConIlGoverno(comando, stato: stato)
        stato = nuovo
        return eventi
    }

    /// Un inverno intero: gli eventi della primavera.
    private func unInverno(_ stato: inout StatoRegno) -> [EventoRegno] {
        avanti(.attendiInverno, &stato)
        var eventi: [EventoRegno] = []
        for _ in 1...MomentoDellAnno.stazioniInvernali { eventi = avanti(.prosegui, &stato) }
        return eventi
    }

    /// Il regno alla primavera in cui il primo regno marcia sulla patria: nessuno gli ha mai preso nulla.
    private func attaccata() throws -> (StatoRegno, [EventoRegno]) {
        var stato = try motore.statoIniziale(), eventi: [EventoRegno] = []
        while stato.anno < (valoriRegno.patria?.dallAnno ?? 0) {
            XCTAssertTrue(stato.frontiAperti.isEmpty, "anno \(stato.anno): prima dell'anno dei valori nessuno vi marcia")
            eventi = unInverno(&stato)
        }
        return (stato, eventi)
    }

    private func esito(_ stato: StatoRegno, modo: ConclusioneCampagna.Modo, vince: Parte?) -> EsitoCampagna {
        EsitoCampagna(fronte: "patria", anno: stato.anno, modo: modo, vincitore: vince, giornate: 20, battaglieVinte: 0, battagliePerse: 0,
                      superstiti: .vuote, superstitiAvversari: .vuote, conoscenza: .nessuna,
                      riservaAvversaria: stato.regnoAvversario!.riservaPartita(per: "patria"))
    }

    func test_chi_non_attacca_mai_si_vede_arrivare_l_avversario_in_casa() throws {
        let (stato, eventi) = try attaccata()
        let aperto = try XCTUnwrap(stato.frontiAperti.first)
        XCTAssertEqual(aperto.territorio, "patria")
        XCTAssertEqual(aperto.attaccante, .avversario)
        XCTAssertTrue(eventi.contains(.fronteApertoDallAvversario(territorio: "patria", giornateDiViaggio: 5, diChiSiChiama: 1)))
        XCTAssertEqual(MotoreRegno.ufficiale(del: "patria", regno: stato, valori: valoriRegno), "karsa", "lo comanda l'ufficiale della riserva")
        // Il giocatore non la può attaccare né fortificare: non è un territorio.
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "patria"), stato: stato).motivo, .fronteIgnoto)
        XCTAssertFalse(motore.mondo(stato).contains { $0.identificatore == "patria" })
        XCTAssertFalse(motore.costruibili(.fortezza, da: .giocatore, stato: stato).contains("patria"))
    }

    func test_il_primo_regno_vi_marcia_soltanto_se_non_ha_perduto_nulla_e_dall_edizione_terza() throws {
        var (stato, _) = try attaccata()
        stato.frontiDellAnno = []
        stato.regnoAvversario?.riservaSulFronte = nil
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), "patria")
        var conUno = stato; conUno.territoriPresi = ["istmo"]
        XCTAssertEqual(motore.bersaglioDelGoverno(conUno), "istmo", "prima ciò che ha perduto")
        var diPrima = stato; diPrima.edizione = 2
        XCTAssertNil(motore.bersaglioDelGoverno(diPrima), "un regno nato prima lo rigiocherebbe diverso")
        // Senza di che attaccare non parte: la riserva sotto la soglia, o una formazione sola di un solo reparto.
        var senza = stato
        senza.regnoAvversario?.regno.forze = stato.regnoAvversario!.regno.forze.scelte(Set(stato.regnoAvversario!.presidi.keys))
        XCTAssertNil(motore.contrattacco(senza))
    }

    /// Moldar attacca i confini; se hanno tutti una fortezza e la sua dottrina nominasse la patria, andrebbe lì, che non ne ha.
    /// Il regno lontano la nomina per prima.
    func test_chi_ha_la_patria_nella_dottrina_vi_marcia_perche_non_si_fortifica() throws {
        var stato = try motore.statoIniziale()
        stato.territoriPresi = valoriRegno.fronti.map(\.identificatore) + valoriRegno.altriRegni[0].fronti.map(\.identificatore)
        stato.regniVinti = 2
        stato.regnoAvversario?.identificatore = "vereth"
        stato.opere = [OperaCostruita(opera: .fortezza, territorio: "citta_alta")]
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), "patria")
        stato.edizione = 2
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), "valico")
    }

    /// Lo scenario: la mappa della patria, l'esercito che arriva dopo il viaggio, chi si chiama il giorno dopo, e nessun richiamo.
    func test_lo_scenario_della_patria() throws {
        let (stato, _) = try attaccata()
        let base = MotoreRegno.base(del: try XCTUnwrap(valoriRegno.fronte("patria")))
        let scenario = try PonteRegnoCampagna.scenario(delFronte: base, fronte: "patria", regno: stato, valoriRegno: valoriRegno, valori: valoriCampagna)
        XCTAssertEqual(scenario.mappa, "fronte_patria")
        XCTAssertEqual(scenario.regole?.inPatria, true)
        XCTAssertEqual(scenario.regole?.attaccante, .avversario)
        XCTAssertEqual(Set((scenario.arriviAvversari).map(\.giorno)), [6])
        XCTAssertEqual(scenario.arriviAvversari.count, 2, "chi attacca, e chi resta a guardia del campo")
        XCTAssertTrue(scenario.fortezze.isEmpty)
        let chiamata = try XCTUnwrap(PonteRegnoCampagna.chiamata(di: "falco", forze: stato.forze, giornoDelFronte: 3, valoriRegno: valoriRegno, sul: "patria"))
        XCTAssertEqual(chiamata.giorno, 4)
        XCTAssertEqual(valoriRegno.giornateDiChiSiChiama(su: "patria", con: ["stazioni_e_staffette"]), 1, "le staffette non tolgono nulla a chi è a casa")
        XCTAssertEqual(valoriRegno.giornateDiChiSiChiama(su: "guado", con: ["stazioni_e_staffette"]), 3)
        let campagna = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let regole = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
        XCTAssertEqual(regole.impedimentoDelRichiamo(campagna), .inPatria)
        XCTAssertNotEqual(regole.impedimentoDelRichiamo(campagna, di: .avversario), .inPatria, "l'avversario sì: torna a casa sua")
    }

    /// Un esercito riunito in una formazione sola marcia lo stesso, e lascia al campo il suo reparto minore.
    func test_un_esercito_solo_lascia_la_guardia_al_campo() throws {
        var (stato, _) = try attaccata()
        let suoi = stato.regnoAvversario!.riservaPartita(per: "patria").formazioni
        let sola = try XCTUnwrap(suoi.max { $0.atomiTotali < $1.atomiTotali })
        XCTAssertGreaterThanOrEqual(sola.composizione.count, 2)
        stato.regnoAvversario?.riservaPartita = [sola.nome]
        let base = MotoreRegno.base(del: try XCTUnwrap(valoriRegno.fronte("patria")))
        let arrivi = try PonteRegnoCampagna.scenario(delFronte: base, fronte: "patria", regno: stato, valoriRegno: valoriRegno, valori: valoriCampagna).arriviAvversari
        XCTAssertEqual(arrivi.count, 2)
        XCTAssertEqual(Set(arrivi.map(\.nome)).count, 2)
        XCTAssertEqual(arrivi.reduce(0) { $0 + $1.composizione.reduce(0) { $0 + $1.atomi } }, sola.atomiTotali, "nessuno in più, nessuno in meno")
        XCTAssertEqual(try XCTUnwrap(arrivi.dropFirst().first).composizione.map(\.atomi), [try XCTUnwrap(sola.composizione.map(\.atomi).min())])
        // Altrove la stessa formazione sola non contrattacca: la regola di prima non è cambiata.
        var altrove = stato
        altrove.frontiDellAnno = []; altrove.regnoAvversario?.riservaSulFronte = nil; altrove.regnoAvversario?.riservaPartita = nil
        altrove.regnoAvversario?.regno.forze = stato.regnoAvversario!.regno.forze.scelte([sola.nome])
        altrove.regnoAvversario?.presidi = [:]
        XCTAssertEqual(motore.contrattacco(altrove), "patria")
        altrove.territoriPresi = ["guado"]
        XCTAssertNil(motore.contrattacco(altrove))
    }

    func test_perduta_la_patria_passa_il_territorio_preso_per_ultimo_e_la_rendita_resta() throws {
        var (stato, _) = try attaccata()
        stato.territoriPresi = ["istmo", "guado"]
        let riserva = stato.regnoAvversario!.riserva.consistenzaInArmi.misura
        _ = motore.applicaEsito(esito(stato, modo: .presa, vince: .avversario), in: &stato)
        XCTAssertTrue(stato.regnoAvversario!.unita(sul: "patria").isEmpty, "non si presidia")
        XCTAssertEqual(stato.regnoAvversario!.riserva.consistenzaInArmi.misura, riserva, "chi l'ha presa torna riserva")
        XCTAssertNil(stato.frontiDellAnno[0].territorioPassaA)
        XCTAssertTrue(stato.frontiDellAnno[0].laPatriaECaduta)
        let eventi = avanti(.attendiInverno, &stato)
        XCTAssertEqual(stato.territoriPresi, ["istmo"])
        XCTAssertTrue(eventi.contains(.territoriCambiati(presi: [], perduti: ["guado"], regnoVinto: false)))
        XCTAssertEqual(stato.entrataDellAnno, Riserve(valoriRegno.renditaAnnua) + Riserve(valoriRegno.fronte("istmo")?.rendita ?? [:]))
    }

    func test_chi_non_ha_territori_non_perde_che_gli_uomini() throws {
        var (stato, _) = try attaccata()
        _ = motore.applicaEsito(esito(stato, modo: .presa, vince: .avversario), in: &stato)
        let eventi = avanti(.attendiInverno, &stato)
        XCTAssertFalse(eventi.contains { if case .territoriCambiati = $0 { return true } else { return false } })
        XCTAssertEqual(stato.entrataDellAnno, Riserve(valoriRegno.renditaAnnua), "la rendita arriva comunque sia andata (01 §5.5.1.6)")
    }

    func test_difesa_o_interrotta_dall_inverno_non_cambia_nulla() throws {
        for (modo, vince) in [(ConclusioneCampagna.Modo.richiamo, Parte?.some(.giocatore)), (.annientamento, .giocatore), (.inverno, nil)] {
            var (stato, _) = try attaccata()
            stato.territoriPresi = ["guado"]
            _ = motore.applicaEsito(esito(stato, modo: modo, vince: vince), in: &stato)
            XCTAssertFalse(stato.frontiDellAnno[0].laPatriaECaduta)
            avanti(.attendiInverno, &stato)
            XCTAssertEqual(stato.territoriPresi, ["guado"], "\(modo)")
        }
    }
}
