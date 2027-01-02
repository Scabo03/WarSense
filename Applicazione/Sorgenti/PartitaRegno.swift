import UIKit
import Dati
import Motore
import Sessione
import Segnali
import Contenuti

/// Il coordinatore del regno in corso (incarico 30, RDA-162): possiede la Sessione del regno,
/// smista i suoi eventi ai Segnali e tiene insieme il regno e i FRONTI dell'anno, ciascuno nel proprio
/// slot annidato (progetto d'insieme §4.3.1, §8.1; incarico 38). Gemello di `PartitaCampagna` e di
/// `PartitaCorrente`; l'interfaccia non calcola mai un dato di gioco (00 §3.2).
///
/// CHI TIENE I FRONTI è questa classe, non il regno: il regno sa quali fronti sono aperti e nient'altro
/// (RDA-162), e i calendari dei fronti li conoscono le loro Sessioni. Qui si leggono le giornate in corso,
/// si chiede al regno il limite di ciascuno (01 §5.6.9.1) e lo si impone; qui un fronte che si conclude
/// porta l'esito in patria, e la riserva avversaria che il governo richiama arriva al fronte dove va.
///
/// Il regno vive in uno SLOT PROPRIO: cominciarne o riprenderne uno non tocca né lo scontro di
/// prova né le campagne di prova, che restano dov'erano.
@MainActor
final class PartitaRegno {
    let ambiente: Ambiente
    private let sessione: SessioneRegno
    let motore: MotoreRegno

    static var cartellaRegno: URL {
        Ambiente.cartellaPartite.appendingPathComponent("regno")
    }

    /// Lo slot annidato del fronte aperto su un territorio.
    static func cartella(delFronte territorio: IdentificatoreDati) -> URL {
        cartellaRegno.appendingPathComponent(SessioneRegno.cartella(delFronte: territorio))
    }

    /// Le partite dei fronti aperti, per territorio: riprese dal loro slot la prima volta che servono.
    private var partite: [IdentificatoreDati: PartitaCampagna] = [:]

    static func esisteRegnoInCorso() -> Bool {
        FileManager.default.fileExists(
            atPath: cartellaRegno.appendingPathComponent(SessioneRegno.nomeGiornale).path)
    }

    /// Crea un regno nuovo, sostituendo l'eventuale slot precedente, al livello di difficoltà scelto
    /// (progetto d'insieme §5.5); nullo: quello di riferimento dei valori.
    init(nuovo ambiente: Ambiente, difficolta: IdentificatoreDati? = nil) async throws {
        self.ambiente = ambiente
        let fronti = Self.scenariDeiFronti(ambiente)
        self.motore = MotoreRegno(valori: ambiente.valoriRegno, fronti: fronti)
        try? FileManager.default.removeItem(at: Self.cartellaRegno)
        var generatore = SystemRandomNumberGenerator()
        self.sessione = try await SessioneRegno(
            nuovo: ambiente.valoriRegno, fronti: fronti, versioneValori: ambiente.valori.versioneEffettiva,
            versioneTesti: ambiente.testi.versione, cartella: Self.cartellaRegno,
            seme: generatore.next(), identificatore: UUID().uuidString, difficolta: difficolta)
    }

    /// Riprende il regno salvato dal giornale (00 §3.5, 05 §6.3).
    init(riprendi ambiente: Ambiente) async throws {
        self.ambiente = ambiente
        let fronti = Self.scenariDeiFronti(ambiente)
        self.motore = MotoreRegno(valori: ambiente.valoriRegno, fronti: fronti)
        self.sessione = try await SessioneRegno(
            riprendi: Self.cartellaRegno, valori: ambiente.valoriRegno, fronti: fronti,
            versioneValori: ambiente.valori.versioneEffettiva,
            versioniCompatibili: ambiente.valori.versioniCompatibili)
    }

    /// Le basi dei fronti (incarico 36): di ogni fronte la sola mappa, che i valori del regno dichiarano.
    /// Le forze avversarie le dichiarano gli stessi valori, e le caselle le dà la regola d'apertura: il
    /// regno non legge più gli scenari delle campagne di prova.
    private static func scenariDeiFronti(_ ambiente: Ambiente) -> [IdentificatoreDati: ScenarioCampagna] {
        MotoreRegno.basiDeiFronti(di: ambiente.valoriRegno)
    }

