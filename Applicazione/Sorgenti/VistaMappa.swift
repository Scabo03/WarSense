import UIKit
import Motore
import Dati

/// L'elemento accessibile di una casella della mappa di campagna (00 §2.3, §2.4):
/// creato una volta per campagna e aggiornato sul posto, mai ricreato (05 §10.1,
/// RDA-03). È il gemello di `ElementoCella` della battaglia: stessa struttura,
/// perché il modello di navigazione è unico (00 §7.1).
final class ElementoCasella: UIAccessibilityElement {
    let casella: Cella
    weak var schermata: SchermataMappaCampagna?

    init(casella: Cella, contenitore: UIView, schermata: SchermataMappaCampagna) {
        self.casella = casella
        self.schermata = schermata
        super.init(accessibilityContainer: contenitore)
    }

    override func accessibilityActivate() -> Bool {
        schermata?.attiva(casella) ?? false
    }

    override func accessibilityElementDidBecomeFocused() {
        schermata?.fuocoArrivato(su: casella)
    }
}

/// La vista della mappa: disegno minimo per chi vede, contenitore degli elementi
/// accessibili per chi ascolta. I dati sottostanti sono gli stessi (02 §10.3).
/// Caselle quadrate e non sfalsate: è l'unica differenza geometrica ammessa
/// rispetto alla griglia di battaglia (00 §7.2). Il tocco diretto viene da
/// `VistaACaselle`, condivisa con la griglia di battaglia: i due piani non possono
/// divergere su questo, perché la realizzazione è una sola (02 §2.11, RDA-78).
final class VistaMappa: VistaACaselle {

    /// LA GEOMETRIA DELLE CASELLE: quanto dista una casella dalla successiva, quant'è il suo lato — che è
    /// anche il bersaglio del tocco e la cornice che l'esplorazione al tatto trova —, e il margine attorno
    /// alla mappa. Misure d'impaginazione, non numeri di gioco (05 §0.4).
    ///
    /// Fino alla build 36 erano fisse: sessantaquattro punti di passo, quali che fossero la mappa e lo
    /// schermo. Sul quattro per quattro e sul sei per sei bastava; con l'otto per otto del fronte del guado
    /// (incarico 36) la mappa è diventata larga 536 punti, più dei 420 di un iPhone: se ne vedevano sei
    /// colonne e parte della settima, e le altre soltanto scorrendo (S33m). Ora il passo si ADATTA alla
    /// larghezza disponibile, con una regola sola (`adatta`):
    /// - se la mappa a misura piena sta nella larghezza, resta a misura piena — è il caso dell'iPad, e delle
    ///   mappe piccole sull'iPhone;
    /// - altrimenti il passo si stringe quanto basta perché TUTTE le colonne stiano nella larghezza, purché
    ///   il lato della casella non scenda sotto la dimensione minima raccomandata per un bersaglio;
    /// - se per starci il lato dovrebbe scendere sotto quel minimo, la mappa NON si comprime: resta a misura
    ///   piena e scorre, com'era. È la regola di 00 §10.4 per la griglia da cento celle, e vale per il dieci
    ///   per dieci della pianura lunga su un iPhone.
    /// Stretta, la mappa ha le caselle a contatto — il lato è il passo —, perché ogni punto serva al
    /// bersaglio; e prima di rinunciare si stringe il margine.
    struct Geometria: Equatable {
        let passo: CGFloat
        let lato: CGFloat
        let margine: CGFloat

        /// La misura piena: quella di sempre.
        static let piena = Geometria(passo: 64, lato: 60, margine: 12)
        /// La dimensione minima raccomandata per un bersaglio: quarantaquattro punti (00 §10.4; 02 §10.1).
        static let bersaglioMinimo: CGFloat = 44
        /// Il margine a cui ci si riduce quando è il solo modo di far stare la mappa nella larghezza.
        static let margineStretto: CGFloat = 4

        func larghezza(colonne: Int) -> CGFloat { margine * 2 + CGFloat(colonne) * passo }

        /// La geometria per una mappa con quelle colonne in quella larghezza.
        static func adatta(colonne: Int, larghezza: CGFloat) -> Geometria {
            guard colonne > 0, larghezza > 0, piena.larghezza(colonne: colonne) > larghezza else { return piena }
            for margine in [piena.margine, margineStretto] {
                // Il passo si arrotonda per difetto al mezzo punto: le cornici cadono sui pixel di ogni schermo.
                let passo = ((larghezza - margine * 2) / CGFloat(colonne) * 2).rounded(.down) / 2
                if passo >= bersaglioMinimo { return Geometria(passo: passo, lato: passo, margine: margine) }
            }
            return piena
        }

