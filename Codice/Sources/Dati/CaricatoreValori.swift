import Foundation

/// Manifest dei valori (05 §7.2).
public struct ManifestValori: Codable, Sendable {
    public let versione: String
    /// Nome file → impronta SHA-256 esadecimale.
    public let impronte: [String: String]
    /// Versioni di salvataggio compatibili (05 §6.6).
    public let versioniCompatibili: [String]
    enum CodingKeys: String, CodingKey {
        case versione, impronte
        case versioniCompatibili = "versioni_compatibili"
    }
}

/// Fallimento di caricamento o validazione: ogni caso è una chiave di testo,
/// risolta esclusivamente sulla copia di fabbrica dei testi (05 §7.8).
public struct ErroreDati: Error, Sendable {
    public let chiave: String
    public let file: String
    public let voce: String?
    public init(chiave: String, file: String, voce: String? = nil) {
        self.chiave = chiave; self.file = file; self.voce = voce
    }
}

/// La descrizione che il collaudo mostra quando l'errore risale (XCTest la stampa
/// con `String(describing:)`). Per la discordanza di un'impronta di contenuto la
/// descrizione nomina il file e il COMANDO che la rigenera, invece del solo riflesso
/// del tipo: fino a questa versione un file di Contenuti cambiato senza rigenerare
/// faceva fallire in massa prove che sembravano regressioni, con la sola riga opaca
/// `ErroreDati(chiave: "errore.testi.impronta_discorde", ...)`. Il controllo NON è
/// toccato — resta un rifiuto, e i testi si respingono ancora (RDA-105); cambia
/// soltanto ciò che il fallimento dice. La dichiarazione IN CHIARO, in italiano, vive
/// nel cancello del collaudo (`scripts/rigenera-impronte.py --verifica`, che gira
/// PRIMA delle prove del pacchetto): qui, dentro i Sorgenti, le stringhe non portano
/// spazi, perché il collaudo dei confini sorveglia che nessuna frase per l'utente vi
/// viva (00 §14.1), come per i codici degli invarianti. Nomina comunque il file e lo
/// script, senza prosa, così che pure chi corra `swift test` da solo veda la via.
extension ErroreDati: CustomStringConvertible {
    public var description: String {
        if chiave.contains("impronta_discorde") {
            return "\(chiave):file=\(file):rigenera=scripts/rigenera-impronte.py"
        }
        var testo = "ErroreDati:chiave=\(chiave):file=\(file)"
        if let voce { testo += ":voce=\(voce)" }
        return testo
    }
}

/// Carica e valida l'albero dei valori (05 §7). Il caricamento avviene una volta
/// per sessione e i valori restano fissi fino alla chiusura dello slot (05 §7.9).
public enum CaricatoreValori {

