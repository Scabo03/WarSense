import UIKit
import Dati
import Motore
import Segnali
import Sessione

/// La mappa di campagna (05 §9.3, §15.5): caselle quadrate, comandi globali,
/// registro. Ordine di lettura dichiarato elemento per elemento (00 §11.5,
/// 02 §2.8); il fuoco non si sposta mai in modo non richiesto (00 §11.1);
/// gli elementi si creano una volta e si aggiornano sul posto (05 §10.1, RDA-03).
///
/// La schermata è costruita sullo stesso modello di quella di battaglia perché il
/// linguaggio di interazione è unico (00 §7): scorrimento orizzontale lungo la
/// riga, direzioni restanti nelle azioni personalizzate (due sole, nord e sud:
/// 02 §2.5), azioni di gioco nel pannello che si apre attivando la casella,
/// tocco magico per l'informazione di stato, gesto di fuga per risalire.
@MainActor
final class SchermataMappaCampagna: UIViewController {

    private let partita: PartitaCampagna
    private var statoCorrente: StatoCampagna?
    private var elementi: [Cella: ElementoCasella] = [:]
    private var ordineCaselle: [Cella] = []
    /// Finita la designazione — con l'ordine, o rinunciando — l'istruzione che l'accompagna non serve più (RDA-260).
    private var designazione: CostruttoreAnnunciCampagna.Designazione = .nessuna {
        didSet { if oldValue != .nessuna, designazione == .nessuna { partita.ambiente.segnali.istruzioneCompiuta() } }
    }
    private var ultimaRigaDelFuoco: Int?
    var alTermine: (() -> Void)?
    /// Chiamato UNA volta quando la campagna si conclude (incarico 30, RDA-164): chi ha aperto la
    /// mappa — la patria — porta l'esito al regno e mostra la dichiarazione di conclusione. Le
    /// campagne di prova non dichiarano un calendario e non si concludono mai.
    var allaConclusione: (() -> Void)?
    private var conclusioneNotificata = false

    /// LO SCARTO DI QUESTO FRONTE DAGLI ALTRI APERTI (01 §5.6.9.1, §5.6.9.3; incarico 38): di quante giornate è
    /// avanti sul più arretrato, quale fronte è rimasto indietro, a quante giornate si blocca e da quante il
    /// gioco avvisa, e se è bloccato adesso. Lo sa chi tiene i fronti, non il fronte.
    struct ScartoDelFronte: Equatable {
        let giornate: Int
        let indietro: String
        let massimo: Int
        let avviso: Int?
        let bloccato: Bool
    }
    /// Chi ha aperto la mappa da un regno con più fronti lo dà: la mappa lo chiede entrando e a ogni giornata chiusa.
    var scartoDelFronte: (() async -> ScartoDelFronte?)?
    /// L'ultimo scarto letto, per l'informazione di stato.
    private var scarto: ScartoDelFronte?
    /// Lo scarto di cui si è già dato l'avviso: lo si dà una volta per ogni giornata in più.
    private var scartoAvvisato: Int?

    /// Legge lo scarto e dichiara ciò che conta: IL BLOCCO, appena si entra e ogni volta che lo si incontra —
    /// la ragione, e quale fronte è rimasto indietro, perché chi non vede lo stato complessivo distingua un
    /// fronte bloccato da uno in cui ha già mosso tutti e da un malfunzionamento (02 §6.5.4.2) —, e L'AVVISO
    /// quando la distanza si avvicina al limite, una volta per giornata.
    private func dichiaraLoScarto(sempre: Bool) async {
        scarto = await scartoDelFronte?()
        guard let scarto else { return }
        if scarto.bloccato {
            if sempre || scartoAvvisato != scarto.giornate {
                partita.ambiente.segnali.annuncia(TestoLocalizzato(
                    testo: testi.frase("campagna.bloccato_all_ingresso", scarto.giornate, scarto.indietro).testo,
                    lingua: testi.lingua))
            }
            scartoAvvisato = scarto.giornate
        } else if let avviso = scarto.avviso, scarto.giornate >= scarto.massimo - avviso, scarto.giornate > 0 {
            if sempre || scartoAvvisato != scarto.giornate {
                partita.ambiente.segnali.annuncia(TestoLocalizzato(
                    testo: testi.frase("campagna.vicino_al_blocco", scarto.giornate, scarto.indietro, scarto.massimo).testo,
                    lingua: testi.lingua))
            }
            scartoAvvisato = scarto.giornate
        }
    }

    /// IL PASSAGGIO DIRETTO A UN ALTRO FRONTE (02 §6.7, §7.3; incarico 39, chiude S36g): che cosa ne è stato.
    enum PassaggioDiFronte: Equatable {
        /// Si passa: chi tiene i fronti congeda questa mappa e apre quella dell'altro.
        case passato
        /// Questo è il solo fronte aperto.
        case fronteUnico
        /// Altri fronti sono aperti, e sono tutti bloccati dal calendario (01 §5.6.9.1).
        case altriBloccati
    }
    /// Chi ha aperto la mappa da un regno lo dà: porta al fronte aperto SUCCESSIVO che non sia bloccato — nell'ordine
    /// in cui i fronti si sono aperti, in giro; il precedente per chi scorre all'indietro —, senza passare dalla
    /// schermata delle campagne. Le campagne di prova, che hanno un fronte solo fuori dal regno, non lo danno, e
    /// la loro mappa non ha il rotore: un insieme che non può esistere non si offre a vuoto (02 §7.3).
    var passaAlFronte: ((_ avanti: Bool) async -> PassaggioDiFronte)?
    /// Vero mentre un passaggio è in corso: il rotore girato due volte di fila non ne avvia due.
    private var passaggioInCorso = false

    /// Avvia il passaggio al fronte successivo, e dichiara perché non avviene quando non avviene: senza, chi gira
    /// il rotore non distinguerebbe un fronte unico da un guasto. Il rifiuto interrompe, come ogni esito chiesto.
    private func passaAUnAltroFronte(avanti: Bool) {
        guard let passaAlFronte, !passaggioInCorso else { return }
        passaggioInCorso = true
        Task {
            let esito = await passaAlFronte(avanti)
            passaggioInCorso = false
            let chiave: String
            switch esito {
            case .passato: return
            case .fronteUnico: chiave = "rotore.fronte_unico"
            case .altriBloccati: chiave = "rotore.altri_fronti_bloccati"
            }
            partita.ambiente.segnali.annuncia(TestoLocalizzato(testo: testi.frase(chiave).testo, lingua: testi.lingua),
                                              interrompente: true)
        }
    }

    /// Il blocco, detto a chi tenta un comando sul fronte bloccato: la ragione e il fronte rimasto indietro.
    private func annunciaIlBlocco() async {
        scarto = await scartoDelFronte?()
        let testo = scarto.map { testi.frase("campagna.bloccato_all_ingresso", $0.giornate, $0.indietro).testo }
            ?? testi.termine(MotivoNonValidoCampagna.fronteBloccato.rawValue).testo
        partita.ambiente.segnali.annuncia(TestoLocalizzato(testo: testo, lingua: testi.lingua), interrompente: true)
    }

    private let scorrimento = UIScrollView()
    private let vistaMappa = VistaMappa()
    private let colonnaComandi = UIStackView()
    /// Area scorrevole propria della banda dei comandi: quando lo spazio verticale
    /// manca (orizzontale, caratteri grandi) i comandi scorrono invece di comprimere
    /// la mappa, che conserva un minimo richiesto. Come in battaglia (00 §10.4).
    private let scorrimentoComandi = UIScrollView()
    /// Altezza minima RICHIESTA della mappa: sufficiente a una riga intera di caselle.
    private static let altezzaMinimaMappa: CGFloat = 120
    private let pulsanteRegistro = PulsanteMultiriga(type: .system)
    private let pulsanteChiudiGiornata = PulsanteMultiriga(type: .system)
    private let pulsanteAnnulla = PulsanteMultiriga(type: .system)
    private let pulsanteAzzera = PulsanteMultiriga(type: .system)
    /// Il richiamo dell'esercito in patria (01 §5.18.2): soltanto nella campagna che il regno ha aperta.
    private let pulsanteRichiama = PulsanteMultiriga(type: .system)
    private let pulsanteEsci = PulsanteMultiriga(type: .system)
    private var comandiDellaMappa: [PulsanteMultiriga] {
        [pulsanteRegistro, pulsanteChiudiGiornata, pulsanteAnnulla, pulsanteAzzera]
            + (partita.ritorno == .patria ? [pulsanteRichiama] : []) + [pulsanteEsci]
    }

    init(partita: PartitaCampagna) {
        self.partita = partita
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }

    private var testi: Testi { partita.ambiente.testi }
    private var costruttore: CostruttoreAnnunciCampagna? {
        guard let stato = statoCorrente else { return nil }
        return CostruttoreAnnunciCampagna(testi: testi, motore: partita.motore,
                                          stato: stato, verbosita: Impostazioni.verbosita)
    }

    // MARK: - Impianto

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        montaViste()
        Task { await avvia() }
    }

    private func montaViste() {
        scorrimento.translatesAutoresizingMaskIntoConstraints = false
        scorrimento.maximumZoomScale = 2.5
        scorrimento.minimumZoomScale = 0.5
        scorrimento.delegate = self
        view.addSubview(scorrimento)
        scorrimento.addSubview(vistaMappa)

        colonnaComandi.axis = .vertical
        colonnaComandi.spacing = 6
        colonnaComandi.translatesAutoresizingMaskIntoConstraints = false
        scorrimentoComandi.translatesAutoresizingMaskIntoConstraints = false
        scorrimentoComandi.showsVerticalScrollIndicator = false
        view.addSubview(scorrimentoComandi)
        scorrimentoComandi.addSubview(colonnaComandi)
        for (pulsante, azione) in [(pulsanteRegistro, #selector(apriRegistro)),
                                   (pulsanteChiudiGiornata, #selector(chiudiGiornata)),
                                   (pulsanteAnnulla, #selector(annulla)),
                                   (pulsanteAzzera, #selector(azzera)),
                                   (pulsanteRichiama, #selector(richiama)),
                                   (pulsanteEsci, #selector(esci))] where comandiDellaMappa.contains(pulsante) {
            pulsante.addTarget(self, action: azione, for: .touchUpInside)
            pulsante.titleLabel?.font = .preferredFont(forTextStyle: .body)
            pulsante.titleLabel?.adjustsFontForContentSizeCategory = true
            pulsante.titleLabel?.numberOfLines = 0
            pulsante.titleLabel?.lineBreakMode = .byWordWrapping
            pulsante.titleLabel?.textAlignment = .center
            colonnaComandi.addArrangedSubview(pulsante)
            pulsante.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        }

        // L'altezza della mappa è desiderata al 60% a bassa priorità, ma NON scende
        // mai sotto il minimo richiesto: quando lo spazio manca è la banda dei comandi
        // a scorrere, non la mappa a collassare (principio 1, 00 §10.4).
        let altezzaMappa = scorrimento.heightAnchor.constraint(
            equalTo: view.heightAnchor, multiplier: 0.6)
        altezzaMappa.priority = .defaultLow
        NSLayoutConstraint.activate([
            scorrimento.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scorrimento.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scorrimento.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            altezzaMappa,
            scorrimento.heightAnchor.constraint(greaterThanOrEqualToConstant: Self.altezzaMinimaMappa),
            scorrimentoComandi.topAnchor.constraint(equalTo: scorrimento.bottomAnchor, constant: 8),
            scorrimentoComandi.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scorrimentoComandi.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            scorrimentoComandi.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            colonnaComandi.topAnchor.constraint(equalTo: scorrimentoComandi.contentLayoutGuide.topAnchor),
            colonnaComandi.bottomAnchor.constraint(equalTo: scorrimentoComandi.contentLayoutGuide.bottomAnchor),
            colonnaComandi.leadingAnchor.constraint(equalTo: scorrimentoComandi.contentLayoutGuide.leadingAnchor),
            colonnaComandi.trailingAnchor.constraint(equalTo: scorrimentoComandi.contentLayoutGuide.trailingAnchor),
            colonnaComandi.widthAnchor.constraint(equalTo: scorrimentoComandi.frameLayoutGuide.widthAnchor),
        ])
    }

    private func avvia() async {
        let stato = await partita.stato
        statoCorrente = stato
        vistaMappa.griglia = stato.griglia

        // Gli elementi si creano UNA volta e si aggiornano sul posto (05 §10.1).
        ordineCaselle = stato.griglia.tutteLeCaselle // ovest-est, alto-basso (00 §11.5)
        for casella in ordineCaselle {
            elementi[casella] = ElementoCasella(casella: casella, contenitore: vistaMappa, schermata: self)
        }
        // La mappa prende la misura che la larghezza dello schermo consente (S33m; incarico 37).
        view.layoutIfNeeded()
        disponiLaMappa()
        vistaMappa.accessibilityElements = ordineCaselle.map { elementi[$0]! }
        // Ordine di lettura dichiarato: prima le caselle, poi i comandi globali
        // (02 §2.8), esattamente come in battaglia.
        // I comandi si dichiarano sulla BANDA SCORREVOLE che li contiene (incarico 28): così il
        // contenitore scorrevole sta sul loro percorso d'accessibilità e VoiceOver li porta in vista
        // (osservazione 5 dell'esplorazione dell'incarico 27: a testo massimo «Torna all'inizio»
        // restava sotto il bordo).
        scorrimentoComandi.accessibilityElements = comandiDellaMappa
        view.accessibilityElements = [vistaMappa, scorrimentoComandi]
        montaRotori()
        aggiorna(con: stato)

        primaDaDecidere = await partita.vista.prossimoGruppoInAttesa(dopo: nil)?.posizione
        arriviDellApertura = await partita.arriviDellApertura()
        caricata = true
        apriSeServe()
    }

    /// Vero quando lo stato è caricato e gli elementi delle caselle esistono.
    private var caricata = false
    /// Vero quando la schermata è comparsa.
    private var comparsa = false
    private var apertaAlGiocatore = false
    /// La casella da cui la giornata comincia: quella del primo gruppo che attende una decisione.
    private var primaDaDecidere: Cella?
    /// Gli arrivi dalla patria con cui la campagna si è appena aperta (01 §5.2.1).
    private var arriviDellApertura: [EventoCampagna] = []

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        comparsa = true
        apriSeServe()
    }

    /// Il fuoco d'apertura e gli annunci che lo accompagnano, una volta sola, quando la schermata è
    /// COMPARSA e le sue caselle esistono (incarico 32). Fino alla build 32 partivano alla fine del
    /// caricamento, che aprendo la campagna dal regno si compie prima della comparsa: VoiceOver non
    /// trovava ancora la casella e portava il fuoco sull'ultimo comando della schermata, «Torna in
    /// patria». È la stessa corsa dell'apertura della battaglia sull'iPad (incarico 29).
    ///
    /// All'apertura il fuoco va al primo gruppo che attende una decisione (01 §5.16). Lo si chiede
    /// PRIMA di annunciare (RDA-183): l'apertura e lo stato lo accompagnano, e la lettura della
    /// casella non li taglia.
    private func apriSeServe() {
        guard caricata, comparsa, !apertaAlGiocatore else { return }
        apertaAlGiocatore = true
        Fuoco.sposta(a: primaDaDecidere.flatMap { elementi[$0] }, perche: .schermataAperta)
        guard let costruttore else { return }
        partita.ambiente.segnali.annuncia(
            TestoLocalizzato(testo: costruttore.annuncioApertura(), lingua: testi.lingua))
        partita.ambiente.segnali.annuncia(
            TestoLocalizzato(testo: costruttore.informazioneDiStato(), lingua: testi.lingua))
        partita.segnala(arriviDellApertura)
        // Un fronte bloccato dichiara di esserlo appena vi si entra (01 §5.6.9.3).
        Task { await dichiaraLoScarto(sempre: true) }
    }

    // MARK: - Aggiornamento sul posto (RDA-03)

    private func ricaricaStato() async {
        let stato = await partita.stato
        statoCorrente = stato
        aggiorna(con: stato)
        notificaLaConclusioneSeServe(stato)
    }

    /// Se la campagna si è conclusa lo dice, una volta sola, a chi ha aperto la mappa. Un istante
    /// dopo, perché l'annuncio della conclusione — già in coda ai segnali — non sia scavalcato dal
    /// cambio di schermata dentro la stessa attivazione.
    private func notificaLaConclusioneSeServe(_ stato: StatoCampagna) {
        guard stato.conclusione != nil, !conclusioneNotificata, allaConclusione != nil else { return }
        conclusioneNotificata = true
        DispatchQueue.main.async { [weak self] in self?.allaConclusione?() }
    }

    /// Aggiorna etichette e valori degli elementi ESISTENTI: mai ricreare,
    /// mai toccare il fuoco (00 §11.1, 05 §10.3).
    private func aggiorna(con stato: StatoCampagna) {
        guard let costruttore else { return }
        for (casella, elemento) in elementi {
            elemento.accessibilityLabel = costruttore.etichettaCasella(casella, designazione: designazione)
            elemento.accessibilityCustomActions = azioniDirezione(da: casella)
            let occupata = costruttore.vista.occupante(di: casella) != nil
            elemento.accessibilityTraits = occupata ? [.button] : []
        }
        pulsanteRegistro.setTitle(testi.frase("registro.apri").testo, for: .normal)
        pulsanteChiudiGiornata.setTitle(testi.frase("giornata.chiudi").testo, for: .normal)
        pulsanteAnnulla.setTitle(testi.frase("pulsante.annulla").testo, for: .normal)
        pulsanteAzzera.setTitle(testi.frase("pulsante.azzera").testo, for: .normal)
        pulsanteEsci.setTitle(testi.frase(partita.ritorno.chiaveTesto).testo, for: .normal)
        let richiamo = costruttore.etichettaDelRichiamo()
        pulsanteRichiama.setTitle(richiamo, for: .normal)
        pulsanteRichiama.accessibilityLabel = richiamo
        pulsanteRichiama.invalidateIntrinsicContentSize()

        vistaMappa.coloreCasella = { [weak self] casella in
            guard let self, let costruttore = self.costruttore else { return nil }
            if let id = self.designazione.gruppo, self.destinazioni(per: id, costruttore).contains(casella) {
                return .systemGreen.withAlphaComponent(0.4)
            }
            // Il segno del nemico (incarico 23): una casella con una formazione avversaria
            // AVVISTATA si riempie interamente di ARANCIONE, come quella di un proprio gruppo
            // si riempie di BLU — stessa estensione, cambia il colore. Il colore non distingue
            // le categorie (quello lo fa la FORMA: i segni «×», «×»», «×≈» restano, `segniCasella`):
            // l'arancione dice soltanto «nemico», ridondante con la «×». Precede il blu perché la
            // compresenza è possibile (01 §6.1) e la minaccia va segnalata; la lettera centrale del
            // proprio gruppo e i segni di forma si disegnano comunque sopra il riempimento.
            if costruttore.vista.avversarioAvvistato(su: casella) { return .systemOrange }
            return costruttore.vista.occupante(di: casella) != nil ? .systemBlue : nil
        }
        vistaMappa.testoCasella = { [weak self] casella in
            guard let self, let costruttore = self.costruttore,
                  let gruppo = costruttore.vista.occupante(di: casella) else { return nil }
            return costruttore.inizialeGruppo(gruppo)
        }
        vistaMappa.segnoCasella = { [weak self] casella in
            self?.costruttore?.segniCasella(casella)
        }
        // L'avanzamento visivo di un gruppo in marcia lunga: la posizione fra le nove
        // (01 §5.6.3.4), derivata dai giorni dal Motore, mai calcolata qui (00 §3.2).
        vistaMappa.avanzamentoCasella = { [weak self] casella in
            guard let self, let costruttore = self.costruttore,
                  let gruppo = costruttore.vista.occupante(di: casella), gruppo.inMarcia
            else { return nil }
            return costruttore.vista.avanzamentoVisivo(di: gruppo.id)
        }
        vistaMappa.setNeedsDisplay()
    }

    // MARK: - Attivazione e pannello (00 §7.4, 02 §9.2.1)

    /// Le voci del pannello aperto per ultimo (`PannelloAzioni`): attrezzo delle prove ospitate.
    private var vociPannello: [VocePannello] = []

    /// Apre un pannello delle azioni con quelle voci: il pannello del gioco, uno per tutte le schermate
    /// (incarico 37). Fino alla build 36 era un avviso di sistema, che VoiceOver annunciava «Avviso».
    private func mostraIlPannello(titolo: String, messaggio: String? = nil, voci: [VocePannello]) {
        vociPannello = voci
        present(PannelloAzioni(titolo: titolo, messaggio: messaggio, voci: voci), animated: false)
    }

    /// Le caselle fra cui si sta scegliendo: quelle della marcia, o quelle in cui si arriva oggi forzandola.
    private func destinazioni(per id: IdGruppo, _ costruttore: CostruttoreAnnunciCampagna) -> [Cella] {
        if case .marciaForzata = designazione { return costruttore.vista.destinazioniForzate(per: id) }
        return costruttore.vista.destinazioniValide(per: id)
    }

    func attiva(_ casella: Cella) -> Bool {
        guard let stato = statoCorrente else { return false }
        if let id = designazione.gruppo {
            // L'ordine parte DIRETTAMENTE dalla voce del comando, senza pannello di
            // conferma intermedio (correzione del titolare, RDA-104). La conseguenza
            // dell'inchiodamento è già stata dichiarata sulla voce della casella di
            // destinazione, che chi ascolta ha sentito prima di attivarla: l'etichetta
            // vocale la porta (02 §9.2.1, `CostruttoreAnnunciCampagna.etichettaCasella`).
            let comando: ComandoCampagna?
            if case .marciaForzata = designazione { comando = costruttore?.vista.comandoDiMarciaForzata(per: id, a: casella) }
            else { comando = costruttore?.vista.comandoDiMarcia(per: id, a: casella) }
            let esito = comando.map { partita.motore.valida($0, parte: .giocatore, stato: stato) } ?? .nonValido(.gruppoIgnoto)
            designazione = .nessuna
            aggiorna(con: stato)
            switch esito {
            case .valido:
                if let comando { Task { await eseguiComando(comando) } }
            case .nonValido(let motivo):
                partita.ambiente.segnali.annuncia(TestoLocalizzato(
                    testo: testi.termine(motivo.rawValue).testo, lingua: testi.lingua))
            }
            return true
        }
        guard let gruppo = stato.occupante(di: casella) else { return false }
        apriPannello(per: gruppo)
        return true
    }

    /// Il pannello di conferma della revoca (01 §5.6.3.5): dichiara i giorni che si
    /// perdono e che il gruppo resta senza azione, prima della conferma.
    private func apriPannelloConfermaRevoca(gruppo: Gruppo) {
        guard let costruttore,
              let giorniPersi = costruttore.vista.giorniPersiRevocando(per: gruppo.id) else { return }
        let voci = [
            VocePannello(titolo: testi.frase("pannello.revoca_conferma_azione").testo,
                         stile: .distruttiva) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.revocaMarcia(gruppo: gruppo.id))
                }
            },
            VocePannello(titolo: testi.frase("pannello.marcia_rinuncia_azione").testo,
                         stile: .congedo) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione, poi: nil)
            },
        ]
        mostraIlPannello(titolo: costruttore.titoloPannello(gruppo),
                         messaggio: testi.frase("pannello.revoca_conferma", soggetto: costruttore.soggettoGruppo(gruppo),
                                                giorniPersi).testo,
                         voci: voci)
    }

    private func apriPannello(per gruppo: Gruppo) {
        guard let costruttore else { return }
        var voci: [VocePannello] = []

        // Se la casella ha una battaglia in sospeso, il comando che la apre precede ogni altro
        // (01 §6.2, incarico 24). NON è un comando di campagna — non passa dalla validazione, e il
        // blocco non lo tocca — ma il passaggio all'altra schermata, che il giocatore decide (02
        // §5.6): il fuoco non si sposta se non lo chiede. Le altre azioni, bloccate, non compaiono.
        if let battaglia = statoCorrente?.battagliaInSospeso(su: gruppo.posizione) {
            voci.append(VocePannello(titolo: testi.frase("pannello.apri_battaglia").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.lasciaIlPannello { await self?.apriLaBattaglia(battaglia) }
            })
        }

        // La marcia si offre soltanto se esiste almeno una destinazione: un'azione
        // impossibile in ogni sua forma non compare affatto (02 §9.5).
        if costruttore.vista.esisteDestinazione(per: gruppo.id) {
            voci.append(VocePannello(titolo: testi.frase("pannello.designa_marcia").testo,
                                     stile: .ordinaria) { [weak self] in
                guard let self else { return }
                self.designazione = .marcia(gruppo: gruppo.id)
                if let stato = self.statoCorrente { self.aggiorna(con: stato) }
                self.chiudiPannello(casella: gruppo.posizione, poi: nil,
                                    istruendo: self.testi.frase("pannello.marcia_designazione_avviata"))
            })
        }
        // La MARCIA FORZATA (01 §5.6.4; incarico 41): subito dopo la marcia, e soltanto se c'è una casella a cui il
        // gruppo arriverebbe più tardi e non è troppo stanco per forzare.
        if !costruttore.vista.destinazioniForzate(per: gruppo.id).isEmpty {
            voci.append(VocePannello(titolo: testi.frase("pannello.marcia_forzata").testo,
                                     stile: .ordinaria) { [weak self] in
                guard let self else { return }
                self.designazione = .marciaForzata(gruppo: gruppo.id)
                if let stato = self.statoCorrente { self.aggiorna(con: stato) }
                self.chiudiPannello(casella: gruppo.posizione, poi: nil,
                                    istruendo: self.testi.frase("pannello.marcia_forzata_designazione_avviata"))
            })
        }
        // Il RIPOSO (01 §5.6.4.4): si offre a chi è stanco.
        if partita.motore.valida(.riposo(gruppo: gruppo.id), parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.riposo").testo, stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.riposo(gruppo: gruppo.id))
                }
            })
        }
        // La MANUTENZIONE (01 §5.7.1; incarico 43): si offre a chi ha macchine logore, o guaste dove si possono riparare.
        if partita.motore.valida(.manutenzione(gruppo: gruppo.id), parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.manutenzione").testo, stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.manutenzione(gruppo: gruppo.id))
                }
            })
        }
        // Il presidio è sempre disponibile per un gruppo che non ha ancora agito:
        // stare fermi è un'azione ordinabile e non un'omissione (01 §5.6.0.6).
        if partita.motore.valida(.presidio(gruppo: gruppo.id),
                                 parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.presidio").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.presidio(gruppo: gruppo.id))
                }
            })
        }
        // Il rinforzo della postazione (01 §5.14.1; incarico 42), accanto al presidio: sono i due modi di tenere una casella.
        if partita.motore.valida(.rinforzo(gruppo: gruppo.id), parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.rinforzo").testo, stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.rinforzo(gruppo: gruppo.id))
                }
            })
        }
        // La sosta con raccolta (01 §5.6.5, una delle sedici azioni di giornata di 01 §5.6.8.1)
        // mancava dal pannello: il Motore la accetta sempre per un gruppo che non ha agito
        // (invariante della giocabilità, incarico 25), ma l'interfaccia non la offriva. Un gruppo che
        // DEVE rifornirsi non può marciare né presidiare (01 §5.2.2.4): con la sola voce di chiusura
        // nel pannello restava in attesa per sempre, la giornata non si chiudeva da sé e il gioco si
        // fermava. Trovato dalla prova delle partite intere (formato medio, giorno 18, incarico 27).
        if partita.motore.valida(.sostaConRaccolta(gruppo: gruppo.id),
                                 parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.sosta").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.sostaConRaccolta(gruppo: gruppo.id))
                }
            })
        }
        // La divisione si offre a un gruppo con almeno due reparti, una casella libera
        // adiacente e la giornata non conclusa (01 §5.6.0.2): apre la schermata dei
        // reparti. È l'operazione più complessa della mappa (02 §10.3).
        if costruttore.vista.puoDividere(per: gruppo.id) {
            voci.append(VocePannello(titolo: testi.frase("pannello.dividi").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.lasciaIlPannello { self?.apriSchermataDivisione(per: gruppo) }
            })
        }
        // Il riordino degli assetti (01 §4.8, §5.6.8.1; incarico 33) si offre a un gruppo che può
        // ancora agire e che ha una scelta da fare: apre la schermata di ridistribuzione (02 §10.3.1).
        if costruttore.vista.puoRiordinare(per: gruppo.id) {
            voci.append(VocePannello(titolo: testi.frase("pannello.riordina").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.lasciaIlPannello { self?.apriSchermataRiordino(per: gruppo) }
            })
        }
        // La riunione (non è un'azione, 01 §5.6.0.3): una voce per ciascun gruppo
        // proprio adiacente e non in marcia. Attivarla riunisce e non apre schermate.
        for altro in costruttore.vista.gruppiRiunibili(con: gruppo.id) {
            voci.append(VocePannello(
                titolo: testi.frase("pannello.riunisci", soggetto: costruttore.soggettoGruppo(altro)).testo,
                stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.riunione(gruppo: gruppo.id, con: altro.id))
                }
            })
        }
        // Le azioni dell'incarico 19, ciascuna offerta SOLO se il Motore la valida: la
        // Presentazione non giudica la categoria né il bersaglio, chiede al Motore (00 §3.2).
        // L'ESPLORAZIONE (riservata agli esploratori, 01 §5.4): risolve subito, sulla casella.
        if partita.motore.valida(.esplorazione(gruppo: gruppo.id),
                                 parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.esplora").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.esplorazione(gruppo: gruppo.id))
                }
            })
        }
        // Il SABOTAGGIO (gruppi armati o esploratori co-locati con una non armata avversaria,
        // 01 §5.10.2): disperde il bersaglio, o — per esploratori sotto soglia — li fa notare.
        if partita.motore.valida(.sabotaggio(gruppo: gruppo.id),
                                 parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.sabota").testo,
                                     stile: .distruttiva) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.sabotaggio(gruppo: gruppo.id))
                }
            })
        }
        // Lo STUDIO APPROFONDITO (esploratori co-locati con una non armata avversaria,
        // 01 §5.10.2): ne porta a confermato composizione, carico e direzione.
        if partita.motore.valida(.studioApprofondito(gruppo: gruppo.id),
                                 parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.studia").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.studioApprofondito(gruppo: gruppo.id))
                }
            })
        }
        // L'IMBOSCATA (gruppi armati, 01 §5.11): colloca il gruppo in agguato nella casella e
        // CONSUMA l'azione della giornata (incarico 21). È un ordine da RIPETERE ogni giornata —
        // non uno stato che dura: si offre a un gruppo in attesa come il presidio, e il mattino
        // dopo il gruppo torna in attesa e va riappostato. Non esiste più una revoca dell'imboscata.
        if partita.motore.valida(.imboscata(gruppo: gruppo.id),
                                 parte: .giocatore, stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase(gruppo.nascostoDal == nil ? "pannello.imboscata"
                                                                                               : "pannello.imboscata_rinnovata").testo,
                                     stile: .ordinaria) { [weak self] in
                self?.chiudiPannello(casella: gruppo.posizione) {
                    await self?.eseguiComando(.imboscata(gruppo: gruppo.id))
                }
            })
        }
        // La revoca si offre soltanto a un gruppo in marcia lunga, e soltanto se il Motore la accetta
        // (00 §3.2): con una battaglia in sospeso è bloccata come ogni altro comando, e fino alla build 29
        // compariva lo stesso, per essere respinta dopo il pannello di conferma (trovato dalla prova
        // dell'osservazione 1 della sessione da tester, incarico 29; 02 §9.5). Congeda il pannello del
        // gruppo e apre quello di conferma, che dichiara i giorni persi.
        if gruppo.inMarcia, partita.motore.valida(.revocaMarcia(gruppo: gruppo.id), parte: .giocatore,
                                                  stato: costruttore.stato).eValido {
            voci.append(VocePannello(titolo: testi.frase("pannello.revoca").testo,
                                     stile: .distruttiva) { [weak self] in
                guard let self else { return }
                if let attuale = self.pannelloAperto {
                    attuale.dismiss(animated: false) { self.apriPannelloConfermaRevoca(gruppo: gruppo) }
                } else {
                    self.apriPannelloConfermaRevoca(gruppo: gruppo)
                }
            })
        }
        voci.append(VocePannello(titolo: testi.frase("pannello.chiudi").testo,
                                 stile: .congedo) { [weak self] in
            self?.chiudiPannello(casella: gruppo.posizione, poi: nil)
        })
        mostraIlPannello(titolo: costruttore.titoloPannello(gruppo),
                         messaggio: motivoDelBlocco(per: gruppo, costruttore: costruttore), voci: voci)
    }

    /// Il messaggio del pannello di un gruppo che non combatte in una battaglia in sospeso, mentre la
    /// campagna vi è bloccata (incarico 29, osservazione 1 della sessione da tester): le sue azioni,
    /// bloccate, non compaiono (02 §9.5), e il pannello dichiara perché con il MEDESIMO motivo di ogni
    /// comando bloccato e il luogo della battaglia, così che il giocatore non debba ricostruirlo per
    /// tentativi (02 §6.5). Il blocco lo decide il Motore (00 §3.2): qui si chiede, non si giudica.
    /// Il pannello del gruppo che sta nella casella contesa non ne ha bisogno: offre «Apri la battaglia».
    private func motivoDelBlocco(per gruppo: Gruppo, costruttore: CostruttoreAnnunciCampagna) -> String? {
        let motivo = partita.motore.valida(.presidio(gruppo: gruppo.id), parte: .giocatore,
                                           stato: costruttore.stato).motivo
        // SUL FRONTE BLOCCATO DAL CALENDARIO (01 §5.6.9.1; incarico 38) nessun ordine è possibile, e il pannello
        // lo dice con la frase del blocco — la ragione, e quale fronte portare avanti —: senza, si apriva con la
        // sola voce di chiusura, e chi ascolta non distingueva il blocco da un guasto (02 §6.5.4.2).
        if motivo == .fronteBloccato {
            return scarto.map { testi.frase("campagna.bloccato_all_ingresso", $0.giornate, $0.indietro).testo }
                ?? testi.termine(MotivoNonValidoCampagna.fronteBloccato.rawValue).testo
        }
        guard motivo == .battagliaInSospeso,
              costruttore.stato.battagliaInSospeso(su: gruppo.posizione) == nil,
              let prima = costruttore.vista.informazioneDiStato.battaglieInSospeso.first else { return nil }
        var messaggio = testi.frase("pannello.bloccato_da_battaglia",
                                    testi.termine(MotivoNonValidoCampagna.battagliaInSospeso.rawValue).testo,
                                    prima.riga, prima.colonna).testo
        for altra in costruttore.vista.informazioneDiStato.battaglieInSospeso.dropFirst() {
            messaggio += testi.frase("campagna.stato_battaglia_in_sospeso", altra.riga, altra.colonna).testo
        }
        return messaggio
    }

    /// Presenta la schermata di divisione del gruppo (01 §5.6.0.2, 02 §10.3). Alla
    /// conferma forma il comando con i reparti scelti — il Motore lo valida, la
    /// Presentazione non lo giudica — e lo esegue.
    private func apriSchermataDivisione(per gruppo: Gruppo) {
        guard let costruttore else { return }
        let schermata = SchermataDivisione(
            gruppo: gruppo,
            destinazioni: costruttore.vista.destinazioniValide(per: gruppo.id),
            testi: testi)
        // Chiusa la schermata il fuoco torna sulla casella del gruppo, da cui la si era aperta (02
        // §5.1; incarico 32), e l'annuncio della divisione lo accompagna. Fino alla build 32 il fuoco
        // lo riportava il sistema, da sé, e la sua lettura tagliava l'annuncio.
        schermata.alConferma = { [weak self] staccati, cella in
            guard let self else { return }
            Fuoco.sposta(a: self.elementi[gruppo.posizione], perche: .schermataChiusa)
            guard let comando = self.costruttore?.vista.comandoDiDivisione(
                    per: gruppo.id, staccando: staccati, a: cella) else { return }
            Task { await self.eseguiComando(comando) }
        }
        schermata.alCongedo = { [weak self] in
            Fuoco.sposta(a: self?.elementi[gruppo.posizione], perche: .schermataChiusa)
        }
        schermata.annuncia = { [weak self] testo in self?.partita.ambiente.segnali.annuncia(testo) }
        schermata.modalPresentationStyle = .fullScreen
        present(schermata, animated: false)
    }

    /// Presenta la schermata di ridistribuzione del gruppo (01 §4.8, §5.6.8.1; 02 §10.3.1; incarico 33).
    /// Alla conferma forma il comando di riordino con le ripartizioni scelte — il Motore lo valida, la
    /// Presentazione non lo giudica — e lo esegue. Il fuoco torna sulla casella del gruppo, come dalla
    /// divisione (02 §5.1).
    private func apriSchermataRiordino(per gruppo: Gruppo) {
        guard let costruttore else { return }
        let schermata = SchermataRiordino(gruppo: gruppo, vista: costruttore.vista, testi: testi)
        schermata.alConferma = { [weak self] ripartizioni in
            guard let self else { return }
            Fuoco.sposta(a: self.elementi[gruppo.posizione], perche: .schermataChiusa)
            guard let comando = self.costruttore?.vista.comandoDiRiordino(
                    per: gruppo.id, ripartizioni: ripartizioni) else { return }
            Task { await self.eseguiComando(comando) }
        }
        schermata.alCongedo = { [weak self] in
            Fuoco.sposta(a: self?.elementi[gruppo.posizione], perche: .schermataChiusa)
        }
        schermata.annuncia = { [weak self] testo in self?.partita.ambiente.segnali.annuncia(testo) }
        schermata.modalPresentationStyle = .fullScreen
        present(schermata, animated: false)
    }

    /// Alla chiusura il fuoco torna alla casella d'origine (05 §10.3). Il pannello si
    /// congeda DA SOLO al tocco di una voce, come faceva l'avviso di sistema: si congeda
    /// qui soltanto un pannello ancora presentato (precisazione P5).
    /// Ciò che il pannello fa dire si annuncia DOPO aver chiesto il fuoco, che l'annuncio accompagna
    /// (incarico 32, RDA-183). Un COMANDO invece si esegue prima di chiederlo, come nella battaglia: se
    /// conclude la campagna il fuoco va alla dichiarazione di conclusione. Che il fuoco si sposterà lo si
    /// dichiara prima del comando, sicché i suoi annunci lo accompagnano a priorità alta.
    private func chiudiPannello(casella: Cella, poi azione: (() async -> Void)?,
                                istruendo testo: TestoLocalizzato? = nil) {
        let ripristina: () -> Void = { [weak self] in
            guard let self else { return }
            guard let azione else {
                Fuoco.sposta(a: self.elementi[casella], perche: .richiesto)
                if let testo { self.partita.ambiente.segnali.istruisci(testo) }
                return
            }
            Fuoco.staPerSpostarsi()
            Task {
                await azione()
                if self.statoCorrente?.conclusione == nil { Fuoco.sposta(a: self.elementi[casella], perche: .richiesto) }
            }
        }
        if let pannello = pannelloAperto {
            pannello.dismiss(animated: false, completion: ripristina)
        } else {
            ripristina()
        }
    }

    /// Dal pannello a UN'ALTRA SCHERMATA (incarico 32). Il fuoco non torna alla casella, che sta per
    /// sparire: VoiceOver applica lo spostamento quando la schermata nuova è già comparsa, e fino alla build
    /// 32 lo portava su un suo elemento a caso — all'apertura di una battaglia su «riga 1, cella 2». Si
    /// attende che il sistema abbia finito di congedare il pannello, e la schermata nuova prende il fuoco
    /// alla propria comparsa.
    private func lasciaIlPannello(aprendo apri: @escaping () async -> Void) {
        Fuoco.staPerSpostarsi()
        let prosegui: () -> Void = {
            Task {
                try? await Task.sleep(nanoseconds: UInt64(Fuoco.attesaDelSistema * 1_000_000_000))
                await apri()
            }
        }
        if let pannello = pannelloAperto {
            pannello.dismiss(animated: false, completion: prosegui)
        } else {
            prosegui()
        }
    }

    // MARK: - Passaggio alla battaglia e ritorno (01 §6, §15, incarico 24)

    /// Apre la battaglia in sospeso e PRESENTA la schermata di battaglia (01 §6.2): il passaggio
    /// avviene ORA, per scelta del giocatore, e non forzato all'innesco. Al termine dello scontro
    /// — congedato il resoconto — si torna a questa mappa e l'esito vi si piega (`concludiLaBattaglia`).
    private func apriLaBattaglia(_ battaglia: BattagliaInSospeso) async {
        do {
            let partitaBattaglia = try await partita.apriBattaglia(battaglia)
            let schermata = SchermataBattaglia(partita: partitaBattaglia)
            schermata.modalPresentationStyle = .fullScreen
            // Ciò che la mappa non ha ancora detto resta nel registro: da qui parla la battaglia (RDA-260).
            partita.ambiente.segnali.lasciaIndietro()
            schermata.alTermine = { [weak self] in
                self?.partita.ambiente.segnali.lasciaIndietro()
                self?.dismiss(animated: false) {
                    Task { await self?.concludiLaBattaglia(battaglia, partitaBattaglia: partitaBattaglia) }
                }
            }
            present(schermata, animated: false)
            Fuoco.azzeraRegistro()
        } catch {
            // Si resta sulla mappa: il fuoco torna sulla casella da cui si era partiti, e l'annuncio segue.
            Fuoco.sposta(a: elementi[battaglia.casella], perche: .richiesto)
            partita.ambiente.segnali.annuncia(TestoLocalizzato(
                testo: testi.frase("campagna.battaglia_non_apribile").testo, lingua: testi.lingua),
                interrompente: true)
        }
    }

    /// Riporta l'esito in campagna a battaglia conclusa (01 §15): legge lo stato finale della
    /// battaglia, lo piega sulla mappa attraverso la Sessione — che lo iscrive nel giornale di
    /// campagna — e aggiorna la schermata. Se la battaglia non è conclusa (uscita anomala) non
    /// piega nulla: la battaglia resta in sospeso e si potrà riaprire.
    private func concludiLaBattaglia(_ battaglia: BattagliaInSospeso,
                                     partitaBattaglia: PartitaCorrente) async {
        // Congedato il resoconto la schermata cambia, e il fuoco andrà sulla mappa: gli annunci del
        // ritorno lo accompagnano (incarico 32, RDA-183).
        Fuoco.staPerSpostarsi()
        let statoBattaglia = await partitaBattaglia.stato
        guard statoBattaglia.esito != nil else { return }
        var esito = await partita.esitoDiRitorno(battaglia, statoBattaglia: statoBattaglia, valori: partitaBattaglia.motore.valori)
        // Se il gruppo del GIOCATORE ripiega (sconfitto sopravvissuto, non nella casella contesa), il
        // giocatore SCEGLIE dove, a battaglia appena conclusa (01 §10.6, incarico 25). Con una sola
        // casella disponibile non c'è scelta da offrire; con nessuna, resta (il caso limite, S25a).
        if esito.sconfitto == .giocatore, let pos = esito.posizioneGiocatore, pos != battaglia.casella {
            let candidati = await partita.caselleDiRipiegamento(perLaCasella: battaglia.casella)
            if candidati.count > 1, let scelta = await scegliRipiegamento(fra: candidati) {
                esito = esito.conPosizioneGiocatore(scelta)
            }
        }
        await riporta(esito, di: battaglia)
    }

    /// Piega sulla mappa l'esito di una battaglia e ne consegna i fatti (01 §15): il fuoco va sulla casella
    /// in cui il proprio gruppo ricompare, o su quella dello scontro se non c'è più, e gli annunci lo
    /// accompagnano — com'è andata, chi lascia il fronte, e la campagna che si conclude, col nesso che lega
    /// l'ultima battaglia alla conclusione quando i due esiti sono opposti (S33k; incarico 37).
    private func riporta(_ esito: EsitoInCampagna, di battaglia: BattagliaInSospeso) async {
        var eventi: [EventoCampagna] = []
        let giornoPrima = statoCorrente?.giorno
        do { eventi = try await partita.concludiBattaglia(battaglia, esito: esito) }
        catch { }
        await ricaricaStato()
        Fuoco.sposta(a: elementi[esito.posizione(di: .giocatore) ?? battaglia.casella], perche: .schermataAperta)
        partita.segnala(eventi)
        await dichiaraLoScartoSeLaGiornataEAvanzata(da: giornoPrima)
    }

    /// Offre le CASELLE DI RIPIEGAMENTO, ciascuna come voce a sé in una frase compatta, e attende la
    /// scelta del giocatore attivando una voce (01 §10.6, 02 §8, incarico 25). Nessuna tabella,
    /// nessun trascinamento. Non c'è congedo: lo sconfitto DEVE ripiegare, e sceglie soltanto dove.
    private func scegliRipiegamento(fra candidati: [Cella]) async -> Cella? {
        await withCheckedContinuation { (cont: CheckedContinuation<Cella?, Never>) in
            ripiegamentoInAttesa = (candidati, cont)
            let voci = candidati.map { cella in
                VocePannello(titolo: testi.frase("ripiegamento.casella", cella.riga, cella.colonna).testo,
                             stile: .ordinaria) { [weak self] in self?.ripiega(in: cella) }
            }
            // Nessuna voce di congedo: lo sconfitto deve ripiegare, e il gesto di fuga qui non esce.
            present(PannelloAzioni(titolo: testi.frase("ripiegamento.titolo").testo, voci: voci), animated: false)
        }
    }

    /// La scelta di ripiegamento in attesa: le caselle offerte e la continuazione che il pannello
    /// riprende. Tenuta qui (incarico 27) perché la voce del pannello e la prova che gioca le partite
    /// intere riprendano la scelta con lo STESSO metodo, `ripiega(in:)`.
    private var ripiegamentoInAttesa: (candidati: [Cella], cont: CheckedContinuation<Cella?, Never>)?

    /// Riprende la scelta di ripiegamento con la casella attivata, una volta sola.
    private func ripiega(in cella: Cella) {
        guard let attesa = ripiegamentoInAttesa else { return }
        ripiegamentoInAttesa = nil
        attesa.cont.resume(returning: cella)
    }

    // MARK: - Comandi

    private func eseguiComando(_ comando: ComandoCampagna) async {
        let giornoPrima = statoCorrente?.giorno
        do {
            let esito = try await partita.esegui(comando)
            if case .nonValido(let motivo) = esito {
                // Il fronte bloccato dice anche quale fronte è rimasto indietro (01 §5.6.9.3).
                if motivo == .fronteBloccato {
                    await annunciaIlBlocco()
                } else {
                    partita.ambiente.segnali.annuncia(
                        TestoLocalizzato(testo: testi.termine(motivo.rawValue).testo, lingua: testi.lingua))
                }
            }
        } catch { }
        await ricaricaStato()
        await dichiaraLoScartoSeLaGiornataEAvanzata(da: giornoPrima)
    }

    /// L'ORDINE CHE CONCLUDE LA GIORNATA LA CHIUDE DA SÉ (01 §5.6.0.6), e una battaglia conclusa può chiuderla:
    /// il fronte va avanti come col comando di chiusura, e se si avvicina al limite, o lo tocca, lo dice in
    /// coda ai fatti della giornata. Fino all'incarico 38 l'avviso e il blocco li dichiarava soltanto il
    /// comando «Chiudi la giornata»: chi chiudeva le giornate dando gli ordini — è il modo ordinario — non
    /// sentiva né l'uno né l'altro, e trovava il fronte fermo (partita con VoiceOver dell'incarico 38).
    private func dichiaraLoScartoSeLaGiornataEAvanzata(da giornoPrima: Int?) async {
        guard let giornoPrima, let ora = statoCorrente?.giorno, ora > giornoPrima else { return }
        await dichiaraLoScarto(sempre: false)
    }

    @objc private func annulla() {
        Task { await operazioneGiornale({ try await self.partita.annulla() },
                                        conferma: "campagna.annullato_conferma",
                                        confermaConRiapertura: "campagna.annullato_giornata_riaperta",
                                        senzaNulla: "campagna.niente_da_annullare") }
    }

    /// Senza alcun ordine da azzerare, l'azzeramento lo dice con la propria frase (incarico 29,
    /// osservazione 6 della sessione da tester, nella forma della campagna): prima diceva «Niente da
    /// annullare», che è la frase dell'altro comando.
    @objc private func azzera() {
        Task { await operazioneGiornale({ try await self.partita.azzera() },
                                        conferma: "campagna.azzerato_conferma",
                                        confermaConRiapertura: "campagna.azzerato_giornata_riaperta",
                                        senzaNulla: "campagna.niente_da_azzerare") }
    }

    /// La CHIUSURA ESPLICITA della giornata (incarico 26, decisione del titolare; incarico 28): sempre
    /// disponibile. Conclude la giornata dei gruppi del giocatore che non hanno agito, con l'ordine di
    /// restare; poi l'avversario muove e la giornata si chiude da sé. Annuncia — con significato di
    /// conferma, e dall'incarico 30 interrompendo — quanti gruppi DEL GIOCATORE il tasto ha fatto restare (fino alla
    /// build 28 contava anche quelli dell'avversario, rivelandone il numero), poi consegna i fatti del
    /// turno avversario e della chiusura per la via di sempre. NON sposta il fuoco (nessun
    /// `Fuoco.sposta`), come annulla e azzera. Con una battaglia in sospeso il tasto è rifiutato col
    /// motivo, come ogni comando bloccato (02 §6.5).
    @objc private func chiudiGiornata() {
        Task {
            do {
                let esito = try await partita.chiudiGiornata()
                await ricaricaStato()
                let propri = esito.diagnostica.giocatore.count
                let testo = propri > 0
                    ? testi.frase("giornata.chiusa_con_diagnostica", propri).testo
                    : testi.frase("giornata.chiusa_conferma").testo
                // INTERROMPENTE (05 §10.7: l'esito chiesto dal giocatore interrompe; incarico 30). Chi
                // chiude molte giornate di seguito non deve restare indietro con la voce: i fatti
                // delle giornate passate non ancora pronunciati li supera questa chiusura, e restano
                // nel registro (00 §6.4). Col tester e VoiceOver, prima, dopo ottanta chiusure la voce
                // era indietro di sedici giornate.
                partita.ambiente.segnali.annuncia(
                    TestoLocalizzato(testo: testo, lingua: testi.lingua), interrompente: true,
                    significato: .conferma)
                partita.segnala(esito.eventi)
                // La giornata chiusa ha portato il fronte più avanti: se si avvicina al limite, o lo tocca, lo dice.
                await dichiaraLoScarto(sempre: false)
            } catch SessioneCampagna.ErroreSessione.fronteBloccato {
                await annunciaIlBlocco()
            } catch SessioneCampagna.ErroreSessione.battagliaInSospeso {
                partita.ambiente.segnali.annuncia(TestoLocalizzato(
                    testo: testi.termine(MotivoNonValidoCampagna.battagliaInSospeso.rawValue).testo,
                    lingua: testi.lingua))
            } catch SessioneCampagna.ErroreSessione.campagnaConclusa {
                annunciaLaCampagnaConclusa()
            } catch {
                await ricaricaStato()
            }
        }
    }

    /// La riapertura della giornata si annuncia con una frase PROPRIA: è un
    /// cambiamento di stato rilevante e diverso da un annullamento ordinario
    /// (00 §11.4). Chi ascolta deve sapere non solo che l'ordine è stato ritirato,
    /// ma che il calendario è tornato indietro.
    private func operazioneGiornale(_ operazione: () async throws -> SessioneCampagna.EsitoAnnullamento,
                                    conferma chiave: String,
                                    confermaConRiapertura chiaveRiapertura: String,
                                    senzaNulla chiaveVuota: String) async {
        do {
            let esito = try await operazione()
            await ricaricaStato()
            let testo = esito.giornataRiaperta
                ? testi.frase(chiaveRiapertura, esito.giorno).testo
                : testi.frase(chiave).testo
            partita.ambiente.segnali.annuncia(
                TestoLocalizzato(testo: testo, lingua: testi.lingua),
                significato: .annullamento)
        } catch SessioneCampagna.ErroreSessione.campagnaConclusa {
            // Oltre la conclusione non si torna: il motivo è quello di ogni comando (RDA-164).
            annunciaLaCampagnaConclusa()
        } catch SessioneCampagna.ErroreSessione.oltreLaGiornataInCorso {
            // Il rifiuto al confine non è silenzioso e ha un motivo PROPRIO, distinto
            // da «niente da annullare»: c'è qualcosa da annullare, ed è fuori portata
            // (00 §9, principio 9; 05 §6.5).
            partita.ambiente.segnali.annuncia(TestoLocalizzato(
                testo: testi.termine(MotivoNonValidoCampagna.oltreLaGiornataInCorso.rawValue).testo,
                lingua: testi.lingua))
        } catch {
            partita.ambiente.segnali.annuncia(TestoLocalizzato(
                testo: testi.frase(chiaveVuota).testo, lingua: testi.lingua))
        }
    }

    /// Il RICHIAMO dell'esercito in patria (01 §5.18.2; incarico 32). Quando non si può dare dichiara il
    /// perché, come fa già la sua etichetta (02 §6.5.5); altrimenti chiede conferma, perché conclude la
    /// campagna e non si annulla.
    @objc private func richiama() {
        guard let costruttore else { return }
        if let impedimento = costruttore.vista.impedimentoDelRichiamo {
            annunciaIlRichiamoImpedito(impedimento)
            return
        }
        let voci = [
            VocePannello(titolo: testi.frase("campagna.richiamo_conferma").testo, stile: .distruttiva) { [weak self] in
                // Il pannello si chiude e la schermata cambierà: l'annuncio della conclusione li
                // accompagna (RDA-183).
                Fuoco.staPerSpostarsi()
                Task { await self?.eseguiIlRichiamo() }
            },
            VocePannello(titolo: testi.frase("pannello.marcia_rinuncia_azione").testo, stile: .congedo) { [weak self] in
                Fuoco.sposta(a: self?.pulsanteRichiama, perche: .richiesto)
            },
        ]
        mostraIlPannello(titolo: testi.frase("campagna.richiamo_titolo").testo,
                         messaggio: testi.frase("campagna.richiamo_conseguenza").testo, voci: voci)
    }

    private func eseguiIlRichiamo() async {
        // Il pannello si sta congedando: la schermata che segue lo aspetta, come quella che si apre dalla
        // scelta del fronte.
        try? await Task.sleep(nanoseconds: UInt64(Fuoco.attesaDelSistema * 1_000_000_000))
        do {
            let eventi = try await partita.richiamaLEsercito()
            partita.segnala(eventi)
            await ricaricaStato()
        } catch SessioneCampagna.ErroreSessione.richiamoImpedito(let impedimento) {
            annunciaIlRichiamoImpedito(impedimento)
        } catch {
            await ricaricaStato()
        }
    }

    private func annunciaIlRichiamoImpedito(_ impedimento: ImpedimentoDelRichiamo) {
        guard let costruttore else { return }
        partita.ambiente.segnali.annuncia(
            testi.frase("campagna.richiamo_impedito", costruttore.motivo(impedimento)))
    }

    @objc private func esci() { alTermine?() }

    /// Il motivo di ogni comando respinto su una campagna conclusa (02 §6.5: il medesimo, perché
    /// il giocatore non debba ricostruirlo per tentativi).
    private func annunciaLaCampagnaConclusa() {
        partita.ambiente.segnali.annuncia(TestoLocalizzato(
            testo: testi.termine(MotivoNonValidoCampagna.campagnaConclusa.rawValue).testo,
            lingua: testi.lingua))
    }

    @objc private func apriRegistro() {
        guard let costruttore else { return }
        let schermata = SchermataRegistro(
            voci: costruttore.vista.registroDalPiuRecente.map {
                SchermataRegistro.Voce(frase: costruttore.voceDiRegistro($0), luogo: $0.luogo) },
            testi: testi)
        schermata.alSalto = { [weak self] casella in
            guard let self, let elemento = self.elementi[casella] else { return }
            Fuoco.sposta(a: elemento, perche: .richiesto)
        }
        schermata.modalPresentationStyle = .fullScreen
        present(schermata, animated: false)
        Fuoco.sposta(a: nil, perche: .schermataAperta)
    }

    // MARK: - La misura della mappa (00 §10.4; S33m, incarico 37)

    /// La larghezza per cui la mappa è disposta: quando cambia — una rotazione, una finestra che si
    /// ridimensiona sull'iPad — la mappa si ridispone.
    private var larghezzaDisposta: CGFloat = 0

    /// Dà alla mappa la geometria che la larghezza disponibile consente (`VistaMappa.Geometria.adatta`):
    /// tutte le colonne nello schermo quando ci stanno con caselle non sotto il bersaglio minimo, altrimenti
    /// la misura piena, che scorre. Gli elementi accessibili restano gli stessi oggetti: se ne aggiorna la
    /// cornice sul posto (05 §10.1). Se la geometria cambia l'ingrandimento torna a quello di partenza: la
    /// misura a cui era riferito non c'è più.
    private func disponiLaMappa() {
        guard let griglia = vistaMappa.griglia else { return }
        let larghezza = scorrimento.bounds.width
        guard larghezza > 0 else { return }
        let geometria = VistaMappa.Geometria.adatta(colonne: griglia.colonne, larghezza: larghezza)
        guard geometria != vistaMappa.geometria || larghezzaDisposta == 0 else {
            larghezzaDisposta = larghezza
            return
        }
        larghezzaDisposta = larghezza
        scorrimento.zoomScale = 1
        vistaMappa.geometria = geometria
        let dimensione = geometria.dimensione(per: griglia)
        vistaMappa.frame = CGRect(origin: .zero, size: dimensione)
        scorrimento.contentSize = dimensione
        for (casella, elemento) in elementi {
            elemento.accessibilityFrameInContainerSpace = geometria.cornice(di: casella)
        }
        vistaMappa.setNeedsDisplay()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if scorrimento.bounds.width != larghezzaDisposta { disponiLaMappa() }
    }

    // MARK: - Fuoco, righe, scorrimento (00 §11.6, §10.4)

    func fuocoArrivato(su casella: Cella) {
        scorrimento.scrollRectToVisible(vistaMappa.cornice(di: casella).insetBy(dx: -40, dy: -40),
                                        animated: false)
        if let ultima = ultimaRigaDelFuoco, ultima != casella.riga {
            // Il cambio di riga si segnala come in battaglia (00 §11.6). Sulla mappa
            // non esistono ancora forze avversarie da annunciare nella riga.
            partita.ambiente.segnali.segnalaCambioRiga(conNemici: false)
        }
        ultimaRigaDelFuoco = casella.riga
    }

    /// Il tocco magico richiama l'informazione di stato senza lasciare la mappa
    /// (02 §6.4, §6.5, §6.7): stesso gesto, stesso significato dei due piani.
    override func accessibilityPerformMagicTap() -> Bool {
        guard let costruttore else { return false }
        var testo = costruttore.informazioneDiStato()
        // Lo scarto dagli altri fronti, in coda (01 §5.6.10.2): il blocco, o di quanto il fronte è avanti.
        if let scarto, scarto.giornate > 0 || scarto.bloccato {
            let chiave = scarto.bloccato ? "campagne.bloccato" : "campagne.avanti_di"
            testo += testi.frase("campagna.stato_seguito", testi.frase(chiave, scarto.giornate, scarto.indietro).testo).testo
        }
        partita.ambiente.segnali.annuncia(TestoLocalizzato(testo: testo, lingua: testi.lingua), interrompente: true)
        return true
    }

    /// Il gesto di fuga annulla la designazione in corso; senza designazione risale
    /// di un livello (02 §6.7).
    override func accessibilityPerformEscape() -> Bool {
        if designazione != .nessuna {
            designazione = .nessuna
            if let stato = statoCorrente { aggiorna(con: stato) }
            partita.ambiente.segnali.annuncia(TestoLocalizzato(
                testo: testi.frase("pannello.designazione_annullata").testo, lingua: testi.lingua))
            return true
        }
        alTermine?()
        return true
    }

    // MARK: - Azioni personalizzate: due sole, nord e sud (02 §2.5)

    private func azioniDirezione(da casella: Cella) -> [UIAccessibilityCustomAction] {
        guard let stato = statoCorrente else { return [] }
        let destinazioni: [(String, Cella)] = [
            ("direzione.nord", Cella(riga: casella.riga - 1, colonna: casella.colonna)),
            ("direzione.sud", Cella(riga: casella.riga + 1, colonna: casella.colonna)),
        ]
        return destinazioni.compactMap { chiave, destinazione in
            guard stato.griglia.contiene(destinazione) else { return nil }
            return UIAccessibilityCustomAction(name: testi.frase(chiave).testo) { [weak self] _ in
                guard let self, let elemento = self.elementi[destinazione] else { return false }
                Fuoco.sposta(a: elemento, perche: .richiesto)
                return true
            }
        }
    }

    // MARK: - Rotori (00 §10.2, 02 §7.3)

    private func montaRotori() {
        func rotore(_ chiave: String, caselle: @escaping () -> [Cella]) -> UIAccessibilityCustomRotor {
            UIAccessibilityCustomRotor(name: testi.frase(chiave).testo) { [weak self] richiesta in
                guard let self else { return nil }
                let insieme = caselle().sorted()
                guard !insieme.isEmpty else { return nil }
                let corrente = (richiesta.currentItem.targetElement as? ElementoCasella)?.casella
                let successiva: Cella?
                if richiesta.searchDirection == .next {
                    successiva = insieme.first { corrente == nil || corrente! < $0 } ?? insieme.first
                } else {
                    successiva = insieme.last { corrente == nil || $0 < corrente! } ?? insieme.last
                }
                guard let destinazione = successiva,
                      let elemento = self.elementi[destinazione] else { return nil }
                return UIAccessibilityCustomRotorItemResult(targetElement: elemento, targetRange: nil)
            }
        }
        // I FRONTI ATTIVI (02 §6.7, §7.3; incarico 39, chiude S36g): il rotore con cui si passa direttamente da un
        // fronte all'altro. Non percorre caselle di questa mappa: ogni suo passo porta al fronte aperto successivo
        // non bloccato, che è un'altra schermata e prende il fuoco alla propria comparsa. Qui non c'è dunque un
        // elemento da restituire: si restituisce quello su cui il fuoco sta, perché VoiceOver non segnali la fine
        // di un elenco mentre il passaggio avviene; e nulla quando si sa già che il fronte è il solo aperto.
        let frontiAttivi = UIAccessibilityCustomRotor(name: testi.frase("rotore.fronti_attivi").testo) { [weak self] richiesta in
            guard let self else { return nil }
            self.passaAUnAltroFronte(avanti: richiesta.searchDirection == .next)
            return self.scarto == nil ? nil : richiesta.currentItem
        }
        // Gli insiemi di 02 §7.3 che questa unità realizza. Gli altri dipendono da
        // regole che non esistono ancora e non si offrono a vuoto.
        view.accessibilityCustomRotors = [
            rotore("rotore.proprie_formazioni") { [weak self] in
                self?.costruttore?.vista.casellePropriFormazioni ?? [] },
            rotore("rotore.gruppi_in_attesa") { [weak self] in
                self?.costruttore?.vista.caselleGruppiInAttesa ?? [] },
            rotore("rotore.gruppi_senza_rifornimento") { [weak self] in
                self?.costruttore?.vista.caselleGruppiSenzaRifornimento ?? [] },
            // Il rotore delle formazioni avversarie NOTE (02 §7.3, incarico 18): il salto
            // diretto a ciò che il giocatore osserva del nemico. Vuoto finché non ne osserva.
            rotore("rotore.formazioni_avversarie_note") { [weak self] in
                self?.costruttore?.vista.caselleFormazioniAvversarieNote ?? [] },
            // Le piazzeforti (02 §7.3; incarico 42): i quartieri generali e le fortezze, ciò che si prende e si difende.
            rotore("rotore.piazzeforti") { [weak self] in
                self?.costruttore?.vista.casellePiazzeforti ?? [] },
            // I due rotori di 02 §7.3 realizzati da questa unità (incarico 19): le caselle da
            // cui è possibile ESPLORARE — i propri esploratori pronti — e le informazioni di
            // ricognizione SCADUTE, cioè le caselle avvistate o presunte, che converrebbe
            // riesplorare. Vuoti finché non esistono esploratori o conoscenza non corrente.
            rotore("rotore.caselle_esplorabili") { [weak self] in
                self?.costruttore?.vista.caselleEsplorabili ?? [] },
            rotore("rotore.ricognizione_scadute") { [weak self] in
                self?.costruttore?.vista.caselleRicognizioneScadute ?? [] },
        ] + (passaAlFronte == nil ? [] : [frontiAttivi])
    }

    // Attrezzi per le prove ospitate (05 §14.4).
    var elementiPerProva: [Cella: ElementoCasella] { elementi }
    var vociPannelloPerProva: [VocePannello] { vociPannello }
    var statoPerProva: StatoCampagna? { statoCorrente }
    var registroFuocoPerProva: [Fuoco.Movimento] { Fuoco.registro }
    /// Le caselle del pannello di ripiegamento aperto, se ce n'è uno.
    var caselleDiRipiegamentoPerProva: [Cella]? { ripiegamentoInAttesa?.candidati }
    /// Sceglie dove ripiegare come il giocatore che attiva una voce del pannello: il pannello si
    /// chiude e la scelta riprende con lo stesso metodo della voce (`ripiega(in:)`).
    func ripiegaPerProva(in cella: Cella) {
        if let pannello = presentedViewController as? PannelloAzioni { pannello.dismiss(animated: false) }
        ripiega(in: cella)
    }
    func eseguiPerProva(_ comando: ComandoCampagna) async { await eseguiComando(comando) }
    /// Riporta sulla mappa l'esito di una battaglia in sospeso per la stessa via del ritorno dalla schermata
    /// di battaglia (`riporta`): serve alla prova che vuole un esito preciso — chi vince, e con quanti atomi
    /// ne esce —, che combattendo non si ottiene a comando.
    func riportaPerProva(_ esito: EsitoInCampagna, di battaglia: BattagliaInSospeso) async {
        Fuoco.staPerSpostarsi()
        await riporta(esito, di: battaglia)
    }
    func apriRegistroPerProva() { apriRegistro() }
    /// Il pulsante «Chiudi la giornata» quale il titolare lo preme (incarico 26).
    func chiudiGiornataPerProva() { chiudiGiornata() }
    func richiamaPerProva() { richiama() }
    /// Il comando d'uscita dalla mappa, com'è premuto dal giocatore.
    func esciPerProva() { esci() }
    /// L'ultimo scarto dagli altri fronti che la mappa ha letto (incarico 38).
    var scartoPerProva: ScartoDelFronte? { scarto }
    /// Vero mentre il passaggio a un altro fronte è in corso (incarico 39).
    var passaggioInCorsoPerProva: Bool { passaggioInCorso }
    var motorePerProva: MotoreCampagna { partita.motore }
    /// Il colore di riempimento che la mappa disegna per una casella, letto dallo STESSO
    /// blocco che il disegno usa (`vistaMappa.coloreCasella`): la prova d'interfaccia verifica
    /// così il segno del nemico — il riempimento arancione — sulla schermata vera, non su una
    /// derivazione parallela (incarico 23).
    func coloreCasellaPerProva(_ casella: Cella) -> UIColor? { vistaMappa.coloreCasella?(casella) }
    /// La mappa come `VistaACaselle`: le prove del tocco diretto girano con
    /// lo stesso corpo sui due piani (02 §2.11, RDA-78).
    var grigliaPerProva: VistaMappa { vistaMappa }
    var partitaPerProva: PartitaCampagna { partita }
    /// Ricarica lo stato dalla Sessione e aggiorna la schermata: la prova d'interfaccia del
    /// passaggio alla battaglia lo usa per verificare il ritorno sulla schermata VERA (incarico 24).
    func ricaricaStatoPerProva() async { await ricaricaStato() }
    func avviaDesignazionePerProva(gruppo: IdGruppo) {
        designazione = .marcia(gruppo: gruppo)
        if let stato = statoCorrente { aggiorna(con: stato) }
    }
}

extension SchermataMappaCampagna: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? { vistaMappa }
}