    // MARK: - Letture

    var stato: StatoRegno { get async { await sessione.stato } }
    var valori: ValoriRegno { ambiente.valoriRegno }

    func anteprima(_ comando: ComandoRegno) async -> EsitoValidazioneRegno {
        await sessione.anteprima(comando)
    }

    // MARK: - Esecuzione

    /// Esegue un comando del regno e ne consegna gli eventi al punto dei segnali: la sola via per
    /// cui un fatto del regno diventa annuncio, suono o vibrazione (00 §5.3).
    @discardableResult
    func esegui(_ comando: ComandoRegno) async throws -> EsitoValidazioneRegno {
        let (esito, eventi) = try await sessione.esegui(comando)
        guard esito.eValido else { return esito }
        // La fase che comincia ha il suo riquadro (01 §2.6.3.1; incarico 42): gli annunci della primavera aspettano che
        // chi gioca l'abbia chiuso, o si sentirebbero insieme.
        // Così la partita compiuta (incarico 43): con l'inverno in cui cade l'ultima capitale.
        let riquadro = eventi.compactMap { evento -> Riquadro? in
            switch evento {
            case .faseCominciata(let fase): return .fase(fase)
            case .partitaCompiuta(let anno, let regni): return .partitaCompiuta(anno: anno, regni: regni)
            default: return nil
            }
        }.last
        if let riquadro {
            riquadroDaDire = riquadro
            annunciInAttesa = eventi
        } else {
            await segnala(eventi)
        }
        return esito
    }

    /// Ciò che si dice una volta sola, con un riquadro che resta finché non lo si conferma.
    enum Riquadro { case fase(Fase), partitaCompiuta(anno: Int, regni: Int) }
    /// Il riquadro da mostrare, finché non è stato chiuso.
    private(set) var riquadroDaDire: Riquadro?
    private var annunciInAttesa: [EventoRegno] = []

    /// Il riquadro è chiuso: si sente ciò che aspettava.
    func riquadroChiuso() async {
        let eventi = annunciInAttesa
        riquadroDaDire = nil
        annunciInAttesa = []
        if !eventi.isEmpty { await segnala(eventi) }
    }

    private func segnala(_ eventi: [EventoRegno]) async {
        let stato = await sessione.stato
        ambiente.segnali.segnala(eventi: eventi, fase: stato.fase, forze: stato.forze)
    }

    @discardableResult
    func annullaSpesa() async throws -> LavoroOrdinato {
        try await sessione.annullaSpesa()
    }

    @discardableResult
    func azzeraSpese() async throws -> Int {
        try await sessione.azzeraSpese()
    }

    // MARK: - I fronti dell'anno (RDA-162, RDA-166; progetto d'insieme §4.3.1; incarico 38)

    /// La base di un fronte: la sua mappa (incarico 36).
    private func scenario(delFronte fronte: IdentificatoreDati) throws -> ScenarioCampagna {
        guard let voce = valori.fronte(fronte) else {
            throw FabbricaCampagna.ErroreScenario.mappaIgnota(fronte)
        }
        return MotoreRegno.base(del: voce)
    }

    /// Le dimensioni della mappa di un fronte, per dichiararle quando lo si sceglie.
    func mappa(delFronte fronte: IdentificatoreDati) -> FormatoMappa? {
        guard let voce = valori.fronte(fronte),
              let definizione = ambiente.valoriCampagna.mappe[voce.mappa] else { return nil }
        return ambiente.valoriCampagna.formatiMappa[definizione.formato]
    }

    /// Chi comanda un territorio avversario, e la fama che ha (progetto d'insieme §5.4): l'ufficiale che il
    /// regno con cui si confina ha su quel fronte (`MotoreRegno.ufficiale`), col gradino della sua propensione all'attacco. Nullo se i
    /// valori non lo dichiarano.
    func ufficiale(del territorio: IdentificatoreDati, stato: StatoRegno) -> UfficialeDelFronte? {
        guard let identificatore = MotoreRegno.ufficiale(del: territorio, regno: stato, valori: valori),
              let ufficiale = ambiente.valori.ufficiali[identificatore],
              let stratega = ambiente.valoriCampagna.stratega else { return nil }
        return UfficialeDelFronte(identificatore: identificatore, fama: stratega.fama(per: ufficiale.propensioneAttacco))
    }