    public static func carica(da cartella: URL) throws -> ValoriDiGioco {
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

        let manifest = try leggi(ManifestValori.self, "manifest.json")

        // Impronte: se discordanti ma i contenuti sono validi, versione locale derivata (RDA-45, 05 §7.2.1).
        var discordanti = false
        var accumulatore = Data()
        for (nome, attesa) in manifest.impronte.sorted(by: { $0.key < $1.key }) {
            let effettiva = SHA256.improntaEsadecimale(try dati(nome))
            accumulatore.append(Data(effettiva.utf8))
            if effettiva != attesa { discordanti = true }
        }

        let archetipiElenco = try leggi([DefinizioneArchetipo].self, "archetipi.json")
        let protezioni = try leggi([TipoProtezione: ProfiloProtezione].self, "offese-e-protezioni.json")
        let formatiElenco = try leggi([FormatoBattaglia].self, "formato-battaglia.json")
        let caratteristicheElenco = try leggi([CaratteristicaCampo].self, "caratteristiche-campo.json")
        let minimi = try leggi(Minimi.self, "minimi.json")
        let combattimento = try leggi(ParametriCombattimento.self, "combattimento.json")
        let ufficialiElenco = try leggi([DefinizioneUfficiale].self, "ufficiali.json")
        let vantaggi = try leggi(VantaggiNascosti.self, "vantaggi-nascosti.json")
        let miglioramentiElenco = try leggi([DefinizioneMiglioramento].self, "miglioramenti.json")
        let assettiElenco = try leggi([Assetti.Voce].self, "assetti.json")

        var archetipi: [IdentificatoreDati: DefinizioneArchetipo] = [:]
        for a in archetipiElenco {
            guard archetipi[a.identificatore] == nil else {
                throw ErroreDati(chiave: "errore.dati.identificatore_duplicato", file: "archetipi.json", voce: a.identificatore)
            }
            archetipi[a.identificatore] = a
        }
        var formati: [IdentificatoreDati: FormatoBattaglia] = [:]
        for f in formatiElenco { formati[f.identificatore] = f }
        var caratteristiche: [IdentificatoreDati: CaratteristicaCampo] = [:]
        for c in caratteristicheElenco { caratteristiche[c.identificatore] = c }
        // Un terreno dà un campo solo, e il terreno aperto nessuno: è la condizione ordinaria (incarico 42).
        let dati = caratteristicheElenco.flatMap { $0.terreni ?? [] }
        guard Set(dati).count == dati.count, !dati.contains(.aperto) else {
            throw ErroreDati(chiave: "errore.dati.identificatore_duplicato", file: "caratteristiche-campo.json", voce: "terreni")
        }
        var ufficiali: [IdentificatoreDati: DefinizioneUfficiale] = [:]
        for u in ufficialiElenco { ufficiali[u.identificatore] = u }
        guard !ufficiali.isEmpty else {
            throw ErroreDati(chiave: "errore.dati.elenco_vuoto", file: "ufficiali.json")
        }
        // I miglioramenti (01 §4.13): chiavi uniche, coefficiente mai sotto uno — un addestramento
        // che togliesse capacità sarebbe un valore sbagliato, non un miglioramento.
        var miglioramenti: [IdentificatoreDati: DefinizioneMiglioramento] = [:]
        for m in miglioramentiElenco {
            guard miglioramenti[m.identificatore] == nil else {
                throw ErroreDati(chiave: "errore.dati.identificatore_duplicato", file: "miglioramenti.json",
                                 voce: m.identificatore)
            }
            guard m.capacitaOffensiva >= .uno else {
                throw ErroreDati(chiave: "errore.dati.miglioramento_incoerente", file: "miglioramenti.json",
                                 voce: m.identificatore)
            }
            miglioramenti[m.identificatore] = m
        }

        try validaContenuti(archetipi: archetipi, protezioni: protezioni, formati: formati,
                            minimi: minimi, combattimento: combattimento)
        let assetti = try validaAssetti(assettiElenco, archetipi: archetipi, formati: formati)

        let versioneEffettiva: String
        if discordanti {
            let suffisso = String(SHA256.improntaEsadecimale(accumulatore).prefix(8))
            versioneEffettiva = manifest.versione + "+" + suffisso
        } else {
            versioneEffettiva = manifest.versione
        }

        func conGliArchetipi(_ archetipi: [IdentificatoreDati: DefinizioneArchetipo]) -> ValoriDiGioco {
            ValoriDiGioco(versione: manifest.versione,
                          versioneEffettiva: versioneEffettiva,
                          modificatiLocalmente: discordanti,
                          versioniCompatibili: manifest.versioniCompatibili,
                          archetipi: archetipi,
                          protezioni: protezioni,
                          formati: formati,
                          caratteristiche: caratteristiche,
                          minimi: minimi,
                          combattimento: combattimento,
                          ufficiali: ufficiali,
                          vantaggi: vantaggi,
                          miglioramenti: miglioramenti,
                          assetti: assetti)
        }
        var valori = conGliArchetipi(archetipi)
        if let prima = CartellaDiPrima.dentro(cartella) {
            let suoi = try CartellaDiPrima.leggi([DefinizioneArchetipo].self, "archetipi.json", in: prima)
            guard Set(suoi.map(\.identificatore)) == Set(archetipi.keys) else {
                throw ErroreDati(chiave: "errore.dati.file_malformato", file: CartellaDiPrima.nome + "/archetipi.json")
            }
            valori.diPrima = ValoriDiPrima(conGliArchetipi(Dictionary(uniqueKeysWithValues: suoi.map { ($0.identificatore, $0) })))
        }
        return valori
    }

