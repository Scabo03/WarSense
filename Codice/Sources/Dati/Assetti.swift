import Foundation

/// GLI ASSETTI AMMESSI (01 §4.7; incarico 33): per ciascun archetipo, le taglie in cui i suoi atomi si
/// raggruppano in sciami. Un assetto dichiara la taglia dello sciame e la sua composizione: gli assetti
/// costruiti sono PURI, cioè di un solo archetipo, e la composizione è l'archetipo stesso. Gli assetti
/// misti (01 §4.1, §4.5) non sono costruiti, perché nessun documento stabilisce come combatte uno sciame
/// misto (RDA-97, S31e): quando lo saranno entreranno qui come voci con nome e composizione.
///
/// Qui stanno i dati e le loro letture elementari. Le regole — che cosa sia una ripartizione ammessa, come
/// gli atomi si raggruppano da sé, che cosa resta fuori — sono formule e stanno nel Motore
/// (`RegoleDegliAssetti`, 00 §13.3).
public struct Assetti: Sendable, Hashable {

    /// Una voce del file `assetti.json`: un archetipo e le sue taglie.
    public struct Voce: Codable, Hashable, Sendable {
        public let archetipo: IdentificatoreDati
        public let taglie: [Int]
        public init(archetipo: IdentificatoreDati, taglie: [Int]) {
            self.archetipo = archetipo; self.taglie = taglie
        }
    }

    /// Le taglie ammesse per archetipo, crescenti e senza ripetizioni: lo garantisce il caricatore.
    public let taglie: [IdentificatoreDati: [Int]]

    public init(taglie: [IdentificatoreDati: [Int]]) { self.taglie = taglie }

    /// Le taglie di un archetipo, crescenti; vuoto per un archetipo che i dati non conoscono.
    public func taglie(di archetipo: IdentificatoreDati) -> [Int] { taglie[archetipo] ?? [] }

    /// L'assetto più piccolo disponibile per l'archetipo (01 §4.11): quello in cui gli atomi si
    /// raggruppano da sé in assenza di una ridistribuzione esplicita.
    public func tagliaMinima(di archetipo: IdentificatoreDati) -> Int? { taglie[archetipo]?.first }

    /// Vero se la taglia è un assetto ammesso per l'archetipo.
    public func ammette(_ taglia: Int, per archetipo: IdentificatoreDati) -> Bool {
        taglie[archetipo]?.contains(taglia) == true
    }
}
