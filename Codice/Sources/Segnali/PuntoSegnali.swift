import Foundation
import Dati
import Motore

#if canImport(UIKit)
import UIKit
import CoreHaptics
import AVFoundation

/// Il punto centrale unico dei segnali di piattaforma (00 §5.3, 05 §11): riceve gli
/// eventi in forma astratta, decide i canali e li attiva. Nessun altro modulo
/// nomina vibrazioni, suoni o annunci.
@MainActor
public final class PuntoSegnali {

    public struct Preferenze: Sendable {
        public var verbosita: Verbosita
        public var canali: PreferenzeSegnali
        /// Intensità complessiva dei segnali tattili, su tre passi (02 §14.3).
        public var passoIntensita: Int
        public init(verbosita: Verbosita, canali: PreferenzeSegnali, passoIntensita: Int) {
            self.verbosita = verbosita
            self.canali = canali
            self.passoIntensita = passoIntensita
        }
    }

    private let testi: Testi
    private let definizioni: DefinizioniSegnali
    private let cartellaSuoni: URL
    /// Fornitore delle preferenze locali (05 §10.7): mai parte dello stato di partita.
    private let preferenze: @MainActor () -> Preferenze
    private let decisore: DecisoreCanali
    private var motoreAptico: CHHapticEngine?
    /// Un annuncio in coda, e se quando vi è entrato uno spostamento del fuoco poteva ancora arrivare: la priorità
    /// con cui esce dipende anche da quello (`FinestraDelFuoco.alta`; incarico 34, RDA-201).
    private struct AnnuncioInCoda {
        let testo: NSAttributedString
        let apertaAllIngresso: Bool
    }
    private var coda = CodaAnnunci<AnnuncioInCoda>()

    /// Gli annunci che questo punto ha emesso, dal più vecchio.
    ///
    /// Non è un canale nuovo e non esiste per il collaudo: è il contenuto della coda
    /// che questo punto già tiene, reso interrogabile nel luogo che lo produce. Un
    /// annuncio è oggi l'unica traccia di un comando RIFIUTATO — il giornale
    /// registra i comandi validi (05 §6.1) e un rifiuto non vi lascia nulla — sicché
    /// senza questo elenco non esiste modo, per nessuno, di sapere che cosa il gioco
    /// abbia rifiutato durante una partita. È inoltre la sostanza di cui 00 §6.4 ha
    /// bisogno: ciò che è affidato a un canale effimero deve restare recuperabile.
    public private(set) var annunciPronunciati: [TestoLocalizzato] = []

    /// Il tetto dell'elenco: numero di STRUTTURA e non di gioco (05 §0.4), come il
    /// passo delle istantanee del giornale. Oltre il tetto si perdono i più vecchi.
    public static let tettoDegliAnnunciConservati = 500

    /// Azzera l'elenco. Serve a chi voglia osservare ciò che accade da un istante in
    /// poi senza confonderlo con ciò che era già stato detto.
    public func azzeraAnnunciPronunciati() { annunciPronunciati = [] }

