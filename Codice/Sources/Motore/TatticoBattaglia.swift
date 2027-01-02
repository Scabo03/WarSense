import Foundation
import Dati

/// Il tattico avversario di prima stesura (05 §5.3, 05 §15.3). Interamente
/// deterministico come ogni parte del Motore (01 §12.1): le sue scelte discendono
/// da propensioni e valutazioni, mai da estrazioni (05 §4.3); le parità si
/// risolvono per ordine di identificatore. Produce comandi ordinari, validati
/// dallo stesso percorso di chiunque (05 §5.1): non è un'eccezione al ciclo.
public struct TatticoBattaglia: Sendable {
    let motore: MotoreBattaglia
    public let ufficiale: DefinizioneUfficiale
    public let parte: Parte

    public init(motore: MotoreBattaglia, ufficiale: DefinizioneUfficiale, parte: Parte) {
        self.motore = motore
        self.ufficiale = ufficiale
        self.parte = parte
    }

    /// La metà della scala delle propensioni: sopra si agisce, sotto si attende.
    private var meta: Scalato { Scalato(millesimi: 500) }

    /// La propensione alla ritirata, ridotta dal vantaggio nascosto quando il
    /// tattico comanda l'avversario del giocatore (01 §13.2, 05 §5.5).
    private var propensioneRitirataEffettiva: Scalato {
        guard parte == .avversario else { return ufficiale.propensioneRitirata }
        return ufficiale.propensioneRitirata * motore.valori.vantaggi.riduzionePropensioneRitirataAvversaria
    }

    /// Il prossimo comando per il proprio turno. Restituisce sempre un comando
    /// valido; quando non resta nulla di utile, la fine del turno.
    public func prossimoComando(stato: StatoBattaglia) -> ComandoBattaglia {
        decisione(stato: stato).comando
    }

    /// Il prossimo comando con la sua ragione, quando la ragione non si legge dal comando (incarico 33):
    /// la resa dichiarata per le perdite e quella dichiarata per uscire da uno stallo (01 §10.7.1) sono lo
    /// stesso comando, e chi misura quante battaglie si chiudono per stallo deve poterle distinguere senza
    /// rifare altrove il ragionamento del tattico.
    public struct Decisione: Hashable, Sendable {
        public let comando: ComandoBattaglia
        /// Vero se il comando è la resa con cui l'avversario esce da uno stallo.
        public let perStallo: Bool
    }

    public func decisione(stato: StatoBattaglia) -> Decisione {
        func ordinaria(_ comando: ComandoBattaglia) -> Decisione { Decisione(comando: comando, perStallo: false) }
        guard stato.esito == nil, stato.parteDiTurno == parte else { return ordinaria(.fineTurno) }

        if let comando = comandoDiRitirata(stato: stato) { return ordinaria(comando) }
        // CHI SI RITIRA SI RITIRA (01 §10.11; incarico 44): dichiarata la resa non schiera riserve, non avanza e
        // non ingaggia. Chi non è ancora uscito e ha un bersaglio a portata tira per coprire gli altri; il resto
        // aspetta il turno dopo. Fino alla build 44 il tattico riportava indietro chi poteva e poi gettava in
        // campo il mazzo e mandava avanti gli altri: la ritirata costava l'esercito, e non la battaglia.
        if stato.resaDichiarataDa == parte {
            return ordinaria(tiroDiCopertura(stato: stato) ?? .fineTurno)
        }
        if stato.resaDichiarataDa == nil, convieneLaResa(stato: stato),
           motore.valida(.dichiaraResa, parte: parte, stato: stato).eValido {
            return ordinaria(.dichiaraResa)
        }
        if let comando = comandoDiPiazzamento(stato: stato) { return ordinaria(comando) }
        if let comando = comandoDiReparto(stato: stato) { return ordinaria(comando) }
        if convieneUscireDalloStallo(stato: stato),
           motore.valida(.dichiaraResa, parte: parte, stato: stato).eValido {
            return Decisione(comando: .dichiaraResa, perStallo: true)
        }
        return ordinaria(.fineTurno)
    }

    // MARK: - Resa e ritirata

