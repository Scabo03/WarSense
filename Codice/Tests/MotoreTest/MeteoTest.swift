import XCTest
@testable import Motore
import Dati
import Contenuti

/// IL METEO DI CAMPAGNA (01 §5.6.11, §5.9.2, §12.2.1; 05 §4.1, §4.2; incarico 41; RDA-241).
final class MeteoTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var motore: MotoreCampagna!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna)
    }

    private func scenario(edizione: Int = RegoleDiCampagna.edizioneCorrente) -> ScenarioCampagna {
        ScenarioCampagna(mappa: "fronte_guado",
                         gruppiGiocatore: [.init(riga: 8, colonna: 5, composizione: [.init(archetipo: "fanteria_leggera", atomi: 6)])],
                         gruppiAvversario: [.init(riga: 1, colonna: 4, composizione: [.init(archetipo: "fanteria_leggera", atomi: 12)])],
                         calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: 30),
                         regole: RegoleDiCampagna(giornatePerLaPresa: 3, edizione: edizione, ufficiale: "ardan"))
    }

    private func campagna(seme: UInt64?, edizione: Int = RegoleDiCampagna.edizioneCorrente) throws -> StatoCampagna {
        let base = scenario(edizione: edizione)
        return try FabbricaCampagna.crea(scenario: seme.map { base.conIlMeteo(seme: $0) } ?? base,
                                         valori: valoriCampagna, archetipiNoti: Set(valori.archetipi.keys))
    }

    /// Una giornata in cui tutti presidiano.
    @discardableResult
    private func passa(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        let giorno = stato.giorno
        for g in stato.gruppiOrdinati where stato.giorno == giorno {
            let (nuovo, ev) = motore.applica(.presidio(gruppo: g.id), parte: g.parte, stato: stato)
            stato = nuovo; eventi += ev
        }
        return eventi
    }

    /// Lo stesso seme dà lo stesso tempo, un altro seme un altro; e la previsione non mente: non piove mai senza che
    /// il giorno prima la pioggia fosse dichiarata possibile, e fra le giornate di ciascun grado piove con la
    /// frequenza che i dati dicono, entro cinque centesimi su cento anni.
    func test_01_12_2_1_il_tempo_segue_la_previsione_e_il_seme() throws {
        func anno(_ seme: UInt64) throws -> [(domani: GradoDiPossibilita?, piove: Bool)] {
            var stato = try campagna(seme: seme)
            var giorni: [(GradoDiPossibilita?, Bool)] = []
            while stato.conclusione == nil {
                let m = try XCTUnwrap(stato.meteo)
                giorni.append((m.domani, m.piove))
                XCTAssertEqual(m.caso.estrazioni, 2 * stato.giorno - 1, "due estrazioni a giornata, una alla nascita")
                passa(&stato)
            }
            return giorni
        }
        let uno = try anno(7), ancora = try anno(7), altro = try anno(8)
        XCTAssertTrue(zip(uno, ancora).allSatisfy { $0 == $1 })
        XCTAssertFalse(zip(uno, altro).allSatisfy { $0 == $1 })
        XCTAssertFalse(uno[0].piove, "la prima giornata è asciutta: nessuno aveva potuto prevederne il tempo")
        XCTAssertNil(uno.last!.domani, "all'ultima giornata non c'è un domani")
        var previste: [GradoDiPossibilita: (giorni: Int, pioggia: Int)] = [:]
        for seme in 0..<100 as Range<UInt64> {
            let giorni = try anno(seme)
            for (oggi, domani) in zip(giorni, giorni.dropFirst()) {
                guard let grado = oggi.domani else { XCTAssertFalse(domani.piove, "piove senza preavviso"); continue }
                previste[grado, default: (0, 0)].giorni += 1
                if domani.piove { previste[grado]!.pioggia += 1 }
            }
        }
        let pioggia = try XCTUnwrap(valoriCampagna.meteo).pioggia
        for (grado, attesa) in [(GradoDiPossibilita.bassa, pioggia.probabilitaConPossibilitaBassa),
                                (.alta, pioggia.probabilitaConPossibilitaAlta)] {
            let conto = try XCTUnwrap(previste[grado])
            XCTAssertEqual(Double(conto.pioggia) / Double(conto.giorni), Double(attesa.grezzo) / 1000, accuracy: 0.05, "\(grado)")
        }
    }

    /// La pioggia aggiunge un giorno agli scatti ordinati fuori dalle strade battute, per le due parti; una strada
    /// battuta o lastricata non se ne accorge, e una marcia già in corso conserva il suo costo.
    func test_03_4_11_1_la_pioggia_allunga_gli_scatti_fuori_dalle_strade_battute() throws {
        var asciutto = try campagna(seme: 1)
        asciutto.meteo!.piove = false
        var bagnato = asciutto
        bagnato.meteo!.piove = true
        var provate: Set<Bool> = []
        for parte in Parte.allCases {
            for a in asciutto.griglia.tutteLeCaselle {
                for b in asciutto.griglia.vicini(di: a) {
                    let battuta = [.battuta, .lastricata].contains(asciutto.mappa.strada(di: b))
                    let secco = motore.costoInGiorni(da: a, a: b, parte: parte, stato: asciutto)
                    let piove = motore.costoInGiorni(da: a, a: b, parte: parte, stato: bagnato)
                    // Su una strada battuta il costo può essere già al minimo di uno: resta quello.
                    XCTAssertEqual(piove, battuta ? secco : secco + 1, "\(a) \(b)")
                    provate.insert(battuta)
                }
            }
        }
        XCTAssertEqual(provate, [true, false])
        // Il comando vuole il costo di oggi, e la marcia cominciata lo tiene anche se il tempo cambia.
        let g = bagnato.gruppiOrdinati[0]
        let meta = try XCTUnwrap(bagnato.griglia.vicini(di: g.posizione).first {
            ![.battuta, .lastricata].contains(bagnato.mappa.strada(di: $0)) })
        let giorni = motore.costoInGiorni(da: g.posizione, a: meta, stato: bagnato)
        let secco = motore.costoInGiorni(da: g.posizione, a: meta, stato: asciutto)
        XCTAssertEqual(motore.valida(.marcia(gruppo: g.id, a: meta, giorni: secco), parte: .giocatore, stato: bagnato).motivo, .costoNonCoerente)
        var (stato, _) = motore.applica(.marcia(gruppo: g.id, a: meta, giorni: giorni), parte: .giocatore, stato: bagnato)
        stato.meteo!.piove = false
        XCTAssertEqual(stato.gruppi[g.id]!.marcia?.giorniTotali, giorni)
        XCTAssertEqual(motore.vistaAvversario(stato: bagnato).marcia, valoriCampagna.marciaSottoLaPioggia, "l'avversario conta gli stessi giorni")
    }

    /// Il tempo che cambia si dice e si annota una volta sola; quello che resta com'è non si ripete.
    func test_il_tempo_che_cambia_si_dice_una_volta_sola() throws {
        var stato = try campagna(seme: 3)
        var voci = 0
        while stato.conclusione == nil {
            let prima = stato.meteo!.piove
            let eventi = passa(&stato)
            let detti = eventi.filter { if case .tempoCambiato = $0 { return true } else { return false } }
            let dopo = stato.meteo!.piove
            XCTAssertEqual(detti, prima == dopo ? [] : [.tempoCambiato(piove: dopo)])
            XCTAssertEqual(motore.proiettaPerIlGiocatore(detti, stato: stato), detti)
            voci += detti.count
        }
        XCTAssertGreaterThan(voci, 2)
        XCTAssertEqual(stato.registro.filter { if case .tempoCambiato = $0.fatto { return true } else { return false } }.count, voci)
    }

    /// Senza un seme, o con le regole di prima, non piove mai, e nulla lo dice.
    func test_un_fronte_nato_prima_non_ha_meteo() throws {
        XCTAssertNil(try campagna(seme: nil).meteo)
        XCTAssertNil(try campagna(seme: 9, edizione: 4).meteo)
        XCTAssertNil(scenario(edizione: 4).conIlMeteo(seme: 9).regole?.semeDelMeteo)
    }

    /// Il caricatore rifiuta i valori che presenterebbero come possibilità una certezza, o che non coprono una
    /// stagione o una strada (01 §12.3; 05 §7.8).
    func test_i_valori_del_meteo_incoerenti_sono_rifiutati() throws {
        let buono = try XCTUnwrap(valoriCampagna.meteo)
        XCTAssertTrue(buono.coerenti)
        let p = buono.pioggia
        func pioggia(_ bassa: Int64, _ alta: Int64, _ pesi: [String: Int]) -> ValoriMeteo {
            ValoriMeteo(previsioni: buono.previsioni, pioggia: .init(probabilitaConPossibilitaBassa: .init(millesimi: bassa),
                                                                     probabilitaConPossibilitaAlta: .init(millesimi: alta), pesoStradaArrivo: pesi))
        }
        XCTAssertFalse(pioggia(200, 1000, p.pesoStradaArrivo).coerenti, "una possibilità alta che è una certezza")
        XCTAssertFalse(pioggia(0, 700, p.pesoStradaArrivo).coerenti, "una possibilità bassa che non accade mai")
        XCTAssertFalse(pioggia(700, 200, p.pesoStradaArrivo).coerenti, "l'alta meno probabile della bassa")
        XCTAssertFalse(pioggia(200, 700, ["nessuna": 1]).coerenti, "una strada senza il suo peso")
        XCTAssertFalse(ValoriMeteo(previsioni: ["estate": buono.previsioni["estate"]!], pioggia: p).coerenti)
    }
}
