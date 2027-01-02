import Foundation
import Dati
import Motore

/// IL BANCO DELLE CORSE (incarico 36): ciò che serve a far correre i profili, caricato una volta dai valori
/// del gioco. Lo scontro che una battaglia nata in campagna apre è quello che apre l'app
/// (`PartitaCampagna.modelloScontro`): il formato, la caratteristica, la protezione e l'ufficiale avversario
/// dello scontro di prova di `scenari.json`.
struct BancoDelleCorse: Sendable {
    let valori: ValoriDiGioco
    let valoriCampagna: ValoriCampagna
    let valoriRegno: ValoriRegno
    let campagna: CampagnaASciami
    let modalita: ModalitaASciami
    let motore: MotoreDelleCorse

    private struct FileDegliScontri: Decodable {
        let scenarioDiProva: ScenarioBattaglia
        enum CodingKeys: String, CodingKey { case scenarioDiProva = "scenario_di_prova" }
    }
    static let fileDegliScontri = "scenari.json"

    /// Lo stesso banco con altri valori di campagna: serve allo specchio, che gioca anche sulle mappe capovolte.
    init(_ banco: BancoDelleCorse, valoriCampagna nuovi: ValoriCampagna) {
        valori = banco.valori
        valoriCampagna = nuovi
        valoriRegno = banco.valoriRegno
        campagna = CampagnaASciami(motore: MotoreCampagna(valori: banco.valori, valoriCampagna: nuovi),
                                   valoriCampagna: nuovi, modello: banco.campagna.modello)
        modalita = ModalitaASciami(valoriRegno: banco.valoriRegno, valoriCampagna: nuovi, campagnaASciami: campagna)
        motore = MotoreDelleCorse(motoreRegno: banco.motore.motoreRegno, modalita: modalita)
    }

    init(cartellaValori: URL) throws {
        valori = try CaricatoreValori.carica(da: cartellaValori)
        valoriCampagna = try CaricatoreCampagna.carica(da: cartellaValori)
        valoriRegno = try CaricatoreRegno.carica(da: cartellaValori, archetipiNoti: Set(valori.archetipi.keys),
                                                 miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                 assetti: valori.assetti, mappeNote: Set(valoriCampagna.mappe.keys),
                                                 ufficialiNoti: Set(valori.ufficiali.keys))
        let prova = try JSONDecoder().decode(
            FileDegliScontri.self,
            from: Data(contentsOf: cartellaValori.appendingPathComponent(Self.fileDegliScontri))).scenarioDiProva
        let modello = PonteCampagnaBattaglia.Modello(
            formato: prova.formato, caratteristica: prova.caratteristica,
            protezione: prova.deckGiocatore.first?.protezione ?? .antiSaturazione,
            fase: prova.fase, ufficialeAvversario: prova.ufficialeAvversario,
            daiTerreni: valori.caratteristicheDaiTerreni,
            protezioni: valori.protezioniDegliArchetipi)
        campagna = CampagnaASciami(motore: MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna),
                                   valoriCampagna: valoriCampagna, modello: modello)
        modalita = ModalitaASciami(valoriRegno: valoriRegno, valoriCampagna: valoriCampagna, campagnaASciami: campagna)
        motore = MotoreDelleCorse(motoreRegno: MotoreRegno.delGioco(valori: valoriRegno), modalita: modalita)
    }
}

/// I COMPITI IN PARALLELO, quanti la macchina ne regge o quanti se ne chiedono (incarico 38). Di serie su tutti
/// i nuclei; con `WARSENSE_PROCESSORI=n` su `n` soltanto, perché una corsa non tolga la macchina agli altri
/// progetti che vi girano insieme (CLAUDE.md, «Convivenza»). Il risultato non dipende da quanti sono: ogni
/// compito scrive nel proprio posto.
enum InParallelo {
    static let variabile = "WARSENSE_PROCESSORI"

    /// Un contatore da cui i lavoratori prendono il prossimo compito.
    private final class Contatore: @unchecked Sendable {
        private var prossimo = 0
        private let serratura = NSLock()
        func prendi(_ quanti: Int) -> Int? {
            serratura.lock(); defer { serratura.unlock() }
            guard prossimo < quanti else { return nil }
            prossimo += 1
            return prossimo - 1
        }
    }

