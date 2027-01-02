import Foundation
import Dati

/// Identificatore stabile di un gruppo, assegnato dal Motore in modo deterministico
/// (05 §2.8): contatore nello stato, mai valori casuali né orologio.
public struct IdGruppo: Hashable, Codable, Sendable, Comparable, CustomStringConvertible {
    public let numero: Int
    public init(_ numero: Int) { self.numero = numero }
    public static func < (a: IdGruppo, b: IdGruppo) -> Bool { a.numero < b.numero }
    public var description: String { "gruppo-\(numero)" }
}

/// La marcia di più giorni in corso per un gruppo (01 §5.6.3.3). Finché non ha
/// compiuto i giorni necessari il gruppo resta nella casella di partenza — che è la
/// sua `posizione` — e questo stato porta soltanto la destinazione e il conto dei
/// giorni. NON esiste alcuno stato intermedio fra due caselle: la posizione è sempre
/// una casella reale, e i giorni compiuti sono sempre minori di quelli totali,
/// perché nel momento in cui li eguagliano la marcia si compie e il gruppo si muove
/// (`MotoreCampagna.risolviFineGiornata`).
public struct MarciaInCorso: Hashable, Codable, Sendable {
    /// La casella adiacente verso cui il gruppo marcia (01 §5.6.3.1): mai un percorso.
    public let destinazione: Cella
    /// I giorni necessari allo scatto, calcolati alla conferma e conservati: il
    /// costo non si ricalcola mentre la marcia procede (RDA-75).
    public let giorniTotali: Int
    /// I giorni già spesi. Cresce di uno a ogni chiusura di giornata, per saturazione
    /// a `giorniTotali` (dove la marcia si compie). Invariante: `0 ..< giorniTotali`.
    public var giorniCompiuti: Int

    public init(destinazione: Cella, giorniTotali: Int, giorniCompiuti: Int) {
        self.destinazione = destinazione
        self.giorniTotali = giorniTotali
        self.giorniCompiuti = giorniCompiuti
    }

    /// I giorni ancora mancanti, che il gioco dichiara (01 §5.6.3.3): la grandezza di
    /// origine, quella che chi ascolta riceve. Sempre positiva mentre la marcia è in
    /// corso, perché a zero la marcia si è già compiuta.
    public var giorniMancanti: Int { giorniTotali - giorniCompiuti }
}

/// Un reparto che compone un gruppo di campagna (01 §5.6.0): un archetipo e il
/// numero di atomi che vi sono schierati. È l'unità INTERA su cui lavora la
/// divisione (01 §5.6.0.2): «la divisione lavora su reparti interi e non sui
/// singoli atomi».
///
/// Il volume che ne discende (`MotoreCampagna.volume`) è la STESSA grandezza del
/// volume di battaglia, non una grandezza omonima: 01 §3.4.4 dichiara «il volume è
/// il parametro unico da cui dipendono tanto il costo di schieramento quanto la
/// velocità di marcia della colonna» ed è «unico e stabile per archetipo». Il
/// numero letto è lo stesso campo dell'archetipo, `volume_per_atomo`, che in
/// battaglia misura l'ingombro manovrabile (01 §9.5.0.2) e in campagna la
/// lunghezza della colonna (01 §5.6.3). Il budget di manovra della battaglia
/// (`BilancioVolume`) è invece un'altra cosa e conserva il proprio nome: qui non
/// entra. L'accertamento è dichiarato in RDA.
public struct Reparto: Hashable, Codable, Sendable {
    /// La chiave dell'archetipo nei dati di battaglia (01 §3.4): da esso si legge
    /// `volume_per_atomo`. Un archetipo ignoto è respinto dalla fabbrica.
    public let archetipo: IdentificatoreDati
    /// Il numero di atomi del reparto. Sempre positivo: un reparto senza atomi non
    /// esiste, e la fabbrica lo respinge (invariante «nessun gruppo vuoto»).
    public let atomi: Int
    /// Il MIGLIORAMENTO che il reparto porta (01 §4.13; incarico 31): la chiave di un addestramento
    /// mirato ricevuto in patria, che in battaglia ne accresce le prestazioni. Nullo per il reparto
    /// ordinario, e allora OMESSO dalla codifica, sicché scenari, esiti e giornali scritti prima
    /// restano identici al byte (RDA-113).
    public let miglioramento: IdentificatoreDati?
    /// L'ANNO DI LEVA (incarico 31): l'anno del regno in cui il reparto è stato reclutato. Serve al
    /// regno, che quando il denaro non basta al mantenimento scioglie per primi i reparti reclutati
    /// per ultimi (01 §4.14.1.1); sul fronte e in battaglia non ha alcun effetto, lo si porta
    /// soltanto. Nullo per i reparti delle campagne di prova e per quelli con cui il regno comincia
    /// — i più anziani —, e allora omesso dalla codifica.
    public let leva: Int?
    /// LA RIPARTIZIONE IN SCIAMI (01 §4.8, §4.9; incarico 33): le taglie degli sciami in cui gli atomi del
    /// reparto sono organizzati, dalla più grande. Lo stato conserva il totale di atomi e, separatamente,
    /// gli sciami formati: non la sola somma degli sciami. Ciò che la ripartizione non copre sono i resti
    /// (01 §4.10). NULLA per il reparto che non ha ricevuto una ridistribuzione esplicita, i cui atomi si
    /// raggruppano da sé nell'assetto più piccolo disponibile (01 §4.11) — ogni reparto nato prima
    /// dell'incarico 33 —, e allora omessa dalla codifica e dall'impronta. Quale ripartizione valga la dice
    /// `RegoleDegliAssetti.effettiva`, che scarta quella non più ammessa.
    public let ripartizione: [Int]?

    public init(archetipo: IdentificatoreDati, atomi: Int,
                miglioramento: IdentificatoreDati? = nil, leva: Int? = nil, ripartizione: [Int]? = nil) {
        self.archetipo = archetipo; self.atomi = atomi
        self.miglioramento = miglioramento; self.leva = leva
        self.ripartizione = ripartizione
    }

    /// Lo stesso reparto con un altro numero di atomi: ciò che lo distingue — archetipo,
    /// miglioramento, anno di leva — resta. La ripartizione no: era di quegli atomi, e con un totale
    /// diverso il reparto torna a raggrupparsi da sé (01 §4.11).
    public func con(atomi: Int) -> Reparto {
        Reparto(archetipo: archetipo, atomi: atomi, miglioramento: miglioramento, leva: leva,
                ripartizione: atomi == self.atomi ? ripartizione : nil)
    }

    /// Lo stesso reparto con un altro miglioramento, o senza.
    public func con(miglioramento: IdentificatoreDati?) -> Reparto {
        Reparto(archetipo: archetipo, atomi: atomi, miglioramento: miglioramento, leva: leva,
                ripartizione: ripartizione)
    }

    /// Lo stesso reparto con un'altra ripartizione in sciami, o col raggruppamento automatico.
    public func con(ripartizione: [Int]?) -> Reparto {
        Reparto(archetipo: archetipo, atomi: atomi, miglioramento: miglioramento, leva: leva,
                ripartizione: ripartizione)
    }

    /// La SPECIE del reparto: ciò che lo distingue dagli altri reparti dello stesso gruppo — archetipo,
    /// miglioramento, anno di leva (S29d). Due reparti della stessa specie sono, nei totali, uno solo.
    public struct Specie: Hashable, Sendable {
        public let archetipo: IdentificatoreDati
        public let miglioramento: IdentificatoreDati?
        public let leva: Int?
        public init(archetipo: IdentificatoreDati, miglioramento: IdentificatoreDati?, leva: Int?) {
            self.archetipo = archetipo; self.miglioramento = miglioramento; self.leva = leva
        }
    }
    public var specie: Specie { Specie(archetipo: archetipo, miglioramento: miglioramento, leva: leva) }
}

/// La CATEGORIA di una formazione sulla mappa di campagna (01 §5.2): tre e soltanto
/// tre — gruppi armati capaci di combattere, formazioni di ricognizione (esploratori),
/// formazioni non armate (catene di approvvigionamento e simili). Non è un'etichetta
/// accanto al gruppo ma un tipo con valore associato, sicché uno stato impossibile — un
/// gruppo armato con un carico da saccheggiare, un esploratore senza competenza — non è
/// rappresentabile e non solo sconsigliato.
///
/// La competenza dell'esploratore (01 §5.4.2, personale formato) è la grandezza da cui
/// discende DETERMINISTICAMENTE l'esito della ricognizione e del sabotaggio (01 §5.4,
/// §5.10.2): nessuna estrazione, il caso resta confinato al proprio perimetro (01 §12).
/// Il carico e la soglia di protezione della formazione non armata (01 §5.10.2) sono ciò
/// che il sabotaggio disperde e ciò che l'esploratore deve raggiungere per riuscirvi.
public enum CategoriaFormazione: Hashable, Codable, Sendable {
    /// Gruppo armato, capace di combattere (01 §5.2). La categoria ordinaria e, come
    /// tale, quella che la codifica dello scenario e l'impronta OMETTONO quando ricorre:
    /// gli scenari e i salvataggi scritti prima di questa unità restano identici al byte
    /// (RDA-113, e la stessa disciplina dei gruppi avversari omessi se vuoti).
    case armato
    /// Formazione di ricognizione, esploratori (01 §5.2): porta la propria COMPETENZA
    /// (01 §5.4.2). Non innesca mai una battaglia (01 §5.4.1) e non è soggetta al taglio
    /// del rifornimento (01 §5.15).
    case ricognizione(competenza: Int)
    /// Formazione non armata, catena di approvvigionamento e simili (01 §5.2): porta un
    /// CARICO e una SOGLIA DI PROTEZIONE dichiarata (01 §5.10.2). Non combatte, non
    /// esplora, non si mette in agguato; è bersaglio di sabotaggio e di studio approfondito.
    case nonArmata(carico: Int, sogliaProtezione: Int)

    /// Vero se è un esploratore.
    public var eRicognizione: Bool { if case .ricognizione = self { return true } else { return false } }
    /// Vero se è una formazione non armata.
    public var eNonArmata: Bool { if case .nonArmata = self { return true } else { return false } }
    /// Vero se è un gruppo armato.
    public var eArmata: Bool { if case .armato = self { return true } else { return false } }

    /// La competenza dell'esploratore, o nil per le altre categorie.
    public var competenza: Int? { if case .ricognizione(let c) = self { return c } else { return nil } }
    /// La soglia di protezione della formazione non armata, o nil per le altre.
    public var sogliaProtezione: Int? { if case .nonArmata(_, let s) = self { return s } else { return nil } }
    /// Il carico della formazione non armata, o nil per le altre.
    public var carico: Int? { if case .nonArmata(let c, _) = self { return c } else { return nil } }

    /// La chiave del TERMINE che nomina la categoria dell'occupante nell'annuncio
    /// (00 §14.1). Non è un termine nuovo del vocabolario chiuso di 02 §4.4.5 — che non
    /// contiene un insieme di categorie di formazione — ma un'etichetta composta dai
    /// termini del consolidato 01 §5.2, gemella di `casella.occupante_avversario` (S18):
    /// il segno disegnato e questo annuncio devono coincidere (prima correzione, incarico
    /// 19), e da qui discendono entrambi.
    public var chiaveCategoria: String {
        switch self {
        case .armato: return "categoria.gruppo_armato"
        case .ricognizione: return "categoria.ricognizione"
        case .nonArmata: return "categoria.non_armata"
        }
    }

    /// Un esemplare per ciascun caso, in ordine fisso, per le prove che pretendono che
    /// ogni categoria abbia il proprio termine e il proprio segno (come gli altri
    /// `casiDiRiferimento`).
    public static let casiDiRiferimento: [CategoriaFormazione] = [
        .armato, .ricognizione(competenza: 1), .nonArmata(carico: 1, sogliaProtezione: 1),
    ]
}

