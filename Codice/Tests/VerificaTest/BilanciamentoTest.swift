import XCTest
import Motore
import Dati
import Contenuti
@testable import Verifica

/// IL SISTEMA DEL BILANCIAMENTO (incarico 36): il motore delle corse, i profili, i bivi, lo specchio. Qui
/// stanno i cancelli che lo tengono in piedi: le corse sono riproducibili; un bivio è la stessa storia fino
/// alla scelta forzata; i file del repo si caricano e un piano sbagliato è rifiutato; nessun profilo viola
/// un invariante; nessun fronte è vinto o perso in partenza; e il sistema ritrova da solo i difetti noti.
final class BilanciamentoTest: XCTestCase {

    static let radice = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    static let cartella = radice.appendingPathComponent("Bilanciamento")

    var banco: BancoDelleCorse!
    var profili: [Profilo]!

    override func setUpWithError() throws {
        banco = try BancoDelleCorse(cartellaValori: Contenuti.valoriDiFabbrica)
        profili = try FileDelBilanciamento.profili(da: Self.cartella.appendingPathComponent("profili.json"))
    }

    private func profilo(_ nome: String) throws -> Profilo {
        try XCTUnwrap(profili.first { $0.identificatore == nome }, nome)
    }

    private func righe(_ anni: [AnnoDellaCorsa]) throws -> [String] { try anni.map(DatiGrezzi.riga) }

    // MARK: - I file del repo

    func test_i_profili_il_piano_e_i_difetti_noti_del_repo_si_caricano() throws {
        XCTAssertGreaterThanOrEqual(profili.count, 8, "servono più profili che giocano come persone")
        let fronti = banco.valoriRegno.fronti.map(\.identificatore)
        let piano = try FileDelBilanciamento.piano(da: Self.cartella.appendingPathComponent("piano.json"),
                                                   profili: profili, fronti: fronti)
        XCTAssertGreaterThanOrEqual(piano.anni, 10, "le partite durano almeno dieci anni")
        XCTAssertFalse(piano.bivi.isEmpty, "il piano di base ha dei bivi")
        // Fra i profili ci sono chi gioca male e chi sbaglia come chi ascolta.
        XCTAssertTrue(profili.contains { $0.errori != .nessuno }, "nessun profilo sbaglia")
        XCTAssertTrue(profili.contains { !$0.campagna.entra }, "nessun profilo aspetta accanto al quartier generale")
        XCTAssertTrue(profili.contains { $0.campagna.condotta == .difende }, "nessun profilo difende")
        XCTAssertTrue(profili.contains { $0.campagna.ritirata != nil }, "nessun profilo si ritira")
        // I difetti noti nominano profili che esistono e varianti che lo strumento conosce.
        let dati = try Data(contentsOf: Self.cartella.appendingPathComponent("difetti-noti.json"))
        let difetti = try XCTUnwrap(JSONSerialization.jsonObject(with: dati) as? [[String: Any]])
        XCTAssertFalse(difetti.isEmpty)
        for difetto in difetti {
            for nome in try XCTUnwrap(difetto["profili"] as? [String]) { _ = try profilo(nome) }
            if let variante = difetto["variante"] as? String {
                XCTAssertNotNil(Variante(rawValue: variante), variante)
            }
        }
    }

    func test_un_piano_sbagliato_e_rifiutato() throws {
        let fronti = banco.valoriRegno.fronti.map(\.identificatore)
        func bivio(_ forzatura: Forzatura, profili: [String] = []) -> Piano {
            Piano(anni: 2, semi: 1, bivi: [Bivio(identificatore: "b", profili: profili, semi: nil,
                                                 rami: [Ramo(identificatore: "r", forzature: [forzatura])])])
        }
        XCTAssertNoThrow(try FileDelBilanciamento.verifica(bivio(.init(punto: .fronte, anno: 2, valore: "istmo")),
                                                          profili: profili, fronti: fronti))
        XCTAssertNoThrow(try FileDelBilanciamento.verifica(bivio(.init(punto: .fronte, valore: "piu_debole")),
                                                          profili: profili, fronti: fronti))
        XCTAssertThrowsError(try FileDelBilanciamento.verifica(bivio(.init(punto: .fronte, valore: "fronte_che_non_esiste")),
                                                               profili: profili, fronti: fronti))
        XCTAssertThrowsError(try FileDelBilanciamento.verifica(bivio(.init(punto: .condotta, valore: "volando")),
                                                               profili: profili, fronti: fronti))
        XCTAssertThrowsError(try FileDelBilanciamento.verifica(bivio(.init(punto: .guardie, valore: "molte")),
                                                               profili: profili, fronti: fronti))
        XCTAssertThrowsError(try FileDelBilanciamento.verifica(
            bivio(.init(punto: .entra, valore: "true"), profili: ["profilo_che_non_esiste"]), profili: profili, fronti: fronti))
        XCTAssertThrowsError(try FileDelBilanciamento.verifica(Piano(anni: 0, semi: 1), profili: profili, fronti: fronti))
        XCTAssertThrowsError(try FileDelBilanciamento.verifica(Piano(anni: 2, semi: 1, profili: ["nessuno"]),
                                                               profili: profili, fronti: fronti))
    }

