import Foundation
import Dati

/// Le REGOLE con cui una campagna nasce (incarico 32), quando ne dichiara: quelle che i dati possono
/// cambiare, e che una campagna in corso deve conservare com'erano alla sua nascita, perché il giornale
/// si rigiochi identico (00 §15). Le dichiara il regno alla campagna dell'anno. Nulle nelle campagne di
/// prova e in quelle nate prima della build 33, che continuano senza la presa del quartier generale e
/// con la casella d'arrivo di prima.
public struct RegoleDiCampagna: Hashable, Codable, Sendable {
    /// Le giornate di fila che un gruppo armato deve tenere un quartier generale dell'altra parte,
    /// senza esserne scacciato, perché sia preso (01 §5.18.3).
    public let giornatePerLaPresa: Int
    /// L'EDIZIONE delle regole con cui la campagna è nata (progetto d'insieme §7, §8.2; incarico 37). Nulla
    /// nelle campagne nate fino alla build 36, che proseguono con le regole di allora (00 §15): la condotta
    /// avversaria a pesi, il fronte al giocatore quando nessuna delle due parti ha più gruppi armati, il
    /// taglio che vale anche attorno al proprio quartier generale. Dalla seconda: lo stratega di fronte, il
    /// fronte a chi ha vinto la battaglia che ha lasciato le due parti senza gruppi armati, il quartier
    /// generale che rifornisce chi gli sta attorno, gli arrivi dalla patria per le due parti.
    public let edizione: Int?
    /// L'UFFICIALE avversario che comanda il fronte (progetto d'insieme §5.4): l'identificatore fra quelli
    /// dei valori. È lo stratega del fronte e il tattico delle sue battaglie. Nullo: nessun ufficiale
    /// dichiarato, e l'avversario muove con la condotta a pesi.
    public let ufficiale: IdentificatoreDati?
    /// CHI HA APERTO IL FRONTE, cioè chi attacca (progetto d'insieme §4.4.2, §5.2, §5.3; incarico 38). Nullo
    /// per il fronte che apre il giocatore, com'erano tutti fino alla build 37, e allora omesso dalla
    /// codifica. Quando è l'avversario — il contrattacco contro un territorio preso — il fronte può nascere
    /// senza alcun gruppo del giocatore, che vi manda le formazioni dalla patria; e lo stratega avversario
    /// vi ha il compito dell'offensiva, qualunque sia la fama dell'ufficiale.
    public let attaccante: Parte?
    /// I GIORNI DI VIVERI IN PIÙ delle scorte che il regno del giocatore ha comprato prima che il fronte nascesse
    /// (01 §5.6.5.2; incarico 40). Nulli — e allora omessi dalla codifica — se non ne ha comprate.
    public let scorte: Int?
    /// IL SEME DEL METEO del fronte (01 §12.2.1; 05 §2.10; incarico 41): lo fornisce chi fa nascere il fronte. Nullo —
    /// e allora omesso — dove non piove mai: nei fronti di prova, e nei fronti nati prima della quinta edizione.
    public let semeDelMeteo: UInt64?
    /// I giorni di viveri in più che le acquisizioni del regno avversario danno ai suoi (incarico 41). Nulli, e omessi,
    /// se non ne ha.
    public let viveriAvversari: Int?
    /// Vero se il fronte è la PATRIA del giocatore (incarico 43; RDA-261): non si richiama un esercito che è già a casa.
    /// Nullo, e omesso, per ogni altro fronte.
    public let inPatria: Bool?

    /// L'edizione con cui nascono le campagne di oggi. La terza (incarico 39): i viveri oltre la portata della
    /// catena, la privazione che pesa in battaglia, chi si divide o si riunisce porta con sé la fame, e le
    /// mosse dell'ufficiale dette col loro senso. La quarta (incarico 40): il governo avversario richiama
    /// l'esercito che ha contrattaccato ed è stato battuto, lo stratega ricorda l'ultimo passo dei suoi gruppi e
    /// non ripensa due volte, le mosse dell'ufficiale dicono il verso soltanto quando riguarda chi ascolta, e le
    /// scorte comprate in patria allungano l'autonomia. La quinta (incarico 41): l'avversario decide su ciò che
    /// sapeva all'apertura della giornata, e chi si mette in agguato è nascosto dalla giornata dopo, finché
    /// rinnova l'ordine; e il meteo, con la sua previsione. La sesta (incarico 42): le postazioni rinforzate. La settima
    /// (incarico 43): le macchine si logorano e si guastano.
    public static let edizioneCorrente = 8

    public init(giornatePerLaPresa: Int, edizione: Int? = nil, ufficiale: IdentificatoreDati? = nil,
                attaccante: Parte? = nil, scorte: Int? = nil, semeDelMeteo: UInt64? = nil,
                viveriAvversari: Int? = nil, inPatria: Bool? = nil) {
        self.viveriAvversari = viveriAvversari; self.inPatria = inPatria
        self.scorte = scorte
        self.semeDelMeteo = semeDelMeteo
        self.giornatePerLaPresa = giornatePerLaPresa; self.edizione = edizione; self.ufficiale = ufficiale
        self.attaccante = attaccante == .giocatore ? nil : attaccante
    }

    enum CodingKeys: String, CodingKey {
        case giornatePerLaPresa = "giornate_per_la_presa"
        case edizione, ufficiale, attaccante, scorte
        case semeDelMeteo = "seme_del_meteo", viveriAvversari = "viveri_avversari", inPatria = "in_patria"
    }

