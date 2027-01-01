import XCTest
@testable import Motore
@testable import Dati
import Contenuti
import Verifica

/// LE ACQUISIZIONI DEL REGNO (01 §2.6, §2.8.2; progetto d'insieme §6.5; incarico 41; RDA-245): si ordinano d'inverno, valgono
/// dalla primavera e per sempre, cambiano costi, tempi e rifornimenti, e le compra anche il governo avversario.
final class AcquisizioniTest: XCTestCase {

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!
    private var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
        // Anni di pace: chi marcia sulla patria (incarico 43) ha le sue prove in `PatriaAttaccataTest`.
        valoriRegno.patria = nil
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    /// Un inverno ricco: il regno del gioco alla prima schermata, con riserve per comprare tutto.
    private func inverno() throws -> StatoRegno {
        var stato = motore.applica(.attendiInverno, stato: try motore.statoIniziale()).0
        for risorsa in Risorsa.allCases { stato.riserve[risorsa] = 5000 }
        return stato
    }

    private func allaPrimavera(_ stato: StatoRegno) -> (StatoRegno, [EventoRegno]) {
        var stato = stato, eventi: [EventoRegno] = []
        while stato.momento.eInverno {
            let (nuovo, ev) = motore.applica(.prosegui, stato: stato)
            stato = nuovo; eventi += ev
        }
        return (stato, eventi)
    }

    /// Una per ambito nella fase con cui si comincia, e nessuna tocca portata, passo o danno (01 §2.5.1, §2.8.2.1).
    func test_01_2_8_2_1_nella_fase_arcaica_c_e_un_acquisizione_per_ambito() throws {
        let acquisizioni = try XCTUnwrap(valoriRegno.acquisizioni)
        let arcaiche = acquisizioni.elenco.filter { $0.fase == .arcaica }
        XCTAssertEqual(Set(arcaiche.map(\.ambito)), Set(AmbitoDiAvanzamento.allCases))
        XCTAssertEqual(arcaiche.count, AmbitoDiAvanzamento.allCases.count)
        XCTAssertEqual(Set(acquisizioni.ordineDelGoverno), Set(acquisizioni.elenco.map(\.identificatore)), "il governo le compra tutte, nel suo ordine")
    }

    func test_si_ordina_una_volta_vale_dalla_primavera_e_resta() throws {
        let stato = try inverno()
        for acquisizione in try XCTUnwrap(valoriRegno.acquisizioni).elenco where acquisizione.fase <= stato.fase {
            let comando = ComandoRegno.ordina(voce: acquisizione.identificatore, bersaglio: nil)
            guard case .valido(let costo) = motore.valida(comando, stato: stato) else { return XCTFail(acquisizione.identificatore) }
            XCTAssertGreaterThan(costo[.denaro], 0)
            var (dopo, eventi) = motore.applica(comando, stato: stato)
            XCTAssertEqual(dopo.riserve[.denaro], stato.riserve[.denaro] - costo[.denaro])
            guard case .lavoroOrdinato(_, _, let pronto, _) = eventi.first else { return XCTFail() }
            XCTAssertEqual(pronto, .primavera)
            XCTAssertNil(dopo.acquisizioni, "non vale ancora")
            XCTAssertEqual(motore.valida(comando, stato: dopo).motivo, .acquisizioneGiaPresa)
            (dopo, eventi) = allaPrimavera(dopo)
            XCTAssertEqual(dopo.acquisizioni, [acquisizione.identificatore])
            XCTAssertTrue(eventi.contains(.acquisizioneCompiuta(acquisizione: acquisizione.identificatore, dellAvversario: false)))
            var anno2 = motore.applica(.attendiInverno, stato: dopo).0
            anno2.riserve[.denaro] = 5000
            XCTAssertEqual(motore.valida(comando, stato: anno2).motivo, .acquisizioneGiaPresa)
            XCTAssertEqual(allaPrimavera(anno2).0.acquisizioni, [acquisizione.identificatore], "non si perde")
        }
    }

