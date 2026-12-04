import XCTest
import Motore
import Dati
import Contenuti

/// IL RIORDINO DEGLI ASSETTI (01 §4.8, §4.9, §5.6.8.1; incarico 33): l'azione di giornata con cui un gruppo
/// ripartisce i propri atomi negli assetti disponibili. Ogni prova cita la regola che verifica.
final class RiordinoTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    typealias RI = ScenarioCampagna.RepartoIniziale

    /// Il gruppo pesante degli scenari — ventiquattro fanti pesanti e dodici cavalieri — e un secondo gruppo,
    /// perché la giornata non si chiuda ordinandone uno.
    private func stato(_ reparti: [RI] = [RI(archetipo: "fanteria_pesante", atomi: 24),
                                          RI(archetipo: "cavalleria_manovrata", atomi: 12)]) throws -> (StatoCampagna, IdGruppo) {
        let s = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "istmo", gruppiGiocatore: [
                .init(riga: 5, colonna: 4, composizione: reparti),
                .init(riga: 6, colonna: 3, composizione: [RI(archetipo: "fanteria_leggera", atomi: 6)])]),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        return (s, try XCTUnwrap(s.occupante(di: Cella(riga: 5, colonna: 4))).id)
    }

    private func motivo(_ comando: ComandoCampagna, _ s: StatoCampagna, parte: Parte = .giocatore) -> MotivoNonValidoCampagna? {
        motore.valida(comando, parte: parte, stato: s).motivo
    }

    // MARK: - 01 §5.6.8.1: un'azione di giornata

    func test_01_5_6_8_1_il_riordino_ripartisce_gli_atomi_spende_la_giornata_e_lascia_il_gruppo_dov_e() throws {
        var (s, id) = try stato()
        let prima = try XCTUnwrap(s.gruppi[id])
        let comando = ComandoCampagna.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 6]])
        XCTAssertNil(motivo(comando, s))
        let (dopo, eventi) = motore.applica(comando, parte: .giocatore, stato: s)
        s = dopo
        let gruppo = try XCTUnwrap(s.gruppi[id])
        XCTAssertEqual(gruppo.composizione, [
            Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12]),
            Reparto(archetipo: "cavalleria_manovrata", atomi: 12, ripartizione: [6, 6])])
        XCTAssertTrue(gruppo.azioneSpesa, "il riordino spende la giornata")
        XCTAssertEqual(gruppo.posizione, prima.posizione)
        XCTAssertEqual(gruppo.nome, prima.nome)
        XCTAssertEqual(gruppo.atomiTotali, prima.atomiTotali, "gli atomi sono quelli di prima")
        XCTAssertEqual(motore.volume(di: gruppo), motore.volume(di: prima), "e il volume della colonna non cambia")
        XCTAssertEqual(eventi.first, .assettiRiordinati(gruppo: id, nome: prima.nome, casella: prima.posizione, sciami: 4, resti: 0))
        XCTAssertTrue(s.registro.isEmpty, "un fatto deciso dal giocatore non entra nel registro (01 §5.17.1)")
        XCTAssertEqual(motivo(.presidio(gruppo: id), s), .azioneGiaSpesa, "in quella giornata il gruppo non fa altro")
    }

    func test_01_4_11_il_riordino_che_sceglie_il_raggruppamento_automatico_lo_conserva_come_tale() throws {
        var (s, id) = try stato()
        s = motore.applica(.riordino(gruppo: id, ripartizioni: [[12, 12], [3, 3, 3, 3]]), parte: .giocatore, stato: s).0
        XCTAssertEqual(s.gruppi[id]?.composizione.map(\.ripartizione), [[12, 12], nil],
                       "la ripartizione uguale a quella automatica non si dichiara: ha una forma sola")
        s.gruppi[id]!.azioneSpesa = false
        s = motore.applica(.riordino(gruppo: id, ripartizioni: [Array(repeating: 4, count: 6), [3, 3, 3, 3]]),
                           parte: .giocatore, stato: s).0
        XCTAssertEqual(s.gruppi[id]?.composizione.map(\.ripartizione), [nil, nil])
    }

    // MARK: - 01 §4.9: i totali per specie

    func test_01_4_9_il_riordino_lavora_sui_totali_i_reparti_della_stessa_specie_diventano_uno() throws {
        // Dopo una riunione il gruppo ha due reparti di fanteria pesante: il riordino li tratta come un totale.
        var (s, id) = try stato([RI(archetipo: "fanteria_pesante", atomi: 16), RI(archetipo: "fanteria_leggera", atomi: 6),
                                 RI(archetipo: "fanteria_pesante", atomi: 8)])
        XCTAssertEqual(motore.totali(di: s.gruppi[id]!.composizione).map(\.atomi), [24, 6], "nell'ordine in cui compaiono")
        XCTAssertEqual(motivo(.riordino(gruppo: id, ripartizioni: [[12, 12], [6], [8]]), s), .riordinoImproprio,
                       "le ripartizioni sono tante quanti i totali, non quanti i reparti")
        s = motore.applica(.riordino(gruppo: id, ripartizioni: [[12, 12], [6]]), parte: .giocatore, stato: s).0
        XCTAssertEqual(s.gruppi[id]?.composizione, [
            Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12]),
            Reparto(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6])])
    }

    func test_01_4_9_reparti_di_specie_diverse_restano_distinti() throws {
        // Lo stesso archetipo con e senza addestramento, e di due leve: quattro specie, quattro totali (S29d).
        let (s, id) = try stato([RI(archetipo: "fanteria_pesante", atomi: 8),
                                 RI(archetipo: "fanteria_pesante", atomi: 8, miglioramento: "addestramento_mirato"),
                                 RI(archetipo: "fanteria_pesante", atomi: 8, leva: 2),
                                 RI(archetipo: "fanteria_pesante", atomi: 8, miglioramento: "addestramento_mirato", leva: 2)])
        XCTAssertEqual(motore.totali(di: s.gruppi[id]!.composizione).count, 4)
        let dopo = motore.applica(.riordino(gruppo: id, ripartizioni: [[8], [8], [8], [8]]), parte: .giocatore, stato: s).0
        XCTAssertEqual(dopo.gruppi[id]?.composizione.map(\.miglioramento), [nil, "addestramento_mirato", nil, "addestramento_mirato"])
        XCTAssertEqual(dopo.gruppi[id]?.composizione.map(\.leva), [nil, nil, 2, 2])
    }

    // MARK: - I rifiuti

    func test_01_4_8_un_riordino_non_ammesso_dagli_assetti_e_rifiutato() throws {
        let (s, id) = try stato()
        for ripartizioni: [[Int]] in [
            [[24], [6, 6]],            // ventiquattro non è un assetto
            [[16, 12], [6, 6]],        // ventotto atomi su ventiquattro
            [[12, 8], [6, 6]],         // quattro atomi fuori basterebbero a uno sciame
            [[12, 12]],                // manca la cavalleria
            [[12, 12], [6, 6], [3]],   // una ripartizione di troppo
            [[12, 12], [5, 5]],        // cinque non è un assetto della cavalleria
        ] {
            XCTAssertEqual(motivo(.riordino(gruppo: id, ripartizioni: ripartizioni), s), .riordinoImproprio, "\(ripartizioni)")
        }
    }

    /// Un riordino che lascia gli sciami come sono non è un'azione e non spende la giornata.
    func test_01_5_6_8_1_il_riordino_che_non_cambia_alcuno_sciame_e_rifiutato() throws {
        var (s, id) = try stato()
        let automatico: [[Int]] = [Array(repeating: 4, count: 6), [3, 3, 3, 3]]
        XCTAssertEqual(motivo(.riordino(gruppo: id, ripartizioni: automatico), s), .riordinoImproprio)
        s = motore.applica(.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 6]]), parte: .giocatore, stato: s).0
        s.gruppi[id]!.azioneSpesa = false
        XCTAssertEqual(motivo(.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 6]]), s), .riordinoImproprio)
        XCTAssertEqual(motivo(.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 3, 3]]), s), nil, "cambia uno sciame: è un riordino")
        // Gli sciami si confrontano sui totali per specie: sette e sette fanti pesanti sono già tre sciami da
        // quattro, e chiedere quelli non cambia nulla; e due leve da sei tenute come due sciami da sei lo sono già.
        let (doppio, altro) = try stato([RI(archetipo: "fanteria_pesante", atomi: 7), RI(archetipo: "fanteria_pesante", atomi: 7),
                                         RI(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6]),
                                         RI(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6])])
        XCTAssertEqual(motivo(.riordino(gruppo: altro, ripartizioni: [[4, 4, 4], [6, 6]]), doppio), .riordinoImproprio)
        XCTAssertNil(motivo(.riordino(gruppo: altro, ripartizioni: [[8, 4], [6, 6]]), doppio))
        XCTAssertNil(motivo(.riordino(gruppo: altro, ripartizioni: [[4, 4, 4], [3, 3, 3, 3]]), doppio))
    }

    func test_01_5_6_8_1_chi_ha_gia_agito_e_chi_e_in_marcia_non_riordina() throws {
        var (s, id) = try stato()
        let comando = ComandoCampagna.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 6]])
        var agito = s
        agito.gruppi[id]!.azioneSpesa = true
        XCTAssertEqual(motivo(comando, agito), .azioneGiaSpesa)
        // In marcia lunga il gruppo è inchiodato (01 §5.6.3.5), e lo sente prima dell'azione spesa.
        s.gruppi[id]!.marcia = MarciaInCorso(destinazione: Cella(riga: 4, colonna: 4), giorniTotali: 3, giorniCompiuti: 1)
        s.gruppi[id]!.azioneSpesa = true
        XCTAssertEqual(motivo(comando, s), .gruppoInchiodato)
    }

    func test_01_5_2_2_4_col_primo_turno_di_sosta_dovuto_il_gruppo_si_rifornisce_e_non_riordina() throws {
        var (s, id) = try stato()
        let comando = ComandoCampagna.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 6]])
        s.gruppi[id]!.sostaDovuta = 2
        XCTAssertEqual(motivo(comando, s), .deveRifornirsi)
        s.gruppi[id]!.sostaDovuta = 1
        XCTAssertNil(motivo(comando, s), "dal secondo turno di sosta un'azione da fermi va bene, come il presidio")
    }

    func test_05_3_2_il_riordino_di_un_gruppo_altrui_o_inesistente_e_rifiutato() throws {
        let (s, id) = try stato()
        let comando = ComandoCampagna.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 6]])
        XCTAssertEqual(motivo(comando, s, parte: .avversario), .gruppoIgnoto)
        XCTAssertEqual(motivo(.riordino(gruppo: IdGruppo(999), ripartizioni: [[12, 12], [6, 6]]), s), .gruppoIgnoto)
    }

    func test_01_6_3_con_una_battaglia_in_sospeso_o_a_campagna_conclusa_non_si_riordina() throws {
        let (s, id) = try stato()
        let comando = ComandoCampagna.riordino(gruppo: id, ripartizioni: [[12, 12], [6, 6]])
        var conclusa = s
        conclusa.conclusione = ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: 90)
        XCTAssertEqual(motivo(comando, conclusa), .campagnaConclusa)
        var inSospeso = s
        inSospeso.battaglieInSospeso = [BattagliaInSospeso(
            identificatore: "prova", casella: Cella(riga: 5, colonna: 4), gruppoGiocatore: id, gruppoAvversario: id,
            primoOccupante: .giocatore, imboscante: nil, giorno: 1)]
        XCTAssertEqual(motivo(comando, inSospeso), .battagliaInSospeso)
    }

    // MARK: - Ogni categoria (01 §5.6.8.1: «per tutti i gruppi»)

    func test_01_5_6_8_1_il_riordino_vale_per_ogni_categoria_di_formazione() throws {
        let s = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "istmo", gruppiGiocatore: [
                .init(riga: 5, colonna: 4, composizione: [RI(archetipo: "fanteria_leggera", atomi: 12)],
                      categoria: "ricognizione", competenza: 5),
                .init(riga: 6, colonna: 3, composizione: [RI(archetipo: "fanteria_leggera", atomi: 12)],
                      categoria: "non_armata", carico: 4, sogliaProtezione: 2),
                .init(riga: 6, colonna: 5, composizione: [RI(archetipo: "fanteria_leggera", atomi: 6)])]),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        for gruppo in s.gruppiOrdinati where gruppo.atomiTotali == 12 {
            XCTAssertNil(motivo(.riordino(gruppo: gruppo.id, ripartizioni: [[12]]), s), "\(gruppo.categoria)")
        }
    }

    // MARK: - Il giornale e l'impronta

    func test_05_6_1_il_comando_di_riordino_si_codifica_e_si_decodifica() throws {
        let comando = ComandoCampagna.riordino(gruppo: IdGruppo(3), ripartizioni: [[12, 8, 4], []])
        let dati = try JSONEncoder().encode(comando)
        XCTAssertEqual(try JSONDecoder().decode(ComandoCampagna.self, from: dati), comando)
        XCTAssertEqual(comando.gruppo, IdGruppo(3))
    }

    /// La ripartizione dichiarata entra nell'impronta, perché due gruppi ripartiti diversamente scendono in
    /// battaglia diversi; quella automatica non vi lascia traccia, e uno stato scritto prima ha l'impronta
    /// di sempre.
    func test_05_2_9_la_ripartizione_dichiarata_entra_nell_impronta_e_quella_automatica_no() throws {
        let (s, id) = try stato()
        let impronta = s.impronta()
        var esplicito = s
        esplicito.gruppi[id]!.composizione[0] = esplicito.gruppi[id]!.composizione[0].con(ripartizione: [12, 12])
        XCTAssertNotEqual(esplicito.impronta(), impronta)
        var altro = s
        altro.gruppi[id]!.composizione[0] = altro.gruppi[id]!.composizione[0].con(ripartizione: [16, 8])
        XCTAssertNotEqual(altro.impronta(), esplicito.impronta())
        var automatico = esplicito
        automatico.gruppi[id]!.composizione[0] = automatico.gruppi[id]!.composizione[0].con(ripartizione: nil)
        XCTAssertEqual(automatico.impronta(), impronta)
        // La codifica: il reparto raggruppato da sé non scrive il campo.
        let codificato = String(data: try JSONEncoder().encode(Reparto(archetipo: "fanteria_pesante", atomi: 24)), encoding: .utf8)
        XCTAssertEqual(codificato?.contains("ripartizione"), false)
        let conLaRipartizione = try JSONEncoder().encode(Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 12]))
        XCTAssertEqual(try JSONDecoder().decode(Reparto.self, from: conLaRipartizione).ripartizione, [12, 12])
    }

    // MARK: - Le interrogazioni per la schermata di ridistribuzione

    func test_02_10_3_1_la_vista_dice_i_reparti_da_riordinare_con_gli_sciami_i_resti_e_le_taglie_da_scegliere() throws {
        let (s, id) = try stato([RI(archetipo: "fanteria_pesante", atomi: 25), RI(archetipo: "cavalleria_manovrata", atomi: 2)])
        let vista = VistaCampagna(motore: motore, stato: s, parte: .giocatore)
        let reparti = vista.repartiDaRiordinare(per: id)
        XCTAssertEqual(reparti.map(\.reparto.atomi), [25, 2])
        XCTAssertEqual(reparti[0].sciami, [.init(taglia: 4, esemplari: 6)])
        XCTAssertEqual(reparti[0].resti, 1)
        XCTAssertEqual(reparti[0].taglieDaScegliere, [16, 12, 8])
        XCTAssertEqual(reparti[0].tagliaMinima, 4)
        XCTAssertEqual(reparti[1].sciami, [], "due cavalieri non bastano a uno sciame")
        XCTAssertEqual(reparti[1].resti, 2)
        XCTAssertEqual(reparti[1].taglieDaScegliere, [])
        XCTAssertTrue(vista.puoRiordinare(per: id))
        XCTAssertEqual(vista.scelteCorrenti(di: reparti[0].reparto), [:])
        XCTAssertEqual(vista.ripartizione(scelte: [12: 2], di: reparti[0].reparto), [12, 12])
        XCTAssertEqual(vista.massimo(di: 12, scelte: [16: 1], per: reparti[0].reparto), 0)
        XCTAssertNotNil(vista.comandoDiRiordino(per: id, ripartizioni: [[12, 12], []]))
        XCTAssertNil(vista.comandoDiRiordino(per: id, ripartizioni: [[12, 12, 4], []]), "ventotto atomi su venticinque")
    }

    /// Ciò che la ridistribuzione mostra è ciò che scende in battaglia: gli stessi sciami, anche quando il
    /// gruppo ha più reparti della stessa specie. Prima di questa prova la schermata contava sui totali e
    /// il ponte reparto per reparto: sette e sette fanti pesanti erano tre sciami da quattro per l'una e
    /// due, con sei atomi fuori, per l'altro.
    func test_02_10_3_1_gli_sciami_che_la_ridistribuzione_mostra_sono_quelli_che_scendono_in_battaglia() throws {
        let composizioni: [[RI]] = [
            [RI(archetipo: "fanteria_pesante", atomi: 7), RI(archetipo: "fanteria_pesante", atomi: 7)],
            [RI(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6]), RI(archetipo: "fanteria_leggera", atomi: 6, ripartizione: [6])],
            [RI(archetipo: "fanteria_pesante", atomi: 11, ripartizione: [8]), RI(archetipo: "fanteria_pesante", atomi: 7),
             RI(archetipo: "cavalleria_manovrata", atomi: 12, ripartizione: [9, 3])],
            [RI(archetipo: "fanteria_pesante", atomi: 24), RI(archetipo: "cavalleria_manovrata", atomi: 12)],
        ]
        let attesi = [["fanteria_pesante:4x3"], ["fanteria_leggera:6x2"],
                      ["fanteria_pesante:4x4", "cavalleria_manovrata:9x1", "cavalleria_manovrata:3x1"],
                      ["fanteria_pesante:4x6", "cavalleria_manovrata:3x4"]]
        let modello = PonteCampagnaBattaglia.Modello(formato: "cento", caratteristica: "campo_aperto", protezione: .antiSaturazione)
        for (reparti, atteso) in zip(composizioni, attesi) {
            let (s, id) = try stato(reparti)
            let vista = VistaCampagna(motore: motore, stato: s, parte: .giocatore)
            let mostrati = vista.repartiDaRiordinare(per: id).flatMap { reparto in
                reparto.sciami.map { "\(reparto.reparto.archetipo):\($0.taglia)x\($0.esemplari)" } }
            let battaglia = BattagliaInSospeso(identificatore: "prova", casella: Cella(riga: 5, colonna: 4), gruppoGiocatore: id,
                                               gruppoAvversario: IdGruppo(999), primoOccupante: .giocatore, imboscante: nil, giorno: 1)
            let scesi = PonteCampagnaBattaglia.scenario(da: battaglia, stato: s, modello: modello, assetti: valori.assetti)
                .deckGiocatore.map { "\($0.archetipo):\($0.atomi)x\($0.esemplari)" }
            XCTAssertEqual(mostrati, atteso)
            XCTAssertEqual(scesi, mostrati, "la schermata e il ponte contano gli stessi sciami")
            // E i resti che la schermata dichiara sono gli atomi che non scendono.
            let fuori = vista.repartiDaRiordinare(per: id).reduce(0) { $0 + $1.resti }
            let nelMazzo = scesi.isEmpty ? 0 : PonteCampagnaBattaglia.scenario(da: battaglia, stato: s, modello: modello, assetti: valori.assetti)
                .deckGiocatore.reduce(0) { $0 + Int($1.atomi) * $1.esemplari }
            XCTAssertEqual(fuori, s.gruppi[id]!.atomiTotali - nelMazzo)
        }
    }

    /// L'azione impossibile non si offre (02 §9.5): a chi ha già agito, a chi è in marcia, e a chi non ha
    /// nulla da scegliere.
    func test_02_9_5_il_riordino_non_si_offre_a_chi_non_puo_riordinare() throws {
        var (s, id) = try stato()
        XCTAssertTrue(VistaCampagna(motore: motore, stato: s, parte: .giocatore).puoRiordinare(per: id))
        let piccolo = try XCTUnwrap(s.occupante(di: Cella(riga: 6, colonna: 3))).id
        XCTAssertTrue(VistaCampagna(motore: motore, stato: s, parte: .giocatore).puoRiordinare(per: piccolo),
                      "sei fanti leggeri: due sciami da tre o uno da sei")
        s.gruppi[piccolo]!.composizione = [Reparto(archetipo: "fanteria_leggera", atomi: 4)]
        XCTAssertFalse(VistaCampagna(motore: motore, stato: s, parte: .giocatore).puoRiordinare(per: piccolo),
                       "quattro fanti leggeri: uno sciame da tre e nient'altro")
        s.gruppi[id]!.azioneSpesa = true
        XCTAssertFalse(VistaCampagna(motore: motore, stato: s, parte: .giocatore).puoRiordinare(per: id))
        XCTAssertFalse(VistaCampagna(motore: motore, stato: s, parte: .avversario).puoRiordinare(per: id))
    }
}
