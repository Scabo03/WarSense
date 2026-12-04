import Foundation
import Dati

/// LE REGOLE DEGLI ASSETTI (01 §4.7–§4.11; incarico 33): come gli atomi di un reparto si raggruppano in
/// sciami. I dati — le taglie ammesse per archetipo — vengono da `assetti.json`; qui stanno le formule, che
/// sono struttura (00 §13.3) e che condividono il ponte fra campagna e battaglia, il comando di riordino, la
/// schermata di ridistribuzione e il programma di verifica.
///
/// Un REPARTO di un gruppo è il totale di atomi di una specie — archetipo, miglioramento, anno di leva — e
/// porta, separata, la propria RIPARTIZIONE in sciami (01 §4.9): lo stato non conserva la sola somma degli
/// sciami. Ciò che la ripartizione non copre sono i RESTI (01 §4.10): contati nel totale, non schierabili.
public struct RegoleDegliAssetti: Sendable {
    public let assetti: Assetti

    public init(_ assetti: Assetti) { self.assetti = assetti }

    /// Gli sciami di una taglia: quanti ce ne sono.
    public struct Sciami: Hashable, Sendable {
        public let taglia: Int
        public let esemplari: Int
        public init(taglia: Int, esemplari: Int) { self.taglia = taglia; self.esemplari = esemplari }
    }

    /// IL RAGGRUPPAMENTO AUTOMATICO (01 §4.11): in assenza di una ridistribuzione esplicita gli atomi si
    /// raggruppano nell'assetto più piccolo disponibile, tanti sciami quanti ne stanno. Vuota se gli atomi
    /// non bastano a un solo sciame, o se l'archetipo non ha assetti.
    public func automatica(archetipo: IdentificatoreDati, atomi: Int) -> [Int] {
        guard let minima = assetti.tagliaMinima(di: archetipo), atomi >= minima else { return [] }
        return Array(repeating: minima, count: atomi / minima)
    }

    /// Vero se la ripartizione è AMMESSA per un reparto di quell'archetipo e di quegli atomi (01 §4.8,
    /// §4.10): ogni taglia è un assetto dell'archetipo; gli sciami non contano più atomi di quanti il
    /// reparto ne ha; e ciò che resta fuori non basterebbe all'assetto più piccolo — i resti sono ciò che
    /// avanza, non atomi lasciati da parte.
    public func ammessa(_ ripartizione: [Int], archetipo: IdentificatoreDati, atomi: Int) -> Bool {
        guard let minima = assetti.tagliaMinima(di: archetipo) else { return ripartizione.isEmpty }
        guard ripartizione.allSatisfy({ assetti.ammette($0, per: archetipo) }) else { return false }
        let formati = ripartizione.reduce(0, +)
        return formati <= atomi && atomi - formati < minima
    }

    /// La ripartizione nella forma in cui lo stato la conserva: taglie decrescenti, e NULLA quando coincide
    /// col raggruppamento automatico, sicché «automatico» ha una forma sola.
    public func canonica(_ ripartizione: [Int], archetipo: IdentificatoreDati, atomi: Int) -> [Int]? {
        let ordinata = ripartizione.sorted(by: >)
        return ordinata == automatica(archetipo: archetipo, atomi: atomi) ? nil : ordinata
    }

    /// La ripartizione che VALE per il reparto: quella che porta, se è ancora ammessa; altrimenti il
    /// raggruppamento automatico. Una ripartizione dichiarata smette di essere ammessa se gli atomi del
    /// reparto sono cambiati o se i dati degli assetti sono stati tarati nel frattempo: non è uno stato
    /// sbagliato, e il reparto torna a raggrupparsi da sé (01 §4.10: i resti rientrano fra i disponibili
    /// appena il totale torna a coprire un assetto).
    public func effettiva(_ reparto: Reparto) -> [Int] {
        if let dichiarata = reparto.ripartizione,
           ammessa(dichiarata, archetipo: reparto.archetipo, atomi: reparto.atomi) {
            return dichiarata.sorted(by: >)
        }
        return automatica(archetipo: reparto.archetipo, atomi: reparto.atomi)
    }

    /// Gli sciami del reparto, raggruppati per taglia, dalla più grande.
    public func sciami(_ reparto: Reparto) -> [Sciami] {
        var conto: [Int: Int] = [:]
        for taglia in effettiva(reparto) { conto[taglia, default: 0] += 1 }
        return conto.keys.sorted(by: >).map { Sciami(taglia: $0, esemplari: conto[$0]!) }
    }