    /// Che cosa cambia ciascuna, coi numeri dei valori.
    func test_ciascuna_cambia_cio_che_dichiara() throws {
        let stato = try inverno()
        func con(_ quale: IdentificatoreDati) -> StatoRegno { var s = stato; s.acquisizioni = [quale]; return s }
        let pesante = try XCTUnwrap(valoriRegno.voce("leva_fanteria_pesante")), cavalleria = try XCTUnwrap(valoriRegno.voce("leva_cavalleria_manovrata"))
        func costo(_ voce: VoceDelRegno, _ s: StatoRegno) throws -> Riserve { try XCTUnwrap(motore.costo(di: voce, bersaglio: nil, stato: s)) }
        XCTAssertEqual(try costo(pesante, con("ferro_ordinario"))[.metalli], try costo(pesante, stato)[.metalli] / 2)
        XCTAssertEqual(try costo(pesante, con("ferro_ordinario"))[.denaro], try costo(pesante, stato)[.denaro], "soltanto i metalli")
        XCTAssertEqual(try costo(cavalleria, con("cavalleria_montata"))[.denaro], try costo(cavalleria, stato)[.denaro] * 3 / 4)
        XCTAssertEqual(try costo(pesante, con("cavalleria_montata")), try costo(pesante, stato), "soltanto la cavalleria")
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        let chiamata = try XCTUnwrap(PonteRegnoCampagna.chiamata(di: stato.forze.formazioni[0].nome, forze: stato.forze, giornoDelFronte: 3,
                                                                 valoriRegno: valoriRegno, acquisite: ["stazioni_e_staffette"], sul: "guado"))
        XCTAssertEqual(chiamata.giorno, 3 + viaggio - 2)
        XCTAssertEqual(motore.giorniDiViveriInPiu(con("carico_animale")), 3)
        XCTAssertNil(motore.giorniDiViveriInPiu(stato))
        XCTAssertEqual(valoriRegno.mantenimento(con: ["corpo_permanente"]).quotaPerMisura, Scalato(millesimi: 800))
        // Il mantenimento dell'inverno seguente lo mostra.
        func quota(_ acquisite: [IdentificatoreDati]?) -> Int {
            var s = allaPrimavera(stato).0; s.acquisizioni = acquisite
            return motore.applica(.attendiInverno, stato: s).0.mantenimento[.denaro]
        }
        XCTAssertLessThan(quota(["corpo_permanente"]), quota(nil))
    }

    /// Il governo avversario acquisisce con le stesse regole: una per inverno, nel suo ordine, se gli resta di che
    /// reclutare; e quando la capacità è compiuta il giocatore lo sente.
    func test_il_governo_avversario_acquisisce_nel_suo_ordine_e_si_sente() throws {
        var stato = try motore.statoIniziale()
        // Con l'esercito con cui comincia il suo regno mantiene uomini e non gli resta altro: acquisisce quando la guerra
        // gliene ha tolti. Qui, metà.
        func meta(_ forze: ForzeDelRegno) -> ForzeDelRegno {
            .sciami(formazioni: forze.formazioni.map { f in
                var g = f
                g.composizione = f.composizione.map { Reparto(archetipo: $0.archetipo, atomi: max(1, $0.atomi / 2)) }
                return g
            }, prossimoNome: 0)
        }
        let ridotte = meta(try XCTUnwrap(stato.regnoAvversario).regno.forze)
        stato.regnoAvversario?.regno.forze = ridotte
        var sentite: [IdentificatoreDati] = []
        for _ in 1...8 {
            stato = motore.applicaConIlGoverno(.attendiInverno, stato: stato).0
            while stato.momento.eInverno {
                let (nuovo, eventi, ordini) = motore.applicaConIlGoverno(.prosegui, stato: stato)
                XCTAssertFalse(ordini.contains { ordine in valoriRegno.acquisizione(ordine.voce) != nil }, "soltanto nella prima schermata")
                for case .acquisizioneCompiuta(let quale, true) in eventi { sentite.append(quale) }
                stato = nuovo
            }
        }
        let ordine = try XCTUnwrap(valoriRegno.acquisizioni).ordineDelGoverno
        XCTAssertGreaterThanOrEqual(sentite.count, 2)
        XCTAssertEqual(sentite, Array(ordine.prefix(sentite.count)))
        XCTAssertEqual(stato.regnoAvversario?.regno.acquisizioni, sentite)
        XCTAssertNil(stato.acquisizioni, "sono sue, non del giocatore")
    }

