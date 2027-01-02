import XCTest
@testable import Segnali
import Motore
import Dati
import Contenuti

/// CIÒ CHE SI SENTE DALLA BUILD 43 (incarico 43): il regno lontano, l'attacco alla patria, la partita compiuta, parola per parola.
final class CioCheSiSenteDallaBuild43Test: XCTestCase {

    private var testi: Testi!
    private var valoriRegno: ValoriRegno!
    private var traduttore: TraduttoreEventiRegno!

    override func setUpWithError() throws {
        testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
        traduttore = TraduttoreEventiRegno(testi: testi)
    }

    private func detto(_ evento: EventoRegno) -> String? { traduttore.annuncio(per: evento, fase: .antica)?.testo }
    private func registro(_ fatto: FattoDiPatria) -> String {
        traduttore.voceDiRegistro(VoceRegistroPatria(numero: 0, anno: 9, stagione: .inverno, fatto: fatto), fase: .antica).testo
    }

    /// Nella fase antica mancava «mancano monete di elettro», e VoiceOver leggeva il segno della chiave irrisolta: l'ha trovato
    /// il tester (partita B). La chiave si compone con la fase, e il collaudo delle chiavi letterali non la vede.
    func test_in_ogni_fase_ogni_risorsa_ha_il_suo_nome_e_la_sua_mancanza() {
        for fase in Fase.allCases {
            for risorsa in Risorsa.allCases {
                XCTAssertFalse(traduttore.impedimento([risorsa], fase: fase).contains(Testi.segnaposto), "\(fase) \(risorsa)")
                XCTAssertFalse(traduttore.termine(risorsa, fase: fase).contains(Testi.segnaposto), "\(fase) \(risorsa)")
            }
            XCTAssertTrue(testi.esiste("fase." + fase.rawValue, tavola: "Vocabolario"), fase.rawValue)
        }
        XCTAssertEqual(traduttore.impedimento([.denaro], fase: .antica), "Non si può ordinare: mancano monete di elettro.")
    }

    func test_del_regno_lontano_si_sa_un_poco_per_volta() {
        XCTAssertEqual(detto(.regnoLontano(regno: "vereth", noto: .nome, ambito: nil)),
                       "Più lontano, oltre il regno con cui confini, c'è il regno di Vereth: per ora se ne sa soltanto il nome.")
        XCTAssertEqual(detto(.regnoLontano(regno: "vereth", noto: .voci, ambito: .montatureEMacchine)),
                       "Arrivano voci dal regno di Vereth: si dice che la sua forza stia nelle macchine da tiro, che colpiscono più lontano di tutti e dalle quali le mura non riparano.")
        XCTAssertEqual(detto(.regnoLontano(regno: "vereth", noto: .certa, ambito: .logisticaEVie)),
                       "La forza del regno di Vereth sta nel carico, che dà ai suoi eserciti viveri per molti giorni in più.")
        XCTAssertEqual(registro(.regnoLontano(regno: "vereth", noto: .voci, ambito: .economiaMilitare)),
                       "Anno 9, inverno: si dice che la forza del regno di Vereth stia nel numero, perché mantiene più uomini degli altri con le stesse monete")
        for ambito in AmbitoDiAvanzamento.allCases {
            XCTAssertTrue(testi.esiste("specialita." + ambito.rawValue, tavola: "Annunci"), ambito.rawValue)
        }
    }

    func test_l_avversario_marcia_sulla_patria() throws {
        XCTAssertEqual(detto(.fronteApertoDallAvversario(territorio: "patria", giornateDiViaggio: 5, diChiSiChiama: 1)),
                       "L'avversario marcia sulla tua patria: vi arriva fra 5 giornate. Il fronte della patria è aperto: chi chiami a difenderla è già a casa, e arriva al quartier generale fra 1 giornata. Se cade, perdi il territorio che hai preso per ultimo, se ne hai.")
        XCTAssertEqual(registro(.fronteApertoDallAvversario(territorio: "patria")), "Anno 9, inverno: l'avversario marcia sulla patria")
        func sorte(_ modo: ConclusioneCampagna.Modo, _ vince: Parte?) throws -> String {
            let esito = EsitoCampagna(fronte: "patria", anno: 3, modo: modo, vincitore: vince, giornate: 20, battaglieVinte: 1, battagliePerse: 1, superstiti: .vuote)
            let fronte = FronteDellAnno(territorio: "patria", attaccante: .avversario, giornoDiApertura: 1, esito: esito)
            return traduttore.sorte(try XCTUnwrap(TraduttoreEventiRegno.SorteDelTerritorio(fronte)), di: "patria")
        }
        XCTAssertEqual(try sorte(.richiamo, .giocatore), "La patria è salva")
        XCTAssertEqual(try sorte(.inverno, nil), "La patria è salva")
        XCTAssertEqual(try sorte(.presa, .avversario),
                       "La patria è caduta: con l'inverno passa all'avversario il territorio che avevi preso per ultimo, se ne hai. La rendita della patria resta tua")
        for chiave in ["fronte.patria", "territorio.patria", "mappa.fronte_patria"] { XCTAssertTrue(testi.esiste(chiave, tavola: "Annunci"), chiave) }
        let richiamo = TraduttoreEventiCampagna(testi: testi, parte: .giocatore).impedimento(.inPatria)
        XCTAssertEqual(testi.frase("campagna.richiamo_impedito", richiamo.testo).testo,
                       "L'esercito non si può richiamare: è già in patria, e questo fronte va difeso")
    }

    /// La partita compiuta la dice il suo riquadro, e non un annuncio; il registro la conserva.
    func test_la_partita_compiuta() {
        XCTAssertNil(detto(.partitaCompiuta(anno: 20, regni: 3)))
        XCTAssertEqual(traduttore.riquadroDellaPartita(anno: 20, regni: 3),
                       ["Anno 20: è caduta la capitale dell'ultimo regno che ti stava contro.",
                        "Hai vinto 3 regni, e i loro territori sono tuoi.",
                        "Il tuo regno continua: puoi restare a governarlo, oppure cominciarne un altro."])
        XCTAssertEqual(registro(.partitaCompiuta), "Anno 9, inverno: caduta l'ultima capitale, la partita è compiuta")
        for chiave in ["partita.riquadro.titolo", "partita.riquadro.congedo"] { XCTAssertTrue(testi.esiste(chiave, tavola: "Annunci"), chiave) }
    }
}
