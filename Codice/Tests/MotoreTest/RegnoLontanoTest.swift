import XCTest
import Motore
import Dati
import Contenuti

/// IL REGNO LONTANO (01 §14.6.1–§14.6.5; progetto d'insieme §4.6; incarico 43; RDA-262): il terzo della fila, forte dove il
/// giocatore era più debole. La scelta si fissa una volta, e di lui si sa qualcosa di più a ogni passo. Presa la sua capitale la
/// partita è compiuta.
final class RegnoLontanoTest: XCTestCase {

    var valoriRegno: ValoriRegno!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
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

    /// Un fronte del giocatore su quel territorio, vinto per presa: con l'inverno è suo.
    private func prendi(_ territorio: IdentificatoreDati, _ stato: inout StatoRegno) {
        let esito = EsitoCampagna(fronte: territorio, anno: stato.anno, modo: .presa, vincitore: .giocatore, giornate: 30, battaglieVinte: 1,
                                  battagliePerse: 0, superstiti: .vuote)
        stato.frontiDellAnno.append(FronteDellAnno(territorio: territorio, attaccante: .giocatore, giornoDiApertura: 1, esito: esito))
    }

    /// Il giocatore confina con quel regno — uno: Moldar; due: il lontano —, ne ha vinti altrettanti e ha quelle acquisizioni.
    private func confina(dopo vinti: Int, con acquisizioni: [IdentificatoreDati] = [], fase: Fase = .arcaica,
                         territori: [IdentificatoreDati] = []) throws -> (StatoRegno, [EventoRegno]) {
        var stato = try motore.statoIniziale()
        stato.anno = 7 * vinti
        stato.fase = fase
        stato.regniVinti = vinti == 1 ? nil : vinti - 1
        stato.territoriPresi = valoriRegno.fronti(dopo: vinti - 1).map(\.identificatore).filter { valoriRegno.fronte($0)?.eLaCapitale != true || $0 != valoriRegno.frontiDelRegno(dopo: vinti - 1).last?.identificatore } + territori
        if !acquisizioni.isEmpty { stato.acquisizioni = acquisizioni }
        if vinti > 1 { stato.regnoAvversario?.identificatore = valoriRegno.altriRegni[vinti - 2].identificatore }
        prendi(try XCTUnwrap(valoriRegno.frontiDelRegno(dopo: vinti - 1).first(where: \.eLaCapitale)).identificatore, &stato)
        let eventi = avanti(.attendiInverno, &stato)
        return (stato, eventi)
    }

    private func lontano(_ eventi: [EventoRegno]) -> [EventoRegno] { eventi.filter { if case .regnoLontano = $0 { return true } else { return false } } }

    private func finoAllaPrimavera(_ stato: inout StatoRegno) { for _ in 1...MomentoDellAnno.stazioniInvernali { avanti(.prosegui, &stato) } }

    func test_con_moldar_si_sa_il_nome_e_poi_le_voci() throws {
        var (stato, eventi) = try confina(dopo: 1)
        XCTAssertEqual(lontano(eventi), [.regnoLontano(regno: "vereth", noto: .nome, ambito: nil)])
        XCTAssertNil(stato.specializzazione)
        finoAllaPrimavera(&stato)
        stato.frontiDellAnno = []
        // Con tre acquisizioni si fissa, in silenzio, con la primavera: dove ne ha meno; a parità, il primo dopo l'ultima acquisizione.
        stato.acquisizioni = ["cavalleria_montata", "ferro_ordinario", "corpo_permanente"]
        XCTAssertEqual(lontano(avanti(.attendiInverno, &stato)), [], "nulla di nuovo: di Moldar non ha preso nulla")
        finoAllaPrimavera(&stato)
        XCTAssertEqual(stato.specializzazione, .logisticaEVie)
        // Preso un territorio a Moldar, arrivano le voci; una volta sola.
        stato.frontiDellAnno = []
        prendi("colline", &stato)
        XCTAssertEqual(lontano(avanti(.attendiInverno, &stato)), [.regnoLontano(regno: "vereth", noto: .voci, ambito: .logisticaEVie)])
        finoAllaPrimavera(&stato)
        stato.frontiDellAnno = []
        // Chi rimedia dopo non la cambia (01 §14.6.3).
        stato.acquisizioni = ["cavalleria_montata", "ferro_ordinario", "corpo_permanente", "carico_animale", "macinatura_in_marcia"]
        XCTAssertEqual(lontano(avanti(.attendiInverno, &stato)), [])
        finoAllaPrimavera(&stato)
        XCTAssertEqual(stato.specializzazione, .logisticaEVie)
    }

