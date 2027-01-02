import Foundation

/// Carica e valida i valori del piano di campagna (05 §7.6, §7.8). Vive accanto al
/// caricatore dei valori di battaglia e ne condivide la disciplina: schema, tipi,
/// completezza, coerenza; un fallimento produce un rapporto a chiavi di testo.
public enum CaricatoreCampagna {

    /// La cartella delle mappe dentro l'albero dei valori.
    public static let cartellaMappe = "Mappe"

    /// Il file dei valori dello stratega di fronte (incarico 37).
    public static let fileDelloStratega = "stratega-campagna.json"

    /// Il file dei valori dei viveri (incarico 39).
    public static let fileDeiViveri = "viveri-campagna.json"
    /// Il meteo (incarico 41).
    public static let fileDelMeteo = "meteo-campagna.json"
    public static let fileDelleMacchine = "macchine-campagna.json"
    /// I feriti (incarico 41).
    public static let fileDeiFeriti = "feriti-campagna.json"
    /// La fortezza (incarico 42).
    public static let fileDellaFortezza = "fortezza-campagna.json"

    public static func carica(da cartella: URL) throws -> ValoriCampagna {
        let decoder = JSONDecoder()

        func dati(_ nome: String) throws -> Data {
            let url = cartella.appendingPathComponent(nome)
            guard let d = try? Data(contentsOf: url) else {
                throw ErroreDati(chiave: "errore.dati.file_mancante", file: nome)
            }
            return d
        }
        func leggi<T: Decodable>(_ tipo: T.Type, _ nome: String) throws -> T {
            do { return try decoder.decode(tipo, from: try dati(nome)) }
            catch let e as ErroreDati { throw e }
            catch { throw ErroreDati(chiave: "errore.dati.file_malformato", file: nome) }
        }

        let formatiElenco = try leggi([FormatoMappa].self, "formati-mappa.json")
        var formati: [IdentificatoreDati: FormatoMappa] = [:]
        for f in formatiElenco {
            guard formati[f.identificatore] == nil else {
                throw ErroreDati(chiave: "errore.dati.identificatore_duplicato",
                                 file: "formati-mappa.json", voce: f.identificatore)
            }
            // Una mappa di meno di due caselle per lato non ha adiacenza da percorrere.
            guard f.righe >= 2, f.colonne >= 2 else {
                throw ErroreDati(chiave: "errore.dati.formato_incoerente",
                                 file: "formati-mappa.json", voce: f.identificatore)
            }
            formati[f.identificatore] = f
        }
        guard !formati.isEmpty else {
            throw ErroreDati(chiave: "errore.dati.elenco_vuoto", file: "formati-mappa.json")
        }

        let nomi = try leggi(NomiGruppi.self, "nomi-gruppi.json")
        guard !nomi.chiavi.isEmpty, Set(nomi.chiavi).count == nomi.chiavi.count else {
            throw ErroreDati(chiave: "errore.dati.nomi_gruppi_incoerenti", file: "nomi-gruppi.json")
        }

        // Il costo in giorni dello scatto (01 §5.6.3.1): valore esplicito nei dati,
        // mai una costante nel codice (00 §13.1). Il minimo è uno, perché uno scatto
        // a costo zero sarebbe il difetto sfruttabile che 00 §13.6 vieta.
        let marcia = try leggi(ValoriMarcia.self, "marcia-campagna.json")
        guard marcia.costoGiorniBase >= 1 else {
            throw ErroreDati(chiave: "errore.dati.costo_marcia_incoerente",
                             file: "marcia-campagna.json")
        }
        // Le nove posizioni dell'avanzamento visivo (01 §5.6.3.4): almeno una, o la
        // proporzione non si discretizzerebbe e il troncamento dividerebbe per zero.
        guard marcia.posizioniVisive >= 1 else {
            throw ErroreDati(chiave: "errore.dati.costo_marcia_incoerente",
                             file: "marcia-campagna.json")
        }
        // La soglia del volume è un divisore: almeno uno, o il costo dividerebbe per
        // zero (01 §5.6.3.2). È provvisoria come i pesi, ma il minimo di uno è fisso.
        guard marcia.sogliaVolumePerGiornoAggiuntivo >= 1, (marcia.sogliaVolumeDellaPrimaEdizione ?? 1) >= 1 else {
            throw ErroreDati(chiave: "errore.dati.costo_marcia_incoerente",
                             file: "marcia-campagna.json")
        }
        // Il tetto delle marce forzate (01 §5.6.4: due o tre, e non oltre; incarico 41).
        guard (2...3).contains(marcia.marceForzatePrimaDelRiposo ?? 2) else {
            throw ErroreDati(chiave: "errore.dati.costo_marcia_incoerente", file: "marcia-campagna.json")
        }
        // I pesi confluiscono in una sola grandezza (01 §5.6.3.2) e nessun terreno o
        // strada può restare senza peso: un peso mancante sarebbe un fattore che si
        // somma in modo opaco, cioè per omissione. Si respinge la copia incompleta
        // invece di applicare un valore sottinteso (00 §13.1, §13.6).
        let terreniAttesi = Set(TerrenoCasella.allCases.map(\.rawValue))
        let stradeAttese = Set(TipoStrada.allCases.map(\.rawValue))
        guard Set(marcia.pesoTerrenoPartenza.keys) == terreniAttesi,
              Set(marcia.pesoTerrenoArrivo.keys) == terreniAttesi,
              Set(marcia.pesoStradaArrivo.keys) == stradeAttese else {
            throw ErroreDati(chiave: "errore.dati.costo_marcia_incoerente",
                             file: "marcia-campagna.json")
        }

        // La conoscenza incompleta (01 §5.3): il raggio di osservazione è almeno zero
        // (zero = solo la propria casella) e la soglia di decadimento almeno uno, o il
        // confermato decadrebbe nello stesso turno in cui si osserva (03 §4.8.1).
        let conoscenza = try leggi(ValoriConoscenza.self, "conoscenza-campagna.json")
        guard conoscenza.raggioOsservazione >= 0 else {
            throw ErroreDati(chiave: "errore.dati.conoscenza_incoerente",
                             file: "conoscenza-campagna.json")
        }
        guard conoscenza.sogliaConfermatoInAvvistato >= 1 else {
            throw ErroreDati(chiave: "errore.dati.conoscenza_incoerente",
                             file: "conoscenza-campagna.json")
        }

        // Il carattere dell'avversario (01 §12.1, §14.3): pesi provvisori, mai una
        // costante nel codice (00 §13.1). I quattro pesi possono essere nulli o negativi
        // — un avversario indifferente a una spinta è una taratura legittima — ma la
        // soglia di difesa è un raggio e dev'essere almeno uno, o la difesa non si
        // accenderebbe mai (nemmeno con un gruppo sul proprio quartier generale).
        let condotta = try leggi(ValoriCondotta.self, "condotta-campagna.json")
        guard condotta.sogliaDifesaQuartierGenerale >= 1 else {
            throw ErroreDati(chiave: "errore.dati.condotta_incoerente",
                             file: "condotta-campagna.json")
        }

        // La ricognizione e il suo rischio deterministico (01 §5.4, §12): pesi provvisori,
        // mai una costante nel codice (00 §13.1). Il raggio di esplorazione dev'essere
        // maggiore del raggio di osservazione ordinario, o esplorare non rivelerebbe nulla
        // che il passaggio non riveli già; le due soglie del rischio devono essere ordinate
        // — a mani vuote prima di notati — e positive, o le fasce degli esiti si
        // sovrapporrebbero o si annullerebbero.
        let ricognizione = try leggi(ValoriRicognizione.self, "ricognizione-campagna.json")
        guard ricognizione.raggioEsplorazione > conoscenza.raggioOsservazione else {
            throw ErroreDati(chiave: "errore.dati.ricognizione_incoerente",
                             file: "ricognizione-campagna.json")
        }
        guard ricognizione.raggioNemiciVicini >= 0 else {
            throw ErroreDati(chiave: "errore.dati.ricognizione_incoerente",
                             file: "ricognizione-campagna.json")
        }
        guard 0 < ricognizione.sogliaManiVuote,
              ricognizione.sogliaManiVuote < ricognizione.sogliaNotati else {
            throw ErroreDati(chiave: "errore.dati.ricognizione_incoerente",
                             file: "ricognizione-campagna.json")
        }

        // La presa del quartier generale (01 §5.18.3): almeno una giornata di occupazione, o un
        // quartier generale sarebbe preso nell'istante in cui vi si entra e il difensore non avrebbe
        // modo di tornare a riprenderlo.
        let presa = try leggi(ValoriPresa.self, "presa-campagna.json")
        guard presa.giornateDiOccupazione >= 1 else {
            throw ErroreDati(chiave: "errore.dati.presa_incoerente", file: "presa-campagna.json")
        }

        // Le mappe sono un albero di file: ciascuna è contenuto a sé (05 §7.6).
        let cartellaDelleMappe = cartella.appendingPathComponent(cartellaMappe)
        let contenuti = (try? FileManager.default.contentsOfDirectory(
            at: cartellaDelleMappe, includingPropertiesForKeys: nil)) ?? []
        var mappe: [IdentificatoreDati: DefinizioneMappa] = [:]
        for url in contenuti.filter({ $0.pathExtension == "json" }).sorted(by: { $0.path < $1.path }) {
            let nome = cartellaMappe + "/" + url.lastPathComponent
            let mappa = try leggi(DefinizioneMappa.self, nome)
            guard mappe[mappa.identificatore] == nil else {
                throw ErroreDati(chiave: "errore.dati.identificatore_duplicato",
                                 file: nome, voce: mappa.identificatore)
            }
            try valida(mappa: mappa, nomeFile: nome, formati: formati)
            mappe[mappa.identificatore] = mappa
        }
        guard !mappe.isEmpty else {
            throw ErroreDati(chiave: "errore.dati.elenco_vuoto", file: cartellaMappe)
        }

        // Lo stratega di fronte (progetto d'insieme §5.3; incarico 37). Il file può mancare nelle cartelle di
        // valori che le prove compongono a mano: allora non c'è stratega. Se c'è dev'essere coerente: una
        // memoria non negativa, le due soglie della fama ordinate, i raggi non negativi.
        var stratega: ValoriStratega?
        if FileManager.default.fileExists(atPath: cartella.appendingPathComponent(fileDelloStratega).path) {
            let letto = try leggi(ValoriStratega.self, fileDelloStratega)
            guard letto.memoriaGiornate >= 0, letto.sogliaIntraprendente <= letto.sogliaIrruente,
                  letto.raggioDiCopertura >= 0,
                  letto.corpoMinimoSullaGuardia ?? 1 >= 1, letto.giornateFraDueRipensamenti ?? 0 >= 0,
                  letto.giornateSenzaBattaglia ?? 1 >= 1, letto.giornateFermo ?? 1 >= 1,
                  letto.giornateChiusoNelCampo ?? letto.giornateFermo ?? 1 >= letto.giornateFermo ?? 1,
                  [letto.prudente, letto.intraprendente, letto.irruente].allSatisfy({ $0.minacceSazieTollerate ?? 0 >= 0 }),
                  [letto.prudente, letto.intraprendente, letto.irruente].allSatisfy({ $0.raggioSortita >= 0 }) else {
                throw ErroreDati(chiave: "errore.dati.stratega_incoerente", file: fileDelloStratega)
            }
            stratega = letto
        }

        // I viveri (01 §5.6.5; incarico 39). Il file può mancare nelle cartelle di valori che le prove
        // compongono a mano: allora nessun gruppo li consuma. Se c'è dev'essere coerente: almeno un giorno di
        // autonomia, una raccolta che dà almeno un giorno e non più dell'autonomia, un avviso che cade prima.
        var viveri: ValoriViveri?
        if FileManager.default.fileExists(atPath: cartella.appendingPathComponent(fileDeiViveri).path) {
            let letti = try leggi(ValoriViveri.self, fileDeiViveri)
            guard letti.autonomia >= 1, letti.giorniDallaRaccolta >= 1, letti.giorniDallaRaccolta <= letti.autonomia,
                  letti.avvisoAGiorni >= 0, letti.avvisoAGiorni < letti.autonomia else {
                throw ErroreDati(chiave: "errore.dati.viveri_incoerenti", file: fileDeiViveri)
            }
            viveri = letti
        }

        // Il meteo (01 §12.2.1; incarico 41). Può mancare come i viveri; se c'è dev'essere coerente.
        var meteo: ValoriMeteo?
        if FileManager.default.fileExists(atPath: cartella.appendingPathComponent(fileDelMeteo).path) {
            let letto = try leggi(ValoriMeteo.self, fileDelMeteo)
            guard letto.coerenti else {
                throw ErroreDati(chiave: "errore.dati.meteo_incoerente", file: fileDelMeteo)
            }
            meteo = letto
        }

        // I feriti (incarico 41). Possono mancare; se ci sono, una quota fra zero e uno.
        var feriti: ValoriFeriti?
        if FileManager.default.fileExists(atPath: cartella.appendingPathComponent(fileDeiFeriti).path) {
            let letti = try leggi(ValoriFeriti.self, fileDeiFeriti)
            guard letti.quotaDeiPerduti >= .zero, letti.quotaDeiPerduti < .uno else {
                throw ErroreDati(chiave: "errore.dati.feriti_incoerenti", file: fileDeiFeriti)
            }
            feriti = letti
        }

        // La fortezza (incarico 42). Può mancare; se c'è, ha una guarnigione, e il blocco si sente prima della sortita.
        var fortezza: ValoriFortezza?
        if FileManager.default.fileExists(atPath: cartella.appendingPathComponent(fileDellaFortezza).path) {
            let letta = try leggi(ValoriFortezza.self, fileDellaFortezza)
            guard letta.coerenti else {
                throw ErroreDati(chiave: "errore.dati.fortezza_incoerente", file: fileDellaFortezza)
            }
            fortezza = letta
        }

        // Le macchine (incarico 43). Possono mancare; se ci sono, si logorano e si guastano con una probabilità vera.
        var macchine: ValoriMacchine?
        if FileManager.default.fileExists(atPath: cartella.appendingPathComponent(fileDelleMacchine).path) {
            let lette = try leggi(ValoriMacchine.self, fileDelleMacchine)
            guard lette.coerenti else {
                throw ErroreDati(chiave: "errore.dati.macchine_incoerenti", file: fileDelleMacchine)
            }
            macchine = lette
        }

        func con(_ stratega: ValoriStratega?, _ viveri: ValoriViveri?, _ feriti: ValoriFeriti?) -> ValoriCampagna {
            ValoriCampagna(formatiMappa: formati, mappe: mappe,
                           nomiGruppi: nomi.chiavi, marcia: marcia, conoscenza: conoscenza,
                           condotta: condotta, ricognizione: ricognizione, presa: presa, stratega: stratega,
                           viveri: viveri, meteo: meteo, feriti: feriti, fortezza: fortezza, macchine: macchine)
        }
        var valori = con(stratega, viveri, feriti)
        if let prima = CartellaDiPrima.dentro(cartella) {
            valori.diPrima = ValoriDiPrima(con(try CartellaDiPrima.leggi(ValoriStratega.self, fileDelloStratega, in: prima),
                                               try CartellaDiPrima.leggi(ValoriViveri.self, fileDeiViveri, in: prima),
                                               try CartellaDiPrima.leggi(ValoriFeriti.self, fileDeiFeriti, in: prima)))
        }
        return valori
    }

