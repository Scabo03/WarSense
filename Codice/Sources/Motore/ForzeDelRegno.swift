import Foundation
import Dati

// Le forze militari del regno, e ciò che una voce militare fa loro: la SOLA parte del regno che
// dipende dalla modalità di battaglia (01 §1.2; documento della modalità a campioni, 1.3; incarico 30,
// RDA-166). Il resto del regno — calendario, risorse, bilancio, voci, registro — tratta le forze come
// un valore opaco e non nomina né reparti né gruppi (`StatoRegno.swift`, `MotoreRegno.swift`).
//
// Questa versione conosce la modalità a sciami. La modalità a campioni aggiungerà qui un caso a
// `ForzeDelRegno` — l'organico dei combattenti e gli eroi, con infortuni e recuperi — e i propri
// ganci a `EffettoMilitare`, senza che il resto del regno cambi.
//
// Dalla seconda tappa (incarico 31) il regno CONSERVA le formazioni con il loro nome (01 §5.6.0.4):
// una formazione è la stessa da un anno all'altro, con il nome che il giocatore ha imparato; il
// giocatore sceglie quali mandare al fronte e quali tenere in patria; le reclute formano una
// formazione nuova che dichiara in quale stagione entra; ogni reparto paga una quota annua, e chi
// porta un miglioramento lo conserva soltanto se lo si mantiene (01 §4.13–4.14.1).

/// Una formazione del regno nella modalità a sciami: ciò che un gruppo è quando non sta su un fronte.
/// Il nome (01 §5.6.0.4), la categoria (01 §5.2) e i reparti che la compongono (01 §5.6.0); la
/// casella gliela dà il fronte quando parte.
public struct FormazioneDelRegno: Hashable, Codable, Sendable {
    /// La chiave del nome, dalla lista chiusa: la formazione lo conserva per tutta la propria
    /// esistenza, sul fronte e in patria.
    public let nome: IdentificatoreDati
    public let categoria: CategoriaFormazione
    public var composizione: [Reparto]
    /// Vero se il giocatore la tiene in patria: non parte con la campagna dell'anno (incarico 31).
    public var inPatria: Bool
    /// La stagione in cui la formazione, reclutata nell'ultimo inverno, raggiunge le altre
    /// (01 §5.9.1.4): nulla per le formazioni che ci sono già.
    public var arrivo: Stagione?
    /// IL FRONTE SU CUI LA FORMAZIONE È ADESSO (progetto d'insieme §4.3.1; incarico 38): il territorio, da
    /// quando è partita con un fronte che si apriva o vi è stata chiamata, finché quel fronte non si conclude.
    /// Nullo per chi è in patria. Con più fronti nello stesso anno è ciò che dice chi è dove: chi è su un
    /// fronte non parte con un altro e non si può chiamare altrove.
    public var fronte: IdentificatoreDati?

    public init(nome: IdentificatoreDati, categoria: CategoriaFormazione, composizione: [Reparto],
                inPatria: Bool = false, arrivo: Stagione? = nil, fronte: IdentificatoreDati? = nil) {
        self.nome = nome; self.categoria = categoria; self.composizione = composizione
        self.inPatria = inPatria; self.arrivo = arrivo; self.fronte = fronte
    }

    public var atomiTotali: Int { composizione.reduce(0) { $0 + $1.atomi } }

    /// Vero se la formazione parte col prossimo fronte che si apre, dalla prima giornata o a campagna
    /// aperta: è in patria, non vi è tenuta, e non arriva soltanto con l'inverno successivo.
    public var parteConLaCampagna: Bool { !inPatria && arrivo != .inverno && fronte == nil }

    /// Vero se la formazione C'È a quella giornata dell'anno: c'era già, oppure è una recluta dell'ultimo
    /// inverno la cui stagione è cominciata (01 §5.9.1.4; incarico 39). La recluta pronta in primavera c'è
    /// dalla prima giornata; quella pronta in estate o in autunno dalla prima giornata di quella stagione;
    /// quella che matura con l'inverno non c'è nell'anno.
    public func ePronta(alGiorno giorno: Int, giornatePerStagione: Int) -> Bool {
        guard let arrivo else { return true }
        guard let posizione = Stagione.operative.firstIndex(of: arrivo) else { return false }
        return giorno > posizione * giornatePerStagione
    }
}

/// Un elemento delle forze su cui una voce può agire (01 §4.13): nella modalità a sciami un reparto
/// di una formazione, indicato dal nome della formazione e dalla posizione nella sua composizione.
/// D'inverno le forze sono in patria e non cambiano forma, sicché l'indicazione è stabile per
/// tutto l'inverno in cui la si usa.
public struct BersaglioMilitare: Hashable, Codable, Sendable {
    public let unita: IdentificatoreDati
    public let elemento: Int

    public init(unita: IdentificatoreDati, elemento: Int) {
        self.unita = unita; self.elemento = elemento
    }

    /// Il TERRITORIO su cui si ordina un'opera permanente (01 §5.14.2; incarico 42): la voce che costruisce non agisce
    /// sulle forze, e il suo bersaglio è un territorio, detto col suo nome. La forma dell'ordine nel giornale non cambia.
    public static func territorio(_ territorio: IdentificatoreDati) -> BersaglioMilitare {
        BersaglioMilitare(unita: territorio, elemento: 0)
    }
}

/// Ciò che è entrato nelle forze con la primavera (01 §4.12; incarico 31): la formazione che le
/// reclute di un inverno hanno formato, oppure quella a cui si sono unite quando la lista dei nomi
/// era esaurita. È ciò che l'annuncio della primavera dichiara: dove e come le reclute entrano.
public struct IngressoNelleForze: Hashable, Codable, Sendable {
    public let unita: IdentificatoreDati
    public let categoria: CategoriaFormazione
    public let composizione: [Reparto]
    /// La stagione in cui le reclute raggiungono le altre forze.
    public let arrivo: Stagione
    /// Vero se le reclute si sono unite a una formazione che c'era già, anziché formarne una nuova.
    public let confluite: Bool
}

