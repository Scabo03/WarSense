import XCTest
import Motore
import Dati
import Contenuti

/// LO STRATEGA DI FRONTE (progetto d'insieme §5.3, §5.4; incarico 37): i compiti che l'ufficiale di un fronte
/// dà ai suoi gruppi, la fama che gli viene dalla propensione all'attacco, la memoria delle formazioni
/// osservate, e le regole della seconda edizione che lo accompagnano — il pareggio al vincitore della
/// battaglia, il proprio quartier generale come zona di rifornimento, la riserva che arriva.
///
/// Le campagne sono sulla mappa del fronte del guado: il quartier generale del giocatore è in riga 8,
/// casella 5, quello dell'avversario in riga 1, casella 4; il raggio di osservazione è di due caselle.
final class StrategaDiFronteTest: XCTestCase {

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
    private let ufficiali: [IdentificatoreDati] = ["velko", "ardan", "tisa"]

    private func armato(_ casella: Cella, _ atomi: Int = 6) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: casella.riga, colonna: casella.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    /// Una campagna della seconda edizione delle regole, con quell'ufficiale; `ufficiale` nullo: una campagna
    /// di prima, che la condotta a pesi governa.
    private func crea(_ giocatore: [ScenarioCampagna.GruppoIniziale], _ avversario: [ScenarioCampagna.GruppoIniziale],
                      ufficiale: IdentificatoreDati?, arrivi: [ScenarioCampagna.ArrivoProgrammato] = []) throws -> StatoCampagna {
        let regole = ufficiale.map { RegoleDiCampagna(giornatePerLaPresa: 3, edizione: RegoleDiCampagna.edizioneCorrente, ufficiale: $0) }
            ?? RegoleDiCampagna(giornatePerLaPresa: 3)
        return try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: giocatore, gruppiAvversario: avversario,
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: regole, arriviAvversari: arrivi),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    private func suoi(_ stato: StatoCampagna) -> [Gruppo] { stato.gruppiOrdinati.filter { $0.parte == .avversario } }
    private func miei(_ stato: StatoCampagna) -> [Gruppo] { stato.gruppiOrdinati.filter { $0.parte == .giocatore } }

