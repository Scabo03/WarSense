import Foundation

/// LA SORTE DEI GIOCATORI SIMULATI (incarico 36). Il gioco fuori dallo scontro a campioni non ha caso (01
/// §12.1): ciò che varia da una corsa all'altra sono le scelte di chi gioca, e le varia il seme della corsa.
///
/// Non è un generatore che si consuma: è una FUNZIONE del seme e delle chiavi con cui la si interroga — il
/// punto della decisione, l'anno, la giornata, il gruppo. Due corse con lo stesso seme interrogano la sorte
/// con le stesse chiavi finché le loro storie coincidono, e ricevono le stesse risposte: una scelta forzata
/// in un bivio non sposta le estrazioni di ciò che viene dopo, e l'effetto che si misura è quello della
/// scelta e non quello di una successione di numeri scivolata di un posto. È ciò che rende un bivio un
/// confronto a parità di tutto il resto.
public struct Sorte: Sendable, Hashable {
    public let seme: UInt64

    public init(seme: UInt64) { self.seme = seme }

    /// I punti in cui i giocatori simulati interrogano la sorte. I numeri sono stabili: cambiarne uno
    /// cambia ogni corsa.
    public enum Punto: UInt64, Sendable {
        case fronte = 1
        case patria = 2
        case inverno = 3
        case esitazione = 4
        case gruppoDimenticato = 5
        case casellaSbagliata = 6
        case avversarioNonVisto = 7
        case occupazioneNonSentita = 8
        case notizieNonAscoltate = 9
        case invernoInterrotto = 10
        case guardia = 11
        case casellaScelta = 12
    }

    private static func mescola(_ valore: UInt64) -> UInt64 {
        var z = valore &+ 0x9E37_79B9_7F4A_7C15
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Il numero che la sorte dà a quel punto con quelle chiavi.
    public func tiro(_ punto: Punto, _ chiavi: Int...) -> UInt64 {
        var esito = Self.mescola(seme ^ Self.mescola(punto.rawValue))
        for chiave in chiavi { esito = Self.mescola(esito ^ UInt64(bitPattern: Int64(chiave))) }
        return esito
    }

    /// Un indice fra zero e `quanti` meno uno.
    public func indice(_ quanti: Int, _ punto: Punto, _ chiavi: Int...) -> Int {
        guard quanti > 1 else { return 0 }
        var esito = Self.mescola(seme ^ Self.mescola(punto.rawValue))
        for chiave in chiavi { esito = Self.mescola(esito ^ UInt64(bitPattern: Int64(chiave))) }
        return Int(esito % UInt64(quanti))
    }

    /// Vero con la probabilità data in millesimi.
    public func accade(_ millesimi: Int, _ punto: Punto, _ chiavi: Int...) -> Bool {
        guard millesimi > 0 else { return false }
        var esito = Self.mescola(seme ^ Self.mescola(punto.rawValue))
        for chiave in chiavi { esito = Self.mescola(esito ^ UInt64(bitPattern: Int64(chiave))) }
        return Int(esito % 1000) < millesimi
    }
}
