import XCTest
@testable import Segnali
import Motore
import Dati
import Contenuti

/// L'ANNUNCIO DI PRIMAVERA E LE NOTIZIE CHE LO SEGUONO (S33l; incarico 37).
///
/// Sentito in tutte le partite del tester dell'incarico 36: l'annuncio di primavera diceva le reclute reparto
/// per reparto, anche della stessa specie — «Lince … con 8 atomi di fanteria pesante, 6 atomi di fanteria
/// leggera, 6 atomi di fanteria leggera» —, con una frase intera per formazione che ripeteva dove entra; con
/// due formazioni erano 594 caratteri, e le notizie sull'avversario, che lo seguono, cominciavano 37,8
/// secondi dopo. E chi proseguiva mentre la voce diceva ancora le notizie della schermata precedente le
/// sentiva finire PRIMA dell'annuncio nuovo: l'ordine fra i due non era fisso.
///
/// Le regole che queste prove fanno rispettare:
/// 1. le reclute si dicono per TOTALI — una specie una volta sola —, nell'annuncio e nella frase intera;
/// 2. nell'annuncio stanno IN FILA e in forma breve, sotto un'intestazione detta una volta; la frase intera,
///    che dice anche in quale casella entrano, resta alla riga della patria e al registro;
/// 3. l'annuncio che apre un altro momento dell'anno SUPERA ciò che la coda tiene ancora, e le notizie lo
///    seguono: l'ordine è sempre l'annuncio, poi le sue notizie.
final class AnnuncioDiPrimaveraTest: XCTestCase {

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

    private typealias Leva = (effetto: EffettoMilitare, pronto: Stagione)
    private func leva(_ archetipo: IdentificatoreDati, _ atomi: Int, _ pronto: Stagione) -> Leva {
        (.reclutaReparto(archetipo: archetipo, atomi: atomi), pronto)
    }

    /// Le reclute che il Motore fa entrare nelle forze con cui il regno comincia, date le leve di un inverno:
    /// sono i fatti veri, coi nomi che il regno assegna. Con `nomi` vuoti la lista dei nomi è esaurita, e le
    /// reclute confluiscono nell'ultima formazione armata.
    private func ingressi(_ leve: [Leva], nomiEsauriti: Bool = false) throws -> [IngressoNelleForze] {
        let forze = try ForzeDelRegno.iniziali(valoriRegno.forzeIniziali, nomi: valoriRegno.nomiDelleUnita)
        return forze.dopoLaPrimavera(reclute: leve, miglioramenti: [], mantenuti: [], anno: 1,
                                     nomi: nomiEsauriti ? [] : valoriRegno.nomiDelleUnita).ingressi
    }

    /// Le leve di una formazione pronta nella stagione data: una di fanteria pesante e DUE di fanteria leggera.
    private func leveDiLince(_ pronto: Stagione) -> [Leva] {
        [leva("fanteria_pesante", 8, pronto), leva("fanteria_leggera", 6, pronto), leva("fanteria_leggera", 6, pronto)]
    }

    /// Le reclute dell'inverno come il tester dell'incarico 36 le ha sentite: due formazioni, la prima — Lince,
    /// pronta in primavera — con due leve della stessa specie, la seconda — Aquila, pronta in estate — con due
    /// leve di cavalleria.
    private func lince() throws -> IngressoNelleForze { try XCTUnwrap(ingressi(leveDiLince(.primavera)).first) }
    private func linceEAquila() throws -> [IngressoNelleForze] {
        try ingressi(leveDiLince(.primavera) + [leva("cavalleria_manovrata", 6, .estate), leva("cavalleria_manovrata", 6, .estate)])
    }
    private func primavera(_ ingressi: [IngressoNelleForze]) -> EventoRegno {
        .primaveraCominciata(anno: 2, perduto: .vuote, ingressi: ingressi, migliorati: [], miglioramentiPerduti: [])
    }
    private let notizie = EventoRegno.notizieArrivate(arrivo: Notizia.arrivoDiPrimavera, notizie: [
        Notizia(fronte: "guado", arrivo: 5, punti: 4, livello: 3, misura: IntervalloDiNotizia(minimo: 24, massimo: 32),
                unita: IntervalloDiNotizia(minimo: 1, massimo: 3))])

