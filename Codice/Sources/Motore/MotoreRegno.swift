import Foundation
import Dati

/// Le regole del regno: validazione e applicazione dei comandi (05 §3.1, §3.5; incarico 30).
/// Deterministico: stesso comando su stesso stato, stesso esito e stessi eventi (00 §3.1). Nessun
/// numero di gioco vive qui (00 §13.1): le formule sono nel codice, i coefficienti in `regno.json`.
///
/// Come `StatoRegno.swift`, questo file non nomina nulla che appartenga a una modalità di battaglia:
/// le forze sono un valore opaco e ciò che una voce dà è un gancio (`ForzeDelRegno.swift`).
public struct MotoreRegno: Sendable {
    public let valori: ValoriRegno
    /// LE BASI DEI FRONTI, per identificatore del fronte (incarico 33; rifatte nell'incarico 36): per ogni
    /// fronte lo scenario da cui nasce la sua campagna. Nel gioco è la sola MAPPA del fronte
    /// (`basiDeiFronti(di:)`): le forze delle due parti vengono dai due regni, e le caselle dalla regola
    /// d'apertura (01 §5.2.1.1). Le prove possono dare a un fronte una base propria — caselle dichiarate,
    /// forze nemiche ferme, o uno schieramento avversario fisso — per mettere in piedi una situazione.
    /// Vuoto vuol dire un regno SENZA regno avversario: le prove che non riguardano l'avversario.
    public let fronti: [IdentificatoreDati: ScenarioCampagna]

    /// I nomi interni delle unità del regno avversario (`ForzeDelRegno.nomiInterni`).
    public let nomiAvversari: [IdentificatoreDati]

    public init(valori: ValoriRegno, fronti: [IdentificatoreDati: ScenarioCampagna] = [:]) {
        self.valori = valori
        self.fronti = fronti
        self.nomiAvversari = ForzeDelRegno.nomiInterni(Self.nomiInterniDelRegnoAvversario)
    }

    /// Quanti nomi interni ha il regno avversario: molti più di quanti ne userà mai, perché a contenerne
    /// le forze sia il mantenimento, e non la lunghezza di una lista.
    static let nomiInterniDelRegnoAvversario = 400

    /// LE BASI DEI FRONTI DEL GIOCO (incarico 36): per ogni fronte dei valori, lo scenario che porta la
    /// sola mappa di quel fronte. Nessun gruppo, nessuna casella dichiarata: chi sta dove lo decide
    /// `PonteRegnoCampagna.scenario` con le forze dei due regni.
    public static func basiDeiFronti(di valori: ValoriRegno) -> [IdentificatoreDati: ScenarioCampagna] {
        var esito: [IdentificatoreDati: ScenarioCampagna] = [:]
        for fronte in valori.tuttiICampi { esito[fronte.identificatore] = Self.base(del: fronte) }
        return esito
    }

    /// La base di un fronte del gioco: la sua mappa, e nient'altro.
    public static func base(del fronte: FronteDelRegno) -> ScenarioCampagna {
        ScenarioCampagna(mappa: fronte.mappa, gruppiGiocatore: [])
    }

    /// Il regno del gioco: i valori, coi fronti che dichiarano (incarico 36).
    public static func delGioco(valori: ValoriRegno) -> MotoreRegno {
        MotoreRegno(valori: valori, fronti: basiDeiFronti(di: valori))
    }

    // MARK: - Nascita (05 §2.10)

    /// Perché un regno non può nascere.
    public enum ErroreDiNascita: Error, Equatable {
        case livelloIgnoto(IdentificatoreDati)
    }

    /// Lo stato con cui il regno comincia: funzione pura dei valori, senza alcuna estrazione del
    /// caso. La partita comincia nella primavera del primo anno, con la dotazione iniziale.
    ///
    /// IL MONDO E LA DIFFICOLTÀ (progetto d'insieme §4, §5.5; incarico 38): se i valori dichiarano il mondo il
    /// regno nasce senza territori oltre la patria; e nasce col livello di difficoltà indicato, o con quello
    /// di riferimento se chi lo fa nascere non ne indica uno.
    public func statoIniziale(difficolta: IdentificatoreDati? = nil) throws -> StatoRegno {
        // Un livello di difficoltà che i valori non dichiarano non fa nascere un regno.
        if let difficolta, valori.livello(difficolta) == nil { throw ErroreDiNascita.livelloIgnoto(difficolta) }
        var stato = StatoRegno(anno: 1, momento: .operativo, fase: valori.faseIniziale,
                               riserve: Riserve(valori.dotazioneIniziale),
                               forze: try ForzeDelRegno.iniziali(valori.forzeIniziali, nomi: valori.nomiDelleUnita),
                               territoriPresi: haIlMondo ? [] : nil,
                               difficolta: valori.livello(difficolta)?.identificatore ?? valori.difficoltaDiRiferimento)
        if haIlMondo { stato.edizione = StatoRegno.edizioneCorrente }
        // IL REGNO AVVERSARIO (01 §5.9.1.8; piano del regno, tappa 3; incarico 33): uno, con la stessa
        // dotazione del giocatore. LE SUE FORZE LE DICHIARANO I VALORI DEL REGNO (RDA-163; incarico 36):
        // ogni formazione col fronte che presidia, nell'ordine in cui il suo regno le conserva. Soltanto
        // quando i valori non le dichiarano — le prove che danno a un fronte una base con uno
        // schieramento avversario fisso — sono i gruppi avversari di quelle basi, com'era fino alla build 35.
        let dichiarate = valori.avversari.forzeIniziali.filter { fronti[$0.fronte] != nil }
        var iniziale: (forze: ForzeDelRegno, presidi: [IdentificatoreDati: IdentificatoreDati])?
        if !fronti.isEmpty, !dichiarate.isEmpty {
            iniziale = try PonteRegnoCampagna.avversarioIniziale(dichiarato: dichiarate,
                                                                 riserva: valori.avversari.riservaIniziale,
                                                                 nomi: nomiAvversari)
        } else {
            let ordinati = valori.fronti.compactMap { fronte in
                fronti[fronte.identificatore].map { (fronte: fronte.identificatore, scenario: $0) }
            }
            iniziale = try PonteRegnoCampagna.avversarioIniziale(sui: ordinati, nomi: nomiAvversari)
        }
        if let iniziale {
            let regno = StatoRegno(anno: 1, momento: .operativo, fase: valori.faseIniziale,
                                   riserve: Riserve(valori.dotazioneIniziale), forze: iniziale.forze)
            stato.regnoAvversario = RegnoAvversario(regno: regno, presidi: iniziale.presidi)
        }
        return stato
    }

    // MARK: - Formule (00 §13.3, 05 §7.4)

    /// Il COSTO di una voce per una data misura (01 §5.9.1.5): per ciascuna risorsa che la voce
    /// consuma, la misura di ciò su cui agisce, per la base, per il peso della voce su quella
    /// risorsa; troncato per difetto (00 §13.5) e mai sotto il minimo dichiarato (00 §13.6). Le
    /// risorse che la voce non consuma non compaiono: la voce dichiara soltanto ciò che costa
    /// davvero (02 §8.7).
    ///
    /// Le ACQUISIZIONI del regno (incarico 41) hanno una base propria, che non è quella degli atomi; e quelle già
    /// compiute, `acquisite`, abbassano il costo delle leve: la frazione si applica al costo pieno.
    public func costo(di voce: VoceDelRegno, misura: Int, acquisite: [IdentificatoreDati]? = nil) -> Riserve {
        var costo = Riserve()
        var basi = valori.baseLeva
        if case .acquisisci = voce.effetto { basi = valori.acquisizioni?.baseCosto ?? [:] }
        if case .costruisci = voce.effetto { basi = valori.opere?.baseCosto ?? [:] }
        for risorsa in Risorsa.allCases {
            let peso = voce.peso(su: risorsa)
            let base = basi[risorsa.rawValue] ?? 0
            guard peso > .zero, base > 0 else { continue }
            var pieno = peso.applicato(a: Int64(misura) * Int64(base))
            let quota = valori.quotaDelCosto(di: voce, su: risorsa, con: acquisite)
            if quota != .uno { pieno = quota.applicato(a: pieno) }
            costo[risorsa] = max(Int(pieno), valori.costoMinimo)
        }
        return costo
    }

    /// Il costo di una voce com'è adesso: con la misura che la voce porta con sé, oppure — per le
    /// voci che agiscono su qualcosa che esiste già (01 §4.13) — con quella del bersaglio. Nullo se
    /// la voce chiede un bersaglio e quello indicato non esiste.
    public func costo(di voce: VoceDelRegno, bersaglio: BersaglioMilitare?, stato: StatoRegno) -> Riserve? {
        if let misura = voce.effetto.misuraPropria { return costo(di: voce, misura: misura, acquisite: stato.acquisizioni) }
        guard let bersaglio, let misura = stato.forze.misura(di: bersaglio) else { return nil }
        return costo(di: voce, misura: misura)
    }

    /// IL COSTO DI UN ACQUISTO DI SCORTE adesso (03 §4.3.3; incarico 40): la formula di ogni voce, con la misura
    /// delle forze che il regno ha in armi. Nullo se i valori non dichiarano scorte.
    public func costoDelleScorte(_ stato: StatoRegno) -> Riserve? {
        guard let scorte = valori.scorte else { return nil }
        let misura = Int64(stato.forze.consistenzaInArmi.misura)
        var costo = Riserve()
        for risorsa in Risorsa.allCases {
            guard let peso = scorte.pesi[risorsa.rawValue], peso > .zero else { continue }
            let base = Int64(valori.baseLeva[risorsa.rawValue] ?? 0)
            costo[risorsa] = max(Int(peso.applicato(a: misura * base)), valori.costoMinimo)
        }
        return costo
    }

    /// I GIORNI DI VIVERI IN PIÙ che le scorte comprate nell'anno danno a chi lascia i propri rifornimenti; nullo se
    /// non se ne sono comprate. È ciò che il regno dà ai suoi fronti (progetto d'insieme §8.1).
    public func giorniDelleScorte(_ stato: StatoRegno) -> Int? { Self.giorniDelleScorte(stato, valori: valori) }
    /// I GIORNI DI VIVERI IN PIÙ con cui il regno manda i suoi sul fronte: le scorte dell'anno e ciò che le
    /// acquisizioni aggiungono (incarico 41). Nulli se nessuno dei due.
    public func giorniDiViveriInPiu(_ stato: StatoRegno) -> Int? { Self.giorniDiViveriInPiu(stato, valori: valori) }
    static func giorniDiViveriInPiu(_ stato: StatoRegno, valori: ValoriRegno) -> Int? {
        let giorni = (giorniDelleScorte(stato, valori: valori) ?? 0) + (valori.viveriInPiu(con: stato.acquisizioni) ?? 0)
        return giorni > 0 ? giorni : nil
    }
    static func giorniDelleScorte(_ stato: StatoRegno, valori: ValoriRegno) -> Int? {
        guard let scorte = valori.scorte, let comprate = stato.scorteComprate, comprate > 0 else { return nil }
        return comprate * scorte.giorniDiViveri
    }

    /// L'ENTRATA di un anno (01 §5.5.1.6; RDA-165): la rendita, che è il canale astratto che
    /// non si gestisce, più un premio per ogni battaglia vinta e un premio per la campagna vinta,
    /// entrambi coefficienti della rendita. Senza una campagna condotta, la sola rendita. Una
    /// sconfitta non toglie nulla: ha già tolto gli uomini.
    public func entrata(dopo esito: EsitoCampagna?) -> Riserve {
        entrata(dopo: esito, quota: .uno)
    }

    /// La stessa entrata, moltiplicata per una quota: è il punto in cui la DIFFICOLTÀ GENERALE agisce
    /// sulle risorse di un regno avversario (01 §14.1, A §5.4). Per il giocatore la quota è uno.
    public func entrata(dopo esito: EsitoCampagna?, quota: Scalato) -> Riserve {
        entrata(rendita: Riserve(valori.renditaAnnua), esiti: esito.map { [$0] } ?? [], quota: quota)
    }