    /// Coerenza di una mappa (05 §7.8): formato noto, caselle dentro i confini e
    /// non ripetute, al più una strettoia, quartier generali in ultima riga dalla
    /// propria parte e mai sulla stessa casella.
    static func valida(mappa: DefinizioneMappa, nomeFile: String,
                       formati: [IdentificatoreDati: FormatoMappa]) throws {
        guard let formato = formati[mappa.formato] else {
            throw ErroreDati(chiave: "errore.dati.formato_ignoto", file: nomeFile, voce: mappa.formato)
        }
        func dentro(_ p: PosizioneMappa) -> Bool {
            p.riga >= 1 && p.riga <= formato.righe && p.colonna >= 1 && p.colonna <= formato.colonne
        }
        var viste = Set<PosizioneMappa>()
        for casella in mappa.caselle {
            let posizione = PosizioneMappa(riga: casella.riga, colonna: casella.colonna)
            guard dentro(posizione) else {
                throw ErroreDati(chiave: "errore.dati.casella_fuori_mappa", file: nomeFile,
                                 voce: mappa.identificatore)
            }
            guard viste.insert(posizione).inserted else {
                throw ErroreDati(chiave: "errore.dati.casella_ripetuta", file: nomeFile,
                                 voce: mappa.identificatore)
            }
        }
        // La strettoia è al più una (01 §5.1.3): la forma del campo lo impone già,
        // essendo un singolo valore facoltativo; resta da verificarne la posizione.
        if let strettoia = mappa.strettoia, !dentro(strettoia) {
            throw ErroreDati(chiave: "errore.dati.strettoia_fuori_mappa", file: nomeFile,
                             voce: mappa.identificatore)
        }
        let qg = mappa.quartierGenerali
        // La piazzaforte (incarico 42) sta dentro la mappa e verso il centro: fuori dalle due righe più vicine a ciascun
        // quartier generale, o dalla prima nei formati piccoli.
        if let sito = mappa.piazzaforte {
            let margine = formato.righe > 6 ? 2 : 1
            guard dentro(sito), sito.riga > margine, sito.riga <= formato.righe - margine else {
                throw ErroreDati(chiave: "errore.dati.piazzaforte_incoerente", file: nomeFile, voce: mappa.identificatore)
            }
        }
        guard dentro(qg.giocatore), dentro(qg.avversario), qg.giocatore != qg.avversario else {
            throw ErroreDati(chiave: "errore.dati.quartier_generale_incoerente", file: nomeFile,
                             voce: mappa.identificatore)
        }
        // Ciascuna parte ha il proprio quartier generale in ultima riga dalla propria
        // parte (01 §5.14.3.2). La riga 1 è dalla parte dell'avversario, come sul
        // campo di battaglia, dove la riga 1 è la sua retrolinea (01 §7.3).
        guard qg.avversario.riga == 1, qg.giocatore.riga == formato.righe else {
            throw ErroreDati(chiave: "errore.dati.quartier_generale_non_in_ultima_riga",
                             file: nomeFile, voce: mappa.identificatore)
        }
    }
}
