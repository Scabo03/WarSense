import Foundation

/// La coda degli annunci (05 §10.7, §11.6): un annuncio alla volta, nell'ordine di arrivo. Un annuncio
/// INTERROMPENTE — l'esito che il giocatore ha appena chiesto — supera ciò che attende e ciò che si
/// sta dicendo: i fatti superati restano nel registro (00 §6.4).
///
/// È un tipo puro, senza interfaccia: `PuntoSegnali` gli chiede che cosa pronunciare e gli riferisce
/// le conclusioni che il sistema notifica. Sta a parte perché la sua regola si provi senza VoiceOver.
///
/// LA CONCLUSIONE TARDIVA (incarico 30). Un annuncio interrotto da uno interrompente conclude anche
/// lui, più tardi e senza successo, e il sistema lo notifica come ogni altra conclusione. Se quella
/// notifica facesse avanzare la coda, il fatto di fondo successivo partirebbe subito e taglierebbe
/// proprio l'annuncio che ha interrotto. La coda ricorda perciò il testo degli annunci che ha
/// interrotto e ne ignora la conclusione; una conclusione che non riconosce la tratta come quella
/// dell'annuncio in corso, sicché nessun caso la può fermare.
///
/// L'ANNUNCIO CADUTO (incarico 41; RDA-240). VoiceOver scarta l'annuncio che gli arriva nell'istante in cui comincia a
/// leggere l'elemento su cui è appena arrivato il fuoco: lo dichiara concluso dopo tre–sedici centesimi di secondo,
/// senza averne detto nulla. La coda passava al successivo, e la frase andava perduta — «Giornata conclusa» alla
/// chiusura che apre l'estate, sentita mancare in due partite dell'incarico 40. Due regole: chi è caduto si dice di
/// nuovo, e dopo un annuncio che non è arrivato in fondo il successivo aspetta, perché non cada nello stesso istante.
///
/// L'ANNUNCIO DI CUI NON SI SA PIÙ NULLA (incarico 41; RDA-247). Quando la lettura di un elemento taglia un annuncio,
/// VoiceOver a volte ne notifica la conclusione soltanto all'annuncio seguente: che non arrivava mai, perché la coda
/// aspettava quella notifica. Misurato: 54 secondi di silenzio dopo un'informazione di stato lasciata a metà, con la
/// chiusura della giornata ferma in coda. Perciò chi pronuncia dice alla coda quando il fuoco arriva su un elemento, e
/// se l'annuncio in corso è di quelli che quella lettura taglia la coda lo dà per finito da sé dopo un poco; e un
/// annuncio di cui non si è saputo nulla per molto più di quanto dura a dirlo si dà per finito comunque.
///
/// CIÒ CHE NON SERVE PIÙ NON SI DICE (incarico 43; RDA-260). Chi dà gli ordini più in fretta della voce se la trova
/// indietro: la chiusura della giornata arrivava dopo quaranta secondi, dietro tre istruzioni già eseguite — «Scegli la
/// casella di destinazione», nove secondi l'una — o dietro dodici fatti di una battaglia già lasciata. Due regole:
/// un'ISTRUZIONE esce dalla coda quando chi gioca l'ha eseguita o vi ha rinunciato, anche se la voce la sta dicendo; e chi
/// apre o lascia una battaglia si lascia dietro ciò che la coda non ha ancora detto dell'altra schermata. I fatti restano
/// nel registro (00 §6.4).
///
/// CHI INTERROMPE NON SA QUANDO HA FINITO (incarico 43; RDA-265). Di un annuncio consegnato mentre VoiceOver ne dice ancora un
/// altro il sistema non notifica la conclusione: due centesimi di secondo dopo notifica quella dell'interrotto, e poi nulla,
/// finché il fuoco non si muove o un altro annuncio non arriva. La coda aspettava fino all'attesa massima: otto secondi dopo
/// «non adiacente», e l'ordine dato nel frattempo, con la chiusura della giornata, usciva dopo. Perciò la coda impara il RITMO
/// della voce dagli annunci arrivati in fondo, e di chi è uscito sopra un altro stima la fine: se la notifica non arriva, un
/// secondo dopo quella fine va avanti. L'annuncio che segue uno finito davvero, benché non notificato, riceve la sua.
struct CodaAnnunci<Annuncio> {

