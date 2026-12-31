import XCTest
import Segnali
import Motore
import Dati
import Contenuti

/// IL NESSO FRA L'ULTIMA BATTAGLIA E LA CONCLUSIONE DELLA CAMPAGNA (S33k; incarico 37).
///
/// Sentito dal tester dell'incarico 36 in tre partite su quattro, al secondo anno sulla pianura lunga: il
/// resoconto della battaglia dice «Sconfitta: le tue forze sono state annientate», e tornando sulla mappa
/// «Fronte concluso: l'avversario non ha più gruppi armati. Hai vinto»; la dichiarazione: «Vittoria»,
/// «Battaglie vinte: 0. Battaglie perse: 1». Le regole sono rispettate, e nulla di ciò che si sente dice
/// perché una battaglia perduta vinca la campagna.
///
/// La causa, accertata qui sul Motore: il gruppo avversario VINCE la battaglia ma ne esce con atomi che non
/// bastano più a formare uno sciame, lascia il fronte e rientra nel suo regno (01 §4.10.2); era l'ultimo
/// gruppo armato dell'avversario, e la campagna si conclude per annientamento a favore di chi ha ancora
/// gruppi armati (01 §5.18, RDA-164). I fatti dell'azione sono tre — la battaglia perduta, i superstiti
/// avversari che rientrano, la conclusione —, ma la frase della conclusione supera le altre due prima che
/// siano dette (05 §11.6), e da sola non dice il nesso.
///
/// Le regole che queste prove fanno rispettare:
/// 1. quando l'esito dell'ultima battaglia e quello della campagna sono OPPOSTI, la frase della conclusione
///    dice tutte e due le cose e ciò che le lega: nell'annuncio e nella dichiarazione di conclusione;
/// 2. quando vanno insieme, le frasi restano quelle di sempre;
/// 3. il nesso si legge uguale sui fatti dell'azione e sullo stato della campagna conclusa, perché la
///    dichiarazione si mostra anche alla ripresa, quando i fatti non ci sono più.
final class NessoDellaConclusioneTest: XCTestCase {

    typealias Nesso = TraduttoreEventiCampagna.NessoDellaConclusione

    var testi: Testi!
    var traduttore: TraduttoreEventiCampagna!
    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        traduttore = TraduttoreEventiCampagna(testi: testi, parte: .giocatore)
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    private func leggera(_ atomi: Int) -> Reparto { Reparto(archetipo: "fanteria_leggera", atomi: atomi) }
    private func pesante(_ atomi: Int) -> Reparto { Reparto(archetipo: "fanteria_pesante", atomi: atomi) }

