import Foundation
import Motore
import Dati

/// L'orchestratore del regno (05 §1.7; incarico 30, RDA-162): unico proprietario dello stato del
/// regno e unico scrittore del suo giornale, con la stessa disciplina del fronte e della battaglia —
/// la scrittura è confermata prima che l'esito diventi visibile, e gli eventi della riapplicazione
/// non raggiungono nessuno.
///
/// Il regno è il terzo strato. La campagna dell'anno vive in uno slot annidato, con il proprio
/// giornale e la propria Sessione; il giornale del regno ne riceve soltanto l'esito, come riga a sé
/// (`campagnaConclusaNelRegno`), sicché rigiocarlo riproduce il regno senza rileggere i file della
/// campagna. Il giornale del regno è breve — pochi comandi per anno —: lo stato si ricostruisce
/// dall'atto di fondazione riapplicando tutte le righe, senza istantanee (05 §6.2: le istantanee
/// servono soltanto alla velocità, la verità è il giornale).
public actor SessioneRegno {

    public enum ErroreSessione: Error, Sendable, Equatable {
        /// Salvataggio con versione dei valori incompatibile: dichiarato e non aperto (00 §15.2).
        case salvataggioIncompatibile(attesa: String, trovata: String)
        case schemaIncompatibile(atteso: Int, trovato: Int)
        case giornaleCorrotto(riga: Int)
        case scritturaFallita
        /// Nessuna spesa da annullare o da azzerare nella stazione in corso (00 §13.8).
        case nienteDaRitirare
        /// L'esito riportato non è quello della campagna che il regno ha aperta.
        case esitoNonAtteso
        /// La campagna non si può aprire: il motivo è quello del vocabolario chiuso.
        case aperturaRespinta
    }

    private let motore: MotoreRegno
    /// Il motore coi valori di prima della quarta edizione, per rigiocare ciò che è stato giocato con quelli (RDA-275).
    private let diPrima: MotoreRegno?
    private let giornale: Giornale
    public private(set) var stato: StatoRegno

    /// Il nome del file del giornale dentro lo slot.
    public static let nomeGiornale = "giornale.jsonl"

    // MARK: - Nascita e ripresa

    /// Fa nascere un regno nuovo nel suo slot, con l'atto di fondazione in testa al giornale (05 §6.1).
    /// `difficolta` è il livello con cui il regno nasce (progetto d'insieme §5.5; incarico 38): l'identificatore
    /// di uno di quelli dei valori; nullo, quello di riferimento. Un livello che i valori non dichiarano non fa
    /// nascere il regno, e lo slot resta com'era.
    public init(nuovo valori: ValoriRegno, fronti: [IdentificatoreDati: ScenarioCampagna] = [:],
                versioneValori: String, versioneTesti: String,
                cartella: URL, seme: UInt64, identificatore: String,
                difficolta: IdentificatoreDati? = nil) throws {
        self.motore = MotoreRegno(valori: valori, fronti: fronti)
        self.diPrima = valori.diPrima.map { MotoreRegno(valori: $0.valori, fronti: fronti) }
        let iniziale = try motore.statoIniziale(difficolta: difficolta)
        try FileManager.default.createDirectory(at: cartella, withIntermediateDirectories: true)
        let fondazione = FondazioneRegno(versioneSchema: FondazioneRegno.schemaCorrente,
                                         versioneValori: versioneValori, versioneTesti: versioneTesti,
                                         seme: seme, identificatore: identificatore,
                                         modalita: FondazioneRegno.modalitaASciami,
                                         statoIniziale: iniziale)
        self.giornale = try Giornale.nuovo(a: cartella.appendingPathComponent(Self.nomeGiornale),
                                           fondazione: fondazione)
        self.stato = iniziale
    }

    /// Riprende dal giornale: stato di fondazione più riapplicazione di ogni riga (05 §6.3).
    public init(riprendi cartella: URL, valori: ValoriRegno,
                fronti: [IdentificatoreDati: ScenarioCampagna] = [:], versioneValori: String,
                versioniCompatibili: [String]) throws {
        self.motore = MotoreRegno(valori: valori, fronti: fronti)
        self.diPrima = valori.diPrima.map { MotoreRegno(valori: $0.valori, fronti: fronti) }
        // Lo schema si legge dall'intestazione PRIMA di aprire il giornale (incarico 31): un regno
        // di uno schema precedente non si decodifica più nella forma di oggi, e aprirlo lo
        // tratterebbe da file corrotto. Lo si dichiara incompatibile e lo si lascia com'è (00 §15.2).
        let percorso = cartella.appendingPathComponent(Self.nomeGiornale)
        if let trovato = Giornale.schemaDelRegno(a: percorso), trovato != FondazioneRegno.schemaCorrente {
            throw ErroreSessione.schemaIncompatibile(atteso: FondazioneRegno.schemaCorrente, trovato: trovato)
        }
        self.giornale = try Giornale.apri(a: percorso)
        guard let fondazione = giornale.fondazioneRegno else {
            throw ErroreSessione.giornaleCorrotto(riga: 0)
        }
        guard fondazione.versioneSchema == FondazioneRegno.schemaCorrente else {
            throw ErroreSessione.schemaIncompatibile(atteso: FondazioneRegno.schemaCorrente,
                                                     trovato: fondazione.versioneSchema)
        }
        // Compatibilità sulla versione base (RDA-45): il suffisso locale è un'avvertenza.
        let baseSalvataggio = String(fondazione.versioneValori.split(separator: "+")[0])
        guard fondazione.versioneValori == versioneValori
                || versioniCompatibili.contains(baseSalvataggio) else {
            throw ErroreSessione.salvataggioIncompatibile(attesa: versioneValori,
                                                          trovata: fondazione.versioneValori)
        }
        self.stato = try Self.ricostruisci(giornale: giornale, motore: motore, diPrima: diPrima)
    }

    // MARK: - Esecuzione (05 §1.7)

    /// Iscrive un comando nel giornale. Un regno nato con regole precedenti passa a quelle di oggi col primo comando che
    /// riceve (incarico 42; RDA-253): la riga che lo precede dice da dove, e ciò che ha già giocato resta com'era. La ripresa
    /// da sola non scrive nulla.
    private func iscrivi(_ comando: ComandoRegno) throws {
        if motore.haIlMondo, (stato.edizione ?? 1) < StatoRegno.edizioneCorrente {
            try giornale.appendi(.edizioneDelRegno(edizione: StatoRegno.edizioneCorrente))
            stato.edizione = StatoRegno.edizioneCorrente
        }
        try giornale.appendi(.comandoRegno(comando: comando))
    }

    /// Valida, appende al giornale con conferma di scrittura, applica, consegna gli eventi. Un
    /// comando non valido non viene applicato né registrato.
    public func esegui(_ comando: ComandoRegno)
        throws -> (esito: EsitoValidazioneRegno, eventi: [EventoRegno]) {
        let esito = motore.valida(comando, stato: stato)
        guard esito.eValido else { return (esito, []) }
        do { try iscrivi(comando) }
        catch { throw ErroreSessione.scritturaFallita }
        let (nuovo, eventi) = motore.applica(comando, stato: stato)
        stato = nuovo
        try ordinaIlGoverno(dopo: comando)
        return (esito, eventi)
    }

    /// IL GOVERNO AVVERSARIO ORDINA (A §5.3; 01 §14.7; incarico 33): aperta una schermata dell'inverno,
    /// il governo dà i propri ordini, che entrano nel giornale uno per riga e si applicano al suo
    /// regno. Stanno dopo il comando che ha aperto la schermata e prima di ogni spesa del giocatore:
    /// l'annullamento delle spese non li tocca.
    private func ordinaIlGoverno(dopo comando: ComandoRegno) throws {
        guard motore.apreUnaSchermata(comando, dopo: stato) else { return }
        for ordine in motore.ordiniDelGoverno(stato: stato) {
            do { try giornale.appendi(.ordineDelGoverno(ordine: ordine)) }
            catch { throw ErroreSessione.scritturaFallita }
            motore.applica(ordine, in: &stato)
        }
    }

    /// L'anteprima è la validazione (05 §3.2).
    public func anteprima(_ comando: ComandoRegno) -> EsitoValidazioneRegno {
        motore.valida(comando, stato: stato)
    }

    /// Riporta in patria l'esito della campagna conclusa (01 §2.6): lo iscrive nel giornale del
    /// regno — è il punto in cui i due giornali si toccano — e lo piega sullo stato. Rifiuta l'esito
    /// di una campagna che il regno non ha aperta: non si conclude ciò che non è aperto.
    @discardableResult
    public func concludiCampagna(_ esito: EsitoCampagna) throws -> [EventoRegno] {
        guard motore.accetta(esito, stato: stato) else { throw ErroreSessione.esitoNonAtteso }
        do { try giornale.appendi(.campagnaConclusaNelRegno(esito: esito)) }
        catch { throw ErroreSessione.scritturaFallita }
        return motore.applicaEsito(esito, in: &stato)
    }

    // MARK: - I fronti dell'anno (RDA-162, RDA-166; progetto d'insieme §4.3.1, §8.1; incarico 38)

    /// Il nome dello slot annidato di un fronte, dentro lo slot del regno: uno per territorio. Fino alla
    /// build 37 il regno aveva una campagna per anno, in uno slot solo.
    public static func cartella(delFronte territorio: IdentificatoreDati) -> String {
        cartellaDeiFronti + "/" + territorio
    }

    /// La cartella che contiene gli slot dei fronti, dentro lo slot del regno.
    public static let cartellaDeiFronti = "fronti"

    /// Lo slot in cui, fino alla build 37, stava la sola campagna dell'anno: serve a chi legge o toglie
    /// ciò che resta di un regno di allora.
    public static let cartellaCampagnaFinoAllaBuild37 = "campagna"

    /// Apre un fronte su un territorio: fa nascere la Sessione del fronte nello slot annidato, con le
    /// forze che partono e il calendario dell'anno, e poi registra il comando nel giornale del regno.
    /// In quest'ordine, perché un'interruzione fra i due passi lasci un regno che non ha ancora aperto
    /// nulla e uno slot orfano, che la prossima apertura sostituisce — mai un regno che dichiara aperto
    /// un fronte che non esiste.
    ///
    /// `giorno` è la giornata con cui il fronte si apre, per chi conosce quelle dei fronti aperti (progetto
    /// d'insieme §4.3.1); nulla: quella che il regno già sa. Se il territorio non ha nulla in armi a
    /// difenderlo il fronte non diventa una campagna (§4.4.1): nessuno slot nasce, e gli eventi portano la
    /// conclusione.
    public func apriCampagna(fronte: IdentificatoreDati, scenarioDelFronte: ScenarioCampagna,
                             valori: ValoriDiGioco, valoriCampagna: ValoriCampagna,
                             versioneTesti: String, cartellaDelRegno: URL, seme: UInt64,
                             identificatore: String, giorno: Int? = nil)
        throws -> (campagna: SessioneCampagna?, esito: EsitoValidazioneRegno, eventi: [EventoRegno]) {
        let comando: ComandoRegno = giorno.map { .apriFronte(territorio: fronte, giorno: $0) } ?? .apriCampagna(fronte: fronte)
        let esito = motore.valida(comando, stato: stato)
        guard esito.eValido else { return (nil, esito, []) }
        var campagna: SessioneCampagna?
        if !motore.senzaDifesa(fronte, stato: stato) {
            campagna = try nasceLaCampagna(fronte: fronte, scenarioDelFronte: scenarioDelFronte, valori: valori,
                                           valoriCampagna: valoriCampagna, versioneTesti: versioneTesti,
                                           cartellaDelRegno: cartellaDelRegno, seme: seme,
                                           identificatore: identificatore, giorno: giorno)
        }
        do { try iscrivi(comando) }
        catch { throw ErroreSessione.scritturaFallita }
        let (nuovo, eventi) = motore.applica(comando, stato: stato)
        stato = nuovo
        return (campagna, esito, eventi)
    }

    /// Fa nascere la Sessione del fronte che il regno dichiara aperto e il cui slot non esiste: quello che
    /// l'AVVERSARIO ha appena aperto contro un territorio del giocatore (progetto d'insieme §5.2), che nasce
    /// con la primavera; oppure uno slot perduto, che si ricompone da ciò che il regno sa. Nulla se il regno
    /// non ha un fronte aperto su quel territorio.
    public func nasceIlFronte(_ fronte: IdentificatoreDati, scenarioDelFronte: ScenarioCampagna, valori: ValoriDiGioco,
                              valoriCampagna: ValoriCampagna, versioneTesti: String,
                              cartellaDelRegno: URL, seme: UInt64,
                              identificatore: String) throws -> SessioneCampagna? {
        guard stato.fronteAperto(su: fronte) != nil else { return nil }
        return try nasceLaCampagna(fronte: fronte, scenarioDelFronte: scenarioDelFronte, valori: valori,
                                   valoriCampagna: valoriCampagna, versioneTesti: versioneTesti,
                                   cartellaDelRegno: cartellaDelRegno, seme: seme,
                                   identificatore: identificatore, giorno: nil)
    }

    private func nasceLaCampagna(fronte: IdentificatoreDati, scenarioDelFronte: ScenarioCampagna, valori: ValoriDiGioco,
                                 valoriCampagna: ValoriCampagna, versioneTesti: String,
                                 cartellaDelRegno: URL, seme: UInt64,
                                 identificatore: String, giorno: Int?) throws -> SessioneCampagna {
        // Le forze avversarie sono quelle del regno avversario di quel fronte, se c'è (RDA-163); con esse,
        // dalla seconda edizione delle regole, l'ufficiale del fronte e la riserva che il suo governo chiama
        // (progetto d'insieme §5.2, §5.4; incarico 37).
        let scenario = try PonteRegnoCampagna.scenario(delFronte: scenarioDelFronte, fronte: fronte, regno: stato,
                                                       valoriRegno: motore.valori, valori: valoriCampagna,
                                                       giorno: giorno)
            // Il tempo viene dal seme della partita (01 §12.2.1; incarico 41), non da quello dello slot.
            .conIlMeteo(seme: MeteoDiCampagna.seme(dellaPartita: giornale.fondazioneRegno?.seme ?? seme,
                                                   anno: stato.anno, territorio: fronte))
        let cartella = cartellaDelRegno.appendingPathComponent(Self.cartella(delFronte: fronte))
        try? FileManager.default.removeItem(at: cartella)
        return try SessioneCampagna(nuova: scenario, valori: valori, valoriCampagna: valoriCampagna,
                                    versioneTesti: versioneTesti, cartella: cartella, seme: seme,
                                    identificatore: identificatore)
    }

    /// CHIAMA DALLA PATRIA un'unità sul fronte aperto di quel territorio (progetto d'insieme §5.2; chiude
    /// S35a): il fronte la riceve fra i propri arrivi, alla giornata che segue il viaggio, e poi il regno la
    /// dichiara partita. In quest'ordine, come l'apertura: se un'interruzione cadesse fra i due passi, il
    /// fronte attenderebbe una formazione che il regno crede ancora in patria, e chi riprende lo vede e
    /// completa la chiamata (`chiamateDaCompletare`) — mai una formazione partita che nessun fronte attende,
    /// che a fronte concluso andrebbe perduta.
    public func chiama(_ unita: IdentificatoreDati, sul fronte: IdentificatoreDati, campagna: SessioneCampagna)
        async throws -> (esito: EsitoValidazioneRegno, eventi: [EventoRegno]) {
        let comando = ComandoRegno.chiama(unita: unita, fronte: fronte)
        let esito = motore.valida(comando, stato: stato)
        guard esito.eValido else { return (esito, []) }
        let giorno = await campagna.stato.giorno
        guard let chiamata = PonteRegnoCampagna.chiamata(di: unita, forze: stato.forze, giornoDelFronte: giorno,
                                                         valoriRegno: motore.valori, acquisite: stato.acquisizioni, sul: fronte),
              try await campagna.accogli(chiamata) else {
            return (.nonValido(.fronteNonAperto), [])
        }
        return try registraLaChiamata(comando)
    }

    /// Registra nel giornale del regno una chiamata che il fronte ha già accolto.
    private func registraLaChiamata(_ comando: ComandoRegno) throws -> (esito: EsitoValidazioneRegno, eventi: [EventoRegno]) {
        let esito = motore.valida(comando, stato: stato)
        guard esito.eValido else { return (esito, []) }
        do { try iscrivi(comando) }
        catch { throw ErroreSessione.scritturaFallita }
        let (nuovo, eventi) = motore.applica(comando, stato: stato)
        stato = nuovo
        return (esito, eventi)
    }

    /// COMPLETA LE CHIAMATE rimaste a metà per un'interruzione: le formazioni del regno che quel fronte ha —
    /// sul campo o fra gli arrivi — e che il regno crede ancora in patria. Restituisce quante ne ha completate.
    @discardableResult
    public func completaLeChiamate(sul fronte: IdentificatoreDati, campagna: StatoCampagna) throws -> Int {
        guard stato.fronteAperto(su: fronte) != nil else { return 0 }
        let sulFronte = Set(campagna.gruppi.values.filter { $0.parte == .giocatore }.map(\.nome))
            .union((campagna.arriviInAttesa ?? []).filter { $0.diChi == .giocatore }.map(\.nome))
        var completate = 0
        for formazione in stato.forze.formazioni where formazione.fronte == nil && sulFronte.contains(formazione.nome) {
            if try registraLaChiamata(.chiama(unita: formazione.nome, fronte: fronte)).esito.eValido { completate += 1 }
        }
        return completate
    }

    /// CONSEGNA LA RISERVA AVVERSARIA al fronte su cui il governo l'ha mandata (progetto d'insieme §5.2):
    /// quando un fronte si conclude e la riserva, tornata in patria, è chiamata a un altro fronte aperto, quel
    /// fronte la riceve fra i propri arrivi, dopo le giornate di viaggio. Il regno lo decide concludendo il
    /// primo fronte; qui lo si porta nel giornale del secondo. Senza effetto se la riserva non è su quel fronte,
    /// o se il fronte la conosce già — vi era accorsa all'apertura, o gli è già stata consegnata —: chi
    /// riprende dopo un'interruzione la può richiamare senza danno. Vero se l'ha consegnata adesso.
    @discardableResult
    public func consegnaLaRiserva(sul fronte: IdentificatoreDati, campagna: SessioneCampagna) async throws -> Bool {
        guard stato.fronteAperto(su: fronte)?.attaccante == .giocatore,
              stato.regnoAvversario?.riservaSulFronte == fronte else { return false }
        let delFronte = await campagna.stato
        guard delFronte.conclusione == nil, (delFronte.riservaAvversaria ?? []).isEmpty,
              let chiamata = PonteRegnoCampagna.chiamataDellaRiserva(sul: fronte, regno: stato,
                                                                     giornoDelFronte: delFronte.giorno,
                                                                     valoriRegno: motore.valori) else { return false }
        return try await campagna.accogli(chiamata)
    }

    /// Se il fronte si è concluso, ne riporta l'esito in patria e restituisce gli eventi; nulla se non è
    /// concluso o se il regno non ha quel fronte aperto. Lo stato della campagna è quello che la sua Sessione
    /// dà: l'esito ne è funzione pura (`PonteRegnoCampagna.esito`). Senza indicare il fronte, quello aperto
    /// per ultimo: è il solo, in un regno con un fronte per anno.
    public func riceviEsito(dalla campagna: StatoCampagna, fronte indicato: IdentificatoreDati? = nil) throws -> [EventoRegno]? {
        guard let fronte = indicato ?? stato.campagna.fronteAperto, stato.fronteAperto(su: fronte) != nil,
              let esito = PonteRegnoCampagna.esito(da: campagna, fronte: fronte, assetti: motore.valori.assetti,
                                                         perRifareUnGruppo: motore.valori.uominiPerRifareUnGruppo)
        else { return nil }
        return try concludiCampagna(esito)
    }

    /// I limiti del calendario dei fronti aperti, per le loro giornate in corso (`MotoreRegno.limitiDeiFronti`).
    public func limitiDeiFronti(giornate: [IdentificatoreDati: Int]) -> [IdentificatoreDati: Int] {
        motore.limitiDeiFronti(giornate: giornate)
    }

    /// La giornata con cui si aprirebbe adesso un fronte nuovo, per le giornate in corso dei fronti aperti.
    public func giornoDiApertura(giornate: [IdentificatoreDati: Int]) -> Int {
        motore.giornoDiApertura(stato, giornate: giornate)
    }

    // MARK: - Annullamento e azzeramento delle spese (05 §6.4, 00 §13.8)

    /// L'indice della prima riga della stazione in corso: quella che segue il punto di conferma,
    /// cioè il comando che l'ha aperta (05 §6.5). Le sole righe che vi possono stare sono gli ordini.
    private var inizioDellaStazione: Int {
        for riga in giornale.righe.reversed() {
            if case .comandoRegno(let comando) = riga.voce, case .ordina = comando { continue }
            return riga.numero + 1
        }
        return 1
    }

    /// Quante spese si possono ancora ritirare: gli ordini della stazione in corso.
    public var speseRitirabili: Int { giornale.righe.count - inizioDellaStazione }

    /// Ritira l'ultima spesa della stazione in corso e la restituisce. Il bilancio è un budget che
    /// si consuma (00 §13.8); l'annullamento non retrocede oltre l'apertura della stazione, che è
    /// un punto di conferma (05 §6.5).
    @discardableResult
    public func annullaSpesa() throws -> LavoroOrdinato {
        guard speseRitirabili > 0, let ultimo = stato.lavori.last else {
            throw ErroreSessione.nienteDaRitirare
        }
        try giornale.tronca(a: giornale.righe.count - 1)
        stato = try Self.ricostruisci(giornale: giornale, motore: motore, diPrima: diPrima)
        return ultimo
    }

    /// Ritira tutte le spese della stazione in corso e ne restituisce il numero.
    @discardableResult
    public func azzeraSpese() throws -> Int {
        let quante = speseRitirabili
        guard quante > 0 else { throw ErroreSessione.nienteDaRitirare }
        try giornale.tronca(a: inizioDellaStazione)
        stato = try Self.ricostruisci(giornale: giornale, motore: motore, diPrima: diPrima)
        return quante
    }

    // MARK: - Letture

    public func impronta() -> String { stato.impronta() }
    public var numeroRigheGiornale: Int { giornale.righe.count }
    public var fondazione: FondazioneRegno? { giornale.fondazioneRegno }
    public var valori: ValoriRegno { motore.valori }

    /// Il costo di una voce, com'è adesso (05 §9.4: la Presentazione non calcola mai un dato di
    /// gioco): con la misura che la voce porta con sé, o con quella del bersaglio. Nullo se la voce
    /// chiede un bersaglio e quello indicato non esiste.
    public func costo(di voce: VoceDelRegno, bersaglio: BersaglioMilitare? = nil) -> Riserve? {
        motore.costo(di: voce, bersaglio: bersaglio, stato: stato)
    }

    /// Gli elementi delle forze su cui una voce si può ancora ordinare in questo inverno.
    public func bersagli(di voce: VoceDelRegno) -> [BersaglioMilitare] {
        motore.bersagli(di: voce, stato: stato)
    }

    // MARK: - Ricostruzione (05 §6.3)

    /// Lo stato di fondazione più ogni riga del giornale, riapplicata. Una riga che il Motore non
    /// convalida è un giornale corrotto, dichiarato e non applicato in silenzio.
    /// `diPrima` è il motore coi valori di prima della quarta edizione (incarico 44; RDA-275): con quelli si rigioca ciò che
    /// è stato giocato prima che il regno passasse alle regole di oggi, e il suo passato resta quello.
    private static func ricostruisci(giornale: Giornale, motore: MotoreRegno, diPrima: MotoreRegno?) throws -> StatoRegno {
        let diOggi = motore
        guard let fondazione = giornale.fondazioneRegno else {
            throw ErroreSessione.giornaleCorrotto(riga: 0)
        }
        var stato = fondazione.statoIniziale
        for riga in giornale.righe.dropFirst() {
            let motore = (stato.edizione ?? 1) < StatoRegno.primaEdizioneCoiValoriDiOggi ? diPrima ?? diOggi : diOggi
            switch riga.voce {
            case .comandoRegno(let comando):
                guard motore.valida(comando, stato: stato).eValido else {
                    throw ErroreSessione.giornaleCorrotto(riga: riga.numero)
                }
                (stato, _) = motore.applica(comando, stato: stato)
            case .campagnaConclusaNelRegno(let esito):
                guard motore.accetta(esito, stato: stato) else {
                    throw ErroreSessione.giornaleCorrotto(riga: riga.numero)
                }
                _ = motore.applicaEsito(esito, in: &stato)
            case .ordineDelGoverno(let ordine):
                // Gli ordini del governo si rigiocano come sono scritti, non si ricalcolano.
                guard motore.valida(ordine, stato: stato) else {
                    throw ErroreSessione.giornaleCorrotto(riga: riga.numero)
                }
                motore.applica(ordine, in: &stato)
            case .edizioneDelRegno(let edizione):
                stato.edizione = edizione
            default:
                throw ErroreSessione.giornaleCorrotto(riga: riga.numero)
            }
        }
        return stato
    }
}
