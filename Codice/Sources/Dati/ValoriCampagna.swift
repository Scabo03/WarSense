import Foundation

// I tipi dei valori del piano di campagna (05 §7.5, §7.6). Come per la battaglia,
// il Motore li riceve già validati e nessun numero vive nel codice (00 §13.1).

/// I tre formati fissi della mappa di campagna (01 §5.1). Le dimensioni stanno
/// nei dati e non nel codice: qui vive soltanto la forma della voce.
public struct FormatoMappa: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let righe: Int
    public let colonne: Int
    public init(identificatore: IdentificatoreDati, righe: Int, colonne: Int) {
        self.identificatore = identificatore
        self.righe = righe
        self.colonne = colonne
    }
}

/// La qualificazione di una casella (01 §5.1.2). L'insieme è chiuso: un terreno
/// ignoto è respinto in caricamento, come i ganci delle caratteristiche (05 §7.7).
/// La mappa è interamente percorribile: nessun terreno è interdetto.
public enum TerrenoCasella: String, Codable, Hashable, Sendable, CaseIterable {
    /// La condizione ordinaria: non si annuncia (02 §8.7.1).
    case aperto
    /// Bosco o zona alberata: abilita la costruzione di macchine sul posto (01 §5.12).
    case bosco
    /// Acqua: fiume, rigagnolo, stagno o sorgente (01 §5.1.2).
    case acqua
}

/// I tipi di strada previsti (01 §5.5.3, §5.14.4). Il loro effetto sul ritmo di
/// marcia e sulla lunghezza della colonna è materia dell'unità successiva: qui la
/// strada è proprietà dichiarata della casella ed elemento di orientamento
/// (01 §5.14.4.1, «il tipo di strada fa parte di ciò che la casella dichiara»).
public enum TipoStrada: String, Codable, Hashable, Sendable, CaseIterable {
    /// La condizione ordinaria: non si annuncia (02 §8.7.1).
    case nessuna
    case sterrata
    case battuta
    case lastricata
}

/// Ciò che una casella dichiara oltre la condizione ordinaria (05 §7.6).
/// Nel file di mappa si elencano soltanto le caselle che si scostano
/// dall'ordinario: terreno aperto e nessuna strada non si scrivono.
public struct DescrizioneCasella: Codable, Hashable, Sendable {
    public let riga: Int
    public let colonna: Int
    public let terreno: TerrenoCasella
    public let strada: TipoStrada
    public init(riga: Int, colonna: Int, terreno: TerrenoCasella = .aperto,
                strada: TipoStrada = .nessuna) {
        self.riga = riga; self.colonna = colonna
        self.terreno = terreno; self.strada = strada
    }
    enum CodingKeys: String, CodingKey { case riga, colonna, terreno, strada }
    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        riga = try c.decode(Int.self, forKey: .riga)
        colonna = try c.decode(Int.self, forKey: .colonna)
        terreno = try c.decodeIfPresent(TerrenoCasella.self, forKey: .terreno) ?? .aperto
        strada = try c.decodeIfPresent(TipoStrada.self, forKey: .strada) ?? .nessuna
    }
}

/// La definizione dichiarativa di una mappa di campagna (05 §7.6). È contenuto e
/// non codice: le dimensioni vengono dal formato, le qualificazioni dalle voci.
public struct DefinizioneMappa: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let formato: IdentificatoreDati
    /// Le sole caselle che si scostano dalla condizione ordinaria.
    public let caselle: [DescrizioneCasella]
    /// La strettoia, al più una per mappa e non presente in ogni mappa (01 §5.1.3).
    public let strettoia: PosizioneMappa?
    /// I quartier generali, uno per parte, ciascuno in ultima riga dalla propria
    /// parte (01 §5.2.1, §5.14.3.2).
    public let quartierGenerali: QuartierGenerali
    /// Dove su questa mappa si costruisce la fortezza (01 §5.14.3: verso il centro; incarico 42). Nulla nelle mappe che non
    /// ne ammettono una.
    public let piazzaforte: PosizioneMappa?

    enum CodingKeys: String, CodingKey {
        case identificatore, formato, caselle, strettoia, piazzaforte
        case quartierGenerali = "quartier_generali"
    }
}

