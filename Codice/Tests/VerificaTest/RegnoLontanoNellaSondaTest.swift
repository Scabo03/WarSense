import XCTest
@testable import Verifica
import Motore
import Dati
import Contenuti

/// LA SONDA SORVEGLIA IL REGNO LONTANO E LA PATRIA (incarico 43; RDA-261, RDA-262): ogni guasto di proposito è riferito.
final class RegnoLontanoNellaSondaTest: XCTestCase {

    private var valori: ValoriRegno!
    private var motore: MotoreRegno!

    override func setUpWithError() throws {
        let gioco = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valori = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(gioco.archetipi.keys),
                                            miglioramentiNoti: Set(gioco.miglioramenti.keys), assetti: gioco.assetti)
        motore = MotoreRegno.delGioco(valori: valori)
    }

    /// La primavera dell'anno tre, con la patria attaccata e la specializzazione fissata: lo stato prima e dopo l'ultimo passo.
    private func laPrimavera() throws -> (prima: StatoRegno, dopo: StatoRegno) {
        var stato = try motore.statoIniziale(), prima = stato
        stato.acquisizioni = ["ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette"]
        while stato.anno < 3 {
            stato = motore.applicaConIlGoverno(.attendiInverno, stato: stato).0
            for _ in 1...MomentoDellAnno.stazioniInvernali { prima = stato; stato = motore.applicaConIlGoverno(.prosegui, stato: stato).0 }
            if stato.anno < 3 { stato.specializzazione = nil }
        }
        return (prima, stato)
    }

    private func riferite(_ prima: StatoRegno, _ dopo: StatoRegno) -> Set<String> {
        Set(SondaInvariantiRegno().controlla(prima: prima, dopo: dopo, passo: .primavera(quotaRiporto: valori.quotaRiporto, entrata: prima.entrataDellAnno),
                                             giornateOperative: valori.giornateOperative, valori: valori).map(SondaInvariantiRegno.codice(di:)))
    }

    func test_la_primavera_vera_non_ha_violazioni_e_ogni_guasto_e_riferito() throws {
        let (prima, dopo) = try laPrimavera()
        XCTAssertEqual(dopo.frontiAperti.map(\.territorio), ["patria"])
        XCTAssertEqual(dopo.specializzazione, .economiaMilitare)
        XCTAssertEqual(riferite(prima, dopo), [])
        let codice = "lontano_fuori_regola"
        var guasto = dopo; guasto.specializzazione = .armiEProtezioni
        XCTAssertTrue(riferite(prima, guasto).contains(codice), "non è l'ambito in cui il giocatore ne ha meno")
        var fissata = prima; fissata.specializzazione = .logisticaEVie
        XCTAssertTrue(riferite(fissata, dopo).contains(codice), "fissata, non cambia (01 §14.6.3)")
        var nota = prima; nota.notoDelLontano = .certa
        XCTAssertTrue(riferite(nota, dopo).contains(codice), "ciò che si sa non si dimentica")
        // La patria attaccata da chi ha perduto un territorio, o con le regole di prima, è un fronte fuori regola.
        var perduto = dopo; perduto.territoriPresi = ["istmo"]
        XCTAssertTrue(riferite(prima, perduto).contains("fronte_fuori_regola"))
        var diPrima = dopo; diPrima.edizione = 2
        XCTAssertTrue(riferite(prima, diPrima).contains("fronte_fuori_regola"))
    }

    /// Chi ha perduto la patria perde il territorio preso per ultimo: la sonda lo riconta.
    func test_la_sonda_riconta_il_territorio_perduto_con_la_patria() throws {
        var (_, stato) = try laPrimavera()
        stato.territoriPresi = ["istmo", "guado"]
        let esito = EsitoCampagna(fronte: "patria", anno: stato.anno, modo: .presa, vincitore: .avversario, giornate: 20, battaglieVinte: 0,
                                  battagliePerse: 0, superstiti: .vuote, superstitiAvversari: .vuote, conoscenza: .nessuna,
                                  riservaAvversaria: stato.regnoAvversario!.riservaPartita(per: "patria"))
        let prima = stato
        _ = motore.applicaEsito(esito, in: &stato)
        let sonda = SondaInvariantiRegno()
        XCTAssertEqual(sonda.controllaIlRitornoAvversario(prima: prima, dopo: stato, esito: esito, valori: valori).map(SondaInvariantiRegno.codice(di:)), [])
        var presidiata = stato
        let uno = try XCTUnwrap(stato.regnoAvversario?.riserva.nomiDelleUnita.first)
        presidiata.regnoAvversario?.presidi[uno] = "patria"
        XCTAssertFalse(sonda.controllaIlRitornoAvversario(prima: prima, dopo: presidiata, esito: esito, valori: valori).isEmpty, "la patria non si presidia")
        let (dopo, eventi) = motore.applica(.attendiInverno, stato: stato)
        var entrata = Riserve()
        for evento in eventi { if case .invernoCominciato(_, let e, _, _) = evento { entrata = e } }
        func codici(_ dopo: StatoRegno) -> [String] {
            sonda.controlla(prima: stato, dopo: dopo, passo: .arrivoDellInverno(entrata: entrata, mantenimento: valori.mantenimento(con: stato.acquisizioni)),
                            giornateOperative: valori.giornateOperative, valori: valori).map(SondaInvariantiRegno.codice(di:))
        }
        XCTAssertEqual(codici(dopo), [])
        var tenuto = dopo; tenuto.territoriPresi = ["istmo", "guado"]
        XCTAssertTrue(codici(tenuto).contains("territori_fuori_regola"))
    }
}
