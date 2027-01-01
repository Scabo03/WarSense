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
    /// Le formazioni CHIAMATE dalla patria che sono in viaggio verso il fronte, con la giornata in cui vi
    /// arrivano (progetto d'insieme §5.2; incarico 38).
    public let inViaggio: [IdentificatoreDati: Int]
    /// La giornata in corso sul fronte, e quante il suo calendario ne conta.
    public let data: DataDiCampagna?
    /// Quanti gruppi del giocatore non hanno ancora concluso la giornata (01 §5.6.9.2).
    public let daMuovere: Int
    /// La giornata alla quale il fronte è bloccato, se un altro fronte gliene dà una (01 §5.6.9.1).
    public let limite: Int?
    /// Vero se è bloccato adesso.
    public let bloccato: Bool
    /// La giornata in cui arriva l'esercito avversario che è ancora in marcia verso il fronte, se ce n'è uno
    /// e l'avversario non ha ancora nessuno sul fronte: è il contrattacco prima che arrivi (§5.2).
    public let arrivoAvversario: Int?

    public init(sulFronte: [IdentificatoreDati: Presenza], inArrivo: Set<IdentificatoreDati>,
                inViaggio: [IdentificatoreDati: Int] = [:], data: DataDiCampagna? = nil, daMuovere: Int = 0,
                limite: Int? = nil, bloccato: Bool = false, arrivoAvversario: Int? = nil) {
        self.sulFronte = sulFronte; self.inArrivo = inArrivo; self.inViaggio = inViaggio
        self.data = data; self.daMuovere = daMuovere; self.limite = limite; self.bloccato = bloccato
        self.arrivoAvversario = arrivoAvversario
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
    ///
    /// LA SECONDA EDIZIONE DELLE REGOLE (progetto d'insieme §5.2, §5.4, §7; incarico 37). Chi costruisce lo
    /// scenario per il gioco di oggi dichiara l'`edizione`, e con essa: l'`ufficiale` che comanda il fronte;
    /// la `riserva` che il governo avversario chiama all'apertura della campagna, che arriva al suo quartier
    /// generale dopo le `giornateDiViaggio`, riunita in una formazione sola; e le reclute avversarie
    /// d'estate e d'autunno, che arrivano con la prima giornata della loro stagione come quelle del
    /// giocatore (chiude S31m). Senza edizione lo scenario è quello della build 36.
    public static func scenario(delFronte base: ScenarioCampagna, forze: ForzeDelRegno,
                                avversarie: ForzeDelRegno? = nil,
                                calendario: CalendarioDiCampagna,
                                valori: ValoriCampagna,
                                edizione: Int? = nil,
                                ufficiale: IdentificatoreDati? = nil,
                                riserva: ForzeDelRegno? = nil,
                                giornateDiViaggio: Int? = nil,
                                nomiPerLAvversario: Int? = nil,
                                territorio: IdentificatoreDati? = nil,
                                scorte: Int? = nil, viveriAvversari: Int? = nil,
                                fortezza: Fortezza? = nil) throws -> ScenarioCampagna {
        guard case .sciami(let tutte, _) = forze else { throw Errore.forzeDiAltraModalita }
        var nemiche: [FormazioneDelRegno]? = avversarie.map { $0.sulFronteInPrimavera }
        if let nemiche, !nemiche.contains(where: { $0.categoria.eArmata }) {
            throw Errore.fronteSenzaAvversarioArmato
        }
        // CHI PARTE PER QUESTO FRONTE (progetto d'insieme §4.3.1; incarico 38). Se il regno ha già aperto il
        // fronte, chi è su quel territorio; se non lo ha ancora aperto — è la via ordinaria: lo scenario si
        // compone prima che il comando entri nel giornale del regno —, chi partirebbe ad aprirlo adesso.
        // Tutti gli altri restano, e i loro nomi sono riservati: in patria, o su un altro fronte.
        let gia = territorio.map { t in tutte.contains { $0.fronte == t } } ?? false
        // Senza dire il territorio — chi compone lo scenario della sola campagna dell'anno, com'era fino alla
        // build 37 — parte chi è destinato a partire, che il regno lo abbia già segnato su un fronte o no.
        func parte(_ formazione: FormazioneDelRegno) -> Bool {
            if gia { return formazione.fronte == territorio }
            if territorio == nil { return !formazione.inPatria && formazione.arrivo != .inverno }
            return formazione.parteConLaCampagna
        }
        var formazioni = tutte.filter { parte($0) && $0.arrivo == nil }
        var inArrivo = tutte.filter { parte($0) && $0.arrivo != nil }
        let restano = tutte.filter { !parte($0) }
        // LE RECLUTE PRONTE APRONO IL FRONTE (incarico 39; RDA-224; chiude S36i): se fra chi parte non c'è
        // un'armata che c'era già, sulla mappa dalla prima giornata stanno le reclute armate la cui stagione è
        // cominciata — nelle caselle d'apertura, come ogni formazione che parte —, e non entrano come arrivi.
        // Fino alla build 38 il regno rimasto con le sole reclute non apriva alcun fronte.
        if !formazioni.contains(where: { $0.categoria.eArmata }) {
            let pronte = inArrivo.filter {
                $0.categoria.eArmata && $0.ePronta(alGiorno: calendario.giornoIniziale,
                                                   giornatePerStagione: calendario.giornatePerStagione)
            }
            formazioni += pronte
            inArrivo.removeAll { pronte.contains($0) }
        }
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

        func dichiarata(_ categoria: CategoriaFormazione) -> (String, Int?, Int?, Int?) {
            switch categoria {
            case .armato: return ("armato", nil, nil, nil)
            case .ricognizione(let competenza): return ("ricognizione", competenza, nil, nil)
            case .nonArmata(let carico, let sogliaProtezione): return ("non_armata", nil, carico, sogliaProtezione)
            }
        }

        // GLI ARRIVI DELL'AVVERSARIO (incarico 37), nelle campagne della seconda edizione. Le sue reclute
        // d'estate e d'autunno, con la regola del giocatore; e la RISERVA chiamata dal suo governo, che
        // arriva riunita in una formazione sola dopo le giornate di viaggio. I nomi sono quelli interni del
        // suo regno: la fabbrica dà a chi arriva un nome della lista chiusa.
        var arriviAvversari: [ScenarioCampagna.ArrivoProgrammato] = []
        let secondaEdizione = (edizione ?? 1) >= 2
        if secondaEdizione, let avversarie {
            for formazione in avversarie.formazioni where !formazione.inPatria {
                guard let stagione = formazione.arrivo, stagione != .primavera,
                      let posizione = Stagione.operative.firstIndex(of: stagione) else { continue }
                let (categoria, competenza, carico, soglia) = dichiarata(formazione.categoria)
                arriviAvversari.append(.init(giorno: posizione * calendario.giornatePerStagione + 1, nome: formazione.nome,
                                             composizione: formazione.composizione.map(ScenarioCampagna.RepartoIniziale.init),
                                             categoria: categoria, competenza: competenza, carico: carico,
                                             sogliaProtezione: soglia))
            }
        }
        if secondaEdizione, let riserva, let viaggio = giornateDiViaggio {
            let armate = riserva.formazioni.filter { $0.categoria.eArmata && ($0.arrivo == nil || $0.arrivo == .primavera) }
            if let prima = armate.first {
                // Dalla giornata con cui il fronte si apre: la prima dell'anno, o quella più avanzata.
                arriviAvversari.append(.init(giorno: calendario.giornoIniziale + viaggio, nome: prima.nome,
                                             composizione: armate.flatMap(\.composizione).map(ScenarioCampagna.RepartoIniziale.init),
                                             riserva: true))
            }
        }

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
            where !occupate.contains(casella) && !esito.contains(casella)
                && casella != fortezza?.casella {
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
        while nomiLiberi() < (nemiche?.count ?? base.gruppiAvversario.count) + arriviAvversari.count {
            if let elenco = nemiche, armate(elenco) >= armate(formazioni), confluisconoLeAvversarie() { continue }
            if confluisconoLeProprie() { continue }
            guard confluisconoLeAvversarie() else { break }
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

        // I NOMI CHE RESTANO ALL'AVVERSARIO (01 §5.6.0.4; incarico 37). Il regno ne lascia `nomiPerLAvversario`
        // a ogni fronte; quelli che l'avversario di quest'anno non usa restano riservati per tutta la campagna,
        // sicché dividendo i propri gruppi il giocatore non torni in patria con più unità di quante il regno
        // ne può tenere, e l'anno dopo i nomi bastino ancora. L'avversario prende i suoi dal fondo della lista
        // (`FabbricaCampagna`), e i gruppi che nascono sul fronte dal principio: si riservano i nomi liberi
        // che stanno subito sopra quelli dell'avversario, sicché né gli uni né gli altri cambiano nome.
        var riservatiInPiu: [IdentificatoreDati] = []
        if let lasciati = nomiPerLAvversario {
            let servono = gruppiAvversari.count + arriviAvversari.count
            let delRegno = Set(formazioni.map(\.nome)).union(inArrivo.map(\.nome)).union(restano.map(\.nome))
            let liberi = valori.nomiGruppi.filter { !delRegno.contains($0) }
            // Mai più di quanti ne avanzano dopo aver dato all'avversario i suoi.
            let quanti = max(0, min(lasciati - servono, liberi.count - servono))
            riservatiInPiu = Array(liberi.dropLast(servono).suffix(quanti))
        }

        return ScenarioCampagna(mappa: base.mappa, gruppiGiocatore: gruppi,
                                gruppiAvversario: gruppiAvversari,
                                forzeNemiche: base.forzeNemiche,
                                struttureDiRifornimento: base.struttureDiRifornimento,
                                calendario: calendario,
                                nomiRiservati: restano.map(\.nome) + riservatiInPiu,
                                arrivi: arrivi,
                                regole: RegoleDiCampagna(giornatePerLaPresa: valori.presa.giornateDiOccupazione,
                                                         edizione: edizione, ufficiale: secondaEdizione ? ufficiale : nil,
                                                         scorte: scorte, viveriAvversari: viveriAvversari),
                                fortezze: fortezza.map { [$0] } ?? [],
                                arriviAvversari: arriviAvversari)
    }

    /// LO SCENARIO DELLA CAMPAGNA DELL'ANNO COME LO DÀ IL GIOCO DI OGGI (incarico 37): dal regno e dai suoi
    /// valori si ricavano le forze che partono, il presidio avversario di quel fronte, la sua riserva, le
    /// giornate di viaggio, l'ufficiale, e l'edizione corrente delle regole. È la via di chi fa nascere una
    /// campagna dal regno — la Sessione, il programma di verifica —, perché nessuno dei due ricomponga a mano
    /// ciò che il regno sa.
    ///
    /// COL MONDO (progetto d'insieme §4.3.1, §5.2; incarico 38). Il fronte si apre alla giornata `giorno`, o a
    /// quella che il regno dà — quella con cui lo ha aperto, se l'ha già aperto; la prossima, altrimenti. La
    /// riserva avversaria vi accorre soltanto se è in patria, o se è già su questo fronte: se è su un altro, il
    /// fronte ha il solo presidio. Se è l'AVVERSARIO ad avere aperto il fronte, lo scenario è quello del
    /// contrattacco (`scenarioDelContrattacco`).
    public static func scenario(delFronte base: ScenarioCampagna, fronte: IdentificatoreDati, regno stato: StatoRegno,
                                valoriRegno: ValoriRegno, valori: ValoriCampagna,
                                giorno: Int? = nil) throws -> ScenarioCampagna {
        let avversario = stato.regnoAvversario
        let aperto = stato.fronteAperto(su: fronte)
        let primaGiornata = giorno ?? aperto?.giornoDiApertura ?? stato.giornoDellaProssimaApertura
        let calendario = CalendarioDiCampagna(anno: stato.anno, giornatePerStagione: valoriRegno.giornatePerStagione,
                                              primaGiornata: primaGiornata)
        if aperto?.attaccante == .avversario {
            return try scenarioDelContrattacco(delFronte: base, fronte: fronte, regno: stato, calendario: calendario,
                                               valoriRegno: valoriRegno, valori: valori)
        }
        // Senza il mondo la riserva accorre sempre, com'era. Col mondo: quella che può accorrere adesso, se
        // il fronte non è ancora aperto; quella che vi è partita, se lo è già.
        var riserva = avversario?.riserva
        if valoriRegno.mondo != nil, let avversario {
            riserva = aperto == nil ? avversario.riservaChePuoAccorrere : avversario.riservaPartita(per: fronte)
        }
        return try scenario(
            delFronte: base, forze: stato.forze,
            avversarie: avversario?.forze(sul: fronte),
            calendario: calendario,
            valori: valori,
            edizione: valori.stratega == nil ? nil : RegoleDiCampagna.edizioneCorrente,
            ufficiale: MotoreRegno.ufficiale(del: fronte, regno: stato, valori: valoriRegno),
            riserva: riserva,
            giornateDiViaggio: valoriRegno.giornateDiViaggio(con: avversario?.regno.acquisizioni),
            nomiPerLAvversario: valoriRegno.nomiPerLAvversario,
            territorio: fronte,
            scorte: MotoreRegno.giorniDiViveriInPiu(stato, valori: valoriRegno),
            viveriAvversari: valoriRegno.viveriInPiu(con: avversario?.regno.acquisizioni),
            fortezza: fortezza(su: fronte, base: base, regno: stato, valori: valori))
    }

    /// LA FORTEZZA DI UN FRONTE (01 §5.14.3; incarico 42; RDA-250): quella che il territorio ha, nel sito della sua mappa,
    /// di chi possiede il territorio, con la guarnigione minima dei valori. Nulla se il territorio non ne ha una.
    public static func fortezza(su fronte: IdentificatoreDati, base: ScenarioCampagna, regno stato: StatoRegno,
                                valori: ValoriCampagna) -> Fortezza? {
        guard stato.ce(.fortezza, su: fronte), let dati = valori.fortezza,
              let sito = valori.mappe[base.mappa]?.piazzaforte else { return nil }
        return Fortezza(riga: sito.riga, colonna: sito.colonna, parte: stato.possiede(fronte) ? .giocatore : .avversario,
                        guarnigione: dati.guarnigione.map { Reparto(archetipo: $0.archetipo, atomi: $0.atomi) },
                        giornatePerLaPresa: dati.giornatePerLaPresa)
    }

    /// LO SCENARIO DEL CONTRATTACCO (progetto d'insieme §4.4.2, §5.2; incarico 38): il fronte che l'avversario
    /// apre contro un territorio che il giocatore ha preso. Sulla mappa, alla prima giornata, sta soltanto
    /// l'esercito che attacca — la riserva del regno avversario, riunita in una formazione sola al proprio
    /// quartier generale —; il giocatore non vi tiene un presidio, e vi manda le formazioni dalla patria con
    /// la chiamata. Chi fosse già su quel fronte per il regno (lo slot perduto e ricomposto) vi sta dalla
    /// prima giornata. Lo comanda l'ufficiale della riserva, e le regole dicono chi attacca.
    public static func scenarioDelContrattacco(delFronte base: ScenarioCampagna, fronte: IdentificatoreDati,
                                               regno stato: StatoRegno, calendario: CalendarioDiCampagna,
                                               valoriRegno: ValoriRegno, valori: ValoriCampagna) throws -> ScenarioCampagna {
        guard case .sciami(let tutte, _) = stato.forze else { throw Errore.forzeDiAltraModalita }
        guard let definizione = valori.mappe[base.mappa] else { throw Errore.mappaIgnota(base.mappa) }
        guard let formato = valori.formatiMappa[definizione.formato] else { throw Errore.formatoIgnoto(definizione.formato) }
        let mappa = MappaCampagna(definizione: definizione, formato: formato)
        let attaccano = stato.regnoAvversario?.riservaPartita(per: fronte).formazioni.filter { $0.categoria.eArmata } ?? []
        guard let prima = attaccano.first else { throw Errore.fronteSenzaAvversarioArmato }
        // L'ESERCITO CHE CONTRATTACCA VIENE DALLA PATRIA, e paga le giornate di viaggio come ogni riserva che
        // accorre (progetto d'insieme §5.2): entra nel territorio dopo quelle giornate, al suo quartier
        // generale. Chi il giocatore chiama alla prima giornata arriva insieme a lui. La prima stesura lo
        // metteva sul fronte dalla prima giornata: prendeva il quartier generale vuoto prima che un difensore
        // potesse arrivare (misura dell'incarico 38: 8 717 territori perduti su 10 531 contrattacchi, 7 874
        // per presa).
        //
        // LA GUARDIA DEL CAMPO: se l'esercito ha più di una formazione, la minore arriva per conto suo e tiene
        // il quartier generale, e le altre arrivano riunite e attaccano (`StrategaDiFronte`). Riunito in una
        // formazione sola lasciava vuoto il proprio quartier generale, e bastava aggirarlo per prenderglielo
        // senza combattere (misura dell'incarico 38).
        let giorno = calendario.giornoIniziale
            + (valoriRegno.giornateDiViaggio(con: stato.regnoAvversario?.regno.acquisizioni) ?? 0)
        var corpo = attaccano
        var arriviAvversari: [ScenarioCampagna.ArrivoProgrammato] = []
        // I nomi della lista chiusa che restano all'avversario su questo fronte: la guardia ne vuole uno suo.
        let nomiLiberi = valori.nomiGruppi.filter { nome in !tutte.contains { $0.nome == nome } }.count
        if attaccano.count >= 2, nomiLiberi >= 2,
           let guardia = attaccano.enumerated().min(by: { ($0.element.atomiTotali, -$0.offset) < ($1.element.atomiTotali, -$1.offset) }) {
            corpo.remove(at: guardia.offset)
            arriviAvversari.append(.init(giorno: giorno, nome: guardia.element.nome,
                                         composizione: guardia.element.composizione.map(ScenarioCampagna.RepartoIniziale.init),
                                         riserva: true))
        } else if fronte == FronteDellaPatria.identificatore, nomiLiberi >= 2, let sola = attaccano.first,
                  let (resta, guardia) = laGuardia(di: sola), let nome = nomiInterni(liberiDa: stato).first {
            // SULLA PATRIA marcia anche un esercito riunito in una formazione sola (incarico 43; RDA-261): la riserva che torna
            // battuta è una, e senza questa regola chi non attacca mai si vedeva in casa una volta ogni quattro o cinque anni.
            // Lascia a guardia del campo il suo reparto minore.
            corpo = [FormazioneDelRegno(nome: sola.nome, categoria: sola.categoria, composizione: resta)]
            arriviAvversari.append(.init(giorno: giorno, nome: nome,
                                         composizione: [ScenarioCampagna.RepartoIniziale(guardia)], riserva: true))
        }
        // Il corpo per primo: è chi arriva sul quartier generale, e la guardia gli sta accanto finché non parte.
        arriviAvversari.insert(.init(giorno: giorno, nome: corpo.first?.nome ?? prima.nome,
                                     composizione: corpo.flatMap(\.composizione).map(ScenarioCampagna.RepartoIniziale.init),
                                     riserva: true), at: 0)
        // Chi del giocatore è già su questo fronte: nelle caselle della propria metà, come a ogni apertura.
        // Con loro le reclute pronte in primavera che vi sono state chiamate (incarico 39).
        let presenti = tutte.filter { $0.fronte == fronte && ($0.arrivo == nil || $0.arrivo == .primavera) }
        let caselle = mappa.caselleDallaPatria(di: .giocatore).filter { mappa.nellaMeta(di: .giocatore, $0) }
        let posti = caselleDApertura(presenti, caselle: caselle)
        var gruppi: [ScenarioCampagna.GruppoIniziale] = []
        for (indice, formazione) in presenti.enumerated() {
            guard let casella = posti[indice] else { continue }
            let (categoria, competenza, carico, soglia) = dichiarata(formazione.categoria)
            gruppi.append(.init(riga: casella.riga, colonna: casella.colonna,
                                composizione: formazione.composizione.map(ScenarioCampagna.RepartoIniziale.init),
                                categoria: categoria, competenza: competenza, carico: carico,
                                sogliaProtezione: soglia, nome: formazione.nome))
        }
        // I nomi: quelli di ogni formazione del regno che non è su questo fronte restano suoi — vi potrà
        // essere chiamata —, e con essi quelli che il regno lascia all'avversario e che questo non usa.
        let delRegno = Set(tutte.map(\.nome))
        var riservati = tutte.filter { !presenti.contains($0) }.map(\.nome)
        if let lasciati = valoriRegno.nomiPerLAvversario {
            let liberi = valori.nomiGruppi.filter { !delRegno.contains($0) }
            let servono = arriviAvversari.count
            let quanti = max(0, min(lasciati - servono, liberi.count - servono))
            riservati += Array(liberi.dropLast(servono).suffix(quanti))
        }
        return ScenarioCampagna(mappa: base.mappa, gruppiGiocatore: gruppi, gruppiAvversario: [],
                                forzeNemiche: base.forzeNemiche,
                                struttureDiRifornimento: base.struttureDiRifornimento,
                                calendario: calendario, nomiRiservati: riservati, arrivi: [],
                                regole: RegoleDiCampagna(giornatePerLaPresa: valori.presa.giornateDiOccupazione,
                                                         edizione: RegoleDiCampagna.edizioneCorrente,
                                                         ufficiale: valoriRegno.avversari(del: stato.regnoAvversario?.identificatore).ufficialeDellaRiserva,
                                                         attaccante: .avversario,
                                                         scorte: MotoreRegno.giorniDiViveriInPiu(stato, valori: valoriRegno),
                                                         viveriAvversari: valoriRegno.viveriInPiu(
                                                            con: stato.regnoAvversario?.regno.acquisizioni),
                                                         inPatria: fronte == FronteDellaPatria.identificatore ? true : nil),
                                fortezze: fortezza(su: fronte, base: base, regno: stato, valori: valori).map { [$0] } ?? [],
                                arriviAvversari: arriviAvversari)
    }

    /// Una formazione sola che si divide: ciò che attacca, e il reparto minore che resta a guardia. Nulla se ne ha uno solo.
    static func laGuardia(di formazione: FormazioneDelRegno) -> (resta: [Reparto], guardia: Reparto)? {
        guard formazione.composizione.count >= 2,
              let minore = formazione.composizione.enumerated().min(by: { ($0.element.atomi, -$0.offset) < ($1.element.atomi, -$1.offset) })
        else { return nil }
        var resta = formazione.composizione
        resta.remove(at: minore.offset)
        return (resta, minore.element)
    }

    /// I nomi interni che il regno avversario non usa.
    private static func nomiInterni(liberiDa stato: StatoRegno) -> [IdentificatoreDati] {
        let usati = Set(stato.regnoAvversario?.regno.forze.nomiDelleUnita ?? [])
        return ForzeDelRegno.nomiInterni(usati.count + 1).filter { !usati.contains($0) }
    }

    /// La categoria di una formazione nella forma dichiarativa degli scenari.
    static func dichiarata(_ categoria: CategoriaFormazione) -> (String, Int?, Int?, Int?) {
        switch categoria {
        case .armato: return ("armato", nil, nil, nil)
        case .ricognizione(let competenza): return ("ricognizione", competenza, nil, nil)
        case .nonArmata(let carico, let sogliaProtezione): return ("non_armata", nil, carico, sogliaProtezione)
        }
    }

    /// LA CHIAMATA DALLA PATRIA di una formazione del giocatore (progetto d'insieme §5.2; incarico 38): il dato
    /// che il fronte riceve e iscrive nel proprio giornale. Arriva dopo le giornate di viaggio, contate dalla
    /// giornata del fronte in cui è chiamata. Nulla se la formazione non esiste o i valori non dichiarano il
    /// viaggio.
    public static func chiamata(di unita: IdentificatoreDati, forze: ForzeDelRegno, giornoDelFronte: Int,
                                valoriRegno: ValoriRegno, acquisite: [IdentificatoreDati]? = nil,
                                sul fronte: IdentificatoreDati) -> ChiamataDallaPatria? {
        guard let formazione = forze.formazione(unita),
              let viaggio = valoriRegno.giornateDiChiSiChiama(su: fronte, con: acquisite) else { return nil }
        return ChiamataDallaPatria(parte: .giocatore, giorno: giornoDelFronte + viaggio, nome: formazione.nome,
                                   composizione: formazione.composizione, categoria: formazione.categoria)
    }

    /// LA CHIAMATA DELLA RISERVA AVVERSARIA su un fronte già aperto (progetto d'insieme §5.2; incarico 38): la
    /// riserva che il governo vi ha mandato, riunita in una formazione sola, che arriva dopo le giornate di
    /// viaggio. Nulla se su quel fronte non c'è la riserva, o se non ha nulla in armi.
    public static func chiamataDellaRiserva(sul fronte: IdentificatoreDati, regno stato: StatoRegno,
                                            giornoDelFronte: Int, valoriRegno: ValoriRegno) -> ChiamataDallaPatria? {
        guard let viaggio = valoriRegno.giornateDiViaggio(con: stato.regnoAvversario?.regno.acquisizioni),
              let armate = stato.regnoAvversario?.riservaPartita(per: fronte).formazioni.filter({ $0.categoria.eArmata }),
              !armate.isEmpty else { return nil }
        return ChiamataDallaPatria(parte: .avversario, giorno: giornoDelFronte + viaggio, nome: nil,
                                   composizione: armate.flatMap(\.composizione), categoria: .armato, riserva: true)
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
        let attesi = stato.arriviInAttesa ?? []
        var inViaggio: [IdentificatoreDati: Int] = [:]
        for arrivo in attesi where arrivo.diChi == .giocatore && arrivo.chiamato == true { inViaggio[arrivo.nome] = arrivo.giorno }
        // L'esercito avversario in marcia si dichiara soltanto finché l'avversario non ha nessuno sul fronte:
        // è la regola del contrattacco, che il giocatore conosce, e non un'osservazione.
        let avversarioAssente = !stato.gruppi.values.contains { $0.parte == .avversario }
        let arrivoAvversario = avversarioAssente
            ? attesi.filter { $0.diChi == .avversario && $0.categoria.eArmata }.map(\.giorno).min() : nil
        return SituazioneDelFronte(sulFronte: sulFronte,
                                   inArrivo: Set(attesi.filter { $0.diChi == .giocatore }.map(\.nome)),
                                   inViaggio: inViaggio, data: stato.data,
                                   daMuovere: stato.gruppiInAttesa(di: .giocatore).count,
                                   limite: stato.limiteDelGiorno, bloccato: stato.eBloccato,
                                   arrivoAvversario: arrivoAvversario)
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
                             assetti: Assetti? = nil, perRifareUnGruppo: Int? = nil) -> EsitoCampagna? {
        guard let conclusione = stato.conclusione, let calendario = stato.calendario else { return nil }
        let rientrati = stato.rientratiInPatria ?? []
        let (tornati, rientri) = ForzeDelRegno.coiRientrati(
            stato.gruppiOrdinati
                .filter { $0.parte == .giocatore && $0.dellaFortezza == nil }
                .map { FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione) },
            rientrati: rientrati.filter { $0.parte == .giocatore }, assetti: assetti, perRifareUnGruppo: perRifareUnGruppo)
        var superstiti = tornati
        for arrivo in stato.arriviInAttesa ?? [] where arrivo.diChi == .giocatore {
            // Chi era stato chiamato dalla patria e non è arrivato in tempo torna com'era (incarico 38); la
            // recluta che non era ancora maturata resta in arrivo, nella sua stagione.
            superstiti.append(FormazioneDelRegno(nome: arrivo.nome, categoria: arrivo.categoria,
                                                 composizione: arrivo.composizione,
                                                 arrivo: arrivo.chiamato == true ? nil : calendario.stagione(del: arrivo.giorno)))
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
        // Nelle campagne della seconda edizione (incarico 37) i gruppi venuti dalla RISERVA tornano alla
        // riserva, a parte: li si riconosce dal nome che la campagna ha annotato. Con loro, e con gli altri,
        // tornano gli arrivi avversari che la campagna non ha fatto in tempo a ricevere.
        let dellaRiserva = Set(stato.riservaAvversaria ?? [])
        var avversari = ForzeDelRegno.coiRientrati(
            stato.gruppiOrdinati
                .filter { $0.parte == .avversario && $0.dellaFortezza == nil && !dellaRiserva.contains($0.nome) }
                .map { FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione) },
            rientrati: rientrati.filter { $0.parte == .avversario && !dellaRiserva.contains($0.nome) },
            assetti: assetti, perRifareUnGruppo: perRifareUnGruppo).formazioni
        var riserva: [FormazioneDelRegno] = stato.gruppiOrdinati
            .filter { $0.parte == .avversario && dellaRiserva.contains($0.nome) }
            .map { FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione, inPatria: true) }
        // Gli uomini di un gruppo della riserva che non formava più uno sciame tornano anch'essi alla riserva.
        for rientro in rientrati where rientro.parte == .avversario && dellaRiserva.contains(rientro.nome) {
            riserva.append(FormazioneDelRegno(nome: rientro.nome, categoria: rientro.categoria,
                                              composizione: rientro.composizione.map { $0.con(ripartizione: nil) },
                                              inPatria: true))
        }
        for arrivo in stato.arriviInAttesa ?? [] where arrivo.diChi == .avversario {
            let formazione = FormazioneDelRegno(nome: arrivo.nome, categoria: arrivo.categoria,
                                                composizione: arrivo.composizione,
                                                inPatria: dellaRiserva.contains(arrivo.nome))
            if dellaRiserva.contains(arrivo.nome) { riserva.append(formazione) } else { avversari.append(formazione) }
        }
        return EsitoCampagna(fronte: fronte, anno: calendario.anno, modo: conclusione.modo,
                             vincitore: conclusione.vincitore, giornate: conclusione.giorno,
                             battaglieVinte: vinte, battagliePerse: perse,
                             superstiti: .sciami(formazioni: superstiti, prossimoNome: 0),
                             superstitiAvversari: .sciami(formazioni: avversari, prossimoNome: 0),
                             conoscenza: conoscenza(da: stato, conclusione: conclusione),
                             rientratiInPatria: rientri.isEmpty ? nil : rientri,
                             riservaAvversaria: stato.secondaEdizione ? .sciami(formazioni: riserva, prossimoNome: 0) : nil)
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
    ///
    /// LA RISERVA INIZIALE (progetto d'insieme §5.2; incarico 37) segue i presidi nell'elenco: non presidia
    /// alcun fronte, ed è tenuta in patria.
    public static func avversarioIniziale(dichiarato presidi: [PresidioIniziale], riserva: [FormazioneIniziale] = [],
                                          nomi: [IdentificatoreDati]) throws
        -> (forze: ForzeDelRegno, presidi: [IdentificatoreDati: IdentificatoreDati]) {
        var forze = try ForzeDelRegno.iniziali(presidi.map(\.formazione) + riserva, nomi: nomi)
        var fronteDi: [IdentificatoreDati: IdentificatoreDati] = [:]
        for (indice, presidio) in presidi.enumerated() { fronteDi[nomi[indice]] = presidio.fronte }
        for indice in riserva.indices { forze = forze.destinando(nomi[presidi.count + indice], alFronte: false) }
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