/// I due quartier generali di una mappa. Voci nominate anziché dizionario per
/// parte: un dizionario con chiave enumerativa obbligherebbe a rendere `Parte`
/// rappresentabile come chiave di codifica, il che cambierebbe la forma delle
/// istantanee di battaglia già scritte su disco. Il formato di salvataggio non
/// si tocca per una comodità di scrittura.
public struct QuartierGenerali: Codable, Hashable, Sendable {
    public let giocatore: PosizioneMappa
    public let avversario: PosizioneMappa
    public init(giocatore: PosizioneMappa, avversario: PosizioneMappa) {
        self.giocatore = giocatore; self.avversario = avversario
    }
    public func posizione(di parte: Parte) -> PosizioneMappa {
        parte == .giocatore ? giocatore : avversario
    }
}

/// Una posizione sulla mappa, come compare nei file dei dati. Il Motore la traduce
/// nel proprio tipo di cella: i Dati non conoscono la geometria.
public struct PosizioneMappa: Codable, Hashable, Sendable {
    public let riga: Int
    public let colonna: Int
    public init(riga: Int, colonna: Int) { self.riga = riga; self.colonna = colonna }
}

/// L'elenco chiuso e ordinato dei nomi che il gioco assegna ai gruppi (01 §5.6.0.4).
/// Il file dei valori dichiara le CHIAVI, in ordine fisso e prevedibile; il nome
/// parlato lo risolve il pacchetto dei testi, perché è testo (00 §14.1).
public struct NomiGruppi: Codable, Hashable, Sendable {
    public let chiavi: [IdentificatoreDati]
}

/// I valori della marcia (01 §5.6.3.1, §5.6.3.2). La velocità di una colonna si
/// manifesta come NUMERO DI GIORNI necessari a entrare in una casella adiacente:
/// non esistono percorsi di più caselle in un turno, e la casella resta l'unità
/// dello spostamento.
///
/// Su quella medesima grandezza — un solo numero, senza regole che si sommino in
/// modo opaco — agiscono la natura della casella di partenza e quella della casella
/// di arrivo con pesi distinti, il tipo di strada e il costo fisso della strettoia
/// (01 §5.6.3.2). Tutti confluiscono nel valore che `MotoreCampagna.costoInGiorni`
/// somma e satura a uno: nessuna regola separata, un solo numero. Il VOLUME della
/// colonna, quinto fattore di 01 §5.6.3.2, non agisce ancora perché il gruppo non
/// ha composizione in questa unità (`impatto-marcia-lunga.md` §1 lo rinvia): la
/// firma di `costoInGiorni` riceve già lo stato e vi leggerà il volume quando la
/// composizione esisterà, senza spostare il punto di calcolo (RDA-75). Tutti i pesi
/// sono PROVVISORI e si tarano giocando; il minimo di uno resta FISSATO (00 §13.6).
public struct ValoriMarcia: Codable, Hashable, Sendable {
    /// Il costo base in giorni dello scatto fra due caselle adiacenti. Provvisorio: uno.
    public let costoGiorniBase: Int
    /// Il numero delle posizioni in cui l'avanzamento visivo si discretizza dentro
    /// la casella (01 §5.6.3.4): nove, disposte a quadrato. FISSATO dal documento.
    public let posizioniVisive: Int
    /// Il peso della natura della casella DI PARTENZA, per terreno (chiave = rawValue
    /// di `TerrenoCasella`). Il costo grava sul tragitto reale, e i due pesi non sono
    /// necessariamente uguali (01 §5.6.3.2).
    public let pesoTerrenoPartenza: [String: Int]
    /// Il peso della natura della casella DI ARRIVO, per terreno.
    public let pesoTerrenoArrivo: [String: Int]
    /// L'effetto del tipo di strada della casella di arrivo (chiave = rawValue di
    /// `TipoStrada`): negativo per le strade che accorciano il tempo. Il costo non
    /// scende comunque sotto uno (saturazione nel Motore).
    public let pesoStradaArrivo: [String: Int]
    /// Il costo fisso aggiuntivo dell'attraversare la strettoia (01 §5.1.3, §5.6.3.2).
    public let costoStrettoia: Int
    /// Il volume oltre il quale la colonna spende un giorno in più (01 §5.6.3.2,
    /// quinto fattore): i giorni aggiuntivi sono il volume del gruppo diviso questa
    /// soglia, per troncamento. È il coefficiente che lega volume e costo (01 §5.6.3:
    /// «una colonna più voluminosa è più lunga e percorre meno strada»). PROVVISORIO
    /// e da tarare giocando; almeno uno, o la divisione sarebbe per zero.
    public let sogliaVolumePerGiornoAggiuntivo: Int
    /// La stessa soglia com'era per le campagne nate con la PRIMA edizione delle regole (progetto d'insieme
    /// §7.3; incarico 37): una campagna prosegue con le regole con cui è nata, e il passo delle colonne è una
    /// di quelle — rigiocato con la soglia nuova, il giornale di una campagna in corso darebbe marce di altra
    /// durata. Assente, le campagne di ogni edizione hanno la stessa soglia.
    public let sogliaVolumeDellaPrimaEdizione: Int?
    /// QUANTE MARCE FORZATE un gruppo può fare prima di doversi riposare (01 §5.6.4; 03 §4.2.1; incarico 41): due o
    /// tre, decisione di progetto e non dato storico. Assente, nessuno forza la marcia.
    public let marceForzatePrimaDelRiposo: Int?

