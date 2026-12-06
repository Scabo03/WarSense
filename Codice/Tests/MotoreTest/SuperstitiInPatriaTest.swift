import XCTest
import Motore
import Dati
import Contenuti

/// I SUPERSTITI CHE NON FORMANO PIÙ UNO SCIAME TORNANO IN PATRIA (01 §4.10.2; decisione del titolare del 5
/// dicembre 2026; incarico 34), dal fronte al regno. Il gruppo lascia la mappa subito dopo lo scontro; i suoi
/// uomini tornano coi superstiti a fine campagna e restano nel totale del regno, disponibili l'anno seguente coi
/// loro tratti. Come si ricompongono lo dicono le regole della seconda tappa sulle specie e sui nomi (RDA-194):
/// ciascun reparto si unisce alla formazione armata, fra quelle che rientrano dalla stessa campagna, che ha più
/// atomi della sua stessa specie; se nessuna ne ha, alla più numerosa; a parità, alla prima. Il gruppo da cui
/// venivano non esiste più, e il suo nome torna libero. Se dalla campagna non rientra alcuna formazione armata,
/// formano una formazione propria col nome di prima. Vale identico per le due parti.
final class SuperstitiInPatriaTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var scenari: [String: ScenarioCampagna]!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                 archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                 assetti: valori.assetti)
        let dati = try Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent("scenari-campagna.json"))
        scenari = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        motore = MotoreRegno(valori: valoriRegno, fronti: MotoreRegno.fronti(di: valoriRegno, scenari: scenari))
    }

    private func fl(_ atomi: Int, leva: Int? = nil) -> Reparto { Reparto(archetipo: "fanteria_leggera", atomi: atomi, leva: leva) }
    private func fp(_ atomi: Int, leva: Int? = nil) -> Reparto { Reparto(archetipo: "fanteria_pesante", atomi: atomi, leva: leva) }
    private func cav(_ atomi: Int) -> Reparto { Reparto(archetipo: "cavalleria_manovrata", atomi: atomi) }

    private struct Mio {
        let nome: IdentificatoreDati
        let composizione: [Reparto]
        var categoria = "armato"
    }

    /// Una campagna del regno sul guado, conclusa dall'inverno, coi gruppi dati e gli uomini che rientrano.
    private func conclusa(miei: [Mio], suoi: [[Reparto]] = [[Reparto(archetipo: "fanteria_leggera", atomi: 6)]],
                          arrivi: [ScenarioCampagna.ArrivoProgrammato] = [],
                          rientrati: [RientroInPatria]) throws -> StatoCampagna {
        let caselleMie = [Cella(riga: 4, colonna: 1), Cella(riga: 4, colonna: 2), Cella(riga: 4, colonna: 3), Cella(riga: 4, colonna: 4)]
        let caselleSue = [Cella(riga: 1, colonna: 2), Cella(riga: 1, colonna: 3), Cella(riga: 1, colonna: 4)]
        let scenario = ScenarioCampagna(
            mappa: "guado",
            gruppiGiocatore: miei.enumerated().map { indice, mio in
                .init(riga: caselleMie[indice].riga, colonna: caselleMie[indice].colonna,
                      composizione: mio.composizione.map(ScenarioCampagna.RepartoIniziale.init),
                      categoria: mio.categoria, competenza: mio.categoria == "ricognizione" ? 5 : nil, nome: mio.nome) },
            gruppiAvversario: suoi.enumerated().map { indice, suo in
                .init(riga: caselleSue[indice].riga, colonna: caselleSue[indice].colonna,
                      composizione: suo.map(ScenarioCampagna.RepartoIniziale.init)) },
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
            arrivi: arrivi)
        var stato = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                              archetipiNoti: Set(valori.archetipi.keys))
        stato.rientratiInPatria = rientrati
        stato.conclusione = ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: 6)
        return stato
    }

    private func composizione(_ forze: ForzeDelRegno?, _ nome: IdentificatoreDati) -> [Reparto]? {
        forze?.formazioni.first { $0.nome == nome }?.composizione
    }

    private func atomi(_ forze: ForzeDelRegno?) -> Int {
        (forze?.formazioni ?? []).reduce(0) { $0 + $1.atomiTotali }
    }

    // MARK: - Le specie

    func test_01_4_10_2_ogni_reparto_rientrato_si_unisce_alla_formazione_armata_che_ha_piu_atomi_della_sua_specie() throws {
        let corvo = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato,
                                    composizione: [fl(2, leva: 1), fp(3)])
        let stato = try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(18), fp(8)]),
                                        Mio(nome: "falco", composizione: [fl(6, leva: 1)]),
                                        Mio(nome: "orso", composizione: [fl(3)], categoria: "ricognizione")],
                                 rientrati: [corvo])
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: stato, fronte: "guado"))
        // I fanti leggeri dell'anno 1 vanno a Falco, che ne ha sei; i pesanti senza anno a Lupo, che ne ha otto.
        XCTAssertEqual(composizione(esito.superstiti, "falco"), [fl(6, leva: 1), fl(2, leva: 1)])
        XCTAssertEqual(composizione(esito.superstiti, "lupo"), [fl(18), fp(8), fp(3)])
        XCTAssertEqual(composizione(esito.superstiti, "orso"), [fl(3)], "gli esploratori non accolgono nessuno")
        XCTAssertNil(composizione(esito.superstiti, "corvo"), "il gruppo da cui venivano non esiste più")
        XCTAssertEqual(esito.rientratiInPatria, [
            RientroNelleForze(unita: "corvo", composizione: [fl(2, leva: 1)], accoltaDa: "falco"),
            RientroNelleForze(unita: "corvo", composizione: [fp(3)], accoltaDa: "lupo")])
        XCTAssertEqual(atomi(esito.superstiti), 18 + 8 + 6 + 3 + 5, "nessun uomo si perde e nessuno si aggiunge")
        // Le reclute che la campagna non ha fatto in tempo a ricevere rientrano a parte: non erano partite.
        // L'esito si codifica e si rilegge; senza ritorni, la riga è quella di prima.
        let riga = try JSONEncoder().encode(esito)
        XCTAssertEqual(try JSONDecoder().decode(EsitoCampagna.self, from: riga), esito)
        let senza = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(18)])], rientrati: []), fronte: "guado"))
        XCTAssertNil(senza.rientratiInPatria)
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(senza), as: UTF8.self).contains("rientrati"))
    }

    func test_01_4_10_2_senza_la_loro_specie_si_uniscono_alla_formazione_armata_piu_numerosa_e_a_parita_alla_prima() throws {
        let cavalieri = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato, composizione: [cav(2)])
        let piuNumerosa = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(6)]), Mio(nome: "falco", composizione: [fp(8)])],
                             rientrati: [cavalieri]), fronte: "guado"))
        XCTAssertEqual(piuNumerosa.rientratiInPatria, [RientroNelleForze(unita: "corvo", composizione: [cav(2)], accoltaDa: "falco")])
        XCTAssertEqual(composizione(piuNumerosa.superstiti, "falco"), [fp(8), cav(2)])
        let pari = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(8)]), Mio(nome: "falco", composizione: [fp(8)])],
                             rientrati: [cavalieri]), fronte: "guado"))
        XCTAssertEqual(pari.rientratiInPatria?.map(\.accoltaDa), ["lupo"], "a parità, la prima nell'ordine del regno")
        // Chi è ancora in arrivo dalla patria non era partito, e gli esploratori non sono un gruppo armato: non
        // accolgono nessuno, nemmeno se hanno la stessa specie.
        let fanti = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato, composizione: [fl(2, leva: 1)])
        let conArrivo = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fp(4)]),
                                    Mio(nome: "orso", composizione: [fl(3, leva: 1)], categoria: "ricognizione")],
                             arrivi: [.init(giorno: 31, nome: "lince", composizione: [.init(archetipo: "fanteria_leggera", atomi: 6, leva: 1)])],
                             rientrati: [fanti]), fronte: "guado"))
        XCTAssertEqual(conArrivo.rientratiInPatria?.map(\.accoltaDa), ["lupo"])
        XCTAssertEqual(composizione(conArrivo.superstiti, "lince"), [fl(6, leva: 1)])
    }

    func test_01_4_10_2_se_nessuna_formazione_armata_rientra_formano_una_formazione_propria_col_nome_di_prima() throws {
        let corvo = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato, composizione: [fl(2)])
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "orso", composizione: [fl(3)], categoria: "ricognizione")], rientrati: [corvo]),
            fronte: "guado"))
        XCTAssertEqual(esito.superstiti.formazioni.map(\.nome), ["orso", "corvo"])
        XCTAssertEqual(esito.superstiti.formazioni.last, FormazioneDelRegno(nome: "corvo", categoria: .armato, composizione: [fl(2)]))
        XCTAssertEqual(esito.rientratiInPatria, [RientroNelleForze(unita: "corvo", composizione: [fl(2)], accoltaDa: nil)])
    }

    // MARK: - Le due parti

    func test_01_4_10_2_per_l_avversario_rientrano_nel_suo_regno_con_la_stessa_regola() throws {
        let stato = try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(18)])],
                                 suoi: [[fl(6)], [fp(8)]],
                                 rientrati: [RientroInPatria(parte: .avversario, nome: "muflone", categoria: .armato,
                                                             composizione: [fp(2)])])
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: stato, fronte: "guado"))
        XCTAssertEqual(esito.superstitiAvversari?.formazioni.map(\.composizione), [[fl(6)], [fp(8), fp(2)]])
        XCTAssertNil(esito.rientratiInPatria, "il ritorno avversario non si dichiara in patria: i suoi nomi non si dicono")
        XCTAssertEqual(composizione(esito.superstiti, "lupo"), [fl(18)], "gli uomini avversari non entrano nel regno del giocatore")
    }

    // MARK: - Nel regno: l'anno seguente

    /// Dal fronte alla primavera seguente, coi valori di fabbrica: Corvo esce da uno scontro con due fanti e
    /// lascia la mappa; a fine campagna i due fanti tornano con Lupo, il registro della patria lo dice, e nella
    /// primavera dopo sono fra le forze, con la loro specie, pronti a partire con Lupo.
    func test_01_4_10_2_nel_regno_gli_uomini_rientrati_ci_sono_nella_primavera_seguente() throws {
        var regno = try motore.statoIniziale()
        regno = motore.applica(.apriCampagna(fronte: "guado"), stato: regno).0
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: try XCTUnwrap(scenari["campagna_piccola"]), forze: regno.forze,
            avversarie: regno.regnoAvversario?.forze(sul: "guado"),
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30), valori: valoriCampagna)
        var campagna = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                 archetipiNoti: Set(valori.archetipi.keys))
        let corvo = try XCTUnwrap(campagna.gruppiOrdinati.first { $0.parte == .giocatore && $0.nome == "corvo" })
        XCTAssertEqual(corvo.composizione.map(\.archetipo), ["fanteria_leggera"])
        // Ciò che la campagna fa quando Corvo esce dallo scontro con due fanti (la prova di `AssettiInBattagliaTest`).
        campagna.gruppi[corvo.id] = nil
        campagna.rientratiInPatria = [RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato,
                                                      composizione: [fl(2)])]
        campagna.conclusione = ConclusioneCampagna(modo: .inverno, vincitore: nil, giorno: 90)
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: campagna, fronte: "guado"))
        let primaDelRientro = atomi(regno.forze)
        _ = motore.applicaEsito(esito, in: &regno)
        XCTAssertNil(composizione(regno.forze, "corvo"))
        let lupo = try XCTUnwrap(composizione(regno.forze, "lupo"))
        XCTAssertEqual(lupo.last, fl(2), "i due fanti sono con Lupo")
        XCTAssertEqual(atomi(regno.forze), primaDelRientro - 4, "dei sei fanti di Corvo ne mancano quattro: i caduti")
        XCTAssertEqual(regno.registro.last?.fatto,
                       .superstitiRientrati(RientroNelleForze(unita: "corvo", composizione: [fl(2)], accoltaDa: "lupo")))
        // L'inverno e la primavera: i due fanti ci sono ancora, e partono con Lupo.
        regno = motore.applicaConIlGoverno(.attendiInverno, stato: regno).0
        for _ in 1...MomentoDellAnno.stazioniInvernali { regno = motore.applicaConIlGoverno(.prosegui, stato: regno).0 }
        XCTAssertEqual(regno.momento, .operativo, "è di nuovo primavera")
        XCTAssertEqual(regno.anno, 2)
        XCTAssertEqual(composizione(regno.forze, "lupo"), lupo, "nella primavera seguente sono fra le forze, con Lupo")
        XCTAssertTrue(regno.forze.formazioni.first { $0.nome == "lupo" }?.parteConLaCampagna == true)
    }
}