    /// Un fronte aperto, con la sua partita.
    struct FronteAperto {
        let territorio: IdentificatoreDati
        let attaccante: Parte
        let partita: PartitaCampagna
    }

    /// I FRONTI APERTI, nell'ordine in cui si sono aperti, ciascuno con la sua partita: ripresa dal suo slot,
    /// oppure fatta nascere adesso se il regno lo dichiara aperto e lo slot non c'è — il fronte che
    /// l'AVVERSARIO ha aperto con la primavera (§5.2), o uno slot perduto, che rinasce da ciò che il regno sa.
    /// Ogni volta riconcilia ciò che un'interruzione può avere lasciato a metà — una chiamata che il fronte
    /// ha accolto e il regno non ha registrato, la riserva avversaria richiamata e non ancora consegnata —
    /// e impone a ciascun fronte il limite che gli altri gli danno.
    func frontiAperti() async throws -> [FronteAperto] {
        var aperti: [FronteAperto] = []
        for fronte in await sessione.stato.frontiAperti {
            let partita: PartitaCampagna
            if let nota = partite[fronte.territorio] {
                partita = nota
            } else {
                let cartella = Self.cartella(delFronte: fronte.territorio)
                let sessioneCampagna: SessioneCampagna
                var nata = false
                if FileManager.default.fileExists(atPath: cartella.appendingPathComponent("giornale.jsonl").path) {
                    sessioneCampagna = try await SessioneCampagna(riprendi: cartella, valori: ambiente.valori,
                                                                  valoriCampagna: ambiente.valoriCampagna)
                } else {
                    var generatore = SystemRandomNumberGenerator()
                    guard let ricreata = try await sessione.nasceIlFronte(
                        fronte.territorio, scenarioDelFronte: try scenario(delFronte: fronte.territorio),
                        valori: ambiente.valori, valoriCampagna: ambiente.valoriCampagna,
                        versioneTesti: ambiente.testi.versione, cartellaDelRegno: Self.cartellaRegno,
                        seme: generatore.next(), identificatore: UUID().uuidString) else { continue }
                    sessioneCampagna = ricreata
                    nata = true
                }
                partita = PartitaCampagna(delRegno: ambiente, sessione: sessioneCampagna, cartella: cartella,
                                          appenaAperta: nata)
                partite[fronte.territorio] = partita
            }
            try await sessione.completaLeChiamate(sul: fronte.territorio, campagna: await partita.stato)
            try await sessione.consegnaLaRiserva(sul: fronte.territorio, campagna: partita.sessione)
            // Le scorte comprate a fronte aperto valgono anche lì, per chi parte da adesso (incarico 40). Un fronte
            // che le ha già, o che è nato prima, non cambia.
            try await partita.imponi(scorte: motore.giorniDiViveriInPiu(await sessione.stato))
            aperti.append(FronteAperto(territorio: fronte.territorio, attaccante: fronte.attaccante, partita: partita))
        }
        // Chi non è più aperto non ha più una partita.
        for territorio in Array(partite.keys) where !aperti.contains(where: { $0.territorio == territorio }) {
            partite[territorio] = nil
        }
        try await imponiILimiti(aperti)
        return aperti
    }

    /// Le giornate in corso dei fronti aperti, per territorio: le sanno le loro Sessioni.
    private func giornate(_ aperti: [FronteAperto]) async -> [IdentificatoreDati: Int] {
        var giornate: [IdentificatoreDati: Int] = [:]
        for fronte in aperti where await fronte.partita.stato.conclusione == nil {
            giornate[fronte.territorio] = await fronte.partita.stato.giorno
        }
        return giornate
    }

    /// IMPONE A CIASCUN FRONTE APERTO IL LIMITE che gli altri gli danno (01 §5.6.9.1): lo scarto massimo sul
    /// più arretrato. I fatti che un limite alzato mette in moto — l'avversario che riprende il turno su un
    /// fronte sbloccato — restano nel registro di quel fronte, e si sentono entrandovi.
    private func imponiILimiti(_ aperti: [FronteAperto]) async throws {
        let limiti = await sessione.limitiDeiFronti(giornate: await giornate(aperti))
        for fronte in aperti where await fronte.partita.stato.conclusione == nil {
            try await fronte.partita.imponi(limite: limiti[fronte.territorio])
        }
    }