    /// La soglia di perdite oltre la quale il tattico dichiara la resa, espressa
    /// come proporzione delle forze impiegate (01 §10.2, RDA-46): tolleranza alle
    /// perdite divisa per la propensione effettiva alla ritirata. Oltre l'unità la
    /// soglia è irraggiungibile e la resa non avviene mai.
    ///
    /// È pubblica perché il programma di verifica la misuri leggendola, anziché
    /// riscrivere altrove la formula (05 §12, incarico della fase C).
    public var sogliaDiResa: Scalato {
        let propensione = propensioneRitirataEffettiva
        guard propensione > .zero else { return Scalato(intero: Int64.max / Scalato.fattore) }
        return ufficiale.tolleranzaPerdite / propensione
    }

    /// La resa conviene quando le perdite raggiungono la soglia (01 §13.2): con la
    /// propensione ridotta dal vantaggio nascosto la soglia sale e la resa resta
    /// possibile ma rara.
    private func convieneLaResa(stato: StatoBattaglia) -> Bool {
        guard propensioneRitirataEffettiva > .zero else { return false }
        return motore.proporzionePerdite(per: parte, stato: stato) >= sogliaDiResa && staPerdendo(stato: stato)
    }

    /// NON SI ARRENDE CHI STA VINCENDO (incarico 44; RDA-268). Oltre la soglia di perdite il tattico guarda il campo:
    /// la resa conviene soltanto a chi ha meno forze — ciò che ha in campo e ciò che tiene nel mazzo — di quante ne
    /// vede in campo all'altro. Il mazzo dell'altro non lo conosce (01 §7.7.1). Fino alla build 44 la soglia bastava
    /// da sé, e a forze pari vinceva chi si arrendeva per secondo.
    private func staPerdendo(stato: StatoBattaglia) -> Bool {
        let mie = motore.forzeInCampo(di: parte, stato: stato) + motore.forzeNelMazzo(di: parte, stato: stato)
        let sue = motore.forzeInCampo(di: parte.avversaria, stato: stato)
        return mie < (motore.valori.combattimento.quotaDiChiStaPerdendo ?? .uno).applicato(a: sue)
    }

    /// LO STALLO (01 §10.7.1; incarico 32): nessuna delle due parti può più avvicinarsi all'altra né
    /// colpirla. È l'avversario a uscirne, ritirandosi: la sconfitta è una decisione e non un calcolo
    /// (01 §15.2.4), e una battaglia in cui nessuno può raggiungere l'altro non può restare aperta. Fino
    /// alla build 33 accadeva a due schieramenti troppo ingombranti per avanzare; col passo sempre
    /// possibile (01 §9.5.0.4; incarico 33) quelli avanzano, e questa resta la rete di sicurezza per i
    /// casi in cui ogni via è chiusa.
    private func convieneUscireDalloStallo(stato: StatoBattaglia) -> Bool {
        parte == .avversario && stato.resaDichiarataDa == nil && motore.nessunoPuoAvvicinarsi(stato)
    }

    private func comandoDiRitirata(stato: StatoBattaglia) -> ComandoBattaglia? {
        guard stato.resaDichiarataDa == parte else { return nil }
        let vantaggi = motore.valori.vantaggi
        for sciame in stato.sciamiOrdinati where sciame.parte == parte {
            if parte == .avversario && vantaggi.ritirataAvversariaSoloUltimaRiga {
                // L'avversario ritira soltanto dalla propria riga più arretrata (01 §13.2).
                guard stato.griglia.avanzamento(di: sciame.posizione, per: parte) == 0 else { continue }
            }
            if motore.valida(.ritiraUnita(sciame: sciame.id), parte: parte, stato: stato).eValido {
                return .ritiraUnita(sciame: sciame.id)
            }
        }
        // L'avversario evacua soltanto dalla propria riga più arretrata: chi sta più avanti vi torna.
        if parte == .avversario, vantaggi.ritirataAvversariaSoloUltimaRiga {
            for sciame in stato.sciamiOrdinati where sciame.parte == parte && !sciame.azioneSpesa {
                let indietro = stato.griglia.celleArretrate(di: sciame.posizione, per: parte)
                    .filter { stato.occupante(di: $0) == nil && !stato.ostacoli.contains($0) }.sorted()
                for cella in indietro
                where motore.valida(.muovi(sciame: sciame.id, percorso: [cella]), parte: parte, stato: stato).eValido {
                    return .muovi(sciame: sciame.id, percorso: [cella])
                }
            }
        }
        return nil
    }