    static func esegui(_ quanti: Int, _ corpo: @Sendable (Int) -> Void) {
        let voluti = ProcessInfo.processInfo.environment[variabile].flatMap { Int($0) }.map { max(1, $0) }
        guard let voluti, voluti < ProcessInfo.processInfo.activeProcessorCount else {
            DispatchQueue.concurrentPerform(iterations: quanti, execute: corpo)
            return
        }
        let contatore = Contatore()
        DispatchQueue.concurrentPerform(iterations: min(voluti, quanti)) { _ in
            while let indice = contatore.prendi(quanti) { corpo(indice) }
        }
    }
}

/// Un raccoglitore per i compiti giocati in parallelo: ciascuno scrive nel proprio posto.
final class Raccoglitore<Valore: Sendable>: @unchecked Sendable {
    private var valori: [Valore?]
    private let serratura = NSLock()
    init(_ quanti: Int) { valori = Array(repeating: nil, count: quanti) }
    func metti(_ valore: Valore, a indice: Int) { serratura.lock(); valori[indice] = valore; serratura.unlock() }
    func tutti() -> [Valore?] { valori }
}

/// LE CORSE COME LE ESEGUE LO STRUMENTO DA RIGA DI COMANDO (incarico 36): carica i valori del gioco, i
/// profili e il piano; gioca il tronco — ogni profilo per ogni seme — e ogni ramo di ogni bivio, in
/// parallelo sui nuclei della macchina; scrive i dati grezzi, una riga per anno, sempre nello stesso ordine.
public enum CorseDaRigaDiComando {
    public static let fileDeiDatiGrezzi = "corse.jsonl"

    struct Compito: Sendable {
        let profilo: Profilo
        let seme: UInt64
        let bivio: String?
        let ramo: String?
        let forzature: [Forzatura]
        var anni: Int? = nil
        var regni: Int = 1
    }

    /// Il riepilogo che lo strumento stampa: chiavi coi loro valori.
    public struct Riepilogo: Sendable {
        public let corse: Int
        public let righe: Int
        public let anniConViolazioni: Int
        public let corseFerme: Int
        public let errori: [String]
        public let secondi: Double
        public var testo: String {
            var righeDiTesto = [
                ["corse.corse=\(corse)", "righe=\(righe)", "anni_con_violazioni=\(anniConViolazioni)",
                 "corse_ferme=\(corseFerme)", "errori=\(errori.count)"].joined(separator: ","),
                "corse.secondi=" + String(format: "%.1f", secondi),
            ]
            for errore in errori { righeDiTesto.append("corse.errore=" + errore) }
            return righeDiTesto.joined(separator: "\n")
        }
    }

    /// Quanti compiti si giocano insieme prima di scriverne le righe: tiene la memoria ferma quando le
    /// corse sono moltissime, e l'ordine del file resta quello dei compiti.
    static let lotto = 512

    static func compiti(_ piano: Piano, profili: [Profilo]) -> [Compito] {
        let perNome = Dictionary(uniqueKeysWithValues: profili.map { ($0.identificatore, $0) })
        let delTronco = piano.profili.isEmpty ? profili : piano.profili.compactMap { perNome[$0] }
        var tutti: [Compito] = []
        for profilo in delTronco {
            for seme in 0..<piano.semi {
                tutti.append(Compito(profilo: profilo, seme: UInt64(seme), bivio: nil, ramo: nil, forzature: []))
            }
        }
        for bivio in piano.bivi {
            let suoi = bivio.profili.isEmpty ? delTronco : bivio.profili.compactMap { perNome[$0] }
            for profilo in suoi {
                for seme in 0..<(bivio.semi ?? piano.semi) {
                    for ramo in bivio.rami {
                        tutti.append(Compito(profilo: profilo, seme: UInt64(seme), bivio: bivio.identificatore,
                                             ramo: ramo.identificatore, forzature: ramo.forzature,
                                             anni: bivio.anni, regni: bivio.regni ?? 1))
                    }
                }
            }
        }
        return tutti
    }

