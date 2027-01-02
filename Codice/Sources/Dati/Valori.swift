import Foundation

// I tipi dei valori vivono in Dati e il Motore li consuma già validati (05 §1.2, RDA-01).
// Nessun valore di bilanciamento vive nel codice: tutto arriva dai file (00 §13.1).

/// Identificatore stabile di una voce dei dati (archetipo, caratteristica, opera...).
public typealias IdentificatoreDati = String

/// Le due parti di uno scontro.
public enum Parte: String, Codable, Hashable, Sendable, CaseIterable {
    case giocatore, avversario
    public var avversaria: Parte { self == .giocatore ? .avversario : .giocatore }
}

/// Le fasi storiche della prima versione (01 §2.3, §2.4). La transizione fra le due è
/// materia di campagna; una battaglia si combatte in una fase, che ne determina quale
/// reparto sia l'élite senza soglia di disingaggio (01 §3.2.3, incarico 11).
public enum Fase: String, Codable, Hashable, Sendable, CaseIterable {
    case arcaica, antica
}

/// I due tipi di offesa da tiro (01 §3.3.1) e le offese da mischia.
public enum TipoOffesa: String, Codable, Hashable, Sendable, CaseIterable, CodingKeyRepresentable {
    case proiettileLeggero = "proiettile_leggero"
    case proiettilePesante = "proiettile_pesante"
    case armaDaMischia = "arma_da_mischia"
}

/// I due tipi di protezione, opposti (01 §3.3.2).
public enum TipoProtezione: String, Codable, Hashable, Sendable, CaseIterable, CodingKeyRepresentable {
    case antiSaturazione = "anti_saturazione"
    case antiPerforazione = "anti_perforazione"
}

/// Profilo di un'offesa: due poteri, uno per asse. La formula unica del Motore
/// li combina con i due pari della protezione: nessuna tabella a doppia entrata (00 §13.3, 01 §9.9).
public struct ProfiloOffesa: Codable, Hashable, Sendable {
    public let potereSaturazione: Scalato
    public let poterePerforazione: Scalato
    public init(potereSaturazione: Scalato, poterePerforazione: Scalato) {
        self.potereSaturazione = potereSaturazione
        self.poterePerforazione = poterePerforazione
    }
    enum CodingKeys: String, CodingKey {
        case potereSaturazione = "potere_saturazione"
        case poterePerforazione = "potere_perforazione"
    }
}

/// Profilo di una protezione: due pare, una per asse.
public struct ProfiloProtezione: Codable, Hashable, Sendable {
    public let paraSaturazione: Scalato
    public let paraPerforazione: Scalato
    enum CodingKeys: String, CodingKey {
        case paraSaturazione = "para_saturazione"
        case paraPerforazione = "para_perforazione"
    }
}

