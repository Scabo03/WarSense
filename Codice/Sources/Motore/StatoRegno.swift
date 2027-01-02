import Foundation
import Dati

// Lo stato del regno (05 §2.4; incarico 30, RDA-162). Il regno è lo strato sopra il fronte, come il
// fronte è lo strato sopra la battaglia: uno stato che è un valore, interamente Codable, senza alcun
// riferimento a schermate o annunci (00 §3.2), e comandi discreti che lo modificano.
//
// Il regno è IDENTICO nelle due modalità di battaglia (01 §1.2; documento della modalità a campioni,
// 1.3): in questo file non compare nulla che appartenga a una modalità. Le forze militari sono un
// valore opaco (`ForzeDelRegno`), e ciò che una voce militare dà è un gancio d'effetto (`EffettoMilitare`):
// le due cose, e soltanto quelle, cambiano con la modalità, e vivono in `ForzeDelRegno.swift`.
// Un controllo del collaudo lo fa rispettare (`RegnoComuneAlleModalitaTest`).

/// Le riserve del regno: un saldo intero per ciascuna delle cinque risorse (01 §5.5.1). Serve anche
/// a esprimere un costo, un'entrata o una quantità perduta, che hanno la stessa forma.
public struct Riserve: Hashable, Codable, Sendable {
    /// I saldi per nome di risorsa. Le risorse assenti valgono zero.
    private var saldi: [String: Int]

    public init() { saldi = [:] }

    /// Le riserve dichiarate da un file dei valori, per nome di risorsa.
    public init(_ mappa: [String: Int]) {
        saldi = [:]
        for risorsa in Risorsa.allCases { saldi[risorsa.rawValue] = mappa[risorsa.rawValue] ?? 0 }
    }

    public static let vuote = Riserve()

    public subscript(risorsa: Risorsa) -> Int {
        get { saldi[risorsa.rawValue] ?? 0 }
        set { saldi[risorsa.rawValue] = newValue }
    }

    /// Le risorse con quantità diversa da zero, nell'ordine fisso in cui si annunciano (02 §8.7:
    /// ciascuna voce dichiara soltanto le risorse che consuma davvero).
    public var risorseInGioco: [Risorsa] { Risorsa.allCases.filter { self[$0] != 0 } }

    /// Vero se ogni quantità è nulla.
    public var sonoVuote: Bool { risorseInGioco.isEmpty }

    /// Le risorse di cui queste riserve non bastano a pagare il costo, nell'ordine fisso.
    public func mancanti(per costo: Riserve) -> [Risorsa] {
        Risorsa.allCases.filter { self[$0] < costo[$0] }
    }

    public static func + (a: Riserve, b: Riserve) -> Riserve {
        var esito = Riserve()
        for risorsa in Risorsa.allCases { esito[risorsa] = a[risorsa] + b[risorsa] }
        return esito
    }

    public static func - (a: Riserve, b: Riserve) -> Riserve {
        var esito = Riserve()
        for risorsa in Risorsa.allCases { esito[risorsa] = a[risorsa] - b[risorsa] }
        return esito
    }

    public init(from decoder: any Decoder) throws {
        self.init(try decoder.singleValueContainer().decode([String: Int].self))
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        var pieni: [String: Int] = [:]
        for risorsa in Risorsa.allCases { pieni[risorsa.rawValue] = self[risorsa] }
        try c.encode(pieni)
    }
}

/// Il momento dell'anno in cui il regno si trova (01 §5.9): la parte operativa, da primavera ad
/// autunno, in cui si conduce campagna, oppure l'inverno, con la stazione corrente fra le quattro
/// (01 §5.9.1.1, 05 §2.3).
public enum MomentoDellAnno: Hashable, Codable, Sendable {
    case operativo
    case inverno(stazione: Int)

    /// Le stazioni dell'inverno: quattro, numero di struttura e non di gioco (01 §5.9.1.1, 05 §0.4).
    public static let stazioniInvernali = Stagione.stazioniInvernali

    public var eInverno: Bool { if case .inverno = self { return true } else { return false } }
    public var stazione: Int? { if case .inverno(let s) = self { return s } else { return nil } }
}

/// L'ESITO di una campagna, come arriva al regno (incarico 30, RDA-162, RDA-164): un dato
/// autosufficiente, iscritto nel giornale del regno, sicché rigiocare quel giornale riproduce il
/// regno senza rileggere i file della campagna — come l'esito di una battaglia nel giornale del fronte.
public struct EsitoCampagna: Hashable, Codable, Sendable {
    public let fronte: IdentificatoreDati
    public let anno: Int
    public let modo: ConclusioneCampagna.Modo
    /// Chi ha vinto; nessuno se l'inverno ha interrotto la campagna.
    public let vincitore: Parte?
    /// L'ultima giornata giocata.
    public let giornate: Int
    public let battaglieVinte: Int
    public let battagliePerse: Int
    /// Le forze che rientrano in patria.
    public let superstiti: ForzeDelRegno
    /// Le forze AVVERSARIE rimaste sul fronte alla conclusione (incarico 33): tornano al regno
    /// avversario, al presidio di quel fronte, come i superstiti del giocatore tornano al suo regno.
    /// Nulle se la campagna è nata senza un regno avversario (le prove che non ne dichiarano).
    public let superstitiAvversari: ForzeDelRegno?
    /// Ciò che la campagna ha fatto sapere di quel regno (01 §5.9.1.7): rende più precise le notizie
    /// dell'inverno che segue. Nullo, come i superstiti avversari, nell'esito di una campagna senza
    /// regno avversario e nelle righe scritte prima dell'incarico 33, che così si rileggono identiche.
    public let conoscenza: ConoscenzaDelFronte?
    /// Gli uomini dei gruppi del giocatore che hanno lasciato il fronte perché non formavano più uno sciame e
    /// che rientrano coi superstiti (01 §4.10.2; incarico 34): sono già dentro `superstiti`, nella formazione
    /// che li accoglie; qui c'è chi li accoglie, per la dichiarazione di conclusione e il registro della
    /// patria. Nulli se nessuno rientra così, e nelle righe scritte prima, che si rileggono identiche.
    public let rientratiInPatria: [RientroNelleForze]?
    /// Ciò che resta della RISERVA che il governo avversario aveva chiamato su quel fronte (progetto d'insieme
    /// §5.2; incarico 37): torna alla riserva, non al presidio. Nulla nell'esito di una campagna nata prima
    /// della seconda edizione delle regole, e nelle righe scritte prima, che si rileggono identiche; non
    /// nulla — anche se vuota — nell'esito di una campagna della seconda edizione, in cui la riserva e le
    /// reclute d'estate e d'autunno dell'avversario sono partite per il fronte.
    public let riservaAvversaria: ForzeDelRegno?
    /// Vero se il territorio NON AVEVA NULLA IN ARMI a difenderlo e il fronte non è diventato una campagna
    /// (progetto d'insieme §4.4.1; incarico 38): il territorio è preso senza che una giornata sia stata
    /// giocata. Nullo in ogni altro esito, e nelle righe scritte prima, che si rileggono identiche.
    public let senzaDifesa: Bool?

    public init(fronte: IdentificatoreDati, anno: Int, modo: ConclusioneCampagna.Modo, vincitore: Parte?,
                giornate: Int, battaglieVinte: Int, battagliePerse: Int, superstiti: ForzeDelRegno,
                superstitiAvversari: ForzeDelRegno? = nil, conoscenza: ConoscenzaDelFronte? = nil,
                rientratiInPatria: [RientroNelleForze]? = nil, riservaAvversaria: ForzeDelRegno? = nil,
                senzaDifesa: Bool? = nil) {
        self.senzaDifesa = senzaDifesa
        self.riservaAvversaria = riservaAvversaria
        self.superstitiAvversari = superstitiAvversari; self.conoscenza = conoscenza
        self.rientratiInPatria = rientratiInPatria
        self.fronte = fronte; self.anno = anno; self.modo = modo; self.vincitore = vincitore
        self.giornate = giornate; self.battaglieVinte = battaglieVinte
        self.battagliePerse = battagliePerse; self.superstiti = superstiti
    }

    /// Vero se la campagna è stata vinta dal giocatore.
    public var vinta: Bool { vincitore == .giocatore }

