import Foundation
import Motore
import Dati

/// L'atto di fondazione: prima riga del giornale (05 §2.10). Stato iniziale
/// ricostruito dalla fabbrica più comandi del giornale: questa è l'intera
/// definizione di una partita (05 §4.5).
public struct Fondazione: Codable, Sendable {
    public let versioneSchema: Int
    public let versioneValori: String
    public let versioneTesti: String
    public let seme: UInt64
    public let identificatore: String
    public let scenario: ScenarioBattaglia
    /// Versione 2 dalla prima tranche di semplificazioni (01 versione 3.3): il
    /// comando di tiro non trasporta più il proiettile, che è del reparto.
    public static let schemaCorrente = 2

    public init(versioneSchema: Int, versioneValori: String, versioneTesti: String,
                seme: UInt64, identificatore: String, scenario: ScenarioBattaglia) {
        self.versioneSchema = versioneSchema
        self.versioneValori = versioneValori
        self.versioneTesti = versioneTesti
        self.seme = seme
        self.identificatore = identificatore
        self.scenario = scenario
    }

    enum CodingKeys: String, CodingKey {
        case versioneSchema = "versione_schema"
        case versioneValori = "versione_valori"
        case versioneTesti = "versione_testi"
        case seme, identificatore, scenario
    }
}

/// L'atto di fondazione di una campagna. Caso a sé e non riuso di `Fondazione`,
/// perché lo scenario che vi si iscrive è di natura diversa: mescolarli avrebbe
/// reso opzionale un campo dell'atto di fondazione della battaglia, e un campo
/// opzionale in più nel formato di salvataggio è un rischio senza contropartita.
public struct FondazioneCampagna: Codable, Sendable {
    public let versioneSchema: Int
    public let versioneValori: String
    public let versioneTesti: String
    public let seme: UInt64
    public let identificatore: String
    public let scenario: ScenarioCampagna
    /// Versione 5 dalla ricognizione e dalla correzione del registro (incarico 19): la
    /// risoluzione di fine giornata ha passi nuovi (scatto delle imboscate, deduzione
    /// dell'itinerario) e l'ARRIVO di un proprio gruppo NON entra più nel registro. Un
    /// giornale di versione 4, rigiocato con queste regole, produrrebbe un registro diverso
    /// (con le marce compiute che ora ne escono) e un'impronta diversa: per questo non si
    /// riapre e lo si DICHIARA incompatibile invece di riaprirlo in silenzio con una storia
    /// alterata (00 §15.2). Era 4 dalla composizione dei gruppi e dal volume, 3 dalla marcia
    /// lunga e dalla risoluzione di fine giornata, 2 da quando il comando di marcia trasporta
    /// il costo (RDA-75).
    ///
    /// Versione 6 dal passaggio alla battaglia (incarico 24): la risoluzione di fine giornata ha
    /// un passo nuovo — l'innesco delle battaglie ordinarie e la battaglia in sospeso che blocca
    /// la campagna — e il giornale porta un caso nuovo, `battagliaConclusa`. Un giornale di
    /// versione 5, rigiocato con queste regole, produrrebbe uno stato diverso (una compresenza
    /// armata che prima non accadeva nulla ora innesca una battaglia) e un'impronta diversa: per
    /// questo lo si DICHIARA incompatibile invece di riaprirlo in silenzio (00 §15.2).
    ///
    /// Versione 7 dalla correzione del blocco dopo la battaglia (incarico 25): il ritorno in
    /// campagna cambia — il gruppo che ha combattuto SPENDE la giornata (`azioneSpesa` a vero), lo
    /// sconfitto ripiega verso il proprio quartier generale secondo la definizione del taglio, e la
    /// giornata si chiude di conseguenza. Un giornale di versione 6 con una `battagliaConclusa`,
    /// rigiocato con queste regole, produrrebbe uno stato e un'impronta diversi (il combattente
    /// agito, la casella di ripiegamento diversa): incompatibile, dichiarato e non riaperto in
    /// silenzio (00 §15.2). È anche la build che scioglie la campagna bloccata del titolare, che
    /// riparte da una partita nuova.
    ///
    /// Versione 8 dal comando di chiusura della giornata (incarico 26, decisione del titolare): il
    /// giornale porta il caso nuovo `giornataChiusaDalGiocatore`, che rigiocato chiude la giornata
    /// forzatamente (i gruppi non-agiti spendono la giornata). Un giornale di versione 7 non lo
    /// contiene e si ricodifica identico; ma la versione va DICHIARATA perché la regola con cui una
    /// partita in corso si svolge cambia (esiste ora un modo di chiudere la giornata che prima non
    /// c'era). Incompatibile all'indietro, dichiarato e non riaperto in silenzio (00 §15.2).
    ///
    /// Versione 9 dalla correzione del tasto (incarico 28): `giornataChiusaDalGiocatore`, rigiocata,
    /// dà ai SOLI gruppi del giocatore che non avevano agito l'ordine di restare, e il turno
    /// dell'avversario che segue sta nel giornale come suoi comandi. Fino alla versione 8 la stessa
    /// riga segnava spesa la giornata di TUTTI i gruppi, avversario compreso: un giornale 8 con quella
    /// riga, rigiocato con la regola nuova, lascerebbe in attesa i gruppi avversari e la riga dopo
    /// — un ordine del giorno successivo — non sarebbe più valida. Incompatibile all'indietro,
    /// dichiarato e non riaperto in silenzio (00 §15.2).
    public static let schemaCorrente = 9