    /// Il compito e l'ordine che lo stratega dà a quel gruppo; l'ordine è sempre valido.
    private func scelta(_ stato: StatoCampagna, _ gruppo: Gruppo, file: StaticString = #filePath, line: UInt = #line)
        throws -> (compito: StrategaDiFronte.Compito?, comando: ComandoCampagna) {
        let vista = motore.vistaAvversario(stato: stato)
        let s = try XCTUnwrap(vista.stratega, "la campagna non ha uno stratega", file: file, line: line)
        let comando = StrategaDiFronte().comando(per: gruppo, vista: vista, stratega: s)
        XCTAssertNil(motore.valida(comando, parte: .avversario, stato: stato).motivo, "\(comando)", file: file, line: line)
        // La condotta dell'avversario passa di lì: è lo stratega a decidere.
        XCTAssertEqual(CondottaAvversaria().comando(per: gruppo, vista: vista), comando, file: file, line: line)
        return (StrategaDiFronte().compito(per: gruppo, vista: vista, stratega: s), comando)
    }

    private func destinazione(_ comando: ComandoCampagna) -> Cella? {
        if case .marcia(_, let casella, _) = comando { return casella }
        return nil
    }

    /// Una casella a quella distanza dalla prima e — se dato — più vicina alla seconda di ogni altra candidata.
    private func casella(a distanza: Int, da centro: Cella, verso meta: Cella, _ stato: StatoCampagna) throws -> Cella {
        let griglia = stato.griglia
        var migliore: Cella?
        for riga in 1...griglia.righe {
            for colonna in 1...griglia.colonne {
                let c = Cella(riga: riga, colonna: colonna)
                guard griglia.distanza(c, centro) == distanza else { continue }
                if migliore.map({ griglia.distanza(c, meta) < griglia.distanza($0, meta) }) ?? true { migliore = c }
            }
        }
        return try XCTUnwrap(migliore)
    }

    /// Chiude una giornata con l'ordine di restare a ogni gruppo delle due parti.
    private func chiudi(_ stato: inout StatoCampagna, _ giornate: Int = 1) {
        for _ in 0..<giornate {
            let giorno = stato.giorno
            for gruppo in stato.gruppiOrdinati where stato.giorno == giorno && stato.conclusione == nil {
                guard stato.gruppi[gruppo.id]?.haConclusoLaGiornata == false,
                      let ordine = motore.ordineDiRestare(per: gruppo.id, parte: gruppo.parte, stato: stato) else { continue }
                stato = motore.applica(ordine, parte: gruppo.parte, stato: stato).0
            }
        }
    }

    // MARK: - La fama (progetto d'insieme §5.4)

    func test_progetto_5_4_la_fama_di_un_ufficiale_viene_dalla_sua_propensione_all_attacco() throws {
        let stratega = try XCTUnwrap(valoriCampagna.stratega)
        func fama(_ id: IdentificatoreDati) throws -> FamaDellUfficiale {
            stratega.fama(per: try XCTUnwrap(valori.ufficiali[id]).propensioneAttacco)
        }
        XCTAssertEqual(try fama("velko"), .prudente)
        XCTAssertEqual(try fama("ardan"), .intraprendente)
        XCTAssertEqual(try fama("tisa"), .irruente)
        // Le soglie stanno nei valori, e i tre gradi dicono tre dottrine diverse.
        XCTAssertLessThan(stratega.sogliaIntraprendente, stratega.sogliaIrruente)
        XCTAssertTrue(stratega.prudente.riunisceAlPresidio)
        XCTAssertFalse(stratega.prudente.prendeLOffensiva)
        XCTAssertTrue(stratega.intraprendente.prendeLOffensiva)
        XCTAssertFalse(stratega.intraprendente.assalta)
        XCTAssertTrue(stratega.irruente.assalta)
        // Chi prende l'offensiva ci va anche quando si vede in inferiorità (incarico 44; RDA-271); il prudente copre.
        XCTAssertGreaterThan(stratega.intraprendente.margineDiInferiorita, 0)
        XCTAssertGreaterThan(stratega.irruente.margineDiInferiorita, 0)
        // Ogni ufficiale combatte: sotto la metà della propensione il tattico non ingaggia mai.
        for id in ufficiali { XCTAssertGreaterThanOrEqual(try XCTUnwrap(valori.ufficiali[id]).propensioneAttacco, Scalato(millesimi: 500)) }
        // Ogni fama ha il suo nome nei testi, ed è la chiave che il traduttore userà.
        XCTAssertEqual(FamaDellUfficiale.allCases.map(\.chiaveTesto),
                       ["ufficiale.fama.prudente", "ufficiale.fama.intraprendente", "ufficiale.fama.irruente"])
        // Chi gioca lo sa dall'informazione di stato della campagna: chi comanda, e la sua fama.
        for (id, attesa) in [("velko", FamaDellUfficiale.prudente), ("ardan", .intraprendente), ("tisa", .irruente)] as [(IdentificatoreDati, FamaDellUfficiale)] {
            let stato = try crea([armato(mio)], [armato(suo)], ufficiale: id)
            let info = VistaCampagna(motore: motore, stato: stato, parte: .giocatore).informazioneDiStato
            XCTAssertEqual(info.ufficialeAvversario, UfficialeDelFronte(identificatore: id, fama: attesa))
            XCTAssertEqual(info.ufficialeAvversario?.chiaveDelNome, "ufficiale.nome.\(id)")
        }
        let diPrima = try crea([armato(mio)], [armato(suo)], ufficiale: nil)
        XCTAssertNil(VistaCampagna(motore: motore, stato: diPrima, parte: .giocatore).informazioneDiStato.ufficialeAvversario)
    }

    // MARK: - Il presidio (scelta del titolare: sul quartier generale la formazione armata più numerosa)

    /// CHI PRESIDIA NON ESCE, con nessun ufficiale: né contro una formazione accanto, né contro una lontana.
    /// È il difetto misurato sulla build 36 — il presidio usciva e il quartier generale cadeva senza battaglia
    /// —, e la stessa situazione, in una campagna di prima, lo mostra ancora: la condotta a pesi fa uscire il
    /// gruppo dal quartier generale.
    func test_progetto_5_3_chi_presidia_non_lascia_il_quartier_generale_con_nessun_ufficiale() throws {
        for id in ufficiali {
            for distanza in [1, 2] {
                let base = try crea([armato(mio)], [armato(suo, 12)], ufficiale: id)
                let dove = try casella(a: distanza, da: suo, verso: mio, base)
                let stato = try crea([armato(dove, 12)], [armato(suo, 12)], ufficiale: id)
                let presidio = suoi(stato)[0]
                XCTAssertTrue(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.contains(dove), "la vede")
                let (compito, comando) = try scelta(stato, presidio)
                XCTAssertEqual(compito, .presidio, "\(id), a \(distanza)")
                XCTAssertNil(destinazione(comando), "\(id), a \(distanza): \(comando)")
            }
        }
        // Con le regole di prima il gruppo che sta sul quartier generale ne esce appena non ha una formazione
        // nota entro la soglia di difesa: va all'offensiva, e lascia la casa vuota. Con lo stratega, nella
        // stessa situazione, resta.
        let diPrima = try crea([armato(mio, 12)], [armato(suo, 12)], ufficiale: nil)
        XCTAssertNil(motore.vistaAvversario(stato: diPrima).stratega)
        let comando = CondottaAvversaria().comando(per: suoi(diPrima)[0], vista: motore.vistaAvversario(stato: diPrima))
        XCTAssertNotNil(destinazione(comando), "con le regole di prima il presidio non usciva più: \(comando)")
        for id in ufficiali {
            let stato = try crea([armato(mio, 12)], [armato(suo, 12)], ufficiale: id)
            XCTAssertNil(destinazione(try scelta(stato, suoi(stato)[0]).comando), "\(id)")
        }
    }

    /// IL FRONTE CHE HA APERTO L'AVVERSARIO (progetto d'insieme §5.3; incarico 38): il gruppo armato minore
    /// tiene il campo e gli altri marciano sul quartier generale del giocatore; l'ULTIMO gruppo armato rimasto
    /// è la guardia, e non esce a perdere il campo a chi lo aggira.
    func test_incarico_38_in_offensiva_il_minore_tiene_il_campo_e_l_ultimo_gruppo_armato_non_lo_lascia() throws {
        func contrattacco(_ avversario: [ScenarioCampagna.GruppoIniziale]) throws -> StatoCampagna {
            try FabbricaCampagna.crea(
                scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: [armato(mio, 12)], gruppiAvversario: avversario,
                                           calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                           regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: RegoleDiCampagna.edizioneCorrente,
                                                                    ufficiale: "karsa", attaccante: .avversario)),
                valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        }
        // In due: il corpo, accanto al campo, marcia verso il quartier generale del giocatore; la guardia resta.
        let base = try contrattacco([armato(suo, 6)])
        let accanto = try casella(a: 1, da: suo, verso: mio, base)
        let inDue = try contrattacco([armato(suo, 6), armato(accanto, 12)])
        let guardia = try XCTUnwrap(suoi(inDue).first { $0.posizione == suo })
        let corpo = try XCTUnwrap(suoi(inDue).first { $0.posizione == accanto })
        XCTAssertEqual(try scelta(inDue, guardia).compito, .presidio)
        XCTAssertNil(destinazione(try scelta(inDue, guardia).comando))
        let delCorpo = try scelta(inDue, corpo)
        XCTAssertEqual(delCorpo.compito, .offensiva)
        let meta = try XCTUnwrap(destinazione(delCorpo.comando), "il corpo marcia: \(delCorpo.comando)")
        XCTAssertLessThan(inDue.griglia.distanza(meta, mio), inDue.griglia.distanza(accanto, mio), "verso il quartier generale del giocatore")
        // Da solo sul campo: lo tiene. Fino all'incarico 38 usciva all'offensiva, e il campo restava vuoto.
        let solo = try contrattacco([armato(suo, 12)])
        let ultimo = suoi(solo)[0]
        XCTAssertEqual(try scelta(solo, ultimo).compito, .presidio, "l'ultimo gruppo armato è la guardia")
        XCTAssertNil(destinazione(try scelta(solo, ultimo).comando))
        // Da solo e fuori dal campo: vi torna.
        let fuori = try casella(a: 2, da: suo, verso: mio, base)
        let lontano = try contrattacco([armato(fuori, 12)])
        let rientra = try scelta(lontano, suoi(lontano)[0])
        XCTAssertEqual(rientra.compito, .rientro)
        let ritorno = try XCTUnwrap(destinazione(rientra.comando), "torna al campo: \(rientra.comando)")
        XCTAssertLessThan(lontano.griglia.distanza(ritorno, suo), lontano.griglia.distanza(fuori, suo))
    }