    /// Le stesse regole, col seme del meteo.
    func conIlMeteo(seme: UInt64) -> RegoleDiCampagna {
        RegoleDiCampagna(giornatePerLaPresa: giornatePerLaPresa, edizione: edizione, ufficiale: ufficiale,
                         attaccante: attaccante, scorte: scorte, semeDelMeteo: seme, viveriAvversari: viveriAvversari,
                         inPatria: inPatria)
    }

    /// Vero se la campagna è nata con le regole della seconda edizione, o successive.
    public var secondaEdizione: Bool { (edizione ?? 1) >= 2 }

    /// Vero se la campagna è nata con le regole della TERZA edizione, o successive (incarico 39): ciò che
    /// logora — i giorni di viveri, l'effetto delle provviste in battaglia (progetto d'insieme §6.3, §7.6) — e
    /// le mosse dell'ufficiale dette col loro senso (§5.4). Una campagna nata prima prosegue con le sue (00 §15).
    public var terzaEdizione: Bool { (edizione ?? 1) >= 3 }

    /// Vero se la campagna è nata con le regole della QUARTA edizione, o successive (incarico 40).
    public var quartaEdizione: Bool { (edizione ?? 1) >= 4 }

    /// Vero se la campagna è nata con le regole della QUINTA edizione, o successive (incarico 41).
    public var quintaEdizione: Bool { (edizione ?? 1) >= 5 }

    /// Vero se la campagna è nata con le regole della SESTA edizione, o successive (incarico 42).
    public var sestaEdizione: Bool { (edizione ?? 1) >= 6 }

    /// Vero se la campagna è nata con le regole della SETTIMA edizione, o successive (incarico 43).
    public var settimaEdizione: Bool { (edizione ?? 1) >= 7 }

    /// Vero se la campagna è nata con le regole della OTTAVA edizione, o successive (incarico 44): la protezione di
    /// ciascun archetipo e il riparo di chi tende l'agguato.
    public var ottavaEdizione: Bool { (edizione ?? 1) >= 8 }
}

/// La definizione dichiarativa di una campagna: da qui nasce lo stato iniziale.
/// È anche la forma degli scenari di campagna del programma di verifica (05 §12.2).
public struct ScenarioCampagna: Hashable, Codable, Sendable {
    /// Un reparto iniziale di un gruppo, come compare nei dati: archetipo e atomi
    /// (01 §5.6.0). La fabbrica lo traduce in `Reparto` dopo averne verificato
    /// l'archetipo e il numero di atomi.
    public struct RepartoIniziale: Hashable, Codable, Sendable {
        public let archetipo: IdentificatoreDati
        public let atomi: Int
        /// Il miglioramento e l'anno di leva che il reparto porta con sé dal regno (incarico 31):
        /// nulli negli scenari delle campagne di prova, e allora omessi dalla codifica.
        public let miglioramento: IdentificatoreDati?
        public let leva: Int?
        /// La ripartizione in sciami con cui il reparto arriva (01 §4.8; incarico 33): quella che aveva
        /// nel regno. Nulla — e allora omessa dalla codifica — per il reparto che si raggruppa da sé
        /// nell'assetto più piccolo: ogni reparto degli scenari scritti prima.
        public let ripartizione: [Int]?
        public init(archetipo: IdentificatoreDati, atomi: Int,
                    miglioramento: IdentificatoreDati? = nil, leva: Int? = nil, ripartizione: [Int]? = nil) {
            self.archetipo = archetipo; self.atomi = atomi
            self.miglioramento = miglioramento; self.leva = leva
            self.ripartizione = ripartizione
        }
        /// Il reparto di un gruppo nella forma dichiarativa dello scenario.
        public init(_ reparto: Reparto) {
            self.init(archetipo: reparto.archetipo, atomi: reparto.atomi,
                      miglioramento: reparto.miglioramento, leva: reparto.leva,
                      ripartizione: reparto.ripartizione)
        }
    }

    /// Un ARRIVO DALLA PATRIA (01 §5.2.1, §5.17.1; incarico 31): una formazione che il regno manda al
    /// fronte e che raggiunge il quartier generale all'apertura della giornata dichiarata — la prima,
    /// per le reclute pronte in primavera; la prima dell'estate o dell'autunno, per quelle che
    /// maturano a campagna aperta. Non ha casella: la riceve quando arriva. Porta il proprio nome,
    /// che il regno le ha dato e che conserva (01 §5.6.0.4).
    public struct ArrivoProgrammato: Hashable, Codable, Sendable {
        public let giorno: Int
        public let nome: IdentificatoreDati
        public let composizione: [RepartoIniziale]
        public let categoria: String
        public let competenza: Int?
        public let carico: Int?
        public let sogliaProtezione: Int?
        /// Vero se chi arriva è della RISERVA che il governo ha chiamato (incarico 37): a campagna conclusa
        /// torna alla riserva, e non al presidio del fronte. Nullo per ogni altro arrivo, e allora omesso.
        public let riserva: Bool?

