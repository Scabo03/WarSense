import Foundation
import Dati
import Motore

/// La SONDA degli invarianti del regno (incarico 30): guarda lo stato del regno prima e dopo ogni
/// passo e riferisce ciò che non deve mai accadere. Come la sonda della campagna, non rifà i calcoli
/// del Motore con il suo stesso codice dove può evitarlo: confronta grandezze che il Motore non
/// conosce insieme — il saldo prima e dopo, le forze prima e dopo — e le regole scritte nei documenti.
public struct SondaInvariantiRegno: Sendable {

    public enum Violazione: Hashable, Sendable {
        /// Una risorsa è scesa sotto zero: si è speso ciò che non si aveva.
        case saldoNegativo(Risorsa)
        /// Dopo una spesa il saldo non è quello di prima meno il costo dichiarato (02 §8.7).
        case spesaNonConservata(Risorsa)
        /// All'arrivo dell'inverno il saldo non è quello di prima più l'entrata dichiarata.
        case entrataNonConservata(Risorsa)
        /// In primavera è avanzato più della quota dell'entrata dell'anno (01 §5.5.1.4).
        case riportoOltreLaQuota(Risorsa)
        /// In primavera una risorsa è cresciuta: il riporto può soltanto togliere.
        case riportoCheAggiunge(Risorsa)
        /// L'anno non è avanzato di uno in primavera, o è cambiato fuori dalla primavera.
        case annoFuoriPasso
        /// La stazione invernale è fuori dalle quattro, o è avanzata di più di una (01 §5.9.1.1).
        case stazioneFuoriPasso
        /// Le forze sono cambiate fuori dai due soli momenti in cui possono: il rientro da una
        /// campagna e la primavera (01 §4.12: il reintegro avviene soltanto in patria).
        case forzeCambiateFuoriTempo
        /// Un'acquisizione compiuta senza che il regno l'avesse ordinata, perduta, o avuta due volte (incarico 41).
        case acquisizioneFuoriRegola
        /// Una fase storica cambiata fuori dalla primavera, senza la soglia, o non cambiata con la soglia raggiunta; o una leva
        /// ordinata senza l'acquisizione che la dà (incarico 42; RDA-257).
        case faseFuoriRegola
        /// Un'opera permanente (incarico 42) è comparsa senza essere stata ordinata, o su un territorio che non era di chi
        /// l'ha ordinata, o due volte; oppure una è sparita.
        case operaFuoriRegola
        /// Dal fronte è rientrato più di quanto era partito: non esiste reintegro sul campo (01 §4.12).
        case rientroMaggioreDellaPartenza
        /// In primavera le unità non sono quelle di prima più una formazione di reclute, quando un
        /// lavoro era ordinato, o sono cambiate senza lavori.
        case recluteNonArrivate
        /// Un lavoro ordinato è sparito senza la primavera, o è sopravvissuto alla primavera.
        case lavoriFuoriTempo
        /// L'esito di una campagna si contraddice: un vincitore con l'inverno, nessun vincitore con
        /// l'annientamento, giornate fuori dal calendario (RDA-164).
        case esitoIncoerente
        /// La campagna dell'anno ha cambiato stato per una via che non esiste: da conclusa ad aperta,
        /// o aperta d'inverno.
        case campagnaFuoriPasso
        /// Due formazioni portano lo stesso nome (01 §5.6.0.4; incarico 31).
        case nomeDuplicato
        /// Una formazione che c'era ha cambiato nome o posto: il regno conserva le formazioni col
        /// loro nome da un anno all'altro (incarico 31).
        case nomeNonConservato
        /// Una formazione che il giocatore teneva in patria è cambiata durante la campagna.
        case formazioneInPatriaCambiata
        /// La scelta di chi parte ha cambiato altro che la destinazione dell'unità indicata.
        case destinazioneFuoriRegola
        /// Le scorte e le derrate (01 §5.6.5.2; incarico 40): comprate d'inverno o oltre gli acquisti dell'anno, a un
        /// costo che non è quello della regola, cambiate senza un acquisto, o sopravvissute all'inverno.
        case scorteFuoriRegola
        /// All'arrivo dell'inverno il saldo non è quello di prima più l'entrata meno il
        /// mantenimento dichiarato, o il mantenimento ha toccato altro che il denaro (01 §4.14.1.1).
        case mantenimentoNonConservato(Risorsa)
        /// Il mantenimento prelevato non è la quota annua dei reparti rimasti (01 §4.14.1.1).
        case mantenimentoErrato
        /// Un reparto è stato sciolto benché il denaro bastasse, o gli atomi non tornano.
        case scioltoSenzaNecessita
        /// È stato sciolto un reparto mentre ne restava uno reclutato più di recente (01 §4.14.1.1).
        case scioltoFuoriOrdine
        /// Un reparto porta un miglioramento che nessuno ha ordinato o mantenuto, o ha perduto
        /// quello che era stato mantenuto (01 §4.13, §4.14).
        case miglioramentoFuoriRegola
        /// Un lavoro dichiara una stagione in cui sarà pronto diversa da quella che la sua durata e
        /// la stazione in cui è stato ordinato danno (01 §5.9.1.4).
        case prontoFuoriRegola
        // Il regno avversario e le notizie (incarico 33).
        /// Il regno avversario ha speso più di ciò che aveva.
        case avversarioInDebito
        /// Il fronte non si trova davanti le forze del regno avversario (RDA-163): gli atomi armati
        /// che lo scenario porta non sono quelli che quel regno ha in primavera.
        case forzeAvversarieNonPortate
        /// Dopo la campagna il regno avversario non ha, al posto del presidio partito, ciò che il fronte
        /// gli ha restituito; oppure un altro suo presidio è cambiato; oppure una sua unità non
        /// presidia alcun fronte.
        case ritornoAvversarioNonConservato
        /// Una notizia dichiara un intervallo che non contiene ciò che dice di descrivere.
        case notiziaFalsa(IdentificatoreDati)
        /// Una notizia dichiara un numero solo: ha raggiunto la certezza (01 §5.9.1.7).
        case notiziaCerta(IdentificatoreDati)
        /// Gli uomini di un gruppo che aveva lasciato il fronte perché non formava più uno sciame non sono,
        /// dopo il rientro, nella formazione che l'esito dice averli accolti — o, se nessuna li accoglie, in
        /// una formazione propria col nome del gruppo — (01 §4.10.2; incarico 34).
        case rientratiNonAccolti
        /// All'apertura di una campagna del regno il quartier generale di una parte non ha sopra la sua
        /// formazione armata più numerosa (01 §5.2.1.1; S32a; incarico 36).
        case aperturaSenzaLaFormazionePiuNumerosa
        // Il mondo (progetto d'insieme §4; incarico 38).
        /// Con l'inverno i territori del regno non sono quelli di prima più quelli dei fronti che ha deciso
        /// attaccando, meno quelli dei fronti che l'avversario ha deciso contro di lui; o la capitale è sua
        /// e il regno avversario non è vinto.
        case territoriFuoriRegola
        /// L'entrata dichiarata non è la rendita di ciò che il regno possiede più i premi delle battaglie
        /// vinte sui fronti dell'anno (01 §5.5.1.6, §5.5.1.6.1).
        case entrataFuoriRegola
        /// Una chiamata dalla patria ha cambiato altro che il fronte dell'unità chiamata, o ha chiamato chi
        /// non era in patria, o su un fronte che non è aperto.
        case chiamataFuoriRegola
        /// Un fronte si è aperto contro la regola: su un territorio già del regno o a cui non si arriva,
        /// due volte nello stesso anno, oltre i fronti che si possono tenere aperti, o a una giornata
        /// più arretrata di quella già raggiunta (progetto d'insieme §4.3.1).
        case fronteFuoriRegola
        /// Il regno lontano ha cambiato ciò in cui è forte, o non è l'ambito più debole del giocatore (incarico 43).
        case lontanoFuoriRegola
        /// Una formazione è su un fronte che non è aperto, o d'inverno è ancora su un fronte.
        case formazioneSuUnFronteChiuso
    }

    public init() {}

    /// Il codice stabile di una violazione, senza i valori (05 §12.6).
    public static func codice(di violazione: Violazione) -> String {
        switch violazione {
        case .saldoNegativo: return "saldo_negativo"
        case .spesaNonConservata: return "spesa_non_conservata"
        case .entrataNonConservata: return "entrata_non_conservata"
        case .riportoOltreLaQuota: return "riporto_oltre_la_quota"
        case .riportoCheAggiunge: return "riporto_che_aggiunge"
        case .annoFuoriPasso: return "anno_fuori_passo"
        case .stazioneFuoriPasso: return "stazione_fuori_passo"
        case .forzeCambiateFuoriTempo: return "forze_cambiate_fuori_tempo"
        case .acquisizioneFuoriRegola: return "acquisizione_fuori_regola"
        case .faseFuoriRegola: return "fase_fuori_regola"
        case .operaFuoriRegola: return "opera_fuori_regola"
        case .rientroMaggioreDellaPartenza: return "rientro_maggiore_della_partenza"
        case .recluteNonArrivate: return "reclute_non_arrivate"
        case .lavoriFuoriTempo: return "lavori_fuori_tempo"
        case .esitoIncoerente: return "esito_incoerente"
        case .campagnaFuoriPasso: return "campagna_fuori_passo"
        case .nomeDuplicato: return "nome_duplicato"
        case .nomeNonConservato: return "nome_non_conservato"
        case .formazioneInPatriaCambiata: return "formazione_in_patria_cambiata"
        case .destinazioneFuoriRegola: return "destinazione_fuori_regola"
        case .scorteFuoriRegola: return "scorte_fuori_regola"
        case .mantenimentoNonConservato: return "mantenimento_non_conservato"
        case .mantenimentoErrato: return "mantenimento_errato"
        case .scioltoSenzaNecessita: return "sciolto_senza_necessita"
        case .scioltoFuoriOrdine: return "sciolto_fuori_ordine"
        case .miglioramentoFuoriRegola: return "miglioramento_fuori_regola"
        case .prontoFuoriRegola: return "pronto_fuori_regola"
        case .avversarioInDebito: return "avversario_in_debito"
        case .forzeAvversarieNonPortate: return "forze_avversarie_non_portate"
        case .ritornoAvversarioNonConservato: return "ritorno_avversario_non_conservato"
        case .notiziaFalsa: return "notizia_falsa"
        case .notiziaCerta: return "notizia_certa"
        case .rientratiNonAccolti: return "rientrati_non_accolti"
        case .aperturaSenzaLaFormazionePiuNumerosa: return "apertura_senza_la_formazione_piu_numerosa"
        case .territoriFuoriRegola: return "territori_fuori_regola"
        case .entrataFuoriRegola: return "entrata_fuori_regola"
        case .chiamataFuoriRegola: return "chiamata_fuori_regola"
        case .fronteFuoriRegola: return "fronte_fuori_regola"
        case .lontanoFuoriRegola: return "lontano_fuori_regola"
        case .formazioneSuUnFronteChiuso: return "formazione_su_un_fronte_chiuso"
        }
    }

    /// L'APERTURA (01 §5.2.1.1; decisione del titolare sulla proposta dell'incarico 35; S32a; incarico 36),
    /// controllata sullo scenario che il ponte ha composto, contando qui per conto proprio: sul quartier
    /// generale di ciascuna parte sta un suo gruppo armato, e nessun altro suo gruppo armato ha più atomi.
    /// Vale per le campagne il cui fronte non dichiara caselle: quelle del gioco.
    public func controllaLApertura(scenario: ScenarioCampagna, valori: ValoriCampagna) -> [Violazione] {
        guard let definizione = valori.mappe[scenario.mappa] else { return [.aperturaSenzaLaFormazionePiuNumerosa] }
        func atomi(_ gruppo: ScenarioCampagna.GruppoIniziale) -> Int { gruppo.composizione.reduce(0) { $0 + $1.atomi } }
        let sedi = [(scenario.gruppiGiocatore, definizione.quartierGenerali.giocatore),
                    (scenario.gruppiAvversario, definizione.quartierGenerali.avversario)]
        for (gruppi, sede) in sedi {
            let armati = gruppi.filter { $0.categoria == "armato" }
            guard let massimo = armati.map(atomi).max() else { continue }
            guard let sopra = armati.first(where: { $0.riga == sede.riga && $0.colonna == sede.colonna }),
                  atomi(sopra) == massimo else { return [.aperturaSenzaLaFormazionePiuNumerosa] }
        }
        return []
    }

    // MARK: - I regni avversari e le notizie (incarico 33)

    /// Gli atomi delle formazioni ARMATE che un regno ha sul fronte all'aprirsi della primavera,
    /// contati qui per conto proprio: chi non resta in patria e non è in arrivo più tardi nell'anno.
    static func armatiInPrimavera(_ forze: ForzeDelRegno) -> (atomi: Int, formazioni: Int) {
        let armate = forze.formazioni.filter {
            $0.categoria.eArmata && !$0.inPatria && ($0.arrivo == nil || $0.arrivo == .primavera)
        }
        return (armate.reduce(0) { $0 + $1.atomiTotali }, armate.count)
    }

    /// GLI UOMINI RIENTRATI SONO NELLE FORZE (01 §4.10.2, §4.10.2.1; decisione del titolare del 5 dicembre 2026;
    /// incarico 34), contati qui per conto proprio sulla campagna conclusa e sul regno dopo il rientro. Tre cose:
    /// gli atomi che l'esito porta al regno sono quelli dei gruppi del giocatore rimasti sul fronte, degli arrivi
    /// mai giunti e degli uomini rientrati in patria durante la campagna — nessuno si perde fra il fronte e il
    /// regno —; l'esito dichiara accolti tanti atomi quanti ne sono rientrati; e ogni formazione che li accoglie
    /// ha, dopo il rientro, almeno quegli atomi della loro specie, mentre chi non è accolto da nessuno è una
    /// formazione propria, col nome del gruppo e i suoi reparti, tenuta in patria.
    public func controllaGliUominiRientrati(esito: EsitoCampagna, dopo: StatoRegno, campagna: StatoCampagna) -> [Violazione] {
        func atomi(_ reparti: [Reparto]) -> Int { reparti.reduce(0) { $0 + $1.atomi } }
        let rientrati = (campagna.rientratiInPatria ?? []).filter { $0.parte == .giocatore }.reduce(0) { $0 + $1.atomi }
        let sulFronte = campagna.gruppiOrdinati.filter { $0.parte == .giocatore && $0.dellaFortezza == nil }.reduce(0) { $0 + atomi($1.composizione) }
        let inArrivo = (campagna.arriviInAttesa ?? []).filter { $0.diChi == .giocatore }.reduce(0) { $0 + atomi($1.composizione) }
        guard Self.atomi(esito.superstiti) == sulFronte + inArrivo + rientrati,
              (esito.rientratiInPatria ?? []).reduce(0, { $0 + atomi($1.composizione) }) == rientrati
        else { return [.rientratiNonAccolti] }
        for rientro in esito.rientratiInPatria ?? [] {
            guard let formazione = dopo.forze.formazioni.first(where: { $0.nome == (rientro.accoltaDa ?? rientro.unita) })
            else { return [.rientratiNonAccolti] }
            if rientro.accoltaDa == nil {
                // I superstiti a sé sono tenuti in patria; un gruppo che rinasce coi suoi feriti riparte (incarico 41).
                if formazione.composizione != rientro.composizione || (!formazione.inPatria && rientro.feriti != true) {
                    return [.rientratiNonAccolti]
                }
                continue
            }
            for reparto in rientro.composizione {
                let dellaSpecie = formazione.composizione.filter { $0.specie == reparto.specie }.reduce(0) { $0 + $1.atomi }
                if dellaSpecie < reparto.atomi { return [.rientratiNonAccolti] }
            }
        }
        return []
    }

