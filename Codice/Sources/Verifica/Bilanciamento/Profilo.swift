import Foundation

/// UN PROFILO DI GIOCATORE SIMULATO (incarico 36): come una persona gioca, dal regno alla battaglia. È un
/// dato, non codice: i profili stanno in `Bilanciamento/profili.json`, fuori dal pacchetto del gioco, e chi
/// ne vuole uno nuovo lo scrive lì. Il codice — `GiocatoreSimulato` — sa soltanto come si traduce ogni
/// voce in un ordine. Le voci sono quelle che il gioco fa scegliere a chi gioca: che cosa reclutare e
/// mantenere, quale fronte aprire, chi tenere in patria, come muoversi in campagna, come combattere; e gli
/// errori di chi gioca ascoltando.
public struct Profilo: Codable, Sendable, Hashable {
    public var identificatore: String
    public var regno: Regno
    public var campagna: Campagna
    public var battaglia: Battaglia
    public var errori: Errori

    // MARK: Il regno

    /// Quale fronte aprire in primavera.
    public enum SceltaDelFronte: String, Codable, Sendable, CaseIterable {
        /// Quello che le ultime notizie danno più debole: il centro dell'intervallo più basso.
        case piuDebole = "piu_debole"
        /// Quello che le notizie danno più forte: chi cerca la battaglia grossa.
        case piuForte = "piu_forte"
        /// Uno diverso ogni anno, a partire da quello che il seme indica: chi non ascolta le notizie.
        case rotazione
        /// Sempre lo stesso, quello che il seme indica.
        case sempreLoStesso = "sempre_lo_stesso"
        /// Uno a sorte ogni anno.
        case aCaso = "a_caso"
    }

    /// Chi resta in patria.
    public enum SceltaDiPatria: String, Codable, Sendable, CaseIterable {
        case nessuno
        /// La formazione non armata resta a casa.
        case nonArmata = "non_armata"
        /// Resta a casa la formazione armata più piccola, se ce ne sono almeno tre: una riserva.
        case riserva
    }

    /// Che cosa reclutare d'inverno.
    public enum SceltaDelleLeve: String, Codable, Sendable, CaseIterable {
        /// Ogni voce che si può pagare, nell'ordine in cui la patria le elenca.
        case tutte
        case leggere, pesanti, cavalleria
        case nessuna
    }

    /// In quale schermata dell'inverno si spende (01 §5.9.1.2): chi impegna tutto subito sceglie sapendo
    /// meno; chi aspetta l'ultima riceve le cose lunghe a campagna aperta.
    public enum QuandoSpende: String, Codable, Sendable, CaseIterable {
        case subito, distribuito, tardi
    }

    /// Se e quando apre un SECONDO FRONTE nello stesso anno (progetto d'insieme §4.3.1; incarico 38).
    public enum SecondoFronte: String, Codable, Sendable, CaseIterable {
        case mai
        /// Insieme al primo, dividendo l'esercito: al secondo fronte va la seconda formazione armata per
        /// numero, al primo tutto il resto.
        case insieme
        /// Dopo che il primo si è concluso, con ciò che ne è rientrato, se restano abbastanza giornate.
        case dopo
    }

    /// Come risponde quando l'avversario apre un fronte contro un suo territorio (progetto d'insieme §4.4.2).
    public enum Difesa: String, Codable, Sendable, CaseIterable {
        /// Vi chiama ogni formazione armata che ha in patria: quell'anno, prima di tutto, difende.
        case tutto
        /// Vi chiama soltanto le formazioni che tiene in patria, e col resto attacca.
        case riserva
        /// Vi chiama quanto basta (incarico 44): dalla formazione più grande in giù, finché non ha un quarto di uomini in più
        /// della riserva di cui parlano le notizie; col resto attacca.
        case quantoBasta = "quanto_basta"
        /// Non vi manda nessuno: il territorio cade.
        case mai
    }

    /// Quando chiama dalla patria, su un fronte che ha aperto, le formazioni armate che vi ha tenuto
    /// (progetto d'insieme §5.2).
    public enum Chiamata: String, Codable, Sendable, CaseIterable {
        case mai
        /// Appena il fronte è aperto: arrivano dopo le giornate di viaggio, come la riserva avversaria.
        case subito
        /// Quando su quel fronte perde una battaglia.
        case dopoUnaSconfitta = "dopo_una_sconfitta"
    }

