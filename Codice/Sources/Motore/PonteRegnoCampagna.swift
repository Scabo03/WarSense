import Foundation
import Dati

/// Dove sono le formazioni del regno sul fronte di una campagna aperta (incarico 32): quelle che vi
/// sono, con la casella e i reparti che hanno adesso, e quelle che devono ancora arrivare. Una
/// formazione partita che non è né fra le une né fra le altre non c'è più: distrutta, o riunita a
/// un'altra.
public struct SituazioneDelFronte: Hashable, Sendable {
    public struct Presenza: Hashable, Sendable {
        public let casella: Cella
        public let composizione: [Reparto]
        public init(casella: Cella, composizione: [Reparto]) {
            self.casella = casella; self.composizione = composizione
        }
    }
    public let sulFronte: [IdentificatoreDati: Presenza]
    public let inArrivo: Set<IdentificatoreDati>

    public init(sulFronte: [IdentificatoreDati: Presenza], inArrivo: Set<IdentificatoreDati>) {
        self.sulFronte = sulFronte; self.inArrivo = inArrivo
    }
}

/// Il PONTE fra il regno e la campagna, nella modalità a sciami (incarico 30, RDA-162, RDA-166):
/// gemello di `PonteCampagnaBattaglia`. Due funzioni pure. La prima fa della campagna dell'anno uno
/// scenario — la mappa e le forze avversarie del fronte, le forze del regno al posto di quelle
/// fisse dello scenario, il calendario —; la seconda ricava dallo stato di una campagna conclusa
/// l'esito che il regno riceve. Lo scenario è iscritto nell'atto di fondazione della campagna, e
/// l'esito nel giornale del regno: nessuno dei due si ricalcola alla ripresa.
public enum PonteRegnoCampagna {

    public enum Errore: Error, Equatable {
        /// Le forze non sono della modalità a sciami.
        case forzeDiAltraModalita
        /// Il regno non ha formazioni armate da mandare (RDA-164).
        case nessunaFormazioneArmata
        /// Lo scenario del fronte non dà all'avversario alcun gruppo armato: la campagna si
        /// concluderebbe alla prima battaglia mai combattuta.
        case fronteSenzaAvversarioArmato
        case mappaIgnota(IdentificatoreDati)
        case formatoIgnoto(IdentificatoreDati)
    }