/// Gli uomini di un gruppo che ha lasciato il fronte perché non formava più uno sciame, e che con la conclusione
/// della campagna RIENTRANO nelle forze (01 §4.10.2; decisione del titolare del 5 dicembre 2026; incarico 34):
/// il nome che il gruppo aveva, i reparti che rientrano coi loro tratti, e la formazione che li accoglie — nulla
/// quando non ce n'è una e il gruppo torna come formazione propria, col suo nome. È ciò che la dichiarazione di
/// conclusione e il registro della patria dicono.
public struct RientroNelleForze: Hashable, Codable, Sendable {
    public let unita: IdentificatoreDati
    public let composizione: [Reparto]
    public let accoltaDa: IdentificatoreDati?
    /// Vero se sono i FERITI del gruppo (incarico 41): accolti dal gruppo stesso, se c'è ancora; nulli di chi li
    /// accoglie se il gruppo rinasce con loro. Nullo — e omesso — per i superstiti di 01 §4.10.2.
    public let feriti: Bool?

    public init(unita: IdentificatoreDati, composizione: [Reparto], accoltaDa: IdentificatoreDati?, feriti: Bool? = nil) {
        self.unita = unita; self.composizione = composizione; self.accoltaDa = accoltaDa
        self.feriti = feriti == true ? true : nil
    }
}

/// Un elemento delle forze nominato in un fatto del regno — ciò che il mantenimento ha sciolto, ciò
/// che ha ricevuto un miglioramento, ciò che lo ha perduto (01 §4.13–4.14.1): nella modalità a sciami
/// un reparto, con la formazione cui appartiene. Il fatto lo porta per intero, perché il registro
/// racconta il momento in cui è avvenuto e non rilegge lo stato.
public struct ElementoDelleForze: Hashable, Codable, Sendable {
    public let unita: IdentificatoreDati
    public let reparto: Reparto

    public init(unita: IdentificatoreDati, reparto: Reparto) {
        self.unita = unita; self.reparto = reparto
    }
}

/// Le forze militari del regno, nella forma della modalità di battaglia scelta all'inizio della
/// partita (01 §1.2).
public enum ForzeDelRegno: Hashable, Codable, Sendable {
    /// Modalità a sciami: le formazioni, nell'ordine in cui il regno le conserva — che è quello in
    /// cui partono per il fronte e si leggono in patria —, e la posizione, nella lista chiusa dei
    /// nomi, da cui si cerca il nome della prossima formazione.
    case sciami(formazioni: [FormazioneDelRegno], prossimoNome: Int)

    /// Le formazioni della modalità a sciami.
    public var formazioni: [FormazioneDelRegno] {
        switch self {
        case .sciami(let formazioni, _): return formazioni
        }
    }

    private var prossimoNome: Int {
        switch self {
        case .sciami(_, let prossimoNome): return prossimoNome
        }
    }

    private func con(_ formazioni: [FormazioneDelRegno]) -> ForzeDelRegno {
        .sciami(formazioni: formazioni, prossimoNome: prossimoNome)
    }

    /// Quante unità contano le forze, nella misura della modalità: nella modalità a sciami le
    /// formazioni che ci sono, senza quelle ancora in arrivo. È il numero che la dichiarazione di
    /// conclusione dice di ciò che rientra.
    public var numeroDiUnita: Int { formazioni.filter { $0.arrivo == nil }.count }

    /// Vero se il regno ha di che condurre una campagna dalla prima giornata dell'anno: vedi
    /// `possonoCondurreCampagna(alGiorno:giornatePerStagione:)`. Alla prima giornata la lunghezza della
    /// stagione non conta: c'è chi c'era e chi è pronto in primavera.
    public var possonoCondurreCampagna: Bool {
        possonoCondurreCampagna(alGiorno: 1, giornatePerStagione: 1)
    }

    /// Vero se il regno ha di che APRIRE UN FRONTE a quella giornata: nella modalità a sciami, almeno una
    /// formazione armata che parta e che a quella giornata ci sia, perché senza il fronte si concluderebbe
    /// all'istante (RDA-164). Le formazioni tenute in patria, quelle già su un altro fronte e quelle la cui
    /// stagione non è ancora cominciata non contano.
    ///
    /// LE RECLUTE PRONTE APRONO IL FRONTE (incarico 39; RDA-224; chiude S36i). Fino alla build 38 contava
    /// soltanto chi c'era già: le reclute entravano sul fronte come arrivi, ma non lo aprivano, e il regno che
    /// aveva perduto l'esercito passava l'anno seguente senza poter aprire alcun fronte, con le reclute in
    /// armi in patria. Col mondo accadeva in un anno su otto a chi gioca bene (`scripts/bilanciamento.py
    /// base`, linea di base dell'incarico 38: 12,0 % degli anni del metodico).
    public func possonoCondurreCampagna(alGiorno giorno: Int, giornatePerStagione: Int) -> Bool {
        !chiApre(alGiorno: giorno, giornatePerStagione: giornatePerStagione).isEmpty
    }

    /// LE FORMAZIONI ARMATE CHE APRONO UN FRONTE a quella giornata, cioè quelle che vi stanno dalla sua prima
    /// giornata (incarico 39): fra chi parte, le armate che c'erano già; e soltanto se non ce n'è nessuna, le
    /// reclute armate la cui stagione è cominciata. Finché un'armata che c'era già parte, le reclute pronte
    /// entrano come arrivi dalla patria, com'era (01 §5.2.1): la regola nuova vale per il solo regno che
    /// altrimenti non aprirebbe nulla.
    public func chiApre(alGiorno giorno: Int, giornatePerStagione: Int) -> [FormazioneDelRegno] {
        let partono = formazioni.filter { $0.categoria.eArmata && $0.parteConLaCampagna }
        let presenti = partono.filter { $0.arrivo == nil }
        if !presenti.isEmpty { return presenti }
        return partono.filter { $0.ePronta(alGiorno: giorno, giornatePerStagione: giornatePerStagione) }
    }

    // MARK: - Chi è su quale fronte (progetto d'insieme §4.3.1; incarico 38)

    /// Le forze dopo che un fronte si è aperto su quel territorio: chi partiva è ora su quel fronte.
    public func partendo(per territorio: IdentificatoreDati) -> ForzeDelRegno {
        con(formazioni.map { formazione in
            var nuova = formazione
            if formazione.parteConLaCampagna { nuova.fronte = territorio }
            return nuova
        })
    }

    /// Le forze dopo che un'unità che era in patria è stata CHIAMATA su un fronte aperto.
    public func chiamando(_ unita: IdentificatoreDati, sul territorio: IdentificatoreDati) -> ForzeDelRegno {
        con(formazioni.map { formazione in
            var nuova = formazione
            if formazione.nome == unita { nuova.fronte = territorio }
            return nuova
        })
    }