    /// Che cosa fa nell'anno in cui ha in armi le SOLE RECLUTE dell'ultimo inverno: l'anno dopo un esercito
    /// perduto (incarico 39; RDA-224). Dalla build 39 il gioco lascia aprire il fronte con le reclute pronte.
    public enum ConLeReclute: String, Codable, Sendable, CaseIterable {
        /// Apre il fronte comunque, con ciò che ha.
        case apre
        /// Lo apre soltanto se ciò che parte regge il confronto con ciò che le notizie dicono del presidio
        /// (`forzaConLeReclute`); altrimenti passa l'anno a ricostruire.
        case inForze = "in_forze"
        /// Non apre: passa l'anno a ricostruire, com'era obbligato a fare fino alla build 38.
        case attende
    }

    public struct Regno: Codable, Sendable, Hashable {
        public var fronte: SceltaDelFronte
        public var inPatria: SceltaDiPatria
        public var leve: SceltaDelleLeve
        public var quandoSpende: QuandoSpende
        /// Ordina l'addestramento mirato di un reparto, quando può.
        public var addestra: Bool
        /// Paga il mantenimento dei miglioramenti che ha: chi non lo paga li perde (01 §4.14).
        public var mantiene: Bool
        /// Le scelte del mondo (incarico 38). Nulle nei profili scritti prima: nessun secondo fronte, difesa
        /// con tutto, nessuna chiamata.
        public var secondoFronte: SecondoFronte?
        public var difesa: Difesa?
        public var chiamata: Chiamata?
        /// Quante giornate devono restare all'anno perché apra un altro fronte dopo il primo. Nullo: trenta.
        public var giornatePerUnAltroFronte: Int?
        /// Con quante forze apre un altro fronte dopo il primo: ciò che parte, in millesimi di ciò che le notizie
        /// dicono del presidio di quel territorio (il centro dell'intervallo). Nullo: lo apre comunque.
        public var forzaPerUnAltroFronte: Int?
        /// Il livello di difficoltà con cui gioca; nullo: quello di riferimento dei valori.
        public var difficolta: String?
        /// Che cosa fa l'anno in cui ha le sole reclute (incarico 39). Nullo: apre.
        public var conLeReclute: ConLeReclute?
        /// Per chi apre «in forze» con le sole reclute: ciò che parte, in millesimi del centro dell'intervallo
        /// che le notizie danno del presidio. Nullo: mille, cioè almeno quanto il presidio.
        public var forzaConLeReclute: Int?
        /// Quante volte compra scorte e derrate in primavera, prima di aprire i fronti, se può (01 §5.6.5.2; incarico
        /// 40). Nullo: mai.
        public var scorte: Int?
        /// LE ACQUISIZIONI che compra (01 §2.6; incarico 41), nell'ordine in cui le vuole: una per inverno, nella prima
        /// schermata, se dopo gli resta il denaro di `denaroPerLeLeve`. Nullo o vuoto: nessuna.
        public var acquisisce: [String]?
        public var denaroPerLeLeve: Int?
        /// COSTRUISCE una fortezza per inverno (01 §5.14; incarico 42) sul primo territorio suo che non ne ha, nella prima
        /// schermata, se dopo gli resta quel denaro. Nullo: mai.
        public var costruisce: Bool?

        public var comeApreIlSecondoFronte: SecondoFronte { secondoFronte ?? .mai }
        public var comeDifende: Difesa { difesa ?? .tutto }
        public var quandoChiama: Chiamata { chiamata ?? .mai }
        public var giornateCheDevonoRestare: Int { giornatePerUnAltroFronte ?? 30 }
        public var cheFaConLeReclute: ConLeReclute { conLeReclute ?? .apre }
        public var forzaCheServeConLeReclute: Int { forzaConLeReclute ?? 1000 }
    }

    // MARK: La campagna