/// Un gruppo sulla mappa di campagna (01 §5.6.0): l'oggetto che dispone di
/// un'azione al giorno. Porta l'identità, il nome, la posizione, l'azione spesa,
/// l'eventuale marcia lunga in corso e la COMPOSIZIONE in reparti da cui discende
/// il volume (01 §5.6.0, §5.6.3); provviste e imboscata appartengono alle unità
/// successive.
public struct Gruppo: Hashable, Codable, Sendable {
    public let id: IdGruppo
    public let parte: Parte
    /// La chiave del nome, presa dall'elenco chiuso e ordinato dei dati
    /// (01 §5.6.0.4): breve, stabile, conservata per tutta l'esistenza del gruppo.
    /// Il nome parlato lo risolve il pacchetto dei testi, perché è testo (00 §14.1).
    /// Vive nello stato e non si ricalcola dall'elenco: un gruppo conserva il
    /// proprio nome anche se l'elenco dei dati cambia.
    public let nome: IdentificatoreDati
    public var posizione: Cella
    /// La composizione del gruppo (01 §5.6.0): i reparti di cui è fatto. Mai vuota
    /// — un gruppo senza reparti non esiste (01 §5.6.0.2, invariante `gruppoVuoto`).
    /// È `var` perché la divisione stacca reparti interi e la riunione li fonde
    /// (01 §5.6.0.2, §5.6.0.3, unità successiva). Il volume NON è un campo qui: è
    /// derivato dai reparti e dagli archetipi (`MotoreCampagna.volume`), sicché non
    /// può divergere dalla composizione — la sola via che rende impossibile lo stato
    /// sbagliato dell'invariante «il volume è la somma di ciò che lo compone».
    public var composizione: [Reparto]
    /// La CATEGORIA della formazione (01 §5.2): gruppo armato, ricognizione o non armata.
    /// Non muta nella vita del gruppo — un esploratore non diventa una colonna — e porta
    /// con sé ciò che la categoria richiede (competenza; carico e soglia). Da essa
    /// dipendono le azioni ammesse (01 §5.6.8.1), l'esenzione dal taglio (01 §5.15) e il
    /// segno sulla mappa (prima correzione, incarico 19). L'esploratore e la formazione
    /// non armata nascono dalla divisione conservando la categoria del gruppo di origine.
    public let categoria: CategoriaFormazione
    /// Vero se l'azione della giornata è stata spesa DAL GIOCATORE (01 §5.6). Un
    /// gruppo in marcia lunga ha l'azione consumata ma non spesa dal giocatore nei
    /// giorni successivi all'ordine (02 §6.5.1.2): per quei giorni `azioneSpesa` è
    /// falsa e `marcia` non nulla, e a distinguerli serve `marcia`, non `azioneSpesa`.
    public var azioneSpesa: Bool
    /// La marcia di più giorni in corso, se il gruppo ne ha una (01 §5.6.3.3).
    public var marcia: MarciaInCorso?
    /// I turni CONSECUTIVI in cui il gruppo ha operato con il rifornimento tagliato,
    /// da zero a due (01 §5.2.2.4): oltre il secondo non può proseguire e deve
    /// fermarsi. È il conteggio della mancanza di provviste, distinto per invariante
    /// da quello della marcia forzata.
    public var turniSenzaProvviste: Int
    /// I turni di SOSTA di rifornimento ancora dovuti, da zero a due (01 §5.2.2.4):
    /// finché è maggiore di zero il gruppo non può marciare, e ogni sosta lo riduce.
    public var sostaDovuta: Int
    /// I turni consecutivi di marcia forzata: SEPARATO da `turniSenzaProvviste`
    /// perché i due malus si cumulano e i loro conteggi restano distinti (01 §5.2.2.5).
    /// Predisposto e non ancora alimentato: la marcia forzata è materia successiva, e
    /// oggi questo campo resta a zero (dichiarato nel resoconto).
    public var turniMarciaForzata: Int
    /// Vero se il gruppo — armato — è APPOSTATO con l'ordine di imboscata OGGI (01 §5.11).
    /// L'imboscata è un'AZIONE di giornata come le altre e ne CONSUMA l'azione (01 §5.6.0.5,
    /// §5.6.8.1; decisione del titolare, incarico 21): non è più uno stato che dura. Si azzera
    /// all'apertura della giornata come `azioneSpesa`, e va RINNOVATO ogni giornata perché il
    /// gruppo resti appostato — «un ordine da ripetere, non uno stato che prosegue da sé». Se un
    /// gruppo armato avversario entra nella casella, l'imboscata scatta alla risoluzione di fine
    /// giornata (01 §5.6.11), PRIMA dell'azzeramento. Finché è appostato, la sua casella non è
    /// confermata per l'avversario (l'occultamento, §5.11.1): la conoscenza dell'altra parte vi
    /// retrocede da confermato. Solo un gruppo armato lo porta (invariante).
    public var ordineImboscata: Bool
    /// I GIORNI DI VIVERI che restano al gruppo (01 §5.6.5; progetto d'insieme §7.8; incarico 39; RDA-225).
    /// Nullo finché il gruppo è rifornito — nella propria metà della mappa o in una zona di rifornimento —,
    /// e allora omesso dalla codifica e dall'impronta: ha i giorni della sua autonomia, per intero. Oltre la
    /// portata della catena è il conto di ciò che gli resta, e scende di uno a ogni giornata chiusa là;
    /// a zero il gruppo è senza provviste (`turniSenzaProvviste`). Sempre nullo nelle campagne nate prima
    /// della terza edizione delle regole, che proseguono senza viveri (00 §15).
    public var viveri: Int?
    /// L'ULTIMO PASSO del gruppo (incarico 40; progetto d'insieme §5.3): serve al solo stratega avversario, che
    /// senza di esso poteva disfare ogni giorno la marcia del giorno prima (S37i). Lo portano i gruppi armati
    /// avversari delle campagne della quarta edizione; nullo per tutti gli altri, e allora omesso dalla codifica e
    /// dall'impronta. Una battaglia lo cancella.
    public var ultimoPasso: UltimoPasso?
    /// DA QUANDO IL GRUPPO È NASCOSTO (progetto d'insieme §7.4; incarico 41; RDA-239): la giornata del primo ordine
    /// d'agguato della fila in corso. L'altra parte non lo vede dalla giornata DOPO, finché l'ordine si rinnova:
    /// nella giornata in cui lo dà decide ancora su ciò che vedeva all'apertura. Si perde all'apertura che segue
    /// una giornata senza l'ordine, con una marcia compiuta e con una battaglia. Nullo per chi non è in agguato e
    /// nelle campagne nate prima della quinta edizione, e allora omesso dalla codifica e dall'impronta.
    public var nascostoDal: Int?
    /// LA GIORNATA IN CUI IL GRUPPO SI È STACCATO da un altro (01 §5.6.0.2; progetto d'insieme §7.4; incarico 41):
    /// quel giorno l'altra parte, che decide su ciò che vedeva all'apertura, non sa ancora che esiste. Si perde
    /// con l'apertura seguente; nullo per ogni altro gruppo, e allora omesso.
    public var distaccatoIl: Int?
    /// DA QUANDO LA POSTAZIONE È RINFORZATA (01 §5.14.1; incarico 42; RDA-249): la giornata in cui il gruppo vi ha
    /// lavorato. Ripara dalla giornata DOPO, e finché il gruppo non si sposta: nessun altro ne trae vantaggio (01
    /// §5.14.1.1). Nullo per chi non l'ha fatto e prima della sesta edizione, e allora omesso.
    public var rinforzatoDal: Int?
    /// LE MACCHINE del gruppo (01 §5.7.1; incarico 43): nullo per chi non ne ha o le ha come nuove, e allora omesso.
    public var macchine: MacchineDelGruppo?
    /// LA FORTEZZA DI CUI IL GRUPPO È LA GUARNIGIONE (01 §5.14.3.1; incarico 42; RDA-250), detta con la sua casella: il
    /// gruppo esiste soltanto finché la battaglia in cui combatte non è conclusa. Nullo per ogni altro, e allora omesso.
    public var dellaFortezza: Cella?

    /// La casella lasciata con l'ultima marcia compiuta, la giornata in cui la marcia si è compiuta, e la giornata
    /// dell'ultimo RIPENSAMENTO: la marcia che riportò il gruppo dove stava prima della precedente. Il ripensamento
    /// resta anche dopo passi diversi — uno a destra, il ritorno, uno a sinistra, il ritorno è lo stesso andare e
    /// venire —; nullo, e omesso, per chi non ha ancora ripensato.
    public struct UltimoPasso: Hashable, Codable, Sendable {
        public let lasciata: Cella
        public let giorno: Int
        public let ripensatoIl: Int?
        public init(lasciata: Cella, giorno: Int, ripensatoIl: Int? = nil) {
            self.lasciata = lasciata; self.giorno = giorno; self.ripensatoIl = ripensatoIl
        }
    }

    public init(id: IdGruppo, parte: Parte, nome: IdentificatoreDati,
                posizione: Cella, composizione: [Reparto],
                categoria: CategoriaFormazione = .armato,
                azioneSpesa: Bool, marcia: MarciaInCorso? = nil,
                turniSenzaProvviste: Int = 0, sostaDovuta: Int = 0, turniMarciaForzata: Int = 0,
                ordineImboscata: Bool = false, viveri: Int? = nil) {
        self.id = id; self.parte = parte; self.nome = nome
        self.posizione = posizione; self.composizione = composizione
        self.categoria = categoria
        self.azioneSpesa = azioneSpesa; self.marcia = marcia
        self.turniSenzaProvviste = turniSenzaProvviste; self.sostaDovuta = sostaDovuta
        self.turniMarciaForzata = turniMarciaForzata
        self.ordineImboscata = ordineImboscata
        self.viveri = viveri
    }

    /// Il numero totale di atomi del gruppo: la somma sui reparti. Serve alla
    /// riunione per stabilire «il maggiore dei due» (01 §5.6.0.4) senza gli
    /// archetipi, e al confronto della divisione.
    public var atomiTotali: Int { composizione.reduce(0) { $0 + $1.atomi } }

    /// Vero se il gruppo è impegnato in una marcia lunga.
    public var inMarcia: Bool { marcia != nil }

    /// Vero se il gruppo ha concluso la propria giornata, sia per averla spesa — l'imboscata
    /// compresa, che ora CONSUMA l'azione ponendo `azioneSpesa` (incarico 21) — sia perché una
    /// marcia lunga gliela consuma senza comando del giocatore. È il criterio della chiusura
    /// automatica (01 §5.6.0.6) e dell'esclusione dal salto e dal rotore. L'ordine di imboscata
    /// NON compare più qui: non è più uno stato che dura oltre la giornata, ma un'azione che si
    /// rinnova e che conclude la giornata attraverso `azioneSpesa` (§5.6.8.1). È la modifica che
    /// scioglie la non terminazione del banco (incarico 20): un gruppo appostato torna in attesa
    /// il mattino dopo — la giornata non può più riaprirsi all'infinito.
    public var haConclusoLaGiornata: Bool { azioneSpesa || inMarcia }

    /// Lo stato che il gruppo dichiara quando lo si incontra (01 §5.16.1, 02 §4.4.1.1).
    /// La marcia lunga porta con sé i giorni mancanti (02 §4.4.5, termine chiuso
    /// `gruppo.in_marcia` con il plurale sui giorni), e precede gli altri stati perché è
    /// la condizione più informativa; l'agguato la segue, perché non è deducibile dal
    /// fatto che il gruppo sia fermo (01 §5.16.1, 02 §6.5.3, termine chiuso «in agguato»).
    public var statoDichiarato: StatoGruppo {
        if let marcia { return .inMarcia(giorniMancanti: marcia.giorniMancanti) }
        if ordineImboscata { return .inAgguato }
        // Chi ieri era in agguato e oggi attende un ordine è ancora nascosto (incarico 41): chi ascolta deve
        // saperlo prima di scegliere, perché un ordine diverso lo rivela.
        if !azioneSpesa, nascostoDal != nil { return .inAttesaNascosto }
        return azioneSpesa ? .haAgito : .inAttesa
    }

    /// Vero se il gruppo è un esploratore, esente dal taglio del rifornimento (01 §5.15):
    /// «le formazioni di ricognizione non sono soggette al taglio … vivono di autonomia e
    /// di raccolta automatica». Il loro costo è il rischio, non il rifornimento (01 §5.4).
    public var esenteDalTaglio: Bool { categoria.eRicognizione }

    /// Vero se il gruppo DEVE fermarsi a rifornirsi e non può marciare (01 §5.2.2.4):
    /// ha una sosta ancora dovuta. La validazione della marcia lo respinge.
    public var deveRifornirsi: Bool { sostaDovuta > 0 }

