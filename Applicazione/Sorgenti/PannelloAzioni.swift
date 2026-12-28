import UIKit
import Dati

/// Una voce di un pannello delle azioni: il titolo che si legge e si sente, lo stile, e ciò che fa.
struct VocePannello {
    enum Stile: Equatable {
        /// Un'azione come le altre.
        case ordinaria
        /// Un'azione che toglie qualcosa e non si annulla: per chi vede si distingue dal colore, come nei
        /// pannelli di sistema; a chi ascolta lo dice il titolo, e dove serve la conferma che segue.
        case distruttiva
        /// L'uscita dal pannello senza agire: è la voce che il gesto di fuga attiva (02 §6.7).
        case congedo
    }
    let titolo: String
    let stile: Stile
    let esegui: () -> Void
}

/// IL PANNELLO DELLE AZIONI (00 §7.4; 02 §2.7, §9.2.1; incarico 37): l'elenco delle azioni di gioco che si
/// apre attivando una cella o una casella, la conferma di un comando che non si annulla, la scelta fra poche
/// voci. È UNO per tutte le schermate — la battaglia, la mappa di un fronte, la patria —, perché il
/// linguaggio di interazione è unico (00 §7).
///
/// Fino alla build 36 era un avviso di sistema (`UIAlertController`), e VoiceOver, aprendolo, diceva per prima
/// cosa «Avviso»: la parola che il sistema riserva a ciò che interrompe per dire che qualcosa non va. Chi
/// attivava un proprio gruppo per dargli un ordine la sentiva a ogni ordine — ottantaquattro volte in una
/// partita di due anni del tester dell'incarico 34. Il pannello è un'operazione ordinaria del gioco, non un
/// avviso: ora è una schermata sua, che non porta quel nome.
///
/// Com'è fatto, per chi ascolta (00 §2.3, §11; 02 §5.7, §6.7):
/// - il TITOLO è un'intestazione, e alla comparsa del pannello prende il fuoco, una volta sola;
/// - il messaggio, quando c'è — la conseguenza di un comando che non si annulla, il motivo per cui un gruppo
///   non ha ordini — è testo, e segue il titolo;
/// - ogni voce è un comando, nell'ordine in cui il pannello la elenca, e va a capo alla dimensione del testo
///   scelta nel sistema (02 §10.4);
/// - ciò che sta sotto il pannello non si raggiunge finché il pannello è aperto: né a scorrimenti né al tatto;
/// - il gesto di fuga attiva la voce di congedo, se il pannello ne ha una; il tocco magico dà l'informazione
///   di stato della schermata da cui il pannello è nato, come su di essa;
/// - attivata una voce il pannello si congeda DA SÉ e poi la esegue, come faceva l'avviso: chi lo ha aperto
///   decide dove va il fuoco, che di norma torna alla cella da cui si era partiti (05 §10.3).
@MainActor
final class PannelloAzioni: UIViewController {

    let titolo: String
    let messaggio: String?
    let voci: [VocePannello]

    private let etichettaTitolo = UILabel()
    private let cartoncino = UIView()
    private(set) var pulsantiVoci: [PulsanteMultiriga] = []
    private var fuocoDiAperturaDato = false

    /// La larghezza massima del cartoncino: sugli schermi larghi il pannello resta una colonna leggibile
    /// e non una striscia da un bordo all'altro. Misura d'impaginazione, non numero di gioco (05 §0.4).
    private static let larghezzaMassima: CGFloat = 460

    init(titolo: String, messaggio: String? = nil, voci: [VocePannello]) {
        self.titolo = titolo
        self.messaggio = messaggio
        self.voci = voci
        super.init(nibName: nil, bundle: nil)
        // Sopra la schermata da cui nasce, che resta visibile sotto: chi vede non perde la mappa.
        modalPresentationStyle = .overFullScreen
        modalTransitionStyle = .crossDissolve
    }
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        // Ciò che sta sotto non appartiene al pannello: VoiceOver non vi entra finché è aperto.
        view.accessibilityViewIsModal = true
        view.accessibilityIdentifier = "pannello.azioni"

