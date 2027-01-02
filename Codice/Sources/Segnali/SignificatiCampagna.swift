import Foundation
import Dati
import Motore

/// La traduzione degli eventi della campagna in significato e annuncio (05 §10.7),
/// gemella di `TraduttoreEventi` per la battaglia: stessa struttura, stesse regole,
/// perché il giocatore impari un modo solo (00 §7.1). Parte neutra e collaudabile:
/// nessun canale di piattaforma.
public struct TraduttoreEventiCampagna: Sendable {
    let testi: Testi
    /// La parte che ascolta: gli eventi si annunciano dal suo punto di vista.
    let parte: Parte

    public init(testi: Testi, parte: Parte) {
        self.testi = testi
        self.parte = parte
    }

    /// Vero se l'annuncio dell'evento SUPERA quelli ancora in attesa (05 §10.7, §11.6; incarico 30).
    /// Vale per la sola conclusione della campagna: conclusa la campagna, i fatti del fronte non
    /// ancora pronunciati riguardano una partita finita, e la dichiarazione di conclusione dice
    /// com'è andata. Ogni altro evento si accoda.
    public static func supera(_ evento: EventoCampagna) -> Bool {
        if case .campagnaConclusa = evento { return true }
        return false
    }

    /// Vero se all'evento segue un'ALTRA SCHERMATA (incarico 32): conclusa la campagna si torna in
    /// patria, alla dichiarazione di conclusione. Il punto dei segnali lo chiede prima di consegnare i
    /// fatti dell'azione, perché li accompagnino a priorità alta (RDA-183).
    public static func cambiaSchermata(_ evento: EventoCampagna) -> Bool {
        if case .campagnaConclusa = evento { return true }
        return false
    }

    // MARK: - Il nesso fra l'ultima battaglia e la conclusione (S33k; incarico 37)

    /// IL NESSO FRA L'ULTIMA BATTAGLIA E LA CONCLUSIONE DELLA CAMPAGNA, quando i due esiti sono OPPOSTI.
    ///
    /// Una campagna si conclude per annientamento al ritorno da una battaglia, quando una delle due parti
    /// non ha più gruppi armati sul fronte (01 §5.18, RDA-164). Di solito l'esito della battaglia e quello
    /// della campagna vanno insieme. Non sempre. Il gruppo che VINCE la battaglia può uscirne con atomi che
    /// non bastano più a formare uno sciame, e allora lascia il fronte e rientra (01 §4.10.2); oppure può
    /// uscirne annientato, perché sconfitto è chi dichiara per primo la ritirata, quali che siano le
    /// perdite (01 §15.2.2). Se era l'ultimo gruppo armato della sua parte, la campagna la vince chi quella
    /// battaglia l'ha perduta. Fino alla build 36 si sentiva «Sconfitta: le tue forze sono state annientate»
    /// e subito «Campagna conclusa: l'avversario non ha più gruppi armati. Hai vinto», senza nulla che
    /// legasse le due cose (S33k, sentito in tre partite del tester su quattro): la frase dell'esito della
    /// battaglia e quella dei superstiti che rientrano erano superate dalla conclusione prima di essere dette.
    ///
    /// IL NESSO NON DECIDE CHI VINCE: LO LEGGE. A chi vada la campagna quando le due parti restano INSIEME
    /// senza gruppi armati è una regola del Motore, che cambia con l'edizione delle regole (fino alla prima
    /// la decide un vantaggio del giocatore; dalla seconda, progetto d'insieme 7.1, il fronte va a chi ha
    /// vinto quella battaglia, e allora battaglia e campagna vanno insieme e non c'è nesso da dire). Qui si
    /// leggono soltanto due cose, dai fatti dell'azione o dallo stato: chi ha vinto l'ultima battaglia, e
    /// chi il Motore ha dichiarato vincitore della campagna. Le frasi dicono di chi ha perduto la campagna
    /// che non ha più gruppi armati — che è ciò per cui una campagna si conclude per annientamento —, e non
    /// dicono nulla dei gruppi di chi l'ha vinta.
    public enum NessoDellaConclusione: Hashable, Sendable {
        /// Come il gruppo che ha vinto l'ultima battaglia ha lasciato il fronte.
        public enum Uscita: Hashable, Sendable {
            /// Di ciò che era sceso in campo non è rimasto nulla.
            case annientato
            /// Ne è uscito con questi atomi, che non bastavano a formare uno sciame, ed è rientrato.
            case rientrato(atomi: Int)
        }
        /// Chi ascolta ha PERDUTO l'ultima battaglia e VINTO la campagna, perché la formazione avversaria
        /// che l'ha vinta ha lasciato il fronte. `avversari` è nullo quando non si sa come: lo stato di una
        /// campagna conclusa non lo dice sempre (`nesso(dellaConclusioneDi:)`), e allora la frase dice il
        /// solo nesso, senza un perché che potrebbe essere falso.
        case vintaDopoUnaBattagliaPersa(avversari: Uscita?)
        /// Chi ascolta ha VINTO l'ultima battaglia e PERDUTO la campagna, perché il suo gruppo ha lasciato
        /// il fronte: col suo nome se è rientrato, senza se è stato annientato.
        case perdutaDopoUnaBattagliaVinta(gruppo: IdentificatoreDati?, propri: Uscita)
    }