    /// Il tiro di chi copre la ritirata: chi non è impegnato e ha un bersaglio a portata.
    private func tiroDiCopertura(stato: StatoBattaglia) -> ComandoBattaglia? {
        let nemici = stato.sciamiOrdinati.filter { $0.parte == parte.avversaria }
        for sciame in stato.sciamiOrdinati
        where sciame.parte == parte && !sciame.azioneSpesa && !stato.impegnato(sciame.id) {
            if let tiro = comandoDiTiro(sciame: sciame, nemici: nemici, stato: stato) { return tiro }
        }
        return nil
    }

    // MARK: - Piazzamento

    /// Piazza il primo elemento del mazzo che, così com'è il turno, può scendere in campo: lo
    /// seleziona se non è quello selezionato, poi lo piazza. Un elemento che il Motore non ammette in
    /// alcuna cella — perché il volume che resta non basta — NON si seleziona (incarico 32). Fino alla
    /// build 32 il tattico selezionava comunque il primo elemento diverso da quello selezionato, e con
    /// un elemento impiazzabile seguito da un altro ancora da piazzare alternava la selezione dei due
    /// senza chiudere mai il turno: è la causa di tutte le battaglie che al banco non si concludevano
    /// (33 nella misura della frequenza, 78 nel banco del regno).
    private func comandoDiPiazzamento(stato: StatoBattaglia) -> ComandoBattaglia? {
        guard let elementi = stato.deck[parte] else { return nil }
        let celle = celleDiPiazzamentoOrdinate(stato: stato)
        for (indice, elemento) in elementi.enumerated() where elemento.esemplari > 0 {
            var selezionato = stato
            selezionato.selezione[parte] = indice
            guard let cella = celle.first(where: {
                motore.valida(.piazza(cella: $0), parte: parte, stato: selezionato).eValido
            }) else { continue }
            if stato.selezione[parte] == indice { return .piazza(cella: cella) }
            let selezione = ComandoBattaglia.seleziona(indiceDeck: indice)
            if motore.valida(selezione, parte: parte, stato: stato).eValido { return selezione }
        }
        return nil
    }

    /// L'ordine delle celle di piazzamento: dal centro con tendenza bassa,
    /// dai fianchi con tendenza all'accerchiamento alta (01 §14.3). Deterministico.
    private func celleDiPiazzamentoOrdinate(stato: StatoBattaglia) -> [Cella] {
        let f = motore.valori.formati[stato.formato]!
        let righe = stato.griglia.righeDiPiazzamento(per: parte, quante: f.righeDiPiazzamento)
        let centro = (stato.griglia.colonne + 1) * 500 // centro in millesimi di colonna
        let daiFianchi = ufficiale.tendenzaAccerchiamento >= meta
        var celle: [Cella] = []
        for riga in (parte == .avversario ? Array(righe) : Array(righe).reversed()) {
            let colonne = (1...stato.griglia.colonne).sorted { a, b in
                let da = abs(a * 1000 - centro), db = abs(b * 1000 - centro)
                if da != db { return daiFianchi ? da > db : da < db }
                return a < b
            }
            celle.append(contentsOf: colonne.map { Cella(riga: riga, colonna: $0) })
        }
        return celle
    }

    // MARK: - Azioni dei reparti

    /// Tiro, ingaggio, oppure un passo verso il nemico più vicino, reparto per reparto.
    ///
    /// IL PASSO CHE SPENDE TUTTO IL TURNO (01 §9.5.0.4; incarico 33) si tiene per ultimo: nel primo giro
    /// ogni reparto tira, ingaggia o fa il passo che il volume paga; soltanto se nessuno ha trovato nulla
    /// da fare un reparto che non può pagare il proprio passo lo fa spendendo il turno intero. Quel passo
    /// vuole il volume intatto e non ne lascia: fatto per primo fermerebbe ogni altro reparto, turno dopo
    /// turno, per far avanzare il più lento. Così gli agili arrivano per primi e l'ingombrante li segue
    /// quando non hanno più volume da spendere.
    private func comandoDiReparto(stato: StatoBattaglia) -> ComandoBattaglia? {
        let linea = rigaDelPiuArretrato(stato: stato)
        if let comando = comandoDiReparto(stato: stato, spendendoTuttoIlTurno: false, linea: linea) { return comando }
        // Nessuno aspetta chi non può muoversi: se in questo turno non si è speso nulla, chi è avanti prosegue.
        if linea != nil, stato.bilancio[parte]?.spesa == 0,
           let comando = comandoDiReparto(stato: stato, spendendoTuttoIlTurno: false, linea: nil) { return comando }
        if let comando = comandoDiReparto(stato: stato, spendendoTuttoIlTurno: true, linea: nil) { return comando }
        // Con gli ostacoli in campo, chi in linea d'aria non si avvicina gira loro attorno (incarico 44).
        guard motore.valori.combattimento.turniDiAttesa != nil, !stato.ostacoli.isEmpty, stato.bilancio[parte]?.spesa == 0 else { return nil }
        return comandoDiReparto(stato: stato, spendendoTuttoIlTurno: false, linea: nil, girandoAttorno: true)
            ?? comandoDiReparto(stato: stato, spendendoTuttoIlTurno: true, linea: nil, girandoAttorno: true)
    }