    /// I nomi delle unità che sono su quel fronte, nell'ordine in cui stanno.
    public func nomi(sulFronte territorio: IdentificatoreDati) -> [IdentificatoreDati] {
        formazioni.filter { $0.fronte == territorio }.map(\.nome)
    }

    /// Vero se l'unità è in patria e si può chiamare su un fronte aperto: esiste, c'è — c'era già, o è una
    /// recluta pronta in primavera, che c'è per tutto l'anno — e non è su un altro fronte. Dall'incarico 39
    /// anche le reclute di primavera, con la regola che l'avversario ha per la sua riserva
    /// (`nomiDiChiSiPuoChiamare`): chi ha perduto l'esercito deve poter difendere un territorio con ciò che
    /// ha reclutato. Le reclute d'estate e d'autunno no: il regno non sa a che giornata è il fronte (RDA-162).
    public func siPuoChiamare(_ unita: IdentificatoreDati) -> Bool {
        formazioni.contains { $0.nome == unita && ($0.arrivo == nil || $0.arrivo == .primavera) && $0.fronte == nil }
    }

    /// Vero se l'unità ha di che combattere: almeno una specie coi suoi uomini arriva a uno sciame (incarico 42; RDA-256).
    /// Chi non è armato non ne ha bisogno. Contano gli uomini, e non gli assetti scelti, che si riordinano.
    public func haDiCheCombattere(_ unita: IdentificatoreDati, assetti: Assetti) -> Bool {
        guard let formazione = formazione(unita), formazione.categoria.eArmata else { return true }
        return formazione.composizione.contains { $0.atomi >= assetti.tagliaMinima(di: $0.archetipo) ?? 1 }
    }

    /// I GRUPPI CHE NON FORMANO PIÙ UNO SCIAME PASSANO A UN ALTRO (incarico 44; RDA-272; chiude S40h e S40i). All'inizio
    /// dell'inverno gli uomini di ogni formazione armata che non ha di che combattere passano alla formazione armata che
    /// ne ha più delle loro specie, e se nessuna ne ha alla più numerosa; il nome torna libero.
    /// Resta com'è chi non ha nessun altro. Vale per i due regni.
    public func accorpandoIPochi(assetti: Assetti) -> (forze: ForzeDelRegno, accorpati: [RientroNelleForze]) {
        var nuove = formazioni
        var accorpati: [RientroNelleForze] = []
        for nome in formazioni.map(\.nome) {
            // Si guarda com'è ADESSO: chi ha già accolto gli uomini di un altro può averne abbastanza.
            guard let qui = nuove.firstIndex(where: { $0.nome == nome }), nuove[qui].categoria.eArmata,
                  !con(nuove).haDiCheCombattere(nome, assetti: assetti) else { continue }
            let pochi = nuove.remove(at: qui)
            let altre = nuove.indices.filter { nuove[$0].categoria.eArmata }
            guard !altre.isEmpty else { nuove.insert(pochi, at: qui); continue }
            // Uno solo accoglie tutti: chi ha più uomini delle loro specie, e a parità il più numeroso.
            let specie = Set(pochi.composizione.map(\.specie))
            func conto(_ i: Int) -> (Int, Int) {
                (nuove[i].composizione.filter { specie.contains($0.specie) }.reduce(0) { $0 + $1.atomi }, nuove[i].atomiTotali)
            }
            let accoglie = altre.max { conto($0) == conto($1) ? $0 > $1 : conto($0) < conto($1) }!
            for reparto in pochi.composizione {
                nuove[accoglie].composizione = Self.nelTotale(reparto, di: nuove[accoglie].composizione, assetti: assetti)
            }
            accorpati.append(RientroNelleForze(unita: pochi.nome, composizione: pochi.composizione, accoltaDa: nuove[accoglie].nome))
        }
        return (con(nuove), accorpati)
    }

    /// Il fronte su cui è l'unità con quel nome; nullo se è in patria, o se non esiste.
    public func fronte(di unita: IdentificatoreDati) -> IdentificatoreDati? {
        formazioni.first { $0.nome == unita }?.fronte
    }

    /// La formazione con quel nome, se esiste.
    public func formazione(_ nome: IdentificatoreDati) -> FormazioneDelRegno? {
        formazioni.first { $0.nome == nome }
    }

    // MARK: - La scelta di chi parte (incarico 31)

    /// Vero se le forze hanno un'unità con questo nome.
    public func conosce(unita: IdentificatoreDati) -> Bool {
        formazioni.contains { $0.nome == unita }
    }

    /// Vero se l'unità è destinata al fronte; nulla se non esiste.
    public func destinataAlFronte(_ unita: IdentificatoreDati) -> Bool? {
        formazioni.first { $0.nome == unita }.map { !$0.inPatria }
    }

    /// Le forze con un'unità destinata al fronte oppure tenuta in patria.
    public func destinando(_ unita: IdentificatoreDati, alFronte: Bool) -> ForzeDelRegno {
        con(formazioni.map { formazione in
            var nuova = formazione
            if formazione.nome == unita { nuova.inPatria = !alFronte }
            return nuova
        })
    }

    // MARK: - I nomi (01 §5.6.0.4)

    /// Il primo nome della lista che nessuna formazione porta, cercato dalla posizione corrente e
    /// in giro: così un nome liberato dalla perdita di una formazione non torna finché la lista
    /// non è stata percorsa per intero. Nulla se tutti i nomi sono in uso.
    private static func nomeLibero(fra nomi: [IdentificatoreDati], da posizione: Int,
                                   inUso: Set<IdentificatoreDati>) -> (nome: IdentificatoreDati, dopo: Int)? {
        guard !nomi.isEmpty else { return nil }
        for passo in 0..<nomi.count {
            let indice = (posizione + passo) % nomi.count
            if !inUso.contains(nomi[indice]) { return (nomi[indice], (indice + 1) % nomi.count) }
        }
        return nil
    }

    // MARK: - Nascita

