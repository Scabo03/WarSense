import UIKit
import Dati
import Motore
import Sessione
import Segnali
import Contenuti

/// Il coordinatore della campagna in corso: possiede la Sessione e smista gli
/// eventi ai Segnali (05 §1.7, §1.8). Gemello di `PartitaCorrente` per la
/// battaglia; l'interfaccia non calcola mai un dato di gioco (00 §3.2).
///
/// La campagna vive in uno SLOT PROPRIO, distinto da quello dello scontro: aprire
/// o cominciare una campagna non tocca in alcun modo la ripresa di una battaglia
/// salvata, che resta esattamente dov'era.
@MainActor
final class PartitaCampagna {
    let ambiente: Ambiente
    let motore: MotoreCampagna
    /// La Sessione del fronte. La partita del regno la legge per ciò che il regno e il fronte si dicono: le
    /// chiamate dalla patria, la riserva che accorre, il limite del calendario (incarico 38).
    let sessione: SessioneCampagna
    /// Lo slot su disco di questa campagna: quello delle campagne di prova, oppure lo slot annidato
    /// della campagna dell'anno dentro il regno (incarico 30, RDA-162).
    let cartella: URL

    /// Dove si torna uscendo dalla mappa (02 §6.7: il gesto di fuga risale di un livello): all'avvio,
    /// per le campagne di prova, oppure in patria, per la campagna che il regno ha aperta.
    enum Ritorno {
        case inizio
        case patria
        /// La chiave del testo del comando di ritorno.
        var chiaveTesto: String {
            switch self {
            case .inizio: return "resoconto.torna"
            case .patria: return "campagna.torna_in_patria"
            }
        }
    }
    let ritorno: Ritorno

    /// Le tre campagne di prova, una per formato di mappa (01 §5.1).
    enum Taglia: String, CaseIterable {
        case piccola = "campagna_piccola"
        case media = "campagna_media"
        case grande = "campagna_grande"
    }

    static var cartellaCampagna: URL {
        Ambiente.cartellaPartite.appendingPathComponent("campagna-di-prova")
    }

    static func esisteCampagnaInCorso() -> Bool {
        FileManager.default.fileExists(
            atPath: cartellaCampagna.appendingPathComponent("giornale.jsonl").path)
    }

    static func scenario(_ taglia: Taglia) throws -> ScenarioCampagna {
        try scenario(chiave: taglia.rawValue)
    }

    /// Lo scenario con la chiave data, dal file degli scenari delle campagne DI PROVA. Dall'incarico 36 il
    /// regno non lo legge più: i suoi fronti hanno la propria mappa, e le forze vengono dai due regni.
    static func scenario(chiave: String) throws -> ScenarioCampagna {
        let nome = "scenari-campagna.json"
        let url = Ambiente.cartellaValori.appendingPathComponent(nome)
        let dati = try (try? Data(contentsOf: url))
            ?? Data(contentsOf: Contenuti.valoriDiFabbrica.appendingPathComponent(nome))
        let tutti = try JSONDecoder().decode([String: ScenarioCampagna].self, from: dati)
        guard let scenario = tutti[chiave] else {
            throw FabbricaCampagna.ErroreScenario.mappaIgnota(chiave)
        }
        return scenario
    }

    /// Crea una campagna nuova da uno SCENARIO qualunque, sostituendo l'eventuale
    /// slot precedente.
    ///
    /// È la forma che il gioco richiede, non un'aggiunta per il collaudo. Le tre
    /// `Taglia` sono campagne di prova, come il loro stesso commento dichiara:
    /// quando esisteranno i fronti, 01 §5.6.9 vuole più campagne aperte insieme,
    /// ciascuna su una mappa propria e con almeno cinque mappe per fronte, e
    /// 01 §5.6.10 fa entrare nella mappa dalla schermata delle campagne, scegliendo
    /// una località. La schermata aprirà allora la campagna scelta a partire dal suo
    /// scenario, non da uno di tre formati fissi. L'inizializzatore per taglia è il
    /// riparo provvisorio e delega a questo.
    init(nuova ambiente: Ambiente, scenario: ScenarioCampagna) async throws {
        self.ambiente = ambiente
        self.motore = MotoreCampagna(valori: ambiente.valori,
                                     valoriCampagna: ambiente.valoriCampagna)
        self.cartella = Self.cartellaCampagna
        self.ritorno = .inizio
        try? FileManager.default.removeItem(at: Self.cartellaCampagna)
        var generatore = SystemRandomNumberGenerator()
        self.sessione = try await SessioneCampagna(
            nuova: scenario, valori: ambiente.valori,
            valoriCampagna: ambiente.valoriCampagna,
            versioneTesti: ambiente.testi.versione,
            cartella: Self.cartellaCampagna,
            seme: generatore.next(), identificatore: UUID().uuidString)
    }