    /// L'ENTRATA DI UN ANNO COL MONDO (01 §5.5.1.6, §5.5.1.6.1; progetto d'insieme §4.4; incarico 38): la
    /// rendita di ciò che il regno possiede — la patria e i territori —, più un premio per ogni battaglia
    /// vinta su ciascun fronte dell'anno, e il premio della campagna vinta dove i valori ne dichiarano ancora
    /// uno. I premi sono coefficienti della rendita della patria, uguale per le due parti: una battaglia vinta
    /// vale lo stesso a chiunque la vinca. Tutto, alla fine, per la quota della difficoltà.
    public func entrata(rendita: Riserve, esiti: [EsitoCampagna], quota: Scalato) -> Riserve {
        var entrata = Riserve()
        for risorsa in Risorsa.allCases {
            let base = Int64(valori.renditaAnnua[risorsa.rawValue] ?? 0)
            var totale = Int64(rendita[risorsa])
            for esito in esiti {
                totale += valori.premioBattagliaVinta.applicato(a: base * Int64(esito.battaglieVinte))
                if esito.vinta { totale += valori.premioCampagnaVinta.applicato(a: base) }
            }
            entrata[risorsa] = Int(quota.applicato(a: totale))
        }
        return entrata
    }

    // MARK: - Il mondo (progetto d'insieme §4; incarico 38)

    /// Vero se i valori dichiarano il mondo: territori che cambiano padrone, più fronti nell'anno.
    public var haIlMondo: Bool { valori.mondo != nil }

    /// I TERRITORI CHE IL GIOCATORE CONOSCE (incarico 42; RDA-253), nell'ordine in cui li ha incontrati: quelli dei regni che
    /// ha vinto, e quelli del regno con cui confina.
    public func mondo(_ stato: StatoRegno) -> [FronteDelRegno] { valori.fronti(dopo: stato.regniVinti ?? 0) }

    /// Il governo del regno con cui il giocatore confina: le sue quote, le sue forze iniziali, i suoi ufficiali.
    public func governo(_ stato: StatoRegno) -> ValoriAvversari { valori.avversari(del: stato.regnoAvversario?.identificatore) }

    /// L'UFFICIALE CHE COMANDA UN FRONTE avversario (progetto d'insieme §5.4): quello che il regno che lo tiene gli ha dato; su
    /// un territorio che non era suo — preso a un regno vinto, o al giocatore — quello della sua riserva, che l'ha preso.
    public static func ufficiale(del fronte: IdentificatoreDati, regno stato: StatoRegno, valori: ValoriRegno) -> IdentificatoreDati? {
        let governo = valori.avversari(del: stato.regnoAvversario?.identificatore)
        if let suo = governo.ufficiale(del: fronte) { return suo }
        if fronte == FronteDellaPatria.identificatore { return governo.ufficialeDellaRiserva }
        return (stato.regniVinti ?? 0) > 0 && valori.fronte(fronte) != nil ? governo.ufficialeDellaRiserva : nil
    }

    /// I territori che il regno avversario tiene: quelli dei valori che hanno una base e che il giocatore
    /// non possiede, nell'ordine dei valori. Vuoti se il regno avversario è vinto.
    public func territoriAvversari(_ stato: StatoRegno) -> [FronteDelRegno] {
        guard stato.regnoAvversario?.eVinto != true else { return [] }
        return mondo(stato).filter { fronti[$0.identificatore] != nil && !stato.possiede($0.identificatore) }
    }

    /// LA RENDITA DEL REGNO (progetto d'insieme §4.4): quella della patria più quella dei territori che possiede.
    public func rendita(di stato: StatoRegno) -> Riserve {
        (stato.territoriPresi ?? []).reduce(Riserve(valori.renditaAnnua)) { somma, territorio in
            somma + Riserve(valori.fronte(territorio)?.rendita ?? [:])
        }
    }

    /// LA RENDITA DEL REGNO AVVERSARIO: col mondo, la somma di quelle dei territori che tiene — perdendo
    /// territori mantiene meno uomini, con la regola del giocatore —; senza, quella dei valori, com'era.
    public func renditaAvversaria(_ stato: StatoRegno) -> Riserve {
        guard haIlMondo else { return Riserve(valori.renditaAnnua) }
        return territoriAvversari(stato).reduce(Riserve()) { $0 + Riserve($1.rendita ?? [:]) }
    }

    /// Vero se a quel territorio il regno può arrivare: è di confine, o il regno possiede uno dei territori
    /// da cui vi si entra (progetto d'insieme §4.2).
    public func raggiungibile(_ territorio: FronteDelRegno, stato: StatoRegno) -> Bool {
        territorio.daDove.isEmpty || territorio.daDove.contains(where: stato.possiede)
    }

    /// I territori contro cui il regno può aprire un fronte adesso, nell'ordine dei valori.
    public func territoriAttaccabili(_ stato: StatoRegno) -> [FronteDelRegno] {
        mondo(stato).filter { valida(.apriCampagna(fronte: $0.identificatore), stato: stato).eValido }
    }

    /// LA QUOTA DELL'ENTRATA che il regno avversario riceve, al livello di difficoltà del regno (01 §14.1.1).
    public func quotaAvversaria(_ stato: StatoRegno) -> Scalato {
        // Il regno che viene dopo il primo ha anche la sua (incarico 42): il livello vale per tutti, e su quella.
        let livello = valori.quotaEntrata(alLivello: stato.difficolta)
        return stato.regnoAvversario?.identificatore == nil ? livello : livello * governo(stato).quotaEntrata
    }

    /// I PREMI che l'esito di una campagna aggiunge alla rendita dell'anno: l'entrata con l'esito
    /// meno l'entrata senza. È ciò che la dichiarazione di conclusione dichiara (05 §9.3).
    public func premi(per esito: EsitoCampagna) -> Riserve {
        entrata(dopo: esito) - entrata(dopo: nil)
    }

    /// Il TETTO DEL RIPORTO (01 §5.5.1.4, 03 §4.4.1; RDA-165): di ciascuna risorsa può avanzare al
    /// massimo la quota, calcolata sull'entrata dell'anno e non su ciò che era già stato riportato
    /// — come il riporto di volume, che si calcola sul budget di base e non genera a sua volta
    /// riporto (RDA-14).
    ///
    /// Un'acquisizione può lasciarne di più, di una risorsa (incarico 42).
    public func tettoDelRiporto(entrata: Riserve, acquisite: [IdentificatoreDati]? = nil) -> Riserve {
        var tetto = Riserve()
        for risorsa in Risorsa.allCases {
            tetto[risorsa] = Int(valori.quotaDiRiporto(di: risorsa, con: acquisite).applicato(a: Int64(entrata[risorsa])))
        }
        return tetto
    }

    /// QUANDO un lavoro ordinato a una data stazione sarà pronto (01 §5.9.1.3, §5.9.1.4: il gioco
    /// dichiara quando, non quanto dura). L'inverno è esso stesso tempo: le quattro stazioni sono le
    /// sue quattro parti, e la primavera comincia dopo la quarta. Un lavoro ordinato alla stazione
    /// `s` e lungo `d` stazioni è compiuto alla stazione `s + d`, contata dall'inizio dell'inverno:
    /// se cade entro l'inizio della primavera è pronto in primavera; altrimenti nella prima
    /// stagione il cui inizio lo contiene, ogni stagione operativa valendo il numero di stazioni
    /// che i valori dichiarano; oltre l'autunno, con l'inverno successivo. Chi ordina tardi una
    /// cosa lunga la riceve a campagna aperta: nulla sparisce dalle schermate (01 §5.9.1.3).
    public func prontoIn(voce: VoceDelRegno, stazione: Int) -> Stagione {
        let compiuto = stazione + voce.durata
        var inizio = MomentoDellAnno.stazioniInvernali + 1
        for stagione in Stagione.operative {
            if compiuto <= inizio { return stagione }
            inizio += valori.stazioniPerStagione
        }
        return .inverno
    }

    /// Quando un lavoro ordinato adesso sarà pronto. Fuori dall'inverno si dichiara ciò che
    /// varrebbe alla prima stazione.
    public func prontoIn(voce: VoceDelRegno, stato: StatoRegno) -> Stagione {
        prontoIn(voce: voce, stazione: stato.momento.stazione ?? 1)
    }

    /// Gli elementi delle forze su cui una voce si può ancora ordinare in questo inverno (01 §4.13,
    /// §4.14): quelli che le forze ammettono per il suo effetto, meno quelli su cui un lavoro di
    /// questo inverno agisce già — un elemento in addestramento non si addestra due volte, un
    /// miglioramento mantenuto non si mantiene due volte.
    public func bersagli(di voce: VoceDelRegno, stato: StatoRegno) -> [BersaglioMilitare] {
        if case .costruisci(let opera) = voce.effetto {
            return costruibili(opera, da: .giocatore, stato: stato).map(BersaglioMilitare.territorio)
        }
        return         stato.forze.bersagli(di: voce.effetto).filter { bersaglio in
            !stato.lavori.contains { $0.bersaglio == bersaglio }
        }
    }

    /// I TERRITORI su cui una parte può ancora costruire quell'opera (01 §5.14.2; incarico 42), nell'ordine dei valori: i
    /// suoi, meno quelli che l'hanno già e quelli su cui vi si lavora in questo inverno. La patria non è una mappa, e non
    /// si fortifica.
    public func costruibili(_ opera: OperaPermanente, da parte: Parte, stato: StatoRegno) -> [IdentificatoreDati] {
        guard valori.opere != nil else { return [] }
        let suoi = parte == .avversario ? territoriAvversari(stato).map(\.identificatore)
            : mondo(stato).map(\.identificatore).filter(stato.possiede)
        let lavori = parte == .avversario ? stato.regnoAvversario?.regno.lavori ?? [] : stato.lavori
        return suoi.filter { territorio in
            !stato.ce(opera, su: territorio)
                && !lavori.contains { $0.effetto == .costruisci(opera: opera) && $0.bersaglio == .territorio(territorio) }
        }
    }

    // MARK: - Validazione (05 §3.1, §3.2)

    /// Nessuna mutazione: dice se il comando è ammissibile, con il costo che verrebbe pagato, oppure
    /// perché non lo è. Un solo percorso produce il controllo e l'annuncio (05 §3.2).
    public func valida(_ comando: ComandoRegno, stato: StatoRegno) -> EsitoValidazioneRegno {
        valida(comando, stato: stato, costruibili: { costruibili($0, da: .giocatore, stato: stato) })
    }