    /// LA PRIVAZIONE con cui il gruppo scenderebbe in battaglia adesso (01 §5.7, §5.8; incarico 39): i giorni
    /// senza provviste, uno o due; zero per chi è rifornito. Chi è in sosta di rifornimento conserva i giorni
    /// di digiuno finché la sosta non è compiuta.
    public var privazione: Int { turniSenzaProvviste }
}

/// CIÒ CHE ACCADE AI VIVERI di un gruppo oltre la portata dei propri rifornimenti (01 §5.6.5; incarico 39): i
/// fatti che il giocatore non decide e che il gioco gli dice, col numero dei giorni.
public enum FattoDeiViveri: String, Codable, Hashable, Sendable, CaseIterable {
    /// Il gruppo ha chiuso la prima giornata oltre la portata della catena: da ora consuma ciò che porta.
    case oltreLaCatena = "oltre_la_catena"
    /// Restano i giorni dell'avviso.
    case scarsi
    /// Non ne restano: da domani il gruppo è senza provviste.
    case finiti
    /// La sosta con raccolta, oltre la portata della catena, ha dato i giorni della raccolta.
    case raccolti
}

/// Gli stati di rifornimento del vocabolario chiuso (02 §4.4.5): esistono già come
/// termini e questa unità li rende esistenti nel gioco, senza aggiungerne di nuovi.
/// Il gruppo RIFORNITO è la condizione ordinaria e non ha termine, perché non si
/// annuncia (02 §8.7). L'ordine di precedenza — sosta, poi zona, poi senza provviste
/// — lo fissa `MotoreCampagna.statoDiRifornimento`.
public enum StatoRifornimento: Hashable, Sendable {
    /// «senza provviste, primo giorno» / «secondo giorno» (giorno = 1 o 2).
    case senzaProvviste(giorno: Int)
    /// «in sosta di rifornimento, con i giorni di sosta dovuti».
    case inSosta(giorniDovuti: Int)
    /// «in zona di rifornimento».
    case inZona
    /// «viveri per N giorni» (incarico 39): il gruppo è oltre la portata dei propri rifornimenti, e consuma
    /// ciò che porta. Non è una privazione, ma è lo stato che chi comanda il gruppo deve sapere.
    case viveri(giorni: Int)

    /// La chiave del termine chiuso (00 §14.1): il testo lo risolve il pacchetto. Le
    /// chiavi ESISTONO GIÀ nel vocabolario (`rifornimento.*`, 02 §4.4.5): questa unità
    /// le usa, non ne conia. Il termine della sosta è «in sosta di rifornimento» come
    /// il consolidato lo fissa, senza il seguito «con i giorni di sosta dovuti» che
    /// l'incarico suggeriva: fra i due prevale il consolidato (scostamento S17).
    public var chiaveTesto: String {
        switch self {
        case .senzaProvviste(let giorno):
            return giorno >= 2 ? "rifornimento.senza_provviste_secondo" : "rifornimento.senza_provviste_primo"
        case .inSosta: return "rifornimento.in_sosta"
        case .inZona: return "rifornimento.in_zona"
        case .viveri(let giorni): return giorni > 0 ? "rifornimento.viveri" : "rifornimento.viveri_finiti"
        }
    }

    /// I giorni che il termine dichiara, quando ne dichiara: quelli dei viveri che restano, se ne restano.
    public var giorniDichiarati: Int? {
        if case .viveri(let giorni) = self, giorni > 0 { return giorni }
        return nil
    }

    /// La privazione è ciò che si annuncia SULL'OCCUPANTE come sua prima anomalia
    /// (02 §3.8.1): senza provviste, oppure in sosta. La zona è invece una proprietà
    /// del LUOGO — la si annuncia in coda alla casella, con la strettoia — e un gruppo
    /// che vi sosta è semplicemente rifornito, che non si annuncia (02 §8.7).
    public var eDiPrivazione: Bool {
        switch self {
        case .senzaProvviste, .inSosta: return true
        case .inZona, .viveri: return false
        }
    }

    /// Vero se lo stato si dichiara SULL'OCCUPANTE, come sua anomalia (02 §3.8.1): la privazione, e i viveri
    /// che restano a chi è oltre la portata dei rifornimenti. La zona è del luogo, e va in coda.
    public var siDichiaraSullOccupante: Bool {
        switch self {
        case .senzaProvviste, .inSosta, .viveri: return true
        case .inZona: return false
        }
    }

    /// Un esemplare per ciascun caso, in ordine fisso, per le prove che pretendono
    /// che ogni stato abbia il proprio termine (come `StatoGruppo.casiDiRiferimento`).
    public static let casiDiRiferimento: [StatoRifornimento] = [
        .senzaProvviste(giorno: 1), .senzaProvviste(giorno: 2),
        .inSosta(giorniDovuti: 1), .inZona, .viveri(giorni: 3), .viveri(giorni: 0),
    ]
}

/// Lo stato di conoscenza di una casella per una parte (01 §5.3, 02 §4.2): il
/// vocabolario chiuso — inesplorato, presunto, avvistato con i turni trascorsi,
/// confermato — esiste già come termine (`conoscenza.*`) e questa unità lo rende
/// esistente nel gioco senza ampliarlo. Il gioco non dichiara MAI il falso (01 §12):
/// questi stati descrivono che cosa una parte SA, e la mancanza di conoscenza non è
/// una menzogna — un gruppo appostato non è individuato perché la sua casella non è
/// confermata, non perché si sia mentito sul suo stato (01 §5.11.1).
///
/// Non è un campo grezzo dello stato: si DERIVA dall'età dell'informazione — i turni
/// trascorsi dall'ultima osservazione — con `da(eta:sogliaConfermato:)`. Il `presunto`
/// nasce solo dalla deduzione dell'itinerario (01 §5.10.1) ed è materia del blocco
/// della ricognizione: qui non si produce, ma il termine esiste per l'annuncio.
public enum StatoConoscenza: Hashable, Sendable {
    case inesplorato
    case presunto
    /// «avvistato» seguito dai turni trascorsi dall'ultima osservazione (02 §4.2).
    case avvistato(turni: Int)
    case confermato

    /// La chiave del termine chiuso già riservato (02 §4.2). «avvistato» porta i turni
    /// e passa dagli Annunci col plurale di sistema; gli altri sono termini semplici.
    public var chiaveTesto: String {
        switch self {
        case .inesplorato: return "conoscenza.inesplorato"
        case .presunto: return "conoscenza.presunto"
        case .avvistato: return "conoscenza.avvistato"
        case .confermato: return "conoscenza.confermato"
        }
    }

    /// Il CONFERMATO è la condizione ordinaria di ciò su cui si ha certezza e NON si
    /// annuncia (02 §3.8.1: lo stato di conoscenza si dichiara «se diverso da
    /// confermato»); gli altri tre si annunciano, in testa alla casella.
    public var siAnnuncia: Bool {
        if case .confermato = self { return false }
        return true
    }

    /// Deriva lo stato dall'ETÀ dell'informazione (turni dall'ultima osservazione) e
    /// dalla soglia oltre la quale il confermato decade in avvistato (03 §4.8.1).
    /// L'assenza di età significa mai osservata: inesplorato. Il presunto, che non
    /// dipende dall'età, non nasce da qui (01 §5.10.1, blocco successivo).
    public static func da(eta: Int?, sogliaConfermato: Int) -> StatoConoscenza {
        guard let eta else { return .inesplorato }
        return eta < sogliaConfermato ? .confermato : .avvistato(turni: eta)
    }

    public static let casiDiRiferimento: [StatoConoscenza] = [
        .inesplorato, .presunto, .avvistato(turni: 0), .confermato,
    ]
}

/// I termini chiusi degli stati di un gruppo realizzati in questa unità
/// (02 §4.4.5: «in attesa», «ha agito», «in marcia» con i giorni mancanti). Gli
/// altri termini dell'insieme — in agguato, scatto disponibile, e gli stati di
/// rifornimento — esistono nei documenti e si aggiungono qui quando la regola che
/// li produce esiste. Non è più un enumerativo a valore grezzo di stringa perché
/// «in marcia» porta con sé una grandezza, i giorni mancanti; la chiave del testo
/// resta esplicita in `chiaveTesto`.
public enum StatoGruppo: Hashable, Codable, Sendable {
    case inAttesa
    case haAgito
    case inMarcia(giorniMancanti: Int)
    /// Gruppo appostato con ordine di imboscata (01 §5.16.1, 02 §4.4.1.1, §6.5.3): il
    /// termine chiuso è «in agguato» (02 §4.4.5), che ESISTE GIÀ nel vocabolario e questa
    /// unità rende esistente nel gioco senza ampliarlo. Va dichiarato perché non è
    /// deducibile dal fatto che il gruppo sia fermo.
    case inAgguato
    /// Gruppo che attende un ordine ed è ANCORA NASCOSTO, perché ieri era in agguato (progetto d'insieme §7.4;
    /// incarico 41): lo resta se rinnova l'agguato, e un ordine diverso lo rivela dalla giornata seguente.
    case inAttesaNascosto

    /// La chiave del termine chiuso (00 §14.1): il traduttore vi risolve la frase.
    public var chiaveTesto: String {
        switch self {
        case .inAttesa: return "gruppo.in_attesa"
        case .haAgito: return "gruppo.ha_agito"
        case .inMarcia: return "gruppo.in_marcia"
        case .inAgguato: return "gruppo.in_agguato"
        case .inAttesaNascosto: return "gruppo.in_attesa_nascosto"
        }
    }

    /// Un esemplare per ciascun caso, in ordine fisso: sostituisce `CaseIterable`,
    /// che con il valore associato non si sintetizza, per le prove che pretendono
    /// che OGNI stato abbia il proprio termine (`TraduttoreCampagnaTest`).
    public static let casiDiRiferimento: [StatoGruppo] = [
        .inAttesa, .haAgito, .inMarcia(giorniMancanti: 1), .inAgguato, .inAttesaNascosto,
    ]
}

/// Una voce del registro degli eventi della campagna (01 §5.17, 02 §6.6).
/// Vi entrano soltanto i fatti che il giocatore non ha deciso (01 §5.17.1).
public struct VoceRegistro: Hashable, Codable, Sendable {
    public let numero: Int
    /// Il giorno cui la voce si riferisce, dichiarato nell'annuncio (02 §6.6).
    public let giorno: Int
    public let fatto: FattoRegistrato

    public init(numero: Int, giorno: Int, fatto: FattoRegistrato) {
        self.numero = numero; self.giorno = giorno; self.fatto = fatto
    }

    /// Il luogo del fatto, quando ne ha uno (02 §6.6). Deriva dal fatto e non è
    /// un campo a sé: due sorgenti per la stessa cosa possono divergere, una no.
    public var luogo: Cella? { fatto.luogo }
}

