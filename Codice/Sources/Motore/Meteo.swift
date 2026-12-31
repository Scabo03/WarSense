import Foundation
import Dati

/// IL GENERATORE DEL CASO (05 §4.1, §4.2; incarico 41): seme iniziale più contatore delle estrazioni, dentro lo stato.
/// L'algoritmo è SplitMix64, fissato qui e indipendente dalla piattaforma: l'estrazione numero n dipende soltanto dal
/// seme e da n, sicché rigiocare il giornale ritrova le stesse (05 §4.5). È il solo punto del Motore da cui viene un
/// numero non deciso da nessuno, e oggi lo usa il solo meteo (01 §12.2).
public struct GeneratoreDelCaso: Hashable, Codable, Sendable {
    public let seme: UInt64
    public private(set) var estrazioni: Int

    public init(seme: UInt64) { self.seme = seme; estrazioni = 0 }

    /// Un numero fra 0 e 999, tutti ugualmente probabili a meno di una parte su dieci alla diciassettesima.
    mutating func millesimi() -> Int64 {
        estrazioni += 1
        var z = seme &+ UInt64(estrazioni) &* 0x9E37_79B9_7F4A_7C15
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return Int64((z ^ (z >> 31)) % 1000)
    }

    /// Vero con la probabilità dichiarata.
    mutating func accade(con probabilita: Scalato) -> Bool { millesimi() < probabilita.grezzo }
}

/// I due GRADI con cui il gioco dichiara una probabilità (02 §4.4; 01 §12.3): possibilità bassa, possibilità alta.
public enum GradoDiPossibilita: String, Hashable, Codable, Sendable, CaseIterable {
    case bassa, alta
    public var chiaveTesto: String { "possibilita." + rawValue }
}

/// IL METEO DI UN FRONTE (01 §12.2.1; progetto d'insieme §7.10; incarico 41; RDA-241): che tempo fa oggi, e che cosa la
/// previsione dà per domani. Lo portano i fronti del regno nati con la quinta edizione delle regole.
public struct MeteoDiCampagna: Hashable, Codable, Sendable {
    public internal(set) var caso: GeneratoreDelCaso
    /// Vero se oggi piove.
    public internal(set) var piove: Bool
    /// La possibilità di pioggia per la giornata seguente; nullo se domani non può piovere, e allora la previsione
    /// tace (02 §8.7.1).
    public internal(set) var domani: GradoDiPossibilita?

    /// IL SEME DEL METEO DI UN FRONTE: dal seme della partita (01 §12.2.1), dall'anno e dal territorio. Lo stesso
    /// regno, nello stesso anno, sullo stesso territorio, ha lo stesso tempo: anche se lo slot del fronte va
    /// perduto e si ricrea.
    public static func seme(dellaPartita seme: UInt64, anno: Int, territorio: IdentificatoreDati) -> UInt64 {
        var esito = seme
        for byte in Array("meteo|\(anno)|\(territorio)".utf8) {
            esito = (esito ^ UInt64(byte)) &* 0x0000_0100_0000_01B3
            esito ^= esito >> 29
        }
        return esito
    }

    public init(seme: UInt64, piove: Bool = false, domani: GradoDiPossibilita? = nil) {
        caso = GeneratoreDelCaso(seme: seme); self.piove = piove; self.domani = domani
    }

    /// APRE LA GIORNATA: il tempo che la previsione di ieri lasciava aperto si estrae con la probabilità che essa ha
    /// dichiarato, poi si fa la previsione per domani. Due estrazioni a ogni giornata, sempre, anche dove l'esito
    /// è già certo: così la giornata n usa le stesse, qualunque cosa sia accaduta prima. `stagioneDiDomani` è nulla
    /// all'ultima giornata dell'anno, che non ha un domani da prevedere.
    mutating func apri(stagioneDiDomani: Stagione?, valori: ValoriMeteo) {
        let ieri = domani
        let tratto = caso.millesimi()
        switch ieri {
        case nil: piove = false
        case .bassa: piove = tratto < valori.pioggia.probabilitaConPossibilitaBassa.grezzo
        case .alta: piove = tratto < valori.pioggia.probabilitaConPossibilitaAlta.grezzo
        }
        prevedi(stagioneDiDomani, valori: valori)
    }

    /// La previsione per la giornata seguente, secondo la stagione in cui cade.
    mutating func prevedi(_ stagione: Stagione?, valori: ValoriMeteo) {
        let tratto = caso.millesimi()
        guard let stagione, let p = valori.previsioni[stagione.rawValue] else { domani = nil; return }
        if tratto < p.possibilitaAlta.grezzo { domani = .alta }
        else if tratto < (p.possibilitaAlta + p.possibilitaBassa).grezzo { domani = .bassa }
        else { domani = nil }
    }
}

extension ScenarioCampagna {
    /// Lo stesso scenario COL METEO: il seme da cui il fronte trae il suo tempo, che chi lo fa nascere fornisce (05
    /// §2.10). Senza effetto nei fronti che non dichiarano le regole della quinta edizione.
    public func conIlMeteo(seme: UInt64) -> ScenarioCampagna {
        guard let regole, regole.quintaEdizione else { return self }
        return ScenarioCampagna(mappa: mappa, gruppiGiocatore: gruppiGiocatore, gruppiAvversario: gruppiAvversario,
                                forzeNemiche: forzeNemiche, struttureDiRifornimento: struttureDiRifornimento,
                                calendario: calendario, nomiRiservati: nomiRiservati, arrivi: arrivi,
                                regole: regole.conIlMeteo(seme: seme), fortezze: fortezze, arriviAvversari: arriviAvversari)
    }
}

extension MotoreCampagna {
    /// IL TEMPO ALL'APERTURA DELLA GIORNATA (01 §5.6.11): si estrae, e se è cambiato lo si dice e lo si annota (01
    /// §5.17.1: il giocatore non l'ha deciso). Chi continua a stare sotto la pioggia, o all'asciutto, non lo sente
    /// ripetere: lo dice lo stato.
    func apriIlTempo(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        guard var meteo = stato.meteo, let valori = valoriCampagna.meteo, let calendario = stato.calendario else { return [] }
        let pioveva = meteo.piove
        let domani = stato.giorno + 1
        meteo.apri(stagioneDiDomani: domani <= calendario.ultimaGiornata ? calendario.stagione(del: domani) : nil, valori: valori)
        stato.meteo = meteo
        guard meteo.piove != pioveva else { return [] }
        annota(.tempoCambiato(piove: meteo.piove), in: &stato)
        return [.tempoCambiato(piove: meteo.piove)]
    }

    /// Il meteo con cui un fronte nasce: la prima giornata è asciutta, e la previsione per la seconda c'è già.
    static func meteoAllaNascita(di stato: StatoCampagna, valori: ValoriMeteo?) -> MeteoDiCampagna? {
        guard stato.quintaEdizione, let seme = stato.regole?.semeDelMeteo, let valori, let calendario = stato.calendario
        else { return nil }
        var meteo = MeteoDiCampagna(seme: seme)
        let domani = stato.giorno + 1
        meteo.prevedi(domani <= calendario.ultimaGiornata ? calendario.stagione(del: domani) : nil, valori: valori)
        return meteo
    }
}
