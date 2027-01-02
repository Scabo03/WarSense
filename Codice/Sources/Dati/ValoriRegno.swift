import Foundation

// I tipi dei valori del regno (01 §5.5, §5.9; 03 §4.4; 05 §7.5). Il regno è identico nelle due
// modalità di battaglia (01 §1.2): calendario, risorse, bilancio e voci stanno qui senza alcun
// riferimento alla modalità, e la sola parte che ne dipende è il gancio d'effetto di una voce
// militare (`EffettoMilitare`, 05 §7.7). Nessun numero vive nel codice (00 §13.1).

/// Le cinque risorse del bilancio (01 §5.5.1): distinte, nessuna si sovrappone a un'altra. L'ordine
/// dei casi è l'ordine fisso in cui si annunciano (02 §8.7): denaro, uomini, metalli, materiale da
/// costruzione, animali da sella e da tiro. Cibo e derrate non vi figurano (01 §5.5.1.1).
public enum Risorsa: String, Codable, Hashable, Sendable, CaseIterable {
    case denaro, uomini, metalli, materiale, animali
}

/// Le stagioni (01 §5.9, 02 §4.4.5): tre operative e l'inverno, in cui non si conduce campagna.
public enum Stagione: String, Codable, Hashable, Sendable, CaseIterable {
    case primavera, estate, autunno, inverno

    /// Le stagioni in cui si conduce campagna, nell'ordine dell'anno. Numero di struttura, non di
    /// gioco (05 §0.4): è l'insieme chiuso del vocabolario meno l'inverno.
    public static let operative: [Stagione] = [.primavera, .estate, .autunno]

    /// Le stazioni dell'inverno: quattro, numero di struttura e non di gioco (01 §5.9.1.1, 05 §0.4).
    public static let stazioniInvernali = 4

    /// La chiave del termine chiuso della stagione (02 §4.4.5).
    public var chiaveTesto: String { "stagione." + rawValue }
}

/// L'insieme CHIUSO dei ganci d'effetto delle voci militari del regno (05 §7.7): un file non può
/// introdurre un effetto che il Motore non conosce, e il caricamento respinge i ganci ignoti. È la
/// sola parte del regno che dipende dalla modalità di battaglia (01 §1.2; documento della modalità a
/// campioni, 1.3): questa versione conosce i ganci della modalità a sciami; quelli della modalità
/// a campioni — reclutare un combattente, migliorare la persona o l'istituzione — si aggiungeranno
/// qui come casi nuovi, senza toccare calendario, bilancio e voci.
public enum EffettoMilitare: Hashable, Codable, Sendable {
    /// Modalità a sciami: recluta e addestra un reparto di `atomi` atomi dell'archetipo (01 §4.12).
    case reclutaReparto(archetipo: IdentificatoreDati, atomi: Int)
    /// Modalità a sciami: dà a un reparto ESISTENTE, scelto quando si ordina, l'addestramento
    /// mirato che ne accresce le prestazioni (01 §4.13; incarico 31).
    case miglioraReparto(miglioramento: IdentificatoreDati)
    /// Modalità a sciami: mantiene per un altro anno il miglioramento che un reparto, scelto quando
    /// si ordina, porta già; non mantenuto, il miglioramento si perde e il reparto resta (01 §4.14).
    case mantieniMiglioramento(miglioramento: IdentificatoreDati)
    /// ACQUISISCE una capacità del regno (01 §2.8.2.1; incarico 41): è del regno intero e non di una modalità, e sta fra
    /// i ganci perché si ordina, si paga e si completa come ogni lavoro dell'inverno.
    case acquisisci(acquisizione: IdentificatoreDati)
    /// COSTRUISCE un'opera permanente (01 §5.14.2; incarico 42) su un territorio del regno, scelto quando si ordina: il
    /// bersaglio è il territorio (`BersaglioMilitare.territorio`). Come l'acquisizione, è del regno e non di una modalità.
    case costruisci(opera: OperaPermanente)

    /// La misura cui si applica il costo di base, quando la voce la porta con sé: per la leva, gli
    /// atomi del reparto. Nulla per le voci che agiscono su qualcosa di esistente, la cui misura è
    /// quella del bersaglio scelto. La formula del costo è una sola e vive nel Motore (00 §13.3).
    public var misuraPropria: Int? {
        switch self {
        case .reclutaReparto(_, let atomi): return atomi
        case .miglioraReparto, .mantieniMiglioramento: return nil
        case .acquisisci, .costruisci: return 1
        }
    }

    /// Vero se la voce si ordina SU qualcosa che esiste già, da scegliere quando la si ordina.
    public var richiedeBersaglio: Bool {
        if case .costruisci = self { return true }
        return misuraPropria == nil
    }

    /// Che cosa fa l'effetto alle forze, detto senza i termini della modalità: è ciò che il regno
    /// comune ha bisogno di sapere per trattare la voce — se aggiunge forze nuove, se migliora
    /// qualcosa che esiste, se ne conserva il miglioramento.
    public enum Specie: Hashable, Sendable {
        case recluta
        case migliora(IdentificatoreDati)
        case mantiene(IdentificatoreDati)
        case acquisisce(IdentificatoreDati)
        case costruisce(OperaPermanente)
    }

    public var specie: Specie {
        switch self {
        case .reclutaReparto: return .recluta
        case .miglioraReparto(let miglioramento): return .migliora(miglioramento)
        case .mantieniMiglioramento(let miglioramento): return .mantiene(miglioramento)
        case .acquisisci(let acquisizione): return .acquisisce(acquisizione)
        case .costruisci(let opera): return .costruisce(opera)
        }
    }

    /// Il nome del gancio nei file dei valori.
    public var gancio: String {
        switch self {
        case .reclutaReparto: return "recluta_reparto"
        case .miglioraReparto: return "migliora_reparto"
        case .mantieniMiglioramento: return "mantieni_miglioramento"
        case .acquisisci: return "acquisisci"
        case .costruisci: return "costruisci"
        }
    }

    enum CodingKeys: String, CodingKey { case gancio, archetipo, atomi, miglioramento, acquisizione, opera }

    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let gancio = try c.decode(String.self, forKey: .gancio)
        switch gancio {
        case "recluta_reparto":
            self = .reclutaReparto(archetipo: try c.decode(IdentificatoreDati.self, forKey: .archetipo),
                                   atomi: try c.decode(Int.self, forKey: .atomi))
        case "migliora_reparto":
            self = .miglioraReparto(miglioramento: try c.decode(IdentificatoreDati.self, forKey: .miglioramento))
        case "mantieni_miglioramento":
            self = .mantieniMiglioramento(miglioramento: try c.decode(IdentificatoreDati.self, forKey: .miglioramento))
        case "acquisisci":
            self = .acquisisci(acquisizione: try c.decode(IdentificatoreDati.self, forKey: .acquisizione))
        case "costruisci":
            self = .costruisci(opera: try c.decode(OperaPermanente.self, forKey: .opera))
        default:
            throw DecodingError.dataCorruptedError(forKey: .gancio, in: c,
                                                   debugDescription: "gancio.ignoto")
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(gancio, forKey: .gancio)
        switch self {
        case .reclutaReparto(let archetipo, let atomi):
            try c.encode(archetipo, forKey: .archetipo)
            try c.encode(atomi, forKey: .atomi)
        case .miglioraReparto(let miglioramento), .mantieniMiglioramento(let miglioramento):
            try c.encode(miglioramento, forKey: .miglioramento)
        case .acquisisci(let acquisizione):
            try c.encode(acquisizione, forKey: .acquisizione)
        case .costruisci(let opera):
            try c.encode(opera, forKey: .opera)
        }
    }
}

/// Una voce che si ordina in patria (01 §5.9.1.3, §5.9.1.5): ciò che dà, quanto pesa su ciascuna
/// risorsa rispetto alla base, e quanto dura. I pesi sono coefficienti riferiti alla base
/// (00 §13.2): il costo è `misura × base × peso`, troncato (00 §13.5), e la voce dichiara soltanto le
/// risorse che consuma davvero (02 §8.7). La durata si conta in stazioni dell'inverno (03 §4.4.4):
/// decide la linguetta in cui la voce sta e, con la stazione in cui la si ordina, quando sarà
/// pronta — che è ciò che il gioco dichiara, mai la durata (01 §5.9.1.4).
public struct VoceDelRegno: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    /// Il peso su ciascuna risorsa consumata, per nome di risorsa. Le risorse assenti non costano.
    public let pesi: [String: Scalato]
    /// Quante stazioni dell'inverno dura il lavoro (01 §5.9.1.3, 03 §4.4.4).
    public let durata: Int
    public let effetto: EffettoMilitare

    public init(identificatore: IdentificatoreDati, pesi: [String: Scalato], durata: Int = 1,
                effetto: EffettoMilitare) {
        self.identificatore = identificatore; self.pesi = pesi
        self.durata = durata; self.effetto = effetto
    }

    /// Il peso su una risorsa: zero se la voce non la consuma.
    public func peso(su risorsa: Risorsa) -> Scalato { pesi[risorsa.rawValue] ?? .zero }
}

/// Una LINGUETTA dell'inverno (01 §5.9.1.3, 02 §8.7.3): le voci si ripartiscono per durata, le più
/// lunghe per prime. Una linguetta raccoglie le voci la cui durata è almeno la sua soglia e sta
/// sotto la soglia della linguetta che la precede.
public struct LinguettaDelRegno: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let durataMinima: Int

    public init(identificatore: IdentificatoreDati, durataMinima: Int) {
        self.identificatore = identificatore; self.durataMinima = durataMinima
    }

    enum CodingKeys: String, CodingKey {
        case identificatore
        case durataMinima = "durata_minima"
    }
}

/// Il MANTENIMENTO delle forze (01 §4.14.1; decisione del titolare del 2026-11-23): la quota annua
/// che il gioco preleva da sé all'inizio dell'inverno, in denaro (01 §5.5.1), per ciascuna unità di
/// misura delle forze — nella modalità a sciami l'atomo —, con il minimo per elemento mantenuto
/// (00 §13.6).
public struct ValoriMantenimento: Codable, Hashable, Sendable {
    public let quotaPerMisura: Scalato
    public let quotaMinima: Int