    /// I valori della marcia per una campagna della prima edizione delle regole: gli stessi, con la soglia
    /// del volume di allora.
    public var dellaPrimaEdizione: ValoriMarcia {
        guard let soglia = sogliaVolumeDellaPrimaEdizione else { return self }
        return ValoriMarcia(costoGiorniBase: costoGiorniBase, posizioniVisive: posizioniVisive,
                            pesoTerrenoPartenza: pesoTerrenoPartenza, pesoTerrenoArrivo: pesoTerrenoArrivo,
                            pesoStradaArrivo: pesoStradaArrivo, costoStrettoia: costoStrettoia,
                            sogliaVolumePerGiornoAggiuntivo: soglia, sogliaVolumeDellaPrimaEdizione: soglia,
                            marceForzatePrimaDelRiposo: marceForzatePrimaDelRiposo)
    }

    public init(costoGiorniBase: Int, posizioniVisive: Int,
                pesoTerrenoPartenza: [String: Int], pesoTerrenoArrivo: [String: Int],
                pesoStradaArrivo: [String: Int], costoStrettoia: Int,
                sogliaVolumePerGiornoAggiuntivo: Int, sogliaVolumeDellaPrimaEdizione: Int? = nil,
                marceForzatePrimaDelRiposo: Int? = nil) {
        self.marceForzatePrimaDelRiposo = marceForzatePrimaDelRiposo
        self.costoGiorniBase = costoGiorniBase
        self.posizioniVisive = posizioniVisive
        self.pesoTerrenoPartenza = pesoTerrenoPartenza
        self.pesoTerrenoArrivo = pesoTerrenoArrivo
        self.pesoStradaArrivo = pesoStradaArrivo
        self.costoStrettoia = costoStrettoia
        self.sogliaVolumePerGiornoAggiuntivo = sogliaVolumePerGiornoAggiuntivo
        self.sogliaVolumeDellaPrimaEdizione = sogliaVolumeDellaPrimaEdizione
    }

    enum CodingKeys: String, CodingKey {
        case costoGiorniBase = "costo_giorni_base"
        case posizioniVisive = "posizioni_visive"
        case pesoTerrenoPartenza = "peso_terreno_partenza"
        case pesoTerrenoArrivo = "peso_terreno_arrivo"
        case pesoStradaArrivo = "peso_strada_arrivo"
        case costoStrettoia = "costo_strettoia"
        case sogliaVolumePerGiornoAggiuntivo = "soglia_volume_per_giorno_aggiuntivo"
        case marceForzatePrimaDelRiposo = "marce_forzate_prima_del_riposo"
        case sogliaVolumeDellaPrimaEdizione = "soglia_volume_della_prima_edizione"
    }
}

/// I valori della conoscenza incompleta (01 §5.3, 03 §4.8): PROVVISORI. Il raggio di
/// osservazione — quante caselle attorno a una formazione risultano confermate — e la
/// soglia oltre la quale il confermato decade in avvistato (03 §4.8.1). I documenti
/// dichiarano queste grandezze e ne rimandano il numero alla realizzazione; entrambe
/// sono qui col contrassegno di provvisorietà, da tarare giocando.
public struct ValoriConoscenza: Codable, Hashable, Sendable {
    /// Il raggio di osservazione in caselle (distanza ortogonale): zero = solo la
    /// casella della formazione; uno = anche le adiacenti. PROVVISORIO (03 §4.8.2).
    public let raggioOsservazione: Int
    /// I turni dopo i quali il confermato decade in avvistato: il decadimento deve
    /// mordere, perché la certezza resti rara (03 §4.8.1). PROVVISORIO; almeno uno.
    public let sogliaConfermatoInAvvistato: Int

    public init(raggioOsservazione: Int, sogliaConfermatoInAvvistato: Int) {
        self.raggioOsservazione = raggioOsservazione
        self.sogliaConfermatoInAvvistato = sogliaConfermatoInAvvistato
    }