    /// Lo stesso esito visto dal regno AVVERSARIO: le battaglie vinte sono quelle che il
    /// giocatore ha perso, il vincitore è scambiato, e i superstiti sono i suoi. È l'esito con cui il
    /// regno avversario calcola la propria entrata, con la regola del giocatore (01 §5.9.1.8).
    public var perLAvversario: EsitoCampagna {
        EsitoCampagna(fronte: fronte, anno: anno, modo: modo, vincitore: vincitore?.avversaria,
                      giornate: giornate, battaglieVinte: battagliePerse, battagliePerse: battaglieVinte,
                      superstiti: superstitiAvversari ?? .vuote)
    }

    /// Vero se l'esito è una vittoria di quella parte che DECIDE IL FRONTE: per presa, per annientamento, o
    /// perché l'altra parte ha richiamato l'esercito, che conta come perdere (01 §5.18.2). È quella che dà il
    /// territorio a chi attaccava (progetto d'insieme §4.4). L'inverno non ha vincitore.
    public func decide(per parte: Parte) -> Bool {
        vincitore == parte && (modo == .presa || modo == .annientamento || modo == .richiamo)
    }
}

/// UN FRONTE DELL'ANNO (progetto d'insieme §4.3, §4.3.1; incarico 38): la guerra di quest'anno su un
/// territorio. Lo apre il giocatore contro un territorio avversario, oppure l'avversario contro un
/// territorio che il giocatore ha preso; è aperto finché il suo esito non arriva in patria.
public struct FronteDellAnno: Hashable, Codable, Sendable {
    public let territorio: IdentificatoreDati
    /// Chi lo ha aperto, cioè chi attacca.
    public let attaccante: Parte
    /// La giornata dell'anno con cui si è aperto: la prima del suo calendario.
    public let giornoDiApertura: Int
    /// L'esito, quando il fronte si è concluso.
    public var esito: EsitoCampagna?

    public init(territorio: IdentificatoreDati, attaccante: Parte, giornoDiApertura: Int, esito: EsitoCampagna? = nil) {
        self.territorio = territorio; self.attaccante = attaccante
        self.giornoDiApertura = giornoDiApertura; self.esito = esito
    }

    public var eAperto: Bool { esito == nil }

    /// L'ultima giornata che il regno sa raggiunta su questo fronte: quella dell'esito, o quella d'apertura
    /// finché è aperto — del resto il regno non sa nulla finché il fronte non si conclude (RDA-162).
    public var giornoNoto: Int { esito?.giornate ?? giornoDiApertura }

    /// Chi ha avuto il territorio da questo fronte, se il fronte lo ha deciso: chi attaccava, se ha vinto.
    /// Un fronte perduto da chi attaccava non cambia nulla, e nemmeno l'inverno (progetto d'insieme §4.4).
    public var territorioPassaA: Parte? {
        guard let esito, !eSullaPatria, esito.decide(per: attaccante) else { return nil }
        return attaccante
    }

    /// Vero se l'avversario vi marcia sulla patria del giocatore (incarico 43; RDA-261), che non è un territorio.
    public var eSullaPatria: Bool { territorio == FronteDellaPatria.identificatore }
    /// Vero se la patria è caduta: l'avversario ha deciso quel fronte.
    public var laPatriaECaduta: Bool { eSullaPatria && esito?.decide(per: .avversario) == true }
}

/// La campagna dell'anno (01 §5.6.9): nella prima tappa il regno ne conduce al più una, su un fronte.
public enum CampagnaDellAnno: Hashable, Codable, Sendable {
    case nonAperta
    case aperta(fronte: IdentificatoreDati)
    case conclusa(EsitoCampagna)

    public var fronteAperto: IdentificatoreDati? {
        if case .aperta(let fronte) = self { return fronte } else { return nil }
    }
    public var esito: EsitoCampagna? {
        if case .conclusa(let esito) = self { return esito } else { return nil }
    }
}

/// Un lavoro ordinato in patria e non ancora pronto (01 §5.9.1.4, 05 §2.4): la voce, ciò che è
/// costato, la stazione in cui è stato ordinato, ciò che darà, la stagione in cui sarà pronto e —
/// per le voci che agiscono su qualcosa che esiste già (01 §4.13) — su che cosa.
public struct LavoroOrdinato: Hashable, Codable, Sendable {
    public let voce: IdentificatoreDati
    public let costo: Riserve
    public let stazione: Int
    public let effetto: EffettoMilitare
    public let pronto: Stagione
    public let bersaglio: BersaglioMilitare?

    public init(voce: IdentificatoreDati, costo: Riserve, stazione: Int, effetto: EffettoMilitare,
                pronto: Stagione, bersaglio: BersaglioMilitare? = nil) {
        self.voce = voce; self.costo = costo; self.stazione = stazione
        self.effetto = effetto; self.pronto = pronto; self.bersaglio = bersaglio
    }
}

/// I fatti che il registro della patria sa annotare (01 §5.17, §5.17.1): soltanto ciò che il
/// giocatore non ha deciso. Insieme chiuso.
public enum FattoDiPatria: Hashable, Codable, Sendable {
    /// La campagna dell'anno si è conclusa, e come.
    case campagnaConclusa(fronte: IdentificatoreDati, modo: ConclusioneCampagna.Modo, vincitore: Parte?)
    /// È cominciato l'inverno.
    case invernoCominciato
    /// Un miglioramento ordinato nell'inverno è compiuto (01 §5.17.1: «il completamento di un'opera
    /// in patria entra nel registro della patria»): chi lo ha ricevuto.
    case miglioramentoDato(ElementoDelleForze)
    /// Un'ACQUISIZIONE è compiuta (01 §2.6; incarico 41): il lavoro dell'inverno è finito, e vale da questa primavera.
    /// `dellAvversario` vero: è il regno avversario ad averla — una capacità nuova si vede, e arriva a chiunque.
    case acquisizioneCompiuta(acquisizione: IdentificatoreDati, dellAvversario: Bool)
    /// Un'OPERA PERMANENTE è compiuta (01 §5.14.2, §5.17.1; incarico 42), e su quale territorio. Quella dell'avversario si
    /// viene a sapere (01 §5.14.3.3): chi attacca deve poterla mettere in conto.
    case operaCompiuta(opera: OperaPermanente, territorio: IdentificatoreDati, dellAvversario: Bool)
    /// È cominciata una FASE STORICA nuova (01 §2.6.3; incarico 42; RDA-257): il regno ha superato il limite di quella in cui era.
    case faseCominciata(fase: Fase)
    /// È cominciata la primavera; `eccedenzaPerduta` dice se il riporto ha tolto qualcosa (01 §5.5.1.4).
    case primaveraCominciata(eccedenzaPerduta: Bool)
    /// Il gioco ha prelevato da sé la quota annua di mantenimento delle forze (01 §4.14.1.1).
    case mantenimentoPrelevato(quota: Riserve)
    /// Il denaro non è bastato al mantenimento, e un elemento delle forze è stato sciolto (01 §4.14.1.1).
    case elementoSciolto(ElementoDelleForze)
    /// Le reclute di un inverno sono entrate nelle forze, e dove (01 §4.12; incarico 31).
    case recluteEntrate(IngressoNelleForze)
    /// Un miglioramento non mantenuto si è perduto (01 §4.14).
    case miglioramentoPerduto(ElementoDelleForze)
    /// È arrivata una NOTIZIA su un regno avversario (01 §5.9.1.7; incarico 33): un fatto che il
    /// giocatore non ha deciso, e che il registro conserva perché lo si possa rileggere.
    case notiziaArrivata(Notizia)
    /// Gli uomini di un gruppo che aveva lasciato il fronte perché non formava più uno sciame sono rientrati
    /// coi superstiti, e dove (01 §4.10.2; decisione del titolare del 5 dicembre 2026; incarico 34).
    case superstitiRientrati(RientroNelleForze)
    /// Un gruppo che non formava più uno sciame è confluito in un altro con l'inverno (incarico 44; RDA-272).
    case unitaAccorpata(RientroNelleForze)
    /// Un territorio è passato al regno con l'inverno, per il fronte vinto nell'anno (progetto d'insieme
    /// §4.4; incarico 38).
    case territorioPreso(territorio: IdentificatoreDati)
    /// Un territorio preso è tornato all'avversario con l'inverno, per il fronte perduto nell'anno.
    case territorioPerduto(territorio: IdentificatoreDati)
    /// L'avversario ha aperto un fronte contro un territorio del regno (progetto d'insieme §5.2).
    case fronteApertoDallAvversario(territorio: IdentificatoreDati)
    /// La capitale del regno avversario è caduta: il regno è vinto, e i suoi territori passano al giocatore.
    case regnoAvversarioVinto
    /// Il regno che ora confina col giocatore, vinto quello prima (incarico 42; RDA-253).
    case regnoConfinante(regno: IdentificatoreDati)
    /// Del regno lontano si è saputo qualcosa di più (incarico 43; RDA-262): il nome, le voci, o la certezza.
    case regnoLontano(regno: IdentificatoreDati, noto: ConoscenzaDelLontano, ambito: AmbitoDiAvanzamento?)
    /// È caduta la capitale dell'ultimo regno: la partita è compiuta (01 §14.6.1; P §4.6; incarico 43). Il regno continua.
    case partitaCompiuta
    /// Un fronte dell'anno si è concluso, e come: è `campagnaConclusa`, che resta la voce del registro per
    /// ogni fronte. Qui, a parte, il fronte che non è diventato una campagna perché nessuno lo difendeva.
    case territorioSenzaDifesa(territorio: IdentificatoreDati)