    /// Se nessuno sta sul quartier generale, vi torna il gruppo armato che arriva prima; gli altri fanno ciò
    /// che l'ufficiale vuole da loro.
    func test_progetto_5_3_il_quartier_generale_vuoto_si_ripresidia() throws {
        for id in ufficiali {
            let base = try crea([armato(mio)], [armato(suo)], ufficiale: id)
            let vicina = try casella(a: 1, da: suo, verso: mio, base), lontana = try casella(a: 3, da: suo, verso: mio, base)
            let stato = try crea([armato(mio)], [armato(lontana, 12), armato(vicina, 6)], ufficiale: id)
            let (compito, comando) = try scelta(stato, suoi(stato)[1])
            XCTAssertEqual(compito, .rientro, "\(id)")
            XCTAssertEqual(destinazione(comando), suo, "\(id)")
            XCTAssertNotEqual(try scelta(stato, suoi(stato)[0]).compito, .rientro, "\(id): ne torna uno solo")
        }
    }

    // MARK: - Le tre dottrine

    /// IL PRUDENTE riunisce al presidio ciò che ha: chi è accanto confluisce, chi è lontano si avvicina.
    func test_progetto_5_4_il_prudente_riunisce_i_suoi_gruppi_al_presidio() throws {
        let base = try crea([armato(mio)], [armato(suo)], ufficiale: "velko")
        let accanto = try casella(a: 1, da: suo, verso: mio, base), lontana = try casella(a: 3, da: suo, verso: mio, base)
        var stato = try crea([armato(mio)], [armato(suo, 12), armato(accanto, 6)], ufficiale: "velko")
        var (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .riunione)
        XCTAssertEqual(comando, .riunione(gruppo: suoi(stato)[1].id, con: suoi(stato)[0].id))
        stato = try crea([armato(mio)], [armato(suo, 12), armato(lontana, 6)], ufficiale: "velko")
        (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .copertura)
        let passo = try XCTUnwrap(destinazione(comando))
        XCTAssertLessThan(stato.griglia.distanza(passo, suo), stato.griglia.distanza(lontana, suo))
        // Non va all'offensiva e non assalta, nemmeno accanto al quartier generale del giocatore lasciato vuoto.
        let davanti = try casella(a: 1, da: mio, verso: suo, base)
        stato = try crea([armato(Cella(riga: 5, colonna: 1))], [armato(suo, 12), armato(davanti, 6)], ufficiale: "velko")
        XCTAssertNotEqual(destinazione(try scelta(stato, suoi(stato)[1]).comando), mio)
    }