    /// Il regno avversario non è mai in debito: il governo spende ciò che ha, come il giocatore.
    public func controllaLeRiserveAvversarie(_ stato: StatoRegno) -> [Violazione] {
        guard let avversario = stato.regnoAvversario else { return [] }
        return Risorsa.allCases.contains { avversario.regno.riserve[$0] < 0 } ? [.avversarioInDebito] : []
    }

    /// IL FRONTE SI TROVA DAVANTI LE FORZE DEL REGNO AVVERSARIO (RDA-163): gli atomi armati che lo
    /// scenario della campagna dà all'avversario sono quelli che il suo regno ha in primavera. Le
    /// formazioni possono confluire quando i nomi non bastano: gli atomi no.
    public func controllaLeForzeAvversarie(scenario: ScenarioCampagna, avversarie: ForzeDelRegno) -> [Violazione] {
        let portati = scenario.gruppiAvversario.filter { $0.categoria == "armato" }
            .reduce(0) { $0 + $1.composizione.reduce(0) { $0 + $1.atomi } }
        return portati == Self.armatiInPrimavera(avversarie).atomi ? [] : [.forzeAvversarieNonPortate]
    }

    /// IL RITORNO DELL'AVVERSARIO: dopo la campagna il regno avversario ha, al posto degli atomi del
    /// presidio che era partito per quel fronte, quelli che il fronte gli ha restituito — di ogni
    /// categoria —; i presidi degli altri fronti sono quelli di prima; e ogni sua unità presidia un fronte.
    ///
    /// COL MONDO (progetto d'insieme §5.2; incarico 38), che si riconosce dai `valori`: la riserva partita è
    /// quella che il governo aveva mandato su quel fronte, e non altra; se il giocatore ha deciso il fronte,
    /// ciò che resta del presidio non presidia più nulla e torna riserva; e nel contrattacco è partita la
    /// sola riserva, che se ha deciso il fronte resta a presidiare il territorio ripreso.
    public func controllaIlRitornoAvversario(prima: StatoRegno, dopo: StatoRegno,
                                             esito: EsitoCampagna, valori: ValoriRegno? = nil) -> [Violazione] {
        guard let era = prima.regnoAvversario, let ora = dopo.regnoAvversario,
              let tornati = esito.superstitiAvversari else { return [] }
        let mondo = valori?.mondo != nil
        let attaccante = prima.fronteAperto(su: esito.fronte)?.attaccante ?? .giocatore
        func dellaRiserva(_ regno: RegnoAvversario) -> [FormazioneDelRegno] {
            regno.regno.forze.formazioni.filter { regno.presidi[$0.nome] == nil && $0.inPatria }
        }
        func atomi(_ formazioni: [FormazioneDelRegno]) -> Int { formazioni.reduce(0) { $0 + $1.atomiTotali } }
        // Ogni unità presidia un fronte, oppure è della riserva: tenuta in patria, senza un fronte.
        let presidiati = Set(ora.regno.forze.formazioni.map(\.nome))
            == Set(ora.presidi.keys).union(dellaRiserva(ora).map(\.nome))
        let altriFronti = Set(era.presidi.values).subtracting([esito.fronte])
        let altriIntatti = altriFronti.allSatisfy { era.forze(sul: $0) == ora.forze(sul: $0) }

        if mondo {
            // La riserva che era su questo fronte, contata sui nomi che il regno aveva annotato alla partenza.
            let suQuesto = era.riservaSulFronte == esito.fronte
            let riservaPartita = suQuesto ? atomi(era.regno.forze.formazioni.filter { (era.riservaPartita ?? []).contains($0.nome) }) : 0
            let riservaTornata = Self.atomi(esito.riservaAvversaria ?? .vuote)
            let presidioPartito = attaccante == .avversario ? 0 : atomi(era.forze(sul: esito.fronte).formazioni
                .filter { !$0.inPatria && $0.arrivo != .inverno })
            let conservati = Self.atomi(ora.regno.forze) == Self.atomi(era.regno.forze) - presidioPartito - riservaPartita
                + Self.atomi(tornati) + riservaTornata
            // Dove sta ciò che è tornato. Chi ha deciso il fronte attaccando tiene il territorio: se è
            // l'avversario, la sua riserva lo presidia; se è il giocatore, il presidio che vi era torna riserva.
            let presidioOra = atomi(ora.forze(sul: esito.fronte).formazioni)
            let nonPartiti = atomi(era.forze(sul: esito.fronte).formazioni) - presidioPartito
            var alPostoGiusto = true
            switch (attaccante, esito.decide(per: attaccante)) {
            // La patria non si presidia (incarico 43; RDA-261): chi l'ha presa torna riserva.
            case (.avversario, true) where esito.fronte == FronteDellaPatria.identificatore: alPostoGiusto = presidioOra == 0
            // Dalla quarta edizione (incarico 44; RDA-273) vi resta la sola formazione minore: il resto torna riserva.
            case (.avversario, true) where (dopo.edizione ?? 1) >= 4:
                let tornate = ((esito.riservaAvversaria ?? .vuote).formazioni + tornati.formazioni).map(\.atomiTotali).filter { $0 > 0 }
                alPostoGiusto = presidioOra == nonPartiti + (tornate.min() ?? 0)
            case (.avversario, true): alPostoGiusto = presidioOra == nonPartiti + riservaTornata + Self.atomi(tornati)
            case (.avversario, false): alPostoGiusto = presidioOra == nonPartiti
            case (.giocatore, true): alPostoGiusto = presidioOra == 0 && ora.unita(sul: esito.fronte).isEmpty
            case (.giocatore, false): alPostoGiusto = presidioOra == nonPartiti + Self.atomi(tornati)
            }
            // La riserva non è più su questo fronte: è in patria, o è accorsa a un altro fronte APERTO.
            let riservaLibera = ora.riservaSulFronte != esito.fronte
                && (ora.riservaSulFronte.map { dopo.fronteAperto(su: $0) != nil } ?? true)
            return conservati && altriIntatti && presidiati && alPostoGiusto && riservaLibera
                ? [] : [.ritornoAvversarioNonConservato]
        }

        // Chi era partito per quel fronte. Fino alla build 36: il presidio di primavera. Dalla seconda
        // edizione delle regole (incarico 37), che l'esito dichiara portando la riserva: anche le reclute
        // d'estate e d'autunno del presidio, e la riserva in armi che il governo ha chiamato.
        let seconda = esito.riservaAvversaria != nil
        var partiti = era.forze(sul: esito.fronte).formazioni
            .filter { !$0.inPatria && (seconda ? $0.arrivo != .inverno : ($0.arrivo == nil || $0.arrivo == .primavera)) }
            .reduce(0) { $0 + $1.atomiTotali }
        var tornatiInTutto = Self.atomi(tornati)
        if let riserva = esito.riservaAvversaria {
            partiti += dellaRiserva(era).filter { $0.categoria.eArmata && ($0.arrivo == nil || $0.arrivo == .primavera) }
                .reduce(0) { $0 + $1.atomiTotali }
            tornatiInTutto += Self.atomi(riserva)
        }
        let conservati = Self.atomi(ora.regno.forze) == Self.atomi(era.regno.forze) - partiti + tornatiInTutto
        // La riserva che torna resta riserva: nessuna sua formazione presidia un fronte dopo il rientro.
        let riservaIntatta = !seconda
            || dellaRiserva(ora).reduce(0) { $0 + $1.atomiTotali }
                == dellaRiserva(era).reduce(0) { $0 + $1.atomiTotali }
                   - dellaRiserva(era).filter { $0.categoria.eArmata && ($0.arrivo == nil || $0.arrivo == .primavera) }
                       .reduce(0) { $0 + $1.atomiTotali }
                   + Self.atomi(esito.riservaAvversaria ?? .vuote)
        return conservati && altriIntatti && presidiati && riservaIntatta ? [] : [.ritornoAvversarioNonConservato]
    }

    /// LE NOTIZIE (01 §5.9.1.7): ciascuna dichiara un intervallo che contiene ciò che descrive — gli
    /// atomi armati che il regno avversario avrà su quel fronte in primavera per come stanno le cose
    /// adesso, contati qui per conto proprio: il presidio che c'è, più le leve già ordinate pronte in
    /// primavera sul fronte dove il regno è più debole — e nessuna dichiara un numero solo.
    ///
    /// Dove il regno avversario tiene una RISERVA (`quotaRiserva`; incarico 37) le leve di ciascuna stagione,
    /// una formazione per stagione nell'ordine delle stagioni, vanno alla riserva o a un fronte secondo la
    /// regola del governo, rifatta qui per conto proprio: alla riserva finché la riserva è sotto la quota di
    /// tutto ciò che il regno ha in armi, altrimenti al fronte più debole; e prima di tutto al fronte rimasto
    /// senza nulla in armi. La riserva ha la sua notizia, col nome `Notizia.riserva`: ciò che è tenuto in
    /// patria in armi, più le leve che vi andranno.
    public func controllaLeNotizie(_ notizie: [Notizia], avversario: RegnoAvversario,
                                   fronti: [IdentificatoreDati], quotaRiserva: Scalato? = nil) -> [Violazione] {
        var atomi: [IdentificatoreDati: Int] = [:], formazioni: [IdentificatoreDati: Int] = [:]
        for fronte in fronti {
            let armati = Self.armatiInPrimavera(avversario.forze(sul: fronte))
            atomi[fronte] = armati.atomi; formazioni[fronte] = armati.formazioni
        }
        // Le leve per stagione: ciascuna stagione dà una formazione nuova.
        var levePerStagione: [(stagione: Stagione, atomi: Int)] = []
        for stagione in Stagione.allCases {
            var reclutati = 0
            for lavoro in avversario.regno.lavori where lavoro.pronto == stagione {
                if case .reclutaReparto(_, let quanti) = lavoro.effetto { reclutati += quanti }
            }
            if reclutati > 0 { levePerStagione.append((stagione, reclutati)) }
        }
        let riservaDiOggi = avversario.regno.forze.formazioni
            .filter { avversario.presidi[$0.nome] == nil && $0.inPatria && $0.categoria.eArmata }
        var atomiDellaRiserva = riservaDiOggi.reduce(0) { $0 + $1.atomiTotali }
        var formazioniDellaRiserva = riservaDiOggi.count
        var riservaPronta = riservaDiOggi.filter { $0.arrivo == nil || $0.arrivo == .primavera }
        // Tutto ciò che il regno ha in armi, con le leve ordinate: è la base della quota.
        let totaleInArmi = avversario.regno.forze.formazioni.filter { $0.categoria.eArmata }.reduce(0) { $0 + $1.atomiTotali }
            + levePerStagione.reduce(0) { $0 + $1.atomi }
        // Prima di ogni quota, ogni fronte ha un presidio: il fronte rimasto senza nulla in armi riceve la
        // leva di primavera, se c'è, e altrimenti la formazione più grande della riserva che c'è già.
        if quotaRiserva != nil {
            for fronte in fronti where (formazioni[fronte] ?? 0) == 0 {
                if let posto = levePerStagione.firstIndex(where: { $0.stagione == .primavera }) {
                    atomi[fronte] = levePerStagione[posto].atomi
                    formazioni[fronte] = 1
                    levePerStagione.remove(at: posto)
                } else if let grande = riservaPronta.max(by: { ($0.atomiTotali, $1.nome) < ($1.atomiTotali, $0.nome) }) {
                    atomi[fronte] = grande.atomiTotali
                    formazioni[fronte] = 1
                    riservaPronta.removeAll { $0.nome == grande.nome }
                    atomiDellaRiserva -= grande.atomiTotali
                    formazioniDellaRiserva -= 1
                } else {
                    break
                }
            }
        }
        for leva in levePerStagione {
            var vaAllaRiserva = false
            if let quota = quotaRiserva {
                vaAllaRiserva = Int64(atomiDellaRiserva) * Scalato.fattore < quota.grezzo * Int64(totaleInArmi)
            }
            if vaAllaRiserva {
                // La riserva conta tutto ciò che il regno tiene in patria in armi, quando arrivi.
                atomiDellaRiserva += leva.atomi
                formazioniDellaRiserva += 1
            } else if let debole = fronti.min(by: { (atomi[$0] ?? 0) < (atomi[$1] ?? 0) }), leva.stagione == .primavera {
                // Chi va a un fronte va al più debole; nella consistenza di primavera entra soltanto la leva
                // di primavera.
                atomi[debole, default: 0] += leva.atomi
                formazioni[debole, default: 0] += 1
            }
        }
        atomi[Notizia.riserva] = atomiDellaRiserva
        formazioni[Notizia.riserva] = formazioniDellaRiserva
        var v: [Violazione] = []
        for notizia in notizie {
            guard let veri = atomi[notizia.fronte], let vere = formazioni[notizia.fronte] else {
                v.append(.notiziaFalsa(notizia.fronte)); continue
            }
            if !notizia.misura.contiene(veri) || !(notizia.unita?.contiene(vere) ?? true) {
                v.append(.notiziaFalsa(notizia.fronte))
            }
            if notizia.misura.ampiezza < 1 || (notizia.unita?.ampiezza ?? 1) < 1 { v.append(.notiziaCerta(notizia.fronte)) }
        }
        return v
    }

    /// Che cosa è accaduto fra i due stati: la sonda non lo deduce, glielo dice chi ha fatto il passo.
    public enum Passo: Sendable {
        case aperturaDellaCampagna
        case rientroDallaCampagna(EsitoCampagna)
        /// L'arrivo dell'inverno, con l'entrata che l'evento dichiara e i valori del mantenimento.
        case arrivoDellInverno(entrata: Riserve, mantenimento: ValoriMantenimento)
        /// Una spesa, con il costo che l'evento dichiara, la durata della voce e quante stazioni
        /// vale una stagione.
        case spesa(costo: Riserve, durata: Int, stazioniPerStagione: Int)
        case stazioneSuccessiva
        /// La primavera, con la quota di riporto e l'entrata dell'anno che vale per il tetto.
        case primavera(quotaRiporto: Scalato, entrata: Riserve)
        /// La scelta di chi parte: l'unità e dove va.
        case destinazione(unita: IdentificatoreDati, alFronte: Bool)
        /// L'apertura di un fronte su un territorio, alla giornata data (progetto d'insieme §4.3.1; incarico 38).
        case aperturaDelFronte(territorio: IdentificatoreDati, giorno: Int)
        /// La chiamata dalla patria di un'unità su un fronte aperto (progetto d'insieme §5.2).
        case chiamata(unita: IdentificatoreDati, fronte: IdentificatoreDati)
        /// L'acquisto di scorte e derrate, fuori dall'inverno (01 §5.6.5.2; incarico 40).
        case acquistoDiScorte
    }