    enum CodingKeys: String, CodingKey {
        case raggioOsservazione = "raggio_osservazione"
        case sogliaConfermatoInAvvistato = "soglia_confermato_in_avvistato"
    }
}

/// Il CARATTERE dell'avversario di campagna (01 §12.1, §14.3): le grandezze da cui
/// discendono le sue scelte, PROVVISORIE e nei dati, mai nel codice (00 §13.1,
/// incarico 18). Nessuna è un tiro di dado: sono pesi di una valutazione deterministica
/// (RDA-114). La condotta assegna a ciascuna mossa candidata un punteggio intero, somma
/// pesata di quattro spinte, e sceglie il punteggio massimo rompendo le parità per
/// ordine di lettura della casella (RDA-07). L'aggressività e le altre spinte sono le
/// manopole da tarare con le simulazioni: alte, l'avversario preme; basse, temporeggia.
///
/// L'ORDINE delle valutazioni, che il titolare deve poter leggere nel comportamento, è
/// quello dei pesi in DIMINUZIONE nei valori di fabbrica: prima difende il proprio
/// quartier generale quando è minacciato (peso massimo), poi minaccia il rifornimento
/// del giocatore mettendosi alle spalle di una sua formazione nota, poi avanza verso il
/// quartier generale del giocatore; in assenza di guadagno, presidia. L'AGGIRAMENTO
/// (01 §5.13) non è un peso ma un tratto costante dell'avanzata: la distanza-obiettivo
/// si misura AGGIRANDO le formazioni note (un cammino che le tratta come ostacoli),
/// sicché una formazione che sbarra la via diretta spinge l'avversario a girarle intorno
/// anziché ammassarvisi, che è la mossa voluta e non un difetto.
public struct ValoriCondotta: Codable, Hashable, Sendable {
    /// Peso dell'AVANZATA verso il quartier generale del giocatore, misurata aggirando
    /// le formazioni note: è l'aggressività, la propensione a puntare l'obiettivo e a
    /// cercare lo scontro (01 §14.3, §6.1.3). PROVVISORIO.
    public let aggressivita: Int
    /// Peso del METTERSI ALLE SPALLE di una formazione nota del giocatore, per tagliarle
    /// il rifornimento (01 §5.2.2, §5.2.3). PROVVISORIO.
    public let minacciaRifornimento: Int
    /// Peso della DIFESA del proprio quartier generale quando una formazione nota del
    /// giocatore gli è vicina (01 §5.2.1). PROVVISORIO.
    public let difesaQuartierGenerale: Int
    /// La distanza in caselle entro cui una formazione nota del giocatore rende il
    /// proprio quartier generale «minacciato» e accende la difesa. PROVVISORIO; almeno uno.
    public let sogliaDifesaQuartierGenerale: Int
    /// Peso dell'ENTRARE nel quartier generale del giocatore, dove la campagna dichiara la regola
    /// della presa (01 §5.18.3; incarico 32): maggiore della minaccia al rifornimento, o l'avversario
    /// a un passo dal quartier generale preferirebbe girargli intorno. PROVVISORIO.
    public let presaQuartierGenerale: Int

    public init(aggressivita: Int, minacciaRifornimento: Int, difesaQuartierGenerale: Int,
                sogliaDifesaQuartierGenerale: Int, presaQuartierGenerale: Int) {
        self.aggressivita = aggressivita
        self.minacciaRifornimento = minacciaRifornimento
        self.difesaQuartierGenerale = difesaQuartierGenerale
        self.sogliaDifesaQuartierGenerale = sogliaDifesaQuartierGenerale
        self.presaQuartierGenerale = presaQuartierGenerale
    }

    enum CodingKeys: String, CodingKey {
        case aggressivita
        case minacciaRifornimento = "minaccia_rifornimento"
        case difesaQuartierGenerale = "difesa_quartier_generale"
        case sogliaDifesaQuartierGenerale = "soglia_difesa_quartier_generale"
        case presaQuartierGenerale = "presa_quartier_generale"
    }
}