        public init(giorno: Int, nome: IdentificatoreDati, composizione: [RepartoIniziale],
                    categoria: String = "armato", competenza: Int? = nil,
                    carico: Int? = nil, sogliaProtezione: Int? = nil, riserva: Bool? = nil) {
            self.giorno = giorno; self.nome = nome; self.composizione = composizione
            self.categoria = categoria; self.competenza = competenza
            self.carico = carico; self.sogliaProtezione = sogliaProtezione
            self.riserva = riserva
        }

        enum CodingKeys: String, CodingKey {
            case giorno, nome, composizione, categoria, competenza, carico
            case sogliaProtezione = "soglia_protezione"
            case riserva
        }

        /// La stessa dichiarazione nella forma di un gruppo iniziale, per tradurne la categoria con
        /// le medesime verifiche (`FabbricaCampagna.categoria`).
        func comeGruppo(in casella: Cella) -> GruppoIniziale {
            GruppoIniziale(riga: casella.riga, colonna: casella.colonna, composizione: composizione,
                           categoria: categoria, competenza: competenza, carico: carico,
                           sogliaProtezione: sogliaProtezione, nome: nome)
        }
    }

    public struct GruppoIniziale: Hashable, Codable, Sendable {
        public let riga: Int
        public let colonna: Int
        /// La composizione del gruppo (01 §5.6.0): mai vuota. La fabbrica respinge
        /// lo scenario che ne dichiari una vuota o con reparti a zero atomi.
        public let composizione: [RepartoIniziale]
        /// La categoria dichiarata (01 §5.2): «armato» (per difetto e omesso dalla
        /// codifica, sicché gli scenari precedenti restano identici al byte), «ricognizione»
        /// o «non_armata». La fabbrica la traduce in `CategoriaFormazione` verificando che i
        /// dati che la categoria richiede — competenza per la ricognizione, carico e soglia
        /// per la non armata — siano presenti e coerenti.
        public let categoria: String
        /// La competenza dell'esploratore (01 §5.4.2), richiesta se e solo se
        /// categoria = «ricognizione».
        public let competenza: Int?
        /// Il carico della formazione non armata (01 §5.10.2), richiesto se e solo se
        /// categoria = «non_armata».
        public let carico: Int?
        /// La soglia di protezione della formazione non armata (01 §5.10.2), richiesta se e
        /// solo se categoria = «non_armata».
        public let sogliaProtezione: Int?
        /// Il NOME che il gruppo porta già (01 §5.6.0.4; incarico 31): lo dichiara il regno, che
        /// conserva le formazioni con il loro nome da un anno all'altro. Nullo negli scenari delle
        /// campagne di prova — il nome lo assegna allora la fabbrica, dalla lista chiusa — e in
        /// quel caso omesso dalla codifica.
        public let nome: IdentificatoreDati?

        public init(riga: Int, colonna: Int, composizione: [RepartoIniziale],
                    categoria: String = "armato", competenza: Int? = nil,
                    carico: Int? = nil, sogliaProtezione: Int? = nil,
                    nome: IdentificatoreDati? = nil) {
            self.riga = riga; self.colonna = colonna; self.composizione = composizione
            self.categoria = categoria; self.competenza = competenza
            self.carico = carico; self.sogliaProtezione = sogliaProtezione
            self.nome = nome
        }
        public var casella: Cella { Cella(riga: riga, colonna: colonna) }

        enum CodingKeys: String, CodingKey {
            case riga, colonna, composizione, categoria, competenza, carico
            case sogliaProtezione = "soglia_protezione"
            case nome
        }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            riga = try c.decode(Int.self, forKey: .riga)
            colonna = try c.decode(Int.self, forKey: .colonna)
            composizione = try c.decode([RepartoIniziale].self, forKey: .composizione)
            // Assente negli scenari precedenti a questa unità: si legge «armato» e nulla cambia.
            categoria = try c.decodeIfPresent(String.self, forKey: .categoria) ?? "armato"
            competenza = try c.decodeIfPresent(Int.self, forKey: .competenza)
            carico = try c.decodeIfPresent(Int.self, forKey: .carico)
            sogliaProtezione = try c.decodeIfPresent(Int.self, forKey: .sogliaProtezione)
            nome = try c.decodeIfPresent(IdentificatoreDati.self, forKey: .nome)
        }