    /// Le forze iniziali dichiarate dai valori, tradotte e verificate come i gruppi di uno scenario.
    /// Ricevono i primi nomi della lista, nell'ordine in cui sono dichiarate.
    public static func iniziali(_ dichiarate: [FormazioneIniziale],
                                nomi: [IdentificatoreDati]) throws -> ForzeDelRegno {
        guard dichiarate.count <= nomi.count else { throw ErroreForze.nomiInsufficienti }
        var formazioni: [FormazioneDelRegno] = []
        for (indice, dichiarata) in dichiarate.enumerated() {
            let categoria: CategoriaFormazione
            switch dichiarata.categoria {
            case "armato":
                guard dichiarata.competenza == nil, dichiarata.carico == nil,
                      dichiarata.sogliaProtezione == nil else { throw ErroreForze.formazioneIncoerente }
                categoria = .armato
            case "ricognizione":
                guard let competenza = dichiarata.competenza, competenza >= 0, dichiarata.carico == nil,
                      dichiarata.sogliaProtezione == nil else { throw ErroreForze.formazioneIncoerente }
                categoria = .ricognizione(competenza: competenza)
            case "non_armata":
                guard let carico = dichiarata.carico, carico >= 0,
                      let soglia = dichiarata.sogliaProtezione, soglia >= 0,
                      dichiarata.competenza == nil else { throw ErroreForze.formazioneIncoerente }
                categoria = .nonArmata(carico: carico, sogliaProtezione: soglia)
            default:
                throw ErroreForze.formazioneIncoerente
            }
            guard !dichiarata.composizione.isEmpty,
                  dichiarata.composizione.allSatisfy({ $0.atomi >= 1 }) else {
                throw ErroreForze.formazioneIncoerente
            }
            formazioni.append(FormazioneDelRegno(
                nome: nomi[indice], categoria: categoria,
                composizione: dichiarata.composizione.map {
                    // Con la ripartizione in sciami che i dati dichiarano (01 §4.1.1; incarico 33): le
                    // forze con cui il regno comincia sono organizzate in patria.
                    Reparto(archetipo: $0.archetipo, atomi: $0.atomi, ripartizione: $0.ripartizione)
                }))
        }
        return .sciami(formazioni: formazioni, prossimoNome: nomi.isEmpty ? 0 : dichiarate.count % nomi.count)
    }

    // MARK: - I regni avversari e le notizie (incarico 33)

    /// Nessuna forza.
    public static let vuote = ForzeDelRegno.sciami(formazioni: [], prossimoNome: 0)

    /// LA CONSISTENZA delle forze in armi, coi nomi del regno comune alle due modalità (01 §1.2): la
    /// misura — nella modalità a sciami, gli atomi — e il numero delle unità, cioè delle formazioni armate.
    public struct Consistenza: Hashable, Sendable {
        public let misura: Int
        public let unita: Int
        public init(misura: Int, unita: Int) { self.misura = misura; self.unita = unita }
    }

    /// Le formazioni che un presidio del regno AVVERSARIO ha sul fronte all'aprirsi della primavera:
    /// quelle che ci sono e le reclute pronte in primavera. Quelle che maturano in estate o in autunno
    /// non raggiungono il fronte nell'anno: restano nel loro regno e ci sono dall'inverno dopo
    /// (scostamento S31m — per il giocatore arrivano a campagna aperta).
    public var sulFronteInPrimavera: [FormazioneDelRegno] {
        formazioni.filter { !$0.inPatria && ($0.arrivo == nil || $0.arrivo == .primavera) }
    }

    /// La consistenza delle formazioni ARMATE che il regno ha sul fronte all'aprirsi della primavera.
    public var consistenzaInPrimavera: Consistenza {
        let armate = sulFronteInPrimavera.filter { $0.categoria.eArmata }
        return Consistenza(misura: armate.reduce(0) { $0 + $1.atomiTotali }, unita: armate.count)
    }

    /// Le forze come saranno in primavera se le leve date maturano come dichiarano, e nient'altro
    /// cambia: è ciò su cui una notizia d'inverno stima (01 §5.9.1.7). Usa la stessa regola con cui le
    /// reclute entrano nelle forze, sicché la stima e il fatto non possono divergere per costruzione.
    public func conLeLeve(_ leve: [(effetto: EffettoMilitare, pronto: Stagione)],
                          anno: Int, nomi: [IdentificatoreDati]) -> ForzeDelRegno {
        conGliArriviGiunti()
            .dopoLaPrimavera(reclute: leve, miglioramenti: [], mantenuti: [], anno: anno, nomi: nomi).forze
    }

    /// I nomi delle unità, nell'ordine in cui stanno.
    public var nomiDelleUnita: [IdentificatoreDati] { formazioni.map(\.nome) }

    // MARK: - La riserva e la chiamata (progetto d'insieme §5.2; incarico 37)

    /// I nomi delle unità tenute in patria, nell'ordine in cui stanno.
    public var nomiDelleUnitaInPatria: [IdentificatoreDati] { formazioni.filter(\.inPatria).map(\.nome) }

    /// I nomi delle unità che partono con la campagna dell'anno, dalla prima giornata o a campagna aperta.
    public var nomiDiChiParteConLaCampagna: [IdentificatoreDati] {
        formazioni.filter(\.parteConLaCampagna).map(\.nome)
    }

    /// I nomi delle unità che una CHIAMATA dalla patria può portare al fronte adesso: quelle in armi che ci
    /// sono già, o che arrivano con la primavera.
    public var nomiDiChiSiPuoChiamare: [IdentificatoreDati] {
        formazioni.filter { $0.categoria.eArmata && ($0.arrivo == nil || $0.arrivo == .primavera) }.map(\.nome)
    }

    /// La misura in armi di un'unità: nella modalità a sciami gli atomi, se la formazione è armata; zero
    /// se non lo è o se non esiste.
    public func misuraInArmi(di unita: IdentificatoreDati) -> Int {
        formazioni.first { $0.nome == unita && $0.categoria.eArmata }?.atomiTotali ?? 0
    }

    /// La consistenza di tutte le unità in armi, dovunque siano e quando arrivino.
    public var consistenzaInArmi: Consistenza {
        let armate = formazioni.filter { $0.categoria.eArmata }
        return Consistenza(misura: armate.reduce(0) { $0 + $1.atomiTotali }, unita: armate.count)
    }

    /// I NOMI INTERNI del regno avversario: tanti quanti ne servono, perché le sue unità stanno su più
    /// fronti e la lista chiusa dei nomi parlati non basterebbe. Non si dicono a nessuno (02 §6.4.1) e
    /// non entrano in una campagna: lì i gruppi avversari prendono un nome della lista chiusa.
    public static func nomiInterni(_ quanti: Int) -> [IdentificatoreDati] {
        (1...max(1, quanti)).map { "unita_" + String($0) }
    }