    // MARK: - 1 e 2. Che cosa dice l'annuncio

    func test_S33l_l_annuncio_di_primavera_dice_le_reclute_in_fila_per_totali_e_in_forma_breve() throws {
        let reclute = try linceEAquila()
        XCTAssertEqual(reclute.map(\.unita), ["lince", "aquila"], "i nomi che il regno assegna alle due formazioni")
        XCTAssertEqual(reclute[0].composizione.map(\.atomi), [8, 6, 6], "le leve restano reparti distinti nelle forze")
        let annuncio = try XCTUnwrap(traduttore.annuncio(per: primavera(reclute), fase: .arcaica)).testo
        XCTAssertEqual(annuncio,
                       "Comincia la primavera dell'anno 2. Reclute dell'inverno. "
                       + "Lince, 8 atomi di fanteria pesante, 12 atomi di fanteria leggera: al fronte in primavera. "
                       + "Aquila, 12 atomi di cavalleria manovrata: al fronte in estate.")
        // L'annuncio di prima, com'era fino alla build 36 per le stesse reclute: una frase intera per formazione,
        // coi reparti uno per uno. È il testo che il tester dell'incarico 36 ha sentito, qui senza il riporto.
        let diPrima = "Comincia la primavera dell'anno 2. Lince nasce dalle reclute dell'inverno, con 8 atomi di fanteria pesante, "
            + "6 atomi di fanteria leggera, 6 atomi di fanteria leggera, ed entra sul fronte in primavera, al quartier generale o "
            + "nella casella libera più vicina. Aquila nasce dalle reclute dell'inverno, con 6 atomi di cavalleria manovrata, "
            + "6 atomi di cavalleria manovrata, e raggiunge il fronte in estate, a campagna aperta, al quartier generale o nella "
            + "casella libera più vicina."
        XCTAssertEqual(diPrima.count, 474)
        XCTAssertEqual(annuncio.count, 209)
        XCTAssertLessThan(annuncio.count * 2, diPrima.count, "l'annuncio è meno della metà di quello di prima")
    }

    /// Il cancello: per ogni forma delle reclute — pronte in primavera, in estate, in autunno, con l'inverno,
    /// confluite — l'annuncio non ripete una specie, non porta la coda lunga della frase intera, e dice
    /// l'intestazione una volta sola.
    func test_S33l_nessuna_specie_e_detta_due_volte_e_la_frase_intera_non_sta_nell_annuncio() throws {
        for arrivo in Stagione.allCases {
            for confluite in [false, true] {
                let ingresso = try XCTUnwrap(ingressi(leveDiLince(arrivo), nomiEsauriti: confluite).first)
                XCTAssertEqual(ingresso.confluite, confluite)
                XCTAssertEqual(ingresso.arrivo, confluite ? .primavera : arrivo)
                let annuncio = try XCTUnwrap(traduttore.annuncio(per: primavera([ingresso, ingresso]), fase: .arcaica)).testo
                XCTAssertFalse(annuncio.contains(Testi.segnaposto), "chiave irrisolta: «\(annuncio)»")
                XCTAssertFalse(annuncio.contains("%"), "segnaposto non riempito: «\(annuncio)»")
                XCTAssertEqual(annuncio.components(separatedBy: "Reclute dell'inverno.").count, 2,
                               "l'intestazione si dice una volta: «\(annuncio)»")
                XCTAssertEqual(annuncio.components(separatedBy: "12 atomi di fanteria leggera").count, 3,
                               "le due leve di fanteria leggera sono un totale solo, per ciascuna formazione: «\(annuncio)»")
                XCTAssertFalse(annuncio.contains("6 atomi di fanteria leggera"), "una specie detta reparto per reparto: «\(annuncio)»")
                XCTAssertFalse(annuncio.contains("casella libera più vicina"),
                               "dove entrano lo dicono la riga della patria e il registro, non l'annuncio: «\(annuncio)»")
                XCTAssertFalse(annuncio.contains("nasce dalle reclute") || annuncio.contains("nascono dalle reclute"),
                               "la frase intera non sta nell'annuncio: «\(annuncio)»")
            }
        }
    }