    /// Gli assetti (01 §4.7; incarico 33). Ogni archetipo ha le proprie taglie, una voce sola, almeno una
    /// taglia, tutte positive e crescenti: senza un assetto gli atomi di un archetipo non formerebbero mai
    /// uno sciame e resterebbero tutti fuori dalla battaglia. E nessuno sciame eccede il volume base di un
    /// turno del formato di battaglia più capiente: uno sciame più ingombrante non potrebbe scendere in
    /// campo dopo il primo turno, ed è il difetto che gli assetti tolgono (RDA-191, RDA-194).
    private static func validaAssetti(_ elenco: [Assetti.Voce],
                                      archetipi: [IdentificatoreDati: DefinizioneArchetipo],
                                      formati: [IdentificatoreDati: FormatoBattaglia]) throws -> Assetti {
        let file = "assetti.json"
        var taglie: [IdentificatoreDati: [Int]] = [:]
        let volumeMassimo = formati.values.map(\.budgetVolumeBase).max() ?? 0
        for voce in elenco {
            guard let archetipo = archetipi[voce.archetipo] else {
                throw ErroreDati(chiave: "errore.dati.assetti_incoerenti", file: file, voce: voce.archetipo)
            }
            guard taglie[voce.archetipo] == nil else {
                throw ErroreDati(chiave: "errore.dati.identificatore_duplicato", file: file, voce: voce.archetipo)
            }
            guard let minima = voce.taglie.first, minima >= 1,
                  zip(voce.taglie, voce.taglie.dropFirst()).allSatisfy({ $0 < $1 }) else {
                throw ErroreDati(chiave: "errore.dati.assetti_incoerenti", file: file, voce: voce.archetipo)
            }
            guard let massima = voce.taglie.last, Int64(massima) * archetipo.volumePerAtomo <= volumeMassimo else {
                throw ErroreDati(chiave: "errore.dati.assetto_troppo_ingombrante", file: file, voce: voce.archetipo)
            }
            taglie[voce.archetipo] = voce.taglie
        }
        for id in archetipi.keys.sorted() where taglie[id] == nil {
            throw ErroreDati(chiave: "errore.dati.assetti_incoerenti", file: file, voce: id)
        }
        return Assetti(taglie: taglie)
    }