    /// Gli annunci non ancora pronunciati, dal primo che uscirà.
    private(set) var inAttesa: [(testo: String, annuncio: Annuncio, istruzione: Bool)] = []
    /// Il testo dell'annuncio che si sta pronunciando, se ce n'è uno.
    private(set) var inCorso: String?
    /// L'annuncio in corso, per dirlo di nuovo se cade.
    private var annuncioInCorso: Annuncio?
    /// Vero se l'annuncio in corso è un'istruzione che chi gioca non ha ancora eseguito.
    private var eIstruzione = false
    /// Quante volte l'annuncio in corso è già caduto.
    private var cadute = 0
    /// Vero se l'annuncio in corso è uscito a priorità alta.
    private var protetto = false
    /// Quanto dopo la consegna la lettura di un elemento ha tagliato l'annuncio in corso, se l'ha tagliato.
    private var tagliatoDopo: TimeInterval?
    /// Vero se l'annuncio in corso aspetta ancora di essere consegnato al sistema.
    private(set) var aspettaDiUscire = false
    /// Cambia ogni volta che cambia l'annuncio in corso: chi ha rimandato una consegna controlla che sia ancora
    /// quella, perché nel frattempo un esito può averla superata.
    private(set) var turno = 0
    /// I testi degli annunci interrotti di cui la conclusione non è ancora arrivata.
    private(set) var interrotti: [String] = []

    /// Vero se il sistema può star ancora dicendo un annuncio di cui la coda non aspetta più la conclusione.
    private var parlaAncora = false
    /// Vero se l'annuncio in corso è uscito sopra un altro non concluso: la sua conclusione può non arrivare.
    private(set) var sovrapposto = false
    /// Secondi a carattere degli ultimi annunci arrivati in fondo: la voce la sceglie chi gioca, e la può cambiare.
    private var ritmi: [Double] = []

    /// Il tetto dei testi interrotti ricordati: numero di STRUTTURA e non di gioco (05 §0.4). Una
    /// conclusione che non arrivasse mai non deve far crescere l'elenco per sempre.
    static var tettoDegliInterrotti: Int { 8 }

    // Tempi d'interfaccia e non di gioco (05 §0.4, 00 §4.2): nulla vi scade per chi gioca.
    /// Un annuncio concluso prima di così non è stato detto, qualunque cosa la notifica dichiari: la più corta
    /// delle frasi del gioco, alla voce più rapida, dura di più.
    static var mai: TimeInterval { 0.2 }
    /// Un annuncio che la notifica dà per non riuscito prima di così non l'ha interrotto chi gioca: nessuno sente
    /// l'inizio di una frase e muove il dito in mezzo secondo.
    static var troppoPresto: TimeInterval { 0.5 }
    /// Quanto aspetta chi esce dopo un annuncio che non è arrivato in fondo: l'inizio di una lettura è passato.
    static var respiro: TimeInterval { 0.5 }
    /// Quanti annunci fanno il ritmo, e quanto lungo dev'essere uno per contare: nei più corti pesa l'attacco. Vale il più
    /// lento degli ultimi, perché a stimare troppo poco si taglierebbe chi sta ancora parlando.
    static var annunciDelRitmo: Int { 8 }
    static var lunghezzaDelRitmo: Int { 20 }
    /// Quanto si lascia passare dopo la fine stimata.
    static var margine: TimeInterval { 1 }
    /// Quante volte si dice di nuovo un annuncio caduto.
    static var ripetizioni: Int { 2 }
    /// Quanto si aspetta la notifica di un annuncio che la lettura di un elemento ha tagliato: di solito arriva subito.
    static var notificaDelTaglio: TimeInterval { 1 }
    /// Quanto si aspetta la notifica di un annuncio qualunque prima di darlo per finito: molto più di quanto dura alla
    /// voce più lenta, perché chi l'ha scelta non se lo veda tagliare.
    static func attesaMassima(_ testo: String) -> TimeInterval { 5 + 0.25 * Double(testo.count) }