/// Parametri di un archetipo (01 §3.4). Tutti coefficienti o quantità dai file.
public struct DefinizioneArchetipo: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    /// Punti vita per atomo (grandezza base grande: 00 §13.7).
    public let puntiVitaPerAtomo: Int64
    /// Capacità offensiva per atomo, in punti di danno base.
    public let capacitaOffensivaPerAtomo: Int64
    /// La gittata utile unica in celle (01 §3.4.1, versione 3.3); zero per chi non tira.
    public let gittata: Int
    /// Volume per atomo (01 §3.4.4), seguito incorporato (01 §3.4.5).
    public let volumePerAtomo: Int64
    /// Coefficiente di penalità di avanzamento (01 §8.6).
    public let penalitaAvanzamento: Scalato
    /// Soglia di disingaggio: proporzione delle perdite sulla consistenza d'ingresso (01 §9.8).
    /// È la soglia della fascia dell'archetipo (incarico 10). Il reparto élite della fase
    /// corrente NON usa la soglia — non si sfila mai — ma la porta comunque come ripiego per
    /// le fasi in cui non è élite (incarico 11): l'élite si determina da `eliteFase`, non
    /// dall'assenza della soglia. Facoltativa per compatibilità con i dati anteriori.
    public let sogliaDisingaggio: Scalato?
    /// La fase storica in cui questo archetipo è l'ÉLITE, cioè il reparto superiore per
    /// addestramento e disciplina che non si sfila mai e resta controllabile su ordine
    /// (01 §3.2.3, §3.3; incarico 11). Assente per gli archetipi che non sono élite in
    /// alcuna fase. La condizione di soglia assente vale quando `eliteFase` coincide con la
    /// fase della battaglia: è la coppia archetipo-fase, senza tabelle a doppia entrata.
    public let eliteFase: Fase?
    /// Sensibilità alla stanchezza (01 §5.7).
    public let sensibilitaStanchezza: Scalato
    /// Scariche di munizioni disponibili (01 §3.4.3); zero per chi non tira.
    public let dotazioneMunizioni: Int
    /// Offesa in mischia.
    public let offesaMischia: ProfiloOffesa
    /// Il proiettile del reparto, proprietà fissa e dichiarata (01 §3.3.1, versione 3.3);
    /// assente per chi non tira.
    public let proiettile: TipoOffesa?
    /// L'offesa da tiro del proiettile fisso; assente per chi non tira.
    public let offesaTiro: ProfiloOffesa?
    /// Vero se le mura di una fortezza non riparano dai suoi colpi (01 §7.5.1, §8 bis; incarico 42; RDA-258).
    public let batteLeMura: Bool?
    /// La protezione del reparto (01 §3.3.2.1; incarico 44; RDA-267): è dell'archetipo, come il suo proiettile, e chi
    /// recluta sa contro che cosa regge. Assente nei dati anteriori: vale quella dello scontro di prova.
    public let protezione: TipoProtezione?

    enum CodingKeys: String, CodingKey {
        case identificatore
        case puntiVitaPerAtomo = "punti_vita_per_atomo"
        case capacitaOffensivaPerAtomo = "capacita_offensiva_per_atomo"
        case gittata
        case volumePerAtomo = "volume_per_atomo"
        case penalitaAvanzamento = "penalita_avanzamento"
        case sogliaDisingaggio = "soglia_disingaggio"
        case eliteFase = "elite_fase"
        case sensibilitaStanchezza = "sensibilita_stanchezza"
        case dotazioneMunizioni = "dotazione_munizioni"
        case offesaMischia = "offesa_mischia"
        case proiettile
        case offesaTiro = "offesa_tiro"
        case batteLeMura = "batte_le_mura"
        case protezione
    }
}

/// Valori del formato di battaglia (03 §5.2, §5.13; 01 §8.2.1, §9.3).
public struct FormatoBattaglia: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let righe: Int
    public let colonne: Int
    /// Budget di volume di base per turno.
    public let budgetVolumeBase: Int64
    /// Coefficiente del primo turno maggiorato (01 §9.3.1).
    public let coefficientePrimoTurno: Scalato
    /// Quota di riporto del volume non speso, sul budget di base (01 §9.3.3, §9.3.4).
    public let quotaRiporto: Scalato
    /// Righe di piazzamento dal proprio lato (2 sui formati minori, 3 sul dieci: 01 §8.2.1).
    public let righeDiPiazzamento: Int
    /// Righe dalla propria retrolinea che definiscono la soglia della ritirata (01 §10.3).
    public let righeSogliaRitirata: Int
    /// Coefficiente del costo dello spostamento di due celle (01 §9.5.0.3, 03 §5.3).
    public let coefficienteSpostamentoDoppio: Scalato
    /// Turni consecutivi di vantaggio dell'imboscante (01 §9.3.2, 03 §5.9).
    public let turniVantaggioImboscante: Int
    /// Sconto sul piazzamento dell'imboscante (01 §9.3.2, ordine del trenta per cento).
    public let scontoImboscante: Scalato
    /// Turni minimi prima della resa e accorciamento per perdite (01 §10.2, 03 §6.1).
    public let sogliaMinimaResaTurni: Int
    public let accorciamentoResaPerPerdite: Scalato

    enum CodingKeys: String, CodingKey {
        case identificatore, righe, colonne
        case budgetVolumeBase = "budget_volume_base"
        case coefficientePrimoTurno = "coefficiente_primo_turno"
        case quotaRiporto = "quota_riporto"
        case righeDiPiazzamento = "righe_di_piazzamento"
        case righeSogliaRitirata = "righe_soglia_ritirata"
        case coefficienteSpostamentoDoppio = "coefficiente_spostamento_doppio"
        case turniVantaggioImboscante = "turni_vantaggio_imboscante"
        case scontoImboscante = "sconto_imboscante"
        case sogliaMinimaResaTurni = "soglia_minima_resa_turni"
        case accorciamentoResaPerPerdite = "accorciamento_resa_per_perdite"
    }
}