    func test_confina_forte_dove_il_giocatore_era_debole() throws {
        let (stato, eventi) = try confina(dopo: 2, con: ["ferro_ordinario", "stazioni_e_staffette", "carico_animale", "corpo_permanente"], fase: .antica)
        XCTAssertTrue(eventi.contains(.regnoConfinante(regno: "vereth")))
        XCTAssertEqual(lontano(eventi), [.regnoLontano(regno: "vereth", noto: .certa, ambito: .montatureEMacchine)])
        XCTAssertFalse(eventi.contains { if case .partitaCompiuta = $0 { return true } else { return false } })
        let suo = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(suo.identificatore, "vereth")
        XCTAssertEqual(Array((suo.regno.acquisizioni ?? []).prefix(2)), ["cavalleria_montata", "macchina_da_tiro"])
        XCTAssertEqual(suo.riserva.formazioni.flatMap(\.composizione).filter { $0.archetipo == "macchina_tiro" }.reduce(0) { $0 + $1.atomi }, 4)
        XCTAssertEqual(motore.territoriAvversari(stato).map(\.identificatore), ["steppa", "laguna", "miniere", "gole", "rocca"])
        XCTAssertEqual(motore.quotaAvversaria(stato), valoriRegno.regnoLontano?.avversari.quotaEntrata)
    }

    /// Nessuno supera il tetto della sua epoca (01 §14.6.4): nella fase arcaica non ha ciò che la fase non ammette, né le
    /// truppe che ne vengono.
    func test_nella_fase_arcaica_non_ha_le_macchine() throws {
        let (stato, _) = try confina(dopo: 2)
        let suo = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(stato.specializzazione, .montatureEMacchine)
        XCTAssertEqual(suo.regno.acquisizioni, ["cavalleria_montata"])
        XCTAssertFalse(suo.regno.forze.formazioni.flatMap(\.composizione).contains { ["macchina_tiro", "tiratori"].contains($0.archetipo) })
    }

    func test_presa_la_sua_capitale_la_partita_e_compiuta_una_volta_sola() throws {
        var (stato, _) = try confina(dopo: 2)
        finoAllaPrimavera(&stato)
        stato.frontiDellAnno = []
        prendi("rocca", &stato)
        let eventi = avanti(.attendiInverno, &stato)
        XCTAssertTrue(eventi.contains(.partitaCompiuta(anno: stato.anno, regni: 3)))
        XCTAssertEqual(stato.registro.filter { $0.fatto == .partitaCompiuta }.count, 1)
        XCTAssertEqual(stato.territoriPresi?.count, 15)
        XCTAssertEqual(stato.regnoAvversario?.eVinto, true)
        XCTAssertTrue(lontano(eventi).isEmpty)
        finoAllaPrimavera(&stato)
        XCTAssertFalse(avanti(.attendiInverno, &stato).contains { if case .partitaCompiuta = $0 { return true } else { return false } })
    }

    /// Chi prende la capitale avversaria nell'anno in cui perde la patria non perde nulla: non c'è più un regno a cui passarlo.
    func test_la_capitale_presa_vale_piu_della_patria_perduta() throws {
        var (stato, _) = try confina(dopo: 2)
        finoAllaPrimavera(&stato)
        stato.frontiDellAnno = [FronteDellAnno(territorio: "patria", attaccante: .avversario, giornoDiApertura: 1, esito: EsitoCampagna(
            fronte: "patria", anno: stato.anno, modo: .presa, vincitore: .avversario, giornate: 20, battaglieVinte: 0, battagliePerse: 1, superstiti: .vuote))]
        prendi("rocca", &stato)
        XCTAssertTrue(avanti(.attendiInverno, &stato).contains { if case .partitaCompiuta = $0 { return true } else { return false } })
        XCTAssertEqual(stato.territoriPresi?.count, 15)
    }

    func test_si_codifica_e_ha_la_sua_impronta() throws {
        let (stato, _) = try confina(dopo: 2)
        let riletto = try JSONDecoder().decode(StatoRegno.self, from: JSONEncoder().encode(stato))
        XCTAssertEqual(riletto.specializzazione, .montatureEMacchine)
        XCTAssertEqual(riletto.notoDelLontano, .certa)
        XCTAssertEqual(riletto.impronta(), stato.impronta())
        var altro = stato; altro.specializzazione = .economiaMilitare
        XCTAssertNotEqual(altro.impronta(), stato.impronta())
        altro = stato; altro.notoDelLontano = .voci
        XCTAssertNotEqual(altro.impronta(), stato.impronta())
        let nuovo = String(decoding: try JSONEncoder().encode(try motore.statoIniziale()), as: UTF8.self)
        XCTAssertFalse(nuovo.contains("specializzazione") || nuovo.contains("notoDelLontano"))
    }
}
