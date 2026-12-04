import XCTest
import Motore
import Dati
import Contenuti

/// LE REGOLE DEGLI ASSETTI (01 §4.7–§4.11; incarico 33): il raggruppamento automatico, la ripartizione
/// ammessa, i resti. Le prove coi numeri dei documenti usano gli assetti dei documenti — fanteria leggera
/// nelle taglie cinque, venti e trenta —, le altre i valori di fabbrica.
final class AssettiTest: XCTestCase {

    /// Gli assetti dell'esempio di 01 §4.7.
    private let deiDocumenti = RegoleDegliAssetti(Assetti(taglie: ["fanteria_leggera": [5, 20, 30]]))

    private func diFabbrica() throws -> RegoleDegliAssetti {
        RegoleDegliAssetti(try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica).assetti)
    }

    private func leggera(_ atomi: Int, _ ripartizione: [Int]? = nil) -> Reparto {
        Reparto(archetipo: "fanteria_leggera", atomi: atomi, ripartizione: ripartizione)
    }

    // MARK: - 01 §4.8: le combinazioni ammesse

    func test_01_4_8_con_settanta_fanti_e_assetti_cinque_venti_trenta_sono_ammesse_le_combinazioni_dei_documenti() {
        let r = deiDocumenti
        XCTAssertTrue(r.ammessa([30, 30, 5, 5], archetipo: "fanteria_leggera", atomi: 70), "due da trenta più due da cinque")
        XCTAssertTrue(r.ammessa([20, 20, 20, 5, 5], archetipo: "fanteria_leggera", atomi: 70), "tre da venti più due da cinque")
        XCTAssertTrue(r.ammessa([30, 20, 20], archetipo: "fanteria_leggera", atomi: 70), "fra le altre")
        XCTAssertTrue(r.ammessa(Array(repeating: 5, count: 14), archetipo: "fanteria_leggera", atomi: 70))
    }

    func test_01_4_8_non_e_ammessa_una_taglia_che_non_e_un_assetto_ne_piu_atomi_di_quanti_ce_ne_sono() {
        let r = deiDocumenti
        XCTAssertFalse(r.ammessa([35, 35], archetipo: "fanteria_leggera", atomi: 70), "trentacinque non è un assetto")
        XCTAssertFalse(r.ammessa([30, 30, 20], archetipo: "fanteria_leggera", atomi: 70), "ottanta atomi su settanta")
        XCTAssertFalse(r.ammessa([5], archetipo: "cavalleria_manovrata", atomi: 70), "l'archetipo non ha assetti")
    }

    /// I resti sono ciò che avanza, non atomi lasciati da parte: una ripartizione che lascia fuori atomi
    /// che basterebbero all'assetto più piccolo non è ammessa.
    func test_01_4_10_non_e_ammesso_lasciare_fuori_atomi_che_basterebbero_a_un_assetto() {
        let r = deiDocumenti
        XCTAssertFalse(r.ammessa([30, 30], archetipo: "fanteria_leggera", atomi: 70), "dieci atomi fuori: due sciami da cinque")
        XCTAssertFalse(r.ammessa([], archetipo: "fanteria_leggera", atomi: 70))
        XCTAssertTrue(r.ammessa([], archetipo: "fanteria_leggera", atomi: 4), "quattro atomi non bastano a uno sciame")
    }

    // MARK: - 01 §4.10: i resti

    func test_01_4_10_con_settantatre_fanti_tre_restano_fuori_e_con_settantacinque_nessuno() {
        let r = deiDocumenti
        XCTAssertEqual(r.resti(leggera(73)), 3)
        XCTAssertEqual(r.schierabili([leggera(73)]), 70)
        XCTAssertEqual(r.resti(leggera(75)), 0, "il totale torna a coprire un assetto: tutti e settantacinque ripartibili")
        XCTAssertEqual(r.schierabili([leggera(75)]), 75)
        XCTAssertTrue(r.ammessa([30, 30, 5, 5], archetipo: "fanteria_leggera", atomi: 73), "con tre atomi fuori")
        XCTAssertEqual(r.resti(leggera(73, [30, 30, 5, 5])), 3)
    }

    // MARK: - 01 §4.11: il raggruppamento automatico

    func test_01_4_11_senza_una_ridistribuzione_gli_atomi_si_raggruppano_nell_assetto_piu_piccolo() throws {
        XCTAssertEqual(deiDocumenti.effettiva(leggera(73)), Array(repeating: 5, count: 14))
        let r = try diFabbrica()
        XCTAssertEqual(r.effettiva(Reparto(archetipo: "fanteria_pesante", atomi: 24)), [4, 4, 4, 4, 4, 4])
        XCTAssertEqual(r.sciami(Reparto(archetipo: "fanteria_pesante", atomi: 24)), [.init(taglia: 4, esemplari: 6)])
        XCTAssertEqual(r.effettiva(Reparto(archetipo: "cavalleria_manovrata", atomi: 12)), [3, 3, 3, 3])
        XCTAssertEqual(r.effettiva(Reparto(archetipo: "fanteria_leggera", atomi: 2)), [], "troppo pochi per uno sciame")
        XCTAssertEqual(r.resti(Reparto(archetipo: "fanteria_leggera", atomi: 2)), 2)
    }

    func test_01_4_9_la_ripartizione_dichiarata_vale_finche_e_ammessa() throws {
        let r = try diFabbrica()
        let ordinato = Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [12, 8, 4])
        XCTAssertEqual(r.effettiva(ordinato), [12, 8, 4])
        XCTAssertEqual(r.sciami(ordinato), [.init(taglia: 12, esemplari: 1), .init(taglia: 8, esemplari: 1), .init(taglia: 4, esemplari: 1)])
        XCTAssertEqual(r.resti(ordinato), 0)
        // Con altri atomi, o con una taglia che non è più un assetto, il reparto torna a raggrupparsi da sé.
        XCTAssertEqual(r.effettiva(Reparto(archetipo: "fanteria_pesante", atomi: 19, ripartizione: [12, 8, 4])), [4, 4, 4, 4])
        XCTAssertEqual(r.effettiva(Reparto(archetipo: "fanteria_pesante", atomi: 24, ripartizione: [24])), [4, 4, 4, 4, 4, 4])
        XCTAssertEqual(ordinato.con(atomi: 20).ripartizione, nil, "cambiati gli atomi la ripartizione non vale più")
        XCTAssertEqual(ordinato.con(atomi: 24).ripartizione, [12, 8, 4])
        XCTAssertEqual(ordinato.con(miglioramento: "addestramento_mirato").ripartizione, [12, 8, 4])
    }

    func test_01_4_11_la_forma_canonica_ha_le_taglie_decrescenti_ed_e_nulla_per_il_raggruppamento_automatico() throws {
        let r = try diFabbrica()
        XCTAssertEqual(r.canonica([4, 12, 8], archetipo: "fanteria_pesante", atomi: 24), [12, 8, 4])
        XCTAssertNil(r.canonica([4, 4, 4, 4, 4, 4], archetipo: "fanteria_pesante", atomi: 24))
        XCTAssertNil(r.canonica([], archetipo: "fanteria_pesante", atomi: 3))
    }

    // MARK: - La ridistribuzione: le scelte del giocatore

    func test_01_4_8_il_giocatore_sceglie_le_taglie_maggiori_e_il_resto_si_raggruppa_nella_minima() throws {
        let r = try diFabbrica()
        XCTAssertEqual(r.taglieDaScegliere(archetipo: "fanteria_pesante", atomi: 24), [16, 12, 8])
        XCTAssertEqual(r.taglieDaScegliere(archetipo: "fanteria_pesante", atomi: 10), [8], "le taglie che gli atomi non bastano a formare non si offrono")
        XCTAssertEqual(r.taglieDaScegliere(archetipo: "fanteria_pesante", atomi: 7), [])
        XCTAssertEqual(r.ripartizione(scelte: [12: 1], archetipo: "fanteria_pesante", atomi: 24), [12, 4, 4, 4])
        XCTAssertEqual(r.ripartizione(scelte: [16: 1, 8: 1], archetipo: "fanteria_pesante", atomi: 24), [16, 8])
        XCTAssertEqual(r.ripartizione(scelte: [:], archetipo: "fanteria_pesante", atomi: 26), [4, 4, 4, 4, 4, 4])
        XCTAssertEqual(r.scelte(di: [12, 4, 4, 4], archetipo: "fanteria_pesante"), [12: 1])
        XCTAssertEqual(r.scelte(di: [4, 4], archetipo: "fanteria_pesante"), [:])
        XCTAssertEqual(r.massimo(di: 12, scelte: [:], atomi: 24), 2)
        XCTAssertEqual(r.massimo(di: 12, scelte: [16: 1], atomi: 24), 0, "sedici già scelti: ne restano otto")
        XCTAssertEqual(r.massimo(di: 8, scelte: [16: 1, 8: 1], atomi: 24), 1)
    }

    /// Ogni scelta che la ridistribuzione permette è una ripartizione ammessa: per ogni archetipo e per ogni
    /// totale fino a quaranta atomi, ogni combinazione di scelte entro i massimi.
    func test_01_4_8_ogni_scelta_della_ridistribuzione_e_una_ripartizione_ammessa() throws {
        let r = try diFabbrica()
        var provate = 0
        for (archetipo, _) in r.assetti.taglie {
            for atomi in 1...40 {
                let taglie = r.taglieDaScegliere(archetipo: archetipo, atomi: atomi)
                var combinazioni: [[Int: Int]] = [[:]]
                for taglia in taglie {
                    var nuove: [[Int: Int]] = []
                    for scelte in combinazioni {
                        for quanti in 0...r.massimo(di: taglia, scelte: scelte, atomi: atomi) {
                            var con = scelte
                            if quanti > 0 { con[taglia] = quanti }
                            nuove.append(con)
                        }
                    }
                    combinazioni = nuove
                }
                for scelte in combinazioni {
                    let ripartizione = r.ripartizione(scelte: scelte, archetipo: archetipo, atomi: atomi)
                    XCTAssertTrue(r.ammessa(ripartizione, archetipo: archetipo, atomi: atomi), "\(archetipo) \(atomi) \(scelte)")
                    provate += 1
                }
            }
        }
        XCTAssertGreaterThan(provate, 1_000)
    }
}