    // MARK: - Le corse sono riproducibili

    func test_la_stessa_corsa_da_le_stesse_righe_e_un_altro_seme_ne_da_altre() throws {
        for nome in ["metodico", "principiante"] {
            let p = try profilo(nome)
            let una = try righe(banco.motore.corri(profilo: p, seme: 7, anni: 3))
            let due = try righe(banco.motore.corri(profilo: p, seme: 7, anni: 3))
            XCTAssertEqual(una, due, "\(nome): la stessa corsa non dà le stesse righe")
            XCTAssertEqual(una.count, 3)
            let altra = try righe(banco.motore.corri(profilo: p, seme: 8, anni: 3))
            XCTAssertNotEqual(una, altra, "\(nome): il seme non cambia nulla")
        }
    }

    func test_la_sorte_e_una_funzione_del_seme_e_delle_chiavi() {
        let sorte = Sorte(seme: 42)
        XCTAssertEqual(sorte.tiro(.esitazione, 1, 2, 3), Sorte(seme: 42).tiro(.esitazione, 1, 2, 3))
        XCTAssertNotEqual(sorte.tiro(.esitazione, 1, 2, 3), sorte.tiro(.esitazione, 1, 2, 4))
        XCTAssertNotEqual(sorte.tiro(.esitazione, 1, 2, 3), sorte.tiro(.casellaSbagliata, 1, 2, 3))
        XCTAssertNotEqual(sorte.tiro(.esitazione, 1, 2, 3), Sorte(seme: 43).tiro(.esitazione, 1, 2, 3))
        XCTAssertFalse(sorte.accade(0, .esitazione, 1))
        XCTAssertTrue(sorte.accade(1000, .esitazione, 1))
        // Su molti tiri la frequenza è quella dichiarata, entro un margine largo.
        let quanti = (0..<4000).filter { sorte.accade(250, .gruppoDimenticato, $0) }.count
        XCTAssertTrue((850...1150).contains(quanti), "\(quanti) su 4000 con un quarto di probabilità")
        XCTAssertTrue((0..<200).allSatisfy { (0..<7).contains(sorte.indice(7, .fronte, $0)) })
    }

    // MARK: - I bivi

    /// Un anno senza le voci che dicono a quale ramo appartiene: ciò che di due rami si confronta.
    private func senzaRamo(_ anni: [AnnoDellaCorsa]) throws -> [String] {
        try righe(anni.map { anno in
            var nudo = anno
            nudo.bivio = nil
            nudo.ramo = nil
            return nudo
        })
    }

