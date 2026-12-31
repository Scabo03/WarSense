import XCTest
import Motore
import Dati
import Contenuti

/// LE MOSSE DELL'UFFICIALE DETTE COL LORO SENSO (01 §14.5; progetto d'insieme §5.4; incarico 39, chiude S36b):
/// nelle campagne della terza edizione delle regole la formazione armata che il giocatore VEDEVA in una casella
/// e vede in un'altra non è più un avvistamento ma una mossa — esce dal proprio quartier generale, vi torna,
/// marcia sul suo, se ne allontana —, con l'ufficiale che comanda il fronte; e quella che vede partire senza
/// vedere dove va non è più in vista. Ciò che non si osserva non si dice (01 §5.6.11).
///
/// Le campagne sono sulla mappa del fronte del guado: il quartier generale del giocatore è in riga 8,
/// casella 5, quello dell'avversario in riga 1, casella 4; il raggio di osservazione è di due caselle, senza
/// diagonali.
final class MosseOsservateTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    // MARK: - Attrezzi

    private let mio = Cella(riga: 8, colonna: 5)
    private let suo = Cella(riga: 1, colonna: 4)

    private func armato(_ riga: Int, _ colonna: Int) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6)])
    }

    /// Una campagna sul guado con l'edizione delle regole data e l'ufficiale Ardan.
    private func crea(_ giocatore: [ScenarioCampagna.GruppoIniziale], _ avversario: [ScenarioCampagna.GruppoIniziale],
                      edizione: Int = 3, ufficiale: IdentificatoreDati? = "ardan") throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: ufficiale)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func suoi(_ stato: StatoCampagna) -> [Gruppo] { stato.gruppiOrdinati.filter { $0.parte == .avversario } }
    private func miei(_ stato: StatoCampagna) -> [Gruppo] { stato.gruppiOrdinati.filter { $0.parte == .giocatore } }

    /// Chiude la giornata in corso con l'ordine di restare a ogni gruppo che non l'ha conclusa, e ne dà i fatti.
    private func chiudi(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        let giorno = stato.giorno
        for gruppo in stato.gruppiOrdinati where stato.giorno == giorno && stato.conclusione == nil {
            guard stato.gruppi[gruppo.id]?.haConclusoLaGiornata == false,
                  let ordine = motore.ordineDiRestare(per: gruppo.id, parte: gruppo.parte, stato: stato) else { continue }
            let (dopo, fatti) = motore.applica(ordine, parte: gruppo.parte, stato: stato)
            stato = dopo; eventi += fatti
        }
        return eventi
    }

    /// Fa marciare quei gruppi, ciascuno nella sua casella, e chiude le giornate finché l'ultimo non è arrivato:
    /// i fatti di tutte le giornate, come il Motore li dà prima della proiezione per il giocatore.
    private func muovi(_ stato: inout StatoCampagna, _ mosse: [(gruppo: Gruppo, a: Cella)],
                       file: StaticString = #filePath, line: UInt = #line) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        for mossa in mosse {
            let comando = ComandoCampagna.marcia(
                gruppo: mossa.gruppo.id, a: mossa.a,
                giorni: motore.costoInGiorni(da: mossa.gruppo.posizione, a: mossa.a, parte: mossa.gruppo.parte, stato: stato))
            XCTAssertNil(motore.valida(comando, parte: mossa.gruppo.parte, stato: stato).motivo, "\(comando)", file: file, line: line)
            let (dopo, fatti) = motore.applica(comando, parte: mossa.gruppo.parte, stato: stato)
            stato = dopo; eventi += fatti
        }
        for _ in 0..<6 where mosse.contains(where: { stato.gruppi[$0.gruppo.id]?.posizione != $0.a }) {
            eventi += chiudi(&stato)
        }
        for mossa in mosse {
            XCTAssertEqual(stato.gruppi[mossa.gruppo.id]?.posizione, mossa.a, "la marcia si compie", file: file, line: line)
        }
        return eventi
    }

    private func mosse(_ eventi: [EventoCampagna]) -> [MossaOsservata] {
        eventi.compactMap { if case .mossaAvversariaOsservata(let mossa) = $0 { return mossa } else { return nil } }
    }
    private func avvistamenti(_ eventi: [EventoCampagna]) -> [Cella] {
        eventi.compactMap { if case .formazioneAvversariaAvvistata(let casella) = $0 { return casella } else { return nil } }
    }
    /// L'ultima voce del registro che racconta una mossa avversaria.
    private func voceDellaMossa(_ stato: StatoCampagna) -> VoceRegistro? {
        stato.registro.last { if case .mossaAvversariaOsservata = $0.fatto { return true } else { return false } }
    }
    private func mosseNelRegistro(_ stato: StatoCampagna) -> [MossaOsservata] {
        stato.registro.compactMap { if case .mossaAvversariaOsservata(let mossa) = $0.fatto { return mossa } else { return nil } }
    }

    // MARK: - Il senso (la sola geografia)

    func test_il_senso_di_una_mossa_viene_dalla_geografia_e_tornare_vale_piu_di_uscire() throws {
        let griglia = try crea([armato(8, 5)], [armato(1, 4)]).griglia
        func senso(_ da: Cella, _ a: Cella?) -> SensoDellaMossa? {
            SensoDellaMossa.di(da: da, a: a, proprio: suo, altrui: mio, griglia: griglia)
        }
        XCTAssertEqual(senso(suo, Cella(riga: 2, colonna: 4)), .esceDalQuartierGenerale)
        XCTAssertEqual(senso(Cella(riga: 2, colonna: 4), suo), .tornaAlQuartierGenerale)
        XCTAssertEqual(senso(Cella(riga: 3, colonna: 5), Cella(riga: 4, colonna: 5)), .marciaSulQuartierGenerale)
        XCTAssertEqual(senso(Cella(riga: 4, colonna: 5), Cella(riga: 3, colonna: 5)), .siAllontana)
        // Entrare nel quartier generale di chi osserva è marciarvi sopra: la distanza scende a zero.
        XCTAssertEqual(senso(Cella(riga: 8, colonna: 4), mio), .marciaSulQuartierGenerale)
        // Di chi non è più in vista si sa soltanto se è uscito dal proprio quartier generale.
        XCTAssertEqual(senso(suo, nil), .esceDalQuartierGenerale)
        XCTAssertEqual(senso(Cella(riga: 3, colonna: 5), nil), .lasciaLaVista)
        // A distanza pari la mossa non ha un senso da dire: sulla griglia senza diagonali uno scatto non la dà mai.
        XCTAssertNil(senso(Cella(riga: 3, colonna: 4), Cella(riga: 3, colonna: 6)))
        for casella in griglia.tutteLeCaselle {
            for vicina in griglia.vicini(di: casella) {
                XCTAssertNotNil(senso(casella, vicina), "\(casella) → \(vicina)")
            }
        }
        // Ogni senso ha la sua chiave, e chi esce dal quartier generale ne ha due.
        XCTAssertEqual(MossaOsservata.casiDiRiferimento.filter { $0.ufficiale == nil }.map(\.chiave),
                       ["torna", "esce", "marcia_sul_tuo", "si_allontana", "si_muove", "esce_di_vista", "lascia_la_vista"])
    }

    /// Dalla quarta edizione delle regole (incarico 40; S37i) il verso si dice soltanto quando riguarda chi osserva:
    /// chi si avvicina entrando o avanzando nella sua metà della mappa marcia sul suo quartier generale, chi ne esce
    /// o vi arretra se ne allontana; nella metà di chi muove, «si muove». Uscire dal proprio quartier generale e
    /// tornarvi restano ciò che sono.
    func test_incarico_40_il_verso_si_dice_soltanto_nella_meta_di_chi_osserva() throws {
        let stato = try crea([armato(8, 5)], [armato(1, 4)])
        let griglia = stato.griglia
        func senso(_ da: Cella, _ a: Cella?) -> SensoDellaMossa? {
            SensoDellaMossa.di(da: da, a: a, proprio: suo, altrui: mio, griglia: griglia,
                               riguardaChiOsserva: { stato.mappa.nellaMeta(di: .giocatore, $0) })
        }
        func casella(_ riga: Int) -> Cella { Cella(riga: riga, colonna: 5) }
        XCTAssertEqual(senso(casella(2), casella(3)), .siMuove)
        XCTAssertEqual(senso(casella(3), casella(2)), .siMuove)
        XCTAssertEqual(senso(casella(3), casella(4)), .siMuove)
        XCTAssertEqual(senso(casella(4), casella(5)), .marciaSulQuartierGenerale, "entra nella metà di chi osserva")
        XCTAssertEqual(senso(casella(5), casella(6)), .marciaSulQuartierGenerale)
        XCTAssertEqual(senso(casella(6), casella(5)), .siAllontana)
        XCTAssertEqual(senso(casella(5), casella(4)), .siAllontana, "esce dalla metà di chi osserva")
        XCTAssertEqual(senso(suo, Cella(riga: 2, colonna: 4)), .esceDalQuartierGenerale)
        XCTAssertEqual(senso(Cella(riga: 2, colonna: 4), suo), .tornaAlQuartierGenerale)
        XCTAssertEqual(senso(casella(3), nil), .lasciaLaVista)
    }

    // MARK: - Ciò che il giocatore vede muoversi

    /// Il gruppo del giocatore sta in riga 2, casella 5: osserva il quartier generale avversario e la casella
    /// davanti. La formazione che ne esce e vi torna sotto i suoi occhi lo dice, con chi la comanda.
    func test_la_formazione_che_esce_dal_proprio_quartier_generale_e_vi_torna_lo_dice() throws {
        var stato = try crea([armato(2, 5)], [armato(1, 4)])
        let davanti = Cella(riga: 2, colonna: 4)
        var eventi = muovi(&stato, [(suoi(stato)[0], davanti)])
        let uscita = MossaOsservata(senso: .esceDalQuartierGenerale, da: suo, a: davanti, ufficiale: "ardan")
        XCTAssertEqual(mosse(eventi), [uscita])
        XCTAssertEqual(avvistamenti(eventi), [], "la mossa prende il posto dell'avvistamento")
        XCTAssertEqual(mosseNelRegistro(stato), [uscita], "ed entra nel registro")
        XCTAssertEqual(voceDellaMossa(stato)?.fatto.luogo, davanti, "la voce porta il fuoco dove la formazione è ora")
        // Il giocatore la riceve: è fra i fatti che la proiezione gli consegna.
        XCTAssertEqual(mosse(motore.proiettaPerIlGiocatore(eventi, stato: stato)), [uscita])

        eventi = muovi(&stato, [(suoi(stato)[0], suo)])
        let ritorno = MossaOsservata(senso: .tornaAlQuartierGenerale, da: davanti, a: suo, ufficiale: "ardan")
        XCTAssertEqual(mosse(eventi), [ritorno])
        XCTAssertEqual(mosseNelRegistro(stato), [uscita, ritorno])
    }

    /// Il gruppo del giocatore sta in riga 5, casella 5, sotto il guado. La formazione che scende verso il suo
    /// quartier generale marcia su di esso; quella che risale se ne allontana.
    func test_la_formazione_che_marcia_sul_quartier_generale_del_giocatore_e_quella_che_se_ne_allontana() throws {
        var stato = try crea([armato(5, 5)], [armato(3, 5)])
        let guado = Cella(riga: 4, colonna: 5), sopra = Cella(riga: 3, colonna: 5)
        var eventi = muovi(&stato, [(suoi(stato)[0], guado)])
        XCTAssertEqual(mosse(eventi), [MossaOsservata(senso: .marciaSulQuartierGenerale, da: sopra, a: guado, ufficiale: "ardan")])
        eventi = muovi(&stato, [(suoi(stato)[0], sopra)])
        XCTAssertEqual(mosse(eventi), [MossaOsservata(senso: .siAllontana, da: guado, a: sopra, ufficiale: "ardan")])
        XCTAssertEqual(avvistamenti(eventi), [])
    }

    /// La formazione che il giocatore NON vedeva partire resta un avvistamento, com'era: del verso non sa nulla.
    func test_la_formazione_che_entra_in_vista_da_dove_non_si_osservava_resta_un_avvistamento() throws {
        var stato = try crea([armato(5, 5)], [armato(2, 5)])
        let eventi = muovi(&stato, [(suoi(stato)[0], Cella(riga: 3, colonna: 5))])
        XCTAssertEqual(avvistamenti(eventi), [Cella(riga: 3, colonna: 5)])
        XCTAssertEqual(mosse(eventi), [])
        XCTAssertEqual(mosseNelRegistro(stato), [])
    }

    /// La ricognizione e le formazioni non armate restano avvistamenti: il loro muoversi non dice nulla
    /// dell'ufficiale, e il loro nome di categoria non è «formazione avversaria».
    func test_la_ricognizione_avversaria_che_si_muove_resta_un_avvistamento() throws {
        let esploratori = ScenarioCampagna.GruppoIniziale(
            riga: 3, colonna: 5, composizione: [.init(archetipo: "fanteria_leggera", atomi: 3)],
            categoria: "ricognizione", competenza: 5)
        var stato = try crea([armato(5, 5)], [armato(1, 4), esploratori])
        let ricognizione = try XCTUnwrap(suoi(stato).first { $0.categoria.eRicognizione })
        let eventi = muovi(&stato, [(ricognizione, Cella(riga: 3, colonna: 4))])
        XCTAssertEqual(mosse(eventi), [])
        // Riga 3, casella 4 è a tre caselle dal gruppo del giocatore: non la osserva, e nulla si dice.
        XCTAssertEqual(avvistamenti(eventi), [])
        let ritorno = muovi(&stato, [(try XCTUnwrap(stato.gruppi[ricognizione.id]), Cella(riga: 3, colonna: 5))])
        XCTAssertEqual(avvistamenti(ritorno), [Cella(riga: 3, colonna: 5)])
        XCTAssertEqual(mosse(ritorno), [])
    }

    // MARK: - Ciò che il giocatore vede sparire

    /// La formazione che lascia una casella che il giocatore osserva ancora, per una che non osserva, non è più
    /// in vista: lo si dice, e non si dice dove è andata.
    func test_la_formazione_che_esce_di_vista_lo_dice_senza_dire_dove_va() throws {
        var stato = try crea([armato(5, 5)], [armato(3, 5)])
        let sopra = Cella(riga: 3, colonna: 5)
        let eventi = muovi(&stato, [(suoi(stato)[0], Cella(riga: 2, colonna: 5))])
        let sparita = MossaOsservata(senso: .lasciaLaVista, da: sopra, a: nil, ufficiale: "ardan")
        XCTAssertEqual(mosse(eventi), [sparita])
        XCTAssertEqual(avvistamenti(eventi), [])
        XCTAssertEqual(voceDellaMossa(stato)?.fatto.luogo, sopra, "la voce porta il fuoco sulla casella lasciata")
        XCTAssertEqual(motore.conoscenza(di: Cella(riga: 2, colonna: 5), per: .giocatore, stato: stato), .inesplorato,
                       "la casella in cui è entrata il giocatore non la conosce")

        // Dal proprio quartier generale: esce, e non è più in vista.
        var alQuartierGenerale = try crea([armato(2, 5)], [armato(1, 4)])
        let uscita = muovi(&alQuartierGenerale, [(suoi(alQuartierGenerale)[0], Cella(riga: 1, colonna: 3))])
        XCTAssertEqual(mosse(uscita), [MossaOsservata(senso: .esceDalQuartierGenerale, da: suo, a: nil, ufficiale: "ardan")])
    }

    /// Se la casella in cui la formazione è entrata il giocatore non la osserva più ma la ricorda da ieri, la
    /// mappa gliela mostra ancora (01 §5.3): «non è più in vista» sarebbe falso, e non si dice nulla.
    func test_di_una_formazione_che_la_mappa_mostra_ancora_non_si_dice_che_non_e_piu_in_vista() throws {
        // Due gruppi del giocatore: uno sotto il guado, che osserva riga 3, casella 5; uno in riga 2, casella 7,
        // che osserva riga 2, casella 5 e se ne va proprio mentre la formazione avversaria vi entra.
        var stato = try crea([armato(5, 5), armato(2, 7)], [armato(3, 5)])
        _ = chiudi(&stato) // una giornata ferma: ciò che si osserva diventa ricordo
        let arrivo = Cella(riga: 2, colonna: 5)
        let osservatore = try XCTUnwrap(miei(stato).first { $0.posizione == Cella(riga: 2, colonna: 7) })
        let eventi = muovi(&stato, [(suoi(stato)[0], arrivo), (osservatore, Cella(riga: 2, colonna: 8))])
        XCTAssertFalse(motore.osservata(arrivo, da: .giocatore, stato: stato), "nessuno la osserva più")
        XCTAssertEqual(motore.conoscenza(di: arrivo, per: .giocatore, stato: stato), .confermato,
                       "ma il ricordo è di ieri, e la mappa la mostra")
        XCTAssertEqual(mosse(eventi), [])
        XCTAssertEqual(avvistamenti(eventi), [])
    }

    // MARK: - Le campagne nate prima

    /// Una campagna della seconda edizione delle regole non dice le mosse: gli stessi fatti restano
    /// avvistamenti, e il suo registro è quello di prima (00 §15).
    func test_00_15_una_campagna_della_seconda_edizione_non_dice_le_mosse() throws {
        var stato = try crea([armato(2, 5)], [armato(1, 4)], edizione: 2)
        let davanti = Cella(riga: 2, colonna: 4)
        var eventi = muovi(&stato, [(suoi(stato)[0], davanti)])
        XCTAssertEqual(avvistamenti(eventi), [davanti])
        eventi += muovi(&stato, [(suoi(stato)[0], Cella(riga: 3, colonna: 4))])
        eventi += muovi(&stato, [(suoi(stato)[0], Cella(riga: 3, colonna: 3))]) // esce di vista: nulla
        XCTAssertEqual(mosse(eventi), [])
        XCTAssertEqual(mosseNelRegistro(stato), [])
        // Nel registro, dell'avversario, i due avvistamenti di sempre (gli altri fatti sono del proprio gruppo,
        // che la formazione uscita gli ha tagliato i rifornimenti).
        XCTAssertEqual(stato.registro.map(\.fatto).filter { if case .formazioneAvversariaAvvistata = $0 { return true } else { return false } },
                       [.formazioneAvversariaAvvistata(casella: davanti),
                        .formazioneAvversariaAvvistata(casella: Cella(riga: 3, colonna: 4))])
    }

    /// Senza un ufficiale che comandi il fronte la mossa si dice lo stesso, senza nominare nessuno.
    func test_senza_un_ufficiale_la_mossa_non_nomina_nessuno() throws {
        var stato = try crea([armato(2, 5)], [armato(1, 4)], ufficiale: nil)
        let eventi = muovi(&stato, [(suoi(stato)[0], Cella(riga: 2, colonna: 4))])
        XCTAssertEqual(mosse(eventi), [MossaOsservata(senso: .esceDalQuartierGenerale, da: suo,
                                                      a: Cella(riga: 2, colonna: 4), ufficiale: nil)])
    }

    // MARK: - La presentazione prima della battaglia (01 §14.5)

    /// Ciò che si sa dell'ufficiale prima di una battaglia: chi è, la sua fama, e le battaglie già combattute
    /// su questo fronte, contate sul registro. Senza un ufficiale noto non c'è nulla da presentare.
    func test_01_14_5_prima_della_battaglia_si_sa_chi_comanda_e_come_sono_andate_le_altre() throws {
        var stato = try crea([armato(8, 5)], [armato(1, 4)], edizione: 2, ufficiale: "tisa")
        func presentazione(_ stato: StatoCampagna) -> VistaCampagna.PresentazioneDellUfficiale? {
            VistaCampagna(motore: motore, stato: stato, parte: .giocatore).presentazioneDellUfficiale
        }
        let tisa = UfficialeDelFronte(identificatore: "tisa", fama: .irruente)
        XCTAssertEqual(presentazione(stato), .init(ufficiale: tisa, battaglieVinte: 0, battagliePerse: 0))
        for (numero, sconfitto) in [false, true, true].enumerated() {
            stato.registro.append(VoceRegistro(numero: numero, giorno: numero + 2,
                                               fatto: .battagliaConclusa(casella: Cella(riga: 4, colonna: 5), giocatoreSconfitto: sconfitto)))
        }
        XCTAssertEqual(presentazione(stato), .init(ufficiale: tisa, battaglieVinte: 1, battagliePerse: 2))
        // Vale per ogni campagna che dichiara un ufficiale, anche nata prima della terza edizione: è soltanto
        // ciò che si dice, e non cambia lo stato.
        XCTAssertNotNil(presentazione(try crea([armato(8, 5)], [armato(1, 4)], edizione: 3, ufficiale: "ardan")))
        // Senza ufficiale, o con uno che i valori non conoscono, non si presenta nessuno.
        XCTAssertNil(presentazione(try crea([armato(8, 5)], [armato(1, 4)], ufficiale: nil)))
        XCTAssertNil(presentazione(try crea([armato(8, 5)], [armato(1, 4)], ufficiale: "nessuno")))
    }

    // MARK: - La codifica

    /// La voce del registro si scrive e si rilegge com'è, e la casella d'arrivo che non c'è non si scrive.
    func test_la_mossa_osservata_si_codifica_e_si_rilegge() throws {
        for mossa in MossaOsservata.casiDiRiferimento {
            let fatto = FattoRegistrato.mossaAvversariaOsservata(mossa)
            let dati = try JSONEncoder().encode(fatto)
            XCTAssertEqual(try JSONDecoder().decode(FattoRegistrato.self, from: dati), fatto)
            let testo = try XCTUnwrap(String(data: dati, encoding: .utf8))
            XCTAssertEqual(testo.contains("\"a\""), mossa.a != nil, testo)
            XCTAssertEqual(testo.contains("ufficiale"), mossa.ufficiale != nil, testo)
        }
        // Due mosse diverse danno due impronte diverse dello stato che le porta nel registro.
        let base = try crea([armato(8, 5)], [armato(1, 4)])
        var impronte = Set<String>()
        for mossa in MossaOsservata.casiDiRiferimento {
            var stato = base
            stato.registro = [VoceRegistro(numero: 0, giorno: 1, fatto: .mossaAvversariaOsservata(mossa))]
            impronte.insert(stato.impronta())
        }
        XCTAssertEqual(impronte.count, MossaOsservata.casiDiRiferimento.count)
    }
}
