import Foundation
import Dati

// LA FORTEZZA SUL FRONTE E IL SUO ASSEDIO (01 §5.14.3, §8 bis; incarico 42; RDA-250, RDA-251). Vale per le due parti,
// nelle campagne nate con la sesta edizione delle regole.
//
// La guarnigione minima NON È UN GRUPPO: non riceve ordini, non aspetta la chiusura della giornata, non occupa la casella,
// non torna in patria. È uno stato della fortezza, e diventa un gruppo soltanto quando combatte — quando un gruppo armato
// nemico entra nella casella, o quando esce a rompere un blocco —, per tornare uno stato con l'esito della battaglia.

/// Una FORTEZZA, che vale come secondo quartier generale di chi la possiede (01 §5.14.3, §5.14.3.2).
public struct Fortezza: Hashable, Codable, Sendable {
    public let riga: Int
    public let colonna: Int
    public let parte: Parte
    /// Le giornate di occupazione che la prendono; nulle: quelle di ogni quartier generale.
    public let giornatePerLaPresa: Int?
    /// LA GUARNIGIONE che vi sta (01 §5.14.3.1). Nulla quando non ne ha più, e nelle fortezze che non ne dichiarano una.
    public var guarnigione: [Reparto]?
    /// Da quante chiusure di giornata di fila un gruppo armato nemico le sta accanto (01 §8b.5). Nullo se nessuno la blocca.
    public var blocco: Int?

    public init(riga: Int, colonna: Int, parte: Parte, guarnigione: [Reparto]? = nil, giornatePerLaPresa: Int? = nil) {
        self.giornatePerLaPresa = giornatePerLaPresa
        self.riga = riga; self.colonna = colonna; self.parte = parte; self.guarnigione = guarnigione
    }
    public var casella: Cella { Cella(riga: riga, colonna: colonna) }
}

/// CIÒ CHE ACCADE A UNA FORTEZZA, in un solo insieme chiuso: è la forma dell'evento e quella della voce di registro.
public struct FattoDellaFortezza: Hashable, Codable, Sendable {
    public enum Che: Hashable, Codable, Sendable {
        /// Un gruppo armato nemico vi è dentro: mancano quelle giornate alla presa (01 §5.18.3).
        case occupata(mancano: Int)
        case tenuta(mancano: Int)
        /// Chi vi era dentro non c'è più, e il conto delle giornate si azzera.
        case liberata
        /// È presa: per questa campagna non serve più a nessuno (01 §5.14.3.4).
        case presa
        /// Comincia il blocco (01 §8b.5): chi le sta attorno non riceve più rifornimenti.
        case bloccata
        /// La guarnigione uscirà alla prossima chiusura, se il blocco resta (01 §8b.5.1).
        case sortitaImminente
        /// La guarnigione è uscita contro chi la blocca, in quella casella.
        case sortita(contro: Cella)
    }
    public let casella: Cella
    /// Di chi è la fortezza.
    public let parte: Parte
    public let che: Che
    public init(casella: Cella, parte: Parte, che: Che) { self.casella = casella; self.parte = parte; self.che = che }

    /// Vero se il fatto entra nel registro del giocatore: ciò che non ha deciso lui (01 §5.17.1). Ciò che l'avversario fa
    /// alla sua fortezza, la presa dell'una e dell'altra, la sortita della guarnigione avversaria.
    public var entraNelRegistro: Bool {
        switch che {
        case .tenuta: return false // le giornate che mancano le dice la casella
        case .occupata, .liberata, .bloccata: return parte == .giocatore
        case .presa, .sortitaImminente, .sortita: return true
        }
    }

    /// Un esemplare per ciascun fatto che può accadere alla fortezza di ciascuna parte, per le prove: la guarnigione del
    /// giocatore non esce da sé (RDA-251).
    public static let casiDiRiferimento: [FattoDellaFortezza] = Parte.allCases.flatMap { parte in
        [Che.occupata(mancano: 3), .tenuta(mancano: 1), .liberata, .presa, .bloccata, .sortitaImminente,
         .sortita(contro: Cella(riga: 1, colonna: 1))].prefix(parte == .giocatore ? 5 : 7).map {
            FattoDellaFortezza(casella: Cella(riga: 1, colonna: 1), parte: parte, che: $0) }
    }

