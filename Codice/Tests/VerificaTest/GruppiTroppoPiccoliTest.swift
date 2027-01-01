import XCTest
@testable import Motore
@testable import Dati
import Contenuti

/// CHI NON FORMA UNO SCIAME NON VA AL FRONTE (01 §15.2.5.2; incarico 42; RDA-256): la sua battaglia finiva al primo turno,
/// perduta senza un colpo. L'ha trovato il tester, con un gruppo di due cavalieri e due fanti pesanti.
final class GruppiTroppoPiccoliTest: XCTestCase {

    private var motore: MotoreRegno!
    private var assetti: Assetti!

    override func setUpWithError() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        let regno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                               miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
        motore = MotoreRegno.delGioco(valori: regno)
        assetti = try XCTUnwrap(regno.assetti)
    }

    /// Il regno del gioco, con «falco» ridotto a quei reparti e tenuto in patria.
    private func stato(falco reparti: [Reparto]) throws -> StatoRegno {
        var stato = try motore.statoIniziale()
        stato.forze = .sciami(formazioni: stato.forze.formazioni.map {
            $0.nome == "falco" ? FormazioneDelRegno(nome: "falco", categoria: $0.categoria, composizione: reparti, inPatria: true) : $0
        }, prossimoNome: 5)
        return stato
    }

    func test_chi_non_forma_uno_sciame_non_si_manda_e_non_si_chiama() throws {
        let pochi = [Reparto(archetipo: "cavalleria_manovrata", atomi: 2), Reparto(archetipo: "fanteria_pesante", atomi: 2)]
        var s = try stato(falco: pochi)
        XCTAssertEqual(motore.valida(.destina(unita: "falco", alFronte: true), stato: s).motivo, .troppoPochiPerCombattere)
        XCTAssertTrue(motore.valida(.destina(unita: "falco", alFronte: false), stato: s).eValido, "tenerlo in patria si può")
        XCTAssertTrue(motore.valida(.destina(unita: "cervo", alFronte: true), stato: s).eValido, "chi non è armato non combatte")
        s = motore.applica(.apriFronte(territorio: "guado", giorno: 1), stato: s).0
        XCTAssertEqual(motore.valida(.chiama(unita: "falco", fronte: "guado"), stato: s).motivo, .troppoPochiPerCombattere)
        // Un regno nato prima rigioca ciò che ha già fatto.
        s.edizione = nil
        XCTAssertTrue(motore.valida(.chiama(unita: "falco", fronte: "guado"), stato: s).eValido)
    }

    /// Basta una specie che arrivi alla sua taglia minima; l'assetto scelto non conta, perché si riordina.
    func test_basta_una_specie_che_arrivi_a_uno_sciame() throws {
        let giusti = try stato(falco: [Reparto(archetipo: "cavalleria_manovrata", atomi: 2), Reparto(archetipo: "fanteria_leggera", atomi: 3, ripartizione: [])])
        XCTAssertTrue(motore.valida(.destina(unita: "falco", alFronte: true), stato: giusti).eValido)
        for (archetipo, minima) in assetti.taglie.mapValues({ $0.first ?? 1 }) where minima > 1 {
            XCTAssertFalse(try stato(falco: [Reparto(archetipo: archetipo, atomi: minima - 1)]).forze.haDiCheCombattere("falco", assetti: assetti), archetipo)
            XCTAssertTrue(try stato(falco: [Reparto(archetipo: archetipo, atomi: minima)]).forze.haDiCheCombattere("falco", assetti: assetti), archetipo)
        }
    }

    /// I superstiti di una specie che nessuno ha vanno con la formazione più numerosa, come i feriti.
    func test_i_superstiti_che_nessuno_della_loro_specie_accoglie_vanno_col_gruppo_piu_numeroso() {
        let restano = [FormazioneDelRegno(nome: "corvo", categoria: .armato, composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6)]),
                       FormazioneDelRegno(nome: "lupo", categoria: .armato, composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 18)])]
        let rientra = [RientroInPatria(parte: .giocatore, nome: "falco", categoria: .armato,
                                       composizione: [Reparto(archetipo: "cavalleria_manovrata", atomi: 2)])]
        let nuovi = ForzeDelRegno.coiRientrati(restano, rientrati: rientra, assetti: assetti, perRifareUnGruppo: 6)
        XCTAssertEqual(nuovi.formazioni.map(\.nome), ["corvo", "lupo"])
        XCTAssertEqual(nuovi.rientri.map(\.accoltaDa), ["lupo"])
        let prima = ForzeDelRegno.coiRientrati(restano, rientrati: rientra, assetti: assetti)
        XCTAssertEqual(prima.formazioni.map(\.nome), ["corvo", "lupo", "falco"], "nei fronti nati prima resta a sé")
    }
}