    /// L'INTRAPRENDENTE manda ciò che non presidia sul quartier generale del giocatore finché lo crede libero,
    /// e vi entra; se lo sa tenuto non lo assalta, e torna a coprire il proprio.
    func test_progetto_5_4_l_intraprendente_prende_il_quartier_generale_che_crede_libero_e_non_assalta() throws {
        let base = try crea([armato(mio)], [armato(suo)], ufficiale: "ardan")
        let accanto = try casella(a: 1, da: suo, verso: mio, base), davanti = try casella(a: 1, da: mio, verso: suo, base)
        // Non sa nulla del giocatore: marcia sul suo quartier generale.
        var stato = try crea([armato(mio)], [armato(suo, 12), armato(accanto, 6)], ufficiale: "ardan")
        XCTAssertTrue(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.isEmpty)
        var (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .offensiva)
        XCTAssertLessThan(stato.griglia.distanza(try XCTUnwrap(destinazione(comando)), mio), stato.griglia.distanza(accanto, mio))
        // Accanto al quartier generale del giocatore, che vede vuoto: vi entra.
        stato = try crea([armato(Cella(riga: 5, colonna: 1))], [armato(suo, 12), armato(davanti, 6)], ufficiale: "ardan")
        (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .offensiva)
        XCTAssertEqual(destinazione(comando), mio)
        // Lo vede tenuto: non entra, e torna verso casa.
        stato = try crea([armato(mio, 12)], [armato(suo, 12), armato(davanti, 6)], ufficiale: "ardan")
        (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .copertura)
        XCTAssertNotEqual(destinazione(comando), mio)
        XCTAssertLessThan(stato.griglia.distanza(try XCTUnwrap(destinazione(comando)), suo), stato.griglia.distanza(davanti, suo))
        // E con un gruppo armato solo non c'è offensiva: quello presidia.
        stato = try crea([armato(mio)], [armato(suo, 12)], ufficiale: "ardan")
        XCTAssertEqual(try scelta(stato, suoi(stato)[0]).compito, .presidio)
    }