    /// Un esemplare per ciascun caso, perché il collaudo pretenda una frase per ogni fatto.
    public static let casiDiRiferimento: [FattoDiPatria] = [
        .campagnaConclusa(fronte: "guado", modo: .annientamento, vincitore: .giocatore),
        .campagnaConclusa(fronte: "guado", modo: .annientamento, vincitore: .avversario),
        .campagnaConclusa(fronte: "guado", modo: .inverno, vincitore: nil),
        .campagnaConclusa(fronte: "guado", modo: .presa, vincitore: .giocatore),
        .campagnaConclusa(fronte: "guado", modo: .presa, vincitore: .avversario),
        .campagnaConclusa(fronte: "guado", modo: .richiamo, vincitore: .avversario),
        .campagnaConclusa(fronte: "guado", modo: .richiamo, vincitore: .giocatore),
        .invernoCominciato,
        .miglioramentoDato(Esemplari.migliorato),
        .acquisizioneCompiuta(acquisizione: "stazioni_e_staffette", dellAvversario: false),
        .acquisizioneCompiuta(acquisizione: "stazioni_e_staffette", dellAvversario: true),
        .operaCompiuta(opera: .fortezza, territorio: "guado", dellAvversario: false),
        .operaCompiuta(opera: .fortezza, territorio: "guado", dellAvversario: true),
        .faseCominciata(fase: .antica),
        .primaveraCominciata(eccedenzaPerduta: false),
        .primaveraCominciata(eccedenzaPerduta: true),
        .mantenimentoPrelevato(quota: Riserve(["denaro": 30])),
        .elementoSciolto(Esemplari.sciolto),
        .recluteEntrate(Esemplari.ingresso(.primavera, confluite: false)),
        .recluteEntrate(Esemplari.ingresso(.estate, confluite: false)),
        .recluteEntrate(Esemplari.ingresso(.inverno, confluite: false)),
        .recluteEntrate(Esemplari.ingresso(.primavera, confluite: true)),
        .miglioramentoPerduto(Esemplari.migliorato),
        .notiziaArrivata(Notizia(fronte: "guado", arrivo: 1, punti: 0, livello: 1,
                                 misura: IntervalloDiNotizia(minimo: 24, massimo: 48), unita: nil)),
        .notiziaArrivata(Notizia(fronte: "guado", arrivo: 5, punti: 9, livello: 5,
                                 misura: IntervalloDiNotizia(minimo: 36, massimo: 40),
                                 unita: IntervalloDiNotizia(minimo: 1, massimo: 2))),
        .superstitiRientrati(Esemplari.rientroAccolto),
        .superstitiRientrati(Esemplari.rientroDaSolo),
        .unitaAccorpata(Esemplari.rientroAccolto),
        .territorioPreso(territorio: "guado"),
        .territorioPerduto(territorio: "guado"),
        .fronteApertoDallAvversario(territorio: "guado"),
        .regnoAvversarioVinto,
        .regnoConfinante(regno: "moldar"),
        .regnoLontano(regno: "vereth", noto: .nome, ambito: nil),
        .regnoLontano(regno: "vereth", noto: .voci, ambito: .montatureEMacchine),
        .regnoLontano(regno: "vereth", noto: .certa, ambito: .montatureEMacchine),
        .partitaCompiuta,
        .territorioSenzaDifesa(territorio: "guado"),
    ]
}

/// Una voce del registro della patria: numerata, con l'anno e la stagione cui si riferisce (01 §5.17).
public struct VoceRegistroPatria: Hashable, Codable, Sendable {
    public let numero: Int
    public let anno: Int
    public let stagione: Stagione
    public let fatto: FattoDiPatria

    public init(numero: Int, anno: Int, stagione: Stagione, fatto: FattoDiPatria) {
        self.numero = numero; self.anno = anno; self.stagione = stagione; self.fatto = fatto
    }
}

// MARK: - I regni avversari e le notizie d'inverno (incarico 33)

/// CIÒ CHE UNA CAMPAGNA FA SAPERE del regno avversario del suo fronte (01 §5.9.1.7): la penetrazione
/// del fronte, la conquista, la ricognizione e le torri di osservazione «possedute in quella campagna».
/// Vale per l'inverno che segue la campagna, e si azzera con la primavera.
public struct ConoscenzaDelFronte: Hashable, Codable, Sendable {
    /// Quanto in profondità il giocatore è arrivato, in centesimi della distanza fra i due quartieri
    /// generali: zero se non ha lasciato il proprio, cento se è sul quartier generale avversario.
    public var penetrazione: Int
    /// Il quartier generale avversario preso in quella campagna.
    public var conquista: Bool
    /// Le formazioni di ricognizione del giocatore sul fronte alla conclusione.
    public var ricognizione: Int
    /// Le torri di osservazione possedute su quel fronte. Oggi nessuna si può costruire (tappa 6 del
    /// piano del regno): il campo esiste perché la regola delle notizie le conta (01 §5.14.6).
    public var torri: Int

    public init(penetrazione: Int = 0, conquista: Bool = false, ricognizione: Int = 0, torri: Int = 0) {
        self.penetrazione = penetrazione; self.conquista = conquista
        self.ricognizione = ricognizione; self.torri = torri
    }

    public static let nessuna = ConoscenzaDelFronte()
}

/// Un intervallo dichiarato da una notizia: la grandezza vera, nel momento a cui la notizia si
/// riferisce, sta fra `minimo` e `massimo` compresi. Non è mai un numero solo (01 §5.9.1.7).
public struct IntervalloDiNotizia: Hashable, Codable, Sendable {
    public let minimo: Int
    public let massimo: Int

    public init(minimo: Int, massimo: Int) { self.minimo = minimo; self.massimo = massimo }

    public func contiene(_ valore: Int) -> Bool { minimo <= valore && valore <= massimo }
    public var ampiezza: Int { massimo - minimo }
}

/// UNA NOTIZIA D'INVERNO sul regno avversario, per un fronte (01 §5.9.1.6, §5.9.1.7; decisione del
/// titolare del 4 dicembre 2026). Dichiara cose fisiche, che stanno in un luogo — gli uomini in armi su
/// quel fronte e le loro formazioni, comprese le leve che vi saranno in primavera — e mai l'addestramento. Le dichiara
/// per intervalli, col passo del livello di precisione, e com'erano quando la notizia è partita: ciò
/// che l'avversario ordina dopo non c'è.
public struct Notizia: Hashable, Codable, Sendable {
    public let fronte: IdentificatoreDati
    /// A quale schermata dell'inverno arriva, da uno a quattro; cinque è l'arrivo della primavera.
    public let arrivo: Int
    /// I punti raccolti e il livello di precisione che ne discende, contato da uno.
    public let punti: Int
    public let livello: Int
    /// La MISURA delle forze in armi che il regno avversario ha su quel fronte, comprese le leve
    /// che saranno pronte in primavera: nella modalità a sciami, gli atomi. Il regno comune non
    /// nomina la modalità (01 §1.2).
    public let misura: IntervalloDiNotizia
    /// In quante UNITÀ armate, se il livello lo dichiara: nella modalità a sciami, le formazioni.
    public let unita: IntervalloDiNotizia?