    /// Lo scenario della campagna dell'anno su un fronte (incarico 31). Partono le formazioni che il
    /// giocatore non tiene in patria, ciascuna col proprio NOME, nell'ordine in cui il regno le
    /// conserva: quelle che ci sono già occupano le caselle che lo scenario del fronte assegna ai
    /// gruppi del giocatore, nell'ordine dello scenario, e poi le caselle libere più vicine al
    /// proprio quartier generale, a parità di distanza le più lontane da quello avversario (01 §5.2.1.1:
    /// la stessa regola degli arrivi, incarico 32). Le reclute
    /// dell'ultimo inverno entrano come ARRIVI DALLA PATRIA (01 §5.2.1): quelle pronte in primavera
    /// con la prima giornata, quelle pronte in estate e in autunno con la prima giornata di quella
    /// stagione, a campagna aperta. Le formazioni tenute in patria, e quelle che maturano soltanto
    /// con l'inverno successivo, non partono: il loro nome è riservato, perché nessun gruppo nato
    /// sul fronte lo prenda.
    ///
    /// Se le formazioni che partono subito sono più dei nomi o delle caselle disponibili, le armate
    /// in eccesso confluiscono nell'armata che le precede.
    ///
    /// LE FORZE AVVERSARIE (decisione del titolare del 22 novembre 2026, RDA-163; incarico 33): se c'è
    /// un regno avversario, ciò che il giocatore si trova davanti è il presidio che quel regno ha su
    /// quel fronte — le formazioni che ci sono e le reclute pronte in primavera —, e non i gruppi che
    /// la base dichiara. Entrano nelle caselle che la base dichiara per l'avversario, se ne dichiara, e
    /// poi in quelle libere nell'ordine in cui vi entrerebbe chi viene dalla patria avversaria. Senza un
    /// regno avversario (`avversarie` nullo) valgono i gruppi avversari della base: è la forma delle
    /// prove che non riguardano il regno avversario.
    ///
    /// LA REGOLA D'APERTURA (01 §5.2.1.1; incarico 36), una per le due parti: sulla PRIMA casella — il
    /// quartier generale, quando la base non ne dichiara, com'è nei fronti del gioco — comincia la
    /// formazione ARMATA PIÙ NUMEROSA (decisione del titolare sulla proposta dell'incarico 35, domanda 1;
    /// chiude S32a); le altre prendono le caselle che seguono, nell'ordine in cui il regno le conserva.
    /// L'ordine dei gruppi nello scenario — e quindi dei loro identificatori — resta quello del regno:
    /// cambia soltanto chi sta in quale casella.
    public static func scenario(delFronte base: ScenarioCampagna, forze: ForzeDelRegno,
                                avversarie: ForzeDelRegno? = nil,
                                calendario: CalendarioDiCampagna,
                                valori: ValoriCampagna) throws -> ScenarioCampagna {
        guard case .sciami(let tutte, _) = forze else { throw Errore.forzeDiAltraModalita }
        var nemiche: [FormazioneDelRegno]? = avversarie.map { $0.sulFronteInPrimavera }
        if let nemiche, !nemiche.contains(where: { $0.categoria.eArmata }) {
            throw Errore.fronteSenzaAvversarioArmato
        }
        var formazioni = tutte.filter { $0.parteConLaCampagna && $0.arrivo == nil }
        let inArrivo = tutte.filter { $0.parteConLaCampagna && $0.arrivo != nil }
        let restano = tutte.filter { !$0.parteConLaCampagna }
        guard formazioni.contains(where: { $0.categoria.eArmata }) else {
            throw Errore.nessunaFormazioneArmata
        }
        // Senza un regno avversario le forze nemiche sono quelle che la base dichiara, e ne serve una
        // armata; con un regno avversario la base è soltanto un luogo (incarico 36).
        guard nemiche != nil || base.gruppiAvversario.contains(where: { $0.categoria == "armato" }) else {
            throw Errore.fronteSenzaAvversarioArmato
        }
        guard let definizione = valori.mappe[base.mappa] else { throw Errore.mappaIgnota(base.mappa) }
        guard let formato = valori.formatiMappa[definizione.formato] else {
            throw Errore.formatoIgnoto(definizione.formato)
        }
        let mappa = MappaCampagna(definizione: definizione, formato: formato)
        let griglia = mappa.griglia

        // Il tetto: le caselle della mappa, e i nomi della lista chiusa che restano all'avversario
        // dopo quelli che il regno tiene per sé (01 §5.6.0.4). Oltre il tetto delle caselle le
        // armate in eccesso confluiscono nella precedente; se all'avversario non restassero nomi,
        // confluiscono finché ne restano.
        func nomiLiberi() -> Int {
            let inUso = Set(formazioni.map(\.nome)).union(inArrivo.map(\.nome)).union(restano.map(\.nome))
            return valori.nomiGruppi.filter { !inUso.contains($0) }.count
        }
        // Le formazioni avversarie hanno lo stesso tetto: quando i nomi non bastano confluiscono per
        // prime le armate di chi ne ha di più, e a parità quelle avversarie.
        func confluisconoLeAvversarie() -> Bool {
            guard var elenco = nemiche,
                  let ultima = elenco.lastIndex(where: { $0.categoria.eArmata }),
                  let precedente = elenco[..<ultima].lastIndex(where: { $0.categoria.eArmata }) else { return false }
            elenco[precedente].composizione += elenco[ultima].composizione
            elenco.remove(at: ultima)
            nemiche = elenco
            return true
        }
        func armate(_ elenco: [FormazioneDelRegno]) -> Int { elenco.filter { $0.categoria.eArmata }.count }
        /// Le formazioni avversarie come sono adesso, dopo le confluenze.
        func self_nemiche() -> [FormazioneDelRegno]? { nemiche }
        func confluisconoLeProprie() -> Bool {
            guard let ultima = formazioni.lastIndex(where: { $0.categoria.eArmata }),
                  let precedente = formazioni[..<ultima].lastIndex(where: { $0.categoria.eArmata })
            else { return false }
            formazioni[precedente].composizione += formazioni[ultima].composizione
            formazioni.remove(at: ultima)
            return true
        }
        // LE CASELLE D'APERTURA (01 §5.2.1.1; incarico 36): quelle che la base dichiara per quella parte,
        // nel suo ordine, e poi quelle della PROPRIA METÀ della mappa nell'ordine in cui vi entra chi viene
        // dalla patria. Nessuno comincia oltre la linea di mezzo: fino alla build 35 le formazioni in più
        // prendevano le caselle libere più vicine dovunque fossero, e un regno cresciuto apriva la campagna
        // con propri gruppi accanto al quartier generale avversario, o sopra.
        func caselleDisponibili(di parte: Parte, dichiarate: [Cella], occupate: Set<Cella> = []) -> [Cella] {
            var esito: [Cella] = []
            for casella in dichiarate + mappa.caselleDallaPatria(di: parte).filter({ mappa.nellaMeta(di: parte, $0) })
            where !occupate.contains(casella) && !esito.contains(casella) {
                esito.append(casella)
            }
            return esito
        }
        let caselle = caselleDisponibili(di: .giocatore, dichiarate: base.gruppiGiocatore.map(\.casella))
        // Le formazioni che partono subito non possono essere più delle loro caselle: le armate in più
        // confluiscono nell'armata che le precede.
        while formazioni.count > caselle.count {
            guard confluisconoLeProprie() else { break }
        }
        // I nomi: devono bastare ai gruppi avversari. Senza un regno avversario confluiscono le
        // armate del giocatore, come sempre; con un regno avversario confluisce per prima un'armata
        // di chi ne ha di più — a parità dell'avversario —, e poi di chi ancora può.
        while nomiLiberi() < (nemiche?.count ?? base.gruppiAvversario.count) {
            if let elenco = nemiche, armate(elenco) >= armate(formazioni), confluisconoLeAvversarie() { continue }
            if confluisconoLeProprie() { continue }
            guard confluisconoLeAvversarie() else { break }
        }

        func dichiarata(_ categoria: CategoriaFormazione) -> (String, Int?, Int?, Int?) {
            switch categoria {
            case .armato: return ("armato", nil, nil, nil)
            case .ricognizione(let competenza): return ("ricognizione", competenza, nil, nil)
            case .nonArmata(let carico, let sogliaProtezione): return ("non_armata", nil, carico, sogliaProtezione)
            }
        }

        var gruppi: [ScenarioCampagna.GruppoIniziale] = []
        let posti = caselleDApertura(formazioni, caselle: caselle)
        for (indice, formazione) in formazioni.enumerated() {
            guard let casella = posti[indice] else { continue }
            let (categoria, competenza, carico, soglia) = dichiarata(formazione.categoria)
            gruppi.append(.init(riga: casella.riga, colonna: casella.colonna,
                                composizione: formazione.composizione.map(ScenarioCampagna.RepartoIniziale.init),
                                categoria: categoria, competenza: competenza, carico: carico,
                                sogliaProtezione: soglia, nome: formazione.nome))
        }

        // Gli arrivi: la prima giornata della stagione in cui la formazione è pronta.
        var arrivi: [ScenarioCampagna.ArrivoProgrammato] = []
        for formazione in inArrivo {
            guard let stagione = formazione.arrivo,
                  let posizione = Stagione.operative.firstIndex(of: stagione) else { continue }
            let (categoria, competenza, carico, soglia) = dichiarata(formazione.categoria)
            arrivi.append(.init(giorno: posizione * calendario.giornatePerStagione + 1, nome: formazione.nome,
                                composizione: formazione.composizione.map(ScenarioCampagna.RepartoIniziale.init),
                                categoria: categoria, competenza: competenza, carico: carico,
                                sogliaProtezione: soglia))
        }

        // I gruppi avversari: quelli del regno avversario, se c'è, nelle caselle dello scenario e poi
        // nelle libere dalla parte della sua patria; mai in una casella che il giocatore occupa. Non
        // portano un nome: glielo dà la fabbrica fra quelli liberi, e non lo si dice (02 §6.4.1).
        var gruppiAvversari = base.gruppiAvversario
        if let nemiche {
            let caselleAvversarie = caselleDisponibili(di: .avversario, dichiarate: base.gruppiAvversario.map(\.casella),
                                                     occupate: Set(gruppi.map(\.casella)))
            // Se le caselle non bastano, le armate avversarie confluiscono anziché sparire.
            while (self_nemiche() ?? []).count > caselleAvversarie.count, confluisconoLeAvversarie() {}
            gruppiAvversari = []
            let schierate = self_nemiche() ?? nemiche
            let postiAvversari = caselleDApertura(schierate, caselle: caselleAvversarie)
            for (indice, formazione) in schierate.enumerated() {
                guard let casella = postiAvversari[indice] else { continue }
                let (categoria, competenza, carico, soglia) = dichiarata(formazione.categoria)
                gruppiAvversari.append(.init(riga: casella.riga, colonna: casella.colonna,
                                             composizione: formazione.composizione.map(ScenarioCampagna.RepartoIniziale.init),
                                             categoria: categoria, competenza: competenza, carico: carico,
                                             sogliaProtezione: soglia))
            }
        }

        return ScenarioCampagna(mappa: base.mappa, gruppiGiocatore: gruppi,
                                gruppiAvversario: gruppiAvversari,
                                forzeNemiche: base.forzeNemiche,
                                struttureDiRifornimento: base.struttureDiRifornimento,
                                calendario: calendario,
                                nomiRiservati: restano.map(\.nome),
                                arrivi: arrivi,
                                regole: RegoleDiCampagna(giornatePerLaPresa: valori.presa.giornateDiOccupazione))
    }