    /// L'IRRUENTE, dall'incarico 44 (RDA-271), non insegue chi gli gira attorno: marcia sul quartier generale del giocatore
    /// anche quando si vede in inferiorità, e lo assalta se lo trova tenuto.
    func test_progetto_5_4_l_irruente_marcia_sul_quartier_generale_del_giocatore_e_lo_assalta() throws {
        let base = try crea([armato(mio)], [armato(suo)], ufficiale: "tisa")
        let accanto = try casella(a: 1, da: suo, verso: mio, base), davanti = try casella(a: 1, da: mio, verso: suo, base)
        let bersaglio = try casella(a: 3, da: suo, verso: mio, base)
        // Una formazione nota vicino al suo quartier generale: chi non presidia va avanti lo stesso; chi presidia resta.
        var stato = try crea([armato(bersaglio, 12)], [armato(suo, 12), armato(accanto, 6)], ufficiale: "tisa")
        XCTAssertTrue(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.contains(bersaglio))
        var (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .offensiva)
        // Gira attorno a chi gli sbarra la strada: non torna verso casa, e non gli va addosso.
        XCTAssertNotEqual(destinazione(comando), bersaglio)
        XCTAssertGreaterThanOrEqual(stato.griglia.distanza(try XCTUnwrap(destinazione(comando)), suo), stato.griglia.distanza(accanto, suo))
        XCTAssertEqual(try scelta(stato, suoi(stato)[0]).compito, .presidio)
        // Gli altri due ufficiali, nella stessa situazione, non escono.
        for id in ["velko", "ardan"] as [IdentificatoreDati] {
            let altro = try crea([armato(bersaglio, 12)], [armato(suo, 12), armato(accanto, 6)], ufficiale: id)
            XCTAssertNotEqual(try scelta(altro, suoi(altro)[1]).compito, .sortita, "\(id)")
        }
        // Tre formazioni note contro due gruppi: si vede in inferiorità, e non esce.
        let vicine = stato.griglia.vicini(di: bersaglio).sorted().filter { stato.griglia.distanza($0, suo) >= 2 && $0 != accanto }
        stato = try crea([armato(bersaglio, 6), armato(vicine[0], 6), armato(vicine[1], 6)],
                         [armato(suo, 12), armato(accanto, 6)], ufficiale: "tisa")
        XCTAssertGreaterThanOrEqual(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.count, 3)
        XCTAssertNotEqual(try scelta(stato, suoi(stato)[1]).compito, .sortita)
        // Accanto al quartier generale del giocatore, tenuto da una formazione: lo assalta.
        stato = try crea([armato(mio, 12)], [armato(suo, 12), armato(davanti, 6)], ufficiale: "tisa")
        (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .assalto)
        XCTAssertEqual(destinazione(comando), mio)
    }

    // MARK: - Il soccorso