    /// Le formazioni senza il fronte su cui sono: ciò che di esse non cambia quando partono o sono chiamate.
    static func senzaFronte(_ forze: ForzeDelRegno) -> [FormazioneDelRegno] {
        forze.formazioni.map { formazione in
            var nuda = formazione
            nuda.fronte = nil
            return nuda
        }
    }

    /// Vero se l'esito è una vittoria di quella parte che decide il fronte, ricontato qui: per presa, per
    /// annientamento, o — per chi difende — perché l'altra parte ha richiamato l'esercito (01 §5.18.2).
    static func decide(_ esito: EsitoCampagna, per parte: Parte) -> Bool {
        guard esito.vincitore == parte else { return false }
        switch esito.modo {
        case .presa, .annientamento, .richiamo: return true
        case .inverno: return false
        }
    }

    /// Quanti atomi contano le forze: la misura con cui si confronta partenza e rientro. Qui, e non
    /// nel regno comune, perché è della modalità a sciami.
    static func atomi(_ forze: ForzeDelRegno) -> Int {
        forze.formazioni.reduce(0) { $0 + $1.atomiTotali }
    }

    /// La quota annua di mantenimento, ricalcolata qui con la sola aritmetica dei documenti: per
    /// ogni reparto gli atomi per la quota, troncata, mai sotto il minimo (01 §4.14.1.1, 00 §13.5–13.6).
    static func quota(_ forze: ForzeDelRegno, _ valori: ValoriMantenimento) -> Int {
        var totale = 0
        for formazione in forze.formazioni {
            for reparto in formazione.composizione {
                totale += max(valori.quotaMinima, Int((Int64(reparto.atomi) * valori.quotaPerMisura.grezzo) / Scalato.fattore))
            }
        }
        return totale
    }

    /// I reparti di tutte le formazioni, come multinsieme: per dire che cosa manca fra due stati.
    static func reparti(_ forze: ForzeDelRegno) -> [Reparto: Int] {
        var conto: [Reparto: Int] = [:]
        for formazione in forze.formazioni {
            for reparto in formazione.composizione { conto[reparto, default: 0] += 1 }
        }
        return conto
    }