    /// Come muove i gruppi armati.
    public enum Condotta: String, Codable, Sendable, CaseIterable {
        /// Per la via più breve in giornate verso il quartier generale avversario.
        case dritta
        /// Verso il quartier generale avversario girando attorno alle formazioni che vede.
        case aggira
        /// Resta attorno al proprio quartier generale, e combatte chi viene.
        case difende
        /// A SPECCHIO: ogni gruppo del giocatore è mosso dalla condotta dell'avversario del gioco
        /// (`CondottaAvversaria`), con ciò che il giocatore sa. Non è una persona: è il metro con cui si
        /// misura se un fronte è vinto o perso in partenza, perché toglie dal confronto l'abilità.
        case specchio
    }

    /// Il valore della forzatura che non compra nessuna acquisizione.
    public static let nessunaAcquisizione = "nessuna"

    /// Che cosa fa un gruppo che ha finito i viveri oltre la portata dei propri rifornimenti (01 §5.6.5;
    /// incarico 39).
    public enum SenzaViveri: String, Codable, Sendable, CaseIterable {
        /// Al primo giorno senza provviste si ferma a raccogliere: una giornata di sosta.
        case raccoglie
        /// Prosegue come se nulla fosse, finché la sosta non gli è imposta.
        case prosegue
    }

    public struct Campagna: Codable, Sendable, Hashable {
        public var condotta: Condotta
        /// Arrivato accanto al quartier generale avversario vi entra. Falso: si ferma accanto e aspetta.
        public var entra: Bool
        /// Non entra in una casella dove vede una formazione armata, salvo il quartier generale avversario.
        public var evita: Bool
        /// Quante formazioni armate lascia sul proprio quartier generale.
        public var guardie: Int
        /// Quanti gruppi armati vuole avere da muovere: finché ne ha di più riunisce i due vicini più
        /// piccoli (01 §5.6.0.3), come fa chi non vuole dare dieci ordini al giorno. Nullo: non riunisce mai.
        public var armate: Int?
        /// Se il proprio quartier generale è occupato, torna a riprenderlo.
        public var riprende: Bool
        /// Richiama l'esercito in patria quando gli atomi armati sul fronte scendono sotto questa quota,
        /// in millesimi, di quelli con cui la campagna è cominciata. Nullo: non si ritira mai.
        public var ritirata: Int?
        /// Il primo giorno riordina gli assetti di un gruppo in sciami più grandi (01 §4.8).
        public var riordina: Bool
        /// La ricognizione esplora; altrimenti presidia.
        public var esplora: Bool
        /// Si apposta quando vede una formazione armata nella casella accanto e non marcia.
        public var imbosca: Bool
        /// In millesimi: la giornata in cui un gruppo che avanzerebbe resta dov'è. Senza, le partite con
        /// le stesse forze sarebbero una sola.
        public var esitazione: Int
        /// Dà ordini soltanto nelle prime giornate della campagna, e le altre le chiude col comando: il
        /// tester dell'incarico 34. Nullo: ordini ogni giornata.
        public var giornateDiOrdini: Int?
        /// Quante formazioni armate lascia sul proprio quartier generale quando DIFENDE un territorio che
        /// l'avversario attacca (progetto d'insieme §4.4.2, §5.2; incarico 38). Nullo: quante ne lascia quando
        /// attacca (`guardie`). Sul fronte che l'avversario ha aperto il gioco dice che il nemico marcia sul
        /// quartier generale: chi attaccando non lascia guardie può volerne una qui, ed è una scelta del profilo.
        public var guardieInDifesa: Int? = nil
        /// Che cosa fa chi ha finito i viveri (incarico 39). Nullo: raccoglie.
        public var senzaViveri: SenzaViveri? = nil
        /// Come muove quando DIFENDE un territorio che l'avversario attacca (incarico 40). Nullo: come quando
        /// attacca, cioè va a cercare il campo dell'avversario. «difende» è chi, nel dubbio, resta attorno al
        /// proprio quartier generale: il modo in cui il tester ha giocato il contrattacco della build 39.
        public var condottaInDifesa: Condotta? = nil
        /// Come muove quando è la patria a essere attaccata (incarico 44; S41d). Nullo: come su ogni fronte di difesa.
        public var condottaInPatria: Condotta? = nil