        func dimensione(per griglia: GrigliaCampagna) -> CGSize {
            CGSize(width: larghezza(colonne: griglia.colonne),
                   height: margine * 2 + CGFloat(griglia.righe) * passo)
        }

        func cornice(di casella: Cella) -> CGRect {
            CGRect(x: margine + CGFloat(casella.colonna - 1) * passo,
                   y: margine + CGFloat(casella.riga - 1) * passo,
                   width: lato, height: lato)
        }
    }

    /// La geometria in uso: la decide la schermata, che sa quanto spazio c'è (`SchermataMappaCampagna`).
    var geometria = Geometria.piena {
        didSet { if geometria != oldValue { setNeedsDisplay() } }
    }

    var griglia: GrigliaCampagna?
    var coloreCasella: ((Cella) -> UIColor?)?
    /// L'iniziale del gruppo presente e i segni della casella: ciò che si sente si vede.
    var testoCasella: ((Cella) -> String?)?
    var segnoCasella: ((Cella) -> String?)?
    /// Per un gruppo in marcia lunga, la posizione dell'avanzamento fra le nove
    /// disposte a quadrato (01 §5.6.3.4): indice in 0..8, derivato dai giorni. Se
    /// nulla, l'iniziale si disegna al centro. È una rappresentazione DERIVATA: non
    /// è una grandezza autonoma e non può divergere dai giorni (il Motore la calcola).
    var avanzamentoCasella: ((Cella) -> Int?)?

    /// La cornice di una casella, nello spazio di questa vista, con la geometria in uso.
    func cornice(di casella: Cella) -> CGRect { geometria.cornice(di: casella) }

    override func draw(_ rect: CGRect) {
        guard let griglia else { return }
        // Ciò che si scrive nella casella si rimpicciolisce con lei: a misura piena è quello di sempre.
        let scala = geometria.lato / Geometria.piena.lato
        for casella in griglia.tutteLeCaselle {
            let cornice = cornice(di: casella).insetBy(dx: 2, dy: 2)
            let percorso = UIBezierPath(roundedRect: cornice, cornerRadius: 6)
            (coloreCasella?(casella) ?? UIColor.systemGray6).setFill()
            percorso.fill()
            UIColor.systemGray3.setStroke()
            percorso.stroke()
            if let segno = segnoCasella?(casella) {
                disegna(segno, in: cornice, dimensione: 12 * scala, peso: .regular,
                        colore: .secondaryLabel, allineamento: .basso)
            }
            if let testo = testoCasella?(casella) {
                if let indice = avanzamentoCasella?(casella), (0..<9).contains(indice) {
                    // L'esercito si fa strada verso il bordo: l'iniziale si colloca in
                    // una delle nove sotto-caselle, secondo l'indice derivato dai giorni.
                    let colonna = indice % 3, riga = indice / 3
                    let terzoL = cornice.width / 3, terzoH = cornice.height / 3
                    let sotto = CGRect(x: cornice.minX + CGFloat(colonna) * terzoL,
                                       y: cornice.minY + CGFloat(riga) * terzoH,
                                       width: terzoL, height: terzoH)
                    disegna(testo, in: sotto, dimensione: 13 * scala, peso: .bold,
                            colore: .white, allineamento: .centro)
                } else {
                    disegna(testo, in: cornice, dimensione: 20 * scala, peso: .bold,
                            colore: .white, allineamento: .centro)
                }
            }
        }
    }

    private enum Allineamento { case centro, basso }

    private func disegna(_ testo: String, in cornice: CGRect, dimensione: CGFloat,
                         peso: UIFont.Weight, colore: UIColor, allineamento: Allineamento) {
        let attributi: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: dimensione, weight: peso),
            .foregroundColor: colore,
        ]
        let misura = (testo as NSString).size(withAttributes: attributi)
        let y = allineamento == .centro
            ? cornice.midY - misura.height / 2
            : cornice.maxY - misura.height - 2
        (testo as NSString).draw(at: CGPoint(x: cornice.midX - misura.width / 2, y: y),
                                 withAttributes: attributi)
    }
}
