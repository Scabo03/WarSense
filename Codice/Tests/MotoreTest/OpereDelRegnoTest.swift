import XCTest
@testable import Motore
import Dati
import Contenuti

/// LE OPERE PERMANENTI NEL REGNO (01 §5.14.2, §5.14.3; incarico 42; RDA-250): si ordinano su un territorio proprio alla prima
/// schermata dell'inverno, ci sono in primavera, seguono il territorio, e il fronte le trova. Lo fa anche il governo
/// avversario, sull'interno.
final class OpereDelRegnoTest: XCTestCase {

    private var valori: ValoriDiGioco!
    private var valoriRegno: ValoriRegno!
    private var valoriCampagna: ValoriCampagna!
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

    private func comando(_ territorio: IdentificatoreDati) -> ComandoRegno { .ordina(voce: "fortezza", bersaglio: .territorio(territorio)) }

    /// Un regno al primo inverno, con quei territori e di che costruire.
    private func inverno(con territori: [IdentificatoreDati]) throws -> StatoRegno {
        var stato = try motore.statoIniziale()
        stato.territoriPresi = territori
        stato = motore.applicaConIlGoverno(.attendiInverno, stato: stato).0
        stato.riserve = Riserve(["denaro": 300, "uomini": 50, "metalli": 50, "materiale": 90, "animali": 20])
        return stato
    }

    func test_si_costruisce_su_un_territorio_proprio_alla_prima_schermata_e_c_e_in_primavera() throws {
        var stato = try inverno(con: ["guado", "istmo"])
        let voce = try XCTUnwrap(valoriRegno.voce("fortezza"))
        XCTAssertEqual(motore.bersagli(di: voce, stato: stato), [.territorio("guado"), .territorio("istmo")])
        XCTAssertEqual(motore.valida(.ordina(voce: "fortezza", bersaglio: nil), stato: stato).motivo, .bersaglioMancante)
        XCTAssertEqual(motore.valida(comando("selva"), stato: stato).motivo, .bersaglioNonAmmesso, "non è suo")
        let (ordinato, eventi) = motore.applica(comando("guado"), stato: stato)
        guard case .lavoroOrdinato("fortezza", let costo, .primavera, .some(.territorio("guado"))) = eventi.first else { return XCTFail("\(eventi)") }
        XCTAssertEqual([costo[.denaro], costo[.materiale], costo[.uomini]], [20, 30, 0])
        XCTAssertEqual(motore.valida(comando("guado"), stato: ordinato).motivo, .operaGiaPresente)
        stato = motore.applica(.prosegui, stato: ordinato).0
        XCTAssertEqual(motore.valida(comando("istmo"), stato: stato).motivo, .invernoNonBasta, "chiede tutto l'inverno")
        var detti: [EventoRegno] = []
        while stato.momento.eInverno { let (n, e) = motore.applica(.prosegui, stato: stato); stato = n; detti += e }
        XCTAssertTrue(stato.ce(.fortezza, su: "guado"))
        XCTAssertTrue(detti.contains(.operaCompiuta(opera: .fortezza, territorio: "guado", dellAvversario: false)))
        XCTAssertTrue(stato.registro.contains { $0.fatto == .operaCompiuta(opera: .fortezza, territorio: "guado", dellAvversario: false) })
    }

    /// La capitale e poi l'interno, uno per inverno e se gli resta di che reclutare; il confine mai; e al giocatore lo si dice.
    func test_il_governo_avversario_fortifica_l_interno_uno_per_inverno() throws {
        var stato = try motore.statoIniziale()
        var compiute: [[IdentificatoreDati]] = []
        // Il primo inverno senza denaro in più: chi mantiene tutto l'esercito non ha di che costruire, e prima recluta.
        for denaro in [0, 200, 200, 200] {
            stato.regnoAvversario?.regno.riserve[.denaro] += denaro
            stato = motore.applicaConIlGoverno(.attendiInverno, stato: stato).0
            var quest: [IdentificatoreDati] = []
            while stato.momento.eInverno {
                let (nuovo, eventi, _) = motore.applicaConIlGoverno(.prosegui, stato: stato)
                stato = nuovo
                for case .operaCompiuta(_, let territorio, true) in eventi { quest.append(territorio) }
            }
            compiute.append(quest)
        }
        XCTAssertEqual(compiute, [[], ["capitale"], ["selva"], []])
        XCTAssertEqual(stato.opere?.count, 2)
    }

    /// Il fronte trova la fortezza nel sito della sua mappa, di chi possiede il territorio, con la guarnigione dei valori; e
    /// ogni mappa di un fronte del gioco ne ha uno.
    func test_il_fronte_trova_la_fortezza_di_chi_possiede_il_territorio() throws {
        for fronte in valoriRegno.fronti {
            let base = MotoreRegno.base(del: fronte)
            let mappa = try XCTUnwrap(valoriCampagna.mappe[fronte.mappa])
            let sito = try XCTUnwrap(mappa.piazzaforte, "\(fronte.identificatore) non ha un sito")
            var stato = try motore.statoIniziale()
            XCTAssertNil(PonteRegnoCampagna.fortezza(su: fronte.identificatore, base: base, regno: stato, valori: valoriCampagna))
            stato.opere = [OperaCostruita(opera: .fortezza, territorio: fronte.identificatore)]
            for parte in Parte.allCases {
                stato.territoriPresi = parte == .giocatore ? [fronte.identificatore] : []
                let fortezza = try XCTUnwrap(PonteRegnoCampagna.fortezza(su: fronte.identificatore, base: base, regno: stato, valori: valoriCampagna))
                XCTAssertEqual(fortezza.casella, Cella(riga: sito.riga, colonna: sito.colonna))
                XCTAssertEqual(fortezza.parte, parte, "segue il territorio (01 §5.14.3.4)")
                XCTAssertEqual(fortezza.guarnigione?.reduce(0) { $0 + $1.atomi }, valoriCampagna.fortezza?.guarnigione.reduce(0) { $0 + $1.atomi })
            }
        }
    }

    /// Le opere entrano nell'impronta, e chi non ne ha conserva la codifica di prima.
    func test_le_opere_si_codificano_e_un_regno_senza_non_le_nomina() throws {
        var stato = try motore.statoIniziale()
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(stato), as: UTF8.self).contains("opere"))
        let prima = stato.impronta()
        stato.opere = [OperaCostruita(opera: .fortezza, territorio: "guado")]
        XCTAssertNotEqual(stato.impronta(), prima)
        let riletto = try JSONDecoder().decode(StatoRegno.self, from: JSONEncoder().encode(stato))
        XCTAssertEqual(riletto.opere, stato.opere)
        XCTAssertEqual(riletto.impronta(), stato.impronta())
    }
}