    public init(quotaPerMisura: Scalato, quotaMinima: Int) {
        self.quotaPerMisura = quotaPerMisura; self.quotaMinima = quotaMinima
    }

    enum CodingKeys: String, CodingKey {
        case quotaPerMisura = "quota_per_misura"
        case quotaMinima = "quota_minima"
    }
}

/// Un fronte su cui il regno può aprire la campagna dell'anno (01 §5.6.9): un identificatore, che è
/// anche la chiave del suo nome per punti di riferimento, e la MAPPA che ne è la geografia (incarico 36).
/// Fino alla build 35 il fronte rimandava a uno scenario di prova, che gli dava insieme la mappa e uno
/// schieramento fisso dell'avversario: le forze avversarie le dichiara ora il regno avversario
/// (`ValoriAvversari.forzeIniziali`; RDA-163), e il fronte è soltanto un luogo.
///
/// IL TERRITORIO (progetto d'insieme §4; incarico 38). Col mondo un fronte è la guerra dell'anno su un
/// TERRITORIO, e la voce porta ciò che il territorio è: il `genere` — di confine, interno, o la capitale del
/// regno a cui appartiene —, i territori da cui vi si arriva (`accesso`: vuoto vuol dire dalla patria, cioè
/// un confine) e la `rendita` che dà ogni anno a chi lo possiede (01 §5.5.1.6.1). Nei valori che non
/// dichiarano il mondo queste voci mancano, e il fronte è soltanto un luogo, com'era.
public struct FronteDelRegno: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let mappa: IdentificatoreDati
    /// Il genere del territorio; nullo vuol dire di confine.
    public let genere: GenereDelTerritorio?
    /// I territori da cui vi si arriva: lo si attacca avendone preso almeno uno. Vuoto o nullo: dalla patria.
    public let accesso: [IdentificatoreDati]?
    /// La rendita annua che il territorio dà a chi lo possiede, per risorsa. Nulla senza il mondo.
    public let rendita: [String: Int]?

    public init(identificatore: IdentificatoreDati, mappa: IdentificatoreDati, genere: GenereDelTerritorio? = nil,
                accesso: [IdentificatoreDati]? = nil, rendita: [String: Int]? = nil) {
        self.identificatore = identificatore; self.mappa = mappa
        self.genere = genere; self.accesso = accesso; self.rendita = rendita
    }

    /// Vero se il territorio è la capitale del regno a cui appartiene: presa quella, il regno è vinto.
    public var eLaCapitale: Bool { genere == .capitale }
    /// I territori da cui vi si arriva; vuoto per un confine.
    public var daDove: [IdentificatoreDati] { accesso ?? [] }
}

/// Il genere di un territorio (progetto d'insieme §4.2): di confine, interno, o capitale.
public enum GenereDelTerritorio: String, Codable, Hashable, Sendable, CaseIterable {
    case confine, interno, capitale
}

/// LE REGOLE DEL MONDO (progetto d'insieme §4.3.1; incarico 38): quanti fronti possono stare aperti insieme,
/// e di quante giornate un fronte può essere avanti sul più arretrato dei fronti aperti prima di bloccarsi
/// (01 §5.6.9, §5.6.9.1). Nulle nei valori che non dichiarano il mondo: allora l'anno ha una campagna sola,
/// nessun territorio cambia padrone e la campagna vinta dà il suo premio una tantum, com'era.
public struct ValoriDelMondo: Codable, Hashable, Sendable {
    public let frontiApertiMassimi: Int
    public let scartoMassimoFraIFronti: Int
    /// A quante giornate dal blocco il gioco AVVISA che un fronte si sta avvicinando allo scarto massimo,
    /// perché il blocco non sopraggiunga di sorpresa a metà di una manovra (01 §5.6.9.3). Nullo: nessun avviso.
    public let avvisoDelloScarto: Int?

    public init(frontiApertiMassimi: Int, scartoMassimoFraIFronti: Int, avvisoDelloScarto: Int? = nil) {
        self.frontiApertiMassimi = frontiApertiMassimi; self.scartoMassimoFraIFronti = scartoMassimoFraIFronti
        self.avvisoDelloScarto = avvisoDelloScarto
    }

    enum CodingKeys: String, CodingKey {
        case frontiApertiMassimi = "fronti_aperti_massimi"
        case scartoMassimoFraIFronti = "scarto_massimo_fra_i_fronti"
        case avvisoDelloScarto = "avviso_dello_scarto"
    }
}

/// UN LIVELLO DI DIFFICOLTÀ (01 §14.1, §14.1.1; progetto d'insieme §5.5; incarico 38): la quota dell'entrata
/// annua che il regno avversario riceve rispetto a quella che riceverebbe il giocatore nelle stesse
/// condizioni, e nient'altro. L'identificatore è anche la chiave del suo nome.
public struct LivelloDiDifficolta: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let quotaEntrata: Scalato

    public init(identificatore: IdentificatoreDati, quotaEntrata: Scalato) {
        self.identificatore = identificatore; self.quotaEntrata = quotaEntrata
    }

    enum CodingKeys: String, CodingKey {
        case identificatore
        case quotaEntrata = "quota_entrata"
    }
}

/// Una formazione con cui il regno comincia, nella modalità a sciami (01 §5.2): la stessa forma
/// dichiarativa dei gruppi di uno scenario, senza la casella, che la dà il fronte.
public struct FormazioneIniziale: Codable, Hashable, Sendable {
    public struct RepartoDichiarato: Codable, Hashable, Sendable {
        public let archetipo: IdentificatoreDati
        public let atomi: Int
        /// Gli sciami in cui il reparto è organizzato quando il regno comincia (01 §4.1.1, §4.8;
        /// incarico 33): le taglie, dalla più grande. Assente, il reparto si raggruppa da sé
        /// nell'assetto più piccolo (01 §4.11).
        public let ripartizione: [Int]?
        public init(archetipo: IdentificatoreDati, atomi: Int, ripartizione: [Int]? = nil) {
            self.archetipo = archetipo; self.atomi = atomi; self.ripartizione = ripartizione
        }
    }
    /// «armato», «ricognizione» o «non_armata» (01 §5.2).
    public let categoria: String
    public let composizione: [RepartoDichiarato]
    public let competenza: Int?
    public let carico: Int?
    public let sogliaProtezione: Int?

    public init(categoria: String, composizione: [RepartoDichiarato], competenza: Int? = nil,
                carico: Int? = nil, sogliaProtezione: Int? = nil) {
        self.categoria = categoria; self.composizione = composizione
        self.competenza = competenza; self.carico = carico; self.sogliaProtezione = sogliaProtezione
    }

    enum CodingKeys: String, CodingKey {
        case categoria, composizione, competenza, carico
        case sogliaProtezione = "soglia_protezione"
    }
}

/// I VALORI DEI REGNI AVVERSARI (01 §5.9.1.8, §14.1, §14.7; A §5.3, §5.4; incarico 33). Ogni fronte ha
/// di fronte un regno avversario, che ha le stesse cinque risorse del giocatore e le stesse regole: la
/// stessa dotazione, le stesse voci, lo stesso mantenimento, lo stesso riporto. Qui sta la sola cosa che
/// lo distingue, ed è la DIFFICOLTÀ GENERALE, che «agisce sulle risorse e sui margini a disposizione
/// dell'avversario» e mai sul suo comportamento (01 §14.1, §14.4).
public struct ValoriAvversari: Codable, Hashable, Sendable {
    /// La quota dell'entrata annua — la rendita e i premi — che un regno avversario riceve rispetto a
    /// quella che riceverebbe il giocatore nelle stesse condizioni. Uno è la parità.
    public let quotaEntrata: Scalato
    /// LE FORZE CON CUI IL REGNO AVVERSARIO COMINCIA (RDA-163; incarico 36): le sue formazioni, ciascuna
    /// col fronte che presidia, nell'ordine in cui il suo regno le conserva. Stanno qui, fra i valori del
    /// regno, e non più negli schieramenti di uno scenario: all'apertura di una campagna la casella di
    /// ciascuna la dà la regola (01 §5.2.1.1), come per le formazioni del giocatore. Vuote nei valori che
    /// le prove costruiscono a mano senza dichiararle.
    public let forzeIniziali: [PresidioIniziale]
    /// LA DOTTRINA DEL GOVERNO (progetto d'insieme §5.2; incarico 37): la quota di ciò che il regno recluta
    /// che va alla RISERVA, cioè resta in patria finché una campagna non si apre su un suo fronte. Nulla nei
    /// valori che non la dichiarano: allora non c'è riserva, e tutto ciò che si recluta va ai fronti.
    public let quotaRiserva: Scalato?
    /// La riserva con cui il regno avversario comincia: formazioni che non presidiano alcun fronte.
    public let riservaIniziale: [FormazioneIniziale]
    /// L'UFFICIALE di ciascun fronte (progetto d'insieme §5.4): l'identificatore fra quelli di `ufficiali.json`.
    public let ufficiali: [UfficialeDiFronte]
    /// LA DOTTRINA DEL CONTRATTACCO (progetto d'insieme §5.2; incarico 38): la quota di tutto ciò che il regno
    /// ha in armi sotto la quale la sua riserva non esce a riprendere un territorio perduto. Nulla: il regno
    /// non contrattacca mai.
    public let sogliaDelContrattacco: Scalato?
    /// L'ufficiale che comanda la riserva, e con essa il contrattacco (progetto d'insieme §5.4).
    public let ufficialeDellaRiserva: IdentificatoreDati?

    /// L'ufficiale che comanda un fronte.
    public struct UfficialeDiFronte: Codable, Hashable, Sendable {
        public let fronte: IdentificatoreDati
        public let ufficiale: IdentificatoreDati
        public init(fronte: IdentificatoreDati, ufficiale: IdentificatoreDati) {
            self.fronte = fronte; self.ufficiale = ufficiale
        }
    }