/// Caratteristica unica del campo (01 §7.4), con modificatori su ganci tipizzati (05 §7.7, 03 §5.12).
public struct CaratteristicaCampo: Codable, Hashable, Sendable {
    /// L'insieme chiuso dei ganci che il Motore conosce. Un gancio ignoto è respinto in validazione.
    public enum Gancio: String, Codable, Hashable, Sendable, CaseIterable, CodingKeyRepresentable {
        case coefficienteDanno = "coefficiente_danno"
        case coefficienteCostoMovimento = "coefficiente_costo_movimento"
        case variazioneGittate = "variazione_gittate"
    }
    public let identificatore: IdentificatoreDati
    public let modificatori: [Gancio: Scalato]
    /// I TERRENI della mappa di campagna che la danno (01 §5.9.4, §7.4; incarico 42; RDA-252): chi combatte in una casella
    /// di quel terreno combatte su questo campo. Nulla per quella ordinaria e per quelle dei soli scontri.
    public let terreni: [TerrenoCasella]?
}

/// Minimi obbligatori (00 §13.6, 03 §8): dove il troncamento può dare zero, il minimo è dichiarato.
public struct Minimi: Codable, Hashable, Sendable {
    public let dannoMinimo: Int64
    public let costoPiazzamentoMinimo: Int64
    public let atomiMinimiSciameVivo: Int64
    enum CodingKeys: String, CodingKey {
        case dannoMinimo = "danno_minimo"
        case costoPiazzamentoMinimo = "costo_piazzamento_minimo"
        case atomiMinimiSciameVivo = "atomi_minimi_sciame_vivo"
    }
}