    /// Accoda un annuncio. Restituisce quello da pronunciare SUBITO, se ce n'è uno: l'annuncio stesso
    /// quando nulla è in corso o quando interrompe, nulla quando deve attendere il proprio turno.
    mutating func accoda(_ annuncio: Annuncio, testo: String, interrompente: Bool, istruzione: Bool = false) -> Annuncio? {
        if interrompente { lasciaIndietro() }
        inAttesa.append((testo: testo, annuncio: annuncio, istruzione: istruzione))
        return prossimo()
    }

    /// Chi gioca ha eseguito l'istruzione, o vi ha rinunciato: se attende non si dice più, e se la voce la sta dicendo
    /// cede il posto a ciò che viene dopo. Restituisce ciò che esce adesso, se qualcosa attendeva.
    mutating func istruzioneCompiuta() -> Annuncio? {
        inAttesa.removeAll(where: \.istruzione)
        guard eIstruzione else { return nil }
        interrompi()
        return prossimo()
    }

    /// Ciò che attende è di una schermata che si è lasciata, o lo supera un esito: resta nel registro, e non si dice più.
    mutating func lasciaIndietro() {
        inAttesa.removeAll()
        interrompi()
    }

    /// L'annuncio in corso cede il posto: la sua conclusione arriverà più tardi, e non conterà.
    private mutating func interrompi() {
        if let interrotto = inCorso, !aspettaDiUscire { nonSiAspettaPiu(interrotto) }
        libera()
    }

    /// Di quell'annuncio la coda non aspetta più la conclusione: se arriva non conta, e finché non arriva può darsi che la
    /// voce lo stia ancora dicendo.
    private mutating func nonSiAspettaPiu(_ testo: String) {
        interrotti.append(testo)
        if interrotti.count > Self.tettoDegliInterrotti { interrotti.removeFirst(interrotti.count - Self.tettoDegliInterrotti) }
        parlaAncora = true
    }

    /// Quanto si aspetta la conclusione dell'annuncio appena consegnato prima di darlo per finito: la fine stimata, se è
    /// uscito sopra un altro e il ritmo si conosce; altrimenti molto più di quanto può durare.
    func attesaDellaFine() -> TimeInterval {
        let testo = inCorso ?? ""
        guard sovrapposto, let ritmo = ritmi.max() else { return Self.attesaMassima(testo) }
        return min(Self.attesaMassima(testo), Self.margine + ritmo * Double(testo.count))
    }

    /// Ciò che esce dalla coda quando un annuncio si conclude, e quanto aspettare prima di consegnarlo.
    struct Uscita {
        let annuncio: Annuncio
        let dopo: TimeInterval
    }

    /// Il sistema notifica che un annuncio è concluso, sapendo quanto è durato e se la notifica lo dà per
    /// riuscito. Chi è caduto esce di nuovo; chi segue un annuncio non arrivato in fondo aspetta un respiro.
    mutating func concluso(testo: String?, durata: TimeInterval, riuscito: Bool) -> Uscita? {
        let caduto = durata < Self.mai || (!riuscito && durata < Self.troppoPresto)
        // Lo stesso testo chiesto due volte di fila — lo stato, col gesto ripetuto —: la conclusione che arriva appena
        // il secondo è uscito è quella del primo, che il secondo ha interrotto.
        if caduto, let testo, let indice = interrotti.firstIndex(of: testo) {
            interrotti.remove(at: indice)
            return nil
        }
        if caduto, inCorso != nil, cadute < Self.ripetizioni, let annuncio = annuncioInCorso {
            cadute += 1
            turno += 1
            aspettaDiUscire = true
            return Uscita(annuncio: annuncio, dopo: Self.respiro)
        }
        if riuscito, !caduto, !sovrapposto, !aspettaDiUscire, testo == inCorso, let testo, testo.count >= Self.lunghezzaDelRitmo {
            ritmi.append(durata / Double(testo.count))
            if ritmi.count > Self.annunciDelRitmo { ritmi.removeFirst() }
        }
        guard let annuncio = concluso(testo: testo) else { return nil }
        let respiro = riuscito && !caduto ? 0 : Self.respiro
        aspettaDiUscire = respiro > 0
        return Uscita(annuncio: annuncio, dopo: respiro)
    }