        public func encode(to encoder: Encoder) throws {
            var c = encoder.container(keyedBy: CodingKeys.self)
            try c.encode(riga, forKey: .riga)
            try c.encode(colonna, forKey: .colonna)
            try c.encode(composizione, forKey: .composizione)
            // La categoria ordinaria e i campi assenti si OMETTONO: uno scenario armato — cioè
            // tutti quelli scritti prima di questa unità — si ricodifica identico al byte, e i
            // campioni del giornale non si muovono (RDA-113, `CompatibilitaGiornaleTest`).
            if categoria != "armato" { try c.encode(categoria, forKey: .categoria) }
            try c.encodeIfPresent(competenza, forKey: .competenza)
            try c.encodeIfPresent(carico, forKey: .carico)
            try c.encodeIfPresent(sogliaProtezione, forKey: .sogliaProtezione)
            try c.encodeIfPresent(nome, forKey: .nome)
        }
    }

    public let mappa: IdentificatoreDati
    /// I gruppi propri, in numero libero (01 §5.6.0.1): non esiste alcun tetto.
    public let gruppiGiocatore: [GruppoIniziale]
    /// I gruppi dell'AVVERSARIO (01 §5.6.11, incarico 18): stessa forma di quelli del
    /// giocatore, ma di parte avversaria. Muovono con la condotta deterministica dopo
    /// che il giocatore ha agito. Quando l'elenco è vuoto la codifica lo OMETTE, così
    /// che gli scenari e i salvataggi che non li usano — tutti quelli scritti prima di
    /// questa unità — restino identici al byte e i campioni del giornale non si muovano
    /// (00 §15, RDA-66, RDA-113). Uno scenario senza gruppi avversari si comporta come
    /// prima: nessuno si muove dopo il giocatore.
    public let gruppiAvversario: [GruppoIniziale]
    /// Le forze nemiche FERME che lo scenario dichiara (01 §5.2.2): dati MINIMI per
    /// provare il taglio senza condotta, non l'avversario (incarico 16). Restano per gli
    /// scenari di verifica che esercitano il taglio con un nemico immobile; le campagne
    /// giocabili ora dichiarano invece `gruppiAvversario`. Omesse dalla codifica se vuote.
    public let forzeNemiche: [Cella]
    /// Le strutture di rifornimento FERME (01 §5.2.2.6): stessa natura dei dati minimi,
    /// per provare la zona, mai le opere. Anch'esse omesse dalla codifica se vuote.
    public let struttureDiRifornimento: [Cella]
    /// Il CALENDARIO che il regno dichiara alla campagna dell'anno (01 §5.9, incarico 30): con esso
    /// la campagna ha stagioni e si conclude — per annientamento o per l'arrivo dell'inverno
    /// (RDA-164). Nullo negli scenari delle campagne di prova e di verifica, e allora OMESSO dalla
    /// codifica, sicché quegli scenari restano identici al byte e i campioni del giornale non si
    /// muovono (00 §15, RDA-113).
    public let calendario: CalendarioDiCampagna?
    /// I NOMI che questa campagna non può assegnare (01 §5.6.0.4; incarico 31): quelli delle
    /// formazioni che il regno tiene in patria o che arriveranno dopo l'inverno. Un distaccamento
    /// nato sul fronte torna in patria col proprio nome, che perciò non deve coincidere con quello
    /// di una formazione rimasta a casa. Vuoto negli scenari di prova, e allora omesso.
    public let nomiRiservati: [IdentificatoreDati]
    /// Gli ARRIVI DALLA PATRIA che il regno ha programmato (01 §5.2.1; incarico 31). Vuoto negli
    /// scenari di prova, e allora omesso dalla codifica.
    public let arrivi: [ArrivoProgrammato]
    /// Le REGOLE con cui la campagna nasce (01 §5.18.3; incarico 32). Nulle negli scenari di prova e di
    /// verifica che non ne dichiarano e nelle campagne nate prima della build 33, e allora omesse.
    public let regole: RegoleDiCampagna?
    /// Le FORTEZZE che valgono come secondi quartieri generali (01 §5.14.3): dati minimi di verifica,
    /// vuoti in gioco e allora omessi.
    public let fortezze: [Fortezza]
    /// Gli ARRIVI DALLA PATRIA DELL'AVVERSARIO (progetto d'insieme §5.2; incarico 37): la riserva che il suo
    /// governo ha chiamato all'apertura della campagna, e le sue reclute che maturano a campagna aperta. Il
    /// nome che portano è quello interno del suo regno, che non si dice: sul fronte prendono un nome della
    /// lista chiusa, come ogni gruppo avversario. Vuoti negli scenari che non ne dichiarano, e allora omessi.
    public let arriviAvversari: [ArrivoProgrammato]

    public init(mappa: IdentificatoreDati, gruppiGiocatore: [GruppoIniziale],
                gruppiAvversario: [GruppoIniziale] = [],
                forzeNemiche: [Cella] = [], struttureDiRifornimento: [Cella] = [],
                calendario: CalendarioDiCampagna? = nil,
                nomiRiservati: [IdentificatoreDati] = [], arrivi: [ArrivoProgrammato] = [],
                regole: RegoleDiCampagna? = nil, fortezze: [Fortezza] = [],
                arriviAvversari: [ArrivoProgrammato] = []) {
        self.arriviAvversari = arriviAvversari
        self.mappa = mappa
        self.gruppiGiocatore = gruppiGiocatore
        self.gruppiAvversario = gruppiAvversario
        self.forzeNemiche = forzeNemiche
        self.struttureDiRifornimento = struttureDiRifornimento
        self.calendario = calendario
        self.nomiRiservati = nomiRiservati
        self.arrivi = arrivi
        self.regole = regole
        self.fortezze = fortezze
    }

    enum CodingKeys: String, CodingKey {
        case mappa
        case gruppiGiocatore = "gruppi_giocatore"
        case gruppiAvversario = "gruppi_avversario"
        case forzeNemiche = "forze_nemiche"
        case struttureDiRifornimento = "strutture_di_rifornimento"
        case calendario
        case nomiRiservati = "nomi_riservati"
        case arrivi, regole, fortezze
        case arriviAvversari = "arrivi_avversari"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        mappa = try c.decode(IdentificatoreDati.self, forKey: .mappa)
        gruppiGiocatore = try c.decode([GruppoIniziale].self, forKey: .gruppiGiocatore)
        // Assenti nei dati precedenti a questa unità: si leggono vuote e nulla cambia.
        gruppiAvversario = try c.decodeIfPresent([GruppoIniziale].self, forKey: .gruppiAvversario) ?? []
        forzeNemiche = try c.decodeIfPresent([Cella].self, forKey: .forzeNemiche) ?? []
        struttureDiRifornimento = try c.decodeIfPresent([Cella].self, forKey: .struttureDiRifornimento) ?? []
        calendario = try c.decodeIfPresent(CalendarioDiCampagna.self, forKey: .calendario)
        nomiRiservati = try c.decodeIfPresent([IdentificatoreDati].self, forKey: .nomiRiservati) ?? []
        arrivi = try c.decodeIfPresent([ArrivoProgrammato].self, forKey: .arrivi) ?? []
        regole = try c.decodeIfPresent(RegoleDiCampagna.self, forKey: .regole)
        fortezze = try c.decodeIfPresent([Fortezza].self, forKey: .fortezze) ?? []
        arriviAvversari = try c.decodeIfPresent([ArrivoProgrammato].self, forKey: .arriviAvversari) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(mappa, forKey: .mappa)
        try c.encode(gruppiGiocatore, forKey: .gruppiGiocatore)
        // Omessi quando vuoti: la compatibilità dei giornali esige che ciò che non li
        // usa non cambi di un byte (il campione del giornale resta identico).
        if !gruppiAvversario.isEmpty { try c.encode(gruppiAvversario, forKey: .gruppiAvversario) }
        if !forzeNemiche.isEmpty { try c.encode(forzeNemiche, forKey: .forzeNemiche) }
        if !struttureDiRifornimento.isEmpty {
            try c.encode(struttureDiRifornimento, forKey: .struttureDiRifornimento)
        }
        try c.encodeIfPresent(calendario, forKey: .calendario)
        if !nomiRiservati.isEmpty { try c.encode(nomiRiservati, forKey: .nomiRiservati) }
        if !arrivi.isEmpty { try c.encode(arrivi, forKey: .arrivi) }
        try c.encodeIfPresent(regole, forKey: .regole)
        if !fortezze.isEmpty { try c.encode(fortezze, forKey: .fortezze) }
        if !arriviAvversari.isEmpty { try c.encode(arriviAvversari, forKey: .arriviAvversari) }
    }
}

