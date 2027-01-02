import XCTest
import Verifica
import Motore
import Dati
import Contenuti

/// Gli invarianti della campagna, e le prove che tentano di violarli DI PROPOSITO.
///
/// Le prove scritte nello stesso momento e con la stessa testa con cui si scrive il
/// codice ne ereditano i punti ciechi, e in questo progetto tutti i difetti gravi
/// finora sono stati trovati dal titolare giocando o da una misura, mai dal collaudo
/// automatico. Per ogni invariante esiste quindi qui una coppia: la corsa vera, che
/// non deve produrre violazioni, e il MUTANTE, cioè uno stato o una transizione
/// guastati a mano, che deve produrne esattamente una. Un invariante che non si è
/// mai visto violare non è un invariante.
final class InvariantiCampagnaTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!
    let sonda = SondaInvariantiCampagna()

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    static let composizioneLeggera: [ScenarioCampagna.RepartoIniziale] =
        [.init(archetipo: "fanteria_leggera", atomi: 6)]

    private func stato(gruppi: [(Int, Int)] = [(10, 6), (10, 5), (9, 6)]) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "pianura_lunga",
                                       gruppiGiocatore: gruppi.map {
                                        .init(riga: $0.0, colonna: $0.1, composizione: Self.composizioneLeggera) }),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func descrizioni(_ violazioni: [SondaInvariantiCampagna.Violazione]) -> [String] {
        violazioni.map(\.description)
    }

    // MARK: - La corsa vera non produce violazioni

    func test_incarico_6_molte_giornate_generate_senza_alcuna_violazione() throws {
        let scenari = try ScenariCampagna.carica(da: Verifica.Ambiente.scenariCampagnaDiFabbrica)
        let banco = BancoCampagna(motore: motore, valoriCampagna: valoriCampagna, scenari: scenari)
        var giornateTotali = 0, ordiniTotali = 0
        for voce in scenari.scenari {
            let corsa = try banco.corri(voce, giornate: scenari.giornateGenerate)
            XCTAssertEqual(corsa.violazioni, [],
                           "violazioni nello scenario \(corsa.identificatore)")
            // Almeno le giornate chieste, SALVO che una battaglia abbia chiuso la campagna prima
            // (incarico 24): con un contatto armato una partita può concludersi con l'annientamento
            // di una parte molto prima del limite, ed è un esito normale (01 §15.2.3). L'ultima
            // applicazione può invece chiudere PIÙ giornate a cascata (01 §5.6.11), oltrepassando il
            // conto — che con le marce di più gruppi accade davvero.
            XCTAssertTrue(corsa.giornate >= scenari.giornateGenerate || corsa.battaglieGiocate > 0,
                          "\(corsa.identificatore): giornate \(corsa.giornate) sotto il limite senza battaglie")
            giornateTotali += corsa.giornate
            ordiniTotali += corsa.ordini
        }
        XCTAssertGreaterThan(giornateTotali, 100, "la generazione copre molte giornate")
        XCTAssertGreaterThan(ordiniTotali, 300)
    }

    /// Il banco DEVE generare il riordino degli assetti (01 §4.8, §5.6.8.1; incarico 33), nei due versi —
    /// verso gli assetti più grandi e di ritorno al raggruppamento automatico —, senza violazioni: se il
    /// totale restasse a zero il comando non sarebbe esercitato e i suoi invarianti non avrebbero morso.
    func test_incarico_33_il_banco_genera_il_riordino_degli_assetti() throws {
        let scenari = try ScenariCampagna.carica(da: Verifica.Ambiente.scenariCampagnaDiFabbrica)
        let banco = BancoCampagna(motore: motore, valoriCampagna: valoriCampagna, scenari: scenari)
        var riordini = 0, scenariConRiordino = 0
        for voce in scenari.scenari {
            let corsa = try banco.corri(voce, giornate: scenari.giornateGenerate)
            XCTAssertEqual(corsa.violazioni, [], "violazioni nello scenario \(corsa.identificatore)")
            riordini += corsa.riordini
            if corsa.riordini > 0 { scenariConRiordino += 1 }
        }
        XCTAssertGreaterThan(riordini, 10, "il banco riordina")
        XCTAssertGreaterThan(scenariConRiordino, 3, "in più di uno scenario")
        print("RIORDINI-AL-BANCO riordini=\(riordini) scenari_con_riordino=\(scenariConRiordino) scenari=\(scenari.scenari.count)")
        // Il gruppo che ha riordinato in grande, la volta dopo torna al raggruppamento automatico.
        let stato = try stato()
        let vista = VistaCampagna(motore: motore, stato: stato, parte: .giocatore)
        let (id, inGrande) = try XCTUnwrap(banco.riordinoPossibile(vista, stato))
        XCTAssertEqual(inGrande, [[6]], "sei fanti leggeri: uno sciame da sei")
        let dopo = motore.applica(.riordino(gruppo: id, ripartizioni: inGrande), parte: .giocatore, stato: stato).0
        var riaperto = dopo
        riaperto.gruppi[id]!.azioneSpesa = false
        let ritorno = banco.riordinoPossibile(VistaCampagna(motore: motore, stato: riaperto, parte: .giocatore), riaperto)
        XCTAssertEqual(ritorno?.0, id)
        XCTAssertEqual(ritorno?.1, [[3, 3]], "di ritorno, due sciami da tre")
    }

    /// Il banco DEVE generare ogni fenomeno del rifornimento (01 §5.2.2): tagli,
    /// soste imposte di due turni, soste volontarie di uno, riprese, passaggi in zona e
    /// strutture isolate. Se un totale restasse a zero, il fenomeno non sarebbe
    /// esercitato e il suo invariante non avrebbe mai avuto occasione di mordere.
    func test_incarico_16_il_banco_genera_ogni_fenomeno_del_rifornimento() throws {
        let scenari = try ScenariCampagna.carica(da: Verifica.Ambiente.scenariCampagnaDiFabbrica)
        let banco = BancoCampagna(motore: motore, valoriCampagna: valoriCampagna, scenari: scenari)
        var tagli = 0, sosteImposte = 0, sosteVolontarie = 0, riprese = 0, inZona = 0, isolate = 0
        for voce in scenari.scenari {
            let corsa = try banco.corri(voce, giornate: scenari.giornateGenerate)
            XCTAssertEqual(corsa.violazioni, [], "violazioni nello scenario \(corsa.identificatore)")
            tagli += corsa.tagli; sosteImposte += corsa.sosteImposte
            sosteVolontarie += corsa.sosteVolontarie; riprese += corsa.riprese
            inZona += corsa.passaggiInZona; isolate += corsa.struttureIsolate
        }
        XCTAssertGreaterThan(tagli, 0, "il banco genera tagli del rifornimento")
        XCTAssertGreaterThan(sosteImposte, 0, "il banco genera soste imposte di due turni")
        XCTAssertGreaterThan(sosteVolontarie, 0, "il banco genera soste volontarie di un turno")
        XCTAssertGreaterThan(riprese, 0, "il banco genera riprese del rifornimento")
        XCTAssertGreaterThan(inZona, 0, "il banco genera passaggi in zona di rifornimento")
        XCTAssertGreaterThan(isolate, 0, "il banco genera almeno una struttura isolata")
    }

    func test_05_12_3_1_due_corse_sugli_stessi_dati_danno_lo_stesso_identico_esito() throws {
        let scenari = try ScenariCampagna.carica(da: Verifica.Ambiente.scenariCampagnaDiFabbrica)
        let banco = BancoCampagna(motore: motore, valoriCampagna: valoriCampagna, scenari: scenari)
        for voce in scenari.scenari {
            let una = try banco.corri(voce, giornate: 12)
            let due = try banco.corri(voce, giornate: 12)
            XCTAssertEqual(una.improntaFinale, due.improntaFinale,
                           "la campagna non contiene alcuna estrazione del caso (RDA-59)")
            XCTAssertEqual(una.ordini, due.ordini)
        }
    }

    // MARK: - Mutanti: ogni invariante si è visto violare

    func test_mutante_un_gruppo_in_due_caselle_viene_visto() throws {
        var guasto = try stato(gruppi: [(10, 6), (10, 5)])
        XCTAssertEqual(sonda.controlla(stato: guasto), [], "lo stato sano non produce violazioni")
        // Si duplica un gruppo su una seconda casella, con lo STESSO identificatore.
        let primo = guasto.gruppiOrdinati[0]
        guasto.gruppi[IdGruppo(99)] = Gruppo(id: primo.id, parte: .giocatore, nome: primo.nome,
                                             posizione: Cella(riga: 8, colonna: 6),
                                             composizione: primo.composizione, azioneSpesa: false)
        XCTAssertTrue(descrizioni(sonda.controlla(stato: guasto))
            .contains { $0.contains("gruppo_in_piu_caselle:gruppo=1:caselle=2") },
            "la sonda non vede un gruppo in due caselle")
    }

    func test_mutante_due_gruppi_nella_stessa_casella_vengono_visti() throws {
        var guasto = try stato(gruppi: [(10, 6), (10, 5)])
        let secondo = guasto.gruppiOrdinati[1]
        guasto.gruppi[secondo.id]!.posizione = Cella(riga: 10, colonna: 6)
        XCTAssertTrue(descrizioni(sonda.controlla(stato: guasto))
            .contains { $0.contains("due_gruppi_stessa_casella:riga=10:casella=6") },
            "la sonda non vede due gruppi sulla stessa casella (01 §5.6.0.2)")
    }

    func test_mutante_un_gruppo_fuori_dalla_mappa_viene_visto() throws {
        var guasto = try stato(gruppi: [(10, 6)])
        let id = guasto.gruppiOrdinati[0].id
        guasto.gruppi[id]!.posizione = Cella(riga: 99, colonna: 99)
        XCTAssertTrue(descrizioni(sonda.controlla(stato: guasto))
            .contains { $0.hasPrefix("gruppo_fuori_dalla_mappa") })
    }

    func test_mutante_un_gruppo_che_agisce_due_volte_viene_visto() throws {
        var prima = try stato(gruppi: [(10, 6), (10, 5)])
        let id = prima.gruppiOrdinati[0].id
        // La transizione sana: il gruppo non aveva ancora agito.
        let (dopoSano, eventiSani) = motore.applica(.presidio(gruppo: id), parte: .giocatore, stato: prima)
        XCTAssertEqual(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                       dopo: dopoSano, eventi: eventiSani,
                                       adiacenti: prima.griglia.adiacenti), [])
        // Il mutante: lo stesso comando applicato a un gruppo che aveva GIÀ agito.
        prima.gruppi[id]!.azioneSpesa = true
        XCTAssertTrue(descrizioni(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                                  dopo: dopoSano, eventi: eventiSani,
                                                  adiacenti: prima.griglia.adiacenti))
            .contains { $0.hasPrefix("azione_spesa_due_volte") })
    }

    func test_mutante_un_movimento_fra_caselle_non_adiacenti_viene_visto() throws {
        let prima = try stato(gruppi: [(10, 6)])
        let id = prima.gruppiOrdinati[0].id
        let lontana = Cella(riga: 5, colonna: 1)
        var dopo = prima
        dopo.gruppi[id]!.posizione = lontana
        dopo.gruppi[id]!.azioneSpesa = true
        let violazioni = sonda.controlla(prima: prima, comando: .marcia(gruppo: id, a: lontana, giorni: 1),
                                         dopo: dopo, eventi: [], adiacenti: prima.griglia.adiacenti)
        XCTAssertTrue(descrizioni(violazioni).contains { $0 == "movimento_non_adiacente:da=10-6:a=5-1" },
                      "la sonda non vede un movimento fra caselle non adiacenti")
    }

    func test_mutante_il_giorno_che_resta_fermo_alla_chiusura_viene_visto() throws {
        let prima = try stato(gruppi: [(10, 6)])
        let id = prima.gruppiOrdinati[0].id
        var dopo = prima
        dopo.gruppi[id]!.azioneSpesa = false // come se la giornata si fosse chiusa
        // ...ma il giorno non è avanzato: è precisamente il difetto da vedere.
        let eventi: [EventoCampagna] = [.giornataChiusa(giorno: 1), .giornataAperta(giorno: 1)]
        XCTAssertTrue(descrizioni(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                                  dopo: dopo, eventi: eventi,
                                                  adiacenti: prima.griglia.adiacenti))
            .contains { $0 == "giorno_non_avanzato:prima=1:dopo=1" })
    }

    func test_mutante_il_giorno_che_torna_indietro_viene_visto() throws {
        let prima = try stato(gruppi: [(10, 6)])
        let id = prima.gruppiOrdinati[0].id
        var dopo = prima
        dopo.giorno = prima.giorno - 1
        let eventi: [EventoCampagna] = [.giornataChiusa(giorno: 1), .giornataAperta(giorno: 0)]
        XCTAssertTrue(descrizioni(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                                  dopo: dopo, eventi: eventi,
                                                  adiacenti: prima.griglia.adiacenti))
            .contains { $0 == "giorno_non_avanzato:prima=1:dopo=0" })
    }

    func test_mutante_le_azioni_non_azzerate_alla_chiusura_vengono_viste() throws {
        let prima = try stato(gruppi: [(10, 6), (10, 5)])
        let id = prima.gruppiOrdinati[0].id
        var dopo = prima
        dopo.giorno = prima.giorno + 1
        for gruppo in dopo.gruppiOrdinati { dopo.gruppi[gruppo.id]!.azioneSpesa = true }
        let eventi: [EventoCampagna] = [.giornataChiusa(giorno: 1), .giornataAperta(giorno: 2)]
        let violazioni = descrizioni(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                                     dopo: dopo, eventi: eventi,
                                                     adiacenti: prima.griglia.adiacenti))
        XCTAssertEqual(violazioni.filter { $0.hasPrefix("azione_non_azzerata") }.count, 2)
    }

    func test_mutante_un_gruppo_che_agisce_da_se_viene_visto() throws {
        // Nessuna azione automatica: nessun gruppo può spendere l'azione senza
        // averne ricevuto l'ordine (incarico, sezione 2).
        let prima = try stato(gruppi: [(10, 6), (10, 5), (9, 6)])
        let id = prima.gruppiOrdinati[0].id
        var dopo = prima
        dopo.gruppi[id]!.azioneSpesa = true
        dopo.gruppi[prima.gruppiOrdinati[1].id]!.azioneSpesa = true // ha agito da sé
        XCTAssertTrue(descrizioni(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                                  dopo: dopo, eventi: [],
                                                  adiacenti: prima.griglia.adiacenti))
            .contains { $0.hasPrefix("gruppo_ha_agito_da_se") })
    }

    // MARK: - Mutanti del salto diretto

    func test_mutante_un_salto_che_dimentica_un_gruppo_viene_visto() throws {
        let stato = try stato(gruppi: [(10, 6), (10, 5), (9, 6)])
        let vista = VistaCampagna(motore: motore, stato: stato, parte: .giocatore)
        let banco = try banchino()
        let sana = banco.sequenzaDelSalto(vista, stato)
        XCTAssertEqual(sonda.controllaSalto(stato: stato, sequenza: sana), [],
                       "la sequenza vera non dimentica nulla")
        let monca = Array(sana.dropLast())
        XCTAssertTrue(descrizioni(sonda.controllaSalto(stato: stato, sequenza: monca))
            .contains { $0.hasPrefix("salto_ha_dimenticato") })
    }

    func test_mutante_un_salto_che_propone_chi_ha_gia_agito_viene_visto() throws {
        var stato = try stato(gruppi: [(10, 6), (10, 5)])
        let id = stato.gruppiOrdinati[0].id
        stato.gruppi[id]!.azioneSpesa = true
        let tutti = stato.gruppiOrdinati.map(\.id) // comprende chi ha già agito
        XCTAssertTrue(descrizioni(sonda.controllaSalto(stato: stato, sequenza: tutti))
            .contains { $0.hasPrefix("salto_ha_proposto_chi_ha_agito") })
    }

    func test_mutante_un_salto_che_ripete_un_gruppo_viene_visto() throws {
        let stato = try stato(gruppi: [(10, 6), (10, 5)])
        let primo = stato.gruppiOrdinati[0].id
        let secondo = stato.gruppiOrdinati[1].id
        XCTAssertTrue(descrizioni(sonda.controllaSalto(stato: stato,
                                                       sequenza: [primo, primo, secondo]))
            .contains { $0.hasPrefix("salto_ha_ripetuto") })
    }

    // MARK: - Mutanti della percorribilità

    func test_mutante_una_casella_percorribile_irraggiungibile_viene_vista() throws {
        let griglia = GrigliaCampagna(righe: 6, colonne: 6)
        XCTAssertEqual(sonda.controllaRaggiungibilita(griglia: griglia,
                                                      da: Cella(riga: 1, colonna: 1),
                                                      vicini: griglia.vicini), [],
                       "la mappa vera è interamente percorribile (01 §5.1.2)")
        // Adiacenza guasta: si tolgono i passi verso sud, e metà mappa sparisce.
        let mutila: (Cella) -> [Cella] = { casella in
            griglia.vicini(di: casella).filter { $0.riga <= casella.riga }
        }
        let violazioni = sonda.controllaRaggiungibilita(griglia: griglia,
                                                        da: Cella(riga: 1, colonna: 1),
                                                        vicini: mutila)
        XCTAssertEqual(violazioni.count, 30, "cinque righe di sei caselle diventano irraggiungibili")
        XCTAssertTrue(descrizioni(violazioni).contains { $0.hasPrefix("casella_irraggiungibile") })
    }

    func test_mutante_un_registro_fuori_ordine_viene_visto() throws {
        var guasto = try stato(gruppi: [(10, 6)])
        guasto.registro.append(VoceRegistro(numero: 1, giorno: 5, fatto: .ordineAnnullato))
        guasto.registro.append(VoceRegistro(numero: 2, giorno: 2, fatto: .ordineAnnullato))
        XCTAssertTrue(descrizioni(sonda.controlla(stato: guasto))
            .contains { $0.hasPrefix("registro_fuori_ordine") })
    }


    // MARK: - I due invarianti che nella prima unità erano rimasti senza mutante

    func test_mutante_un_azione_ordinata_e_non_registrata_viene_vista() throws {
        // Il comando è stato impartito ma l'azione del gruppo NON risulta spesa:
        // il gruppo potrebbe agire di nuovo nella stessa giornata.
        let prima = try stato(gruppi: [(10, 6), (10, 5)])
        let id = prima.gruppiOrdinati[0].id
        let dopo = prima // nulla è cambiato: l'azione non è stata registrata
        XCTAssertTrue(descrizioni(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                                  dopo: dopo, eventi: [],
                                                  adiacenti: prima.griglia.adiacenti))
            .contains { $0.hasPrefix("azione_non_registrata") },
            "la sonda non vede un ordine che non ha speso l'azione")
    }

    func test_mutante_il_giorno_che_avanza_senza_chiusura_viene_visto() throws {
        // Il giorno cambia mentre qualcuno deve ancora agire: la giornata sarebbe
        // avanzata da sé, che è ciò che l'incarico chiama azione automatica.
        let prima = try stato(gruppi: [(10, 6), (10, 5)])
        let id = prima.gruppiOrdinati[0].id
        var dopo = prima
        dopo.gruppi[id]!.azioneSpesa = true
        dopo.giorno = prima.giorno + 1
        XCTAssertTrue(descrizioni(sonda.controlla(prima: prima, comando: .presidio(gruppo: id),
                                                  dopo: dopo, eventi: [],
                                                  adiacenti: prima.griglia.adiacenti))
            .contains { $0.hasPrefix("giorno_avanzato_senza_chiusura") },
            "la sonda non vede il giorno avanzare senza che la giornata si sia chiusa")
    }

    // MARK: - Mutanti della marcia lunga e della risoluzione di fine giornata

    func test_mutante_un_gruppo_fra_due_caselle_viene_visto() throws {
        var guasto = try stato(gruppi: [(10, 6)])
        XCTAssertEqual(sonda.controlla(stato: guasto), [], "senza marce lo stato è sano")
        let id = guasto.gruppiOrdinati[0].id
        // Marcia con i giorni compiuti pari ai totali: arrivato ma non mosso.
        guasto.gruppi[id]!.marcia = MarciaInCorso(destinazione: Cella(riga: 10, colonna: 7),
                                                  giorniTotali: 2, giorniCompiuti: 2)
        XCTAssertTrue(descrizioni(sonda.controlla(stato: guasto))
            .contains { $0.hasPrefix("gruppo_fra_due_caselle") },
            "la sonda non vede un gruppo fra due caselle")
    }

    func test_mutante_i_giorni_mancanti_fuori_intervallo_vengono_visti() throws {
        var guasto = try stato(gruppi: [(10, 6)])
        let id = guasto.gruppiOrdinati[0].id
        // Giorni compiuti negativi: i mancanti superano i totali.
        guasto.gruppi[id]!.marcia = MarciaInCorso(destinazione: Cella(riga: 10, colonna: 7),
                                                  giorniTotali: 2, giorniCompiuti: -1)
        XCTAssertTrue(descrizioni(sonda.controlla(stato: guasto))
            .contains { $0.hasPrefix("giorni_mancanti_fuori_intervallo") })
    }

    func test_mutante_una_posizione_visiva_incoerente_viene_vista() throws {
        var s = try stato(gruppi: [(10, 6)])
        let id = s.gruppiOrdinati[0].id
        s.gruppi[id]!.marcia = MarciaInCorso(destinazione: Cella(riga: 10, colonna: 7),
                                             giorniTotali: 3, giorniCompiuti: 1)
        let posizioni = valoriCampagna.marcia.posizioniVisive
        let attesa = (1 * posizioni) / 3
        // Con la posizione mostrata pari a quella derivata non c'è violazione.
        XCTAssertEqual(sonda.controllaPosizioniVisive(stato: s, posizioni: posizioni,
                                                      mostrate: [id: attesa]), [])
        // Con una posizione mostrata divergente, la sonda se ne accorge.
        XCTAssertTrue(descrizioni(sonda.controllaPosizioniVisive(stato: s, posizioni: posizioni,
                                                                 mostrate: [id: attesa + 1]))
            .contains { $0.hasPrefix("posizione_visiva_incoerente") })
    }

    func test_mutante_un_gruppo_in_marcia_che_riceve_un_ordine_viene_visto() throws {
        var prima = try stato(gruppi: [(10, 6), (10, 5)])
        let id = prima.gruppiOrdinati[0].id
        prima.gruppi[id]!.marcia = MarciaInCorso(destinazione: Cella(riga: 9, colonna: 6),
                                                 giorniTotali: 2, giorniCompiuti: 1)
        var dopo = prima
        dopo.gruppi[id]!.azioneSpesa = true
        XCTAssertTrue(descrizioni(sonda.controlla(
            prima: prima, comando: .marcia(gruppo: id, a: Cella(riga: 10, colonna: 7), giorni: 1),
            dopo: dopo, eventi: [], adiacenti: prima.griglia.adiacenti))
            .contains { $0.hasPrefix("gruppo_in_marcia_ordinato") })
    }

    func test_mutante_una_revoca_non_conforme_viene_vista() throws {
        var prima = try stato(gruppi: [(10, 6), (10, 5)])
        let id = prima.gruppiOrdinati[0].id
        prima.gruppi[id]!.marcia = MarciaInCorso(destinazione: Cella(riga: 9, colonna: 6),
                                                 giorniTotali: 2, giorniCompiuti: 1)
        // La revoca dovrebbe azzerare la marcia; questo mutante la lascia in piedi.
        var dopo = prima
        dopo.gruppi[id]!.azioneSpesa = true
        XCTAssertTrue(descrizioni(sonda.controlla(
            prima: prima, comando: .revocaMarcia(gruppo: id),
            dopo: dopo, eventi: [], adiacenti: prima.griglia.adiacenti))
            .contains { $0.hasPrefix("revoca_non_conforme") })
    }

    // MARK: - La guardia: nessun invariante senza mutante

    /// Ogni invariante sorvegliato deve avere almeno un mutante che lo fa scattare.
    /// Nella prima unità due invarianti su quindici ne erano privi e nessuno se ne
    /// era accorto, perché il conto lo tenevo io a mente. Qui lo tiene una prova:
    /// la tavola dei mutanti va estesa insieme all'enumerativo, o il collaudo cade.
    /// Un gruppo senza reparti (01 §5.6.0.2): la corsa sana non lo produce, il
    /// mutante che svuota la composizione lo fa vedere.
    func test_mutante_un_gruppo_vuoto_viene_visto() throws {
        let sano = try stato()
        XCTAssertEqual(descrizioni(sonda.controlla(stato: sano)), [], "lo stato sano non ha gruppi vuoti")
        var guasto = sano
        let id = guasto.gruppiOrdinati[0].id
        guasto.gruppi[id]!.composizione = []
        XCTAssertTrue(descrizioni(sonda.controlla(stato: guasto))
            .contains { $0.contains("gruppo_vuoto:gruppo=\(id.numero)") },
            "un gruppo con composizione vuota non è stato visto")
    }

    /// Il volume come somma della composizione (01 §5.6.3): il volume riportato dal
    /// Motore coincide con la somma; un valore riportato divergente fa scattare
    /// l'invariante.
    func test_mutante_un_volume_incoerente_viene_visto() throws {
        let s = try stato()
        let volumePerAtomo = valori.archetipi.mapValues { $0.volumePerAtomo }
        // Coincidenza sul valore vero del Motore: nessuna violazione.
        let veri = Dictionary(uniqueKeysWithValues: s.gruppiOrdinati.map { ($0.id, motore.volume(di: $0)) })
        XCTAssertEqual(descrizioni(sonda.controllaVolumi(stato: s, volumePerAtomo: volumePerAtomo,
                                                         volumiRiportati: veri)), [],
                       "il volume del Motore è la somma della composizione")
        // Un riportato divergente: violazione vista.
        let id = s.gruppiOrdinati[0].id
        XCTAssertTrue(descrizioni(sonda.controllaVolumi(
            stato: s, volumePerAtomo: volumePerAtomo,
            volumiRiportati: [id: motore.volume(di: s.gruppiOrdinati[0]) + 100]))
            .contains { $0.contains("volume_incoerente:gruppo=\(id.numero)") },
            "un volume riportato divergente non è stato visto")
    }

    /// Il giocatore sul quartier generale avversario della pianura lunga, riga 1, con l'occupazione in corso.
    static func statoConOccupazione(_ valoriCampagna: ValoriCampagna, _ valori: ValoriDiGioco) throws -> StatoCampagna {
        let mappa = MappaCampagna(definizione: valoriCampagna.mappe["pianura_lunga"]!,
                                  formato: valoriCampagna.formatiMappa[valoriCampagna.mappe["pianura_lunga"]!.formato]!)
        let quartierGenerale = mappa.quartierGeneraleAvversario
        var stato = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(
                mappa: "pianura_lunga",
                gruppiGiocatore: [.init(riga: quartierGenerale.riga, colonna: quartierGenerale.colonna, composizione: composizioneLeggera)],
                gruppiAvversario: [.init(riga: 5, colonna: 1, composizione: composizioneLeggera)],
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                regole: RegoleDiCampagna(giornatePerLaPresa: 3)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        stato.occupazioni = [OccupazioneDelQuartierGenerale(casella: quartierGenerale, occupante: .giocatore, giornate: 1)]
        return stato
    }

    /// Gli invarianti della presa (01 §5.18.3; incarico 32), uno per motivo: lo stato sano tace, ciascun
    /// guasto si vede, e il conteggio sale al più di una giornata per chiusura.
    func test_incarico_32_gli_invarianti_della_presa_vedono_ogni_guasto() throws {
        let sano = try Self.statoConOccupazione(valoriCampagna, valori)
        XCTAssertEqual(descrizioni(sonda.controlla(stato: sano)), [])
        func guasto(_ modifica: (inout StatoCampagna) -> Void) -> [String] {
            var s = sano; modifica(&s); return descrizioni(sonda.controlla(stato: s))
        }
        let casella = sano.occupazioni![0].casella
        let dove = "riga=\(casella.riga):casella=\(casella.colonna)"
        XCTAssertEqual(guasto { $0.regole = nil }, ["occupazione_incoerente:\(dove):motivo=senza_regola"])
        XCTAssertEqual(guasto { $0.occupazioni!.append($0.occupazioni![0]) }, ["occupazione_incoerente:\(dove):motivo=doppia"])
        XCTAssertEqual(guasto { $0.occupazioni![0].giornate = 3 }, ["occupazione_incoerente:\(dove):motivo=conteggio"])
        XCTAssertEqual(guasto { $0.occupazioni![0].giornate = -1 }, ["occupazione_incoerente:\(dove):motivo=conteggio"])
        XCTAssertEqual(guasto { s in s.gruppi.removeValue(forKey: s.gruppi(di: .giocatore)[0].id) },
                       ["occupazione_incoerente:\(dove):motivo=senza_occupante"])
        XCTAssertEqual(guasto { $0.occupazioni![0] = .init(casella: casella, occupante: .avversario, giornate: 0) }.sorted(),
                       ["occupazione_incoerente:\(dove):motivo=non_e_un_quartier_generale",
                        "occupazione_incoerente:\(dove):motivo=senza_occupante"])
        XCTAssertEqual(guasto { $0.occupazioni = []; $0.quartieriGeneraliPresi = [casella] },
                       ["presa_incoerente:motivo=tutti_presi_e_non_conclusa"])
        XCTAssertEqual(guasto { $0.conclusione = ConclusioneCampagna(modo: .presa, vincitore: .giocatore, giorno: 3) },
                       ["presa_incoerente:motivo=conclusa_con_un_quartier_generale_in_piedi"])
        XCTAssertEqual(guasto { $0.occupazioni = []; $0.quartieriGeneraliPresi = [casella]
                                $0.conclusione = ConclusioneCampagna(modo: .presa, vincitore: .avversario, giorno: 3) },
                       ["presa_incoerente:motivo=ha_vinto_chi_ha_perduto_i_propri"])
        XCTAssertEqual(guasto { $0.occupazioni = []; $0.quartieriGeneraliPresi = [casella]
                                $0.conclusione = ConclusioneCampagna(modo: .presa, vincitore: .giocatore, giorno: 3) }, [])
        // Con una fortezza il primo preso non basta, e non conclude.
        XCTAssertEqual(guasto { $0.occupazioni = []; $0.quartieriGeneraliPresi = [casella]
                                $0.fortezze = [Fortezza(riga: 2, colonna: 2, parte: .avversario)] }, [])
        // Il conteggio, fra uno stato e il successivo.
        var dopo = sano
        dopo.occupazioni![0].giornate = 2
        XCTAssertEqual(sonda.controllaConteggioDellOccupazione(prima: sano, dopo: dopo, giornateChiuse: 1), [])
        XCTAssertEqual(descrizioni(sonda.controllaConteggioDellOccupazione(prima: sano, dopo: dopo, giornateChiuse: 0)),
                       ["occupazione_contata_troppo:\(dove)"])
        var senza = sano
        senza.occupazioni = []
        XCTAssertEqual(descrizioni(sonda.controllaConteggioDellOccupazione(prima: senza, dopo: dopo, giornateChiuse: 1)),
                       ["occupazione_contata_troppo:\(dove)"], "chi comincia adesso non ha due giornate")
    }

    /// Gli invarianti degli assetti (01 §4.7–§4.10; incarico 33). Lo stato sano tace, ogni ripartizione
    /// che gli assetti non ammettono si vede, e la sonda senza le taglie non giudica.
    func test_incarico_33_la_ripartizione_non_ammessa_si_vede_in_ogni_sua_forma() throws {
        let conLeTaglie = SondaInvariantiCampagna(taglie: valori.assetti.taglie)
        let sano = try stato()
        let id = sano.gruppiOrdinati[0].id
        func con(_ reparto: Reparto) -> StatoCampagna {
            var s = sano; s.gruppi[id]!.composizione = [reparto]; return s
        }
        let atteso = ["ripartizione_non_ammessa:gruppo=\(id.numero)"]
        XCTAssertEqual(descrizioni(conLeTaglie.controlla(stato: sano)), [])
        XCTAssertEqual(descrizioni(conLeTaglie.controlla(stato: con(Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 8, 4])))), [])
        XCTAssertEqual(descrizioni(conLeTaglie.controlla(stato: con(Reparto(archetipo: "fanteria_pesante", atomi: 25, ripartizione: [12, 12])))), [],
                       "un atomo fuori dagli sciami è un resto")
        XCTAssertEqual(descrizioni(conLeTaglie.controlla(stato: con(Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [24])))), atteso,
                       "una taglia che non è un assetto")
        XCTAssertEqual(descrizioni(conLeTaglie.controlla(stato: con(Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [16, 12])))), atteso,
                       "più atomi negli sciami di quanti il reparto ne ha")
        XCTAssertEqual(descrizioni(conLeTaglie.controlla(stato: con(Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 8])))), atteso,
                       "quattro atomi fuori basterebbero a uno sciame")
        XCTAssertEqual(descrizioni(sonda.controlla(stato: con(Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [24])))), [],
                       "senza le taglie la sonda non giudica gli assetti")
    }

    /// Il riordino sposta atomi fra sciami e non ne crea né ne toglie (01 §4.8): la transizione vera del
    /// Motore passa, e si vedono gli atomi cambiati, la specie rimasta in due reparti e il gruppo spostato.
    func test_incarico_33_il_riordino_che_non_conserva_si_vede() throws {
        var prima = try stato()
        let id = prima.gruppiOrdinati[0].id
        prima.gruppi[id]!.composizione = [Reparto(archetipo: "fanteria_pesante", atomi: 16),
                                          Reparto(archetipo: "fanteria_pesante", atomi: 8)]
        let comando = ComandoCampagna.riordino(gruppo: id, ripartizioni: [[12, 12]])
        let griglia = prima.griglia
        let (vero, eventi) = motore.applica(comando, parte: .giocatore, stato: prima)
        XCTAssertEqual(descrizioni(sonda.controlla(prima: prima, comando: comando, dopo: vero, eventi: eventi,
                                                   adiacenti: griglia.adiacenti)), [], "il riordino del Motore")
        func guasto(_ modifica: (inout StatoCampagna) -> Void) -> [String] {
            var dopo = vero; modifica(&dopo)
            return descrizioni(sonda.controlla(prima: prima, comando: comando, dopo: dopo, eventi: eventi,
                                               adiacenti: griglia.adiacenti))
        }
        let atteso = ["riordino_non_conserva:gruppo=\(id.numero)"]
        XCTAssertEqual(guasto { $0.gruppi[id]!.composizione = [Reparto(archetipo: "fanteria_pesante", atomi: 22, ripartizione: [12, 8])] }, atteso)
        XCTAssertEqual(guasto { $0.gruppi[id]!.composizione = prima.gruppi[id]!.composizione }, atteso,
                       "la specie resta in due reparti: non sono i totali")
        XCTAssertEqual(guasto { $0.gruppi[id]!.posizione = Cella(riga: 8, colonna: 6) }, atteso)
        XCTAssertTrue(guasto { $0.gruppi[id] = nil }.contains(atteso[0]))
    }

    func test_incarico_6_ogni_invariante_ha_almeno_un_mutante_che_lo_fa_scattare() throws {
        var visti = Set<String>()
        for (nome, produci) in try tavolaDeiMutanti() {
            let violazioni = produci()
            XCTAssertFalse(violazioni.isEmpty, "il mutante «\(nome)» non fa scattare nulla")
            visti.formUnion(violazioni.map(SondaInvariantiCampagna.codice(di:)))
        }
        let noti = Set(SondaInvariantiCampagna.codiciNoti)
        XCTAssertEqual(noti.subtracting(visti), [],
                       "invarianti sorvegliati senza alcun mutante che li faccia scattare")
        XCTAssertEqual(visti.subtracting(noti), [],
                       "un mutante produce un codice che non compare fra quelli noti")
    }

    /// L'invariante del turno dell'avversario (incarico 28), sui due versi: un gruppo avversario che
    /// attendeva e non ha agito mentre la giornata è passata fa scattare `azione_avversaria_sottratta`;
    /// lo stesso gruppo con un proprio comando, o ancora in attesa nella stessa giornata, o sparito
    /// (disperso), no. Il caso guasto è quello del tasto «Chiudi la giornata» fino alla build 28.
    func test_incarico_28_nessun_gesto_del_giocatore_toglie_un_azione_all_avversario() throws {
        let s = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "pianura_lunga",
                                       gruppiGiocatore: [.init(riga: 10, colonna: 6, composizione: Self.composizioneLeggera)],
                                       gruppiAvversario: [.init(riga: 1, colonna: 6, composizione: Self.composizioneLeggera),
                                                          .init(riga: 1, colonna: 5, composizione: Self.composizioneLeggera)]),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let avv = s.gruppi(di: .avversario).map(\.id).sorted()
        var passata = s; passata.giorno += 1
        // Guasto: la giornata è passata e nessuno dei due ha agito.
        XCTAssertEqual(descrizioni(sonda.controllaAzioniAvversarie(
            attesaPrima: avv, giornoPrima: s.giorno, dopo: passata, comandatiDallAvversario: [])),
            avv.map { "azione_avversaria_sottratta:gruppo=\($0.numero)" })
        // Guasto nella stessa giornata: il primo segnato come spento senza un suo comando.
        var spento = s; spento.gruppi[avv[0]]!.azioneSpesa = true
        XCTAssertEqual(descrizioni(sonda.controllaAzioniAvversarie(
            attesaPrima: avv, giornoPrima: s.giorno, dopo: spento, comandatiDallAvversario: [])),
            ["azione_avversaria_sottratta:gruppo=\(avv[0].numero)"])
        // Sani: entrambi hanno agito; oppure la giornata è ferma e attendono ancora; oppure uno è sparito.
        XCTAssertEqual(sonda.controllaAzioniAvversarie(
            attesaPrima: avv, giornoPrima: s.giorno, dopo: passata, comandatiDallAvversario: Set(avv)), [])
        XCTAssertEqual(sonda.controllaAzioniAvversarie(
            attesaPrima: avv, giornoPrima: s.giorno, dopo: s, comandatiDallAvversario: []), [])
        var disperso = passata; disperso.gruppi[avv[0]] = nil
        XCTAssertEqual(descrizioni(sonda.controllaAzioniAvversarie(
            attesaPrima: avv, giornoPrima: s.giorno, dopo: disperso, comandatiDallAvversario: [avv[1]])), [])
    }

    /// La tavola dei mutanti: nome e chiusura che produce le violazioni. Ciascuno
    /// ha anche la propria prova dedicata sopra, che dice quale difetto descrive;
    /// qui servono tutti insieme per la guardia di copertura.
    private func tavolaDeiMutanti() throws -> [(String, () -> [SondaInvariantiCampagna.Violazione])] {
        let base = try stato(gruppi: [(10, 6), (10, 5), (9, 6)])
        let ids = base.gruppiOrdinati.map(\.id)
        let griglia = base.griglia
        let motore = self.motore!
        let sonda = self.sonda
        let posizioniVisive = valoriCampagna.marcia.posizioniVisive

        func statoCon(_ modifica: (inout StatoCampagna) -> Void) -> StatoCampagna {
            var s = base; modifica(&s); return s
        }
        // Uno stato con un gruppo AVVERSARIO in attesa, per l'invariante del suo turno (incarico 28).
        let conAvversario = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "pianura_lunga",
                                       gruppiGiocatore: [.init(riga: 10, colonna: 6, composizione: Self.composizioneLeggera)],
                                       gruppiAvversario: [.init(riga: 1, colonna: 6, composizione: Self.composizioneLeggera)]),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let idAvversario = conAvversario.gruppi(di: .avversario)[0].id
        // Uno stato in cui il giocatore OCCUPA il quartier generale avversario, per gli invarianti della
        // presa (01 §5.18.3, incarico 32): la regola dichiarata e l'occupante sul posto.
        let conOccupazione = try Self.statoConOccupazione(valoriCampagna, valori)
        func occupato(_ modifica: (inout StatoCampagna) -> Void) -> StatoCampagna {
            var s = conOccupazione; modifica(&s); return s
        }
        // Una campagna della TERZA edizione con un gruppo del giocatore oltre la propria metà della mappa — in
        // riga 5, sulla pianura lunga — e uno avversario lontano; e la sonda che conosce i valori dei viveri
        // (incarico 39).
        let conViveri = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "pianura_lunga",
                                       gruppiGiocatore: [.init(riga: 5, colonna: 6, composizione: Self.composizioneLeggera)],
                                       gruppiAvversario: [.init(riga: 1, colonna: 5, composizione: Self.composizioneLeggera)],
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: 3)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let idOltre = conViveri.gruppi(di: .giocatore)[0].id
        let idNemicoOltre = conViveri.gruppi(di: .avversario)[0].id
        let conLaRegola = SondaInvariantiCampagna(viveri: valoriCampagna.viveri)

        return [
            ("gruppo_in_piu_caselle", {
                sonda.controlla(stato: statoCon { s in
                    let primo = s.gruppiOrdinati[0]
                    s.gruppi[IdGruppo(99)] = Gruppo(id: primo.id, parte: .giocatore, nome: primo.nome,
                                                    posizione: Cella(riga: 8, colonna: 6),
                                                    composizione: primo.composizione, azioneSpesa: false)
                })
            }),
            ("due_gruppi_stessa_casella", {
                sonda.controlla(stato: statoCon { s in
                    s.gruppi[ids[1]]!.posizione = s.gruppi[ids[0]]!.posizione
                })
            }),
            ("gruppo_fuori_dalla_mappa", {
                sonda.controlla(stato: statoCon { s in
                    s.gruppi[ids[0]]!.posizione = Cella(riga: 99, colonna: 99)
                })
            }),
            ("registro_fuori_ordine", {
                sonda.controlla(stato: statoCon { s in
                    s.registro.append(VoceRegistro(numero: 1, giorno: 5, fatto: .ordineAnnullato))
                    s.registro.append(VoceRegistro(numero: 2, giorno: 2, fatto: .ordineAnnullato))
                })
            }),
            ("azione_spesa_due_volte", {
                let prima = statoCon { s in s.gruppi[ids[0]]!.azioneSpesa = true }
                let (dopo, eventi) = motore.applica(.presidio(gruppo: ids[0]), parte: .giocatore, stato: base)
                return sonda.controlla(prima: prima, comando: .presidio(gruppo: ids[0]),
                                       dopo: dopo, eventi: eventi, adiacenti: griglia.adiacenti)
            }),
            ("azione_non_registrata", {
                sonda.controlla(prima: base, comando: .presidio(gruppo: ids[0]),
                                dopo: base, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("gruppo_ha_agito_da_se", {
                let dopo = statoCon { s in
                    s.gruppi[ids[0]]!.azioneSpesa = true
                    s.gruppi[ids[1]]!.azioneSpesa = true
                }
                return sonda.controlla(prima: base, comando: .presidio(gruppo: ids[0]),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("giorno_avanzato_senza_chiusura", {
                let dopo = statoCon { s in
                    s.gruppi[ids[0]]!.azioneSpesa = true
                    s.giorno += 1
                }
                return sonda.controlla(prima: base, comando: .presidio(gruppo: ids[0]),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("giorno_non_avanzato", {
                sonda.controlla(prima: base, comando: .presidio(gruppo: ids[0]),
                                dopo: statoCon { s in s.gruppi[ids[0]]!.azioneSpesa = false },
                                eventi: [.giornataChiusa(giorno: 1), .giornataAperta(giorno: 1)],
                                adiacenti: griglia.adiacenti)
            }),
            ("azione_non_azzerata", {
                let dopo = statoCon { s in
                    s.giorno += 1
                    for g in s.gruppiOrdinati { s.gruppi[g.id]!.azioneSpesa = true }
                }
                return sonda.controlla(prima: base, comando: .presidio(gruppo: ids[0]),
                                       dopo: dopo, eventi: [.giornataChiusa(giorno: 1),
                                                            .giornataAperta(giorno: 2)],
                                       adiacenti: griglia.adiacenti)
            }),
            ("movimento_non_adiacente", {
                let lontana = Cella(riga: 5, colonna: 1)
                let dopo = statoCon { s in
                    s.gruppi[ids[0]]!.posizione = lontana
                    s.gruppi[ids[0]]!.azioneSpesa = true
                }
                return sonda.controlla(prima: base, comando: .marcia(gruppo: ids[0], a: lontana, giorni: 1),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("salto_ha_dimenticato", {
                sonda.controllaSalto(stato: base, sequenza: Array(ids.dropLast()))
            }),
            ("salto_ha_proposto_chi_ha_agito", {
                let s = statoCon { s in s.gruppi[ids[0]]!.azioneSpesa = true }
                return sonda.controllaSalto(stato: s, sequenza: ids)
            }),
            ("salto_ha_ripetuto", {
                sonda.controllaSalto(stato: base, sequenza: [ids[0], ids[0], ids[1], ids[2]])
            }),
            ("casella_irraggiungibile", {
                let piccola = GrigliaCampagna(righe: 6, colonne: 6)
                return sonda.controllaRaggiungibilita(
                    griglia: piccola, da: Cella(riga: 1, colonna: 1),
                    vicini: { c in piccola.vicini(di: c).filter { $0.riga <= c.riga } })
            }),
            ("gruppo_fra_due_caselle", {
                sonda.controlla(stato: statoCon { s in
                    s.gruppi[ids[0]]!.marcia = MarciaInCorso(destinazione: Cella(riga: 10, colonna: 7),
                                                             giorniTotali: 2, giorniCompiuti: 2)
                })
            }),
            ("giorni_mancanti_fuori_intervallo", {
                sonda.controlla(stato: statoCon { s in
                    s.gruppi[ids[0]]!.marcia = MarciaInCorso(destinazione: Cella(riga: 10, colonna: 7),
                                                             giorniTotali: 2, giorniCompiuti: -1)
                })
            }),
            ("posizione_visiva_incoerente", {
                let s = statoCon { s in
                    s.gruppi[ids[0]]!.marcia = MarciaInCorso(destinazione: Cella(riga: 10, colonna: 7),
                                                             giorniTotali: 3, giorniCompiuti: 1)
                }
                return sonda.controllaPosizioniVisive(
                    stato: s, posizioni: posizioniVisive, mostrate: [ids[0]: 99])
            }),
            ("gruppo_in_marcia_ordinato", {
                var prima = base
                prima.gruppi[ids[0]]!.marcia = MarciaInCorso(destinazione: Cella(riga: 9, colonna: 6),
                                                             giorniTotali: 2, giorniCompiuti: 1)
                var dopo = prima; dopo.gruppi[ids[0]]!.azioneSpesa = true
                return sonda.controlla(prima: prima,
                                       comando: .marcia(gruppo: ids[0], a: Cella(riga: 10, colonna: 7), giorni: 1),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("revoca_non_conforme", {
                var prima = base
                prima.gruppi[ids[0]]!.marcia = MarciaInCorso(destinazione: Cella(riga: 9, colonna: 6),
                                                             giorniTotali: 2, giorniCompiuti: 1)
                var dopo = prima; dopo.gruppi[ids[0]]!.azioneSpesa = true  // marcia residua: non conforme
                return sonda.controlla(prima: prima, comando: .revocaMarcia(gruppo: ids[0]),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("gruppo_vuoto", {
                sonda.controlla(stato: statoCon { s in s.gruppi[ids[0]]!.composizione = [] })
            }),
            ("volume_incoerente", {
                let volumePerAtomo = motore.valori.archetipi.mapValues { $0.volumePerAtomo }
                let vero = motore.volume(di: base.gruppiOrdinati[0])
                return sonda.controllaVolumi(stato: base, volumePerAtomo: volumePerAtomo,
                                             volumiRiportati: [ids[0]: vero + 100])
            }),
            ("divisione_non_conserva", {
                // Divisione che INVENTA un reparto: l'origine non rimuove lo staccato e
                // il distaccamento ne porta comunque una copia.
                let r0 = Reparto(archetipo: "fanteria_leggera", atomi: 6)
                let r1 = Reparto(archetipo: "fanteria_pesante", atomi: 8)
                let idDist = IdGruppo(99), dest = Cella(riga: 10, colonna: 7)
                var prima = base; prima.gruppi[ids[0]]!.composizione = [r0, r1]
                var dopo = prima
                dopo.gruppi[ids[0]]!.azioneSpesa = true
                dopo.gruppi[idDist] = Gruppo(id: idDist, parte: .giocatore, nome: "lupo",
                                             posizione: dest, composizione: [r1], azioneSpesa: true)
                let ev: [EventoCampagna] = [.gruppoDiviso(gruppo: ids[0], nome: prima.gruppi[ids[0]]!.nome,
                                            distaccamento: idDist, nomeDistaccamento: "lupo", a: dest)]
                return sonda.controlla(prima: prima,
                                       comando: .divisione(gruppo: ids[0], repartiStaccati: [1], a: dest),
                                       dopo: dopo, eventi: ev, adiacenti: griglia.adiacenti)
            }),
            ("riordino_non_conserva", {
                // Un riordino che PERDE atomi: dopo, il reparto ne ha due di meno (01 §4.8).
                var prima = base
                prima.gruppi[ids[0]]!.composizione = [Reparto(archetipo: "fanteria_pesante", atomi: 24)]
                var dopo = prima
                dopo.gruppi[ids[0]]!.composizione = [Reparto(archetipo: "fanteria_pesante", atomi: 22, ripartizione: [12, 8])]
                dopo.gruppi[ids[0]]!.azioneSpesa = true
                return sonda.controlla(prima: prima, comando: .riordino(gruppo: ids[0], ripartizioni: [[12, 8]]),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("ripartizione_non_ammessa", {
                // Un reparto ripartito in una taglia che non è un assetto (01 §4.7): ventiquattro fanti
                // pesanti in uno sciame solo, il reparto che sulla mappa media non poteva muoversi.
                let conLeTaglie = SondaInvariantiCampagna(taglie: motore.valori.assetti.taglie)
                return conLeTaglie.controlla(stato: statoCon { s in
                    s.gruppi[ids[0]]!.composizione = [Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [24])]
                })
            }),
            ("guadagno_azione", {
                // Divisione in cui il distaccamento NON ha l'azione spesa: guadagna una
                // giornata (01 §5.6.0.2). La conservazione è corretta.
                let r0 = Reparto(archetipo: "fanteria_leggera", atomi: 6)
                let r1 = Reparto(archetipo: "fanteria_pesante", atomi: 8)
                let idDist = IdGruppo(99), dest = Cella(riga: 10, colonna: 7)
                var prima = base; prima.gruppi[ids[0]]!.composizione = [r0, r1]
                var dopo = prima
                dopo.gruppi[ids[0]]!.composizione = [r0]
                dopo.gruppi[ids[0]]!.azioneSpesa = true
                dopo.gruppi[idDist] = Gruppo(id: idDist, parte: .giocatore, nome: "lupo",
                                             posizione: dest, composizione: [r1], azioneSpesa: false)
                let ev: [EventoCampagna] = [.gruppoDiviso(gruppo: ids[0], nome: prima.gruppi[ids[0]]!.nome,
                                            distaccamento: idDist, nomeDistaccamento: "lupo", a: dest)]
                return sonda.controlla(prima: prima,
                                       comando: .divisione(gruppo: ids[0], repartiStaccati: [1], a: dest),
                                       dopo: dopo, eventi: ev, adiacenti: griglia.adiacenti)
            }),
            ("rifornimento_fuori_intervallo", {
                // Un gruppo senza provviste per TRE turni: oltre il tetto di due (§5.2.2.4).
                sonda.controlla(stato: statoCon { s in s.gruppi[ids[0]]!.turniSenzaProvviste = 3 })
            }),
            ("marcia_forzata_inattesa", {
                // Il contatore della marcia forzata alimentato: questa unità lo tiene a
                // zero, distinto da quello delle provviste (§5.2.2.5).
                sonda.controlla(stato: statoCon { s in s.gruppi[ids[0]]!.turniMarciaForzata = 1 })
            }),
            ("sosta_elusa_marciando", {
                // Un gruppo che deve rifornirsi riceve un ordine di marcia (§5.2.2.4).
                let dest = Cella(riga: 10, colonna: 7)
                var prima = base; prima.gruppi[ids[0]]!.sostaDovuta = 1
                var dopo = prima
                dopo.gruppi[ids[0]]!.posizione = dest
                dopo.gruppi[ids[0]]!.azioneSpesa = true
                return sonda.controlla(prima: prima,
                                       comando: .marcia(gruppo: ids[0], a: dest, giorni: 1),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("zona_tagliata", {
                // Un gruppo in zona resta senza provviste dopo la chiusura (§5.2.2.6): in
                // zona il taglio non ha effetto. Struttura sulla casella del gruppo.
                let pos = base.gruppiOrdinati[0].posizione
                var prima = base
                prima.struttureDiRifornimento = [pos]
                prima.gruppi[ids[0]]!.turniSenzaProvviste = 1
                var dopo = prima; dopo.giorno += 1
                for g in dopo.gruppiOrdinati { dopo.gruppi[g.id]!.azioneSpesa = false }
                return sonda.controlla(prima: prima, comando: .presidio(gruppo: ids[0]),
                                       dopo: dopo, eventi: [.giornataChiusa(giorno: base.giorno),
                                                            .giornataAperta(giorno: base.giorno + 1)],
                                       adiacenti: griglia.adiacenti)
            }),
            ("viveri_fuori_regola", {
                // Una campagna della terza edizione, un gruppo oltre la propria metà della mappa: chiude la
                // giornata e i suoi viveri restano quelli di ieri (01 §5.6.5; incarico 39).
                var prima = conViveri
                prima.gruppi[idOltre]!.viveri = 5
                var dopo = prima; dopo.giorno += 1
                return conLaRegola.controlla(prima: prima, comando: .presidio(gruppo: idOltre),
                                             dopo: dopo, eventi: [.giornataChiusa(giorno: prima.giorno),
                                                                  .giornataAperta(giorno: prima.giorno + 1)],
                                             adiacenti: griglia.adiacenti)
            }),
            ("privazione_fuori_regola", {
                // Un gruppo senza provviste da un giorno entra in battaglia, e la battaglia in sospeso nasce
                // come se fosse rifornito (01 §5.7, §5.8; incarico 39).
                var prima = conViveri
                prima.gruppi[idOltre]!.viveri = 0
                prima.gruppi[idOltre]!.turniSenzaProvviste = 1
                var dopo = prima; dopo.giorno += 1
                dopo.gruppi[idOltre]!.turniSenzaProvviste = 2
                dopo.gruppi[idOltre]!.sostaDovuta = 2
                dopo.battaglieInSospeso = [BattagliaInSospeso(
                    identificatore: "battaglia-1-5-6", casella: Cella(riga: 5, colonna: 6),
                    gruppoGiocatore: idOltre, gruppoAvversario: idNemicoOltre,
                    primoOccupante: .avversario, imboscante: nil, giorno: prima.giorno)]
                return conLaRegola.controlla(prima: prima, comando: .presidio(gruppo: idOltre),
                                             dopo: dopo, eventi: [.giornataChiusa(giorno: prima.giorno)],
                                             adiacenti: griglia.adiacenti)
            }),
            ("taglio_da_casella_non_prescritta", {
                // Le provviste peggiorano SENZA una forza nemica alle spalle: il taglio
                // sarebbe nato da una casella non prescritta (§5.2.2.2). Nessun nemico.
                var prima = base  // turni a zero
                var dopo = prima; dopo.giorno += 1
                dopo.gruppi[ids[0]]!.turniSenzaProvviste = 1  // peggiorato senza motivo
                for g in dopo.gruppiOrdinati { dopo.gruppi[g.id]!.azioneSpesa = false }
                return sonda.controlla(prima: prima, comando: .presidio(gruppo: ids[0]),
                                       dopo: dopo, eventi: [.giornataChiusa(giorno: base.giorno),
                                                            .giornataAperta(giorno: base.giorno + 1)],
                                       adiacenti: griglia.adiacenti)
            }),
            ("conoscenza_falsa", {
                // Un'età dell'informazione negativa: conoscenza dal futuro (§12).
                sonda.controlla(stato: statoCon { s in
                    s.conoscenza[.giocatore] = [Cella(riga: 1, colonna: 1): -1]
                })
            }),
            ("conoscenza_regredita_senza_tempo", {
                // La memoria di conoscenza cambia senza che una giornata si chiuda: un
                // ricordo starebbe retrocedendo senza il passare del tempo (§5.3, §5.6.11).
                var prima = base
                prima.conoscenza[.giocatore] = [Cella(riga: 2, colonna: 2): 0]
                var dopo = prima
                dopo.conoscenza[.giocatore] = [Cella(riga: 2, colonna: 2): 5]
                dopo.gruppi[ids[0]]!.azioneSpesa = true
                return sonda.controlla(prima: prima, comando: .presidio(gruppo: ids[0]),
                                       dopo: dopo, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("registro_rivela_ignoto", {
                // Il registro acquisisce un avvistamento avversario su una casella che il
                // giocatore NON osserva: informazione che la conoscenza non gli ha dato
                // (§5.6.11). La sonda lo coglie perché l'osservazione arriva da fuori.
                var dopo = base
                dopo.registro.append(VoceRegistro(numero: 0, giorno: 1,
                    fatto: .formazioneAvversariaAvvistata(casella: Cella(riga: 1, colonna: 1))))
                return sonda.controllaRegistro(prima: base, dopo: dopo,
                                               osservataDalGiocatore: { _ in false })
            }),
            ("vista_avversaria_rivela_ignoto", {
                // La vista dell'avversario contiene una casella del giocatore che
                // l'avversario NON osserva: deciderebbe su informazione non posseduta
                // (§5.11.1). La sonda lo coglie perché la vista e l'osservazione arrivano
                // da fuori.
                sonda.controllaVistaAvversario(stato: base, note: [Cella(riga: 5, colonna: 5)],
                                               osservataDallAvversario: { _ in false })
            }),
            ("esploratori_in_battaglia", {
                // Un ESPLORATORE è l'intruso di un'imboscata scattata: non innesca battaglia
                // (§5.4.1). Si rende ids[0] esploratore e lo si mette come intruso in sospeso.
                sonda.controlla(stato: statoCon { s in
                    let g = s.gruppi[ids[0]]!
                    s.gruppi[ids[0]] = Gruppo(id: g.id, parte: g.parte, nome: g.nome, posizione: g.posizione,
                                              composizione: g.composizione,
                                              categoria: .ricognizione(competenza: 3), azioneSpesa: false)
                    s.imboscateInSospeso = [ImboscataInSospeso(casella: g.posizione,
                                            imboscante: .avversario, intruso: ids[0], giorno: 1)]
                })
            }),
            ("imboscata_da_ingresso_non_armato", {
                // Un'imboscata scattata all'ingresso di un gruppo NON armato (§5.11): l'intruso
                // è una formazione non armata, che non fa scattare alcuna imboscata.
                sonda.controlla(stato: statoCon { s in
                    let g = s.gruppi[ids[0]]!
                    s.gruppi[ids[0]] = Gruppo(id: g.id, parte: g.parte, nome: g.nome, posizione: g.posizione,
                                              composizione: g.composizione,
                                              categoria: .nonArmata(carico: 2, sogliaProtezione: 1),
                                              azioneSpesa: false)
                    s.imboscateInSospeso = [ImboscataInSospeso(casella: g.posizione,
                                            imboscante: .avversario, intruso: ids[0], giorno: 1)]
                })
            }),
            ("sabotaggio_non_disperde", {
                // Un sabotaggio RIUSCITO che lascia la formazione bersaglio al suo posto (§5.10.2).
                let pos = base.gruppiOrdinati[0].posizione
                let idBers = IdGruppo(99)
                var prima = base
                prima.gruppi[idBers] = Gruppo(id: idBers, parte: .avversario, nome: "lupo", posizione: pos,
                                              composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)],
                                              categoria: .nonArmata(carico: 5, sogliaProtezione: 1),
                                              azioneSpesa: false)
                var dopo = prima
                dopo.gruppi[ids[0]]!.azioneSpesa = true  // l'attore ha agito ma il bersaglio RESTA
                let ev: [EventoCampagna] = [.sabotaggioCompiuto(gruppo: ids[0],
                                            nome: prima.gruppi[ids[0]]!.nome, casella: pos, riuscito: true)]
                return sonda.controlla(prima: prima, comando: .sabotaggio(gruppo: ids[0]),
                                       dopo: dopo, eventi: ev, adiacenti: griglia.adiacenti)
            }),
            ("studio_confermato_indebito", {
                // Uno studio che porta a confermato una formazione che NON è il bersaglio
                // co-locato (§5.10.2): `studiati` guadagna un id che non è bersaglio lecito.
                let pos = base.gruppiOrdinati[0].posizione
                let prima = base
                var dopo = prima
                dopo.gruppi[ids[0]]!.azioneSpesa = true
                dopo.studiati[.giocatore] = [IdGruppo(99)]  // non co-locato, non esiste: illecito
                let ev: [EventoCampagna] = [.studioCompiuto(gruppo: ids[0],
                                            nome: prima.gruppi[ids[0]]!.nome, casella: pos)]
                return sonda.controlla(prima: prima, comando: .studioApprofondito(gruppo: ids[0]),
                                       dopo: dopo, eventi: ev, adiacenti: griglia.adiacenti)
            }),
            ("nuova_azione_non_conclude", {
                // Un'esplorazione che NON consuma la giornata dell'agente: guadagnerebbe una
                // giornata (§5.6.0.5). `dopo` lascia ids[0] senza azione spesa e non in agguato.
                sonda.controlla(prima: base, comando: .esplorazione(gruppo: ids[0]),
                                dopo: base, eventi: [], adiacenti: griglia.adiacenti)
            }),
            ("studiato_non_avversario", {
                // Una formazione PROPRIA dichiarata studiata: il gioco dichiarerebbe il falso su
                // una conoscenza (§12). ids[0] è del giocatore, non un bersaglio avversario.
                sonda.controlla(stato: statoCon { s in s.studiati[.giocatore] = [ids[0]] })
            }),
            // Incarico 21 — i tre nuovi cancelli dell'imboscata come ordine che si rinnova.
            ("appostato_senza_azione", {
                // Un appostato che NON ha speso l'azione: violerebbe la decisione 1 (l'imboscata
                // consuma la giornata), e non si azzererebbe all'apertura — la cascata dell'incarico 20.
                sonda.controlla(stato: statoCon { s in
                    s.gruppi[ids[0]]!.ordineImboscata = true
                    s.gruppi[ids[0]]!.azioneSpesa = false
                })
            }),
            ("occultamento_violato", {
                // Un appostato del giocatore la cui casella l'avversario CONFERMA senza averla
                // scoperta: il gioco dichiarerebbe il falso (§5.11.1). La conoscenza del nemico è
                // iniettata mutante a «confermato».
                let s = statoCon { s in
                    s.gruppi[ids[0]]!.ordineImboscata = true
                    s.gruppi[ids[0]]!.azioneSpesa = true
                }
                return sonda.controllaOccultamento(stato: s, conoscenzaDelNemico: { _, _ in .confermato })
            }),
            ("partita_non_terminata", {
                // Una corsa che eccede le giornate dichiarate: il turno dell'avversario o la
                // cascata delle chiusure non si è fermato (il difetto dell'incarico 20).
                sonda.controllaTerminazione(giorniTrascorsi: 100, limite: 40)
            }),
            // Incarico 22 — i due nuovi cancelli dell'avvistamento.
            ("nessun_avvistamento_in_partita", {
                // Una partita CONTRO l'avversario chiusa senza un solo avvistamento del giocatore:
                // l'avversario non si è mai manifestato (il difetto della build 23). Il conteggio è
                // iniettato a zero con avversario presente.
                sonda.controllaAvvistamentoAvvenuto(avvistamenti: 0, conAvversario: true)
            }),
            ("avvistamento_senza_formazione", {
                // Un avvistamento annotato su una casella che il giocatore OSSERVA ma dove NON c'è
                // alcuna formazione avversaria: il gioco dichiarerebbe il falso (§5.6.11). base non ha
                // avversari, sicché qualunque casella osservata è priva di formazione.
                var dopo = base
                dopo.registro.append(VoceRegistro(numero: 0, giorno: 1,
                    fatto: .formazioneAvversariaAvvistata(casella: Cella(riga: 1, colonna: 1))))
                return sonda.controllaRegistro(prima: base, dopo: dopo,
                                               osservataDalGiocatore: { _ in true })
            }),
            // Incarico 39 — la mossa avversaria detta col suo senso deve essere vera.
            ("mossa_non_vera", {
                // Una mossa annotata su una casella che il giocatore osserva ma dove non c'è alcuna formazione
                // avversaria, in una campagna che non è della terza edizione: base non ha avversari né regole.
                var dopo = base
                dopo.registro.append(VoceRegistro(numero: 0, giorno: 1, fatto: .mossaAvversariaOsservata(
                    MossaOsservata(senso: .marciaSulQuartierGenerale, da: Cella(riga: 1, colonna: 1),
                                   a: Cella(riga: 2, colonna: 1)))))
                return sonda.controllaRegistro(prima: base, dopo: dopo, osservataDalGiocatore: { _ in true })
            }),
            // Incarico 41 — il tempo cambia senza che una giornata si sia aperta.
            ("meteo_fuori_regola", {
                var prima = base, dopo = base
                prima.regole = RegoleDiCampagna(giornatePerLaPresa: 3, edizione: 5, ufficiale: "ardan", semeDelMeteo: 1)
                dopo.regole = prima.regole
                prima.meteo = MeteoDiCampagna(seme: 1)
                dopo.meteo = MeteoDiCampagna(seme: 1, piove: true)
                return sonda.controllaIlMeteo(prima: prima, dopo: dopo)
            }),
            // Incarico 43 — un gruppo senza macchine ne porta di guaste, su un fronte che non le logora.
            ("macchine_fuori_regola", {
                var dopo = base
                for id in dopo.gruppi.keys { dopo.gruppi[id]!.macchine = MacchineDelGruppo(logorio: 2, guaste: ["macchina_tiro"]) }
                return sonda.controllaLeMacchine(prima: base, dopo: dopo, valori: nil)
            }),
            // Incarico 23 — lo scenario iniziale deve schierare le tre categorie per entrambe le parti.
            ("categoria_mancante_nello_scenario", {
                // Uno scenario di soli armati per il giocatore, senza avversario: come quello che
                // arrivava in mano al giocatore prima dell'incarico 23. Mancano cinque categorie.
                sonda.controllaCategorieScenario(nome: "guasto", scenario:
                    ScenarioCampagna(mappa: "pianura_lunga",
                                     gruppiGiocatore: [.init(riga: 10, colonna: 6,
                                                             composizione: Self.composizioneLeggera)]))
            }),
            // Incarico 24 — i quattro invarianti del passaggio alla battaglia e del ritorno.
            ("forza_non_conservata_nel_passaggio", {
                // Un esito che riporta più atomi (5) dei superstiti realmente contati (3): una forza
                // duplicata nel passaggio fra i due piani.
                let esito = Self.esitoDiProva(ids: ids, composizioneGiocatore: [Reparto(archetipo: "fanteria_leggera", atomi: 5)])
                return sonda.controllaConservazioneForze(esito: esito, superstiti: [.giocatore: 3, .avversario: 0])
            }),
            // Incarico 34 — chi torna troppo pochi per uno sciame rientra in patria: un esito che li perde, o
            // che li lascia sulla mappa, non conserva le forze.
            ("forza_non_conservata_nel_passaggio", {
                let perduti = Self.esitoDiProva(ids: ids, composizioneGiocatore: [])
                return sonda.controllaConservazioneForze(esito: perduti, superstiti: [.giocatore: 3, .avversario: 3],
                                                         formanoUnoSciame: [.giocatore: false])
            }),
            ("forza_non_conservata_nel_passaggio", {
                let sullaMappa = Self.esitoDiProva(ids: ids, composizioneGiocatore: [Reparto(archetipo: "fanteria_leggera", atomi: 2)])
                return sonda.controllaConservazioneForze(esito: sullaMappa, superstiti: [.giocatore: 2, .avversario: 3],
                                                         formanoUnoSciame: [.giocatore: false])
            }),
            ("ritorno_in_campagna_scorretto", {
                // L'esito dichiara il gruppo del giocatore ANNIENTATO (composizione vuota), ma sullo
                // stato dopo il ritorno il gruppo è ancora sulla mappa: annientato non sparito.
                let esito = Self.esitoDiProva(ids: ids, composizioneGiocatore: [])
                let inSospeso = Self.battagliaDiProva(ids: ids)
                return sonda.controllaRitornoInCampagna(inSospeso: inSospeso, esito: esito, dopo: base)
            }),
            ("blocco_battaglia_non_effettivo", {
                // C'è una battaglia in sospeso, ma un comando NON è respinto col motivo dovuto.
                sonda.controllaBloccoBattaglia(haBattagliaInSospeso: true, motivoDelComando: nil)
            }),
            ("rigiocatura_battaglia_divergente", {
                // Due impronte diverse per la stessa battaglia: la rigiocatura non la riproduce.
                sonda.controllaRigiocaturaBattaglia(casella: Cella(riga: 1, colonna: 1),
                    improntaGiocata: "aaaa", improntaRigiocata: "bbbb")
            }),
            // Incarico 25 — la giocabilità: nessun gruppo non-agito senza azioni disponibili.
            ("gruppo_bloccato_senza_azioni", {
                // Un gruppo NON-agito per cui NESSUN comando è disponibile (`ordinabile` falso), e
                // NESSUNA battaglia in sospeso (il blocco non è legittimo): il blocco irreversibile
                // del titolare. `base` porta gruppi non-agiti e nessuna battaglia in sospeso.
                sonda.controllaGiocabilita(stato: base, ordinabile: { _ in false })
            }),
            ("battaglia_non_conclusa_nel_limite", {
                // Una battaglia non conclusa (concluso falso) con i giri al limite: il blocco dentro
                // la battaglia — la sbilanciata che non si chiudeva. Il caso guasto è fornito alla
                // sonda dall'esterno, come per la terminazione della partita.
                sonda.controllaConclusioneBattaglia(concluso: false, giri: 300, limite: 300)
            }),
            // Incarico 28 — nessun gesto del giocatore toglie un'azione all'avversario.
            ("azione_avversaria_sottratta", {
                // Un gruppo avversario ATTENDEVA; dopo il gesto del giocatore la giornata è passata e
                // il gruppo non ha alcun comando proprio: ha perso l'azione. È ciò che faceva il tasto
                // «Chiudi la giornata» fino alla build 28, che segnava spesa la sua giornata.
                var dopo = conAvversario; dopo.giorno += 1
                return sonda.controllaAzioniAvversarie(attesaPrima: [idAvversario],
                                                       giornoPrima: conAvversario.giorno,
                                                       dopo: dopo, comandatiDallAvversario: [])
            }),
            ("occupazione_incoerente", {
                // Un'occupazione su una casella che non è un quartier generale.
                sonda.controlla(stato: occupato { $0.occupazioni![0] = OccupazioneDelQuartierGenerale(
                    casella: Cella(riga: 5, colonna: 5), occupante: .giocatore, giornate: 0) })
            }),
            ("presa_incoerente", {
                // Tutti i quartieri generali dell'avversario presi, e la campagna va avanti.
                sonda.controlla(stato: occupato { $0.occupazioni = []
                                                   $0.quartieriGeneraliPresi = [$0.mappa.quartierGeneraleAvversario] })
            }),
            ("fortezza_incoerente", {
                // La guarnigione in campo senza una battaglia, e ancora dentro (incarico 42).
                sonda.controlla(stato: occupato {
                    let rocca = Cella(riga: 5, colonna: 5), id = IdGruppo(90)
                    $0.fortezze = [Fortezza(riga: 5, colonna: 5, parte: .avversario, guarnigione: [Reparto(archetipo: "fanteria_leggera", atomi: 6)])]
                    $0.gruppi[id] = Gruppo(id: id, parte: .avversario, nome: MotoreCampagna.nomeDellaGuarnigione, posizione: rocca,
                                           composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6)], azioneSpesa: true)
                    $0.gruppi[id]!.dellaFortezza = rocca
                })
            }),
            ("occupazione_contata_troppo", {
                // Due giornate contate in una chiusura sola.
                sonda.controllaConteggioDellOccupazione(prima: occupato { _ in },
                                                        dopo: occupato { $0.occupazioni![0].giornate += 2 }, giornateChiuse: 1)
            }),
        ]
    }

    /// Una battaglia in sospeso di prova, coi due primi gruppi come contendenti.
    static func battagliaDiProva(ids: [IdGruppo]) -> BattagliaInSospeso {
        BattagliaInSospeso(identificatore: "battaglia-1-1-1", casella: Cella(riga: 1, colonna: 1),
                           gruppoGiocatore: ids[0], gruppoAvversario: ids[1],
                           primoOccupante: .avversario, imboscante: nil, giorno: 1)
    }

    /// Un esito di prova: il giocatore sconfitto e annientato salvo `composizioneGiocatore`,
    /// l'avversario vincitore con un reparto superstite nella casella contesa.
    /// Il conto giusto non dà violazioni (incarico 34): chi torna troppo pochi per uno sciame non è sulla mappa,
    /// e i suoi atomi — superstiti e resti — sono tutti fra quelli che rientrano in patria.
    func test_01_4_10_2_la_conservazione_conta_gli_uomini_che_rientrano_in_patria() throws {
        let ids = try stato(gruppi: [(10, 6), (10, 5)]).gruppiOrdinati.map(\.id)
        let giusto = EsitoInCampagna(identificatore: "battaglia-1-1-1", casella: Cella(riga: 1, colonna: 1),
                                     sconfitto: .giocatore, modo: .annientamento, gruppoGiocatore: ids[0], gruppoAvversario: ids[1],
                                     composizioneGiocatore: [], composizioneAvversario: [Reparto(archetipo: "fanteria_leggera", atomi: 3)],
                                     posizioneGiocatore: nil, posizioneAvversario: Cella(riga: 1, colonna: 1),
                                     dispersiGiocatore: 3, rientratiGiocatore: [Reparto(archetipo: "fanteria_leggera", atomi: 3)])
        XCTAssertEqual(sonda.controllaConservazioneForze(esito: giusto, superstiti: [.giocatore: 2, .avversario: 3],
                                                         resti: [.giocatore: 1], formanoUnoSciame: [.giocatore: false]), [])
    }

    static func esitoDiProva(ids: [IdGruppo], composizioneGiocatore: [Reparto]) -> EsitoInCampagna {
        EsitoInCampagna(identificatore: "battaglia-1-1-1", casella: Cella(riga: 1, colonna: 1),
                        sconfitto: .giocatore, modo: .annientamento,
                        gruppoGiocatore: ids[0], gruppoAvversario: ids[1],
                        composizioneGiocatore: composizioneGiocatore,
                        composizioneAvversario: [Reparto(archetipo: "fanteria_leggera", atomi: 3)],
                        posizioneGiocatore: composizioneGiocatore.isEmpty ? nil : Cella(riga: 2, colonna: 1),
                        posizioneAvversario: Cella(riga: 1, colonna: 1))
    }

    /// Il cancello delle tre categorie nello scenario iniziale (incarico 23) scatta su uno scenario
    /// di soli armati e tace su uno ben formato; e — la garanzia vera — i TRE scenari GIOCABILI di
    /// `scenari-campagna.json`, quelli che arrivano in mano al giocatore, le schierano tutte per
    /// entrambe le parti. È il cancello che rende impossibile ripetere il difetto delle build che
    /// consegnavano al giocatore uno scenario di soli armati senza avversario né esploratori.
    func test_incarico_23_lo_scenario_iniziale_schiera_le_tre_categorie() throws {
        // Guasto: solo armati, nessun avversario. Scatta, e nomina le categorie mancanti.
        let guasto = ScenarioCampagna(mappa: "pianura_lunga",
            gruppiGiocatore: [.init(riga: 10, colonna: 6, composizione: Self.composizioneLeggera)])
        let violazioni = sonda.controllaCategorieScenario(nome: "guasto", scenario: guasto).map(\.description)
        XCTAssertTrue(violazioni.contains("categoria_mancante_nello_scenario:scenario=guasto:parte=giocatore:categoria=ricognizione"),
                      "manca la ricognizione del giocatore: \(violazioni)")
        XCTAssertTrue(violazioni.contains("categoria_mancante_nello_scenario:scenario=guasto:parte=avversario:categoria=armato"),
                      "manca del tutto l'avversario: \(violazioni)")

        // Sano: le tre categorie per entrambe le parti. Tace.
        func trio(_ r: Int) -> [ScenarioCampagna.GruppoIniziale] { [
            .init(riga: r, colonna: 4, composizione: Self.composizioneLeggera),
            .init(riga: r, colonna: 5, composizione: Self.composizioneLeggera, categoria: "ricognizione", competenza: 3),
            .init(riga: r, colonna: 6, composizione: Self.composizioneLeggera, categoria: "non_armata", carico: 4, sogliaProtezione: 2),
        ] }
        XCTAssertEqual(sonda.controllaCategorieScenario(nome: "sano",
            scenario: ScenarioCampagna(mappa: "pianura_lunga", gruppiGiocatore: trio(10), gruppiAvversario: trio(1))), [])

        // La garanzia sul FILE giocabile: i tre scenari che il giocatore apre non hanno violazioni.
        let url = Contenuti.valoriDiFabbrica.appendingPathComponent("scenari-campagna.json")
        let scenari = try JSONDecoder().decode([String: ScenarioCampagna].self, from: Data(contentsOf: url))
        XCTAssertEqual(scenari.count, 3, "i tre scenari giocabili: piccola, media, grande")
        for (nome, scenario) in scenari {
            XCTAssertEqual(sonda.controllaCategorieScenario(nome: nome, scenario: scenario).map(\.description), [],
                           "lo scenario giocabile «\(nome)» non schiera le tre categorie per entrambe le parti")
        }
    }

    // MARK: - Attrezzo

    private func banchino() throws -> BancoCampagna {
        BancoCampagna(motore: motore, valoriCampagna: valoriCampagna,
                      scenari: try ScenariCampagna.carica(da: Verifica.Ambiente.scenariCampagnaDiFabbrica))
    }

    /// Il banco GENERA i fenomeni della ricognizione, non li rende soltanto possibili
    /// (incarico 19): esplorazioni riuscite, a mani vuote, notati, perduti; sabotaggi armati
    /// e da esploratori (riusciti e falliti); studi. Ciascuno positivo sullo scenario dedicato,
    /// e nessuna violazione. Stampa le frequenze per il resoconto.
    func test_incarico_19_il_banco_genera_i_fenomeni_della_ricognizione() throws {
        let banco = try banchino()
        let voce = banco.scenari.scenari.first { $0.identificatore == "ricognizione_imboscate_pianura" }!
        let corsa = try banco.corri(voce, giornate: banco.scenari.giornateGenerate)
        print("FENOMENI ricognizione_imboscate_pianura:"
              + " esplorazioni_riuscite=\(corsa.esplorazioniRiuscite)"
              + " a_mani_vuote=\(corsa.esplorazioniAManiVuote)"
              + " notati=\(corsa.esploratoriNotati)"
              + " perduti=\(corsa.esploratoriPerduti)"
              + " sabotaggi_armati=\(corsa.sabotaggiArmati)"
              + " sabotaggi_esploratori=\(corsa.sabotaggiEsploratori)"
              + " sabotaggi_falliti=\(corsa.sabotaggiFalliti)"
              + " studi=\(corsa.studi)"
              + " imboscate_piazzate=\(corsa.imboscatePiazzate)"
              + " imboscate_scattate=\(corsa.imboscateScattate)"
              + " aggiramenti=\(corsa.aggiramenti)"
              + " violazioni=\(corsa.violazioni.count) \(corsa.violazioni.joined(separator: ";"))")
        XCTAssertTrue(corsa.violazioni.isEmpty, "nessuna violazione: \(corsa.violazioni)")
        // I fenomeni della ricognizione sono esercitati: la loro somma è positiva.
        XCTAssertGreaterThan(corsa.esplorazioniRiuscite + corsa.esplorazioniAManiVuote
                             + corsa.esploratoriNotati + corsa.esploratoriPerduti, 0, "nessuna esplorazione")
        XCTAssertGreaterThan(corsa.studi, 0, "nessuno studio approfondito")
        XCTAssertGreaterThan(corsa.sabotaggiEsploratori + corsa.sabotaggiFalliti, 0, "nessun sabotaggio da esploratori")
        XCTAssertGreaterThan(corsa.sabotaggiArmati, 0, "nessun sabotaggio armato")
        // Tutti e quattro gli esiti dell'esplorazione sono esercitati (i tre richiesti —
        // riuscite, a mani vuote, notati — più i perduti).
        XCTAssertGreaterThan(corsa.esplorazioniRiuscite, 0)
        XCTAssertGreaterThan(corsa.esplorazioniAManiVuote, 0)
        XCTAssertGreaterThan(corsa.esploratoriNotati, 0)
    }

    /// I FENOMENI dell'imboscata come ordine che si rinnova (incarico 21): sugli scenari con
    /// avversario il banco genera GIORNATE con tutti i gruppi di una parte appostati e imboscate
    /// SCATTATE (un armato che entra in una casella occultata e vi cade). Stampa le frequenze. La
    /// scoperta dagli esploratori e la caduta del GIOCATORE in un agguato occulto — deterministiche —
    /// sono esercitate e asserite dalle prove dedicate `RicognizioneImboscateTest` (§5.11.1). Ogni
    /// corsa termina senza violazioni: il difetto dell'incarico 20 è sciolto.
    func test_incarico_21_il_banco_genera_i_fenomeni_dell_imboscata() throws {
        let banco = try banchino()
        var tuttiAppostati = 0, scattate = 0, subite = 0, scoperte = 0
        for voce in banco.scenari.scenari where !voce.gruppiAvversario.isEmpty {
            let corsa = try banco.corri(voce, giornate: banco.scenari.giornateGenerate)
            print("FENOMENI-21 \(voce.identificatore): tuttiAppostati=\(corsa.giornateTuttiAppostati)"
                  + " scattate=\(corsa.imboscateScattate) subite=\(corsa.imboscateSubite)"
                  + " scoperte=\(corsa.imboscateScoperte) giornate=\(corsa.giornate) violazioni=\(corsa.violazioni.count)"
                  + " BATT giocate=\(corsa.battaglieGiocate) vinte=\(corsa.battaglieVinte) perse=\(corsa.battagliePerse) daImb=\(corsa.battaglieDaImboscata)")
            XCTAssertTrue(corsa.violazioni.isEmpty, "\(voce.identificatore): \(corsa.violazioni)")
            // Termina: o raggiunge il limite, o una battaglia ha chiuso la campagna prima (incarico
            // 24). La non terminazione oltre il limite la coglie l'invariante `partita_non_terminata`.
            XCTAssertTrue(corsa.giornate <= banco.scenari.giornateGenerate || corsa.battaglieGiocate > 0,
                           "\(voce.identificatore) non termina entro le giornate dichiarate")
            tuttiAppostati += corsa.giornateTuttiAppostati; scattate += corsa.imboscateScattate
            subite += corsa.imboscateSubite; scoperte += corsa.imboscateScoperte
        }
        XCTAssertGreaterThan(tuttiAppostati, 0, "nessuna giornata con tutti i gruppi di una parte appostati")
        XCTAssertGreaterThan(scattate, 0, "nessuna imboscata scattata (nessuno vi è caduto)")
    }

    /// Il banco GENERA partite che PROSEGUONO dopo le battaglie (incarico 25): non partite che si
    /// fermano allo scontro. Riporta, per ogni scenario con battaglie, quante GIORNATE la partita
    /// prosegue dopo la PRIMA battaglia — il caso che ha bloccato il titolare, la giornata dopo il
    /// ritorno — e pretende che la MEDIA sia ben oltre zero. Nessuna corsa produce l'invariante
    /// `gruppo_bloccato_senza_azioni`: la giocabilità dopo la battaglia è sorvegliata, non sperata.
    func test_incarico_25_il_banco_prosegue_dopo_le_battaglie() throws {
        let banco = try banchino()
        var conBattaglie = 0, sommaGiornateDopo = 0, massimo = 0
        for voce in banco.scenari.scenari {
            let corsa = try banco.corri(voce, giornate: banco.scenari.giornateGenerate)
            XCTAssertTrue(corsa.violazioni.isEmpty, "\(voce.identificatore): \(corsa.violazioni)")
            guard corsa.battaglieGiocate > 0 else { continue }
            conBattaglie += 1
            sommaGiornateDopo += corsa.giornateDopoLaPrimaBattaglia
            massimo = max(massimo, corsa.giornateDopoLaPrimaBattaglia)
            print("PROSEGUE-25 \(voce.identificatore): battaglie=\(corsa.battaglieGiocate)"
                  + " vinte=\(corsa.battaglieVinte) perse=\(corsa.battagliePerse)"
                  + " giornateDopoLaPrimaBattaglia=\(corsa.giornateDopoLaPrimaBattaglia) giornateTotali=\(corsa.giornate)")
        }
        XCTAssertGreaterThan(conBattaglie, 0, "nessuno scenario ha prodotto battaglie: il banco non le esercita")
        let media = sommaGiornateDopo / max(1, conBattaglie)
        print("PROSEGUE-25 MEDIA giornate dopo la prima battaglia = \(media) (max \(massimo), scenari con battaglie \(conBattaglie))")
        XCTAssertGreaterThan(massimo, 1,
            "nessuna partita prosegue oltre il ritorno dalla battaglia: il banco non esercita il caso del blocco (incarico 25)")
    }

    /// I FENOMENI dell'avvistamento (incarico 22): sugli scenari con avversario il banco misura,
    /// per ogni corsa, quante formazioni avversarie il giocatore avvista, in quale giornata la
    /// prima, il gap medio fra un avvistamento e il successivo, e quale porzione di mappa osserva.
    /// Stampa i numeri (il banco «riporta i numeri misurati a ogni corsa») e pretende che NESSUNA
    /// partita si chiuda con zero avvistamenti: è il difetto che il titolare vide giocando la build 23.
    func test_incarico_22_il_banco_genera_e_misura_gli_avvistamenti() throws {
        let banco = try banchino()
        var partiteConAvversario = 0, partiteConZeroAvvistamenti = 0, avvistamentiTotali = 0
        for voce in banco.scenari.scenari where !voce.gruppiAvversario.isEmpty {
            let corsa = try banco.corri(voce, giornate: banco.scenari.giornateGenerate)
            let perc = corsa.caselleOsservate * 100 / max(1, corsa.caselleTotali)
            print("FENOMENI-22 \(voce.identificatore): avvistamenti=\(corsa.avvistamenti)"
                  + " primo=\(corsa.primoAvvistamento.map(String.init) ?? "MAI")"
                  + " gap_medio=\(corsa.gapMedioAvvistamenti.map(String.init) ?? "-")"
                  + " osservate=\(corsa.caselleOsservate)/\(corsa.caselleTotali) (\(perc)%)"
                  + " giornate=\(corsa.giornate) violazioni=\(corsa.violazioni.count)")
            XCTAssertTrue(corsa.violazioni.isEmpty, "\(voce.identificatore): \(corsa.violazioni)")
            partiteConAvversario += 1
            avvistamentiTotali += corsa.avvistamenti
            if corsa.avvistamenti == 0 { partiteConZeroAvvistamenti += 1 }
            // Il criterio dell'incarico: un giocatore che gioca normalmente avvista l'avversario.
            XCTAssertGreaterThan(corsa.avvistamenti, 0,
                                 "\(voce.identificatore): l'avversario non si è mai manifestato")
        }
        XCTAssertGreaterThan(partiteConAvversario, 0, "nessuno scenario con avversario da misurare")
        XCTAssertEqual(partiteConZeroAvvistamenti, 0,
                       "in \(partiteConZeroAvvistamenti) partite il giocatore non avvista nulla")
        XCTAssertGreaterThan(avvistamentiTotali, 0, "il banco non genera alcun avvistamento")
    }

    /// Il cancello «nessun avvistamento in partita» (incarico 22) si è visto scattare e tacere dove
    /// deve: scatta con zero avvistamenti e avversario presente, tace con un avvistamento o senza
    /// avversario. È l'invariante che rende impossibile ripetere il difetto della build 23.
    func test_incarico_22_il_cancello_del_nessun_avvistamento_scatta_e_tace() throws {
        XCTAssertEqual(sonda.controllaAvvistamentoAvvenuto(avvistamenti: 0, conAvversario: true)
            .map(\.description), ["nessun_avvistamento_in_partita"],
            "con zero avvistamenti e avversario il cancello deve scattare")
        XCTAssertEqual(sonda.controllaAvvistamentoAvvenuto(avvistamenti: 1, conAvversario: true), [],
                       "con un avvistamento il cancello tace")
        XCTAssertEqual(sonda.controllaAvvistamentoAvvenuto(avvistamenti: 0, conAvversario: false), [],
                       "senza avversario non c'è nulla da avvistare")
    }

    /// IL CANCELLO DELLA MOSSA VERA (01 §14.5; progetto d'insieme §5.4; incarico 39). La mossa avversaria detta
    /// col suo senso passa la sonda quando è quella che il Motore produce, e la fa scattare in ciascuno dei modi
    /// in cui sarebbe falsa o direbbe ciò che il giocatore non osserva: la casella d'arrivo non osservata; nessuna
    /// formazione armata dove il registro la dà; un avversario ancora nella casella data per lasciata; un senso
    /// che non è quello della geografia; un ufficiale che non è quello del fronte; una campagna nata prima della
    /// terza edizione delle regole.
    func test_incarico_39_il_cancello_della_mossa_vera_scatta_e_tace() throws {
        // Sul guado: il gruppo del giocatore in riga 2, casella 5 osserva il quartier generale avversario (riga 1,
        // casella 4) e la casella davanti, dove la formazione avversaria esce.
        func campagna(edizione: Int) throws -> StatoCampagna {
            try FabbricaCampagna.crea(
                scenario: ScenarioCampagna(
                    mappa: "fronte_guado",
                    gruppiGiocatore: [.init(riga: 2, colonna: 5, composizione: Self.composizioneLeggera)],
                    gruppiAvversario: [.init(riga: 1, colonna: 4, composizione: Self.composizioneLeggera)],
                    calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                    regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan")),
                valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        }
        let prima = try campagna(edizione: 3)
        let suo = Cella(riga: 1, colonna: 4), davanti = Cella(riga: 2, colonna: 4)
        let avversario = try XCTUnwrap(prima.gruppi(di: .avversario).first)
        let mio = try XCTUnwrap(prima.gruppi(di: .giocatore).first)
        // La mossa VERA, dal Motore: l'avversario marcia, il giocatore resta, la giornata si chiude.
        var dopo = motore.applica(.marcia(gruppo: avversario.id, a: davanti,
                                          giorni: motore.costoInGiorni(da: suo, a: davanti, parte: .avversario, stato: prima)),
                                  parte: .avversario, stato: prima).0
        dopo = motore.applica(.presidio(gruppo: mio.id), parte: .giocatore, stato: dopo).0
        XCTAssertEqual(dopo.giorno, prima.giorno + 1)
        let vera = MossaOsservata(senso: .esceDalQuartierGenerale, da: suo, a: davanti, ufficiale: "ardan")
        XCTAssertTrue(dopo.registro.contains { $0.fatto == .mossaAvversariaOsservata(vera) }, "\(dopo.registro.map(\.fatto))")
        func viste(_ stato: StatoCampagna) -> (Cella) -> Bool { { self.motore.osservata($0, da: .giocatore, stato: stato) } }
        func codici(_ stato: StatoCampagna, osservata: ((Cella) -> Bool)? = nil) -> [String] {
            sonda.controllaRegistro(prima: prima, dopo: stato, osservataDalGiocatore: osservata ?? viste(stato))
                .map(\.description).filter { $0.hasPrefix("mossa_non_vera") || $0.hasPrefix("registro_rivela_ignoto") }
        }
        XCTAssertEqual(codici(dopo), [], "la mossa del Motore è vera")
        let voce = try XCTUnwrap(dopo.registro.first { $0.fatto == .mossaAvversariaOsservata(vera) }).numero
        /// Lo stato dopo, con la voce della mossa sostituita da un'altra.
        func con(_ mossa: MossaOsservata, _ modifica: (inout StatoCampagna) -> Void = { _ in }) -> StatoCampagna {
            var guasto = dopo
            let posto = guasto.registro.firstIndex { $0.numero == voce }!
            guasto.registro[posto] = VoceRegistro(numero: voce, giorno: guasto.registro[posto].giorno, fatto: .mossaAvversariaOsservata(mossa))
            modifica(&guasto)
            return guasto
        }
        // Ciò che il giocatore non osserva.
        XCTAssertEqual(codici(dopo, osservata: { _ in false }), ["registro_rivela_ignoto:voce=\(voce)"])
        // Nessuna formazione armata dove il registro la dà.
        XCTAssertEqual(codici(con(vera) { $0.gruppi[avversario.id]!.posizione = Cella(riga: 1, colonna: 5) }),
                       ["mossa_non_vera:voce=\(voce):motivo=arrivo_senza_formazione"])
        // Data per uscita di vista, e nella casella lasciata un avversario c'è ancora.
        XCTAssertEqual(codici(con(MossaOsservata(senso: .esceDalQuartierGenerale, da: suo, a: nil, ufficiale: "ardan")) {
            $0.gruppi[avversario.id]!.posizione = suo }),
                       ["mossa_non_vera:voce=\(voce):motivo=partenza_ancora_occupata"])
        // Un senso che non è quello della geografia.
        XCTAssertEqual(codici(con(MossaOsservata(senso: .siAllontana, da: suo, a: davanti, ufficiale: "ardan"))),
                       ["mossa_non_vera:voce=\(voce):motivo=senso"])
        // Un ufficiale che non è quello del fronte.
        XCTAssertEqual(codici(con(MossaOsservata(senso: .esceDalQuartierGenerale, da: suo, a: davanti, ufficiale: "tisa"))),
                       ["mossa_non_vera:voce=\(voce):motivo=ufficiale"])
        // Una campagna della seconda edizione, che le mosse non le dice.
        var diPrima = try campagna(edizione: 2)
        diPrima.gruppi[diPrima.gruppi(di: .avversario)[0].id]!.posizione = davanti
        diPrima.giorno = dopo.giorno
        diPrima.registro = [VoceRegistro(numero: voce, giorno: prima.giorno, fatto: .mossaAvversariaOsservata(vera))]
        XCTAssertEqual(sonda.controllaRegistro(prima: try campagna(edizione: 2), dopo: diPrima,
                                               osservataDalGiocatore: viste(diPrima)).map(\.description),
                       ["mossa_non_vera:voce=\(voce):motivo=edizione"])
    }

    /// Il cancello «avvistamento senza formazione» (incarico 22) distingue le tre condizioni: una
    /// casella non osservata è una fuga d'informazione (registro_rivela_ignoto); una osservata ma
    /// vuota di avversario è un avvistamento del falso (avvistamento_senza_formazione); una osservata
    /// con l'avversario davvero lì è legittima e non scatta nulla. È la garanzia che nessun annuncio
    /// dichiari un avvistamento che non corrisponde a una formazione realmente osservata.
    func test_incarico_22_il_cancello_dell_avvistamento_senza_formazione_scatta_e_tace() throws {
        let base = try stato(gruppi: [(10, 6), (10, 5)])
        let casella = Cella(riga: 4, colonna: 4)
        func conAvvistamento(_ s: StatoCampagna) -> StatoCampagna {
            var d = s
            d.registro.append(VoceRegistro(numero: 0, giorno: 1,
                fatto: .formazioneAvversariaAvvistata(casella: casella)))
            return d
        }
        // Osservata ma senza avversario: dichiara il falso.
        XCTAssertEqual(sonda.controllaRegistro(prima: base, dopo: conAvvistamento(base),
                                               osservataDalGiocatore: { _ in true }).map(\.description),
                       ["avvistamento_senza_formazione:riga=4:casella=4"])
        // Un avversario DAVVERO sulla casella osservata: legittimo, nessuna violazione.
        var conNemico = base
        conNemico.gruppi[IdGruppo(99)] = Gruppo(id: IdGruppo(99), parte: .avversario, nome: "lupo",
            posizione: casella, composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)],
            azioneSpesa: false)
        XCTAssertEqual(sonda.controllaRegistro(prima: base, dopo: conAvvistamento(conNemico),
                                               osservataDalGiocatore: { _ in true }), [])
    }
}