    /// La stessa validazione per le due parti: dove si può costruire lo sa il mondo e non il regno che ordina, sicché chi
    /// valida per il governo avversario lo dice.
    private func valida(_ comando: ComandoRegno, stato: StatoRegno,
                        costruibili: (OperaPermanente) -> [IdentificatoreDati]) -> EsitoValidazioneRegno {
        switch comando {
        case .apriCampagna(let fronte):
            return validaLApertura(di: fronte, giorno: nil, stato: stato)

        case .apriFronte(let territorio, let giorno):
            return validaLApertura(di: territorio, giorno: giorno, stato: stato)

        case .chiama(let unita, let fronte):
            // LA CHIAMATA DALLA PATRIA (progetto d'insieme §5.2; incarico 38): su un fronte aperto, di
            // un'unità che è in patria, con le giornate di viaggio dei valori.
            guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
            guard valori.giornateDiViaggio != nil else { return .nonValido(.chiamataNonPrevista) }
            guard stato.fronteAperto(su: fronte) != nil else { return .nonValido(.fronteNonAperto) }
            guard stato.forze.conosce(unita: unita) else { return .nonValido(.unitaIgnota) }
            guard stato.forze.siPuoChiamare(unita) else { return .nonValido(.unitaNonInPatria) }
            guard !troppoPochi(unita, stato) else { return .nonValido(.troppoPochiPerCombattere) }
            return .valido(costo: .vuote)

        case .scegliDifficolta(let livello):
            // D'inverno, come ogni decisione del regno: vale dall'entrata dell'inverno seguente, perché
            // quella di questo è già arrivata (progetto d'insieme §5.5).
            guard stato.momento.eInverno else { return .nonValido(.nonEInverno) }
            guard valori.livello(livello) != nil else { return .nonValido(.livelloIgnoto) }
            return .valido(costo: .vuote)

        case .compraScorte:
            // LE SCORTE E LE DERRATE (01 §5.5.1.4.1): fuori dall'inverno, con ciò che il riporto ha lasciato.
            guard let scorte = valori.scorte, let costo = costoDelleScorte(stato) else { return .nonValido(.scorteNonPreviste) }
            guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
            guard (stato.scorteComprate ?? 0) < scorte.massimoPerAnno else { return .nonValido(.scorteGiaComprate) }
            let mancanti = stato.riserve.mancanti(per: costo)
            guard mancanti.isEmpty else { return .nonValido(.risorseInsufficienti(mancanti)) }
            return .valido(costo: costo)

        case .attendiInverno:
            guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
            // L'inverno non arriva finché un fronte è aperto: ogni fronte ha il proprio calendario, e
            // ci arriva da sé (01 §5.6.9.1).
            guard stato.frontiAperti.isEmpty else { return .nonValido(.campagnaAperta) }
            return .valido(costo: .vuote)

        case .ordina(let identificatore, let bersaglio):
            guard stato.momento.eInverno else { return .nonValido(.nonEInverno) }
            guard let voce = valori.voce(identificatore) else { return .nonValido(.voceIgnota) }
            if case .costruisci(let opera) = voce.effetto {
                guard let bersaglio, valori.fronte(bersaglio.unita) != nil, bersaglio == .territorio(bersaglio.unita) else {
                    return .nonValido(.bersaglioMancante)
                }
                guard prontoIn(voce: voce, stato: stato) == .primavera else { return .nonValido(.invernoNonBasta) }
                guard costruibili(opera).contains(bersaglio.unita) else {
                    let giaLa = stato.ce(opera, su: bersaglio.unita) || stato.lavori.contains { $0.bersaglio == bersaglio }
                    return .nonValido(giaLa ? .operaGiaPresente : .bersaglioNonAmmesso)
                }
            } else if voce.effetto.richiedeBersaglio {
                // La voce agisce su un elemento che esiste: lo si indica, deve esistere, non deve
                // già ricevere un lavoro in questo inverno, e deve poter ricevere questo.
                guard let bersaglio, stato.forze.esiste(bersaglio) else { return .nonValido(.bersaglioMancante) }
                guard !stato.lavori.contains(where: { $0.bersaglio == bersaglio }) else {
                    return .nonValido(.giaOrdinato)
                }
                guard stato.forze.bersagli(di: voce.effetto).contains(bersaglio) else {
                    return .nonValido(.bersaglioNonAmmesso)
                }
            } else {
                guard bersaglio == nil else { return .nonValido(.bersaglioMancante) }
            }
            // Un'acquisizione si compra una volta (01 §2.6.2.1), e soltanto nella fase che la ammette.
            if case .acquisisci(let quale) = voce.effetto {
                guard let acquisizione = valori.acquisizione(quale), acquisizione.fase <= stato.fase else {
                    return .nonValido(.voceIgnota)
                }
                guard !stato.ha(quale), !stato.lavori.contains(where: { $0.effetto == voce.effetto }) else {
                    return .nonValido(.acquisizioneGiaPresa)
                }
            }
            // Una leva che viene da un'acquisizione non c'è finché non la si ha (01 §2.7.1; incarico 42).
            if let chiesta = valori.acquisizioneChiesta(da: voce.identificatore), !stato.ha(chiesta) { return .nonValido(.voceIgnota) }
            guard let costo = costo(di: voce, bersaglio: bersaglio, stato: stato) else {
                return .nonValido(.bersaglioMancante)
            }
            let mancanti = stato.riserve.mancanti(per: costo)
            guard mancanti.isEmpty else { return .nonValido(.risorseInsufficienti(mancanti)) }
            return .valido(costo: costo)

        case .destina(let unita, let alFronte):
            // Chi parte si sceglie prima di aprire la campagna dell'anno: d'inverno le forze sono
            // in patria, a campagna aperta sono sul fronte, e a campagna condotta la scelta non
            // avrebbe più oggetto fino alla primavera.
            guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
            // Col mondo chi è in patria si può sempre destinare: partirà col prossimo fronte, o resterà
            // (progetto d'insieme §4.3.1). Senza, l'anno ha una campagna sola, e a campagna aperta o
            // condotta la scelta non ha più oggetto.
            if !haIlMondo {
                switch stato.campagna {
                case .aperta: return .nonValido(.campagnaAperta)
                case .conclusa: return .nonValido(.campagnaGiaCondotta)
                case .nonAperta: break
                }
            }
            guard stato.forze.conosce(unita: unita) else { return .nonValido(.unitaIgnota) }
            guard stato.forze.fronte(di: unita) == nil else { return .nonValido(.unitaNonInPatria) }
            if alFronte, troppoPochi(unita, stato) { return .nonValido(.troppoPochiPerCombattere) }
            return .valido(costo: .vuote)

        case .prosegui:
            guard stato.momento.eInverno else { return .nonValido(.nonEInverno) }
            return .valido(costo: .vuote)
        }
    }

    /// Un gruppo che non forma uno sciame non si manda al fronte (incarico 42; RDA-256): la sua battaglia finiva al primo
    /// turno, perduta senza un colpo. Non in un regno nato prima, che lo ha già fatto e lo rigioca.
    private func troppoPochi(_ unita: IdentificatoreDati, _ stato: StatoRegno) -> Bool {
        guard stato.haIRegniInFila, let assetti = valori.assetti else { return false }
        return !stato.forze.haDiCheCombattere(unita, assetti: assetti)
    }

    /// LA VALIDAZIONE DELL'APERTURA DI UN FRONTE (01 §5.6.9; progetto d'insieme §4.3.1). Senza il mondo l'anno
    /// ha una campagna sola, com'era. Col mondo: il territorio non è già del regno, vi si arriva, non vi si
    /// è già combattuto nell'anno, i fronti aperti non sono già quanti il regno ne può tenere, e restano
    /// giornate; la giornata chiesta non è più arretrata di quella che il regno ha già raggiunto.
    func validaLApertura(di fronte: IdentificatoreDati, giorno: Int?, stato: StatoRegno) -> EsitoValidazioneRegno {
        guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
        guard haIlMondo else {
            switch stato.campagna {
            case .aperta: return .nonValido(.campagnaAperta)
            case .conclusa: return .nonValido(.campagnaGiaCondotta)
            case .nonAperta: break
            }
            guard valori.fronte(fronte) != nil else { return .nonValido(.fronteIgnoto) }
            guard giorno.map({ $0 == stato.giornoDellaProssimaApertura }) ?? true else { return .nonValido(.giornoArretrato) }
            guard stato.forze.possonoCondurreCampagna(alGiorno: stato.giornoDellaProssimaApertura,
                                                      giornatePerStagione: valori.giornatePerStagione)
            else { return .nonValido(.nessunaForza) }
            // Il regno avversario deve avere in armi qualcosa su quel fronte (incarico 33): una
            // campagna contro nessuno si vincerebbe senza combattere, col suo premio.
            if let avversario = stato.regnoAvversario {
                guard avversario.forze(sul: fronte).consistenzaInPrimavera.unita > 0 else {
                    return .nonValido(.fronteSenzaAvversario)
                }
            }
            return .valido(costo: .vuote)
        }
        guard let territorio = mondo(stato).first(where: { $0.identificatore == fronte }) else { return .nonValido(.fronteIgnoto) }
        guard !stato.possiede(fronte), stato.regnoAvversario?.eVinto != true else { return .nonValido(.territorioProprio) }
        if let gia = stato.frontiDellAnno.first(where: { $0.territorio == fronte }) {
            return .nonValido(gia.eAperto ? .campagnaAperta : .fronteGiaCombattuto)
        }
        guard raggiungibile(territorio, stato: stato) else { return .nonValido(.territorioNonRaggiungibile) }
        guard stato.frontiAperti.count < (valori.mondo?.frontiApertiMassimi ?? 1) else {
            return .nonValido(.troppiFrontiAperti)
        }
        let minimo = stato.giornoDellaProssimaApertura
        guard (giorno ?? minimo) >= minimo else { return .nonValido(.giornoArretrato) }
        guard (giorno ?? minimo) <= valori.giornateOperative else { return .nonValido(.nonRestanoGiornate) }
        // Chi c'è alla giornata con cui il fronte si apre: le reclute pronte comprese (incarico 39, RDA-224).
        guard stato.forze.possonoCondurreCampagna(alGiorno: giorno ?? minimo,
                                                  giornatePerStagione: valori.giornatePerStagione)
        else { return .nonValido(.nessunaForza) }
        return .valido(costo: .vuote)
    }

    /// Vero se aprire adesso un fronte su quel territorio lo prenderebbe SENZA CAMPAGNA: il mondo c'è, e il
    /// regno avversario non ha nulla in armi a difenderlo (progetto d'insieme §4.4.1; chiude S35i).
    public func senzaDifesa(_ fronte: IdentificatoreDati, stato: StatoRegno) -> Bool {
        guard haIlMondo, let avversario = stato.regnoAvversario else { return false }
        return avversario.forze(sul: fronte).consistenzaInPrimavera.unita == 0
    }

    // MARK: - Applicazione (05 §3.1)

    /// Applica un comando VALIDO: la validazione è rieseguita, e un comando non valido è un errore
    /// di programmazione, non un caso d'uso (05 §3.1).
    public func applica(_ comando: ComandoRegno, stato: StatoRegno) -> (StatoRegno, [EventoRegno]) {
        applica(comando, stato: stato, esito: valida(comando, stato: stato))
    }