    /// Le tre campagne di prova, per identificatore di taglia.
    convenience init(nuova ambiente: Ambiente, taglia: Taglia) async throws {
        try await self.init(nuova: ambiente, scenario: Self.scenario(taglia))
    }

    /// Riprende la campagna salvata dal giornale (00 §3.5, 05 §6.3).
    init(riprendi ambiente: Ambiente) async throws {
        self.ambiente = ambiente
        self.motore = MotoreCampagna(valori: ambiente.valori,
                                     valoriCampagna: ambiente.valoriCampagna)
        self.cartella = Self.cartellaCampagna
        self.ritorno = .inizio
        self.sessione = try await SessioneCampagna(riprendi: Self.cartellaCampagna,
                                                   valori: ambiente.valori,
                                                   valoriCampagna: ambiente.valoriCampagna)
    }

    /// La campagna dell'anno che il REGNO ha aperta (incarico 30): la Sessione è già nata o ripresa
    /// nello slot annidato, e uscendo dalla mappa si torna in patria. `appenaAperta` è vero quando la
    /// campagna nasce adesso, e la mappa ne dirà gli arrivi d'apertura.
    init(delRegno ambiente: Ambiente, sessione: SessioneCampagna, cartella: URL, appenaAperta: Bool) {
        self.ambiente = ambiente
        self.motore = MotoreCampagna(valori: ambiente.valori,
                                     valoriCampagna: ambiente.valoriCampagna)
        self.sessione = sessione
        self.cartella = cartella
        self.ritorno = .patria
        self.appenaAperta = appenaAperta
    }

    private var appenaAperta = false

    /// Gli arrivi dalla patria con cui la campagna si è aperta, una volta sola (01 §5.2.1; incarico 32):
    /// le reclute pronte in primavera entrano con la prima giornata, ciascuna nella casella che le è
    /// toccata, e il giocatore la sente dire quando la mappa si apre.
    func arriviDellApertura() async -> [EventoCampagna] {
        guard appenaAperta else { return [] }
        appenaAperta = false
        return await sessione.stato.arriviDallaPatria(delGiorno: 1)
    }

    /// Impone il limite del calendario che gli altri fronti aperti danno a questo (01 §5.6.9.1). I fatti che
    /// un limite alzato mette in moto restano nel registro del fronte.
    func imponi(limite: Int?) async throws {
        _ = try await sessione.imponi(limite: limite)
    }

    /// Dà al fronte i giorni delle scorte che il regno ha comprato (01 §5.6.5.2; incarico 40).
    func imponi(scorte: Int?) async throws {
        _ = try await sessione.imponi(scorte: scorte)
    }

    // MARK: - Letture

    var stato: StatoCampagna { get async { await sessione.stato } }
    var vista: VistaCampagna { get async { await sessione.vista(per: .giocatore) } }

    func anteprima(_ comando: ComandoCampagna) async -> EsitoValidazioneCampagna {
        await sessione.anteprima(comando, parte: .giocatore)
    }

    // MARK: - Esecuzione

    @discardableResult
    func esegui(_ comando: ComandoCampagna) async throws -> EsitoValidazioneCampagna {
        let (esito, eventi) = try await sessione.esegui(comando, parte: .giocatore)
        guard esito.eValido else { return esito }
        segnala(eventi)
        return esito
    }

    /// Consegna al punto dei segnali gli eventi che il giocatore è titolato a conoscere, già
    /// proiettati dalla Sessione: la sola via per cui un fatto della campagna diventa annuncio,
    /// suono o vibrazione (00 §5.3). La usano l'ordine e la chiusura esplicita della giornata.
    func segnala(_ eventi: [EventoCampagna]) {
        if eventi.contains(where: { if case .campagnaConclusa = $0 { return true } else { return false } }) {
            nessoUdito = .some(TraduttoreEventiCampagna.nesso(fra: eventi, parte: .giocatore))
        }
        ambiente.segnali.segnala(eventi: eventi, per: .giocatore)
    }

