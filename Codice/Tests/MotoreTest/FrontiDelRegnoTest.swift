import XCTest
import Motore
import Dati
import Contenuti

/// I FRONTI DEL REGNO, rifatti sul regno vero (incarico 36; 01 §5.2.1.1, §5.6.9, §5.9.1.8.1; RDA-163;
/// S32a). Tre cose, ciascuna con il cancello che la rifiuta sbagliata: ogni fronte ha una mappa propria,
/// che nessuno scenario di prova usa; le mappe dei fronti sono equilibrate — nessuna delle due parti ha
/// dalla geografia un vantaggio che l'altra non ha —; all'apertura di una campagna la casella di ogni
/// formazione la dà una regola sola per le due parti, e sul quartier generale comincia la formazione
/// armata più numerosa.
final class FrontiDelRegnoTest: XCTestCase {

    var valori: ValoriDiGioco!
    var valoriCampagna: ValoriCampagna!
    var valoriRegno: ValoriRegno!
    var motore: MotoreRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriCampagna = try CaricatoreCampagna.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try carica(da: Contenuti.valoriDiFabbrica)
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    private func carica(da cartella: URL) throws -> ValoriRegno {
        try CaricatoreRegno.carica(da: cartella, archetipiNoti: Set(valori.archetipi.keys),
                                   miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti,
                                   mappeNote: Set(valoriCampagna.mappe.keys))
    }

    private func mappa(_ identificatore: IdentificatoreDati) throws -> MappaCampagna {
        let definizione = try XCTUnwrap(valoriCampagna.mappe[identificatore], identificatore)
        return MappaCampagna(definizione: definizione,
                             formato: try XCTUnwrap(valoriCampagna.formatiMappa[definizione.formato]))
    }

    // MARK: - Gli scenari del gioco e quelli delle prove stanno separati

