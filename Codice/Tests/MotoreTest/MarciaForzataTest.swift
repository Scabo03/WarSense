import XCTest
@testable import Motore
import Dati
import Contenuti

/// LA MARCIA FORZATA E IL RIPOSO (01 §5.6.4, §5.7; 03 §4.2, §4.9.1; incarico 41; RDA-244).
final class MarciaForzataTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    private let mio = Cella(riga: 8, colonna: 5), suo = Cella(riga: 1, colonna: 4)

    /// Una colonna grande, che su ogni casella impiega più di una giornata.
    private func campagna(edizione: Int = RegoleDiCampagna.edizioneCorrente,
                          avversario: [ScenarioCampagna.GruppoIniziale]? = nil) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(
                mappa: "fronte_guado",
                gruppiGiocatore: [.init(riga: mio.riga, colonna: mio.colonna,
                                        composizione: [.init(archetipo: "fanteria_pesante", atomi: 24),
                                                       .init(archetipo: "cavalleria_manovrata", atomi: 24)])],
                gruppiAvversario: avversario ?? [.init(riga: suo.riga, colonna: suo.colonna,
                                                       composizione: [.init(archetipo: "fanteria_leggera", atomi: 12)])],
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan")),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func applica(_ comando: ComandoCampagna, _ stato: inout StatoCampagna, _ riga: UInt = #line) {
        XCTAssertNil(motore.valida(comando, parte: .giocatore, stato: stato).motivo, "\(comando)", line: riga)
        stato = motore.applica(comando, parte: .giocatore, stato: stato).0
    }

    private func chiudi(_ stato: inout StatoCampagna) {
        let giorno = stato.giorno
        for g in stato.gruppiOrdinati where stato.giorno == giorno && stato.gruppi[g.id]?.haConclusoLaGiornata == false {
            stato = motore.applica(.presidio(gruppo: g.id), parte: g.parte, stato: stato).0
        }
    }

    /// Forzando la colonna arriva oggi dove le servirebbero più giornate, e si stanca di un gradino; raggiunto il
    /// tetto non forza più, e il riposo le ridà le gambe. Marciare a passo sostenibile non stanca né riposa.
    func test_01_5_6_4_la_marcia_forzata_arriva_oggi_e_stanca_fino_al_tetto() throws {
        var stato = try campagna()
        let g = stato.gruppiOrdinati[0].id
        let tetto = try XCTUnwrap(motore.tettoDelleMarceForzate(stato))
        XCTAssertTrue((2...3).contains(tetto), "01 §5.6.4: due o tre, e non oltre")
        for passo in 1...tetto {
            let vista = VistaCampagna(motore: motore, stato: stato, parte: .giocatore)
            let meta = try XCTUnwrap(vista.destinazioniForzate(per: g).first)
            let comando = try XCTUnwrap(vista.comandoDiMarciaForzata(per: g, a: meta))
            guard case .marciaForzata(_, _, let giorni) = comando else { return XCTFail() }
            XCTAssertGreaterThan(giorni, 1)
            applica(comando, &stato)
            chiudi(&stato)
            XCTAssertEqual(stato.gruppi[g]!.posizione, meta, "arriva con la chiusura di oggi")
            XCTAssertEqual(stato.gruppi[g]!.turniMarciaForzata, passo)
        }
        let vista = VistaCampagna(motore: motore, stato: stato, parte: .giocatore)
        XCTAssertTrue(vista.destinazioniForzate(per: g).isEmpty)
        let meta = try XCTUnwrap(vista.destinazioniValide(per: g).first { vista.costoInGiorni(da: stato.gruppi[g]!.posizione, a: $0) > 1 })
        XCTAssertEqual(motore.valida(try XCTUnwrap(vista.comandoDiMarciaForzata(per: g, a: meta)), parte: .giocatore, stato: stato).motivo, .troppoStanco)
        XCTAssertTrue(vista.vociDiCasella(stato.gruppi[g]!.posizione).contains(.stanchezza(tetto)), "la casella lo dice")
        // A passo sostenibile la stanchezza resta com'è (01 §5.7: la marcia ordinaria non logora).
        var altra = stato
        applica(try XCTUnwrap(vista.comandoDiMarcia(per: g, a: meta)), &altra)
        chiudi(&altra)
        XCTAssertEqual(altra.gruppi[g]!.turniMarciaForzata, tetto)
        // Il riposo la toglie tutta, e chi non è stanco non lo può chiedere.
        applica(.riposo(gruppo: g), &stato)
        chiudi(&stato)
        XCTAssertEqual(stato.gruppi[g]!.turniMarciaForzata, 0)
        XCTAssertEqual(motore.valida(.riposo(gruppo: g), parte: .giocatore, stato: stato).motivo, .nonEStanco)
    }

    /// Chi arriva già oggi non ha niente da forzare, e una campagna nata prima non conosce la marcia forzata.
    func test_non_si_forza_uno_scatto_di_una_giornata_ne_in_una_campagna_nata_prima() throws {
        let leggero = try campagna(avversario: [.init(riga: suo.riga, colonna: suo.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6)])])
        let a = try XCTUnwrap(leggero.occupante(di: suo, parte: .avversario))
        let vicina = try XCTUnwrap(leggero.griglia.vicini(di: suo).first { motore.costoInGiorni(da: suo, a: $0, parte: .avversario, stato: leggero) == 1 })
        XCTAssertEqual(motore.valida(.marciaForzata(gruppo: a.id, a: vicina, giorni: 1), parte: .avversario, stato: leggero).motivo, .nullaDaForzare)
        let prima = try campagna(edizione: 4)
        XCTAssertNil(motore.tettoDelleMarceForzate(prima))
        XCTAssertTrue(VistaCampagna(motore: motore, stato: prima, parte: .giocatore).destinazioniForzate(per: prima.gruppiOrdinati[0].id).isEmpty)
    }

    /// Chi soccorre il proprio quartier generale occupato forza la marcia, con lo stesso comando del giocatore; e
    /// passato il pericolo riposa.
    func test_l_ufficiale_forza_la_marcia_per_soccorrere_e_poi_riposa() throws {
        let lontano = Cella(riga: 2, colonna: 3)
        var stato = try campagna(avversario: [.init(riga: lontano.riga, colonna: lontano.colonna, composizione: [
            .init(archetipo: "fanteria_pesante", atomi: 24), .init(archetipo: "cavalleria_manovrata", atomi: 24)])])
        let mioId = stato.gruppiOrdinati[0].id
        stato.gruppi[mioId]!.posizione = suo
        let vista = motore.vistaAvversario(stato: stato)
        let suoGruppo = try XCTUnwrap(stato.occupante(di: lontano, parte: .avversario))
        let comando = StrategaDiFronte().comando(per: suoGruppo, vista: vista, stratega: try XCTUnwrap(vista.stratega))
        guard case .marciaForzata = comando else { return XCTFail("\(comando)") }
        XCTAssertNil(motore.valida(comando, parte: .avversario, stato: stato).motivo)
        var dopo = try campagna(avversario: [.init(riga: suo.riga, colonna: suo.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 12)])])
        let presidio = try XCTUnwrap(dopo.occupante(di: suo, parte: .avversario)).id
        dopo.gruppi[presidio]!.turniMarciaForzata = 2
        let calma = motore.vistaAvversario(stato: dopo)
        XCTAssertEqual(StrategaDiFronte().comando(per: dopo.gruppi[presidio]!, vista: calma, stratega: try XCTUnwrap(calma.stratega)),
                       .riposo(gruppo: presidio))
    }

    /// In battaglia la stanchezza toglie offesa e aggiunge danni, più dopo due marce che dopo una e più che in
    /// proporzione, e sempre meno della privazione dello stesso gradino (03 §4.2.2, §4.3.1).
    func test_01_5_7_la_stanchezza_pesa_in_battaglia_meno_della_privazione() throws {
        let c = valori.combattimento
        let s = try XCTUnwrap(c.stanchezza), p = try XCTUnwrap(c.privazione)
        let una = 1000 - s.primoGiorno.capacitaOffensiva.grezzo, due = 1000 - s.secondoGiorno.capacitaOffensiva.grezzo
        XCTAssertGreaterThan(una, 0)
        XCTAssertGreaterThan(due, 2 * una)
        XCTAssertGreaterThan(s.primoGiorno.capacitaOffensiva, p.primoGiorno.capacitaOffensiva)
        XCTAssertGreaterThan(s.secondoGiorno.capacitaOffensiva, p.secondoGiorno.capacitaOffensiva)
        // Il danno: lo stesso colpo fra gli stessi due sciami, riposati e no.
        let motoreB = MotoreBattaglia(valori: valori)
        let archetipo = try XCTUnwrap(valori.archetipi["fanteria_leggera"])
        func sciame(_ parte: Parte, _ id: Int) -> Sciame {
            Sciame(id: IdSciame(id), parte: parte, archetipo: "fanteria_leggera", protezione: .antiSaturazione, lettera: 1,
                   atomiIniziali: 6, serbatoio: 6 * archetipo.puntiVitaPerAtomo, munizioni: 0,
                   posizione: Cella(riga: 1, colonna: id), azioneSpesa: false, rinforzo: false)
        }
        let elemento = ScenarioBattaglia.ElementoScenario(archetipo: "fanteria_leggera", protezione: .antiSaturazione, atomi: 6, esemplari: 1)
        func battaglia(_ mia: Int?, _ sua: Int?) throws -> StatoBattaglia {
            try FabbricaBattaglia.crea(scenario: ScenarioBattaglia(
                formato: "cento", caratteristica: "campo_aperto", primoOccupante: .giocatore, imboscata: false,
                deckGiocatore: [elemento], deckAvversario: [elemento],
                ufficialeAvversario: valori.ufficiali.keys.sorted().first, stanchezzaGiocatore: mia, stanchezzaAvversario: sua),
                                       valori: valori).0
        }
        func colpo(da a: Sciame, a b: Sciame, _ s: StatoBattaglia) -> Int64 {
            motoreB.danno(da: a, offesa: archetipo.offesaMischia, a: b, coefficiente: .uno, stato: s)
        }
        let io = sciame(.giocatore, 1), lui = sciame(.avversario, 2)
        let riposati = try battaglia(nil, nil), stancoLui = try battaglia(nil, 2)
        let pieno = colpo(da: io, a: lui, riposati)
        XCTAssertEqual(colpo(da: io, a: lui, stancoLui), s.secondoGiorno.subiti(sensibilita: archetipo.sensibilitaStanchezza).applicato(a: pieno))
        XCTAssertEqual(colpo(da: lui, a: io, stancoLui), s.secondoGiorno.offesa(sensibilita: archetipo.sensibilitaStanchezza).applicato(a: pieno))
        // Le due cose si sommano (01 §5.2.2.5).
        var ancheAffamato = stancoLui
        ancheAffamato.privazioneAvversario = 1
        XCTAssertLessThan(colpo(da: lui, a: io, ancheAffamato), colpo(da: lui, a: io, stancoLui))
    }
}