    /// Il nesso fra l'ultima battaglia e la conclusione, come l'hanno dato i fatti dell'azione che ha
    /// concluso la campagna, se questa partita li ha consegnati (S33k; incarico 37). Il valore esterno è
    /// nullo finché la conclusione non è passata di qui; quello interno è nullo quando non c'è un nesso da
    /// dire, perché battaglia e campagna hanno lo stesso esito.
    private var nessoUdito: TraduttoreEventiCampagna.NessoDellaConclusione??

    /// Il nesso fra l'ultima battaglia e la conclusione della campagna, per la dichiarazione di conclusione
    /// (S33k; incarico 37): quello dei fatti dell'azione che l'ha conclusa, che è esatto e che il giocatore
    /// ha appena sentito; alla ripresa di una campagna già conclusa, quando quei fatti non ci sono più,
    /// quello che lo stato dice (`TraduttoreEventiCampagna.nesso(dellaConclusioneDi:)`).
    func nessoDellaConclusione() async -> TraduttoreEventiCampagna.NessoDellaConclusione? {
        if let udito = nessoUdito { return udito }
        return TraduttoreEventiCampagna.nesso(dellaConclusioneDi: await sessione.stato)
    }

    /// Il richiamo dell'esercito in patria (01 §5.18.2; incarico 32): conclude la campagna. I fatti li
    /// consegna il chiamante con `segnala`, quando la schermata è pronta a riceverli.
    func richiamaLEsercito() async throws -> [EventoCampagna] {
        try await sessione.richiamaLEsercito()
    }

    // MARK: - Passaggio alla battaglia e ritorno (01 §6, §15, incarico 24)

    /// Il modello PROVVISORIO dello scontro da campagna (S24e): il campo, il terreno, la
    /// protezione, la fase e l'ufficiale che la campagna non dichiara. Li si legge dallo scenario
    /// di prova, così che il riferimento ai dati resti nei DATI e non nel codice: il campo aperto
    /// standard su formato «cento». Non è taratura del combattimento — che il titolare ha
    /// accettato — ma la cornice minima entro cui i due gruppi si affrontano.
    private func modelloScontro() throws -> PonteCampagnaBattaglia.Modello {
        let prova = try PartitaCorrente.scenarioDiProva()
        return PonteCampagnaBattaglia.Modello(
            formato: prova.formato, caratteristica: prova.caratteristica,
            protezione: prova.deckGiocatore.first?.protezione ?? .antiSaturazione,
            fase: prova.fase, ufficialeAvversario: prova.ufficialeAvversario,
            daiTerreni: motore.valori.caratteristicheDaiTerreni,
            protezioni: motore.valori.protezioniDegliArchetipi)
    }

    /// Apre la battaglia in sospeso: costruisce lo scenario dai due gruppi in contatto e ne apre
    /// (o riprende) lo slot. Il passaggio alla schermata di battaglia lo decide il chiamante — non
    /// si forza il cambio di schermata (01 §6.2, 02 §5.6).
    func apriBattaglia(_ battaglia: BattagliaInSospeso) async throws -> PartitaCorrente {
        let scenario = PonteCampagnaBattaglia.scenario(da: battaglia, stato: await stato,
                                                       modello: try modelloScontro(),
                                                       assetti: ambiente.valori.assetti)
        let partita = try await PartitaCorrente(daCampagna: ambiente, scenario: scenario,
                                                cartella: cartellaDellaBattaglia(battaglia.identificatore),
                                                identificatore: battaglia.identificatore)
        // L'ufficiale del fronte è il tattico di questa battaglia (progetto d'insieme §5.4): prima che cominci
        // lo si presenta, col nome, la fama e ciò che di lui si è visto su questo fronte (01 §14.5).
        partita.presentazioneDellUfficiale = await vista.presentazioneDellUfficiale.map {
            TraduttoreEventiCampagna(testi: ambiente.testi, parte: .giocatore).presentazione($0)
        }
        return partita
    }

    /// L'esito da riportare in campagna, derivato dallo stato finale della battaglia (01 §15). Il
    /// chiamante può poi sostituire la casella di ripiegamento del giocatore con quella SCELTA e
    /// piegare il risultato con `concludiBattaglia(esito:)`.
    func esitoDiRitorno(_ battaglia: BattagliaInSospeso, statoBattaglia: StatoBattaglia) async -> EsitoInCampagna {
        PonteCampagnaBattaglia.esito(da: statoBattaglia, per: battaglia,
                                     stato: await stato, valori: ambiente.valori)
    }

