import UIKit
import Dati
import Motore
import Segnali

/// LA SCHERMATA DI RIDISTRIBUZIONE (01 §4.8, §4.8.1, §5.6.8.1; 02 §10.3.1; incarico 33): il riordino degli
/// assetti di un gruppo. Ha la forma della schermata di divisione (02 §10.3): nessuna tabella a caselle, ogni
/// riga un unico elemento accessibile che si annuncia in una frase compatta e che, attivato, agisce.
///
/// Per ciascun reparto del gruppo — il totale di atomi di una specie (01 §4.9) — la schermata porta
/// un'intestazione che lo nomina, una riga per ciascuna taglia fra cui si sceglie, e una riga di stato. Si
/// scelgono le taglie MAGGIORI della minima: attivare la riga di una taglia aggiunge uno sciame di quella
/// taglia, e quando un altro non ci sta più riparte da nessuno. Ciò che il giocatore non mette nelle taglie
/// scelte si raggruppa da sé nella taglia più piccola (01 §4.11), e la riga di stato lo dice insieme agli
/// atomi che restano fuori (01 §4.10). Così ogni scelta è una ripartizione ammessa: la schermata non ha uno
/// stato a metà da rifiutare, e non deve mai dire «non si può» di una scelta che ha offerto lei.
///
/// La schermata non calcola nulla (00 §3.2): quanti sciami di una taglia stanno, che cosa resta e come si
/// raggruppa lo chiede alla vista della campagna, cioè al Motore. Nessun trascinamento.
@MainActor
final class SchermataRiordino: UIViewController {

    private let gruppo: Gruppo
    private let vista: VistaCampagna
    private let testi: Testi
    /// Il riordino confermato: le ripartizioni dei reparti, nell'ordine in cui la schermata li mostra, che
    /// è quello che il comando vuole. Chiamata a schermata chiusa.
    var alConferma: (([[Int]]) -> Void)?
    /// Il giocatore esce senza riordinare: chiamata a schermata chiusa, chi l'ha aperta riporta il fuoco
    /// dove il giocatore l'aveva lasciato (02 §5.1).
    var alCongedo: (() -> Void)?
    /// Un annuncio della schermata: passa dal punto unico dei segnali (00 §5.3), che chi la apre le presta.
    var annuncia: ((TestoLocalizzato) -> Void)?

    private var titolo: UIView?
    private var fuocoDiAperturaDato = false
    private let reparti: [VistaCampagna.RepartoDaRiordinare]
    /// Per ciascun reparto, quanti sciami di ciascuna taglia scelta.
    private var scelte: [[Int: Int]]
    private var pulsantiTaglia: [(reparto: Int, taglia: Int, pulsante: UIButton)] = []
    private var etichetteDiStato: [(reparto: Int, etichetta: UILabel)] = []

    init(gruppo: Gruppo, vista: VistaCampagna, testi: Testi) {
        self.gruppo = gruppo
        self.vista = vista
        self.testi = testi
        reparti = vista.repartiDaRiordinare(per: gruppo.id)
        scelte = reparti.map { vista.scelteCorrenti(di: $0.reparto) }
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }

    /// Attrezzi per le prove (05 §14.4).
    private(set) var righeTaglia: [UIButton] = []
    private(set) var righeDiStato: [UILabel] = []
    private(set) var intestazioniReparto: [UILabel] = []
    private(set) var rigaConferma: UIButton?
    private(set) var rigaAnnulla: UIButton?
    var titoloPerProva: UIView? { titolo }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let scorrevole = UIScrollView()
        scorrevole.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scorrevole)
        let colonna = UIStackView()
        colonna.axis = .vertical
        colonna.spacing = 10
        colonna.translatesAutoresizingMaskIntoConstraints = false
        scorrevole.addSubview(colonna)
        NSLayoutConstraint.activate([
            scorrevole.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scorrevole.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scorrevole.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scorrevole.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            colonna.topAnchor.constraint(equalTo: scorrevole.topAnchor, constant: 16),
            colonna.leadingAnchor.constraint(equalTo: scorrevole.leadingAnchor, constant: 24),
            colonna.trailingAnchor.constraint(equalTo: scorrevole.trailingAnchor, constant: -24),
            colonna.bottomAnchor.constraint(equalTo: scorrevole.bottomAnchor, constant: -16),
            colonna.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -48),
        ])

        let titolo = intestazione(
            testi.frase("riordino.titolo", soggetto: testi.soggetto(.gruppo, gruppo.nome)).testo,
            .title1, .header)
        self.titolo = titolo
        colonna.addArrangedSubview(titolo)
        colonna.addArrangedSubview(intestazione(testi.frase("riordino.scegli").testo, .headline, .staticText))

        for (indice, reparto) in reparti.enumerated() {
            // L'intestazione del reparto: gli atomi e l'archetipo, col miglioramento se lo porta.
            let nome = intestazione(TraduttoreEventiRegno(testi: testi).reparto(reparto.reparto), .headline, .header)
            intestazioniReparto.append(nome)
            colonna.addArrangedSubview(nome)
            // Una riga per ciascuna taglia fra cui si sceglie, dalla più grande: attivarla ne cambia il numero.
            for taglia in reparto.taglieDaScegliere {
                let pulsante = pulsanteRiga(etichettaTaglia(indice, taglia))
                pulsante.accessibilityHint = testi.frase("riordino.suggerimento_taglia").testo
                pulsante.addAction(UIAction { [weak self] _ in self?.cambia(indice, taglia) }, for: .touchUpInside)
                pulsantiTaglia.append((indice, taglia, pulsante))
                righeTaglia.append(pulsante)
                colonna.addArrangedSubview(pulsante)
            }
            // La riga di stato: ciò che si raggruppa da sé nella taglia minima, e ciò che resta fuori.
            let stato = intestazione(etichettaDiStato(indice), .body, .staticText)
            etichetteDiStato.append((indice, stato))
            righeDiStato.append(stato)
            colonna.addArrangedSubview(stato)
        }

        let conferma = pulsanteRiga(testi.frase("riordino.conferma").testo)
        conferma.accessibilityHint = testi.frase("riordino.suggerimento_conferma").testo
        conferma.addAction(UIAction { [weak self] _ in self?.conferma() }, for: .touchUpInside)
        rigaConferma = conferma
        colonna.addArrangedSubview(conferma)

        let annulla = pulsanteRiga(testi.frase("riordino.annulla").testo)
        annulla.addAction(UIAction { [weak self] _ in self?.esci() }, for: .touchUpInside)
        rigaAnnulla = annulla
        colonna.addArrangedSubview(annulla)
    }

    /// Il fuoco d'apertura sul titolo, alla comparsa e una volta sola (02 §2.9, §5.7).
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !fuocoDiAperturaDato else { return }
        fuocoDiAperturaDato = true
        Fuoco.sposta(a: titolo, perche: .schermataAperta)
    }

    // MARK: - Azioni

    /// Uno sciame in più della taglia; quando un altro non ci sta, si riparte da nessuno. Il fuoco resta
    /// sulla riga, che dice il numero nuovo; la riga di stato del reparto si aggiorna e si annuncia, perché
    /// chi ascolta sappia che cosa la scelta ha lasciato al raggruppamento automatico e ai resti.
    private func cambia(_ indice: Int, _ taglia: Int) {
        let reparto = reparti[indice].reparto
        let adesso = scelte[indice][taglia] ?? 0
        let massimo = vista.massimo(di: taglia, scelte: scelte[indice], per: reparto)
        let nuovo = adesso < massimo ? adesso + 1 : 0
        if nuovo == 0 { scelte[indice].removeValue(forKey: taglia) } else { scelte[indice][taglia] = nuovo }
        for riga in pulsantiTaglia where riga.reparto == indice {
            let etichetta = etichettaTaglia(indice, riga.taglia)
            riga.pulsante.setTitle(etichetta, for: .normal)
            riga.pulsante.accessibilityLabel = etichetta
        }
        let stato = etichettaDiStato(indice)
        for riga in etichetteDiStato where riga.reparto == indice { riga.etichetta.text = stato }
        annuncia?(TestoLocalizzato(testo: stato, lingua: testi.lingua))
    }

    /// Le ripartizioni che le scelte danno, reparto per reparto.
    private var ripartizioni: [[Int]] {
        reparti.enumerated().map { indice, reparto in vista.ripartizione(scelte: scelte[indice], di: reparto.reparto) }
    }

    private func conferma() {
        // Il comando lo forma e lo valida il Motore (00 §3.2). L'unico rifiuto che la schermata può
        // incontrare è il riordino che non cambia alcuno sciame: non spende la giornata, e lo si dichiara.
        guard vista.comandoDiRiordino(per: gruppo.id, ripartizioni: ripartizioni) != nil else {
            annuncia?(testi.frase("riordino.nessun_cambiamento"))
            return
        }
        let scelta = ripartizioni
        dismiss(animated: false) { self.alConferma?(scelta) }
    }

    // MARK: - Etichette

    /// La riga di una taglia: «Sciami da 12 atomi: 2», oppure «…: nessuno».
    private func etichettaTaglia(_ indice: Int, _ taglia: Int) -> String {
        testi.frase("riordino.taglia", taglia, scelte[indice][taglia] ?? 0).testo
    }

    /// La riga di stato di un reparto: quanti sciami della taglia minima si formano da sé con ciò che le
    /// scelte lasciano, e quanti atomi restano fuori. Il reparto che non ha una taglia in cui formare
    /// nemmeno uno sciame lo dice.
    private func etichettaDiStato(_ indice: Int) -> String {
        let reparto = reparti[indice]
        let ripartizione = vista.ripartizione(scelte: scelte[indice], di: reparto.reparto)
        let fuori = reparto.reparto.atomi - ripartizione.reduce(0, +)
        guard let minima = reparto.tagliaMinima, reparto.reparto.atomi >= minima else {
            return testi.frase("riordino.senza_sciami", fuori).testo
        }
        let nellaMinima = ripartizione.filter { $0 == minima }.count
        return testi.frase("riordino.resto", nellaMinima, minima, fuori).testo
    }

    private func intestazione(_ testo: String, _ stile: UIFont.TextStyle,
                              _ tratti: UIAccessibilityTraits) -> UILabel {
        let etichetta = UILabel()
        etichetta.text = testo
        etichetta.font = .preferredFont(forTextStyle: stile)
        etichetta.adjustsFontForContentSizeCategory = true
        etichetta.numberOfLines = 0
        etichetta.accessibilityTraits = tratti
        return etichetta
    }

    private func pulsanteRiga(_ titolo: String) -> UIButton {
        let pulsante = UIButton(type: .system)
        pulsante.setTitle(titolo, for: .normal)
        pulsante.contentHorizontalAlignment = .leading
        pulsante.titleLabel?.numberOfLines = 0
        pulsante.titleLabel?.font = .preferredFont(forTextStyle: .body)
        pulsante.titleLabel?.adjustsFontForContentSizeCategory = true
        pulsante.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        pulsante.accessibilityLabel = titolo
        return pulsante
    }

    private func esci() {
        dismiss(animated: false) { [alCongedo] in alCongedo?() }
    }

    override func accessibilityPerformEscape() -> Bool {
        esci()
        return true
    }
}
