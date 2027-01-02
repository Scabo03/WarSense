import XCTest
@testable import Segnali
import Motore
import Dati
import Contenuti

/// CIÒ CHE SI SENTE DEI GUASTI DELLE MACCHINE (01 §5.7.1; 02 §4.4, §6.5.15; incarico 43; RDA-266), parola per parola.
final class CioCheSiSenteDeiGuastiTest: XCTestCase {
    private let qui = Cella(riga: 5, colonna: 4)

    func test_le_macchine_logore_guaste_e_riparate() throws {
        let testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        let traduttore = TraduttoreEventiCampagna(testi: testi, parte: .giocatore)
        func detta(_ evento: EventoCampagna) -> String? { traduttore.annunci(per: [evento], verbosita: .normale).first??.testo.testo }
        XCTAssertEqual(detta(.macchinePeggiorate(gruppo: IdGruppo(1), nome: "falco", casella: qui, ora: .logore)),
                       "Le macchine di Falco, in riga 5, casella 4, sono logore: ogni giorno di marcia possono guastarsi, possibilità alta")
        XCTAssertEqual(detta(.macchinePeggiorate(gruppo: IdGruppo(1), nome: "falco", casella: qui, ora: .guaste)),
                       "Le macchine di Falco, in riga 5, casella 4, si sono guastate: non scendono in battaglia finché non le ripari al tuo quartier generale o in una tua fortezza")
        XCTAssertEqual(detta(.manutenzioneOrdinata(gruppo: IdGruppo(1), nome: "falco", casella: qui)),
                       "Falco ripara le sue macchine in riga 5, casella 4: sono di nuovo efficienti")
        XCTAssertNil(traduttore.significato(per: .macchinePeggiorate(gruppo: IdGruppo(1), nome: "falco", casella: qui, ora: .guaste)), "a parole soltanto")
        for stato in StatoDelleMacchine.allCases { XCTAssertTrue(testi.esiste(stato.chiaveTesto, tavola: "Vocabolario"), stato.rawValue) }
    }
}