    /// La chiave del testo, che dice già di chi è la fortezza: per il giocatore, e per chi ascolta.
    public var chiaveTesto: String { chiaveTesto(per: .giocatore) }
    public func chiaveTesto(per ascolta: Parte) -> String {
        let fatto: String
        switch che {
        case .occupata: fatto = "occupata"
        case .tenuta: fatto = "tenuta"
        case .liberata: fatto = "liberata"
        case .presa: fatto = "presa"
        case .bloccata: fatto = "bloccata"
        case .sortitaImminente: fatto = "sortita_imminente"
        case .sortita: fatto = "sortita"
        }
        return (parte == ascolta ? "propria." : "avversaria.") + fatto
    }
}

extension StatoCampagna {
    /// Le giornate di occupazione che prendono ciò che sta in quella casella: la fortezza ha le sue (01 §5.14.3.5), il
    /// quartier generale quelle della regola. Nulle se la campagna non dichiara la presa.
    public func giornatePerLaPresa(di casella: Cella) -> Int? {
        regole.map { fortezza(su: casella)?.giornatePerLaPresa ?? $0.giornatePerLaPresa }
    }

    /// La fortezza in quella casella, se c'è.
    public func fortezza(su casella: Cella) -> Fortezza? { fortezze?.first { $0.casella == casella } }

    /// Vero se la fortezza è stata presa in questa campagna: allora è neutralizzata per tutti (01 §5.14.3.4).
    public func ePresa(_ fortezza: Fortezza) -> Bool { quartieriGeneraliPresi?.contains(fortezza.casella) ?? false }

    /// Vero se la fortezza serve a chi la possiede: non è stata presa, e nessun gruppo armato nemico vi è dentro.
    public func eInFunzione(_ fortezza: Fortezza) -> Bool {
        sestaEdizione && !ePresa(fortezza)
            && occupante(di: fortezza.casella, parte: fortezza.parte.avversaria)?.categoria.eArmata != true
    }

    /// Le fortezze in funzione di una parte.
    public func fortezzeInFunzione(di parte: Parte) -> [Fortezza] {
        (fortezze ?? []).filter { $0.parte == parte && eInFunzione($0) }
    }

    /// Vero se la guarnigione di quella fortezza può ancora combattere.
    public func haLaGuarnigione(_ fortezza: Fortezza) -> Bool {
        sestaEdizione && !ePresa(fortezza) && !(fortezza.guarnigione ?? []).isEmpty
    }

    /// Vero se la parte ha ancora chi combatte su questo fronte: un gruppo armato, o una guarnigione. È ciò che decide
    /// l'annientamento (01 §5.14.3.3): chi ha ancora una guarnigione dentro le mura non è annientato.
    public func haAncoraArmati(_ parte: Parte) -> Bool {
        gruppiArmati(di: parte) > 0 || (fortezze ?? []).contains { $0.parte == parte && haLaGuarnigione($0) }
    }

    /// Le caselle dei gruppi armati che bloccano una fortezza: quelli che le stanno accanto (01 §8b.5), nell'ordine in
    /// cui la guarnigione li affronterebbe: il meno numeroso per primo.
    public func chiBlocca(_ fortezza: Fortezza) -> [Gruppo] {
        gruppi.values.filter {
            $0.parte == fortezza.parte.avversaria && $0.categoria.eArmata && griglia.adiacenti($0.posizione, fortezza.casella)
        }.sorted { ($0.atomiTotali, $0.id) < ($1.atomiTotali, $1.id) }
    }

    /// CIÒ CHE SI VEDE DALLA FORTEZZA (01 §5.14.5): tutta la mappa, tranne le due righe più profonde del nemico; nei
    /// formati fino al sei per sei, tutta. Chi è in vista da lassù non è nascosto: nessuno tende un agguato lì sotto (01
    /// §5.14.5.2).
    public func siVedeDallaFortezza(_ casella: Cella, di parte: Parte) -> Bool {
        guard sestaEdizione, let fortezze, !fortezze.isEmpty, !fortezzeInFunzione(di: parte).isEmpty else { return false }
        guard griglia.righe > 6 else { return true }
        return parte == .giocatore ? casella.riga > 2 : casella.riga <= griglia.righe - 2
    }
}

extension MotoreCampagna {
    /// Vero se il gruppo è rifornito dalla propria fortezza (01 §5.2.2.6, §5.2.2.7): vi sta dentro, oppure le sta attorno e
    /// nessuno la blocca — il blocco ferma ciò che esce e non affama chi è dentro (01 §5.14.3.6).
    public func rifornitoDallaFortezza(_ gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        inZonaDellaFortezza(gruppo.posizione, di: gruppo.parte, stato: stato)
    }