    /// La situazione di ogni fronte aperto, per ciò che la patria e la schermata delle campagne dicono.
    func situazioni() async throws -> [IdentificatoreDati: SituazioneDelFronte] {
        var situazioni: [IdentificatoreDati: SituazioneDelFronte] = [:]
        for fronte in try await frontiAperti() {
            situazioni[fronte.territorio] = PonteRegnoCampagna.situazione(di: await fronte.partita.stato)
        }
        return situazioni
    }

    /// Il fronte che è rimasto più indietro rispetto a quello dato: ciò che un fronte bloccato dichiara
    /// (01 §5.6.9.3).
    func fronteRimastoIndietro(rispetto territorio: IdentificatoreDati) async throws -> IdentificatoreDati? {
        let aperti = try await frontiAperti()
        return motore.fronteRimastoIndietro(rispetto: territorio, stato: await sessione.stato,
                                            giornate: await giornate(aperti))
    }

    /// APRE UN FRONTE sul territorio scelto, alla giornata più avanzata che il regno ha raggiunto (§4.3.1): la
    /// Sessione del regno fa nascere quella del fronte nello slot annidato, con le forze che partono e il
    /// calendario dell'anno. Restituisce la partita del fronte; oppure, se il territorio non aveva difesa,
    /// l'esito con cui è stato preso senza una campagna (§4.4.1); oppure il motivo del rifiuto.
    func apriFronte(su territorio: IdentificatoreDati) async throws
        -> (campagna: PartitaCampagna?, esito: EsitoValidazioneRegno, presoSenzaDifesa: EsitoCampagna?) {
        let aperti = try await frontiAperti()
        let giorno = await sessione.giornoDiApertura(giornate: await giornate(aperti))
        var generatore = SystemRandomNumberGenerator()
        let aperta = try await sessione.apriCampagna(
            fronte: territorio, scenarioDelFronte: try scenario(delFronte: territorio),
            valori: ambiente.valori, valoriCampagna: ambiente.valoriCampagna,
            versioneTesti: ambiente.testi.versione, cartellaDelRegno: Self.cartellaRegno,
            seme: generatore.next(), identificatore: UUID().uuidString, giorno: giorno)
        await segnala(aperta.eventi)
        guard aperta.esito.eValido else { return (nil, aperta.esito, nil) }
        guard let sessioneCampagna = aperta.campagna else {
            // Nessuno lo difendeva: il fronte si è concluso aprendosi.
            let preso = await sessione.stato.frontiDellAnno.last { $0.territorio == territorio }?.esito
            return (nil, aperta.esito, preso)
        }
        let partita = PartitaCampagna(delRegno: ambiente, sessione: sessioneCampagna,
                                      cartella: Self.cartella(delFronte: territorio), appenaAperta: true)
        partite[territorio] = partita
        _ = try await frontiAperti()
        return (partita, aperta.esito, nil)
    }

    /// COMPRA SCORTE E DERRATE (01 §5.6.5.2; incarico 40), e le dà ai fronti aperti. Restituisce l'esito, col motivo
    /// se il regno le rifiuta.
    @discardableResult
    func compraScorte() async throws -> EsitoValidazioneRegno {
        let esito = try await esegui(.compraScorte)
        if esito.eValido { _ = try await frontiAperti() }
        return esito
    }

    /// CHIAMA DALLA PATRIA una formazione sul fronte aperto di quel territorio (§5.2): arriva al quartier
    /// generale dopo le giornate di viaggio. Restituisce l'esito, col motivo se il regno la rifiuta.
    @discardableResult
    func chiama(_ unita: IdentificatoreDati, sul territorio: IdentificatoreDati) async throws -> EsitoValidazioneRegno {
        guard let fronte = try await frontiAperti().first(where: { $0.territorio == territorio }) else {
            return .nonValido(.fronteNonAperto)
        }
        let chiamata = try await sessione.chiama(unita, sul: territorio, campagna: fronte.partita.sessione)
        if chiamata.esito.eValido { await segnala(chiamata.eventi) }
        return chiamata.esito
    }