    private func applica(_ comando: ComandoRegno, stato: StatoRegno, esito: EsitoValidazioneRegno) -> (StatoRegno, [EventoRegno]) {
        precondition(esito.eValido, "comando.del.regno.non.valido")
        var nuovo = stato
        var eventi: [EventoRegno] = []
        switch comando {
        case .apriCampagna(let fronte):
            eventi.append(contentsOf: apri(fronte, alGiorno: stato.giornoDellaProssimaApertura, in: &nuovo))

        case .apriFronte(let territorio, let giorno):
            eventi.append(contentsOf: apri(territorio, alGiorno: giorno, in: &nuovo))

        case .chiama(let unita, let fronte):
            nuovo.forze = stato.forze.chiamando(unita, sul: fronte)
            eventi.append(.unitaChiamata(unita: unita, fronte: fronte,
                                         giornateDiViaggio: valori.giornateDiChiSiChiama(su: fronte, con: stato.acquisizioni) ?? 0))

        case .scegliDifficolta(let livello):
            nuovo.difficolta = livello
            eventi.append(.difficoltaScelta(livello: livello))

        case .compraScorte:
            guard case .valido(let costo) = esito else { break }
            nuovo.riserve = stato.riserve - costo
            nuovo.scorteComprate = (stato.scorteComprate ?? 0) + 1
            eventi.append(.scorteComprate(costo: costo, giorni: giorniDelleScorte(nuovo) ?? 0))

        case .attendiInverno:
            // Le scorte dell'anno valgono fino all'inverno (01 §5.6.5.2): non si custodiscono.
            nuovo.scorteComprate = nil
            // I TERRITORI CAMBIANO PADRONE PRIMA CHE L'ENTRATA SI CALCOLI (progetto d'insieme §4.4.1): il
            // territorio vinto rende dall'inverno che segue, e quello perduto non rende più.
            let cambio = cambiaITerritori(&nuovo)
            eventi.append(contentsOf: cambio.eventi)
            let confine = confinaColProssimo(&nuovo)
            let compiuta = compiLaPartita(prima: stato, dopo: nuovo)
            let lontano = siSaDelLontano(&nuovo)
            eventi.append(contentsOf: apriLInverno(&nuovo, rendita: rendita(di: nuovo),
                                                   fatti: cambio.fatti + compiuta.fatti + confine.fatti + lontano.fatti,
                                                   accorpando: nuovo.riunisceIPochi))
            // Chi confina si dice dopo l'annuncio dell'inverno, che ha in testa la vittoria, e prima delle notizie.
            eventi.append(contentsOf: confine.eventi + lontano.eventi + compiuta.eventi)
            // L'INVERNO VALE ANCHE PER L'AVVERSARIO (01 §14.7): l'entrata — con la quota della
            // difficoltà — e il mantenimento, con le regole del giocatore. Poi arrivano le notizie
            // della prima schermata: il fondo che arriva a chiunque (01 §5.9.1.7).
            if var avversario = nuovo.regnoAvversario, !avversario.eVinto {
                _ = apriLInverno(&avversario.regno, quota: quotaAvversaria(nuovo), rendita: renditaAvversaria(nuovo),
                                 accorpando: nuovo.riunisceIPochi)
                avversario.regno.registro = []
                avversario.regno.prossimoNumeroVoce = 0
                // Ciò che il mantenimento ha sciolto non presidia più nulla.
                Self.riallinea(&avversario)
                nuovo.regnoAvversario = avversario
            }
            eventi.append(contentsOf: arrivanoLeNotizie(1, in: &nuovo))

        case .ordina(let identificatore, let bersaglio):
            guard let voce = valori.voce(identificatore), case .valido(let costo) = esito,
                  let stazione = stato.momento.stazione else { break }
            let pronto = prontoIn(voce: voce, stazione: stazione)
            nuovo.riserve = stato.riserve - costo
            nuovo.lavori.append(LavoroOrdinato(voce: identificatore, costo: costo, stazione: stazione,
                                               effetto: voce.effetto, pronto: pronto, bersaglio: bersaglio))
            eventi.append(.lavoroOrdinato(voce: identificatore, costo: costo, pronto: pronto,
                                          bersaglio: bersaglio))

        case .destina(let unita, let alFronte):
            nuovo.forze = stato.forze.destinando(unita, alFronte: alFronte)
            eventi.append(.unitaDestinata(unita: unita, alFronte: alFronte))

        case .prosegui:
            guard let stazione = stato.momento.stazione else { break }
            if stazione < MomentoDellAnno.stazioniInvernali {
                nuovo.momento = .inverno(stazione: stazione + 1)
                nuovo.regnoAvversario?.regno.momento = .inverno(stazione: stazione + 1)
                eventi.append(.stazioneAperta(stazione: stazione + 1))
                eventi.append(contentsOf: arrivanoLeNotizie(stazione + 1, in: &nuovo))
            } else {
                // Le notizie più nitide seguono la quarta schermata (01 §5.9.1.1): dicono ciò che il
                // regno avversario ha alla fine dell'inverno, prima che la primavera lo metta in campo.
                let notizie = arrivanoLeNotizie(Notizia.arrivoDiPrimavera, in: &nuovo, annotando: false)
                var dellAvversario: [IdentificatoreDati] = []
                var opereAvversarie: [OperaCostruita] = []
                let opereProprie = Self.opereOrdinate(nuovo.lavori)
                if var avversario = nuovo.regnoAvversario, !avversario.eVinto {
                    // Le capacità nuove dell'avversario (incarico 41): si vedono, e si dicono con la primavera.
                    let aveva = Set(avversario.regno.acquisizioni ?? [])
                    opereAvversarie = Self.opereOrdinate(avversario.regno.lavori)
                    _ = apriLaPrimavera(&avversario.regno, nomi: nomiAvversari)
                    dellAvversario = (avversario.regno.acquisizioni ?? []).filter { !aveva.contains($0) }
                    if nuovo.haIRegniInFila, let fase = valori.faseCheSiApre(da: avversario.regno.fase, con: avversario.regno.acquisizioni) {
                        avversario.regno.fase = fase
                    }
                    avversario.regno.registro = []
                    avversario.regno.prossimoNumeroVoce = 0
                    avversario.conoscenza = [:]
                    avversario.riservaSulFronte = nil
                    avversario.riservaPartita = nil
                    assegnaAiFronti(&avversario, territori: territoriAvversari(nuovo).map(\.identificatore))
                    nuovo.regnoAvversario = avversario
                }
                eventi.append(contentsOf: apriLaPrimavera(&nuovo))
                // IL PASSAGGIO DI FASE (01 §2.6.3; incarico 42; RDA-257): con le acquisizioni dell'inverno il regno può avere
                // superato il limite della sua fase. Non in un regno nato con le regole di prima: lo rigiocherebbe diverso.
                if nuovo.haIRegniInFila, let fase = valori.faseCheSiApre(da: nuovo.fase, con: nuovo.acquisizioni) {
                    nuovo.fase = fase
                    annota(.faseCominciata(fase: fase), in: &nuovo)
                    eventi.append(.faseCominciata(fase: fase))
                }
                // LA SPECIALIZZAZIONE DEL REGNO LONTANO si fissa qui, in silenzio (01 §14.6.2; incarico 43): il giocatore ne
                // sentirà le voci più avanti.
                if nuovo.haIlRegnoLontano, nuovo.specializzazione == nil, let lontano = valori.regnoLontano?.specializzazione,
                   (nuovo.acquisizioni ?? []).count >= lontano.dopoAcquisizioni {
                    nuovo.specializzazione = valori.ambitoPiuDebole(con: nuovo.acquisizioni)
                }
                // Nel registro vengono dopo la primavera, di cui sono le notizie.
                for notizia in nuovo.notizie where !notizie.isEmpty { annota(.notiziaArrivata(notizia), in: &nuovo) }
                eventi.append(contentsOf: notizie)
                for quale in dellAvversario {
                    annota(.acquisizioneCompiuta(acquisizione: quale, dellAvversario: true), in: &nuovo)
                    eventi.append(.acquisizioneCompiuta(acquisizione: quale, dellAvversario: true))
                }
                // LE OPERE ordinate nell'inverno sono compiute (01 §5.14.2; incarico 42): le proprie, e quelle dell'avversario.
                for (opere, dellAvversario) in [(opereProprie, false), (opereAvversarie, true)] {
                    eventi.append(contentsOf: compi(opere, dellAvversario: dellAvversario, in: &nuovo))
                }
                // IL CONTRATTACCO (progetto d'insieme §5.2; incarico 38): all'aprirsi della primavera il governo
                // che ha perduto dei territori può aprire un fronte contro uno di essi. Il giocatore lo sa
                // adesso, prima di decidere chi parte e per dove.
                if let territorio = contrattacco(nuovo) {
                    eventi.append(contentsOf: apriIlContrattacco(su: territorio, in: &nuovo))
                }
            }
        }
        return (nuovo, eventi)
    }

    /// L'INVERNO (01 §5.9). Tre cose, in quest'ordine.
    ///
    /// Il BILANCIO nasce qui (RDA-165): l'entrata dell'anno si aggiunge a ciò che era stato
    /// riportato, e resta la base su cui in primavera si calcolerà il riporto.
    ///
    /// Chi era ancora in arrivo raggiunge le altre forze in patria.
    ///
    /// Il MANTENIMENTO (01 §4.14.1.1; decisione del titolare del 2026-11-23): il gioco preleva da
    /// sé, dal denaro, la quota annua di ciò che il regno tiene in armi, e lo dichiara nella prima
    /// schermata. Se il denaro non basta lo dichiara e scioglie per primo ciò che è stato reclutato
    /// per ultimo, finché la quota non rientra in ciò che c'è.
    private func apriLInverno(_ stato: inout StatoRegno, quota: Scalato = .uno, rendita: Riserve? = nil,
                              fatti: [FattoDiPatria] = [], accorpando: Bool = false) -> [EventoRegno] {
        let entrata = entrata(rendita: rendita ?? Riserve(valori.renditaAnnua), esiti: stato.esitiDellAnno, quota: quota)
        stato.riserve = stato.riserve + entrata
        stato.entrataDellAnno = entrata
        stato.momento = .inverno(stazione: 1)
        annota(.invernoCominciato, in: &stato)
        // I territori che hanno cambiato padrone con questo inverno (progetto d'insieme §4.4): prima del
        // mantenimento, perché è con la loro rendita che lo si paga.
        for fatto in fatti { annota(fatto, in: &stato) }

        var riunite = (forze: stato.forze.conGliArriviGiunti(), accorpati: [RientroNelleForze]())
        if accorpando, let assetti = valori.assetti { riunite = riunite.forze.accorpandoIPochi(assetti: assetti) }
        for accorpato in riunite.accorpati { annota(.unitaAccorpata(accorpato), in: &stato) }
        let mantenute = riunite.forze
            .mantenute(con: stato.riserve[.denaro], valori: valori.mantenimento(con: stato.acquisizioni), dallaPiuNumerosa: accorpando)
        stato.forze = mantenute.forze
        var prelievo = Riserve()
        prelievo[.denaro] = mantenute.quota
        stato.riserve = stato.riserve - prelievo
        stato.mantenimento = prelievo
        stato.sciolti = mantenute.sciolti
        if !prelievo.sonoVuote { annota(.mantenimentoPrelevato(quota: prelievo), in: &stato) }
        for sciolto in mantenute.sciolti { annota(.elementoSciolto(sciolto), in: &stato) }
        return [.invernoCominciato(anno: stato.anno, entrata: entrata, mantenimento: prelievo, sciolti: mantenute.sciolti)]
            + (riunite.accorpati.isEmpty ? [] : [.unitaAccorpate(riunite.accorpati)])
    }

    /// LA PRIMAVERA (01 §5.9.1.1: dopo la quarta schermata comincia la primavera, senza alcun
    /// riepilogo conclusivo). Tre cose, in quest'ordine: il riporto toglie ciò che eccede la quota
    /// (01 §5.5.1.4); i lavori dell'inverno producono il proprio effetto sulle forze (01 §4.12–4.14)
    /// — le reclute vi entrano, ciascuna nella stagione in cui è pronta, ciò che si è migliorato lo
    /// è, e il miglioramento che nessuno ha mantenuto si perde —; l'anno avanza e la campagna
    /// dell'anno nuovo è da aprire.
    private func apriLaPrimavera(_ stato: inout StatoRegno, nomi: [IdentificatoreDati]? = nil) -> [EventoRegno] {
        let tetto = tettoDelRiporto(entrata: stato.entrataDellAnno, acquisite: stato.acquisizioni)
        var perduto = Riserve()
        for risorsa in Risorsa.allCases where stato.riserve[risorsa] > tetto[risorsa] {
            perduto[risorsa] = stato.riserve[risorsa] - tetto[risorsa]
            stato.riserve[risorsa] = tetto[risorsa]
        }

        var reclute: [(effetto: EffettoMilitare, pronto: Stagione)] = []
        var migliorie: [(bersaglio: BersaglioMilitare, miglioramento: IdentificatoreDati)] = []
        var mantenuti = Set<BersaglioMilitare>()
        var acquisite: [IdentificatoreDati] = []
        for lavoro in stato.lavori {
            switch lavoro.effetto.specie {
            case .recluta:
                reclute.append((lavoro.effetto, lavoro.pronto))
            case .migliora(let miglioramento):
                guard let bersaglio = lavoro.bersaglio else { continue }
                migliorie.append((bersaglio, miglioramento))
            case .mantiene:
                if let bersaglio = lavoro.bersaglio { mantenuti.insert(bersaglio) }
            case .acquisisce(let quale):
                if !stato.ha(quale) { acquisite.append(quale) }
            case .costruisce:
                break // le opere sono del mondo e non di un regno: le compie la primavera (`compi`)
            }
        }
        // Il tetto vale per il regno del giocatore, che prende i nomi dalla lista chiusa: l'avversario ha i
        // propri nomi interni, e sul fronte riceve quelli che la lista gli lascia.
        let primavera = stato.forze.dopoLaPrimavera(reclute: reclute, miglioramenti: migliorie,
                                                    mantenuti: mantenuti, anno: stato.anno,
                                                    nomi: nomi ?? valori.nomiDelleUnita,
                                                    tetto: nomi == nil ? valori.tettoDelleUnita : nil)
        stato.forze = primavera.forze
        if !acquisite.isEmpty { stato.acquisizioni = (stato.acquisizioni ?? []) + acquisite }
        stato.lavori = []
        stato.entrataDellAnno = .vuote
        stato.mantenimento = .vuote
        stato.sciolti = []
        stato.anno += 1
        stato.momento = .operativo
        stato.campagna = .nonAperta
        // Nel registro entrano i fatti che il giocatore non ha deciso (01 §5.17.1): il cambio di
        // stagione, col riporto; l'ingresso delle reclute; il completamento dei lavori; la perdita
        // di ciò che non è stato mantenuto.
        annota(.primaveraCominciata(eccedenzaPerduta: !perduto.sonoVuote), in: &stato)
        for ingresso in primavera.ingressi { annota(.recluteEntrate(ingresso), in: &stato) }
        for migliorato in primavera.migliorati { annota(.miglioramentoDato(migliorato), in: &stato) }
        for perdita in primavera.perduti { annota(.miglioramentoPerduto(perdita), in: &stato) }
        for quale in acquisite { annota(.acquisizioneCompiuta(acquisizione: quale, dellAvversario: false), in: &stato) }
        return [.primaveraCominciata(anno: stato.anno, perduto: perduto, ingressi: primavera.ingressi,
                                     migliorati: primavera.migliorati, miglioramentiPerduti: primavera.perduti)]
            + acquisite.map { .acquisizioneCompiuta(acquisizione: $0, dellAvversario: false) }
    }