    public static func esegui(cartellaValori: URL, profili fileDeiProfili: URL, piano fileDelPiano: URL,
                              uscita: URL) throws -> Riepilogo {
        let inizio = Date()
        let banco = try BancoDelleCorse(cartellaValori: cartellaValori)
        let profili = try FileDelBilanciamento.profili(da: fileDeiProfili)
        let piano = try FileDelBilanciamento.piano(da: fileDelPiano, profili: profili,
                                                   fronti: banco.valoriRegno.tuttiIFronti.map(\.identificatore))
        let tutti = compiti(piano, profili: profili)
        try FileManager.default.createDirectory(at: uscita, withIntermediateDirectories: true)
        let file = uscita.appendingPathComponent(fileDeiDatiGrezzi)
        FileManager.default.createFile(atPath: file.path, contents: nil)
        let maniglia = try FileHandle(forWritingTo: file)
        defer { try? maniglia.close() }
        let intestazione = IntestazioneDelleCorse(
            tipo: Self.tipoIntestazione, formato: DatiGrezzi.formato, modalita: banco.modalita.identificatore,
            versioneValori: banco.valori.versioneEffettiva, anni: piano.anni, semi: piano.semi,
            profili: (piano.profili.isEmpty ? profili.map(\.identificatore) : piano.profili),
            bivi: piano.bivi.map(\.identificatore), varianti: piano.varianti.map(\.rawValue), corse: tutti.count)
        maniglia.write(Data((try DatiGrezzi.riga(intestazione) + Self.aCapo).utf8))

        var righe = 0, conViolazioni = 0, ferme = 0
        var errori: [String] = []
        var da = 0
        while da < tutti.count {
            let lotto = Array(tutti[da..<min(da + Self.lotto, tutti.count)])
            let raccolta = Raccoglitore<Result<[AnnoDellaCorsa], Error>>(lotto.count)
            let motore = banco.motore
            InParallelo.esegui(lotto.count) { indice in
                let c = lotto[indice]
                raccolta.metti(Result { try motore.corri(profilo: c.profilo, seme: c.seme, anni: c.anni ?? piano.anni,
                                                        forzature: c.forzature, bivio: c.bivio, ramo: c.ramo,
                                                        varianti: piano.varianti, regni: c.regni) }, a: indice)
            }
            var testo = String()
            for (indice, esito) in raccolta.tutti().enumerated() {
                let c = lotto[indice]
                switch esito {
                case .success(let anni):
                    for anno in anni {
                        testo += try DatiGrezzi.riga(anno) + Self.aCapo
                        righe += 1
                        if !anno.violazioni.isEmpty { conViolazioni += 1 }
                    }
                    // Ferma è la corsa in cui una campagna non si è conclusa: quella dell'anno, o una dei suoi fronti.
                    if anni.last?.campagna?.conclusione == CampagnaASciami.ferma
                        || (anni.last?.fronti ?? []).contains(where: { $0.campagna.conclusione == CampagnaASciami.ferma && !$0.senzaDifesa }) {
                        ferme += 1
                    }
                case .failure(let errore):
                    errori.append([c.profilo.identificatore, String(c.seme), c.bivio ?? Self.tronco, c.ramo ?? Self.tronco,
                                   String(describing: errore)].joined(separator: ":"))
                case nil:
                    errori.append([c.profilo.identificatore, String(c.seme), Self.nonGiocata].joined(separator: ":"))
                }
            }
            maniglia.write(Data(testo.utf8))
            da += Self.lotto
        }
        return Riepilogo(corse: tutti.count, righe: righe, anniConViolazioni: conViolazioni, corseFerme: ferme,
                         errori: errori, secondi: Date().timeIntervalSince(inizio))
    }

    static let tipoIntestazione = "intestazione"
    static let aCapo = "\n"
    static let tronco = "tronco"
    static let nonGiocata = "non_giocata"
}

/// LA TRACCIA DI UNA CORSA (incarico 36): una corsa sola — un profilo, un seme — con ogni campagna scritta
/// riga per riga: l'apertura, ogni ordine delle due parti, ogni battaglia, la conclusione. È il modo di
/// leggere una partita simulata com'è andata, e di controllare che un profilo giochi come dichiara.
public enum TracciaDaRigaDiComando {
    public static func esegui(cartellaValori: URL, profili fileDeiProfili: URL, profilo nome: String, seme: UInt64,
                              anni: Int, varianti: [String] = []) throws -> String {
        let banco = try BancoDelleCorse(cartellaValori: cartellaValori)
        let profili = try FileDelBilanciamento.profili(da: fileDeiProfili)
        guard let profilo = profili.first(where: { $0.identificatore == nome }) else {
            throw FileDelBilanciamento.Errore.profiloIgnoto(nome)
        }
        return try banco.motore.corriConTraccia(profilo: profilo, seme: seme, anni: anni,
                                                varianti: varianti.compactMap(Variante.init(rawValue:)),
                                                conTraccia: true).traccia.joined(separator: "\n")
    }
}

