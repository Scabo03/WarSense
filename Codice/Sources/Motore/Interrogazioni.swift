import Foundation
import Dati

/// Le interrogazioni di sola lettura per la Presentazione (05 §9.4): la vista di una
/// parte è filtrata dall'unica eccezione alla trasparenza, l'opacità dell'imboscata
/// (01 §9.3.2.1). La Presentazione non calcola mai un dato di gioco.
public struct VistaBattaglia: Sendable {
    let motore: MotoreBattaglia
    let stato: StatoBattaglia
    let parte: Parte

    public init(motore: MotoreBattaglia, stato: StatoBattaglia, parte: Parte) {
        self.motore = motore; self.stato = stato; self.parte = parte
    }

    /// Vero se, per questa parte, gli sciami avversari sono nascosti (turno opaco: 01 §9.3.2.1).
    public var opacitaAttiva: Bool {
        if case .opacita = stato.sorpresa { return parte != stato.primoOccupante }
        if case .vantaggio = stato.sorpresa { return parte != stato.primoOccupante }
        return false
    }

    /// Lo sciame visibile in una cella, secondo la vista della parte.
    public func occupanteVisibile(di cella: Cella) -> Sciame? {
        guard let sciame = stato.occupante(di: cella) else { return nil }
        if opacitaAttiva && sciame.parte != parte { return nil }
        return sciame
    }

    /// Gli sciami visibili, nell'ordine di lettura delle loro celle.
    public var sciamiVisibili: [Sciame] {
        stato.sciamiOrdinati
            .filter { !(opacitaAttiva && $0.parte != parte) }
            .sorted { $0.posizione < $1.posizione }
    }

    /// Le celle valide per l'elemento selezionato, con i costi dichiarati:
    /// alimenta il rotore delle celle valide (02 §7.2) e gli annunci di cella (02 §3.3).
    public func celleValidePerSelezione() -> [(cella: Cella, costi: CostiDichiarati)] {
        guard stato.selezione[parte] != nil else { return [] }
        return stato.griglia.tutteLeCelle.compactMap { cella in
            guard case .valido(let costi) = motore.valida(.piazza(cella: cella), parte: parte, stato: stato)
            else { return nil }
            return (cella, costi)
        }
    }

    /// L'esito di validazione di un piazzamento sulla cella: è l'anteprima annunciata (05 §3.2).
    public func anteprimaPiazzamento(su cella: Cella) -> EsitoValidazione {
        motore.valida(.piazza(cella: cella), parte: parte, stato: stato)
    }

    /// Il percorso di una o due celle verso la destinazione (01 §9.5.0.3), deterministico:
    /// la via intermedia libera più a ovest. Regola di gioco, quindi vive qui (00 §3.2).
    public func percorsoMovimento(da id: IdSciame, a destinazione: Cella) -> [Cella]? {
        guard let sciame = stato.sciami[id] else { return nil }
        let distanza = stato.griglia.distanza(sciame.posizione, destinazione)
        if distanza == 1 { return [destinazione] }
        guard distanza == 2 else { return nil }
        let intermedie = stato.griglia.vicini(di: sciame.posizione)
            .filter { stato.griglia.adiacenti($0, destinazione)
                && stato.occupante(di: $0) == nil && !stato.ostacoli.contains($0) }
            .sorted()
        guard let via = intermedie.first else { return nil }
        return [via, destinazione]
    }

    /// Vero se il reparto ha almeno una destinazione raggiungibile con il volume
    /// residuo: quando è falso, l'azione di spostamento non si offre (02 §9.5).
    public func esisteDestinazione(per id: IdSciame) -> Bool {
        guard let sciame = stato.sciami[id] else { return false }
        return stato.griglia.tutteLeCelle.contains { cella in
            guard stato.griglia.distanza(sciame.posizione, cella) <= 2,
                  let percorso = percorsoMovimento(da: id, a: cella) else { return false }
            return motore.valida(.muovi(sciame: id, percorso: percorso),
                                 parte: parte, stato: stato).eValido
        }
    }

    /// Vero se almeno una destinazione del reparto è IL PASSO CHE SPENDE TUTTO IL TURNO (01 §9.5.0.4;
    /// incarico 33): la designazione lo dichiara una volta, prima che il giocatore scelga la cella
    /// (02 §9.2.3). Le destinazioni sono le celle adiacenti: la regola dà un passo di una cella.
    public func unPassoSpendeTuttoIlTurno(per id: IdSciame) -> Bool {
        guard let sciame = stato.sciami[id] else { return false }
        return stato.griglia.vicini(di: sciame.posizione).contains { cella in
            motore.valida(.muovi(sciame: id, percorso: [cella]), parte: parte, stato: stato).costi?.tuttoIlTurno == true
        }
    }