    /// Il nesso letto sui FATTI DI UN'AZIONE SOLA, il ritorno da una battaglia: l'esito della battaglia, i
    /// superstiti che lasciano il fronte, la conclusione per annientamento. Nullo se la campagna non si
    /// conclude lì per annientamento, o se battaglia e campagna hanno lo stesso esito. È esatto: i fatti
    /// dell'azione dicono chi è rientrato, e chi non è rientrato e non c'è più è stato annientato.
    public static func nesso(fra eventi: [EventoCampagna], parte: Parte) -> NessoDellaConclusione? {
        var battagliaPersa: Bool?
        var rientri: [(parte: Parte, nome: IdentificatoreDati, atomi: Int)] = []
        for evento in eventi {
            switch evento {
            case .battagliaConclusa(_, let giocatoreSconfitto):
                battagliaPersa = (parte == .giocatore) == giocatoreSconfitto
                rientri = []
            case .superstitiRientrati(_, let nome, let diChi, _, let atomi):
                rientri.append((diChi, nome, atomi))
            case .campagnaConclusa(let modo, let vincitore):
                guard modo == .annientamento, let battagliaPersa, let vincitore else { return nil }
                let vinta = vincitore == parte
                if vinta, battagliaPersa {
                    let suoi = rientri.last { $0.parte != parte }
                    return .vintaDopoUnaBattagliaPersa(avversari: suoi.map { .rientrato(atomi: $0.atomi) } ?? .annientato)
                }
                if !vinta, !battagliaPersa {
                    let miei = rientri.last { $0.parte == parte }
                    return .perdutaDopoUnaBattagliaVinta(gruppo: miei?.nome,
                                                         propri: miei.map { .rientrato(atomi: $0.atomi) } ?? .annientato)
                }
                return nil
            default:
                break
            }
        }
        return nil
    }

    /// Lo stesso nesso letto sullo STATO di una campagna CONCLUSA, dalla parte del giocatore: serve alla
    /// dichiarazione di conclusione quando i fatti dell'azione non ci sono più, cioè alla ripresa di una
    /// campagna conclusa il cui esito non era ancora arrivato in patria. L'esito dell'ultima battaglia è
    /// nel registro, che le annota tutte (01 §5.17.1), e vi è annotato il ritorno in patria dei PROPRI
    /// superstiti (02 §6.5.7): per il proprio gruppo il nesso è esatto. Il ritorno dei superstiti
    /// avversari il registro non lo annota: lo stato dice chi di loro ha lasciato il fronte, nell'ordine,
    /// ma non in quale battaglia. Se nessuna formazione avversaria lo ha mai lasciato, quella dell'ultima
    /// battaglia è stata annientata; altrimenti il come resta non detto, e la frase dice il solo nesso.
    public static func nesso(dellaConclusioneDi stato: StatoCampagna) -> NessoDellaConclusione? {
        guard let conclusione = stato.conclusione, conclusione.modo == .annientamento,
              let vincitore = conclusione.vincitore else { return nil }
        var ultima: (posto: Int, giocatoreSconfitto: Bool)?
        for (posto, voce) in stato.registro.enumerated() {
            if case .battagliaConclusa(_, let sconfitto) = voce.fatto { ultima = (posto, sconfitto) }
        }
        guard let ultima else { return nil }
        let vinta = vincitore == .giocatore
        // Ciò che la frase afferma di chi ha perduto la campagna — che non ha più gruppi armati — si legge
        // sullo stato, e se lo stato non lo dice la frase non si usa: resta quella che dichiara il solo esito.
        if vinta, ultima.giocatoreSconfitto {
            guard stato.gruppiArmati(di: .avversario) == 0 else { return nil }
            let usciti = (stato.rientratiInPatria ?? []).contains { $0.parte == .avversario && $0.feriti != true }
            return .vintaDopoUnaBattagliaPersa(avversari: usciti ? nil : .annientato)
        }
        if !vinta, !ultima.giocatoreSconfitto {
            guard stato.gruppiArmati(di: .giocatore) == 0 else { return nil }
            for voce in stato.registro[(ultima.posto + 1)...] {
                if case .superstitiRientrati(let gruppo, _, let atomi) = voce.fatto {
                    return .perdutaDopoUnaBattagliaVinta(gruppo: gruppo, propri: .rientrato(atomi: atomi))
                }
            }
            return .perdutaDopoUnaBattagliaVinta(gruppo: nil, propri: .annientato)
        }
        return nil
    }

    /// La frase della conclusione che DICE IL NESSO: una frase intera per ciascun caso, coi suoi segnaposto
    /// (00 §14.2), al posto di quella che dichiara il solo esito della campagna.
    public func conclusione(col nesso: NessoDellaConclusione, verbosita: Verbosita) -> TestoLocalizzato {
        switch nesso {
        case .vintaDopoUnaBattagliaPersa(.rientrato(let atomi)?):
            return testi.frase("campagna.conclusa_vittoria_dopo_battaglia_persa", verbosita: verbosita, atomi)
        case .vintaDopoUnaBattagliaPersa(.annientato?):
            return testi.frase("campagna.conclusa_vittoria_dopo_battaglia_persa_annientata", verbosita: verbosita)
        case .vintaDopoUnaBattagliaPersa(nil):
            return testi.frase("campagna.conclusa_vittoria_dopo_battaglia_persa_comunque", verbosita: verbosita)
        case .perdutaDopoUnaBattagliaVinta(let gruppo?, .rientrato(let atomi)):
            return testi.frase("campagna.conclusa_sconfitta_dopo_battaglia_vinta", soggetto: soggetto(gruppo),
                               verbosita: verbosita, atomi)
        case .perdutaDopoUnaBattagliaVinta:
            return testi.frase("campagna.conclusa_sconfitta_dopo_battaglia_vinta_annientato", verbosita: verbosita)
        }
    }