    private static func opereOrdinate(_ lavori: [LavoroOrdinato]) -> [OperaCostruita] {
        lavori.compactMap { lavoro in
            guard case .costruisci(let opera) = lavoro.effetto, let bersaglio = lavoro.bersaglio else { return nil }
            return OperaCostruita(opera: opera, territorio: bersaglio.unita)
        }
    }

    /// Le opere compiute entrano nel mondo, e il fatto nel registro della patria: un'opera in patria compiuta è un fatto
    /// che il giocatore non ha deciso adesso (01 §5.17.1), e quella dell'avversario la si viene a sapere.
    private func compi(_ opere: [OperaCostruita], dellAvversario: Bool, in stato: inout StatoRegno) -> [EventoRegno] {
        opere.filter { !stato.ce($0.opera, su: $0.territorio) }.map { costruita in
            stato.opere = (stato.opere ?? []) + [costruita]
            annota(.operaCompiuta(opera: costruita.opera, territorio: costruita.territorio, dellAvversario: dellAvversario), in: &stato)
            return .operaCompiuta(opera: costruita.opera, territorio: costruita.territorio, dellAvversario: dellAvversario)
        }
    }

    // MARK: - L'esito della campagna (RDA-162)

    /// Vero se l'esito è quello di un fronte che il regno ha aperto: stesso territorio, stesso anno.
    public func accetta(_ esito: EsitoCampagna, stato: StatoRegno) -> Bool {
        stato.fronteAperto(su: esito.fronte) != nil && esito.anno == stato.anno
    }

    /// APRE UN FRONTE su quel territorio, a quella giornata (progetto d'insieme §4.3.1; incarico 38). Chi
    /// partiva è da ora su quel fronte. La riserva avversaria, se è in patria, vi accorre (§5.2): la
    /// campagna la riceve come arrivo, dallo scenario con cui nasce. Se il territorio non ha nulla in armi
    /// a difenderlo il fronte non diventa una campagna: il territorio è preso, e nessuno parte (§4.4.1).
    private func apri(_ territorio: IdentificatoreDati, alGiorno giorno: Int, in stato: inout StatoRegno) -> [EventoRegno] {
        if senzaDifesa(territorio, stato: stato) {
            // Chi vi stava senza armi — la ricognizione, i non armati — torna alla riserva del suo regno.
            var tornano = ForzeDelRegno.vuote
            if var avversario = stato.regnoAvversario {
                tornano = avversario.forze(sul: territorio)
                for nome in avversario.unita(sul: territorio) {
                    avversario.presidi[nome] = nil
                    avversario.regno.forze = avversario.regno.forze.destinando(nome, alFronte: false)
                }
                stato.regnoAvversario = avversario
            }
            let esito = EsitoCampagna(fronte: territorio, anno: stato.anno, modo: .presa, vincitore: .giocatore,
                                      giornate: giorno, battaglieVinte: 0, battagliePerse: 0, superstiti: .vuote,
                                      superstitiAvversari: tornano,
                                      conoscenza: ConoscenzaDelFronte(penetrazione: 100, conquista: true),
                                      senzaDifesa: true)
            stato.frontiDellAnno.append(FronteDellAnno(territorio: territorio, attaccante: .giocatore,
                                                       giornoDiApertura: giorno, esito: esito))
            stato.regnoAvversario?.regno.frontiDellAnno.append(
                FronteDellAnno(territorio: territorio, attaccante: .giocatore, giornoDiApertura: giorno,
                               esito: esito.perLAvversario))
            stato.regnoAvversario?.conoscenza[territorio] = esito.conoscenza ?? .nessuna
            annota(.territorioSenzaDifesa(territorio: territorio), in: &stato)
            return [.campagnaConclusa(esito: esito)]
        }
        stato.forze = stato.forze.partendo(per: territorio)
        let fronte = FronteDellAnno(territorio: territorio, attaccante: .giocatore, giornoDiApertura: giorno)
        stato.frontiDellAnno.append(fronte)
        if var avversario = stato.regnoAvversario {
            avversario.regno.frontiDellAnno.append(fronte)
            mandaLaRiserva(su: territorio, &avversario)
            stato.regnoAvversario = avversario
        }
        return [.campagnaAperta(fronte: territorio)]
    }

    /// La riserva avversaria che può accorrere va su quel fronte, e vi resta finché è aperto (progetto d'insieme
    /// §5.2). Vero se è partita. Senza il mondo non si annota nulla: l'anno ha un fronte solo, e la riserva vi
    /// accorre sempre, com'era.
    @discardableResult
    private func mandaLaRiserva(su territorio: IdentificatoreDati, _ avversario: inout RegnoAvversario) -> Bool {
        guard haIlMondo, valori.avversari(del: avversario.identificatore).quotaRiserva != nil else { return false }
        let pronta = avversario.riservaChePuoAccorrere.nomiDelleUnita
        guard !pronta.isEmpty else { return false }
        avversario.riservaSulFronte = territorio
        avversario.riservaPartita = pronta
        return true
    }

    /// Piega sul regno l'esito di un fronte concluso (01 §2.6). È puro — funzione dei soli esito
    /// e stato — sicché rigiocare il giornale del regno, dove l'esito è iscritto come riga a sé,
    /// riproduce il regno senza rileggere i file della campagna. Di ciò che era partito resta ciò
    /// che rientra: i caduti non tornano (01 §4.12: il reintegro avviene soltanto in patria). Ciò
    /// che il giocatore aveva tenuto in patria, o che è su un altro fronte, resta com'era.
    public func applicaEsito(_ esito: EsitoCampagna, in stato: inout StatoRegno) -> [EventoRegno] {
        precondition(accetta(esito, stato: stato), "esito.di.una.campagna.non.aperta")
        var eventi: [EventoRegno] = [.campagnaConclusa(esito: esito)]
        let indice = stato.frontiDellAnno.firstIndex { $0.territorio == esito.fronte && $0.eAperto }!
        let fronte = stato.frontiDellAnno[indice]
        stato.frontiDellAnno[indice].esito = esito
        stato.forze = stato.forze.dopoLaCampagna(rientrano: esito.superstiti, dal: esito.fronte)
        // Il regno AVVERSARIO riceve lo stesso esito, visto dalla sua parte (incarico 33): al posto del
        // presidio che era su quel fronte ha ciò che il fronte gli restituisce, e l'inverno gli darà
        // l'entrata che quell'esito comporta, con la regola del giocatore. Ciò che la campagna ha fatto
        // sapere di lui su quel fronte vale per le notizie dell'inverno che segue (01 §5.9.1.7).
        if var avversario = stato.regnoAvversario, let tornano = esito.superstitiAvversari {
            if fronte.attaccante == .avversario {
                // IL CONTRATTACCO (progetto d'insieme §5.2; incarico 38): chi attaccava era la riserva. Se ha
                // vinto, ciò che ne resta è il presidio del territorio ripreso; altrimenti torna riserva.
                let partite = Set(avversario.riservaPartita ?? [])
                let dopo = avversario.regno.forze.dopoLaCampagnaAvversaria(
                    partite: partite, rientrano: esito.riservaAvversaria ?? .vuote, nomi: nomiAvversari)
                avversario.regno.forze = dopo.forze
                // Chi ha preso la patria torna riserva anche lui: non è un territorio, e non si presidia (RDA-261).
                if esito.decide(per: .avversario), esito.fronte != FronteDellaPatria.identificatore {
                    // Dalla quarta edizione (incarico 44; RDA-273) vi resta la formazione minore, la stessa che in campagna
                    // teneva il campo; il resto torna riserva, e chi non difende un territorio se lo ritrova davanti.
                    var restano = dopo.rientrate
                    if stato.riunisceIPochi, restano.count > 1 {
                        let forze = avversario.regno.forze
                        restano = [restano.min { (forze.misuraInArmi(di: $0), $0) < (forze.misuraInArmi(di: $1), $1) }!]
                    }
                    for nome in restano {
                        avversario.presidi[nome] = esito.fronte
                        avversario.regno.forze = avversario.regno.forze.destinando(nome, alFronte: true)
                    }
                }
            } else {
                // Chi era partito per quel fronte: il presidio di primavera; e, nelle campagne della seconda
                // edizione (incarico 37), anche le sue reclute d'estate e d'autunno, che ora raggiungono il fronte
                // nell'anno come quelle del giocatore.
                let delPresidio = avversario.forze(sul: esito.fronte)
                let partite = Set(esito.riservaAvversaria == nil ? delPresidio.sulFronteInPrimavera.map(\.nome)
                                                                 : delPresidio.nomiDiChiParteConLaCampagna)
                var dopo = avversario.regno.forze.dopoLaCampagnaAvversaria(partite: partite, rientrano: tornano,
                                                                          nomi: nomiAvversari)
                // LA RISERVA CHIAMATA torna alla riserva (progetto d'insieme §5.2): ciò che ne resta prende il
                // posto di ciò che era partito, e non presidia alcun fronte. Col mondo era partita la riserva
                // che il governo vi aveva mandato; senza, quella che poteva accorrere, com'era.
                if let resta = esito.riservaAvversaria {
                    let chiamata = haIlMondo ? Set(avversario.riservaSulFronte == esito.fronte ? avversario.riservaPartita ?? [] : [])
                                             : Set(avversario.riserva.nomiDiChiSiPuoChiamare)
                    let conLaRiserva = dopo.forze.dopoLaCampagnaAvversaria(partite: chiamata, rientrano: resta,
                                                                           nomi: nomiAvversari)
                    dopo = (conLaRiserva.forze, dopo.rientrate)
                }
                avversario.regno.forze = dopo.forze
                for nome in partite { avversario.presidi[nome] = nil }
                for nome in dopo.rientrate { avversario.presidi[nome] = esito.fronte }
                // IL TERRITORIO PERDUTO (progetto d'insieme §5.2; incarico 38): se il giocatore ha deciso il
                // fronte, ciò che resta del presidio non ha più un territorio da presidiare, e torna riserva.
                // Tutto il presidio: chi rientra dal fronte e chi non era partito — gli uomini tenuti in patria
                // perché non formavano più uno sciame, le reclute che maturano con l'inverno.
                if haIlMondo, esito.decide(per: .giocatore) {
                    for nome in avversario.unita(sul: esito.fronte) {
                        avversario.presidi[nome] = nil
                        avversario.regno.forze = avversario.regno.forze.destinando(nome, alFronte: false)
                    }
                }
            }
            if let suo = avversario.regno.frontiDellAnno.firstIndex(where: { $0.territorio == esito.fronte && $0.eAperto }) {
                avversario.regno.frontiDellAnno[suo].esito = esito.perLAvversario
            } else if !haIlMondo {
                avversario.regno.campagna = .conclusa(esito.perLAvversario)
            }
            avversario.conoscenza[esito.fronte] = esito.conoscenza ?? .nessuna
            // LA RISERVA È DI NUOVO IN PATRIA: se un altro fronte è aperto contro il regno, il governo ve la
            // chiama (progetto d'insieme §5.2) — al primo che si è aperto.
            if avversario.riservaSulFronte == esito.fronte {
                avversario.riservaSulFronte = nil
                avversario.riservaPartita = nil
                if let altro = stato.frontiAperti.first(where: { $0.attaccante == .giocatore }),
                   mandaLaRiserva(su: altro.territorio, &avversario) {
                    eventi.append(.riservaAvversariaChiamata(territorio: altro.territorio))
                }
            }
            stato.regnoAvversario = avversario
        }
        annota(.campagnaConclusa(fronte: esito.fronte, modo: esito.modo, vincitore: esito.vincitore),
               in: &stato)
        // Gli uomini dei gruppi che avevano lasciato il fronte perché non formavano più uno sciame sono
        // rientrati coi superstiti (01 §4.10.2; incarico 34): sono già nelle forze, e il registro dice dove.
        for rientro in esito.rientratiInPatria ?? [] { annota(.superstitiRientrati(rientro), in: &stato) }
        return eventi
    }