    /// Ciò che serve a decidere quando si designa un bersaglio (02 §9.2.1), tutto
    /// in forma qualitativa: efficacia dell'offesa (01 §9.9.1), fascia di vicinanza
    /// per il tiro (01 §9.10.1) e fascia di accerchiamento del bersaglio (01 §9.10.2).
    /// La Presentazione la annuncia e non la calcola (00 §3.2).
    public struct AnteprimaBersaglio: Hashable, Sendable {
        public let efficacia: EfficaciaQualitativa
        /// Presente per il solo tiro: la mischia non ha distanza da percorrere.
        public let vicinanza: FasciaVicinanza?
        public let accerchiamento: FasciaAccerchiamento
        /// Presente per il solo ingaggio (01 §9.11.3): la risposta che il bersaglio
        /// opporrebbe a chi lo ingaggia adesso. Il tiro non ne riceve alcuna, poiché
        /// la risposta è di mischia.
        public let risposta: TipoRisposta?
    }

    /// L'anteprima di un tiro, se il comando è ammissibile; altrimenti niente.
    public func anteprimaTiro(da id: IdSciame, su bersaglioId: IdSciame) -> AnteprimaBersaglio? {
        guard motore.valida(.tira(sciame: id, bersaglio: bersaglioId),
                            parte: parte, stato: stato).eValido,
              let sciame = stato.sciami[id], let bersaglio = stato.sciami[bersaglioId],
              let archetipo = motore.valori.archetipi[sciame.archetipo],
              let offesa = archetipo.offesaTiro else { return nil }
        return AnteprimaBersaglio(
            efficacia: motore.efficaciaQualitativa(
                offesa: offesa, protezione: motore.valori.protezioni[bersaglio.protezione]!),
            vicinanza: motore.fasciaVicinanza(
                distanza: stato.griglia.distanza(sciame.posizione, bersaglio.posizione),
                gittata: motore.gittataEffettiva(archetipo.gittata, stato: stato)),
            accerchiamento: motore.fasciaAccerchiamento(
                concorrenti: motore.concorrenti(contro: bersaglioId, stato: stato).count),
            risposta: nil)
    }

    /// L'anteprima di un ingaggio, se il comando è ammissibile; altrimenti niente.
    public func anteprimaIngaggio(da id: IdSciame, su bersaglioId: IdSciame) -> AnteprimaBersaglio? {
        guard motore.valida(.ingaggia(sciame: id, bersaglio: bersaglioId),
                            parte: parte, stato: stato).eValido,
              let sciame = stato.sciami[id], let bersaglio = stato.sciami[bersaglioId],
              let archetipo = motore.valori.archetipi[sciame.archetipo] else { return nil }
        return AnteprimaBersaglio(
            efficacia: motore.efficaciaQualitativa(
                offesa: archetipo.offesaMischia,
                protezione: motore.valori.protezioni[bersaglio.protezione]!),
            vicinanza: nil,
            accerchiamento: motore.fasciaAccerchiamento(
                concorrenti: motore.concorrenti(contro: bersaglioId, stato: stato).count),
            risposta: motore.rispostaAttesa(ingaggiando: bersaglioId, stato: stato))
    }

    /// L'informazione di stato della battaglia (02 §6.4): budget residuo, turno,
    /// riga avversaria più avanzata, righe alla soglia durante la ritirata.
    public struct InformazioneDiStato: Hashable, Sendable {
        public let volumeResiduo: Int64
        public let numeroGiro: Int
        public let rigaAvversariaPiuAvanzata: Int?
        public let righeAllaSogliaDiRitirata: Int?
    }

    public var informazioneDiStato: InformazioneDiStato {
        let avversaria = parte.avversaria
        let avanzamenti = stato.sciami.values
            .filter { $0.parte == avversaria && !(opacitaAttiva) }
            .map { stato.griglia.avanzamento(di: $0.posizione, per: avversaria) }
        let rigaPiuAvanzata: Int? = avanzamenti.max().map { avanzamento in
            avversaria == .giocatore ? stato.griglia.righe - avanzamento : 1 + avanzamento
        }
        var righeAllaSoglia: Int? = nil
        if let ritirante = stato.resaDichiarataDa, ritirante == parte {
            let f = motore.valori.formati[stato.formato]!
            let sogliaAvanzamento = stato.griglia.righe - 1 - f.righeSogliaRitirata
            let massimo = avanzamenti.max() ?? 0
            righeAllaSoglia = max(0, sogliaAvanzamento - massimo)
        }
        return InformazioneDiStato(volumeResiduo: stato.bilancio[parte]?.disponibile ?? 0,
                                   numeroGiro: stato.giro,
                                   rigaAvversariaPiuAvanzata: rigaPiuAvanzata,
                                   righeAllaSogliaDiRitirata: righeAllaSoglia)
    }
}