    /// I RESTI del reparto (01 §4.10): gli atomi che la ripartizione non copre. Contati nel totale, non
    /// schierabili.
    public func resti(_ reparto: Reparto) -> Int {
        reparto.atomi - effettiva(reparto).reduce(0, +)
    }

    /// Gli atomi SCHIERABILI di una composizione: quelli raggruppati in sciami, sui totali per specie.
    public func schierabili(_ composizione: [Reparto]) -> Int {
        totali(di: composizione).reduce(0) { $0 + effettiva($1).reduce(0, +) }
    }

    // MARK: - I totali per specie (01 §4.9)

    /// I TOTALI di una composizione (01 §4.9): un reparto per specie, nell'ordine in cui le specie
    /// compaiono. I reparti della stessa specie — due leve dello stesso anno, due gruppi riuniti — sono un
    /// totale solo, ed è sul totale che gli sciami si formano: così ciò che la ridistribuzione mostra e ciò
    /// che scende in battaglia coincidono, e i resti di una specie non bastano mai a un assetto (01 §4.10).
    /// Il totale conserva gli sciami che i suoi reparti avevano, messi insieme, se insieme sono una
    /// ripartizione ammessa; altrimenti si raggruppa da sé. Un reparto solo della sua specie resta com'è.
    public func totali(di composizione: [Reparto]) -> [Reparto] {
        var ordine: [Reparto.Specie] = []
        var perSpecie: [Reparto.Specie: [Reparto]] = [:]
        for reparto in composizione {
            if perSpecie[reparto.specie] == nil { ordine.append(reparto.specie) }
            perSpecie[reparto.specie, default: []].append(reparto)
        }
        return ordine.map { specie in
            let reparti = perSpecie[specie]!
            if reparti.count == 1 { return reparti[0] }
            let atomi = reparti.reduce(0) { $0 + $1.atomi }
            let insieme = reparti.flatMap(effettiva)
            let ripartizione = ammessa(insieme, archetipo: specie.archetipo, atomi: atomi)
                ? canonica(insieme, archetipo: specie.archetipo, atomi: atomi) : nil
            return Reparto(archetipo: specie.archetipo, atomi: atomi, miglioramento: specie.miglioramento,
                           leva: specie.leva, ripartizione: ripartizione)
        }
    }

    // MARK: - La ridistribuzione (01 §4.8, §5.6.8.1)

    /// Le taglie che il giocatore SCEGLIE nella ridistribuzione di un reparto: quelle maggiori della minima
    /// che gli atomi del reparto bastano a formare, dalla più grande. Ciò che il giocatore non mette in
    /// queste si raggruppa da sé nella taglia minima, e ciò che non basta a uno sciame della minima resta
    /// fuori: così ogni scelta è una ripartizione ammessa, e nessuna schermata deve rifiutarne una a metà.
    public func taglieDaScegliere(archetipo: IdentificatoreDati, atomi: Int) -> [Int] {
        assetti.taglie(di: archetipo).dropFirst().filter { $0 <= atomi }.sorted(by: >)
    }

    /// La ripartizione che nasce dalle scelte del giocatore: gli sciami scelti, e il resto raggruppato
    /// nella taglia minima (01 §4.11).
    public func ripartizione(scelte: [Int: Int], archetipo: IdentificatoreDati, atomi: Int) -> [Int] {
        var sciami: [Int] = []
        for taglia in scelte.keys.sorted(by: >) { sciami += Array(repeating: taglia, count: max(0, scelte[taglia]!)) }
        let liberi = atomi - sciami.reduce(0, +)
        return sciami + automatica(archetipo: archetipo, atomi: max(0, liberi))
    }

    /// Le scelte che corrispondono a una ripartizione: quanti sciami di ciascuna taglia maggiore della minima.
    public func scelte(di ripartizione: [Int], archetipo: IdentificatoreDati) -> [Int: Int] {
        guard let minima = assetti.tagliaMinima(di: archetipo) else { return [:] }
        var conto: [Int: Int] = [:]
        for taglia in ripartizione where taglia != minima { conto[taglia, default: 0] += 1 }
        return conto
    }

    /// Quanti sciami di quella taglia il giocatore può ancora avere, date le altre scelte: quanti ne stanno
    /// negli atomi che le altre taglie scelte lasciano liberi.
    public func massimo(di taglia: Int, scelte: [Int: Int], atomi: Int) -> Int {
        let altri = scelte.filter { $0.key != taglia }.reduce(0) { $0 + $1.key * $1.value }
        return max(0, (atomi - altri) / taglia)
    }
}
