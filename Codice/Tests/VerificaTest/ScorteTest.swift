import XCTest
@testable import Motore
import Dati
import Contenuti
import Verifica

/// LE SCORTE E LE DERRATE (01 §5.5.1.4.1, §5.6.5.2; incarico 40; RDA-234): si comprano in patria fuori dall'inverno,
/// col riporto, e fino all'inverno danno giorni di viveri in più a chi lascia la portata dei propri rifornimenti.
/// Le prove del regno, del fronte e della sonda; quella dei due giornali sta in `SessioneDelMondoTest`.
final class ScorteTest: XCTestCase {

    private var valori: ValoriDiGioco!
    private var valoriCampagna: ValoriCampagna!
    private var valoriRegno: ValoriRegno!
    private var motore: MotoreRegno!
    private var campagna: MotoreCampagna!
    private var scorte: ValoriScorte!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
        motore = MotoreRegno.delGioco(valori: valoriRegno)
        campagna = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
        scorte = try XCTUnwrap(valoriRegno.scorte, "il gioco dichiara le scorte")
    }

    private func comprate(_ stato: StatoRegno) -> (stato: StatoRegno, eventi: [EventoRegno]) {
        motore.applica(.compraScorte, stato: stato)
    }

    // MARK: - Il regno

    func test_si_comprano_col_riporto_a_un_costo_che_segue_le_forze_in_armi() throws {
        let stato = try motore.statoIniziale()
        let atomi = stato.forze.formazioni.filter { $0.categoria.eArmata }.reduce(0) { $0 + $1.atomiTotali }
        let peso = try XCTUnwrap(scorte.pesi["denaro"]), base = try XCTUnwrap(valoriRegno.baseLeva["denaro"])
        let atteso = max(Int(peso.applicato(a: Int64(atomi * base))), valoriRegno.costoMinimo)
        let costo = try XCTUnwrap(motore.costoDelleScorte(stato))
        XCTAssertEqual(costo[.denaro], atteso)
        XCTAssertEqual(motore.valida(.compraScorte, stato: stato), .valido(costo: costo))
        XCTAssertLessThanOrEqual(costo[.denaro], stato.riserve[.denaro], "la dotazione con cui un regno comincia le paga")
        let dopo = comprate(stato)
        XCTAssertEqual(dopo.stato.riserve[.denaro], stato.riserve[.denaro] - atteso)
        XCTAssertEqual(dopo.stato.scorteComprate, 1)
        XCTAssertEqual(motore.giorniDelleScorte(dopo.stato), scorte.giorniDiViveri)
        XCTAssertEqual(dopo.eventi, [.scorteComprate(costo: costo, giorni: scorte.giorniDiViveri)])
        XCTAssertNotEqual(dopo.stato.impronta(), stato.impronta())
        // Un esercito più grande mangia di più, e costa di più.
        var grande = stato
        grande.forze = .sciami(formazioni: stato.forze.formazioni.map { f in
            var g = f
            if f.categoria.eArmata { g.composizione = f.composizione.map { Reparto(archetipo: $0.archetipo, atomi: $0.atomi * 3) } }
            return g
        }, prossimoNome: 0)
        XCTAssertGreaterThan(try XCTUnwrap(motore.costoDelleScorte(grande))[.denaro], atteso)
    }

    func test_non_si_comprano_d_inverno_ne_oltre_gli_acquisti_dell_anno_ne_senza_denaro() throws {
        var stato = try motore.statoIniziale()
        var povero = stato
        povero.riserve[.denaro] = 0
        XCTAssertEqual(motore.valida(.compraScorte, stato: povero).motivo, .risorseInsufficienti([.denaro]))
        stato.riserve[.denaro] = 1000
        for _ in 0..<scorte.massimoPerAnno { stato = comprate(stato).stato }
        XCTAssertEqual(motore.valida(.compraScorte, stato: stato).motivo, .scorteGiaComprate)
        // L'inverno le azzera, e d'inverno non se ne comprano.
        stato = motore.applica(.attendiInverno, stato: stato).0
        XCTAssertNil(stato.scorteComprate)
        XCTAssertNil(motore.giorniDelleScorte(stato))
        XCTAssertEqual(motore.valida(.compraScorte, stato: stato).motivo, .eInverno)
        // Dove i valori non le dichiarano non esistono.
        var senza = valoriRegno!
        senza.scorte = nil
        XCTAssertEqual(MotoreRegno.delGioco(valori: senza).valida(.compraScorte, stato: try motore.statoIniziale()).motivo, .scorteNonPreviste)
    }

    func test_uno_stato_senza_scorte_si_scrive_com_era() throws {
        let stato = try motore.statoIniziale()
        let testo = String(decoding: try JSONEncoder().encode(stato), as: UTF8.self)
        XCTAssertFalse(testo.contains("scorteComprate"), "il campo si omette finché non se ne comprano (00 §15)")
        let conLeScorte = comprate(stato).stato
        let riletto = try JSONDecoder().decode(StatoRegno.self, from: JSONEncoder().encode(conLeScorte))
        XCTAssertEqual(riletto.scorteComprate, 1)
        XCTAssertEqual(riletto.impronta(), conLeScorte.impronta())
    }

    // MARK: - Il fronte

    private func fronte(scorte: Int?, edizione: Int = RegoleDiCampagna.edizioneCorrente) throws -> StatoCampagna {
        func armato(_ riga: Int, _ colonna: Int) -> ScenarioCampagna.GruppoIniziale {
            .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6)])
        }
        return try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: [armato(5, 5)],
                                       gruppiAvversario: [armato(1, 4), armato(4, 1)],
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan",
                                                                scorte: scorte)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    /// Porta un gruppo oltre la propria metà e chiude una giornata: i viveri che gli restano.
    private func restano(_ stato: inout StatoCampagna, _ parte: Parte, da casella: Cella, a oltre: Cella) throws -> Int? {
        let id = try XCTUnwrap(stato.occupante(di: casella, parte: parte)).id
        stato.gruppi[id]!.posizione = oltre
        for g in stato.gruppi.keys { stato.gruppi[g]!.azioneSpesa = true }
        _ = campagna.chiudiLaGiornataSeServe(&stato)
        return stato.gruppi[id]?.viveri
    }

    func test_chi_lascia_i_propri_rifornimenti_porta_i_giorni_delle_scorte_e_l_avversario_no() throws {
        let autonomia = try XCTUnwrap(valoriCampagna.viveri).autonomia
        let qui = Cella(riga: 5, colonna: 5), oltre = Cella(riga: 4, colonna: 5)
        for (dichiarate, inPiu) in [(nil, 0), (5, 5)] as [(Int?, Int)] {
            var stato = try fronte(scorte: dichiarate)
            let mio = try XCTUnwrap(stato.occupante(di: qui, parte: .giocatore))
            XCTAssertEqual(campagna.passaggioDellaCatena(di: mio, verso: oltre, stato: stato), .esce(giorniDiViveri: autonomia + inPiu),
                           "la casella di destinazione dichiara i giorni con le scorte, prima della conferma")
            XCTAssertEqual(try restano(&stato, .giocatore, da: qui, a: oltre), autonomia + inPiu - 1)
            var loro = try fronte(scorte: dichiarate)
            XCTAssertEqual(try restano(&loro, .avversario, da: Cella(riga: 4, colonna: 1), a: Cella(riga: 5, colonna: 1)), autonomia - 1)
        }
    }

    func test_comprate_a_fronte_aperto_valgono_per_chi_parte_dopo_e_non_per_chi_e_gia_oltre() throws {
        let autonomia = try XCTUnwrap(valoriCampagna.viveri).autonomia
        let qui = Cella(riga: 5, colonna: 5), oltre = Cella(riga: 4, colonna: 5)
        var stato = try fronte(scorte: nil)
        XCTAssertEqual(try restano(&stato, .giocatore, da: qui, a: oltre), autonomia - 1)
        XCTAssertTrue(campagna.imponi(scorte: 5, a: &stato))
        XCTAssertFalse(campagna.imponi(scorte: 5, a: &stato), "una seconda volta non cambia nulla")
        for g in stato.gruppi.keys { stato.gruppi[g]!.azioneSpesa = true }
        _ = campagna.chiudiLaGiornataSeServe(&stato)
        XCTAssertEqual(stato.occupante(di: oltre)?.viveri, autonomia - 2, "chi è già oltre tiene i viveri che ha")
        // Un fronte nato prima della quarta edizione non le riceve: prosegue con le sue regole (00 §15).
        var diPrima = try fronte(scorte: nil, edizione: 3)
        XCTAssertFalse(campagna.imponi(scorte: 5, a: &diPrima))
        XCTAssertNil(diPrima.scorte)
    }

    // MARK: - La sonda

    func test_la_sonda_riferisce_le_scorte_fuori_regola_e_tace_su_quelle_vere() throws {
        let sonda = SondaInvariantiRegno()
        func codici(_ prima: StatoRegno, _ dopo: StatoRegno, _ passo: SondaInvariantiRegno.Passo) -> Set<String> {
            Set(sonda.controlla(prima: prima, dopo: dopo, passo: passo, giornateOperative: valoriRegno.giornateOperative,
                                valori: valoriRegno).map(SondaInvariantiRegno.codice(di:)))
        }
        let prima = try motore.statoIniziale(), dopo = comprate(prima).stato
        XCTAssertEqual(codici(prima, dopo, .acquistoDiScorte), [])
        let fuori: Set<String> = ["scorte_fuori_regola"]
        var m = dopo
        m.riserve[.denaro] += 1
        XCTAssertEqual(codici(prima, m, .acquistoDiScorte), fuori, "un costo che non è quello della regola")
        m = dopo
        m.scorteComprate = 2
        XCTAssertEqual(codici(prima, m, .acquistoDiScorte), fuori, "due acquisti in uno")
        XCTAssertEqual(codici(prima, prima, .acquistoDiScorte), fuori, "un acquisto che non dà nulla")
        // Cambiate per un'altra via, o sopravvissute all'inverno.
        var destinata = motore.applica(.destina(unita: "corvo", alFronte: false), stato: prima).0
        XCTAssertEqual(codici(prima, destinata, .destinazione(unita: "corvo", alFronte: false)), [])
        destinata.scorteComprate = 1
        XCTAssertEqual(codici(prima, destinata, .destinazione(unita: "corvo", alFronte: false)), fuori)
        let inverno = motore.applica(.attendiInverno, stato: dopo)
        guard case .invernoCominciato(_, let entrata, _, _)? = inverno.1.first(where: { if case .invernoCominciato = $0 { return true }; return false })
        else { return XCTFail("nessun inverno") }
        let passo = SondaInvariantiRegno.Passo.arrivoDellInverno(entrata: entrata, mantenimento: valoriRegno.mantenimento)
        XCTAssertFalse(codici(dopo, inverno.0, passo).contains("scorte_fuori_regola"))
        var custodite = inverno.0
        custodite.scorteComprate = 1
        XCTAssertTrue(codici(dopo, custodite, passo).contains("scorte_fuori_regola"))
    }

    /// La sonda della campagna rifà il conto dei viveri con le scorte, e riferisce chi ne porta di più.
    func test_la_sonda_della_campagna_conta_le_scorte_del_solo_giocatore() throws {
        let sonda = SondaInvariantiCampagna(viveri: valoriCampagna.viveri)
        let autonomia = try XCTUnwrap(valoriCampagna.viveri).autonomia
        var stato = try fronte(scorte: 5)
        let mio = try XCTUnwrap(stato.occupante(di: Cella(riga: 5, colonna: 5))).id
        stato.gruppi[mio]!.posizione = Cella(riga: 4, colonna: 5)
        func codici(_ viveri: Int) -> Set<String> {
            stato.gruppi[mio]!.viveri = viveri
            return Set(sonda.controlla(stato: stato).map(SondaInvariantiCampagna.codice(di:)))
        }
        XCTAssertFalse(codici(autonomia + 5).contains("viveri_fuori_regola"))
        XCTAssertTrue(codici(autonomia + 6).contains("viveri_fuori_regola"))
        let suo = try XCTUnwrap(stato.occupante(di: Cella(riga: 4, colonna: 1), parte: .avversario)).id
        _ = codici(autonomia)
        stato.gruppi[suo]!.posizione = Cella(riga: 5, colonna: 1)
        stato.gruppi[suo]!.viveri = autonomia + 1
        XCTAssertTrue(Set(sonda.controlla(stato: stato).map(SondaInvariantiCampagna.codice(di:))).contains("viveri_fuori_regola"),
                      "l'avversario non ha scorte")
    }
}