    /// Le sole formazioni coi nomi dati, nell'ordine in cui stanno: il presidio di un fronte.
    public func scelte(_ nomi: Set<IdentificatoreDati>) -> ForzeDelRegno {
        .sciami(formazioni: formazioni.filter { nomi.contains($0.nome) }, prossimoNome: 0)
    }

    /// Le forze del regno AVVERSARIO dopo la campagna combattuta su un suo fronte: al posto delle
    /// formazioni che vi erano partite stanno quelle che il fronte restituisce — i gruppi rimasti, di
    /// ogni categoria —, e tutte le altre restano com'erano. Chi rientra prende i nomi di chi era
    /// partito, nell'ordine; se sul fronte i gruppi sono diventati di più, i nomi in più vengono dalla
    /// lista interna. Restituisce anche i nomi di chi è rientrato: sono il presidio di quel fronte.
    public func dopoLaCampagnaAvversaria(partite: Set<IdentificatoreDati>, rientrano: ForzeDelRegno,
                                         nomi: [IdentificatoreDati])
        -> (forze: ForzeDelRegno, rientrate: [IdentificatoreDati]) {
        var liberi = formazioni.filter { partite.contains($0.nome) }.map(\.nome)
        var esito = formazioni.filter { !partite.contains($0.nome) }
        var prossimo = prossimoNome
        var rientrate: [IdentificatoreDati] = []
        for formazione in rientrano.formazioni {
            let nome: IdentificatoreDati
            if !liberi.isEmpty {
                nome = liberi.removeFirst()
            } else if let libero = Self.nomeLibero(fra: nomi, da: prossimo, inUso: Set(esito.map(\.nome))) {
                nome = libero.nome; prossimo = libero.dopo
            } else if let ultima = esito.lastIndex(where: { rientrate.contains($0.nome) && $0.categoria.eArmata }),
                      formazione.categoria.eArmata {
                esito[ultima].composizione += formazione.composizione
                continue
            } else {
                continue
            }
            // Chi rientra tenuto in patria — gli uomini di un gruppo che non formava più uno sciame, quando dal
            // fronte non rientrava alcuna formazione armata (01 §4.10.2.1; incarico 34) — resta nel suo regno.
            esito.append(FormazioneDelRegno(nome: nome, categoria: formazione.categoria,
                                            composizione: formazione.composizione, inPatria: formazione.inPatria))
            rientrate.append(nome)
        }
        return (.sciami(formazioni: esito, prossimoNome: prossimo), rientrate)
    }

    // MARK: - I superstiti che rientrano in patria (01 §4.10.2; decisione del titolare del 5 dicembre 2026)

    /// Le formazioni che rientrano da una campagna, con gli uomini dei gruppi che avevano lasciato il fronte
    /// perché non formavano più uno sciame (incarico 34). Le regole sono quelle della seconda tappa sulle
    /// specie e sui nomi (RDA-194). Ciascun reparto rientrato entra nel TOTALE della sua specie (archetipo,
    /// miglioramento, anno di leva) nella formazione ARMATA che, fra quelle che rientrano dalla stessa campagna,
    /// ne ha più atomi — a parità, la prima nell'ordine —: i resti di una specie completano gli sciami della
    /// stessa specie e di nessun'altra (S31h), gli sciami che la formazione aveva restano e i nuovi atomi si
    /// raggruppano coi suoi resti (01 §4.10, §4.11), e il reparto conserva i tratti che il mantenimento e i
    /// miglioramenti distinguono. Non accolgono nessuno le formazioni tenute in patria e le reclute che non
    /// erano arrivate, che non erano partite, né quelle che non sono armate. I reparti la cui specie nessuna
    /// formazione armata rientrata ha restano insieme, come FORMAZIONE PROPRIA col nome e la categoria che il
    /// gruppo aveva — il nome è della formazione e vive finché essa vive (RDA-175) —, che nasce TENUTA IN PATRIA:
    /// i loro atomi non formano uno sciame, e da soli non lo formerebbero mai, perché nessun totale della loro
    /// specie li attende. Il giocatore può mandarla al fronte in primavera, come ogni formazione (RDA-176); il
    /// regno avversario non la manda. Messi a sé dentro un'altra formazione, la divisione — che stacca reparti
    /// interi (S31j) — avrebbe potuto staccarli da soli, e rimettere sul fronte un gruppo senza uno sciame:
    /// misurato al banco, erano battaglie senza un colpo (incarico 34). Se tutti i reparti trovano la loro specie,
    /// il gruppo non esiste più e il suo nome torna libero, come quello di ogni formazione che cessa (RDA-178).
    /// Senza gli assetti — i valori costruiti a mano dalle prove — il reparto entra nella formazione a sé.
    public static func coiRientrati(_ superstiti: [FormazioneDelRegno], rientrati: [RientroInPatria],
                                    assetti: Assetti? = nil, perRifareUnGruppo: Int? = nil)
        -> (formazioni: [FormazioneDelRegno], rientri: [RientroNelleForze]) {
        var formazioni = superstiti
        var rientri: [RientroNelleForze] = []
        let candidate = superstiti.indices.filter { superstiti[$0].categoria.eArmata && superstiti[$0].arrivo == nil }
        // I FERITI (incarico 41; RDA-243), prima degli altri e un gruppo alla volta, quante che siano le battaglie in
        // cui sono caduti: tornano nel loro gruppo, se c'è ancora; se è stato annientato il gruppo rinasce coi suoi
        // feriti, col nome che aveva, quando bastano a uno sciame — e parte col prossimo fronte, come prima —;
        // altrimenti li accoglie chi ha più uomini della loro specie, come i superstiti qui sotto.
        // Con loro i superstiti dello stesso gruppo che non formavano più uno sciame: è lo stesso gruppo, e un nome
        // porta una formazione sola.
        let coiFeriti = Set(rientrati.filter { $0.feriti == true }.map(\.nome))
        var daAccogliere = rientrati.filter { !coiFeriti.contains($0.nome) }
        var visti = Set<IdentificatoreDati>()
        for primo in rientrati where coiFeriti.contains(primo.nome) && visti.insert(primo.nome).inserted {
            let insieme = rientrati.filter { $0.nome == primo.nome }.flatMap(\.composizione)
                .reduce(into: [Reparto]()) { $0 = nelTotale($1, di: $0, assetti: assetti) }
            if let suo = candidate.first(where: { formazioni[$0].nome == primo.nome }) {
                for reparto in insieme {
                    formazioni[suo].composizione = nelTotale(reparto, di: formazioni[suo].composizione, assetti: assetti)
                }
                rientri.append(RientroNelleForze(unita: primo.nome, composizione: insieme, accoltaDa: primo.nome, feriti: true))
            } else if let assetti, insieme.contains(where: { !RegoleDegliAssetti(assetti).effettiva($0).isEmpty }),
                      candidate.isEmpty || insieme.reduce(0, { $0 + $1.atomi }) >= perRifareUnGruppo ?? 1 {
                formazioni.append(FormazioneDelRegno(nome: primo.nome, categoria: primo.categoria, composizione: insieme))
                rientri.append(RientroNelleForze(unita: primo.nome, composizione: insieme, accoltaDa: nil, feriti: true))
            } else {
                daAccogliere.append(RientroInPatria(parte: primo.parte, nome: primo.nome, categoria: primo.categoria,
                                                    composizione: insieme, feriti: true))
            }
        }
        for gruppo in daAccogliere {
            var accolti: [(indice: Int, reparti: [Reparto])] = []
            var soli: [Reparto] = []
            for reparto in gruppo.composizione {
                func dellaSpecie(_ indice: Int) -> Int {
                    formazioni[indice].composizione.filter { $0.specie == reparto.specie }.reduce(0) { $0 + $1.atomi }
                }
                guard var scelta = candidate.first(where: { dellaSpecie($0) > 0 }) else {
                    // CHI NESSUNO DELLA SUA SPECIE ACCOGLIE, feriti e superstiti (incarico 42; chiude S39f), va con la
                    // formazione armata più numerosa, a parte nella sua composizione: un gruppo che non forma uno sciame,
                    // in più da ascoltare e da comandare, non serve a niente. Solo resta soltanto se non c'è nessuno.
                    if perRifareUnGruppo != nil,
                       let numerosa = candidate.max(by: { a, b in
                           let x = formazioni[a].atomiTotali, y = formazioni[b].atomiTotali
                           return x == y ? a > b : x < y }) {
                        if let posto = accolti.firstIndex(where: { $0.indice == numerosa }) { accolti[posto].reparti.append(reparto) }
                        else { accolti.append((numerosa, [reparto])) }
                    } else {
                        soli.append(reparto.con(ripartizione: nil))
                    }
                    continue
                }
                for indice in candidate where dellaSpecie(indice) > dellaSpecie(scelta) { scelta = indice }
                if let posto = accolti.firstIndex(where: { $0.indice == scelta }) {
                    accolti[posto].reparti.append(reparto)
                } else {
                    accolti.append((scelta, [reparto]))
                }
            }
            for (indice, reparti) in accolti {
                for reparto in reparti {
                    formazioni[indice].composizione = Self.nelTotale(reparto, di: formazioni[indice].composizione,
                                                                      assetti: assetti)
                }
                rientri.append(RientroNelleForze(unita: gruppo.nome, composizione: reparti,
                                                 accoltaDa: formazioni[indice].nome, feriti: gruppo.feriti))
            }
            if !soli.isEmpty {
                formazioni.append(FormazioneDelRegno(nome: gruppo.nome, categoria: gruppo.categoria,
                                                     composizione: soli, inPatria: true))
                rientri.append(RientroNelleForze(unita: gruppo.nome, composizione: soli, accoltaDa: nil, feriti: gruppo.feriti))
            }
        }
        return (formazioni, rientri)
    }