    func test_S33l_ogni_forma_in_fila_dice_dove_e_quando_le_reclute_arrivano() throws {
        func inFila(_ arrivo: Stagione, nomiEsauriti: Bool = false) throws -> String {
            traduttore.ingressoInFila(try XCTUnwrap(ingressi(leveDiLince(arrivo), nomiEsauriti: nomiEsauriti).first))
        }
        XCTAssertEqual(try inFila(.primavera), "Lince, 8 atomi di fanteria pesante, 12 atomi di fanteria leggera: al fronte in primavera")
        XCTAssertEqual(try inFila(.estate), "Lince, 8 atomi di fanteria pesante, 12 atomi di fanteria leggera: al fronte in estate")
        XCTAssertEqual(try inFila(.autunno), "Lince, 8 atomi di fanteria pesante, 12 atomi di fanteria leggera: al fronte in autunno")
        XCTAssertEqual(try inFila(.inverno), "Lince, 8 atomi di fanteria pesante, 12 atomi di fanteria leggera: in patria con l'inverno")
        // A nomi esauriti le reclute si uniscono all'ultima formazione armata, che qui è Falco.
        XCTAssertEqual(try inFila(.primavera, nomiEsauriti: true),
                       "Falco riceve 8 atomi di fanteria pesante, 12 atomi di fanteria leggera")
    }

    /// La frase intera — quella della riga del registro della patria — resta, e dice anch'essa i totali: ciò che
    /// la formazione ha lo si sente uguale nell'annuncio, nel registro e, sul fronte, sulla mappa (01 §4.9).
    func test_S33l_la_frase_intera_resta_al_registro_e_dice_i_totali() throws {
        let reclute = try linceEAquila()
        XCTAssertEqual(traduttore.ingresso(reclute[0]),
                       "Lince nasce dalle reclute dell'inverno, con 8 atomi di fanteria pesante, 12 atomi di fanteria leggera, "
                       + "ed entra sul fronte in primavera, al quartier generale o nella casella libera più vicina")
        XCTAssertEqual(traduttore.voceDiRegistro(VoceRegistroPatria(numero: 0, anno: 2, stagione: .primavera,
                                                                    fatto: .recluteEntrate(reclute[1])), fase: .arcaica).testo,
                       "Anno 2, primavera: Aquila nasce dalle reclute dell'inverno, con 12 atomi di cavalleria manovrata, "
                       + "e raggiunge il fronte in estate, a campagna aperta, al quartier generale o nella casella libera più vicina")
        // Un reparto migliorato e uno no sono due cose diverse da dire, e restano distinti.
        XCTAssertEqual(traduttore.composizionePerTotali([
            Reparto(archetipo: "fanteria_leggera", atomi: 6), Reparto(archetipo: "fanteria_pesante", atomi: 8),
            Reparto(archetipo: "fanteria_leggera", atomi: 6, miglioramento: "addestramento_mirato"),
            Reparto(archetipo: "fanteria_leggera", atomi: 3)]),
            "9 atomi di fanteria leggera, 8 atomi di fanteria pesante, 6 atomi di fanteria leggera con addestramento mirato")
    }

    // MARK: - 3. L'ordine fra l'annuncio e le notizie