    /// `valori` sono quelli del regno, per le regole del mondo (incarico 38): quando dichiarano il mondo la
    /// sonda controlla anche i fronti dell'anno, i territori e l'entrata che ne discende. Senza, controlla il
    /// regno con una campagna per anno, com'era.
    public func controlla(prima: StatoRegno, dopo: StatoRegno, passo: Passo,
                          giornateOperative: Int, valori: ValoriRegno? = nil) -> [Violazione] {
        var v: [Violazione] = []
        let mondo = valori?.mondo
        for risorsa in Risorsa.allCases where dopo.riserve[risorsa] < 0 { v.append(.saldoNegativo(risorsa)) }
        if let stazione = dopo.momento.stazione,
           !(1...MomentoDellAnno.stazioniInvernali).contains(stazione) { v.append(.stazioneFuoriPasso) }
        // I nomi sono unici, in ogni momento (01 §5.6.0.4).
        let nomiDopo = dopo.forze.formazioni.map(\.nome)
        if Set(nomiDopo).count != nomiDopo.count { v.append(.nomeDuplicato) }
        // Chi è su un fronte è su un fronte APERTO, in ogni momento; e d'inverno nessuno è su un fronte.
        let apertiDopo = Set(dopo.frontiAperti.map(\.territorio))
        if dopo.forze.formazioni.contains(where: { $0.fronte.map { !apertiDopo.contains($0) } ?? false }) {
            v.append(.formazioneSuUnFronteChiuso)
        }

        // Le scorte dell'anno (incarico 40) cambiano soltanto comprandone, e l'inverno le azzera.
        switch passo {
        case .acquistoDiScorte: break
        case .arrivoDellInverno: if dopo.scorteComprate != nil { v.append(.scorteFuoriRegola) }
        default: if dopo.scorteComprate != prima.scorteComprate { v.append(.scorteFuoriRegola) }
        }
        // LE ACQUISIZIONI (01 §2.6; incarico 41) si compiono soltanto con la primavera, e sono quelle di prima più quelle
        // ordinate in questo inverno: nessuna si perde, nessuna arriva senza essere stata pagata, nessuna due volte.
        // Il regno che ha preso il posto di uno vinto comincia con le sue (incarico 42): non si confronta con quello di prima.
        let inFila = (dopo.edizione ?? 1) >= 2
        let loStesso = prima.regnoAvversario?.identificatore == dopo.regnoAvversario?.identificatore
        for (prima, dopo) in [(prima, dopo)] + zip([loStesso ? prima.regnoAvversario?.regno : nil].compactMap { $0 },
                                                   [loStesso ? dopo.regnoAvversario?.regno : nil].compactMap { $0 }) {
            var attese = prima.acquisizioni ?? []
            if case .primavera = passo {
                attese += prima.lavori.compactMap { if case .acquisisce(let quale) = $0.effetto.specie { return quale } else { return nil } }
            }
            if (dopo.acquisizioni ?? []) != attese || Set(attese).count != attese.count { v.append(.acquisizioneFuoriRegola) }
            // LA FASE (01 §2.6.2, §2.6.3; incarico 42): la soglia si ricontra qui, sulle acquisizioni della fase di prima.
            var fase = prima.fase
            if case .primavera = passo, inFila, let soglia = valori?.acquisizioni?.soglia {
                let sue = (valori?.acquisizioni?.elenco ?? []).filter { attese.contains($0.identificatore) && $0.fase == prima.fase }
                var ambiti = Set<AmbitoDiAvanzamento>()
                for acquisizione in sue { ambiti.insert(acquisizione.ambito) }
                if prima.fase == .arcaica, sue.count >= soglia.acquisizioni, ambiti.count >= soglia.ambiti { fase = .antica }
            }
            if dopo.fase != fase { v.append(.faseFuoriRegola) }
            for lavoro in dopo.lavori {
                guard lavoro.effetto.specie == .recluta, let voce = valori?.voci.first(where: { $0.effetto == lavoro.effetto }),
                      let data = valori?.acquisizioni?.elenco.first(where: { $0.effetto == .levaNuova(voce: voce.identificatore) }) else { continue }
                if !(dopo.acquisizioni ?? []).contains(data.identificatore) { v.append(.faseFuoriRegola) }
            }
        }
        // LE OPERE (01 §5.14.2; incarico 42) sono del mondo: si compiono con la primavera, quelle del giocatore sui territori
        // che possiede e quelle dell'avversario sugli altri, una per territorio, e nessuna sparisce.
        var opere = prima.opere ?? []
        if case .primavera = passo {
            func ordinate(_ regno: StatoRegno?) -> [OperaCostruita] {
                (regno?.lavori ?? []).compactMap {
                    guard case .costruisce(let opera) = $0.effetto.specie, let bersaglio = $0.bersaglio else { return nil }
                    return OperaCostruita(opera: opera, territorio: bersaglio.unita)
                }
            }
            let mie = ordinate(prima), sue = ordinate(prima.regnoAvversario?.regno)
            let miei = Set(prima.territoriPresi ?? [])
            if !mie.allSatisfy({ miei.contains($0.territorio) }) || sue.contains(where: { miei.contains($0.territorio) }) { v.append(.operaFuoriRegola) }
            opere += mie + sue
        }
        if (dopo.opere ?? []) != opere || Set(opere).count != opere.count { v.append(.operaFuoriRegola) }
        // IL REGNO LONTANO (01 §14.6.3; incarico 43; RDA-262): in che cosa è forte si fissa una volta, nell'ambito in cui il
        // giocatore aveva meno acquisizioni, e non cambia più; e ciò che se ne sa non torna indietro.
        if let fissata = prima.specializzazione, dopo.specializzazione != fissata { v.append(.lontanoFuoriRegola) }
        if prima.specializzazione == nil, let fissata = dopo.specializzazione, let valori {
            func quante(_ ambito: AmbitoDiAvanzamento) -> Int {
                (dopo.acquisizioni ?? []).filter { quale in valori.acquisizioni?.elenco.contains { $0.identificatore == quale && $0.ambito == ambito } ?? false }.count
            }
            if AmbitoDiAvanzamento.allCases.contains(where: { quante($0) < quante(fissata) }) { v.append(.lontanoFuoriRegola) }
        }
        if let noto = prima.notoDelLontano, dopo.notoDelLontano == nil || (noto == .certa && dopo.notoDelLontano != .certa) { v.append(.lontanoFuoriRegola) }

        switch passo {
        case .aperturaDellaCampagna, .aperturaDelFronte:
            if dopo.anno != prima.anno { v.append(.annoFuoriPasso) }
            // Un fronte in più, e non d'inverno. Senza il mondo l'anno ha una campagna sola.
            if dopo.frontiDellAnno.count != prima.frontiDellAnno.count + 1 || dopo.momento.eInverno
                || Array(dopo.frontiDellAnno.prefix(prima.frontiDellAnno.count)) != prima.frontiDellAnno {
                v.append(.campagnaFuoriPasso)
            }
            if mondo == nil, prima.campagna != .nonAperta || dopo.campagna.fronteAperto == nil { v.append(.campagnaFuoriPasso) }
            let nuovo = dopo.frontiDellAnno.last
            if let mondo, let nuovo, let valori {
                // Le regole dell'apertura, ricontate qui (progetto d'insieme §4.3.1).
                let giaRaggiunta = prima.frontiDellAnno.reduce(1) { max($0, $1.esito.map { $0.giornate + 1 } ?? $1.giornoDiApertura) }
                let territorio = valori.fronti(dopo: prima.regniVinti ?? 0).first { $0.identificatore == nuovo.territorio }
                let siArriva = territorio.map { ($0.accesso ?? []).isEmpty || ($0.accesso ?? []).contains { (prima.territoriPresi ?? []).contains($0) } } ?? false
                if nuovo.attaccante != .giocatore || (prima.territoriPresi ?? []).contains(nuovo.territorio)
                    || prima.frontiDellAnno.contains(where: { $0.territorio == nuovo.territorio }) || !siArriva
                    || dopo.frontiAperti.count > mondo.frontiApertiMassimi
                    || nuovo.giornoDiApertura < giaRaggiunta || nuovo.giornoDiApertura > giornateOperative {
                    v.append(.fronteFuoriRegola)
                }
                if case .aperturaDelFronte(let voluto, let giorno) = passo,
                   voluto != nuovo.territorio || giorno != nuovo.giornoDiApertura { v.append(.fronteFuoriRegola) }
            }
            // Le forze sono quelle di prima: chi partiva è ora su quel fronte, e nient'altro è cambiato. Se il
            // territorio non aveva difesa nessuno è partito.
            if Self.senzaFronte(dopo.forze) != Self.senzaFronte(prima.forze) { v.append(.forzeCambiateFuoriTempo) }
            if let nuovo {
                let partiti = Set(dopo.forze.formazioni.filter { $0.fronte == nuovo.territorio }.map(\.nome))
                let attesi = nuovo.esito?.senzaDifesa == true ? [] : Set(prima.forze.formazioni
                    .filter { !$0.inPatria && $0.arrivo != .inverno && $0.fronte == nil }.map(\.nome))
                let altrove = dopo.forze.formazioni.filter { $0.fronte != nuovo.territorio }.map { [$0.nome, $0.fronte ?? ""] }
                    != prima.forze.formazioni.filter { !attesi.contains($0.nome) }.map { [$0.nome, $0.fronte ?? ""] }
                if partiti != attesi || altrove { v.append(.forzeCambiateFuoriTempo) }
            }
            if dopo.riserve != prima.riserve { v.append(contentsOf: Risorsa.allCases
                .filter { dopo.riserve[$0] != prima.riserve[$0] }.map { .spesaNonConservata($0) }) }

        case .chiamata(let unita, let fronte):
            if dopo.anno != prima.anno || dopo.momento != prima.momento { v.append(.annoFuoriPasso) }
            let chiamata = prima.forze.formazioni.first { $0.nome == unita }
            let attese = prima.forze.formazioni.map { formazione -> FormazioneDelRegno in
                var nuova = formazione
                if formazione.nome == unita { nuova.fronte = fronte }
                return nuova
            }
            if dopo.riserve != prima.riserve || dopo.lavori != prima.lavori || dopo.frontiDellAnno != prima.frontiDellAnno
                || dopo.forze.formazioni != attese || chiamata?.fronte != nil
                // Si chiama chi c'è: chi c'era già e, dall'incarico 39, la recluta pronta in primavera (RDA-224).
                || !(chiamata?.arrivo == nil || chiamata?.arrivo == .primavera)
                || !apertiDopo.contains(fronte) {
                v.append(.chiamataFuoriRegola)
            }

        case .rientroDallaCampagna(let esito):
            if dopo.anno != prima.anno { v.append(.annoFuoriPasso) }
            let aperto = prima.frontiDellAnno.first { $0.territorio == esito.fronte && $0.esito == nil }
            if aperto == nil || !dopo.frontiDellAnno.contains(where: { $0.territorio == esito.fronte && $0.esito == esito })
                || dopo.frontiDellAnno.count != prima.frontiDellAnno.count {
                v.append(.campagnaFuoriPasso)
            }
            if Self.atomi(dopo.forze) > Self.atomi(prima.forze) { v.append(.rientroMaggioreDellaPartenza) }
            // Chi non era su quel fronte resta identico; di chi vi era resta ciò che il fronte restituisce,
            // e nient'altro. Chi rientra è di nuovo in patria; e vi è tenuto, se lo era quando è stato chiamato.
            let rimaste = prima.forze.formazioni.filter { $0.fronte != esito.fronte }
            for formazione in rimaste where !dopo.forze.formazioni.contains(formazione) {
                v.append(.formazioneInPatriaCambiata)
            }
            func spoglia(_ formazione: FormazioneDelRegno) -> FormazioneDelRegno {
                FormazioneDelRegno(nome: formazione.nome, categoria: formazione.categoria,
                                   composizione: formazione.composizione, arrivo: formazione.arrivo)
            }
            let tornate = dopo.forze.formazioni.filter { !rimaste.contains($0) }
            if Set(tornate.map(spoglia)) != Set(esito.superstiti.formazioni.map(spoglia))
                || tornate.contains(where: { $0.fronte != nil })
                || dopo.forze.formazioni.count != rimaste.count + esito.superstiti.formazioni.count {
                v.append(.forzeCambiateFuoriTempo)
            }
            for tornata in tornate {
                let era = prima.forze.formazioni.first { $0.nome == tornata.nome }
                let superstite = esito.superstiti.formazioni.first { $0.nome == tornata.nome }
                if tornata.inPatria != ((era?.inPatria ?? false) || (superstite?.inPatria ?? false)) {
                    v.append(.formazioneInPatriaCambiata)
                }
            }
            // Le giornate dell'esito stanno fra quella con cui il fronte si è aperto e l'ultima dell'anno.
            if let aperto, esito.giornate < aperto.giornoDiApertura { v.append(.esitoIncoerente) }
            // Le formazioni che c'erano e che ci sono ancora conservano l'ordine in cui il regno le
            // teneva: è l'ordine in cui il giocatore le legge e in cui partono.
            let noti = Set(prima.forze.formazioni.map(\.nome))
            let sopravvissuti = Set(nomiDopo)
            if nomiDopo.filter({ noti.contains($0) })
                != prima.forze.formazioni.map(\.nome).filter({ sopravvissuti.contains($0) }) {
                v.append(.nomeNonConservato)
            }
            switch esito.modo {
            case .inverno:
                if esito.vincitore != nil || esito.giornate != giornateOperative { v.append(.esitoIncoerente) }
            case .annientamento, .presa:
                if esito.vincitore == nil || !(1...giornateOperative).contains(esito.giornate) {
                    v.append(.esitoIncoerente)
                }
            case .richiamo:
                // Il richiamo è di chi si ritira, e conta come perduto (01 §5.18.2): del giocatore, oppure — sul solo
                // fronte che ha aperto lui — del governo avversario (incarico 40).
                let contrattacco = prima.frontiDellAnno.contains { $0.territorio == esito.fronte && $0.attaccante == .avversario }
                let chiPuoVincere: Set<Parte?> = contrattacco ? [.avversario, .giocatore] : [.avversario]
                if !chiPuoVincere.contains(esito.vincitore) || !(1...giornateOperative).contains(esito.giornate) {
                    v.append(.esitoIncoerente)
                }
            }

        case .arrivoDellInverno(let entrata, let mantenimento):
            if dopo.anno != prima.anno { v.append(.annoFuoriPasso) }
            if prima.momento.eInverno || dopo.momento.stazione != 1 { v.append(.stazioneFuoriPasso) }
            if !prima.frontiAperti.isEmpty || dopo.frontiDellAnno != prima.frontiDellAnno { v.append(.campagnaFuoriPasso) }
            if mondo != nil, let valori {
                // I TERRITORI (progetto d'insieme §4.4), ricontati qui sui fronti dell'anno: chi attaccava e ha
                // deciso il fronte ha il territorio; presa la capitale, tutti.
                var attesi = prima.territoriPresi ?? []
                for fronte in prima.frontiDellAnno {
                    guard let esito = fronte.esito, Self.decide(esito, per: fronte.attaccante) else { continue }
                    if fronte.attaccante == .giocatore {
                        if !attesi.contains(fronte.territorio) { attesi.append(fronte.territorio) }
                    } else {
                        attesi.removeAll { $0 == fronte.territorio }
                    }
                }
                // La capitale del regno con cui si confina; presa quella sono del giocatore tutti i territori che conosce, e con
                // l'inverno confina col regno seguente, se ce n'è uno (incarico 42; RDA-253).
                let vinti = prima.regniVinti ?? 0
                let capitale = valori.frontiDelRegno(dopo: vinti).first { $0.genere == .capitale }?.identificatore
                let caduta = (capitale.map(attesi.contains) ?? false) && prima.regnoAvversario?.vinto != true
                // Chi ha perduto la patria perde il territorio preso per ultimo (incarico 43; RDA-261), se un regno c'è ancora.
                let laPatria = prima.frontiDellAnno.contains {
                    $0.territorio == FronteDellaPatria.identificatore && ($0.esito.map { Self.decide($0, per: .avversario) } ?? false)
                }
                if laPatria, !(capitale.map(attesi.contains) ?? false), !attesi.isEmpty { attesi.removeLast() }
                if caduta { attesi = valori.fronti(dopo: vinti).map(\.identificatore) }
                let vintoIlRegno = caduta || prima.regnoAvversario?.vinto == true
                // Il regno lontano confina soltanto dalla terza edizione delle regole del regno (incarico 43).
                let prossimo = vintoIlRegno && vinti < valori.altriRegni.count
                    && (valori.altriRegni[vinti].specializzazione == nil || (prima.edizione ?? 1) >= 3)
                    ? valori.altriRegni[vinti].identificatore : nil
                if let prossimo {
                    if dopo.regniVinti != vinti + 1 || dopo.regnoAvversario?.identificatore != prossimo || dopo.regnoAvversario?.vinto == true {
                        v.append(.territoriFuoriRegola)
                    }
                } else if dopo.regniVinti != prima.regniVinti { v.append(.territoriFuoriRegola) }
                if Set(attesi) != Set(dopo.territoriPresi ?? []) || (dopo.territoriPresi ?? []).count != Set(dopo.territoriPresi ?? []).count
                    || (caduta && prossimo == nil && dopo.regnoAvversario != nil && dopo.regnoAvversario?.vinto != true) {
                    v.append(.territoriFuoriRegola)
                }
                // L'ENTRATA (01 §5.5.1.6.1): la rendita della patria e dei territori di ADESSO, più un premio per
                // ogni battaglia vinta sui fronti dell'anno; troncamento per difetto (00 §13.5).
                for risorsa in Risorsa.allCases {
                    let base = Int64(valori.renditaAnnua[risorsa.rawValue] ?? 0)
                    var attesa = base
                    for territorio in dopo.territoriPresi ?? [] {
                        attesa += Int64(valori.tuttiIFronti.first { $0.identificatore == territorio }?.rendita?[risorsa.rawValue] ?? 0)
                    }
                    for fronte in prima.frontiDellAnno {
                        attesa += (valori.premioBattagliaVinta.grezzo * base * Int64(fronte.esito?.battaglieVinte ?? 0)) / Scalato.fattore
                    }
                    if Int64(entrata[risorsa]) != attesa { v.append(.entrataFuoriRegola); break }
                }
            }
            // Il bilancio dell'inizio dell'inverno, risorsa per risorsa. Per ciò che il mantenimento
            // non tocca — tutto fuorché il denaro (01 §4.14.1.1) — il saldo è quello di prima più
            // l'entrata, e un prelievo dichiarato su una di quelle risorse è già una violazione. Per
            // il denaro il saldo è quello di prima più l'entrata meno il prelievo dichiarato.
            for risorsa in Risorsa.allCases {
                if risorsa == .denaro {
                    if dopo.riserve[risorsa] != prima.riserve[risorsa] + entrata[risorsa] - dopo.mantenimento[risorsa] {
                        v.append(.mantenimentoNonConservato(risorsa))
                    }
                } else if dopo.mantenimento[risorsa] != 0 {
                    v.append(.mantenimentoNonConservato(risorsa))
                } else if dopo.riserve[risorsa] != prima.riserve[risorsa] + entrata[risorsa] {
                    v.append(.entrataNonConservata(risorsa))
                }
            }
            if dopo.mantenimento[.denaro] != Self.quota(dopo.forze, mantenimento) { v.append(.mantenimentoErrato) }
            // Ciò che è stato sciolto: soltanto se il denaro non bastava alla quota di tutti; gli
            // atomi tornano; e nessun reparto rimasto è stato reclutato dopo uno di quelli sciolti.
            let scioltiAtomi = dopo.sciolti.reduce(0) { $0 + $1.reparto.atomi }
            if Self.atomi(dopo.forze) != Self.atomi(prima.forze) - scioltiAtomi { v.append(.scioltoSenzaNecessita) }
            let disponibile = prima.riserve[.denaro] + entrata[.denaro]
            // I gruppi che non formano uno sciame confluiscono in un altro prima del mantenimento (incarico 44; RDA-272):
            // stessi uomini, in meno gruppi, e nessuno di più.
            var attese = prima.forze
            if (dopo.edizione ?? 1) >= 4, let assetti = valori?.assetti {
                attese = prima.forze.conGliArriviGiunti().accorpandoIPochi(assetti: assetti).forze
            }
            if !dopo.sciolti.isEmpty, Self.quota(attese, mantenimento) <= disponibile {
                v.append(.scioltoSenzaNecessita)
            }
            if dopo.sciolti.isEmpty, dopo.forze.formazioni.map(\.composizione) != attese.formazioni.map(\.composizione) {
                v.append(.forzeCambiateFuoriTempo)
            }
            if let piuAnziano = dopo.sciolti.map({ $0.reparto.leva ?? 0 }).min() {
                let rimasti = dopo.forze.formazioni.flatMap(\.composizione).map { $0.leva ?? 0 }
                if let piuRecente = rimasti.max(), piuRecente > piuAnziano { v.append(.scioltoFuoriOrdine) }
            }
            // D'inverno nessuna formazione è ancora in arrivo: sono tutte in patria.
            if dopo.forze.formazioni.contains(where: { $0.arrivo != nil }) { v.append(.forzeCambiateFuoriTempo) }

        case .spesa(let costo, let durata, let stazioniPerStagione):
            if dopo.anno != prima.anno { v.append(.annoFuoriPasso) }
            if dopo.momento != prima.momento { v.append(.stazioneFuoriPasso) }
            if dopo.forze != prima.forze { v.append(.forzeCambiateFuoriTempo) }
            if dopo.lavori.count != prima.lavori.count + 1 { v.append(.lavoriFuoriTempo) }
            for risorsa in Risorsa.allCases where dopo.riserve[risorsa] != prima.riserve[risorsa] - costo[risorsa] {
                v.append(.spesaNonConservata(risorsa))
            }
            // Quando sarà pronto, ricalcolato qui: la stazione più la durata, misurate sull'inverno
            // di quattro stazioni e sulle stagioni che ne valgono ciascuna quante i valori dicono.
            if let lavoro = dopo.lavori.last, let stazione = prima.momento.stazione {
                let compiuto = stazione + durata
                let primavera = MomentoDellAnno.stazioniInvernali + 1
                let attesa: Stagione
                if compiuto <= primavera { attesa = .primavera }
                else if compiuto <= primavera + stazioniPerStagione { attesa = .estate }
                else if compiuto <= primavera + 2 * stazioniPerStagione { attesa = .autunno }
                else { attesa = .inverno }
                if lavoro.pronto != attesa || lavoro.stazione != stazione { v.append(.prontoFuoriRegola) }
            }

        case .stazioneSuccessiva:
            if dopo.anno != prima.anno { v.append(.annoFuoriPasso) }
            if let p = prima.momento.stazione, dopo.momento.stazione != p + 1 { v.append(.stazioneFuoriPasso) }
            if dopo.forze != prima.forze { v.append(.forzeCambiateFuoriTempo) }
            if dopo.lavori != prima.lavori { v.append(.lavoriFuoriTempo) }
            if dopo.riserve != prima.riserve { v.append(contentsOf: Risorsa.allCases
                .filter { dopo.riserve[$0] != prima.riserve[$0] }.map { .spesaNonConservata($0) }) }

        case .primavera(let quotaRiporto, let entrata):
            /// Sulla patria (incarico 43; RDA-261) marcia il primo regno se non ha perduto nulla, dall'anno dei valori; un altro
            /// se la sua dottrina la nomina e non ha perduto nulla dei suoi.
            func siMarciaSullaPatria(_ territorio: IdentificatoreDati, _ stato: StatoRegno) -> Bool {
                guard territorio == FronteDellaPatria.identificatore, let valori, let patria = valori.patria, (stato.edizione ?? 1) >= 3 else { return false }
                let suoi = Set(valori.frontiDelRegno(dopo: stato.regniVinti ?? 0).map(\.identificatore))
                guard suoi.isDisjoint(with: stato.territoriPresi ?? []) else { return false }
                return valori.altroRegno(stato.regnoAvversario?.identificatore).map { $0.attacca.contains(territorio) } ?? (stato.anno >= patria.dallAnno)
            }
            if dopo.anno != prima.anno + 1 { v.append(.annoFuoriPasso) }
            if prima.momento.stazione != MomentoDellAnno.stazioniInvernali || dopo.momento.eInverno {
                v.append(.stazioneFuoriPasso)
            }
            // Con la primavera l'anno non ha fronti; col mondo ne può avere uno, che l'avversario ha appena
            // aperto contro un territorio del regno (progetto d'insieme §5.2): alla prima giornata, ancora aperto.
            if mondo == nil {
                if dopo.campagna != .nonAperta { v.append(.campagnaFuoriPasso) }
            } else if dopo.frontiDellAnno.count > 1 || dopo.frontiDellAnno.contains(where: {
                $0.attaccante != .avversario || $0.giornoDiApertura != 1 || $0.esito != nil
                    || !((dopo.territoriPresi ?? []).contains($0.territorio) || siMarciaSullaPatria($0.territorio, dopo)) }) {
                v.append(.fronteFuoriRegola)
            }
            if !dopo.lavori.isEmpty { v.append(.lavoriFuoriTempo) }
            for risorsa in Risorsa.allCases {
                // La quota dell'entrata, ricalcolata qui con la sola aritmetica dei documenti:
                // troncamento per difetto (00 §13.5).
                // Un'acquisizione può lasciarne di più, di una risorsa (incarico 42): quella che il regno aveva già.
                var quota = quotaRiporto
                for acquisizione in valori?.acquisizioni?.elenco ?? [] where (prima.acquisizioni ?? []).contains(acquisizione.identificatore) {
                    if case .riporto(let quale, let parte) = acquisizione.effetto, quale == risorsa, parte > quota { quota = parte }
                }
                let tetto = Int(quota.applicato(a: Int64(entrata[risorsa])))
                if dopo.riserve[risorsa] > tetto { v.append(.riportoOltreLaQuota(risorsa)) }
                if dopo.riserve[risorsa] > prima.riserve[risorsa] { v.append(.riportoCheAggiunge(risorsa)) }
            }
            // Le reclute: al più una formazione in più per ciascuna stagione in cui una leva matura
            // (nessuna, se i nomi sono finiti e le reclute confluiscono); e gli atomi di prima più
            // quelli che le leve dichiaravano.
            let leve = prima.lavori.filter { $0.effetto.specie == .recluta }
            let stagioni = Set(leve.map(\.pronto)).count
            let atomiAttesi = Self.atomi(prima.forze) + leve.reduce(0) { $0 + ($1.effetto.misuraPropria ?? 0) }
            let prime = prima.forze.formazioni.count, dopoConto = dopo.forze.formazioni.count
            if dopoConto < prime || dopoConto > prime + stagioni || Self.atomi(dopo.forze) != atomiAttesi {
                v.append(.recluteNonArrivate)
            }
            // Le formazioni che c'erano restano al loro posto, col loro nome.
            if Array(nomiDopo.prefix(prime)) != prima.forze.formazioni.map(\.nome) { v.append(.nomeNonConservato) }
            // I miglioramenti (01 §4.13, §4.14): un reparto che ne portava uno lo conserva se e solo
            // se una voce di mantenimento di questo inverno lo indicava; uno che non ne portava lo
            // riceve se e solo se una voce di miglioramento lo indicava.
            for (f, formazione) in prima.forze.formazioni.enumerated() where f < dopoConto {
                let nuova = dopo.forze.formazioni[f]
                for (r, reparto) in formazione.composizione.enumerated() where r < nuova.composizione.count {
                    let bersaglio = BersaglioMilitare(unita: formazione.nome, elemento: r)
                    let lavoro = prima.lavori.first { $0.bersaglio == bersaglio }
                    let atteso: IdentificatoreDati?
                    switch lavoro?.effetto.specie {
                    case .migliora(let chiave): atteso = reparto.miglioramento ?? chiave
                    case .mantiene: atteso = reparto.miglioramento
                    case .recluta, .acquisisce, .costruisce, nil: atteso = nil
                    }
                    if nuova.composizione[r].miglioramento != atteso { v.append(.miglioramentoFuoriRegola) }
                }
            }

        case .acquistoDiScorte:
            // Il costo si rifà qui: per ciascuna risorsa il peso per la misura delle forze in armi e per la base, per
            // difetto, mai sotto il minimo. Nient'altro del regno cambia.
            var attese = prima.riserve
            if let scorte = valori?.scorte {
                for risorsa in Risorsa.allCases {
                    guard let peso = scorte.pesi[risorsa.rawValue] else { continue }
                    let pieno = Int64(prima.forze.consistenzaInArmi.misura) * Int64(valori?.baseLeva[risorsa.rawValue] ?? 0)
                    attese[risorsa] -= max(Int(peso.applicato(a: pieno)), valori?.costoMinimo ?? 1)
                }
                if (dopo.scorteComprate ?? 0) > scorte.massimoPerAnno { v.append(.scorteFuoriRegola) }
            } else {
                v.append(.scorteFuoriRegola)
            }
            var resto = dopo
            resto.riserve = prima.riserve
            resto.scorteComprate = prima.scorteComprate
            if prima.momento.eInverno || dopo.scorteComprate != (prima.scorteComprate ?? 0) + 1
                || dopo.riserve != attese || resto != prima { v.append(.scorteFuoriRegola) }

        case .destinazione(let unita, let alFronte):
            if dopo.anno != prima.anno || dopo.momento != prima.momento { v.append(.annoFuoriPasso) }
            if dopo.riserve != prima.riserve || dopo.lavori != prima.lavori || dopo.campagna != prima.campagna {
                v.append(.destinazioneFuoriRegola)
            }
            let attese = prima.forze.formazioni.map { formazione -> FormazioneDelRegno in
                var nuova = formazione
                if formazione.nome == unita { nuova.inPatria = !alFronte }
                return nuova
            }
            if dopo.forze.formazioni != attese { v.append(.destinazioneFuoriRegola) }
        }
        return v
    }
}