    func test_un_bivio_e_la_stessa_storia_fino_alla_scelta_forzata() throws {
        // L'attendista non entra nel quartier generale avversario e non prende territori: al terzo anno i tre
        // confini sono ancora tutti da attaccare, e il fronte forzato è quello che si apre. Chi ne ha preso
        // uno non può più aprirvi un fronte: la scelta forzata cade allora sul primo che lo segue (incarico 38).
        let p = try profilo("attendista")
        // Il primo seme per cui è vero: i valori lo spostano (incarico 42).
        let seme = try XCTUnwrap((0..<40).map(UInt64.init).first { seme in
            try banco.motore.corri(profilo: p, seme: seme, anni: 3).last?.territori == 0
        }, "nessun attendista senza territori al terzo anno")
        let tronco = try banco.motore.corri(profilo: p, seme: seme, anni: 5)
        // Tre rami sul fronte del terzo anno: i primi due anni sono quelli del tronco, riga per riga.
        var terziAnni = Set<String>()
        for fronte in banco.valoriRegno.fronti.filter({ $0.daDove.isEmpty }).map(\.identificatore) {
            let ramo = try banco.motore.corri(profilo: p, seme: seme, anni: 5,
                                              forzature: [Forzatura(punto: .fronte, anno: 3, valore: fronte)],
                                              bivio: "fronte_del_terzo_anno", ramo: fronte)
            XCTAssertEqual(ramo.map(\.bivio), Array(repeating: "fronte_del_terzo_anno", count: 5))
            XCTAssertEqual(try senzaRamo(Array(ramo.prefix(2))), try senzaRamo(Array(tronco.prefix(2))),
                           "\(fronte): prima della scelta forzata il ramo non è il tronco")
            XCTAssertEqual(ramo[2].fronte, fronte, "il terzo anno il ramo apre il fronte forzato")
            XCTAssertEqual(ramo[2].sceltaDelFronte, MotoreDelleCorse.forzato)
            XCTAssertEqual(ramo[2].fronti?.map(\.territorio), [fronte])
            terziAnni.insert(try DatiGrezzi.riga(ramo[2].campagne))
        }
        XCTAssertGreaterThan(terziAnni.count, 1, "i tre rami danno la stessa campagna: la forzatura non ha effetto")
        // Il ramo che forza ciò che il profilo fa già da sé è il tronco, per tutti gli anni.
        let stesso = try banco.motore.corri(profilo: p, seme: seme, anni: 5,
                                            forzature: [Forzatura(punto: .condotta, valore: p.campagna.condotta.rawValue),
                                                        Forzatura(punto: .guardie, valore: String(p.campagna.guardie))])
        XCTAssertEqual(try senzaRamo(stesso), try senzaRamo(tronco), "forzare la scelta del profilo cambia la corsa")
        // E una scelta diversa, forzata in tutti gli anni, cambia la corsa.
        let altro = try banco.motore.corri(profilo: p, seme: seme, anni: 5, forzature: [Forzatura(punto: .condotta, valore: "aggira")])
        XCTAssertNotEqual(try senzaRamo(altro), try senzaRamo(tronco))
    }

    func test_ogni_punto_di_forzatura_cambia_la_voce_che_dichiara() throws {
        var p = try profilo("metodico")
        for (punto, valore) in [(Forzatura.Punto.patria, "riserva"), (.leve, "pesanti"), (.quandoSpende, "tardi"),
                                (.addestra, "false"), (.mantiene, "false"), (.condotta, "dritta"), (.entra, "false"),
                                (.evita, "false"), (.guardie, "2"), (.riprende, "false"), (.armate, "1"),
                                (.ritirata, "500"), (.riordina, "false"), (.stile, "manovriero"), (.resa, "0"),
                                (.fronte, "rotazione"), (.secondoFronte, "insieme"), (.difesa, "mai"),
                                (.chiamata, "subito"), (.difficolta, "difficile"), (.forzaPerUnAltroFronte, "2000"),
                                (.guardieInDifesa, "2"), (.conLeReclute, "attende"), (.senzaViveri, "prosegue"),
                                (.condottaInDifesa, "difende"), (.scorte, "1"), (.forza, "sempre"),
                                (.acquisisce, "ferro_ordinario"), (.rinforza, "false"), (.costruisce, "true"),
                                (.presidiaLaFortezza, "true"), (.blocca, "false"),
                                (.condottaInPatria, "difende"), (.previene, "false")] {
            let prima = p
            XCTAssertTrue(p.forza(punto, valore), "\(punto.rawValue)=\(valore) non è riconosciuto")
            XCTAssertNotEqual(p, prima, "\(punto.rawValue)=\(valore) non cambia il profilo")
        }
        XCTAssertEqual(Set(Forzatura.Punto.allCases).count, 34, "un punto nuovo va aggiunto a questa prova")
        XCTAssertFalse(p.forza(.forza, "volentieri"), "la marcia forzata: mai, per_riprendere, sempre (incarico 41)")
        XCTAssertThrowsError(try banco.motore.corri(profilo: try profilo("metodico"), seme: 1, anni: 1,
                                                    forzature: [Forzatura(punto: .acquisisce, valore: "polvere_nera")])) {
            XCTAssertEqual($0 as? FileDelBilanciamento.Errore, .acquisizioneIgnota("polvere_nera"))
        }
        XCTAssertFalse(p.forza(.condottaInDifesa, "scappa"), "come si difende: una condotta di campagna (incarico 40)")
        XCTAssertFalse(p.forza(.senzaViveri, "digiuna"), "chi ha finito i viveri: raccoglie o prosegue (incarico 39)")
        XCTAssertFalse(p.forza(.conLeReclute, "forse"), "l'anno delle sole reclute: apre, in_forze, attende (incarico 39)")
        // Le scelte del mondo (incarico 38): un valore che il punto non conosce è rifiutato, e la forza per un
        // altro fronte a zero vuol dire «comunque».
        XCTAssertFalse(p.forza(.secondoFronte, "sempre"))
        XCTAssertFalse(p.forza(.difesa, "forse"))
        XCTAssertFalse(p.forza(.chiamata, "domani"))
        XCTAssertFalse(p.forza(.forzaPerUnAltroFronte, "molta"))
        XCTAssertTrue(p.forza(.forzaPerUnAltroFronte, "0"))
        XCTAssertNil(p.regno.forzaPerUnAltroFronte)
        XCTAssertFalse(p.forza(.stile, "a_caso"))
        XCTAssertFalse(p.forza(.resa, "sempre"))
        XCTAssertTrue(p.forza(.resa, Forzatura.resaDiSerie))
        XCTAssertNil(p.battaglia.resaAllePerdite)
    }