    func test_S33l_l_annuncio_che_apre_un_altro_momento_dell_anno_supera_cio_che_attende_e_le_notizie_lo_seguono() throws {
        let lince = try self.lince()
        let inverno = EventoRegno.invernoCominciato(anno: 1, entrata: Riserve(["denaro": 200]), mantenimento: .vuote, sciolti: [])
        for azione in [[inverno, notizie], [.stazioneAperta(stazione: 2), notizie], [primavera([lince]), notizie]] {
            let annunci = traduttore.annunci(per: azione, fase: .arcaica)
            XCTAssertEqual(annunci.map { $0?.supera }, [true, false],
                           "il primo annuncio supera ciò che attende, le notizie lo seguono in coda: \(azione[0])")
            XCTAssertEqual(annunci.map { $0?.testo }, azione.map { traduttore.annuncio(per: $0, fase: .arcaica) },
                           "i testi sono quelli dei fatti, nello stesso ordine")
        }
        // Un ordine dato dentro la stessa schermata non supera nulla: è un fatto che si accoda.
        let ordine = EventoRegno.lavoroOrdinato(voce: "leva_fanteria_leggera", costo: .vuote, pronto: .primavera, bersaglio: nil)
        XCTAssertEqual(traduttore.annunci(per: [ordine], fase: .arcaica).map { $0?.supera }, [false])
        XCTAssertEqual(traduttore.annunci(per: [.unitaDestinata(unita: "lupo", alFronte: false)], fase: .arcaica).map { $0?.supera }, [false])
        // La conclusione della campagna non ha annuncio suo nel regno (ha la propria schermata): nulla, e nulla da superare.
        XCTAssertTrue(TraduttoreEventiRegno.supera(primavera([])) && TraduttoreEventiRegno.supera(inverno)
                      && TraduttoreEventiRegno.supera(.stazioneAperta(stazione: 3)))
        XCTAssertFalse(TraduttoreEventiRegno.supera(notizie) || TraduttoreEventiRegno.supera(ordine)
                       || TraduttoreEventiRegno.supera(.campagnaAperta(fronte: "guado")))
    }

    /// La stessa regola vista sulla coda, com'è nel gioco: chi prosegue alla primavera mentre la voce dice
    /// ancora le notizie della quarta schermata sente subito l'annuncio di primavera, e dopo di esso le
    /// notizie di primavera; quelle di prima non tornano. Fino alla build 36 uscivano nell'ordine d'arrivo:
    /// prima il resto della quarta schermata, poi la primavera.
    func test_S33l_chi_prosegue_mentre_la_voce_parla_sente_l_annuncio_nuovo_e_poi_le_sue_notizie() throws {
        var coda = CodaAnnunci<String>()
        func consegna(_ azione: [EventoRegno]) -> [String] {
            var usciti: [String] = []
            for annuncio in traduttore.annunci(per: azione, fase: .arcaica) {
                guard let annuncio else { continue }
                if let subito = coda.accoda(annuncio.testo.testo, testo: annuncio.testo.testo, interrompente: annuncio.supera) {
                    usciti.append(subito)
                }
            }
            return usciti
        }
        let lince = try self.lince()
        let quarta = consegna([.stazioneAperta(stazione: 4), notizie])
        XCTAssertEqual(quarta, ["Inverno, schermata 4 di 4"])
        let notizieDellaQuarta = try XCTUnwrap(coda.concluso(testo: "Inverno, schermata 4 di 4"))
        XCTAssertTrue(notizieDellaQuarta.hasPrefix("Notizie sull'avversario"), "la voce sta dicendo le notizie della quarta schermata")
        // Chi gioca prosegue adesso, senza aspettare che la voce finisca.
        let subito = consegna([primavera([lince]), notizie])
        XCTAssertEqual(subito.count, 1)
        XCTAssertTrue(subito[0].hasPrefix("Comincia la primavera dell'anno 2."), "l'annuncio di primavera esce subito: \(subito)")
        XCTAssertEqual(coda.inAttesa.map(\.testo).count, 1, "in coda restano le sole notizie di primavera")
        // La conclusione tardiva delle notizie interrotte non fa avanzare la coda (incarico 30).
        XCTAssertNil(coda.concluso(testo: notizieDellaQuarta))
        let poi = try XCTUnwrap(coda.concluso(testo: subito[0]))
        XCTAssertTrue(poi.hasPrefix("Notizie sull'avversario"), "le notizie di primavera seguono l'annuncio di primavera")
        XCTAssertNil(coda.concluso(testo: poi), "e nient'altro: le notizie della quarta schermata non tornano")
    }
}