/// Il BANCO DEL REGNO (incarico 30): anni interi giocati senza interfaccia, per misurare e per
/// sorvegliare. Ogni anno apre la campagna su un fronte, la gioca fino alla sua conclusione con lo
/// strumento della frequenza delle battaglie — le stesse due condotte del giocatore, lo stesso
/// avversario, le stesse battaglie al banco —, ne porta l'esito in patria, passa l'inverno ordinando
/// leve e arriva alla primavera. A ogni passo interroga la sonda degli invarianti del regno, e a ogni
/// passo della campagna quella della campagna.
///
/// Non contiene regole: ogni esito viene dai due Motori. Ciò che aggiunge è la condotta del
/// giocatore in patria, la più semplice che usi tutto ciò che la patria offre (incarico 31): in
/// primavera, in una partita su tre, tiene in patria la formazione non armata negli anni pari e la
/// rimanda al fronte nei dispari; d'inverno, in ciascuna delle prime tre schermate, ordina una volta
/// ogni voce che può pagare — per le voci che agiscono su un reparto, sul primo che le ammette —, e
/// nella quarta continua finché ne resta una che si può pagare; poi prosegue fino alla primavera.
/// Così i lavori cadono in schermate diverse, e quelli lunghi ordinati tardi arrivano a campagna aperta.
public struct BancoRegno: Sendable {

    /// Un anno giocato: la riga dei dati grezzi.
    public struct Anno: Sendable, Codable {
        public let seme: UInt64
        public let condotta: MisuraFrequenzaBattaglie.Condotta
        public let anno: Int
        public let fronte: String
        /// «annientamento», «inverno», oppure «ferma» se la campagna non si è conclusa al banco.
        public let conclusione: String
        public let vincitore: String?
        public let giornate: Int
        public let battaglie: Int
        public let vinte: Int
        public let perse: Int
        /// Le battaglie vinte e perse senza che nessuna delle due parti perdesse un atomo (incarico 32).
        public let vinteSenzaPerdite: Int
        public let perseSenzaPerdite: Int
        /// Le battaglie concluse perché l'avversario è uscito da uno stallo ritirandosi (incarico 33).
        public let uscitePerStallo: Int
        /// Le battaglie concluse senza che nessuna delle due parti togliesse un punto vita all'altra.
        public let senzaColpi: Int
        public let atomiPartiti: Int
        public let atomiRientrati: Int
        public let formazioniPartite: Int
        public let formazioniRientrate: Int
        public let entrata: [String: Int]
        public let leveOrdinate: Int
        public let atomiReclutati: Int
        /// Il denaro che il mantenimento ha prelevato all'inizio dell'inverno, e i reparti sciolti.
        public let mantenimento: Int
        public let repartiSciolti: Int
        /// I miglioramenti e i mantenimenti di miglioramenti ordinati nell'inverno.
        public let miglioramentiOrdinati: Int
        public let mantenimentiOrdinati: Int
        /// Le formazioni di reclute che la primavera ha formato, e quante arrivano a campagna aperta.
        public let formazioniDiReclute: Int
        public let arriviACampagnaAperta: Int
        /// Le formazioni che il giocatore ha tenuto in patria durante la campagna dell'anno.
        public let tenuteInPatria: Int
        public let riportato: [String: Int]
        public let violazioni: [String]
        public let motivoFerma: String?
        /// Le proposte della condotta avversaria che il Motore ha respinto durante la campagna
        /// dell'anno, e la prima (`MisuraFrequenzaBattaglie.Partita`).
        public let proposteAvversarieRespinte: Int
        public let primaPropostaRespinta: String?
        /// Com'era la battaglia che non si è conclusa e ha fermato la campagna dell'anno (incarico 32);
        /// nulla, e omesso dalla riga, quando la campagna si è conclusa.
        public var diagnosi: DiagnosiBattaglia?
        /// I REGNI AVVERSARI nell'anno (incarico 33); nulli, e omessi dalla riga, nel banco senza avversari.
        public var avversari: AvversariDellAnno?
        /// LE NOTIZIE dell'inverno dell'anno, misurate contro ciò che la primavera ha poi mostrato.
        public var notizie: [NotiziaMisurata]? = nil
        /// I SUPERSTITI RIENTRATI IN PATRIA nell'anno (01 §4.10.2; incarico 34): nulli, e omessi dalla riga,
        /// negli anni in cui nessun gruppo ha lasciato il fronte perché non formava più uno sciame.
        public var rientratiInPatria: RientratiDellAnno? = nil
        /// CHI HA CERCATO le battaglie della campagna dell'anno, e le giornate passate fronte a fronte e senza
        /// provviste (incarico 35; `MisuraFrequenzaBattaglie.Partita`).
        public var cercateDalGiocatore = 0
        public var cercateDallAvversario = 0
        public var cercateDaEntrambi = 0
        public var giornateFronteAFronte = 0
        public var giornateSenzaProvviste = 0
        enum CodingKeys: String, CodingKey {
            case seme, condotta, anno, fronte, conclusione, vincitore, giornate, battaglie, vinte, perse, diagnosi
            case cercateDalGiocatore = "cercate_dal_giocatore"
            case cercateDallAvversario = "cercate_dall_avversario"
            case cercateDaEntrambi = "cercate_da_entrambi"
            case giornateFronteAFronte = "giornate_fronte_a_fronte"
            case giornateSenzaProvviste = "giornate_senza_provviste"
            // Le notizie misurate non entrano nella riga dell'anno — sono settantacinque per anno —: il
            // rapporto ne dà gli aggregati e un campione a parte.
            case avversari
            case rientratiInPatria = "rientrati_in_patria"
            case vinteSenzaPerdite = "vinte_senza_perdite"
            case perseSenzaPerdite = "perse_senza_perdite"
            case uscitePerStallo = "uscite_per_stallo"
            case senzaColpi = "senza_colpi"
            case atomiPartiti = "atomi_partiti"
            case atomiRientrati = "atomi_rientrati"
            case formazioniPartite = "formazioni_partite"
            case formazioniRientrate = "formazioni_rientrate"
            case entrata
            case leveOrdinate = "leve_ordinate"
            case atomiReclutati = "atomi_reclutati"
            case mantenimento
            case repartiSciolti = "reparti_sciolti"
            case miglioramentiOrdinati = "miglioramenti_ordinati"
            case mantenimentiOrdinati = "mantenimenti_ordinati"
            case formazioniDiReclute = "formazioni_di_reclute"
            case arriviACampagnaAperta = "arrivi_a_campagna_aperta"
            case tenuteInPatria = "tenute_in_patria"
            case riportato, violazioni
            case motivoFerma = "motivo_ferma"
            case proposteAvversarieRespinte = "proposte_avversarie_respinte"
            case primaPropostaRespinta = "prima_proposta_respinta"
        }
    }

    /// I gruppi che nell'anno hanno lasciato il fronte perché non formavano più uno sciame, e i loro uomini
    /// (01 §4.10.2; incarico 34): quanti del giocatore, con quanti atomi; quanti di quegli atomi sono ancora
    /// fra le forze alla primavera che segue, contati reparto per reparto nella formazione che li ha accolti
    /// — se il mantenimento ne scioglie, mancano —; e quanti atomi avversari sono rientrati nel loro regno.
    public struct RientratiDellAnno: Sendable, Codable {
        public let gruppi: Int
        public let atomi: Int
        public let atomiInPrimavera: Int
        public let gruppiAvversari: Int
        public let atomiAvversari: Int
        enum CodingKeys: String, CodingKey {
            case gruppi, atomi
            case atomiInPrimavera = "atomi_in_primavera"
            case gruppiAvversari = "gruppi_avversari"
            case atomiAvversari = "atomi_avversari"
        }
    }

    /// Una formazione e una specie senza il miglioramento (che può cambiare d'inverno): la chiave con cui si contano gli
    /// uomini rientrati dal rientro alla primavera seguente (incarico 34).
    struct ChiaveDellaSpecie: Hashable {
        let formazione: IdentificatoreDati
        let archetipo: IdentificatoreDati
        let leva: Int?
    }

    /// Che cosa il regno avversario ha avuto e fatto nell'anno (incarico 33).
    public struct AvversariDellAnno: Sendable, Codable {
        /// Gli atomi armati e le formazioni armate che il fronte dell'anno si è trovato davanti.
        public let atomiSulFronte: Int
        public let formazioniSulFronte: Int
        /// Gli atomi, di ogni categoria, che il regno avversario ha riavuto dalla campagna.
        public let atomiRientrati: Int
        /// Gli ordini che il governo ha dato nell'inverno.
        public let ordiniDelGoverno: Int
        /// Gli atomi armati del presidio di ciascun fronte alla primavera che segue.
        public let atomiInPrimavera: [String: Int]
        public let formazioniInPrimavera: [String: Int]
        /// Gli atomi in armi della riserva alla primavera che segue (progetto d'insieme §5.2; incarico 37):
        /// assenti dove il regno avversario non tiene una riserva.
        public var riservaInPrimavera: Int?
        enum CodingKeys: String, CodingKey {
            case riservaInPrimavera = "riserva_in_primavera"
            case atomiSulFronte = "atomi_sul_fronte"
            case formazioniSulFronte = "formazioni_sul_fronte"
            case atomiRientrati = "atomi_rientrati"
            case ordiniDelGoverno = "ordini_del_governo"
            case atomiInPrimavera = "atomi_in_primavera"
            case formazioniInPrimavera = "formazioni_in_primavera"
        }
    }

    /// UNA NOTIZIA MISURATA: l'intervallo che una notizia dichiara a un arrivo, e ciò che quel regno
    /// ha poi avuto davvero in primavera. `configurazione` dice con quali fattori è calcolata: quella
    /// GIOCATA è la notizia che il giocatore riceve; le altre quattro tengono la penetrazione e la
    /// conquista della partita e fissano la ricognizione e le torri, per misurarne l'effetto.
    public struct NotiziaMisurata: Sendable, Codable {
        public let fronte: String
        /// Vero se è il fronte su cui si è combattuto quell'anno.
        public let combattuto: Bool
        public let arrivo: Int
        public let configurazione: String
        public let punti: Int
        public let livello: Int
        public let minimo: Int
        public let massimo: Int
        public let unitaMinimo: Int?
        public let unitaMassimo: Int?
        /// Ciò che la notizia contava quando è partita: il presidio e le leve per la primavera.
        public let allora: Int
        /// Ciò che la primavera ha mostrato: gli atomi armati e le formazioni armate sul fronte.
        public var vero: Int
        public var unitaVere: Int
        enum CodingKeys: String, CodingKey {
            case fronte, combattuto, arrivo, configurazione, punti, livello, minimo, massimo, vero, allora
            case unitaMinimo = "unita_minimo"
            case unitaMassimo = "unita_massimo"
            case unitaVere = "unita_vere"
        }
    }

    /// Le configurazioni con cui si misurano le notizie: la ricognizione e le torri fissate.
    public static let configurazioniDelleNotizie: [(nome: String, ricognizione: Int, torri: Int)] = [
        ("senza_ricognizione_senza_torri", 0, 0), ("con_ricognizione", 1, 0),
        ("con_torri", 0, 2), ("con_ricognizione_e_torri", 1, 2),
    ]

    let motoreRegno: MotoreRegno
    let misura: MisuraFrequenzaBattaglie
    let valoriCampagna: ValoriCampagna
    let scenari: [String: ScenarioCampagna]
    let sonda = SondaInvariantiRegno()

    /// `conGliAvversari` falso dà il banco com'era fino alla build 33: nessun regno avversario, e ogni
    /// primavera le forze dello scenario del fronte. Serve a misurare che cosa il regno avversario cambia.
    public init(valoriRegno: ValoriRegno, motoreCampagna: MotoreCampagna, valoriCampagna: ValoriCampagna,
                scenari: [String: ScenarioCampagna], tatticoPari: Bool = false, conGliAvversari: Bool = true) {
        motoreRegno = MotoreRegno(valori: valoriRegno,
                                  fronti: conGliAvversari ? MotoreRegno.basiDeiFronti(di: valoriRegno) : [:])
        misura = MisuraFrequenzaBattaglie(motore: motoreCampagna, valoriCampagna: valoriCampagna, tatticoPari: tatticoPari)
        self.valoriCampagna = valoriCampagna
        self.scenari = scenari
    }

    public enum Errore: Error, Equatable {
        case fronteSenzaScenario(String)
    }