    func test_incarico_36_ogni_fronte_ha_una_mappa_propria_che_nessuno_scenario_di_prova_usa() throws {
        let dati = try Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent("scenari-campagna.json"))
        let diProva = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        let mappeDiProva = Set(diProva.values.map(\.mappa))
        XCTAssertFalse(mappeDiProva.isEmpty)
        let mappeDeiFronti = valoriRegno.fronti.map(\.mappa)
        XCTAssertEqual(Set(mappeDeiFronti).count, mappeDeiFronti.count, "una mappa per fronte, e nessuna in comune")
        for fronte in valoriRegno.fronti {
            XCTAssertNotNil(valoriCampagna.mappe[fronte.mappa], "\(fronte.identificatore): la mappa esiste")
            XCTAssertFalse(mappeDiProva.contains(fronte.mappa),
                           "\(fronte.identificatore): la mappa di un fronte non è quella di una campagna di prova")
        }
        // Il regno del gioco nasce dai soli valori del regno: nessuno gli passa gli scenari di prova.
        let basi = MotoreRegno.basiDeiFronti(di: valoriRegno)
        XCTAssertEqual(Set(basi.keys), Set(valoriRegno.fronti.map(\.identificatore)))
        XCTAssertTrue(basi.values.allSatisfy { $0.gruppiGiocatore.isEmpty && $0.gruppiAvversario.isEmpty })
        XCTAssertEqual(try motore.statoIniziale().regnoAvversario?.regno.forze.formazioni.count,
                       valoriRegno.avversari.forzeIniziali.count,
                       "le forze con cui il regno avversario comincia sono quelle che i valori dichiarano")
    }

    // MARK: - Le mappe dei fronti sono equilibrate

    /// Le due simmetrie che scambiano i quartieri generali, che i dati tengono nell'ultima riga di ciascuna
    /// parte: la riflessione sulla linea di mezzo e il mezzo giro.
    private func immagini(_ griglia: GrigliaCampagna) -> [(nome: String, di: (Cella) -> Cella)] {
        [("riflessione", { Cella(riga: griglia.righe + 1 - $0.riga, colonna: $0.colonna) }),
         ("mezzo_giro", { Cella(riga: griglia.righe + 1 - $0.riga, colonna: griglia.colonne + 1 - $0.colonna) })]
    }

    /// La simmetria per cui la mappa è equilibrata, se ce n'è una: i due quartieri generali si scambiano,
    /// e ogni casella ha il terreno e la strada della propria immagine.
    private func simmetria(di mappa: MappaCampagna) -> (nome: String, di: (Cella) -> Cella)? {
        immagini(mappa.griglia).first { immagine in
            immagine.di(mappa.quartierGeneraleGiocatore) == mappa.quartierGeneraleAvversario
                && mappa.griglia.tutteLeCaselle.allSatisfy {
                    mappa.terreno(di: $0) == mappa.terreno(di: immagine.di($0))
                        && mappa.strada(di: $0) == mappa.strada(di: immagine.di($0))
                }
        }
    }

    /// Le colonne di riferimento: sotto la soglia del volume, una soglia sopra, due soglie sopra.
    private var volumi: [Int64] {
        let soglia = Int64(valoriCampagna.marcia.sogliaVolumePerGiornoAggiuntivo)
        return [0, soglia + soglia / 5, 2 * soglia + soglia / 2]
    }

    func test_incarico_36_le_mappe_dei_fronti_sono_equilibrate() throws {
        for fronte in valoriRegno.fronti {
            let mappa = try mappa(fronte.mappa)
            let mio = mappa.quartierGeneraleGiocatore, suo = mappa.quartierGeneraleAvversario
            let immagine = try XCTUnwrap(simmetria(di: mappa),
                "\(fronte.identificatore): nessuna simmetria scambia i quartieri generali lasciando la geografia com'è")
            // La strettoia è una sola, e in una griglia pari non può coincidere con la propria immagine: sta
            // allora il più al centro che si può — la sua immagine le è accanto.
            if let strettoia = mappa.strettoia {
                XCTAssertTrue(mappa.griglia.adiacenti(strettoia, immagine.di(strettoia)),
                              "\(fronte.identificatore): la strettoia non è al centro della mappa")
            }
            for volume in volumi {
                // Le giornate di marcia verso ciascun quartier generale, come le conta il Motore.
                let versoIlSuo = MotoreCampagna.giornate(verso: suo, volumeColonna: volume, mappa: mappa,
                                                         marcia: valoriCampagna.marcia)
                let versoIlMio = MotoreCampagna.giornate(verso: mio, volumeColonna: volume, mappa: mappa,
                                                         marcia: valoriCampagna.marcia)
                XCTAssertEqual(versoIlSuo[mio], versoIlMio[suo],
                               "\(fronte.identificatore), volume \(volume): da un quartier generale all'altro le giornate non sono le stesse nei due versi")
                // Ogni casella dista dal quartier generale di una parte quanto la sua immagine da quello
                // dell'altra: salvo la strettoia, che pesa su una casella sola, al più del suo costo.
                let tolleranza = mappa.strettoia == nil ? 0 : valoriCampagna.marcia.costoStrettoia
                for casella in mappa.griglia.tutteLeCaselle {
                    let io = try XCTUnwrap(versoIlSuo[casella]), lui = try XCTUnwrap(versoIlMio[immagine.di(casella)])
                    XCTAssertLessThanOrEqual(abs(io - lui), tolleranza,
                        "\(fronte.identificatore), volume \(volume), casella \(casella): \(io) giornate contro \(lui)")
                }
            }
        }
    }

    /// Il cancello visto rifiutare sulle mappe delle campagne di prova, che equilibrate non sono: è la
    /// ragione per cui i fronti non le usano più (RDA-191).
    func test_incarico_36_le_mappe_delle_campagne_di_prova_non_passano_il_cancello() throws {
        for identificatore in ["guado", "istmo", "pianura_lunga"] {
            XCTAssertNil(simmetria(di: try mappa(identificatore))?.nome,
                         "\(identificatore): la mappa di prova risulta equilibrata, e il cancello non distingue")
        }
    }

    // MARK: - La regola d'apertura (01 §5.2.1.1; S32a)

    private func formazione(_ nome: String, _ categoria: CategoriaFormazione, _ atomi: Int) -> FormazioneDelRegno {
        FormazioneDelRegno(nome: nome, categoria: categoria,
                           composizione: [Reparto(archetipo: "fanteria_leggera", atomi: atomi)])
    }

    func test_01_5_2_1_1_la_prima_casella_va_alla_formazione_armata_piu_numerosa() {
        let caselle = (1...6).map { Cella(riga: 1, colonna: $0) }
        let esploratori = formazione("a", .ricognizione(competenza: 5), 3)
        let carri = formazione("b", .nonArmata(carico: 4, sogliaProtezione: 2), 40)
        let piccola = formazione("c", .armato, 6), grande = formazione("d", .armato, 18), pari = formazione("e", .armato, 18)
        // La ricognizione e le non armate non contano, per quanti atomi abbiano; a parità vale l'ordine.
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([esploratori, carri, piccola, grande, pari], caselle: caselle),
                       [caselle[1], caselle[2], caselle[3], caselle[0], caselle[4]])
        // Chi è già la prima non sposta nessuno.
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([grande, piccola, esploratori], caselle: caselle),
                       [caselle[0], caselle[1], caselle[2]])
        // Senza formazioni armate l'ordine resta com'è; chi non ha una casella resta senza.
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([esploratori, carri], caselle: [caselle[0]]), [caselle[0], nil])
        XCTAssertEqual(PonteRegnoCampagna.caselleDApertura([], caselle: caselle), [])
    }

    func test_S32a_su_ogni_fronte_i_due_quartieri_generali_cominciano_con_la_formazione_armata_piu_numerosa() throws {
        var stato = try motore.statoIniziale()
        // Il caso che apriva il quartier generale scoperto: la formazione armata originaria di un fronte è
        // caduta, e il regno avversario ne ha reclutata un'altra, che nell'elenco viene dopo la ricognizione.
        var avversario = try XCTUnwrap(stato.regnoAvversario)
        let caduta = try XCTUnwrap(avversario.forze(sul: "guado").formazioni.first { $0.categoria.eArmata })
        var formazioni = avversario.regno.forze.formazioni.filter { $0.nome != caduta.nome }
        formazioni.append(FormazioneDelRegno(nome: "unita_300", categoria: .armato,
                                             composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6, leva: 1)]))
        formazioni.append(FormazioneDelRegno(nome: "unita_301", categoria: .armato,
                                             composizione: [Reparto(archetipo: "fanteria_pesante", atomi: 8, leva: 1)]))
        avversario.regno.forze = .sciami(formazioni: formazioni, prossimoNome: 0)
        avversario.presidi[caduta.nome] = nil
        avversario.presidi["unita_300"] = "guado"
        avversario.presidi["unita_301"] = "guado"
        stato.regnoAvversario = avversario
        XCTAssertFalse(avversario.forze(sul: "guado").formazioni[0].categoria.eArmata,
                       "la prima formazione del presidio non è armata: è il caso di S32a")

        for fronte in valoriRegno.fronti {
            let scenario = try PonteRegnoCampagna.scenario(
                delFronte: MotoreRegno.base(del: fronte), forze: stato.forze,
                avversarie: try XCTUnwrap(stato.regnoAvversario).forze(sul: fronte.identificatore),
                calendario: CalendarioDiCampagna(anno: 2, giornatePerStagione: valoriRegno.giornatePerStagione),
                valori: valoriCampagna)
            let campagna = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                                     archetipiNoti: Set(valori.archetipi.keys))
            for parte in [Parte.giocatore, .avversario] {
                let armate = campagna.gruppi(di: parte).filter { $0.categoria.eArmata }
                let massimo = try XCTUnwrap(armate.map { $0.composizione.reduce(0) { $0 + $1.atomi } }.max())
                let sulQuartierGenerale = try XCTUnwrap(
                    campagna.occupante(di: campagna.mappa.quartierGenerale(di: parte), parte: parte),
                    "\(fronte.identificatore), \(parte): il quartier generale comincia senza nessuno")
                XCTAssertTrue(sulQuartierGenerale.categoria.eArmata,
                              "\(fronte.identificatore), \(parte): sul quartier generale comincia una formazione che non lo difende")
                XCTAssertEqual(sulQuartierGenerale.composizione.reduce(0) { $0 + $1.atomi }, massimo,
                               "\(fronte.identificatore), \(parte): non è la formazione armata più numerosa")
            }
            // L'ordine dei gruppi, e quindi dei loro identificatori, resta quello in cui il regno li conserva.
            XCTAssertEqual(scenario.gruppiGiocatore.compactMap(\.nome), stato.forze.formazioni.map(\.nome))
            // Ciascuno ha la propria casella, e nessuno nasce accanto al quartier generale dell'altro.
            let tutte = scenario.gruppiGiocatore.map(\.casella) + scenario.gruppiAvversario.map(\.casella)
            XCTAssertEqual(Set(tutte).count, tutte.count, fronte.identificatore)
        }
    }

    // MARK: - Il caricatore rifiuta i fronti e i presidi sbagliati

    /// Una copia dei valori di fabbrica con `regno.json` alterato.
    private func valoriAlterati(_ altera: (inout [String: Any]) -> Void) throws -> URL {
        let cartella = FileManager.default.temporaryDirectory.appendingPathComponent("fronti-36-\(UUID().uuidString)")
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: cartella)
        addTeardownBlock { try? FileManager.default.removeItem(at: cartella) }
        let file = cartella.appendingPathComponent("regno.json")
        var regno = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        altera(&regno)
        try JSONSerialization.data(withJSONObject: regno).write(to: file)
        return cartella
    }

    private func rifiutato(_ voce: String, _ altera: (inout [String: Any]) -> Void,
                           file: StaticString = #filePath, line: UInt = #line) throws {
        let cartella = try valoriAlterati(altera)
        XCTAssertThrowsError(try carica(da: cartella), file: file, line: line) {
            let errore = $0 as? ErroreDati
            XCTAssertEqual(errore?.chiave, "errore.dati.regno_incoerente", file: file, line: line)
            XCTAssertEqual(errore?.voce, voce, file: file, line: line)
        }
    }

    func test_incarico_36_il_caricatore_rifiuta_i_fronti_e_i_presidi_incoerenti() throws {
        XCTAssertNoThrow(try carica(da: try valoriAlterati { _ in }), "la copia non alterata si carica")
        // Due fronti con la stessa mappa: ogni fronte ha la propria.
        try rifiutato("fronti") { regno in
            var fronti = regno["fronti"] as! [[String: Any]]
            fronti[1]["mappa"] = fronti[0]["mappa"]
            regno["fronti"] = fronti
        }
        // Una mappa che non esiste.
        try rifiutato("mappa_che_non_esiste") { regno in
            var fronti = regno["fronti"] as! [[String: Any]]
            fronti[0]["mappa"] = "mappa_che_non_esiste"
            regno["fronti"] = fronti
        }
        // Un presidio su un fronte che non esiste.
        try rifiutato("avversari.forze_iniziali") { regno in
            var avversari = regno["avversari"] as! [String: Any]
            var forze = avversari["forze_iniziali"] as! [[String: Any]]
            forze[0]["fronte"] = "fronte_che_non_esiste"
            avversari["forze_iniziali"] = forze
            regno["avversari"] = avversari
        }
        // Un fronte senza una formazione armata: la campagna non vi si potrebbe aprire.
        try rifiutato("avversari.forze_iniziali") { regno in
            var avversari = regno["avversari"] as! [String: Any]
            var forze = avversari["forze_iniziali"] as! [[String: Any]]
            forze.removeAll { ($0["fronte"] as? String) == "istmo" && ($0["categoria"] as? String) == "armato" }
            avversari["forze_iniziali"] = forze
            regno["avversari"] = avversari
        }
        // Un reparto di un archetipo ignoto.
        try rifiutato("avversari.forze_iniziali") { regno in
            var avversari = regno["avversari"] as! [String: Any]
            var forze = avversari["forze_iniziali"] as! [[String: Any]]
            forze[0]["composizione"] = [["archetipo": "archetipo_ignoto", "atomi": 6]]
            avversari["forze_iniziali"] = forze
            regno["avversari"] = avversari
        }
    }
}