    /// LA REGOLA D'APERTURA (01 §5.2.1.1; incarico 36): a ciascuna formazione, nell'ordine dato, la sua
    /// casella fra quelle disponibili, nell'ordine dato. La prima casella va alla formazione ARMATA con più
    /// atomi — a parità, alla prima nell'ordine —; le altre formazioni prendono le caselle che seguono,
    /// nel loro ordine. Nullo per chi resta senza casella. Senza formazioni armate l'ordine resta com'è.
    public static func caselleDApertura(_ formazioni: [FormazioneDelRegno], caselle: [Cella]) -> [Cella?] {
        var ordine = Array(formazioni.indices)
        var prima: Int?
        for indice in formazioni.indices where formazioni[indice].categoria.eArmata {
            if prima.map({ formazioni[indice].atomiTotali > formazioni[$0].atomiTotali }) ?? true { prima = indice }
        }
        if let prima {
            ordine.removeAll { $0 == prima }
            ordine.insert(prima, at: 0)
        }
        var posti = [Cella?](repeating: nil, count: formazioni.count)
        for (posizione, indice) in ordine.enumerated() where posizione < caselle.count {
            posti[indice] = caselle[posizione]
        }
        return posti
    }

    /// Dove sono, sul fronte di una campagna APERTA, le formazioni che il regno vi ha mandato (02
    /// §6.5.4.5; S29q, punto d; incarico 32): una lettura sola dello stato della campagna, per ciò che
    /// la patria dice. Il regno continua a non saperne nulla finché la campagna non si conclude; è la
    /// schermata che legge l'uno e l'altra.
    public static func situazione(di stato: StatoCampagna) -> SituazioneDelFronte {
        var sulFronte: [IdentificatoreDati: SituazioneDelFronte.Presenza] = [:]
        for gruppo in stato.gruppiOrdinati where gruppo.parte == .giocatore {
            sulFronte[gruppo.nome] = .init(casella: gruppo.posizione, composizione: gruppo.composizione)
        }
        return SituazioneDelFronte(sulFronte: sulFronte,
                                   inArrivo: Set((stato.arriviInAttesa ?? []).map(\.nome)))
    }

