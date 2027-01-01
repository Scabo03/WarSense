import Foundation

/// LE OPERE PERMANENTI del regno (01 §5.14.2; incarico 42; RDA-250): si ordinano d'inverno su un territorio che il regno
/// possiede, vi restano, e seguono il territorio quando cambia padrone. Insieme CHIUSO.
public enum OperaPermanente: String, Codable, Hashable, Sendable, CaseIterable {
    /// La fortezza (01 §5.14.3): un secondo quartier generale, con la sua guarnigione, verso il centro della mappa.
    case fortezza

    /// La chiave del termine chiuso dell'opera.
    public var chiaveTesto: String { "opera." + rawValue }
}

/// Un'opera costruita, e dove. Di chi sia lo dice il territorio: chi lo possiede ha l'opera (01 §5.14.3.4).
public struct OperaCostruita: Codable, Hashable, Sendable {
    public let opera: OperaPermanente
    public let territorio: IdentificatoreDati
    public init(opera: OperaPermanente, territorio: IdentificatoreDati) { self.opera = opera; self.territorio = territorio }
}

/// I valori delle opere nel regno. PROVVISORI, nei dati (00 §13.1).
public struct ValoriOpere: Codable, Hashable, Sendable {
    /// La base di ciascuna risorsa per il costo di un'opera: il costo è questa per il peso della voce.
    public let baseCosto: [String: Int]
    /// Il governo avversario costruisce una sola opera per inverno, e soltanto se dopo gli resta questo denaro per le leve.
    public let denaroPerLeLeve: Int
    /// I generi dei territori che il governo avversario fortifica (RDA-250): l'interno e non il confine, perché la guerra
    /// di confine resti in campo aperto e gli assedi si incontrino avanzando.
    public let generiDelGoverno: [GenereDelTerritorio]

    public init(baseCosto: [String: Int], denaroPerLeLeve: Int, generiDelGoverno: [GenereDelTerritorio]) {
        self.baseCosto = baseCosto; self.denaroPerLeLeve = denaroPerLeLeve
        self.generiDelGoverno = generiDelGoverno
    }

    enum CodingKeys: String, CodingKey {
        case baseCosto = "base_costo", denaroPerLeLeve = "denaro_per_le_leve"
        case generiDelGoverno = "generi_del_governo"
    }

    /// Ogni voce che costruisce porta il nome della sua opera, una per opera; costi e denaro non negativi.
    func coerenti(voci: [VoceDelRegno]) -> Bool {
        let nominate = voci.compactMap { voce -> String? in
            if case .costruisci(let opera) = voce.effetto { return voce.identificatore == opera.rawValue ? opera.rawValue : "" } else { return nil }
        }
        return !nominate.isEmpty && Set(nominate).count == nominate.count && !nominate.contains("") && denaroPerLeLeve >= 0
            && baseCosto.values.allSatisfy { $0 >= 0 }
    }
}

/// LA FORTEZZA SUL FRONTE (01 §5.14.3, §8 bis; incarico 42; RDA-250, RDA-251). PROVVISORI, nei dati (00 §13.1).
public struct ValoriFortezza: Codable, Hashable, Sendable {
    public struct RepartoDiGuarnigione: Codable, Hashable, Sendable {
        public let archetipo: IdentificatoreDati
        public let atomi: Int
        public init(archetipo: IdentificatoreDati, atomi: Int) { self.archetipo = archetipo; self.atomi = atomi }
    }
    /// LA GUARNIGIONE MINIMA (01 §5.14.3.1): gli uomini che la fortezza ha da sé a ogni campagna. Non sono del regno:
    /// non si mantengono e non tornano in patria.
    public let guarnigione: [RepartoDiGuarnigione]
    /// Le giornate per cui chi vi è entrato deve restarvi perché la fortezza sia presa. Meno di quelle del quartier
    /// generale: basta espugnarla (01 §5.14.3.5), e non vi si aspetta un esercito che la riprenda.
    public let giornatePerLaPresa: Int
    /// Le giornate di blocco dopo le quali chi sta nella fortezza combatte stanco (01 §8b.5: un lieve malus).
    public let bloccoAlMalus: Int
    /// Le giornate di blocco dopo le quali la guarnigione AVVERSARIA esce a romperlo, secondo la fama dell'ufficiale (01
    /// §8b.5.1). Il giorno prima lo si annuncia.
    public let sortita: [String: Int]

    public init(guarnigione: [RepartoDiGuarnigione], giornatePerLaPresa: Int, bloccoAlMalus: Int, sortita: [String: Int]) {
        self.giornatePerLaPresa = giornatePerLaPresa
        self.guarnigione = guarnigione; self.bloccoAlMalus = bloccoAlMalus; self.sortita = sortita
    }
    enum CodingKeys: String, CodingKey { case guarnigione, giornatePerLaPresa = "giornate_per_la_presa", bloccoAlMalus = "blocco_al_malus", sortita }

    public func sogliaDellaSortita(_ fama: FamaDellUfficiale) -> Int? { sortita[fama.rawValue] }

    /// Una guarnigione vera, un blocco che si sente dopo almeno una giornata, e una sortita per ogni fama, mai il primo
    /// giorno: chi blocca deve poterla sentire arrivare.
    var coerenti: Bool {
        !guarnigione.isEmpty && guarnigione.allSatisfy { $0.atomi >= 1 } && bloccoAlMalus >= 1 && giornatePerLaPresa >= 1
            && Set(sortita.keys) == Set(FamaDellUfficiale.allCases.map(\.rawValue)) && sortita.values.allSatisfy { $0 >= 2 }
    }
}