    public init(quotaEntrata: Scalato = .uno, forzeIniziali: [PresidioIniziale] = [],
                quotaRiserva: Scalato? = nil, riservaIniziale: [FormazioneIniziale] = [],
                ufficiali: [UfficialeDiFronte] = [], sogliaDelContrattacco: Scalato? = nil,
                ufficialeDellaRiserva: IdentificatoreDati? = nil) {
        self.quotaEntrata = quotaEntrata; self.forzeIniziali = forzeIniziali
        self.quotaRiserva = quotaRiserva; self.riservaIniziale = riservaIniziale; self.ufficiali = ufficiali
        self.sogliaDelContrattacco = sogliaDelContrattacco; self.ufficialeDellaRiserva = ufficialeDellaRiserva
    }

    enum CodingKeys: String, CodingKey {
        case quotaEntrata = "quota_entrata"
        case forzeIniziali = "forze_iniziali"
        case quotaRiserva = "quota_riserva"
        case riservaIniziale = "riserva_iniziale"
        case ufficiali
        case sogliaDelContrattacco = "soglia_del_contrattacco"
        case ufficialeDellaRiserva = "ufficiale_della_riserva"
    }

    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        quotaEntrata = try c.decode(Scalato.self, forKey: .quotaEntrata)
        forzeIniziali = try c.decodeIfPresent([PresidioIniziale].self, forKey: .forzeIniziali) ?? []
        quotaRiserva = try c.decodeIfPresent(Scalato.self, forKey: .quotaRiserva)
        riservaIniziale = try c.decodeIfPresent([FormazioneIniziale].self, forKey: .riservaIniziale) ?? []
        ufficiali = try c.decodeIfPresent([UfficialeDiFronte].self, forKey: .ufficiali) ?? []
        sogliaDelContrattacco = try c.decodeIfPresent(Scalato.self, forKey: .sogliaDelContrattacco)
        ufficialeDellaRiserva = try c.decodeIfPresent(IdentificatoreDati.self, forKey: .ufficialeDellaRiserva)
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(quotaEntrata, forKey: .quotaEntrata)
        // Omesse quando vuote: i valori che non le dichiarano si ricodificano com'erano.
        if !forzeIniziali.isEmpty { try c.encode(forzeIniziali, forKey: .forzeIniziali) }
        try c.encodeIfPresent(quotaRiserva, forKey: .quotaRiserva)
        if !riservaIniziale.isEmpty { try c.encode(riservaIniziale, forKey: .riservaIniziale) }
        if !ufficiali.isEmpty { try c.encode(ufficiali, forKey: .ufficiali) }
        try c.encodeIfPresent(sogliaDelContrattacco, forKey: .sogliaDelContrattacco)
        try c.encodeIfPresent(ufficialeDellaRiserva, forKey: .ufficialeDellaRiserva)
    }

    /// Lo stesso governo, che comincia con un'altra riserva (incarico 43).
    public func con(riserva: [FormazioneIniziale]) -> ValoriAvversari {
        ValoriAvversari(quotaEntrata: quotaEntrata, forzeIniziali: forzeIniziali, quotaRiserva: quotaRiserva,
                        riservaIniziale: riserva, ufficiali: ufficiali, sogliaDelContrattacco: sogliaDelContrattacco,
                        ufficialeDellaRiserva: ufficialeDellaRiserva)
    }

    /// L'ufficiale del fronte, se i valori lo dichiarano.
    public func ufficiale(del fronte: IdentificatoreDati) -> IdentificatoreDati? {
        ufficiali.first { $0.fronte == fronte }?.ufficiale
    }
}

/// Una formazione con cui il regno avversario comincia, e il fronte che presidia (incarico 36): la
/// stessa forma dichiarativa delle forze iniziali del giocatore, con in più il fronte.
public struct PresidioIniziale: Codable, Hashable, Sendable {
    public let fronte: IdentificatoreDati
    public let formazione: FormazioneIniziale

    public init(fronte: IdentificatoreDati, formazione: FormazioneIniziale) {
        self.fronte = fronte; self.formazione = formazione
    }

    enum CodingKeys: String, CodingKey { case fronte }

    public init(from decoder: any Decoder) throws {
        fronte = try decoder.container(keyedBy: CodingKeys.self).decode(IdentificatoreDati.self, forKey: .fronte)
        formazione = try FormazioneIniziale(from: decoder)
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(fronte, forKey: .fronte)
        try formazione.encode(to: encoder)
    }
}

/// I VALORI DELLE NOTIZIE D'INVERNO (01 §5.9.1.6, §5.9.1.7; decisione del titolare del 4 dicembre 2026;
/// incarico 33). Una notizia dichiara grandezze del regno avversario per INTERVALLI, mai per numeri
/// esatti: il passo dell'intervallo dipende dal livello di precisione, e il livello dai punti che la
/// notizia raccoglie — quanto è avanzato l'inverno e, più in fretta, la penetrazione del fronte, la
/// conquista, la ricognizione e le torri di osservazione di quella campagna.
public struct ValoriNotizie: Codable, Hashable, Sendable {
    /// Un livello di precisione: da quanti punti vale, e con quale passo dichiara ciascuna grandezza —
    /// la MISURA delle forze in armi (nella modalità a sciami, gli atomi) e il numero delle loro UNITÀ
    /// (le formazioni armate). Un passo assente vuol dire che a quel livello la grandezza non si
    /// dichiara affatto. I nomi sono quelli del regno comune alle due modalità (01 §1.2).
    public struct Livello: Codable, Hashable, Sendable {
        public let puntiMinimi: Int
        public let passoMisura: Int
        public let passoUnita: Int?

        public init(puntiMinimi: Int, passoMisura: Int, passoUnita: Int? = nil) {
            self.puntiMinimi = puntiMinimi; self.passoMisura = passoMisura
            self.passoUnita = passoUnita
        }

        enum CodingKeys: String, CodingKey {
            case puntiMinimi = "punti_minimi"
            case passoMisura = "passo_misura"
            case passoUnita = "passo_unita"
        }
    }

    /// I livelli, dal fondo che arriva a chiunque (zero punti) al più preciso.
    public let livelli: [Livello]
    /// I punti che ogni arrivo successivo al primo aggiunge: l'inverno che avanza.
    public let puntiPerArrivo: Int
    /// I punti della penetrazione piena del fronte; una penetrazione parziale ne dà la parte.
    public let puntiPerPenetrazione: Int
    /// I punti della conquista: il quartier generale avversario preso in quella campagna.
    public let puntiPerConquista: Int
    /// I punti per ogni formazione di ricognizione sul fronte alla fine della campagna, fino al massimo.
    public let puntiPerRicognizione: Int
    public let massimoRicognizione: Int
    /// I punti per ogni torre di osservazione posseduta su quel fronte, fino al massimo.
    public let puntiPerTorre: Int
    public let massimoTorri: Int

    public init(livelli: [Livello] = [Livello(puntiMinimi: 0, passoMisura: 2)], puntiPerArrivo: Int = 0,
                puntiPerPenetrazione: Int = 0, puntiPerConquista: Int = 0, puntiPerRicognizione: Int = 0,
                massimoRicognizione: Int = 0, puntiPerTorre: Int = 0, massimoTorri: Int = 0) {
        self.livelli = livelli; self.puntiPerArrivo = puntiPerArrivo
        self.puntiPerPenetrazione = puntiPerPenetrazione; self.puntiPerConquista = puntiPerConquista
        self.puntiPerRicognizione = puntiPerRicognizione; self.massimoRicognizione = massimoRicognizione
        self.puntiPerTorre = puntiPerTorre; self.massimoTorri = massimoTorri
    }

    enum CodingKeys: String, CodingKey {
        case livelli
        case puntiPerArrivo = "punti_per_arrivo"
        case puntiPerPenetrazione = "punti_per_penetrazione"
        case puntiPerConquista = "punti_per_conquista"
        case puntiPerRicognizione = "punti_per_ricognizione"
        case massimoRicognizione = "massimo_ricognizione"
        case puntiPerTorre = "punti_per_torre"
        case massimoTorri = "massimo_torri"
    }

    /// Il passo più piccolo che una notizia possa avere: sotto il due l'intervallo sarebbe un numero
    /// esatto, e una notizia non raggiunge mai la certezza piena (01 §5.9.1.7).
    public static let passoMinimo = 2

    /// Il livello che vale per quei punti, contato da uno: l'ultimo la cui soglia non li supera.
    public func livello(per punti: Int) -> Int {
        max(1, livelli.lastIndex { $0.puntiMinimi <= punti }.map { $0 + 1 } ?? 1)
    }
}

/// LE SCORTE E LE DERRATE (01 §5.5.1.4.1, §5.6.5.2, decisione del titolare del 23 novembre 2026; 03 §4.3.3;
/// incarico 40; RDA-234): la voce che si compra in patria FUORI dall'inverno, con ciò che il riporto ha lasciato.
/// Ciascun acquisto dà, fino all'inverno, dei giorni di viveri in più ai gruppi che lasciano la portata dei propri
/// rifornimenti. Costa in proporzione alle forze in armi, con la formula di ogni voce (00 §13.3): sono loro che
/// mangiano. Non è una risorsa del bilancio e non si custodisce (01 §5.5.1.1, §5.5.1.4). PROVVISORI, nei dati.
public struct ValoriScorte: Codable, Hashable, Sendable {
    /// I giorni di viveri in più che un acquisto dà.
    public let giorniDiViveri: Int
    /// Quante volte si possono comprare in un anno.
    public let massimoPerAnno: Int
    /// Il peso su ciascuna risorsa, per unità di misura delle forze in armi e per la base di quella risorsa.
    public let pesi: [String: Scalato]

    public init(giorniDiViveri: Int, massimoPerAnno: Int, pesi: [String: Scalato]) {
        self.giorniDiViveri = giorniDiViveri; self.massimoPerAnno = massimoPerAnno; self.pesi = pesi
    }