/// I fatti che il registro sa annotare. Insieme chiuso, come ogni vocabolario del
/// gioco.
///
/// Il registro annota i fatti che il giocatore NON ha deciso (01 §5.17.1), più poche
/// eccezioni volute dal titolare. L'ARRIVO di un proprio gruppo a destinazione — il
/// compimento di una marcia lunga — ESCE dal registro per decisione del titolare (incarico
/// 19): è un fatto che il giocatore ha deciso e già conosce, mentre il registro serve a
/// recuperare ciò che è accaduto mentre guardava altrove. L'annuncio dell'arrivo resta
/// (`EventoCampagna.marciaCompiuta`, col richiamo tattile del completamento di marcia,
/// 02 §11.7.1); soltanto la voce di registro se ne va. Restano la revoca — per VOLONTÀ del
/// titolare benché decisa dal giocatore, perché spiega perché un gruppo si trovi fermo
/// (RDA-104) —, gli annullamenti, gli avvistamenti e i fatti del rifornimento. Vi ENTRANO i
/// fatti nuovi di questa unità: esploratori perduti e notati, formazione sabotata e
/// studiata, imboscata scattata, direzione di marcia dedotta (incarico 19, 01 §5.17.1).
///
/// Ogni caso porta con sé ciò che la frase deve dichiarare: il registro non
/// ricalcola nulla e non rilegge lo stato, perché la voce racconta il momento in
/// cui il fatto è avvenuto e non quello in cui la si legge.
public enum FattoRegistrato: Hashable, Codable, Sendable {
    /// Un ordine di marcia è stato revocato (01 §5.6.3.3): il gruppo perde i giorni
    /// spesi e resta nella casella di partenza. Mossa di gioco, non annullamento
    /// (RDA-76); resta nel registro per volontà del titolare (RDA-104), eccezione
    /// voluta, perché spiega perché un gruppo si trovi fermo.
    case marciaRevocata(gruppo: IdentificatoreDati, casella: Cella)
    /// L'ultimo ordine è stato ritirato (00 §13.8).
    case ordineAnnullato
    /// Gli ordini della giornata sono stati azzerati (00 §13.8).
    case giornataAzzerata
    /// Il rifornimento di un gruppo si è interrotto: forze nemiche alle sue spalle
    /// (01 §5.2.2.2). Fatto NON deciso dal giocatore (01 §5.17.1) — entra nel registro.
    case rifornimentoInterrotto(gruppo: IdentificatoreDati, casella: Cella)
    /// Un gruppo è stato costretto alla sosta di rifornimento (01 §5.2.2.4): compiuti
    /// i turni senza provviste, deve fermarsi. Fatto non deciso dal giocatore.
    case sostaDiRifornimento(gruppo: IdentificatoreDati, casella: Cella)
    /// Il rifornimento di un gruppo è ripreso (01 §5.2.2): non ha più nemici alle
    /// spalle, o è entrato in una zona di rifornimento. Fatto non deciso dal giocatore.
    case rifornimentoRipreso(gruppo: IdentificatoreDati, casella: Cella)
    /// I VIVERI di un gruppo oltre la portata dei rifornimenti (01 §5.6.5; incarico 39): è uscito dalla
    /// portata della catena, gli restano pochi giorni, li ha finiti, ne ha raccolti. Fatti non decisi.
    case viveri(gruppo: IdentificatoreDati, casella: Cella, fatto: FattoDeiViveri, giorni: Int)
    /// Una formazione avversaria è stata avvistata dal giocatore in una casella che
    /// osserva (01 §5.6.11, §5.17.1, 02 §8.2.1): la mossa avversaria di cui il giocatore
    /// «abbia notizia» entra nel registro, ed è attivabile per portare il fuoco sul
    /// luogo (02 §6.6). NON porta il nome della formazione né il volume (02 §6.4.1): il
    /// registro annota il fatto — una formazione avversaria, e dove — e nulla di più.
    /// È annotata SOLO dove il giocatore osserva (conoscenza confermato): un avvistamento
    /// su una casella non osservata non entra mai nel registro, o il registro darebbe al
    /// giocatore informazione che la sua conoscenza non gli ha dato.
    case formazioneAvversariaAvvistata(casella: Cella)
    /// Una formazione avversaria che il giocatore vedeva SI È NASCOSTA dov'era (progetto d'insieme §7.4; incarico
    /// 41): si è messa in agguato, e la mappa non la mostra più. Chi guarda vede il segno sparire da una casella
    /// che osserva, senza che nessuno se ne sia andato; chi ascolta lo sente dire. Soltanto dalla quinta edizione.
    case formazioneAvversariaNascosta(casella: Cella)
    /// Una MOSSA AVVERSARIA OSSERVATA, col suo senso (01 §14.5; progetto d'insieme §5.4; incarico 39): la
    /// formazione armata che il giocatore ha visto uscire dal proprio quartier generale, tornarvi, marciare
    /// sul suo o allontanarsene, e dov'è ora — o che non è più in vista —, con l'ufficiale che comanda il
    /// fronte. Entra nel registro al posto dell'avvistamento, nelle sole campagne della terza edizione delle
    /// regole, e come quello soltanto per ciò che il giocatore osserva: una campagna nata prima non la scrive.
    case mossaAvversariaOsservata(MossaOsservata)
    /// Gli esploratori si sono PERDUTI durante una ricognizione (01 §5.4): la formazione di
    /// ricognizione è andata perduta — personale formato che non si rimpiazza in un turno
    /// (01 §5.4.2) — nella casella da cui esplorava. Fatto non deciso dal giocatore, del
    /// SOLO giocatore: gli esploratori dell'avversario che si perdono non entrano nel suo
    /// registro. Porta il nome della propria formazione perduta.
    case esploratoriPerduti(gruppo: IdentificatoreDati, casella: Cella)
    /// Gli esploratori si sono fatti NOTARE (01 §5.4, §5.10.2): la loro casella è ora
    /// avvistata per l'avversario. Fatto non deciso, del solo giocatore, col nome e il luogo.
    case esploratoriNotati(gruppo: IdentificatoreDati, casella: Cella)
    /// Una formazione non armata è stata SABOTATA (01 §5.10.2): dispersa, il suo carico
    /// perduto. Il sabotaggio è sempre fra parti opposte, sicché tocca sempre il giocatore —
    /// come sabotatore o come vittima — e la voce vi entra col luogo. Non porta il nome
    /// della formazione (02 §6.4.1): il fatto, e dove.
    case formazioneSabotata(casella: Cella)
    /// Una formazione non armata avversaria è stata STUDIATA a fondo dagli esploratori del
    /// giocatore (01 §5.10.2): composizione, carico e direzione sono ora confermati. Del
    /// solo giocatore che studia; col luogo.
    case formazioneStudiata(casella: Cella)
    /// Un'IMBOSCATA è scattata (01 §5.11, §5.17.1): un gruppo armato avversario è entrato
    /// nella casella di un gruppo appostato. Lo scatto è sempre fra parti opposte e tocca
    /// sempre il giocatore — come imboscante o come vittima — e la voce vi entra col luogo.
    case imboscataScattata(casella: Cella)
    /// Un'IMBOSCATA avversaria pendente è stata SCOPERTA dalla ricognizione del giocatore (01
    /// §5.11.1, incarico 21): un'esplorazione riuscita ne ha rivelato la posizione, che torna
    /// confermata. Del SOLO giocatore che scopre; col luogo, attivabile per portare il fuoco
    /// sull'appostato scoperto. È il solo modo di scoprire un'imboscata (nessuna estrazione).
    case imboscataScoperta(casella: Cella)
    /// DEDUZIONE sulla direzione di marcia di una colonna (01 §5.10.1): gli esploratori del
    /// giocatore hanno rilevato una colonna avversaria muoversi lungo una strada per due
    /// caselle consecutive e se ne deduce che la segua. Del solo giocatore; il luogo è la
    /// casella in cui la colonna è stata osservata, da cui la deduzione si proietta.
    case direzioneDedotta(casella: Cella)
    /// Una BATTAGLIA si è innescata e resta IN SOSPESO (01 §6.1, §6.3, incarico 24): due
    /// gruppi armati contrapposti si sono trovati nella casella e lo scontro è imposto. Lo
    /// scatto è sempre fra parti opposte e tocca sempre il giocatore, che ne è parte; la voce
    /// vi entra col luogo, ed è attivabile per portare il fuoco sulla casella dove si aprirà.
    case battagliaInnescata(casella: Cella)
    /// Una BATTAGLIA nata dalla campagna si è CONCLUSA (01 §15, incarico 24): la voce dichiara
    /// il luogo e se a soccombere è stato il giocatore, così che chi torna sulla mappa sappia
    /// com'è andata anche riaprendo la campagna. Del solo giocatore, che è sempre parte.
    case battagliaConclusa(casella: Cella, giocatoreSconfitto: Bool)
    /// La STAGIONE è cambiata (01 §5.9, §5.17.1: «il cambio di stagione» è fra i fatti che il
    /// giocatore non ha deciso). Accade soltanto nella campagna che dichiara un calendario, cioè
    /// quella aperta dal regno (incarico 30). Non ha luogo: riguarda il fronte intero.
    case stagioneCambiata(stagione: Stagione)
    /// IL TEMPO È CAMBIATO (01 §12.2.1; incarico 41): ha cominciato, o ha smesso, di piovere. Non ha luogo: riguarda il
    /// fronte intero.
    case tempoCambiato(piove: Bool)
    /// Una formazione è ARRIVATA DALLA PATRIA (01 §5.2.1, §5.17.1: «l'arrivo di truppe e
    /// rifornimenti dalla patria» è fra i fatti che il giocatore non ha deciso; incarico 31): le
    /// reclute pronte in primavera all'apertura della campagna, quelle che maturano in estate o in
    /// autunno a campagna aperta. Porta il nome della formazione e la casella in cui è entrata — il
    /// quartier generale, o la casella libera più vicina.
    case arrivoDallaPatria(gruppo: IdentificatoreDati, casella: Cella)
    /// L'avversario OCCUPA un quartier generale del giocatore (01 §5.18.3; incarico 32): se non viene
    /// scacciato lo prende. Fatto che il giocatore non ha deciso, col luogo.
    case quartierGeneraleOccupato(casella: Cella)
    /// L'avversario non occupa più un quartier generale del giocatore: il conteggio si è azzerato.
    case quartierGeneraleLiberato(casella: Cella)
    /// Un quartier generale è CADUTO e la campagna continua, perché a chi lo possedeva ne resta un
    /// altro (01 §5.14.3.2).
    case quartierGeneralePreso(casella: Cella, dalGiocatore: Bool)
    /// Ciò che accade a una fortezza (01 §5.14.3, §8 bis; incarico 42).
    case fortezza(FattoDellaFortezza)
    /// I SUPERSTITI di un gruppo del giocatore, tornati da una battaglia troppo pochi per formare uno
    /// sciame, si sono DISPERSI (incarico 33): la regola della build 34, che la decisione del titolare del 5
    /// dicembre 2026 ha sostituito. Resta per le voci scritte allora, che si rileggono e si rigiocano come
    /// furono; il gioco di oggi non la scrive più.
    case superstitiDispersi(gruppo: IdentificatoreDati, casella: Cella)
    /// I SUPERSTITI di un gruppo del giocatore, tornati da una battaglia con atomi che non bastano più a
    /// formare uno sciame, hanno lasciato la mappa e RIENTRANO IN PATRIA (01 §4.10.2; decisione del titolare
    /// del 5 dicembre 2026; incarico 34). Fatto che il giocatore non ha deciso, col nome del gruppo, il luogo
    /// della battaglia e gli atomi che rientrano.
    case superstitiRientrati(gruppo: IdentificatoreDati, casella: Cella, atomi: Int)

