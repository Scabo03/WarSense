import Foundation

extension Fase: Comparable {
    /// L'ordine delle fasi storiche (01 §2.1): una viene dopo l'altra, e chi è nella seconda ha già passato la prima.
    public static func < (a: Fase, b: Fase) -> Bool {
        (allCases.firstIndex(of: a) ?? 0) < (allCases.firstIndex(of: b) ?? 0)
    }
}

/// I CINQUE AMBITI DI AVANZAMENTO (01 §2.8.2), gli stessi in tutte le fasi.
public enum AmbitoDiAvanzamento: String, Codable, Hashable, Sendable, CaseIterable {
    case armiEProtezioni = "armi_e_protezioni"
    case montatureEMacchine = "montature_e_macchine"
    case comandoETrasmissione = "comando_e_trasmissione"
    case logisticaEVie = "logistica_e_vie"
    case economiaMilitare = "economia_militare"
}

/// CIÒ CHE UN'ACQUISIZIONE CAMBIA (01 §2.5–§2.6; progetto d'insieme §6.5; incarico 41; RDA-245): un insieme CHIUSO di
/// effetti, che agiscono su costi, tempi e rifornimenti e mai su portata, passo o danno (01 §2.5.1). Un file non può
/// introdurne uno che il Motore non conosce.
public enum EffettoDellAcquisizione: Hashable, Codable, Sendable {
    /// Ogni leva costa quella frazione di una risorsa.
    case costoDelleLeve(risorsa: Risorsa, quota: Scalato)
    /// Una sola leva, quella voce, costa quella frazione di tutto ciò che costa.
    case costoDellaLeva(voce: IdentificatoreDati, quota: Scalato)
    /// Chi è chiamato dalla patria arriva quelle giornate prima.
    case viaggioPiuBreve(giornate: Int)
    /// Chi lascia la portata dei rifornimenti porta quei giorni di viveri in più.
    case viveriInPiu(giorni: Int)
    /// Il mantenimento delle forze costa quella frazione.
    case mantenimento(quota: Scalato)

    enum CodingKeys: String, CodingKey { case gancio, risorsa, quota, voce, giornate, giorni }

    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        switch try c.decode(String.self, forKey: .gancio) {
        case "costo_delle_leve":
            self = .costoDelleLeve(risorsa: try c.decode(Risorsa.self, forKey: .risorsa), quota: try c.decode(Scalato.self, forKey: .quota))
        case "costo_della_leva":
            self = .costoDellaLeva(voce: try c.decode(IdentificatoreDati.self, forKey: .voce), quota: try c.decode(Scalato.self, forKey: .quota))
        case "viaggio_piu_breve": self = .viaggioPiuBreve(giornate: try c.decode(Int.self, forKey: .giornate))
        case "viveri_in_piu": self = .viveriInPiu(giorni: try c.decode(Int.self, forKey: .giorni))
        case "mantenimento": self = .mantenimento(quota: try c.decode(Scalato.self, forKey: .quota))
        default: throw DecodingError.dataCorruptedError(forKey: .gancio, in: c, debugDescription: "gancio.ignoto")
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .costoDelleLeve(let risorsa, let quota):
            try c.encode("costo_delle_leve", forKey: .gancio); try c.encode(risorsa, forKey: .risorsa); try c.encode(quota, forKey: .quota)
        case .costoDellaLeva(let voce, let quota):
            try c.encode("costo_della_leva", forKey: .gancio); try c.encode(voce, forKey: .voce); try c.encode(quota, forKey: .quota)
        case .viaggioPiuBreve(let giornate): try c.encode("viaggio_piu_breve", forKey: .gancio); try c.encode(giornate, forKey: .giornate)
        case .viveriInPiu(let giorni): try c.encode("viveri_in_piu", forKey: .gancio); try c.encode(giorni, forKey: .giorni)
        case .mantenimento(let quota): try c.encode("mantenimento", forKey: .gancio); try c.encode(quota, forKey: .quota)
        }
    }
}

/// UN'ACQUISIZIONE (01 §2.8.2.1): l'ambito, la fase da cui la si può acquisire, e ciò che cambia. Si ordina d'inverno
/// come ogni lavoro, con la voce del regno che la nomina, e vale dalla primavera, per sempre: si acquista una volta.
public struct Acquisizione: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let ambito: AmbitoDiAvanzamento
    public let fase: Fase
    public let effetto: EffettoDellAcquisizione
    public init(identificatore: IdentificatoreDati, ambito: AmbitoDiAvanzamento, fase: Fase, effetto: EffettoDellAcquisizione) {
        self.identificatore = identificatore; self.ambito = ambito; self.fase = fase; self.effetto = effetto
    }
}

/// Le acquisizioni dei valori, e quando il governo avversario le compra.
public struct ValoriAcquisizioni: Codable, Hashable, Sendable {
    /// La base di ciascuna risorsa per il costo di un'acquisizione: il costo è questa per il peso della voce (01
    /// §5.9.1.5). Non è quella delle leve, che paga gli atomi: un'acquisizione è del regno intero.
    public let baseCosto: [String: Int]
    public let elenco: [Acquisizione]
    /// L'ORDINE in cui il governo avversario acquisisce (progetto d'insieme §5.2): una per inverno al più, e soltanto se
    /// dopo gli resta il denaro indicato per le leve. Vuoto: non ne compra.
    public let ordineDelGoverno: [IdentificatoreDati]
    public let denaroPerLeLeve: Int