/// Parametri della formula unica del danno (01 §9.9, §9.2.1). I numeri sono provvisori nei file.
public struct ParametriCombattimento: Codable, Hashable, Sendable {
    /// Frazione minima di efficacia: l'offesa poco adatta non è mai inefficace (01 §9.9).
    public let efficaciaMinima: Scalato
    /// Soglia sotto la quale l'annuncio dichiara l'offesa poco efficace (01 §9.9.1, 02 §4.4.1.3).
    public let sogliaPocoEfficace: Scalato
    /// Soglie delle fasce descrittive degli esiti (01 §9.7.2, 03 §5.14): proporzione
    /// del danno sulla consistenza del colpito prima dell'applicazione. Provvisorie.
    public let fasciaPerditeLieviFino: Scalato
    public let fasciaPerditeSignificativeFino: Scalato
    /// I due estremi della curva del tiro (01 §9.10.1, 03 §5.15): la resa al limite
    /// della gittata, dove il tiro disturba, e quella alla minima distanza, dove
    /// uccide. Fra i due la formula unica interpola sulla prossimità.
    public let resaTiroAlLimite: Scalato
    public let resaTiroAllaMinimaDistanza: Scalato
    /// Soglie delle fasce descrittive della vicinanza (01 §9.10.1, 02 §4.4.5),
    /// espresse sulla prossimità: zero al limite della gittata, uno a contatto. Provvisorie.
    public let fasciaVicinanzaLontanoFino: Scalato
    public let fasciaVicinanzaRavvicinatoFino: Scalato
    /// Passo della maggiorazione di accerchiamento (01 §9.10.2, 03 §5.16). Provvisorio.
    public let passoAccerchiamento: Scalato
    /// Numero massimo di concorrenti che il conteggio dell'accerchiamento considera
    /// (01 §9.10.2): oltre questo la maggiorazione non cresce più. Provvisorio.
    public let concorrentiMassimi: Int
    /// Il malus del secondo bersaglio (01 §9.11), espresso come resa conservata:
    /// un reparto già impegnato si difende di lato e rende questa frazione contro
    /// il secondo nemico. Contro il primo rende per intero, dal terzo non risponde
    /// affatto. Provvisorio.
    public let resaControSecondoBersaglio: Scalato
    /// Coefficiente di logoramento sulla soglia di disingaggio (01 §9.8, incarico 10,
    /// quarta decisione): un reparto già logorato all'ingresso nel contatto cede prima,
    /// uno fresco regge la soglia piena. Zero = coefficiente inattivo (soglia sempre piena).
    /// Formula unica nel Motore (`sogliaDisingaggioEffettiva`), coefficiente qui. PROVVISORIO.
    public let coefficienteLogoramentoSoglia: Scalato
    /// La quota delle forze che si vedono in campo all'altro sotto cui chi ha passato la propria soglia di perdite si
    /// arrende davvero (incarico 44; RDA-268). Assente: appena ne ha di meno.
    public let quotaDiChiStaPerdendo: Scalato?
    /// I turni per cui chi difende attende l'attacco, moltiplicati per ciò che manca alla propensione all'attacco
    /// dell'ufficiale (incarico 44; RDA-270). Assente: nessuno attende, e ciascuno avanza per conto suo.
    public let turniDiAttesa: Int?
    /// L'EFFETTO DELLA MANCANZA DI PROVVISTE IN BATTAGLIA (01 §5.7, §5.8; 03 §4.9.1; incarico 39): nullo nei
    /// valori che non lo dichiarano, e allora chi scende in battaglia senza provviste combatte come gli altri.
    public let privazione: ValoriPrivazione?
    /// LA STANCHEZZA della marcia forzata (01 §5.7; 03 §4.2.2, §4.2.3, §4.9.1; incarico 41): gli stessi due effetti
    /// della privazione, in due gradini — una marcia forzata, due —, il secondo più che doppio del primo e tutti e due
    /// più lievi di quelli della privazione (03 §4.3.1). Le due cose si sommano. Assente, forzare non stanca.
    public let stanchezza: ValoriPrivazione?
    /// IL RIPARO (01 §5.14.1, §5.14.3, §8b.2; 03 §4.9.3; incarico 42; RDA-249): quanto dei danni passa a chi combatte
    /// in una postazione che ha rinforzato, o dentro le mura di una piazzaforte. Assente, nessuna postazione conta.
    public let riparo: ValoriRiparo?
    enum CodingKeys: String, CodingKey {
        case privazione, stanchezza, riparo
        case efficaciaMinima = "efficacia_minima"
        case sogliaPocoEfficace = "soglia_poco_efficace"
        case fasciaPerditeLieviFino = "fascia_perdite_lievi_fino"
        case fasciaPerditeSignificativeFino = "fascia_perdite_significative_fino"
        case resaTiroAlLimite = "resa_tiro_al_limite"
        case resaTiroAllaMinimaDistanza = "resa_tiro_alla_minima_distanza"
        case fasciaVicinanzaLontanoFino = "fascia_vicinanza_lontano_fino"
        case fasciaVicinanzaRavvicinatoFino = "fascia_vicinanza_ravvicinato_fino"
        case passoAccerchiamento = "passo_accerchiamento"
        case concorrentiMassimi = "concorrenti_massimi"
        case resaControSecondoBersaglio = "resa_contro_secondo_bersaglio"
        case coefficienteLogoramentoSoglia = "coefficiente_logoramento_soglia"
        case quotaDiChiStaPerdendo = "quota_di_chi_sta_perdendo"
        case turniDiAttesa = "turni_di_attesa"
    }
}

/// DIETRO CHE COSA COMBATTE CHI DIFENDE (01 §5.14.1, §5.14.3; incarico 42): la postazione che un gruppo ha rinforzato
/// lavorandovi una giornata, oppure le mura di una piazzaforte.
/// Dall'incarico 44 anche il luogo dell'agguato: chi vi aspettava lo ha scelto (01 §9.3.2; RDA-269).
public enum Riparo: String, Hashable, Codable, Sendable, CaseIterable {
    case campo, mura, agguato
}

/// La parte dei danni che passa il riparo: fra zero escluso e uno escluso, e le mura riparano più del campo. Vale per la
/// battaglia intera e per tutti i reparti di chi difende: la formula è quella di sempre, con un coefficiente in più
/// (00 §13.3). PROVVISORI.
public struct ValoriRiparo: Codable, Hashable, Sendable {
    public let campo: Scalato
    public let mura: Scalato
    /// Assente nei dati anteriori all'incarico 44: vale quello del campo.
    public let agguato: Scalato?
    public init(campo: Scalato, mura: Scalato, agguato: Scalato? = nil) { self.campo = campo; self.mura = mura; self.agguato = agguato }
    public func danniSubiti(_ riparo: Riparo) -> Scalato {
        switch riparo {
        case .campo: return campo
        case .mura: return mura
        case .agguato: return agguato ?? campo
        }
    }
    var coerenti: Bool { mura > .zero && mura < campo && campo < .uno && (agguato.map { $0 > .zero && $0 < .uno } ?? true) }
}