        public var cheFaSenzaViveri: SenzaViveri { senzaViveri ?? .raccoglie }
        /// Quando FORZA LA MARCIA (01 §5.6.4; incarico 41), se lo scatto costa più di una giornata e il gruppo può:
        /// mai; soltanto per riprendere il proprio quartier generale occupato; o sempre, e riposa quando è al tetto e
        /// non vede nessuno accanto. Nullo: mai.
        public var forza: Forza? = nil
        public enum Forza: String, Codable, Sendable, CaseIterable {
            case mai, perRiprendere = "per_riprendere", sempre
        }
        /// Chi resta fermo RINFORZA LA POSTAZIONE, la prima volta che può (01 §5.14.1; incarico 42). Nullo: no.
        public var rinforza: Bool? = nil
        /// Quando difende un territorio che ha la sua fortezza, vi tiene dentro il gruppo più numeroso che non è di guardia
        /// al quartier generale (01 §5.14.3.1; incarico 42). Nullo: no, la tiene la sola guarnigione.
        public var presidiaLaFortezza: Bool? = nil
        /// BLOCCA la fortezza avversaria invece di assaltarla (01 §8b.5): le sta accanto, e aspetta che la guarnigione esca.
        /// Nullo: l'assalta appena vi arriva.
        public var blocca: Bool? = nil
        /// Torna a coprire il proprio quartier generale quando sente che una formazione armata vi si avvicina (incarico 44).
        public var previene: Bool? = nil
    }

    // MARK: La battaglia

    public enum Stile: String, Codable, Sendable, CaseIterable {
        /// Il tattico del gioco: concentra, ingaggia appena può.
        case tattico
        /// Manovra: cerca il due contro uno e non offre per prima la fanteria pesante.
        case manovriero
    }

    public struct Battaglia: Codable, Sendable, Hashable {
        public var stile: Stile
        /// A quale quota di perdite, in millesimi delle forze impiegate, dichiara la resa. Nullo: come
        /// l'ufficiale del gioco. Zero: mai, combatte fino in fondo.
        public var resaAllePerdite: Int?
    }

    // MARK: Gli errori di chi gioca ascoltando

    /// Tutti in millesimi: quante volte su mille l'errore accade quando può accadere.
    public struct Errori: Codable, Sendable, Hashable {
        /// Un gruppo in attesa non riceve l'ordine: chi ascolta non lo ha ritrovato, e chiude la giornata
        /// col comando, che lo lascia fermo.
        public var gruppoDimenticato: Int
        /// La marcia va in un'altra delle caselle raggiungibili: una casella capita male.
        public var casellaSbagliata: Int
        /// Tratta come libera una casella in cui vede una formazione armata: non l'ha sentita.
        public var avversarioNonVisto: Int
        /// Per giornata: non si accorge che il proprio quartier generale è occupato.
        public var occupazioneNonSentita: Int
        /// Per anno: sceglie il fronte senza le notizie, a rotazione.
        public var notizieNonAscoltate: Int
        /// Per inverno: ordina soltanto nella prima schermata, e le altre le attraversa.
        public var invernoInterrotto: Int

        public static let nessuno = Errori(gruppoDimenticato: 0, casellaSbagliata: 0, avversarioNonVisto: 0,
                                           occupazioneNonSentita: 0, notizieNonAscoltate: 0, invernoInterrotto: 0)
    }

    // MARK: Le forzature