    /// Le capacità dell'avversario valgono sul fronte come quelle del giocatore: la riserva arriva prima, e i suoi
    /// portano più viveri.
    func test_cio_che_l_avversario_ha_acquisito_vale_sul_fronte() throws {
        let stato = try motore.statoIniziale()
        var avanzato = stato
        avanzato.regnoAvversario?.regno.acquisizioni = ["stazioni_e_staffette", "carico_animale"]
        func scenario(_ s: StatoRegno) throws -> ScenarioCampagna {
            try PonteRegnoCampagna.scenario(delFronte: MotoreRegno.base(del: try XCTUnwrap(valoriRegno.fronte("guado"))), fronte: "guado",
                                            regno: s, valoriRegno: valoriRegno, valori: valoriCampagna)
        }
        let prima = try scenario(stato), dopo = try scenario(avanzato)
        let riserva: (ScenarioCampagna) -> Int? = { $0.arriviAvversari.first { $0.riserva == true }?.giorno }
        XCTAssertEqual(try XCTUnwrap(riserva(dopo)), try XCTUnwrap(riserva(prima)) - 2)
        XCTAssertNil(prima.regole?.viveriAvversari)
        XCTAssertEqual(dopo.regole?.viveriAvversari, 3)
        let campagna = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
        let fronte = try FabbricaCampagna.crea(scenario: dopo, valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let base = try XCTUnwrap(valoriCampagna.viveri).autonomia
        XCTAssertEqual(campagna.autonomia(di: .avversario, stato: fronte), base + 3)
        XCTAssertEqual(campagna.autonomia(di: .giocatore, stato: fronte), base)
    }

    func test_la_sonda_riferisce_le_acquisizioni_fuori_regola() throws {
        let sonda = SondaInvariantiRegno()
        let prima = try inverno()
        let codice = "acquisizione_fuori_regola"
        func codici(_ dopo: StatoRegno) -> Set<String> {
            Set(sonda.controlla(prima: prima, dopo: dopo, passo: .stazioneSuccessiva,
                                giornateOperative: valoriRegno.giornateOperative, valori: valoriRegno).map(SondaInvariantiRegno.codice(di:)))
        }
        let vero = motore.applica(.prosegui, stato: prima).0
        XCTAssertFalse(codici(vero).contains(codice))
        var regalata = vero
        regalata.acquisizioni = ["corpo_permanente"]
        XCTAssertTrue(codici(regalata).contains(codice), "avuta senza averla ordinata")
        var avversaria = vero
        avversaria.regnoAvversario?.regno.acquisizioni = ["corpo_permanente"]
        XCTAssertTrue(codici(avversaria).contains(codice), "vale anche per il regno avversario")
    }

    /// I valori incoerenti si rifiutano: un effetto che fa pagare di più, una voce che manca, un viaggio che sparisce.
    func test_le_acquisizioni_incoerenti_sono_rifiutate() throws {
        let buone = try XCTUnwrap(valoriRegno.acquisizioni)
        func rifiuta(_ modifica: (inout [Acquisizione]) -> Void, _ perche: String) throws {
            var elenco = buone.elenco
            modifica(&elenco)
            var guasti = valoriRegno!
            guasti.acquisizioni = ValoriAcquisizioni(baseCosto: buone.baseCosto, elenco: elenco,
                                                     ordineDelGoverno: [], denaroPerLeLeve: buone.denaroPerLeLeve)
            XCTAssertThrowsError(try CaricatoreRegno.valida(guasti, archetipiNoti: Set(valori.archetipi.keys),
                                                            miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti), perche)
        }
        func con(_ effetto: EffettoDellAcquisizione) -> (inout [Acquisizione]) -> Void {
            { $0[0] = Acquisizione(identificatore: $0[0].identificatore, ambito: $0[0].ambito, fase: $0[0].fase, effetto: effetto) }
        }
        try rifiuta(con(.mantenimento(quota: .uno)), "non cambia nulla")
        try rifiuta(con(.viaggioPiuBreve(giornate: valoriRegno.giornateDiViaggio ?? 0)), "nessuna giornata di viaggio")
        try rifiuta(con(.costoDellaLeva(voce: "addestramento_mirato", quota: Scalato(millesimi: 500))), "non è una leva")
        try rifiuta({ $0.removeLast() }, "una voce che compra ciò che non c'è")
    }
}
