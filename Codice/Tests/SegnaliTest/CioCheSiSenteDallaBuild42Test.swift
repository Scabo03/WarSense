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

    func test_il_campo_dalla_casella() throws {
        XCTAssertEqual(testi.frase("battaglia.campo.terreno_rotto").testo, "Si combatte nel bosco: schierarsi e muoversi costa di più, per tutti")
        XCTAssertEqual(testi.frase("battaglia.campo.guado").testo, "Si combatte nell'acqua: schierarsi e muoversi costa molto di più, per tutti")
        XCTAssertFalse(testi.esiste("battaglia.campo.campo_aperto", tavola: "Annunci"), "la condizione ordinaria non si dice")
        for campo in try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica).caratteristiche.keys {
            XCTAssertTrue(testi.esiste("caratteristica." + campo, tavola: "Vocabolario"), campo)
        }
    }

    /// Le frasi dell'assedio, di chi attacca e di chi difende (01 §5.14.3, §8 bis).
    func test_la_fortezza_e_il_suo_assedio() {
        let rocca = Cella(riga: 5, colonna: 5)
        func fatto(_ parte: Parte, _ che: FattoDellaFortezza.Che) -> String? { detta(.fortezza(.init(casella: rocca, parte: parte, che: che))) }
        XCTAssertEqual(fatto(.avversario, .bloccata), "Blocchi la fortezza avversaria in riga 5, casella 5: chi le sta attorno non riceve più rifornimenti, e se resti la guarnigione finirà per uscire")
        XCTAssertEqual(fatto(.avversario, .sortitaImminente), "Sortita imminente: alla prossima chiusura la guarnigione della fortezza avversaria esce contro chi la blocca")
        XCTAssertEqual(fatto(.avversario, .sortita(contro: Cella(riga: 6, colonna: 5))), "La guarnigione della fortezza avversaria è uscita contro di te, in riga 6, casella 5: combatte fuori dalle mura")
        XCTAssertEqual(fatto(.avversario, .occupata(mancano: 1)), "Sei dentro la fortezza avversaria, in riga 5, casella 5: se la tieni sarà presa fra 1 giornata")
        XCTAssertEqual(fatto(.avversario, .presa), "La fortezza avversaria in riga 5, casella 5 è presa, e fino all'inverno non serve più a nessuno: resta il quartier generale")
        XCTAssertEqual(fatto(.giocatore, .bloccata), "L'avversario blocca la tua fortezza in riga 5, casella 5: chi le sta attorno non riceve più rifornimenti")
        XCTAssertEqual(fatto(.giocatore, .occupata(mancano: 1)), "L'avversario è dentro la tua fortezza, in riga 5, casella 5: se non lo scacci sarà presa fra 1 giornata")
        XCTAssertEqual(fatto(.giocatore, .presa), "La tua fortezza in riga 5, casella 5 è caduta, e fino all'inverno non serve più a nessuno: ti resta il quartier generale")
        // Ogni fatto ha la sua frase nei tre livelli, e la sua voce di registro se vi entra.
        let traduttore = TraduttoreEventiCampagna(testi: testi, parte: .giocatore)
        for uno in FattoDellaFortezza.casiDiRiferimento {
            for livello in Verbosita.allCases {
                let frase = traduttore.annuncio(per: .fortezza(uno), verbosita: livello)?.testo ?? ""
                XCTAssertFalse(frase.isEmpty || frase.contains("campagna.") || frase.contains("%"), "\(uno): \(frase)")
            }
            guard uno.entraNelRegistro else { continue }
            let voce = traduttore.voceDiRegistro(VoceRegistro(numero: 0, giorno: 4, fatto: .fortezza(uno))).testo
            XCTAssertTrue(voce.hasPrefix("Giorno 4: ") && voce.contains("riga 5, casella 5") == (uno.casella == rocca), voce)
        }
    }

    /// Ciò che la patria dice della fortezza: la voce dell'inverno coi suoi tre casi, l'ordine, il compimento delle due parti.
    func test_la_fortezza_in_patria() throws {
        let traduttore = TraduttoreEventiRegno(testi: testi), voce = try XCTUnwrap(valoriRegno.voce("fortezza"))
        let costo = Riserve(["denaro": 30, "materiale": 30])
        func etichetta(_ territori: Int, _ inTempo: Bool, _ materiale: Int = 40) -> String {
            traduttore.etichetta(dellOpera: voce, territori: territori, inTempo: inTempo, costo: costo,
                                 riserve: Riserve(["denaro": 200, "materiale": materiale]), fase: .arcaica, verbosita: .sintetico)
        }
        XCTAssertEqual(etichetta(2, true), "Fortezza. Si sceglie il territorio. Costa: monete di bronzo 30 su 200, materiale da costruzione 30 su 40.")
        XCTAssertEqual(etichetta(0, true), "Fortezza. Non hai territori da fortificare: se ne prendono combattendo. Costa: monete di bronzo 30 su 200, materiale da costruzione 30 su 40.")
        XCTAssertEqual(etichetta(1, false), "Fortezza. Non si può ordinare: chiede tutto l'inverno, e si ordina nella prima schermata. Costa: monete di bronzo 30 su 200, materiale da costruzione 30 su 40.")
        XCTAssertTrue(etichetta(1, true, 20).contains("Non si può ordinare: manca"))
        XCTAssertEqual(traduttore.annuncio(per: .lavoroOrdinato(voce: "fortezza", costo: costo, pronto: .primavera, bersaglio: .territorio("guado")),
                                           fase: .arcaica, forze: .vuote)?.testo, "Fortezza ordinata per il territorio del guado: pronta in primavera.")
        XCTAssertEqual(traduttore.annuncio(per: .operaCompiuta(opera: .fortezza, territorio: "istmo", dellAvversario: false), fase: .arcaica, forze: nil)?.testo,
                       "La fortezza nel territorio dell'istmo è compiuta")
        XCTAssertEqual(traduttore.annuncio(per: .operaCompiuta(opera: .fortezza, territorio: "capitale", dellAvversario: true), fase: .arcaica, forze: nil)?.testo,
                       "Il regno avversario ha costruito una fortezza nel territorio della capitale")
    }

    /// La fase antica (01 §2.6.3, §2.8.2.4): il riquadro, la riga del registro, e ciò che ciascuna acquisizione cambia.
    func test_la_fase_antica() throws {
        let acquisizioni = try XCTUnwrap(valoriRegno.acquisizioni).elenco
        let traduttore = TraduttoreEventiRegno(testi: testi, acquisizioni: acquisizioni)
        XCTAssertNil(traduttore.annuncio(per: .faseCominciata(fase: .antica), fase: .antica), "la dice il riquadro")
        XCTAssertEqual(traduttore.voceDiRegistro(VoceRegistroPatria(numero: 0, anno: 6, stagione: .primavera, fatto: .faseCominciata(fase: .antica)),
                                                 fase: .antica).testo, "Anno 6, primavera: comincia la fase antica")
        XCTAssertEqual(traduttore.riquadro(dellaFase: .antica).count, 4)
        XCTAssertTrue(testi.esiste("fase.riquadro.titolo.antica", tavola: "Annunci"))
        let attese: [IdentificatoreDati: String] = [
            "fionda_di_piombo": "D'inverno puoi ordinare leve di tiratori, che colpiscono da lontano finché hanno munizioni",
            "macchina_da_tiro": "D'inverno puoi ordinare leve di macchine da tiro: lente, colpiscono più lontano dei tiratori, e le mura di una fortezza non riparano dai loro colpi",
            "segnali_codificati": "Le notizie d'inverno sul regno avversario arrivano più precise",
            "macinatura_in_marcia": "Chi lascia i propri rifornimenti porta 2 giorni di viveri in più",
            "moneta_coniata": "Delle monete che non spendi resta a primavera fino al 50 per cento dell'entrata dell'anno",
        ]
        XCTAssertEqual(Set(acquisizioni.filter { $0.fase == .antica }.map(\.identificatore)), Set(attese.keys))
        for (quale, frase) in attese { XCTAssertEqual(traduttore.cheCosaCambia(quale), frase, quale) }
        for risorsa in Risorsa.allCases {
            XCTAssertTrue(testi.esiste(TraduttoreEventiRegno.chiave(di: risorsa, fase: .antica), tavola: "Vocabolario"), risorsa.rawValue)
        }
    }

    /// Il secondo regno (01 §14.6.1): chi confina, le frasi del registro, i nomi dei suoi territori e dei suoi ufficiali.
    func test_il_secondo_regno() throws {
        let traduttore = TraduttoreEventiRegno(testi: testi)
        XCTAssertEqual(traduttore.annuncio(per: .regnoConfinante(regno: "moldar"), fase: .arcaica)?.testo,
                       "Ora confini col regno di Moldar: ha i suoi territori e i suoi ufficiali, e il suo governo attacca anche ciò che non è mai stato suo.")
        XCTAssertEqual(traduttore.voceDiRegistro(VoceRegistroPatria(numero: 0, anno: 8, stagione: .inverno, fatto: .regnoConfinante(regno: "moldar")),
                                                 fase: .arcaica).testo, "Anno 8, inverno: ora confini col regno di Moldar")
        for regno in valoriRegno.altriRegni {
            XCTAssertTrue(testi.esiste("regno_nemico." + regno.identificatore, tavola: "Annunci"))
            for fronte in regno.fronti {
                for chiave in ["fronte.", "territorio."] { XCTAssertTrue(testi.esiste(chiave + fronte.identificatore, tavola: "Annunci"), chiave + fronte.identificatore) }
                XCTAssertTrue(testi.esiste("mappa." + fronte.mappa, tavola: "Annunci"), fronte.mappa)
            }
            for ufficiale in regno.avversari.ufficiali.map(\.ufficiale) + [regno.avversari.ufficialeDellaRiserva].compactMap({ $0 }) {
                XCTAssertTrue(testi.esiste(UfficialeDelFronte.chiaveDelNome(ufficiale), tavola: "Vocabolario"), ufficiale)
            }
        }
    }
}