    /// Applica una forzatura: la voce indicata prende il valore dato. Falso se il punto non riconosce il
    /// valore, e allora il profilo resta com'è: chi legge il piano lo rifiuta prima di correre.
    public mutating func forza(_ punto: Forzatura.Punto, _ valore: String) -> Bool {
        switch punto {
        case .fronte:
            // Un criterio di scelta, oppure l'identificatore di un fronte, che vale per sé.
            if let scelta = SceltaDelFronte(rawValue: valore) { regno.fronte = scelta }
            return true
        case .patria:
            guard let scelta = SceltaDiPatria(rawValue: valore) else { return false }
            regno.inPatria = scelta
        case .leve:
            guard let scelta = SceltaDelleLeve(rawValue: valore) else { return false }
            regno.leve = scelta
        case .quandoSpende:
            guard let scelta = QuandoSpende(rawValue: valore) else { return false }
            regno.quandoSpende = scelta
        case .addestra:
            guard let scelta = Bool(valore) else { return false }
            regno.addestra = scelta
        case .mantiene:
            guard let scelta = Bool(valore) else { return false }
            regno.mantiene = scelta
        case .secondoFronte:
            guard let scelta = SecondoFronte(rawValue: valore) else { return false }
            regno.secondoFronte = scelta
        case .difesa:
            guard let scelta = Difesa(rawValue: valore) else { return false }
            regno.difesa = scelta
        case .chiamata:
            guard let scelta = Chiamata(rawValue: valore) else { return false }
            regno.chiamata = scelta
        case .forzaPerUnAltroFronte:
            guard let millesimi = Int(valore), millesimi >= 0 else { return false }
            regno.forzaPerUnAltroFronte = millesimi == 0 ? nil : millesimi
        case .difficolta:
            // L'identificatore di un livello dei valori: lo verifica chi fa nascere il regno.
            regno.difficolta = valore
        case .conLeReclute:
            guard let scelta = ConLeReclute(rawValue: valore) else { return false }
            regno.conLeReclute = scelta
        case .senzaViveri:
            guard let scelta = SenzaViveri(rawValue: valore) else { return false }
            campagna.senzaViveri = scelta
        case .acquisisce:
            // «nessuna», oppure gli identificatori nell'ordine in cui le vuole, separati da una virgola.
            regno.acquisisce = valore == Self.nessunaAcquisizione ? [] : valore.split(separator: ",").map(String.init)
        case .rinforza:
            guard let scelta = Bool(valore) else { return false }
            campagna.rinforza = scelta
        case .costruisce:
            guard let scelta = Bool(valore) else { return false }
            regno.costruisce = scelta
        case .presidiaLaFortezza:
            guard let scelta = Bool(valore) else { return false }
            campagna.presidiaLaFortezza = scelta
        case .blocca:
            guard let scelta = Bool(valore) else { return false }
            campagna.blocca = scelta
        case .forza:
            guard let scelta = Campagna.Forza(rawValue: valore) else { return false }
            campagna.forza = scelta
        case .condotta:
            guard let scelta = Condotta(rawValue: valore) else { return false }
            campagna.condotta = scelta
        case .scorte:
            guard let volte = Int(valore), volte >= 0 else { return false }
            regno.scorte = volte
        case .condottaInDifesa:
            guard let scelta = Condotta(rawValue: valore) else { return false }
            campagna.condottaInDifesa = scelta
        case .condottaInPatria:
            guard let scelta = Condotta(rawValue: valore) else { return false }
            campagna.condottaInPatria = scelta
        case .previene:
            guard let scelta = Bool(valore) else { return false }
            campagna.previene = scelta
        case .entra:
            guard let scelta = Bool(valore) else { return false }
            campagna.entra = scelta
        case .evita:
            guard let scelta = Bool(valore) else { return false }
            campagna.evita = scelta
        case .guardie:
            guard let scelta = Int(valore), scelta >= 0 else { return false }
            campagna.guardie = scelta
        case .guardieInDifesa:
            guard let scelta = Int(valore), scelta >= 0 else { return false }
            campagna.guardieInDifesa = scelta
        case .riprende:
            guard let scelta = Bool(valore) else { return false }
            campagna.riprende = scelta
        case .armate:
            guard let scelta = Int(valore), scelta >= 0 else { return false }
            campagna.armate = scelta == 0 ? nil : scelta
        case .ritirata:
            guard let scelta = Int(valore), scelta >= 0 else { return false }
            campagna.ritirata = scelta == 0 ? nil : scelta
        case .riordina:
            guard let scelta = Bool(valore) else { return false }
            campagna.riordina = scelta
        case .stile:
            guard let scelta = Stile(rawValue: valore) else { return false }
            battaglia.stile = scelta
        case .resa:
            // «di_serie», oppure i millesimi di perdite a cui dichiara la resa; zero è mai.
            if valore == Forzatura.resaDiSerie { battaglia.resaAllePerdite = nil; return true }
            guard let scelta = Int(valore), scelta >= 0 else { return false }
            battaglia.resaAllePerdite = scelta
        }
        return true
    }
}