/// La fabbrica dello stato iniziale di campagna: funzione pura dei valori e dello
/// scenario, senza alcuna estrazione del caso (05 §2.10, RDA-43).
public enum FabbricaCampagna {
    public enum ErroreScenario: Error, Equatable {
        case mappaIgnota(IdentificatoreDati)
        case formatoIgnoto(IdentificatoreDati)
        case gruppoFuoriMappa(Cella)
        case gruppiSovrapposti(Cella)
        case nomiInsufficienti(richiesti: Int, disponibili: Int)
        case nessunGruppo
        /// Un gruppo con composizione vuota: nessun gruppo può esistere senza reparti
        /// (01 §5.6.0.2, invariante `gruppoVuoto`). Reso impossibile qui, non solo
        /// sorvegliato.
        case gruppoSenzaComposizione(Cella)
        /// Un reparto con atomi non positivi: un reparto senza atomi non esiste, e la
        /// somma dei volumi non tornerebbe (01 §5.6.0).
        case repartoVuoto(Cella)
        /// Un archetipo ignoto nella composizione: come il terreno ignoto respinto in
        /// caricamento (05 §7.7), il volume non si potrebbe leggere.
        case archetipoIgnoto(IdentificatoreDati)
        /// Una forza nemica o una struttura FUORI dalla mappa: come i gruppi, i dati
        /// minimi del rifornimento devono stare dentro la griglia (01 §5.2.2).
        case rifornimentoFuoriMappa(Cella)
        /// Una categoria di formazione ignota: l'insieme è chiuso a tre (01 §5.2), e una
        /// stringa che non sia «armato», «ricognizione» o «non_armata» è respinta come un
        /// terreno ignoto (05 §7.7).
        case categoriaIgnota(String)
        /// I dati della categoria sono incoerenti (01 §5.2, §5.4.2, §5.10.2): un esploratore
        /// senza competenza o con un carico, una formazione non armata senza carico o senza
        /// soglia o con una competenza, un gruppo armato con dati da altra categoria. Lo
        /// stato impossibile è respinto qui, non solo sorvegliato.
        case datiCategoriaIncoerenti(Cella)
        /// Un calendario senza giornate o con un anno non positivo (incarico 30): la campagna non
        /// avrebbe una stagione in cui svolgersi.
        case calendarioIncoerente
        /// Due formazioni dichiarano lo stesso nome, fra gruppi iniziali e arrivi (incarico 31): i
        /// nomi sono unici dentro una campagna (01 §5.6.0.4).
        case nomeDuplicato(IdentificatoreDati)
        /// Un arrivo dalla patria con una giornata non positiva o senza composizione (incarico 31).
        case arrivoIncoerente(IdentificatoreDati)
        /// Regole che non si possono applicare: meno di una giornata per la presa, o le regole di una
        /// campagna che si conclude in uno scenario senza calendario, che non si conclude (incarico 32).
        case regoleIncoerenti
    }