    /// Vero se in quella casella chi è di quella parte è rifornito dalla propria fortezza.
    public func inZonaDellaFortezza(_ casella: Cella, di parte: Parte, stato: StatoCampagna) -> Bool {
        stato.fortezzeInFunzione(di: parte).contains { fortezza in
            casella == fortezza.casella || (stato.chiBlocca(fortezza).isEmpty
                && max(abs(fortezza.riga - casella.riga), abs(fortezza.colonna - casella.colonna)) <= 1)
        }
    }

    /// QUANTO È VICINA LA SORTITA della guarnigione avversaria bloccata (01 §8b.5.1): i tre termini di imminenza (02 §4.4).
    public enum ImminenzaDellaSortita: String, Sendable, Hashable, CaseIterable {
        case lontana, vicina, imminente
        public var chiaveTesto: String { "sortita." + rawValue }
    }
    public func imminenzaDellaSortita(_ fortezza: Fortezza, stato: StatoCampagna) -> ImminenzaDellaSortita? {
        guard let blocco = fortezza.blocco, let soglia = sogliaDellaSortita(fortezza, stato: stato),
              stato.occupante(di: fortezza.casella, parte: fortezza.parte) == nil else { return nil }
        switch soglia - blocco {
        case ...1: return .imminente
        case 2: return .vicina
        default: return .lontana
        }
    }

    /// Vero se in quella casella c'è una fortezza nemica che ha ancora chi la difende: vi entra soltanto chi è armato, e
    /// marciando (01 §8b.2: l'assedio si combatte).
    func eChiusa(_ casella: Cella, a parte: Parte, stato: StatoCampagna) -> Bool {
        stato.fortezza(su: casella).map { $0.parte != parte && stato.haLaGuarnigione($0) } ?? false
    }

    /// Chi sta nella propria fortezza combatte dietro le mura, finché nessuno vi è entrato prima di questa battaglia.
    func dietroLeMura(_ gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        guard stato.sestaEdizione, let fortezza = stato.fortezza(su: gruppo.posizione), fortezza.parte == gruppo.parte else { return false }
        return !stato.ePresa(fortezza) && stato.occupazione(di: fortezza.casella) == nil
    }

    /// Il lieve malus dell'assediato (01 §8b.5): dopo le giornate di blocco dei valori chi è nella fortezza combatte come
    /// dopo una marcia forzata.
    func stancoDelBlocco(_ gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        guard let soglia = valoriCampagna.fortezza?.bloccoAlMalus else { return false }
        let sua = gruppo.dellaFortezza ?? gruppo.posizione
        guard let fortezza = stato.fortezza(su: sua), fortezza.parte == gruppo.parte, dietroLeMura(gruppo, stato: stato) || gruppo.dellaFortezza != nil
        else { return false }
        return (fortezza.blocco ?? 0) >= soglia
    }

    /// La giornata di blocco alla quale la guarnigione avversaria esce (01 §8b.5.1), secondo la fama dell'ufficiale. La
    /// guarnigione del giocatore non esce da sé: resiste finché lui manda qualcuno (RDA-251).
    public func sogliaDellaSortita(_ fortezza: Fortezza, stato: StatoCampagna) -> Int? {
        guard fortezza.parte == .avversario, stato.haLaGuarnigione(fortezza), let fama = ufficialeDelFronte(stato)?.fama else { return nil }
        return valoriCampagna.fortezza?.sogliaDellaSortita(fama)
    }

    /// IL BLOCCO E LA SORTITA (01 §8b.5, §8b.5.1): passo di fine giornata, a marce compiute e prima degli scontri. Chi
    /// blocca conta una giornata in più, e chi non blocca più azzera; raggiunta la soglia la guarnigione esce contro il
    /// meno numeroso di chi le sta accanto, allo scoperto. Restituisce gli eventi e chi è uscito, che conta fra gli arrivati.
    func avanzaGliAssedi(_ stato: inout StatoCampagna) -> (eventi: [EventoCampagna], usciti: Set<IdGruppo>) {
        guard stato.sestaEdizione, let fortezze = stato.fortezze else { return ([], []) }
        var eventi: [EventoCampagna] = []
        var usciti = Set<IdGruppo>()
        for (indice, fortezza) in fortezze.enumerated() {
            let bloccano = stato.eInFunzione(fortezza) ? stato.chiBlocca(fortezza) : []
            guard !bloccano.isEmpty else { stato.fortezze![indice].blocco = nil; continue }
            let giornate = (fortezza.blocco ?? 0) + 1
            stato.fortezze![indice].blocco = giornate
            if giornate == 1 { eventi.append(racconta(.bloccata, di: fortezza, in: &stato)) }
            guard let soglia = sogliaDellaSortita(fortezza, stato: stato), stato.occupante(di: fortezza.casella, parte: fortezza.parte) == nil,
                  let bersaglio = bloccano.first(where: { stato.occupante(di: $0.posizione, parte: fortezza.parte) == nil }) else { continue }
            if giornate == soglia - 1 { eventi.append(racconta(.sortitaImminente, di: fortezza, in: &stato)) }
            guard giornate >= soglia else { continue }
            usciti.insert(schiera(indice, in: bersaglio.posizione, &stato))
            eventi.append(racconta(.sortita(contro: bersaglio.posizione), di: fortezza, in: &stato))
        }
        return (eventi, usciti)
    }

