import XCTest
@testable import Segnali
import Motore
import Dati
import Contenuti

/// CIÒ CHE SI SENTE DALLA BUILD 41 (incarico 41): le frasi nuove, parola per parola — chi si nasconde, la pioggia, la
/// marcia forzata e il riposo, i feriti, le acquisizioni, due leve uguali dette come una (S38g).
final class CioCheSiSenteDallaBuild41Test: XCTestCase {

    private var testi: Testi!
    private var valoriRegno: ValoriRegno!

    override func setUpWithError() throws {
        testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
    }

    private func detta(_ evento: EventoCampagna) -> String? {
        TraduttoreEventiCampagna(testi: testi, parte: .giocatore).annunci(per: [evento], verbosita: .normale).first??.testo.testo
    }

    private func reparto(_ archetipo: String, _ atomi: Int) -> Reparto { Reparto(archetipo: IdentificatoreDati(archetipo), atomi: atomi) }

    func test_chi_si_nasconde_la_pioggia_la_marcia_forzata() {
        let qui = Cella(riga: 2, colonna: 6)
        XCTAssertEqual(detta(.formazioneAvversariaNascosta(casella: qui)),
                       "La formazione avversaria in riga 2, casella 6 si è nascosta: non la vedi più")
        XCTAssertEqual(detta(.tempoCambiato(piove: true)),
                       "Comincia a piovere: chi si mette in marcia fuori dalle strade battute impiega un giorno in più")
        XCTAssertEqual(detta(.tempoCambiato(piove: false)), "Ha smesso di piovere")
        XCTAssertEqual(detta(.marciaForzataOrdinata(gruppo: IdGruppo(1), nome: "falco", a: qui, giorni: 3, stanchezza: 1)),
                       "Falco forza la marcia e arriva oggi in riga 2, casella 6: stanchezza lieve")
        XCTAssertEqual(detta(.marciaForzataOrdinata(gruppo: IdGruppo(1), nome: "lince", a: qui, giorni: 2, stanchezza: 2)),
                       "Lince forza la marcia e arriva oggi in riga 2, casella 6: stanchezza grave")
        XCTAssertEqual(detta(.riposoOrdinato(gruppo: IdGruppo(1), nome: "falco", casella: qui)),
                       "Falco riposa in riga 2, casella 6: la stanchezza passa")
        XCTAssertEqual(testi.termine(StatoGruppo.inAttesaNascosto.chiaveTesto).testo, "in attesa, ancora in agguato")
        XCTAssertEqual(testi.frase("campagna.stato_previsione", testi.termine(GradoDiPossibilita.alta.chiaveTesto).testo).testo,
                       "Domani pioggia, possibilità alta. ")
    }

    func test_i_feriti_tornano_nel_gruppo_o_lo_rifanno() {
        let traduttore = TraduttoreEventiRegno(testi: testi)
        let feriti = [reparto("fanteria_pesante", 3)]
        XCTAssertEqual(traduttore.rientro(.init(unita: "falco", composizione: feriti, accoltaDa: "falco", feriti: true)),
                       "Falco ritrova i suoi feriti guariti: 3 atomi di fanteria pesante")
        XCTAssertEqual(traduttore.rientro(.init(unita: "lince", composizione: feriti, accoltaDa: nil, feriti: true)),
                       "Lince, distrutta sul fronte, si ricompone con chi ne torna: 3 atomi di fanteria pesante")
        XCTAssertEqual(traduttore.rientro(.init(unita: "falco", composizione: feriti, accoltaDa: "lupo", feriti: true)),
                       "Dei feriti di Falco guariscono 3 atomi di fanteria pesante, e Lupo li accoglie")
    }