    public init(fronte: IdentificatoreDati, arrivo: Int, punti: Int, livello: Int,
                misura: IntervalloDiNotizia, unita: IntervalloDiNotizia?) {
        self.fronte = fronte; self.arrivo = arrivo; self.punti = punti; self.livello = livello
        self.misura = misura; self.unita = unita
    }

    /// L'arrivo che segue la quarta schermata: le notizie con cui comincia la primavera.
    public static let arrivoDiPrimavera = MomentoDellAnno.stazioniInvernali + 1

    /// Il nome che una notizia porta al posto del fronte quando dice LA RISERVA (progetto d'insieme §5.2;
    /// incarico 37): ciò che il regno avversario tiene in patria in armi, e che accorrerà dove una campagna
    /// si apre. Non è un fronte, e nessun fronte può chiamarsi così.
    public static let riserva: IdentificatoreDati = "riserva"

    /// Vero se la notizia dice la riserva, e non un fronte.
    public var eDellaRiserva: Bool { fronte == Self.riserva }
}

/// IL REGNO AVVERSARIO (01 §5.9.1.8, §14.7; A §5.3; piano del regno, tappa 3; incarico 33): UNO, con
/// una sola cassa e un solo governo — è il secondo dei due governi del piano. È uno stato del regno come
/// quello del giocatore: le stesse cinque risorse, le stesse forze, gli stessi lavori, che il Motore fa
/// avanzare con gli stessi comandi. Le sue forze stanno sui fronti: ogni sua unità presidia un fronte, ed
/// è quel presidio che il giocatore si trova davanti quando vi apre la campagna. Poiché la cassa è una,
/// ciò che rafforza un fronte manca agli altri: è ciò che rende le notizie d'inverno degli indizi (01
/// §5.9.1.8). Il suo registro resta vuoto: nessuno lo legge.
public struct RegnoAvversario: Hashable, Codable, Sendable {
    public var regno: StatoRegno
    /// Su quale fronte sta ciascuna sua unità: il nome dell'unità, il fronte. I nomi sono interni al
    /// suo regno e non si dicono a nessuno (02 §6.4.1).
    public var presidi: [IdentificatoreDati: IdentificatoreDati]
    /// Ciò che la campagna dell'anno ha fatto sapere di lui, fronte per fronte (01 §5.9.1.7).
    public var conoscenza: [IdentificatoreDati: ConoscenzaDelFronte]
    /// IL FRONTE SU CUI LA RISERVA È ADESSO (progetto d'insieme §5.2; incarico 38): il territorio a cui il
    /// governo l'ha chiamata, o che con essa contrattacca, finché quel fronte è aperto. Nullo quando la
    /// riserva è in patria e può accorrere. Facoltativo: uno stato scritto prima si rilegge identico.
    public var riservaSulFronte: IdentificatoreDati?
    /// I nomi delle unità della riserva che sono partite per quel fronte: a fronte concluso sono quelle che
    /// tornano, o che restano a presidiare il territorio ripreso. Nulli quando la riserva è in patria.
    public var riservaPartita: [IdentificatoreDati]?
    /// QUALE REGNO È (incarico 42; RDA-253): l'identificatore fra quelli di `altri_regni`; nullo per il primo, com'era.
    public var identificatore: IdentificatoreDati?
    /// Vero da quando la capitale è caduta (progetto d'insieme §4.2): il regno non ha più governo, forze né
    /// territori. Nullo finché esiste.
    public var vinto: Bool?

    public init(regno: StatoRegno, presidi: [IdentificatoreDati: IdentificatoreDati],
                conoscenza: [IdentificatoreDati: ConoscenzaDelFronte] = [:],
                riservaSulFronte: IdentificatoreDati? = nil, riservaPartita: [IdentificatoreDati]? = nil,
                vinto: Bool? = nil, identificatore: IdentificatoreDati? = nil) {
        self.identificatore = identificatore
        self.regno = regno; self.presidi = presidi; self.conoscenza = conoscenza
        self.riservaSulFronte = riservaSulFronte; self.riservaPartita = riservaPartita; self.vinto = vinto
    }

    /// Vero se il regno è stato vinto.
    public var eVinto: Bool { vinto == true }

    /// I nomi delle unità che presidiano quel fronte.
    public func unita(sul fronte: IdentificatoreDati) -> Set<IdentificatoreDati> {
        Set(presidi.filter { $0.value == fronte }.keys)
    }

    /// Le forze che presidiano quel fronte.
    public func forze(sul fronte: IdentificatoreDati) -> ForzeDelRegno {
        regno.forze.scelte(unita(sul: fronte))
    }

    /// LA RISERVA (progetto d'insieme §5.2; incarico 37): le unità che non presidiano alcun fronte e che il
    /// regno tiene in patria, finché il governo non le chiama dove una campagna si apre.
    public var riserva: ForzeDelRegno {
        regno.forze.scelte(Set(regno.forze.nomiDelleUnitaInPatria.filter { presidi[$0] == nil }))
    }

    /// LA RISERVA CHE PUÒ ACCORRERE ADESSO (progetto d'insieme §5.2; incarico 38): le unità in armi della
    /// riserva che sono in patria — nessuna, finché la riserva è su un fronte.
    public var riservaChePuoAccorrere: ForzeDelRegno {
        guard riservaSulFronte == nil else { return .vuote }
        return riserva.scelte(Set(riserva.nomiDiChiSiPuoChiamare))
    }

    /// Le unità della riserva che sono su quel fronte, com'erano quando sono partite.
    public func riservaPartita(per territorio: IdentificatoreDati) -> ForzeDelRegno {
        guard riservaSulFronte == territorio, let partite = riservaPartita else { return .vuote }
        return regno.forze.scelte(Set(partite))
    }

    /// Ciò che la campagna dell'anno ha fatto sapere su quel fronte.
    public func conoscenza(del fronte: IdentificatoreDati) -> ConoscenzaDelFronte {
        conoscenza[fronte] ?? .nessuna
    }
}

/// UN ORDINE DEL GOVERNO AVVERSARIO (A §5.3): il comando ordinario `ordina`, dato dal governo al
/// proprio regno. La Sessione lo iscrive nel giornale, sicché rigiocare un regno riproduce ciò che il
/// governo ha ordinato anche se la sua condotta nel frattempo è cambiata.
public struct OrdineDelGoverno: Hashable, Codable, Sendable {
    public let voce: IdentificatoreDati
    public let bersaglio: BersaglioMilitare?

    public init(voce: IdentificatoreDati, bersaglio: BersaglioMilitare? = nil) {
        self.voce = voce; self.bersaglio = bersaglio
    }

    public var comando: ComandoRegno { .ordina(voce: voce, bersaglio: bersaglio) }
}

/// QUANTO IL GIOCATORE SA DEL REGNO LONTANO (01 §14.6.1, §14.6.5; incarico 43; RDA-262): prima il nome, quando cade il primo
/// regno; poi le voci su ciò in cui è forte, quando il giocatore avanza in quello di mezzo; e la certezza, quando confina.
public enum ConoscenzaDelLontano: String, Codable, Hashable, Sendable, CaseIterable {
    case nome, voci, certa
}