    // MARK: - Lo scarto fra i calendari dei fronti (01 §5.6.9.1; progetto d'insieme §4.3.1; incarico 38)

    /// I LIMITI DEL CALENDARIO dei fronti aperti: per ciascuno, la giornata alla quale è BLOCCATO, cioè quella
    /// del più arretrato degli ALTRI fronti aperti più lo scarto massimo. `giornate` sono le giornate in corso
    /// dei fronti aperti, per territorio: le conosce chi tiene i fronti, non il regno (RDA-162). Nessun limite
    /// per il fronte che è solo, e nessuno senza il mondo. Il più arretrato non è mai bloccato: c'è sempre un
    /// fronte su cui si può agire.
    public func limitiDeiFronti(giornate: [IdentificatoreDati: Int]) -> [IdentificatoreDati: Int] {
        guard let scarto = valori.mondo?.scartoMassimoFraIFronti, giornate.count > 1 else { return [:] }
        var limiti: [IdentificatoreDati: Int] = [:]
        for fronte in giornate.keys {
            if let arretrato = giornate.filter({ $0.key != fronte }).values.min() { limiti[fronte] = arretrato + scarto }
        }
        return limiti
    }

    /// LA GIORNATA CON CUI SI APRE UN FRONTE NUOVO, per chi conosce le giornate in corso dei fronti aperti: la
    /// più avanzata fra quelle e quella che il regno già sa (progetto d'insieme §4.3.1).
    public func giornoDiApertura(_ stato: StatoRegno, giornate: [IdentificatoreDati: Int]) -> Int {
        max(stato.giornoDellaProssimaApertura, giornate.values.max() ?? 1)
    }

    /// Il fronte che è rimasto più INDIETRO fra quelli aperti, per le giornate date, e non è quello indicato:
    /// è ciò che un fronte bloccato dichiara (01 §5.6.9.3). A parità, il primo nell'ordine in cui si sono aperti.
    public func fronteRimastoIndietro(rispetto fronte: IdentificatoreDati, stato: StatoRegno,
                                      giornate: [IdentificatoreDati: Int]) -> IdentificatoreDati? {
        var arretrato: (territorio: IdentificatoreDati, giorno: Int)?
        for aperto in stato.frontiAperti where aperto.territorio != fronte {
            guard let giorno = giornate[aperto.territorio] else { continue }
            if arretrato.map({ giorno < $0.giorno }) ?? true { arretrato = (aperto.territorio, giorno) }
        }
        return arretrato?.territorio
    }

    // MARK: - I territori e il contrattacco (progetto d'insieme §4.4, §5.2; incarico 38)

    /// CON L'INVERNO I TERRITORI CAMBIANO PADRONE per i fronti dell'anno (progetto d'insieme §4.4, §4.4.1): il
    /// fronte che chi attaccava ha deciso gli dà il territorio; ogni altro esito non cambia nulla. Se fra i
    /// territori del giocatore c'è ora la capitale, il regno avversario è VINTO: i territori che gli restano
    /// passano al giocatore, e ciò che aveva in armi si scioglie (§4.2). Restituisce i fatti per il registro
    /// e l'evento da dire; nulla se nessun territorio è cambiato, o senza il mondo.
    private func cambiaITerritori(_ stato: inout StatoRegno) -> (eventi: [EventoRegno], fatti: [FattoDiPatria]) {
        guard haIlMondo, var miei = stato.territoriPresi else { return ([], []) }
        var presi: [IdentificatoreDati] = [], perduti: [IdentificatoreDati] = []
        for fronte in stato.frontiDellAnno {
            switch fronte.territorioPassaA {
            case .giocatore? where !miei.contains(fronte.territorio):
                miei.append(fronte.territorio); presi.append(fronte.territorio)
            case .avversario?:
                if let posto = miei.firstIndex(of: fronte.territorio) {
                    miei.remove(at: posto); perduti.append(fronte.territorio)
                }
            default: break
            }
        }
        // LA PATRIA CADUTA (incarico 43; RDA-261): chi la teneva non può tenere anche ciò che è più lontano, e il territorio
        // preso per ultimo passa all'avversario. Chi non ne ha non perde nulla oltre agli uomini (01 §5.5.1.6).
        // Se nello stesso anno è caduta la capitale avversaria non c'è più un regno a cui passarlo.
        let laCapitale = valori.frontiDelRegno(dopo: stato.regniVinti ?? 0).first(where: \.eLaCapitale)?.identificatore
        if stato.frontiDellAnno.contains(where: \.laPatriaECaduta), !(laCapitale.map(miei.contains) ?? false), let ultimo = miei.popLast() {
            if let appena = presi.firstIndex(of: ultimo) { presi.remove(at: appena) } else { perduti.append(ultimo) }
        }
        var vinto = false
        if let capitale = valori.frontiDelRegno(dopo: stato.regniVinti ?? 0).first(where: \.eLaCapitale), miei.contains(capitale.identificatore),
           var avversario = stato.regnoAvversario, !avversario.eVinto {
            vinto = true
            for territorio in mondo(stato) where fronti[territorio.identificatore] != nil
                && !miei.contains(territorio.identificatore) {
                miei.append(territorio.identificatore); presi.append(territorio.identificatore)
            }
            avversario.vinto = true
            avversario.regno.forze = .vuote
            avversario.regno.lavori = []
            avversario.presidi = [:]
            avversario.conoscenza = [:]
            avversario.riservaSulFronte = nil
            avversario.riservaPartita = nil
            stato.regnoAvversario = avversario
            stato.notizie = []
        }
        stato.territoriPresi = miei
        guard !presi.isEmpty || !perduti.isEmpty else { return ([], []) }
        var fatti = presi.map { FattoDiPatria.territorioPreso(territorio: $0) }
            + perduti.map { FattoDiPatria.territorioPerduto(territorio: $0) }
        if vinto { fatti.append(.regnoAvversarioVinto) }
        return ([.territoriCambiati(presi: presi, perduti: perduti, regnoVinto: vinto)], fatti)
    }

    /// IL CONTRATTACCO che il governo avversario apre con questa primavera, se ne apre uno (progetto d'insieme
    /// §5.2): il territorio che il giocatore ha preso per ultimo, purché la riserva che può muovere non sia
    /// sotto la soglia della dottrina — una quota di tutto ciò che il regno ha in armi — e purché abbia in
    /// armi almeno DUE unità: una va all'attacco e una resta a guardia del campo. Con una sola il campo
    /// restava vuoto a chi lo aggirava, e il contrattacco si respingeva senza combattere (misura
    /// dell'incarico 38: da 30 a 88 prese senza battaglia per profilo). Funzione dello stato e dei valori,
    /// senza alcuna estrazione.
    public func contrattacco(_ stato: StatoRegno) -> IdentificatoreDati? {
        guard haIlMondo, let avversario = stato.regnoAvversario, !avversario.eVinto,
              let delContrattacco = governo(stato).sogliaDelContrattacco, valori.giornateDiViaggio != nil,
              let territorio = bersaglioDelGoverno(stato), fronti[territorio] != nil else { return nil }
        let soglia = territorio == FronteDellaPatria.identificatore ? valori.patria?.soglia ?? delContrattacco : delContrattacco
        let inArmi = avversario.riservaChePuoAccorrere.consistenzaInArmi
        let riserva = Int64(inArmi.misura)
        let totale = Int64(avversario.regno.forze.consistenzaInArmi.misura)
        // Sulla patria basta una formazione che si possa dividere (incarico 43; RDA-261).
        let daSola = territorio == FronteDellaPatria.identificatore
            && avversario.riservaChePuoAccorrere.formazioni.contains { $0.categoria.eArmata && PonteRegnoCampagna.laGuardia(di: $0) != nil }
        guard inArmi.unita >= 2 || daSola, riserva > 0, riserva * Scalato.fattore >= soglia.grezzo * totale else { return nil }
        return territorio
    }

    /// CONTRO QUALE TERRITORIO il governo avversario uscirebbe (progetto d'insieme §5.2; incarico 42; RDA-254): dei suoi che il
    /// giocatore ha preso, l'ultimo; se non ne ha perduto nessuno, uno di quelli del giocatore che confinano col suo e che la
    /// dottrina gli fa attaccare: il primo che non ha una fortezza, o il primo se ce l'hanno tutti. Nulla se non ce n'è.
    public func bersaglioDelGoverno(_ stato: StatoRegno) -> IdentificatoreDati? {
        let suoi = Set(valori.frontiDelRegno(dopo: stato.regniVinti ?? 0).map(\.identificatore))
        let perduti = (stato.territoriPresi ?? []).filter(suoi.contains)
        // LA STRADA DELLA CAPITALE (incarico 44; RDA-273): dalla quarta edizione il governo riprende per primo l'interno, da cui
        // si arriva alla sua capitale. Chi lo lascia andare deve ricominciare da lì; prima ne riprendeva l'ultimo perduto,
        // e non difenderlo costava meno che difenderlo.
        if stato.riunisceIPochi, let interno = perduti.last(where: { valori.fronte($0)?.genere == .interno }) { return interno }
        if let perduto = perduti.last { return perduto }
        // LA PATRIA (incarico 43; RDA-261): il primo regno vi marcia se non ha perduto nulla, dall'anno dei valori; gli altri se
        // la loro dottrina la nomina. Non si fortifica, sicché chi ha fortificato tutto il resto se lo trova in casa.
        let vaInPatria = stato.haIlRegnoLontano && fronti[FronteDellaPatria.identificatore] != nil
        guard let regno = valori.altroRegno(stato.regnoAvversario?.identificatore) else {
            guard vaInPatria, let patria = valori.patria, stato.anno >= patria.dallAnno else { return nil }
            return FronteDellaPatria.identificatore
        }
        let confinano = regno.attacca.filter { $0 == FronteDellaPatria.identificatore ? vaInPatria : stato.possiede($0) }
        return confinano.first { !stato.ce(.fortezza, su: $0) } ?? confinano.first
    }

    /// IL REGNO SUCCESSIVO CONFINA (progetto d'insieme §4.6; incarico 42; RDA-253): vinto quello di adesso, con l'inverno il
    /// giocatore confina col prossimo della fila, se ce n'è uno. Nasce com'è nei suoi valori — i presidi, la riserva, la
    /// cassa — e vive il primo inverno come gli altri. Vale anche per un regno vinto prima che ce ne fosse un altro.
    private func confinaColProssimo(_ stato: inout StatoRegno) -> (eventi: [EventoRegno], fatti: [FattoDiPatria]) {
        let vinti = (stato.regniVinti ?? 0) + 1
        guard haIlMondo, stato.haIRegniInFila, stato.regnoAvversario?.eVinto == true, vinti < valori.quantiRegni else { return ([], []) }
        let prossimo = valori.altriRegni[vinti - 1]
        // Il regno lontano confina con chi gioca con la terza edizione: un regno nato prima lo troverebbe in un inverno che ha
        // già giocato (incarico 43; RDA-262).
        guard prossimo.specializzazione == nil || stato.haIlRegnoLontano else { return ([], []) }
        // È forte dove il giocatore era più debole (01 §14.6.1): se la scelta non era ancora fissata, si fissa adesso.
        var suo: SpecializzazioneDelRegno.Ambito?
        if let specializzazione = prossimo.specializzazione {
            stato.specializzazione = stato.specializzazione ?? valori.ambitoPiuDebole(con: stato.acquisizioni)
            suo = specializzazione.ambiti.first { $0.ambito == stato.specializzazione }
        }
        // Nessuno supera il tetto della sua epoca (01 §14.6.4): ha le acquisizioni che la fase ammette, e la riserva che ne
        // viene soltanto se le ammette tutte.
        let sue = (suo?.acquisizioni ?? []).filter { (valori.acquisizione($0)?.fase ?? .arcaica) <= stato.fase }
        let riserva = suo.flatMap { sue.count == $0.acquisizioni.count ? $0.riserva : nil } ?? prossimo.avversari.riservaIniziale
        guard let iniziale = try? PonteRegnoCampagna.avversarioIniziale(dichiarato: prossimo.avversari.forzeIniziali,
                                                                        riserva: riserva,
                                                                        nomi: nomiAvversari) else { return ([], []) }
        var regno = StatoRegno(anno: stato.anno, momento: .operativo, fase: stato.fase,
                               riserve: Riserve(valori.dotazioneIniziale), forze: iniziale.forze)
        if !sue.isEmpty { regno.acquisizioni = sue }
        stato.regnoAvversario = RegnoAvversario(regno: regno, presidi: iniziale.presidi, identificatore: prossimo.identificatore)
        stato.regniVinti = vinti
        return ([.regnoConfinante(regno: prossimo.identificatore)], [.regnoConfinante(regno: prossimo.identificatore)])
    }

