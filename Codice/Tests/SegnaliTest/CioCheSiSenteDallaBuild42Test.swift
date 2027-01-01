import XCTest
@testable import Segnali
import Motore
import Dati
import Contenuti

/// CIÒ CHE SI SENTE DALLA BUILD 42 (incarico 42): le frasi nuove, parola per parola — la postazione rinforzata.
final class CioCheSiSenteDallaBuild42Test: XCTestCase {

    private var testi: Testi!
    private var valoriRegno: ValoriRegno!

    override func setUpWithError() throws {
        testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
    }

    private func detta(_ evento: EventoCampagna) -> String? {
        TraduttoreEventiCampagna(testi: testi, parte: .giocatore).annunci(per: [evento], verbosita: .normale).first??.testo.testo
    }

    private func reparto(_ archetipo: String, _ atomi: Int) -> Reparto { Reparto(archetipo: IdentificatoreDati(archetipo), atomi: atomi) }

    func test_la_postazione_rinforzata() {
        let qui = Cella(riga: 8, colonna: 5)
        XCTAssertEqual(detta(.rinforzoOrdinato(gruppo: IdGruppo(1), nome: "falco", casella: qui)),
                       "Falco rinforza la postazione in riga 8, casella 5")
        XCTAssertEqual(testi.frase("pannello.rinforzo").testo,
                       "Rinforza la postazione: da domani chi vi attacca qui fa meno danno, finché non ti sposti")
        XCTAssertEqual(testi.frase("battaglia.riparo.proprio.campo").testo,
                       "I tuoi combattono nella postazione che hanno rinforzato: subiscono meno danni")
        XCTAssertEqual(testi.frase("battaglia.riparo.avversario.campo").testo,
                       "L'avversario combatte nella postazione che ha rinforzato: subisce meno danni")
    }
}