    public init(baseCosto: [String: Int], elenco: [Acquisizione], ordineDelGoverno: [IdentificatoreDati], denaroPerLeLeve: Int) {
        self.baseCosto = baseCosto; self.elenco = elenco
        self.ordineDelGoverno = ordineDelGoverno; self.denaroPerLeLeve = denaroPerLeLeve
    }

    enum CodingKeys: String, CodingKey {
        case baseCosto = "base_costo", elenco
        case ordineDelGoverno = "ordine_del_governo", denaroPerLeLeve = "denaro_per_le_leve"
    }

    /// Coerenti: identificatori unici, ciascuno comprato da una voce sola; effetti che tolgono e non aggiungono costo, e
    /// lasciano almeno una giornata di viaggio; un ordine del governo fatto di acquisizioni che esistono.
    func coerenti(voci: [VoceDelRegno], giornateDiViaggio: Int?) -> Bool {
        let noti = elenco.map(\.identificatore)
        // La voce che la compra porta il suo stesso identificatore: è il nome con cui il gioco la dice.
        let nominate = voci.compactMap { voce -> IdentificatoreDati? in
            if case .acquisisci(let quale) = voce.effetto { return voce.identificatore == quale ? quale : "" } else { return nil }
        }
        guard Set(noti).count == noti.count, nominate.sorted() == noti.sorted(), denaroPerLeLeve >= 0,
              Set(ordineDelGoverno).count == ordineDelGoverno.count, Set(ordineDelGoverno).isSubset(of: noti),
              baseCosto.values.allSatisfy({ $0 >= 0 }) else { return false }
        func frazione(_ quota: Scalato) -> Bool { quota > .zero && quota < .uno }
        return elenco.allSatisfy { acquisizione in
            switch acquisizione.effetto {
            case .costoDelleLeve(_, let quota), .mantenimento(let quota): return frazione(quota)
            case .costoDellaLeva(let voce, let quota):
                return frazione(quota) && voci.contains { $0.identificatore == voce && $0.effetto.specie == .recluta }
            case .viaggioPiuBreve(let giornate): return giornate >= 1 && giornate < (giornateDiViaggio ?? 0)
            case .viveriInPiu(let giorni): return giorni >= 1
            }
        }
    }
}

extension ValoriRegno {
    private func effetti(_ acquisite: [IdentificatoreDati]?) -> [EffettoDellAcquisizione] {
        guard let acquisite, !acquisite.isEmpty, let acquisizioni else { return [] }
        return acquisizioni.elenco.filter { acquisite.contains($0.identificatore) }.map(\.effetto)
    }

    public func acquisizione(_ identificatore: IdentificatoreDati) -> Acquisizione? {
        acquisizioni?.elenco.first { $0.identificatore == identificatore }
    }

    /// Le giornate di viaggio dalla patria, per un regno con quelle acquisizioni.
    public func giornateDiViaggio(con acquisite: [IdentificatoreDati]?) -> Int? {
        giornateDiViaggio.map { base in
            max(1, effetti(acquisite).reduce(base) { if case .viaggioPiuBreve(let meno) = $1 { return $0 - meno } else { return $0 } })
        }
    }

    /// I giorni di viveri che le acquisizioni aggiungono all'autonomia; nullo se nessuno.
    public func viveriInPiu(con acquisite: [IdentificatoreDati]?) -> Int? {
        let giorni = effetti(acquisite).reduce(0) { if case .viveriInPiu(let altri) = $1 { return $0 + altri } else { return $0 } }
        return giorni > 0 ? giorni : nil
    }

    /// Il mantenimento, per un regno con quelle acquisizioni.
    public func mantenimento(con acquisite: [IdentificatoreDati]?) -> ValoriMantenimento {
        let quota = effetti(acquisite).reduce(mantenimento.quotaPerMisura) {
            if case .mantenimento(let frazione) = $1 { return $0 * frazione } else { return $0 }
        }
        return ValoriMantenimento(quotaPerMisura: quota, quotaMinima: mantenimento.quotaMinima)
    }

    /// Quanto di una risorsa costa una voce rispetto al suo prezzo, per un regno con quelle acquisizioni.
    public func quotaDelCosto(di voce: VoceDelRegno, su risorsa: Risorsa, con acquisite: [IdentificatoreDati]?) -> Scalato {
        guard voce.effetto.specie == .recluta else { return .uno }
        return effetti(acquisite).reduce(.uno) { quota, effetto in
            switch effetto {
            case .costoDelleLeve(let quale, let frazione) where quale == risorsa: return quota * frazione
            case .costoDellaLeva(let quale, let frazione) where quale == voce.identificatore: return quota * frazione
            default: return quota
            }
        }
    }
}