/// Lo stato completo del regno (05 §2.4). Nella prima tappa ne esiste la parte che serve a un anno
/// intero: calendario, riserve, forze, lavori, campagna dell'anno, registro, fase.
public struct StatoRegno: Hashable, Codable, Sendable {
    /// L'anno in corso, da uno.
    public var anno: Int
    public var momento: MomentoDellAnno
    /// La fase storica corrente (01 §2.3): decide il nome della moneta (01 §5.5.1.3).
    public var fase: Fase
    public var riserve: Riserve
    /// L'entrata dell'anno, cioè la base su cui si calcola il riporto (01 §5.5.1.4, RDA-165): vuota
    /// fuori dall'inverno.
    public var entrataDellAnno: Riserve
    public var forze: ForzeDelRegno
    /// I FRONTI DELL'ANNO, nell'ordine in cui si sono aperti (progetto d'insieme §4.3.1; incarico 38): quelli
    /// che il giocatore ha aperto e quelli che l'avversario ha aperto contro un territorio preso. Si vuotano
    /// con la primavera. Fino allo schema 4 il regno teneva una sola `campagna`.
    public var frontiDellAnno: [FronteDellAnno]
    /// I TERRITORI CHE IL REGNO POSSIEDE oltre la patria, nell'ordine in cui li ha avuti (progetto d'insieme
    /// §4.4). Nulli in un regno senza il mondo, e nel regno avversario, che ha ciò che il giocatore non ha.
    public var territoriPresi: [IdentificatoreDati]?
    /// IL LIVELLO DI DIFFICOLTÀ (progetto d'insieme §5.5): l'identificatore fra quelli dei valori. Nullo in un
    /// regno i cui valori non dichiarano livelli.
    public var difficolta: IdentificatoreDati?
    /// QUANTE VOLTE il regno ha comprato scorte e derrate in quest'anno (01 §5.6.5.2; incarico 40): valgono fino
    /// all'inverno, che le azzera. Nullo — e allora omesso dalla codifica e dall'impronta — se non ne ha comprate.
    public var scorteComprate: Int?
    /// LE ACQUISIZIONI COMPIUTE (01 §2.6, §2.8.2; incarico 41), nell'ordine in cui sono arrivate. Nulle — e allora
    /// omesse — finché il regno non ne ha. Le ha anche il regno avversario, con la stessa regola.
    public var acquisizioni: [IdentificatoreDati]?

    /// Vero se il regno ha quell'acquisizione.
    public func ha(_ acquisizione: IdentificatoreDati) -> Bool { acquisizioni?.contains(acquisizione) ?? false }

    /// LE OPERE PERMANENTI che esistono nel mondo (01 §5.14.2; incarico 42; RDA-250), delle due parti, nell'ordine in cui
    /// sono state compiute: ciascuna è di chi possiede il suo territorio. Nulle — e allora omesse — finché non ce ne sono.
    public var opere: [OperaCostruita]?

    /// L'EDIZIONE DELLE REGOLE DEL REGNO (incarico 42; RDA-253): la seconda ha i regni che vengono uno dopo l'altro. Nulla —
    /// e allora omessa — nei regni nati prima, finché la ripresa non la scrive nel loro giornale (`edizioneDelRegno`).
    public var edizione: Int?
    /// La terza (incarico 43; RDA-261, RDA-262) ha il regno lontano e chi marcia sulla patria.
    /// La quarta (incarico 44; RDA-272) riunisce d'inverno i gruppi che non formano uno sciame.
    public static let edizioneCorrente = 4
    /// La prima edizione giocata coi valori di oggi: quelle prima si rigiocano coi valori messi da parte (RDA-275).
    public static let primaEdizioneCoiValoriDiOggi = 4
    var haIRegniInFila: Bool { (edizione ?? 1) >= 2 }
    var haIlRegnoLontano: Bool { (edizione ?? 1) >= 3 }
    var riunisceIPochi: Bool { (edizione ?? 1) >= 4 }

    /// IN CHE COSA È FORTE IL REGNO LONTANO (01 §14.6.1–§14.6.3; incarico 43; RDA-262): si fissa una volta e non cambia più.
    /// Nulla — e allora omessa — finché non è fissata.
    public var specializzazione: AmbitoDiAvanzamento?
    /// QUANTO SI SA di lui: nullo — e allora omesso — finché nessuno ne ha parlato.
    public var notoDelLontano: ConoscenzaDelLontano?

    /// QUANTI REGNI il giocatore ha vinto prima di quello con cui confina adesso (incarico 42; RDA-253): il mondo che
    /// conosce sono i loro territori e i suoi. Nullo — e allora omesso — finché confina col primo.
    public var regniVinti: Int?

    /// Vero se su quel territorio c'è quell'opera.
    public func ce(_ opera: OperaPermanente, su territorio: IdentificatoreDati) -> Bool {
        opere?.contains(OperaCostruita(opera: opera, territorio: territorio)) ?? false
    }
    /// I lavori ordinati in questo inverno, nell'ordine in cui sono stati ordinati.
    public var lavori: [LavoroOrdinato]
    /// Il registro della patria, in ordine di accadimento (01 §5.17).
    public var registro: [VoceRegistroPatria]
    public var prossimoNumeroVoce: Int
    /// Ciò che il mantenimento delle forze ha prelevato all'inizio di questo inverno (01 §4.14.1.1):
    /// è ciò che la prima schermata dichiara. Vuoto fuori dall'inverno.
    public var mantenimento: Riserve
    /// Ciò che il mantenimento ha sciolto all'inizio di questo inverno, perché il denaro non bastava.
    public var sciolti: [ElementoDelleForze]
    /// IL REGNO AVVERSARIO (incarico 33). Nullo nello stato del regno avversario stesso, e in un regno
    /// nato senza scenari dei fronti (le prove che non ne dichiarano): uno stato senza regno avversario
    /// si codifica campo per campo com'era prima dell'incarico 33.
    public var regnoAvversario: RegnoAvversario? {
        get { regniAvversari?.first }
        set { regniAvversari = newValue.map { [$0] } }
    }
    /// Il regno avversario come lo stato lo conserva: un elenco di un elemento solo, perché un valore
    /// non può contenere se stesso — il regno avversario è a sua volta uno stato del regno —, e nullo
    /// quando non c'è.
    public var regniAvversari: [RegnoAvversario]?
    /// Le ultime notizie come lo stato le conserva: nulle quando non ce ne sono, per la stessa ragione.
    public var ultimeNotizie: [Notizia]?

    /// LE NOTIZIE dell'ultimo arrivo, una per fronte (01 §5.9.1.7): ciò che la patria mostra finché
    /// non ne arrivano altre. Restano dopo l'inverno, perché è su quelle che si sceglie il fronte.
    public var notizie: [Notizia] {
        get { ultimeNotizie ?? [] }
        set { ultimeNotizie = newValue.isEmpty ? nil : newValue }
    }

    public init(anno: Int, momento: MomentoDellAnno, fase: Fase, riserve: Riserve,
                entrataDellAnno: Riserve = .vuote, forze: ForzeDelRegno,
                campagna: CampagnaDellAnno = .nonAperta, lavori: [LavoroOrdinato] = [],
                registro: [VoceRegistroPatria] = [], prossimoNumeroVoce: Int = 0,
                mantenimento: Riserve = .vuote, sciolti: [ElementoDelleForze] = [],
                regnoAvversario: RegnoAvversario? = nil, notizie: [Notizia] = [],
                territoriPresi: [IdentificatoreDati]? = nil, difficolta: IdentificatoreDati? = nil) {
        self.regniAvversari = regnoAvversario.map { [$0] }
        self.ultimeNotizie = notizie.isEmpty ? nil : notizie
        self.anno = anno; self.momento = momento; self.fase = fase; self.riserve = riserve
        self.entrataDellAnno = entrataDellAnno; self.forze = forze
        self.frontiDellAnno = []
        self.territoriPresi = territoriPresi; self.difficolta = difficolta
        self.lavori = lavori; self.registro = registro; self.prossimoNumeroVoce = prossimoNumeroVoce
        self.mantenimento = mantenimento; self.sciolti = sciolti
        self.campagna = campagna
    }

    // MARK: - La codifica (00 §15: i giornali di prima si decodificano ancora)

    /// Le chiavi della codifica: quelle di sempre, più `frontiDellAnno`, `territoriPresi` e `difficolta`
    /// (incarico 38). Fino allo schema 4 lo stato portava la sola `campagna` dell'anno.
    private enum Chiavi: String, CodingKey {
        case anno, momento, fase, riserve, entrataDellAnno, forze, campagna, frontiDellAnno, territoriPresi
        case difficolta, scorteComprate, acquisizioni, opere, regniVinti, edizione, specializzazione, notoDelLontano, lavori, registro, prossimoNumeroVoce, mantenimento, sciolti, regniAvversari, ultimeNotizie
    }