    /// LA GUARNIGIONE SI SCHIERA contro chi è appena entrato nella fortezza (01 §8b.2), se nessun gruppo armato del suo
    /// padrone la difende già. Chi vi stava senza armi ne esce, nella prima casella libera accanto.
    func schieraLeGuarnigioni(_ stato: inout StatoCampagna, arrivati: Set<IdGruppo>) {
        guard stato.sestaEdizione, let fortezze = stato.fortezze else { return }
        for (indice, fortezza) in fortezze.enumerated() where stato.haLaGuarnigione(fortezza) {
            guard let assale = stato.occupante(di: fortezza.casella, parte: fortezza.parte.avversaria),
                  assale.categoria.eArmata, arrivati.contains(assale.id) else { continue }
            if let chiVista = stato.occupante(di: fortezza.casella, parte: fortezza.parte) {
                guard !chiVista.categoria.eArmata,
                      let fuori = stato.griglia.vicini(di: fortezza.casella).sorted().first(where: { casella in
                          !stato.gruppi.values.contains { $0.posizione == casella || $0.marcia?.destinazione == casella } })
                else { continue }
                stato.gruppi[chiVista.id]!.posizione = fuori
                stato.gruppi[chiVista.id]!.marcia = nil
            }
            _ = schiera(indice, in: fortezza.casella, &stato)
        }
    }

    /// Il nome con cui la guarnigione sta nei dati finché combatte: non è della lista dei nomi dei gruppi.
    public static let nomeDellaGuarnigione: IdentificatoreDati = "guarnigione"

    private func schiera(_ indice: Int, in casella: Cella, _ stato: inout StatoCampagna) -> IdGruppo {
        let fortezza = stato.fortezze![indice]
        let id = IdGruppo(stato.prossimoIdGruppo)
        stato.prossimoIdGruppo += 1
        var gruppo = Gruppo(id: id, parte: fortezza.parte, nome: Self.nomeDellaGuarnigione, posizione: casella,
                            composizione: fortezza.guarnigione ?? [], azioneSpesa: true)
        gruppo.dellaFortezza = fortezza.casella
        stato.gruppi[id] = gruppo
        stato.fortezze![indice].guarnigione = nil
        return id
    }

    /// CHI TORNA DENTRO (01 §8b.4): con l'esito di una battaglia la guarnigione che ha vinto rientra nella fortezza con chi
    /// le resta; quella che ha perduto si disperde. E quando chi difendeva la fortezza la perde, la guarnigione cade con
    /// lui. Un blocco rotto ricomincia da capo.
    func rientraLaGuarnigione(dopo esito: EsitoInCampagna, di gruppo: Gruppo?, composizione: [Reparto], in stato: inout StatoCampagna) {
        guard stato.sestaEdizione, let fortezze = stato.fortezze else { return }
        for (indice, fortezza) in fortezze.enumerated() {
            if let gruppo, gruppo.dellaFortezza == fortezza.casella {
                let tiene = esito.sconfitto != gruppo.parte && !composizione.isEmpty
                stato.fortezze![indice].guarnigione = tiene ? composizione : nil
                stato.fortezze![indice].blocco = nil
            } else if esito.casella == fortezza.casella, esito.sconfitto == fortezza.parte {
                stato.fortezze![indice].guarnigione = nil
            }
        }
    }

    /// Il fatto come evento, e nel registro se vi entra.
    func racconta(_ che: FattoDellaFortezza.Che, di fortezza: Fortezza, in stato: inout StatoCampagna) -> EventoCampagna {
        let fatto = FattoDellaFortezza(casella: fortezza.casella, parte: fortezza.parte, che: che)
        if fatto.entraNelRegistro { annota(.fortezza(fatto), in: &stato) }
        return .fortezza(fatto)
    }
}