    /// Chi sa occupato il proprio quartier generale vi torna, con ogni ufficiale, ed entra a dare battaglia.
    func test_progetto_5_3_chi_sa_occupato_il_proprio_quartier_generale_vi_torna_ed_entra() throws {
        for id in ufficiali {
            let base = try crea([armato(mio)], [armato(suo)], ufficiale: id)
            let accanto = try casella(a: 1, da: suo, verso: mio, base), lontana = try casella(a: 3, da: suo, verso: mio, base)
            let stato = try crea([armato(suo, 12)], [armato(accanto, 12), armato(lontana, 6)], ufficiale: id)
            XCTAssertTrue(stato.quartierGeneraleOccupato(su: suo, da: .giocatore))
            let (compito, comando) = try scelta(stato, suoi(stato)[0])
            XCTAssertEqual(compito, .soccorso, "\(id)")
            XCTAssertEqual(destinazione(comando), suo, "\(id): entra")
            let (altro, passo) = try scelta(stato, suoi(stato)[1])
            XCTAssertEqual(altro, .soccorso, "\(id)")
            XCTAssertLessThan(stato.griglia.distanza(try XCTUnwrap(destinazione(passo)), suo), stato.griglia.distanza(lontana, suo))
        }
    }

    // MARK: - La memoria

    /// Lo stratega RICORDA le formazioni armate che ha osservato, nella casella in cui le ha viste, per le
    /// giornate che i valori dicono; e poi le dimentica. Un ricordo la cui casella osserva ancora, senza più
    /// trovarvi nessuno, lo cancella subito: sa che lì non c'è più nessuno. La condotta di prima non ricordava
    /// nulla.
    func test_progetto_5_3_lo_stratega_ricorda_le_formazioni_armate_che_ha_osservato() throws {
        let memoria = try XCTUnwrap(valoriCampagna.stratega).memoriaGiornate
        let base = try crea([armato(mio)], [armato(suo)], ufficiale: "velko")
        // Una formazione del giocatore a quattro caselle dal quartier generale avversario, che di lì non si
        // vede; e un gruppo avversario a due caselle da lei, che la osserva.
        let vista = try casella(a: 4, da: suo, verso: mio, base)
        let osservatore = try casella(a: 2, da: suo, verso: vista, base)
        XCTAssertEqual(base.griglia.distanza(osservatore, vista), 2)
        var stato = try crea([armato(vista, 12)], [armato(suo, 12), armato(osservatore, 6)], ufficiale: "velko")
        XCTAssertTrue(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.contains(vista))
        XCTAssertEqual(motore.vistaAvversario(stato: stato).stratega?.ricordate, [:], "ciò che vede non è un ricordo")
        // Il prudente richiama il gruppo verso il presidio: una giornata, e non la osserva più.
        let (compito, comando) = try scelta(stato, suoi(stato)[1])
        XCTAssertEqual(compito, .copertura)
        let giorno = stato.giorno
        stato = motore.applica(comando, parte: .avversario, stato: stato).0
        chiudi(&stato)
        XCTAssertEqual(stato.giorno, giorno + 1)
        XCTAssertGreaterThan(stato.griglia.distanza(suoi(stato)[1].posizione, vista), 2)
        XCTAssertFalse(motore.vistaAvversario(stato: stato).formazioniGiocatoreNote.contains(vista), "non la vede più")
        XCTAssertEqual(stato.ricordiAvversari?.map(\.casella), [vista], "la ricorda dov'era")
        XCTAssertEqual(motore.vistaAvversario(stato: stato).stratega?.ricordate.keys.map { $0 }, [vista])
        // Il ricordo pesa nelle decisioni: è fra le formazioni armate su cui l'ufficiale conta.
        XCTAssertEqual(motore.vistaAvversario(stato: stato).presa?.armateNote, [])
        // Passate le giornate della memoria, il ricordo si perde.
        for _ in 0..<memoria {
            // Il gruppo avversario resta fermo accanto al presidio: non torna a osservare.
            chiudi(&stato)
        }
        XCTAssertEqual(motore.vistaAvversario(stato: stato).stratega?.ricordate, [:])
        XCTAssertEqual(stato.ricordiAvversari, [])
        XCTAssertEqual(miei(stato)[0].posizione, vista, "la formazione è sempre stata lì: è il ricordo a essersi perso")

        // Un ricordo la cui casella si osserva ancora, vuota, si cancella alla fine della giornata.
        let vicina = try casella(a: 2, da: suo, verso: mio, base)
        var sottoGliOcchi = try crea([armato(vicina, 12)], [armato(suo, 12)], ufficiale: "velko")
        chiudi(&sottoGliOcchi)
        XCTAssertEqual(sottoGliOcchi.ricordiAvversari?.map(\.casella), [vicina])
        let fuori = try XCTUnwrap(sottoGliOcchi.griglia.vicini(di: vicina).sorted().first { sottoGliOcchi.griglia.distanza($0, suo) == 3 })
        let mioGruppo = miei(sottoGliOcchi)[0]
        sottoGliOcchi = motore.applica(.marcia(gruppo: mioGruppo.id, a: fuori,
                                               giorni: motore.costoInGiorni(da: vicina, a: fuori, parte: .giocatore, stato: sottoGliOcchi)),
                                       parte: .giocatore, stato: sottoGliOcchi).0
        chiudi(&sottoGliOcchi)
        XCTAssertEqual(miei(sottoGliOcchi)[0].posizione, fuori)
        XCTAssertEqual(sottoGliOcchi.ricordiAvversari, [], "vede la casella vuota: sa che non c'è più")

        // In una campagna di prima non c'è memoria.
        var diPrima = try crea([armato(vicina, 12)], [armato(suo, 12)], ufficiale: nil)
        chiudi(&diPrima)
        XCTAssertNil(diPrima.ricordiAvversari)
    }

