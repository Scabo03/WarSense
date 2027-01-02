import Foundation

/// LE MACCHINE SUL FRONTE (01 §5.7.1, §12.2; 03 §4.9.2; incarico 43; RDA-266): quanto le logora marciare e combattere, e quanto
/// spesso si guastano. PROVVISORI, nei dati (00 §13.1).
public struct ValoriMacchine: Codable, Hashable, Sendable {
    /// Gli archetipi che sono macchine: ciò che si logora.
    public let archetipi: [IdentificatoreDati]
    public let logorioPerGiornoDiMarcia: Int
    public let logorioPerBattaglia: Int
    /// Il logorio da cui una macchina è logora, e si guasta più spesso.
    public let logoraDa: Int
    /// La probabilità di guasto a ogni giorno di marcia, per ciascuno dei due stati in cui la macchina funziona.
    public let guastoDaEfficiente: Scalato
    public let guastoDaLogora: Scalato

    enum CodingKeys: String, CodingKey {
        case archetipi
        case logorioPerGiornoDiMarcia = "logorio_per_giorno_di_marcia", logorioPerBattaglia = "logorio_per_battaglia"
        case logoraDa = "logora_da"
        case guastoDaEfficiente = "guasto_da_efficiente", guastoDaLogora = "guasto_da_logora"
    }

    /// Coerenti: almeno una macchina, un logorio che cresce, e una possibilità alta più probabile della bassa, nessuna delle
    /// due certa o impossibile (01 §12.3).
    public var coerenti: Bool {
        !archetipi.isEmpty && logorioPerGiornoDiMarcia >= 1 && logorioPerBattaglia >= 1 && logoraDa >= 2
            && guastoDaEfficiente > .zero && guastoDaEfficiente < guastoDaLogora && guastoDaLogora < .uno
    }
}
