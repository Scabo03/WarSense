import Foundation

/// I VALORI CON CUI UNA PARTITA È STATA GIOCATA (incarico 44; RDA-275; 00 §15, 05 §6.6). Un regno non ha istantanee: si
/// rigioca dal giornale, e coi numeri di oggi il suo passato verrebbe diverso — un'altra riserva, altri presidi — finché
/// un ordine scritto allora non fosse più valido. Lo stesso un fronte che consuma i viveri, e una battaglia in cui un
/// reparto ha meno punti vita per uomo di quanti ne dicono i valori nuovi. Perciò quando un numero che entra in ciò che si
/// rigioca cambia, i file di prima si mettono da parte in `Valori/Fino-alla-<versione>/`, e ciò che è nato con loro va
/// avanti con loro: il regno fino al primo comando, che lo porta alle regole di oggi; il fronte e la battaglia fino alla fine.
public final class ValoriDiPrima<Valori: Sendable>: Sendable {
    public let valori: Valori
    public init(_ valori: Valori) { self.valori = valori }
}

extension ValoriDiPrima: Equatable where Valori: Equatable {
    public static func == (a: ValoriDiPrima, b: ValoriDiPrima) -> Bool { a.valori == b.valori }
}
extension ValoriDiPrima: Hashable where Valori: Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(valori) }
}

public enum CartellaDiPrima {
    /// La cartella dei valori messi da parte, accanto a quelli di oggi.
    public static let nome = "Fino-alla-" + ultimaVersione
    /// L'ultima versione dei valori che giocava con quelli.
    public static let ultimaVersione = "0.27.0"
    /// Vero se un salvataggio scritto con quella versione è stato giocato coi valori di prima.
    public static func vale(per versione: String) -> Bool {
        func numeri(_ v: String) -> [Int] { v.split(separator: "+")[0].split(separator: ".").map { Int($0) ?? 0 } }
        return !numeri(ultimaVersione).lexicographicallyPrecedes(numeri(versione))
    }
    /// La cartella, se c'è: le cartelle di valori che le prove compongono a mano non l'hanno.
    static func dentro(_ cartella: URL) -> URL? {
        let url = cartella.appendingPathComponent(nome)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
    static func leggi<T: Decodable>(_ tipo: T.Type, _ file: String, in cartella: URL) throws -> T {
        do { return try JSONDecoder().decode(tipo, from: Data(contentsOf: cartella.appendingPathComponent(file))) }
        catch { throw ErroreDati(chiave: "errore.dati.file_malformato", file: nome + "/" + file) }
    }
}