    /// Traduce i campi dichiarativi della categoria (01 §5.2) nel tipo con valore
    /// associato, respingendo ogni combinazione incoerente: la competenza è richiesta se e
    /// solo se «ricognizione», il carico e la soglia se e solo se «non_armata», e nessuna
    /// categoria tollera i dati di un'altra.
    static func categoria(di iniziale: ScenarioCampagna.GruppoIniziale) throws -> CategoriaFormazione {
        switch iniziale.categoria {
        case "armato":
            guard iniziale.competenza == nil, iniziale.carico == nil,
                  iniziale.sogliaProtezione == nil else {
                throw ErroreScenario.datiCategoriaIncoerenti(iniziale.casella)
            }
            return .armato
        case "ricognizione":
            guard let competenza = iniziale.competenza, competenza >= 0,
                  iniziale.carico == nil, iniziale.sogliaProtezione == nil else {
                throw ErroreScenario.datiCategoriaIncoerenti(iniziale.casella)
            }
            return .ricognizione(competenza: competenza)
        case "non_armata":
            guard let carico = iniziale.carico, carico >= 0,
                  let soglia = iniziale.sogliaProtezione, soglia >= 0,
                  iniziale.competenza == nil else {
                throw ErroreScenario.datiCategoriaIncoerenti(iniziale.casella)
            }
            return .nonArmata(carico: carico, sogliaProtezione: soglia)
        default:
            throw ErroreScenario.categoriaIgnota(iniziale.categoria)
        }
    }