    // MARK: - Le regole della seconda edizione

    /// SE NESSUNA DELLE DUE PARTI HA PIÙ GRUPPI ARMATI, IL FRONTE È DI CHI HA VINTO QUELLA BATTAGLIA (progetto
    /// d'insieme §7.1; chiude la radice di S33k). Fino alla build 36 andava al giocatore in ogni caso: una
    /// battaglia perduta chiudeva la campagna con una vittoria. Le campagne di prima conservano la loro regola.
    func test_progetto_7_1_senza_piu_armati_da_nessuna_parte_il_fronte_va_a_chi_ha_vinto_la_battaglia() throws {
        /// Una battaglia fra il solo gruppo armato di ciascuna parte, da cui non torna nessuno.
        func dopoLaBattaglia(_ ufficiale: IdentificatoreDati?, sconfitto: Parte) throws -> (StatoCampagna, [EventoCampagna]) {
            var stato = try crea([armato(mio, 6)], [armato(suo, 6)], ufficiale: ufficiale)
            let mioGruppo = miei(stato)[0], suoGruppo = suoi(stato)[0]
            stato.gruppi[mioGruppo.id]!.posizione = suo
            stato.battaglieInSospeso = [BattagliaInSospeso(
                identificatore: "battaglia-di-prova", casella: suo, gruppoGiocatore: mioGruppo.id,
                gruppoAvversario: suoGruppo.id, primoOccupante: .avversario, imboscante: nil, giorno: stato.giorno)]
            let eventi = motore.applicaEsitoInCampagna(EsitoInCampagna(
                identificatore: "battaglia-di-prova", casella: suo, sconfitto: sconfitto, modo: .annientamento,
                gruppoGiocatore: mioGruppo.id, gruppoAvversario: suoGruppo.id,
                composizioneGiocatore: [], composizioneAvversario: [],
                posizioneGiocatore: nil, posizioneAvversario: nil), in: &stato)
            return (stato, eventi)
        }
        for id in ufficiali {
            let (persa, eventi) = try dopoLaBattaglia(id, sconfitto: .giocatore)
            XCTAssertEqual(persa.gruppiArmati(di: .giocatore), 0)
            XCTAssertEqual(persa.gruppiArmati(di: .avversario), 0)
            XCTAssertEqual(persa.conclusione?.modo, .annientamento, "\(id)")
            XCTAssertEqual(persa.conclusione?.vincitore, .avversario, "\(id): la battaglia persa non dà il fronte")
            XCTAssertTrue(eventi.contains(.battagliaConclusa(casella: suo, giocatoreSconfitto: true)))
            let (vinta, _) = try dopoLaBattaglia(id, sconfitto: .avversario)
            XCTAssertEqual(vinta.conclusione?.vincitore, .giocatore, "\(id)")
        }
        // Una campagna di prima: il fronte al giocatore anche se quella battaglia l'ha perduta.
        XCTAssertTrue(valori.vantaggi.annientamentoSimultaneoAlGiocatore)
        let (diPrima, _) = try dopoLaBattaglia(nil, sconfitto: .giocatore)
        XCTAssertEqual(diPrima.conclusione?.vincitore, .giocatore)
    }