    /// Le caselle fra cui il giocatore SCEGLIE dove ripiegare (01 §10.6, §15.6, incarico 25): le
    /// caselle alle spalle secondo la definizione del taglio, libere. Vuoto = nessuna scelta (resta).
    func caselleDiRipiegamento(perLaCasella casella: Cella) async -> [Cella] {
        PonteCampagnaBattaglia.caselleDiRipiegamento(per: .giocatore, da: casella, stato: await stato)
    }

    /// Riporta in campagna l'esito (01 §15): lo iscrive nel giornale di campagna e lo piega sulla
    /// mappa; poi rimuove lo slot della battaglia, che ha esaurito il suo compito (l'esito vive ora
    /// nel giornale di campagna e vi si rigioca identico). Restituisce i fatti che il giocatore è
    /// titolato a conoscere — com'è andata, e tutto ciò che il ritorno ha messo in moto: la giornata
    /// che si chiude, l'avversario che muove, l'occupazione di un quartier generale che comincia o
    /// cade, la campagna che si conclude —, che il chiamante consegna con `segnala` quando ha già
    /// portato il fuoco sulla mappa (incarico 32). Fino alla build 32 si annunciava il solo esito, e
    /// ciò che il ritorno metteva in moto restava nel registro.
    func concludiBattaglia(_ battaglia: BattagliaInSospeso, esito: EsitoInCampagna) async throws -> [EventoCampagna] {
        let eventi = try await sessione.concludiBattaglia(esito)
        try? FileManager.default.removeItem(at: cartellaDellaBattaglia(battaglia.identificatore))
        return eventi
    }

    /// Lo slot della battaglia dentro lo slot di QUESTA campagna.
    func cartellaDellaBattaglia(_ identificatore: String) -> URL {
        cartella.appendingPathComponent("battaglie").appendingPathComponent(identificatore)
    }

    // MARK: - Chiusura esplicita della giornata (incarico 26)

    /// Chiude ESPLICITAMENTE la giornata: la via d'uscita del titolare, sempre disponibile, perché
    /// non resti bloccato da un difetto in una partita in corso. Dall'incarico 28 il tasto conclude la
    /// giornata dei soli gruppi del giocatore, con l'ordine di restare, e l'avversario svolge poi il
    /// suo turno per la via di sempre. Ritorna la diagnostica — le due parti, distinte — e gli eventi
    /// del turno avversario e della chiusura, che il chiamante consegna con `segnala` DOPO l'annuncio
    /// della chiusura, perché il giocatore senta prima che cosa ha fatto il tasto e poi che cosa è
    /// accaduto. Se la giornata non si sarebbe chiusa da sé, SCRIVE la diagnostica accanto al
    /// salvataggio (`diagnostica-giornata-N.json`, nello slot di campagna), sicché il titolare possa
    /// mandarla indietro insieme al giornale. Non è un canale del collaudo: è il gioco vero che
    /// conserva la traccia di un blocco che il titolare non sa riprodurre.
    @discardableResult
    func chiudiGiornata() async throws -> EsitoChiusura {
        let esito = try await sessione.chiudiGiornata()
        if esito.diagnostica.laGiornataNonSiSarebbeChiusa {
            scriviDiagnostica(esito.diagnostica)
        }
        return esito
    }

    /// Dove vive la diagnostica: un file accanto a `giornale.jsonl`, nello stesso slot, sicché
    /// viaggia con il salvataggio quando il titolare lo manda indietro. Scrittura atomica (05 §6.8).
    static func urlDiagnostica(giorno: Int) -> URL {
        cartellaCampagna.appendingPathComponent("diagnostica-giornata-\(giorno).json")
    }

    private func scriviDiagnostica(_ diagnostica: DiagnosticaChiusura) {
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        guard let dati = try? codificatore.encode(diagnostica) else { return }
        try? dati.write(to: cartella.appendingPathComponent("diagnostica-giornata-\(diagnostica.giorno).json"),
                        options: .atomic)
    }

    @discardableResult
    func annulla() async throws -> SessioneCampagna.EsitoAnnullamento {
        try await sessione.annulla(parte: .giocatore)
    }

    @discardableResult
    func azzera() async throws -> SessioneCampagna.EsitoAnnullamento {
        try await sessione.azzera(parte: .giocatore)
    }
}