    /// Lo scenario di prova che fino alla build 35 dava a ciascun fronte la mappa e lo schieramento
    /// avversario: serve soltanto al banco senza regno avversario, che non ha altre forze nemiche.
    static let scenarioDiProva: [String: String] = [
        "guado": "campagna_piccola", "istmo": "campagna_media", "pianura_lunga": "campagna_grande",
    ]

    private func mappa(_ riserve: Riserve) -> [String: Int] {
        var m: [String: Int] = [:]
        for risorsa in Risorsa.allCases { m[risorsa.rawValue] = riserve[risorsa] }
        return m
    }

    /// Gioca `anni` anni dallo stato iniziale. Il fronte dell'anno ruota con il seme, sicché ogni
    /// partita li percorre tutti. Si ferma prima se una campagna non si conclude al banco, oppure se
    /// il regno resta senza forze e senza di che reclutarne.
    /// Il motivo con cui si registra fermo l'anno in cui il fronte aperto dall'avversario non si è concluso.
    static let contrattaccoFermo = "contrattacco_non_concluso"

    public func gioca(anni: Int, condotta: MisuraFrequenzaBattaglie.Condotta, seme: UInt64) throws -> [Anno] {
        var stato = try motoreRegno.statoIniziale()
        let giornateOperative = motoreRegno.valori.giornateOperative
        var giocati: [Anno] = []
        for _ in 0..<anni {
            var violazioni = Set<String>()
            var notizieDellInverno: [NotiziaMisurata] = []
            var ordiniDelGoverno = 0
            var fronteDellAnno = ""
            var atomiAvversariSulFronte = 0, formazioniAvversarieSulFronte = 0, atomiAvversariRientrati = 0
            /// Misura le notizie di un arrivo: quella giocata, e le quattro configurazioni. La
            /// ricognizione è «di quella campagna» e vale soltanto per il fronte dell'anno; le torri
            /// stanno su un fronte e valgono per ogni fronte (01 §5.14.6).
            func misuraLeNotizie(arrivo: Int, avversario: RegnoAvversario, tenuti: [IdentificatoreDati]) -> [NotiziaMisurata] {
                var misurate: [NotiziaMisurata] = []
                func misurata(_ notizia: Notizia, _ configurazione: String) -> NotiziaMisurata {
                    NotiziaMisurata(fronte: notizia.fronte, combattuto: notizia.fronte == fronteDellAnno,
                                    arrivo: arrivo, configurazione: configurazione, punti: notizia.punti,
                                    livello: notizia.livello, minimo: notizia.misura.minimo,
                                    massimo: notizia.misura.massimo, unitaMinimo: notizia.unita?.minimo,
                                    unitaMassimo: notizia.unita?.massimo,
                                    allora: motoreRegno.consistenzaNota(di: avversario, sul: notizia.fronte, territori: tenuti).misura,
                                    vero: -1, unitaVere: -1)
                }
                // Le notizie dicono i territori che il regno avversario tiene (progetto d'insieme §5.2; incarico 38).
                let fronti = tenuti
                var giocate: [Notizia] = []
                for fronte in fronti {
                    let giocata = motoreRegno.notizia(su: avversario, fronte: fronte, arrivo: arrivo, territori: tenuti, acquisite: stato.acquisizioni)
                    giocate.append(giocata)
                    misurate.append(misurata(giocata, "giocata"))
                    for configurazione in Self.configurazioniDelleNotizie {
                        var ipotetico = avversario
                        var conoscenza = avversario.conoscenza(del: fronte)
                        conoscenza.ricognizione = fronte == fronteDellAnno ? configurazione.ricognizione : 0
                        conoscenza.torri = configurazione.torri
                        ipotetico.conoscenza[fronte] = conoscenza
                        misurate.append(misurata(motoreRegno.notizia(su: ipotetico, fronte: fronte, arrivo: arrivo, territori: tenuti, acquisite: stato.acquisizioni),
                                                 configurazione.nome))
                    }
                }
                // Le notizie appena arrivate sono vere per lo stato che descrivono, e nessuna è certa.
                violazioni.formUnion(sonda.controllaLeNotizie(giocate, avversario: avversario, fronti: fronti,
                                                              quotaRiserva: motoreRegno.valori.avversari.quotaRiserva)
                    .map(SondaInvariantiRegno.codice(di:)))
                return misurate
            }
            func sorveglia(_ prima: StatoRegno, _ passo: SondaInvariantiRegno.Passo) {
                violazioni.formUnion(sonda.controlla(prima: prima, dopo: stato, passo: passo,
                                                     giornateOperative: giornateOperative, valori: motoreRegno.valori)
                    .map(SondaInvariantiRegno.codice(di:)))
            }
            /// Applica il comando del giocatore e poi, se ha aperto una schermata dell'inverno, gli ordini
            /// del governo avversario (A §5.3): il banco è a due governi. Fra le due cose misura le notizie
            /// appena arrivate, che dicono lo stato dell'avversario prima che ordini ancora.
            func applica(_ comando: ComandoRegno) -> [EventoRegno] {
                let primaDelComando = stato
                let (nuovo, eventi) = motoreRegno.applica(comando, stato: stato)
                stato = nuovo
                for evento in eventi {
                    guard case .notizieArrivate(let arrivo, _) = evento else { continue }
                    // Le notizie di primavera dicono l'avversario com'era prima che la primavera lo
                    // muovesse; le altre, com'è adesso.
                    let quando = arrivo == Notizia.arrivoDiPrimavera ? primaDelComando : stato
                    if let avversario = quando.regnoAvversario {
                        notizieDellInverno.append(contentsOf: misuraLeNotizie(
                            arrivo: arrivo, avversario: avversario,
                            tenuti: motoreRegno.territoriAvversari(quando).map(\.identificatore)))
                    }
                }
                if motoreRegno.apreUnaSchermata(comando, dopo: stato) {
                    let ordini = motoreRegno.ordiniDelGoverno(stato: stato)
                    for ordine in ordini { motoreRegno.applica(ordine, in: &stato) }
                    ordiniDelGoverno += ordini.count
                    violazioni.formUnion(sonda.controllaLeRiserveAvversarie(stato).map(SondaInvariantiRegno.codice(di:)))
                }
                return eventi
            }

            // 0. La scelta di chi parte: in una partita su tre la formazione non armata resta in
            // patria negli anni pari e torna al fronte nei dispari.
            if seme % 3 == 2, let nonArmata = stato.forze.formazioni.first(where: { $0.categoria.eNonArmata }) {
                let comando = ComandoRegno.destina(unita: nonArmata.nome, alFronte: stato.anno % 2 == 1)
                if motoreRegno.valida(comando, stato: stato).eValido {
                    let prima = stato
                    _ = applica(comando)
                    sorveglia(prima, .destinazione(unita: nonArmata.nome, alFronte: stato.anno % 2 == 1))
                }
            }
            let tenuteInPatria = stato.forze.formazioni.filter(\.inPatria).count
            let arriviACampagnaAperta = stato.forze.formazioni
                .filter { $0.parteConLaCampagna && ($0.arrivo == .estate || $0.arrivo == .autunno) }.count

            // 1. La campagna dell'anno, se il regno ha di che condurla.
            // Col mondo (incarico 38) il giro è sui territori che si possono attaccare adesso: i confini, e poi
            // ciò a cui si arriva da quelli presi. Se nessuno si può attaccare, il giro è su tutti, e l'anno
            // resta senza campagna.
            let attaccabili = motoreRegno.territoriAttaccabili(stato)
            let fronti = attaccabili.isEmpty ? motoreRegno.mondo(stato) : attaccabili
            let fronte = fronti[(stato.anno - 1 + Int(seme % UInt64(fronti.count))) % fronti.count]
            fronteDellAnno = fronte.identificatore
            let atomiPartiti = SondaInvariantiRegno.atomi(stato.forze)
            let formazioniPartite = stato.forze.formazioni.filter(\.parteConLaCampagna).count
            var esitoCampagna: EsitoCampagna?
            var conclusione = "nessuna"
            var battaglie = 0, vinte = 0, perse = 0, giornate = 0
            var vinteSenzaPerdite = 0, perseSenzaPerdite = 0, uscitePerStallo = 0, senzaColpi = 0
            var respinte = 0, primaRespinta: String?
            var cercate = (giocatore: 0, avversario: 0, entrambi: 0), fronteAFronte = 0, senzaProvviste = 0
            var repartiRientrati: [(formazione: IdentificatoreDati, reparto: Reparto)] = []
            var gruppiRientrati = 0, gruppiAvversariRientrati = 0, atomiAvversariRientratiInPatria = 0
            var dopoIlRientro: [ChiaveDellaSpecie: Int] = [:]
            if motoreRegno.valida(.apriCampagna(fronte: fronte.identificatore), stato: stato).eValido {
                // La base del fronte: la sua mappa (incarico 36). Nel banco SENZA regno avversario le forze
                // nemiche non le dà nessuno: valgono allora quelle dello scenario di prova che fino alla
                // build 35 era lo scenario di quel fronte.
                let base: ScenarioCampagna
                if stato.regnoAvversario == nil {
                    guard let chiave = Self.scenarioDiProva[fronte.identificatore], let diProva = scenari[chiave] else {
                        throw Errore.fronteSenzaScenario(fronte.identificatore)
                    }
                    base = diProva
                } else {
                    base = MotoreRegno.base(del: fronte)
                }
                var prima = stato
                _ = applica(.apriCampagna(fronte: fronte.identificatore))
                sorveglia(prima, .aperturaDellaCampagna)
                // Ciò che il regno avversario di quel fronte manda in campo (RDA-163), contato qui per
                // conto proprio: deve essere ciò che lo scenario porta, atomo per atomo.
                let avversarie = stato.regnoAvversario?.forze(sul: fronte.identificatore)
                // Lo scenario è quello che il gioco costruisce (incarico 37): l'edizione delle regole, l'ufficiale
                // del fronte e la riserva che il governo avversario chiama, dove i valori li dichiarano.
                let scenario = try PonteRegnoCampagna.scenario(delFronte: base, fronte: fronte.identificatore,
                                                               regno: stato, valoriRegno: motoreRegno.valori,
                                                               valori: valoriCampagna)
                if let avversarie {
                    violazioni.formUnion(sonda.controllaLeForzeAvversarie(scenario: scenario, avversarie: avversarie)
                        .map(SondaInvariantiRegno.codice(di:)))
                    atomiAvversariSulFronte = SondaInvariantiRegno.armatiInPrimavera(avversarie).atomi
                    // Le formazioni armate che il fronte si trova davanti: il presidio dalla prima giornata, e
                    // ciò che arriva a campagna aperta — la riserva, le reclute dell'estate e dell'autunno.
                    formazioniAvversarieSulFronte = scenario.gruppiAvversario.filter { $0.categoria == "armato" }.count
                        + scenario.arriviAvversari.filter { $0.categoria == "armato" }.count
                }
                let (partita, statoCampagna) = try misura.giocaConStato(
                    scenario: scenario, formato: fronte.identificatore, condotta: condotta,
                    seme: seme &+ UInt64(stato.anno) &* 1_000_003, limiteGiornate: giornateOperative + 1)
                violazioni.formUnion(partita.violazioni)
                battaglie = partita.battaglie; vinte = partita.vinte; perse = partita.perse
                vinteSenzaPerdite = partita.vinteSenzaPerdite; perseSenzaPerdite = partita.perseSenzaPerdite
                uscitePerStallo = partita.uscitePerStallo; senzaColpi = partita.senzaColpi
                giornate = partita.giornate
                cercate = (partita.cercateDalGiocatore, partita.cercateDallAvversario, partita.cercateDaEntrambi)
                fronteAFronte = partita.giornateFronteAFronte; senzaProvviste = partita.giornateSenzaProvviste
                respinte = partita.proposteAvversarieRespinte ?? 0
                primaRespinta = partita.primaPropostaRespinta
                guard let esito = PonteRegnoCampagna.esito(da: statoCampagna, fronte: fronte.identificatore,
                                                           assetti: motoreRegno.valori.assetti,
                                                           perRifareUnGruppo: motoreRegno.valori.uominiPerRifareUnGruppo) else {
                    // La campagna non si è conclusa al banco (una battaglia oltre i tetti: difetto noto
                    // dell'incarico 29): l'anno si registra fermo e la partita finisce qui.
                    var fermo = Anno(
                        seme: seme, condotta: condotta, anno: stato.anno, fronte: fronte.identificatore,
                        conclusione: "ferma", vincitore: nil, giornate: giornate, battaglie: battaglie,
                        vinte: vinte, perse: perse, vinteSenzaPerdite: vinteSenzaPerdite,
                        perseSenzaPerdite: perseSenzaPerdite, uscitePerStallo: uscitePerStallo,
                        senzaColpi: senzaColpi, atomiPartiti: atomiPartiti, atomiRientrati: 0,
                        formazioniPartite: formazioniPartite, formazioniRientrate: 0, entrata: [:],
                        leveOrdinate: 0, atomiReclutati: 0, mantenimento: 0, repartiSciolti: 0,
                        miglioramentiOrdinati: 0, mantenimentiOrdinati: 0, formazioniDiReclute: 0,
                        arriviACampagnaAperta: arriviACampagnaAperta, tenuteInPatria: tenuteInPatria,
                        riportato: [:], violazioni: violazioni.sorted(),
                        motivoFerma: partita.motivoFerma ?? partita.fine.rawValue,
                        proposteAvversarieRespinte: respinte, primaPropostaRespinta: primaRespinta,
                        diagnosi: partita.diagnosi)
                    fermo.cercateDalGiocatore = cercate.giocatore; fermo.cercateDallAvversario = cercate.avversario
                    fermo.cercateDaEntrambi = cercate.entrambi
                    fermo.giornateFronteAFronte = fronteAFronte; fermo.giornateSenzaProvviste = senzaProvviste
                    giocati.append(fermo)
                    return giocati
                }
                prima = stato
                _ = motoreRegno.applicaEsito(esito, in: &stato)
                sorveglia(prima, .rientroDallaCampagna(esito))
                violazioni.formUnion(sonda.controllaGliUominiRientrati(esito: esito, dopo: stato, campagna: statoCampagna)
                    .map(SondaInvariantiRegno.codice(di:)))
                let rientratiDalFronte = statoCampagna.rientratiInPatria ?? []
                for rientro in esito.rientratiInPatria ?? [] {
                    for reparto in rientro.composizione { repartiRientrati.append((rientro.accoltaDa ?? rientro.unita, reparto)) }
                }
                // Gli atomi di ciascuna specie che le formazioni che li hanno accolti hanno subito dopo il rientro: in
                // primavera devono esserci ancora (gli uomini entrano nel totale della loro specie, e non si
                // riconoscono più a sé).
                for (nome, reparto) in repartiRientrati {
                    let chiave = ChiaveDellaSpecie(formazione: nome, archetipo: reparto.archetipo, leva: reparto.leva)
                    if dopoIlRientro[chiave] == nil {
                        dopoIlRientro[chiave] = stato.forze.formazioni.first { $0.nome == nome }?.composizione
                            .filter { $0.archetipo == reparto.archetipo && $0.leva == reparto.leva }.reduce(0) { $0 + $1.atomi } ?? 0
                    }
                }
                gruppiRientrati = rientratiDalFronte.filter { $0.parte == .giocatore }.count
                gruppiAvversariRientrati = rientratiDalFronte.filter { $0.parte == .avversario }.count
                atomiAvversariRientratiInPatria = rientratiDalFronte.filter { $0.parte == .avversario }
                    .reduce(0) { $0 + $1.atomi }
                violazioni.formUnion(sonda.controllaIlRitornoAvversario(prima: prima, dopo: stato, esito: esito,
                                                                        valori: motoreRegno.valori)
                    .map(SondaInvariantiRegno.codice(di:)))
                atomiAvversariRientrati = esito.superstitiAvversari.map(SondaInvariantiRegno.atomi) ?? 0
                esitoCampagna = esito
                conclusione = esito.modo.rawValue
                giornate = esito.giornate
            }
            // 1 bis. I FRONTI CHE L'AVVERSARIO HA APERTO contro un territorio preso (progetto d'insieme §5.2;
            // incarico 38). Questo banco gioca il regno con una campagna per anno e NON DIFENDE — le difese le
            // gioca il motore delle corse —: il fronte scorre senza gruppi del giocatore fino alla sua
            // conclusione, e l'esito torna in patria. Senza, l'inverno non arriverebbe: un fronte è aperto.
            for contrattacco in stato.frontiAperti where contrattacco.attaccante == .avversario {
                guard let voce = motoreRegno.valori.fronte(contrattacco.territorio) else { continue }
                let scenario = try PonteRegnoCampagna.scenario(delFronte: MotoreRegno.base(del: voce),
                                                               fronte: contrattacco.territorio, regno: stato,
                                                               valoriRegno: motoreRegno.valori, valori: valoriCampagna)
                let (partita, statoCampagna) = try misura.giocaConStato(
                    scenario: scenario, formato: contrattacco.territorio, condotta: condotta,
                    seme: seme &+ UInt64(stato.anno) &* 2_000_003, limiteGiornate: giornateOperative + 1)
                violazioni.formUnion(partita.violazioni)
                guard let esito = PonteRegnoCampagna.esito(da: statoCampagna, fronte: contrattacco.territorio,
                                                           assetti: motoreRegno.valori.assetti,
                                                           perRifareUnGruppo: motoreRegno.valori.uominiPerRifareUnGruppo) else {
                    violazioni.insert(Self.contrattaccoFermo)
                    continue
                }
                let prima = stato
                _ = motoreRegno.applicaEsito(esito, in: &stato)
                sorveglia(prima, .rientroDallaCampagna(esito))
                violazioni.formUnion(sonda.controllaIlRitornoAvversario(prima: prima, dopo: stato, esito: esito,
                                                                        valori: motoreRegno.valori)
                    .map(SondaInvariantiRegno.codice(di:)))
            }
            // Se un fronte non si è concluso l'anno non può proseguire: lo si registra fermo.
            guard stato.frontiAperti.isEmpty else {
                var fermo = Anno(
                    seme: seme, condotta: condotta, anno: stato.anno, fronte: fronte.identificatore,
                    conclusione: "ferma", vincitore: nil, giornate: giornate, battaglie: battaglie,
                    vinte: vinte, perse: perse, vinteSenzaPerdite: vinteSenzaPerdite,
                    perseSenzaPerdite: perseSenzaPerdite, uscitePerStallo: uscitePerStallo,
                    senzaColpi: senzaColpi, atomiPartiti: atomiPartiti, atomiRientrati: 0,
                    formazioniPartite: formazioniPartite, formazioniRientrate: 0, entrata: [:],
                    leveOrdinate: 0, atomiReclutati: 0, mantenimento: 0, repartiSciolti: 0,
                    miglioramentiOrdinati: 0, mantenimentiOrdinati: 0, formazioniDiReclute: 0,
                    arriviACampagnaAperta: arriviACampagnaAperta, tenuteInPatria: tenuteInPatria,
                    riportato: [:], violazioni: violazioni.sorted(), motivoFerma: Self.contrattaccoFermo,
                    proposteAvversarieRespinte: respinte, primaPropostaRespinta: primaRespinta, diagnosi: nil)
                fermo.cercateDalGiocatore = cercate.giocatore; fermo.cercateDallAvversario = cercate.avversario
                fermo.cercateDaEntrambi = cercate.entrambi
                giocati.append(fermo)
                return giocati
            }
            let atomiRientrati = SondaInvariantiRegno.atomi(stato.forze)
            let formazioniRientrate = stato.forze.numeroDiUnita

            // 2. L'inverno: l'entrata e il mantenimento; poi, schermata per schermata, le voci.
            var prima = stato
            var entrata = Riserve()
            var mantenimento = 0, repartiSciolti = 0
            for evento in applica(.attendiInverno) {
                if case .invernoCominciato(_, let e, let m, let sciolti) = evento {
                    entrata = e; mantenimento = m[.denaro]; repartiSciolti = sciolti.count
                }
            }
            sorveglia(prima, .arrivoDellInverno(entrata: entrata, mantenimento: motoreRegno.valori.mantenimento(con: prima.acquisizioni)))
            var leve = 0, atomiReclutati = 0, miglioramenti = 0, mantenimenti = 0
            let voci = motoreRegno.valori.voci
            /// Ordina la voce se si può, sul primo bersaglio che la ammette quando ne chiede uno.
            func ordina(_ voce: VoceDelRegno) -> Bool {
                let bersaglio = voce.effetto.richiedeBersaglio
                    ? motoreRegno.bersagli(di: voce, stato: stato).first : nil
                if voce.effetto.richiedeBersaglio, bersaglio == nil { return false }
                let comando = ComandoRegno.ordina(voce: voce.identificatore, bersaglio: bersaglio)
                guard motoreRegno.valida(comando, stato: stato).eValido else { return false }
                let prima = stato
                var costo = Riserve()
                for evento in applica(comando) {
                    if case .lavoroOrdinato(_, let c, _, _) = evento { costo = c }
                }
                sorveglia(prima, .spesa(costo: costo, durata: voce.durata,
                                        stazioniPerStagione: motoreRegno.valori.stazioniPerStagione))
                switch voce.effetto.specie {
                case .recluta:
                    leve += 1
                    atomiReclutati += voce.effetto.misuraPropria ?? 0
                case .migliora: miglioramenti += 1
                case .mantiene: mantenimenti += 1
                case .acquisisce, .costruisce: break
                }
                return true
            }
            // Per prima cosa si mantiene ciò che è già migliorato: chi non lo paga lo perde.
            for voce in voci where voce.effetto.specie != .recluta {
                if case .mantiene = voce.effetto.specie { while ordina(voce) {} }
            }
            for stazione in 1...MomentoDellAnno.stazioniInvernali {
                if stazione < MomentoDellAnno.stazioniInvernali {
                    for voce in voci { _ = ordina(voce) }
                    prima = stato
                    _ = applica(.prosegui)
                    sorveglia(prima, .stazioneSuccessiva)
                } else {
                    var rifiutiDiFila = 0, indice = 0
                    while rifiutiDiFila < voci.count {
                        if ordina(voci[indice % voci.count]) { rifiutiDiFila = 0 } else { rifiutiDiFila += 1 }
                        indice += 1
                    }
                }
            }
            prima = stato
            var formazioniDiReclute = 0
            for evento in applica(.prosegui) {
                if case .primaveraCominciata(_, _, let ingressi, _, _) = evento {
                    formazioniDiReclute = ingressi.filter { !$0.confluite }.count
                }
            }
            sorveglia(prima, .primavera(quotaRiporto: motoreRegno.valori.quotaRiporto, entrata: entrata))

            // Ciò che la primavera mostra: è il vero contro cui le notizie dell'inverno si misurano.
            var atomiInPrimavera: [String: Int] = [:], formazioniInPrimavera: [String: Int] = [:]
            if let avversario = stato.regnoAvversario {
                for fronte in motoreRegno.mondo(stato).map(\.identificatore) {
                    let armati = SondaInvariantiRegno.armatiInPrimavera(avversario.forze(sul: fronte))
                    atomiInPrimavera[fronte] = armati.atomi
                    formazioniInPrimavera[fronte] = armati.formazioni
                }
            }
            for indice in notizieDellInverno.indices {
                notizieDellInverno[indice].vero = atomiInPrimavera[notizieDellInverno[indice].fronte] ?? -1
                notizieDellInverno[indice].unitaVere = formazioniInPrimavera[notizieDellInverno[indice].fronte] ?? -1
            }
            var annoGiocato = Anno(
                seme: seme, condotta: condotta, anno: stato.anno - 1, fronte: fronte.identificatore,
                conclusione: conclusione, vincitore: esitoCampagna?.vincitore?.rawValue, giornate: giornate,
                battaglie: battaglie, vinte: vinte, perse: perse, vinteSenzaPerdite: vinteSenzaPerdite,
                perseSenzaPerdite: perseSenzaPerdite, uscitePerStallo: uscitePerStallo, senzaColpi: senzaColpi,
                atomiPartiti: atomiPartiti,
                atomiRientrati: atomiRientrati, formazioniPartite: formazioniPartite,
                formazioniRientrate: formazioniRientrate, entrata: mappa(entrata), leveOrdinate: leve,
                atomiReclutati: atomiReclutati, mantenimento: mantenimento, repartiSciolti: repartiSciolti,
                miglioramentiOrdinati: miglioramenti, mantenimentiOrdinati: mantenimenti,
                formazioniDiReclute: formazioniDiReclute, arriviACampagnaAperta: arriviACampagnaAperta,
                tenuteInPatria: tenuteInPatria, riportato: mappa(stato.riserve),
                violazioni: violazioni.sorted(), motivoFerma: nil,
                proposteAvversarieRespinte: respinte, primaPropostaRespinta: primaRespinta)
            annoGiocato.cercateDalGiocatore = cercate.giocatore; annoGiocato.cercateDallAvversario = cercate.avversario
            annoGiocato.cercateDaEntrambi = cercate.entrambi
            annoGiocato.giornateFronteAFronte = fronteAFronte; annoGiocato.giornateSenzaProvviste = senzaProvviste
            if stato.regnoAvversario != nil {
                annoGiocato.avversari = AvversariDellAnno(
                    atomiSulFronte: atomiAvversariSulFronte, formazioniSulFronte: formazioniAvversarieSulFronte,
                    atomiRientrati: atomiAvversariRientrati, ordiniDelGoverno: ordiniDelGoverno,
                    atomiInPrimavera: atomiInPrimavera, formazioniInPrimavera: formazioniInPrimavera)
                if motoreRegno.valori.avversari.quotaRiserva != nil {
                    annoGiocato.avversari?.riservaInPrimavera = stato.regnoAvversario?.riserva.consistenzaInArmi.misura
                }
                annoGiocato.notizie = notizieDellInverno
            }
            if gruppiRientrati + gruppiAvversariRientrati > 0 {
                // Gli uomini rientrati alla primavera che segue: nella formazione che li ha accolti, gli atomi della
                // loro specie — archetipo e anno di leva; il miglioramento può essere cambiato d'inverno, per una spesa
                // o per un mantenimento mancato — sono ancora quelli che c'erano subito dopo il rientro. Se il
                // mantenimento ne ha sciolti, mancano.
                var inPrimavera = 0
                for (nome, reparto) in repartiRientrati {
                    let chiave = ChiaveDellaSpecie(formazione: nome, archetipo: reparto.archetipo, leva: reparto.leva)
                    let ora = stato.forze.formazioni.first { $0.nome == nome }?.composizione
                        .filter { $0.archetipo == reparto.archetipo && $0.leva == reparto.leva }.reduce(0) { $0 + $1.atomi } ?? 0
                    if ora >= (dopoIlRientro[chiave] ?? Int.max) { inPrimavera += reparto.atomi }
                }
                annoGiocato.rientratiInPatria = RientratiDellAnno(
                    gruppi: gruppiRientrati, atomi: repartiRientrati.reduce(0) { $0 + $1.reparto.atomi },
                    atomiInPrimavera: inPrimavera, gruppiAvversari: gruppiAvversariRientrati,
                    atomiAvversari: atomiAvversariRientratiInPatria)
            }
            giocati.append(annoGiocato)
        }
        return giocati
    }
}