/// I valori della RICOGNIZIONE e del suo rischio deterministico (01 §5.4, §5.10.2, §12):
/// PROVVISORI e nei dati, mai nel codice (00 §13.1). Nessuno è un tiro di dado: sono i pesi
/// e le soglie di un confronto deterministico fra la competenza degli esploratori e
/// l'insidiosità della zona (01 §5.4: «la riuscita discende dalla competenza … e dalle
/// condizioni, non da un'estrazione»). Il margine è `competenza − insidiosità`; l'esito è la
/// fascia in cui cade, in ordine decrescente: riuscita, a mani vuote, notati, perduti.
public struct ValoriRicognizione: Codable, Hashable, Sendable {
    /// Il raggio (ortogonale) entro cui un'esplorazione riuscita rivela le caselle attorno
    /// all'esploratore (01 §5.4): maggiore del raggio di osservazione ordinario, o esplorare
    /// non aggiungerebbe nulla. PROVVISORIO.
    public let raggioEsplorazione: Int
    /// L'insidiosità di base di ogni zona da esplorare. PROVVISORIA.
    public let insidiositaBase: Int
    /// Quanto ogni casella di profondità nel campo avversario — la distanza ortogonale
    /// dell'esploratore dal proprio quartier generale — aggiunge all'insidiosità (01 §5.4):
    /// più lontano dalla base, più rischio. PROVVISORIO.
    public let pesoProfondita: Int
    /// Quanto ogni gruppo armato avversario vicino aggiunge all'insidiosità. PROVVISORIO.
    public let pesoNemiciVicini: Int
    /// Il raggio (ortogonale) entro cui un gruppo armato avversario conta come «vicino»
    /// all'esploratore che esplora. PROVVISORIO.
    public let raggioNemiciVicini: Int
    /// Il margine (competenza meno insidiosità) è confrontato con lo zero e con due soglie:
    /// se non negativo, l'esplorazione RIESCE; se sopra `-sogliaManiVuote`, torna A MANI
    /// VUOTE; se sopra `-sogliaNotati`, gli esploratori si fanno NOTARE; sotto, si PERDONO.
    /// Deve valere `0 < sogliaManiVuote < sogliaNotati`. PROVVISORIE.
    public let sogliaManiVuote: Int
    public let sogliaNotati: Int

    public init(raggioEsplorazione: Int, insidiositaBase: Int, pesoProfondita: Int,
                pesoNemiciVicini: Int, raggioNemiciVicini: Int,
                sogliaManiVuote: Int, sogliaNotati: Int) {
        self.raggioEsplorazione = raggioEsplorazione
        self.insidiositaBase = insidiositaBase
        self.pesoProfondita = pesoProfondita
        self.pesoNemiciVicini = pesoNemiciVicini
        self.raggioNemiciVicini = raggioNemiciVicini
        self.sogliaManiVuote = sogliaManiVuote
        self.sogliaNotati = sogliaNotati
    }

    enum CodingKeys: String, CodingKey {
        case raggioEsplorazione = "raggio_esplorazione"
        case insidiositaBase = "insidiosita_base"
        case pesoProfondita = "peso_profondita"
        case pesoNemiciVicini = "peso_nemici_vicini"
        case raggioNemiciVicini = "raggio_nemici_vicini"
        case sogliaManiVuote = "soglia_mani_vuote"
        case sogliaNotati = "soglia_notati"
    }
}

/// I valori della PRESA DEL QUARTIER GENERALE (01 §5.18.3, 03 §4.12.1; incarico 32): quante giornate di
/// fila un gruppo armato deve tenere un quartier generale dell'altra parte, senza esserne scacciato,
/// perché sia preso. PROVVISORIO, nei dati e mai nel codice (00 §13.1). Vale quello del momento in cui la
/// campagna nasce: lo scenario lo porta con sé, e una campagna in corso non lo vede cambiare.
public struct ValoriPresa: Codable, Hashable, Sendable {
    public let giornateDiOccupazione: Int

    public init(giornateDiOccupazione: Int) { self.giornateDiOccupazione = giornateDiOccupazione }

    enum CodingKeys: String, CodingKey { case giornateDiOccupazione = "giornate_di_occupazione" }
}

/// I VIVERI (01 §5.6.5; progetto d'insieme §6.3, §7.8; incarico 39; RDA-225): ciò che logora chi sta lontano
/// dai propri rifornimenti. Un gruppo porta con sé i giorni di viveri della sua AUTONOMIA; finché sta nella
/// propria metà della mappa, o in una zona di rifornimento, la catena glieli rinnova ogni giornata; oltre, li
/// consuma, uno per giornata. Finiti i viveri è senza provviste, col corso di sempre (01 §5.2.2.4): due
/// giornate, poi la sosta; e la sosta con raccolta, compiuta oltre la portata della catena, dà i giorni della
/// RACCOLTA (01 §5.6.5: oltre il raggio non si muore, ci si ferma). PROVVISORI, nei dati e mai nel codice.
public struct ValoriViveri: Codable, Hashable, Sendable {
    /// I giorni di viveri che un gruppo porta quando lascia la portata dei propri rifornimenti.
    public let autonomia: Int
    /// I giorni di viveri che la sosta con raccolta dà a chi li aveva finiti, oltre la portata della catena.
    public let giorniDallaRaccolta: Int
    /// A quanti giorni dalla fine dei viveri il gioco avvisa.
    public let avvisoAGiorni: Int