    public init(versioneSchema: Int, versioneValori: String, versioneTesti: String,
                seme: UInt64, identificatore: String, scenario: ScenarioCampagna) {
        self.versioneSchema = versioneSchema
        self.versioneValori = versioneValori
        self.versioneTesti = versioneTesti
        self.seme = seme
        self.identificatore = identificatore
        self.scenario = scenario
    }

    enum CodingKeys: String, CodingKey {
        case versioneSchema = "versione_schema"
        case versioneValori = "versione_valori"
        case versioneTesti = "versione_testi"
        case seme, identificatore, scenario
    }
}

/// L'atto di fondazione di un REGNO (05 §2.10; incarico 30, RDA-162). Caso a sé, come quello della
/// campagna: porta la modalità di battaglia scelta all'inizio della partita, che vale per il regno
/// e per tutte le campagne (01 §1.2), e lo stato con cui il regno è nato, sicché rigiocare il
/// giornale non dipenda dalle forze iniziali che i file dei valori dichiarano oggi.
public struct FondazioneRegno: Codable, Sendable {
    public let versioneSchema: Int
    public let versioneValori: String
    public let versioneTesti: String
    public let seme: UInt64
    public let identificatore: String
    /// La modalità di battaglia (01 §1.2): questa versione conosce «sciami».
    public let modalita: String
    public let statoIniziale: StatoRegno
    /// Versione 1: la prima tappa del regno (incarico 30).
    ///
    /// Versione 2 dalla seconda tappa (incarico 31): le forze del regno conservano le formazioni col
    /// loro nome, con la destinazione e la stagione d'arrivo, e i reparti portano l'anno di leva e
    /// il miglioramento; il comando che ordina un lavoro porta il bersaglio; all'inizio
    /// dell'inverno il gioco preleva il mantenimento, e i lavori hanno durate diverse. Un giornale
    /// di versione 1 non si decodifica più nella forma nuova delle forze, e se anche lo si
    /// traducesse, rigiocato con queste regole darebbe un regno diverso — riserve più basse per il
    /// mantenimento, reclute che arrivano in un'altra stagione —: lo si DICHIARA incompatibile
    /// invece di riaprirlo con una storia alterata (00 §15.2).
    ///
    /// Versione 3 dagli assetti (incarico 33): si recluta per assetti, e le reclute di una leva entrano
    /// nelle forze come uno sciame formato della misura della leva (01 §4.7, §4.12). Un giornale di
    /// versione 2 si decodifica ancora, ma rigiocato con questa regola dà un regno diverso da quello
    /// che era stato lasciato — le stesse leve producono reparti organizzati altrimenti, che in
    /// battaglia scendono in sciami diversi —: lo si DICHIARA incompatibile invece di riaprirlo con una
    /// storia alterata (00 §15.2).
    ///
    /// Versione 4 dal progetto d'insieme (incarico 37): il regno avversario nasce con una riserva e con i
    /// presidi organizzati in sciami, il governo distribuisce le reclute fra la riserva e i fronti, e il
    /// mantenimento costa una moneta l'anno per atomo. Un giornale di versione 3 si decodifica ancora, ma
    /// rigiocato con queste regole dà un altro regno — casse più basse dal primo inverno, ordini del governo
    /// avversario che non si possono più pagare, notizie d'altro contenuto —: lo si DICHIARA incompatibile
    /// invece di riaprirlo con una storia alterata (00 §15.2). Le battaglie e le campagne in corso no: una
    /// campagna prosegue con le regole con cui è nata (`RegoleDiCampagna.edizione`), passo delle colonne
    /// compreso, e i loro giornali restano negli schemi di prima.
    ///
    /// Versione 5 dal mondo (incarico 38): i territori cambiano padrone e danno la rendita, l'anno ha più
    /// fronti e non una campagna sola, il regno avversario ne ha cinque e non tre e contrattacca, la campagna
    /// vinta non ha più un premio suo. Un giornale di versione 4 si decodifica ancora — lo stato che porta la
    /// sola campagna dell'anno si legge com'era —, ma rigiocato con queste regole dà un altro regno: l'entrata
    /// dell'avversario è la rendita di cinque territori, e ogni campagna vinta sposta un territorio. Lo si
    /// DICHIARA incompatibile invece di riaprirlo con una storia alterata (00 §15.2).
    public static let schemaCorrente = 5
    /// La sola modalità di battaglia che questa versione costruisce.
    public static let modalitaASciami = "sciami"