    enum CodingKeys: String, CodingKey {
        case giorniDiViveri = "giorni_di_viveri"
        case massimoPerAnno = "massimo_per_anno"
        case pesi
    }
}

/// I valori del regno caricati e validati (`regno.json`). Tutti provvisori finché una misura o una
/// decisione del titolare non li fissa (`valori-provvisori.md`).
public struct ValoriRegno: Codable, Hashable, Sendable {
    /// Quante giornate dura ciascuna stagione operativa (01 §5.9). L'anno conta tre stagioni
    /// operative uguali e l'inverno, che non ha giornate ma quattro stazioni (01 §5.9.1.1).
    public let giornatePerStagione: Int
    /// La quota di riporto (01 §5.5.1.4, 03 §4.4.1): quanta parte dell'entrata dell'anno può avanzare.
    public let quotaRiporto: Scalato
    /// Le riserve con cui il regno comincia, per risorsa.
    public let dotazioneIniziale: [String: Int]
    /// La rendita di un anno per risorsa: il canale astratto che non si gestisce (01 §1.3.1).
    public let renditaAnnua: [String: Int]
    /// Il premio per ogni battaglia vinta, come coefficiente della rendita (01 §2.6; documento della
    /// modalità a campioni, 8.1).
    public let premioBattagliaVinta: Scalato
    /// Il premio per la campagna vinta, come coefficiente della rendita (01 §2.6).
    public let premioCampagnaVinta: Scalato
    /// La base della leva per unità di misura e per risorsa (00 §13.2): il costo di una voce è la
    /// base moltiplicata per la misura e per il peso della voce.
    public let baseLeva: [String: Int]
    /// Il minimo del costo di una voce su una risorsa che consuma (00 §13.6, 03 §8): il troncamento
    /// non deve mai produrre un costo nullo, che sarebbe un difetto sfruttabile.
    public let costoMinimo: Int
    /// Le voci che si ordinano d'inverno, nell'ordine in cui si elencano.
    public let voci: [VoceDelRegno]
    /// I fronti su cui si può aprire la campagna dell'anno, nell'ordine in cui si offrono.
    public let fronti: [FronteDelRegno]
    /// La fase storica con cui il regno comincia (01 §2.3): decide il nome della moneta (01 §5.5.1.3).
    public let faseIniziale: Fase
    /// Le formazioni con cui il regno comincia, nella modalità a sciami.
    public let forzeIniziali: [FormazioneIniziale]
    /// Quante stazioni dell'inverno vale una stagione operativa (03 §4.4.4): la scala con cui la
    /// durata di un lavoro, contata in stazioni, diventa la stagione in cui è pronto.
    public let stazioniPerStagione: Int
    /// Le linguette dell'inverno, dalla più lunga alla più breve (01 §5.9.1.3).
    public let linguette: [LinguettaDelRegno]
    /// Il mantenimento delle forze (01 §4.14.1).
    public let mantenimento: ValoriMantenimento
    /// I regni avversari: la difficoltà generale (01 §14.1; incarico 33).
    public let avversari: ValoriAvversari
    /// Le notizie d'inverno sugli avversari (01 §5.9.1.7; incarico 33).
    public let notizie: ValoriNotizie
    /// LA CHIAMATA DALLA PATRIA (progetto d'insieme §5.2; incarico 37): quante giornate di viaggio servono a
    /// una formazione tenuta in patria per raggiungere il quartier generale del fronte, dalla giornata in cui
    /// è chiamata. Vale per le due parti: per la riserva che il governo avversario chiama quando la campagna
    /// si apre, e per le formazioni che il giocatore chiama a campagna aperta. Nulle nei valori che non le
    /// dichiarano: allora nessuno può essere chiamato.
    public let giornateDiViaggio: Int?
    /// I NOMI DELLA LISTA CHIUSA CHE RESTANO ALL'AVVERSARIO (01 §5.6.0.4; incarico 37): quanti nomi il regno
    /// del giocatore non prende mai per sé, perché ogni fronte ne abbia per il presidio avversario, per la sua
    /// riserva e per le sue reclute che arrivano a campagna aperta. Le unità del regno sono al più i nomi della
    /// lista meno questi: raggiunto il tetto, le reclute confluiscono nell'ultima formazione armata, e sul
    /// fronte un gruppo non si divide. Nulli nei valori che non li dichiarano: allora il tetto è la lista.
    public let nomiPerLAvversario: Int?
    /// LE REGOLE DEL MONDO (progetto d'insieme §4.3.1; incarico 38). Nulle nei valori che non lo dichiarano.
    public let mondo: ValoriDelMondo?
    /// I LIVELLI DI DIFFICOLTÀ (progetto d'insieme §5.5; incarico 38), nell'ordine in cui si offrono. Vuoti nei
    /// valori che non li dichiarano: allora la quota è quella di `avversari.quota_entrata`.
    public let difficolta: [LivelloDiDifficolta]
    /// Il livello con cui un regno nasce quando chi lo fa nascere non ne indica uno: quello di riferimento,
    /// a cui si tarano i traguardi (progetto d'insieme §5.5). Nullo senza livelli.
    public let difficoltaDiRiferimento: IdentificatoreDati?
    /// LE SCORTE che si comprano fuori dall'inverno (incarico 40). Nulle nei valori che non le dichiarano: allora
    /// non se ne comprano.
    public var scorte: ValoriScorte? = nil
    /// I REGNI CHE VENGONO DOPO IL PRIMO (incarico 42; RDA-253), nell'ordine in cui confinano. Vuoti nei valori che non ne
    /// dichiarano: vinto il primo non resta nessuno, com'era.
    public var altriRegni: [ValoriDellAltroRegno] = []
    /// LA PATRIA, se un avversario può marciarvi (incarico 43; RDA-261). Nulla nei valori che non la dichiarano: nessuno vi va.
    public var patria: FronteDellaPatria? = nil
    /// Gli uomini che servono ai feriti di un gruppo distrutto perché il gruppo si rifaccia (01 §15.2.5.1; incarico 42; chiude
    /// S39f): sotto, li accoglie un'altra formazione armata. Nullo: basta che formino uno sciame, com'era.
    public var uominiPerRifareUnGruppo: Int? = nil
    /// Il regno com'era nei valori prima della quarta edizione (incarico 44; RDA-275): li usa chi rigioca il passato di un
    /// regno nato allora. Nulli dove non sono stati messi da parte; non si codificano.
    public var diPrima: ValoriDiPrima<ValoriRegno>? = nil
    /// LE ACQUISIZIONI (01 §2.8.2; incarico 41). Nulle nei valori che non le dichiarano: allora non se ne comprano.
    public var acquisizioni: ValoriAcquisizioni? = nil
    /// Le opere permanenti (incarico 42). Nulle nei valori che non le dichiarano: allora non se ne costruiscono.
    public var opere: ValoriOpere? = nil
    /// Quante unità il regno del giocatore può tenere, se i valori lo dichiarano.
    public var tettoDelleUnita: Int? { nomiPerLAvversario.map { max(0, nomiDelleUnita.count - $0) } }
    /// I NOMI propri che le unità delle forze ricevono (01 §5.6.0.4): la lista chiusa e ordinata
    /// dei nomi dei gruppi, la stessa del fronte (`nomi-gruppi.json`). Non sta in `regno.json`: la
    /// legge il caricatore dal file che già la contiene, perché esista in un posto solo.
    public var nomiDelleUnita: [IdentificatoreDati] = []
    /// GLI ASSETTI ammessi (`assetti.json`, 01 §4.7), contro cui il caricatore verifica le leve e le forze iniziali,
    /// e con cui gli uomini che rientrano in patria entrano nel totale della loro specie (01 §4.10.2.1; incarico 34).
    /// Non stanno in `regno.json`: li dà il caricatore. Nulli nei valori costruiti a mano dalle prove.
    public var assetti: Assetti? = nil

    public init(giornatePerStagione: Int, quotaRiporto: Scalato, dotazioneIniziale: [String: Int],
                renditaAnnua: [String: Int], premioBattagliaVinta: Scalato, premioCampagnaVinta: Scalato,
                baseLeva: [String: Int], costoMinimo: Int, voci: [VoceDelRegno], fronti: [FronteDelRegno],
                faseIniziale: Fase, forzeIniziali: [FormazioneIniziale],
                stazioniPerStagione: Int = Stagione.stazioniInvernali,
                linguette: [LinguettaDelRegno] = [LinguettaDelRegno(identificatore: "brevi", durataMinima: 1)],
                mantenimento: ValoriMantenimento = ValoriMantenimento(quotaPerMisura: .zero, quotaMinima: 1),
                nomiDelleUnita: [IdentificatoreDati] = [],
                avversari: ValoriAvversari = ValoriAvversari(), notizie: ValoriNotizie = ValoriNotizie(),
                giornateDiViaggio: Int? = nil, nomiPerLAvversario: Int? = nil,
                mondo: ValoriDelMondo? = nil, difficolta: [LivelloDiDifficolta] = [],
                difficoltaDiRiferimento: IdentificatoreDati? = nil) {
        self.mondo = mondo
        self.difficolta = difficolta
        self.difficoltaDiRiferimento = difficoltaDiRiferimento
        self.giornateDiViaggio = giornateDiViaggio
        self.nomiPerLAvversario = nomiPerLAvversario
        self.avversari = avversari
        self.notizie = notizie
        self.stazioniPerStagione = stazioniPerStagione
        self.linguette = linguette
        self.mantenimento = mantenimento
        self.nomiDelleUnita = nomiDelleUnita
        self.giornatePerStagione = giornatePerStagione
        self.quotaRiporto = quotaRiporto
        self.dotazioneIniziale = dotazioneIniziale
        self.renditaAnnua = renditaAnnua
        self.premioBattagliaVinta = premioBattagliaVinta
        self.premioCampagnaVinta = premioCampagnaVinta
        self.baseLeva = baseLeva
        self.costoMinimo = costoMinimo
        self.voci = voci
        self.fronti = fronti
        self.faseIniziale = faseIniziale
        self.forzeIniziali = forzeIniziali
    }