    /// La campagna dell'anno nella forma di prima, se i fronti dell'anno si possono dire così senza perdere
    /// nulla: nessun fronte, oppure uno solo, aperto dal giocatore alla prima giornata.
    private var campagnaDiPrima: CampagnaDellAnno? {
        guard let solo = frontiDellAnno.first else { return .nonAperta }
        guard frontiDellAnno.count == 1, solo.attaccante == .giocatore, solo.giornoDiApertura == 1 else { return nil }
        return solo.esito.map(CampagnaDellAnno.conclusa) ?? .aperta(fronte: solo.territorio)
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Chiavi.self)
        anno = try c.decode(Int.self, forKey: .anno)
        momento = try c.decode(MomentoDellAnno.self, forKey: .momento)
        fase = try c.decode(Fase.self, forKey: .fase)
        riserve = try c.decode(Riserve.self, forKey: .riserve)
        entrataDellAnno = try c.decode(Riserve.self, forKey: .entrataDellAnno)
        forze = try c.decode(ForzeDelRegno.self, forKey: .forze)
        territoriPresi = try c.decodeIfPresent([IdentificatoreDati].self, forKey: .territoriPresi)
        difficolta = try c.decodeIfPresent(IdentificatoreDati.self, forKey: .difficolta)
        scorteComprate = try c.decodeIfPresent(Int.self, forKey: .scorteComprate)
        acquisizioni = try c.decodeIfPresent([IdentificatoreDati].self, forKey: .acquisizioni)
        opere = try c.decodeIfPresent([OperaCostruita].self, forKey: .opere)
        regniVinti = try c.decodeIfPresent(Int.self, forKey: .regniVinti)
        edizione = try c.decodeIfPresent(Int.self, forKey: .edizione)
        specializzazione = try c.decodeIfPresent(AmbitoDiAvanzamento.self, forKey: .specializzazione)
        notoDelLontano = try c.decodeIfPresent(ConoscenzaDelLontano.self, forKey: .notoDelLontano)
        lavori = try c.decode([LavoroOrdinato].self, forKey: .lavori)
        registro = try c.decode([VoceRegistroPatria].self, forKey: .registro)
        prossimoNumeroVoce = try c.decode(Int.self, forKey: .prossimoNumeroVoce)
        mantenimento = try c.decode(Riserve.self, forKey: .mantenimento)
        sciolti = try c.decode([ElementoDelleForze].self, forKey: .sciolti)
        regniAvversari = try c.decodeIfPresent([RegnoAvversario].self, forKey: .regniAvversari)
        ultimeNotizie = try c.decodeIfPresent([Notizia].self, forKey: .ultimeNotizie)
        if let fronti = try c.decodeIfPresent([FronteDellAnno].self, forKey: .frontiDellAnno) {
            frontiDellAnno = fronti
        } else {
            // La forma di prima: la sola campagna dell'anno, aperta dal giocatore alla prima giornata.
            frontiDellAnno = []
            switch try c.decode(CampagnaDellAnno.self, forKey: .campagna) {
            case .nonAperta: break
            case .aperta(let fronte):
                frontiDellAnno = [FronteDellAnno(territorio: fronte, attaccante: .giocatore, giornoDiApertura: 1)]
            case .conclusa(let esito):
                frontiDellAnno = [FronteDellAnno(territorio: esito.fronte, attaccante: .giocatore, giornoDiApertura: 1,
                                                 esito: esito)]
            }
        }
    }

    /// Uno stato che si può dire nella forma di prima si scrive com'era, byte per byte: i giornali e i
    /// campioni delle build precedenti si ricodificano identici (00 §15). Gli altri portano i fronti.
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Chiavi.self)
        try c.encode(anno, forKey: .anno)
        try c.encode(momento, forKey: .momento)
        try c.encode(fase, forKey: .fase)
        try c.encode(riserve, forKey: .riserve)
        try c.encode(entrataDellAnno, forKey: .entrataDellAnno)
        try c.encode(forze, forKey: .forze)
        if let diPrima = campagnaDiPrima {
            try c.encode(diPrima, forKey: .campagna)
        } else {
            try c.encode(frontiDellAnno, forKey: .frontiDellAnno)
        }
        try c.encodeIfPresent(territoriPresi, forKey: .territoriPresi)
        try c.encodeIfPresent(difficolta, forKey: .difficolta)
        try c.encodeIfPresent(scorteComprate, forKey: .scorteComprate)
        try c.encodeIfPresent(acquisizioni, forKey: .acquisizioni)
        try c.encodeIfPresent(opere, forKey: .opere)
        try c.encodeIfPresent(regniVinti, forKey: .regniVinti)
        try c.encodeIfPresent(edizione, forKey: .edizione)
        try c.encodeIfPresent(specializzazione, forKey: .specializzazione)
        try c.encodeIfPresent(notoDelLontano, forKey: .notoDelLontano)
        try c.encode(lavori, forKey: .lavori)
        try c.encode(registro, forKey: .registro)
        try c.encode(prossimoNumeroVoce, forKey: .prossimoNumeroVoce)
        try c.encode(mantenimento, forKey: .mantenimento)
        try c.encode(sciolti, forKey: .sciolti)
        try c.encodeIfPresent(regniAvversari, forKey: .regniAvversari)
        try c.encodeIfPresent(ultimeNotizie, forKey: .ultimeNotizie)
    }

    // MARK: - I fronti dell'anno (progetto d'insieme §4.3.1; incarico 38)

    /// LA CAMPAGNA DELL'ANNO, com'era quando l'anno ne aveva una sola: il fronte aperto per ultimo, se ce
    /// n'è uno aperto; altrimenti l'esito del fronte che si è concluso per ultimo; altrimenti nulla. Chi
    /// scrive codice nuovo legge `frontiDellAnno`; questa resta per i regni senza il mondo, che hanno un
    /// fronte per anno, e per le letture che vogliono «il fronte di adesso».
    public var campagna: CampagnaDellAnno {
        get {
            if let aperto = frontiDellAnno.last(where: \.eAperto) { return .aperta(fronte: aperto.territorio) }
            if let esito = ultimoEsito { return .conclusa(esito) }
            return .nonAperta
        }
        set {
            switch newValue {
            case .nonAperta:
                frontiDellAnno = []
            case .aperta(let fronte):
                if !frontiDellAnno.contains(where: { $0.territorio == fronte && $0.eAperto }) {
                    frontiDellAnno.append(FronteDellAnno(territorio: fronte, attaccante: .giocatore,
                                                         giornoDiApertura: giornoDellaProssimaApertura))
                }
            case .conclusa(let esito):
                if let indice = frontiDellAnno.lastIndex(where: { $0.territorio == esito.fronte && $0.eAperto }) {
                    frontiDellAnno[indice].esito = esito
                } else {
                    frontiDellAnno.append(FronteDellAnno(territorio: esito.fronte, attaccante: .giocatore,
                                                         giornoDiApertura: giornoDellaProssimaApertura, esito: esito))
                }
            }
        }
    }

    /// I fronti aperti adesso, nell'ordine in cui si sono aperti.
    public var frontiAperti: [FronteDellAnno] { frontiDellAnno.filter(\.eAperto) }

    /// Il fronte aperto su quel territorio, se c'è.
    public func fronteAperto(su territorio: IdentificatoreDati) -> FronteDellAnno? {
        frontiDellAnno.first { $0.territorio == territorio && $0.eAperto }
    }

    /// L'esito del fronte che si è concluso per ultimo nell'anno: quello arrivato in patria per ultimo.
    public var ultimoEsito: EsitoCampagna? {
        var ultimo: EsitoCampagna?
        for esito in esitiDellAnno where ultimo.map({ esito.giornate >= $0.giornate }) ?? true { ultimo = esito }
        return ultimo
    }

    /// Gli esiti dei fronti conclusi nell'anno, nell'ordine in cui i fronti si sono aperti.
    public var esitiDellAnno: [EsitoCampagna] { frontiDellAnno.compactMap(\.esito) }

    /// LA GIORNATA CON CUI SI APRE IL PROSSIMO FRONTE, per ciò che il regno sa (progetto d'insieme §4.3.1): la
    /// più avanzata che ha raggiunto nell'anno — il giorno dopo l'ultimo di un fronte concluso, o quello
    /// d'apertura di un fronte ancora aperto —, e la prima se non ne ha aperti. Chi conosce le giornate dei
    /// fronti aperti può chiederne una più avanzata (`ComandoRegno.apriFronte`); mai una più arretrata:
    /// nessuna formazione torna indietro nel tempo passando da un fronte all'altro.
    public var giornoDellaProssimaApertura: Int {
        frontiDellAnno.reduce(1) { max($0, $1.esito.map { $0.giornate + 1 } ?? $1.giornoDiApertura) }
    }

    /// Vero se il regno possiede quel territorio.
    public func possiede(_ territorio: IdentificatoreDati) -> Bool {
        territoriPresi?.contains(territorio) ?? false
    }

    /// La stagione in cui il regno si trova quando non ha una campagna aperta che lo dica: l'inverno
    /// se è inverno; altrimenti la primavera, finché la campagna dell'anno non è stata condotta, e
    /// la stagione in cui essa si è conclusa dopo. Con la campagna aperta la data è quella del
    /// fronte (01 §5.6.10.2: la patria mostra la data più arretrata fra i fronti aperti).
    public func stagione(giornatePerStagione: Int) -> Stagione {
        if momento.eInverno { return .inverno }
        guard let ultima = esitiDellAnno.map(\.giornate).max() else { return .primavera }
        return CalendarioDiCampagna(anno: anno, giornatePerStagione: giornatePerStagione)
            .stagione(del: ultima)
    }

    /// Il registro dal fatto più recente al meno recente, com'è presentato (02 §6.6).
    public var registroDalPiuRecente: [VoceRegistroPatria] { registro.reversed() }

    /// L'ultima notizia arrivata su quel fronte.
    public func notizia(di fronte: IdentificatoreDati) -> Notizia? {
        notizie.first { $0.fronte == fronte }
    }
}

