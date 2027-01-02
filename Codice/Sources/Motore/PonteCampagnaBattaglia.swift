import Foundation
import Dati

/// IL PONTE FRA I DUE PIANI (01 §6, §15, incarico 24): le due traduzioni pure con cui una
/// battaglia nasce da una campagna e vi ritorna. Sta nel Motore — non nella Presentazione —
/// perché è REGOLA e non interfaccia, e perché la deve condividere il programma di verifica,
/// che gioca le stesse battaglie che gioca il giocatore. Non introduce alcuna estrazione del
/// caso (01 §12): entrambe le traduzioni sono funzioni dei soli dati e dello stato.
///
/// L'andata (`scenario`) costruisce lo `ScenarioBattaglia` dai due gruppi di campagna: il deck
/// di ciascuna parte sono gli SCIAMI in cui i suoi reparti sono ripartiti secondo gli assetti
/// (01 §4.7–§4.11, §8.3; incarico 33) — un elemento per reparto e per taglia, con tanti esemplari
/// quanti sono gli sciami di quella taglia —, chi occupava per primo agisce per primo (01 §9.4.1),
/// e se la battaglia nasce da un'imboscata lo scenario porta `imboscata: true`, da cui la fabbrica
/// di battaglia accende il vantaggio della sorpresa (01 §9.3.2, `FabbricaBattaglia`). Fino alla
/// build 33 ogni reparto scendeva in battaglia come un solo elemento, qualunque fosse la sua mole
/// (S29l). I RESTI, cioè gli atomi che la ripartizione non copre, non scendono (01 §4.10). Il
/// ritorno (`esito`) raccoglie i superstiti — sciami in campo, evacuati e riserve non scese — più i
/// resti in una composizione per specie (01 §15.7, §4.11), decide le caselle del ritorno
/// (01 §15.5, §10.6) e dichiara annientato chi non ha più nulla da schierare (01 §15.2.3).
public enum PonteCampagnaBattaglia {

    /// Il modello dello scontro che la campagna non dichiara e che la Presentazione fornisce: il
    /// formato del campo, il terreno, la protezione con cui i reparti scendono, la fase e
    /// l'ufficiale avversario. Sono PROVVISORI (S24e): la campagna non porta questi dati, e finché
    /// non li porterà valgono i valori di un campo aperto standard. Non è taratura del combattimento
    /// — che il titolare ha accettato — ma la cornice minima entro cui i gruppi si affrontano.
    public struct Modello: Hashable, Sendable {
        public let formato: IdentificatoreDati
        public let caratteristica: IdentificatoreDati
        public let protezione: TipoProtezione
        public let fase: Fase?
        public let ufficialeAvversario: IdentificatoreDati?
        /// Il campo che ciascun terreno della mappa dà, per le campagne nate con la sesta edizione (RDA-252).
        public let daiTerreni: [TerrenoCasella: IdentificatoreDati]
        /// La protezione di ciascun archetipo (incarico 44; RDA-267); chi non ne ha porta quella del modello.
        public let protezioni: [IdentificatoreDati: TipoProtezione]
        public init(formato: IdentificatoreDati, caratteristica: IdentificatoreDati,
                    protezione: TipoProtezione, fase: Fase? = nil,
                    ufficialeAvversario: IdentificatoreDati? = nil,
                    daiTerreni: [TerrenoCasella: IdentificatoreDati] = [:],
                    protezioni: [IdentificatoreDati: TipoProtezione] = [:]) {
            self.protezioni = protezioni
            self.daiTerreni = daiTerreni
            self.formato = formato; self.caratteristica = caratteristica
            self.protezione = protezione; self.fase = fase
            self.ufficialeAvversario = ufficialeAvversario
        }
    }

    // MARK: - Andata: campagna → battaglia (01 §6.2, §8.3, §9.3.2, §9.4.1)