    /// Una campagna del regno sull'istmo — col calendario e la regola della presa, sicché si conclude —, con i
    /// gruppi dati per ciascuna parte. Il PRIMO gruppo di ciascuna parte sta nella casella contesa, con la
    /// battaglia in sospeso; gli altri restano dove lo scenario li mette.
    private func campagna(miei: [[Reparto]], suoi: [[Reparto]]) throws -> (StatoCampagna, BattagliaInSospeso) {
        func gruppi(_ composizioni: [[Reparto]], riga: Int) -> [ScenarioCampagna.GruppoIniziale] {
            composizioni.enumerated().map { indice, reparti in
                .init(riga: riga, colonna: 2 + indice, composizione: reparti.map(ScenarioCampagna.RepartoIniziale.init))
            }
        }
        var stato = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "istmo", gruppiGiocatore: gruppi(miei, riga: 6),
                                       gruppiAvversario: gruppi(suoi, riga: 1),
                                       calendario: CalendarioDiCampagna(anno: 2, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3)),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let casella = Cella(riga: 4, colonna: 3)
        let mio = stato.gruppi(di: .giocatore).sorted { $0.id < $1.id }[0]
        let suo = stato.gruppi(di: .avversario).sorted { $0.id < $1.id }[0]
        stato.gruppi[mio.id]!.posizione = casella
        stato.gruppi[suo.id]!.posizione = casella
        let battaglia = BattagliaInSospeso(identificatore: "prova", casella: casella, gruppoGiocatore: mio.id,
                                           gruppoAvversario: suo.id, primoOccupante: .avversario, imboscante: nil, giorno: 1)
        stato.battaglieInSospeso = [battaglia]
        return (stato, battaglia)
    }

    /// L'esito di una battaglia come il ponte lo riporta: chi è sconfitto, e ciò che resta a ciascuno. Con
    /// atomi che non bastano a uno sciame il gruppo lascia la mappa e i suoi uomini rientrano (01 §4.10.2).
    private func esito(_ battaglia: BattagliaInSospeso, sconfitto: Parte, miei: [Reparto], suoi: [Reparto]) -> EsitoInCampagna {
        let regole = RegoleDegliAssetti(valori.assetti)
        func resta(_ reparti: [Reparto]) -> (composizione: [Reparto], dispersi: Int?, rientrati: [Reparto]?) {
            if reparti.isEmpty { return ([], nil, nil) }
            if regole.schierabili(reparti) > 0 { return (reparti, nil, nil) }
            return ([], reparti.reduce(0) { $0 + $1.atomi }, reparti)
        }
        let (mio, suo) = (resta(miei), resta(suoi))
        return EsitoInCampagna(
            identificatore: battaglia.identificatore, casella: battaglia.casella, sconfitto: sconfitto,
            modo: .annientamento, gruppoGiocatore: battaglia.gruppoGiocatore, gruppoAvversario: battaglia.gruppoAvversario,
            composizioneGiocatore: mio.composizione, composizioneAvversario: suo.composizione,
            posizioneGiocatore: mio.composizione.isEmpty ? nil : battaglia.casella,
            posizioneAvversario: suo.composizione.isEmpty ? nil : battaglia.casella,
            dispersiGiocatore: mio.dispersi, dispersiAvversario: suo.dispersi,
            rientratiGiocatore: mio.rientrati, rientratiAvversario: suo.rientrati)
    }

    private func applica(_ esito: EsitoInCampagna, a stato: StatoCampagna) -> (StatoCampagna, [EventoCampagna]) {
        var dopo = stato
        let eventi = motore.applicaEsitoInCampagna(esito, in: &dopo)
        return (dopo, motore.proiettaPerIlGiocatore(eventi, stato: dopo))
    }

    private func detti(_ eventi: [EventoCampagna]) -> [AnnuncioDaDire] {
        traduttore.annunci(per: eventi, verbosita: .normale).compactMap { $0 }
    }

    // MARK: - La riproduzione di S33k, sul Motore

    /// La partita del tester: Lince, 8 fanti pesanti e 6 leggeri, è annientata da una formazione avversaria a
    /// cui restano due atomi; Lupo è altrove sul fronte. Il Motore dà i tre fatti, in quest'ordine.
    private func partitaDelTester() throws -> (dopo: StatoCampagna, eventi: [EventoCampagna], battaglia: BattagliaInSospeso) {
        let (stato, battaglia) = try campagna(miei: [[pesante(8), leggera(6)], [leggera(18), pesante(8)]],
                                              suoi: [[leggera(18), pesante(8)]])
        let (dopo, eventi) = applica(esito(battaglia, sconfitto: .giocatore, miei: [], suoi: [leggera(2)]), a: stato)
        return (dopo, eventi, battaglia)
    }

    func test_S33k_il_motore_da_tre_fatti_la_battaglia_perduta_i_superstiti_avversari_che_rientrano_la_campagna_vinta() throws {
        let (dopo, eventi, battaglia) = try partitaDelTester()
        let suo = battaglia.gruppoAvversario
        XCTAssertEqual(eventi.count, 3)
        XCTAssertEqual(eventi[0], .battagliaConclusa(casella: battaglia.casella, giocatoreSconfitto: true))
        guard case .superstitiRientrati(let gruppo, _, let parte, let casella, let atomi) = eventi[1] else {
            return XCTFail("il secondo fatto è il ritorno dei superstiti avversari: \(eventi[1])")
        }
        XCTAssertEqual(gruppo, suo)
        XCTAssertEqual(parte, .avversario)
        XCTAssertEqual(casella, battaglia.casella)
        XCTAssertEqual(atomi, 2, "due fanti leggeri non formano uno sciame (la taglia minima è tre)")
        XCTAssertEqual(eventi[2], .campagnaConclusa(modo: .annientamento, vincitore: .giocatore))
        XCTAssertEqual(dopo.conclusione?.vincitore, .giocatore)
        XCTAssertEqual(dopo.gruppiArmati(di: .avversario), 0, "l'avversario non ha più gruppi armati: è per questo che la campagna è vinta")
        XCTAssertEqual(dopo.gruppiArmati(di: .giocatore), 1, "resta Lupo")
        XCTAssertEqual(dopo.registro.compactMap { voce -> Bool? in
            if case .battagliaConclusa(_, let sconfitto) = voce.fatto { return sconfitto } else { return nil }
        }, [true], "il registro annota la battaglia perduta, e del ritorno avversario nulla (02 §6.5.7)")
    }

    /// Ciò che si sentiva fino alla build 36: le frasi dei tre fatti prese una per una. La terza supera le
    /// prime due prima che siano dette (05 §11.6), e da sola non lega la sconfitta alla vittoria.
    func test_S33k_le_frasi_dei_tre_fatti_presi_uno_per_uno_non_dicono_il_nesso() throws {
        let eventi = try partitaDelTester().eventi
        let unaPerUna = eventi.compactMap { traduttore.annuncio(per: $0, verbosita: .normale)?.testo }
        XCTAssertEqual(unaPerUna, [
            "Battaglia persa in riga 4, casella 3",
            "La formazione avversaria esce dalla battaglia con 2 atomi, che non bastano a formare uno sciame, e rientra nel suo regno",
            "Fronte concluso: l'avversario non ha più gruppi armati. Hai vinto"])
        XCTAssertEqual(eventi.map(TraduttoreEventiCampagna.supera), [false, false, true],
                       "la conclusione supera ciò che attende: delle tre si sentiva la sola ultima")
    }

    // MARK: - 1. Esiti opposti: la conclusione dice il nesso

    func test_S33k_la_battaglia_perduta_che_vince_la_campagna_lo_dice_in_una_frase() throws {
        let eventi = try partitaDelTester().eventi
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore),
                       .vintaDopoUnaBattagliaPersa(avversari: .rientrato(atomi: 2)))
        let annunci = detti(eventi)
        XCTAssertEqual(annunci.count, 3, "un annuncio per fatto, nell'ordine dei fatti")
        XCTAssertEqual(annunci.map(\.supera), [false, false, true])
        XCTAssertEqual(annunci[2].testo.testo,
                       "Fronte concluso: hai perso la battaglia, ma la formazione avversaria ne esce con 2 atomi, che non "
                       + "bastano a formare uno sciame, e rientra nel suo regno. L'avversario non ha più gruppi armati: hai vinto")
        XCTAssertEqual(annunci[2].testo.lingua, "it")
        // Un atomo solo: il plurale viene dal meccanismo di sistema (00 §14.3).
        XCTAssertEqual(traduttore.conclusione(col: .vintaDopoUnaBattagliaPersa(avversari: .rientrato(atomi: 1)), verbosita: .normale).testo,
                       "Fronte concluso: hai perso la battaglia, ma la formazione avversaria ne esce con 1 atomo, che non "
                       + "basta a formare uno sciame, e rientra nel suo regno. L'avversario non ha più gruppi armati: hai vinto")
    }

    /// Il caso gemello: il proprio ultimo gruppo armato vince la battaglia e ne esce con tre fanti pesanti,
    /// che non formano uno sciame; l'avversario ha un altro gruppo armato, e la campagna è perduta.
    func test_S33k_la_battaglia_vinta_che_perde_la_campagna_lo_dice_col_nome_del_gruppo() throws {
        let (stato, battaglia) = try campagna(miei: [[pesante(8)]], suoi: [[leggera(6)], [leggera(18)]])
        let nome = try XCTUnwrap(stato.gruppi[battaglia.gruppoGiocatore]?.nome)
        let (dopo, eventi) = applica(esito(battaglia, sconfitto: .avversario, miei: [pesante(3)], suoi: []), a: stato)
        XCTAssertEqual(dopo.conclusione?.vincitore, .avversario)
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore),
                       .perdutaDopoUnaBattagliaVinta(gruppo: nome, propri: .rientrato(atomi: 3)))
        let detto = try XCTUnwrap(detti(eventi).last)
        XCTAssertTrue(detto.supera)
        let soggetto = testi.nomeIsolato(testi.soggetto(.gruppo, nome)).testo
        XCTAssertEqual(detto.testo.testo,
                       "Fronte concluso: hai vinto la battaglia, ma \(soggetto) ne esce con 3 atomi, che non bastano a "
                       + "formare uno sciame, e rientra in patria. Non hai più gruppi armati: hai perso")
        // Le quattro forme accordate esistono (`AccordoDiGenereTest`), e ciascuna dice le due cose e ciò che le lega.
        for genere in Genere.allCases {
            let forma = testi.frase("campagna.conclusa_sconfitta_dopo_battaglia_vinta." + genere.rawValue, "Gruppo", 5).testo
            XCTAssertFalse(forma.contains(Testi.segnaposto), "manca la forma \(genere.rawValue)")
            XCTAssertTrue(forma.contains("hai vinto la battaglia, ma") && forma.hasSuffix("hai perso"), forma)
        }
    }

    // MARK: - 2. Esiti concordi: le frasi di sempre

    func test_S33k_quando_battaglia_e_campagna_vanno_insieme_le_frasi_restano_quelle_di_sempre() throws {
        // Battaglia vinta, avversario annientato sul campo: campagna vinta.
        let (stato, battaglia) = try campagna(miei: [[pesante(8)]], suoi: [[leggera(6)]])
        var (_, eventi) = applica(esito(battaglia, sconfitto: .avversario, miei: [pesante(8)], suoi: []), a: stato)
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore))
        XCTAssertEqual(detti(eventi).last?.testo.testo, "Fronte concluso: l'avversario non ha più gruppi armati. Hai vinto")
        // Battaglia vinta, e i superstiti avversari non formano uno sciame: campagna vinta, e nessun «ma».
        (_, eventi) = applica(esito(battaglia, sconfitto: .avversario, miei: [pesante(8)], suoi: [leggera(2)]), a: stato)
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore))
        XCTAssertEqual(detti(eventi).last?.testo.testo, "Fronte concluso: l'avversario non ha più gruppi armati. Hai vinto")
        // Battaglia perduta, proprio gruppo annientato: campagna perduta.
        (_, eventi) = applica(esito(battaglia, sconfitto: .giocatore, miei: [], suoi: [leggera(6)]), a: stato)
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore))
        XCTAssertEqual(detti(eventi).last?.testo.testo, "Fronte concluso: non hai più gruppi armati. Hai perso")
        // Una battaglia che non conclude la campagna: nessuna conclusione, nessun nesso.
        let (aperta, altra) = try campagna(miei: [[pesante(8)], [leggera(18)]], suoi: [[leggera(6)], [leggera(18)]])
        (_, eventi) = applica(esito(altra, sconfitto: .giocatore, miei: [], suoi: [leggera(2)]), a: aperta)
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore))
        XCTAssertFalse(eventi.contains { if case .campagnaConclusa = $0 { return true } else { return false } })
        // E le conclusioni che non nascono da una battaglia.
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: [.giornataChiusa(giorno: 90), .campagnaConclusa(modo: .inverno, vincitore: nil)],
                                                    parte: .giocatore))
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: [.campagnaConclusa(modo: .presa, vincitore: .giocatore)], parte: .giocatore))
    }

    /// Il cancello: in OGNI combinazione di esito della battaglia e di superstiti che concluda la campagna per
    /// annientamento, se i due esiti sono opposti la frase che si sente dice tutte e due le cose, e «ma».
    ///
    /// Le campagne sono di tre forme: un gruppo armato per parte — dove le due parti possono restare INSIEME
    /// senza gruppi armati, e a chi vada allora la campagna lo decide il Motore con la regola dell'edizione
    /// in vigore —, e due gruppi da una parte e uno dall'altra, dove a una parte ne resta sempre uno e
    /// l'esito non dipende da quella regola. Il vincitore si legge SEMPRE dallo stato che il Motore lascia:
    /// la prova non presume a chi vada l'annientamento reciproco, e le combinazioni opposte che conta sono
    /// quelle in cui chi ha vinto la campagna ha ancora un gruppo armato.
    func test_S33k_nessuna_conclusione_opposta_all_ultima_battaglia_resta_senza_nesso() throws {
        let resti: [[Reparto]] = [[], [leggera(2)], [leggera(6)]]
        let forme: [(miei: [[Reparto]], suoi: [[Reparto]])] = [
            ([[leggera(6)]], [[leggera(6)]]),
            ([[leggera(6)], [leggera(18)]], [[leggera(6)]]),
            ([[leggera(6)]], [[leggera(6)], [leggera(18)]]),
        ]
        var opposte = 0, opposteConUnGruppoRimasto = 0, insiemeAZero = 0
        for forma in forme {
          for sconfitto in [Parte.giocatore, .avversario] {
            for miei in resti {
                for suoi in resti {
                    let (stato, battaglia) = try campagna(miei: forma.miei, suoi: forma.suoi)
                    let (dopo, eventi) = applica(esito(battaglia, sconfitto: sconfitto, miei: miei, suoi: suoi), a: stato)
                    guard let conclusione = dopo.conclusione, let vincitore = conclusione.vincitore else { continue }
                    XCTAssertEqual(conclusione.modo, .annientamento)
                    // Il nesso, quando c'è, dice il vero dello stato: chi ha perduto la campagna non ha più
                    // gruppi armati, e la campagna è di chi il Motore ha dichiarato vincitore.
                    let armati = (miei: dopo.gruppiArmati(di: .giocatore), suoi: dopo.gruppiArmati(di: .avversario))
                    if armati.miei == 0, armati.suoi == 0 { insiemeAZero += 1 }
                    switch TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore) {
                    case .vintaDopoUnaBattagliaPersa?:
                        XCTAssertEqual(vincitore, .giocatore); XCTAssertEqual(sconfitto, .giocatore); XCTAssertEqual(armati.suoi, 0)
                    case .perdutaDopoUnaBattagliaVinta?:
                        XCTAssertEqual(vincitore, .avversario); XCTAssertEqual(sconfitto, .avversario); XCTAssertEqual(armati.miei, 0)
                    case nil:
                        XCTAssertEqual(sconfitto == .giocatore, vincitore == .avversario, "senza nesso i due esiti vanno insieme")
                    }
                    let frase = try XCTUnwrap(detti(eventi).last?.testo.testo)
                    XCTAssertFalse(frase.contains(Testi.segnaposto) || frase.contains("%"), frase)
                    let battagliaPersa = sconfitto == .giocatore, campagnaVinta = vincitore == .giocatore
                    guard battagliaPersa == campagnaVinta else {
                        XCTAssertFalse(frase.contains(", ma "), "esiti concordi, frase di sempre: «\(frase)»")
                        continue
                    }
                    opposte += 1
                    if (campagnaVinta ? armati.miei : armati.suoi) > 0 { opposteConUnGruppoRimasto += 1 }
                    XCTAssertTrue(frase.contains(battagliaPersa ? "hai perso la battaglia, ma" : "hai vinto la battaglia, ma"),
                                  "battaglia \(battagliaPersa ? "persa" : "vinta") e campagna \(campagnaVinta ? "vinta" : "perduta") "
                                  + "senza un nesso: «\(frase)»")
                    XCTAssertTrue(frase.hasSuffix(campagnaVinta ? "hai vinto" : "hai perso"), frase)
                    // Il perché: chi ha vinto la battaglia è rientrato senza formare uno sciame, o è stato annientato.
                    let uscito = battagliaPersa ? suoi : miei
                    XCTAssertTrue(frase.contains(uscito.isEmpty ? "annientat" : "non bastano a formare uno sciame"),
                                  "la frase dice come il vincitore della battaglia ha lasciato il fronte: «\(frase)»")
                    // Lo stato della campagna conclusa dà lo stesso nesso dei fatti dell'azione: qui nessuna
                    // formazione avversaria aveva lasciato il fronte prima, e anche il come è lo stesso.
                    let dalloStato = TraduttoreEventiCampagna.nesso(dellaConclusioneDi: dopo)
                    let daiFatti = TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore)
                    if case .vintaDopoUnaBattagliaPersa(.rientrato?)? = daiFatti {
                        XCTAssertEqual(dalloStato, .vintaDopoUnaBattagliaPersa(avversari: nil),
                                       "dei superstiti avversari lo stato non dice in quale battaglia sono usciti")
                    } else {
                        XCTAssertEqual(dalloStato, daiFatti)
                    }
                }
            }
          }
        }
        XCTAssertGreaterThanOrEqual(opposteConUnGruppoRimasto, 12,
                                    "le combinazioni opposte in cui a chi vince la campagna resta un gruppo armato, che non dipendono da a chi vada l'annientamento reciproco, esistono e sono state provate: \(opposteConUnGruppoRimasto) di \(opposte)")
        XCTAssertGreaterThan(insiemeAZero, 0, "e anche il caso delle due parti insieme senza gruppi armati è stato attraversato")
    }

    /// IL NESSO NON PRESUME A CHI VADA L'ANNIENTAMENTO RECIPROCO (precisazione dell'incarico 37, progetto
    /// d'insieme 7.1). Gli stessi fatti — la battaglia perduta, la formazione avversaria che rientra, le due
    /// parti senza gruppi armati — con la campagna data dal Motore a una parte o all'altra: se la dà a chi
    /// ha perduto la battaglia la frase dice il nesso; se la dà a chi l'ha vinta, com'è dalla seconda
    /// edizione delle regole, i due esiti vanno insieme e la frase è quella di sempre. Lo stesso sullo stato.
    func test_S33k_il_nesso_legge_il_vincitore_e_non_presume_a_chi_vada_l_annientamento_reciproco() throws {
        let casella = Cella(riga: 4, colonna: 3)
        func fatti(persa: Bool, vincitore: Parte) -> [EventoCampagna] {
            [.battagliaConclusa(casella: casella, giocatoreSconfitto: persa),
             .superstitiRientrati(gruppo: IdGruppo(7), nome: "volpe", parte: persa ? .avversario : .giocatore, casella: casella, atomi: 2),
             .campagnaConclusa(modo: .annientamento, vincitore: vincitore)]
        }
        // Battaglia perduta: campagna al giocatore, nesso; campagna all'avversario, nessun nesso.
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(fra: fatti(persa: true, vincitore: .giocatore), parte: .giocatore),
                       .vintaDopoUnaBattagliaPersa(avversari: .rientrato(atomi: 2)))
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: fatti(persa: true, vincitore: .avversario), parte: .giocatore))
        XCTAssertEqual(detti(fatti(persa: true, vincitore: .avversario)).last?.testo.testo,
                       "Fronte concluso: non hai più gruppi armati. Hai perso")
        // Battaglia vinta: campagna all'avversario, nesso; campagna al giocatore, nessun nesso.
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(fra: fatti(persa: false, vincitore: .avversario), parte: .giocatore),
                       .perdutaDopoUnaBattagliaVinta(gruppo: "volpe", propri: .rientrato(atomi: 2)))
        XCTAssertNil(TraduttoreEventiCampagna.nesso(fra: fatti(persa: false, vincitore: .giocatore), parte: .giocatore))
        XCTAssertEqual(detti(fatti(persa: false, vincitore: .giocatore)).last?.testo.testo,
                       "Fronte concluso: l'avversario non ha più gruppi armati. Hai vinto")

        // Sullo stato: le due parti insieme senza gruppi armati dopo una battaglia perduta, e la conclusione
        // scritta dal Motore per l'una o per l'altra parte.
        let (stato, battaglia) = try campagna(miei: [[leggera(6)]], suoi: [[leggera(6)]])
        var (dopo, _) = applica(esito(battaglia, sconfitto: .giocatore, miei: [], suoi: [leggera(2)]), a: stato)
        XCTAssertEqual([dopo.gruppiArmati(di: .giocatore), dopo.gruppiArmati(di: .avversario)], [0, 0])
        let giorno = try XCTUnwrap(dopo.conclusione?.giorno)
        dopo.conclusione = ConclusioneCampagna(modo: .annientamento, vincitore: .avversario, giorno: giorno)
        XCTAssertNil(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: dopo),
                     "battaglia perduta e campagna perduta: nessun nesso, a chiunque il Motore dia l'annientamento reciproco")
        dopo.conclusione = ConclusioneCampagna(modo: .annientamento, vincitore: .giocatore, giorno: giorno)
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: dopo), .vintaDopoUnaBattagliaPersa(avversari: nil))
        // E la frase non afferma ciò che lo stato non dice: se a chi ha perduto la campagna restasse un gruppo
        // armato, la frase «non ha più gruppi armati» non si userebbe.
        let (aperta, altra) = try campagna(miei: [[leggera(6)], [leggera(18)]], suoi: [[leggera(6)], [leggera(18)]])
        var (incoerente, _) = applica(esito(altra, sconfitto: .giocatore, miei: [], suoi: [leggera(6)]), a: aperta)
        XCTAssertNil(incoerente.conclusione, "la premessa: restano gruppi armati alle due parti, la campagna continua")
        incoerente.conclusione = ConclusioneCampagna(modo: .annientamento, vincitore: .giocatore, giorno: 1)
        XCTAssertNil(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: incoerente))
    }

    // MARK: - 3. Il nesso sullo stato, e la dichiarazione di conclusione

    func test_S33k_il_nesso_si_legge_anche_sullo_stato_della_campagna_conclusa() throws {
        // La battaglia perduta che vince la campagna: lo stato dice il nesso, e non dice come la formazione
        // avversaria ha lasciato il fronte — il registro non annota il ritorno dei superstiti avversari (02
        // §6.5.7), e chi è uscito sta nello stato senza la battaglia da cui è uscito.
        let dopo = try partitaDelTester().dopo
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: dopo), .vintaDopoUnaBattagliaPersa(avversari: nil))
        XCTAssertEqual(traduttore.conclusione(col: .vintaDopoUnaBattagliaPersa(avversari: nil), verbosita: .normale).testo,
                       "Fronte concluso: hai perso la battaglia, ma dopo di essa l'avversario non ha più gruppi armati. Hai vinto")
        // La battaglia vinta che perde la campagna: il ritorno del proprio gruppo è nel registro, e il nesso è esatto.
        let (ultimo, battagliaVinta) = try campagna(miei: [[pesante(8)]], suoi: [[leggera(6)], [leggera(18)]])
        let nome = try XCTUnwrap(ultimo.gruppi[battagliaVinta.gruppoGiocatore]?.nome)
        let (perduta, fatti) = applica(esito(battagliaVinta, sconfitto: .avversario, miei: [pesante(3)], suoi: []), a: ultimo)
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: perduta),
                       .perdutaDopoUnaBattagliaVinta(gruppo: nome, propri: .rientrato(atomi: 3)))
        XCTAssertEqual(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: perduta),
                       TraduttoreEventiCampagna.nesso(fra: fatti, parte: .giocatore))
        // Chi aveva lasciato il fronte PRIMA non c'entra con l'ultima battaglia: una formazione avversaria
        // rientrata in una battaglia precedente, e poi l'ultima annientata sul campo in una battaglia vinta.
        let (stato, battaglia) = try campagna(miei: [[pesante(8)]], suoi: [[leggera(6)]])
        var conUnRientroDiPrima = stato
        conUnRientroDiPrima.rientratiInPatria = [RientroInPatria(parte: .avversario, nome: "volpe", categoria: .armato,
                                                                 composizione: [leggera(2)])]
        conUnRientroDiPrima.registro.append(VoceRegistro(numero: 90, giorno: 1, fatto: .battagliaConclusa(
            casella: Cella(riga: 2, colonna: 3), giocatoreSconfitto: true)))
        let (vinta, _) = applica(esito(battaglia, sconfitto: .avversario, miei: [pesante(8)], suoi: []), a: conUnRientroDiPrima)
        XCTAssertEqual(vinta.conclusione?.vincitore, .giocatore)
        XCTAssertNil(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: vinta),
                     "l'ultima battaglia è vinta e la campagna è vinta: nessun nesso da dire")
        // Una campagna non conclusa, o conclusa in altro modo, non ne ha.
        XCTAssertNil(TraduttoreEventiCampagna.nesso(dellaConclusioneDi: stato))
    }

    func test_S33k_la_dichiarazione_di_conclusione_dice_il_nesso_nella_prima_voce() throws {
        let regno = TraduttoreEventiRegno(testi: testi)
        func esito(vincitore: Parte, vinte: Int, perse: Int) -> EsitoCampagna {
            EsitoCampagna(fronte: "pianura_lunga", anno: 2, modo: .annientamento, vincitore: vincitore, giornate: 12,
                          battaglieVinte: vinte, battagliePerse: perse, superstiti: .vuote)
        }
        // La dichiarazione che il tester ha letto, e quella di adesso.
        let vinta = esito(vincitore: .giocatore, vinte: 0, perse: 1)
        XCTAssertEqual(Array(regno.dichiarazioneDiConclusione(vinta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1).prefix(3)), [
            "Vittoria: l'avversario non ha più gruppi armati sul fronte della pianura lunga",
            "Durata: 12 giornate", "Battaglie vinte: 0. Battaglie perse: 1"])
        XCTAssertEqual(Array(regno.dichiarazioneDiConclusione(vinta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1,
                                                              nesso: .vintaDopoUnaBattagliaPersa(avversari: .rientrato(atomi: 2))).prefix(3)), [
            "Vittoria: hai perso l'ultima battaglia, ma la formazione avversaria ne è uscita con 2 atomi, che non bastavano a "
            + "formare uno sciame, ed è rientrata nel suo regno. L'avversario non ha più gruppi armati sul fronte della pianura lunga",
            "Durata: 12 giornate", "Battaglie vinte: 0. Battaglie perse: 1"])
        // Il caso gemello, col nome del gruppo che fa da soggetto e si accorda al suo genere (02 §4.6).
        let perduta = esito(vincitore: .avversario, vinte: 1, perse: 0)
        XCTAssertEqual(regno.dichiarazioneDiConclusione(perduta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1,
                                                        nesso: .perdutaDopoUnaBattagliaVinta(gruppo: "lince", propri: .rientrato(atomi: 1))).first,
                       "Sconfitta: hai vinto l'ultima battaglia, ma Lince ne è uscita con 1 atomo, che non bastava a formare "
                       + "uno sciame, ed è rientrata in patria. Non hai più gruppi armati sul fronte della pianura lunga")
        XCTAssertEqual(regno.dichiarazioneDiConclusione(perduta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1,
                                                        nesso: .perdutaDopoUnaBattagliaVinta(gruppo: "lupo", propri: .rientrato(atomi: 3))).first,
                       "Sconfitta: hai vinto l'ultima battaglia, ma Lupo ne è uscito con 3 atomi, che non bastavano a formare "
                       + "uno sciame, ed è rientrato in patria. Non hai più gruppi armati sul fronte della pianura lunga")
        // Il vincitore della battaglia annientato, e il come non detto, hanno ciascuno la propria frase.
        XCTAssertEqual(regno.dichiarazioneDiConclusione(vinta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1,
                                                        nesso: .vintaDopoUnaBattagliaPersa(avversari: .annientato)).first,
                       "Vittoria: hai perso l'ultima battaglia, ma la formazione avversaria è stata annientata. "
                       + "L'avversario non ha più gruppi armati sul fronte della pianura lunga")
        XCTAssertEqual(regno.dichiarazioneDiConclusione(vinta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1,
                                                        nesso: .vintaDopoUnaBattagliaPersa(avversari: nil)).first,
                       "Vittoria: hai perso l'ultima battaglia, ma dopo di essa l'avversario non ha più gruppi armati "
                       + "sul fronte della pianura lunga")
        XCTAssertEqual(regno.dichiarazioneDiConclusione(perduta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1,
                                                        nesso: .perdutaDopoUnaBattagliaVinta(gruppo: nil, propri: .annientato)).first,
                       "Sconfitta: hai vinto l'ultima battaglia, ma il tuo gruppo è stato annientato. "
                       + "Non hai più gruppi armati sul fronte della pianura lunga")
        // Un nesso che non è della conclusione data non la cambia: la frase resta quella dell'esito.
        XCTAssertEqual(regno.dichiarazioneDiConclusione(perduta, premi: .vuote, fase: .arcaica, apertoIlGiorno: 1,
                                                        nesso: .vintaDopoUnaBattagliaPersa(avversari: .rientrato(atomi: 2))).first,
                       "Sconfitta: non hai più gruppi armati sul fronte della pianura lunga")
        for genere in Genere.allCases {
            let forma = testi.frase("conclusione.sconfitta_dopo_battaglia_vinta." + genere.rawValue, "Gruppo", 5, "fronte").testo
            XCTAssertFalse(forma.contains(Testi.segnaposto), "manca la forma \(genere.rawValue)")
            XCTAssertTrue(forma.hasPrefix("Sconfitta: hai vinto l'ultima battaglia, ma Gruppo ne "), forma)
        }
    }
}