    public init(versioneSchema: Int, versioneValori: String, versioneTesti: String, seme: UInt64,
                identificatore: String, modalita: String, statoIniziale: StatoRegno) {
        self.versioneSchema = versioneSchema
        self.versioneValori = versioneValori
        self.versioneTesti = versioneTesti
        self.seme = seme
        self.identificatore = identificatore
        self.modalita = modalita
        self.statoIniziale = statoIniziale
    }

    enum CodingKeys: String, CodingKey {
        case versioneSchema = "versione_schema"
        case versioneValori = "versione_valori"
        case versioneTesti = "versione_testi"
        case seme, identificatore, modalita
        case statoIniziale = "stato_iniziale"
    }
}

/// Le voci del giornale (05 §6.1): comandi e marcatori. La codifica è stabile:
/// i casi si AGGIUNGONO, non si rinominano e non si riordinano.
///
/// La codifica sintetizzata degli enumerativi con valori associati usa il NOME del
/// caso come chiave e non la sua posizione: aggiungere un caso non tocca la
/// codifica degli altri, rinominarne uno rende illeggibili i giornali già scritti.
/// I tre casi della campagna sono quindi aggiunti in coda e i campioni committati
/// dei tre casi preesistenti continuano a ricodificarsi byte per byte identici
/// (`CompatibilitaGiornaleTest`).
public enum VoceGiornale: Codable, Sendable {
    case fondazione(Fondazione)
    case comando(parte: Parte, comando: ComandoBattaglia)
    /// Marcatore di inizio turno: bersaglio dell'azzeramento (05 §6.4) e punto di conferma (05 §6.5).
    case inizioTurno(parte: Parte, giro: Int)
    /// Atto di fondazione di una campagna (05 §2.10).
    case fondazioneCampagna(FondazioneCampagna)
    /// Un comando di campagna (05 §3.3).
    case comandoCampagna(parte: Parte, comando: ComandoCampagna)
    /// Marcatore di apertura giornata: bersaglio dell'azzeramento sulla mappa di
    /// campagna (05 §6.4) e punto di conferma (05 §6.5).
    case aperturaGiornata(giorno: Int)
    /// Un annullamento o un azzeramento avvenuto sulla mappa di campagna.
    ///
    /// Serve a due cose insieme, ed è voluto che sia una sola riga. È il FATTO che
    /// il registro annota (01 §5.17): un annullamento è accaduto, e il giornale è
    /// l'unico posto dove possa sopravvivere, perché lo stato si ricostruisce
    /// riapplicando i comandi e un ordine ritirato non lascia in esso alcuna
    /// traccia. Ed è il CONFINE di 05 §6.5: la sua presenza dopo l'ultima apertura
    /// di giornata dice che nella giornata corrente è già accaduto qualcosa, e
    /// quindi che l'ordine con cui la precedente si è chiusa non è più l'ultimo
    /// gesto del giocatore ma un ordine di una giornata passata.
    case annullamentoCampagna(giorno: Int, azzeramento: Bool)
    /// Marcatore scritto alla chiusura di una giornata la cui risoluzione ha
    /// prodotto un FATTO che il giocatore ha ascoltato — in questa unità il
    /// compimento di una marcia lunga (01 §5.6.11, §5.17.1). Non porta stato: la
    /// sua sola presenza dice che quella chiusura ha compiuto una marcia, sicché
    /// l'ordine che l'ha chiusa non è più annullabile — annullarlo dopo aver
    /// ascoltato l'arrivo equivarrebbe a rifare la mossa sapendo com'è andata
    /// (05 §6.5). Sta nel giornale e non nello stato perché il confine deve
    /// sopravvivere alla ripresa della campagna (RDA-102). I fatti che annota il
    /// registro si ricalcolano riapplicando il comando che ha chiuso la giornata;
    /// questa riga NON li duplica e serve al solo confine.
    case risoluzioneGiornata(giorno: Int)
    /// L'ESITO di una battaglia nata dalla campagna, riportato sulla mappa (01 §15, incarico 24).
    /// È il punto in cui i due giornali si TOCCANO: la battaglia vive nel proprio slot, col proprio
    /// giornale che la rigioca identica; qui, nel giornale di campagna, si iscrive il solo esito già
    /// piegato — superstiti e caselle del ritorno — come un dato autosufficiente. Rigiocare il
    /// giornale di campagna riproduce il ripiegamento senza rileggere i file della battaglia, sicché
    /// l'esito torna in campagna anche dopo un riavvio (05 §6.1, §6.3). Aggiunto in coda: i tre casi
    /// preesistenti si ricodificano identici al byte (`CompatibilitaGiornaleTest`).
    case battagliaConclusa(esito: EsitoInCampagna)
    /// La CHIUSURA ESPLICITA della giornata da parte del giocatore (incarico 26, decisione del
    /// titolare che rovescia una regola d'architettura: la giornata si chiudeva solo da sé). È una
    /// via d'uscita del giocatore: rigiocata, dà ai SOLI suoi gruppi che non avevano agito l'ordine
    /// di restare (schema 9, incarico 28; fino allo schema 8 spendeva la giornata di tutti i gruppi,
    /// avversario compreso), sicché lo stato dopo un riavvio è quello che il giocatore ha lasciato.
    /// Il turno dell'avversario che la segue sta nelle righe successive, come suoi comandi. Per
    /// l'annullamento è un gesto del giocatore come un ordine (`SessioneCampagna.ultimoOrdine`).
    /// Aggiunta in coda: i casi preesistenti si ricodificano identici (`CompatibilitaGiornaleTest`).
    case giornataChiusaDalGiocatore(giorno: Int)
    /// Atto di fondazione di un regno (05 §2.10; incarico 30). Aggiunto in coda, come i casi che
    /// seguono: i casi preesistenti si ricodificano identici (`CompatibilitaGiornaleTest`).
    case fondazioneRegno(FondazioneRegno)
    /// Un comando del regno (05 §3.5).
    case comandoRegno(comando: ComandoRegno)
    /// L'ESITO della campagna dell'anno, riportato in patria (incarico 30, RDA-162). È il punto in
    /// cui il giornale del regno e quello del fronte si TOCCANO, come `battagliaConclusa` per il
    /// fronte e la battaglia: la campagna vive nel proprio slot, col proprio giornale; qui si
    /// iscrive il solo esito, dato autosufficiente — modo, vincitore, giornate, battaglie, forze
    /// che rientrano —, sicché rigiocare il giornale del regno riproduce il regno senza rileggere
    /// i file della campagna.
    case campagnaConclusaNelRegno(esito: EsitoCampagna)
    /// Il RICHIAMO dell'esercito in patria (01 §5.18.2; incarico 32): un gesto del giocatore che conclude
    /// la campagna. Aggiunto in coda: i casi preesistenti si ricodificano identici
    /// (`CompatibilitaGiornaleTest`), e un giornale scritto prima non lo contiene.
    case richiamoDellEsercito(giorno: Int)
    /// Un ORDINE DEL GOVERNO AVVERSARIO nell'inverno (A §5.3; incarico 33): il comando ordinario
    /// `ordina`, dato al regno avversario. Sta nel giornale del regno come i comandi del giocatore,
    /// sicché rigiocarlo riproduce ciò che il governo ha ordinato anche se la sua condotta nel
    /// frattempo è cambiata. Aggiunto in coda: i casi preesistenti si ricodificano
    /// identici (`CompatibilitaGiornaleTest`).
    case ordineDelGoverno(ordine: OrdineDelGoverno)
    /// IL LIMITE DEL CALENDARIO di un fronte (01 §5.6.9.1; progetto d'insieme §4.3.1, §8.1; incarico 38): la
    /// giornata alla quale il fronte è bloccato perché è avanti dello scarto massimo sul più arretrato dei
    /// fronti aperti, o nulla quando nessuno lo trattiene. Lo calcola il regno sugli altri fronti e lo dà a
    /// questo come un dato: sta nel giornale del fronte, sicché rigiocarlo riproduce le soste — le giornate
    /// che non si sono chiuse da sé finché il limite non è salito — senza rileggere gli altri fronti.
    /// Aggiunto in coda: i casi preesistenti si ricodificano identici (`CompatibilitaGiornaleTest`).
    case limiteDelCalendario(giorno: Int?)
    /// UNA CHIAMATA DALLA PATRIA arrivata su un fronte aperto (progetto d'insieme §5.2, §8.1; incarico 38): una
    /// formazione del giocatore, o la riserva che il governo avversario vi manda, che raggiungerà il proprio
    /// quartier generale alla giornata dichiarata. Dato autosufficiente, come l'esito di una battaglia: il
    /// regno della sua parte la dichiara partita nel proprio giornale, e qui sta ciò che arriva.
    case chiamataDallaPatria(chiamata: ChiamataDallaPatria)
    /// LE SCORTE che il regno ha comprato mentre il fronte era aperto (01 §5.6.5.2; incarico 40): i giorni di
    /// viveri in più, con tutti gli acquisti dell'anno, che da qui in poi porta chi lascia i propri rifornimenti.
    /// Un dato che il regno dà al fronte, come il limite del calendario. Aggiunto in coda: i casi preesistenti si
    /// ricodificano identici (`CompatibilitaGiornaleTest`).
    case scorteDallaPatria(giorni: Int?)
    /// DA QUI IL REGNO SEGUE QUESTA EDIZIONE DELLE REGOLE (incarico 42; RDA-253). Un regno nato con una build precedente si
    /// riapre rigiocando il giornale con le regole di allora; la prima ripresa con una build che ne ha di nuove scrive questa
    /// riga, e da lì valgono quelle. Così il regno seguente confina con chi aveva già vinto, e non in un inverno che ha già
    /// giocato. Aggiunto in coda: i casi preesistenti si ricodificano identici (`CompatibilitaGiornaleTest`).
    case edizioneDelRegno(edizione: Int)
}