    /// Validazione dei contenuti (05 §7.8), oltre la forma: completezza e coerenza.
    private static func validaContenuti(archetipi: [IdentificatoreDati: DefinizioneArchetipo],
                                        protezioni: [TipoProtezione: ProfiloProtezione],
                                        formati: [IdentificatoreDati: FormatoBattaglia],
                                        minimi: Minimi,
                                        combattimento: ParametriCombattimento) throws {
        guard !archetipi.isEmpty else { throw ErroreDati(chiave: "errore.dati.elenco_vuoto", file: "archetipi.json") }
        for (id, a) in archetipi {
            guard a.puntiVitaPerAtomo > 0, a.volumePerAtomo > 0 else {
                throw ErroreDati(chiave: "errore.dati.valore_non_positivo", file: "archetipi.json", voce: id)
            }
            // Il tiro è coerente in blocco (01 §3.3.1, §3.4.1 versione 3.3): chi tira ha
            // proiettile, offesa, gittata e dotazione; chi non tira non ha nulla di ciò.
            let tira = a.offesaTiro != nil
            guard (a.proiettile != nil) == tira,
                  (a.gittata > 0) == tira,
                  (a.dotazioneMunizioni > 0) == tira,
                  a.proiettile != .armaDaMischia else {
                throw ErroreDati(chiave: "errore.dati.tiro_incoerente", file: "archetipi.json", voce: id)
            }
            // Soglia di disingaggio: se presente, nell'intervallo (0, 1]; ASSENTE per il
            // reparto elitario, che non si sfila mai (incarico 10). L'assenza è leggibile
            // come tale (chiave mancante), non confondibile con una soglia molto alta.
            if let soglia = a.sogliaDisingaggio {
                guard soglia > .zero, soglia <= .uno else {
                    throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "archetipi.json", voce: id)
                }
            }
        }
        // Al più un archetipo è l'élite di ciascuna fase (incarico 11): due archetipi che
        // rivendicano l'élite della stessa fase sono uno stato sbagliato, respinto qui.
        for fase in Fase.allCases {
            let elite = archetipi.values.filter { $0.eliteFase == fase }
            guard elite.count <= 1 else {
                throw ErroreDati(chiave: "errore.dati.elite_di_fase_duplicata", file: "archetipi.json",
                                 voce: fase.rawValue)
            }
        }
        for tipo in TipoProtezione.allCases where protezioni[tipo] == nil {
            throw ErroreDati(chiave: "errore.dati.protezione_mancante", file: "offese-e-protezioni.json", voce: tipo.rawValue)
        }
        guard !formati.isEmpty else { throw ErroreDati(chiave: "errore.dati.elenco_vuoto", file: "formato-battaglia.json") }
        for (id, f) in formati {
            guard f.righe >= 3, f.colonne >= 3, f.righeDiPiazzamento >= 2,
                  f.righeDiPiazzamento < f.righe / 2 + 1,
                  f.budgetVolumeBase > 0, f.coefficientePrimoTurno >= .uno,
                  f.quotaRiporto >= .zero, f.quotaRiporto <= .uno,
                  f.turniVantaggioImboscante >= 1, f.sogliaMinimaResaTurni >= 1 else {
                throw ErroreDati(chiave: "errore.dati.formato_incoerente", file: "formato-battaglia.json", voce: id)
            }
        }
        guard minimi.dannoMinimo >= 1, minimi.costoPiazzamentoMinimo >= 1, minimi.atomiMinimiSciameVivo >= 1 else {
            throw ErroreDati(chiave: "errore.dati.minimi_sotto_uno", file: "minimi.json")
        }
        guard combattimento.efficaciaMinima > .zero else {
            throw ErroreDati(chiave: "errore.dati.efficacia_minima_nulla", file: "combattimento.json")
        }
        // Le soglie delle fasce sono crescenti e dentro l'unità (01 §9.7.2, 03 §5.14).
        guard combattimento.fasciaPerditeLieviFino > .zero,
              combattimento.fasciaPerditeSignificativeFino > combattimento.fasciaPerditeLieviFino,
              combattimento.fasciaPerditeSignificativeFino <= .uno else {
            throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
        }
        // Fasce della vicinanza: crescenti e dentro l'unità, come quelle delle perdite
        // (01 §9.10.1). La prossimità su cui si misurano vale da zero a uno.
        guard combattimento.fasciaVicinanzaLontanoFino > .zero,
              combattimento.fasciaVicinanzaRavvicinatoFino > combattimento.fasciaVicinanzaLontanoFino,
              combattimento.fasciaVicinanzaRavvicinatoFino < .uno else {
            throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
        }
        // I due modificatori accrescono e non riducono; il conteggio dei concorrenti
        // deve arrivare almeno a due, perché sotto due non esiste accerchiamento.
        // La curva del tiro cresce avvicinandosi e non si annulla mai al limite
        // (01 §9.10.1): al limite la resa è positiva e minore di quella alla minima
        // distanza. L'accerchiamento accresce e non riduce.
        // Chi sta perdendo e chi attende (incarico 44): una quota fra zero e uno, e una pazienza che prima o poi finisce.
        if let quota = combattimento.quotaDiChiStaPerdendo {
            guard quota > .zero, quota <= .uno else {
                throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
            }
        }
        if let turni = combattimento.turniDiAttesa {
            guard turni > 0 else { throw ErroreDati(chiave: "errore.dati.valore_non_positivo", file: "combattimento.json") }
        }
        guard combattimento.resaTiroAlLimite > .zero,
              combattimento.resaTiroAllaMinimaDistanza > combattimento.resaTiroAlLimite,
              combattimento.passoAccerchiamento >= .zero,
              combattimento.concorrentiMassimi >= 2 else {
            throw ErroreDati(chiave: "errore.dati.valore_non_positivo", file: "combattimento.json")
        }
        // La resa contro il secondo bersaglio è una riduzione: sta fra zero escluso
        // e l'unità esclusa (01 §9.11). A uno il malus sparirebbe, a zero la
        // condizione ridotta si confonderebbe con l'assenza di risposta.
        guard combattimento.resaControSecondoBersaglio > .zero,
              combattimento.resaControSecondoBersaglio < .uno else {
            throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
        }
        // Il coefficiente di logoramento è una frazione: fra zero (inattivo) e l'unità
        // (a integrità nulla la soglia si azzera). Fuori intervallo è respinto (incarico 10).
        guard combattimento.coefficienteLogoramentoSoglia >= .zero,
              combattimento.coefficienteLogoramentoSoglia <= .uno else {
            throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
        }
        // La privazione (01 §5.7; incarico 39): ciascun gradino toglie offesa e non la dà, aggiunge danni e
        // non ne toglie; e il secondo giorno non è più lieve del primo.
        for privazione in [combattimento.privazione, combattimento.stanchezza].compactMap({ $0 }) {
            for gradino in [privazione.primoGiorno, privazione.secondoGiorno] {
                guard gradino.capacitaOffensiva > .zero, gradino.capacitaOffensiva <= .uno,
                      gradino.danniSubiti >= .uno else {
                    throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
                }
            }
            guard privazione.secondoGiorno.capacitaOffensiva <= privazione.primoGiorno.capacitaOffensiva,
                  privazione.secondoGiorno.danniSubiti >= privazione.primoGiorno.danniSubiti else {
                throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
            }
        }
        // Il riparo toglie danni e non li annulla, e le mura riparano più di una postazione di campo (incarico 42).
        if let riparo = combattimento.riparo, !riparo.coerenti {
            throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
        }
        // La stanchezza pesa meno della privazione, gradino per gradino (03 §4.3.1), e il secondo gradino toglie
        // più del doppio del primo: il logoramento cresce più che in proporzione (01 §5.6.4).
        if let stanchezza = combattimento.stanchezza {
            let prima = Scalato.uno - stanchezza.primoGiorno.capacitaOffensiva
            let seconda = Scalato.uno - stanchezza.secondoGiorno.capacitaOffensiva
            let piuLieve = combattimento.privazione.map {
                stanchezza.primoGiorno.capacitaOffensiva > $0.primoGiorno.capacitaOffensiva
                    && stanchezza.secondoGiorno.capacitaOffensiva > $0.secondoGiorno.capacitaOffensiva
                    && stanchezza.primoGiorno.danniSubiti < $0.primoGiorno.danniSubiti
                    && stanchezza.secondoGiorno.danniSubiti < $0.secondoGiorno.danniSubiti
            } ?? true
            guard piuLieve, seconda > prima + prima else {
                throw ErroreDati(chiave: "errore.dati.soglia_fuori_intervallo", file: "combattimento.json")
            }
        }
    }
}