    public init(testi: Testi, definizioni: DefinizioniSegnali, cartellaSuoni: URL,
                preferenze: @escaping @MainActor () -> Preferenze) {
        self.testi = testi
        self.definizioni = definizioni
        self.cartellaSuoni = cartellaSuoni
        self.preferenze = preferenze
        self.decisore = DecisoreCanali(
            apparecchioConAptica: CHHapticEngine.capabilitiesForHardware().supportsHaptics)
        preparaMotoreAptico() // mantenuto pronto, mai acceso e spento a ogni evento (00 §5.6)
        // Quando il lettore di schermo si accende la coda riparte vuota (incarico 32): degli annunci
        // consegnati a lettore spento il sistema non notifica la conclusione, e la coda resterebbe ad
        // attenderla, tenendo indietro tutto ciò che segue.
        NotificationCenter.default.addObserver(
            forName: UIAccessibility.voiceOverStatusDidChangeNotification,
            object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.coda.svuota() }
        }
        NotificationCenter.default.addObserver(
            forName: UIAccessibility.announcementDidFinishNotification,
            object: nil, queue: .main) { [weak self] nota in
            // Il testo dell'annuncio concluso, quando la notifica lo dichiara: serve a riconoscere la
            // conclusione tardiva di un annuncio interrotto (`CodaAnnunci`).
            let valore = nota.userInfo?[UIAccessibility.announcementStringValueUserInfoKey]
            let testo = (valore as? String) ?? (valore as? NSAttributedString)?.string
            let riuscito = (nota.userInfo?[UIAccessibility.announcementWasSuccessfulUserInfoKey] as? NSNumber)?.boolValue ?? true
            MainActor.assumeIsolated { self?.annuncioConcluso(testo, riuscito: riuscito) }
        }
        // Il fuoco arrivato su un elemento: la sua lettura può tagliare l'annuncio in corso senza che il sistema lo
        // notifichi (incarico 41; RDA-247).
        NotificationCenter.default.addObserver(
            forName: UIAccessibility.elementFocusedNotification,
            object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.fuocoArrivato() }
        }
    }

    // MARK: - Il fuoco in arrivo (incarico 32, RDA-183)

    /// Lo spostamento del fuoco che il gioco ha chiesto per ultimo. È del processo e non del singolo
    /// punto: il fuoco di VoiceOver è uno solo.
    private static var finestra = FinestraDelFuoco()

    /// Il gioco sposta il fuoco, oppure sta per mostrare un'altra schermata. Chi lo chiama lo fa PRIMA
    /// di consegnare gli annunci che l'accompagnano: da qui in poi, per il tempo in cui il fuoco può
    /// ancora arrivare, ogni annuncio che esce dalla coda esce a priorità alta, perché la lettura
    /// dell'elemento su cui il fuoco arriva lo segua invece di tagliarlo.
    public static func ilFuocoSiSposta() {
        finestra.chiesto(a: ProcessInfo.processInfo.systemUptime)
    }

    // MARK: - Ingresso

    /// I fatti di un'azione sola, nell'ordine in cui sono accaduti. Se uno di loro porta a un'altra
    /// schermata — la battaglia o la campagna che si conclude — lo si dichiara prima di consegnare il
    /// primo, sicché li accompagnino tutti.
    public func segnala(eventi: [EventoBattaglia], per parte: Parte) {
        if eventi.contains(where: TraduttoreEventi.cambiaSchermata) { Self.ilFuocoSiSposta() }
        for evento in eventi { segnala(evento: evento, per: parte) }
    }

    /// I fatti della campagna: stesso punto, stessa disciplina. Gli annunci li decide il traduttore sui
    /// fatti dell'azione presi INSIEME (incarico 37): è lì che la conclusione nata da una battaglia
    /// dall'esito opposto ne dice il nesso (S33k). La conclusione supera i fatti del fronte ancora da
    /// dire (05 §11.6).
    public func segnala(eventi: [EventoCampagna], per parte: Parte) {
        if eventi.contains(where: TraduttoreEventiCampagna.cambiaSchermata) { Self.ilFuocoSiSposta() }
        let traduttore = TraduttoreEventiCampagna(testi: testi, parte: parte)
        let annunci = traduttore.annunci(per: eventi, verbosita: preferenze().verbosita)
        for (evento, annuncio) in zip(eventi, annunci) {
            if let annuncio { accoda(annuncio.testo, interrompente: annuncio.supera) }
            if let significato = traduttore.significato(per: evento) { emetti(significato: significato) }
        }
    }

    /// I fatti del regno (incarico 30): stessa via degli eventi della battaglia e della campagna, perché
    /// il punto dei segnali resti uno solo (00 §5.3). La fase storica serve al nome della moneta (01
    /// §5.5.1.3). Quando l'azione apre un altro momento dell'anno il suo primo annuncio supera ciò che
    /// attende, e le notizie lo seguono sempre (S33l; incarico 37).
    public func segnala(eventi: [EventoRegno], fase: Fase, forze: ForzeDelRegno) {
        if eventi.contains(where: TraduttoreEventiRegno.cambiaSchermata) { Self.ilFuocoSiSposta() }
        let traduttore = TraduttoreEventiRegno(testi: testi)
        let annunci = traduttore.annunci(per: eventi, fase: fase, forze: forze)
        for (evento, annuncio) in zip(eventi, annunci) {
            if let annuncio { accoda(annuncio.testo, interrompente: annuncio.supera) }
            if let significato = traduttore.significato(per: evento) { emetti(significato: significato) }
        }
    }

    /// Un fatto solo, tradotto e smistato sui canali. Privato: da fuori si consegnano i fatti di
    /// un'azione tutti insieme, o la dichiarazione del cambio di schermata non li precederebbe.
    private func segnala(evento: EventoBattaglia, per parte: Parte) {
        let traduttore = TraduttoreEventi(testi: testi, parte: parte)
        let p = preferenze()
        if let annuncio = traduttore.annuncio(per: evento, verbosita: p.verbosita) {
            accoda(annuncio, interrompente: false)
        }
        guard let significato = traduttore.significato(per: evento) else { return }
        emetti(significato: significato)
    }

    /// I fatti di pura navigazione prodotti dalla Presentazione (00 §11.6, 05 §11.2).
    public func segnalaCambioRiga(conNemici: Bool) {
        emetti(significato: conNemici ? .cambioRigaConNemici : .cambioRiga)
    }

    /// Le conferme locali (annullamento, azzeramento: 05 §6.4) e ogni altro
    /// annuncio della Presentazione passano da qui: un solo punto (00 §5.3).
    public func annuncia(_ testo: TestoLocalizzato, interrompente: Bool = false,
                         significato: SignificatoSegnale? = nil) {
        accoda(testo, interrompente: interrompente)
        if let significato { emetti(significato: significato) }
    }

    /// Un'ISTRUZIONE: dice che cosa fare adesso — scegliere una casella —, e non un fatto. Si dice finché serve: chi la
    /// esegue o vi rinuncia chiama `istruzioneCompiuta` (incarico 43; RDA-260).
    public func istruisci(_ testo: TestoLocalizzato) { accoda(testo, interrompente: false, istruzione: true) }

    /// Chi gioca ha eseguito l'istruzione in corso, o vi ha rinunciato. Va detto PRIMA dell'ordine che ne segue, perché la
    /// sua conferma esca subito.
    public func istruzioneCompiuta() {
        if let daDire = coda.istruzioneCompiuta() { pubblica(daDire) }
    }

    /// Chi gioca apre una battaglia, o la lascia: ciò che la coda non ha ancora detto dell'altra schermata resta nel
    /// registro, e la voce segue chi gioca (incarico 43; RDA-260).
    public func lasciaIndietro() { coda.lasciaIndietro() }

    // MARK: - Canali

    private func emetti(significato: SignificatoSegnale) {
        let p = preferenze()
        let canali = decisore.canali(preferenze: p.canali,
                                     conSegnaleTattile: significato.conSegnaleTattile)
        if canali.contains(.suono) { suona(significato) }
        if canali.contains(.aptica) { vibra(significato, passoIntensita: p.passoIntensita) }
    }

    // MARK: - Coda degli annunci (05 §11.6)

    private func accoda(_ testo: TestoLocalizzato, interrompente: Bool, istruzione: Bool = false) {
        annunciPronunciati.append(testo)
        if annunciPronunciati.count > Self.tettoDegliAnnunciConservati {
            annunciPronunciati.removeFirst(
                annunciPronunciati.count - Self.tettoDegliAnnunciConservati)
        }
        let attribuito = NSAttributedString(string: testo.testo, attributes: [
            .accessibilitySpeechLanguage: testo.lingua, // 00 §14.4
        ])
        let annuncio = AnnuncioInCoda(testo: attribuito,
                                      apertaAllIngresso: Self.finestra.eAperta(a: ProcessInfo.processInfo.systemUptime))
        if let daDire = coda.accoda(annuncio, testo: testo.testo, interrompente: interrompente, istruzione: istruzione) {
            pubblica(daDire)
        }
    }

    /// L'istante in cui l'annuncio in corso è stato consegnato al sistema.
    private var consegnatoA: TimeInterval = 0

    /// Un annuncio si è concluso: esce il prossimo, oppure lo stesso se è caduto senza essere detto (incarico 41;
    /// RDA-240). Chi deve aspettare esce più tardi, se nel frattempo nessun esito lo ha superato.
    private func annuncioConcluso(_ testo: String?, riuscito: Bool) {
        let durata = ProcessInfo.processInfo.systemUptime - consegnatoA
        guard let uscita = coda.concluso(testo: testo, durata: durata, riuscito: riuscito) else { return }
        guard uscita.dopo > 0 else { return pubblica(uscita.annuncio) }
        pubblica(uscita.annuncio, fra: uscita.dopo)
    }

    /// Consegna fra poco l'annuncio in corso, se nel frattempo nessun altro lo ha superato.
    private func pubblica(_ annuncio: AnnuncioInCoda, fra tempo: TimeInterval) {
        let turno = coda.turno
        DispatchQueue.main.asyncAfter(deadline: .now() + tempo) { [weak self] in
            MainActor.assumeIsolated {
                guard let self, self.coda.turno == turno, self.coda.aspettaDiUscire else { return }
                self.pubblica(annuncio)
            }
        }
    }

    /// Ciò che fa tacere l'annuncio che VoiceOver sta dicendo: un testo senza nulla da dire, alla priorità più alta perché
    /// interrompa anche chi è protetto (incarico 43; RDA-265).
    private static let silenzio = NSAttributedString(string: CodaAnnunci<AnnuncioInCoda>.testoDelSilenzio, attributes: [
        .accessibilitySpeechAnnouncementPriority: UIAccessibilityPriority.high,
    ])

    /// Il fuoco di VoiceOver è arrivato su un elemento: se la lettura taglia l'annuncio in corso, fra poco si controlla
    /// che la notifica della conclusione sia arrivata, e se non è arrivata si va avanti.
    private func fuocoArrivato() {
        guard UIAccessibility.isVoiceOverRunning else { return }
        let ora = ProcessInfo.processInfo.systemUptime
        guard coda.fuocoArrivato(dopo: ora - consegnatoA, chiestoDalGioco: Self.finestra.eAperta(a: ora)) else { return }
        controllaChiNonSiConclude(fra: CodaAnnunci<AnnuncioInCoda>.notificaDelTaglio)
    }

    /// Fra tanto tempo, se l'annuncio in corso è ancora questo, lo si dà per finito.
    private func controllaChiNonSiConclude(fra tempo: TimeInterval) {
        let turno = coda.turno
        DispatchQueue.main.asyncAfter(deadline: .now() + tempo) { [weak self] in
            MainActor.assumeIsolated {
                guard let self, let uscita = self.coda.maiConcluso(turno: turno) else { return }
                self.pubblica(uscita.annuncio)
            }
        }
    }

    /// Consegna al sistema l'annuncio che la coda fa uscire. La PRIORITÀ si decide qui, nell'istante in
    /// cui esce (RDA-183): alta se uno spostamento del fuoco può ancora arrivare, o se poteva ancora
    /// arrivare quando l'annuncio è entrato in coda (incarico 34, RDA-201), predefinita altrimenti. A quella predefinita la lettura dell'elemento su cui il fuoco arriva taglia
    /// l'annuncio dopo 0,8 secondi, o prima ancora che cominci; a quella alta VoiceOver lo dice per
    /// intero e legge l'elemento dopo. La priorità alta lo protegge da ciò che il sistema legge da sé,
    /// non da chi gioca: ogni suo gesto di navigazione lo interrompe, come sempre (misurato).
    private func pubblica(_ inCoda: AnnuncioInCoda) {
        // Chi esce mentre la voce dice ancora un altro annuncio non riceverebbe la propria conclusione (RDA-265).
        if coda.daZittire, UIAccessibility.isVoiceOverRunning {
            coda.zittito()
            UIAccessibility.post(notification: .announcement, argument: Self.silenzio)
            return pubblica(inCoda, fra: CodaAnnunci<AnnuncioInCoda>.silenzio)
        }
        let annuncio = inCoda.testo
        consegnatoA = ProcessInfo.processInfo.systemUptime
        let alta = Self.finestra.alta(apertaAllIngresso: inCoda.apertaAllIngresso, esceA: consegnatoA)
        coda.consegnato(protetto: alta)
        // A lettore spento nessuna conclusione arriva, e la coda si svuota quando si accende: niente da controllare.
        if UIAccessibility.isVoiceOverRunning {
            controllaChiNonSiConclude(fra: CodaAnnunci<AnnuncioInCoda>.attesaMassima(annuncio.string))
        }
        guard alta else {
            UIAccessibility.post(notification: .announcement, argument: annuncio)
            return
        }
        let protetto = NSMutableAttributedString(attributedString: annuncio)
        protetto.addAttribute(.accessibilitySpeechAnnouncementPriority, value: UIAccessibilityPriority.high,
                          range: NSRange(location: 0, length: protetto.length))
        UIAccessibility.post(notification: .announcement, argument: protetto)
    }

    // MARK: - Suoni (02 §12)

    /// I lettori dei suoni vivono quanto il PROCESSO, non quanto il punto dei segnali
    /// (incarico 27). Un `AVAudioPlayer` liberato mentre suona riceve ancora un
    /// messaggio che si era mandato da sé, e l'applicazione si arresta: lo ha mostrato
    /// `PassaggioBattagliaInterfacciaTest`, con gli zombie attivi, come
    /// «-[AVAudioPlayer performSelector:withObject:]: message sent to deallocated
    /// instance», sia su iOS 27.0 sia su iOS 26.5. Nel gioco il punto dei segnali nasce
    /// una volta sola e non muore mai, quindi la regola qui sotto non cambia nulla di
    /// ciò che si sente; nelle prove ospitate invece ogni prova crea e libera il proprio
    /// ambiente, a volte mentre un suono sta ancora suonando. La chiave è il percorso
    /// intero del file, sicché due punti dei segnali con cartelle diverse non si
    /// scambiano i suoni.
    private static var lettoriDelProcesso: [URL: AVAudioPlayer] = [:]

    private func suona(_ significato: SignificatoSegnale) {
        guard let nomeFile = definizioni.suoni[significato.rawValue] else { return }
        let url = cartellaSuoni.appendingPathComponent(nomeFile + ".wav")
        if Self.lettoriDelProcesso[url] == nil {
            Self.lettoriDelProcesso[url] = try? AVAudioPlayer(contentsOf: url)
            Self.lettoriDelProcesso[url]?.prepareToPlay()
        }
        Self.lettoriDelProcesso[url]?.currentTime = 0
        Self.lettoriDelProcesso[url]?.play()
    }

    // MARK: - Aptica (00 §5, 02 §11)

    private func preparaMotoreAptico() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        motoreAptico = try? CHHapticEngine()
        motoreAptico?.resetHandler = { [weak self] in
            Task { @MainActor in try? self?.motoreAptico?.start() }
        }
        try? motoreAptico?.start()
    }

    private func vibra(_ significato: SignificatoSegnale, passoIntensita: Int) {
        guard let motore = motoreAptico,
              let pattern = definizioni.pattern[significato.rawValue] else { return }
        // Tre passi d'intensità complessiva (02 §14.3): coefficiente in terzi.
        let coefficiente = Float(max(1, min(3, passoIntensita))) / 3.0
        let eventi = pattern.impulsi.map { impulso in
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity,
                                       value: Float(impulso.intensita.grezzo) / 1000 * coefficiente),
                CHHapticEventParameter(parameterID: .hapticSharpness,
                                       value: Float(impulso.nitidezza.grezzo) / 1000),
            ], relativeTime: TimeInterval(impulso.attesa) / 1000)
        }
        if let patternPronto = try? CHHapticPattern(events: eventi, parameters: []),
           let lettore = try? motore.makePlayer(with: patternPronto) {
            try? lettore.start(atTime: 0)
        }
    }
}
#endif