    /// L'esito che una campagna CONCLUSA porta al regno; nulla se la campagna non è conclusa o non
    /// dichiara un calendario. I superstiti sono i gruppi del giocatore com'erano alla conclusione,
    /// nell'ordine dei loro identificatori: tornano come formazioni, col NOME che portavano sul
    /// fronte (incarico 31). Con loro tornano gli arrivi dalla patria che la campagna non ha fatto
    /// in tempo a ricevere, ancora in arrivo: non erano mai partiti. E con loro tornano gli uomini dei
    /// gruppi che avevano lasciato il fronte perché non formavano più uno sciame, che si uniscono alle
    /// formazioni armate rientrate secondo la regola delle specie (`ForzeDelRegno.coiRientrati`; 01
    /// §4.10.2; incarico 34), entrando nel totale della loro specie con gli `assetti` dati: l'esito dice anche
    /// chi li ha accolti. Le battaglie vinte e perse si
    /// contano sul registro, che le annota tutte (01 §5.17.1).
    public static func esito(da stato: StatoCampagna, fronte: IdentificatoreDati,
                             assetti: Assetti? = nil) -> EsitoCampagna? {
        guard let conclusione = stato.conclusione, let calendario = stato.calendario else { return nil }
        let rientrati = stato.rientratiInPatria ?? []
        let (tornati, rientri) = ForzeDelRegno.coiRientrati(
            stato.gruppiOrdinati
                .filter { $0.parte == .giocatore }
                .map { FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione) },
            rientrati: rientrati.filter { $0.parte == .giocatore }, assetti: assetti)
        var superstiti = tornati
        for arrivo in stato.arriviInAttesa ?? [] {
            superstiti.append(FormazioneDelRegno(nome: arrivo.nome, categoria: arrivo.categoria,
                                                 composizione: arrivo.composizione,
                                                 arrivo: calendario.stagione(del: arrivo.giorno)))
        }
        var vinte = 0, perse = 0
        for voce in stato.registro {
            if case .battagliaConclusa(_, let giocatoreSconfitto) = voce.fatto {
                if giocatoreSconfitto { perse += 1 } else { vinte += 1 }
            }
        }
        // I SUPERSTITI AVVERSARI (incarico 33): i gruppi dell'altra parte com'erano alla conclusione,
        // di ogni categoria. Tornano al regno avversario di quel fronte, che li rinomina per posizione.
        // Coi loro uomini che avevano lasciato il fronte, con la stessa regola (01 §4.10.2): rientrano nel
        // regno avversario, e chi li accoglie non si dichiara, perché i nomi avversari non si dicono.
        let avversari = ForzeDelRegno.coiRientrati(
            stato.gruppiOrdinati
                .filter { $0.parte == .avversario }
                .map { FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione) },
            rientrati: rientrati.filter { $0.parte == .avversario }, assetti: assetti).formazioni
        return EsitoCampagna(fronte: fronte, anno: calendario.anno, modo: conclusione.modo,
                             vincitore: conclusione.vincitore, giornate: conclusione.giorno,
                             battaglieVinte: vinte, battagliePerse: perse,
                             superstiti: .sciami(formazioni: superstiti, prossimoNome: 0),
                             superstitiAvversari: .sciami(formazioni: avversari, prossimoNome: 0),
                             conoscenza: conoscenza(da: stato, conclusione: conclusione),
                             rientratiInPatria: rientri.isEmpty ? nil : rientri)
    }

    /// CIÒ CHE LA CAMPAGNA HA FATTO SAPERE del regno avversario (01 §5.9.1.7), letto sullo stato alla
    /// conclusione: la PENETRAZIONE, in centesimi della distanza fra i due quartieri generali, del
    /// gruppo armato del giocatore che è arrivato più vicino a quello avversario; la CONQUISTA, se la
    /// campagna è finita con la presa del quartier generale avversario; la RICOGNIZIONE, cioè le
    /// formazioni di ricognizione del giocatore ancora sul fronte. Le torri di osservazione non si
    /// possono ancora costruire, e sono zero.
    public static func conoscenza(da stato: StatoCampagna, conclusione: ConclusioneCampagna) -> ConoscenzaDelFronte {
        let proprio = stato.mappa.quartierGenerale(di: .giocatore)
        let altrui = stato.mappa.quartierGenerale(di: .avversario)
        let intera = stato.griglia.distanza(proprio, altrui)
        var penetrazione = 0
        for gruppo in stato.gruppi.values where gruppo.parte == .giocatore && gruppo.categoria.eArmata {
            let manca = stato.griglia.distanza(gruppo.posizione, altrui)
            if intera > 0 { penetrazione = max(penetrazione, min(100, max(0, (intera - manca) * 100 / intera))) }
        }
        let esploratori = stato.gruppi.values.filter { $0.parte == .giocatore && $0.categoria.eRicognizione }.count
        return ConoscenzaDelFronte(penetrazione: penetrazione,
                                   conquista: conclusione.modo == .presa && conclusione.vincitore == .giocatore,
                                   ricognizione: esploratori, torri: 0)
    }

    /// LE FORZE E I PRESIDI CON CUI IL REGNO AVVERSARIO COMINCIA (incarico 33): i gruppi che lo scenario
    /// di ciascun fronte dà all'avversario, in fila nell'ordine dei fronti, coi nomi interni; e, per
    /// ciascun nome, il fronte che presidia. Nulla se nessun fronte ha uno scenario.
    public static func avversarioIniziale(sui fronti: [(fronte: IdentificatoreDati, scenario: ScenarioCampagna)],
                                          nomi: [IdentificatoreDati]) throws
        -> (forze: ForzeDelRegno, presidi: [IdentificatoreDati: IdentificatoreDati])? {
        var dichiarate: [FormazioneIniziale] = []
        var fronteDi: [IdentificatoreDati] = []
        for (fronte, scenario) in fronti {
            let sue = forzeAvversarie(dello: scenario)
            dichiarate += sue
            fronteDi += Array(repeating: fronte, count: sue.count)
        }
        guard !dichiarate.isEmpty else { return nil }
        let forze = try ForzeDelRegno.iniziali(dichiarate, nomi: nomi)
        var presidi: [IdentificatoreDati: IdentificatoreDati] = [:]
        for (indice, fronte) in fronteDi.enumerated() { presidi[nomi[indice]] = fronte }
        return (forze, presidi)
    }

    /// LE FORZE E I PRESIDI CON CUI IL REGNO AVVERSARIO COMINCIA, COME I VALORI DEL REGNO LI DICHIARANO
    /// (RDA-163; incarico 36): le formazioni nell'ordine dichiarato, coi nomi interni, e per ciascun nome
    /// il fronte che presidia. È la via del gioco; quella qui sopra resta alle prove che danno a un
    /// fronte una base con uno schieramento avversario fisso.
    public static func avversarioIniziale(dichiarato presidi: [PresidioIniziale], nomi: [IdentificatoreDati]) throws
        -> (forze: ForzeDelRegno, presidi: [IdentificatoreDati: IdentificatoreDati]) {
        let forze = try ForzeDelRegno.iniziali(presidi.map(\.formazione), nomi: nomi)
        var fronteDi: [IdentificatoreDati: IdentificatoreDati] = [:]
        for (indice, presidio) in presidi.enumerated() { fronteDi[nomi[indice]] = presidio.fronte }
        return (forze, fronteDi)
    }

    /// LE FORZE CHE UNO SCENARIO DÀ ALL'AVVERSARIO, come formazioni con cui un regno comincia (incarico
    /// 33): i suoi gruppi, nel suo ordine e con le loro categorie. Gli scenari non cambiano: ciò che era
    /// lo schieramento fisso di ogni primavera diventa il presidio iniziale di quel fronte nel regno
    /// avversario, sicché il primo anno su ogni fronte è lo scenario che i tester conoscono.
    public static func forzeAvversarie(dello scenario: ScenarioCampagna) -> [FormazioneIniziale] {
        scenario.gruppiAvversario.map { gruppo in
            FormazioneIniziale(categoria: gruppo.categoria,
                               composizione: gruppo.composizione.map {
                                   .init(archetipo: $0.archetipo, atomi: $0.atomi, ripartizione: $0.ripartizione) },
                               competenza: gruppo.competenza, carico: gruppo.carico,
                               sogliaProtezione: gruppo.sogliaProtezione)
        }
    }
}