/// CIÒ CHE LA MANCANZA DI PROVVISTE TOGLIE IN BATTAGLIA (01 §5.7, §5.8; 03 §4.9.1; incarico 39; RDA-226). Due
/// gradini, quelli del vocabolario (02 §4.4.5): il primo giorno senza provviste, e il secondo — che vale
/// anche per chi è in sosta di rifornimento dopo due giorni di digiuno. Ciascuno dichiara due coefficienti:
/// la CAPACITÀ OFFENSIVA che resta, e i DANNI SUBITI, che crescono. Quest'ultimo è l'effetto sui punti vita di
/// 01 §5.7 applicato dalla parte di chi colpisce: uno sciame affamato non ha meno uomini — il conto degli
/// atomi resta quello —, regge meno. La SENSIBILITÀ ALLA STANCHEZZA dell'archetipo (01 §3.4) modula quanto
/// dello scarto dall'unità tocca a quel reparto. PROVVISORI.
public struct ValoriPrivazione: Codable, Hashable, Sendable {
    public struct Gradino: Codable, Hashable, Sendable {
        /// La frazione di capacità offensiva che resta: fra zero escluso e uno.
        public let capacitaOffensiva: Scalato
        /// Il moltiplicatore dei danni subiti: da uno in su.
        public let danniSubiti: Scalato
        public init(capacitaOffensiva: Scalato, danniSubiti: Scalato) {
            self.capacitaOffensiva = capacitaOffensiva; self.danniSubiti = danniSubiti
        }
        enum CodingKeys: String, CodingKey {
            case capacitaOffensiva = "capacita_offensiva"
            case danniSubiti = "danni_subiti"
        }
        /// La capacità offensiva che resta a un archetipo con quella sensibilità: uno meno lo scarto per la
        /// sensibilità, mai sotto zero.
        public func offesa(sensibilita: Scalato) -> Scalato {
            let scarto = (Scalato.uno - capacitaOffensiva) * sensibilita
            return scarto >= .uno ? .zero : Scalato.uno - scarto
        }
        /// Il moltiplicatore dei danni che subisce un archetipo con quella sensibilità: uno più lo scarto
        /// per la sensibilità.
        public func subiti(sensibilita: Scalato) -> Scalato {
            Scalato.uno + (danniSubiti - Scalato.uno) * sensibilita
        }
    }
    public let primoGiorno: Gradino
    public let secondoGiorno: Gradino
    public init(primoGiorno: Gradino, secondoGiorno: Gradino) {
        self.primoGiorno = primoGiorno; self.secondoGiorno = secondoGiorno
    }
    enum CodingKeys: String, CodingKey {
        case primoGiorno = "primo_giorno"
        case secondoGiorno = "secondo_giorno"
    }
    /// Il gradino di chi è senza provviste da quei giorni: nulla a zero, il secondo da due in su.
    public func gradino(giorni: Int) -> Gradino? {
        giorni <= 0 ? nil : (giorni == 1 ? primoGiorno : secondoGiorno)
    }
}

/// Parametri di carattere di un ufficiale avversario (01 §14.3, 03 §6.5).
/// Un'unica intelligenza, parametri diversi; tutti provvisori nei file.
public struct DefinizioneUfficiale: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let propensioneAttacco: Scalato
    public let tolleranzaPerdite: Scalato
    public let tendenzaAccerchiamento: Scalato
    public let propensioneImboscata: Scalato
    public let propensioneRitirata: Scalato
    enum CodingKeys: String, CodingKey {
        case identificatore
        case propensioneAttacco = "propensione_attacco"
        case tolleranzaPerdite = "tolleranza_perdite"
        case tendenzaAccerchiamento = "tendenza_accerchiamento"
        case propensioneImboscata = "propensione_imboscata"
        case propensioneRitirata = "propensione_ritirata"
    }
}