    /// L'annuncio in corso è stato consegnato al sistema. `protetto` se la lettura di ciò che compare da sé non lo
    /// taglia: è la priorità alta (`FinestraDelFuoco`).
    mutating func consegnato(protetto: Bool = false) {
        aspettaDiUscire = false
        sovrapposto = parlaAncora
        parlaAncora = false
        self.protetto = protetto
        tagliatoDopo = nil
    }

    /// Il fuoco è arrivato su un elemento, `dopo` tanto dalla consegna dell'annuncio in corso. Vero se la sua lettura lo
    /// taglia, e bisogna controllare fra poco che la notifica sia arrivata: un annuncio protetto lo taglia soltanto chi
    /// gioca, quando il fuoco lo sposta lui.
    mutating func fuocoArrivato(dopo: TimeInterval, chiestoDalGioco: Bool) -> Bool {
        guard inCorso != nil, !aspettaDiUscire, tagliatoDopo == nil, !(protetto && chiestoDalGioco) else { return false }
        tagliatoDopo = dopo
        return true
    }

    /// Dell'annuncio uscito in quel `turno` la conclusione non è arrivata: lo si dà per finito, e si ignora la notifica
    /// se arriva più tardi. Se era stato tagliato appena cominciato non l'ha sentito nessuno, e si dice di nuovo.
    mutating func maiConcluso(turno atteso: Int) -> Uscita? {
        guard turno == atteso, let testo = inCorso, !aspettaDiUscire else { return nil }
        nonSiAspettaPiu(testo)
        if let tagliatoDopo, tagliatoDopo < Self.troppoPresto, cadute < Self.ripetizioni, let annuncio = annuncioInCorso {
            cadute += 1
            turno += 1
            self.tagliatoDopo = nil
            return Uscita(annuncio: annuncio, dopo: 0)
        }
        libera()
        return prossimo().map { Uscita(annuncio: $0, dopo: 0) }
    }

    /// Il sistema notifica che un annuncio è concluso; `testo` è quello che la notifica dichiara, se
    /// lo dichiara. Restituisce il prossimo annuncio da pronunciare, se ce n'è uno.
    mutating func concluso(testo: String?) -> Annuncio? {
        if let testo, testo != inCorso, let indice = interrotti.firstIndex(of: testo) {
            // L'ultimo interrotto ha finito da sé, e nessuno gli è succeduto: il prossimo non interrompe nessuno.
            if inCorso == nil, indice == interrotti.count - 1 { parlaAncora = false }
            interrotti.remove(at: indice)
            return nil
        }
        parlaAncora = false
        libera()
        return prossimo()
    }

    /// Dimentica tutto: ciò che attende, ciò che è in corso e ciò che è stato interrotto (incarico 32).
    /// Serve quando il lettore di schermo si accende: degli annunci consegnati a lettore spento il
    /// sistema non notifica la conclusione, e la coda li attenderebbe per sempre.
    mutating func svuota() {
        inAttesa.removeAll()
        libera()
        interrotti.removeAll()
        parlaAncora = false
        ritmi.removeAll()
    }

    private mutating func libera() {
        inCorso = nil
        annuncioInCorso = nil
        eIstruzione = false
        cadute = 0
        tagliatoDopo = nil
        aspettaDiUscire = false
        sovrapposto = false
        turno += 1
    }

    private mutating func prossimo() -> Annuncio? {
        guard inCorso == nil, !inAttesa.isEmpty else { return nil }
        let primo = inAttesa.removeFirst()
        inCorso = primo.testo
        annuncioInCorso = primo.annuncio
        eIstruzione = primo.istruzione
        cadute = 0
        turno += 1
        return primo.annuncio
    }
}

