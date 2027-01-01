import XCTest
@testable import Motore
import Dati
import Contenuti

/// L'ESERCITO CHE NON OSA (progetto d'insieme §5.2; incarico 42; RDA-259): chi è venuto ad attaccare e non combatte si ritira,
/// invece di girare attorno a chi difende fino all'inverno. L'ha trovato il tester: 180 giornate senza una battaglia.
final class EsercitoCheNonOsaTest: XCTestCase {

    private var valori: ValoriDiGioco!
    private var campagna: ValoriCampagna!
    private var motore: MotoreCampagna!
    private var quante = 0

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        campagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: campagna)
        quante = try XCTUnwrap(campagna.stratega?.giornateSenzaBattaglia)
    }

    private func gruppo(_ riga: Int, _ colonna: Int, _ atomi: Int) -> ScenarioCampagna.GruppoIniziale {
        .init(riga: riga, colonna: colonna, composizione: [.init(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    private func fronte(edizione: Int = RegoleDiCampagna.edizioneCorrente, attaccante: Parte = .avversario) throws -> StatoCampagna {
        try FabbricaCampagna.crea(
            scenario: ScenarioCampagna(mappa: "fronte_guado", gruppiGiocatore: [gruppo(8, 5, 18)],
                                       gruppiAvversario: [gruppo(1, 4, 6), gruppo(3, 4, 18)],
                                       calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                                       regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "brannek", attaccante: attaccante)),
            valori: campagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    /// Chiude giornate in cui nessuno si muove, finché il fronte si conclude o il giorno arriva.
    private func aspetta(_ stato: inout StatoCampagna, finoA giorno: Int) {
        while stato.conclusione == nil, stato.giorno < giorno {
            for g in stato.gruppiOrdinati where stato.conclusione == nil && stato.gruppi[g.id]?.haConclusoLaGiornata == false {
                stato = motore.applica(.presidio(gruppo: g.id), parte: g.parte, stato: stato).0
            }
        }
    }

    func test_dopo_le_giornate_dei_valori_senza_una_battaglia_il_governo_lo_richiama() throws {
        var stato = try fronte()
        aspetta(&stato, finoA: quante)
        XCTAssertNil(stato.conclusione, "fino al giorno \(quante) c'è ancora")
        aspetta(&stato, finoA: 90)
        let fine = try XCTUnwrap(stato.conclusione)
        XCTAssertEqual(fine.modo, .richiamo)
        XCTAssertEqual(fine.vincitore, .giocatore, "il fronte è di chi ha difeso")
        XCTAssertEqual(fine.giorno, quante)
    }

    /// Una battaglia fa ricominciare il conto.
    func test_il_conto_riparte_dall_ultima_battaglia() throws {
        var stato = try fronte()
        aspetta(&stato, finoA: 10)
        stato.registro.append(VoceRegistro(numero: 99, giorno: 10, fatto: .battagliaConclusa(casella: Cella(riga: 4, colonna: 4), giocatoreSconfitto: true)))
        aspetta(&stato, finoA: 90)
        XCTAssertEqual(stato.conclusione?.giorno, 10 + quante)
        XCTAssertEqual(stato.conclusione?.modo, .richiamo)
    }

    /// Non vale quando è il giocatore ad attaccare, né nei fronti nati prima della sesta edizione.
    func test_non_vale_per_chi_attacca_il_giocatore_ne_nei_fronti_nati_prima() throws {
        for (edizione, attaccante) in [(5, Parte.avversario), (RegoleDiCampagna.edizioneCorrente, .giocatore)] {
            var stato = try fronte(edizione: edizione, attaccante: attaccante)
            aspetta(&stato, finoA: quante + 20)
            XCTAssertNil(stato.conclusione, "edizione \(edizione), attacca \(attaccante)")
        }
    }
}