/// LO SPECCHIO (incarico 36): la misura con cui si dice se un fronte è VINTO O PERSO IN PARTENZA. Una
/// campagna sola, su una mappa, con le STESSE forze per le due parti — estratte dal seme fra ciò che il regno
/// sa reclutare — e la STESSA condotta: l'avversario muove con la condotta del gioco, e il giocatore con la
/// medesima condotta, guardata dall'altra parte (`Profilo.Condotta.specchio`). In battaglia i due tattici
/// hanno lo stesso ufficiale e la stessa soglia di resa. Tolta l'abilità e tolte le forze, ciò che resta è
/// la mappa, con ciò che il gioco dà a una parte e non all'altra: il primo turno, e i vantaggi nascosti.
///
/// Una mappa è equilibrata se nessuna delle due parti vi vince quasi sempre (precisazione del titolare del
/// 27 dicembre 2026: «nessuna è vinta o persa in partenza, non che devono somigliarsi»). Non chiede che la
/// mappa sia simmetrica: chiede che l'esito non sia deciso dalla geografia.
public enum SpecchioDaRigaDiComando {
    public static let fileDeiDatiGrezzi = "specchio.jsonl"
    static let tipo = "specchio"
    static let profilo = "specchio"

    /// Una campagna a specchio: la riga dei dati grezzi.
    public struct Riga: Codable, Sendable {
        public var tipo: String
        public var mappa: String
        /// Da quale capo della mappa attacca il giocatore (incarico 37): «com_e», dal suo quartier generale;
        /// «capovolta», da quello che nel gioco è dell'avversario. Nullo nelle righe a condotta pari.
        public var orientamento: String?
        public var seme: UInt64
        public var forze: MisuraDelleForze
        public var campagna: CampagnaDellaCorsa
        public var violazioni: [String]
    }

    /// Le forze di una campagna a specchio, uguali per le due parti: da una a tre formazioni armate, fatte
    /// di ciò che le leve del regno danno, più la ricognizione e la formazione non armata con cui il regno
    /// comincia.
    static func forze(_ valoriRegno: ValoriRegno, sorte: Sorte) -> [FormazioneIniziale] {
        let leve: [(archetipo: IdentificatoreDati, atomi: Int)] = valoriRegno.voci.compactMap {
            if case .reclutaReparto(let archetipo, let atomi) = $0.effetto { return (archetipo, atomi) }
            return nil
        }
        var formazioni: [FormazioneIniziale] = []
        guard !leve.isEmpty else { return valoriRegno.forzeIniziali }
        let armate = 1 + sorte.indice(3, .patria, 0)
        for formazione in 0..<armate {
            var reparti: [FormazioneIniziale.RepartoDichiarato] = []
            for (posizione, leva) in leve.enumerated() {
                // La prima leva c'è sempre, da una a tre volte; le altre una volta su due, una o due volte.
                let volte = posizione == 0 ? 1 + sorte.indice(3, .inverno, formazione, posizione)
                                           : (sorte.accade(500, .inverno, formazione, posizione) ? 1 + sorte.indice(2, .guardia, formazione, posizione) : 0)
                if volte > 0 { reparti.append(.init(archetipo: leva.archetipo, atomi: leva.atomi * volte)) }
            }
            formazioni.append(FormazioneIniziale(categoria: CampagnaASciami.FormazioneArmata.categoria, composizione: reparti))
        }
        formazioni += valoriRegno.forzeIniziali.filter { $0.categoria != CampagnaASciami.FormazioneArmata.categoria }
        return formazioni
    }

    /// Il profilo a specchio: la condotta dell'avversario, e in battaglia il tattico con la stessa soglia
    /// di resa che il tattico dell'avversario ha davvero, vantaggio nascosto compreso.
    static func profiloASpecchio(_ banco: BancoDelleCorse) -> Profilo {
        var resa: Int? = nil
        if let uffId = banco.campagna.modello.ufficialeAvversario, let ufficiale = banco.valori.ufficiali[uffId] {
            let suo = TatticoBattaglia(motore: MotoreBattaglia(valori: banco.valori), ufficiale: ufficiale, parte: .avversario)
            let soglia = suo.sogliaDiResa
            resa = soglia >= .uno ? 0 : Int(soglia.grezzo * 1000 / Scalato.fattore)
        }
        return Profilo(identificatore: Self.profilo,
                       regno: .init(fronte: .rotazione, inPatria: .nessuno, leve: .tutte, quandoSpende: .distribuito,
                                    addestra: false, mantiene: true),
                       campagna: .init(condotta: .specchio, entra: true, evita: false, guardie: 0, armate: nil, riprende: true,
                                       ritirata: nil, riordina: false, esplora: true, imbosca: true, esitazione: 0,
                                       giornateDiOrdini: nil),
                       battaglia: .init(stile: .tattico, resaAllePerdite: resa),
                       errori: .nessuno)
    }