    /// La composizione con un reparto rientrato dentro il totale della sua specie (01 §4.10.2.1): nel primo reparto
    /// di quella specie, coi suoi atomi; la ripartizione tiene gli sciami che quel reparto aveva e raggruppa da sé i
    /// suoi resti coi nuovi atomi, sicché resta ammessa e la scelta del giocatore non si perde. Se la specie non
    /// c'è, o se gli assetti non sono noti, il reparto entra a sé.
    static func nelTotale(_ nuovo: Reparto, di composizione: [Reparto], assetti: Assetti?) -> [Reparto] {
        guard let assetti, let i = composizione.firstIndex(where: { $0.specie == nuovo.specie }) else {
            return composizione + [nuovo.con(ripartizione: nil)]
        }
        let regole = RegoleDegliAssetti(assetti)
        let vecchio = composizione[i]
        let atomi = vecchio.atomi + nuovo.atomi
        var ripartizione: [Int]? = nil
        if vecchio.ripartizione != nil {
            let sciami = regole.effettiva(vecchio)
            let liberi = atomi - sciami.reduce(0, +)
            ripartizione = regole.canonica(sciami + regole.automatica(archetipo: vecchio.archetipo, atomi: liberi),
                                           archetipo: vecchio.archetipo, atomi: atomi)
        }
        var esito = composizione
        esito[i] = Reparto(archetipo: vecchio.archetipo, atomi: atomi, miglioramento: vecchio.miglioramento,
                           leva: vecchio.leva, ripartizione: ripartizione)
        return esito
    }

    public enum ErroreForze: Error, Equatable {
        /// Una formazione iniziale con una categoria ignota, dati di un'altra categoria, o vuota.
        case formazioneIncoerente
        /// La lista chiusa dei nomi non basta alle formazioni iniziali.
        case nomiInsufficienti
    }

    // MARK: - La primavera: reclute, miglioramenti (01 §4.12–4.14)

    /// Vero se il bersaglio indica un elemento che esiste.
    public func esiste(_ bersaglio: BersaglioMilitare) -> Bool { reparto(bersaglio) != nil }

    /// Il reparto che un bersaglio indica.
    public func reparto(_ bersaglio: BersaglioMilitare) -> Reparto? {
        guard let formazione = formazioni.first(where: { $0.nome == bersaglio.unita }),
              formazione.composizione.indices.contains(bersaglio.elemento) else { return nil }
        return formazione.composizione[bersaglio.elemento]
    }

    /// La misura di un bersaglio, cui si applica il costo di base: nella modalità a sciami gli atomi
    /// del reparto.
    public func misura(di bersaglio: BersaglioMilitare) -> Int? { reparto(bersaglio)?.atomi }