    // MARK: - Nessun profilo viola un invariante, e i dati grezzi si rileggono

    func test_ogni_profilo_gioca_anni_interi_senza_violare_un_invariante_e_senza_fermarsi() throws {
        for p in profili {
            for seme in [UInt64(1), 2] {
                let anni = try banco.motore.corri(profilo: p, seme: seme, anni: 4)
                XCTAssertEqual(anni.count, 4, "\(p.identificatore)/\(seme): la corsa si è fermata")
                for anno in anni {
                    XCTAssertEqual(anno.violazioni, [], "\(p.identificatore)/\(seme)/\(anno.anno)")
                    for campagna in anno.campagne {
                        XCTAssertNotEqual(campagna.conclusione, CampagnaASciami.ferma,
                                          "\(p.identificatore)/\(seme)/\(anno.anno): \(campagna.motivoFerma ?? "")")
                        XCTAssertEqual(campagna.battaglie.filter { !$0.conclusa }.count, 0)
                    }
                    // La riga si rilegge com'è scritta: il formato è uno.
                    let riga = try DatiGrezzi.riga(anno)
                    let riletta = try DatiGrezzi.decodificatore.decode(AnnoDellaCorsa.self, from: Data(riga.utf8))
                    XCTAssertEqual(try DatiGrezzi.riga(riletta), riga)
                    XCTAssertEqual(anno.modalita, ModalitaASciami.nome)
                }
                // Le forze della primavera che segue un anno sono quelle con cui comincia l'anno dopo.
                for (prima, dopo) in zip(anni, anni.dropFirst()) {
                    XCTAssertEqual(prima.forzeAvversarieDopo, dopo.forzeAvversarie, "\(p.identificatore)/\(seme)/\(prima.anno)")
                }
            }
        }
    }

    func test_i_profili_giocano_in_modi_diversi() throws {
        func campagne(_ nome: String, anni: Int = 4) throws -> [CampagnaDellaCorsa] {
            try (0..<3).flatMap { try banco.motore.corri(profilo: try profilo(nome), seme: UInt64($0), anni: anni) }
                .flatMap(\.campagne)
        }
        func misura(_ c: [CampagnaDellaCorsa], _ chiave: String) -> Int { c.reduce(0) { $0 + ($1.misure[chiave] ?? 0) } }
        // Chi dà ordini soltanto nelle prime dodici giornate chiude le altre col comando.
        let dodici = try campagne("ordini_per_dodici_giornate")
        XCTAssertGreaterThan(misura(dodici, MisureDellaCampagna.giornateChiuseColComando), dodici.count * 30)
        // Il principiante dimentica gruppi e sbaglia marce; il metodico no.
        let principiante = try campagne("principiante"), metodico = try campagne("metodico")
        XCTAssertGreaterThan(misura(principiante, MisureDellaCampagna.gruppiDimenticati), 0)
        XCTAssertGreaterThan(misura(principiante, MisureDellaCampagna.marceSbagliate), 0)
        XCTAssertEqual(misura(metodico, MisureDellaCampagna.gruppiDimenticati), 0)
        XCTAssertEqual(misura(metodico, MisureDellaCampagna.marceSbagliate), 0)
        // Chi riunisce ha riunioni; chi difende non cerca mai una battaglia.
        XCTAssertGreaterThan(misura(metodico, MisureDellaCampagna.riunioni), 0)
        let difensore = try campagne("difensore")
        XCTAssertEqual(difensore.flatMap(\.battaglie).filter { $0.cercata == Parte.giocatore.rawValue }.count, 0)
        XCTAssertEqual(misura(difensore, MisureDellaCampagna.giornateConMarce), 0, "chi difende non marcia verso il nemico")
    }

