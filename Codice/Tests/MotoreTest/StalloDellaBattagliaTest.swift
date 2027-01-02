import XCTest
import Motore
import Dati
import Contenuti

/// Le battaglie che non avrebbero fine (01 §10.7.1; incarico 32). Due schieramenti troppo ingombranti per
/// incontrarsi, una colonna fermata da un proprio reparto che non può andare oltre, un tattico che provava un
/// passo solo: con i due tattici dello stesso ufficiale le tre battaglie restavano aperte finché il banco
/// non le interrompeva. È l'avversario a uscire da uno stallo, ritirandosi: il giocatore decide da sé.
///
/// Dall'incarico 33 un reparto può sempre fare un passo spendendo tutto il volume del turno (01 §9.5.0.4,
/// `PassoSemprePossibileTest`): i due schieramenti ingombranti e la colonna fermata non sono più stalli, e
/// queste prove lo pretendono. Lo stallo resta dove ogni via è chiusa, e l'uscita dell'avversario resta la
/// rete di sicurezza.
final class StalloDellaBattagliaTest: XCTestCase {

    private static let tettoTurni = 400

    private func valori() throws -> ValoriDiGioco { try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica) }

    private func battaglia(_ valori: ValoriDiGioco, giocatore: [(String, Int64)], avversario: [(String, Int64)],
                           primo: Parte = .giocatore, ostacoli: [Cella] = []) throws -> StatoBattaglia {
        func mazzo(_ elementi: [(String, Int64)]) -> [ScenarioBattaglia.ElementoScenario] {
            elementi.map { .init(archetipo: $0.0, protezione: .antiSaturazione, atomi: $0.1, esemplari: 1) }
        }
        return try FabbricaBattaglia.crea(scenario: ScenarioBattaglia(
            formato: "cento", caratteristica: "campo_aperto", ostacoli: ostacoli, primoOccupante: primo, imboscata: false,
            deckGiocatore: mazzo(giocatore), deckAvversario: mazzo(avversario), ufficialeAvversario: "ufficiale_prova"),
            valori: valori).0
    }

    /// Un campo già schierato, dal secondo turno di ciascuno in poi: nessuna riserva, il volume di un turno
    /// pieno, tutti i reparti con l'azione da spendere.
    private func campo(_ valori: ValoriDiGioco, turno: Parte, primo: Parte = .giocatore, giro: Int = 8, ostacoli: [Cella] = [],
                       _ posti: [(parte: Parte, archetipo: String, atomi: Int64, riga: Int, colonna: Int)]) throws -> StatoBattaglia {
        var stato = try battaglia(valori, giocatore: [("fanteria_leggera", 6)], avversario: [("fanteria_leggera", 6)],
                                  primo: primo, ostacoli: ostacoli)
        let formato = try XCTUnwrap(valori.formati["cento"])
        // Un giro a vuoto, perché ciascuna parte abbia il proprio bilancio del volume.
        let motore = MotoreBattaglia(valori: valori)
        for _ in Parte.allCases { stato = motore.applica(.fineTurno, parte: stato.parteDiTurno, stato: stato).0 }
        stato.deck = [.giocatore: [], .avversario: []]
        stato.selezione = [:]
        for posto in posti {
            let id = IdSciame(stato.prossimoIdSciame)
            stato.prossimoIdSciame += 1
            let archetipo = try XCTUnwrap(valori.archetipi[IdentificatoreDati(stringLiteral: posto.archetipo)])
            stato.sciami[id] = Sciame(id: id, parte: posto.parte, archetipo: IdentificatoreDati(stringLiteral: posto.archetipo),
                                      protezione: .antiSaturazione, lettera: id.numero, atomiIniziali: posto.atomi,
                                      serbatoio: posto.atomi * archetipo.puntiVitaPerAtomo, munizioni: archetipo.dotazioneMunizioni,
                                      posizione: Cella(riga: posto.riga, colonna: posto.colonna), azioneSpesa: false, rinforzo: false)
            stato.forzeImpegnate[posto.parte, default: 0] += posto.atomi * archetipo.puntiVitaPerAtomo
        }
        stato.giro = giro
        stato.parteDiTurno = turno
        stato.turniGiocati = [.giocatore: giro, .avversario: giro]
        for parte in Parte.allCases {
            stato.bilancio[parte]?.baseTurno = formato.budgetVolumeBase
            stato.bilancio[parte]?.riportoEntrante = formato.quotaRiporto.applicato(a: formato.budgetVolumeBase)
            stato.bilancio[parte]?.spesa = 0
        }
        return stato
    }

    private func tattici(_ motore: MotoreBattaglia) throws -> [Parte: TatticoBattaglia] {
        let ufficiale = try XCTUnwrap(motore.valori.ufficiali["ufficiale_prova"])
        return [.giocatore: TatticoBattaglia(motore: motore, ufficiale: ufficiale, parte: .giocatore),
                .avversario: TatticoBattaglia(motore: motore, ufficiale: ufficiale, parte: .avversario)]
    }

    /// Gioca fino alla conclusione coi due tattici; nullo se al tetto dei turni la battaglia è ancora aperta.
    private func gioca(_ stato: inout StatoBattaglia, _ motore: MotoreBattaglia) throws -> EsitoBattaglia? {
        let tattici = try tattici(motore)
        var passi = 0
        while stato.esito == nil, stato.giro <= Self.tettoTurni, passi < 40_000 {
            passi += 1
            let comando = tattici[stato.parteDiTurno]!.prossimoComando(stato: stato)
            XCTAssertTrue(motore.valida(comando, parte: stato.parteDiTurno, stato: stato).eValido, "\(comando)")
            stato = motore.applica(comando, parte: stato.parteDiTurno, stato: stato).0
        }
        return stato.esito
    }

    /// Gioca coi due tattici e conta quante volte l'avversario dichiara la resa per uscire da uno stallo.
    private func giocaContandoGliStalli(_ stato: inout StatoBattaglia, _ motore: MotoreBattaglia) throws -> (EsitoBattaglia?, Int) {
        let tattici = try tattici(motore)
        var passi = 0, stalli = 0
        while stato.esito == nil, stato.giro <= Self.tettoTurni, passi < 40_000 {
            passi += 1
            let decisione = tattici[stato.parteDiTurno]!.decisione(stato: stato)
            if decisione.perStallo { stalli += 1 }
            XCTAssertTrue(motore.valida(decisione.comando, parte: stato.parteDiTurno, stato: stato).eValido, "\(decisione.comando)")
            stato = motore.applica(decisione.comando, parte: stato.parteDiTurno, stato: stato).0
        }
        return (stato.esito, stalli)
    }

    // MARK: - Due schieramenti che si possono incontrare

    /// Due schieramenti che si possono incontrare non sono in stallo prima del contatto, e la battaglia si
    /// combatte.
    func test_01_10_7_1_due_schieramenti_che_possono_incontrarsi_non_sono_in_stallo() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let lupo: [(String, Int64)] = [("fanteria_leggera", 18), ("fanteria_pesante", 8)]
        var stato = try battaglia(motore.valori, giocatore: lupo, avversario: lupo)
        let tattici = try tattici(motore)
        var passi = 0
        while stato.esito == nil, stato.contatti.isEmpty, passi < 2_000 {
            passi += 1
            XCTAssertFalse(motore.nessunoPuoAvvicinarsi(stato), "passo \(passi)")
            let comando = tattici[stato.parteDiTurno]!.prossimoComando(stato: stato)
            stato = motore.applica(comando, parte: stato.parteDiTurno, stato: stato).0
        }
        XCTAssertFalse(stato.contatti.isEmpty, "si sono incontrati")
    }

    // MARK: - Lo stallo, dove ogni via è chiusa

    /// Un muro di ostacoli da un bordo all'altro separa i due reparti: nessuno può avvicinarsi né colpire. Il
    /// giocatore non esce da sé da uno stallo — il suo tattico, al banco, chiude il turno —, ed è l'avversario
    /// a dichiarare la resa.
    func test_01_15_2_4_il_tattico_del_giocatore_non_si_arrende_per_uno_stallo() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let muro = (1...10).map { Cella(riga: 5, colonna: $0) }
        let stato = try campo(motore.valori, turno: .giocatore, ostacoli: muro, [
            (.giocatore, "fanteria_pesante", 24, 6, 5), (.avversario, "fanteria_pesante", 24, 4, 5)])
        XCTAssertTrue(motore.nessunoPuoAvvicinarsi(stato))
        XCTAssertEqual(try tattici(motore)[.giocatore]!.prossimoComando(stato: stato), .fineTurno)
        var suo = stato
        suo.parteDiTurno = .avversario
        let decisione = try tattici(motore)[.avversario]!.decisione(stato: suo)
        XCTAssertEqual(decisione.comando, .dichiaraResa)
        XCTAssertTrue(decisione.perStallo)
    }

    // MARK: - La colonna, che non è più fermata

    /// La colonna dell'avversario davanti ai reparti del giocatore. Fino alla build 33 il reparto di testa
    /// non poteva fare l'ultimo passo, gli altri erano fermati da lui e l'avversario si ritirava senza che
    /// nessuno perdesse un uomo. Col passo sempre possibile la colonna arriva: la battaglia si combatte, e
    /// nessuno esce per uno stallo.
    func test_01_10_7_1_la_colonna_non_e_piu_fermata_e_la_battaglia_si_combatte() throws {
        let motore = MotoreBattaglia(valori: try valori())
        var stato = try campo(motore.valori, turno: .avversario, [
            (.giocatore, "cavalleria_manovrata", 12, 10, 6), (.giocatore, "fanteria_pesante", 21, 10, 7),
            (.avversario, "fanteria_pesante", 12, 8, 5), (.avversario, "fanteria_pesante", 12, 7, 5),
            (.avversario, "cavalleria_manovrata", 6, 6, 4)])
        let (esito, stalli) = try giocaContandoGliStalli(&stato, motore)
        XCTAssertNotNil(esito, "la battaglia si conclude")
        XCTAssertEqual(stalli, 0, "nessuno stallo")
        XCTAssertGreaterThan(stato.perditeSubite.values.reduce(0, +), 0, "si sono colpiti")
    }

    /// Finché uno dei due può fare un passo che lo avvicina, o colpire, lo stallo non c'è.
    func test_01_10_7_1_chi_puo_ancora_fare_un_passo_verso_il_nemico_non_e_in_stallo() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let libero = try campo(motore.valori, turno: .avversario, [
            (.giocatore, "fanteria_leggera", 6, 10, 6), (.avversario, "fanteria_pesante", 12, 5, 5)])
        XCTAssertFalse(motore.nessunoPuoAvvicinarsi(libero))
        let aContatto = try campo(motore.valori, turno: .avversario, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.avversario, "fanteria_pesante", 12, 9, 5)])
        XCTAssertFalse(motore.nessunoPuoAvvicinarsi(aContatto), "adiacenti: l'ingaggio è possibile")
        var appenaStaccati = try campo(motore.valori, turno: .avversario, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.avversario, "fanteria_pesante", 24, 9, 5)])
        let ids = appenaStaccati.sciamiOrdinati.map(\.id)
        appenaStaccati.divietoIngaggio[Coppia(ids[0], ids[1])] = appenaStaccati.giro
        XCTAssertFalse(motore.nessunoPuoAvvicinarsi(appenaStaccati), "il divieto d'ingaggio passa: non è uno stallo")
        // Due reparti che il volume di un turno non basta a muovere: col passo sempre possibile non è uno stallo.
        let ingombranti = try campo(motore.valori, turno: .avversario, [
            (.giocatore, "fanteria_pesante", 24, 10, 5), (.avversario, "fanteria_pesante", 24, 1, 5)])
        XCTAssertFalse(motore.nessunoPuoAvvicinarsi(ingombranti))
    }

    // MARK: - Il passo del tattico

    /// Il reparto che non può pagare il passo più vicino al nemico — una riga più avanti — prende l'altro che
    /// lo avvicina e che può pagare. Fino alla build 32 ne provava uno solo e restava fermo. Dall'incarico 33
    /// il passo più vicino si potrebbe fare spendendo tutto il turno (01 §9.5.0.4): il tattico preferisce
    /// quello che il volume paga.
    func test_01_14_2_il_tattico_prende_il_passo_che_puo_pagare_e_non_soltanto_il_piu_vicino() throws {
        let motore = MotoreBattaglia(valori: try valori())
        // Ad attaccare è il giocatore: chi occupava la casella attende (incarico 44).
        let stato = try campo(motore.valori, turno: .giocatore, primo: .avversario, [
            (.giocatore, "fanteria_pesante", 11, 2, 6), (.avversario, "fanteria_pesante", 24, 1, 4)])
        // Undici pesanti: un passo di lato costa meno del volume di un turno, un passo avanti di più.
        let cavalleria = try XCTUnwrap(stato.sciamiOrdinati.first { $0.parte == .giocatore })
        let nemico = try XCTUnwrap(stato.sciamiOrdinati.first { $0.parte == .avversario })
        let distanza = stato.griglia.distanza(cavalleria.posizione, nemico.posizione)
        let passi = stato.griglia.vicini(di: cavalleria.posizione)
            .filter { stato.griglia.distanza($0, nemico.posizione) < distanza }
            .sorted { a, b in
                let da = stato.griglia.distanza(a, nemico.posizione), db = stato.griglia.distanza(b, nemico.posizione)
                return da != db ? da < db : a < b
            }
        let pagabili = passi.filter {
            motore.valida(.muovi(sciame: cavalleria.id, percorso: [$0]), parte: .giocatore, stato: stato).costi?.tuttoIlTurno == false
        }
        XCTAssertGreaterThan(passi.count, 1)
        XCTAssertFalse(pagabili.contains(passi[0]), "il più vicino costa più del volume del turno: è la premessa")
        let comando = try tattici(motore)[.giocatore]!.prossimoComando(stato: stato)
        XCTAssertEqual(comando, .muovi(sciame: cavalleria.id, percorso: [try XCTUnwrap(pagabili.first)]))
    }

    /// GLI OSTACOLI SPARSI (incarico 44). Chi avanza insieme ai suoi e si trova davanti un ostacolo non aveva in linea d'aria
    /// alcun passo che lo avvicinasse, e due schieramenti potevano guardarsi senza fine: lo scenario di prova, coi suoi tre
    /// ostacoli, restava aperto. Ora chi è fermo gira attorno, e con ogni disposizione la battaglia finisce.
    func test_con_gli_ostacoli_sparsi_nessuna_battaglia_resta_ferma() throws {
        let motore = MotoreBattaglia(valori: try valori())
        let mazzi: [[(String, Int64)]] = [[("fanteria_pesante", 12), ("fanteria_pesante", 12)], [("fanteria_leggera", 12), ("tiratori", 6)],
                                          [("fanteria_pesante", 6), ("cavalleria_manovrata", 6)]]
        var generatore = Casuale(seme: 44)
        for prova in 0..<24 {
            var ostacoli = Set<Cella>()
            while ostacoli.count < 3 + prova % 10 { ostacoli.insert(Cella(riga: 4 + generatore.sotto(4), colonna: 1 + generatore.sotto(10))) }
            var stato = try battaglia(motore.valori, giocatore: mazzi[prova % 3], avversario: mazzi[(prova / 3) % 3],
                                      primo: prova % 2 == 0 ? .giocatore : .avversario, ostacoli: ostacoli.sorted())
            XCTAssertNotNil(try gioca(&stato, motore), "prova \(prova): ferma al giro \(stato.giro), ostacoli \(ostacoli.sorted())")
        }
    }

    private struct Casuale {
        var stato: UInt64
        init(seme: UInt64) { stato = seme }
        mutating func sotto(_ n: Int) -> Int {
            stato = stato &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((stato >> 33) % UInt64(n))
        }
    }
}