/// UNA SCELTA FORZATA in un bivio (incarico 36): in quel punto, in quell'anno — o in tutti, se l'anno
/// manca —, il giocatore simulato fa ciò che il ramo dice e non ciò che il suo profilo farebbe. Tutto il
/// resto è il suo profilo, col suo seme.
public struct Forzatura: Codable, Sendable, Hashable {
    public enum Punto: String, Codable, Sendable, CaseIterable {
        case fronte, patria, leve
        case quandoSpende = "quando_spende"
        case addestra, mantiene, condotta, entra, evita, guardie, riprende, armate, ritirata, riordina, stile, resa
        case secondoFronte = "secondo_fronte"
        case difesa, chiamata, difficolta
        case forzaPerUnAltroFronte = "forza_per_un_altro_fronte"
        case guardieInDifesa = "guardie_in_difesa"
        case conLeReclute = "con_le_reclute"
        case senzaViveri = "senza_viveri"
        case condottaInDifesa = "condotta_in_difesa"
        case condottaInPatria = "condotta_in_patria"
        case scorte, forza, acquisisce, rinforza, costruisce, blocca, previene
        case presidiaLaFortezza = "presidia_la_fortezza"
    }
    /// Il valore che riporta la resa a quella dell'ufficiale del gioco.
    public static let resaDiSerie = "di_serie"

    public var punto: Punto
    public var anno: Int?
    public var valore: String

    public init(punto: Punto, anno: Int? = nil, valore: String) {
        self.punto = punto; self.anno = anno; self.valore = valore
    }

    public func vale(nell anno: Int) -> Bool { self.anno == nil || self.anno == anno }
}

/// UN RAMO di un bivio: il suo nome e le scelte che forza.
public struct Ramo: Codable, Sendable, Hashable {
    public var identificatore: String
    public var forzature: [Forzatura]
}

/// UN BIVIO (incarico 36): la stessa corsa — stesso profilo, stesso seme — giocata una volta per ramo. Fino
/// all'anno della prima forzatura i rami sono la stessa storia, riga per riga; da lì in poi differiscono
/// per la sola scelta forzata e per ciò che ne discende.
public struct Bivio: Codable, Sendable, Hashable {
    public var identificatore: String
    /// I profili su cui il bivio si gioca; vuoto: tutti quelli del piano.
    public var profili: [String]
    /// Quanti semi; nullo: quelli del piano.
    public var semi: Int?
    /// Quanti anni dura la corsa; nullo: quelli del piano. Con `regni` è la partita lunga (incarico 42).
    public var anni: Int? = nil
    /// A quanti regni vinti la corsa si ferma; nullo: al primo.
    public var regni: Int? = nil
    public var rami: [Ramo]
}

/// UNA VARIANTE DI LABORATORIO (incarico 36): una trasformazione che lo strumento applica a ciò che il gioco
/// gli dà — lo scenario della campagna dell'anno — prima di giocarlo. Sta nello strumento e non nel gioco:
/// serve a misurare una regola diversa senza copie di laboratorio del Motore, e a ritrovare un difetto già
/// corretto.
public enum Variante: String, Codable, Sendable, CaseIterable {
    /// L'apertura com'era fino alla build 35: le formazioni avversarie prendono posto nell'ordine in cui il
    /// loro regno le tiene in elenco, sicché sul quartier generale può cominciare la ricognizione (S32a).
    case aperturaInOrdineDElenco = "apertura_in_ordine_d_elenco"
    /// LE REGOLE DI PRIMA (incarico 37): la campagna nasce come nasceva fino alla build 36 — senza l'edizione
    /// delle regole, senza l'ufficiale e senza la riserva che accorre —, sicché l'avversario muove con la
    /// condotta a pesi, il presidio lascia il quartier generale, e chi aspetta non combatte. È ciò che il
    /// gioco stesso fa di una campagna nata prima; qui serve a ritrovare i difetti che lo stratega ha tolto.
    case regoleDiPrima = "regole_di_prima"
    /// LE RECLUTE CHE NON APRONO (incarico 39): l'anno in cui il regno ha in armi, da mandare, le sole reclute
    /// dell'ultimo inverno nessun fronte si apre, qualunque cosa il profilo vorrebbe: è ciò che il gioco imponeva
    /// fino alla build 38 (S36i). Serve a ritrovare il difetto che RDA-224 ha tolto.
    case recluteCheNonAprono = "reclute_che_non_aprono"
    /// LE REGOLE DELLA BUILD 39 (incarico 40): il fronte nasce con la terza edizione delle regole di campagna, come
    /// il gioco stesso prosegue un fronte nato allora. Il governo avversario non richiama il contrattacco battuto, e
    /// lo stratega non ricorda l'ultimo passo dei suoi gruppi: serve a ritrovare S37h e S37i.
    case regoleDellaBuild39 = "regole_della_build_39"
}