    /// Costruisce lo scenario di battaglia dai due gruppi in contatto. Il deck di ciascuna parte
    /// sono gli sciami dei suoi totali per specie (01 §4.9, §8.3; `RegoleDegliAssetti.totali`): per
    /// ogni specie, nell'ordine in cui compare nella composizione, un elemento per taglia dalla più
    /// grande, con gli esemplari che la ripartizione dà (`RegoleDegliAssetti.sciami`). Sono gli stessi
    /// sciami che la ridistribuzione mostra al giocatore. La protezione è quella del modello (la
    /// campagna non la porta, S24e). `primoOccupante` e `imboscata` vengono dalla battaglia in sospeso.
    public static func scenario(da battaglia: BattagliaInSospeso, stato: StatoCampagna,
                                modello: Modello, assetti: Assetti) -> ScenarioBattaglia {
        let regole = RegoleDegliAssetti(assetti)
        func deck(_ id: IdGruppo) -> [ScenarioBattaglia.ElementoScenario] {
            // Le macchine guaste restano fuori (01 §5.7.1; incarico 43).
            let fermi = stato.gruppi[id]?.repartiFermi(regole) ?? []
            return regole.totali(di: (stato.gruppi[id]?.composizione ?? []).filter { !fermi.contains($0.archetipo) }).flatMap { reparto in
                regole.sciami(reparto).map { sciami in
                    ScenarioBattaglia.ElementoScenario(archetipo: reparto.archetipo,
                                                       protezione: (stato.ottavaEdizione ? modello.protezioni[reparto.archetipo] : nil) ?? modello.protezione,
                                                       atomi: Int64(sciami.taglia), esemplari: sciami.esemplari,
                                                       miglioramento: reparto.miglioramento, leva: reparto.leva)
                }
            }
        }
        return ScenarioBattaglia(
            formato: modello.formato, caratteristica: caratteristica(di: battaglia.casella, stato: stato, modello: modello), ostacoli: [],
            primoOccupante: battaglia.primoOccupante, imboscata: battaglia.daImboscata,
            deckGiocatore: deck(battaglia.gruppoGiocatore),
            deckAvversario: deck(battaglia.gruppoAvversario),
            ufficialeAvversario: ufficiale(per: stato, modello: modello), fase: modello.fase,
            // LA PRIVAZIONE (01 §5.7, §5.8; incarico 39): quella che ciascun gruppo aveva quando la battaglia
            // si è innescata, fissata allora nella battaglia in sospeso.
            privazioneGiocatore: battaglia.privazioneGiocatore, privazioneAvversario: battaglia.privazioneAvversario,
            stanchezzaGiocatore: battaglia.stanchezzaGiocatore, stanchezzaAvversario: battaglia.stanchezzaAvversario,
            riparoGiocatore: battaglia.riparoGiocatore, riparoAvversario: battaglia.riparoAvversario)
    }

    /// LA CARATTERISTICA DEL CAMPO (01 §5.9.4, §7.4; incarico 42; RDA-252): la dà il terreno della casella in cui si
    /// combatte; quella del modello dove il terreno non ne ha una, e nelle campagne nate prima della sesta edizione.
    public static func caratteristica(di casella: Cella, stato: StatoCampagna, modello: Modello) -> IdentificatoreDati {
        guard stato.sestaEdizione else { return modello.caratteristica }
        return modello.daiTerreni[stato.mappa.terreno(di: casella)] ?? modello.caratteristica
    }

    /// L'UFFICIALE AVVERSARIO di una battaglia nata in campagna (progetto d'insieme §5.4; incarico 37): quello
    /// del fronte, quando la campagna lo dichiara — lo stesso che muove i gruppi sulla mappa è il tattico
    /// delle sue battaglie (chiude S24e) —; altrimenti quello del modello, com'era.
    public static func ufficiale(per stato: StatoCampagna, modello: Modello) -> IdentificatoreDati? {
        stato.regole?.ufficiale ?? modello.ufficialeAvversario
    }