    /// IL PROPRIO QUARTIER GENERALE È UNA ZONA DI RIFORNIMENTO (progetto d'insieme §7.2): chi vi sta o gli sta
    /// accanto non resta senza provviste per un gruppo nemico alle spalle — finché un gruppo armato dell'altra
    /// parte non lo occupa. Nelle campagne di prima il gruppo accanto alla propria casa restava tagliato.
    func test_progetto_7_2_il_proprio_quartier_generale_rifornisce_chi_gli_sta_accanto() throws {
        let base = try crea([armato(mio)], [armato(suo)], ufficiale: "ardan")
        // Un gruppo avversario nella riga sotto il suo quartier generale, e un gruppo del giocatore accanto a
        // lui nella stessa riga: gli sta alle spalle (01 §5.2.2.2).
        let accanto = try XCTUnwrap(base.griglia.vicini(di: suo).sorted().first { $0.riga == suo.riga + 1 })
        let spalle = MotoreCampagna.caselleAlleSpalle(di: accanto, qg: suo, griglia: base.griglia)
        let dietro = try XCTUnwrap(spalle.first { $0 != suo && $0 != accanto && $0.riga == accanto.riga })
        for (id, tagliato) in [("ardan", false), (nil, true)] as [(IdentificatoreDati?, Bool)] {
            let stato = try crea([armato(dietro, 12)], [armato(accanto, 12)], ufficiale: id)
            XCTAssertFalse(stato.quartierGeneraleOccupato(su: suo, da: .giocatore))
            XCTAssertEqual(motore.rifornimentoTagliato(di: suoi(stato)[0], stato: stato), tagliato, "\(String(describing: id))")
            XCTAssertEqual(motore.nellaZonaDelProprioQuartierGenerale(suoi(stato)[0], stato: stato), !tagliato)
        }
        // Occupato il quartier generale, la zona non rifornisce più nessuno.
        let occupato = try crea([armato(suo, 12)], [armato(accanto, 12)], ufficiale: "ardan")
        XCTAssertTrue(occupato.quartierGeneraleOccupato(su: suo, da: .giocatore))
        XCTAssertTrue(motore.rifornimentoTagliato(di: suoi(occupato)[0], stato: occupato))
        // Vale per le due parti: il giocatore accanto al proprio.
        let miaCasa = try XCTUnwrap(base.griglia.vicini(di: mio).sorted().first { $0.riga == mio.riga - 1 })
        let alleMieSpalle = MotoreCampagna.caselleAlleSpalle(di: miaCasa, qg: mio, griglia: base.griglia)
        let dietroDiMe = try XCTUnwrap(alleMieSpalle.first { $0 != mio && $0 != miaCasa && $0.riga == miaCasa.riga })
        let perMe = try crea([armato(miaCasa, 12)], [armato(suo, 12), armato(dietroDiMe, 6)], ufficiale: "ardan")
        XCTAssertFalse(motore.rifornimentoTagliato(di: miei(perMe)[0], stato: perMe))
        let perMeDiPrima = try crea([armato(miaCasa, 12)], [armato(suo, 12), armato(dietroDiMe, 6)], ufficiale: nil)
        XCTAssertTrue(motore.rifornimentoTagliato(di: miei(perMeDiPrima)[0], stato: perMeDiPrima))
    }
}