    // MARK: - Lo specchio dai due capi (incarico 37)

    static let comE = "com_e"
    static let capovolta = "capovolta"
    static let suffissoDellaCapovolta = "_capovolta"
    static let tipoACondottaPari = "condotta_pari"

    /// LA MAPPA CAPOVOLTA: le righe rovesciate, e i due quartieri generali scambiati di parte, sicché il
    /// giocatore parte dal capo che nel gioco è dell'avversario e trova davanti il terreno che nel gioco ha
    /// alle spalle. Tutto il resto — terreni, strade, strettoia — è la stessa mappa.
    static func capovolta(_ mappa: DefinizioneMappa, righe: Int) throws -> DefinizioneMappa {
        guard var campi = try JSONSerialization.jsonObject(with: JSONEncoder().encode(mappa)) as? [String: Any] else { return mappa }
        func rovescia(_ posizione: Any?) -> Any? {
            guard var p = posizione as? [String: Any], let riga = p[chiaveRiga] as? Int else { return posizione }
            p[chiaveRiga] = righe + 1 - riga
            return p
        }
        campi[chiaveIdentificatore] = mappa.identificatore + suffissoDellaCapovolta
        campi[chiaveCaselle] = (campi[chiaveCaselle] as? [Any] ?? []).map { rovescia($0) as Any }
        if let strettoia = campi[chiaveStrettoia], !(strettoia is NSNull) { campi[chiaveStrettoia] = rovescia(strettoia) }
        if let sito = campi[chiavePiazzaforte], !(sito is NSNull) { campi[chiavePiazzaforte] = rovescia(sito) }
        if var qg = campi[chiaveQuartieriGenerali] as? [String: Any] {
            let giocatore = rovescia(qg[Parte.avversario.rawValue]), avversario = rovescia(qg[Parte.giocatore.rawValue])
            qg[Parte.giocatore.rawValue] = giocatore
            qg[Parte.avversario.rawValue] = avversario
            campi[chiaveQuartieriGenerali] = qg
        }
        return try JSONDecoder().decode(DefinizioneMappa.self, from: JSONSerialization.data(withJSONObject: campi))
    }
    static let chiaveRiga = "riga"
    static let chiaveIdentificatore = "identificatore"
    static let chiaveCaselle = "caselle"
    static let chiaveStrettoia = "strettoia"
    static let chiavePiazzaforte = "piazzaforte"
    static let chiaveQuartieriGenerali = "quartier_generali"

    /// Il banco con, accanto a ogni mappa, la sua capovolta.
    static func conLeCapovolte(_ banco: BancoDelleCorse, mappe: [String]) throws -> BancoDelleCorse {
        var tutte = banco.valoriCampagna.mappe
        for nome in mappe {
            guard let mappa = tutte[nome], let formato = banco.valoriCampagna.formatiMappa[mappa.formato] else { continue }
            let rovesciata = try capovolta(mappa, righe: formato.righe)
            tutte[rovesciata.identificatore] = rovesciata
        }
        let v = banco.valoriCampagna
        return BancoDelleCorse(banco, valoriCampagna: ValoriCampagna(
            formatiMappa: v.formatiMappa, mappe: tutte, nomiGruppi: v.nomiGruppi, marcia: v.marcia,
            conoscenza: v.conoscenza, condotta: v.condotta, ricognizione: v.ricognizione, presa: v.presa,
            stratega: v.stratega, viveri: v.viveri, meteo: v.meteo, feriti: v.feriti, fortezza: v.fortezza, macchine: v.macchine))
    }