/// Il banco del regno come lo esegue lo strumento da riga di comando: `partite` partite di `anni`
/// anni per ciascuna condotta del giocatore (semi da 0 a `partite` − 1), in parallelo, con i dati
/// grezzi — una riga JSON per anno — e il riepilogo per condotta e per fronte.
public enum BancoRegnoDaRigaDiComando {
    public struct Rapporto: Sendable {
        public let grezzi: String
        public let testo: String
        public let anni: [BancoRegno.Anno]
        /// Le notizie misurate delle prime partite, una riga JSON per notizia: un campione leggibile.
        public let campioneDiNotizie: String
    }

    final class Raccolta: @unchecked Sendable {
        private var valori: [[BancoRegno.Anno]]
        private var errori: [String] = []
        private let serratura = NSLock()
        init(conteggio: Int) { valori = Array(repeating: [], count: conteggio) }
        func metti(_ anni: [BancoRegno.Anno], a indice: Int) {
            serratura.lock(); valori[indice] = anni; serratura.unlock()
        }
        func errore(_ testo: String) { serratura.lock(); errori.append(testo); serratura.unlock() }
        func tutti() -> [BancoRegno.Anno] { valori.flatMap { $0 } }
        func tuttiGliErrori() -> [String] { errori.sorted() }
    }

    static func mediana(_ valori: [Int]) -> String {
        guard !valori.isEmpty else { return "-" }
        let ordinati = valori.sorted()
        let n = ordinati.count
        let centrale = ordinati[n / 2]
        if n % 2 == 1 { return String(centrale) }
        // Le stringhe letterali del pacchetto non contengono spazi (00 §14.1, ConfiniTest): i
        // valori si calcolano prima e si scrivono dopo.
        let somma = ordinati[n / 2 - 1] + centrale
        let meta = String(somma / 2)
        return somma % 2 == 0 ? meta : meta + ",5"
    }