    /// CHE COSA SI SA DEL REGNO LONTANO (01 §14.6.1, §14.6.5; incarico 43; RDA-262), con l'inverno: il nome, da quando confina il
    /// regno prima di lui; le voci su ciò in cui è forte, da quando il giocatore ha preso un territorio a quello e la scelta è
    /// fissata; la certezza, quando confina. Ogni gradino si dice una volta.
    private func siSaDelLontano(_ stato: inout StatoRegno) -> (eventi: [EventoRegno], fatti: [FattoDiPatria]) {
        guard haIlMondo, stato.haIlRegnoLontano, let lontano = valori.regnoLontano,
              let posto = valori.altriRegni.firstIndex(where: { $0.identificatore == lontano.identificatore }) else { return ([], []) }
        let vinti = stato.regniVinti ?? 0
        let diMezzo = valori.frontiDelRegno(dopo: posto).map(\.identificatore)
        let noto: ConoscenzaDelLontano
        if vinti > posto { noto = .certa }
        else if vinti == posto, stato.specializzazione != nil, diMezzo.contains(where: stato.possiede) { noto = .voci }
        else if vinti == posto { noto = .nome }
        else { return ([], []) }
        let gradini = ConoscenzaDelLontano.allCases
        guard stato.notoDelLontano.map({ gradini.firstIndex(of: $0)! < gradini.firstIndex(of: noto)! }) ?? true else { return ([], []) }
        stato.notoDelLontano = noto
        let ambito = noto == .nome ? nil : stato.specializzazione
        return ([.regnoLontano(regno: lontano.identificatore, noto: noto, ambito: ambito)],
                [.regnoLontano(regno: lontano.identificatore, noto: noto, ambito: ambito)])
    }

    /// LA PARTITA È COMPIUTA quando cade la capitale dell'ultimo regno (P §4.6; incarico 43). Il regno continua, e il giocatore
    /// può restare a governarlo.
    private func compiLaPartita(prima: StatoRegno, dopo: StatoRegno) -> (eventi: [EventoRegno], fatti: [FattoDiPatria]) {
        guard haIlMondo, dopo.haIlRegnoLontano, valori.regnoLontano != nil, prima.regnoAvversario?.eVinto != true,
              dopo.regnoAvversario?.eVinto == true, (dopo.regniVinti ?? 0) + 1 == valori.quantiRegni else { return ([], []) }
        return ([.partitaCompiuta(anno: dopo.anno, regni: valori.quantiRegni)], [.partitaCompiuta])
    }

    /// Apre il contrattacco: un fronte contro un territorio del giocatore, alla prima giornata dell'anno, con
    /// la riserva che da ora è su quel fronte.
    private func apriIlContrattacco(su territorio: IdentificatoreDati, in stato: inout StatoRegno) -> [EventoRegno] {
        guard var avversario = stato.regnoAvversario, mandaLaRiserva(su: territorio, &avversario) else { return [] }
        let fronte = FronteDellAnno(territorio: territorio, attaccante: .avversario, giornoDiApertura: 1)
        avversario.regno.frontiDellAnno.append(fronte)
        stato.regnoAvversario = avversario
        stato.frontiDellAnno.append(fronte)
        annota(.fronteApertoDallAvversario(territorio: territorio), in: &stato)
        return [.fronteApertoDallAvversario(territorio: territorio, giornateDiViaggio: valori.giornateDiViaggio(con: stato.regnoAvversario?.regno.acquisizioni) ?? 0,
                                            diChiSiChiama: valori.giornateDiChiSiChiama(su: territorio, con: stato.acquisizioni) ?? 0)]
    }

    // MARK: - Le notizie d'inverno (01 §5.9.1.6, §5.9.1.7; decisione del titolare del 4 dicembre 2026)

    /// I PUNTI di una notizia: l'inverno che avanza, e — più in fretta — ciò che la campagna dell'anno
    /// ha fatto sapere di quel regno: la penetrazione del fronte, la conquista, la ricognizione, le
    /// torri di osservazione. Tutti i pesi vengono dai dati.
    public func punti(arrivo: Int, conoscenza: ConoscenzaDelFronte, acquisite: [IdentificatoreDati]? = nil) -> Int {
        let n = valori.notizie
        return valori.puntiDelleNotizie(con: acquisite) + max(0, arrivo - 1) * n.puntiPerArrivo
            + n.puntiPerPenetrazione * min(100, max(0, conoscenza.penetrazione)) / 100
            + (conoscenza.conquista ? n.puntiPerConquista : 0)
            + n.puntiPerRicognizione * min(n.massimoRicognizione, max(0, conoscenza.ricognizione))
            + n.puntiPerTorre * min(n.massimoTorri, max(0, conoscenza.torri))
    }

    /// L'intervallo di passo dato che contiene il valore. Le grandezze che si contano da zero stanno in
    /// un intervallo che comincia da un multiplo del passo; quelle che si contano da uno, quando non
    /// sono zero, in uno che comincia da un multiplo del passo più uno.
    public static func intervallo(_ valore: Int, passo: Int, daUno: Bool) -> IntervalloDiNotizia {
        let passo = max(ValoriNotizie.passoMinimo, passo)
        if daUno {
            guard valore >= 1 else { return IntervalloDiNotizia(minimo: 0, massimo: passo - 1) }
            let minimo = (valore - 1) / passo * passo + 1
            return IntervalloDiNotizia(minimo: minimo, massimo: minimo + passo - 1)
        }
        let minimo = max(0, valore) / passo * passo
        return IntervalloDiNotizia(minimo: minimo, massimo: minimo + passo)
    }

    /// LA NOTIZIA sul regno avversario per un fronte, a un dato arrivo. Dichiara ciò che ha in armi su
    /// quel fronte nel momento in cui parte: il presidio che c'è e le leve già ordinate che per la
    /// primavera vi saranno. Ciò che il governo ordinerà dopo non c'è: la notizia è vera per il
    /// momento in cui parte, ed è per questo che le prime sono le meno attendibili su ciò che la
    /// primavera mostrerà. Non
    /// dichiara mai l'addestramento (01 §5.9.1.6): conta gli uomini, non ciò che sanno fare.
    public func notizia(su avversario: RegnoAvversario, fronte: IdentificatoreDati, arrivo: Int,
                        territori: [IdentificatoreDati]? = nil, acquisite: [IdentificatoreDati]? = nil) -> Notizia {
        let punti = punti(arrivo: arrivo, conoscenza: avversario.conoscenza(del: fronte), acquisite: acquisite)
        let livello = valori.notizie.livello(per: punti)
        let passi = valori.notizie.livelli[livello - 1]
        let attesa = consistenzaNota(di: avversario, sul: fronte, territori: territori)
        return Notizia(fronte: fronte, arrivo: arrivo, punti: punti, livello: livello,
                       misura: Self.intervallo(attesa.misura, passo: passi.passoMisura, daUno: false),
                       unita: passi.passoUnita.map { Self.intervallo(attesa.unita, passo: $0, daUno: true) })
    }

    /// LA NOTIZIA SULLA RISERVA (progetto d'insieme §5.2; incarico 37): ciò che il regno avversario tiene in
    /// patria in armi nel momento in cui la notizia parte, con le leve già ordinate che vi andranno. Si
    /// precisa soltanto con l'avanzare dell'inverno: nessuna campagna la fa conoscere meglio, perché non sta
    /// su alcun fronte.
    public func notiziaDellaRiserva(su avversario: RegnoAvversario, arrivo: Int,
                                    territori: [IdentificatoreDati]? = nil, acquisite: [IdentificatoreDati]? = nil) -> Notizia {
        let punti = punti(arrivo: arrivo, conoscenza: .nessuna, acquisite: acquisite)
        let livello = valori.notizie.livello(per: punti)
        let passi = valori.notizie.livelli[livello - 1]
        let attesa = inPrimavera(avversario, territori: territori).riserva.consistenzaInArmi
        return Notizia(fronte: Notizia.riserva, arrivo: arrivo, punti: punti, livello: livello,
                       misura: Self.intervallo(attesa.misura, passo: passi.passoMisura, daUno: false),
                       unita: passi.passoUnita.map { Self.intervallo(attesa.unita, passo: $0, daUno: true) })
    }

    /// CIÒ CHE UNA NOTIZIA CONTA, prima di dirlo per intervalli: il presidio che il regno avversario
    /// ha su quel fronte e le leve già ordinate che per la primavera vi saranno. È ciò che c'è nel
    /// momento in cui la notizia parte; non ciò che ci sarà, perché il governo può ancora ordinare.
    public func consistenzaNota(di avversario: RegnoAvversario, sul fronte: IdentificatoreDati,
                                territori: [IdentificatoreDati]? = nil) -> ForzeDelRegno.Consistenza {
        inPrimavera(avversario, territori: territori).forze(sul: fronte).consistenzaInPrimavera
    }

    /// Il regno avversario come sarà in primavera se da qui in poi non ordina altro: le leve ordinate
    /// entrate nelle forze e assegnate ai fronti, con le stesse regole con cui accadrà davvero —
    /// sicché la stima di una notizia e il fatto non possono divergere per costruzione.
    func inPrimavera(_ avversario: RegnoAvversario, territori: [IdentificatoreDati]? = nil) -> RegnoAvversario {
        var futuro = avversario
        let leve = avversario.regno.lavori.filter { $0.effetto.specie == .recluta }
            .map { (effetto: $0.effetto, pronto: $0.pronto) }
        futuro.regno.forze = avversario.regno.forze.conLeLeve(leve, anno: avversario.regno.anno, nomi: nomiAvversari)
        assegnaAiFronti(&futuro, territori: territori)
        return futuro
    }