    // MARK: - Ritorno: battaglia → campagna (01 §15)

    /// Deriva l'esito da riportare in campagna da una battaglia CONCLUSA. Precondizione: lo stato
    /// porta un esito (`stato.esito != nil`). I superstiti di ciascuna parte — sciami in campo
    /// (atomi presenti) e riserve non scese nel deck — si raggruppano per archetipo (01 §15.7,
    /// §4.11), coi resti che non erano scesi in campo (01 §4.10); una parte senza superstiti è
    /// annientata (composizione vuota), e così quella i cui superstiti non bastano più a formare uno
    /// sciame, che lascia la mappa: l'esito ne dichiara il numero e i reparti, che RIENTRANO IN PATRIA
    /// coi loro tratti (01 §4.10.2; decisione del titolare del 5 dicembre 2026). Le caselle: il vincitore
    /// resta nella contesa (01 §15.5), lo sconfitto ripiega verso casa (01 §10.6), l'annientato non ne ha.
    public static func esito(da battaglia: StatoBattaglia, per inSospeso: BattagliaInSospeso,
                             stato: StatoCampagna, valori: ValoriDiGioco) -> EsitoInCampagna {
        guard let esito = battaglia.esito else {
            preconditionFailure("ponte.esito.su.battaglia.non.conclusa")
        }
        // I superstiti si raggruppano per ARCHETIPO e — dall'incarico 31 — per miglioramento e per
        // anno di leva: il reparto migliorato resta migliorato, e quello reclutato per ultimo resta
        // tale, perché in patria il mantenimento li distingue (01 §4.13–4.14.1.1). Senza
        // miglioramenti né leve, cioè in ogni campagna di prova, il raggruppamento è quello di
        // sempre: un reparto per archetipo, nell'ordine delle chiavi.
        typealias Specie = Reparto.Specie
        let regole = RegoleDegliAssetti(valori.assetti)
        func composizione(di parte: Parte) -> (reparti: [Reparto], dispersi: Int?, rientrati: [Reparto]?) {
            var perSpecie: [Specie: Int] = [:]
            // Gli sciami rimasti in campo e quelli EVACUATI durante la ritirata, che sono salvi e
            // ricompaiono sulla mappa (01 §10.4, §10.6): fino alla build 32 questi ultimi andavano
            // perduti (incarico 32).
            let salvi = Array(battaglia.sciami.values) + (battaglia.sciamiEvacuati ?? [])
            for sciame in salvi where sciame.parte == parte {
                let pv = valori.archetipi[sciame.archetipo]?.puntiVitaPerAtomo ?? 1
                let atomi = sciame.atomiPresenti(puntiVitaPerAtomo: pv,
                                                 minimo: valori.minimi.atomiMinimiSciameVivo)
                perSpecie[Specie(archetipo: sciame.archetipo, miglioramento: sciame.miglioramento,
                                 leva: sciame.leva), default: 0] += Int(atomi)
            }
            for elemento in battaglia.deck[parte] ?? [] where elemento.esemplari > 0 {
                perSpecie[Specie(archetipo: elemento.archetipo, miglioramento: elemento.miglioramento,
                                 leva: elemento.leva), default: 0] += Int(elemento.atomi) * elemento.esemplari
            }
            // Chi non ha più nulla di ciò che era sceso in battaglia è ANNIENTATO, e i suoi resti con
            // lui (01 §4.10, §15.2.3; incarico 33): i resti non scendono in campo, e non tengono vivo
            // un gruppo che ha perduto ogni sciame. Non è una dispersione di superstiti: nessuno è
            // tornato dal campo, e l'esito non ne dichiara.
            guard perSpecie.values.contains(where: { $0 > 0 }) else { return ([], nil, nil) }
            // I RESTI tornano nei totali (01 §4.10): erano contati e non schierati. Si contano sui
            // totali per specie, come gli sciami che sono scesi.
            let gruppo = stato.gruppi[inSospeso.gruppo(di: parte)]
            let fermi = gruppo?.repartiFermi(regole) ?? []
            let prima = regole.totali(di: gruppo?.composizione ?? [])
            for reparto in prima {
                let resti = fermi.contains(reparto.archetipo) ? reparto.atomi : regole.resti(reparto)
                if resti > 0 { perSpecie[reparto.specie, default: 0] += resti }
            }
            let ordinate = perSpecie.keys.sorted { a, b in
                if a.archetipo != b.archetipo { return a.archetipo < b.archetipo }
                if a.miglioramento != b.miglioramento { return (a.miglioramento ?? "") < (b.miglioramento ?? "") }
                return (a.leva ?? -1) < (b.leva ?? -1)
            }
            let tornati: [Reparto] = ordinate.compactMap { specie in
                let atomi = perSpecie[specie]!
                guard atomi > 0 else { return nil }
                // Uno sciame RIDOTTO non conserva identità fra una battaglia e l'altra (01 §4.11): la
                // specie che ha perso atomi torna a raggrupparsi da sé nell'assetto più piccolo. Quella
                // che non ne ha persi conserva la ripartizione che aveva: nessuno dei suoi sciami è
                // stato ridotto.
                let diPrima = prima.first { $0.specie == specie }
                let conservata = diPrima?.atomi == atomi ? diPrima?.ripartizione : nil
                return Reparto(archetipo: specie.archetipo, atomi: atomi,
                               miglioramento: specie.miglioramento, leva: specie.leva, ripartizione: conservata)
            }
            // E chi torna con atomi che non bastano più a formare NEMMENO UNO sciame non è più un
            // gruppo, e LASCIA SUBITO LA MAPPA (01 §4.10.2; RDA-194): un gruppo armato che non può
            // schierare nulla non combatterebbe più, e resterebbe sulla mappa da inseguire o da portarsi
            // dietro — misurato al banco, erano battaglie chiuse al primo comando senza un colpo (S31g).
            // I suoi uomini però non sono perduti (decisione del titolare del 5 dicembre 2026; incarico
            // 34): l'esito ne dichiara il numero, perché la campagna lo dica a chi gioca, e i reparti coi
            // loro tratti — archetipo, miglioramento, anno di leva —, che rientrano in patria a fine
            // campagna. Senza ripartizione: quegli atomi non formano uno sciame.
            guard regole.schierabili(tornati) > 0 else {
                return ([], tornati.reduce(0) { $0 + $1.atomi }, tornati.map { $0.con(ripartizione: nil) })
            }
            return (tornati, nil, nil)
        }
        let (compGiocatore, dispersiGiocatore, rientratiGiocatore) = composizione(di: .giocatore)
        let (compAvversario, dispersiAvversario, rientratiAvversario) = composizione(di: .avversario)
        let vincitore = esito.sconfitto.avversaria
        func posizione(di parte: Parte, composizione: [Reparto]) -> Cella? {
            if composizione.isEmpty { return nil }                 // annientato: sparisce (01 §15.2.3)
            // Il vincitore resta nella casella contesa (01 §15.5). L'eccezione dei documenti — il
            // vincitore che ripiega perché ha vinto avendo chiamato ritirata DOPO l'avversario (01
            // §15.2.2) — è IRRAGGIUNGIBILE col motore attuale: `MotoreBattaglia.valida` respinge una
            // seconda `dichiaraResa` (riga 325, `resaNonDisponibile`), sicché una sola parte può
            // chiamare ritirata ed è sempre lo sconfitto; il vincitore non chiama mai ritirata (S25b).
            if parte == vincitore { return inSospeso.casella }
            // Lo sconfitto ripiega di una casella all'indietro (01 §10.6): la PRIMA casella di
            // ripiegamento (verso il proprio quartier generale, secondo la definizione del taglio),
            // come DEFAULT — il giocatore sceglie la sua dall'interfaccia. Vuoto = resta (caso limite).
            return caselleDiRipiegamento(per: parte, da: inSospeso.casella, stato: stato).first
                ?? inSospeso.casella
        }
        return EsitoInCampagna(
            identificatore: inSospeso.identificatore, casella: inSospeso.casella,
            sconfitto: esito.sconfitto, modo: esito.modo,
            gruppoGiocatore: inSospeso.gruppoGiocatore, gruppoAvversario: inSospeso.gruppoAvversario,
            composizioneGiocatore: compGiocatore, composizioneAvversario: compAvversario,
            posizioneGiocatore: posizione(di: .giocatore, composizione: compGiocatore),
            posizioneAvversario: posizione(di: .avversario, composizione: compAvversario),
            dispersiGiocatore: dispersiGiocatore, dispersiAvversario: dispersiAvversario,
            rientratiGiocatore: rientratiGiocatore, rientratiAvversario: rientratiAvversario)
    }