    public static func esegui(cartellaValori: URL, partite: Int, anni: Int, tatticoPari: Bool = false,
                              conGliAvversari: Bool = true) throws -> Rapporto {
        let valori = try CaricatoreValori.carica(da: cartellaValori)
        let valoriCampagna = try CaricatoreCampagna.carica(da: cartellaValori)
        let valoriRegno = try CaricatoreRegno.carica(da: cartellaValori, archetipiNoti: Set(valori.archetipi.keys),
                                                     miglioramentiNoti: Set(valori.miglioramenti.keys),
            assetti: valori.assetti)
        let dati = try Data(contentsOf: cartellaValori.appendingPathComponent("scenari-campagna.json"))
        let scenari = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        let banco = BancoRegno(valoriRegno: valoriRegno,
                               motoreCampagna: MotoreCampagna(valori: valori, valoriCampagna: valoriCampagna),
                               valoriCampagna: valoriCampagna, scenari: scenari, tatticoPari: tatticoPari,
                               conGliAvversari: conGliAvversari)
        struct Compito: Sendable { let condotta: MisuraFrequenzaBattaglie.Condotta; let seme: UInt64 }
        var tutti: [Compito] = []
        for condotta in MisuraFrequenzaBattaglie.Condotta.allCases {
            for seme in 0..<partite { tutti.append(Compito(condotta: condotta, seme: UInt64(seme))) }
        }
        let compiti = tutti
        let raccolta = Raccolta(conteggio: compiti.count)
        DispatchQueue.concurrentPerform(iterations: compiti.count) { indice in
            let c = compiti[indice]
            do { raccolta.metti(try banco.gioca(anni: anni, condotta: c.condotta, seme: c.seme), a: indice) }
            catch { raccolta.errore("condotta=\(c.condotta.rawValue),seme=\(c.seme),errore=\(error)") }
        }
        let giocati = raccolta.tutti()
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys]
        let grezzi = giocati.compactMap { try? String(data: codificatore.encode($0), encoding: .utf8) }
            .joined(separator: "\n") + "\n"

        var righe: [String] = []
        righe.append("regno.versione_valori=\(valori.versioneEffettiva)")
        let anniPrevisti = compiti.count * anni
        let numeroErrori = raccolta.tuttiGliErrori().count
        righe.append(["regno.partite_per_condotta=\(partite)", "anni_per_partita=\(anni)",
                      "giornate_operative=\(valoriRegno.giornateOperative)",
                      "anni_giocati=\(giocati.count)", "anni_previsti=\(anniPrevisti)",
                      "errori=\(numeroErrori)"].joined(separator: ","))
        for errore in raccolta.tuttiGliErrori() { righe.append("regno.errore=" + errore) }
        righe.append("condotta|fronte|anni|vinte|perse|interrotte_dall_inverno|ferme|battaglie_ogni_10_giornate|giornate_mediana|battaglie_per_anno_x100|atomi_partiti_mediana|atomi_rientrati_mediana|atomi_reclutati_mediana|mantenimento_mediana|anni_con_reparti_sciolti|miglioramenti_ordinati|mantenimenti_ordinati|anni_con_arrivi_a_campagna_aperta|anni_con_formazioni_in_patria|anni_con_violazioni|anni_con_proposte_avversarie_respinte|battaglie|battaglie_vinte|battaglie_perse|vinte_senza_perdite|perse_senza_perdite|uscite_per_stallo|senza_colpi|prese_del_giocatore|prese_dell_avversario|annientamenti_del_giocatore|annientamenti_dell_avversario|atomi_avversari_sul_fronte_mediana|formazioni_avversarie_sul_fronte_mediana|cercate_dal_giocatore|cercate_dall_avversario|cercate_da_entrambi|anni_senza_battaglie|giornate_fronte_a_fronte|giornate_senza_provviste")
        for condotta in MisuraFrequenzaBattaglie.Condotta.allCases {
            let identificatori: [String] = valoriRegno.fronti.map { $0.identificatore }
            let fronti: [String] = identificatori + ["tutti"]
            for fronte in fronti {
                let gruppo = giocati.filter { $0.condotta == condotta && (fronte == "tutti" || $0.fronte == fronte) }
                guard !gruppo.isEmpty else { continue }
                let giornate = gruppo.reduce(0) { $0 + $1.giornate }
                let battaglie = gruppo.reduce(0) { $0 + $1.battaglie }
                let vinte = gruppo.filter { $0.vincitore == Parte.giocatore.rawValue }.count
                let perse = gruppo.filter { $0.vincitore == Parte.avversario.rawValue }.count
                let interrotte = gruppo.filter { $0.conclusione == ConclusioneCampagna.Modo.inverno.rawValue }.count
                let ferme = gruppo.filter { $0.conclusione == "ferma" }.count
                let conViolazioni = gruppo.filter { !$0.violazioni.isEmpty }.count
                let conRespinte = gruppo.filter { $0.proposteAvversarieRespinte > 0 }.count
                let battagliePerCentoAnni = battaglie * 100 / gruppo.count
                let conclusi = gruppo.filter { $0.conclusione != "ferma" }
                let conSciolti = gruppo.filter { $0.repartiSciolti > 0 }.count
                let miglioramenti = gruppo.reduce(0) { $0 + $1.miglioramentiOrdinati }
                let mantenimenti = gruppo.reduce(0) { $0 + $1.mantenimentiOrdinati }
                let conArrivi = gruppo.filter { $0.arriviACampagnaAperta > 0 }.count
                let conInPatria = gruppo.filter { $0.tenuteInPatria > 0 }.count
                let frequenza: String = giornate == 0 ? "-" : String(format: "%.3f", Double(battaglie) * 10 / Double(giornate))
                var colonne: [String] = [condotta.rawValue, fronte, String(gruppo.count)]
                colonne += [String(vinte), String(perse), String(interrotte), String(ferme)]
                colonne += [frequenza, mediana(gruppo.map { $0.giornate }), String(battagliePerCentoAnni)]
                colonne += [mediana(gruppo.map { $0.atomiPartiti }), mediana(gruppo.map { $0.atomiRientrati })]
                colonne += [mediana(gruppo.map { $0.atomiReclutati }), mediana(conclusi.map { $0.mantenimento })]
                colonne += [String(conSciolti), String(miglioramenti), String(mantenimenti)]
                colonne += [String(conArrivi), String(conInPatria), String(conViolazioni), String(conRespinte)]
                func somma(_ campo: (BancoRegno.Anno) -> Int) -> String { String(gruppo.reduce(0) { $0 + campo($1) }) }
                colonne += [String(battaglie), somma { $0.vinte }, somma { $0.perse }]
                colonne += [somma { $0.vinteSenzaPerdite }, somma { $0.perseSenzaPerdite }, somma { $0.uscitePerStallo }]
                colonne += [somma { $0.senzaColpi }]
                // In coda (incarico 33): come si chiudono le campagne — le prese del quartier generale e
                // gli annientamenti nei due versi — e che cosa il fronte si è trovato davanti.
                func conclusioni(_ modo: ConclusioneCampagna.Modo, _ parte: Parte) -> String {
                    String(gruppo.filter { $0.conclusione == modo.rawValue && $0.vincitore == parte.rawValue }.count)
                }
                colonne += [conclusioni(.presa, .giocatore), conclusioni(.presa, .avversario)]
                colonne += [conclusioni(.annientamento, .giocatore), conclusioni(.annientamento, .avversario)]
                colonne += [mediana(gruppo.compactMap { $0.avversari?.atomiSulFronte }),
                            mediana(gruppo.compactMap { $0.avversari?.formazioniSulFronte })]
                // In coda (incarico 35): chi ha cercato le battaglie, gli anni senza una battaglia, e le
                // giornate passate fronte a fronte e senza provviste.
                colonne += [somma { $0.cercateDalGiocatore }, somma { $0.cercateDallAvversario },
                            somma { $0.cercateDaEntrambi }, String(gruppo.filter { $0.battaglie == 0 }.count),
                            somma { $0.giornateFronteAFronte }, somma { $0.giornateSenzaProvviste }]
                righe.append(colonne.joined(separator: "|"))
            }
        }
        // I REGNI AVVERSARI ANNO PER ANNO (incarico 33): che cosa il fronte si trova davanti al crescere
        // degli anni, accanto a ciò che il giocatore vi manda.
        if giocati.contains(where: { $0.avversari != nil }) {
            righe.append("avversari.condotta|anno|anni|atomi_del_giocatore_partiti_mediana|atomi_avversari_sul_fronte_mediana|formazioni_avversarie_sul_fronte_mediana|atomi_avversari_rientrati_mediana|ordini_del_governo_mediana|atomi_avversari_in_primavera_massimo_mediana|vinte|perse|interrotte_dall_inverno")
            for condotta in MisuraFrequenzaBattaglie.Condotta.allCases {
                for anno in 1...max(1, anni) {
                    let gruppo = giocati.filter { $0.condotta == condotta && $0.anno == anno && $0.avversari != nil }
                    guard !gruppo.isEmpty else { continue }
                    var colonne: [String] = [condotta.rawValue, String(anno), String(gruppo.count)]
                    colonne += [mediana(gruppo.map { $0.atomiPartiti }),
                                mediana(gruppo.compactMap { $0.avversari?.atomiSulFronte }),
                                mediana(gruppo.compactMap { $0.avversari?.formazioniSulFronte }),
                                mediana(gruppo.compactMap { $0.avversari?.atomiRientrati }),
                                mediana(gruppo.compactMap { $0.avversari?.ordiniDelGoverno }),
                                mediana(gruppo.compactMap { $0.avversari?.atomiInPrimavera.values.max() })]
                    colonne += [String(gruppo.filter { $0.vincitore == Parte.giocatore.rawValue }.count),
                                String(gruppo.filter { $0.vincitore == Parte.avversario.rawValue }.count),
                                String(gruppo.filter { $0.conclusione == ConclusioneCampagna.Modo.inverno.rawValue }.count)]
                    righe.append(colonne.joined(separator: "|"))
                }
            }
        }
        // I SUPERSTITI RIENTRATI IN PATRIA (01 §4.10.2; incarico 34): per condotta, gli anni in cui qualche gruppo ha
        // lasciato il fronte perché non formava più uno sciame; quanti gruppi del giocatore, con quanti atomi;
        // quanti di quegli atomi sono fra le forze alla primavera che segue; e i gruppi e gli atomi avversari
        // rientrati nel loro regno.
        righe.append("rientrati.condotta|anni|anni_con_rientri|gruppi|atomi|atomi_in_primavera|gruppi_avversari|atomi_avversari")
        for condotta in MisuraFrequenzaBattaglie.Condotta.allCases {
            let gruppo = giocati.filter { $0.condotta == condotta }
            let conRientri = gruppo.compactMap(\.rientratiInPatria)
            righe.append([condotta.rawValue, String(gruppo.count), String(conRientri.count),
                          String(conRientri.reduce(0) { $0 + $1.gruppi }), String(conRientri.reduce(0) { $0 + $1.atomi }),
                          String(conRientri.reduce(0) { $0 + $1.atomiInPrimavera }),
                          String(conRientri.reduce(0) { $0 + $1.gruppiAvversari }),
                          String(conRientri.reduce(0) { $0 + $1.atomiAvversari })].joined(separator: "|"))
        }
        // LE NOTIZIE (incarico 33): per ogni configurazione e per ogni arrivo — le quattro schermate
        // dell'inverno e la primavera —, sul fronte combattuto quell'anno e sugli altri, di quanto la
        // notizia si scosta dal vero. I veri sono due: quello DEL MOMENTO, cioè ciò che la notizia
        // contava quando è partita — e lo scarto ne misura la precisione —, e quello DI PRIMAVERA, cioè
        // ciò che il fronte ha poi mostrato — e lo scarto ne misura anche l'attendibilità, perché fra
        // la notizia e la primavera il governo ordina ancora. Lo scarto è quello del centro
        // dell'intervallo, in centesimi del vero; «contengono il vero» dice quante notizie hanno un
        // intervallo in cui il vero di primavera cade.
        let notizie = giocati.flatMap { $0.notizie ?? [] }
        if !notizie.isEmpty {
            righe.append("notizie.configurazione|arrivo|fronte|notizie|livello_medio|ampiezza_media|scarto_medio_dal_vero_del_momento_per_cento|scarto_medio_dal_vero_di_primavera_per_cento|scarto_massimo_dal_vero_di_primavera_per_cento|contengono_il_vero_di_primavera_per_cento|con_le_unita|unita_contengono_il_vero_di_primavera_per_cento")
            let configurazioni = ["giocata"] + BancoRegno.configurazioniDelleNotizie.map { $0.nome }
            for configurazione in configurazioni {
                for arrivo in 1...Notizia.arrivoDiPrimavera {
                    for combattuto in [true, false] {
                        let scelte = notizie.filter { $0.configurazione == configurazione && $0.arrivo == arrivo
                            && $0.combattuto == combattuto && $0.vero > 0 }
                        guard !scelte.isEmpty else { continue }
                        let quante = Double(scelte.count)
                        let livello = Double(scelte.reduce(0) { $0 + $1.livello }) / quante
                        let ampiezza = Double(scelte.reduce(0) { $0 + $1.massimo - $1.minimo }) / quante
                        let scarti = scelte.map { abs(Double($0.minimo + $0.massimo) / 2 - Double($0.vero)) * 100 / Double($0.vero) }
                        // Lo scarto dal vero del momento: quanto il centro dell'intervallo dista da ciò
                        // che la notizia contava quando è partita. È la precisione, senza l'attesa.
                        let diAllora = scelte.filter { $0.allora > 0 }
                        let scartiDiAllora = diAllora.map { abs(Double($0.minimo + $0.massimo) / 2 - Double($0.allora)) * 100 / Double($0.allora) }
                        let scartoDiAllora = scartiDiAllora.isEmpty ? "-" : String(format: "%.1f", scartiDiAllora.reduce(0, +) / Double(scartiDiAllora.count))
                        let contengono = scelte.filter { $0.minimo <= $0.vero && $0.vero <= $0.massimo }.count
                        let conUnita = scelte.filter { $0.unitaMinimo != nil }
                        let unitaVere = conUnita.filter { ($0.unitaMinimo ?? 0) <= $0.unitaVere && $0.unitaVere <= ($0.unitaMassimo ?? 0) }.count
                        var colonne: [String] = [configurazione, String(arrivo), combattuto ? "combattuto" : "altri", String(scelte.count)]
                        colonne += [String(format: "%.2f", livello), String(format: "%.1f", ampiezza)]
                        colonne += [scartoDiAllora]
                        colonne += [String(format: "%.1f", scarti.reduce(0, +) / quante), String(format: "%.1f", scarti.max() ?? 0)]
                        colonne += [String(format: "%.1f", Double(contengono) * 100 / quante), String(conUnita.count)]
                        colonne += [conUnita.isEmpty ? "-" : String(format: "%.1f", Double(unitaVere) * 100 / Double(conUnita.count))]
                        righe.append(colonne.joined(separator: "|"))
                    }
                }
            }
        }
        // Il campione: le notizie delle partite di seme zero, una riga per notizia.
        let campione = giocati.filter { $0.seme == 0 }.flatMap { anno in
            (anno.notizie ?? []).compactMap { notizia -> String? in
                guard let riga = try? String(data: codificatore.encode(notizia), encoding: .utf8) else { return nil }
                return "{\"condotta\":\"" + anno.condotta.rawValue + "\",\"anno\":" + String(anno.anno) + ",\"notizia\":" + riga + "}"
            }
        }.joined(separator: "\n")
        return Rapporto(grezzi: grezzi, testo: righe.joined(separator: "\n"), anni: giocati,
                        campioneDiNotizie: campione.isEmpty ? "" : campione + "\n")
    }
}