    /// Gli stessi valori, con altri territori e un altro governo: il mondo ridotto a un regno solo.
    init(di altri: ValoriRegno, fronti: [FronteDelRegno], avversari: ValoriAvversari) {
        self = ValoriRegno(giornatePerStagione: altri.giornatePerStagione, quotaRiporto: altri.quotaRiporto,
                           dotazioneIniziale: altri.dotazioneIniziale, renditaAnnua: altri.renditaAnnua,
                           premioBattagliaVinta: altri.premioBattagliaVinta, premioCampagnaVinta: altri.premioCampagnaVinta,
                           baseLeva: altri.baseLeva, costoMinimo: altri.costoMinimo, voci: altri.voci, fronti: fronti,
                           faseIniziale: altri.faseIniziale, forzeIniziali: altri.forzeIniziali,
                           stazioniPerStagione: altri.stazioniPerStagione, linguette: altri.linguette,
                           mantenimento: altri.mantenimento, nomiDelleUnita: altri.nomiDelleUnita, avversari: avversari,
                           notizie: altri.notizie, giornateDiViaggio: altri.giornateDiViaggio,
                           nomiPerLAvversario: altri.nomiPerLAvversario, mondo: altri.mondo, difficolta: altri.difficolta,
                           difficoltaDiRiferimento: altri.difficoltaDiRiferimento)
        scorte = altri.scorte; acquisizioni = altri.acquisizioni; opere = altri.opere; assetti = altri.assetti
        uominiPerRifareUnGruppo = altri.uominiPerRifareUnGruppo
        patria = altri.patria
    }

    enum CodingKeys: String, CodingKey {
        case giornatePerStagione = "giornate_per_stagione"
        case quotaRiporto = "quota_riporto"
        case dotazioneIniziale = "dotazione_iniziale"
        case renditaAnnua = "rendita_annua"
        case premioBattagliaVinta = "premio_battaglia_vinta"
        case premioCampagnaVinta = "premio_campagna_vinta"
        case baseLeva = "base_leva"
        case costoMinimo = "costo_minimo"
        case voci, fronti
        case faseIniziale = "fase_iniziale"
        case forzeIniziali = "forze_iniziali"
        case stazioniPerStagione = "stazioni_per_stagione"
        case linguette, mantenimento, avversari, notizie
        case giornateDiViaggio = "giornate_di_viaggio"
        case nomiPerLAvversario = "nomi_per_l_avversario"
        case mondo, difficolta, scorte, acquisizioni, opere, patria
        case uominiPerRifareUnGruppo = "uomini_per_rifare_un_gruppo"
        case altriRegni = "altri_regni"
        case difficoltaDiRiferimento = "difficolta_di_riferimento"
    }

    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        giornatePerStagione = try c.decode(Int.self, forKey: .giornatePerStagione)
        quotaRiporto = try c.decode(Scalato.self, forKey: .quotaRiporto)
        dotazioneIniziale = try c.decode([String: Int].self, forKey: .dotazioneIniziale)
        renditaAnnua = try c.decode([String: Int].self, forKey: .renditaAnnua)
        premioBattagliaVinta = try c.decode(Scalato.self, forKey: .premioBattagliaVinta)
        premioCampagnaVinta = try c.decode(Scalato.self, forKey: .premioCampagnaVinta)
        baseLeva = try c.decode([String: Int].self, forKey: .baseLeva)
        costoMinimo = try c.decode(Int.self, forKey: .costoMinimo)
        voci = try c.decode([VoceDelRegno].self, forKey: .voci)
        fronti = try c.decode([FronteDelRegno].self, forKey: .fronti)
        faseIniziale = try c.decode(Fase.self, forKey: .faseIniziale)
        forzeIniziali = try c.decode([FormazioneIniziale].self, forKey: .forzeIniziali)
        stazioniPerStagione = try c.decode(Int.self, forKey: .stazioniPerStagione)
        linguette = try c.decode([LinguettaDelRegno].self, forKey: .linguette)
        mantenimento = try c.decode(ValoriMantenimento.self, forKey: .mantenimento)
        avversari = try c.decode(ValoriAvversari.self, forKey: .avversari)
        notizie = try c.decode(ValoriNotizie.self, forKey: .notizie)
        giornateDiViaggio = try c.decodeIfPresent(Int.self, forKey: .giornateDiViaggio)
        nomiPerLAvversario = try c.decodeIfPresent(Int.self, forKey: .nomiPerLAvversario)
        mondo = try c.decodeIfPresent(ValoriDelMondo.self, forKey: .mondo)
        scorte = try c.decodeIfPresent(ValoriScorte.self, forKey: .scorte)
        uominiPerRifareUnGruppo = try c.decodeIfPresent(Int.self, forKey: .uominiPerRifareUnGruppo)
        altriRegni = try c.decodeIfPresent([ValoriDellAltroRegno].self, forKey: .altriRegni) ?? []
        patria = try c.decodeIfPresent(FronteDellaPatria.self, forKey: .patria)
        acquisizioni = try c.decodeIfPresent(ValoriAcquisizioni.self, forKey: .acquisizioni)
        opere = try c.decodeIfPresent(ValoriOpere.self, forKey: .opere)
        difficolta = try c.decodeIfPresent([LivelloDiDifficolta].self, forKey: .difficolta) ?? []
        difficoltaDiRiferimento = try c.decodeIfPresent(IdentificatoreDati.self, forKey: .difficoltaDiRiferimento)
    }

    public func encode(to encoder: any Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(giornatePerStagione, forKey: .giornatePerStagione)
        try c.encode(quotaRiporto, forKey: .quotaRiporto)
        try c.encode(dotazioneIniziale, forKey: .dotazioneIniziale)
        try c.encode(renditaAnnua, forKey: .renditaAnnua)
        try c.encode(premioBattagliaVinta, forKey: .premioBattagliaVinta)
        try c.encode(premioCampagnaVinta, forKey: .premioCampagnaVinta)
        try c.encode(baseLeva, forKey: .baseLeva)
        try c.encode(costoMinimo, forKey: .costoMinimo)
        try c.encode(voci, forKey: .voci)
        try c.encode(fronti, forKey: .fronti)
        try c.encode(faseIniziale, forKey: .faseIniziale)
        try c.encode(forzeIniziali, forKey: .forzeIniziali)
        try c.encode(stazioniPerStagione, forKey: .stazioniPerStagione)
        try c.encode(linguette, forKey: .linguette)
        try c.encode(mantenimento, forKey: .mantenimento)
        try c.encode(avversari, forKey: .avversari)
        try c.encode(notizie, forKey: .notizie)
        try c.encodeIfPresent(giornateDiViaggio, forKey: .giornateDiViaggio)
        try c.encodeIfPresent(nomiPerLAvversario, forKey: .nomiPerLAvversario)
        try c.encodeIfPresent(mondo, forKey: .mondo)
        try c.encodeIfPresent(scorte, forKey: .scorte)
        try c.encodeIfPresent(uominiPerRifareUnGruppo, forKey: .uominiPerRifareUnGruppo)
        if !altriRegni.isEmpty { try c.encode(altriRegni, forKey: .altriRegni) }
        try c.encodeIfPresent(patria, forKey: .patria)
        try c.encodeIfPresent(acquisizioni, forKey: .acquisizioni)
        try c.encodeIfPresent(opere, forKey: .opere)
        // Omessi quando vuoti: i valori che non li dichiarano si ricodificano com'erano.
        if !difficolta.isEmpty { try c.encode(difficolta, forKey: .difficolta) }
        try c.encodeIfPresent(difficoltaDiRiferimento, forKey: .difficoltaDiRiferimento)
    }

    /// IL LIVELLO DI DIFFICOLTÀ con quell'identificatore, se i valori lo dichiarano.
    public func livello(_ identificatore: IdentificatoreDati?) -> LivelloDiDifficolta? {
        identificatore.flatMap { cercato in difficolta.first { $0.identificatore == cercato } }
    }

    /// LA QUOTA DELL'ENTRATA del regno avversario a quel livello di difficoltà (01 §14.1.1): quella del
    /// livello, se esiste; altrimenti quella che i valori dichiarano per gli avversari.
    public func quotaEntrata(alLivello identificatore: IdentificatoreDati?) -> Scalato {
        livello(identificatore)?.quotaEntrata ?? avversari.quotaEntrata
    }

    /// La voce con l'identificatore dato, se esiste.
    public func voce(_ identificatore: IdentificatoreDati) -> VoceDelRegno? {
        voci.first { $0.identificatore == identificatore }
    }

    /// Il fronte con l'identificatore dato, se esiste: un territorio, o la patria.
    public func fronte(_ identificatore: IdentificatoreDati) -> FronteDelRegno? {
        if identificatore == FronteDellaPatria.identificatore { return patria?.fronte }
        return fronti.first { $0.identificatore == identificatore }
            ?? altriRegni.lazy.flatMap(\.fronti).first { $0.identificatore == identificatore }
    }

    /// L'ultima giornata operativa dell'anno: chiusa quella, arriva l'inverno (01 §5.9).
    public var giornateOperative: Int { giornatePerStagione * Stagione.operative.count }

    /// La linguetta in cui sta una voce (01 §5.9.1.3): la prima, dalla più lunga, la cui soglia la
    /// durata della voce raggiunge. Il caricamento garantisce che ne esista sempre una.
    public func linguetta(di voce: VoceDelRegno) -> LinguettaDelRegno {
        linguette.first { voce.durata >= $0.durataMinima } ?? linguette[linguette.count - 1]
    }

    /// Le voci di una linguetta, nell'ordine in cui si elencano: dalla più lunga alla più breve, a
    /// parità di durata nell'ordine del file (RDA-39: nessun secondo criterio).
    public func voci(in linguetta: LinguettaDelRegno) -> [VoceDelRegno] {
        voci.enumerated()
            .filter { self.linguetta(di: $0.element) == linguetta }
            .sorted { $0.element.durata == $1.element.durata ? $0.offset < $1.offset
                                                               : $0.element.durata > $1.element.durata }
            .map(\.element)
    }

    /// La durata più lunga che una voce può avere (03 §4.4.4): ordinata all'ultima stazione deve
    /// essere pronta al più tardi con l'inverno successivo (01 §5.9.1.3).
    public var durataMassima: Int { 1 + Stagione.operative.count * stazioniPerStagione }
}