/// I comandi discreti del regno (05 §3.5). Codifica stabile: i casi si aggiungono, non si rinominano.
public enum ComandoRegno: Hashable, Codable, Sendable {
    /// Apre la campagna dell'anno su un fronte (01 §5.6.9, §5.6.10).
    case apriCampagna(fronte: IdentificatoreDati)
    /// Lascia passare ciò che resta dell'anno: comincia l'inverno, e con esso il bilancio (01 §5.9).
    case attendiInverno
    /// Ordina un lavoro (05 §3.5): una leva, oppure — con il bersaglio — l'addestramento mirato o il
    /// mantenimento del miglioramento di un elemento delle forze che esiste già (01 §4.13, §4.14).
    case ordina(voce: IdentificatoreDati, bersaglio: BersaglioMilitare?)
    /// Destina un'unità delle forze al fronte, oppure la tiene in patria (incarico 31): vale per la
    /// campagna dell'anno e resta finché il giocatore non la cambia.
    case destina(unita: IdentificatoreDati, alFronte: Bool)
    /// Prosegue alla stazione invernale successiva; dalla quarta, alla primavera (05 §3.5: le
    /// quattro schermate avanzano soltanto per questo comando esplicito).
    case prosegui
    /// Apre un fronte su un territorio a una giornata data (progetto d'insieme §4.3.1; incarico 38): è
    /// `apriCampagna` quando chi lo dà conosce le giornate dei fronti aperti, e apre il fronte nuovo alla
    /// più avanzata. Il regno non la accetta più arretrata di quella che già sa.
    case apriFronte(territorio: IdentificatoreDati, giorno: Int)
    /// CHIAMA DALLA PATRIA un'unità su un fronte aperto (progetto d'insieme §5.2; chiude S35a): vi arriverà
    /// dopo le giornate di viaggio. Da quel momento è su quel fronte, e torna coi suoi superstiti.
    case chiama(unita: IdentificatoreDati, fronte: IdentificatoreDati)
    /// Sceglie il livello di difficoltà (progetto d'insieme §5.5): d'inverno, con effetto dall'entrata
    /// dell'inverno seguente.
    case scegliDifficolta(livello: IdentificatoreDati)
    /// COMPRA SCORTE E DERRATE (01 §5.5.1.4.1, §5.6.5.2; incarico 40), fuori dall'inverno: giorni di viveri in più,
    /// fino all'inverno, a chi lascia la portata dei propri rifornimenti.
    case compraScorte
}

/// I motivi chiusi di non ammissibilità di un comando del regno (05 §3.2): ciascuno corrisponde a
/// un termine del vocabolario chiuso; la risorsa che manca si dichiara per nome (01 §5.9.1.5).
public enum MotivoNonValidoRegno: Hashable, Sendable {
    case fronteIgnoto
    /// Il regno avversario non ha in armi nulla su quel fronte (incarico 33): una campagna contro
    /// nessuno non si apre.
    case fronteSenzaAvversario
    case voceIgnota
    /// D'inverno non si conduce campagna (01 §5.9).
    case eInverno
    /// I lavori si ordinano d'inverno (01 §4.13).
    case nonEInverno
    /// C'è una campagna aperta: non se ne apre un'altra, e l'inverno non arriva finché dura.
    case campagnaAperta
    /// La campagna dell'anno è già stata condotta.
    case campagnaGiaCondotta
    /// Il regno non ha forze con cui condurre una campagna.
    case nessunaForza
    /// Le riserve non bastano: le risorse che mancano, nell'ordine fisso.
    case risorseInsufficienti([Risorsa])
    /// Le forze non hanno un'unità con quel nome.
    case unitaIgnota
    /// La voce si ordina su un elemento delle forze, e il comando non lo indica, o ne indica uno
    /// che non esiste; oppure la voce non ne vuole e il comando lo indica.
    case bersaglioMancante
    /// L'elemento indicato non può ricevere la voce: porta già un miglioramento, o non porta quello
    /// che si vuole mantenere.
    case bersaglioNonAmmesso
    /// La stessa voce è già stata ordinata in questo inverno sullo stesso elemento.
    case giaOrdinato
    /// L'acquisizione è già ordinata in questo inverno, o già compiuta (incarico 41): si compra una volta sola.
    case acquisizioneGiaPresa
    /// L'opera c'è già, o vi si lavora già (incarico 42): una per territorio.
    case operaGiaPresente
    /// Un'opera permanente chiede tutto l'inverno (incarico 42): si ordina alla prima schermata.
    case invernoNonBasta
    /// I fronti aperti sono già quanti il regno ne può tenere insieme (01 §5.6.9; incarico 38).
    case troppiFrontiAperti
    /// Su quel territorio si è già combattuto quest'anno: un fronte per territorio per anno.
    case fronteGiaCombattuto
    /// Il territorio è già del regno: non lo si attacca.
    case territorioProprio
    /// A quel territorio non si arriva: nessuno dei territori da cui vi si entra è del regno.
    case territorioNonRaggiungibile
    /// L'anno operativo è finito: non restano giornate per aprire un fronte.
    case nonRestanoGiornate
    /// La giornata chiesta per l'apertura è più arretrata di quella che il regno ha già raggiunto.
    case giornoArretrato
    /// Su quel territorio non c'è un fronte aperto: non vi si può chiamare nessuno.
    case fronteNonAperto
    /// L'unità non è in patria: è su un fronte, o è una recluta che deve ancora arrivare.
    case unitaNonInPatria
    /// Gli uomini dell'unità non bastano a formare uno sciame: sul fronte non potrebbe combattere (incarico 42).
    case troppoPochiPerCombattere
    /// Nessuno può essere chiamato: i valori non dichiarano le giornate di viaggio.
    case chiamataNonPrevista
    /// Il livello di difficoltà non è fra quelli dei valori.
    case livelloIgnoto
    /// Le scorte sono già state comprate quante volte si può in un anno (incarico 40).
    case scorteGiaComprate
    /// I valori non dichiarano scorte: non se ne comprano.
    case scorteNonPreviste

