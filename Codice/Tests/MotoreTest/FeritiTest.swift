import XCTest
@testable import Motore
import Dati
import Contenuti

/// I FERITI (01 §15.2.5.1; progetto d'insieme §7.11; incarico 41; RDA-243): degli uomini che una battaglia toglie a un
/// gruppo una parte guarisce, e torna al regno con la conclusione del fronte.
final class FeritiTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    private let qui = Cella(riga: 4, colonna: 4), altrove = Cella(riga: 8, colonna: 5), suo = Cella(riga: 1, colonna: 4)

    /// Falco (24 pesanti e 12 cavalieri) contro un gruppo avversario di 20 leggeri nella stessa casella; Lupo altrove.
    private func campagna(edizione: Int = RegoleDiCampagna.edizioneCorrente) throws -> StatoCampagna {
        var stato = try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(
                mappa: "fronte_guado",
                gruppiGiocatore: [.init(riga: qui.riga, colonna: qui.colonna,
                                        composizione: [.init(archetipo: "fanteria_pesante", atomi: 24),
                                                       .init(archetipo: "cavalleria_manovrata", atomi: 12)], nome: "falco"),
                                  .init(riga: altrove.riga, colonna: altrove.colonna,
                                        composizione: [.init(archetipo: "fanteria_leggera", atomi: 18)], nome: "lupo")],
                gruppiAvversario: [.init(riga: qui.riga, colonna: qui.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 20)]),
                                   .init(riga: suo.riga, colonna: suo.colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: 12)])],
                calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan")),
            valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
        let mio = try XCTUnwrap(stato.occupante(di: qui)), avverso = try XCTUnwrap(stato.occupante(di: qui, parte: .avversario))
        stato.battaglieInSospeso = [BattagliaInSospeso(identificatore: "b", casella: qui, gruppoGiocatore: mio.id,
                                                       gruppoAvversario: avverso.id, primoOccupante: .giocatore,
                                                       imboscante: nil, giorno: stato.giorno)]
        return stato
    }

    /// Torna dalla battaglia con le composizioni date.
    private func torna(_ stato: inout StatoCampagna, mio: [Reparto], avversario: [Reparto], perde: Parte) {
        let b = stato.battaglieInSospeso[0]
        _ = motore.applicaEsitoInCampagna(EsitoInCampagna(
            identificatore: b.identificatore, casella: b.casella, sconfitto: perde, modo: .annientamento,
            gruppoGiocatore: b.gruppoGiocatore, gruppoAvversario: b.gruppoAvversario,
            composizioneGiocatore: mio, composizioneAvversario: avversario,
            posizioneGiocatore: mio.isEmpty ? nil : b.casella, posizioneAvversario: avversario.isEmpty ? nil : b.casella), in: &stato)
    }

    private func reparto(_ archetipo: String, _ atomi: Int) -> Reparto { Reparto(archetipo: IdentificatoreDati(archetipo), atomi: atomi) }

    func test_dei_perduti_di_ciascuna_specie_guarisce_la_quota_per_troncamento_nelle_due_parti() throws {
        let quota = try XCTUnwrap(valoriCampagna.feriti).quotaDeiPerduti.grezzo
        func guariti(_ perduti: Int) -> Int { Int(Int64(perduti) * quota / 1000) }
        var stato = try campagna()
        torna(&stato, mio: [reparto("fanteria_pesante", 9), reparto("cavalleria_manovrata", 12)], avversario: [], perde: .avversario)
        let miei = try XCTUnwrap(stato.rientratiInPatria?.first { $0.parte == .giocatore })
        XCTAssertEqual(miei.feriti, true)
        XCTAssertEqual(miei.composizione, [reparto("fanteria_pesante", guariti(15))], "di chi non ha perduto nessuno non c'è voce")
        let suoi = try XCTUnwrap(stato.rientratiInPatria?.first { $0.parte == .avversario })
        XCTAssertEqual(suoi.composizione, [reparto("fanteria_leggera", guariti(20))])
        XCTAssertGreaterThan(guariti(20), 0)
        // Non tornano prima della fine: sul fronte Falco ha gli uomini che gli sono rimasti.
        XCTAssertEqual(stato.gruppi.values.first { $0.nome == "falco" }?.atomiTotali, 21)
    }

    func test_nelle_campagne_nate_prima_chi_cade_e_perduto() throws {
        var stato = try campagna(edizione: 4)
        torna(&stato, mio: [reparto("fanteria_pesante", 9)], avversario: [], perde: .avversario)
        XCTAssertNil(stato.rientratiInPatria)
    }

    /// Il gruppo che c'è ancora ritrova i suoi; quello distrutto rinasce col suo nome, e parte col prossimo fronte;
    /// se sono troppo pochi per uno sciame li accoglie un'altra formazione della loro specie. In ogni caso un nome
    /// porta una formazione sola, quante che siano le battaglie.
    func test_il_gruppo_ritrova_i_feriti_o_rinasce_con_loro() {
        func rientrano(_ superstiti: [FormazioneDelRegno], _ feriti: [(String, [Reparto])]) -> (formazioni: [FormazioneDelRegno], rientri: [RientroNelleForze]) {
            ForzeDelRegno.coiRientrati(superstiti, rientrati: feriti.map {
                RientroInPatria(parte: .giocatore, nome: IdentificatoreDati($0.0), categoria: .armato, composizione: $0.1, feriti: true)
            }, assetti: valori.assetti)
        }
        let falco = FormazioneDelRegno(nome: "falco", categoria: .armato, composizione: [reparto("fanteria_pesante", 9)])
        // C'è ancora: li ritrova, anche di una specie che non aveva più, sommati su due battaglie.
        var (formazioni, rientri) = rientrano([falco], [("falco", [reparto("fanteria_pesante", 2)]),
                                                        ("falco", [reparto("fanteria_pesante", 1), reparto("cavalleria_manovrata", 1)])])
        XCTAssertEqual(formazioni.count, 1)
        XCTAssertEqual(formazioni[0].composizione, [reparto("fanteria_pesante", 12), reparto("cavalleria_manovrata", 1)])
        XCTAssertEqual(rientri.map(\.accoltaDa), ["falco"])
        // Distrutto, con uomini che bastano a uno sciame: rinasce.
        (formazioni, rientri) = rientrano([falco], [("lupo", [reparto("fanteria_leggera", 2)]), ("lupo", [reparto("fanteria_leggera", 2)])])
        XCTAssertEqual(formazioni.map(\.nome), ["falco", "lupo"])
        XCTAssertEqual(formazioni[1].composizione, [reparto("fanteria_leggera", 4)])
        XCTAssertFalse(formazioni[1].inPatria, "parte col prossimo fronte, come prima")
        XCTAssertEqual(rientri, [RientroNelleForze(unita: "lupo", composizione: [reparto("fanteria_leggera", 4)], accoltaDa: nil, feriti: true)])
        // Troppo pochi: li accoglie chi ha la loro specie; se nessuno l'ha, restano a sé.
        (formazioni, rientri) = rientrano([falco], [("lupo", [reparto("fanteria_pesante", 1)])])
        XCTAssertEqual(formazioni.map(\.nome), ["falco"])
        XCTAssertEqual(rientri.map(\.accoltaDa), ["falco"])
        (formazioni, rientri) = rientrano([falco], [("lupo", [reparto("fanteria_leggera", 1)])])
        XCTAssertEqual(formazioni.map(\.nome), ["falco", "lupo"])
        XCTAssertTrue(formazioni[1].inPatria)
    }

    /// S39f (incarico 42): meno di quanti ne dà la leva più piccola non rifanno un gruppo; li accoglie chi ha la loro specie,
    /// o la formazione più numerosa. Restano a sé soltanto quando non c'è nessun altro.
    func test_S39f_pochi_feriti_non_rifanno_un_gruppo() {
        let falco = FormazioneDelRegno(nome: "falco", categoria: .armato, composizione: [reparto("fanteria_pesante", 9)])
        let orso = FormazioneDelRegno(nome: "orso", categoria: .armato, composizione: [reparto("cavalleria_manovrata", 12)])
        func rientrano(_ superstiti: [FormazioneDelRegno], _ atomi: Int) -> (formazioni: [FormazioneDelRegno], rientri: [RientroNelleForze]) {
            ForzeDelRegno.coiRientrati(superstiti, rientrati: [RientroInPatria(
                parte: .giocatore, nome: "lupo", categoria: .armato, composizione: [reparto("fanteria_leggera", atomi)], feriti: true)],
                assetti: valori.assetti, perRifareUnGruppo: 6)
        }
        for atomi in [1, 5] {
            let (formazioni, rientri) = rientrano([falco, orso], atomi)
            XCTAssertEqual(formazioni.map(\.nome), ["falco", "orso"])
            XCTAssertEqual(formazioni[1].composizione, [reparto("cavalleria_manovrata", 12), reparto("fanteria_leggera", atomi)])
            XCTAssertEqual(rientri.map(\.accoltaDa), ["orso"])
            XCTAssertEqual(rientri.map(\.feriti), [true])
        }
        XCTAssertEqual(rientrano([falco, orso], 6).formazioni.map(\.nome), ["falco", "orso", "lupo"], "sei bastano")
        XCTAssertEqual(rientrano([], 3).formazioni.map(\.nome), ["lupo"], "se non c'è nessuno si rifà con chi c'è")
    }

    func test_una_quota_fuori_misura_e_rifiutata() throws {
        for quota in ["-0.1", "1"] {
            let copia = FileManager.default.temporaryDirectory.appendingPathComponent("feriti-\(UUID().uuidString)")
            addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
            try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
            try "{\"quota_dei_perduti\": \(quota)}".write(to: copia.appendingPathComponent(CaricatoreCampagna.fileDeiFeriti),
                                                         atomically: true, encoding: .utf8)
            XCTAssertThrowsError(try CaricatoreCampagna.carica(da: copia), quota)
        }
    }
}
