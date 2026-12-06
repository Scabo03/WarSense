import XCTest
import Motore
import Dati
import Contenuti

/// I SUPERSTITI CHE NON FORMANO PIÙ UNO SCIAME TORNANO IN PATRIA (01 §4.10.2; decisione del titolare del 5
/// dicembre 2026; incarico 34), dal fronte al regno. Il gruppo lascia la mappa subito dopo lo scontro; i suoi
/// uomini tornano coi superstiti a fine campagna e restano nel totale del regno, disponibili l'anno seguente coi
/// loro tratti. Come si ricompongono lo dicono le regole della seconda tappa sulle specie e sui nomi (RDA-194):
/// ciascun reparto si unisce alla formazione armata, fra quelle che rientrano dalla stessa campagna, che ha più
/// atomi della sua stessa specie, ed entra nel totale di quella specie — gli sciami che la formazione aveva
/// restano, e i nuovi si raggruppano coi suoi resti —; a parità, nella prima. I reparti la cui specie nessuna
/// formazione armata rientrata ha restano insieme come formazione propria col nome di prima, che nasce tenuta in
/// patria: i suoi atomi non formano uno sciame. Se tutti trovano la loro specie, il gruppo non esiste più e il suo
/// nome torna libero. Vale identico per le due parti.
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
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: stato, fronte: "guado", assetti: valori.assetti))
        // I fanti leggeri dell'anno 1 vanno a Falco, che ne ha sei; i pesanti senza anno a Lupo, che ne ha otto. Entrano
        // nel totale della loro specie: un reparto solo, che la divisione non può staccare da solo.
        XCTAssertEqual(composizione(esito.superstiti, "falco"), [fl(8, leva: 1)])
        XCTAssertEqual(composizione(esito.superstiti, "lupo"), [fl(18), fp(11)])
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
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(18)])], rientrati: []), fronte: "guado",
            assetti: valori.assetti))
        XCTAssertNil(senza.rientratiInPatria)
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(senza), as: UTF8.self).contains("rientrati"))
    }

    /// Entrando nel totale della propria specie gli uomini non disfano gli sciami che la formazione aveva: restano, e
    /// i nuovi si raggruppano da sé coi resti di quella specie (01 §4.10, §4.11). Diciotto fanti in uno sciame da
    /// diciotto, più tre: uno sciame da diciotto e uno da tre; diciannove (diciotto e un resto), più due: diciotto e
    /// tre, nessuno fuori.
    func test_01_4_10_2_entrando_nel_totale_gli_uomini_non_disfano_gli_sciami_della_formazione() throws {
        let regole = RegoleDegliAssetti(valori.assetti)
        for (prima, rientrati, attesa) in [(18, 3, [18, 3]), (19, 2, [18, 3]), (18, 2, [18])] {
            let lupo = Reparto(archetipo: "fanteria_leggera", atomi: prima, ripartizione: [18])
            let esito = try XCTUnwrap(PonteRegnoCampagna.esito(
                da: try conclusa(miei: [Mio(nome: "lupo", composizione: [lupo])],
                                 rientrati: [RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato,
                                                             composizione: [fl(rientrati)])]),
                fronte: "guado", assetti: valori.assetti))
            let tornato = try XCTUnwrap(composizione(esito.superstiti, "lupo"))
            XCTAssertEqual(tornato.count, 1, "\(prima) più \(rientrati): un reparto solo")
            XCTAssertEqual(tornato.first?.atomi, prima + rientrati)
            XCTAssertEqual(tornato.first.map { regole.effettiva($0) }, attesa, "\(prima) più \(rientrati): gli sciami di Lupo restano")
        }
    }

    /// I reparti la cui specie nessuna formazione armata rientrata ha restano una formazione propria, col nome di
    /// prima, tenuta in patria: messi a sé dentro un'altra formazione, la divisione li avrebbe staccati da soli. A
    /// parità di atomi della specie accoglie la prima formazione nell'ordine del regno. Le reclute ancora in arrivo e
    /// gli esploratori non accolgono nessuno, nemmeno se hanno la stessa specie.
    func test_01_4_10_2_senza_la_loro_specie_restano_una_formazione_propria_tenuta_in_patria() throws {
        let cavalieri = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato, composizione: [cav(2), fl(1)])
        let senzaSpecie = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(6)]), Mio(nome: "falco", composizione: [fp(8)])],
                             rientrati: [cavalieri]), fronte: "guado", assetti: valori.assetti))
        XCTAssertEqual(senzaSpecie.rientratiInPatria, [
            RientroNelleForze(unita: "corvo", composizione: [fl(1)], accoltaDa: "lupo"),
            RientroNelleForze(unita: "corvo", composizione: [cav(2)], accoltaDa: nil)])
        XCTAssertEqual(composizione(senzaSpecie.superstiti, "lupo"), [fl(7)])
        XCTAssertEqual(composizione(senzaSpecie.superstiti, "falco"), [fp(8)], "la più numerosa non accoglie chi non è della sua specie")
        XCTAssertEqual(senzaSpecie.superstiti.formazioni.last,
                       FormazioneDelRegno(nome: "corvo", categoria: .armato, composizione: [cav(2)], inPatria: true))
        let fanti = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato, composizione: [fl(2)])
        let pari = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(8)]), Mio(nome: "falco", composizione: [fl(8)])],
                             rientrati: [fanti]), fronte: "guado", assetti: valori.assetti))
        XCTAssertEqual(pari.rientratiInPatria?.map(\.accoltaDa), ["lupo"], "a parità, la prima nell'ordine del regno")
        let dellAnnoUno = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato, composizione: [fl(2, leva: 1)])
        let conArrivo = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "lupo", composizione: [fp(4)]),
                                    Mio(nome: "orso", composizione: [fl(3, leva: 1)], categoria: "ricognizione")],
                             arrivi: [.init(giorno: 31, nome: "lince", composizione: [.init(archetipo: "fanteria_leggera", atomi: 6, leva: 1)])],
                             rientrati: [dellAnnoUno]), fronte: "guado", assetti: valori.assetti))
        XCTAssertEqual(conArrivo.rientratiInPatria?.map(\.accoltaDa), [nil])
        XCTAssertEqual(composizione(conArrivo.superstiti, "lince"), [fl(6, leva: 1)])
        XCTAssertEqual(composizione(conArrivo.superstiti, "orso"), [fl(3, leva: 1)])
    }

    func test_01_4_10_2_se_nessuna_formazione_armata_rientra_formano_una_formazione_propria_col_nome_di_prima() throws {
        let corvo = RientroInPatria(parte: .giocatore, nome: "corvo", categoria: .armato, composizione: [fl(2)])
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(
            da: try conclusa(miei: [Mio(nome: "orso", composizione: [fl(3)], categoria: "ricognizione")], rientrati: [corvo]),
            fronte: "guado", assetti: valori.assetti))
        XCTAssertEqual(esito.superstiti.formazioni.map(\.nome), ["orso", "corvo"])
        // Nasce tenuta in patria: due fanti non formano uno sciame, e non scendono sul fronte da soli l'anno dopo. Il
        // giocatore può mandarla in primavera, come ogni formazione.
        XCTAssertEqual(esito.superstiti.formazioni.last,
                       FormazioneDelRegno(nome: "corvo", categoria: .armato, composizione: [fl(2)], inPatria: true))
        XCTAssertEqual(esito.rientratiInPatria, [RientroNelleForze(unita: "corvo", composizione: [fl(2)], accoltaDa: nil)])
    }

    // MARK: - Le due parti

    func test_01_4_10_2_per_l_avversario_rientrano_nel_suo_regno_con_la_stessa_regola() throws {
        let stato = try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(18)])],
                                 suoi: [[fl(6)], [fp(8)]],
                                 rientrati: [RientroInPatria(parte: .avversario, nome: "muflone", categoria: .armato,
                                                             composizione: [fp(2)])])
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: stato, fronte: "guado", assetti: valori.assetti))
        XCTAssertEqual(esito.superstitiAvversari?.formazioni.map(\.composizione), [[fl(6)], [fp(10)]])
        XCTAssertNil(esito.rientratiInPatria, "il ritorno avversario non si dichiara in patria: i suoi nomi non si dicono")
        XCTAssertEqual(composizione(esito.superstiti, "lupo"), [fl(18)], "gli uomini avversari non entrano nel regno del giocatore")
        // Se dal fronte non rientra alcuna sua formazione armata, i suoi uomini restano nel suo regno, e non vanno al
        // fronte: nella primavera seguente il presidio non ha un gruppo che non può combattere.
        var annientato = try conclusa(miei: [Mio(nome: "lupo", composizione: [fl(18)])], suoi: [[fl(6)]],
                                      rientrati: [RientroInPatria(parte: .avversario, nome: "muflone", categoria: .armato,
                                                                  composizione: [fp(2)])])
        for gruppo in annientato.gruppiOrdinati where gruppo.parte == .avversario { annientato.gruppi[gruppo.id] = nil }
        let soli = try XCTUnwrap(PonteRegnoCampagna.esito(da: annientato, fronte: "guado", assetti: valori.assetti))
        XCTAssertEqual(soli.superstitiAvversari?.formazioni.map(\.inPatria), [true])
        XCTAssertEqual(soli.superstitiAvversari?.sulFronteInPrimavera, [], "non scende sul fronte")
    }

    /// Nel regno avversario la formazione nata dagli uomini rientrati senza una formazione armata che li accogliesse
    /// resta nel suo regno: rientrando dal fronte conserva il segno «in patria», e l'anno dopo non presidia il fronte
    /// (incarico 34). Prima della correzione il ritorno al regno avversario ricreava le formazioni senza quel segno, e
    /// al banco del regno la formazione senza uno sciame tornava sul fronte: battaglie senza un colpo.
    func test_01_4_10_2_nel_regno_avversario_la_formazione_senza_uno_sciame_resta_nel_suo_regno() throws {
        var regno = try motore.statoIniziale()
        regno = motore.applica(.apriCampagna(fronte: "guado"), stato: regno).0
        let esito = EsitoCampagna(
            fronte: "guado", anno: 1, modo: .annientamento, vincitore: .giocatore, giornate: 20,
            battaglieVinte: 1, battagliePerse: 0, superstiti: regno.forze,
            superstitiAvversari: .sciami(formazioni: [FormazioneDelRegno(nome: "muflone", categoria: .armato,
                                                                         composizione: [fp(2)], inPatria: true)],
                                         prossimoNome: 0))
        _ = motore.applicaEsito(esito, in: &regno)
        let rientrata = try XCTUnwrap(regno.regnoAvversario).regno.forze.formazioni.filter { $0.atomiTotali == 2 }
        XCTAssertEqual(rientrata.map(\.inPatria), [true], "resta nel suo regno")
        regno = motore.applicaConIlGoverno(.attendiInverno, stato: regno).0
        for _ in 1...MomentoDellAnno.stazioniInvernali { regno = motore.applicaConIlGoverno(.prosegui, stato: regno).0 }
        let presidio = try XCTUnwrap(regno.regnoAvversario).forze(sul: "guado").sulFronteInPrimavera
        XCTAssertFalse(presidio.contains { $0.composizione == [fp(2)] }, "nella primavera seguente non presidia il fronte")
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
        let esito = try XCTUnwrap(PonteRegnoCampagna.esito(da: campagna, fronte: "guado", assetti: valori.assetti))
        let primaDelRientro = atomi(regno.forze)
        _ = motore.applicaEsito(esito, in: &regno)
        XCTAssertNil(composizione(regno.forze, "corvo"))
        let lupo = try XCTUnwrap(composizione(regno.forze, "lupo"))
        XCTAssertEqual(lupo.first { $0.archetipo == "fanteria_leggera" }?.atomi, 20, "i due fanti sono con Lupo, nel suo totale")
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
