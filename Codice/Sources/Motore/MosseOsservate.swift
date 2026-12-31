import Foundation
import Dati

// LE MOSSE DELL'UFFICIALE DETTE COL LORO SENSO (01 §14.5; progetto d'insieme §5.4; incarico 39, chiude S36b).
//
// Chi guarda la mappa vede il segno di una formazione avversaria lasciare una casella e comparire in un'altra,
// e dal verso — fuori dal quartier generale, di nuovo dentro, verso il proprio — capisce che ufficiale ha
// davanti. Chi ascolta sentiva soltanto «formazione avversaria avvistata in riga, casella». Dalla TERZA
// edizione delle regole di campagna la mossa che il giocatore OSSERVA porta il suo senso, nell'annuncio e
// nel registro, e dice chi comanda il fronte. Ciò che non si osserva non si dice (01 §5.6.11): la regola
// dell'osservato sta in `MotoreCampagna.avanzaLeMarce`, e qui c'è soltanto la geometria del senso.

/// IL SENSO di una mossa avversaria osservata: un insieme CHIUSO, un termine per ciascuno (02 §4), nell'ordine
/// di precedenza con cui si decide (`SensoDellaMossa.di`).
public enum SensoDellaMossa: String, Hashable, Codable, Sendable, CaseIterable {
    /// Entra nel proprio quartier generale.
    case tornaAlQuartierGenerale = "torna"
    /// Lascia il proprio quartier generale.
    case esceDalQuartierGenerale = "esce"
    /// Si avvicina al quartier generale di chi osserva.
    case marciaSulQuartierGenerale = "marcia_sul_tuo"
    /// Si allontana dal quartier generale di chi osserva.
    case siAllontana = "si_allontana"
    /// Si muove, e il verso non riguarda chi osserva (incarico 40): va e viene nella propria metà della mappa.
    case siMuove = "si_muove"
    /// Ha lasciato una casella che chi osserva vede ancora, e non è più in vista: del verso non si sa nulla.
    case lasciaLaVista = "lascia_la_vista"

    /// Il senso di una mossa da una casella a un'altra, per una formazione che ha il proprio quartier generale
    /// in `proprio` e quello di chi la osserva in `altrui`. Funzione della sola geografia, che le due parti
    /// conoscono (01 §5.2.1): tornare vale più di uscire, e uscire più del verso. Senza casella d'arrivo —
    /// la formazione ha lasciato la vista di chi osserva — si sa soltanto se è uscita dal quartier generale.
    /// NULLO se la mossa non ha un senso da dire: la casella d'arrivo dista dal quartier generale di chi
    /// osserva quanto quella di partenza. Sulla griglia del gioco, senza diagonali (01 §5.1), uno scatto
    /// cambia sempre quella distanza di uno, sicché non accade; se accadesse resterebbe un avvistamento.
    ///
    /// `riguardaChiOsserva`, dalla quarta edizione delle regole (incarico 40), dice se una casella è nella metà
    /// della mappa di chi osserva. Avvicinarsi al suo quartier generale è MARCIARVI soltanto entrando o
    /// avanzando in quella metà, e allontanarsene è una notizia soltanto per chi ne esce o vi arretra: fino alla
    /// build 39 anche la formazione che passava dalla seconda alla terza riga della propria metà era detta
    /// marciare sul quartier generale di chi gioca, a sette caselle di distanza (S37i). Le altre SI MUOVONO, e la
    /// frase dice dove sono. Nullo nelle campagne nate prima, dove il verso si dice sempre.
    public static func di(da partenza: Cella, a arrivo: Cella?, proprio: Cella, altrui: Cella,
                          griglia: GrigliaCampagna, riguardaChiOsserva: ((Cella) -> Bool)? = nil) -> SensoDellaMossa? {
        if let arrivo, arrivo == proprio { return .tornaAlQuartierGenerale }
        if partenza == proprio { return .esceDalQuartierGenerale }
        guard let arrivo else { return .lasciaLaVista }
        let prima = griglia.distanza(partenza, altrui), dopo = griglia.distanza(arrivo, altrui)
        if dopo == prima { return nil }
        if let riguardaChiOsserva, !riguardaChiOsserva(dopo < prima ? arrivo : partenza) { return .siMuove }
        return dopo < prima ? .marciaSulQuartierGenerale : .siAllontana
    }
}

/// UNA MOSSA AVVERSARIA OSSERVATA dal giocatore: il senso, la casella che la formazione ha lasciato, quella in
/// cui è ora — nulla se non è più in vista, e soltanto allora —, e l'ufficiale che comanda il fronte, quando il fronte ne ha uno.
/// Senza nome della formazione né volume (02 §6.4.1). È ciò che l'evento e la voce del registro portano per
/// intero: il registro racconta il momento in cui il fatto è avvenuto e non rilegge lo stato.
public struct MossaOsservata: Hashable, Codable, Sendable {
    public let senso: SensoDellaMossa
    public let da: Cella
    /// Dove la formazione è ora. Nulla — e allora omessa dalla codifica — se il giocatore l'ha vista lasciare
    /// una casella che osserva ancora, e non osserva quella in cui è entrata.
    public let a: Cella?
    public let ufficiale: IdentificatoreDati?

    public init(senso: SensoDellaMossa, da: Cella, a: Cella?, ufficiale: IdentificatoreDati? = nil) {
        self.senso = senso; self.da = da; self.a = a; self.ufficiale = ufficiale
    }

    /// Il luogo della mossa per chi vuole portarvi il fuoco (02 §6.6): dove la formazione è ora, oppure — se
    /// non è più in vista — la casella che ha lasciato.
    public var luogo: Cella { a ?? da }

    /// La chiave della frase, senza prefisso: quella del senso; e per chi esce dal proprio quartier generale
    /// due, secondo che sia ancora in vista o no.
    public var chiave: String {
        a == nil && senso == .esceDalQuartierGenerale ? "esce_di_vista" : senso.rawValue
    }

    /// Un esemplare per ciascuna frase, in ordine fisso, con e senza ufficiale: serve al collaudo per
    /// pretendere che ogni mossa abbia la propria frase compiuta.
    public static let casiDiRiferimento: [MossaOsservata] = {
        let da = Cella(riga: 1, colonna: 1), a = Cella(riga: 2, colonna: 1)
        var casi: [MossaOsservata] = []
        for ufficiale in [nil, "ardan"] as [IdentificatoreDati?] {
            for senso in SensoDellaMossa.allCases where senso != .lasciaLaVista {
                casi.append(MossaOsservata(senso: senso, da: da, a: a, ufficiale: ufficiale))
            }
            casi.append(MossaOsservata(senso: .esceDalQuartierGenerale, da: da, a: nil, ufficiale: ufficiale))
            casi.append(MossaOsservata(senso: .lasciaLaVista, da: da, a: nil, ufficiale: ufficiale))
        }
        return casi
    }()
}