    public init(autonomia: Int, giorniDallaRaccolta: Int, avvisoAGiorni: Int) {
        self.autonomia = autonomia; self.giorniDallaRaccolta = giorniDallaRaccolta; self.avvisoAGiorni = avvisoAGiorni
    }

    enum CodingKeys: String, CodingKey {
        case autonomia
        case giorniDallaRaccolta = "giorni_dalla_raccolta"
        case avvisoAGiorni = "avviso_a_giorni"
    }
}

/// I FERITI (01 §15.2.5.1; progetto d'insieme §7.11; incarico 41; RDA-243): degli uomini che una battaglia toglie a un
/// gruppo, una parte non è morta. Rientra in patria con la conclusione del fronte, ed è in armi l'anno dopo. Vale
/// identico per le due parti. PROVVISORIO, nei dati (00 §13.1).
public struct ValoriFeriti: Codable, Hashable, Sendable {
    /// La parte dei perduti di ciascuna specie che rientra, per troncamento.
    public let quotaDeiPerduti: Scalato
    public init(quotaDeiPerduti: Scalato) { self.quotaDeiPerduti = quotaDeiPerduti }
    enum CodingKeys: String, CodingKey { case quotaDeiPerduti = "quota_dei_perduti" }
}

/// LA FAMA di un ufficiale avversario (01 §14.5; progetto d'insieme §5.4; incarico 37): il gradino della sua
/// propensione all'attacco, detto con un termine chiuso. Tre gradini, coi termini invariabili per genere.
public enum FamaDellUfficiale: String, Codable, Hashable, Sendable, CaseIterable {
    case prudente, intraprendente, irruente

    public var chiaveTesto: String { "ufficiale.fama." + rawValue }
}

/// I valori dello STRATEGA DI FRONTE (progetto d'insieme §5.3; incarico 37): ciò che regola i compiti che
/// l'ufficiale avversario assegna ai suoi gruppi in campagna. PROVVISORI, nei dati e mai nel codice
/// (00 §13.1). Valgono per le campagne che dichiarano le regole della seconda edizione; le altre conservano
/// la condotta a pesi (`ValoriCondotta`).
public struct ValoriStratega: Codable, Hashable, Sendable {
    /// Ciò che un gradino della fama concede all'ufficiale.
    public struct Grado: Codable, Hashable, Sendable {
        /// Fin dove, in caselle dal proprio quartier generale, un gruppo esce contro una formazione armata nota.
        public let raggioSortita: Int
        /// Quante formazioni armate nemiche note, in più dei propri gruppi armati, accetta di avere davanti
        /// quando esce o assalta. Negativo: vuole essere in vantaggio di almeno tanto.
        public let margineDiInferiorita: Int
        /// Coi gruppi armati che non servono al presidio marcia sul quartier generale del giocatore.
        public let prendeLOffensiva: Bool
        /// Assalta un quartier generale tenuto, quando non si vede in inferiorità.
        public let assalta: Bool
        /// Chi presidia esce contro chi gli sta accanto, se può essere di ritorno in tempo.
        public let sortitaDelPresidio: Bool
        /// Riunisce al presidio i gruppi armati che lo raggiungono: un solo gruppo, più forte, sul quartier
        /// generale, e nessuno fuori.
        public let riunisceAlPresidio: Bool
        /// Chi presidia esce contro la formazione armata che gli sta accanto e che osserva SENZA PROVVISTE,
        /// quando è la sola minaccia vicina e può essere di ritorno in tempo (incarico 39): è ciò che fa
        /// costare l'attesa a chi assedia lontano dai propri rifornimenti. Assente nei valori scritti prima:
        /// allora non esce.
        public let sortitaControChiESenzaProvviste: Bool?
        /// Quante minacce SAZIE entro la soglia di difesa tollera chi presidia quando esce contro un assediante
        /// senza provviste (incarico 40): mentre è fuori una di loro può entrare nel quartier generale, e al
        /// ritorno la si deve scacciare entro le giornate della presa. Assente: nessuna.
        public let minacceSazieTollerate: Int?