    /// GLI ANNUNCI DEI FATTI DI UN'AZIONE SOLA, uno per fatto e nello stesso ordine; nullo per il fatto che
    /// non si annuncia. È la via per cui il punto dei segnali traduce i fatti della campagna (incarico 37):
    /// presi tutti insieme, la conclusione che nasce da una battaglia dall'esito opposto ne dice il nesso.
    public func annunci(per eventi: [EventoCampagna], verbosita: Verbosita) -> [AnnuncioDaDire?] {
        let nesso = Self.nesso(fra: eventi, parte: parte)
        return eventi.map { evento in
            if case .campagnaConclusa = evento, let nesso {
                return AnnuncioDaDire(testo: conclusione(col: nesso, verbosita: verbosita), supera: true)
            }
            return annuncio(per: evento, verbosita: verbosita)
                .map { AnnuncioDaDire(testo: $0, supera: Self.supera(evento)) }
        }
    }

    /// La chiave del termine della stanchezza (02 §4.4.1.2; incarico 41): lieve dopo una marcia forzata, grave dopo
    /// due o più.
    public static func chiave(dellaStanchezza marce: Int) -> String { marce >= 2 ? "stanchezza.grave" : "stanchezza.lieve" }

    /// Il significato di segnale per l'evento, se l'evento ne merita uno.
    ///
    /// La chiusura della giornata NON ha segnale tattile né sonoro proprio: il tetto
    /// dei significati di 02 §11.5 è chiuso a quindici e l'elenco degli eventi
    /// rimasti fuori con suono dedicato è anch'esso chiuso (02 §11.7.1). La
    /// chiusura è d'altronde la conseguenza immediata dell'ultimo ordine del
    /// giocatore, che porta già il segnale di conferma, e resta recuperabile nel
    /// registro (02 §6.6.1). Aggiungere un sedicesimo significato per un fatto che
    /// arriva sempre subito dopo un segnale sarebbe carico senza informazione.
    public func significato(per evento: EventoCampagna) -> SignificatoSegnale? {
        switch evento {
        case .marciaOrdinata, .presidioOrdinato, .marciaRevocata: return .conferma
        // La divisione e la riunione sono decise dal giocatore e portano il segnale di
        // conferma del proprio ordine, come la marcia e il presidio: nessun sedicesimo
        // significato (02 §11.5).
        case .gruppoDiviso, .gruppiRiuniti: return .conferma
        // Il riordino degli assetti (incarico 33) è un ordine del giocatore come gli altri: conferma.
        case .assettiRiordinati, .marciaForzataOrdinata, .riposoOrdinato, .rinforzoOrdinato, .manutenzioneOrdinata: return .conferma
        // Il compimento di una marcia lunga è un fatto non deciso dal giocatore e ha
        // il proprio significato tattile già assegnato: `marcia_completata`, famiglia
        // della navigazione (02 §11.7.1). Non è una conferma di un ordine.
        case .marciaCompiuta: return .marciaCompletata
        // Il rifornimento che si interrompe e la sosta imposta che ne consegue portano
        // lo stesso segnale dedicato `rifornimento_interrotto` (02 §11.7.1): un solo
        // richiamo tattile «bada al rifornimento», e le parole dicono se è il primo
        // giorno di digiuno o la sosta imposta. Il tetto dei significati resta chiuso
        // (02 §11.5): non se ne aggiunge uno per la sosta.
        case .rifornimentoInterrotto, .sostaDiRifornimento: return .rifornimentoInterrotto
        // La ripresa è una buona notizia e non chiede attenzione: nessun segnale
        // tattile proprio — non esiste nel tetto chiuso e non se ne aggiunge — ma
        // l'annuncio parlato la dice (02 §8.7), come per la chiusura della giornata.
        case .rifornimentoRipreso: return nil
        // I viveri (incarico 39): pochi o finiti chiedono attenzione col segnale del rifornimento, lo stesso
        // del taglio — nessun significato nuovo (02 §11.5) —; l'uscita dalla portata della catena e la
        // raccolta si dicono a parole soltanto.
        case .viveri(_, _, _, let fatto, _):
            switch fatto {
            case .scarsi, .finiti: return .rifornimentoInterrotto
            case .oltreLaCatena, .raccolti: return nil
            }
        // Le macchine logore o guaste (incarico 43) si dicono a parole: il tetto dei significati è chiuso (02 §11.5).
        case .macchinePeggiorate: return nil
        case .giornataChiusa, .giornataAperta: return nil
        // L'avvistamento di una formazione avversaria si annuncia a parole (02 §8.2.1),
        // ma NON ha un significato tattile proprio: il tetto dei quindici è chiuso
        // (02 §11.5) e l'elenco dei suoni dedicati (02 §11.7.1) non lo prevede; non se ne
        // conia uno, come per la ripresa del rifornimento. Il fuoco non è rubato.
        case .formazioneAvversariaAvvistata, .formazioneAvversariaNascosta: return nil
        // La mossa avversaria osservata (incarico 39) prende il posto dell'avvistamento e ne segue la regola:
        // si dice a parole, col suo senso, e non ha un significato tattile proprio.
        case .mossaAvversariaOsservata: return nil
        // Le azioni ORDINATE dal giocatore — esplorare, appostarsi, sabotare, studiare — portano
        // il segnale di conferma del proprio ordine, come la marcia e il presidio: nessun
        // sedicesimo significato (02 §11.5). L'esito parlato dice com'è andata (riuscita, a mani
        // vuote, notati, perduti; sabotaggio riuscito o fallito). Non esiste più la revoca
        // dell'imboscata (incarico 21): l'imboscata è un'azione che si rinnova.
        case .esplorazioneCompiuta, .imboscataOrdinata,
             .sabotaggioCompiuto, .studioCompiuto:
            return .conferma
        // Lo scatto dell'imboscata ha il proprio significato tattile GIÀ assegnato nel tetto
        // chiuso: `imboscata`, famiglia dell'allarme (02 §11.7.1, significato 12). Vale sempre —
        // imboscante o vittima — perché il giocatore è parte dello scatto.
        case .imboscataScattata: return .imboscata
        // La SCOPERTA di un'imboscata avversaria e la deduzione dell'itinerario si annunciano a
        // parole (02 §8.2.1) ed entrano nel registro, ma NON hanno segnale tattile: il tetto dei
        // quindici è chiuso (02 §11.5), come per l'avvistamento. Alla scoperta NON si dà l'allarme
        // dello scatto, che direbbe il falso — «è scattata» invece di «l'hai scoperta».
        case .imboscataScoperta, .direzioneDedotta: return nil
        // Una battaglia innescata ha il proprio significato tattile GIÀ registrato nel tetto
        // chiuso: `battaglia_in_sospeso`, famiglia dell'allarme (02 §11.7.1, significato 13),
        // predisposto senza produttore da una sessione precedente e ora acceso (incarico 24).
        // Vale sempre: il giocatore è parte di ogni battaglia.
        case .battagliaInnescata: return .battagliaInSospeso
        // La conclusione della battaglia si annuncia a parole (l'esito) ed entra nel registro,
        // ma NON aggiunge un significato tattile: il tetto è chiuso (02 §11.5) e il ritorno alla
        // mappa avviene per scelta del giocatore, non ruba il fuoco.
        case .battagliaConclusa: return nil
        // Il ritorno in patria dei superstiti (incarico 34) segue la conclusione della battaglia e si
        // annuncia a parole, come quella: il tetto dei significati tattili è chiuso (02 §11.5).
        case .superstitiRientrati: return nil
        // Il cambio di stagione e la conclusione della campagna (incarico 30) si annunciano a parole
        // e NON aggiungono un significato tattile: il tetto è chiuso (02 §11.5). La conclusione è
        // seguita dalla dichiarazione di conclusione, che è una schermata a sé (05 §9.3).
        case .stagioneCambiata, .campagnaConclusa: return nil
        // Il tempo che cambia (incarico 41) si dice a parole, come la stagione.
        case .tempoCambiato: return nil
        // L'arrivo di una formazione dalla patria (incarico 31) si annuncia a parole ed entra nel
        // registro; non aggiunge un significato tattile, perché il tetto è chiuso (02 §11.5) e il
        // segnale dei rinforzi appartiene al deck della battaglia (02 §5.4).
        case .arrivoDallaPatria: return nil
        // L'occupazione di un quartier generale (incarico 32) si annuncia a parole, all'attaccante e al
        // difensore; il tetto dei significati tattili è chiuso (02 §11.5).
        case .quartierGeneraleOccupato, .occupazioneProsegue, .occupazioneInterrotta,
             .quartierGeneralePreso: return nil
        // Ciò che accade a una fortezza (incarico 42) si dice a parole, come l'occupazione di un quartier generale; la
        // sortita porta con sé la battaglia, che ha già il suo allarme.
        case .fortezza: return nil
        }
    }

