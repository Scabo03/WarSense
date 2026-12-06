import XCTest
@testable import Verifica
import Motore
import Dati
import Contenuti

/// La quarta condotta del giocatore al banco, l'ingenua, e la misura di chi ha cercato una battaglia (incarico
/// 35). La condotta ha tre regole — marcia dritta verso il quartier generale avversario, si ferma quando le
/// provviste finiscono, combatte soltanto quando lo raggiunge o quando viene raggiunta — e ciascuna ha qui la
/// prova che la rifiuta se manca. La misura si prova sugli eventi veri del Motore, nei tre casi.
final class CondottaIngenuaTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!
    var misura: MisuraFrequenzaBattaglie!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
        misura = MisuraFrequenzaBattaglie(motore: motore, valoriCampagna: valoriCampagna)
    }

    // MARK: - Attrezzi

    /// Sul guado il quartier generale del giocatore è in riga 4, casella 2, quello avversario in riga 1.
    private let suo = Cella(riga: 1, colonna: 2)

    private func armato(_ riga: Int, _ colonna: Int, _ atomi: Int = 6) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    private func crea(_ giocatore: [ScenarioCampagna.GruppoIniziale],
                      _ avversario: [ScenarioCampagna.GruppoIniziale]) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func vista(_ stato: StatoCampagna) -> VistaCampagna {
        VistaCampagna(motore: motore, stato: stato, parte: .giocatore)
    }

    /// L'ordine dell'ingenua per il prossimo gruppo in attesa, con un seme dato.
    private func ordine(_ stato: StatoCampagna, seme: UInt64) -> ComandoCampagna? {
        var generatore = MisuraFrequenzaBattaglie.Generatore(stato: seme)
        return misura.condottaIngenua(stato: stato, vista: vista(stato), generatore: &generatore)
    }

    /// Un seme col quale il primo gruppo che avanzerebbe avanza davvero (tre giorni su quattro).
    private var semeCheAvanza: UInt64 {
        (0..<64).first { seme in
            var generatore = MisuraFrequenzaBattaglie.Generatore(stato: UInt64(seme))
            return generatore.prossimo() % 4 != 0
        }.map(UInt64.init) ?? 0
    }

    private func meta(_ comando: ComandoCampagna?) -> Cella? {
        if case .marcia(_, let a, _)? = comando { return a }
        return nil
    }

    // MARK: - Marcia dritta verso il quartier generale avversario

    func test_incarico_35_l_ingenua_marcia_dritta_verso_il_quartier_generale_avversario() throws {
        // Da riga 4, casella 3: la casella che più avvicina è quella a nord, non quella di lato.
        var stato = try crea([armato(4, 3)], [armato(1, 2)])
        var gruppo = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        XCTAssertEqual(meta(misura.marciaIngenua(di: gruppo, stato: stato, vista: vista(stato))),
                       Cella(riga: 3, colonna: 3))
        XCTAssertEqual(meta(ordine(stato, seme: semeCheAvanza)), Cella(riga: 3, colonna: 3))
        // Accanto al quartier generale avversario, che vede difeso da una formazione armata: vi entra.
        stato = try crea([armato(1, 3)], [armato(1, 2)])
        gruppo = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        XCTAssertTrue(vista(stato).vociDiCasella(suo).contains(.occupanteAvversario(.gruppoArmato)),
                      "la prova vale se il giocatore vede il presidio")
        XCTAssertEqual(meta(misura.marciaIngenua(di: gruppo, stato: stato, vista: vista(stato))), suo)
        // Sul quartier generale avversario non marcia più.
        stato = try crea([armato(1, 2)], [armato(2, 4)])
        gruppo = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        XCTAssertNil(misura.marciaIngenua(di: gruppo, stato: stato, vista: vista(stato)))
    }

    // MARK: - Combatte soltanto quando lo raggiunge o quando viene raggiunta

    func test_incarico_35_l_ingenua_non_entra_dove_vede_una_formazione_armata_che_non_e_sul_quartier_generale() throws {
        // La formazione armata avversaria sta sulla via dritta, in riga 2, casella 2, e il giocatore la vede.
        let stato = try crea([armato(3, 2)], [armato(2, 2), armato(1, 2)])
        let gruppo = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        XCTAssertTrue(vista(stato).vociDiCasella(Cella(riga: 2, colonna: 2)).contains(.occupanteAvversario(.gruppoArmato)))
        XCTAssertNil(misura.marciaIngenua(di: gruppo, stato: stato, vista: vista(stato)),
                     "nessun'altra casella la avvicina: resta, e non attacca")
        for seme in 0..<16 {
            XCTAssertEqual(ordine(stato, seme: UInt64(seme)), .presidio(gruppo: gruppo.id), "seme \(seme)")
        }
    }

    func test_incarico_35_l_ingenua_decide_su_cio_che_vede_e_puo_cadere_in_un_agguato() throws {
        // La stessa formazione, appostata: il giocatore non la vede (01 §5.11.1), e l'ingenua vi marcia sopra.
        var stato = try crea([armato(3, 2)], [armato(2, 2), armato(1, 2)])
        let appostato = try XCTUnwrap(stato.occupante(di: Cella(riga: 2, colonna: 2), parte: .avversario))
        stato.gruppi[appostato.id]!.ordineImboscata = true
        let gruppo = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        XCTAssertFalse(vista(stato).vociDiCasella(Cella(riga: 2, colonna: 2)).contains(.occupanteAvversario(.gruppoArmato)))
        XCTAssertEqual(meta(misura.marciaIngenua(di: gruppo, stato: stato, vista: vista(stato))),
                       Cella(riga: 2, colonna: 2))
    }

    // MARK: - Si ferma quando le provviste finiscono

    func test_incarico_35_l_ingenua_si_ferma_quando_le_provviste_finiscono() throws {
        var stato = try crea([armato(4, 3)], [armato(1, 2)])
        let gruppo = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        // Senza provviste dal primo giorno, senza sosta ancora dovuta: potrebbe marciare, e si ferma.
        stato.gruppi[gruppo.id]!.turniSenzaProvviste = 1
        XCTAssertTrue(motore.valida(.marcia(gruppo: gruppo.id, a: Cella(riga: 3, colonna: 3),
                                            giorni: vista(stato).costoInGiorni(da: gruppo.posizione,
                                                                               a: Cella(riga: 3, colonna: 3))),
                                    parte: .giocatore, stato: stato).eValido, "la prova vale se la marcia era possibile")
        for seme in 0..<16 {
            XCTAssertEqual(ordine(stato, seme: UInt64(seme)), .sostaConRaccolta(gruppo: gruppo.id), "seme \(seme)")
        }
        // Con la sosta dovuta, a maggior ragione.
        stato.gruppi[gruppo.id]!.turniSenzaProvviste = 2
        stato.gruppi[gruppo.id]!.sostaDovuta = 2
        XCTAssertEqual(ordine(stato, seme: semeCheAvanza), .sostaConRaccolta(gruppo: gruppo.id))
    }

    // MARK: - Le altre categorie, e il determinismo

    func test_incarico_35_la_ricognizione_esplora_e_la_formazione_non_armata_presidia() throws {
        let esploratori = ScenarioCampagna.GruppoIniziale(
            riga: 4, colonna: 1, composizione: [.init(archetipo: "fanteria_leggera", atomi: 3)],
            categoria: "ricognizione", competenza: 5)
        var stato = try crea([esploratori, armato(4, 3)], [armato(1, 2)])
        let primo = try XCTUnwrap(vista(stato).prossimoGruppoInAttesa(dopo: nil))
        XCTAssertTrue(primo.categoria.eRicognizione)
        XCTAssertEqual(ordine(stato, seme: 0), .esplorazione(gruppo: primo.id))
        let carri = ScenarioCampagna.GruppoIniziale(
            riga: 4, colonna: 1, composizione: [.init(archetipo: "fanteria_leggera", atomi: 4)],
            categoria: "non_armata", carico: 4, sogliaProtezione: 2)
        stato = try crea([carri, armato(4, 3)], [armato(1, 2)])
        let nonArmata = try XCTUnwrap(vista(stato).prossimoGruppoInAttesa(dopo: nil))
        XCTAssertTrue(nonArmata.categoria.eNonArmata)
        XCTAssertEqual(ordine(stato, seme: 0), .presidio(gruppo: nonArmata.id))
    }

    func test_incarico_35_la_stessa_partita_ingenua_due_volte_e_la_stessa() throws {
        let dati = try Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent("scenari-campagna.json"))
        let scenari = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys]
        for formato in FrequenzaBattaglieDaRigaDiComando.formati {
            let scenario = try XCTUnwrap(scenari[formato])
            let prima = try misura.gioca(scenario: scenario, formato: formato, condotta: .ingenua, seme: 7,
                                         limiteGiornate: 60)
            let seconda = try misura.gioca(scenario: scenario, formato: formato, condotta: .ingenua, seme: 7,
                                           limiteGiornate: 60)
            XCTAssertEqual(try codificatore.encode(prima), try codificatore.encode(seconda), formato)
            XCTAssertEqual(prima.violazioni, [], formato)
            XCTAssertNotEqual(prima.fine, .ferma, "\(formato): \(prima.motivoFerma ?? "")")
            XCTAssertEqual(prima.cercateDalGiocatore + prima.cercateDallAvversario + prima.cercateDaEntrambi,
                           prima.battaglie, "\(formato): ogni battaglia combattuta ha chi l'ha cercata")
        }
    }

    // MARK: - Chi ha cercato la battaglia

    /// Dà gli ordini indicati, poi a ogni altro gruppo l'ordine di restare, finché non nasce una battaglia;
    /// restituisce gli eventi del passo che l'ha innescata.
    private func finoAllaBattaglia(_ stato: inout StatoCampagna,
                                   ordini: [(Parte, ComandoCampagna)]) throws -> [EventoCampagna] {
        var daDare = ordini
        for _ in 0..<200 {
            let prossimo: (Parte, ComandoCampagna)
            if let indice = daDare.firstIndex(where: { motore.valida($0.1, parte: $0.0, stato: stato).eValido }) {
                prossimo = daDare.remove(at: indice)
            } else {
                let attende = try XCTUnwrap(stato.gruppiOrdinati.first { !$0.haConclusoLaGiornata })
                prossimo = (attende.parte, try XCTUnwrap(motore.ordineDiRestare(per: attende.id, parte: attende.parte,
                                                                               stato: stato)))
            }
            let (nuovo, eventi) = motore.applica(prossimo.1, parte: prossimo.0, stato: stato)
            stato = nuovo
            if !stato.battaglieInSospeso.isEmpty { return eventi }
        }
        XCTFail("nessuna battaglia in duecento passi")
        return []
    }

    private func marcia(_ gruppo: Gruppo, a casella: Cella, _ stato: StatoCampagna) -> ComandoCampagna {
        .marcia(gruppo: gruppo.id, a: casella,
                giorni: motore.costoInGiorni(da: gruppo.posizione, a: casella, parte: gruppo.parte, stato: stato))
    }

    func test_incarico_35_chi_entra_dove_sta_l_altro_ha_cercato_la_battaglia() throws {
        let contesa = Cella(riga: 3, colonna: 2)
        // Il giocatore entra dove sta l'avversario.
        var stato = try crea([armato(4, 2)], [armato(3, 2)])
        var mio = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        var eventi = try finoAllaBattaglia(&stato, ordini: [(.giocatore, marcia(mio, a: contesa, stato))])
        var battaglia = try XCTUnwrap(stato.battaglieInSospeso.first)
        XCTAssertEqual(MisuraFrequenzaBattaglie.cercata(battaglia, eventi: eventi), .dalGiocatore)

        // L'avversario entra dove sta il giocatore.
        stato = try crea([armato(3, 2)], [armato(2, 2)])
        let altrui = try XCTUnwrap(stato.gruppi(di: .avversario).first)
        eventi = try finoAllaBattaglia(&stato, ordini: [(.avversario, marcia(altrui, a: contesa, stato))])
        battaglia = try XCTUnwrap(stato.battaglieInSospeso.first)
        XCTAssertEqual(battaglia.primoOccupante, .giocatore)
        XCTAssertEqual(MisuraFrequenzaBattaglie.cercata(battaglia, eventi: eventi), .dallAvversario)

        // Entrano tutti e due nella stessa chiusura: il Motore dà il primo turno al giocatore (S24d), e la
        // misura non lo scambia per un attacco dell'avversario.
        stato = try crea([armato(3, 1)], [armato(3, 3)])
        mio = try XCTUnwrap(stato.gruppi(di: .giocatore).first)
        let suoGruppo = try XCTUnwrap(stato.gruppi(di: .avversario).first)
        let ordineMio = marcia(mio, a: contesa, stato), ordineSuo = marcia(suoGruppo, a: contesa, stato)
        guard case .marcia(_, _, let giorniMiei) = ordineMio, case .marcia(_, _, let giorniSuoi) = ordineSuo else {
            return XCTFail("ordini di marcia attesi")
        }
        XCTAssertEqual(giorniMiei, giorniSuoi, "la prova vale se le due marce si compiono nella stessa chiusura")
        eventi = try finoAllaBattaglia(&stato, ordini: [(.giocatore, ordineMio), (.avversario, ordineSuo)])
        battaglia = try XCTUnwrap(stato.battaglieInSospeso.first)
        XCTAssertEqual(battaglia.primoOccupante, .giocatore)
        XCTAssertEqual(MisuraFrequenzaBattaglie.cercata(battaglia, eventi: eventi), .daEntrambi)
    }

    func test_incarico_35_al_banco_del_regno_ogni_battaglia_ha_chi_l_ha_cercata() throws {
        let valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                     archetipiNoti: Set(valori.archetipi.keys),
                                                     miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                     assetti: valori.assetti)
        let dati = try Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent("scenari-campagna.json"))
        let scenari = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        let banco = BancoRegno(valoriRegno: valoriRegno, motoreCampagna: motore, valoriCampagna: valoriCampagna,
                               scenari: scenari)
        var battaglie = 0
        for seme in 0..<3 {
            for anno in try banco.gioca(anni: 2, condotta: .ingenua, seme: UInt64(seme)) {
                XCTAssertEqual(anno.violazioni, [], "ingenua/\(seme)/\(anno.anno)")
                XCTAssertNotEqual(anno.conclusione, "ferma", "ingenua/\(seme)/\(anno.anno)")
                XCTAssertEqual(anno.cercateDalGiocatore + anno.cercateDallAvversario + anno.cercateDaEntrambi,
                               anno.battaglie, "ingenua/\(seme)/\(anno.anno)")
                battaglie += anno.battaglie
            }
        }
        XCTAssertGreaterThan(battaglie, 0, "la prova vale se qualche battaglia nasce")
    }
}
