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
        for fronte in valori.fronti { esito[fronte.identificatore] = Self.base(del: fronte) }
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

    /// Lo stato con cui il regno comincia: funzione pura dei valori, senza alcuna estrazione del
    /// caso. La partita comincia nella primavera del primo anno, con la dotazione iniziale.
    public func statoIniziale() throws -> StatoRegno {
        var stato = StatoRegno(anno: 1, momento: .operativo, fase: valori.faseIniziale,
                               riserve: Riserve(valori.dotazioneIniziale),
                               forze: try ForzeDelRegno.iniziali(valori.forzeIniziali, nomi: valori.nomiDelleUnita))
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
    public func costo(di voce: VoceDelRegno, misura: Int) -> Riserve {
        var costo = Riserve()
        for risorsa in Risorsa.allCases {
            let peso = voce.peso(su: risorsa)
            let base = valori.baseLeva[risorsa.rawValue] ?? 0
            guard peso > .zero, base > 0 else { continue }
            let pieno = peso.applicato(a: Int64(misura) * Int64(base))
            costo[risorsa] = max(Int(pieno), valori.costoMinimo)
        }
        return costo
    }

    /// Il costo di una voce com'è adesso: con la misura che la voce porta con sé, oppure — per le
    /// voci che agiscono su qualcosa che esiste già (01 §4.13) — con quella del bersaglio. Nullo se
    /// la voce chiede un bersaglio e quello indicato non esiste.
    public func costo(di voce: VoceDelRegno, bersaglio: BersaglioMilitare?, stato: StatoRegno) -> Riserve? {
        if let misura = voce.effetto.misuraPropria { return costo(di: voce, misura: misura) }
        guard let bersaglio, let misura = stato.forze.misura(di: bersaglio) else { return nil }
        return costo(di: voce, misura: misura)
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
        var entrata = Riserve()
        for risorsa in Risorsa.allCases {
            let rendita = Int64(valori.renditaAnnua[risorsa.rawValue] ?? 0)
            var totale = rendita
            if let esito {
                totale += valori.premioBattagliaVinta.applicato(a: rendita * Int64(esito.battaglieVinte))
                if esito.vinta { totale += valori.premioCampagnaVinta.applicato(a: rendita) }
            }
            entrata[risorsa] = Int(quota.applicato(a: totale))
        }
        return entrata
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
    public func tettoDelRiporto(entrata: Riserve) -> Riserve {
        var tetto = Riserve()
        for risorsa in Risorsa.allCases {
            tetto[risorsa] = Int(valori.quotaRiporto.applicato(a: Int64(entrata[risorsa])))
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
        stato.forze.bersagli(di: voce.effetto).filter { bersaglio in
            !stato.lavori.contains { $0.bersaglio == bersaglio }
        }
    }

    // MARK: - Validazione (05 §3.1, §3.2)

    /// Nessuna mutazione: dice se il comando è ammissibile, con il costo che verrebbe pagato, oppure
    /// perché non lo è. Un solo percorso produce il controllo e l'annuncio (05 §3.2).
    public func valida(_ comando: ComandoRegno, stato: StatoRegno) -> EsitoValidazioneRegno {
        switch comando {
        case .apriCampagna(let fronte):
            guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
            switch stato.campagna {
            case .aperta: return .nonValido(.campagnaAperta)
            case .conclusa: return .nonValido(.campagnaGiaCondotta)
            case .nonAperta: break
            }
            guard valori.fronte(fronte) != nil else { return .nonValido(.fronteIgnoto) }
            guard stato.forze.possonoCondurreCampagna else { return .nonValido(.nessunaForza) }
            // Il regno avversario deve avere in armi qualcosa su quel fronte (incarico 33): una
            // campagna contro nessuno si vincerebbe senza combattere, col suo premio.
            if let avversario = stato.regnoAvversario {
                guard avversario.forze(sul: fronte).consistenzaInPrimavera.unita > 0 else {
                    return .nonValido(.fronteSenzaAvversario)
                }
            }
            return .valido(costo: .vuote)

        case .attendiInverno:
            guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
            // L'inverno non arriva finché la campagna dura: il fronte ha il proprio calendario, e
            // ci arriva da sé (01 §5.6.9.1).
            guard stato.campagna.fronteAperto == nil else { return .nonValido(.campagnaAperta) }
            return .valido(costo: .vuote)

        case .ordina(let identificatore, let bersaglio):
            guard stato.momento.eInverno else { return .nonValido(.nonEInverno) }
            guard let voce = valori.voce(identificatore) else { return .nonValido(.voceIgnota) }
            if voce.effetto.richiedeBersaglio {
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
            guard let costo = costo(di: voce, bersaglio: bersaglio, stato: stato) else {
                return .nonValido(.bersaglioMancante)
            }
            let mancanti = stato.riserve.mancanti(per: costo)
            guard mancanti.isEmpty else { return .nonValido(.risorseInsufficienti(mancanti)) }
            return .valido(costo: costo)

        case .destina(let unita, _):
            // Chi parte si sceglie prima di aprire la campagna dell'anno: d'inverno le forze sono
            // in patria, a campagna aperta sono sul fronte, e a campagna condotta la scelta non
            // avrebbe più oggetto fino alla primavera.
            guard !stato.momento.eInverno else { return .nonValido(.eInverno) }
            switch stato.campagna {
            case .aperta: return .nonValido(.campagnaAperta)
            case .conclusa: return .nonValido(.campagnaGiaCondotta)
            case .nonAperta: break
            }
            guard stato.forze.conosce(unita: unita) else { return .nonValido(.unitaIgnota) }
            return .valido(costo: .vuote)

        case .prosegui:
            guard stato.momento.eInverno else { return .nonValido(.nonEInverno) }
            return .valido(costo: .vuote)
        }
    }

    // MARK: - Applicazione (05 §3.1)

    /// Applica un comando VALIDO: la validazione è rieseguita, e un comando non valido è un errore
    /// di programmazione, non un caso d'uso (05 §3.1).
    public func applica(_ comando: ComandoRegno, stato: StatoRegno) -> (StatoRegno, [EventoRegno]) {
        let esito = valida(comando, stato: stato)
        precondition(esito.eValido, "comando.del.regno.non.valido")
        var nuovo = stato
        var eventi: [EventoRegno] = []
        switch comando {
        case .apriCampagna(let fronte):
            nuovo.campagna = .aperta(fronte: fronte)
            nuovo.regnoAvversario?.regno.campagna = .aperta(fronte: fronte)
            eventi.append(.campagnaAperta(fronte: fronte))

        case .attendiInverno:
            eventi.append(contentsOf: apriLInverno(&nuovo))
            // L'INVERNO VALE ANCHE PER L'AVVERSARIO (01 §14.7): l'entrata — con la quota della
            // difficoltà — e il mantenimento, con le regole del giocatore. Poi arrivano le notizie
            // della prima schermata: il fondo che arriva a chiunque (01 §5.9.1.7).
            if var avversario = nuovo.regnoAvversario {
                _ = apriLInverno(&avversario.regno, quota: valori.avversari.quotaEntrata)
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
                if var avversario = nuovo.regnoAvversario {
                    _ = apriLaPrimavera(&avversario.regno, nomi: nomiAvversari)
                    avversario.regno.registro = []
                    avversario.regno.prossimoNumeroVoce = 0
                    avversario.conoscenza = [:]
                    assegnaAiFronti(&avversario)
                    nuovo.regnoAvversario = avversario
                }
                eventi.append(contentsOf: apriLaPrimavera(&nuovo))
                // Nel registro vengono dopo la primavera, di cui sono le notizie.
                for notizia in nuovo.notizie where !notizie.isEmpty { annota(.notiziaArrivata(notizia), in: &nuovo) }
                eventi.append(contentsOf: notizie)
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
    private func apriLInverno(_ stato: inout StatoRegno, quota: Scalato = .uno) -> [EventoRegno] {
        let entrata = entrata(dopo: stato.campagna.esito, quota: quota)
        stato.riserve = stato.riserve + entrata
        stato.entrataDellAnno = entrata
        stato.momento = .inverno(stazione: 1)
        annota(.invernoCominciato, in: &stato)

        let mantenute = stato.forze.conGliArriviGiunti()
            .mantenute(con: stato.riserve[.denaro], valori: valori.mantenimento)
        stato.forze = mantenute.forze
        var prelievo = Riserve()
        prelievo[.denaro] = mantenute.quota
        stato.riserve = stato.riserve - prelievo
        stato.mantenimento = prelievo
        stato.sciolti = mantenute.sciolti
        if !prelievo.sonoVuote { annota(.mantenimentoPrelevato(quota: prelievo), in: &stato) }
        for sciolto in mantenute.sciolti { annota(.elementoSciolto(sciolto), in: &stato) }
        return [.invernoCominciato(anno: stato.anno, entrata: entrata, mantenimento: prelievo,
                                   sciolti: mantenute.sciolti)]
    }

    /// LA PRIMAVERA (01 §5.9.1.1: dopo la quarta schermata comincia la primavera, senza alcun
    /// riepilogo conclusivo). Tre cose, in quest'ordine: il riporto toglie ciò che eccede la quota
    /// (01 §5.5.1.4); i lavori dell'inverno producono il proprio effetto sulle forze (01 §4.12–4.14)
    /// — le reclute vi entrano, ciascuna nella stagione in cui è pronta, ciò che si è migliorato lo
    /// è, e il miglioramento che nessuno ha mantenuto si perde —; l'anno avanza e la campagna
    /// dell'anno nuovo è da aprire.
    private func apriLaPrimavera(_ stato: inout StatoRegno, nomi: [IdentificatoreDati]? = nil) -> [EventoRegno] {
        let tetto = tettoDelRiporto(entrata: stato.entrataDellAnno)
        var perduto = Riserve()
        for risorsa in Risorsa.allCases where stato.riserve[risorsa] > tetto[risorsa] {
            perduto[risorsa] = stato.riserve[risorsa] - tetto[risorsa]
            stato.riserve[risorsa] = tetto[risorsa]
        }

        var reclute: [(effetto: EffettoMilitare, pronto: Stagione)] = []
        var migliorie: [(bersaglio: BersaglioMilitare, miglioramento: IdentificatoreDati)] = []
        var mantenuti = Set<BersaglioMilitare>()
        for lavoro in stato.lavori {
            switch lavoro.effetto.specie {
            case .recluta:
                reclute.append((lavoro.effetto, lavoro.pronto))
            case .migliora(let miglioramento):
                guard let bersaglio = lavoro.bersaglio else { continue }
                migliorie.append((bersaglio, miglioramento))
            case .mantiene:
                if let bersaglio = lavoro.bersaglio { mantenuti.insert(bersaglio) }
            }
        }
        // Il tetto vale per il regno del giocatore, che prende i nomi dalla lista chiusa: l'avversario ha i
        // propri nomi interni, e sul fronte riceve quelli che la lista gli lascia.
        let primavera = stato.forze.dopoLaPrimavera(reclute: reclute, miglioramenti: migliorie,
                                                    mantenuti: mantenuti, anno: stato.anno,
                                                    nomi: nomi ?? valori.nomiDelleUnita,
                                                    tetto: nomi == nil ? valori.tettoDelleUnita : nil)
        stato.forze = primavera.forze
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
        return [.primaveraCominciata(anno: stato.anno, perduto: perduto, ingressi: primavera.ingressi,
                                     migliorati: primavera.migliorati, miglioramentiPerduti: primavera.perduti)]
    }

    // MARK: - L'esito della campagna (RDA-162)

    /// Vero se l'esito è quello della campagna che il regno ha aperta: stesso fronte, stesso anno.
    public func accetta(_ esito: EsitoCampagna, stato: StatoRegno) -> Bool {
        stato.campagna.fronteAperto == esito.fronte && esito.anno == stato.anno
    }

    /// Piega sul regno l'esito della campagna conclusa (01 §2.6). È puro — funzione dei soli esito
    /// e stato — sicché rigiocare il giornale del regno, dove l'esito è iscritto come riga a sé,
    /// riproduce il regno senza rileggere i file della campagna. Di ciò che era partito resta ciò
    /// che rientra: i caduti non tornano (01 §4.12: il reintegro avviene soltanto in patria). Ciò
    /// che il giocatore aveva tenuto in patria resta com'era.
    public func applicaEsito(_ esito: EsitoCampagna, in stato: inout StatoRegno) -> [EventoRegno] {
        precondition(accetta(esito, stato: stato), "esito.di.una.campagna.non.aperta")
        stato.campagna = .conclusa(esito)
        stato.forze = stato.forze.dopoLaCampagna(rientrano: esito.superstiti)
        // Il regno AVVERSARIO riceve lo stesso esito, visto dalla sua parte (incarico 33): al posto del
        // presidio che era su quel fronte ha ciò che il fronte gli restituisce, e l'inverno gli darà
        // l'entrata che quell'esito comporta, con la regola del giocatore. Ciò che la campagna ha fatto
        // sapere di lui su quel fronte vale per le notizie dell'inverno che segue (01 §5.9.1.7).
        if var avversario = stato.regnoAvversario, let tornano = esito.superstitiAvversari {
            // Chi era partito per quel fronte: il presidio di primavera; e, nelle campagne della seconda
            // edizione (incarico 37), anche le sue reclute d'estate e d'autunno, che ora raggiungono il fronte
            // nell'anno come quelle del giocatore.
            let delPresidio = avversario.forze(sul: esito.fronte)
            let partite = Set(esito.riservaAvversaria == nil ? delPresidio.sulFronteInPrimavera.map(\.nome)
                                                             : delPresidio.nomiDiChiParteConLaCampagna)
            var dopo = avversario.regno.forze.dopoLaCampagnaAvversaria(partite: partite, rientrano: tornano,
                                                                      nomi: nomiAvversari)
            // LA RISERVA CHIAMATA torna alla riserva (progetto d'insieme §5.2): ciò che ne resta prende il
            // posto di ciò che era partito, e non presidia alcun fronte.
            if let resta = esito.riservaAvversaria {
                let chiamata = Set(avversario.riserva.nomiDiChiSiPuoChiamare)
                let conLaRiserva = dopo.forze.dopoLaCampagnaAvversaria(partite: chiamata, rientrano: resta,
                                                                       nomi: nomiAvversari)
                dopo = (conLaRiserva.forze, dopo.rientrate)
            }
            avversario.regno.campagna = .conclusa(esito.perLAvversario)
            avversario.regno.forze = dopo.forze
            for nome in partite { avversario.presidi[nome] = nil }
            for nome in dopo.rientrate { avversario.presidi[nome] = esito.fronte }
            avversario.conoscenza[esito.fronte] = esito.conoscenza ?? .nessuna
            stato.regnoAvversario = avversario
        }
        annota(.campagnaConclusa(fronte: esito.fronte, modo: esito.modo, vincitore: esito.vincitore),
               in: &stato)
        // Gli uomini dei gruppi che avevano lasciato il fronte perché non formavano più uno sciame sono
        // rientrati coi superstiti (01 §4.10.2; incarico 34): sono già nelle forze, e il registro dice dove.
        for rientro in esito.rientratiInPatria ?? [] { annota(.superstitiRientrati(rientro), in: &stato) }
        return [.campagnaConclusa(esito: esito)]
    }

    // MARK: - Le notizie d'inverno (01 §5.9.1.6, §5.9.1.7; decisione del titolare del 4 dicembre 2026)

    /// I PUNTI di una notizia: l'inverno che avanza, e — più in fretta — ciò che la campagna dell'anno
    /// ha fatto sapere di quel regno: la penetrazione del fronte, la conquista, la ricognizione, le
    /// torri di osservazione. Tutti i pesi vengono dai dati.
    public func punti(arrivo: Int, conoscenza: ConoscenzaDelFronte) -> Int {
        let n = valori.notizie
        return max(0, arrivo - 1) * n.puntiPerArrivo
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
    public func notizia(su avversario: RegnoAvversario, fronte: IdentificatoreDati, arrivo: Int) -> Notizia {
        let punti = punti(arrivo: arrivo, conoscenza: avversario.conoscenza(del: fronte))
        let livello = valori.notizie.livello(per: punti)
        let passi = valori.notizie.livelli[livello - 1]
        let attesa = consistenzaNota(di: avversario, sul: fronte)
        return Notizia(fronte: fronte, arrivo: arrivo, punti: punti, livello: livello,
                       misura: Self.intervallo(attesa.misura, passo: passi.passoMisura, daUno: false),
                       unita: passi.passoUnita.map { Self.intervallo(attesa.unita, passo: $0, daUno: true) })
    }

    /// LA NOTIZIA SULLA RISERVA (progetto d'insieme §5.2; incarico 37): ciò che il regno avversario tiene in
    /// patria in armi nel momento in cui la notizia parte, con le leve già ordinate che vi andranno. Si
    /// precisa soltanto con l'avanzare dell'inverno: nessuna campagna la fa conoscere meglio, perché non sta
    /// su alcun fronte.
    public func notiziaDellaRiserva(su avversario: RegnoAvversario, arrivo: Int) -> Notizia {
        let punti = punti(arrivo: arrivo, conoscenza: .nessuna)
        let livello = valori.notizie.livello(per: punti)
        let passi = valori.notizie.livelli[livello - 1]
        let attesa = inPrimavera(avversario).riserva.consistenzaInArmi
        return Notizia(fronte: Notizia.riserva, arrivo: arrivo, punti: punti, livello: livello,
                       misura: Self.intervallo(attesa.misura, passo: passi.passoMisura, daUno: false),
                       unita: passi.passoUnita.map { Self.intervallo(attesa.unita, passo: $0, daUno: true) })
    }

    /// CIÒ CHE UNA NOTIZIA CONTA, prima di dirlo per intervalli: il presidio che il regno avversario
    /// ha su quel fronte e le leve già ordinate che per la primavera vi saranno. È ciò che c'è nel
    /// momento in cui la notizia parte; non ciò che ci sarà, perché il governo può ancora ordinare.
    public func consistenzaNota(di avversario: RegnoAvversario, sul fronte: IdentificatoreDati) -> ForzeDelRegno.Consistenza {
        inPrimavera(avversario).forze(sul: fronte).consistenzaInPrimavera
    }

    /// Il regno avversario come sarà in primavera se da qui in poi non ordina altro: le leve ordinate
    /// entrate nelle forze e assegnate ai fronti, con le stesse regole con cui accadrà davvero —
    /// sicché la stima di una notizia e il fatto non possono divergere per costruzione.
    func inPrimavera(_ avversario: RegnoAvversario) -> RegnoAvversario {
        var futuro = avversario
        let leve = avversario.regno.lavori.filter { $0.effetto.specie == .recluta }
            .map { (effetto: $0.effetto, pronto: $0.pronto) }
        futuro.regno.forze = avversario.regno.forze.conLeLeve(leve, anno: avversario.regno.anno, nomi: nomiAvversari)
        assegnaAiFronti(&futuro)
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
    func assegnaAiFronti(_ avversario: inout RegnoAvversario) {
        Self.riallinea(&avversario)
        let fronti = valori.fronti.map(\.identificatore).filter { self.fronti[$0] != nil }
        guard !fronti.isEmpty else { return }
        var inPatria = Set(avversario.regno.forze.nomiDelleUnitaInPatria)
        // OGNI FRONTE HA UN PRESIDIO (progetto d'insieme §5.2): prima di ogni quota, il fronte rimasto senza
        // nulla in armi riceve la prima unità in armi che c'è già o arriva in primavera — fra le nuove, e se
        // non ce ne sono dalla riserva, la più grande. Un fronte vuoto è un fronte che non si può difendere,
        // e contro il quale nemmeno si apre una campagna.
        if valori.avversari.quotaRiserva != nil {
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
            if let quota = valori.avversari.quotaRiserva, misura > 0 {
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
        guard let avversario = stato.regnoAvversario else { return [] }
        stato.notizie = valori.fronti.map(\.identificatore).filter { fronti[$0] != nil }
            .map { notizia(su: avversario, fronte: $0, arrivo: arrivo) }
        // La riserva ha la sua notizia, dopo quelle dei fronti (progetto d'insieme §5.2; incarico 37): chi
        // sceglie un fronte deve poter sapere che cosa vi accorrerà.
        if valori.avversari.quotaRiserva != nil { stato.notizie.append(notiziaDellaRiserva(su: avversario, arrivo: arrivo)) }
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
        guard let stazione = stato.momento.stazione, let avversario = stato.regnoAvversario else { return [] }
        var ordini: [OrdineDelGoverno] = []
        var regno = avversario.regno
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
        if stazione < MomentoDellAnno.stazioniInvernali {
            for voce in valori.voci { _ = ordina(voce) }
        } else {
            var rifiutiDiFila = 0, indice = 0
            while rifiutiDiFila < valori.voci.count {
                if ordina(valori.voci[indice % valori.voci.count]) { rifiutiDiFila = 0 } else { rifiutiDiFila += 1 }
                indice += 1
            }
        }
        return ordini
    }

    /// Vero se l'ordine è valido per il governo avversario, adesso.
    public func valida(_ ordine: OrdineDelGoverno, stato: StatoRegno) -> Bool {
        guard let avversario = stato.regnoAvversario else { return false }
        return valida(ordine.comando, stato: avversario.regno).eValido
    }

    /// Applica l'ordine del governo al suo regno. Precondizione: l'ordine è valido.
    public func applica(_ ordine: OrdineDelGoverno, in stato: inout StatoRegno) {
        guard let avversario = stato.regnoAvversario else {
            preconditionFailure("ordine.di.un.governo.senza.regno")
        }
        stato.regnoAvversario?.regno = applica(ordine.comando, stato: avversario.regno).0
    }

    /// Vero se il comando apre una schermata dell'inverno: è dopo di esso che il governo ordina.
    public func apreUnaSchermata(_ comando: ComandoRegno, dopo stato: StatoRegno) -> Bool {
        switch comando {
        case .attendiInverno: return stato.momento.eInverno
        case .prosegui: return stato.momento.eInverno
        case .apriCampagna, .ordina, .destina: return false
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