    /// La chiave del termine chiuso che dichiara il motivo. Per le risorse insufficienti la frase
    /// nomina ciascuna risorsa che manca, e la compone chi annuncia.
    public var chiaveTesto: String {
        switch self {
        case .fronteIgnoto: return "regno.non_valido.fronte_ignoto"
        case .fronteSenzaAvversario: return "regno.non_valido.fronte_senza_avversario"
        case .voceIgnota: return "regno.non_valido.voce_ignota"
        case .eInverno: return "regno.non_valido.e_inverno"
        case .nonEInverno: return "regno.non_valido.non_e_inverno"
        case .campagnaAperta: return "regno.non_valido.campagna_aperta"
        case .campagnaGiaCondotta: return "regno.non_valido.campagna_gia_condotta"
        case .nessunaForza: return "regno.non_valido.nessuna_forza"
        case .risorseInsufficienti: return "regno.non_valido.risorse_insufficienti"
        case .unitaIgnota: return "regno.non_valido.unita_ignota"
        case .bersaglioMancante: return "regno.non_valido.bersaglio_mancante"
        case .bersaglioNonAmmesso: return "regno.non_valido.bersaglio_non_ammesso"
        case .giaOrdinato: return "regno.non_valido.gia_ordinato"
        case .acquisizioneGiaPresa: return "regno.non_valido.acquisizione_gia_presa"
        case .operaGiaPresente: return "regno.non_valido.opera_gia_presente"
        case .invernoNonBasta: return "regno.non_valido.inverno_non_basta"
        case .troppiFrontiAperti: return "regno.non_valido.troppi_fronti_aperti"
        case .fronteGiaCombattuto: return "regno.non_valido.fronte_gia_combattuto"
        case .territorioProprio: return "regno.non_valido.territorio_proprio"
        case .territorioNonRaggiungibile: return "regno.non_valido.territorio_non_raggiungibile"
        case .nonRestanoGiornate: return "regno.non_valido.non_restano_giornate"
        case .giornoArretrato: return "regno.non_valido.giorno_arretrato"
        case .fronteNonAperto: return "regno.non_valido.fronte_non_aperto"
        case .unitaNonInPatria: return "regno.non_valido.unita_non_in_patria"
        case .troppoPochiPerCombattere: return "regno.non_valido.troppo_pochi"
        case .chiamataNonPrevista: return "regno.non_valido.chiamata_non_prevista"
        case .livelloIgnoto: return "regno.non_valido.livello_ignoto"
        case .scorteGiaComprate: return "regno.non_valido.scorte_gia_comprate"
        case .scorteNonPreviste: return "regno.non_valido.scorte_non_previste"
        }
    }

    /// Un esemplare per ciascun caso, perché il collaudo pretenda un termine per ogni motivo.
    public static let casiDiRiferimento: [MotivoNonValidoRegno] = [
        .fronteIgnoto, .fronteSenzaAvversario, .voceIgnota, .eInverno, .nonEInverno, .campagnaAperta,
        .campagnaGiaCondotta, .nessunaForza, .risorseInsufficienti([.uomini]),
        .unitaIgnota, .bersaglioMancante, .bersaglioNonAmmesso, .giaOrdinato, .acquisizioneGiaPresa, .operaGiaPresente, .invernoNonBasta,
        .troppiFrontiAperti, .fronteGiaCombattuto, .territorioProprio, .territorioNonRaggiungibile,
        .nonRestanoGiornate, .giornoArretrato, .fronteNonAperto, .unitaNonInPatria, .troppoPochiPerCombattere, .chiamataNonPrevista,
        .livelloIgnoto, .scorteGiaComprate, .scorteNonPreviste,
    ]
}

/// L'esito della validazione di un comando del regno: validazione e anteprima sono la stessa cosa
/// (05 §3.2). Valido, porta il costo che verrebbe pagato.
public enum EsitoValidazioneRegno: Hashable, Sendable {
    case valido(costo: Riserve)
    case nonValido(MotivoNonValidoRegno)

    public var eValido: Bool { if case .valido = self { return true } else { return false } }
    public var motivo: MotivoNonValidoRegno? {
        if case .nonValido(let m) = self { return m } else { return nil }
    }
}

/// Gli eventi astratti del regno (05 §3.7): fatti, mai annunci (00 §3.2).
public enum EventoRegno: Hashable, Codable, Sendable {
    /// La campagna dell'anno è stata aperta su un fronte.
    case campagnaAperta(fronte: IdentificatoreDati)
    /// La campagna dell'anno si è conclusa e l'esito è arrivato in patria.
    case campagnaConclusa(esito: EsitoCampagna)
    /// È cominciato l'inverno: l'entrata dell'anno si è aggiunta alle riserve, e il mantenimento
    /// delle forze ne ha prelevato la propria quota; se il denaro non bastava, ciò che è stato sciolto.
    case invernoCominciato(anno: Int, entrata: Riserve, mantenimento: Riserve, sciolti: [ElementoDelleForze])
    /// I gruppi che non formavano più uno sciame, confluiti in un altro con l'inverno (incarico 44; RDA-272).
    case unitaAccorpate([RientroNelleForze])
    /// Un lavoro è stato ordinato e pagato.
    case lavoroOrdinato(voce: IdentificatoreDati, costo: Riserve, pronto: Stagione, bersaglio: BersaglioMilitare?)
    /// Si è aperta una stazione invernale successiva alla prima.
    case stazioneAperta(stazione: Int)
    /// È cominciata la primavera dell'anno nuovo: ciò che il riporto ha tolto, le reclute entrate
    /// nelle forze, ciò che ha ricevuto un miglioramento, ciò che lo ha perduto.
    case primaveraCominciata(anno: Int, perduto: Riserve, ingressi: [IngressoNelleForze],
                             migliorati: [ElementoDelleForze], miglioramentiPerduti: [ElementoDelleForze])
    /// Un'unità delle forze è stata destinata al fronte, oppure tenuta in patria.
    case unitaDestinata(unita: IdentificatoreDati, alFronte: Bool)
    /// Sono arrivate NOTIZIE sui regni avversari (01 §5.9.1.1, §5.9.1.7; incarico 33): una per fronte,
    /// all'apertura di una schermata dell'inverno (`arrivo` da uno a quattro) o della primavera (cinque).
    case notizieArrivate(arrivo: Int, notizie: [Notizia])
    /// Un'unità è stata chiamata dalla patria su un fronte aperto, e vi arriverà dopo le giornate di viaggio
    /// (progetto d'insieme §5.2; incarico 38).
    case unitaChiamata(unita: IdentificatoreDati, fronte: IdentificatoreDati, giornateDiViaggio: Int)
    /// L'avversario ha aperto un fronte contro un territorio del regno: il contrattacco (progetto d'insieme §5.2).
    /// Con le giornate che impiega l'esercito avversario, e quelle di chi il giocatore vi chiama: le staffette dell'uno o
    /// dell'altro regno le rendono diverse (incarico 41).
    case fronteApertoDallAvversario(territorio: IdentificatoreDati, giornateDiViaggio: Int, diChiSiChiama: Int)
    /// Con l'inverno i territori hanno cambiato padrone per i fronti dell'anno (progetto d'insieme §4.4): quelli
    /// presi, quelli perduti, e se con essi il regno avversario è vinto.
    case territoriCambiati(presi: [IdentificatoreDati], perduti: [IdentificatoreDati], regnoVinto: Bool)
    /// Il livello di difficoltà è stato scelto.
    case difficoltaScelta(livello: IdentificatoreDati)
    /// Sono state comprate scorte e derrate: ciò che sono costate, e i giorni di viveri in più che da adesso porta
    /// chi lascia i propri rifornimenti, con tutti gli acquisti dell'anno (incarico 40).
    case scorteComprate(costo: Riserve, giorni: Int)
    /// Un'ACQUISIZIONE è compiuta con la primavera (01 §2.6; incarico 41), del regno o dell'avversario.
    case acquisizioneCompiuta(acquisizione: IdentificatoreDati, dellAvversario: Bool)
    /// Un'opera permanente è compiuta (incarico 42): su quale territorio, e di chi.
    case operaCompiuta(opera: OperaPermanente, territorio: IdentificatoreDati, dellAvversario: Bool)
    /// Vinto un regno, il giocatore confina col successivo (incarico 42; RDA-253).
    case regnoConfinante(regno: IdentificatoreDati)
    /// Del regno lontano si è saputo qualcosa di più (incarico 43; RDA-262).
    case regnoLontano(regno: IdentificatoreDati, noto: ConoscenzaDelLontano, ambito: AmbitoDiAvanzamento?)
    /// La partita è compiuta (incarico 43): quanti regni il giocatore ha vinto. Si dice una volta, con un riquadro.
    case partitaCompiuta(anno: Int, regni: Int)
    /// Il regno entra in una fase storica nuova (01 §2.6.3; incarico 42): si dice una volta sola, con un riquadro.
    case faseCominciata(fase: Fase)
    /// Il governo avversario ha chiamato la riserva su un fronte già aperto (progetto d'insieme §5.2): è
    /// tornata da un fronte che si è concluso, e accorre a quello. Il giocatore non lo sa: è un fatto per
    /// chi tiene i fronti, che fa arrivare la riserva su quello dopo le giornate di viaggio.
    case riservaAvversariaChiamata(territorio: IdentificatoreDati)
}
