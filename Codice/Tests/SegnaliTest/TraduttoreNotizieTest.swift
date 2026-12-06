import XCTest
import Segnali
import Motore
import Dati
import Contenuti

/// LE FRASI DELLE NOTIZIE D'INVERNO (01 §5.9.1.6, §5.9.1.7; decisione del titolare del 4 dicembre 2026; 02
/// §6.5.8; incarico 33): ciò che il giocatore sente quando arrivano, ciò che la riga della patria mostra,
/// ciò che il registro conserva. I testi attesi sono scritti per esteso.
final class TraduttoreNotizieTest: XCTestCase {

    var testi: Testi!
    var traduttore: TraduttoreEventiRegno!
    var valoriRegno: ValoriRegno!

    override func setUpWithError() throws {
        testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        traduttore = TraduttoreEventiRegno(testi: testi)
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                 archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                 assetti: valori.assetti)
    }

    private func notizia(_ fronte: IdentificatoreDati, livello: Int, _ minimo: Int, _ massimo: Int,
                         unita: (Int, Int)? = nil, arrivo: Int = 1) -> Notizia {
        Notizia(fronte: fronte, arrivo: arrivo, punti: 0, livello: livello,
                misura: IntervalloDiNotizia(minimo: minimo, massimo: massimo),
                unita: unita.map { IntervalloDiNotizia(minimo: $0.0, massimo: $0.1) })
    }

    func test_02_6_5_8_la_notizia_e_una_frase_intera_col_fronte_il_livello_e_gli_intervalli() {
        XCTAssertEqual(traduttore.notizia(notizia("guado", livello: 1, 16, 32)).testo,
                       "Sul fronte del guado, per voci corse: l'avversario ha fra 16 e 32 atomi in armi, comprese le leve per la primavera")
        XCTAssertEqual(traduttore.notizia(notizia("istmo", livello: 2, 36, 48)).testo,
                       "Sul fronte dell'istmo, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera")
        XCTAssertEqual(traduttore.notizia(notizia("pianura_lunga", livello: 3, 24, 32, unita: (1, 3))).testo,
                       "Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3")
        XCTAssertEqual(traduttore.notizia(notizia("guado", livello: 4, 36, 42, unita: (1, 2))).testo,
                       "Sul fronte del guado, per notizie precise: l'avversario ha fra 36 e 42 atomi in armi, comprese le leve per la primavera; le formazioni armate sono 1 o 2")
        XCTAssertEqual(traduttore.notizia(notizia("guado", livello: 5, 40, 44, unita: (3, 4))).testo,
                       "Sul fronte del guado, per notizie molto precise: l'avversario ha fra 40 e 44 atomi in armi, comprese le leve per la primavera; le formazioni armate sono 3 o 4")
    }

    /// Nessuna frase dice un numero solo, e nessuna dice «certo»: una notizia non raggiunge mai la
    /// certezza piena (01 §5.9.1.7).
    func test_01_5_9_1_7_nessuna_frase_dichiara_certezza() {
        for livello in 1...valoriRegno.notizie.livelli.count {
            let frase = traduttore.notizia(notizia("guado", livello: livello, 40, 44, unita: (1, 2))).testo
            XCTAssertTrue(frase.contains("fra 40 e 44"), frase)
            // «Incerte» sì, «certe» no: nessuna parola della frase comincia per «cert».
            XCTAssertFalse(frase.lowercased().split(separator: " ").contains { $0.hasPrefix("cert") }, frase)
        }
    }

    /// Ogni livello di precisione dei dati ha la propria voce: chi aggiunge un livello a `regno.json`
    /// senza la sua frase trova qui il rifiuto, non una chiave letta ad alta voce.
    func test_00_14_1_ogni_livello_dei_dati_ha_la_propria_frase() {
        XCTAssertEqual(valoriRegno.notizie.livelli.count, 5)
        var viste = Set<String>()
        for livello in 1...valoriRegno.notizie.livelli.count {
            XCTAssertTrue(testi.esiste("notizia.livello.\(livello)", tavola: "Annunci"), "manca la voce del livello \(livello)")
            for fronte in valoriRegno.fronti.map(\.identificatore) {
                for unita in [nil, (1, 2), (1, 3)] as [(Int, Int)?] {
                    let frase = traduttore.notizia(notizia(fronte, livello: livello, 16, 32, unita: unita)).testo
                    XCTAssertFalse(frase.isEmpty || frase.contains(Testi.segnaposto) || frase.contains("%"), frase)
                }
            }
            viste.insert(testi.frase("notizia.livello.\(livello)").testo)
        }
        XCTAssertEqual(viste.count, valoriRegno.notizie.livelli.count, "ogni livello si dice con parole sue")
    }

    private let conLeFormazioniPrima = Notizia(fronte: "guado", arrivo: 5, punti: 9, livello: 3,
                                                misura: IntervalloDiNotizia(minimo: 24, massimo: 32),
                                                unita: IntervalloDiNotizia(minimo: 1, massimo: 3))

    func test_02_6_5_8_l_arrivo_delle_notizie_si_annuncia_con_un_intestazione_e_una_frase_per_fronte() {
        let evento = EventoRegno.notizieArrivate(arrivo: 1, notizie: [
            notizia("guado", livello: 1, 16, 32), notizia("istmo", livello: 1, 32, 48),
            notizia("pianura_lunga", livello: 1, 16, 32)])
        // Nell'annuncio ciò che ogni frase ripeteva — chi ha, che cosa conta, comprese le leve — si dice una volta,
        // nell'intestazione, e per ciascun fronte restano il livello e gli intervalli (incarico 34, terza parte: misurato,
        // l'annuncio di tre fronti durava venticinque secondi a voce normale). Le righe della patria e il registro restano
        // frasi intere, che si reggono da sé.
        XCTAssertEqual(traduttore.annuncio(per: evento, fase: .arcaica)?.testo,
                       "Notizie sull'avversario: atomi in armi, comprese le leve per la primavera. Sul fronte del guado, per voci corse: fra 16 e 32. Sul fronte dell'istmo, per voci corse: fra 32 e 48. Sul fronte della pianura lunga, per voci corse: fra 16 e 32.")
        let conLeFormazioni = EventoRegno.notizieArrivate(arrivo: 5, notizie: [
            Notizia(fronte: "guado", arrivo: 5, punti: 9, livello: 3, misura: IntervalloDiNotizia(minimo: 24, massimo: 32),
                    unita: IntervalloDiNotizia(minimo: 1, massimo: 3)),
            Notizia(fronte: "istmo", arrivo: 5, punti: 9, livello: 4, misura: IntervalloDiNotizia(minimo: 24, massimo: 30),
                    unita: IntervalloDiNotizia(minimo: 1, massimo: 2))])
        XCTAssertEqual(traduttore.annuncio(per: conLeFormazioni, fase: .arcaica)?.testo,
                       "Notizie sull'avversario: atomi in armi, comprese le leve per la primavera. Sul fronte del guado, per notizie attendibili: fra 24 e 32; le formazioni armate sono fra 1 e 3. Sul fronte dell'istmo, per notizie precise: fra 24 e 30; le formazioni armate sono 1 o 2.")
        XCTAssertEqual(traduttore.notizia(conLeFormazioniPrima).testo,
                       "Sul fronte del guado, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3",
                       "la riga della patria resta una frase intera")
        XCTAssertNil(traduttore.annuncio(per: .notizieArrivate(arrivo: 1, notizie: []), fase: .arcaica))
        XCTAssertNil(traduttore.significato(per: evento), "a parole: il tetto dei significati è chiuso (02 §11.5)")
        XCTAssertFalse(TraduttoreEventiRegno.cambiaSchermata(evento), "le notizie non cambiano schermata: non rubano il fuoco")
    }

    func test_02_6_6_la_notizia_entra_nel_registro_della_patria_con_l_anno_e_la_stagione() {
        let voce = VoceRegistroPatria(numero: 3, anno: 2, stagione: .inverno,
                                      fatto: .notiziaArrivata(notizia("istmo", livello: 2, 36, 48)))
        XCTAssertEqual(traduttore.voceDiRegistro(voce, fase: .arcaica).testo,
                       "Anno 2, inverno: Sul fronte dell'istmo, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera")
    }

    func test_il_motivo_del_fronte_senza_avversario_ha_la_propria_frase() {
        XCTAssertEqual(testi.termine(MotivoNonValidoRegno.fronteSenzaAvversario.chiaveTesto).testo,
                       "su quel fronte l'avversario non ha forze in armi")
    }
}