/// Una riga del giornale, numerata progressivamente.
public struct RigaGiornale: Codable, Sendable {
    public let numero: Int
    public let voce: VoceGiornale
    public init(numero: Int, voce: VoceGiornale) {
        self.numero = numero
        self.voce = voce
    }
}

/// Il giornale dei comandi: file in appendice, una riga JSON per voce (05 §6.1).
/// La scrittura è confermata prima che l'esito diventi visibile; il ritiro è una
/// riscrittura atomica (05 §6.4); la lettura tollera una riga finale tronca (05 §6.8).
public final class Giornale {
    public let percorso: URL
    private var maniglia: FileHandle
    public private(set) var righe: [RigaGiornale]

    private static let codificatore: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return e
    }()
    private static let decodificatore = JSONDecoder()

    public enum ErroreGiornale: Error {
        case percorsoNonScrivibile
        case fondazioneMancante
    }

    /// Apre un giornale nuovo, scrivendo l'atto di fondazione della battaglia.
    public static func nuovo(a percorso: URL, fondazione: Fondazione) throws -> Giornale {
        try nuovo(a: percorso, atto: .fondazione(fondazione))
    }

    /// Apre un giornale nuovo, scrivendo l'atto di fondazione della campagna.
    public static func nuovo(a percorso: URL, fondazione: FondazioneCampagna) throws -> Giornale {
        try nuovo(a: percorso, atto: .fondazioneCampagna(fondazione))
    }

    /// Apre un giornale nuovo, scrivendo l'atto di fondazione del regno.
    public static func nuovo(a percorso: URL, fondazione: FondazioneRegno) throws -> Giornale {
        try nuovo(a: percorso, atto: .fondazioneRegno(fondazione))
    }

    private static func nuovo(a percorso: URL, atto: VoceGiornale) throws -> Giornale {
        FileManager.default.createFile(atPath: percorso.path, contents: nil)
        guard let maniglia = try? FileHandle(forWritingTo: percorso) else {
            throw ErroreGiornale.percorsoNonScrivibile
        }
        let giornale = Giornale(percorso: percorso, maniglia: maniglia, righe: [])
        try giornale.appendi(atto)
        return giornale
    }

    /// La versione dello SCHEMA con cui è stato scritto un giornale del regno, letta dalla sola
    /// intestazione del suo atto di fondazione, senza decodificare il resto (incarico 31). Serve a
    /// chi riprende un regno per dichiarare incompatibile un giornale di uno schema precedente
    /// PRIMA di aprirlo: da uno schema all'altro la forma dello stato iscritto nella fondazione può
    /// cambiare — è cambiata dall'1 al 2, con le forze che conservano le formazioni col loro nome —,
    /// e allora la riga non si decodifica più; `apri` la prenderebbe per una riga corrotta e
    /// troncherebbe il file, e chi riprende riceverebbe un errore muto al posto della dichiarazione
    /// che 00 §15.2 vuole. Nulla se il file non c'è o la sua prima riga non è l'atto di fondazione
    /// di un regno.
    public static func schemaDelRegno(a percorso: URL) -> Int? {
        struct Intestazione: Decodable {
            struct Voce: Decodable {
                struct Atto: Decodable {
                    struct Fondazione: Decodable {
                        let versioneSchema: Int
                        enum CodingKeys: String, CodingKey { case versioneSchema = "versione_schema" }
                    }
                    let fondazione: Fondazione
                    enum CodingKeys: String, CodingKey { case fondazione = "_0" }
                }
                let fondazioneRegno: Atto
            }
            let voce: Voce
        }
        guard let contenuto = try? Data(contentsOf: percorso) else { return nil }
        let primaRiga = contenuto.prefix { $0 != 0x0A }
        return (try? decodificatore.decode(Intestazione.self, from: Data(primaRiga)))?
            .voce.fondazioneRegno.fondazione.versioneSchema
    }

    /// Apre un giornale esistente, troncando alla ultima riga integra se serve (05 §6.8).
    public static func apri(a percorso: URL) throws -> Giornale {
        let contenuto = (try? Data(contentsOf: percorso)) ?? Data()
        var righe: [RigaGiornale] = []
        var byteValidi = 0
        var inizio = contenuto.startIndex
        while inizio < contenuto.endIndex {
            let fine = contenuto[inizio...].firstIndex(of: 0x0A) ?? contenuto.endIndex
            let rigaByte = contenuto[inizio..<fine]
            if fine == contenuto.endIndex { break } // riga senza fine riga: tronca, non integra
            if let riga = try? decodificatore.decode(RigaGiornale.self, from: Data(rigaByte)) {
                righe.append(riga)
                byteValidi = contenuto.distance(from: contenuto.startIndex, to: fine) + 1
            } else {
                break // prima riga corrotta: si tronca qui
            }
            inizio = contenuto.index(after: fine)
        }
        if byteValidi < contenuto.count {
            try contenuto.prefix(byteValidi).write(to: percorso, options: .atomic)
        }
        // La prima riga è sempre un atto di fondazione: di battaglia, di campagna o di regno.
        switch righe.first?.voce {
        case .fondazione, .fondazioneCampagna, .fondazioneRegno: break
        default: throw ErroreGiornale.fondazioneMancante
        }
        guard let maniglia = try? FileHandle(forWritingTo: percorso) else {
            throw ErroreGiornale.percorsoNonScrivibile
        }
        try maniglia.seekToEnd()
        return Giornale(percorso: percorso, maniglia: maniglia, righe: righe)
    }

    private init(percorso: URL, maniglia: FileHandle, righe: [RigaGiornale]) {
        self.percorso = percorso
        self.maniglia = maniglia
        self.righe = righe
    }

    public var fondazione: Fondazione {
        if case .fondazione(let f) = righe[0].voce { return f }
        preconditionFailure("giornale.senza.fondazione")
    }

    public var fondazioneCampagna: FondazioneCampagna {
        if case .fondazioneCampagna(let f) = righe[0].voce { return f }
        preconditionFailure("giornale.senza.fondazione.campagna")
    }

    /// L'atto di fondazione del regno, se il giornale è di un regno.
    public var fondazioneRegno: FondazioneRegno? {
        if case .fondazioneRegno(let f) = righe[0].voce { return f }
        return nil
    }

    /// Appende e conferma su disco prima di restituire (05 §6.1).
    public func appendi(_ voce: VoceGiornale) throws {
        let riga = RigaGiornale(numero: righe.count, voce: voce)
        var dati = try Giornale.codificatore.encode(riga)
        dati.append(0x0A)
        try maniglia.write(contentsOf: dati)
        try maniglia.synchronize()
        righe.append(riga)
    }

    /// Ritira le righe dalla posizione indicata in poi: riscrittura atomica (05 §6.4).
    public func tronca(a numeroRighe: Int) throws {
        precondition(numeroRighe >= 1, "la.fondazione.non.si.ritira")
        let rimaste = Array(righe.prefix(numeroRighe))
        var dati = Data()
        for riga in rimaste {
            dati.append(try Giornale.codificatore.encode(riga))
            dati.append(0x0A)
        }
        try dati.write(to: percorso, options: .atomic)
        try? maniglia.close()
        guard let nuova = try? FileHandle(forWritingTo: percorso) else {
            throw ErroreGiornale.percorsoNonScrivibile
        }
        try nuova.seekToEnd()
        maniglia = nuova
        righe = rimaste
    }

    deinit { try? maniglia.close() }
}