    /// - Parameter archetipiNoti: le chiavi degli archetipi caricati e validi
    ///   (`ValoriDiGioco.archetipi`). La composizione di ogni gruppo vi si verifica,
    ///   come lo scenario di battaglia verifica i propri sciami (`ScenarioBattaglia`).
    public static func crea(scenario: ScenarioCampagna,
                            valori: ValoriCampagna,
                            archetipiNoti: Set<IdentificatoreDati>) throws -> StatoCampagna {
        guard let definizione = valori.mappe[scenario.mappa] else {
            throw ErroreScenario.mappaIgnota(scenario.mappa)
        }
        guard let formato = valori.formatiMappa[definizione.formato] else {
            throw ErroreScenario.formatoIgnoto(definizione.formato)
        }
        let mappa = MappaCampagna(definizione: definizione, formato: formato)

        // Senza gruppi del giocatore la giornata non si chiuderebbe mai: la chiusura
        // automatica di 01 §5.6.0.6 presuppone che qualcuno debba agire. I gruppi
        // avversari possono mancare (scenario senza condotta): allora nessuno si muove
        // dopo il giocatore, e la campagna resta quella di prima dell'avversario.
        //
        // Fa eccezione il fronte che APRE L'AVVERSARIO (progetto d'insieme §4.4.2; incarico 38): il giocatore
        // non vi tiene un presidio, e vi manda le formazioni dalla patria. Finché non arrivano le giornate vi
        // scorrono senza ordini — le chiude il comando del giocatore, o scorrono da sé col turno
        // dell'avversario —, e l'avversario marcia.
        guard !scenario.gruppiGiocatore.isEmpty || scenario.regole?.attaccante == .avversario else {
            throw ErroreScenario.nessunGruppo
        }

        // I NOMI (01 §5.6.0.4; incarico 31). Un gruppo che dichiara il proprio nome lo conserva: è
        // la formazione del regno, che lo porta da un anno all'altro. Gli altri prendono i nomi
        // della lista chiusa che nessuno tiene per sé: né un gruppo iniziale, né un arrivo, né una
        // formazione rimasta in patria. Nelle campagne di prova, che non dichiarano né riservano
        // nomi, la lista si scorre dall'inizio, com'era. Nella campagna di un REGNO i gruppi senza
        // nome sono quelli dell'avversario, e li prendono dal FONDO della lista: il regno assegna i
        // propri dall'inizio (`ForzeDelRegno`), sicché le due parti non si incontrano finché la
        // lista basta, i gruppi nemici portano gli stessi nomi ogni anno, e le reclute di un inverno
        // non ricevono il nome che l'anno prima era di un gruppo nemico.
        let dichiarati = scenario.gruppiGiocatore.compactMap(\.nome)
            + scenario.gruppiAvversario.compactMap(\.nome) + scenario.arrivi.map(\.nome)
        var visti = Set<IdentificatoreDati>()
        for nome in dichiarati {
            guard visti.insert(nome).inserted else { throw ErroreScenario.nomeDuplicato(nome) }
        }
        let riservati = visti.union(scenario.nomiRiservati)
        // Gli arrivi avversari prendono anch'essi un nome della lista chiusa, come ogni gruppo avversario.
        let senzaNome = (scenario.gruppiGiocatore + scenario.gruppiAvversario).filter { $0.nome == nil }.count
            + scenario.arriviAvversari.count
        let liberi = valori.nomiGruppi.filter { !riservati.contains($0) }.count
        guard senzaNome <= liberi else {
            throw ErroreScenario.nomiInsufficienti(richiesti: senzaNome, disponibili: liberi)
        }

        var gruppi: [IdGruppo: Gruppo] = [:]
        // Le caselle occupate si tengono PER PARTE: la compresenza di un gruppo del
        // giocatore e di uno avversario nella stessa casella è ammessa (01 §6.1), ma due
        // gruppi della STESSA parte non possono nascere sovrapposti (01 §5.6.0.2).
        var occupate: [Parte: Set<Cella>] = [.giocatore: [], .avversario: []]
        var prossimoId = 1
        var prossimoNome = 0
        let dalFondo = !riservati.isEmpty
        var ultimoNome = valori.nomiGruppi.count - 1
        var presiDalFondo: [IdentificatoreDati] = []

        // Le due parti nascono con lo STESSO percorso — stessi rifiuti, stessa
        // derivazione del volume, nomi dalla medesima lista chiusa (i nomi non si
        // riusano fra le parti, 01 §5.6.0.4) — così che nessuna regola di nascita valga
        // per una parte sola (incarico 18). Il giocatore per primo, l'avversario dopo:
        // gli identificatori del giocatore restano i più bassi, il che fissa anche
        // l'ordine deterministico delle risoluzioni.
        func creaGruppi(_ iniziali: [ScenarioCampagna.GruppoIniziale], parte: Parte) throws {
            for iniziale in iniziali {
                let casella = iniziale.casella
                guard mappa.griglia.contiene(casella) else {
                    throw ErroreScenario.gruppoFuoriMappa(casella)
                }
                guard occupate[parte]!.insert(casella).inserted else {
                    throw ErroreScenario.gruppiSovrapposti(casella)
                }
                // La composizione: mai vuota, reparti a atomi positivi, archetipi noti.
                // I tre rifiuti rendono impossibile — non solo sorvegliabile — il gruppo
                // vuoto e il volume che non torna (01 §5.6.0.2).
                guard !iniziale.composizione.isEmpty else {
                    throw ErroreScenario.gruppoSenzaComposizione(casella)
                }
                var composizione: [Reparto] = []
                for reparto in iniziale.composizione {
                    guard reparto.atomi > 0 else { throw ErroreScenario.repartoVuoto(casella) }
                    guard archetipiNoti.contains(reparto.archetipo) else {
                        throw ErroreScenario.archetipoIgnoto(reparto.archetipo)
                    }
                    composizione.append(Reparto(archetipo: reparto.archetipo, atomi: reparto.atomi,
                                                miglioramento: reparto.miglioramento, leva: reparto.leva,
                                                ripartizione: reparto.ripartizione))
                }
                let id = IdGruppo(prossimoId)
                let nome: IdentificatoreDati
                if let dichiarato = iniziale.nome {
                    nome = dichiarato
                } else if dalFondo {
                    // I nomi liberi bastano (il rifiuto `nomiInsufficienti` qui sopra): la
                    // ricerca all'indietro non esce dalla lista.
                    while riservati.contains(valori.nomiGruppi[ultimoNome]) { ultimoNome -= 1 }
                    nome = valori.nomiGruppi[ultimoNome]
                    ultimoNome -= 1
                    presiDalFondo.append(nome)
                } else {
                    while riservati.contains(valori.nomiGruppi[prossimoNome]) { prossimoNome += 1 }
                    nome = valori.nomiGruppi[prossimoNome]
                    prossimoNome += 1
                }
                gruppi[id] = Gruppo(id: id, parte: parte, nome: nome,
                                    posizione: casella, composizione: composizione,
                                    categoria: try categoria(di: iniziale), azioneSpesa: false)
                prossimoId += 1
            }
        }
        try creaGruppi(scenario.gruppiGiocatore, parte: .giocatore)
        try creaGruppi(scenario.gruppiAvversario, parte: .avversario)

        // Le forze nemiche e le strutture: dati minimi per provare taglio e zona, che
        // devono comunque stare dentro la griglia. Nessun'altra regola le governa —
        // non hanno condotta, non si muovono, non sono opere (incarico 16).
        for cella in scenario.forzeNemiche + scenario.struttureDiRifornimento + scenario.fortezze.map(\.casella) {
            guard mappa.griglia.contiene(cella) else {
                throw ErroreScenario.rifornimentoFuoriMappa(cella)
            }
        }

        // La guarnigione di una fortezza è fatta di reparti noti (incarico 42).
        for fortezza in scenario.fortezze {
            for reparto in fortezza.guarnigione ?? [] where !archetipiNoti.contains(reparto.archetipo) {
                throw ErroreScenario.archetipoIgnoto(reparto.archetipo)
            }
        }

        // Il registro nasce vuoto e la schermata lo dichiara: l'apertura di una
        // giornata non è un fatto da annotare, perché il giorno è una proprietà di
        // ciascuna voce (02 §6.6) e un elemento che dichiarasse soltanto l'inizio
        // di una giornata occuperebbe una posizione senza portare informazione.
        // Il calendario, quando lo scenario lo dichiara (incarico 30): almeno una giornata per
        // stagione e un anno positivo, o la campagna nascerebbe già oltre la propria fine.
        if let calendario = scenario.calendario {
            guard calendario.anno >= 1, calendario.giornatePerStagione >= 1,
                  calendario.giornoIniziale >= 1, calendario.giornoIniziale <= calendario.ultimaGiornata else {
                throw ErroreScenario.calendarioIncoerente
            }
        }

        // Le regole, quando lo scenario le dichiara (incarico 32): valgono in una campagna che si
        // conclude, cioè in una che dichiara un calendario.
        if let regole = scenario.regole {
            guard regole.giornatePerLaPresa >= 1, scenario.calendario != nil else {
                throw ErroreScenario.regoleIncoerenti
            }
        }

        // Gli ARRIVI DALLA PATRIA (01 §5.2.1; incarico 31): verificati come i gruppi — giornata
        // positiva, composizione non vuota, reparti con atomi positivi e archetipi noti, categoria
        // coerente — e tenuti in attesa nell'ordine in cui arriveranno, a parità di giornata in
        // quello in cui il regno li dichiara.
        var arrivi: [ArrivoInAttesa] = []
        for dichiarato in scenario.arrivi {
            guard dichiarato.giorno >= 1, !dichiarato.composizione.isEmpty else {
                throw ErroreScenario.arrivoIncoerente(dichiarato.nome)
            }
            var composizione: [Reparto] = []
            for reparto in dichiarato.composizione {
                guard reparto.atomi > 0 else { throw ErroreScenario.arrivoIncoerente(dichiarato.nome) }
                guard archetipiNoti.contains(reparto.archetipo) else {
                    throw ErroreScenario.archetipoIgnoto(reparto.archetipo)
                }
                composizione.append(Reparto(archetipo: reparto.archetipo, atomi: reparto.atomi,
                                            miglioramento: reparto.miglioramento, leva: reparto.leva,
                                            ripartizione: reparto.ripartizione))
            }
            let quartierGenerale = mappa.quartierGenerale(di: .giocatore)
            arrivi.append(ArrivoInAttesa(giorno: dichiarato.giorno, nome: dichiarato.nome,
                                         composizione: composizione,
                                         categoria: try categoria(di: dichiarato.comeGruppo(in: quartierGenerale))))
        }
        // Gli ARRIVI DELL'AVVERSARIO (incarico 37): verificati allo stesso modo. Il nome lo dà la fabbrica,
        // dal fondo della lista come agli altri gruppi avversari; chi è della riserva lo si ricorda per nome,
        // perché a campagna conclusa torni alla riserva.
        var riservaAvversaria: [IdentificatoreDati] = []
        for dichiarato in scenario.arriviAvversari {
            guard dichiarato.giorno >= 1, !dichiarato.composizione.isEmpty else {
                throw ErroreScenario.arrivoIncoerente(dichiarato.nome)
            }
            var composizione: [Reparto] = []
            for reparto in dichiarato.composizione {
                guard reparto.atomi > 0 else { throw ErroreScenario.arrivoIncoerente(dichiarato.nome) }
                guard archetipiNoti.contains(reparto.archetipo) else {
                    throw ErroreScenario.archetipoIgnoto(reparto.archetipo)
                }
                composizione.append(Reparto(archetipo: reparto.archetipo, atomi: reparto.atomi,
                                            miglioramento: reparto.miglioramento, leva: reparto.leva,
                                            ripartizione: reparto.ripartizione))
            }
            let nome: IdentificatoreDati
            if dalFondo {
                while riservati.contains(valori.nomiGruppi[ultimoNome]) { ultimoNome -= 1 }
                nome = valori.nomiGruppi[ultimoNome]
                ultimoNome -= 1
            } else {
                while riservati.contains(valori.nomiGruppi[prossimoNome]) { prossimoNome += 1 }
                nome = valori.nomiGruppi[prossimoNome]
                prossimoNome += 1
            }
            presiDalFondo.append(nome)
            if dichiarato.riserva == true { riservaAvversaria.append(nome) }
            let quartierGenerale = mappa.quartierGenerale(di: .avversario)
            arrivi.append(ArrivoInAttesa(giorno: dichiarato.giorno, nome: nome, composizione: composizione,
                                         categoria: try categoria(di: dichiarato.comeGruppo(in: quartierGenerale)),
                                         parte: .avversario))
        }
        let inOrdine = arrivi.enumerated()
            .sorted { $0.element.giorno == $1.element.giorno ? $0.offset < $1.offset
                                                               : $0.element.giorno < $1.element.giorno }
            .map(\.element)

        // Ciò che chi nasce sul fronte non deve prendere: i nomi del regno e quelli che
        // l'avversario ha preso dal fondo.
        let tenuti = riservati.union(presiDalFondo)
        var stato = StatoCampagna(mappa: mappa, giorno: scenario.calendario?.giornoIniziale ?? 1, gruppi: gruppi,
                                  prossimoIdGruppo: prossimoId,
                                  prossimoIndiceNome: prossimoNome,
                                  registro: [], prossimoNumeroVoce: 0,
                                  forzeNemiche: Set(scenario.forzeNemiche),
                                  struttureDiRifornimento: Set(scenario.struttureDiRifornimento),
                                  calendario: scenario.calendario,
                                  nomiRiservati: tenuti.isEmpty ? nil : valori.nomiGruppi.filter { tenuti.contains($0) }
                                      + tenuti.filter { !valori.nomiGruppi.contains($0) }.sorted(),
                                  arriviInAttesa: scenario.arrivi.isEmpty && scenario.arriviAvversari.isEmpty ? nil : inOrdine,
                                  regole: scenario.regole,
                                  fortezze: scenario.fortezze.isEmpty ? nil : scenario.fortezze,
                                  riservaAvversaria: riservaAvversaria.isEmpty ? nil : riservaAvversaria)
        stato.scorte = scenario.regole?.scorte
        stato.meteo = MotoreCampagna.meteoAllaNascita(di: stato, valori: valori.meteo)
        stato.guasti = MotoreCampagna.guastiAllaNascita(di: stato, valori: valori.macchine)
        // Le reclute pronte in primavera entrano con la prima giornata: gli arrivi della giornata
        // d'apertura si consegnano qui, e il registro nasce già con la loro voce.
        _ = MotoreCampagna.consegnaGliArrivi(&stato)
        return stato
    }
}
