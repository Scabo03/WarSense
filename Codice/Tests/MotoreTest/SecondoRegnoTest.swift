import XCTest
import Motore
import Dati
import Contenuti

/// IL SECONDO REGNO (01 §14.6.1; progetto d'insieme §4.5, §4.6, §5.2; incarico 42; RDA-253, RDA-254): presa la capitale del
/// primo, con l'inverno il giocatore confina con Moldar, che ha i suoi territori, i suoi ufficiali, le sue forze, e un governo
/// che attacca anche ciò che non è mai stato suo.
final class SecondoRegnoTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                 archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                 assetti: valori.assetti)
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    // MARK: - Attrezzi

    /// Applica il comando e, se apre una schermata, gli ordini del governo avversario.
    @discardableResult
    private func avanti(_ comando: ComandoRegno, _ stato: inout StatoRegno, riga: UInt = #line) -> [EventoRegno] {
        XCTAssertNil(motore.valida(comando, stato: stato).motivo, "\(comando)", line: riga)
        let (nuovo, eventi, _) = motore.applicaConIlGoverno(comando, stato: stato)
        stato = nuovo
        return eventi
    }

    private func finoAllaPrimavera(_ stato: inout StatoRegno) {
        for _ in 1...MomentoDellAnno.stazioniInvernali { avanti(.prosegui, &stato) }
    }

    /// L'esito di un fronte: chi vi era del giocatore torna com'era; dell'avversario torna ciò che si dice.
    private func esito(_ territorio: IdentificatoreDati, _ stato: StatoRegno, modo: ConclusioneCampagna.Modo,
                       vince: Parte?, giornate: Int = 20, restaIlPresidio: Bool = true, vinte: Int = 0,
                       tornaLaRiserva: Bool = true) throws -> EsitoCampagna {
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        let tornano = stato.forze.formazioni.filter { $0.fronte == territorio }.map {
            FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione)
        }
        let attaccava = stato.fronteAperto(su: territorio)?.attaccante
        let presidio = attaccava == .giocatore && restaIlPresidio ? avversario.forze(sul: territorio).formazioni : []
        let riserva = avversario.riservaSulFronte == territorio && tornaLaRiserva
            ? avversario.riservaPartita(per: territorio).formazioni : []
        return EsitoCampagna(fronte: territorio, anno: stato.anno, modo: modo, vincitore: vince, giornate: giornate,
                             battaglieVinte: vinte, battagliePerse: 0,
                             superstiti: .sciami(formazioni: tornano, prossimoNome: 0),
                             superstitiAvversari: .sciami(formazioni: presidio, prossimoNome: 0),
                             conoscenza: .nessuna,
                             riservaAvversaria: .sciami(formazioni: riserva, prossimoNome: 0))
    }

    /// Il giocatore apre un fronte e lo decide prendendo il quartier generale: tornano i suoi; dell'avversario
    /// sopravvivono il presidio e la riserva che vi era accorsa, che da ora sono la sua riserva.
    private func prendi(_ territorio: IdentificatoreDati, _ stato: inout StatoRegno, giornate: Int = 20,
                        riga: UInt = #line) throws {
        avanti(.apriCampagna(fronte: territorio), &stato, riga: riga)
        let vinto = try esito(territorio, stato, modo: .presa, vince: .giocatore, giornate: giornate)
        _ = motore.applicaEsito(vinto, in: &stato)
    }

    private func rendita(_ territorio: IdentificatoreDati) -> Riserve {
        Riserve(valoriRegno.fronte(territorio)?.rendita ?? [:])
    }

    /// Il regno al primo inverno in cui confina con Moldar: la capitale del primo è presa.
    private func confinaConMoldar() throws -> (stato: StatoRegno, eventi: [EventoRegno]) {
        var stato = try motore.statoIniziale()
        stato.territoriPresi = ["guado", "selva"]
        for nome in stato.regnoAvversario!.unita(sul: "guado").union(stato.regnoAvversario!.unita(sul: "selva")) { stato.regnoAvversario!.presidi[nome] = nil }
        try prendi("capitale", &stato, giornate: 90)
        let eventi = avanti(.attendiInverno, &stato)
        return (stato, eventi)
    }

    func test_presa_la_capitale_con_l_inverno_confina_il_regno_seguente() throws {
        let (stato, eventi) = try confinaConMoldar()
        let moldar = valoriRegno.altriRegni[0]
        XCTAssertTrue(eventi.contains(.regnoConfinante(regno: "moldar")))
        XCTAssertTrue(eventi.contains { if case .territoriCambiati(_, _, true) = $0 { return true } else { return false } }, "il primo è vinto")
        let fatti = stato.registro.map(\.fatto)
        let vinto = try XCTUnwrap(fatti.firstIndex(of: .regnoAvversarioVinto)), confina = try XCTUnwrap(fatti.firstIndex(of: .regnoConfinante(regno: "moldar")))
        XCTAssertLessThan(vinto, confina)
        XCTAssertEqual(stato.regniVinti, 1)
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        XCTAssertEqual(avversario.identificatore, "moldar")
        XCTAssertFalse(avversario.eVinto)
        XCTAssertEqual(motore.territoriAvversari(stato).map(\.identificatore), moldar.fronti.map(\.identificatore))
        XCTAssertEqual(Set(stato.territoriPresi ?? []), Set(valoriRegno.fronti.map(\.identificatore)), "quelli del primo sono del giocatore")
        for fronte in moldar.fronti { XCTAssertGreaterThan(avversario.forze(sul: fronte.identificatore).consistenzaInArmi.misura, 0, fronte.identificatore) }
        XCTAssertGreaterThan(avversario.riserva.consistenzaInArmi.misura, 0)
        // Vive il suo primo inverno: la rendita dei suoi territori, con la sua quota, e le notizie che lo dicono.
        XCTAssertEqual(motore.quotaAvversaria(stato), moldar.avversari.quotaEntrata, "alla difficoltà media")
        XCTAssertEqual(stato.notizie.map(\.fronte), moldar.fronti.map(\.identificatore) + [Notizia.riserva])
    }

    func test_si_attaccano_i_suoi_confini_e_la_sua_capitale_dall_interno() throws {
        var (stato, _) = try confinaConMoldar()
        finoAllaPrimavera(&stato)
        XCTAssertEqual(Set(motore.territoriAttaccabili(stato).map(\.identificatore)), ["colline", "delta", "altopiano"])
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "citta_alta"), stato: stato).motivo, .territorioNonRaggiungibile)
        // Prima che confini, i suoi territori non si conoscono.
        XCTAssertEqual(motore.valida(.apriCampagna(fronte: "colline"), stato: try motore.statoIniziale()).motivo, .fronteIgnoto)
        XCTAssertEqual(motore.mondo(try motore.statoIniziale()), valoriRegno.fronti)
    }

    /// Il governo di Moldar attacca già alla prima primavera un territorio che non è mai stato suo, e comincia da quello che
    /// non ha una fortezza; quello del primo regno riprende soltanto ciò che ha perduto.
    func test_il_suo_governo_attacca_cio_che_non_e_mai_stato_suo_e_scansa_le_fortezze() throws {
        var (stato, _) = try confinaConMoldar()
        let attacca = valoriRegno.altriRegni[0].attacca
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), attacca[0])
        stato.opere = [OperaCostruita(opera: .fortezza, territorio: attacca[0])]
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), attacca[1])
        stato.opere = attacca.map { OperaCostruita(opera: .fortezza, territorio: $0) }
        XCTAssertEqual(motore.bersaglioDelGoverno(stato), attacca[0], "se ce l'hanno tutti, il primo")
        stato.opere = nil
        var conUnoDeiSuoi = stato
        conUnoDeiSuoi.territoriPresi?.insert("delta", at: 0)
        XCTAssertEqual(motore.bersaglioDelGoverno(conUnoDeiSuoi), "delta", "prima ciò che ha perduto")
        finoAllaPrimavera(&stato)
        let aperto = try XCTUnwrap(stato.frontiAperti.first)
        XCTAssertEqual(aperto.territorio, attacca[0])
        XCTAssertEqual(aperto.attaccante, .avversario)
        let scenario = try PonteRegnoCampagna.scenario(delFronte: MotoreRegno.base(del: try XCTUnwrap(valoriRegno.fronte(aperto.territorio))),
                                                       fronte: aperto.territorio, regno: stato, valoriRegno: valoriRegno, valori: valoriCampagna)
        XCTAssertEqual(scenario.regole?.ufficiale, "brannek", "lo comanda l'ufficiale della sua riserva")
        // Se lo prende è suo, e lo comanda ancora lui; e da lì il giocatore lo può riattaccare.
        _ = motore.applicaEsito(try esito(aperto.territorio, stato, modo: .presa, vince: .avversario), in: &stato)
        avanti(.attendiInverno, &stato)
        XCTAssertFalse(stato.possiede(attacca[0]))
        XCTAssertTrue(motore.territoriAvversari(stato).contains { $0.identificatore == attacca[0] })
        XCTAssertEqual(MotoreRegno.ufficiale(del: attacca[0], regno: stato, valori: valoriRegno), "brannek")
        // Il primo regno, che non ha perduto nulla, non attacca nessuno.
        XCTAssertNil(motore.bersaglioDelGoverno(try motore.statoIniziale()))
    }

    /// Un regno vinto con una build che non aveva altro dopo di lui: il primo inverno che si gioca, confina il secondo.
    func test_chi_aveva_gia_vinto_confina_col_secondo_al_primo_inverno() throws {
        let tutti = valoriRegno!
        valoriRegno.altriRegni = []
        motore = MotoreRegno.delGioco(valori: valoriRegno)
        var (stato, eventi) = try confinaConMoldar()
        XCTAssertFalse(eventi.contains(.regnoConfinante(regno: "moldar")))
        XCTAssertEqual(stato.regnoAvversario?.eVinto, true)
        XCTAssertNil(stato.regniVinti)
        finoAllaPrimavera(&stato)
        valoriRegno = tutti
        motore = MotoreRegno.delGioco(valori: valoriRegno)
        eventi = avanti(.attendiInverno, &stato)
        XCTAssertTrue(eventi.contains(.regnoConfinante(regno: "moldar")))
        XCTAssertEqual(stato.regnoAvversario?.identificatore, "moldar")
    }

    /// Presa anche la sua capitale non resta nessuno: è vinto com'era vinto l'unico.
    func test_vinto_l_ultimo_non_resta_nessuno() throws {
        valoriRegno.altriRegni.removeLast() // il regno lontano ha le sue prove (`RegnoLontanoTest`; incarico 43)
        motore = MotoreRegno.delGioco(valori: valoriRegno)
        var (stato, _) = try confinaConMoldar()
        finoAllaPrimavera(&stato)
        for fronte in stato.frontiAperti { _ = motore.applicaEsito(try esito(fronte.territorio, stato, modo: .annientamento, vince: .giocatore), in: &stato) }
        stato.territoriPresi?.append("valico")
        try prendi("citta_alta", &stato, giornate: 90)
        let eventi = avanti(.attendiInverno, &stato)
        XCTAssertFalse(eventi.contains { if case .regnoConfinante = $0 { return true } else { return false } })
        XCTAssertEqual(stato.regnoAvversario?.eVinto, true)
        XCTAssertEqual(stato.regniVinti, 1)
        XCTAssertEqual(stato.territoriPresi?.count, 10)
        XCTAssertEqual(motore.rendita(di: stato), valoriRegno.tuttiIFronti.reduce(Riserve(valoriRegno.renditaAnnua)) { $0 + rendita($1.identificatore) })
    }

    func test_il_regno_che_confina_si_codifica_e_ha_la_sua_impronta() throws {
        let (stato, _) = try confinaConMoldar()
        let riletto = try JSONDecoder().decode(StatoRegno.self, from: JSONEncoder().encode(stato))
        XCTAssertEqual(riletto.impronta(), stato.impronta())
        XCTAssertEqual(riletto.regnoAvversario?.identificatore, "moldar")
        var altro = stato
        altro.regniVinti = nil
        XCTAssertNotEqual(altro.impronta(), stato.impronta())
        let nuovo = String(decoding: try JSONEncoder().encode(try motore.statoIniziale()), as: UTF8.self)
        XCTAssertFalse(nuovo.contains("regniVinti") || nuovo.contains("moldar"), "chi confina col primo conserva la codifica di prima")
    }
}