        public init(raggioSortita: Int, margineDiInferiorita: Int, prendeLOffensiva: Bool, assalta: Bool,
                    sortitaDelPresidio: Bool, riunisceAlPresidio: Bool,
                    sortitaControChiESenzaProvviste: Bool? = nil, minacceSazieTollerate: Int? = nil) {
            self.raggioSortita = raggioSortita; self.margineDiInferiorita = margineDiInferiorita
            self.prendeLOffensiva = prendeLOffensiva; self.assalta = assalta
            self.sortitaDelPresidio = sortitaDelPresidio; self.riunisceAlPresidio = riunisceAlPresidio
            self.sortitaControChiESenzaProvviste = sortitaControChiESenzaProvviste
            self.minacceSazieTollerate = minacceSazieTollerate
        }

        enum CodingKeys: String, CodingKey {
            case raggioSortita = "raggio_sortita"
            case margineDiInferiorita = "margine_di_inferiorita"
            case prendeLOffensiva = "prende_l_offensiva"
            case assalta
            case sortitaDelPresidio = "sortita_del_presidio"
            case riunisceAlPresidio = "riunisce_al_presidio"
            case sortitaControChiESenzaProvviste = "sortita_contro_chi_e_senza_provviste"
            case minacceSazieTollerate = "minacce_sazie_tollerate"
        }
    }

    /// Per quante giornate lo stratega ricorda dove ha visto l'ultima volta una formazione che non osserva più.
    public let memoriaGiornate: Int
    /// Le soglie della propensione all'attacco che separano i tre gradini della fama.
    public let sogliaIntraprendente: Scalato
    public let sogliaIrruente: Scalato
    public let prudente: Grado
    public let intraprendente: Grado
    public let irruente: Grado
    /// La propensione all'imboscata da cui chi tiene una casella, col nemico accanto, si apposta.
    public let sogliaImboscata: Scalato
    /// Fin dove, in caselle dal proprio quartier generale, sta un gruppo armato che non ha un compito.
    public let raggioDiCopertura: Int
    /// Quante volte la GUARDIA del campo — il gruppo armato minore — dev'essere il maggiore degli altri perché ciò
    /// che resta di un contrattacco battuto sia ancora un esercito (incarico 40; RDA-232): sotto, il governo lo
    /// richiama. Assente nei valori scritti prima: allora lo richiama soltanto quando resta un gruppo solo.
    public let corpoMinimoSullaGuardia: Int?
    /// Per quante giornate chi è tornato sui suoi passi non vi torna di nuovo (incarico 40; RDA-231). Assente nei
    /// valori scritti prima: allora non se ne tiene conto.
    public let giornateFraDueRipensamenti: Int?
    /// Dopo quante giornate senza una battaglia il governo richiama l'esercito che ha mandato ad attaccare (incarico 42;
    /// RDA-259): chi è in inferiorità non assalta, e resterebbe fino all'inverno. Assente nei valori scritti prima.
    public let giornateSenzaBattaglia: Int?
    /// Le giornate in cui l'esercito che attacca può restare fermo, senza un passo né una battaglia, prima che il suo
    /// governo lo richiami (incarico 44; RDA-271). Assente: conta la sola voce qui sopra.
    public var giornateFermo: Int? = nil
    /// Le stesse, per l'esercito che non si potrebbe richiamare perché è chiuso — tagliato, o coi nemici alle spalle o nella
    /// stessa casella (incarico 44; RDA-271). Assente: resta finché l'impedimento non finisce.
    public var giornateChiusoNelCampo: Int? = nil

    public init(memoriaGiornate: Int, sogliaIntraprendente: Scalato, sogliaIrruente: Scalato, prudente: Grado,
                intraprendente: Grado, irruente: Grado, sogliaImboscata: Scalato, raggioDiCopertura: Int,
                corpoMinimoSullaGuardia: Int? = nil, giornateFraDueRipensamenti: Int? = nil,
                giornateSenzaBattaglia: Int? = nil) {
        self.giornateSenzaBattaglia = giornateSenzaBattaglia
        self.giornateFraDueRipensamenti = giornateFraDueRipensamenti
        self.corpoMinimoSullaGuardia = corpoMinimoSullaGuardia
        self.memoriaGiornate = memoriaGiornate
        self.sogliaIntraprendente = sogliaIntraprendente; self.sogliaIrruente = sogliaIrruente
        self.prudente = prudente; self.intraprendente = intraprendente; self.irruente = irruente
        self.sogliaImboscata = sogliaImboscata; self.raggioDiCopertura = raggioDiCopertura
    }