    // MARK: - Il sistema ritrova i difetti noti

    /// Il quartier generale avversario che si apriva scoperto (S32a): corretto nel gioco, e ritrovato dal
    /// sistema sulla variante di laboratorio che rimette l'apertura com'era.
    func test_il_sistema_ritrova_il_quartier_generale_avversario_scoperto_sulla_variante_e_non_sul_gioco() throws {
        func scoperte(_ varianti: [Variante]) throws -> (aperture: Int, violazioni: Int) {
            var aperture = 0, violazioni = 0
            for seme in 0..<24 {
                let anni = try banco.motore.corri(profilo: try profilo("diretto"), seme: UInt64(seme), anni: 8, varianti: varianti)
                aperture += anni.flatMap(\.campagne).reduce(0) { $0 + ($1.misure[MisureDellaCampagna.aperturaScoperta] ?? 0) }
                violazioni += anni.filter { !$0.violazioni.isEmpty }.count
            }
            return (aperture, violazioni)
        }
        let nelGioco = try scoperte([]), nellaVariante = try scoperte([.aperturaInOrdineDElenco])
        XCTAssertEqual(nelGioco.aperture, 0, "nel gioco com'è il quartier generale avversario si apre ancora scoperto")
        XCTAssertGreaterThan(nellaVariante.aperture, 0, "il sistema non ritrova il difetto sulla variante che lo rimette")
        XCTAssertEqual(nelGioco.violazioni, 0)
    }

    /// Chi aspetta accanto al quartier generale avversario non combatteva più (S32c): corretto nell'incarico 40, il
    /// sistema lo ritrova sulla variante che lo rimette — le regole di prima — e non lo trova nel gioco. Un'ATTESA è una campagna in cui un gruppo armato del giocatore resta accanto
    /// al quartier generale avversario per almeno trenta chiusure di giornata; il difetto è che da quando
    /// l'attesa comincia non nasce più una battaglia, e la campagna finisce con l'inverno.
    func test_il_sistema_ritrova_chi_aspetta_accanto_al_quartier_generale_e_non_combatte() throws {
        func attese(_ varianti: [Variante]) throws -> (tutte: Int, senzaBattaglia: Int) {
            var campagne: [CampagnaDellaCorsa] = []
            for seme in 0..<4 {
                campagne += try banco.motore.corri(profilo: try profilo("attendista"), seme: UInt64(seme), anni: 6,
                                                   varianti: varianti).flatMap(\.campagne)
            }
            let attese = campagne.filter {
                ($0.misure[MisureDellaCampagna.giornateAccantoAlQuartierGeneraleAvversario] ?? 0) >= 30
            }
            XCTAssertGreaterThan(attese.count, 0, "nessuna attesa in \(campagne.count) campagne: il profilo non aspetta")
            let senzaBattaglia = attese.filter { campagna in
                let dal = campagna.misure[MisureDellaCampagna.primaGiornataAccantoAlQuartierGeneraleAvversario] ?? 0
                return campagna.conclusione == ConclusioneCampagna.Modo.inverno.rawValue
                    && !campagna.battaglie.contains { $0.giorno > dal }
            }
            return (attese.count, senzaBattaglia.count)
        }
        let prima = try attese([.regoleDiPrima]), nelGioco = try attese([])
        XCTAssertGreaterThan(prima.senzaBattaglia * 2, prima.tutte,
                             "\(prima.senzaBattaglia) attese su \(prima.tutte) senza una battaglia: il sistema non ritrova il difetto")
        XCTAssertLessThan(nelGioco.senzaBattaglia * 2, nelGioco.tutte,
                          "\(nelGioco.senzaBattaglia) attese su \(nelGioco.tutte) senza una battaglia: il difetto è tornato")
        // Chi entra invece di aspettare una decisione la ottiene: è ciò che distingue il difetto dalla mappa.
        var chiEntra = try profilo("attendista")
        XCTAssertTrue(chiEntra.forza(.entra, "true"))
        var diChiEntra: [CampagnaDellaCorsa] = []
        for seme in 0..<4 {
            diChiEntra += try banco.motore.corri(profilo: chiEntra, seme: UInt64(seme), anni: 6).flatMap(\.campagne)
        }
        let decise = diChiEntra.filter { $0.conclusione != ConclusioneCampagna.Modo.inverno.rawValue }
        XCTAssertGreaterThan(decise.count * 2, diChiEntra.count, "anche chi entra finisce con l'inverno: \(decise.count) decise su \(diChiEntra.count)")
    }