    /// Un esemplare per ciascun caso, in ordine fisso. Serve al collaudo per
    /// pretendere che OGNI fatto abbia la propria frase compiuta: con i valori
    /// associati `CaseIterable` non si sintetizza, e senza questo elenco un fatto
    /// aggiunto senza frase passerebbe inosservato — la stessa ragione per cui
    /// esiste l'elenco dei codici degli invarianti.
    public static let casiDiRiferimento: [FattoRegistrato] = [
        .marciaRevocata(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .ordineAnnullato,
        .giornataAzzerata,
        .rifornimentoInterrotto(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .sostaDiRifornimento(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .rifornimentoRipreso(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .viveri(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1), fatto: .oltreLaCatena, giorni: 9),
        .viveri(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1), fatto: .scarsi, giorni: 2),
        .viveri(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1), fatto: .finiti, giorni: 0),
        .viveri(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1), fatto: .raccolti, giorni: 3),
        .formazioneAvversariaAvvistata(casella: Cella(riga: 1, colonna: 1)),
        .formazioneAvversariaNascosta(casella: Cella(riga: 1, colonna: 1)),
        .esploratoriPerduti(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .esploratoriNotati(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .formazioneSabotata(casella: Cella(riga: 1, colonna: 1)),
        .formazioneStudiata(casella: Cella(riga: 1, colonna: 1)),
        .imboscataScattata(casella: Cella(riga: 1, colonna: 1)),
        .imboscataScoperta(casella: Cella(riga: 1, colonna: 1)),
        .direzioneDedotta(casella: Cella(riga: 1, colonna: 1)),
        .battagliaInnescata(casella: Cella(riga: 1, colonna: 1)),
        .battagliaConclusa(casella: Cella(riga: 1, colonna: 1), giocatoreSconfitto: false),
        .stagioneCambiata(stagione: .estate),
        .tempoCambiato(piove: true),
        .tempoCambiato(piove: false),
        .arrivoDallaPatria(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .quartierGeneraleOccupato(casella: Cella(riga: 1, colonna: 1)),
        .quartierGeneraleLiberato(casella: Cella(riga: 1, colonna: 1)),
        .quartierGeneralePreso(casella: Cella(riga: 1, colonna: 1), dalGiocatore: true),
        .quartierGeneralePreso(casella: Cella(riga: 1, colonna: 1), dalGiocatore: false),
        .superstitiDispersi(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1)),
        .superstitiRientrati(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1), atomi: 1),
        .superstitiRientrati(gruppo: "corvo", casella: Cella(riga: 1, colonna: 1), atomi: 3),
    ] + MossaOsservata.casiDiRiferimento.map { .mossaAvversariaOsservata($0) }
        + FattoDellaFortezza.casiDiRiferimento.filter(\.entraNelRegistro).map { .fortezza($0) }

    /// La chiave del testo che compone la frase della voce (00 §14.1): il fatto
    /// non conosce la frase, la nomina soltanto.
    public var chiaveTesto: String {
        switch self {
        case .marciaRevocata: return "registro.marcia_revocata"
        case .ordineAnnullato: return "registro.ordine_annullato"
        case .giornataAzzerata: return "registro.giornata_azzerata"
        case .rifornimentoInterrotto: return "registro.rifornimento_interrotto"
        case .sostaDiRifornimento: return "registro.sosta_di_rifornimento"
        case .rifornimentoRipreso: return "registro.rifornimento_ripreso"
        case .viveri(_, _, let fatto, _): return "registro.viveri." + fatto.rawValue
        case .formazioneAvversariaAvvistata: return "registro.formazione_avvistata"
        case .formazioneAvversariaNascosta: return "registro.formazione_nascosta"
        case .mossaAvversariaOsservata(let mossa):
            // Una frase intera per ciascun senso, e un'altra quando il fronte ha un ufficiale da nominare.
            return "registro.mossa_" + mossa.chiave + (mossa.ufficiale == nil ? "" : "_ufficiale")
        case .esploratoriPerduti: return "registro.esploratori_perduti"
        case .esploratoriNotati: return "registro.esploratori_notati"
        case .formazioneSabotata: return "registro.formazione_sabotata"
        case .formazioneStudiata: return "registro.formazione_studiata"
        case .imboscataScattata: return "registro.imboscata_scattata"
        case .imboscataScoperta: return "registro.imboscata_scoperta"
        case .direzioneDedotta: return "registro.direzione_dedotta"
        case .battagliaInnescata: return "registro.battaglia_innescata"
        case .battagliaConclusa(_, let giocatoreSconfitto):
            return giocatoreSconfitto ? "registro.battaglia_persa" : "registro.battaglia_vinta"
        case .stagioneCambiata: return "registro.stagione_cambiata"
        case .tempoCambiato(let piove): return piove ? "registro.comincia_a_piovere" : "registro.smette_di_piovere"
        case .arrivoDallaPatria: return "registro.arrivo_dalla_patria"
        case .quartierGeneraleOccupato: return "registro.quartier_generale_occupato"
        case .quartierGeneraleLiberato: return "registro.quartier_generale_liberato"
        case .quartierGeneralePreso(_, let dalGiocatore):
            return dalGiocatore ? "registro.quartier_generale_preso" : "registro.quartier_generale_perduto"
        case .fortezza(let fatto): return "registro.fortezza." + fatto.chiaveTesto
        case .superstitiDispersi: return "registro.superstiti_dispersi"
        case .superstitiRientrati: return "registro.superstiti_rientrati"
        }
    }

    /// Il luogo del fatto, quando ne ha uno (02 §6.6): attivando la voce il fuoco
    /// vi si porta. Gli annullamenti non ne hanno, perché ritirano un ordine e non
    /// accadono in una casella.
    public var luogo: Cella? {
        switch self {
        case .marciaRevocata(_, let casella): return casella
        case .rifornimentoInterrotto(_, let casella): return casella
        case .sostaDiRifornimento(_, let casella): return casella
        case .rifornimentoRipreso(_, let casella): return casella
        case .viveri(_, let casella, _, _): return casella
        case .formazioneAvversariaAvvistata(let casella): return casella
        case .formazioneAvversariaNascosta(let casella): return casella
        case .mossaAvversariaOsservata(let mossa): return mossa.luogo
        case .esploratoriPerduti(_, let casella): return casella
        case .esploratoriNotati(_, let casella): return casella
        case .formazioneSabotata(let casella): return casella
        case .formazioneStudiata(let casella): return casella
        case .imboscataScattata(let casella): return casella
        case .imboscataScoperta(let casella): return casella
        case .direzioneDedotta(let casella): return casella
        case .battagliaInnescata(let casella): return casella
        case .battagliaConclusa(let casella, _): return casella
        case .arrivoDallaPatria(_, let casella): return casella
        case .quartierGeneraleOccupato(let casella): return casella
        case .quartierGeneraleLiberato(let casella): return casella
        case .quartierGeneralePreso(let casella, _): return casella
        case .fortezza(let fatto): return fatto.casella
        case .superstitiDispersi(_, let casella): return casella
        case .superstitiRientrati(_, let casella, _): return casella
        case .ordineAnnullato, .giornataAzzerata, .stagioneCambiata, .tempoCambiato: return nil
        }
    }
}

/// Un'imboscata SCATTATA in attesa di diventare battaglia (01 §5.11.2, §9.3.2): quando un
/// gruppo armato avversario entra nella casella di un gruppo appostato, l'imboscata scatta e
/// il vantaggio dell'imboscante — turni di gioco in più e sconto sul piazzaggio (01 §9.3.2) —
/// è materia della BATTAGLIA, che questa sessione non costruisce. Lo scatto si registra qui,
/// nello stato, dichiarando che cosa la sessione del passaggio alla battaglia dovrà
/// raccogliere: la casella, chi imboscava (che avrà il vantaggio), e il gruppo intruso. Quella
/// sessione leggerà questa lista per aprire la battaglia da imboscata con l'ordine dei turni di
/// 01 §9.4.1 e il vantaggio di 01 §9.3.2; questa la riempie soltanto (RDA-98, il passo già
/// preparato). Nulla la consuma ancora: resta a testimoniare che lo scatto è avvenuto.
public struct ImboscataInSospeso: Hashable, Codable, Sendable {
    /// La casella dove l'imboscata è scattata: il futuro campo di battaglia.
    public let casella: Cella
    /// La parte che imboscava, cui spetta il vantaggio della sorpresa (01 §9.3.2).
    public let imboscante: Parte
    /// Il gruppo armato avversario entrato nella casella, che subisce l'imboscata.
    public let intruso: IdGruppo
    /// Il giorno in cui l'imboscata è scattata.
    public let giorno: Int

    public init(casella: Cella, imboscante: Parte, intruso: IdGruppo, giorno: Int) {
        self.casella = casella; self.imboscante = imboscante
        self.intruso = intruso; self.giorno = giorno
    }
}

/// Una BATTAGLIA IN SOSPESO nata dalla campagna (01 §6.1, §6.3, incarico 24): due gruppi
/// armati contrapposti si sono trovati nella stessa casella e lo scontro è imposto. La
/// campagna che l'ha generata è preclusa finché la battaglia non si conclude (01 §6.3, §6.4);
/// il giocatore la apre quando vuole, dal comando della casella (01 §6.2, 02 §5.6). Il record
/// dichiara tutto ciò che la sessione del passaggio deve raccogliere per costruire lo scontro
/// e per ritrovarlo dopo un riavvio: la casella, i due gruppi, chi occupava per primo (l'ordine
/// dei turni, 01 §9.4.1), e — se nasce da un'imboscata — chi imboscava, cui spetta il vantaggio
/// della sorpresa (01 §9.3.2). L'`identificatore` è DETERMINISTICO (dalla casella e dal giorno):
/// nomina lo slot su disco della battaglia e si ricostruisce identico rigiocando il giornale,
/// dove un identificatore casuale renderebbe la ripresa irriproducibile (05 §2.8).
public struct BattagliaInSospeso: Hashable, Codable, Sendable {
    /// Nome dello slot su disco e chiave stabile: `battaglia-giorno-riga-colonna`.
    public let identificatore: String
    /// La casella contesa: il campo di battaglia e, al ritorno, la casella del vincitore.
    public let casella: Cella
    public let gruppoGiocatore: IdGruppo
    public let gruppoAvversario: IdGruppo
    /// Chi occupava per primo la casella: agisce per primo (01 §9.4.1).
    public let primoOccupante: Parte
    /// La parte che imboscava, cui spetta il vantaggio (01 §9.3.2); nil per una battaglia
    /// ordinaria, che non concede alcun vantaggio di schieramento (01 §5.6.3.5).
    public let imboscante: Parte?
    /// Il giorno in cui la battaglia si è innescata.
    public let giorno: Int
    /// LA PRIVAZIONE con cui ciascuna parte vi scende (01 §5.7, §5.8; incarico 39): i giorni senza provviste
    /// che il suo gruppo aveva quando la battaglia si è innescata, uno o due. Nulli per chi era rifornito, e
    /// in ogni campagna nata prima della terza edizione delle regole: allora omessi dalla codifica e
    /// dall'impronta. Si fissa all'innesco, perché la battaglia si combatte con le forze di quel momento: la
    /// valutazione dei rifornimenti della stessa chiusura viene dopo (01 §5.6.11).
    public let privazioneGiocatore: Int?
    public let privazioneAvversario: Int?
    /// LA STANCHEZZA con cui ciascuna parte scende in battaglia (01 §5.7; incarico 41): le marce forzate fatte da
    /// quando si è riposata, al momento dell'innesco. Nulla — e omessa — per chi non ne ha fatte.
    public let stanchezzaGiocatore: Int?
    public let stanchezzaAvversario: Int?
    /// IL RIPARO dietro cui ciascuna parte combatte (incarico 42), al momento dell'innesco. Nullo, e omesso, allo scoperto.
    public let riparoGiocatore: Riparo?
    public let riparoAvversario: Riparo?

    public init(identificatore: String, casella: Cella, gruppoGiocatore: IdGruppo,
                gruppoAvversario: IdGruppo, primoOccupante: Parte,
                imboscante: Parte?, giorno: Int,
                privazioneGiocatore: Int? = nil, privazioneAvversario: Int? = nil,
                stanchezzaGiocatore: Int? = nil, stanchezzaAvversario: Int? = nil,
                riparoGiocatore: Riparo? = nil, riparoAvversario: Riparo? = nil) {
        self.riparoGiocatore = riparoGiocatore; self.riparoAvversario = riparoAvversario
        self.stanchezzaGiocatore = stanchezzaGiocatore; self.stanchezzaAvversario = stanchezzaAvversario
        self.identificatore = identificatore; self.casella = casella
        self.gruppoGiocatore = gruppoGiocatore; self.gruppoAvversario = gruppoAvversario
        self.primoOccupante = primoOccupante; self.imboscante = imboscante; self.giorno = giorno
        self.privazioneGiocatore = privazioneGiocatore; self.privazioneAvversario = privazioneAvversario
    }

    /// La privazione della parte indicata; nulla se scende rifornita.
    public func privazione(di parte: Parte) -> Int? {
        parte == .giocatore ? privazioneGiocatore : privazioneAvversario
    }

    /// Vero se la battaglia nasce da un'imboscata, e quindi porta il vantaggio (01 §9.3.2).
    public var daImboscata: Bool { imboscante != nil }

    /// L'identificatore deterministico dello slot dalla casella e dal giorno (05 §2.8).
    public static func identificatore(casella: Cella, giorno: Int) -> String {
        "battaglia-\(giorno)-\(casella.riga)-\(casella.colonna)"
    }

