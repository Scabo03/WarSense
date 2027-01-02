import XCTest
@testable import Motore
import Dati
import Contenuti

/// I GUASTI DELLE MACCHINE (01 §5.7.1, §12.2; 03 §4.9.2; incarico 43; RDA-266).
final class GuastiDelleMacchineTest: XCTestCase {

    private var valori: ValoriDiGioco!
    private var campagna: ValoriCampagna!
    private var motore: MotoreCampagna!
    private var macchine: ValoriMacchine!
    private let casa = Cella(riga: 8, colonna: 5), suo = Cella(riga: 1, colonna: 4)

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        campagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: campagna)
        macchine = try XCTUnwrap(campagna.macchine)
        XCTAssertTrue(Set(macchine.archetipi).isSubset(of: Set(valori.archetipi.keys)), "sono archetipi che esistono")
    }

    private func fronte(_ composizione: [(IdentificatoreDati, Int)] = [("fanteria_leggera", 12), ("macchina_tiro", 2)], in casella: Cella? = nil,
                        edizione: Int = RegoleDiCampagna.edizioneCorrente, seme: UInt64 = 43) throws -> (StatoCampagna, IdGruppo) {
        let dove = casella ?? casa
        let stato = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(
                mappa: "fronte_guado",
                gruppiGiocatore: [.init(riga: dove.riga, colonna: dove.colonna, composizione: composizione.map { .init(archetipo: $0.0, atomi: $0.1) })],
                gruppiAvversario: [.init(riga: suo.riga, colonna: suo.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 12)])],
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan", semeDelMeteo: seme)),
            valori: campagna, archetipiNoti: Set(valori.archetipi.keys))
        return (stato, try XCTUnwrap(stato.gruppiOrdinati.first { $0.parte == .giocatore }).id)
    }

    private func marcia(_ id: IdGruppo, _ volte: Int, _ stato: inout StatoCampagna) -> [EventoCampagna] {
        (0..<volte).flatMap { _ in motore.logoraLeMacchine(di: [id], &stato) }
    }

    /// Marciando si logorano, e si sente quando diventano logore; chi non ha macchine non ne sa nulla.
    func test_01_5_7_1_la_marcia_logora_e_lo_si_dice_una_volta() throws {
        var (stato, id) = try fronte()
        stato.guasti = GeneratoreDelCaso(seme: 1)
        XCTAssertEqual(motore.statoDelleMacchine(di: stato.gruppi[id]!, stato: stato), .efficienti)
        var eventi: [EventoCampagna] = []
        for _ in 1...(macchine.logoraDa + 2) where stato.gruppi[id]!.macchine?.guaste == nil { eventi += marcia(id, 1, &stato) }
        let detti = eventi.compactMap { if case .macchinePeggiorate(_, _, _, let ora) = $0 { return ora } else { return nil } }
        XCTAssertEqual(Set(detti).count, detti.count, "ogni peggioramento si dice una volta: \(detti)")
        XCTAssertFalse(detti.isEmpty)
        var (senza, altro) = try fronte([("fanteria_leggera", 12)])
        XCTAssertTrue(marcia(altro, 40, &senza).isEmpty)
        XCTAssertNil(senza.gruppi[altro]!.macchine)
        XCTAssertEqual(senza.guasti?.estrazioni, 0, "chi non ha macchine non estrae nulla")
    }

    /// Le frequenze sono quelle dei dati, e le logore si guastano più spesso (01 §12.3).
    func test_01_12_2_la_probabilita_dipende_dallo_stato() throws {
        var guasti = [0, 0]; let prove = 4000
        for (k, logorio) in [0, macchine.logoraDa].enumerated() {
            var (stato, id) = try fronte()
            stato.guasti = GeneratoreDelCaso(seme: 7)
            for _ in 0..<prove {
                stato.gruppi[id]!.macchine = logorio == 0 ? nil : MacchineDelGruppo(logorio: logorio)
                _ = marcia(id, 1, &stato)
                if stato.gruppi[id]!.macchine?.guaste != nil { guasti[k] += 1 }
            }
            XCTAssertEqual(stato.guasti?.estrazioni, prove)
        }
        XCTAssertEqual(Double(guasti[0]) / Double(prove), Double(macchine.guastoDaEfficiente.grezzo) / 1000, accuracy: 0.006)
        XCTAssertEqual(Double(guasti[1]) / Double(prove), Double(macchine.guastoDaLogora.grezzo) / 1000, accuracy: 0.015)
    }

    /// Guaste, non scendono in battaglia e tornano coi superstiti; funzionanti, vi scendono e ne escono più logore.
    func test_01_5_7_1_le_guaste_restano_fuori_e_tornano_al_gruppo() throws {
        var (stato, id) = try fronte()
        let avversario = try XCTUnwrap(stato.gruppiOrdinati.first { $0.parte == .avversario }).id
        let sospesa = BattagliaInSospeso(identificatore: "b", casella: suo, gruppoGiocatore: id, gruppoAvversario: avversario,
                                         primoOccupante: .avversario, imboscante: nil, giorno: 1)
        let modello = PonteCampagnaBattaglia.Modello(formato: "campo_aperto", caratteristica: "campo_aperto", protezione: TipoProtezione.allCases[0], fase: .antica)
        func inCampo() -> Set<IdentificatoreDati> {
            Set(PonteCampagnaBattaglia.scenario(da: sospesa, stato: stato, modello: modello, assetti: valori.assetti).deckGiocatore.map(\.archetipo))
        }
        XCTAssertEqual(inCampo(), ["fanteria_leggera", "macchina_tiro"])
        stato.gruppi[id]!.macchine = MacchineDelGruppo(logorio: 9, guaste: ["macchina_tiro"])
        XCTAssertEqual(inCampo(), ["fanteria_leggera"])
        XCTAssertEqual(stato.gruppi[id]!.repartiFermi(RegoleDegliAssetti(valori.assetti)), ["macchina_tiro"])
        // Chi ha soltanto macchine le schiera lo stesso: difende ciò che ha.
        var (sole, suoId) = try fronte([("macchina_tiro", 2)])
        sole.gruppi[suoId]!.macchine = MacchineDelGruppo(logorio: 9, guaste: ["macchina_tiro"])
        XCTAssertTrue(sole.gruppi[suoId]!.repartiFermi(RegoleDegliAssetti(valori.assetti)).isEmpty)
        // La battaglia logora chi vi è sceso, non chi era fermo.
        XCTAssertTrue(motore.logoraLeMacchine(dopoLaBattagliaDi: id, &stato).isEmpty)
        XCTAssertEqual(stato.gruppi[id]!.macchine?.logorio, 9)
        stato.gruppi[id]!.macchine = nil
        _ = motore.logoraLeMacchine(dopoLaBattagliaDi: id, &stato)
        XCTAssertEqual(stato.gruppi[id]!.macchine?.logorio, macchine.logorioPerBattaglia)
    }

    /// Logore si riparano ovunque, guaste soltanto a casa — lì o accanto, perché nella casella ci sta un gruppo solo —; e la
    /// riparazione costa la giornata.
    func test_01_5_7_1_la_manutenzione() throws {
        func prova(_ stato: StatoCampagna, _ id: IdGruppo) -> MotivoNonValidoCampagna? { motore.valida(.manutenzione(gruppo: id), parte: .giocatore, stato: stato).motivo }
        var (lontano, id) = try fronte(in: Cella(riga: 5, colonna: 4))
        XCTAssertEqual(prova(lontano, id), .macchineEfficienti)
        lontano.gruppi[id]!.macchine = MacchineDelGruppo(logorio: macchine.logoraDa)
        XCTAssertNil(prova(lontano, id))
        lontano.gruppi[id]!.macchine = MacchineDelGruppo(logorio: macchine.logoraDa, guaste: ["macchina_tiro"])
        XCTAssertEqual(prova(lontano, id), .siRiparaACasa)
        let casaMia = try XCTUnwrap(Optional(lontano.mappa.quartierGenerale(di: .giocatore)))
        var (aCasa, mio) = try fronte(in: casaMia)
        aCasa.gruppi[mio]!.macchine = MacchineDelGruppo(logorio: 9, guaste: ["macchina_tiro"])
        XCTAssertNil(prova(aCasa, mio))
        for (distanza, motivo) in [(1, nil), (2, MotivoNonValidoCampagna.siRiparaACasa)] {
            let dove = try XCTUnwrap(aCasa.griglia.tutteLeCaselle.first { aCasa.griglia.distanza($0, casaMia) == distanza })
            var vicino = aCasa; vicino.gruppi[mio]!.posizione = dove
            XCTAssertEqual(prova(vicino, mio), motivo, "a \(distanza)")
        }
        let (dopo, eventi) = motore.applica(.manutenzione(gruppo: mio), parte: .giocatore, stato: aCasa)
        XCTAssertNil(dopo.gruppi[mio]!.macchine)
        XCTAssertTrue(eventi.contains { if case .manutenzioneOrdinata(let g, _, _) = $0 { return g == mio } else { return false } })
    }

    /// Il meteo non si sposta: le prove di guasto hanno la loro sequenza. E un fronte nato con la sesta edizione non ne ha.
    func test_00_15_i_fronti_di_prima_non_si_logorano_e_il_meteo_resta_quello() throws {
        var (stato, id) = try fronte()
        let meteo = stato.meteo
        XCTAssertNotEqual(stato.guasti?.seme, meteo?.caso.seme)
        _ = marcia(id, 5, &stato)
        XCTAssertEqual(stato.meteo, meteo)
        var (vecchio, suoId) = try fronte(edizione: 6)
        XCTAssertNil(vecchio.guasti)
        XCTAssertNil(motore.statoDelleMacchine(di: vecchio.gruppi[suoId]!, stato: vecchio))
        XCTAssertTrue(marcia(suoId, 60, &vecchio).isEmpty)
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(vecchio), as: UTF8.self).contains("guasti"), "e il salvataggio non ne parla")
    }

    /// Chi si riunisce ha le macchine delle peggiori; chi si divide le porta con sé soltanto se ne ha.
    func test_01_5_6_0_divisione_e_riunione() throws {
        var (stato, id) = try fronte()
        var a = stato.gruppi[id]!, b = stato.gruppi[id]!
        a.macchine = MacchineDelGruppo(logorio: 2); b.macchine = MacchineDelGruppo(logorio: 8, guaste: ["macchina_tiro"])
        motore.macchineDopoLaRiunione(&stato, a, b, risultante: id)
        XCTAssertEqual(stato.gruppi[id]!.macchine, MacchineDelGruppo(logorio: 8, guaste: ["macchina_tiro"]))
        let altro = try XCTUnwrap(stato.gruppiOrdinati.first { $0.id != id }).id // soltanto fanteria
        motore.macchineDopoLaDivisione(&stato, origine: stato.gruppi[id]!, nuovo: altro)
        XCTAssertNotNil(stato.gruppi[id]!.macchine)
        XCTAssertNil(stato.gruppi[altro]!.macchine)
    }
}