/// IL PIANO DELLE CORSE (incarico 36): quali profili, quanti semi, quanti anni, quali bivi, quali varianti.
/// Sta in `Bilanciamento/piano.json`; la linea di base è il rapporto di questo piano.
public struct Piano: Codable, Sendable, Hashable {
    public var anni: Int
    public var semi: Int
    /// I profili del tronco; vuoto: tutti quelli del file dei profili.
    public var profili: [String]
    public var bivi: [Bivio]
    public var varianti: [Variante]

    public init(anni: Int, semi: Int, profili: [String] = [], bivi: [Bivio] = [], varianti: [Variante] = []) {
        self.anni = anni; self.semi = semi; self.profili = profili; self.bivi = bivi; self.varianti = varianti
    }

    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        anni = try c.decode(Int.self, forKey: .anni)
        semi = try c.decode(Int.self, forKey: .semi)
        profili = try c.decodeIfPresent([String].self, forKey: .profili) ?? []
        bivi = try c.decodeIfPresent([Bivio].self, forKey: .bivi) ?? []
        varianti = try c.decodeIfPresent([Variante].self, forKey: .varianti) ?? []
    }
}

/// La lettura dei file del bilanciamento: chiavi con il trattino basso, come ogni file di dati del progetto.
public enum FileDelBilanciamento {
    public enum Errore: Error, Equatable {
        case acquisizioneIgnota(String)
        case profiloIgnoto(String)
        case profiloDuplicato(String)
        case forzaturaNonValida(bivio: String, ramo: String, punto: String, valore: String)
        case pianoVuoto
    }

    static var decodificatore: JSONDecoder {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }

    public static func profili(da url: URL) throws -> [Profilo] {
        let profili = try decodificatore.decode([Profilo].self, from: Data(contentsOf: url))
        var visti = Set<String>()
        for profilo in profili {
            guard visti.insert(profilo.identificatore).inserted else {
                throw Errore.profiloDuplicato(profilo.identificatore)
            }
        }
        return profili
    }

    /// Il piano, verificato contro i profili e contro i fronti: ogni profilo nominato esiste, ogni
    /// forzatura ha un valore che il suo punto riconosce, e il piano ha qualcosa da correre.
    public static func piano(da url: URL, profili: [Profilo], fronti: [String]) throws -> Piano {
        let piano = try decodificatore.decode(Piano.self, from: Data(contentsOf: url))
        try verifica(piano, profili: profili, fronti: fronti)
        return piano
    }

    public static func verifica(_ piano: Piano, profili: [Profilo], fronti: [String]) throws {
        guard piano.anni >= 1, piano.semi >= 1 else { throw Errore.pianoVuoto }
        let noti = Set(profili.map(\.identificatore))
        for nome in piano.profili + piano.bivi.flatMap(\.profili) where !noti.contains(nome) {
            throw Errore.profiloIgnoto(nome)
        }
        guard let campione = profili.first else { throw Errore.pianoVuoto }
        for bivio in piano.bivi {
            for ramo in bivio.rami {
                for forzatura in ramo.forzature {
                    var prova = campione
                    var riconosciuta = prova.forza(forzatura.punto, forzatura.valore)
                    if forzatura.punto == .fronte {
                        riconosciuta = Profilo.SceltaDelFronte(rawValue: forzatura.valore) != nil
                            || fronti.contains(forzatura.valore)
                    }
                    guard riconosciuta, (forzatura.anno ?? 1) >= 1 else {
                        throw Errore.forzaturaNonValida(bivio: bivio.identificatore, ramo: ramo.identificatore,
                                                        punto: forzatura.punto.rawValue, valore: forzatura.valore)
                    }
                }
            }
        }
    }
}