        cartoncino.backgroundColor = .secondarySystemBackground
        cartoncino.layer.cornerRadius = 14
        cartoncino.layer.masksToBounds = true
        cartoncino.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cartoncino)

        let colonna = UIStackView()
        colonna.axis = .vertical
        colonna.spacing = 8
        // La colonna scorre quando le voci, alla dimensione del testo scelta, non entrano nello schermo.
        let scorrimento = ColonnaScorrevole.monta(colonna, in: cartoncino, centrata: false, margine: 16)

        etichettaTitolo.text = titolo
        TestoDinamico.applica(etichettaTitolo, stile: .headline)
        etichettaTitolo.textAlignment = .center
        etichettaTitolo.accessibilityTraits = .header
        etichettaTitolo.accessibilityIdentifier = "pannello.titolo"
        colonna.addArrangedSubview(etichettaTitolo)
        if let messaggio, !messaggio.isEmpty {
            let etichetta = TestoDinamico.applica(UILabel(), stile: .body)
            etichetta.text = messaggio
            etichetta.textAlignment = .center
            etichetta.accessibilityIdentifier = "pannello.messaggio"
            colonna.addArrangedSubview(etichetta)
        }
        for (indice, voce) in voci.enumerated() {
            let pulsante = PulsanteMultiriga.crea(titolo: voce.titolo, stile: .body)
            pulsante.accessibilityLabel = voce.titolo
            pulsante.accessibilityIdentifier = "pannello.voce." + String(indice)
            switch voce.stile {
            case .ordinaria: break
            case .distruttiva: pulsante.tintColor = .systemRed
            case .congedo: pulsante.titleLabel?.font = Self.carattereDelCongedo
            }
            pulsante.addAction(UIAction { [weak self] _ in self?.attiva(indice) }, for: .touchUpInside)
            pulsantiVoci.append(pulsante)
            colonna.addArrangedSubview(pulsante)
        }

        // Il cartoncino sta al centro, largo quanto lo schermo consente e mai oltre la larghezza massima; è
        // alto quanto il suo contenuto, finché entra, e poi scorre.
        let guida = view.safeAreaLayoutGuide
        let largo = cartoncino.widthAnchor.constraint(equalTo: guida.widthAnchor, constant: -32)
        largo.priority = .defaultHigh
        // A priorità BASSA: più bassa della resistenza delle voci a farsi schiacciare. Quando le voci, alla
        // dimensione del testo scelta, sono più alte dello schermo, è questo vincolo a cedere — e la colonna
        // scorre —, non le voci a perdere l'altezza (a priorità alta le ultime due del pannello di un gruppo
        // finivano alte zero punti alla dimensione più grande: l'ha trovato `TestoDinamicoTest`).
        let altoQuantoIlContenuto = cartoncino.heightAnchor.constraint(equalTo: colonna.heightAnchor, constant: 32)
        altoQuantoIlContenuto.priority = .defaultLow
        NSLayoutConstraint.activate([
            cartoncino.centerXAnchor.constraint(equalTo: guida.centerXAnchor),
            cartoncino.centerYAnchor.constraint(equalTo: guida.centerYAnchor),
            cartoncino.widthAnchor.constraint(lessThanOrEqualToConstant: Self.larghezzaMassima),
            cartoncino.widthAnchor.constraint(lessThanOrEqualTo: guida.widthAnchor, constant: -32),
            largo,
            cartoncino.heightAnchor.constraint(lessThanOrEqualTo: guida.heightAnchor, constant: -32),
            altoQuantoIlContenuto,
        ])
        scorrimento.alwaysBounceVertical = false
    }

    /// Il carattere della voce di congedo: lo stesso stile delle altre voci, più marcato, come nei pannelli
    /// di sistema. Si parte dal carattere alla dimensione predefinita e lo si lascia scalare al sistema,
    /// così che segua la dimensione del testo scelta come ogni altra voce (02 §10.4).
    private static var carattereDelCongedo: UIFont {
        let predefinita = UITraitCollection(preferredContentSizeCategory: .large)
        let base = UIFont.preferredFont(forTextStyle: .body, compatibleWith: predefinita)
        guard let descrittore = base.fontDescriptor.withSymbolicTraits(.traitBold) else {
            return .preferredFont(forTextStyle: .body)
        }
        return UIFontMetrics(forTextStyle: .body).scaledFont(for: UIFont(descriptor: descrittore, size: base.pointSize))
    }

    /// Il fuoco d'apertura sul titolo, alla comparsa e una volta sola (02 §5.7). Un pannello che si sta
    /// già chiudendo non lo chiede: il fuoco è di chi lo ha aperto, che lo riporta dove serve.
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !fuocoDiAperturaDato, !voceAttivata, !isBeingDismissed else { return }
        fuocoDiAperturaDato = true
        Fuoco.sposta(a: etichettaTitolo, perche: .schermataAperta)
    }

    /// Una voce attivata: il pannello si congeda, POI la voce si esegue. È l'ordine dell'avviso di sistema, e
    /// chi lo ha aperto vi fa conto: decide il fuoco e ciò che segue quando il pannello non c'è più. Il
    /// pannello dà una risposta sola: un secondo tocco mentre si congeda non agisce un'altra volta.
    private func attiva(_ indice: Int) {
        guard voci.indices.contains(indice), !voceAttivata, !isBeingDismissed else { return }
        voceAttivata = true
        let voce = voci[indice]
        guard presentingViewController != nil else { voce.esegui(); return }
        dismiss(animated: false) { voce.esegui() }
    }
    private var voceAttivata = false

    /// Il gesto di fuga risale di un livello: dal pannello alla schermata, senza agire (02 §6.7). Un pannello
    /// che non ha una voce di congedo — la scelta di dove ripiegare, che va fatta — non si lascia così.
    override func accessibilityPerformEscape() -> Bool {
        guard let congedo = voci.firstIndex(where: { $0.stile == .congedo }) else { return false }
        attiva(congedo)
        return true
    }

    /// Il tocco magico richiama l'informazione di stato della schermata da cui il pannello è nato, senza
    /// lasciarlo (02 §6.7): il gesto è lo stesso in tutto il gioco, e un pannello aperto non lo toglie.
    override func accessibilityPerformMagicTap() -> Bool {
        presentingViewController?.accessibilityPerformMagicTap() ?? false
    }

    // MARK: - Attrezzi per le prove ospitate (05 §14.4)

    /// L'intestazione del pannello, per le prove del fuoco.
    var etichettaTitoloPerProva: UILabel { etichettaTitolo }
    /// Attiva una voce come il tocco del suo comando.
    func attivaPerProva(_ indice: Int) { attiva(indice) }
}

extension UIViewController {
    /// Il pannello delle azioni che questa schermata sta mostrando, se ne mostra uno e non lo sta già
    /// congedando.
    @MainActor
    var pannelloAperto: PannelloAzioni? {
        guard let pannello = presentedViewController as? PannelloAzioni, !pannello.isBeingDismissed else { return nil }
        return pannello
    }
}