/// Carica e valida i valori del regno (05 §7.8), con la disciplina degli altri caricatori: schema,
/// tipi, completezza, coerenza; un fallimento è un rapporto a chiavi di testo.
public enum CaricatoreRegno {
    public static let nomeFile = "regno.json"

    /// Il file che contiene la lista chiusa dei nomi (01 §5.6.0.4), la stessa del fronte.
    public static let fileDeiNomi = "nomi-gruppi.json"

    private struct ElencoDeiNomi: Decodable { let chiavi: [IdentificatoreDati] }

    /// - Parameter archetipiNoti: le chiavi degli archetipi validi, contro cui si verificano le
    ///   voci militari e le forze iniziali.
    /// - Parameter miglioramentiNoti: le chiavi dei miglioramenti validi (`miglioramenti.json`).
    /// - Parameter assetti: gli assetti ammessi (`assetti.json`), contro cui si verificano la misura
    ///   delle leve e la ripartizione delle forze iniziali (01 §4.7; incarico 33).
    /// - Parameter mappeNote: gli identificatori delle mappe caricate (`CaricatoreCampagna`), contro cui
    ///   si verifica la mappa di ogni fronte (incarico 36). Nullo, la verifica non si fa: è il caso di
    ///   chi carica il regno senza la campagna.
    public static func carica(da cartella: URL, archetipiNoti: Set<IdentificatoreDati>,
                              miglioramentiNoti: Set<IdentificatoreDati>,
                              assetti: Assetti,
                              mappeNote: Set<IdentificatoreDati>? = nil,
                              ufficialiNoti: Set<IdentificatoreDati>? = nil) throws -> ValoriRegno {
        let url = cartella.appendingPathComponent(nomeFile)
        guard let dati = try? Data(contentsOf: url) else {
            throw ErroreDati(chiave: "errore.dati.file_mancante", file: nomeFile)
        }
        var valori: ValoriRegno
        do { valori = try JSONDecoder().decode(ValoriRegno.self, from: dati) }
        catch { throw ErroreDati(chiave: "errore.dati.file_malformato", file: nomeFile) }
        guard let datiNomi = try? Data(contentsOf: cartella.appendingPathComponent(fileDeiNomi)) else {
            throw ErroreDati(chiave: "errore.dati.file_mancante", file: fileDeiNomi)
        }
        guard let nomi = try? JSONDecoder().decode(ElencoDeiNomi.self, from: datiNomi) else {
            throw ErroreDati(chiave: "errore.dati.file_malformato", file: fileDeiNomi)
        }
        valori.nomiDelleUnita = nomi.chiavi
        valori.assetti = assetti
        try valida(valori, archetipiNoti: archetipiNoti, miglioramentiNoti: miglioramentiNoti, assetti: assetti,
                   mappeNote: mappeNote, ufficialiNoti: ufficialiNoti)
        if let prima = CartellaDiPrima.dentro(cartella) {
            valori.diPrima = ValoriDiPrima(try carica(da: prima, archetipiNoti: archetipiNoti, miglioramentiNoti: miglioramentiNoti,
                                                      assetti: assetti, mappeNote: mappeNote, ufficialiNoti: ufficialiNoti))
        }
        return valori
    }

    static func rifiuto(_ voce: String) -> ErroreDati {
        ErroreDati(chiave: "errore.dati.regno_incoerente", file: nomeFile, voce: voce)
    }

