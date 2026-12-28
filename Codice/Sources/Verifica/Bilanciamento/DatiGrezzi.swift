import Foundation

/// I DATI GREZZI DELLE CORSE, IN UN FORMATO SOLO (incarico 36). Un file di righe JSON: la prima è
/// l'intestazione, ogni altra è UN ANNO di una corsa, con dentro la campagna di quell'anno e le sue
/// battaglie. Tutto ciò che il rapporto di bilanciamento dice si ricava da queste righe e da nient'altro.
///
/// Il formato non appartiene a una modalità di battaglia. I campi dell'anno e della campagna sono quelli
/// che il regno ha in comune alle due modalità — fronte, esito, giornate, battaglie, forze dei due regni
/// nella loro misura —; ciò che è proprio di una modalità sta in `misure`, un elenco aperto di grandezze
/// intere col loro nome, che il rapporto riporta senza doverle conoscere una per una. La modalità a
/// campioni entrerà scrivendo righe con `modalita` propria e le proprie misure.
public enum DatiGrezzi {
    /// La versione del formato: sale quando un campo cambia significato o sparisce. Aggiungerne non la muove.
    public static let formato = 1

    static var codificatore: JSONEncoder {
        let c = JSONEncoder()
        c.keyEncodingStrategy = .convertToSnakeCase
        c.outputFormatting = [.sortedKeys]
        return c
    }

    static var decodificatore: JSONDecoder {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }

    public static func riga<T: Encodable>(_ valore: T) throws -> String {
        String(decoding: try codificatore.encode(valore), as: UTF8.self)
    }
}

/// La prima riga di un file di dati grezzi.
public struct IntestazioneDelleCorse: Codable, Sendable {
    public var tipo: String
    public var formato: Int
    public var modalita: String
    public var versioneValori: String
    public var anni: Int
    public var semi: Int
    public var profili: [String]
    public var bivi: [String]
    public var varianti: [String]
    public var corse: Int
}

/// La misura delle forze in armi, coi nomi del regno comune (01 §1.2): la misura — nella modalità a sciami
/// gli atomi — e le unità, cioè le formazioni armate.
public struct MisuraDelleForze: Codable, Sendable, Hashable {
    public var misura: Int
    public var unita: Int
    public init(misura: Int, unita: Int) { self.misura = misura; self.unita = unita }
    public static let nulla = MisuraDelleForze(misura: 0, unita: 0)
}

/// Una battaglia della campagna dell'anno.
public struct BattagliaDellaCorsa: Codable, Sendable {
    public var giorno: Int
    /// Chi l'ha cercata: «giocatore», «avversario», «entrambi».
    public var cercata: String
    public var daImboscata: Bool
    /// Di chi è il quartier generale su cui si è combattuto, se lo si è fatto su un quartier generale.
    public var sulQuartierGeneraleDi: String?
    /// Le forze delle due parti all'inizio, e ciò che ciascuna ha perduto, nella misura della modalità.
    public var forzeGiocatore: Int
    public var forzeAvversario: Int
    public var perditeGiocatore: Int
    public var perditeAvversario: Int
    /// «giocatore» o «avversario»; nullo se la battaglia non si è conclusa.
    public var sconfitto: String?
    /// Nessuna delle due parti ha tolto un punto vita all'altra.
    public var senzaColpi: Bool
    /// L'ha chiusa l'avversario uscendo da uno stallo (01 §10.7.1).
    public var perStallo: Bool
    /// Falso se la battaglia non è arrivata a un esito entro i tetti: la campagna si è fermata lì.
    public var conclusa: Bool
    public var giri: Int
}

/// La campagna dell'anno, com'è andata.
public struct CampagnaDellaCorsa: Codable, Sendable {
    /// «annientamento», «presa», «inverno», «richiamo»; «ferma» se non si è conclusa.
    public var conclusione: String
    public var vincitore: String?
    public var giornate: Int
    public var battaglie: [BattagliaDellaCorsa]
    /// Le grandezze proprie della modalità, per nome (vedi `MisureDellaCampagna`).
    public var misure: [String: Int]
    public var motivoFerma: String?
}

/// Una notizia dell'inverno, misurata contro ciò che la primavera ha poi mostrato.
public struct NotiziaDellaCorsa: Codable, Sendable {
    public var fronte: String
    /// Da uno a quattro le schermate dell'inverno, cinque la primavera.
    public var arrivo: Int
    public var livello: Int
    public var minimo: Int
    public var massimo: Int
    /// Ciò che il regno avversario ha davvero su quel fronte alla primavera che segue.
    public var vero: Int
}

/// UN ANNO DI UNA CORSA: la riga dei dati grezzi.
public struct AnnoDellaCorsa: Codable, Sendable {
    public var tipo: String
    public var modalita: String
    public var profilo: String
    public var seme: UInt64
    /// Il bivio e il ramo, se la corsa è un ramo; nulli nel tronco.
    public var bivio: String?
    public var ramo: String?
    public var anno: Int