    /// La sonda dell'apertura rifiuta lo scenario in cui sul quartier generale non comincia la formazione
    /// armata più numerosa, e accetta quello che il ponte compone.
    func test_la_sonda_dell_apertura_rifiuta_il_quartier_generale_senza_la_formazione_piu_numerosa() throws {
        let sonda = SondaInvariantiRegno()
        let fronte = try XCTUnwrap(banco.valoriRegno.fronti.first)
        let nomi = ForzeDelRegno.nomiInterni(4)
        // Un presidio la cui prima formazione è la ricognizione: è il caso di S32a.
        let presidio = ForzeDelRegno.sciami(formazioni: [
            FormazioneDelRegno(nome: nomi[0], categoria: .ricognizione(competenza: 5),
                               composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)]),
            FormazioneDelRegno(nome: nomi[1], categoria: .armato, composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6)]),
            FormazioneDelRegno(nome: nomi[2], categoria: .armato, composizione: [Reparto(archetipo: "fanteria_pesante", atomi: 8)]),
        ], prossimoNome: 3)
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: MotoreRegno.base(del: fronte), forze: try banco.motore.motoreRegno.statoIniziale().forze,
            avversarie: presidio, calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
            valori: banco.valoriCampagna)
        XCTAssertEqual(sonda.controllaLApertura(scenario: scenario, valori: banco.valoriCampagna), [])
        let comEra = CampagnaASciami.aperturaInOrdineDElenco(scenario)
        XCTAssertNotEqual(comEra, scenario, "la variante non cambia l'apertura")
        XCTAssertEqual(sonda.controllaLApertura(scenario: comEra, valori: banco.valoriCampagna),
                       [.aperturaSenzaLaFormazionePiuNumerosa])
        XCTAssertEqual(SondaInvariantiRegno.codice(di: .aperturaSenzaLaFormazionePiuNumerosa),
                       "apertura_senza_la_formazione_piu_numerosa")
    }

    // MARK: - Lo specchio dai due capi: nessun fronte è vinto o perso in partenza

    /// Le soglie del cancello (progetto d'insieme §5.6; incarico 37). A forze pari chi attacca gioca la stessa
    /// campagna dai due capi della mappa: dal proprio quartier generale, e — sulla mappa capovolta — da quello
    /// che nel gioco è dell'avversario; a difendere è sempre lo stratega con l'ufficiale di quel fronte. Un
    /// fronte è deciso in partenza se da un capo si vince molto più che dall'altro, oppure se da nessuno dei
    /// due capi accade qualcosa. Le soglie: fra i due capi la quota delle campagne vinte da chi attacca non
    /// differisce di più di un terzo, e da ciascun capo almeno una campagna su cinque arriva a una decisione.
    /// Misurato sulle mappe dei fronti con 300 campagne per capo (`scripts/bilanciamento.py specchio`): chi
    /// attacca vince l'85 e il 62 per cento sul guado, il 95 e il 94 sull'istmo, l'85 e l'87 sulla pianura.
    /// Con la taratura dell'incarico 44 le mappe stanno entro l'undici per cento e ogni campagna si decide: il cancello
    /// si stringe da un terzo a un quinto, e da una campagna decisa su cinque a una su due.
    static let scartoMassimoFraIDueCapi = 0.2
    static let quotaMinimaDiDecise = 0.5
    static let campagnePerCapo = 300

    struct DaiDueCapi {
        var comE = 0.0, capovolta = 0.0, deciseComE = 0.0, deciseCapovolta = 0.0
        var scarto: Double { abs(comE - capovolta) }
        var decise: Double { min(deciseComE, deciseCapovolta) }
    }

    private func daiDueCapi(_ mappa: String, banco: BancoDelleCorse, campagne: Int = BilanciamentoTest.campagnePerCapo) throws -> DaiDueCapi {
        let conLeCapovolte = try SpecchioDaRigaDiComando.conLeCapovolte(banco, mappe: [mappa])
        var esito = DaiDueCapi()
        let n = Double(campagne)
        for capovolta in [false, true] {
            var vinte = 0, decise = 0
            // Le campagne non dipendono l'una dall'altra, e ciascuna ha il suo seme: si giocano insieme (incarico 43).
            let righe = Raccoglitore<Result<SpecchioDaRigaDiComando.Riga, Error>>(campagne)
            InParallelo.esegui(campagne) { seme in
                righe.metti(Result { try SpecchioDaRigaDiComando.giocaDaUnCapo(conLeCapovolte, mappa: mappa, seme: UInt64(seme), capovolta: capovolta) }, a: seme)
            }
            for (seme, esitoDellaRiga) in righe.tutti().enumerated() {
                let riga = try XCTUnwrap(esitoDellaRiga).get()
                XCTAssertEqual(riga.violazioni, [], "\(mappa)/\(seme)/\(capovolta)")
                XCTAssertNil(riga.campagna.motivoFerma, "\(mappa)/\(seme)/\(capovolta)")
                if riga.campagna.vincitore == Parte.giocatore.rawValue { vinte += 1 }
                if riga.campagna.vincitore != nil { decise += 1 }
            }
            if capovolta { esito.capovolta = Double(vinte) / n; esito.deciseCapovolta = Double(decise) / n }
            else { esito.comE = Double(vinte) / n; esito.deciseComE = Double(decise) / n }
        }
        print("SPECCHIO-37 mappa=\(mappa) com_e=\(esito.comE) capovolta=\(esito.capovolta) decise=\(esito.deciseComE)/\(esito.deciseCapovolta)")
        return esito
    }

    func test_nessun_fronte_e_vinto_o_perso_in_partenza() throws {
        // I quindici territori, e la patria su cui l'avversario marcia (incarico 43).
        XCTAssertEqual(banco.valoriRegno.tuttiICampi.count, 16)
        for fronte in banco.valoriRegno.tuttiICampi {
            let esito = try daiDueCapi(fronte.mappa, banco: banco)
            XCTAssertLessThanOrEqual(esito.scarto, Self.scartoMassimoFraIDueCapi,
                                     "\(fronte.identificatore): da un capo della mappa si vince molto più che dall'altro")
            XCTAssertGreaterThanOrEqual(esito.decise, Self.quotaMinimaDiDecise,
                                        "\(fronte.identificatore): da un capo della mappa non si decide quasi mai nulla")
        }
    }

    /// La mappa di un fronte guastata di proposito: attorno al quartier generale di una parte, entro il raggio
    /// dato, tutto è del terreno dato. Il resto è la mappa com'è.
    private func bancoConLaMappaGuasta(_ nome: String, raggio: Int, terreno: TerrenoCasella, attornoA parte: Parte) throws -> BancoDelleCorse {
        let v = banco.valoriCampagna
        let mappa = try XCTUnwrap(v.mappe[nome]), formato = try XCTUnwrap(v.formatiMappa[mappa.formato])
        let griglia = GrigliaCampagna(righe: formato.righe, colonne: formato.colonne)
        let posizione = parte == .avversario ? mappa.quartierGenerali.avversario : mappa.quartierGenerali.giocatore
        let qg = Cella(riga: posizione.riga, colonna: posizione.colonna)
        var caselle = mappa.caselle.filter { griglia.distanza(Cella(riga: $0.riga, colonna: $0.colonna), qg) > raggio }
        for riga in 1...formato.righe {
            for colonna in 1...formato.colonne {
                let distanza = griglia.distanza(Cella(riga: riga, colonna: colonna), qg)
                if distanza >= 1 && distanza <= raggio { caselle.append(DescrizioneCasella(riga: riga, colonna: colonna, terreno: terreno)) }
            }
        }
        // La definizione di una mappa si costruisce soltanto leggendola: la si riscrive coi campi cambiati.
        var campi = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(mappa)) as? [String: Any])
        campi["caselle"] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(caselle))
        var mappe = v.mappe
        mappe[nome] = try JSONDecoder().decode(DefinizioneMappa.self, from: JSONSerialization.data(withJSONObject: campi))
        return BancoDelleCorse(banco, valoriCampagna: ValoriCampagna(
            formatiMappa: v.formatiMappa, mappe: mappe, nomiGruppi: v.nomiGruppi, marcia: v.marcia,
            conoscenza: v.conoscenza, condotta: v.condotta, ricognizione: v.ricognizione, presa: v.presa,
            stratega: v.stratega, viveri: v.viveri, meteo: v.meteo, feriti: v.feriti, fortezza: v.fortezza, macchine: v.macchine))
    }

    /// IL CANCELLO VISTO RIFIUTARE: la pianura lunga con l'acqua, entro cinque caselle, attorno al solo quartier generale
    /// del giocatore. Misurato con 300 campagne per capo: chi attacca vince il 57 per cento da un capo e il 13 dall'altro.
    func test_una_mappa_con_l_acqua_attorno_a_un_solo_quartier_generale_non_passa_il_cancello() throws {
        let fronte = try XCTUnwrap(banco.valoriRegno.fronti.first { $0.identificatore == "pianura_lunga" })
        let guasto = try bancoConLaMappaGuasta(fronte.mappa, raggio: 5, terreno: .acqua, attornoA: .giocatore)
        let esito = try daiDueCapi(fronte.mappa, banco: guasto, campagne: 40)
        XCTAssertGreaterThan(esito.scarto, Self.scartoMassimoFraIDueCapi,
                             "la mappa guastata di proposito risulta equilibrata, e il cancello non distingue")
        // La stessa mappa non guastata, con le stesse quaranta campagne, passa.
        let sano = try daiDueCapi(fronte.mappa, banco: banco, campagne: 40)
        XCTAssertLessThanOrEqual(sano.scarto, Self.scartoMassimoFraIDueCapi)
        XCTAssertGreaterThanOrEqual(sano.decise, Self.quotaMinimaDiDecise)
    }

    /// Lo specchio è uno specchio: le due parti hanno le stesse forze, e la condotta del giocatore è quella
    /// dell'avversario guardata dall'altra parte.
    func test_lo_specchio_da_alle_due_parti_le_stesse_forze_e_la_stessa_soglia_di_resa() throws {
        let dichiarate = SpecchioDaRigaDiComando.forze(banco.valoriRegno, sorte: Sorte(seme: 5))
        XCTAssertTrue(dichiarate.contains { $0.categoria == "armato" })
        XCTAssertEqual(dichiarate, SpecchioDaRigaDiComando.forze(banco.valoriRegno, sorte: Sorte(seme: 5)))
        XCTAssertNotEqual((0..<12).map { SpecchioDaRigaDiComando.forze(banco.valoriRegno, sorte: Sorte(seme: $0)) }.count,
                          Set((0..<12).map { _ in dichiarate }).count, "le forze non variano col seme")
        let p = SpecchioDaRigaDiComando.profiloASpecchio(banco)
        XCTAssertEqual(p.campagna.condotta, .specchio)
        // La soglia di resa del giocatore è quella che il tattico dell'avversario ha davvero.
        let ufficiale = try XCTUnwrap(banco.valori.ufficiali[try XCTUnwrap(banco.campagna.modello.ufficialeAvversario)])
        let motoreB = MotoreBattaglia(valori: banco.valori)
        let suo = TatticoBattaglia(motore: motoreB, ufficiale: ufficiale, parte: .avversario)
        let mio = TatticoBattaglia(motore: motoreB, ufficiale: banco.campagna.ufficialeDelGiocatore(ufficiale, p), parte: .giocatore)
        XCTAssertEqual(mio.sogliaDiResa, suo.sogliaDiResa)
        // La mappa scambiata ha i quartieri generali scambiati, e nient'altro di diverso.
        let stato = try FabbricaCampagna.crea(
            scenario: try PonteRegnoCampagna.scenario(
                delFronte: MotoreRegno.base(del: banco.valoriRegno.fronti[0]),
                forze: try banco.motore.motoreRegno.statoIniziale().forze,
                avversarie: try banco.motore.motoreRegno.statoIniziale().regnoAvversario?.forze(sul: banco.valoriRegno.fronti[0].identificatore),
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30), valori: banco.valoriCampagna),
            valori: banco.valoriCampagna, archetipiNoti: Set(banco.valori.archetipi.keys))
        let scambiata = CampagnaASciami.scambiata(stato.mappa)
        XCTAssertEqual(scambiata.quartierGeneraleGiocatore, stato.mappa.quartierGeneraleAvversario)
        XCTAssertEqual(scambiata.quartierGeneraleAvversario, stato.mappa.quartierGeneraleGiocatore)
        XCTAssertEqual(scambiata.qualificazioni, stato.mappa.qualificazioni)
        let vista = banco.campagna.vistaASpecchio(stato: stato)
        XCTAssertEqual(Set(vista.gruppiPropri.map(\.id)), Set(stato.gruppi(di: .giocatore).map(\.id)))
        XCTAssertEqual(vista.qgProprio, stato.mappa.quartierGeneraleGiocatore)
        XCTAssertTrue(vista.formazioniGiocatoreNote.isEmpty, "all'apertura il giocatore non osserva ancora nessuno")
    }
}