    /// Il nome parlato di un gruppo (01 §5.6.0.4), col suo genere (02 §4.6): termine del vocabolario
    /// chiuso, che entra nelle frasi soltanto come soggetto, nella forma scritta per il suo genere.
    private func soggetto(_ chiave: IdentificatoreDati) -> Soggetto {
        testi.soggetto(.gruppo, chiave)
    }

    /// Il nome parlato dell'ufficiale che comanda il fronte, se la mossa lo porta e il vocabolario lo conosce
    /// (progetto d'insieme §5.4): gli ufficiali di prova, che non hanno un nome da dire, non si nominano.
    private func nomeDellUfficiale(_ mossa: MossaOsservata) -> String? {
        guard let identificatore = mossa.ufficiale else { return nil }
        let chiave = UfficialeDelFronte.chiaveDelNome(identificatore)
        return testi.esiste(chiave, tavola: "Vocabolario") ? testi.termine(chiave).testo : nil
    }

    /// L'annuncio per l'evento, già risolto nel livello di verbosità e nella lingua.
    /// Restituisce nulla per gli eventi che non producono annuncio proattivo.
    public func annuncio(per evento: EventoCampagna, verbosita: Verbosita) -> TestoLocalizzato? {
        switch evento {
        case .marciaOrdinata(_, let chiave, _, let a, let giorni):
            // La marcia ordinata dichiara i giorni: la grandezza di origine che chi
            // ascolta riceve (01 §5.6.3.3), con il plurale di sistema.
            return testi.frase("campagna.marcia_ordinata", soggetto: soggetto(chiave),
                               verbosita: verbosita, a.riga, a.colonna, giorni)
        case .marciaCompiuta(_, let chiave, _, let a):
            return testi.frase("campagna.marcia_compiuta", soggetto: soggetto(chiave),
                               verbosita: verbosita, a.riga, a.colonna)
        case .marciaRevocata(_, let chiave, _, let giorniPersi):
            return testi.frase("campagna.marcia_revocata", soggetto: soggetto(chiave),
                               verbosita: verbosita, giorniPersi)
        case .presidioOrdinato(_, let chiave, let casella):
            return testi.frase("campagna.presidio_ordinato", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .gruppoDiviso(_, _, _, let chiaveDistaccamento, let a):
            // L'annuncio nomina il DISTACCAMENTO e dove è nato: è il fatto nuovo, e il
            // gruppo di origine resta dove il giocatore lo vede (01 §5.6.0.2).
            return testi.frase("campagna.gruppo_diviso", soggetto: soggetto(chiaveDistaccamento),
                               verbosita: verbosita, a.riga, a.colonna)
        case .gruppiRiuniti(_, let chiave, _, let casella):
            return testi.frase("campagna.gruppi_riuniti", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .marciaForzataOrdinata(_, let chiave, let casella, _, let stanchezza):
            // Dove arriva, e che cosa gli costa: la stanchezza che ne ha (01 §5.6.4; incarico 41).
            return testi.frase("campagna.marcia_forzata", soggetto: soggetto(chiave), verbosita: verbosita,
                               casella.riga, casella.colonna,
                               testi.termine(Self.chiave(dellaStanchezza: stanchezza)).testo)
        case .riposoOrdinato(_, let chiave, let casella):
            return testi.frase("campagna.riposo", soggetto: soggetto(chiave), verbosita: verbosita,
                               casella.riga, casella.colonna)
        case .manutenzioneOrdinata(_, let chiave, let casella):
            return testi.frase("campagna.manutenzione", soggetto: soggetto(chiave), verbosita: verbosita, casella.riga, casella.colonna)
        case .macchinePeggiorate(_, let chiave, _, let ora):
            // Senza la casella: la si trova col rotore, e la frase sta davanti alla chiusura della giornata.
            return ora == .guaste
                ? testi.frase("campagna.macchine_guaste", soggetto: soggetto(chiave), verbosita: verbosita)
                : testi.frase("campagna.macchine_logore", soggetto: soggetto(chiave), verbosita: verbosita)
        case .rinforzoOrdinato(_, let chiave, let casella):
            return testi.frase("campagna.rinforzo", soggetto: soggetto(chiave), verbosita: verbosita,
                               casella.riga, casella.colonna)
        case .assettiRiordinati(_, let chiave, _, let sciami, let resti):
            // L'annuncio dice ciò che il riordino ha dato: quanti sciami scenderanno in battaglia e
            // quanti atomi restano fuori (01 §4.10), che è ciò su cui si decide.
            return testi.frase("campagna.assetti_riordinati", soggetto: soggetto(chiave),
                               verbosita: verbosita, sciami, resti)
        case .giornataChiusa:
            // Un fatto solo, una frase sola: l'apertura porta già la chiusura.
            return nil
        case .giornataAperta(let giorno):
            return testi.frase("campagna.giornata_aperta", verbosita: verbosita, giorno)
        // I fatti del rifornimento si annunciano dal punto della catena in cui accadono,
        // col salto alla casella (02 §6.6). La ripresa è un annuncio a sé, distinto dallo
        // stato «rifornito» che non si annuncia mai (02 §8.7): dice il passaggio, non la
        // quiete.
        case .rifornimentoInterrotto(_, let chiave, let casella):
            return testi.frase("campagna.rifornimento_interrotto", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .sostaDiRifornimento(_, let chiave, let casella):
            return testi.frase("campagna.sosta_di_rifornimento", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .rifornimentoRipreso(_, let chiave, let casella):
            return testi.frase("campagna.rifornimento_ripreso", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .viveri(_, let chiave, let casella, let fatto, let giorni):
            // I giorni prima del luogo: la forma sintetica li dice e tace la casella.
            return testi.frase("campagna.viveri." + fatto.rawValue, soggetto: soggetto(chiave),
                               verbosita: verbosita, giorni, casella.riga, casella.colonna)
        case .formazioneAvversariaAvvistata(let casella):
            // Il fatto e il luogo, senza nome né volume (02 §6.4.1): «una formazione
            // avversaria, e dove». È la mossa avversaria che il giocatore apprende.
            return testi.frase("campagna.formazione_avvistata", verbosita: verbosita,
                               casella.riga, casella.colonna)
        case .formazioneAvversariaNascosta(let casella):
            return testi.frase("campagna.formazione_nascosta", verbosita: verbosita,
                               casella.riga, casella.colonna)
        case .mossaAvversariaOsservata(let mossa):
            // LA MOSSA COL SUO SENSO (01 §14.5; progetto d'insieme §5.4; incarico 39): una frase intera per
            // ciascun senso, e un'altra quando il fronte ha un ufficiale, che ne è il soggetto — è lui che
            // muove. Il luogo è dove la formazione è ora, o la casella che ha lasciato se non è più in vista.
            // A verbosità sintetica il nome cade: restano il senso e il luogo.
            let casella = mossa.luogo
            if verbosita != .sintetico, let nome = nomeDellUfficiale(mossa) {
                return testi.frase("campagna.mossa_" + mossa.chiave + "_ufficiale", verbosita: verbosita,
                                   nome, casella.riga, casella.colonna)
            }
            return testi.frase("campagna.mossa_" + mossa.chiave, verbosita: verbosita, casella.riga, casella.colonna)
        case .esplorazioneCompiuta(_, _, let chiave, let casella, let esito):
            // L'annuncio varia con l'esito deterministico (01 §5.4): area rivelata, a mani
            // vuote, notati, perduti. Ciascuno la propria frase, col nome dell'esploratore e,
            // dove serve, il luogo per portarvi il fuoco.
            switch esito {
            case .riuscita:
                return testi.frase("campagna.esplorazione_riuscita", soggetto: soggetto(chiave),
                                   verbosita: verbosita, casella.riga, casella.colonna)
            case .aManiVuote:
                return testi.frase("campagna.esplorazione_a_mani_vuote", soggetto: soggetto(chiave), verbosita: verbosita)
            case .notati:
                return testi.frase("campagna.esploratori_notati", soggetto: soggetto(chiave),
                                   verbosita: verbosita, casella.riga, casella.colonna)
            case .perduti:
                return testi.frase("campagna.esploratori_perduti", soggetto: soggetto(chiave),
                                   verbosita: verbosita, casella.riga, casella.colonna)
            }
        case .imboscataOrdinata(_, let chiave, let casella):
            return testi.frase("campagna.imboscata_ordinata", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .imboscataScoperta(_, let casella):
            // La scoperta: la ricognizione ha trovato un'imboscata avversaria, e dove (02 §6.4.1).
            // Senza il nome dell'appostato (non lo si conosce). La parte è sempre il giocatore
            // quando l'annuncio lo raggiunge (proiettaPerIlGiocatore lo filtra).
            return testi.frase("campagna.imboscata_scoperta", verbosita: verbosita,
                               casella.riga, casella.colonna)
        case .sabotaggioCompiuto(_, let chiave, let casella, let riuscito):
            // Riuscito: una formazione avversaria è dispersa in un luogo. Fallito: gli
            // esploratori si sono fatti notare. Il nome è quello del gruppo che sabota (proprio).
            return riuscito
                ? testi.frase("campagna.sabotaggio_riuscito", soggetto: soggetto(chiave),
                              verbosita: verbosita, casella.riga, casella.colonna)
                : testi.frase("campagna.sabotaggio_fallito", soggetto: soggetto(chiave),
                              verbosita: verbosita, casella.riga, casella.colonna)
        case .studioCompiuto(_, let chiave, let casella):
            return testi.frase("campagna.formazione_studiata", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .imboscataScattata(let casella):
            // Il fatto e il luogo (02 §6.4.1): «un'imboscata è scattata, e dove». Vale
            // imboscante o vittima; il giocatore ne è parte.
            return testi.frase("campagna.imboscata_scattata", verbosita: verbosita,
                               casella.riga, casella.colonna)
        case .direzioneDedotta(let casella):
            // La deduzione: una colonna segue una strada, e da dove è stata osservata
            // (01 §5.10.1). Senza nome della colonna (02 §6.4.1).
            return testi.frase("campagna.direzione_dedotta", verbosita: verbosita,
                               casella.riga, casella.colonna)
        case .battagliaInnescata(let casella, let daImboscata):
            // Il fatto e il luogo: «battaglia in sospeso, e dove». L'annuncio distingue lo scontro
            // nato da un'imboscata da quello ordinario, così che il giocatore sappia se avrà — o
            // subirà — il vantaggio della sorpresa (01 §9.3.2). Non forza il passaggio (02 §5.6).
            return testi.frase(daImboscata ? "campagna.battaglia_innescata_imboscata"
                                           : "campagna.battaglia_innescata",
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .battagliaConclusa(let casella, let giocatoreSconfitto):
            // Chi torna sulla mappa sente com'è andata: vinta o persa, e dove (01 §15.3).
            return testi.frase(giocatoreSconfitto ? "campagna.battaglia_persa"
                                                   : "campagna.battaglia_vinta",
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .superstitiRientrati(_, let chiave, let diChi, _, let atomi):
            // Chi lascia la mappa, con quanti atomi, e che rientra in patria (01 §4.10.2; decisione del
            // titolare del 5 dicembre 2026; incarico 34): il proprio gruppo col suo nome, che è il soggetto;
            // quello avversario senza nome, come ogni formazione avversaria (02 §6.4.1), che rientra nel suo
            // regno. Il luogo l'ha appena detto l'annuncio dell'esito della battaglia, che precede.
            if diChi == parte {
                return testi.frase("campagna.superstiti_rientrati", soggetto: soggetto(chiave),
                                   verbosita: verbosita, atomi)
            }
            return testi.frase("campagna.superstiti_avversari_rientrati", verbosita: verbosita, atomi)
        case .tempoCambiato(let piove):
            return testi.frase(piove ? "campagna.comincia_a_piovere" : "campagna.smette_di_piovere", verbosita: verbosita)
        case .stagioneCambiata(let stagione):
            // Il termine della stagione è del vocabolario chiuso (02 §4.4.5) e sta in coda alla
            // frase, dove non chiede alcun accordo.
            return testi.frase("campagna.stagione_cambiata", verbosita: verbosita,
                               testi.termine(stagione.chiaveTesto).testo)
        case .campagnaConclusa(let modo, let vincitore):
            return testi.frase(Self.chiaveDellaConclusione(modo: modo, vincitore: vincitore, parte: parte),
                               verbosita: verbosita)
        case .arrivoDallaPatria(_, let chiave, let casella):
            // Chi arriva e dove è entrato (01 §5.2.1): il nome è il soggetto, il luogo consente
            // di portarvi il fuoco dal registro.
            return testi.frase("campagna.arrivo_dalla_patria", soggetto: soggetto(chiave),
                               verbosita: verbosita, casella.riga, casella.colonna)
        // L'occupazione di un quartier generale (02 §6.5.6; incarico 32): una frase intera per ciascuna
        // delle due parti, chi occupa e chi è occupato, con le giornate che mancano.
        case .quartierGeneraleOccupato(let casella, let occupante, let mancano):
            return testi.frase(occupante == parte ? "campagna.qg_avversario_occupato" : "campagna.qg_proprio_occupato",
                               verbosita: verbosita, casella.riga, casella.colonna, mancano)
        case .occupazioneProsegue(_, let occupante, let mancano):
            return testi.frase(occupante == parte ? "campagna.qg_avversario_tenuto" : "campagna.qg_proprio_tenuto",
                               verbosita: verbosita, mancano)
        case .occupazioneInterrotta(_, let occupante):
            return testi.frase(occupante == parte ? "campagna.qg_avversario_lasciato" : "campagna.qg_proprio_liberato",
                               verbosita: verbosita)
        case .quartierGeneralePreso(let casella, let occupante):
            return testi.frase(occupante == parte ? "campagna.qg_avversario_caduto" : "campagna.qg_proprio_caduto",
                               verbosita: verbosita, casella.riga, casella.colonna)
        case .fortezza(let fatto):
            // Una frase intera per ciascun fatto e per ciascuna parte (01 §5.14.3, §8 bis; incarico 42). Il luogo lo dice
            // chi comincia qualcosa; chi la prosegue o la finisce dice quanto manca, o niente.
            let chiave = "campagna.fortezza." + fatto.chiaveTesto(per: parte)
            switch fatto.che {
            case .occupata(let mancano):
                return testi.frase(chiave, verbosita: verbosita, fatto.casella.riga, fatto.casella.colonna, mancano)
            case .tenuta(let mancano): return testi.frase(chiave, verbosita: verbosita, mancano)
            case .presa, .bloccata: return testi.frase(chiave, verbosita: verbosita, fatto.casella.riga, fatto.casella.colonna)
            case .sortita(let contro): return testi.frase(chiave, verbosita: verbosita, contro.riga, contro.colonna)
            case .liberata, .sortitaImminente: return testi.frase(chiave, verbosita: verbosita)
            }
        }
    }

    /// LA PRESENTAZIONE DELL'UFFICIALE PRIMA DELLA BATTAGLIA (01 §14.5; progetto d'insieme §5.4; incarico 39):
    /// il nome, la fama, e quanto è noto sul suo conto — le battaglie già combattute contro di lui su questo
    /// fronte, vinte e perse; alla prima lo dice. Una frase intera per ciascuno dei due casi (00 §14.2), con
    /// gli stessi termini con cui l'informazione di stato del fronte dice chi lo comanda. La fama è un termine
    /// che non cambia col genere di chi la porta, e la frase non ha pronomi che lo chiedano.
    public func presentazione(_ presentazione: VistaCampagna.PresentazioneDellUfficiale) -> TestoLocalizzato {
        let nome = testi.termine(presentazione.ufficiale.chiaveDelNome).testo
        let fama = testi.termine(presentazione.ufficiale.fama.chiaveTesto).testo
        guard presentazione.battaglieVinte + presentazione.battagliePerse > 0 else {
            return testi.frase("battaglia.ufficiale_prima_battaglia", nome, fama)
        }
        return testi.frase("battaglia.ufficiale", nome, fama, presentazione.battaglieVinte, presentazione.battagliePerse)
    }

    /// Perché l'esercito non si può richiamare in patria (01 §5.18.2, 02 §6.5; incarico 32): il motivo,
    /// col gruppo che lo impedisce e dov'è, perché non si debba ricostruirlo per tentativi.
    public func impedimento(_ impedimento: ImpedimentoDelRichiamo) -> TestoLocalizzato {
        switch impedimento {
        case .senzaPatria, .campagnaConclusa:
            return testi.termine(MotivoNonValidoCampagna.campagnaConclusa.rawValue)
        case .battagliaInSospeso(let casella):
            return testi.frase("richiamo.battaglia_in_sospeso",
                               testi.termine(MotivoNonValidoCampagna.battagliaInSospeso.rawValue).testo,
                               casella.riga, casella.colonna)
        case .rifornimentoTagliato(let gruppo, let casella):
            return testi.frase("richiamo.rifornimento_tagliato", soggetto: soggetto(gruppo),
                               casella.riga, casella.colonna)
        case .nemicoAlleSpalle(let gruppo, let casella):
            return testi.frase("richiamo.nemico_alle_spalle", soggetto: soggetto(gruppo),
                               casella.riga, casella.colonna)
        case .aContatto(let gruppo, let casella):
            return testi.frase("richiamo.a_contatto", soggetto: soggetto(gruppo), casella.riga, casella.colonna)
        case .inPatria:
            return testi.frase("richiamo.in_patria")
        }
    }

    /// La chiave della frase che dichiara come una campagna si è conclusa, dal punto di vista di chi
    /// ascolta (incarico 30, RDA-164): una frase intera per ciascun esito, mai composta.
    public static func chiaveDellaConclusione(modo: ConclusioneCampagna.Modo, vincitore: Parte?,
                                              parte: Parte) -> String {
        switch modo {
        case .inverno: return "campagna.conclusa_inverno"
        case .annientamento:
            return vincitore == parte ? "campagna.conclusa_vittoria" : "campagna.conclusa_sconfitta"
        case .presa:
            return vincitore == parte ? "campagna.conclusa_presa_vittoria" : "campagna.conclusa_presa_sconfitta"
        // Chi si è ritirato ha perduto: se ha vinto chi ascolta, l'esercito richiamato è quello avversario
        // (incarico 40).
        case .richiamo:
            return vincitore == parte ? "campagna.conclusa_richiamo_avversario" : "campagna.conclusa_richiamo"
        }
    }

    /// La frase di una voce del registro (02 §6.6): compiuta, con il giorno
    /// dichiarato, una frase intera per ciascun fatto e mai una somma di parole
    /// (00 §14.2). È l'UNICO punto del programma che compone le frasi del registro:
    /// finché ne esistevano due — una qui e una nella Presentazione — nulla
    /// obbligava le due a dire la stessa cosa.
    public func voceDiRegistro(_ voce: VoceRegistro) -> TestoLocalizzato {
        let chiave = voce.fatto.chiaveTesto
        switch voce.fatto {
        case .marciaRevocata(let gruppo, let casella):
            return testi.frase(chiave, soggetto: soggetto(gruppo), voce.giorno, casella.riga, casella.colonna)
        case .rifornimentoInterrotto(let gruppo, let casella),
             .sostaDiRifornimento(let gruppo, let casella),
             .rifornimentoRipreso(let gruppo, let casella):
            return testi.frase(chiave, soggetto: soggetto(gruppo), voce.giorno, casella.riga, casella.colonna)
        case .viveri(let gruppo, let casella, _, let giorni):
            return testi.frase(chiave, soggetto: soggetto(gruppo), voce.giorno, casella.riga, casella.colonna, giorni)
        case .esploratoriPerduti(let gruppo, let casella),
             .esploratoriNotati(let gruppo, let casella):
            // Gli esploratori del giocatore, col loro nome e il luogo dove esploravano
            // (01 §5.4): un fatto proprio, attivabile per portarvi il fuoco. Il nome del gruppo è il
            // soggetto (argomento 1) delle forme accordate, il giorno l'argomento 2 (02 §4.6).
            return testi.frase(chiave, soggetto: soggetto(gruppo), voce.giorno, casella.riga, casella.colonna)
        case .formazioneAvversariaAvvistata(let casella),
             .formazioneAvversariaNascosta(let casella),
             .formazioneSabotata(let casella),
             .formazioneStudiata(let casella),
             .imboscataScattata(let casella),
             .imboscataScoperta(let casella),
             .direzioneDedotta(let casella),
             .battagliaInnescata(let casella),
             .battagliaConclusa(let casella, _),
             .quartierGeneraleOccupato(let casella),
             .quartierGeneraleLiberato(let casella),
             .quartierGeneralePreso(let casella, _):
            // Senza nome della formazione (02 §6.4.1): il giorno e il luogo, attivabile per
            // portarvi il fuoco (02 §6.6). Il sabotaggio, lo studio, lo scatto, la SCOPERTA
            // dell'imboscata, la deduzione, l'innesco e la conclusione di una battaglia dichiarano
            // il fatto e dove; l'innesco e la conclusione hanno frasi distinte per l'esito, ma il
            // giorno e il luogo bastano ai dati della voce (la chiaveTesto già distingue vinta/persa).
            return testi.frase(chiave, voce.giorno, casella.riga, casella.colonna)
        case .fortezza(let fatto):
            return testi.frase(chiave, voce.giorno, fatto.casella.riga, fatto.casella.colonna)
        case .mossaAvversariaOsservata(let mossa):
            // La stessa frase dell'annuncio, col giorno in testa (02 §6.6): il senso, chi comanda, e il luogo
            // su cui la voce porta il fuoco. Senza un nome da dire vale la frase che non nomina nessuno.
            let casella = mossa.luogo
            if let nome = nomeDellUfficiale(mossa) {
                return testi.frase("registro.mossa_" + mossa.chiave + "_ufficiale", voce.giorno, nome,
                                   casella.riga, casella.colonna)
            }
            return testi.frase("registro.mossa_" + mossa.chiave, voce.giorno, casella.riga, casella.colonna)
        case .ordineAnnullato, .giornataAzzerata:
            return testi.frase(chiave, voce.giorno)
        case .tempoCambiato:
            return testi.frase(chiave, voce.giorno)
        case .stagioneCambiata(let stagione):
            return testi.frase(chiave, voce.giorno, testi.termine(stagione.chiaveTesto).testo)
        case .arrivoDallaPatria(let gruppo, let casella), .superstitiDispersi(let gruppo, let casella):
            return testi.frase(chiave, soggetto: soggetto(gruppo), voce.giorno, casella.riga, casella.colonna)
        case .superstitiRientrati(let gruppo, let casella, let atomi):
            return testi.frase(chiave, soggetto: soggetto(gruppo), voce.giorno, casella.riga, casella.colonna, atomi)
        }
    }
}