    /// Gli elementi su cui una voce può agire, nell'ordine in cui le forze si leggono: per il
    /// miglioramento i reparti che non ne portano uno, per il mantenimento quelli che portano
    /// quel miglioramento. Soltanto le formazioni che ci sono: chi è ancora in arrivo non si
    /// addestra una seconda volta nello stesso inverno. Vuoto per le voci senza bersaglio.
    public func bersagli(di effetto: EffettoMilitare) -> [BersaglioMilitare] {
        var esito: [BersaglioMilitare] = []
        for formazione in formazioni where formazione.arrivo == nil {
            for (indice, reparto) in formazione.composizione.enumerated() {
                let ammesso: Bool
                switch effetto {
                case .reclutaReparto, .acquisisci, .costruisci: ammesso = false
                case .miglioraReparto: ammesso = reparto.miglioramento == nil
                case .mantieniMiglioramento(let miglioramento): ammesso = reparto.miglioramento == miglioramento
                }
                if ammesso { esito.append(BersaglioMilitare(unita: formazione.nome, elemento: indice)) }
            }
        }
        return esito
    }

    /// Le forze dopo la PRIMAVERA (01 §4.12–4.14; incarico 31). Tre cose, in quest'ordine.
    ///
    /// I miglioramenti non mantenuti si perdono, e il reparto resta (01 §4.14): `mantenuti` sono i
    /// bersagli delle voci di mantenimento ordinate nell'inverno.
    ///
    /// I miglioramenti ordinati nell'inverno si applicano ai loro bersagli.
    ///
    /// Le reclute formano una formazione armata nuova PER CIASCUNA STAGIONE in cui maturano, con un
    /// reparto per leva (RDA-166): quella pronta in primavera parte con le altre; quelle pronte in
    /// estate e in autunno raggiungono il quartier generale a campagna aperta (01 §5.2.1, §5.17.1);
    /// quella pronta con l'inverno successivo resta in patria. Ciascuna riceve il prossimo nome
    /// libero della lista e lo conserva; se i nomi sono tutti in uso, o le formazioni sono già quante il
    /// `tetto` ne ammette (i nomi che restano all'avversario non si prendono: incarico 37), le reclute si
    /// uniscono all'ultima formazione armata. Riunire le reclute a un altro gruppo o tenerle distinte è una
    /// scelta che il giocatore compie sulla mappa (01 §5.6.0.2, §5.6.0.3).
    public func dopoLaPrimavera(reclute: [(effetto: EffettoMilitare, pronto: Stagione)],
                                miglioramenti: [(bersaglio: BersaglioMilitare, miglioramento: IdentificatoreDati)],
                                mantenuti: Set<BersaglioMilitare>,
                                anno: Int, nomi: [IdentificatoreDati], tetto: Int? = nil)
        -> (forze: ForzeDelRegno, ingressi: [IngressoNelleForze], migliorati: [ElementoDelleForze],
            perduti: [ElementoDelleForze]) {
        var formazioni = self.formazioni
        var prossimo = prossimoNome
        var perduti: [ElementoDelleForze] = []

        for f in formazioni.indices where formazioni[f].arrivo == nil {
            for r in formazioni[f].composizione.indices {
                let reparto = formazioni[f].composizione[r]
                guard reparto.miglioramento != nil,
                      !mantenuti.contains(BersaglioMilitare(unita: formazioni[f].nome, elemento: r)) else { continue }
                perduti.append(ElementoDelleForze(unita: formazioni[f].nome, reparto: reparto))
                formazioni[f].composizione[r] = reparto.con(miglioramento: nil)
            }
        }

        var migliorati: [ElementoDelleForze] = []
        for ordine in miglioramenti {
            guard let f = formazioni.firstIndex(where: { $0.nome == ordine.bersaglio.unita }),
                  formazioni[f].composizione.indices.contains(ordine.bersaglio.elemento) else { continue }
            let r = ordine.bersaglio.elemento
            formazioni[f].composizione[r] = formazioni[f].composizione[r].con(miglioramento: ordine.miglioramento)
            migliorati.append(ElementoDelleForze(unita: formazioni[f].nome, reparto: formazioni[f].composizione[r]))
        }

        var ingressi: [IngressoNelleForze] = []
        for stagione in Stagione.allCases {
            let reparti = reclute.filter { $0.pronto == stagione }.compactMap { leva -> Reparto? in
                guard case .reclutaReparto(let archetipo, let atomi) = leva.effetto else { return nil }
                // SI RECLUTA PER ASSETTI (01 §4.7, §4.12; incarico 33): la leva dà uno sciame della
                // propria misura, che il caricatore ha accertato essere un assetto dell'archetipo.
                return Reparto(archetipo: archetipo, atomi: atomi, leva: anno, ripartizione: [atomi])
            }
            guard !reparti.isEmpty else { continue }
            let inUso = Set(formazioni.map(\.nome))
            let sottoIlTetto = formazioni.count < (tetto ?? Int.max) || !formazioni.contains { $0.categoria.eArmata }
            if sottoIlTetto, let libero = Self.nomeLibero(fra: nomi, da: prossimo, inUso: inUso) {
                prossimo = libero.dopo
                formazioni.append(FormazioneDelRegno(nome: libero.nome, categoria: .armato,
                                                     composizione: reparti, arrivo: stagione))
                ingressi.append(IngressoNelleForze(unita: libero.nome, categoria: .armato,
                                                   composizione: reparti, arrivo: stagione, confluite: false))
            } else if let ultima = formazioni.lastIndex(where: { $0.categoria.eArmata }) {
                formazioni[ultima].composizione += reparti
                ingressi.append(IngressoNelleForze(unita: formazioni[ultima].nome, categoria: .armato,
                                                   composizione: reparti,
                                                   arrivo: formazioni[ultima].arrivo ?? .primavera, confluite: true))
            }
        }
        return (.sciami(formazioni: formazioni, prossimoNome: prossimo), ingressi, migliorati, perduti)
    }

    // MARK: - La campagna dell'anno