    /// Un fronte concluso, con ciò che serve a dichiararlo.
    struct FronteConcluso {
        let esito: EsitoCampagna
        let sorte: TraduttoreEventiRegno.SorteDelTerritorio?
        let nesso: TraduttoreEventiCampagna.NessoDellaConclusione?
        /// La giornata dell'anno in cui il fronte si è aperto: la durata si conta da lì.
        let giornoDiApertura: Int
    }

    /// PORTA IN PATRIA GLI ESITI dei fronti che si sono conclusi — li iscrive nel giornale del regno — e
    /// rimuove i loro slot, che hanno esaurito il compito. Se la riserva avversaria, tornata in patria, è
    /// chiamata a un altro fronte aperto, la consegna a quel fronte; poi rifà i limiti, perché un fronte
    /// concluso non trattiene più gli altri. Vale anche alla ripresa: un fronte concluso il cui esito non era
    /// ancora arrivato in patria lo porta adesso. Restituisce i fronti conclusi, nell'ordine in cui si erano aperti.
    func riportaGliEsiti() async throws -> [FronteConcluso] {
        var conclusi: [FronteConcluso] = []
        for fronte in try await frontiAperti() {
            let statoCampagna = await fronte.partita.stato
            guard statoCampagna.conclusione != nil else { continue }
            // Il nesso fra l'ultima battaglia e la conclusione si legge prima che lo slot sparisca (S33k).
            let nesso = await fronte.partita.nessoDellaConclusione()
            guard try await sessione.riceviEsito(dalla: statoCampagna, fronte: fronte.territorio) != nil else { continue }
            partite[fronte.territorio] = nil
            try? FileManager.default.removeItem(at: Self.cartella(delFronte: fronte.territorio))
            guard let concluso = await sessione.stato.frontiDellAnno.last(where: { $0.territorio == fronte.territorio }),
                  let esito = concluso.esito else { continue }
            conclusi.append(FronteConcluso(esito: esito, sorte: sorte(di: concluso), nesso: nesso,
                                          giornoDiApertura: concluso.giornoDiApertura))
        }
        if !conclusi.isEmpty { _ = try await frontiAperti() }
        return conclusi
    }

    /// Che cosa un fronte concluso fa del suo territorio, se il regno ha il mondo.
    func sorte(di fronte: FronteDellAnno) -> TraduttoreEventiRegno.SorteDelTerritorio? {
        motore.haIlMondo ? TraduttoreEventiRegno.SorteDelTerritorio(fronte) : nil
    }

    /// I premi che l'esito aggiunge alla rendita dell'anno: li calcola il Motore (05 §9.4).
    func premi(per esito: EsitoCampagna) -> Riserve { motore.premi(per: esito) }

    /// Il costo di una voce e la stagione in cui sarà pronta, com'è adesso: li calcola il Motore
    /// (05 §9.4). Per le voci che si ordinano su un reparto il costo è quello del reparto indicato.
    func costo(di voce: VoceDelRegno, bersaglio: BersaglioMilitare? = nil, stato: StatoRegno) -> Riserve? {
        motore.costo(di: voce, bersaglio: bersaglio, stato: stato)
    }
    func prontoIn(_ voce: VoceDelRegno, stato: StatoRegno) -> Stagione {
        motore.prontoIn(voce: voce, stato: stato)
    }
    /// I reparti su cui una voce si può ancora ordinare in questo inverno.
    func bersagli(di voce: VoceDelRegno, stato: StatoRegno) -> [BersaglioMilitare] {
        motore.bersagli(di: voce, stato: stato)
    }
    /// Contro chi è poco efficace ciò che una leva dà, fra i reparti che il regno può reclutare adesso (01 §3.3.2;
    /// incarico 44; RDA-267): lo dice il Motore della battaglia. Vuoto per le voci che non sono leve.
    func pocoEfficace(_ voce: VoceDelRegno, stato: StatoRegno) -> [IdentificatoreDati] {
        func archetipo(_ voce: VoceDelRegno) -> IdentificatoreDati? {
            if case .reclutaReparto(let archetipo, _) = voce.effetto { return archetipo }
            return nil
        }
        guard let suo = archetipo(voce) else { return [] }
        let disponibili = valori.voci.filter { altra in
            valori.acquisizioneChiesta(da: altra.identificatore).map { stato.ha($0) } ?? true
        }.compactMap(archetipo)
        return MotoreBattaglia(valori: ambiente.valori).pocoEfficace(suo, contro: disponibili)
    }
}