    enum CodingKeys: String, CodingKey {
        case memoriaGiornate = "memoria_giornate"
        case sogliaIntraprendente = "soglia_intraprendente"
        case sogliaIrruente = "soglia_irruente"
        case prudente, intraprendente, irruente
        case sogliaImboscata = "soglia_imboscata"
        case raggioDiCopertura = "raggio_di_copertura"
        case corpoMinimoSullaGuardia = "corpo_minimo_sulla_guardia"
        case giornateFraDueRipensamenti = "giornate_fra_due_ripensamenti"
        case giornateSenzaBattaglia = "giornate_senza_battaglia"
        case giornateFermo = "giornate_fermo"
        case giornateChiusoNelCampo = "giornate_chiuso_nel_campo"
    }

    /// La fama che discende da una propensione all'attacco.
    public func fama(per propensioneAttacco: Scalato) -> FamaDellUfficiale {
        if propensioneAttacco >= sogliaIrruente { return .irruente }
        if propensioneAttacco >= sogliaIntraprendente { return .intraprendente }
        return .prudente
    }

    /// Ciò che quella fama concede.
    public func grado(_ fama: FamaDellUfficiale) -> Grado {
        switch fama {
        case .prudente: return prudente
        case .intraprendente: return intraprendente
        case .irruente: return irruente
        }
    }
}

/// I valori del piano di campagna caricati e validati.
public struct ValoriCampagna: Sendable {
    public let formatiMappa: [IdentificatoreDati: FormatoMappa]
    public let mappe: [IdentificatoreDati: DefinizioneMappa]
    public let nomiGruppi: [IdentificatoreDati]
    public let marcia: ValoriMarcia
    public let conoscenza: ValoriConoscenza
    public let condotta: ValoriCondotta
    public let ricognizione: ValoriRicognizione
    public let presa: ValoriPresa
    /// Lo stratega di fronte (incarico 37). Nullo nei valori che le prove costruiscono a mano senza
    /// dichiararlo: allora l'avversario muove con la condotta a pesi, qualunque regola la campagna dichiari.
    public let stratega: ValoriStratega?
    /// I viveri (incarico 39). Nulli nei valori che non li dichiarano: allora nessun gruppo li consuma,
    /// qualunque regola la campagna dichiari. Chi costruisce i valori li deve dire, anche nulli: senza un
    /// valore predefinito, chi ne fa una copia con una mappa o una marcia cambiata non li perde per dimenticanza.
    public let viveri: ValoriViveri?
    /// Il meteo (incarico 41). Nullo nei valori che non lo dichiarano: allora non piove mai. Come i viveri, chi
    /// costruisce i valori lo deve dire, anche nullo.
    public let meteo: ValoriMeteo?
    /// I valori della marcia mentre piove, calcolati una volta: li legge ogni costo.
    public let marciaSottoLaPioggia: ValoriMarcia
    /// I feriti (incarico 41). Nulli nei valori che non li dichiarano: allora chi cade è perduto, com'era.
    public let feriti: ValoriFeriti?
    /// La fortezza sul fronte (incarico 42). Nulla nei valori che non la dichiarano: allora nessun fronte ne ha una.
    public let fortezza: ValoriFortezza?
    /// Le macchine (incarico 43). Nulle nei valori che non le dichiarano: allora non si logorano e non si guastano.
    public let macchine: ValoriMacchine?
    /// Gli stessi valori com'erano prima dell'ottava edizione (incarico 44; RDA-275): li usa il fronte nato allora. Nulli
    /// dove non sono stati messi da parte.
    public var diPrima: ValoriDiPrima<ValoriCampagna>? = nil

    public init(formatiMappa: [IdentificatoreDati: FormatoMappa],
                mappe: [IdentificatoreDati: DefinizioneMappa],
                nomiGruppi: [IdentificatoreDati], marcia: ValoriMarcia,
                conoscenza: ValoriConoscenza, condotta: ValoriCondotta,
                ricognizione: ValoriRicognizione, presa: ValoriPresa, stratega: ValoriStratega? = nil,
                viveri: ValoriViveri?, meteo: ValoriMeteo?, feriti: ValoriFeriti?, fortezza: ValoriFortezza?,
                macchine: ValoriMacchine?) {
        self.macchine = macchine
        self.feriti = feriti
        self.fortezza = fortezza
        self.meteo = meteo
        marciaSottoLaPioggia = meteo.map { marcia.sottoLaPioggia($0.pioggia) } ?? marcia
        self.stratega = stratega
        self.viveri = viveri
        self.formatiMappa = formatiMappa
        self.mappe = mappe
        self.nomiGruppi = nomiGruppi
        self.marcia = marcia
        self.conoscenza = conoscenza
        self.condotta = condotta
        self.ricognizione = ricognizione
        self.presa = presa
    }
}