    /// Le forze dopo che la campagna dell'anno si è conclusa (01 §2.6, §4.12): chi non era partito
    /// resta com'era; di chi era partito resta ciò che il fronte restituisce — le formazioni
    /// rientrate, col loro nome, e gli arrivi che la campagna non ha fatto in tempo a ricevere. Le
    /// formazioni che c'erano conservano il posto che avevano; quelle nate sul fronte, per
    /// divisione, seguono. I caduti non tornano.
    ///
    /// Col territorio (incarico 38) era partito chi è su QUEL fronte: chi è in patria o su un altro fronte
    /// resta com'era. Chi rientra è di nuovo in patria — non è più su alcun fronte — e conserva la
    /// destinazione che aveva: chi partiva riparte col prossimo fronte, chi era tenuto in patria e vi era
    /// stato chiamato torna tenuto in patria. Senza territorio (le forze di un regno che non tiene i propri
    /// uomini per fronte: quelle scritte prima) era partito chi parte con la campagna.
    public func dopoLaCampagna(rientrano: ForzeDelRegno, dal territorio: IdentificatoreDati? = nil) -> ForzeDelRegno {
        let rientrate = rientrano.formazioni
        // Col territorio non c'è ripiego: se nessuno è su quel fronte — il contrattacco a cui il giocatore non
        // ha mandato nessuno — nessuno era partito, e nessuno si perde.
        let perFronte = territorio != nil
        var esito: [FormazioneDelRegno] = []
        for formazione in formazioni {
            let eraPartita = perFronte ? formazione.fronte == territorio : formazione.parteConLaCampagna
            if !eraPartita {
                esito.append(formazione)
            } else if var tornata = rientrate.first(where: { $0.nome == formazione.nome }) {
                // Gli uomini di un gruppo che non formava più uno sciame rientrano tenuti in patria (01
                // §4.10.2.1): lo dice chi rientra. Per gli altri vale la destinazione che la formazione aveva.
                tornata.inPatria = tornata.inPatria || formazione.inPatria
                tornata.fronte = nil
                esito.append(tornata)
            }
        }
        let note = Set(formazioni.map(\.nome))
        esito += rientrate.filter { !note.contains($0.nome) }
        return con(esito)
    }

    /// Le forze all'inizio dell'inverno: chi era ancora in arrivo — perché la campagna si è chiusa
    /// prima, o non c'è stata, o perché maturava con l'inverno — raggiunge le altre in patria.
    public func conGliArriviGiunti() -> ForzeDelRegno {
        con(formazioni.map { formazione in
            var nuova = formazione
            nuova.arrivo = nil
            return nuova
        })
    }

    // MARK: - Il mantenimento (01 §4.14.1; decisione del titolare del 2026-11-23)

    /// La quota annua di un reparto: gli atomi per la quota di un atomo, troncata (00 §13.5) e mai
    /// sotto il minimo (00 §13.6).
    public static func quota(di reparto: Reparto, valori: ValoriMantenimento) -> Int {
        max(valori.quotaMinima, Int(valori.quotaPerMisura.applicato(a: Int64(reparto.atomi))))
    }

    /// La quota annua di mantenimento di tutte le forze.
    public func quotaDiMantenimento(valori: ValoriMantenimento) -> Int {
        formazioni.reduce(0) { somma, formazione in
            somma + formazione.composizione.reduce(0) { $0 + Self.quota(di: $1, valori: valori) }
        }
    }

    /// Il MANTENIMENTO all'inizio dell'inverno (01 §4.14.1): ogni reparto ha una quota annua. Se
    /// ciò che è disponibile non basta, si sciolgono per primi i reparti reclutati per ultimi —
    /// l'anno di leva più recente; a parità, quelli che stanno più in fondo fra le formazioni e,
    /// dentro una formazione, nella sua composizione — finché la quota dei reparti che restano non
    /// rientra nel disponibile. Una formazione rimasta senza reparti non esiste più, e il suo nome
    /// torna libero. Restituisce le forze che restano, la quota da prelevare e ciò che è stato sciolto.
    ///
    /// DALLA PIÙ NUMEROSA (incarico 44; RDA-274): dalla quarta edizione del regno, fra i reparti della stessa leva se ne va
    /// uno della formazione che ha più uomini. Dal fondo sparivano presidi interi, e il governo avversario, che non lascia
    /// un fronte vuoto, vi mandava la riserva: un regno povero non muoveva più nessuno. Vale per i due regni.
    public func mantenute(con disponibile: Int, valori: ValoriMantenimento, dallaPiuNumerosa: Bool = false)
        -> (forze: ForzeDelRegno, quota: Int, sciolti: [ElementoDelleForze]) {
        var formazioni = self.formazioni
        var quota = quotaDiMantenimento(valori: valori)
        var sciolti: [ElementoDelleForze] = []
        while quota > disponibile {
            // L'ultimo reclutato: anno di leva più alto (i reparti senza anno sono i più anziani);
            // a parità, la formazione e poi il reparto che stanno più in fondo.
            var scelto: (formazione: Int, reparto: Int, leva: Int, uomini: Int)?
            for f in formazioni.indices {
                for r in formazioni[f].composizione.indices {
                    let leva = formazioni[f].composizione[r].leva ?? 0
                    let uomini = dallaPiuNumerosa ? formazioni[f].atomiTotali : 0
                    if scelto == nil || (leva, uomini) >= (scelto!.leva, scelto!.uomini) { scelto = (f, r, leva, uomini) }
                }
            }
            guard let ultimo = scelto else { break }
            let reparto = formazioni[ultimo.formazione].composizione.remove(at: ultimo.reparto)
            sciolti.append(ElementoDelleForze(unita: formazioni[ultimo.formazione].nome, reparto: reparto))
            quota -= Self.quota(di: reparto, valori: valori)
        }
        formazioni.removeAll { $0.composizione.isEmpty }
        return (con(formazioni), quota, sciolti)
    }
}

/// Esemplari degli elementi delle forze, per gli elenchi di riferimento del regno comune: il
/// collaudo pretende una frase per ogni fatto, e il regno comune non può nominare i reparti.
public enum Esemplari {
    public static let bersaglio = BersaglioMilitare(unita: "lupo", elemento: 0)
    public static let sciolto = ElementoDelleForze(unita: "lince",
                                                  reparto: Reparto(archetipo: "fanteria_leggera", atomi: 6, leva: 1))
    public static let migliorato = ElementoDelleForze(
        unita: "lupo", reparto: Reparto(archetipo: "fanteria_pesante", atomi: 8,
                                        miglioramento: "addestramento_mirato"))
    public static let rientroAccolto = RientroNelleForze(unita: "corvo", composizione: [
        Reparto(archetipo: "fanteria_leggera", atomi: 2)], accoltaDa: "lupo")
    public static let rientroDaSolo = RientroNelleForze(unita: "corvo", composizione: [
        Reparto(archetipo: "fanteria_leggera", atomi: 2)], accoltaDa: nil)
    public static func ingresso(_ arrivo: Stagione, confluite: Bool) -> IngressoNelleForze {
        IngressoNelleForze(unita: "lince", categoria: .armato,
                           composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6, leva: 1)],
                           arrivo: arrivo, confluite: confluite)
    }
}