    /// Il gruppo della parte indicata coinvolto nella battaglia.
    public func gruppo(di parte: Parte) -> IdGruppo {
        parte == .giocatore ? gruppoGiocatore : gruppoAvversario
    }
}

/// L'ESITO di una battaglia RIPORTATO IN CAMPAGNA (01 §15, incarico 24): il dato, del tutto
/// autosufficiente, con cui la campagna piega su di sé il risultato dello scontro. Non rilegge
/// mai lo stato della battaglia: la Presentazione lo deriva una volta dalla battaglia conclusa
/// (`PonteCampagnaBattaglia.esito`) e lo iscrive nel giornale di campagna come una riga a sé,
/// sicché rigiocare il giornale riproduce il ripiegamento identico anche senza i file della
/// battaglia (05 §6.1). Porta, per ciascuno dei due gruppi, la composizione dei superstiti già
/// raggruppata (01 §4.11, §15.7) e la casella al ritorno (01 §15.4, §15.5, §10.6); una
/// composizione VUOTA dichiara il gruppo annientato, che sparisce dalla mappa (01 §15.2.3).
public struct EsitoInCampagna: Hashable, Codable, Sendable {
    public let identificatore: String
    public let casella: Cella
    public let sconfitto: Parte
    public let modo: EsitoBattaglia.Modo
    public let gruppoGiocatore: IdGruppo
    public let gruppoAvversario: IdGruppo
    /// Superstiti del gruppo del giocatore, già raggruppati (01 §4.11); vuoto = annientato.
    public let composizioneGiocatore: [Reparto]
    /// Superstiti del gruppo avversario, già raggruppati; vuoto = annientato.
    public let composizioneAvversario: [Reparto]
    /// Casella del gruppo del giocatore al ritorno; nil se annientato.
    public let posizioneGiocatore: Cella?
    /// Casella del gruppo avversario al ritorno; nil se annientato.
    public let posizioneAvversario: Cella?
    /// Gli atomi del gruppo del giocatore tornati dal campo e DISPERSI perché non bastavano più a
    /// formare uno sciame (01 §4.10; incarico 33): la composizione è vuota come per l'annientato, e
    /// questo numero dice che non lo è stato. Nullo in ogni altro caso — e nelle righe scritte prima
    /// dell'incarico 33, che non lo portano.
    public let dispersiGiocatore: Int?
    /// Gli atomi del gruppo avversario tornati dal campo e dispersi, allo stesso modo.
    public let dispersiAvversario: Int?
    /// I REPARTI dei superstiti del gruppo del giocatore che, non bastando più a formare uno sciame, lasciano
    /// la mappa e RIENTRANO IN PATRIA coi loro tratti — archetipo, miglioramento, anno di leva —, senza
    /// ripartizione (01 §4.10.2; decisione del titolare del 5 dicembre 2026; incarico 34). Accompagna
    /// `dispersiGiocatore`, che ne dice il numero. Nulli in ogni altro caso, e nelle righe scritte dalla build
    /// 34, che portano il solo numero: rigiocate, quegli uomini restano perduti com'erano.
    public let rientratiGiocatore: [Reparto]?
    /// I reparti dei superstiti del gruppo avversario che rientrano nel suo regno, allo stesso modo.
    public let rientratiAvversario: [Reparto]?

    public init(identificatore: String, casella: Cella, sconfitto: Parte,
                modo: EsitoBattaglia.Modo, gruppoGiocatore: IdGruppo, gruppoAvversario: IdGruppo,
                composizioneGiocatore: [Reparto], composizioneAvversario: [Reparto],
                posizioneGiocatore: Cella?, posizioneAvversario: Cella?,
                dispersiGiocatore: Int? = nil, dispersiAvversario: Int? = nil,
                rientratiGiocatore: [Reparto]? = nil, rientratiAvversario: [Reparto]? = nil) {
        self.dispersiGiocatore = dispersiGiocatore; self.dispersiAvversario = dispersiAvversario
        self.rientratiGiocatore = rientratiGiocatore; self.rientratiAvversario = rientratiAvversario
        self.identificatore = identificatore; self.casella = casella
        self.sconfitto = sconfitto; self.modo = modo
        self.gruppoGiocatore = gruppoGiocatore; self.gruppoAvversario = gruppoAvversario
        self.composizioneGiocatore = composizioneGiocatore
        self.composizioneAvversario = composizioneAvversario
        self.posizioneGiocatore = posizioneGiocatore
        self.posizioneAvversario = posizioneAvversario
    }

    public var vincitore: Parte { sconfitto.avversaria }
    public func composizione(di parte: Parte) -> [Reparto] {
        parte == .giocatore ? composizioneGiocatore : composizioneAvversario
    }
    public func posizione(di parte: Parte) -> Cella? {
        parte == .giocatore ? posizioneGiocatore : posizioneAvversario
    }
    public func gruppo(di parte: Parte) -> IdGruppo {
        parte == .giocatore ? gruppoGiocatore : gruppoAvversario
    }
    public func dispersi(di parte: Parte) -> Int? {
        parte == .giocatore ? dispersiGiocatore : dispersiAvversario
    }
    /// I reparti dei superstiti di una parte che rientrano in patria (01 §4.10.2): nulli se non ce ne sono.
    public func rientrati(di parte: Parte) -> [Reparto]? {
        parte == .giocatore ? rientratiGiocatore : rientratiAvversario
    }
    /// Una copia con la casella di ripiegamento del GIOCATORE scelta dal giocatore (incarico 25):
    /// la scelta avviene a battaglia conclusa e va iscritta nell'esito, che il giornale registra.
    public func conPosizioneGiocatore(_ cella: Cella) -> EsitoInCampagna {
        EsitoInCampagna(identificatore: identificatore, casella: casella, sconfitto: sconfitto,
                        modo: modo, gruppoGiocatore: gruppoGiocatore, gruppoAvversario: gruppoAvversario,
                        composizioneGiocatore: composizioneGiocatore, composizioneAvversario: composizioneAvversario,
                        posizioneGiocatore: cella, posizioneAvversario: posizioneAvversario,
                        dispersiGiocatore: dispersiGiocatore, dispersiAvversario: dispersiAvversario,
                        rientratiGiocatore: rientratiGiocatore, rientratiAvversario: rientratiAvversario)
    }
}

/// I superstiti di un gruppo che ha lasciato la mappa per RIENTRARE IN PATRIA (01 §4.10.2; decisione del
/// titolare del 5 dicembre 2026; incarico 34): uscito da uno scontro con atomi che, resti compresi, non bastano
/// più a formare uno sciame, il gruppo non è più sulla mappa, ma i suoi uomini non sono perduti. La campagna li
/// tiene fino alla conclusione, quando tornano al regno della loro parte coi superstiti (`PonteRegnoCampagna
/// .esito`). Porta la parte, il nome che il gruppo aveva, la sua categoria e i reparti coi loro tratti.
public struct RientroInPatria: Hashable, Codable, Sendable {
    public let parte: Parte
    public let nome: IdentificatoreDati
    public let categoria: CategoriaFormazione
    public let composizione: [Reparto]

    /// Vero se sono FERITI (incarico 41): uomini che una battaglia ha tolto al gruppo e che guariranno in patria. Nullo
    /// — e omesso — per i superstiti di un gruppo troppo ridotto per restare sul fronte.
    public let feriti: Bool?

    public init(parte: Parte, nome: IdentificatoreDati, categoria: CategoriaFormazione, composizione: [Reparto],
                feriti: Bool? = nil) {
        self.feriti = feriti == true ? true : nil
        self.parte = parte; self.nome = nome; self.categoria = categoria; self.composizione = composizione
    }

    /// Gli atomi che rientrano.
    public var atomi: Int { composizione.reduce(0) { $0 + $1.atomi } }
}

/// Un ARRIVO DALLA PATRIA non ancora giunto (01 §5.2.1; incarico 31): la formazione che il regno ha
/// programmato per una giornata futura della campagna. Finché attende non è un gruppo: non occupa
/// caselle, non agisce, non conta fra i gruppi armati del fronte. All'apertura della giornata
/// dichiarata diventa un gruppo al quartier generale (`MotoreCampagna.consegnaGliArrivi`).
public struct ArrivoInAttesa: Hashable, Codable, Sendable {
    public let giorno: Int
    public let nome: IdentificatoreDati
    public let composizione: [Reparto]
    public let categoria: CategoriaFormazione
    /// Di chi è l'arrivo (incarico 37): nullo per quelli del giocatore, che erano i soli fino alla build 36, e
    /// allora omesso dalla codifica; l'avversario per la riserva e le reclute che il suo regno manda.
    public let parte: Parte?
    /// Vero se chi arriva è stato CHIAMATO dalla patria a campagna aperta (incarico 38), e non è una recluta
    /// che matura nell'anno: se la campagna si conclude prima che arrivi, torna in patria com'era, e non come
    /// una recluta ancora in arrivo. Nullo per ogni altro arrivo, e allora omesso dalla codifica.
    public let chiamato: Bool?

    public init(giorno: Int, nome: IdentificatoreDati, composizione: [Reparto],
                categoria: CategoriaFormazione, parte: Parte? = nil, chiamato: Bool? = nil) {
        self.giorno = giorno; self.nome = nome
        self.composizione = composizione; self.categoria = categoria
        self.parte = parte; self.chiamato = chiamato
    }

    /// La parte a cui l'arrivo appartiene.
    public var diChi: Parte { parte ?? .giocatore }
}

/// UNA CHIAMATA DALLA PATRIA (progetto d'insieme §5.2, §8.1; incarico 38): una formazione che il regno della
/// sua parte manda su un fronte già aperto, e che vi arriva alla giornata dichiarata. È un dato autosufficiente,
/// iscritto nel giornale del fronte come l'esito di una battaglia: rigiocarlo riproduce l'arrivo senza
/// rileggere il regno. Per il giocatore porta il nome della formazione, che essa conserva; per l'avversario il
/// nome lo dà il fronte, dal fondo della lista chiusa, e non lo si dice a nessuno (02 §6.4.1).
public struct ChiamataDallaPatria: Hashable, Codable, Sendable {
    public let parte: Parte
    /// La giornata in cui la formazione arriva al quartier generale.
    public let giorno: Int
    public let nome: IdentificatoreDati?
    public let composizione: [Reparto]
    public let categoria: CategoriaFormazione
    /// Vero se chi arriva è la RISERVA che il governo avversario ha chiamato: a fronte concluso torna riserva.
    public let riserva: Bool?

    public init(parte: Parte, giorno: Int, nome: IdentificatoreDati?, composizione: [Reparto],
                categoria: CategoriaFormazione, riserva: Bool? = nil) {
        self.parte = parte; self.giorno = giorno; self.nome = nome
        self.composizione = composizione; self.categoria = categoria; self.riserva = riserva
    }
}

/// IL RICORDO di una formazione del giocatore che l'avversario ha osservato e non osserva più (progetto
/// d'insieme §5.3; incarico 37): dove l'ha vista l'ultima volta, in quale giornata, e se era armata. È la
/// memoria dello stratega: senza, dimenticava un difensore appena questo usciva dal suo raggio. L'identificatore
/// serve soltanto a non contare due volte la stessa formazione: non esce mai dal Motore.
public struct RicordoDiFormazione: Hashable, Codable, Sendable {
    public let gruppo: IdGruppo
    public var casella: Cella
    public var giorno: Int
    public var armata: Bool

    public init(gruppo: IdGruppo, casella: Cella, giorno: Int, armata: Bool) {
        self.gruppo = gruppo; self.casella = casella; self.giorno = giorno; self.armata = armata
    }
}

/// UNA FORMAZIONE DEL GIOCATORE COM'ERA ALL'APERTURA della giornata (progetto d'insieme §7.4; incarico 41): ciò di
/// cui l'avversario può avere notizia mentre decide. Che ne abbia davvero lo dicono le regole della conoscenza,
/// applicate a questa e non allo stato di adesso.
public struct FormazioneAllApertura: Hashable, Codable, Sendable {
    public let gruppo: IdGruppo
    public let casella: Cella
    public let armata: Bool
    /// Vero se era già nascosta: in agguato da una giornata precedente.
    public let nascosta: Bool
    /// Vero se era senza provviste: chi lo è si vede (RDA-227).
    public let senzaProvviste: Bool

    public init(gruppo: IdGruppo, casella: Cella, armata: Bool, nascosta: Bool, senzaProvviste: Bool) {
        self.gruppo = gruppo; self.casella = casella; self.armata = armata
        self.nascosta = nascosta; self.senzaProvviste = senzaProvviste
    }
}

/// Il CALENDARIO che il regno dichiara alla campagna dell'anno (01 §5.9, §5.6.9.1; incarico 30). Il
/// fronte conserva il proprio calendario in giornate; il calendario dice in quale anno cadono e quante
/// ne conta ciascuna stagione operativa, sicché la campagna sa da sé quando cambia la stagione e
/// quando arriva l'inverno, in cui non si conduce campagna. Le campagne di prova dell'avvio non ne
/// dichiarano alcuno e restano senza stagioni né conclusione, com'erano.
public struct CalendarioDiCampagna: Hashable, Codable, Sendable {
    public let anno: Int
    public let giornatePerStagione: Int
    /// LA GIORNATA DELL'ANNO CON CUI IL FRONTE SI APRE (progetto d'insieme §4.3.1; incarico 38): un fronte
    /// aperto a campagna inoltrata comincia dalla giornata più avanzata che il regno ha raggiunto, e le sue
    /// giornate restano quelle dell'anno — la stagione, l'inverno, gli arrivi. Nulla per il fronte che si
    /// apre con l'anno, com'erano tutti fino alla build 37, e allora omessa dalla codifica.
    public let primaGiornata: Int?