    /// IL PROFILO DI CHI ATTACCA, per lo specchio dai due capi: riunisce l'esercito in un gruppo, marcia
    /// dritto sul quartier generale avversario ed entra, senza guardia e senza esitare. In battaglia ha la
    /// soglia di resa che il tattico dell'avversario ha davvero. Non è una persona: è il metro con cui si
    /// misura quanto pesa il capo della mappa da cui si parte.
    static func profiloDiChiAttacca(_ banco: BancoDelleCorse) -> Profilo {
        var profilo = profiloASpecchio(banco)
        profilo.identificatore = Self.attaccante
        profilo.campagna.condotta = .dritta
        profilo.campagna.armate = 1
        profilo.campagna.riprende = false
        profilo.campagna.imbosca = false
        return profilo
    }
    static let attaccante = "attaccante"

    /// L'ufficiale che comanda il fronte di quella mappa, capovolta o no.
    static func ufficiale(_ banco: BancoDelleCorse, mappa: String) -> IdentificatoreDati? {
        let nome = mappa.hasSuffix(suffissoDellaCapovolta) ? String(mappa.dropLast(suffissoDellaCapovolta.count)) : mappa
        return banco.valoriRegno.tuttiICampi.first { $0.mappa == nome }.flatMap { banco.valoriRegno.ufficiale(del: $0.identificatore) }
    }