    /// Le CASELLE DI RIPIEGAMENTO dello sconfitto (01 §10.6, §15.6): le caselle ALLE SPALLE della
    /// posizione secondo la STESSA definizione del taglio del rifornimento (01 §5.2.2.2, `MotoreCampagna
    /// .caselleAlleSpalle`) — «retrostante significa dalla parte del proprio quartier generale» —
    /// ristrette a quelle STRETTAMENTE più vicine al proprio quartier generale (un passo all'indietro,
    /// mai un avanzamento: 01 §10.6), libere da un proprio gruppo (una formazione per parte per casella,
    /// 01 §5.6.0.2) e NON META di una marcia propria in corso: la destinazione di una marcia è prenotata
    /// quanto una casella occupata, come per la validazione della marcia (`MotoreCampagna.valida`), perché
    /// all'arrivo ospiterebbe due gruppi della stessa parte (incarico 29: la misura della frequenza ha visto
    /// lo sconfitto ripiegare nella meta di una marcia, e da lì la scelta del gruppo della battaglia
    /// successiva dipendeva dall'ordine del dizionario dei gruppi). La prenotazione dello sconfitto stesso
    /// non conta: la battaglia ne interrompe la marcia (`applicaEsitoInCampagna`). Non introduce una
    /// seconda nozione di direzione: usa quella del taglio. In ordine
    /// deterministico (per riga poi colonna). Fra queste il giocatore SCEGLIE dall'interfaccia; la
    /// condotta e il default prendono la prima. VUOTO al margine o con le spalle occupate: il caso
    /// limite lo gestisce il chiamante lasciando lo sconfitto nella casella contesa (S25a, dichiarato).
    public static func caselleDiRipiegamento(per parte: Parte, da casella: Cella,
                                             stato: StatoCampagna) -> [Cella] {
        let qg = stato.mappa.quartierGenerale(di: parte)
        let distanzaAttuale = stato.griglia.distanza(casella, qg)
        let prenotate = Set(stato.gruppi.values.compactMap { gruppo -> Cella? in
            gruppo.parte == parte && gruppo.posizione != casella ? gruppo.marcia?.destinazione : nil
        })
        return MotoreCampagna.caselleAlleSpalle(di: casella, qg: qg, griglia: stato.griglia)
            .filter { c in
                stato.griglia.distanza(c, qg) < distanzaAttuale     // un passo verso casa, mai avanti
                    && stato.occupante(di: c, parte: parte) == nil  // libera da un proprio gruppo
                    && !prenotate.contains(c)                       // e non meta di una marcia propria
                    && stato.fortezza(su: c).map { $0.parte == parte || !stato.haLaGuarnigione($0) } ?? true // né fra mura nemiche
            }
            .sorted { $0.riga == $1.riga ? $0.colonna < $1.colonna : $0.riga < $1.riga }
    }
}