    /// A QUALE FRONTE VA CIÒ CHE IL REGNO AVVERSARIO RECLUTA: ogni unità che non presidia ancora un
    /// fronte va a quello dove il regno è più debole in quel momento — meno forze in armi; a parità,
    /// il primo nell'ordine dei fronti —, una dopo l'altra. È una regola e non una scelta del governo:
    /// funzione dello stato, senza alcuna estrazione. Chi ha battuto un presidio lo ritrova rinforzato
    /// per primo, e intanto gli altri fronti non crescono.
    ///
    /// LA DISTRIBUZIONE È DEL GOVERNO (decisione del titolare; progetto d'insieme §5.2; incarico 37): dove i
    /// valori dichiarano la quota della riserva, il governo tiene in patria quella parte di tutto ciò che il
    /// regno ha in armi — è la RISERVA, che accorre dove una campagna si apre — e il resto sui fronti. Ogni
    /// unità nuova va alla riserva finché la riserva è sotto la quota, e altrimenti al fronte più debole. È
    /// una regola senza memoria, che si corregge da sé: una riserva distrutta si ricostituisce per prima. Le
    /// unità che sono già della riserva non si toccano: le si riconosce perché non presidiano alcun fronte e
    /// sono tenute in patria.
    ///
    /// COL MONDO (progetto d'insieme §5.2; incarico 38) la distribuzione vale sui soli `territori` che il regno
    /// tiene: chi presidiava un territorio che non è più suo torna riserva. Nulli: tutti i fronti dei valori.
    func assegnaAiFronti(_ avversario: inout RegnoAvversario, territori: [IdentificatoreDati]? = nil) {
        Self.riallinea(&avversario)
        let fronti = territori ?? valori.fronti.map(\.identificatore).filter { self.fronti[$0] != nil }
        for (nome, territorio) in avversario.presidi where !fronti.contains(territorio) {
            avversario.presidi[nome] = nil
            avversario.regno.forze = avversario.regno.forze.destinando(nome, alFronte: false)
        }
        guard !fronti.isEmpty else { return }
        var inPatria = Set(avversario.regno.forze.nomiDelleUnitaInPatria)
        // OGNI FRONTE HA UN PRESIDIO (progetto d'insieme §5.2): prima di ogni quota, il fronte rimasto senza
        // nulla in armi riceve la prima unità in armi che c'è già o arriva in primavera — fra le nuove, e se
        // non ce ne sono dalla riserva, la più grande. Un fronte vuoto è un fronte che non si può difendere,
        // e contro il quale nemmeno si apre una campagna.
        let governo = valori.avversari(del: avversario.identificatore)
        if governo.quotaRiserva != nil {
            let pronte = Set(avversario.regno.forze.nomiDiChiSiPuoChiamare)
            for fronte in fronti where avversario.forze(sul: fronte).consistenzaInPrimavera.unita == 0 {
                let nuove = avversario.regno.forze.nomiDelleUnita.filter {
                    avversario.presidi[$0] == nil && !inPatria.contains($0) && pronte.contains($0) }
                let dellaRiserva = avversario.regno.forze.nomiDelleUnita
                    .filter { avversario.presidi[$0] == nil && inPatria.contains($0) && pronte.contains($0) }
                    .sorted { (avversario.regno.forze.misuraInArmi(di: $0), $1) > (avversario.regno.forze.misuraInArmi(di: $1), $0) }
                guard let scelta = nuove.first ?? dellaRiserva.first else { break }
                avversario.presidi[scelta] = fronte
                if inPatria.contains(scelta) {
                    avversario.regno.forze = avversario.regno.forze.destinando(scelta, alFronte: true)
                    inPatria.remove(scelta)
                }
            }
        }
        for nome in avversario.regno.forze.nomiDelleUnita where avversario.presidi[nome] == nil && !inPatria.contains(nome) {
            let misura = Int64(avversario.regno.forze.misuraInArmi(di: nome))
            if let quota = governo.quotaRiserva, misura > 0 {
                // La riserva è sotto la quota di tutto ciò che il regno ha in armi? Allora l'unità è sua.
                // Tutto in interi: quota = grezzo / fattore.
                let riserva = Int64(avversario.riserva.consistenzaInArmi.misura)
                let totale = Int64(avversario.regno.forze.consistenzaInArmi.misura)
                if riserva * Scalato.fattore < quota.grezzo * totale {
                    avversario.regno.forze = avversario.regno.forze.destinando(nome, alFronte: false)
                    inPatria.insert(nome)
                    continue
                }
            }
            var scelto = fronti[0]
            var minima = Int.max
            for fronte in fronti {
                let misura = avversario.forze(sul: fronte).consistenzaInPrimavera.misura
                if misura < minima { minima = misura; scelto = fronte }
            }
            avversario.presidi[nome] = scelto
        }
    }

    /// Toglie dai presidi le unità che il regno non ha più (sciolte dal mantenimento, o confluite).
    static func riallinea(_ avversario: inout RegnoAvversario) {
        let vive = Set(avversario.regno.forze.nomiDelleUnita)
        for nome in avversario.presidi.keys where !vive.contains(nome) { avversario.presidi[nome] = nil }
    }

    /// Fa arrivare le notizie di un arrivo: una per fronte, nell'ordine dei fronti. Restano nello stato
    /// finché non ne arrivano altre, entrano nel registro della patria — sono fatti che il giocatore non
    /// ha deciso (01 §5.17.1) — e si annunciano.
    private func arrivanoLeNotizie(_ arrivo: Int, in stato: inout StatoRegno,
                                   annotando: Bool = true) -> [EventoRegno] {
        guard let avversario = stato.regnoAvversario, !avversario.eVinto else { return [] }
        // Col mondo le notizie dicono i territori che il regno avversario tiene (incarico 38): di quelli che
        // ha perduto non c'è più un presidio di cui dire.
        let territori = haIlMondo ? territoriAvversari(stato).map(\.identificatore) : nil
        stato.notizie = (territori ?? valori.fronti.map(\.identificatore).filter { fronti[$0] != nil })
            .map { notizia(su: avversario, fronte: $0, arrivo: arrivo, territori: territori, acquisite: stato.acquisizioni) }
        // La riserva ha la sua notizia, dopo quelle dei fronti (progetto d'insieme §5.2; incarico 37): chi
        // sceglie un fronte deve poter sapere che cosa vi accorrerà.
        if governo(stato).quotaRiserva != nil {
            stato.notizie.append(notiziaDellaRiserva(su: avversario, arrivo: arrivo, territori: territori, acquisite: stato.acquisizioni))
        }
        if annotando { for notizia in stato.notizie { annota(.notiziaArrivata(notizia), in: &stato) } }
        return [.notizieArrivate(arrivo: arrivo, notizie: stato.notizie)]
    }

    // MARK: - Il governo avversario (A §5.3; 01 §14.7)

    /// GLI ORDINI CHE IL GOVERNO AVVERSARIO DÀ NELLA SCHERMATA CORRENTE dell'inverno: comandi ordinari,
    /// gli stessi del giocatore, validati dallo stesso percorso. Funzione deterministica dello stato e
    /// dei valori, senza alcuna estrazione. La condotta è una sola e semplice: nella prima schermata
    /// conserva per primi i miglioramenti che altrimenti perderebbe; nelle prime tre ordina ogni voce
    /// una volta, nell'ordine dei valori; nell'ultima spende ciò che resta, una voce dopo l'altra,
    /// finché nessuna è più ordinabile. Va chiesta UNA volta per schermata, dopo che la schermata si
    /// è aperta: la Sessione iscrive gli ordini nel giornale e li applica.
    public func ordiniDelGoverno(stato: StatoRegno) -> [OrdineDelGoverno] {
        guard let stazione = stato.momento.stazione, let avversario = stato.regnoAvversario, !avversario.eVinto
        else { return [] }
        var ordini: [OrdineDelGoverno] = []
        var regno = avversario.regno
        // L'OPERA DELL'ANNO (01 §5.14; incarico 42): una per inverno, alla prima schermata, sul territorio più interno che
        // non ne ha — è quello che il regno deve tenere per ultimo —, e soltanto se dopo gli resta di che reclutare.
        // Viene dopo i mantenimenti e l'acquisizione dell'anno: conta il denaro che resta.
        func costruisce() {
            guard let opere = valori.opere else { return }
            for voce in valori.voci {
                guard case .costruisci(let opera) = voce.effetto,
                      let territorio = costruibili(opera, da: .avversario, stato: stato)
                        .last(where: { valori.fronte($0).map { opere.generiDelGoverno.contains($0.genere ?? .confine) } ?? false }),
                      let costo = costo(di: voce, bersaglio: .territorio(territorio), stato: regno),
                      regno.riserve[.denaro] - costo[.denaro] >= opere.denaroPerLeLeve else { continue }
                let ordine = OrdineDelGoverno(voce: voce.identificatore, bersaglio: .territorio(territorio))
                guard let esito = validaPerIlGoverno(ordine.comando, stato: stato), case .valido = esito,
                      regno.riserve.mancanti(per: costo).isEmpty else { continue }
                regno = applica(ordine.comando, stato: regno, esito: esito).0
                ordini.append(ordine)
                return
            }
        }
        /// Ordina la voce se si può, sul primo bersaglio che la ammette quando ne chiede uno.
        func ordina(_ voce: VoceDelRegno) -> Bool {
            let bersaglio = voce.effetto.richiedeBersaglio ? bersagli(di: voce, stato: regno).first : nil
            if voce.effetto.richiedeBersaglio, bersaglio == nil { return false }
            let comando = ComandoRegno.ordina(voce: voce.identificatore, bersaglio: bersaglio)
            guard valida(comando, stato: regno).eValido else { return false }
            regno = applica(comando, stato: regno).0
            ordini.append(OrdineDelGoverno(voce: voce.identificatore, bersaglio: bersaglio))
            return true
        }
        if stazione == 1 {
            for voce in valori.voci {
                if case .mantiene = voce.effetto.specie { while ordina(voce) {} }
            }
        }
        // LE ACQUISIZIONI DEL GOVERNO (01 §2.8; incarico 41): una per inverno al più, nella prima schermata, nell'ordine
        // dei valori, e soltanto se dopo gli resta di che reclutare. Le altre voci non le comprano mai per caso.
        if stazione == 1, let acquisizioni = valori.acquisizioni,
           let quale = acquisizioni.ordineDelGoverno.first(where: { !regno.ha($0) }),
           let voce = valori.voci.first(where: { $0.effetto == .acquisisci(acquisizione: quale) }),
           let costo = costo(di: voce, bersaglio: nil, stato: regno),
           regno.riserve[.denaro] - costo[.denaro] >= acquisizioni.denaroPerLeLeve {
            _ = ordina(voce)
        }
        if stazione == 1 { costruisce() }
        let voci = valori.voci.filter {
            switch $0.effetto.specie {
            case .acquisisce, .costruisce: return false
            case .recluta, .migliora, .mantiene: return true
            }
        }
        if stazione < MomentoDellAnno.stazioniInvernali {
            for voce in voci { _ = ordina(voce) }
        } else {
            var rifiutiDiFila = 0, indice = 0
            while rifiutiDiFila < voci.count {
                if ordina(voci[indice % voci.count]) { rifiutiDiFila = 0 } else { rifiutiDiFila += 1 }
                indice += 1
            }
        }
        return ordini
    }

    /// Vero se l'ordine è valido per il governo avversario, adesso.
    public func valida(_ ordine: OrdineDelGoverno, stato: StatoRegno) -> Bool {
        validaPerIlGoverno(ordine.comando, stato: stato)?.eValido ?? false
    }

    private func validaPerIlGoverno(_ comando: ComandoRegno, stato: StatoRegno) -> EsitoValidazioneRegno? {
        guard let avversario = stato.regnoAvversario else { return nil }
        return valida(comando, stato: avversario.regno, costruibili: { costruibili($0, da: .avversario, stato: stato) })
    }

    /// Applica l'ordine del governo al suo regno. Precondizione: l'ordine è valido.
    public func applica(_ ordine: OrdineDelGoverno, in stato: inout StatoRegno) {
        guard let avversario = stato.regnoAvversario, let esito = validaPerIlGoverno(ordine.comando, stato: stato) else {
            preconditionFailure("ordine.di.un.governo.senza.regno")
        }
        stato.regnoAvversario?.regno = applica(ordine.comando, stato: avversario.regno, esito: esito).0
    }

    /// Vero se il comando apre una schermata dell'inverno: è dopo di esso che il governo ordina.
    public func apreUnaSchermata(_ comando: ComandoRegno, dopo stato: StatoRegno) -> Bool {
        switch comando {
        case .attendiInverno: return stato.momento.eInverno
        case .prosegui: return stato.momento.eInverno
        case .apriCampagna, .ordina, .destina, .apriFronte, .chiama, .scegliDifficolta, .compraScorte: return false
        }
    }

    /// Applica un comando del giocatore e, se ha aperto una schermata dell'inverno, gli ordini del
    /// governo avversario: è ciò che la Sessione fa iscrivendo ogni cosa nel giornale, in un passo solo
    /// per chi il giornale non lo tiene (il programma di verifica, le prove).
    public func applicaConIlGoverno(_ comando: ComandoRegno,
                                   stato: StatoRegno) -> (StatoRegno, [EventoRegno], [OrdineDelGoverno]) {
        let (applicato, eventi) = applica(comando, stato: stato)
        var nuovo = applicato
        guard apreUnaSchermata(comando, dopo: nuovo) else { return (nuovo, eventi, []) }
        let ordini = ordiniDelGoverno(stato: nuovo)
        for ordine in ordini { applica(ordine, in: &nuovo) }
        return (nuovo, eventi, ordini)
    }

    /// Annota un fatto nel registro della patria, con l'anno e la stagione in cui cade (01 §5.17).
    func annota(_ fatto: FattoDiPatria, in stato: inout StatoRegno) {
        stato.registro.append(VoceRegistroPatria(
            numero: stato.prossimoNumeroVoce, anno: stato.anno,
            stagione: stato.stagione(giornatePerStagione: valori.giornatePerStagione), fatto: fatto))
        stato.prossimoNumeroVoce += 1
    }
}