    // La primavera.
    /// Il fronte su cui si è aperta la campagna; nullo se quest'anno non se n'è aperta nessuna.
    public var fronte: String?
    /// Come il fronte è stato scelto: il criterio del profilo, «forzato», oppure «senza_notizie» quando chi
    /// le doveva ascoltare non le ha ascoltate.
    public var sceltaDelFronte: String
    /// Vero se il fronte scelto era, in verità, quello dove il regno avversario era più debole.
    public var fronteDavveroPiuDebole: Bool?
    public var forzeProprie: MisuraDelleForze
    public var forzeAvversarie: MisuraDelleForze
    public var forzeAvversarieSulFronte: MisuraDelleForze
    /// La riserva che il regno avversario tiene in patria in armi alla primavera, e che accorre sul fronte
    /// su cui la campagna si apre (incarico 37). Nulla nelle righe scritte prima.
    public var riservaAvversaria: MisuraDelleForze?
    public var forzePartite: MisuraDelleForze
    public var unitaTenuteInPatria: Int

    public var campagna: CampagnaDellaCorsa?

    // L'inverno.
    public var entrata: Int
    public var mantenimento: Int
    /// Ciò che il mantenimento ha sciolto: gli elementi, e la loro misura.
    public var sciolti: Int
    public var misuraSciolta: Int
    public var scioltiAvversari: Int
    public var misuraScioltaAvversaria: Int
    public var leveOrdinate: Int
    public var misuraReclutata: Int
    public var miglioramentiOrdinati: Int
    public var mantenimentiOrdinati: Int
    public var ordiniDelGoverno: Int
    public var notizie: [NotiziaDellaCorsa]

    // La primavera che segue.
    public var forzeProprieDopo: MisuraDelleForze
    public var forzeAvversarieDopo: MisuraDelleForze

    /// I codici degli invarianti violati nell'anno, del regno e della campagna.
    public var violazioni: [String]
}

/// I nomi delle misure della campagna nella modalità a sciami. Sono chiavi di `CampagnaDellaCorsa.misure`.
public enum MisureDellaCampagna {
    /// All'apertura il quartier generale avversario non aveva sopra una formazione armata (S32a).
    public static let aperturaScoperta = "apertura_scoperta"
    /// All'apertura il proprio quartier generale non aveva sopra una formazione armata.
    public static let aperturaScopertaPropria = "apertura_scoperta_propria"
    /// Le chiusure di giornata con due formazioni armate opposte nella stessa casella o accanto, senza battaglia.
    public static let giornateFronteAFronte = "giornate_fronte_a_fronte"
    /// Le chiusure di giornata con un proprio gruppo armato accanto al quartier generale avversario, e non sopra.
    public static let giornateAccantoAlQuartierGeneraleAvversario = "giornate_accanto_al_quartier_generale_avversario"
    /// La prima giornata chiusa con un proprio gruppo armato accanto al quartier generale avversario: da lì
    /// comincia l'attesa, e una battaglia di un giorno successivo è una battaglia «durante l'attesa».
    public static let primaGiornataAccantoAlQuartierGeneraleAvversario = "prima_giornata_accanto_al_quartier_generale_avversario"
    /// Le chiusure di giornata in cui nessun proprio gruppo armato stava sul proprio quartier generale.
    public static let giornateColQuartierGeneraleScoperto = "giornate_col_quartier_generale_scoperto"
    /// Le giornate-gruppo passate dai propri gruppi armati senza provviste o in sosta di rifornimento.
    public static let giornateSenzaProvviste = "giornate_senza_provviste"
    /// Le occupazioni cominciate, nei due versi, e quelle del proprio quartier generale che si sono interrotte.
    public static let occupazioniDelQuartierGeneraleAvversario = "occupazioni_del_quartier_generale_avversario"
    public static let occupazioniDelProprioQuartierGenerale = "occupazioni_del_proprio_quartier_generale"
    public static let occupazioniRespinte = "occupazioni_respinte"
    /// La campagna si è chiusa con la presa di un quartier generale su cui non si è mai combattuto.
    public static let presaSenzaBattaglia = "presa_senza_battaglia"
    /// Gli ordini dati dal giocatore, le giornate chiuse col comando, i gruppi dimenticati, le marce finite
    /// in una casella che non era quella voluta.
    public static let ordini = "ordini"
    public static let giornateChiuseColComando = "giornate_chiuse_col_comando"
    public static let gruppiDimenticati = "gruppi_dimenticati"
    public static let marceSbagliate = "marce_sbagliate"
    /// I gruppi che hanno lasciato il fronte perché non formavano più uno sciame, e i loro atomi (01 §4.10.2).
    public static let gruppiRientrati = "gruppi_rientrati"
    public static let atomiRientrati = "atomi_rientrati"
    /// Le marce revocate per tornare a riprendere il proprio quartier generale.
    public static let marceRevocate = "marce_revocate"
    /// La campagna si è chiusa con la presa del PROPRIO quartier generale, su cui non si è mai combattuto.
    public static let presaSubitaSenzaBattaglia = "presa_subita_senza_battaglia"
    /// Le riunioni di due gruppi armati volute dal giocatore.
    public static let riunioni = "riunioni"
    /// Le proposte della condotta avversaria che il Motore ha respinto.
    public static let proposteAvversarieRespinte = "proposte_avversarie_respinte"
    /// Le giornate in cui il giocatore ha dato almeno un ordine di marcia.
    public static let giornateConMarce = "giornate_con_marce"
    /// Il richiamo dell'esercito voluto e impedito: le giornate in cui il profilo voleva ritirarsi e non poteva.
    public static let richiamiImpediti = "richiami_impediti"
}