    private func comandoDiReparto(stato: StatoBattaglia, spendendoTuttoIlTurno: Bool, linea: Int?,
                                  girandoAttorno: Bool = false) -> ComandoBattaglia? {
        let nemici = stato.sciamiOrdinati.filter { $0.parte == parte.avversaria }
        guard !nemici.isEmpty else { return nil }
        let attende = attendeLAttacco(nemici: nemici, stato: stato)
        for sciame in stato.sciamiOrdinati
        where sciame.parte == parte && !sciame.azioneSpesa && !stato.impegnato(sciame.id) {
            let cammino = distanza(da: sciame.posizione, stato: stato, girandoAttorno: girandoAttorno)
            let vicino = nemici.min {
                let da = cammino($0.posizione), db = cammino($1.posizione)
                return da != db ? da < db : $0.id < $1.id
            }!
            let verso = distanza(da: vicino.posizione, stato: stato, girandoAttorno: girandoAttorno)
            if let tiro = comandoDiTiro(sciame: sciame, nemici: nemici, stato: stato) { return tiro }
            if ufficiale.propensioneAttacco >= meta,
               motore.valida(.ingaggia(sciame: sciame.id, bersaglio: vicino.id),
                             parte: parte, stato: stato).eValido {
                return .ingaggia(sciame: sciame.id, bersaglio: vicino.id)
            }
            // Fa il passo chi non attende l'attacco e non è già troppo avanti ai suoi.
            if ufficiale.propensioneAttacco >= meta, !attende,
               linea.map({ stato.griglia.avanzamento(di: sciame.posizione, per: parte) < $0 + Self.righeFraPrimoEUltimo }) ?? true {
                let passi = stato.griglia.vicini(di: sciame.posizione)
                    .filter { stato.occupante(di: $0) == nil && !stato.ostacoli.contains($0) }
                    .sorted { a, b in
                        let da = verso(a), db = verso(b)
                        return da != db ? da < db : a < b
                    }
                // Il primo passo che avvicina e che il volume basta a pagare (incarico 32). Fino alla
                // build 32 si provava soltanto il più vicino di tutti, e chi non poteva pagarlo — una
                // riga più avanti — restava fermo anche quando un altro passo, di lato, lo portava a
                // contatto: la battaglia non finiva.
                for passo in passi
                where verso(passo) < verso(sciame.posizione) {
                    guard let costi = motore.valida(.muovi(sciame: sciame.id, percorso: [passo]),
                                                    parte: parte, stato: stato).costi,
                          costi.tuttoIlTurno == spendendoTuttoIlTurno else { continue }
                    return .muovi(sciame: sciame.id, percorso: [passo])
                }
            }
        }
        return nil
    }

    /// La distanza da una cella a ogni altra: in linea d'aria, oppure A PIEDI, girando attorno agli ostacoli (incarico 44).
    /// Un reparto fermo davanti a un ostacolo non aveva alcun passo che in linea d'aria lo avvicinasse, e con due parti che
    /// avanzano insieme una battaglia poteva restare così. Le celle occupate non contano: chi le occupa si sposta. A chi un
    /// cammino non ce l'ha resta la linea d'aria.
    private func distanza(da origine: Cella, stato: StatoBattaglia, girandoAttorno: Bool) -> (Cella) -> Int {
        guard girandoAttorno else { return { stato.griglia.distanza(origine, $0) } }
        var passi = [origine: 0], fronte = [origine]
        while !fronte.isEmpty {
            var prossimo: [Cella] = []
            for cella in fronte {
                for vicina in stato.griglia.vicini(di: cella) where passi[vicina] == nil && !stato.ostacoli.contains(vicina) {
                    passi[vicina] = passi[cella]! + 1
                    prossimo.append(vicina)
                }
            }
            fronte = prossimo
        }
        return { passi[$0] ?? stato.griglia.righe * stato.griglia.colonne + stato.griglia.distanza(origine, $0) }
    }