    /// UNA CAMPAGNA DAI DUE CAPI: le stesse forze alle due parti, il giocatore che attacca col profilo di chi
    /// attacca, l'avversario che difende col suo stratega e con l'ufficiale di quel fronte; sulla mappa com'è
    /// oppure capovolta.
    static func giocaDaUnCapo(_ banco: BancoDelleCorse, mappa: String, seme: UInt64, capovolta: Bool) throws -> Riga {
        let sorte = Sorte(seme: seme)
        let dichiarate = forze(banco.valoriRegno, sorte: sorte)
        let mie = try ForzeDelRegno.iniziali(dichiarate, nomi: banco.valoriRegno.nomiDelleUnita)
        let sue = try ForzeDelRegno.iniziali(dichiarate, nomi: ForzeDelRegno.nomiInterni(dichiarate.count))
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: ScenarioCampagna(mappa: capovolta ? mappa + suffissoDellaCapovolta : mappa, gruppiGiocatore: []),
            forze: mie, avversarie: sue,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: banco.valoriRegno.giornatePerStagione),
            valori: banco.valoriCampagna,
            edizione: banco.valoriCampagna.stratega == nil ? nil : RegoleDiCampagna.edizioneCorrente,
            ufficiale: ufficiale(banco, mappa: mappa))
        let giocata = try banco.campagna.gioca(scenario: scenario, profilo: profiloDiChiAttacca(banco), sorte: sorte, anno: 1,
                                               limiteGiornate: banco.valoriRegno.giornateOperative + 1)
        return Riga(tipo: Self.tipo, mappa: mappa, orientamento: capovolta ? Self.capovolta : Self.comE, seme: seme,
                    forze: banco.modalita.misura(mie), campagna: giocata.campagna, violazioni: giocata.violazioni.sorted())
    }

    public static func esegui(cartellaValori: URL, campagne: Int, mappe: [String], uscita: URL) throws -> String {
        let base = try BancoDelleCorse(cartellaValori: cartellaValori)
        let scelte = mappe.isEmpty ? base.valoriRegno.tuttiICampi.map(\.mappa) : mappe
        let banco = try conLeCapovolte(base, mappe: scelte)
        let profilo = profiloASpecchio(banco)
        // Tre campagne per mappa e per seme: dai due capi, e a condotta pari.
        struct Compito: Sendable { let mappa: String; let seme: UInt64; let specie: Int }
        var tutti: [Compito] = []
        for mappa in scelte { for seme in 0..<campagne { for specie in 0..<3 { tutti.append(Compito(mappa: mappa, seme: UInt64(seme), specie: specie)) } } }
        let compiti = tutti
        let raccolta = Raccoglitore<Result<Riga, Error>>(compiti.count)
        InParallelo.esegui(compiti.count) { indice in
            let c = compiti[indice]
            raccolta.metti(Result {
                switch c.specie {
                case 0: return try giocaDaUnCapo(banco, mappa: c.mappa, seme: c.seme, capovolta: false)
                case 1: return try giocaDaUnCapo(banco, mappa: c.mappa, seme: c.seme, capovolta: true)
                default:
                    var riga = try gioca(banco, profilo: profilo, mappa: c.mappa, seme: c.seme)
                    riga.tipo = Self.tipoACondottaPari
                    return riga
                }
            }, a: indice)
        }
        var testo = String()
        var conclusioni: [String: Int] = [:]
        var errori = 0
        for esito in raccolta.tutti() {
            guard case .success(let riga) = esito else { errori += 1; continue }
            testo += try DatiGrezzi.riga(riga) + CorseDaRigaDiComando.aCapo
            let chiave = [riga.mappa, riga.orientamento ?? riga.tipo, riga.campagna.conclusione,
                          riga.campagna.vincitore ?? Self.nessuno].joined(separator: "|")
            conclusioni[chiave, default: 0] += 1
        }
        try FileManager.default.createDirectory(at: uscita, withIntermediateDirectories: true)
        try testo.write(to: uscita.appendingPathComponent(fileDeiDatiGrezzi), atomically: true, encoding: .utf8)
        var righe = ["specchio.campagne_per_mappa=\(campagne),mappe=\(scelte.count),errori=\(errori)",
                     "mappa|misura|conclusione|vincitore|campagne"]
        for chiave in conclusioni.keys.sorted() { righe.append(chiave + "|" + String(conclusioni[chiave] ?? 0)) }
        return righe.joined(separator: "\n")
    }
    static let nessuno = "nessuno"

    /// LA TRACCIA DI UNA CAMPAGNA A SPECCHIO (incarico 37): una mappa, un seme, ogni ordine delle due parti
    /// riga per riga. Serve a leggere da dove viene uno scarto fra le due parti, giornata per giornata.
    public static func traccia(cartellaValori: URL, mappa: String, seme: UInt64) throws -> String {
        let banco = try BancoDelleCorse(cartellaValori: cartellaValori)
        return try gioca(banco, profilo: profiloASpecchio(banco), mappa: mappa, seme: seme, conTraccia: true)
            .traccia.joined(separator: CorseDaRigaDiComando.aCapo)
    }

    /// Una campagna a specchio su una mappa.
    static func gioca(_ banco: BancoDelleCorse, profilo: Profilo, mappa: String, seme: UInt64) throws -> Riga {
        try gioca(banco, profilo: profilo, mappa: mappa, seme: seme, conTraccia: false).riga
    }

    static func gioca(_ banco: BancoDelleCorse, profilo: Profilo, mappa: String, seme: UInt64,
                      conTraccia: Bool) throws -> (riga: Riga, traccia: [String]) {
        let sorte = Sorte(seme: seme)
        let dichiarate = forze(banco.valoriRegno, sorte: sorte)
        let mie = try ForzeDelRegno.iniziali(dichiarate, nomi: banco.valoriRegno.nomiDelleUnita)
        let sue = try ForzeDelRegno.iniziali(dichiarate, nomi: ForzeDelRegno.nomiInterni(dichiarate.count))
        // Le regole di oggi, con lo stesso ufficiale per le due parti: fra quelli che comandano un fronte, il
        // più incline all'attacco, su ogni mappa. Lo specchio misura la mappa, e una mappa si misura con chi
        // la attraversa: due ufficiali prudenti non si muoverebbero, su qualunque mappa.
        let ufficiale = banco.valoriRegno.avversari.ufficiali.map(\.ufficiale)
            .compactMap { banco.valori.ufficiali[$0] }
            .max { ($0.propensioneAttacco, $1.identificatore) < ($1.propensioneAttacco, $0.identificatore) }?.identificatore
        let scenario = try PonteRegnoCampagna.scenario(
            delFronte: ScenarioCampagna(mappa: mappa, gruppiGiocatore: []), forze: mie, avversarie: sue,
            calendario: CalendarioDiCampagna(anno: 1, giornatePerStagione: banco.valoriRegno.giornatePerStagione),
            valori: banco.valoriCampagna,
            edizione: banco.valoriCampagna.stratega == nil ? nil : RegoleDiCampagna.edizioneCorrente,
            ufficiale: ufficiale)
        let giocata = try banco.campagna.gioca(scenario: scenario, profilo: profilo, sorte: sorte, anno: 1,
                                               limiteGiornate: banco.valoriRegno.giornateOperative + 1,
                                               conTraccia: conTraccia)
        return (Riga(tipo: Self.tipo, mappa: mappa, orientamento: nil, seme: seme, forze: banco.modalita.misura(mie),
                     campagna: giocata.campagna, violazioni: giocata.violazioni.sorted()), giocata.traccia)
    }
}