/// I vantaggi nascosti del giocatore (01 §13, 03 §7): noti al programma di verifica,
/// che può disattivarli per misurare le probabilità reali (05 §12.5).
public struct VantaggiNascosti: Codable, Hashable, Sendable {
    /// L'avversario ritira unità soltanto dalla propria riga più arretrata (01 §13.2).
    public let ritirataAvversariaSoloUltimaRiga: Bool
    /// Riduzione della propensione alla ritirata dell'avversario (01 §13.2).
    public let riduzionePropensioneRitirataAvversaria: Scalato
    /// L'annientamento simultaneo non si risolve a sfavore del giocatore (01 §13.2,
    /// §15.2.5): quando entrambe le parti restano senza nulla nello stesso giro,
    /// sconfitto è l'avversario. Lo stesso vale per gli ultimi quartieri generali delle due parti, quando
    /// cadono nella stessa chiusura: la campagna è del giocatore (01 §5.18.3.4; incarico 32). A falso vale
    /// il comportamento opposto, che esiste soltanto perché il programma di verifica misuri le
    /// probabilità reali (05 §12.5).
    public let annientamentoSimultaneoAlGiocatore: Bool
    enum CodingKeys: String, CodingKey {
        case ritirataAvversariaSoloUltimaRiga = "ritirata_avversaria_solo_ultima_riga"
        case riduzionePropensioneRitirataAvversaria = "riduzione_propensione_ritirata_avversaria"
        case annientamentoSimultaneoAlGiocatore = "annientamento_simultaneo_al_giocatore"
    }
}

/// L'insieme dei valori caricati e validati che il Motore riceve (05 §1.2).
/// Un MIGLIORAMENTO di reparto (01 §4.13; incarico 31): l'addestramento mirato che in patria si dà a
/// un reparto già esistente e che in battaglia ne accresce le prestazioni. Il coefficiente agisce
/// sulla capacità offensiva del reparto che lo porta; la formula sta nel Motore (00 §13.3).
public struct DefinizioneMiglioramento: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    /// Il coefficiente della capacità offensiva del reparto migliorato: mai sotto uno, perché un
    /// miglioramento non peggiora.
    public let capacitaOffensiva: Scalato

    public init(identificatore: IdentificatoreDati, capacitaOffensiva: Scalato) {
        self.identificatore = identificatore; self.capacitaOffensiva = capacitaOffensiva
    }

    enum CodingKeys: String, CodingKey {
        case identificatore
        case capacitaOffensiva = "capacita_offensiva"
    }
}

public struct ValoriDiGioco: Sendable {
    public let versione: String
    /// Versione effettiva registrata nei salvataggi: base, o base più suffisso locale (RDA-45).
    public let versioneEffettiva: String
    public let modificatiLocalmente: Bool
    /// Versioni di salvataggio che questi valori sanno aprire (00 §15, 05 §6.6).
    public let versioniCompatibili: [String]
    public let archetipi: [IdentificatoreDati: DefinizioneArchetipo]
    public let protezioni: [TipoProtezione: ProfiloProtezione]
    public let formati: [IdentificatoreDati: FormatoBattaglia]
    public let caratteristiche: [IdentificatoreDati: CaratteristicaCampo]
    /// Il campo che ciascun terreno della mappa dà (`CaratteristicaCampo.terreni`).
    public var protezioniDegliArchetipi: [IdentificatoreDati: TipoProtezione] {
        archetipi.compactMapValues(\.protezione)
    }

    public var caratteristicheDaiTerreni: [TerrenoCasella: IdentificatoreDati] {
        var esito: [TerrenoCasella: IdentificatoreDati] = [:]
        for caratteristica in caratteristiche.values { for terreno in caratteristica.terreni ?? [] { esito[terreno] = caratteristica.identificatore } }
        return esito
    }
    public let minimi: Minimi
    public let combattimento: ParametriCombattimento
    public let ufficiali: [IdentificatoreDati: DefinizioneUfficiale]
    public let vantaggi: VantaggiNascosti
    /// I miglioramenti di reparto che il regno può dare (01 §4.13; incarico 31), per chiave.
    public let miglioramenti: [IdentificatoreDati: DefinizioneMiglioramento]
    /// Gli assetti ammessi (01 §4.7; incarico 33): le taglie in cui gli atomi di ciascun archetipo si
    /// raggruppano in sciami.
    public let assetti: Assetti
    /// Gli stessi valori com'erano prima che cambiassero i numeri degli archetipi (incarico 44; RDA-275): li usa la battaglia
    /// cominciata allora. Nulli dove non sono stati messi da parte.
    public var diPrima: ValoriDiPrima<ValoriDiGioco>? = nil
}