    /// S38g: due leve dello stesso reparto sono un totale, in patria e d'inverno; restano due se il lavoro ordinato
    /// su ciascuna è diverso.
    func test_S38g_due_leve_uguali_si_dicono_come_una() {
        let traduttore = TraduttoreEventiRegno(testi: testi)
        let lince = FormazioneDelRegno(nome: "lince", categoria: .armato, composizione: [
            Reparto(archetipo: "fanteria_pesante", atomi: 8, leva: 1), Reparto(archetipo: "fanteria_leggera", atomi: 6, leva: 1),
            Reparto(archetipo: "fanteria_leggera", atomi: 6, leva: 1)])
        let atteso = "Lince, gruppo armato: 8 atomi di fanteria pesante, 12 atomi di fanteria leggera. Parte col prossimo fronte"
        XCTAssertEqual(traduttore.formazione(lince), atteso)
        XCTAssertEqual(traduttore.formazione(lince, lavori: []), atteso)
        let addestra = LavoroOrdinato(voce: "addestramento_mirato", costo: .vuote, stazione: 1,
                                      effetto: .miglioraReparto(miglioramento: "addestramento_mirato"), pronto: .primavera,
                                      bersaglio: BersaglioMilitare(unita: "lince", elemento: 1))
        let distinti = traduttore.formazione(lince, lavori: [addestra])
        XCTAssertTrue(distinti.contains("6 atomi di fanteria leggera"), distinti)
        XCTAssertFalse(distinti.contains("12 atomi"), distinti)
    }

    /// Con le staffette di uno dei due regni i due eserciti non impiegano più lo stesso tempo, e la frase dice quello di
    /// ciascuno. Fino alla build 40 diceva «che impiegano lo stesso tempo»: l'ha smentita una partita del tester.
    func test_l_avversario_che_marcia_e_chi_si_chiama_hanno_ciascuno_le_proprie_giornate() {
        let traduttore = TraduttoreEventiRegno(testi: testi)
        XCTAssertEqual(traduttore.annuncio(per: .fronteApertoDallAvversario(territorio: "istmo", giornateDiViaggio: 5, diChiSiChiama: 3),
                                           fase: .arcaica)?.testo,
                       "L'avversario marcia sul territorio dell'istmo: vi arriva fra 5 giornate. Il fronte dell'istmo è aperto: "
                       + "per difenderlo chiama le formazioni dalla patria, che vi arrivano fra 3 giornate.")
    }

    func test_le_acquisizioni_si_dicono_coi_numeri_dei_valori() throws {
        let traduttore = TraduttoreEventiRegno(testi: testi, acquisizioni: try XCTUnwrap(valoriRegno.acquisizioni).elenco)
        let attese = [
            "ferro_ordinario": "Ogni leva costa il 50 per cento di metalli in meno",
            "cavalleria_montata": "La leva di cavalleria costa il 25 per cento in meno",
            "stazioni_e_staffette": "Chi chiami dalla patria arriva 2 giornate prima",
            "carico_animale": "Chi lascia i propri rifornimenti porta 3 giorni di viveri in più",
            "corpo_permanente": "Il mantenimento delle forze costa il 20 per cento in meno",
        ]
        for (quale, frase) in attese { XCTAssertEqual(traduttore.cheCosaCambia(IdentificatoreDati(quale)), frase) }
        XCTAssertNil(traduttore.acquisite(nil), "finché il regno non ha niente non se ne parla")
        XCTAssertEqual(traduttore.acquisite(["stazioni_e_staffette"]),
                       "Acquisizioni del regno. Rete di stazioni e staffette: Chi chiami dalla patria arriva 2 giornate prima.")
        let voce = try XCTUnwrap(valoriRegno.voce("corpo_permanente"))
        XCTAssertEqual(traduttore.etichetta(dellaVoce: voce, costo: Riserve(["denaro": 45]), riserve: Riserve(["denaro": 145]),
                                            pronta: .primavera, fase: .arcaica, verbosita: .normale),
                       "Corpo permanente. Costa: monete di bronzo 45 su 145. "
                       + "Il mantenimento delle forze costa il 20 per cento in meno. Vale dalla primavera e per sempre.")
        XCTAssertEqual(traduttore.etichetta(giaOrdinata: voce), "Corpo permanente. Già ordinato in questo inverno.")
    }
}