    static func valida(_ valori: ValoriRegno, archetipiNoti: Set<IdentificatoreDati>,
                       miglioramentiNoti: Set<IdentificatoreDati>, assetti: Assetti,
                       mappeNote: Set<IdentificatoreDati>? = nil,
                       ufficialiNoti: Set<IdentificatoreDati>? = nil) throws {
        let risorse = Set(Risorsa.allCases.map(\.rawValue))
        // Il calendario: almeno una giornata per stagione, o l'anno non avrebbe campagna (01 §5.9).
        guard valori.giornatePerStagione >= 1 else { throw rifiuto("giornate_per_stagione") }
        // Il calendario dei lavori: una stagione vale almeno una stazione. Si controlla prima delle
        // voci, perché da questo numero discende la durata massima che una voce può avere: più
        // avanti il rifiuto nominerebbe una voce innocente al posto del valore sbagliato.
        guard valori.stazioniPerStagione >= 1 else { throw rifiuto("stazioni_per_stagione") }
        // La quota di riporto è una proporzione dell'entrata: fra zero e uno (01 §5.5.1.4).
        guard valori.quotaRiporto >= .zero, valori.quotaRiporto <= .uno else { throw rifiuto("quota_riporto") }
        // Dotazione e rendita dichiarano TUTTE e cinque le risorse, mai negative: una risorsa
        // sottintesa sarebbe un valore applicato per omissione (00 §13.1).
        for (nome, mappa) in [("dotazione_iniziale", valori.dotazioneIniziale),
                              ("rendita_annua", valori.renditaAnnua),
                              ("base_leva", valori.baseLeva)] {
            guard Set(mappa.keys) == risorse, mappa.values.allSatisfy({ $0 >= 0 }) else { throw rifiuto(nome) }
        }
        guard valori.premioBattagliaVinta >= .zero, valori.premioCampagnaVinta >= .zero else {
            throw rifiuto("premi")
        }
        guard (valori.uominiPerRifareUnGruppo ?? 1) >= 1 else { throw rifiuto("uomini_per_rifare_un_gruppo") }
        // Il minimo del costo è almeno uno (00 §13.6): sotto, una voce potrebbe non costare nulla.
        guard valori.costoMinimo >= 1 else { throw rifiuto("costo_minimo") }
        // Le voci: identificatori unici; pesi su risorse note e non negativi; almeno un costo vero,
        // perché una voce gratuita sarebbe il difetto sfruttabile di 00 §13.6; effetto coerente.
        guard !valori.voci.isEmpty else { throw rifiuto("voci") }
        var visti = Set<IdentificatoreDati>()
        for voce in valori.voci {
            guard visti.insert(voce.identificatore).inserted else {
                throw ErroreDati(chiave: "errore.dati.identificatore_duplicato", file: nomeFile,
                                 voce: voce.identificatore)
            }
            guard Set(voce.pesi.keys).isSubset(of: risorse),
                  voce.pesi.values.allSatisfy({ $0 >= .zero }) else { throw rifiuto(voce.identificatore) }
            var base = valori.baseLeva
            if case .acquisisci = voce.effetto { base = valori.acquisizioni?.baseCosto ?? [:] }
            if case .costruisci = voce.effetto { base = valori.opere?.baseCosto ?? [:] }
            let costaQualcosa = Risorsa.allCases.contains {
                voce.peso(su: $0) > .zero && (base[$0.rawValue] ?? 0) > 0
            }
            guard costaQualcosa, (voce.effetto.misuraPropria ?? 1) >= 1 else { throw rifiuto(voce.identificatore) }
            // La durata: almeno una stazione, e non oltre quella che, ordinata all'ultima stazione,
            // matura con l'inverno successivo (01 §5.9.1.3: nulla arriva più tardi di così).
            guard voce.durata >= 1, voce.durata <= valori.durataMassima else {
                throw rifiuto(voce.identificatore)
            }
            switch voce.effetto {
            case .reclutaReparto(let archetipo, let atomi):
                guard archetipiNoti.contains(archetipo) else { throw rifiuto(voce.identificatore) }
                // SI RECLUTA PER ASSETTI (01 §4.7, §4.12; incarico 33): una leva dà uno sciame di un
                // assetto ammesso del suo archetipo. Una misura che non è un assetto darebbe reclute
                // che non formano uno sciame intero, cioè resti comprati.
                guard assetti.ammette(atomi, per: archetipo) else { throw rifiuto(voce.identificatore) }
            case .miglioraReparto(let miglioramento), .mantieniMiglioramento(let miglioramento):
                guard miglioramentiNoti.contains(miglioramento) else { throw rifiuto(voce.identificatore) }
                // Ciò che agisce su un reparto esistente matura entro l'inverno (01 §4.13): il
                // reparto parte in primavera già addestrato, a qualunque stazione lo si ordini.
                // Una durata più lunga farebbe maturare il miglioramento a campagna aperta, su un
                // reparto che intanto può essere stato diviso, riunito o perduto.
                guard voce.durata == 1 else { throw rifiuto(voce.identificatore) }
            case .acquisisci:
                // Un'acquisizione è del regno, e vale dalla primavera a qualunque schermata la si ordini (01 §2.6).
                guard voce.durata == 1 else { throw rifiuto(voce.identificatore) }
            case .costruisci:
                // Un'opera ordinata alla prima schermata c'è in primavera (01 §5.14.2): un fronte la trova o non la trova
                // quando si apre, e non la vede spuntare. Chi la ordina più tardi l'avrà l'anno dopo.
                guard voce.durata == Stagione.stazioniInvernali else { throw rifiuto(voce.identificatore) }
            }
        }
        // Ogni miglioramento che si può dare si deve poter mantenere, e viceversa: altrimenti un
        // miglioramento sarebbe permanente, o una voce di mantenimento non avrebbe mai oggetto.
        let dati = Set(valori.voci.compactMap { voce -> IdentificatoreDati? in
            if case .miglioraReparto(let m) = voce.effetto { return m } else { return nil } })
        let mantenuti = Set(valori.voci.compactMap { voce -> IdentificatoreDati? in
            if case .mantieniMiglioramento(let m) = voce.effetto { return m } else { return nil } })
        guard dati == mantenuti else { throw rifiuto("miglioramenti") }
        // Le linguette: almeno una, identificatori unici, soglie decrescenti, e l'ultima a uno,
        // sicché ogni voce cada in una linguetta (01 §5.9.1.3: ciascuna schermata contiene tutto).
        guard !valori.linguette.isEmpty,
              Set(valori.linguette.map(\.identificatore)).count == valori.linguette.count,
              valori.linguette.last?.durataMinima == 1,
              zip(valori.linguette, valori.linguette.dropFirst()).allSatisfy({ $0.durataMinima > $1.durataMinima })
        else { throw rifiuto("linguette") }
        // Il mantenimento: quota non negativa, minimo almeno uno (00 §13.6).
        guard valori.mantenimento.quotaPerMisura >= .zero, valori.mantenimento.quotaMinima >= 1 else {
            throw rifiuto("mantenimento")
        }
        // I regni avversari: la quota dell'entrata è positiva — un avversario senza entrata non è una
        // difficoltà, è un fronte vuoto (01 §14.1).
        guard valori.avversari.quotaEntrata > .zero else { throw rifiuto("avversari") }
        // Le notizie (01 §5.9.1.7): almeno il fondo, che vale da zero punti; soglie crescenti; ogni passo
        // almeno due, perché una notizia non raggiunga mai la certezza piena; passi che non si allargano
        // al crescere del livello, e una grandezza dichiarata a un livello lo è a tutti i successivi.
        let livelli = valori.notizie.livelli
        guard let fondo = livelli.first, fondo.puntiMinimi == 0,
              zip(livelli, livelli.dropFirst()).allSatisfy({ $0.puntiMinimi < $1.puntiMinimi }) else {
            throw rifiuto("notizie.livelli")
        }
        guard livelli.allSatisfy({ $0.passoMisura >= ValoriNotizie.passoMinimo
                                   && ($0.passoUnita ?? ValoriNotizie.passoMinimo) >= ValoriNotizie.passoMinimo }) else {
            throw ErroreDati(chiave: "errore.dati.notizia_certa", file: nomeFile, voce: "notizie.livelli")
        }
        guard zip(livelli, livelli.dropFirst()).allSatisfy({ prima, dopo in
            dopo.passoMisura <= prima.passoMisura
                && (prima.passoUnita == nil
                    || (dopo.passoUnita != nil && dopo.passoUnita! <= prima.passoUnita!))
        }) else { throw rifiuto("notizie.livelli") }
        let pesi = [valori.notizie.puntiPerArrivo, valori.notizie.puntiPerPenetrazione,
                    valori.notizie.puntiPerConquista, valori.notizie.puntiPerRicognizione,
                    valori.notizie.massimoRicognizione, valori.notizie.puntiPerTorre, valori.notizie.massimoTorri]
        guard pesi.allSatisfy({ $0 >= 0 }) else { throw rifiuto("notizie.punti") }
        // I nomi: abbastanza per le formazioni con cui il regno comincia, senza ripetizioni.
        guard Set(valori.nomiDelleUnita).count == valori.nomiDelleUnita.count,
              valori.nomiDelleUnita.count >= valori.forzeIniziali.count else {
            throw ErroreDati(chiave: "errore.dati.nomi_gruppi_incoerenti", file: fileDeiNomi)
        }
        // I fronti: almeno uno, identificatori unici; ciascuno ha la PROPRIA mappa, che nessun altro
        // fronte usa (01 §5.6.9: ogni fronte ha la propria mappa a caselle), e quella mappa esiste.
        guard !valori.fronti.isEmpty,
              Set(valori.fronti.map(\.identificatore)).count == valori.fronti.count,
              Set(valori.fronti.map(\.mappa)).count == valori.fronti.count else {
            throw rifiuto("fronti")
        }
        if let mappeNote {
            for fronte in valori.fronti where !mappeNote.contains(fronte.mappa) {
                throw rifiuto(fronte.mappa)
            }
        }
        // Le forze con cui il regno avversario comincia (RDA-163; incarico 36): se dichiarate, ogni
        // formazione presidia un fronte che esiste, e ciascuna è coerente come quelle del giocatore: reparti
        // con atomi positivi, archetipi noti, ripartizione ammessa. SENZA IL MONDO ogni fronte ha almeno una
        // formazione ARMATA, o la prima campagna su quel fronte non si potrebbe aprire (01 §5.9.1.8.1). COL
        // MONDO quella ragione è caduta, e il rifiuto con lei (incarico 38): il territorio che nessuno difende
        // si prende senza campagna (progetto d'insieme §4.4.1). Nelle corse di bilanciamento dell'incarico 38
        // quello stato non si è mai presentato da sé: la regola è la rete che chiude S35i, e chi scrive i
        // valori può dichiarare un territorio che comincia senza nessuno in armi.
        let presidi = valori.avversari.forzeIniziali
        if !presidi.isEmpty {
            let noti = Set(valori.fronti.map(\.identificatore))
            guard presidi.allSatisfy({ noti.contains($0.fronte) }) else { throw rifiuto("avversari.forze_iniziali") }
            if valori.mondo == nil {
                for fronte in valori.fronti {
                    guard presidi.contains(where: { $0.fronte == fronte.identificatore && $0.formazione.categoria == "armato" })
                    else { throw rifiuto("avversari.forze_iniziali") }
                }
            }
            for presidio in presidi {
                let formazione = presidio.formazione
                guard !formazione.composizione.isEmpty,
                      formazione.composizione.allSatisfy({ $0.atomi >= 1 && archetipiNoti.contains($0.archetipo) })
                else { throw rifiuto("avversari.forze_iniziali") }
                for reparto in formazione.composizione {
                    guard let ripartizione = reparto.ripartizione else { continue }
                    let negliSciami = ripartizione.reduce(0, +)
                    guard let minima = assetti.tagliaMinima(di: reparto.archetipo),
                          ripartizione.allSatisfy({ assetti.ammette($0, per: reparto.archetipo) }),
                          negliSciami <= reparto.atomi, reparto.atomi - negliSciami < minima
                    else { throw rifiuto("avversari.forze_iniziali") }
                }
            }
        }
        // LA DOTTRINA DEL GOVERNO AVVERSARIO E LA CHIAMATA (progetto d'insieme §5.2; incarico 37). La quota
        // della riserva è una parte di ciò che si recluta: fra zero e uno. La riserva iniziale è fatta di
        // formazioni coerenti come le altre. Ogni ufficiale è assegnato a un fronte che esiste, uno per
        // fronte, ed è fra quelli noti. Il viaggio dalla patria dura almeno una giornata.
        if let quota = valori.avversari.quotaRiserva {
            guard quota >= .zero, quota <= .uno else { throw rifiuto("avversari.quota_riserva") }
        }
        for formazione in valori.avversari.riservaIniziale {
            guard !formazione.composizione.isEmpty,
                  formazione.composizione.allSatisfy({ $0.atomi >= 1 && archetipiNoti.contains($0.archetipo) })
            else { throw rifiuto("avversari.riserva_iniziale") }
            for reparto in formazione.composizione {
                guard let ripartizione = reparto.ripartizione else { continue }
                let negliSciami = ripartizione.reduce(0, +)
                guard let minima = assetti.tagliaMinima(di: reparto.archetipo),
                      ripartizione.allSatisfy({ assetti.ammette($0, per: reparto.archetipo) }),
                      negliSciami <= reparto.atomi, reparto.atomi - negliSciami < minima
                else { throw rifiuto("avversari.riserva_iniziale") }
            }
        }
        let comandi = valori.avversari.ufficiali
        if !comandi.isEmpty {
            let noti = Set(valori.fronti.map(\.identificatore))
            guard comandi.allSatisfy({ noti.contains($0.fronte) }),
                  Set(comandi.map(\.fronte)).count == comandi.count else { throw rifiuto("avversari.ufficiali") }
            if let ufficialiNoti {
                guard comandi.allSatisfy({ ufficialiNoti.contains($0.ufficiale) }) else {
                    throw rifiuto("avversari.ufficiali")
                }
            }
        }
        if let viaggio = valori.giornateDiViaggio {
            guard viaggio >= 1 else { throw rifiuto("giornate_di_viaggio") }
        }
        // IL MONDO (progetto d'insieme §4; incarico 38). Se i valori lo dichiarano: almeno un fronte aperto
        // per volta e uno scarto di almeno una giornata; ogni territorio dichiara la propria rendita per
        // tutte e cinque le risorse, mai negativa; c'è una sola capitale; i territori da cui si arriva a un
        // altro esistono e non sono quello stesso; almeno un territorio è di confine, e da un confine si
        // arriva a ogni altro — o un territorio non si potrebbe mai attaccare. Se non lo dichiarano, nessun
        // fronte porta le voci del territorio: sarebbero valori che nessuna regola legge (00 §13.1).
        let territoriali = valori.fronti.filter { $0.genere != nil || $0.accesso != nil || $0.rendita != nil }
        // Le scorte (incarico 40): un acquisto dà almeno un giorno, se ne può fare almeno uno, e costa qualcosa.
        if let scorte = valori.scorte {
            guard scorte.giorniDiViveri >= 1, scorte.massimoPerAnno >= 1, !scorte.pesi.isEmpty,
                  scorte.pesi.allSatisfy({ Risorsa(rawValue: $0.key) != nil && $0.value > .zero
                                           && (valori.baseLeva[$0.key] ?? 0) > 0 }) else { throw rifiuto("scorte") }
        }
        if let mondo = valori.mondo {
            guard mondo.frontiApertiMassimi >= 1 else { throw rifiuto("mondo.fronti_aperti_massimi") }
            guard mondo.scartoMassimoFraIFronti >= 1 else { throw rifiuto("mondo.scarto_massimo_fra_i_fronti") }
            // L'avviso precede il blocco: almeno una giornata prima, e non più dello scarto.
            if let avviso = mondo.avvisoDelloScarto {
                guard avviso >= 1, avviso < mondo.scartoMassimoFraIFronti else { throw rifiuto("mondo.avviso_dello_scarto") }
            }
            // Con l'esito territoriale la campagna vinta non dà più un premio una tantum: alza la rendita
            // (01 §5.5.1.6.1). Un premio dichiarato accanto al mondo si sommerebbe al territorio.
            guard valori.premioCampagnaVinta == .zero else { throw rifiuto("premio_campagna_vinta") }
            let noti = Set(valori.fronti.map(\.identificatore))
            for fronte in valori.fronti {
                guard let rendita = fronte.rendita, Set(rendita.keys) == risorse,
                      rendita.values.allSatisfy({ $0 >= 0 }) else { throw rifiuto("fronti.rendita") }
                guard fronte.daDove.allSatisfy({ noti.contains($0) && $0 != fronte.identificatore }),
                      Set(fronte.daDove).count == fronte.daDove.count else { throw rifiuto("fronti.accesso") }
                // Il genere e l'accesso dicono la stessa cosa: di confine è il territorio a cui si arriva
                // dalla patria, e soltanto quello.
                guard ((fronte.genere ?? .confine) == .confine) == fronte.daDove.isEmpty else {
                    throw rifiuto("fronti.genere")
                }
            }
            guard valori.fronti.filter(\.eLaCapitale).count == 1 else { throw rifiuto("fronti.capitale") }
            var raggiunti = Set(valori.fronti.filter { $0.daDove.isEmpty }.map(\.identificatore))
            guard !raggiunti.isEmpty else { throw rifiuto("fronti.accesso") }
            var cresciuto = true
            while cresciuto {
                cresciuto = false
                for fronte in valori.fronti where !raggiunti.contains(fronte.identificatore)
                    && fronte.daDove.contains(where: raggiunti.contains) {
                    raggiunti.insert(fronte.identificatore)
                    cresciuto = true
                }
            }
            guard raggiunti == noti else { throw rifiuto("fronti.accesso") }
        } else {
            guard territoriali.isEmpty else { throw rifiuto("mondo") }
        }
        // LA DIFFICOLTÀ (progetto d'insieme §5.5; incarico 38): i livelli hanno identificatori unici e una
        // quota positiva, come quella degli avversari; il livello di riferimento è uno di essi, e c'è se e
        // solo se ci sono i livelli.
        guard Set(valori.difficolta.map(\.identificatore)).count == valori.difficolta.count,
              valori.difficolta.allSatisfy({ $0.quotaEntrata > .zero }) else { throw rifiuto("difficolta") }
        guard valori.difficolta.isEmpty == (valori.difficoltaDiRiferimento == nil),
              valori.difficoltaDiRiferimento.map({ riferimento in
                  valori.difficolta.contains { $0.identificatore == riferimento } }) ?? true else {
            throw rifiuto("difficolta_di_riferimento")
        }
        // IL CONTRATTACCO (progetto d'insieme §5.2; incarico 38): la soglia è una quota di ciò che il regno ha
        // in armi, fra zero e uno; chi contrattacca ha una riserva con cui farlo, un mondo in cui i territori
        // cambiano padrone, le giornate di viaggio con cui chi difende accorre, e un ufficiale che comanda la
        // riserva, noto come gli altri.
        if let soglia = valori.avversari.sogliaDelContrattacco {
            guard soglia >= .zero, soglia <= .uno, valori.avversari.quotaRiserva != nil, valori.mondo != nil,
                  valori.giornateDiViaggio != nil, valori.avversari.ufficialeDellaRiserva != nil else {
                throw rifiuto("avversari.soglia_del_contrattacco")
            }
        }
        if let comandante = valori.avversari.ufficialeDellaRiserva, let ufficialiNoti {
            guard ufficialiNoti.contains(comandante) else { throw rifiuto("avversari.ufficiale_della_riserva") }
        }
        // I nomi che restano all'avversario: almeno quanti ne servono al fronte che ne chiede di più — le
        // sue formazioni non armate, un'armata in cui le altre possono confluire, la riserva che arriva riunita
        // e le reclute di ciascuna stagione dopo la primavera —, e non tanti da togliere al regno i nomi delle
        // formazioni con cui comincia.
        if let riservati = valori.nomiPerLAvversario {
            let nonArmate = valori.fronti.map { fronte in
                valori.avversari.forzeIniziali.filter { $0.fronte == fronte.identificatore && $0.formazione.categoria != "armato" }.count
            }.max() ?? 0
            let dellaRiserva = valori.avversari.quotaRiserva == nil && valori.avversari.riservaIniziale.isEmpty ? 0 : 1
            let necessari = nonArmate + 1 + dellaRiserva + (Stagione.operative.count - 1)
            guard riservati >= necessari, valori.nomiDelleUnita.count - riservati >= valori.forzeIniziali.count else {
                throw rifiuto("nomi_per_l_avversario")
            }
        }
        // Le forze iniziali: almeno una formazione armata, o nessuna campagna potrebbe concludersi
        // altrimenti che per annientamento immediato; reparti con atomi positivi e archetipi noti.
        guard valori.forzeIniziali.contains(where: { $0.categoria == "armato" }) else {
            throw rifiuto("forze_iniziali")
        }
        for formazione in valori.forzeIniziali {
            guard !formazione.composizione.isEmpty,
                  formazione.composizione.allSatisfy({ $0.atomi >= 1 && archetipiNoti.contains($0.archetipo) })
            else { throw rifiuto("forze_iniziali") }
            // La ripartizione dichiarata è ammessa dagli assetti (01 §4.8, §4.10), con la sola
            // aritmetica dei documenti: taglie che sono assetti dell'archetipo, non più atomi di quanti
            // il reparto ne ha, e fuori dagli sciami meno atomi di quanti ne vuole l'assetto più piccolo.
            for reparto in formazione.composizione {
                guard let ripartizione = reparto.ripartizione else { continue }
                let negliSciami = ripartizione.reduce(0, +)
                guard let minima = assetti.tagliaMinima(di: reparto.archetipo),
                      ripartizione.allSatisfy({ assetti.ammette($0, per: reparto.archetipo) }),
                      negliSciami <= reparto.atomi, reparto.atomi - negliSciami < minima
                else { throw rifiuto("forze_iniziali") }
            }
        }
        // Le acquisizioni (incarico 41): ciascuna ha la sua voce, e i suoi effetti sono coerenti.
        if let acquisizioni = valori.acquisizioni {
            guard acquisizioni.coerenti(voci: valori.voci, giornateDiViaggio: valori.giornateDiViaggio),
                  Set(acquisizioni.baseCosto.keys).isSubset(of: risorse) else { throw rifiuto("acquisizioni") }
        } else if valori.voci.contains(where: { if case .acquisisci = $0.effetto { return true } else { return false } }) {
            throw rifiuto("acquisizioni")
        }
        // Le opere (incarico 42): ciascuna ha la sua voce.
        if let opere = valori.opere {
            guard opere.coerenti(voci: valori.voci),
                  Set(opere.baseCosto.keys).isSubset(of: risorse) else { throw rifiuto("opere") }
        } else if valori.voci.contains(where: { if case .costruisci = $0.effetto { return true } else { return false } }) {
            throw rifiuto("opere")
        }
        // LA PATRIA (incarico 43; RDA-261): la sua mappa esiste e non è di un territorio; vi si arriva in almeno una giornata, e
        // nessuno vi marcia prima del secondo anno.
        if let patria = valori.patria {
            guard valori.mondo != nil, mappeNote?.contains(patria.mappa) ?? true, patria.giornateDiViaggio >= 1, patria.dallAnno >= 2,
                  patria.soglia >= .zero, patria.soglia <= .uno,
                  !valori.tuttiIFronti.contains(where: { $0.mappa == patria.mappa || $0.identificatore == FronteDellaPatria.identificatore })
            else { throw rifiuto("patria") }
        }
        // I REGNI CHE VENGONO DOPO (incarico 42; RDA-253): ciascuno, da solo, è coerente come il primo; nessun territorio,
        // nessuna mappa e nessun nome si ripete; ciò che attacca è di un regno che viene prima.
        if !valori.altriRegni.isEmpty {
            guard valori.mondo != nil, Set(valori.altriRegni.map(\.identificatore)).count == valori.altriRegni.count else { throw rifiuto("altri_regni") }
            let tutti = valori.tuttiIFronti
            guard Set(tutti.map(\.identificatore)).count == tutti.count, Set(tutti.map(\.mappa)).count == tutti.count else { throw rifiuto("altri_regni") }
            var prima = Set(valori.fronti.map(\.identificatore) + (valori.patria == nil ? [] : [FronteDellaPatria.identificatore]))
            for regno in valori.altriRegni {
                guard Set(regno.attacca).isSubset(of: prima), Set(regno.attacca).count == regno.attacca.count,
                      !regno.avversari.forzeIniziali.isEmpty else { throw rifiuto(regno.identificatore) }
                do {
                    try valida(valori.comeSeFosseIlSolo(regno), archetipiNoti: archetipiNoti, miglioramentiNoti: miglioramentiNoti,
                               assetti: assetti, mappeNote: mappeNote, ufficialiNoti: ufficialiNoti)
                    // Il regno lontano, anche con la riserva di ciascuna delle sue specializzazioni (incarico 43).
                    for voce in regno.specializzazione?.ambiti ?? [] {
                        try valida(ValoriRegno(di: valori, fronti: regno.fronti, avversari: regno.avversari.con(riserva: voce.riserva)),
                                   archetipiNoti: archetipiNoti, miglioramentiNoti: miglioramentiNoti,
                                   assetti: assetti, mappeNote: mappeNote, ufficialiNoti: ufficialiNoti)
                    }
                } catch { throw rifiuto(regno.identificatore) }
                if let specializzazione = regno.specializzazione {
                    guard specializzazione.coerente(con: valori.acquisizioni) else { throw rifiuto(regno.identificatore) }
                }
                prima.formUnion(regno.fronti.map(\.identificatore))
            }
        }
    }
}