    public init(anno: Int, giornatePerStagione: Int, primaGiornata: Int? = nil) {
        self.anno = anno; self.giornatePerStagione = giornatePerStagione
        self.primaGiornata = primaGiornata == 1 ? nil : primaGiornata
    }

    enum CodingKeys: String, CodingKey {
        case anno
        case giornatePerStagione = "giornate_per_stagione"
        case primaGiornata = "prima_giornata"
    }

    /// La giornata con cui il fronte comincia.
    public var giornoIniziale: Int { primaGiornata ?? 1 }

    /// L'ultima giornata operativa dell'anno: chiusa quella, arriva l'inverno.
    public var ultimaGiornata: Int { giornatePerStagione * Stagione.operative.count }

    /// La stagione in cui cade una giornata della campagna. Oltre l'ultima giornata operativa è
    /// inverno, che non ha giornate (01 §5.9.1.2).
    public func stagione(del giorno: Int) -> Stagione {
        guard giorno >= 1, giorno <= ultimaGiornata else { return .inverno }
        return Stagione.operative[(giorno - 1) / giornatePerStagione]
    }

    /// La data di una giornata della campagna (01 §5.6.10.2).
    public func data(del giorno: Int) -> DataDiCampagna {
        DataDiCampagna(anno: anno, stagione: stagione(del: giorno), giorno: giorno,
                       giornateOperative: ultimaGiornata)
    }
}

/// La data di una giornata (01 §5.6.10.2): l'anno, la stagione, e il giorno sul numero di giornate
/// operative dell'anno. Il giorno è quello del fronte, lo stesso che il registro e gli annunci
/// dichiarano: una sola numerazione, e la stagione ne discende.
public struct DataDiCampagna: Hashable, Sendable {
    public let anno: Int
    public let stagione: Stagione
    public let giorno: Int
    public let giornateOperative: Int
    public init(anno: Int, stagione: Stagione, giorno: Int, giornateOperative: Int) {
        self.anno = anno; self.stagione = stagione
        self.giorno = giorno; self.giornateOperative = giornateOperative
    }
}

/// La CONCLUSIONE di una campagna (01 §5.18; incarico 30, RDA-164; completata dall'incarico 32): per
/// annientamento, quando una parte resta senza gruppi armati; per l'arrivo dell'inverno, che ferma le
/// operazioni (01 §5.9); per la presa del quartier generale; per il richiamo dell'esercito in patria.
public struct ConclusioneCampagna: Hashable, Codable, Sendable {
    public enum Modo: String, Codable, Hashable, Sendable, CaseIterable {
        /// Una parte non ha più gruppi armati sul fronte: vince l'altra.
        case annientamento
        /// È arrivato l'inverno: nessun vincitore, le forze rientrano (01 §5.9).
        case inverno
        /// L'ultimo quartier generale di una parte è caduto: vince chi l'ha preso (01 §5.18.3).
        case presa
        /// Il giocatore ha richiamato l'esercito in patria: conta come perduta (01 §5.18.2).
        case richiamo
    }
    public let modo: Modo
    /// Chi ha vinto; nessuno se l'inverno ha interrotto la campagna. Richiamato l'esercito, l'avversario.
    public let vincitore: Parte?
    /// L'ultima giornata giocata.
    public let giorno: Int

    public init(modo: Modo, vincitore: Parte?, giorno: Int) {
        self.modo = modo; self.vincitore = vincitore; self.giorno = giorno
    }
}

/// Lo stato completo di una campagna (05 §2.6). Un valore, interamente Codable,
/// senza alcun riferimento a schermate o annunci (00 §3.2).
public struct StatoCampagna: Hashable, Codable, Sendable {
    /// La mappa: riferimento alla definizione nei Contenuti più ciò che ne serve
    /// al Motore. In questa unità le caselle non hanno stato mutevole.
    public let mappa: MappaCampagna
    /// La data propria della campagna (01 §5.6.9.1): il giorno È il turno (05 §2.2.2).
    public var giorno: Int
    public var gruppi: [IdGruppo: Gruppo]
    /// Contatore per gli identificatori, deterministico (05 §2.8).
    public var prossimoIdGruppo: Int
    /// Indice del prossimo nome da assegnare: i nomi non si riusano (01 §5.6.0.4).
    public var prossimoIndiceNome: Int
    /// Il registro cronologico, dal più recente al meno recente in presentazione;
    /// qui si conserva in ordine di accadimento e si legge al contrario (02 §6.6).
    public var registro: [VoceRegistro]
    public var prossimoNumeroVoce: Int
    /// Le caselle occupate da forze nemiche (01 §5.2.2.2): ciò che sta alle spalle di
    /// una colonna e ne taglia il rifornimento. L'AVVERSARIO sulla mappa NON esiste
    /// ancora (materia della sessione successiva): questo è il MINIMO indispensabile a
    /// rendere provabile la regola del taglio, un dato dello scenario, e non
    /// l'avversario — dichiarato come anticipazione parziale. In gioco reale è vuoto,
    /// sicché oggi nessun gruppo risulta mai tagliato.
    public var forzeNemiche: Set<Cella>
    /// Le caselle con una struttura di rifornimento — fortezza o magazzino avanzato
    /// (01 §5.2.2.6). Le OPERE non esistono ancora (materia della sessione successiva):
    /// questo è il minimo per rendere provabile la zona di rifornimento, dato dello
    /// scenario, non l'opera. In gioco reale è vuoto.
    public var struttureDiRifornimento: Set<Cella>
    /// La MEMORIA di conoscenza di ciascuna parte: per ogni casella già osservata,
    /// i turni trascorsi dall'ultima osservazione (01 §5.3). L'assenza di una casella
    /// significa mai osservata (inesplorato). L'osservazione CORRENTE — ciò che una
    /// formazione vede ora attorno a sé — non sta qui ma si deriva dalle posizioni
    /// (`MotoreCampagna.conoscenza`), e questa mappa conserva solo il ricordo che
    /// invecchia a ogni fine giornata (`invecchiaLaConoscenza`). Non è nel giornale:
    /// si ricostruisce rigiocando, sicché non tocca lo schema; entra però nell'impronta,
    /// perché due partite con memorie diverse non sono lo stesso stato.
    public var conoscenza: [Parte: [Cella: Int]]
    /// Le caselle che ciascuna parte PRESUME occupate da una colonna avversaria (01 §5.3,
    /// §5.10.1): il seguito dell'itinerario dedotto dagli esploratori quando una colonna si
    /// muove lungo una strada per due caselle consecutive. Danno lo stato di conoscenza
    /// `presunto`, che NON nasce dall'età (a differenza di avvistato) ma dalla deduzione, ed
    /// è la sola sua sorgente (RDA-110). Si azzerano e si ricalcolano a ogni fine giornata
    /// dagli avvistamenti freschi: una presunzione non osservata invecchia con la casella su
    /// cui poggia. Vuote in una partita senza esploratori che deducano.
    public var presunti: [Parte: Set<Cella>]
    /// La MEMORIA per-formazione dell'ultima posizione in cui una parte ha osservato una
    /// formazione AVVERSARIA (01 §5.10.1): per ciascuna parte osservatrice, la casella dove
    /// ha visto l'ultima volta ogni gruppo avversario, per identificatore. È ciò che rende
    /// possibile la deduzione dell'itinerario — «mossa lungo una strada per due caselle
    /// consecutive» richiede di ricordare dov'era la colonna il turno prima — che 01 §5.10.1
    /// e RDA-110 rinviavano esplicitamente a questo blocco (S18). L'identificatore serve solo
    /// internamente: il giocatore non riceve mai il nome della colonna (02 §6.4.1). Entra
    /// nell'impronta come la conoscenza; vuota senza esploratori attivi.
    public var ultimaPosizioneNota: [Parte: [IdGruppo: Cella]]
    /// Le formazioni AVVERSARIE che una parte ha STUDIATO a fondo (01 §5.10.2): per
    /// identificatore. Lo studio porta a confermato la conoscenza della formazione studiata —
    /// composizione, carico e direzione — e quella conoscenza PERSISTE anche se la formazione
    /// esce dall'osservazione: si è appreso ciò che quella colonna trasporta. Il giocatore
    /// riceve i dettagli solo dove la osserva (confermato) E l'ha studiata. Vuota senza studi;
    /// entra nell'impronta come la conoscenza.
    public var studiati: [Parte: Set<IdGruppo>]
    /// Le imboscate SCATTATE in attesa di diventare battaglia (01 §5.11.2): riempita dallo
    /// scatto di fine giornata, la raccoglierà la sessione del passaggio alla battaglia. Vuota
    /// finché nessuna imboscata scatta; entra nell'impronta, perché due partite in cui
    /// un'imboscata è scattata o no non sono lo stesso stato.
    public var imboscateInSospeso: [ImboscataInSospeso]
    /// Le imboscate SCOPERTE dalla ricognizione (01 §5.11.1, incarico 21): per ciascuna parte
    /// osservatrice, le caselle in cui i propri esploratori hanno scoperto un'imboscata avversaria
    /// pendente. È ciò che LEVA l'occultamento — una casella scoperta torna confermata per chi
    /// l'ha scoperta, e vi si vede il gruppo appostato — mentre per chi non ha scoperto la
    /// conoscenza resta retrocessa (§5.11.1). Si azzera all'apertura della giornata come l'ordine
    /// di imboscata: ogni giornata è una nuova imboscata da scoprire (§5.4). Vuota senza
    /// esploratori che scoprano; entra nell'impronta, perché due partite in cui un'imboscata è
    /// scoperta o no non sono lo stesso stato.
    public var imboscateScoperte: [Parte: Set<Cella>]
    /// Le BATTAGLIE IN SOSPESO nate dalla campagna (01 §6.1, §6.3, incarico 24): riempita dallo
    /// scatto delle imboscate e dai contatti armati di fine giornata, la consuma la conclusione
    /// della battaglia. Finché non è vuota la campagna è preclusa (01 §6.4): ogni comando è
    /// respinto col medesimo motivo `battaglia_in_sospeso`, e l'avversario non muove. Vuota nelle
    /// partite che non arrivano a uno scontro; entra nell'impronta, perché due partite in cui una
    /// battaglia è in sospeso o no non sono lo stesso stato.
    public var battaglieInSospeso: [BattagliaInSospeso]
    /// Il CALENDARIO della campagna (01 §5.9, incarico 30): lo dichiara il regno alla campagna
    /// dell'anno. Nullo nelle campagne di prova dell'avvio e negli scenari di verifica, che restano
    /// senza stagioni e senza conclusione; facoltativo, sicché le istantanee scritte prima si
    /// rileggono identiche e, dove è nullo, si riscrivono identiche al byte.
    public var calendario: CalendarioDiCampagna?
    /// La CONCLUSIONE della campagna (incarico 30, RDA-164): nulla finché è in corso. Conclusa la
    /// campagna ogni comando è respinto col medesimo motivo e nulla più avanza. Si pone soltanto
    /// nella campagna che dichiara un calendario.
    public var conclusione: ConclusioneCampagna?
    /// I NOMI che questa campagna non assegna più (01 §5.6.0.4; incarico 31): quelli che il regno
    /// tiene per le proprie formazioni — al fronte, in patria o in arrivo — e quelli che
    /// l'avversario ha preso, alla nascita della campagna, dal fondo della lista. Un gruppo che
    /// nasce sul fronte, cioè un distaccamento, prende il primo nome della lista chiusa che non sia
    /// fra questi (`MotoreCampagna.prossimoNomeLibero`). Nullo nelle campagne di prova, dove la
    /// lista si scorre in ordine com'era; facoltativo, come il calendario, per le istantanee.
    public var nomiRiservati: [IdentificatoreDati]?
    /// Gli ARRIVI DALLA PATRIA non ancora giunti (incarico 31), nell'ordine in cui arriveranno.
    /// Nullo nelle campagne che non ne dichiarano; vuoto quando sono giunti tutti.
    public var arriviInAttesa: [ArrivoInAttesa]?
    /// Le REGOLE con cui la campagna è nata (incarico 32). Nulle nelle campagne che non ne dichiarano;
    /// facoltative, come il calendario, per le istantanee scritte prima.
    public var regole: RegoleDiCampagna?
    /// Le OCCUPAZIONI dei quartieri generali in corso (01 §5.18.3; incarico 32). Nulle finché non ne
    /// comincia una; facoltative, come il calendario, per le istantanee.
    public var occupazioni: [OccupazioneDelQuartierGenerale]?
    /// I quartieri generali PRESI, nell'ordine in cui sono caduti (01 §5.18.3.4). Con un quartier
    /// generale per parte la campagna finisce con la prima caduta.
    public var quartieriGeneraliPresi: [Cella]?
    /// Le FORTEZZE, che valgono come quartieri generali (01 §5.14.3): nulle in gioco, dove le opere non
    /// esistono ancora.
    public var fortezze: [Fortezza]?
    /// I SUPERSTITI CHE RIENTRANO IN PATRIA (01 §4.10.2; incarico 34): i gruppi, delle due parti, che hanno
    /// lasciato la mappa dopo uno scontro perché non formavano più uno sciame, nell'ordine in cui l'hanno
    /// lasciata. Tornano al regno della loro parte con la conclusione. Nulli finché nessuno rientra;
    /// facoltativi, come il calendario, per le istantanee scritte prima.
    public var rientratiInPatria: [RientroInPatria]?
    /// LA MEMORIA DELLO STRATEGA avversario (incarico 37): le formazioni del giocatore che ha osservato, dove e
    /// quando. Nulla nelle campagne nate prima, e finché non osserva nulla; facoltativa, come il calendario.
    public var ricordiAvversari: [RicordoDiFormazione]?
    /// I NOMI dei gruppi avversari che vengono dalla RISERVA chiamata dal loro governo (incarico 37): a
    /// campagna conclusa tornano alla riserva e non al presidio del fronte. Nulli se non ce ne sono.
    public var riservaAvversaria: [IdentificatoreDati]?
    /// IL LIMITE DEL CALENDARIO (01 §5.6.9.1; progetto d'insieme §4.3.1; incarico 38): la giornata alla quale
    /// questo fronte è BLOCCATO, perché è avanti dello scarto massimo sul più arretrato dei fronti aperti.
    /// Raggiunta quella giornata non vi si danno ordini, l'avversario non vi muove e nessuna giornata vi si
    /// chiude, finché il regno non alza il limite. Nullo quando nessun altro fronte lo trattiene; facoltativo,
    /// come il calendario, per le istantanee scritte prima.
    public var limiteDelGiorno: Int?
    /// I GIORNI DI VIVERI IN PIÙ che le scorte comprate in patria danno ai gruppi del giocatore che lasciano la
    /// portata dei propri rifornimenti da adesso (01 §5.6.5.2; incarico 40): chi l'ha già lasciata tiene i suoi.
    /// Nulli — e allora omessi, come il limite — se il regno non ne ha comprate. Li dà il regno: alla nascita del
    /// fronte con le regole, e a fronte aperto con una riga del giornale, come il limite del calendario.
    public var scorte: Int?
    /// I GRUPPI DEL GIOCATORE CHE SI SONO RIUNITI OGGI, com'erano all'apertura della giornata (progetto d'insieme
    /// §7.4; incarico 41; RDA-239). L'avversario muove dopo il giocatore e decide su ciò che vedeva all'apertura:
    /// la riunione non gliela rivela nessuno, come non gli si rivela chi si è staccato oggi (`distaccatoIl`). Si
    /// svuota con l'apertura seguente e con una battaglia; nullo — e allora omesso — quando nessuno si è riunito,
    /// e nelle campagne nate prima della quinta edizione.
    public var riunitiOggi: [FormazioneAllApertura]?
    /// IL METEO del fronte (incarico 41): che tempo fa, e la previsione. Nullo — e allora omesso — dove non piove mai.
    public var meteo: MeteoDiCampagna?
    /// Il caso dei guasti delle macchine (01 §12.2; incarico 43): una sequenza sua, accanto a quella del meteo. Nullo nei fronti
    /// nati prima della settima edizione, e allora omesso.
    public var guasti: GeneratoreDelCaso?