    /// CHI DIFENDE ATTENDE (incarico 44; RDA-270). Chi occupava la casella tiene la propria posizione finché nessuno gli
    /// arriva a due celle, nessuno lo ha colpito e la pazienza non è finita: andare incontro a chi attacca, un
    /// reparto alla volta, gli regalava la battaglia — al banco, a forze pari, chi attendeva vinceva 40 volte su
    /// cento, e attendendo davvero 54. La pazienza è ciò che manca alla propensione all'attacco: il prudente aspetta
    /// a lungo, l'irruente quasi per nulla, e chi attacca li riconosce (01 §14.5). Finita quella avanza, sicché
    /// nessuna battaglia resta ferma.
    private func attendeLAttacco(nemici: [Sciame], stato: StatoBattaglia) -> Bool {
        guard let base = motore.valori.combattimento.turniDiAttesa, parte == stato.primoOccupante, stato.contatti.isEmpty,
              (stato.perditeSubite[parte] ?? 0) == 0,
              Int64(stato.turniGiocati[parte] ?? 0) <= (Scalato.uno - ufficiale.propensioneAttacco).applicato(a: Int64(base))
        else { return false }
        return !stato.sciami.values.contains { mio in
            mio.parte == parte && nemici.contains { stato.griglia.distanza(mio.posizione, $0.posizione) <= Self.celleDiGuardia }
        }
    }

    /// SI AVANZA INSIEME (incarico 44; RDA-270): finché nessuno è a contatto, un reparto non precede di più di una riga
    /// il più arretrato di chi combatte da vicino. Il volume di un turno muove uno o due reparti pesanti, e chi
    /// correva avanti arrivava solo. Nullo quando la mischia è cominciata, e allora ognuno accorre.
    private func rigaDelPiuArretrato(stato: StatoBattaglia) -> Int? {
        guard motore.valori.combattimento.turniDiAttesa != nil, stato.contatti.isEmpty else { return nil }
        return stato.sciami.values.filter { $0.parte == parte && motore.valori.archetipi[$0.archetipo]?.offesaTiro == nil }
            .map { stato.griglia.avanzamento(di: $0.posizione, per: parte) }.min()
    }

    /// Struttura della condotta, non bilanciamento: le celle di guardia di chi attende, e di quante righe chi avanza può
    /// precedere l'ultimo dei suoi prima di aspettarlo.
    private static let celleDiGuardia = 2, righeFraPrimoEUltimo = 2

    /// Tira al bersaglio a portata contro cui il proiettile fisso del reparto rende
    /// di più (01 §3.3.1, §9.9); parità risolte per distanza e poi per identificatore.
    private func comandoDiTiro(sciame: Sciame, nemici: [Sciame],
                               stato: StatoBattaglia) -> ComandoBattaglia? {
        let archetipo = motore.valori.archetipi[sciame.archetipo]!
        guard let offesa = archetipo.offesaTiro, sciame.munizioni > 0 else { return nil }
        let bersagli = nemici.sorted { a, b in
            let ea = motore.efficacia(offesa: offesa, protezione: motore.valori.protezioni[a.protezione]!)
            let eb = motore.efficacia(offesa: offesa, protezione: motore.valori.protezioni[b.protezione]!)
            if ea != eb { return ea > eb }
            let da = stato.griglia.distanza(sciame.posizione, a.posizione)
            let db = stato.griglia.distanza(sciame.posizione, b.posizione)
            return da != db ? da < db : a.id < b.id
        }
        for bersaglio in bersagli {
            let comando = ComandoBattaglia.tira(sciame: sciame.id, bersaglio: bersaglio.id)
            if motore.valida(comando, parte: parte, stato: stato).eValido { return comando }
        }
        return nil
    }
}