/// Se uno spostamento del fuoco è IN ARRIVO (incarico 32, RDA-183). Il gioco lo chiede — spostando il
/// fuoco, o consegnando un fatto a cui segue un'altra schermata —, e VoiceOver lo applica più tardi:
/// 0,77–0,80 secondi dopo la richiesta, misurati sui simulatori dell'iPhone e dell'iPad. Un annuncio
/// che esce in quell'intervallo a priorità predefinita è tagliato dalla lettura dell'elemento su cui il
/// fuoco arriva; il punto dei segnali lo fa uscire perciò a priorità alta.
///
/// La finestra è più larga del tempo misurato, perché un apparecchio può essere più lento, e non si
/// chiude all'arrivo del fuoco, perché il sistema può spostarlo più d'una volta per la stessa azione
/// (un pannello che si congeda, poi la schermata che il gioco mostra). Essere larga non costa nulla a
/// chi ascolta: la priorità alta cambia soltanto che cosa può interrompere l'annuncio — non la lettura
/// di ciò che compare da sé, sempre il gesto di chi gioca.
struct FinestraDelFuoco {
    /// L'istante dell'ultima richiesta, se ce n'è stata una.
    private(set) var chiestoA: TimeInterval?
    /// Quanto resta aperta: tempo d'interfaccia e non di gioco (05 §0.4, 00 §4.2 — nulla scade per chi
    /// gioca: cambia soltanto la priorità con cui un annuncio esce).
    static let durata: TimeInterval = 2

    mutating func chiesto(a istante: TimeInterval) { chiestoA = istante }

    func eAperta(a istante: TimeInterval) -> Bool {
        guard let chiestoA else { return false }
        return istante >= chiestoA && istante - chiestoA <= Self.durata
    }

    /// La priorità con cui esce un annuncio: alta se la finestra è aperta quando esce (RDA-183), oppure se lo
    /// era quando è stato ACCODATO (incarico 34, RDA-201) — e questo lo dice chi accoda, nell'istante in cui accoda,
    /// perché dopo il gioco può chiedere il fuoco ancora (la conferma di RDA-192) e la finestra ricorda soltanto
    /// l'ultima richiesta. Il secondo caso è un fatto della stessa azione accodato dietro un annuncio lungo che
    /// accompagna il cambio di schermata: quando quello finisce, VoiceOver legge l'elemento su cui il fuoco è
    /// arrivato, e a priorità predefinita quella lettura taglia l'annuncio che esce in quell'istante, prima ancora
    /// che cominci.
    func alta(apertaAllIngresso: Bool, esceA: TimeInterval) -> Bool {
        apertaAllIngresso || eAperta(a: esceA)
    }
}

/// LA CONFERMA DEL FUOCO (incarico 32, RDA-192). Alla comparsa e al congedo di una schermata VoiceOver
/// applica la richiesta del gioco 0,77–0,80 secondi dopo, ma non sempre sull'elemento chiesto: a volte su
/// un altro della stessa schermata, che sceglie da sé. Misurato sui simulatori dell'iPhone, al ritorno in
/// patria dopo una campagna: sette volte su sedici; sull'iPad mai. Perché lo faccia non si è accertato.
///
/// Perciò la richiesta si conferma: se l'elemento della schermata che riceve il fuoco quando VoiceOver la
/// applica non è quello chiesto, la si rinnova, una volta sola. Chi riceve il fuoco prima non conta, perché
/// la richiesta è ancora in viaggio; dopo, chi si muove è chi gioca, e il gioco non gli riporta il fuoco
/// (00 §11.1).
public struct ConfermaDelFuoco {
    /// L'istante della richiesta che nessun elemento della schermata ha ancora confermato o smentito.
    private var chiestoA: TimeInterval?
    /// Quanto resta in viaggio, al meno: meno di quanto VoiceOver impiega ad applicarla. Tempo d'interfaccia
    /// e non di gioco (05 §0.4).
    static let viaggio: TimeInterval = 0.5

    public init() {}

    public mutating func chiesto(a istante: TimeInterval) { chiestoA = istante }

    /// Un elemento della schermata ha ricevuto il fuoco. Vero se la richiesta va rinnovata.
    public mutating func raggiunto(bersaglio: Bool, a istante: TimeInterval) -> Bool {
        guard let inizio = chiestoA, istante - inizio >= Self.viaggio else { return false }
        chiestoA = nil
        return !bersaglio && istante - inizio <= FinestraDelFuoco.durata
    }
}