    public init(mappa: MappaCampagna, giorno: Int, gruppi: [IdGruppo: Gruppo],
                prossimoIdGruppo: Int, prossimoIndiceNome: Int,
                registro: [VoceRegistro], prossimoNumeroVoce: Int,
                forzeNemiche: Set<Cella> = [], struttureDiRifornimento: Set<Cella> = [],
                conoscenza: [Parte: [Cella: Int]] = [:],
                presunti: [Parte: Set<Cella>] = [:],
                ultimaPosizioneNota: [Parte: [IdGruppo: Cella]] = [:],
                studiati: [Parte: Set<IdGruppo>] = [:],
                imboscateInSospeso: [ImboscataInSospeso] = [],
                imboscateScoperte: [Parte: Set<Cella>] = [:],
                battaglieInSospeso: [BattagliaInSospeso] = [],
                calendario: CalendarioDiCampagna? = nil,
                conclusione: ConclusioneCampagna? = nil,
                nomiRiservati: [IdentificatoreDati]? = nil,
                arriviInAttesa: [ArrivoInAttesa]? = nil,
                regole: RegoleDiCampagna? = nil,
                occupazioni: [OccupazioneDelQuartierGenerale]? = nil,
                quartieriGeneraliPresi: [Cella]? = nil, fortezze: [Fortezza]? = nil,
                rientratiInPatria: [RientroInPatria]? = nil,
                ricordiAvversari: [RicordoDiFormazione]? = nil,
                riservaAvversaria: [IdentificatoreDati]? = nil) {
        self.ricordiAvversari = ricordiAvversari
        self.riservaAvversaria = riservaAvversaria
        self.mappa = mappa; self.giorno = giorno; self.gruppi = gruppi
        self.prossimoIdGruppo = prossimoIdGruppo
        self.prossimoIndiceNome = prossimoIndiceNome
        self.registro = registro; self.prossimoNumeroVoce = prossimoNumeroVoce
        self.forzeNemiche = forzeNemiche; self.struttureDiRifornimento = struttureDiRifornimento
        self.conoscenza = conoscenza
        self.presunti = presunti
        self.ultimaPosizioneNota = ultimaPosizioneNota
        self.studiati = studiati
        self.imboscateInSospeso = imboscateInSospeso
        self.imboscateScoperte = imboscateScoperte
        self.battaglieInSospeso = battaglieInSospeso
        self.calendario = calendario
        self.conclusione = conclusione
        self.nomiRiservati = nomiRiservati
        self.arriviInAttesa = arriviInAttesa
        self.regole = regole
        self.occupazioni = occupazioni
        self.quartieriGeneraliPresi = quartieriGeneraliPresi
        self.fortezze = fortezze
        self.rientratiInPatria = rientratiInPatria
    }

    /// La data della giornata in corso, se la campagna dichiara un calendario (01 §5.6.10.2).
    public var data: DataDiCampagna? { calendario?.data(del: giorno) }

    /// Vero se il fronte è BLOCCATO dallo scarto fra i calendari (01 §5.6.9.1): ha raggiunto la giornata del
    /// suo limite. Un fronte concluso non è bloccato: non avanza più comunque.
    public var eBloccato: Bool { conclusione == nil && limiteDelGiorno.map { giorno >= $0 } ?? false }

    /// Chi ha aperto il fronte, cioè chi attacca (progetto d'insieme §4.4.2; incarico 38): il giocatore, salvo
    /// che le regole dicano l'avversario.
    public var attaccante: Parte { regole?.attaccante ?? .giocatore }

    /// Gli arrivi dalla patria di una giornata, come fatti da dire (01 §5.2.1, §5.17.1). Quelli della
    /// giornata d'apertura li consegna la fabbrica nello stato iniziale, dove non c'è ancora chi li
    /// ascolti: chi apre la campagna li legge di qui e li dice quando la mappa è comparsa (incarico 32).
    public func arriviDallaPatria(delGiorno giorno: Int) -> [EventoCampagna] {
        registro.compactMap { voce in
            guard voce.giorno == giorno, case .arrivoDallaPatria(let nome, let casella) = voce.fatto,
                  let gruppo = gruppi.values.first(where: { $0.parte == .giocatore && $0.nome == nome })
            else { return nil }
            return .arrivoDallaPatria(gruppo: gruppo.id, nome: nome, casella: casella)
        }
    }

    /// Vero se la campagna è nata con le regole della seconda edizione (incarico 37).
    public var secondaEdizione: Bool { regole?.secondaEdizione == true }
    /// Vero se la campagna è nata con le regole della terza edizione, o successive (incarico 39).
    public var terzaEdizione: Bool { regole?.terzaEdizione == true }
    /// Vero se la campagna è nata con le regole della quarta edizione, o successive (incarico 40).
    public var quartaEdizione: Bool { regole?.quartaEdizione == true }
    /// Vero se la campagna è nata con le regole della quinta edizione, o successive (incarico 41).
    public var quintaEdizione: Bool { regole?.quintaEdizione == true }
    /// Vero se la campagna è nata con le regole della sesta edizione, o successive (incarico 42).
    public var sestaEdizione: Bool { regole?.sestaEdizione == true }
    /// Vero se la campagna è nata con le regole della settima edizione, o successive (incarico 43).
    public var settimaEdizione: Bool { regole?.settimaEdizione == true }
    /// Dell'ottava edizione (incarico 44).
    public var ottavaEdizione: Bool { regole?.ottavaEdizione == true }

    /// Quanti gruppi ARMATI ha una parte sul fronte: senza, non può più combattere (RDA-164).
    public func gruppiArmati(di parte: Parte) -> Int {
        gruppi.values.filter { $0.parte == parte && $0.categoria.eArmata }.count
    }

    /// La battaglia in sospeso in una casella, se ve n'è una (01 §6.2): il comando di
    /// apertura la offre e il segno della casella la dichiara.
    public func battagliaInSospeso(su casella: Cella) -> BattagliaInSospeso? {
        battaglieInSospeso.first { $0.casella == casella }
    }

    public var griglia: GrigliaCampagna { mappa.griglia }

    /// Ordine deterministico dei gruppi (per risoluzioni, rotori e impronte).
    public var gruppiOrdinati: [Gruppo] { gruppi.values.sorted { $0.id < $1.id } }

    /// Il gruppo che occupa una casella, se esiste. Derivato dai fatti, mai duplicato.
    /// Ogni casella contiene al massimo una formazione per parte (01 §5.6.0.2).
    public func occupante(di casella: Cella, parte: Parte = .giocatore) -> Gruppo? {
        gruppi.values.first { $0.posizione == casella && $0.parte == parte }
    }

    /// I propri gruppi che non hanno ancora agito, in ordine di lettura della
    /// casella: alimenta il conteggio dello stato e il salto diretto (02 §6.5.1, §7.3).
    /// Un gruppo in marcia lunga NON vi compare, perché non attende alcuna decisione:
    /// la sua giornata è consumata dalla marcia (01 §5.16.1, `haConclusoLaGiornata`).
    public func gruppiInAttesa(di parte: Parte = .giocatore) -> [Gruppo] {
        gruppi.values
            .filter { $0.parte == parte && !$0.haConclusoLaGiornata }
            .sorted { $0.posizione == $1.posizione ? $0.id < $1.id : $0.posizione < $1.posizione }
    }

    /// I propri gruppi impegnati in una marcia lunga, in ordine di lettura:
    /// l'informazione di stato li dichiara a parte (01 §5.16).
    public func gruppiInMarcia(di parte: Parte = .giocatore) -> [Gruppo] {
        gruppi.values
            .filter { $0.parte == parte && $0.inMarcia }
            .sorted { $0.posizione == $1.posizione ? $0.id < $1.id : $0.posizione < $1.posizione }
    }

    public func gruppi(di parte: Parte) -> [Gruppo] {
        gruppi.values.filter { $0.parte == parte }
            .sorted { $0.posizione == $1.posizione ? $0.id < $1.id : $0.posizione < $1.posizione }
    }
}
