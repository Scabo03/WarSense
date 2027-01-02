import Foundation
import Dati
import Motore

/// CIÒ CHE UNA MODALITÀ DI BATTAGLIA METTE NEL MOTORE DELLE CORSE (incarico 36). Il regno è lo stesso nelle
/// due modalità (01 §1.2), e il motore delle corse lo gioca una volta sola: calendario, fronti, notizie,
/// bilancio, voci dell'inverno. Ciò che dipende dalla modalità — che cosa sono le forze, chi parte e chi
/// resta, come si gioca la campagna dell'anno — sta dietro questo protocollo. Oggi lo realizza la sola
/// modalità a sciami; la modalità a campioni entrerà realizzandolo, senza toccare il motore né il formato
/// dei dati grezzi.
protocol ModalitaDelleCorse: Sendable {
    var identificatore: String { get }
    /// La misura delle forze in armi di un regno: tutte quelle che ha, dovunque siano.
    func misura(_ forze: ForzeDelRegno) -> MisuraDelleForze
    /// La misura di ciò che parte adesso per il fronte.
    func misuraDiChiParte(_ forze: ForzeDelRegno) -> MisuraDelleForze
    /// La misura di ciò che il mantenimento ha sciolto.
    func misura(sciolti: [ElementoDelleForze]) -> Int
    /// Chi resta in patria e chi parte, secondo il profilo: le sole unità la cui destinazione va cambiata.
    func destinazioni(profilo: Profilo, forze: ForzeDelRegno) -> [(unita: IdentificatoreDati, alFronte: Bool)]
    /// Le unità in armi che sono in patria e si possono mandare su un fronte, dalla più numerosa.
    func armateInPatria(_ forze: ForzeDelRegno) -> [IdentificatoreDati]
    /// Vero se ad aprire un fronte adesso sarebbero le sole reclute dell'ultimo inverno (incarico 39).
    func partonoLeSoleReclute(_ forze: ForzeDelRegno) -> Bool
    /// APRE UN FRONTE (incarico 38): la campagna su quel territorio, pronta a essere giocata un passo alla
    /// volta. `stato` è il regno PRIMA che il comando d'apertura vi entri, com'è per chi apre il fronte nel
    /// gioco — o DOPO, per il fronte che l'avversario ha aperto con la primavera.
    func apri(fronte: FronteDelRegno, stato: StatoRegno, profilo: Profilo, sorte: Sorte, varianti: [Variante],
              conTraccia: Bool, giorno: Int) throws -> (fronte: any FronteDelleCorse, violazioni: Set<String>)
    /// Manda su un fronte aperto un'unità che è in patria. `stato` è il regno prima della chiamata.
    func chiama(_ unita: IdentificatoreDati, stato: StatoRegno, sul fronte: any FronteDelleCorse) -> Bool
    /// Fa accorrere su un fronte aperto la riserva che il governo avversario vi ha appena mandato.
    func chiamaLaRiserva(sul territorio: IdentificatoreDati, stato: StatoRegno, fronte: any FronteDelleCorse) -> Bool
    /// I controlli che si possono fare soltanto dopo che l'esito è tornato in patria.
    func controlliDopoIlRientro(_ giocata: CampagnaGiocata, esito: EsitoCampagna, dopo: StatoRegno) -> [String]
}

/// UN FRONTE IN CORSO nel motore delle corse (incarico 38): la campagna su un territorio, che si gioca un
/// passo alla volta perché più fronti aperti si portino avanti a turno.
protocol FronteDelleCorse: AnyObject {
    /// La giornata in corso.
    var giorno: Int { get }
    /// Le battaglie che il giocatore vi ha perduto finora.
    var battagliePerse: Int { get }
    func passo() -> CampagnaASciami.Partita.Passo
    func imponi(limite: Int?)
    /// La campagna com'è andata: si chiede quando è finita.
    func giocata(fronte: IdentificatoreDati) -> CampagnaGiocata
}

/// La campagna dell'anno com'è uscita dalla modalità.
struct CampagnaGiocata: Sendable {
    /// L'esito per il regno; nullo se la campagna non si è conclusa.
    var esito: EsitoCampagna?
    var campagna: CampagnaDellaCorsa
    var violazioni: Set<String>
    /// Lo stato in cui la campagna è finita, per i controlli dopo il rientro: lo legge la sola modalità.
    var riservato: (any Sendable)?
    /// La traccia della campagna, quando è stata chiesta.
    var traccia: [String] = []
}

/// Un fronte della modalità a sciami: la partita di campagna, e ciò che serve a darne l'esito al regno.
final class FronteASciami: FronteDelleCorse {
    var partita: CampagnaASciami.Partita
    let assetti: Assetti?
    let perRifareUnGruppo: Int?
    let territorio: IdentificatoreDati
    var violazioni: Set<String>

    init(partita: CampagnaASciami.Partita, assetti: Assetti?, perRifareUnGruppo: Int?, territorio: IdentificatoreDati,
         violazioni: Set<String>) {
        self.territorio = territorio
        self.perRifareUnGruppo = perRifareUnGruppo
        self.partita = partita; self.assetti = assetti; self.violazioni = violazioni
    }

    var giorno: Int { partita.giorno }
    var battagliePerse: Int {
        partita.stato.registro.reduce(0) { conto, voce in
            if case .battagliaConclusa(_, let giocatoreSconfitto) = voce.fatto, giocatoreSconfitto { return conto + 1 }
            return conto
        }
    }
    func passo() -> CampagnaASciami.Partita.Passo { partita.passo() }
    func imponi(limite: Int?) { partita.imponi(limite: limite) }

    func giocata(fronte: IdentificatoreDati) -> CampagnaGiocata {
        let giocata = partita.giocata()
        let esito = giocata.campagna.motivoFerma == nil
            ? PonteRegnoCampagna.esito(da: giocata.stato, fronte: fronte, assetti: assetti, perRifareUnGruppo: perRifareUnGruppo) : nil
        return CampagnaGiocata(esito: esito, campagna: giocata.campagna, violazioni: violazioni.union(giocata.violazioni),
                               riservato: giocata.stato, traccia: giocata.traccia)
    }
}

/// LA MODALITÀ A SCIAMI nel motore delle corse.
struct ModalitaASciami: ModalitaDelleCorse {
    let valoriRegno: ValoriRegno
    let valoriCampagna: ValoriCampagna
    let campagnaASciami: CampagnaASciami
    let sonda = SondaInvariantiRegno()

    var identificatore: String { Self.nome }
    static let nome = "sciami"

    func misura(_ forze: ForzeDelRegno) -> MisuraDelleForze {
        let armate = forze.formazioni.filter { $0.categoria.eArmata }
        return MisuraDelleForze(misura: armate.reduce(0) { $0 + $1.atomiTotali }, unita: armate.count)
    }

    /// Le forze in armi che stanno sul fronte dalla sua prima giornata: chi c'era già, o — se non c'è nessuno —
    /// le reclute pronte in primavera, che dall'incarico 39 lo aprono (`ForzeDelRegno.chiApre`).
    func misuraDiChiParte(_ forze: ForzeDelRegno) -> MisuraDelleForze {
        let armate = forze.chiApre(alGiorno: 1, giornatePerStagione: valoriRegno.giornatePerStagione)
        return MisuraDelleForze(misura: armate.reduce(0) { $0 + $1.atomiTotali }, unita: armate.count)
    }

    func partonoLeSoleReclute(_ forze: ForzeDelRegno) -> Bool {
        let aprono = forze.chiApre(alGiorno: 1, giornatePerStagione: valoriRegno.giornatePerStagione)
        return !aprono.isEmpty && aprono.allSatisfy { $0.arrivo != nil }
    }

    func misura(sciolti: [ElementoDelleForze]) -> Int { sciolti.reduce(0) { $0 + $1.reparto.atomi } }

    /// Vero se la formazione ha di che formare almeno uno sciame: chi non lo ha non va mandato al fronte.
    private func formaUnoSciame(_ formazione: FormazioneDelRegno) -> Bool {
        guard let assetti = valoriRegno.assetti else { return true }
        return formazione.composizione.contains { reparto in
            assetti.tagliaMinima(di: reparto.archetipo).map { reparto.atomi >= $0 } ?? true
        }
    }

    func destinazioni(profilo: Profilo, forze: ForzeDelRegno) -> [(unita: IdentificatoreDati, alFronte: Bool)] {
        // Chi è su un fronte non si destina: è già partito (incarico 38).
        let presenti = forze.formazioni.filter { $0.arrivo == nil && $0.fronte == nil }
        var inPatria = Set<IdentificatoreDati>()
        // Chi non forma più uno sciame resta a casa, qualunque sia il profilo: sul fronte non combatterebbe.
        for formazione in presenti where formazione.categoria.eArmata && !formaUnoSciame(formazione) {
            inPatria.insert(formazione.nome)
        }
        switch profilo.regno.inPatria {
        case .nessuno: break
        case .nonArmata:
            for formazione in presenti where formazione.categoria.eNonArmata { inPatria.insert(formazione.nome) }
        case .riserva:
            let armate = presenti.filter { $0.categoria.eArmata && !inPatria.contains($0.nome) }
            if armate.count >= 3, let piccola = armate.min(by: { $0.atomiTotali < $1.atomiTotali }) {
                inPatria.insert(piccola.nome)
            }
        }
        return presenti.compactMap { formazione in
            let resta = inPatria.contains(formazione.nome)
            return resta == formazione.inPatria ? nil : (formazione.nome, !resta)
        }
    }

    func armateInPatria(_ forze: ForzeDelRegno) -> [IdentificatoreDati] {
        // Chi si può chiamare: chi c'era già e, dall'incarico 39, le reclute pronte in primavera.
        forze.formazioni.enumerated()
            .filter { $0.element.categoria.eArmata && forze.siPuoChiamare($0.element.nome)
                      && formaUnoSciame($0.element) }
            .sorted { ($0.element.atomiTotali, $1.offset) > ($1.element.atomiTotali, $0.offset) }
            .map(\.element.nome)
    }

    func apri(fronte: FronteDelRegno, stato: StatoRegno, profilo: Profilo, sorte: Sorte, varianti: [Variante],
              conTraccia: Bool, giorno: Int) throws -> (fronte: any FronteDelleCorse, violazioni: Set<String>) {
        let avversarie = stato.regnoAvversario?.forze(sul: fronte.identificatore)
        let contrattacco = stato.fronteAperto(su: fronte.identificatore)?.attaccante == .avversario
        var scenario: ScenarioCampagna
        if varianti.contains(.regoleDiPrima), !contrattacco {
            scenario = try PonteRegnoCampagna.scenario(
                delFronte: MotoreRegno.base(del: fronte), forze: stato.forze, avversarie: avversarie,
                calendario: CalendarioDiCampagna(anno: stato.anno, giornatePerStagione: valoriRegno.giornatePerStagione,
                                                 primaGiornata: giorno),
                valori: valoriCampagna, territorio: fronte.identificatore)
        } else {
            scenario = try PonteRegnoCampagna.scenario(delFronte: MotoreRegno.base(del: fronte),
                                                       fronte: fronte.identificatore, regno: stato,
                                                       valoriRegno: valoriRegno, valori: valoriCampagna, giorno: giorno)
        }
        // Il tempo del fronte (incarico 41): dal seme della corsa, dall'anno e dal territorio, sicché due rami di un
        // bivio con lo stesso seme giocano sotto lo stesso cielo.
        scenario = scenario.conIlMeteo(seme: MeteoDiCampagna.seme(dellaPartita: sorte.seme, anno: stato.anno,
                                                                    territorio: fronte.identificatore))
        var violazioni = Set<String>()
        if let avversarie, !contrattacco {
            violazioni.formUnion(sonda.controllaLeForzeAvversarie(scenario: scenario, avversarie: avversarie)
                .map(SondaInvariantiRegno.codice(di:)))
        }
        violazioni.formUnion(sonda.controllaLApertura(scenario: scenario, valori: valoriCampagna)
            .map(SondaInvariantiRegno.codice(di:)))
        for variante in varianti {
            switch variante {
            case .aperturaInOrdineDElenco: scenario = CampagnaASciami.aperturaInOrdineDElenco(scenario)
            case .regoleDellaBuild39: scenario = CampagnaASciami.conEdizione(3, scenario)
            case .regoleDiPrima, .recluteCheNonAprono: break
            }
        }
        // CHI DIFENDE un territorio che l'avversario attacca tiene sul quartier generale le guardie che il
        // profilo dichiara per la difesa, se ne dichiara.
        var profilo = profilo
        if contrattacco, let guardie = profilo.campagna.guardieInDifesa { profilo.campagna.guardie = guardie }
        if contrattacco, let condotta = profilo.campagna.condottaInDifesa { profilo.campagna.condotta = condotta }
        if fronte.identificatore == FronteDellaPatria.identificatore, let condotta = profilo.campagna.condottaInPatria { profilo.campagna.condotta = condotta }
        // Le giornate che restano all'anno, più una: il tetto oltre il quale la campagna si dichiara ferma.
        let partita = try CampagnaASciami.Partita(campagnaASciami, scenario: scenario, profilo: profilo, sorte: sorte,
                                                  anno: stato.anno,
                                                  limiteGiornate: valoriRegno.giornateOperative + 2 - giorno,
                                                  conTraccia: conTraccia)
        return (FronteASciami(partita: partita, assetti: valoriRegno.assetti,
                              perRifareUnGruppo: valoriRegno.uominiPerRifareUnGruppo, territorio: fronte.identificatore,
                              violazioni: violazioni), violazioni)
    }

    func chiama(_ unita: IdentificatoreDati, stato: StatoRegno, sul fronte: any FronteDelleCorse) -> Bool {
        guard let sciami = fronte as? FronteASciami,
              let chiamata = PonteRegnoCampagna.chiamata(di: unita, forze: stato.forze, giornoDelFronte: sciami.giorno,
                                                         valoriRegno: valoriRegno, acquisite: stato.acquisizioni, sul: sciami.territorio) else { return false }
        return sciami.partita.accogli(chiamata)
    }

    func chiamaLaRiserva(sul territorio: IdentificatoreDati, stato: StatoRegno, fronte: any FronteDelleCorse) -> Bool {
        guard let sciami = fronte as? FronteASciami,
              let chiamata = PonteRegnoCampagna.chiamataDellaRiserva(sul: territorio, regno: stato,
                                                                     giornoDelFronte: sciami.giorno,
                                                                     valoriRegno: valoriRegno) else { return false }
        return sciami.partita.accogli(chiamata)
    }

    func controlliDopoIlRientro(_ giocata: CampagnaGiocata, esito: EsitoCampagna, dopo: StatoRegno) -> [String] {
        guard let campagna = giocata.riservato as? StatoCampagna else { return [] }
        return sonda.controllaGliUominiRientrati(esito: esito, dopo: dopo, campagna: campagna)
            .map(SondaInvariantiRegno.codice(di:))
    }
}

/// IL MOTORE DELLE CORSE (incarico 36): partite intere del regno, anni e anni, giocate da un profilo col
/// suo seme, senza interfaccia. Ogni anno: la primavera — chi parte, quale fronte —, la campagna fino alla
/// sua conclusione, l'inverno con le sue quattro schermate, le notizie e il governo avversario, e di nuovo
/// la primavera. Non contiene regole: ogni esito viene dai Motori, per i comandi che il gioco dà a chi
/// gioca. A ogni passo interroga le sonde degli invarianti, e un anno con una violazione lo dichiara.
///
/// Riproducibile: stesso profilo, stesso seme, stesse forzature, stesso codice, stesse righe.
struct MotoreDelleCorse: Sendable {
    let motoreRegno: MotoreRegno
    let modalita: any ModalitaDelleCorse
    let sonda = SondaInvariantiRegno()

    var valori: ValoriRegno { motoreRegno.valori }

    /// Il fronte che il profilo sceglie, e come lo ha scelto.
    struct SceltaDelFronte {
        var fronte: FronteDelRegno?
        var come: String
    }

    static let forzato = "forzato"
    /// I momenti dell'anno in cui chi lo chiede vede lo stato del regno (`PartitaAvanti`).
    enum MomentoOsservato { case primavera, primaDellInverno }

    static let senzaNotizie = "senza_notizie"
    static let tipoAnno = "anno"

    /// La scelta del fronte in primavera. Fra i fronti su cui la campagna si può aprire; se quello che il
    /// criterio indica non si può aprire, il primo che lo segue nell'ordine dei fronti.
    ///
    /// `esclusi` (incarico 38) sono i territori che il profilo non vuole adesso: quello su cui ha già deciso di
    /// aprire il primo fronte, quando ne sceglie un secondo.
    func scegliIlFronte(stato: StatoRegno, profilo: Profilo, sorte: Sorte, forzato: String?,
                        esclusi: Set<IdentificatoreDati> = []) -> SceltaDelFronte {
        let fronti = motoreRegno.mondo(stato)
        func apribile(_ fronte: FronteDelRegno) -> Bool {
            !esclusi.contains(fronte.identificatore)
                && motoreRegno.valida(.apriCampagna(fronte: fronte.identificatore), stato: stato).eValido
        }
        /// Il primo fronte apribile a partire da quella posizione, in giro.
        func da(_ posizione: Int) -> FronteDelRegno? {
            (0..<fronti.count).map { fronti[(posizione + $0) % fronti.count] }.first(where: apribile)
        }
        guard !fronti.isEmpty else { return SceltaDelFronte(fronte: nil, come: profilo.regno.fronte.rawValue) }
        if let forzato, let posizione = fronti.firstIndex(where: { $0.identificatore == forzato }) {
            return SceltaDelFronte(fronte: da(posizione), come: Self.forzato)
        }
        let rotazione = (stato.anno - 1 + Int(sorte.seme % UInt64(fronti.count))) % fronti.count
        var criterio = profilo.regno.fronte
        var come = criterio.rawValue
        if criterio == .piuDebole || criterio == .piuForte {
            // Chi sceglie sulle notizie le deve avere, e le deve avere ascoltate.
            if stato.notizie.isEmpty { criterio = .rotazione }
            else if sorte.accade(profilo.errori.notizieNonAscoltate, .notizieNonAscoltate, stato.anno) {
                criterio = .rotazione; come = Self.senzaNotizie
            }
        }
        switch criterio {
        case .rotazione:
            return SceltaDelFronte(fronte: da(rotazione), come: come)
        case .sempreLoStesso:
            return SceltaDelFronte(fronte: da(Int(sorte.seme % UInt64(fronti.count))), come: come)
        case .aCaso:
            return SceltaDelFronte(fronte: da(sorte.indice(fronti.count, .fronte, stato.anno)), come: come)
        case .piuDebole, .piuForte:
            var scelto: (posizione: Int, centro: Int)?
            for (posizione, fronte) in fronti.enumerated() where apribile(fronte) {
                guard let notizia = stato.notizia(di: fronte.identificatore) else { continue }
                let centro = notizia.misura.minimo + notizia.misura.massimo
                let meglio = scelto.map { criterio == .piuDebole ? centro < $0.centro : centro > $0.centro } ?? true
                if meglio { scelto = (posizione, centro) }
            }
            return SceltaDelFronte(fronte: scelto.map { fronti[$0.posizione] } ?? da(rotazione), come: come)
        }
    }

    /// Le leve che il profilo vuole, fra le voci dell'inverno. Si distinguono per ciò che costano, che è
    /// del regno comune e non della modalità: la cavalleria consuma animali; fra le altre, le pesanti sono
    /// quelle che consumano più metalli e le leggere quelle che ne consumano meno.
    func leveVolute(_ profilo: Profilo) -> [VoceDelRegno] {
        let leve = valori.voci.filter { $0.effetto.specie == .recluta }
        let aCavallo = leve.filter { $0.peso(su: .animali) > .zero }
        let aPiedi = leve.filter { $0.peso(su: .animali) == .zero }
        switch profilo.regno.leve {
        case .tutte: return leve
        case .nessuna: return []
        case .cavalleria: return aCavallo
        case .pesanti:
            guard let massimo = aPiedi.map({ $0.peso(su: .metalli) }).max() else { return [] }
            return aPiedi.filter { $0.peso(su: .metalli) == massimo }
        case .leggere:
            guard let minimo = aPiedi.map({ $0.peso(su: .metalli) }).min() else { return [] }
            return aPiedi.filter { $0.peso(su: .metalli) == minimo }
        }
    }

    /// Una corsa: `anni` anni dallo stato iniziale. Si ferma prima soltanto se una campagna non si conclude.
    func corri(profilo base: Profilo, seme: UInt64, anni: Int, forzature: [Forzatura] = [],
               bivio: String? = nil, ramo: String? = nil, varianti: [Variante] = [], regni: Int = 1) throws -> [AnnoDellaCorsa] {
        try corriConTraccia(profilo: base, seme: seme, anni: anni, forzature: forzature, bivio: bivio, ramo: ramo,
                            varianti: varianti, conTraccia: false, regni: regni).anni
    }

    /// La stessa corsa, con la traccia di ogni campagna se la si chiede: una riga per ordine e per fatto.
    func corriConTraccia(profilo base: Profilo, seme: UInt64, anni: Int, forzature: [Forzatura] = [],
                         bivio: String? = nil, ramo: String? = nil, varianti: [Variante] = [],
                         conTraccia: Bool, regni: Int = 1,
                         osserva: ((MomentoOsservato, StatoRegno) -> Void)? = nil) throws -> (anni: [AnnoDellaCorsa], traccia: [String]) {
        var traccia: [String] = []
        let sorte = Sorte(seme: seme)
        // Il livello di difficoltà è del regno dalla nascita: lo dà il profilo, o una forzatura che vale per
        // tutta la corsa (progetto d'insieme §5.5; incarico 38).
        var allaNascita = base
        for forzatura in forzature where forzatura.punto == .difficolta && forzatura.anno == nil {
            _ = allaNascita.forza(forzatura.punto, forzatura.valore)
        }
        // Un'acquisizione che i valori non hanno non si comprerebbe mai, in silenzio: la corsa si rifiuta (incarico 41).
        let volute = (base.regno.acquisisce ?? []) + forzature.filter { $0.punto == .acquisisce && $0.valore != Profilo.nessunaAcquisizione }
            .flatMap { $0.valore.split(separator: ",").map(String.init) }
        if let ignota = volute.first(where: { valori.acquisizione(IdentificatoreDati($0)) == nil }) {
            throw FileDelBilanciamento.Errore.acquisizioneIgnota(ignota)
        }
        var stato = try motoreRegno.statoIniziale(difficolta: allaNascita.regno.difficolta)
        let giornateOperative = valori.giornateOperative
        var giocati: [AnnoDellaCorsa] = []

        for _ in 0..<anni {
            let anno = stato.anno
            // Il profilo di quest'anno: quello della corsa, con le scelte che il ramo forza.
            var profilo = base
            var fronteForzato: String?
            for forzatura in forzature where forzatura.vale(nell: anno) {
                if forzatura.punto == .fronte, Profilo.SceltaDelFronte(rawValue: forzatura.valore) == nil {
                    fronteForzato = forzatura.valore
                } else {
                    _ = profilo.forza(forzatura.punto, forzatura.valore)
                }
            }
            var violazioni = Set<String>()
            var notizie: [NotiziaDellaCorsa] = []
            var ordiniDelGoverno = 0
            osserva?(.primavera, stato)

            func sorveglia(_ prima: StatoRegno, _ passo: SondaInvariantiRegno.Passo) {
                violazioni.formUnion(sonda.controlla(prima: prima, dopo: stato, passo: passo,
                                                     giornateOperative: giornateOperative, valori: valori)
                    .map(SondaInvariantiRegno.codice(di:)))
            }
            /// Applica un comando del giocatore; se apre una schermata dell'inverno, dopo ordina il governo
            /// avversario (A §5.3). Le notizie che arrivano si annotano, e si controlla che dicano il vero.
            func applica(_ comando: ComandoRegno) -> [EventoRegno] {
                let primaDelComando = stato
                let (nuovo, eventi) = motoreRegno.applica(comando, stato: stato)
                stato = nuovo
                for evento in eventi {
                    guard case .notizieArrivate(let arrivo, let arrivate) = evento else { continue }
                    for notizia in arrivate {
                        notizie.append(NotiziaDellaCorsa(fronte: notizia.fronte, arrivo: arrivo, livello: notizia.livello,
                                                         minimo: notizia.misura.minimo, massimo: notizia.misura.massimo,
                                                         vero: -1))
                    }
                    // Le notizie di primavera dicono il regno avversario com'era alla fine dell'inverno, coi
                    // territori che teneva allora; le altre, com'è adesso.
                    let quando = arrivo == Notizia.arrivoDiPrimavera ? primaDelComando : stato
                    if let avversario = quando.regnoAvversario {
                        violazioni.formUnion(sonda.controllaLeNotizie(arrivate, avversario: avversario,
                                                                      fronti: motoreRegno.territoriAvversari(quando).map(\.identificatore),
                                                                      quotaRiserva: motoreRegno.governo(quando).quotaRiserva)
                            .map(SondaInvariantiRegno.codice(di:)))
                    }
                }
                if motoreRegno.apreUnaSchermata(comando, dopo: stato) {
                    let ordini = motoreRegno.ordiniDelGoverno(stato: stato)
                    for ordine in ordini { motoreRegno.applica(ordine, in: &stato) }
                    ordiniDelGoverno += ordini.count
                    violazioni.formUnion(sonda.controllaLeRiserveAvversarie(stato).map(SondaInvariantiRegno.codice(di:)))
                }
                return eventi
            }

            // 1. LA PRIMAVERA: chi parte e chi resta.
            func destina() {
                for destinazione in modalita.destinazioni(profilo: profilo, forze: stato.forze) {
                    let comando = ComandoRegno.destina(unita: destinazione.unita, alFronte: destinazione.alFronte)
                    guard motoreRegno.valida(comando, stato: stato).eValido else { continue }
                    let prima = stato
                    _ = applica(comando)
                    sorveglia(prima, .destinazione(unita: destinazione.unita, alFronte: destinazione.alFronte))
                }
            }
            destina()
            // LE SCORTE E LE DERRATE (01 §5.6.5.2; incarico 40): chi le compra lo fa prima di aprire i fronti.
            for _ in 0..<(profilo.regno.scorte ?? 0) where motoreRegno.valida(.compraScorte, stato: stato).eValido {
                let prima = stato
                _ = applica(.compraScorte)
                sorveglia(prima, .acquistoDiScorte)
            }
            let scorteComprate = stato.scorteComprate
            let forzeProprie = modalita.misura(stato.forze)
            let forzeAvversarie = stato.regnoAvversario.map { modalita.misura($0.regno.forze) } ?? .nulla
            let territoriInPrimavera = stato.territoriPresi?.count
            var riservaAvversaria: MisuraDelleForze?
            if let avversario = stato.regnoAvversario, motoreRegno.governo(stato).quotaRiserva != nil {
                let chiamabile = avversario.riserva.scelte(Set(avversario.riserva.nomiDiChiSiPuoChiamare)).consistenzaInArmi
                riservaAvversaria = MisuraDelleForze(misura: chiamabile.misura, unita: chiamabile.unita)
            }

            // 2. I FRONTI DELL'ANNO (progetto d'insieme §4.3.1; incarico 38). Ogni fronte aperto è una campagna in
            // corso; si portano avanti a turno, il più arretrato per primo, ciascuno entro il limite che gli
            // altri gli danno. Chi tiene i fronti è questo ciclo, come nel gioco è la patria.
            var aperti: [IdentificatoreDati: any FronteDelleCorse] = [:]
            var righeDeiFronti: [IdentificatoreDati: FronteDellaCorsa] = [:]
            var ordineDeiFronti: [IdentificatoreDati] = []
            var sconfitteViste: [IdentificatoreDati: Int] = [:]
            var primoFronte: (fronte: FronteDelRegno, come: String, davveroPiuDebole: Bool?, partite: MisuraDelleForze,
                              sulFronte: MisuraDelleForze)?
            var sceltaDelFronte = profilo.regno.fronte.rawValue
            var ferma = false
            var intervalli: [(da: Int, a: Int)] = []
            /// Che cosa ha fatto il profilo nell'anno delle sole reclute, se è stato uno di quelli.
            var soleReclute: String?

            func misuraArmata(_ nomi: [IdentificatoreDati], _ forze: ForzeDelRegno) -> MisuraDelleForze {
                modalita.misura(forze.scelte(Set(nomi)))
            }

            /// Annota la riga di un fronte che si apre.
            func annotaIlFronte(_ territorio: IdentificatoreDati, attaccante: Parte, giorno: Int, proprie: MisuraDelleForze,
                                avversarie: MisuraDelleForze, riserva: MisuraDelleForze?) {
                ordineDeiFronti.append(territorio)
                righeDeiFronti[territorio] = FronteDellaCorsa(
                    territorio: territorio, attaccante: attaccante.rawValue, apertura: giorno, chiusura: giorno,
                    forzeProprie: proprie, forzeAvversarie: avversarie, riservaAccorsa: riserva, chiamate: 0,
                    senzaDifesa: false, territorioEsito: Self.nonPreso,
                    campagna: CampagnaDellaCorsa(conclusione: CampagnaASciami.ferma, vincitore: nil, giornate: 0,
                                                 battaglie: [], misure: [:], motivoFerma: nil))
            }

            /// La sorte del territorio di un fronte concluso, in parole per i dati grezzi.
            func sorteDelTerritorio(_ territorio: IdentificatoreDati) -> String {
                guard let fronte = stato.frontiDellAnno.last(where: { $0.territorio == territorio }), let esito = fronte.esito
                else { return Self.nonPreso }
                switch (fronte.attaccante, esito.decide(per: fronte.attaccante)) {
                case (.giocatore, true): return Self.preso
                case (.giocatore, false): return Self.nonPreso
                case (.avversario, true): return Self.perduto
                case (.avversario, false): return Self.tenuto
                }
            }

            /// Chiama dalla patria un'unità su un fronte aperto: il fronte la riceve, poi il regno la dichiara partita.
            func chiama(_ unita: IdentificatoreDati, su territorio: IdentificatoreDati) {
                let comando = ComandoRegno.chiama(unita: unita, fronte: territorio)
                guard let fronte = aperti[territorio], motoreRegno.valida(comando, stato: stato).eValido,
                      modalita.chiama(unita, stato: stato, sul: fronte) else { return }
                let chiamata = misuraArmata([unita], stato.forze)
                let prima = stato
                _ = applica(comando)
                sorveglia(prima, .chiamata(unita: unita, fronte: territorio))
                righeDeiFronti[territorio]?.chiamate += 1
                righeDeiFronti[territorio]?.forzeProprie.misura += chiamata.misura
                righeDeiFronti[territorio]?.forzeProprie.unita += chiamata.unita
                if conTraccia { traccia.append([Self.tipoChiamata, String(anno), territorio, unita].joined(separator: "|")) }
            }

            /// Apre un fronte del giocatore su quel territorio, alla giornata più avanzata che il regno ha raggiunto.
            func apriIlFronte(_ fronte: FronteDelRegno, come: String) throws -> Bool {
                let territorio = fronte.identificatore
                let giorno = motoreRegno.giornoDiApertura(stato, giornate: aperti.mapValues(\.giorno))
                let comando = ComandoRegno.apriFronte(territorio: territorio, giorno: giorno)
                guard motoreRegno.valida(comando, stato: stato).eValido else { return false }
                let partite = modalita.misuraDiChiParte(stato.forze)
                var sulFronte = MisuraDelleForze.nulla
                var accorre: MisuraDelleForze?
                if let avversario = stato.regnoAvversario {
                    let sua = avversario.forze(sul: territorio).consistenzaInPrimavera
                    sulFronte = MisuraDelleForze(misura: sua.misura, unita: sua.unita)
                    if motoreRegno.haIlMondo {
                        let riserva = avversario.riservaChePuoAccorrere.consistenzaInArmi
                        if riserva.unita > 0 { accorre = MisuraDelleForze(misura: riserva.misura, unita: riserva.unita) }
                    }
                }
                annotaIlFronte(territorio, attaccante: .giocatore, giorno: giorno, proprie: partite, avversarie: sulFronte,
                               riserva: accorre)
                if motoreRegno.senzaDifesa(territorio, stato: stato) {
                    // Nessuno lo difende: il territorio è preso, e nessuna campagna nasce (progetto d'insieme §4.4.1).
                    let prima = stato
                    _ = applica(comando)
                    sorveglia(prima, .aperturaDelFronte(territorio: territorio, giorno: giorno))
                    righeDeiFronti[territorio]?.senzaDifesa = true
                    righeDeiFronti[territorio]?.territorioEsito = sorteDelTerritorio(territorio)
                    righeDeiFronti[territorio]?.campagna = CampagnaDellaCorsa(
                        conclusione: ConclusioneCampagna.Modo.presa.rawValue, vincitore: Parte.giocatore.rawValue,
                        giornate: giorno, battaglie: [], misure: [:], motivoFerma: nil)
                    intervalli.append((giorno, giorno))
                    if conTraccia { traccia.append([Self.tipoSenzaDifesa, String(anno), territorio].joined(separator: "|")) }
                    return true
                }
                let nato = try modalita.apri(fronte: fronte, stato: stato, profilo: profilo, sorte: sorte, varianti: varianti,
                                             conTraccia: conTraccia, giorno: giorno)
                violazioni.formUnion(nato.violazioni)
                let prima = stato
                _ = applica(comando)
                sorveglia(prima, .aperturaDelFronte(territorio: territorio, giorno: giorno))
                aperti[territorio] = nato.fronte
                if conTraccia {
                    traccia.append([Self.tipoAnno, String(anno), territorio, come, String(giorno)].joined(separator: "|"))
                }
                // Chi chiama subito le formazioni che ha tenuto in patria (progetto d'insieme §5.2).
                if profilo.regno.quandoChiama == .subito {
                    for unita in modalita.armateInPatria(stato.forze) { chiama(unita, su: territorio) }
                }
                return true
            }

            /// Chiude nel regno un fronte che la modalità ha finito di giocare. Falso se la campagna si è fermata.
            func concludi(_ territorio: IdentificatoreDati) -> Bool {
                guard let fronte = aperti.removeValue(forKey: territorio) else { return true }
                let giocata = modalita.giocataDelFronte(fronte, territorio)
                violazioni.formUnion(giocata.violazioni)
                if conTraccia { traccia += giocata.traccia }
                righeDeiFronti[territorio]?.campagna = giocata.campagna
                guard let esito = giocata.esito else { return false }
                righeDeiFronti[territorio]?.chiusura = esito.giornate
                intervalli.append((righeDeiFronti[territorio]?.apertura ?? esito.giornate, esito.giornate))
                let prima = stato
                let eventi = motoreRegno.applicaEsito(esito, in: &stato)
                sorveglia(prima, .rientroDallaCampagna(esito))
                violazioni.formUnion(modalita.controlliDopoIlRientro(giocata, esito: esito, dopo: stato))
                violazioni.formUnion(sonda.controllaIlRitornoAvversario(prima: prima, dopo: stato, esito: esito, valori: valori)
                    .map(SondaInvariantiRegno.codice(di:)))
                righeDeiFronti[territorio]?.territorioEsito = sorteDelTerritorio(territorio)
                // La riserva avversaria, tornata in patria, accorre a un altro fronte aperto (progetto d'insieme §5.2).
                for evento in eventi {
                    guard case .riservaAvversariaChiamata(let altro) = evento, let aperto = aperti[altro] else { continue }
                    if modalita.chiamaLaRiserva(sul: altro, stato: stato, fronte: aperto),
                       let riserva = stato.regnoAvversario?.riservaPartita(per: altro).consistenzaInArmi {
                        righeDeiFronti[altro]?.riservaAccorsa = MisuraDelleForze(misura: riserva.misura, unita: riserva.unita)
                    }
                }
                return true
            }

            // (a) IL CONTRATTACCO che l'avversario ha aperto con la primavera (progetto d'insieme §5.2): il fronte
            // nasce subito, senza gruppi del giocatore, e il profilo decide chi vi manda.
            for contrattacco in stato.frontiAperti where contrattacco.attaccante == .avversario {
                guard let fronte = valori.fronte(contrattacco.territorio) else { continue }
                let nato = try modalita.apri(fronte: fronte, stato: stato, profilo: profilo, sorte: sorte, varianti: varianti,
                                             conTraccia: conTraccia, giorno: contrattacco.giornoDiApertura)
                violazioni.formUnion(nato.violazioni)
                aperti[contrattacco.territorio] = nato.fronte
                let attacca = stato.regnoAvversario?.riservaPartita(per: contrattacco.territorio).consistenzaInArmi
                annotaIlFronte(contrattacco.territorio, attaccante: .avversario, giorno: contrattacco.giornoDiApertura,
                               proprie: .nulla,
                               avversarie: MisuraDelleForze(misura: attacca?.misura ?? 0, unita: attacca?.unita ?? 0),
                               riserva: nil)
                if conTraccia {
                    traccia.append([Self.tipoContrattacco, String(anno), contrattacco.territorio].joined(separator: "|"))
                }
                let armate = modalita.armateInPatria(stato.forze)
                switch profilo.regno.comeDifende {
                case .mai: break
                case .tutto:
                    for unita in armate { chiama(unita, su: contrattacco.territorio) }
                case .quantoBasta:
                    // Ciò che se ne sa: il centro dell'intervallo che le notizie danno della riserva (01 §5.9.1.7.1).
                    guard let saputo = stato.notizie.first(where: { $0.fronte == Notizia.riserva })?.misura else {
                        for unita in armate { chiama(unita, su: contrattacco.territorio) }
                        break
                    }
                    let servono = (saputo.minimo + saputo.massimo) * 5 / 8
                    var mandati = 0
                    for unita in armate.sorted(by: { (stato.forze.misuraInArmi(di: $1), $0) < (stato.forze.misuraInArmi(di: $0), $1) })
                    where mandati < servono {
                        mandati += stato.forze.misuraInArmi(di: unita)
                        chiama(unita, su: contrattacco.territorio)
                    }
                case .riserva:
                    for unita in armate where stato.forze.formazione(unita)?.inPatria == true {
                        chiama(unita, su: contrattacco.territorio)
                    }
                }
            }

            /// L'ANNO DELLE SOLE RECLUTE (incarico 39; RDA-224): chi ha in armi soltanto le reclute dell'ultimo
            /// inverno può aprire il fronte, e il profilo dice se lo fa. Vero se quel fronte lo apre.
            func apreConCioCheHa(_ fronte: FronteDelRegno) -> Bool {
                guard modalita.partonoLeSoleReclute(stato.forze) else { return true }
                // La variante di laboratorio che rimette il difetto: con le sole reclute non si apre nulla.
                if varianti.contains(.recluteCheNonAprono) { return false }
                switch profilo.regno.cheFaConLeReclute {
                case .apre: return true
                case .attende: return false
                case .inForze:
                    guard let notizia = stato.notizia(di: fronte.identificatore) else { return true }
                    return modalita.misuraDiChiParte(stato.forze).misura * 2000
                        >= profilo.regno.forzaCheServeConLeReclute * (notizia.misura.minimo + notizia.misura.massimo)
                }
            }

            // (b) IL FRONTE CHE IL PROFILO APRE, e il secondo se lo apre insieme al primo.
            var scelta = scegliIlFronte(stato: stato, profilo: profilo, sorte: sorte, forzato: fronteForzato)
            sceltaDelFronte = scelta.come
            if let fronte = scelta.fronte, !apreConCioCheHa(fronte) {
                scelta.fronte = nil
                soleReclute = Self.attende
            } else if scelta.fronte != nil, modalita.partonoLeSoleReclute(stato.forze) {
                soleReclute = Self.apre
            }
            if let fronte = scelta.fronte {
                var davveroPiuDebole: Bool?
                var sulFronte = MisuraDelleForze.nulla
                if let avversario = stato.regnoAvversario {
                    let tenuti = motoreRegno.haIlMondo ? motoreRegno.territoriAttaccabili(stato) : valori.fronti
                    let vere = tenuti.map { avversario.forze(sul: $0.identificatore).consistenzaInPrimavera }
                    let sua = avversario.forze(sul: fronte.identificatore).consistenzaInPrimavera
                    sulFronte = MisuraDelleForze(misura: sua.misura, unita: sua.unita)
                    davveroPiuDebole = sua.misura == vere.filter { $0.unita > 0 }.map(\.misura).min()
                }
                // Chi apre due fronti insieme tiene in patria, il tempo di aprire il primo, ciò che manda al secondo:
                // la seconda formazione armata per numero.
                var perIlSecondo: IdentificatoreDati?
                var secondo: FronteDelRegno?
                if profilo.regno.comeApreIlSecondoFronte == .insieme, motoreRegno.haIlMondo {
                    let pronte = modalita.armateInPatria(stato.forze).filter { stato.forze.formazione($0)?.inPatria == false }
                    secondo = scegliIlFronte(stato: stato, profilo: profilo, sorte: sorte, forzato: nil,
                                             esclusi: [fronte.identificatore]).fronte
                    if pronte.count >= 2, secondo != nil { perIlSecondo = pronte[1] }
                }
                if let perIlSecondo { _ = applica(.destina(unita: perIlSecondo, alFronte: false)) }
                let partite = modalita.misuraDiChiParte(stato.forze)
                if try apriIlFronte(fronte, come: scelta.come) {
                    primoFronte = (fronte, scelta.come, davveroPiuDebole, partite, sulFronte)
                }
                if let perIlSecondo, let secondo {
                    _ = applica(.destina(unita: perIlSecondo, alFronte: true))
                    _ = try apriIlFronte(secondo, come: Profilo.SecondoFronte.insieme.rawValue)
                }
            }

            // (c) I FRONTI SI GIOCANO, a turno.
            var passiSenzaAvanzare = 0
            while !aperti.isEmpty, !ferma {
                let giornate = aperti.mapValues(\.giorno)
                let limiti = motoreRegno.limitiDeiFronti(giornate: giornate)
                for (territorio, fronte) in aperti { fronte.imponi(limite: limiti[territorio]) }
                // Lo scarto fra i calendari non si supera mai (01 §5.6.9.1): lo sorveglia chi tiene i fronti.
                if let scarto = valori.mondo?.scartoMassimoFraIFronti, let minima = giornate.values.min(),
                   let massima = giornate.values.max(), massima - minima > scarto {
                    violazioni.insert(Self.scartoSuperato)
                }
                // Il più arretrato per primo; a parità, quello che si è aperto prima.
                let ordine = ordineDeiFronti.filter { aperti[$0] != nil }
                    .sorted { (aperti[$0]!.giorno, ordineDeiFronti.firstIndex(of: $0)!) < (aperti[$1]!.giorno, ordineDeiFronti.firstIndex(of: $1)!) }
                var avanzato = false
                for territorio in ordine {
                    guard let fronte = aperti[territorio] else { continue }
                    switch fronte.passo() {
                    case .bloccata: continue
                    case .avanti:
                        avanzato = true
                        // Chi chiama le formazioni tenute in patria quando perde una battaglia.
                        let perse = fronte.battagliePerse
                        if perse > (sconfitteViste[territorio] ?? 0) {
                            sconfitteViste[territorio] = perse
                            if profilo.regno.quandoChiama == .dopoUnaSconfitta,
                               righeDeiFronti[territorio]?.attaccante == Parte.giocatore.rawValue {
                                for unita in modalita.armateInPatria(stato.forze) { chiama(unita, su: territorio) }
                            }
                        }
                    case .finita:
                        avanzato = true
                        if !concludi(territorio) { ferma = true; break }
                        // Chiuso un fronte: chi quest'anno non ha ancora aperto il suo fronte d'attacco — perché
                        // prima ha difeso — lo apre adesso con ciò che è rientrato; e chi ne apre un altro «dopo» lo
                        // apre. Sempre che restino le giornate che il profilo vuole.
                        let attacchi = ordineDeiFronti.filter { righeDeiFronti[$0]?.attaccante == Parte.giocatore.rawValue }.count
                        if motoreRegno.haIlMondo, attacchi == 0 || profilo.regno.comeApreIlSecondoFronte == .dopo {
                            let giorno = motoreRegno.giornoDiApertura(stato, giornate: aperti.mapValues(\.giorno))
                            if giornateOperative - giorno >= profilo.regno.giornateCheDevonoRestare {
                                destina()
                                let altra = scegliIlFronte(stato: stato, profilo: profilo, sorte: sorte,
                                                           forzato: attacchi == 0 ? fronteForzato : nil)
                                // Chi gioca bene apre un ALTRO fronte soltanto se parte in forze rispetto a ciò che
                                // le notizie dicono del presidio (il centro dell'intervallo).
                                var inForze = true
                                if attacchi > 0, let soglia = profilo.regno.forzaPerUnAltroFronte, let fronte = altra.fronte,
                                   let notizia = stato.notizia(di: fronte.identificatore) {
                                    inForze = modalita.misuraDiChiParte(stato.forze).misura * 2000
                                        >= soglia * (notizia.misura.minimo + notizia.misura.massimo)
                                }
                                if attacchi == 0, let fronte = altra.fronte, modalita.partonoLeSoleReclute(stato.forze) {
                                    inForze = apreConCioCheHa(fronte)
                                    soleReclute = inForze ? Self.apre : Self.attende
                                }
                                if inForze, let fronte = altra.fronte {
                                    let partite = modalita.misuraDiChiParte(stato.forze)
                                    var sulFronte = MisuraDelleForze.nulla
                                    if let sua = stato.regnoAvversario?.forze(sul: fronte.identificatore).consistenzaInPrimavera {
                                        sulFronte = MisuraDelleForze(misura: sua.misura, unita: sua.unita)
                                    }
                                    let come = attacchi == 0 ? altra.come : Profilo.SecondoFronte.dopo.rawValue
                                    if try apriIlFronte(fronte, come: come), primoFronte == nil {
                                        primoFronte = (fronte, altra.come, nil, partite, sulFronte)
                                        sceltaDelFronte = altra.come
                                    }
                                }
                            }
                        }
                    }
                    if avanzato { break }
                }
                if !avanzato {
                    // Tutti i fronti aperti sono bloccati: non può accadere, perché il più arretrato non lo è mai.
                    passiSenzaAvanzare += 1
                    if passiSenzaAvanzare > 2 { violazioni.insert(Self.frontiTuttiBloccati); ferma = true }
                } else {
                    passiSenzaAvanzare = 0
                }
            }

            // Le giornate dell'anno in cui almeno un fronte era aperto: l'unione degli intervalli.
            var giornateDiGuerra = 0
            var fin = 0
            for intervallo in intervalli.sorted(by: { $0.da < $1.da }) {
                let da = max(intervallo.da, fin + 1)
                if intervallo.a >= da { giornateDiGuerra += intervallo.a - da + 1; fin = intervallo.a }
            }

            let primaCampagna = primoFronte.flatMap { righeDeiFronti[$0.fronte.identificatore]?.campagna }
            var riga = AnnoDellaCorsa(
                tipo: Self.tipoAnno, modalita: modalita.identificatore, profilo: base.identificatore, seme: seme,
                bivio: bivio, ramo: ramo, anno: anno, fronte: primoFronte?.fronte.identificatore,
                sceltaDelFronte: sceltaDelFronte, fronteDavveroPiuDebole: primoFronte?.davveroPiuDebole, forzeProprie: forzeProprie,
                forzeAvversarie: forzeAvversarie, forzeAvversarieSulFronte: primoFronte?.sulFronte ?? .nulla,
                riservaAvversaria: riservaAvversaria, forzePartite: primoFronte?.partite ?? .nulla,
                unitaTenuteInPatria: stato.forze.formazioni.filter(\.inPatria).count,
                // Col mondo ogni campagna dell'anno sta nel suo fronte (`fronti`): qui non la si ripete.
                campagna: motoreRegno.haIlMondo ? nil : primaCampagna,
                entrata: 0, mantenimento: 0, sciolti: 0,
                misuraSciolta: 0, scioltiAvversari: 0, misuraScioltaAvversaria: 0, leveOrdinate: 0, misuraReclutata: 0,
                miglioramentiOrdinati: 0, mantenimentiOrdinati: 0, ordiniDelGoverno: 0, notizie: [],
                forzeProprieDopo: .nulla, forzeAvversarieDopo: .nulla, violazioni: [])
            if motoreRegno.haIlMondo {
                riga.fronti = ordineDeiFronti.compactMap { righeDeiFronti[$0] }
                riga.territori = territoriInPrimavera
                riga.giornateDiGuerra = giornateDiGuerra
                riga.difficolta = stato.difficolta
                riga.soleReclute = soleReclute
                riga.scorteComprate = scorteComprate
            }
            if ferma {
                // Una campagna che non si conclude ferma la corsa: l'anno si registra com'è, e si dichiara.
                riga.violazioni = violazioni.sorted()
                giocati.append(riga)
                return (giocati, traccia)
            }

            // 3. L'INVERNO: i territori, l'entrata e il mantenimento; poi, schermata per schermata, le voci.
            var prima = stato
            var entrata = Riserve()
            osserva?(.primaDellInverno, stato)
            for evento in applica(.attendiInverno) {
                if case .invernoCominciato(_, let e, let m, let sciolti) = evento {
                    entrata = e
                    riga.entrata = e[.denaro]
                    riga.mantenimento = m[.denaro]
                    riga.sciolti = sciolti.count
                    riga.misuraSciolta = modalita.misura(sciolti: sciolti)
                }
                if case .territoriCambiati(_, _, let vinto) = evento, vinto { riga.regnoVinto = true }
            }
            let vinti = (stato.regniVinti ?? 0) + (stato.regnoAvversario?.eVinto == true ? 1 : 0)
            if vinti > 0 { riga.regniVintiDopo = vinti }
            sorveglia(prima, .arrivoDellInverno(entrata: entrata, mantenimento: valori.mantenimento(con: prima.acquisizioni)))
            if motoreRegno.haIlMondo {
                riga.territoriDopo = stato.territoriPresi?.count
                riga.rendita = motoreRegno.rendita(di: stato)[.denaro]
                riga.renditaAvversaria = motoreRegno.renditaAvversaria(stato)[.denaro]
            }
            if let avversario = stato.regnoAvversario {
                riga.scioltiAvversari = avversario.regno.sciolti.count
                riga.misuraScioltaAvversaria = modalita.misura(sciolti: avversario.regno.sciolti)
            }
            /// Ordina la voce se si può, sul primo bersaglio che la ammette quando ne chiede uno.
            func ordina(_ voce: VoceDelRegno) -> Bool {
                let bersaglio = voce.effetto.richiedeBersaglio ? motoreRegno.bersagli(di: voce, stato: stato).first : nil
                if voce.effetto.richiedeBersaglio, bersaglio == nil { return false }
                let comando = ComandoRegno.ordina(voce: voce.identificatore, bersaglio: bersaglio)
                guard motoreRegno.valida(comando, stato: stato).eValido else { return false }
                let prima = stato
                var costo = Riserve()
                for evento in applica(comando) {
                    if case .lavoroOrdinato(_, let c, _, _) = evento { costo = c }
                }
                sorveglia(prima, .spesa(costo: costo, durata: voce.durata, stazioniPerStagione: valori.stazioniPerStagione))
                switch voce.effetto.specie {
                case .recluta:
                    riga.leveOrdinate += 1
                    riga.misuraReclutata += voce.effetto.misuraPropria ?? 0
                case .migliora: riga.miglioramentiOrdinati += 1
                case .mantiene: riga.mantenimentiOrdinati += 1
                case .acquisisce(let quale): riga.acquisizioneOrdinata = quale
                case .costruisce: riga.opereOrdinate = (riga.opereOrdinate ?? 0) + 1
                }
                return true
            }
            /// Ordina le voci date finché ne resta una che si può pagare.
            func finoInFondo(_ voci: [VoceDelRegno]) {
                guard !voci.isEmpty else { return }
                var rifiutiDiFila = 0, indice = 0
                while rifiutiDiFila < voci.count {
                    if ordina(voci[indice % voci.count]) { rifiutiDiFila = 0 } else { rifiutiDiFila += 1 }
                    indice += 1
                }
            }
            let leve = leveVolute(profilo)
            let interrotto = sorte.accade(profilo.errori.invernoInterrotto, .invernoInterrotto, anno)
            for stazione in 1...MomentoDellAnno.stazioniInvernali {
                if stazione == 1 {
                    // Per prima cosa si mantiene ciò che è già migliorato, e si addestra: chi non paga il
                    // mantenimento perde il miglioramento (01 §4.14).
                    for voce in valori.voci {
                        if case .mantiene = voce.effetto.specie, profilo.regno.mantiene { while ordina(voce) {} }
                    }
                    for voce in valori.voci {
                        if case .migliora = voce.effetto.specie, profilo.regno.addestra { _ = ordina(voce) }
                    }
                    // L'acquisizione dell'inverno (incarico 41): la prima che vuole e non ha, se gli resta di che reclutare.
                    if let quale = (profilo.regno.acquisisce ?? []).first(where: { !stato.ha(IdentificatoreDati($0)) }),
                       let voce = valori.voce(IdentificatoreDati(quale)),
                       let costo = motoreRegno.costo(di: voce, bersaglio: nil, stato: stato),
                       stato.riserve[.denaro] - costo[.denaro] >= profilo.regno.denaroPerLeLeve ?? 60 { _ = ordina(voce) }
                    // L'opera dell'inverno (incarico 42): una, dopo l'acquisizione, se gli resta di che reclutare.
                    if profilo.regno.costruisce == true,
                       let voce = valori.voci.first(where: { if case .costruisci = $0.effetto { return true } else { return false } }),
                       let costo = motoreRegno.costo(di: voce, bersaglio: nil, stato: stato),
                       stato.riserve[.denaro] - costo[.denaro] >= profilo.regno.denaroPerLeLeve ?? 60 { _ = ordina(voce) }
                }
                if stazione == 1 || !interrotto {
                    switch profilo.regno.quandoSpende {
                    case .subito:
                        if stazione == 1 { finoInFondo(leve) }
                    case .distribuito:
                        if stazione < MomentoDellAnno.stazioniInvernali { for voce in leve { _ = ordina(voce) } }
                        else { finoInFondo(leve) }
                    case .tardi:
                        if stazione == MomentoDellAnno.stazioniInvernali { finoInFondo(leve) }
                    }
                }
                prima = stato
                _ = applica(.prosegui)
                if stazione < MomentoDellAnno.stazioniInvernali {
                    sorveglia(prima, .stazioneSuccessiva)
                } else {
                    sorveglia(prima, .primavera(quotaRiporto: valori.quotaRiporto, entrata: entrata))
                }
            }

            // 4. LA PRIMAVERA CHE SEGUE: ciò che i due regni hanno, e il vero contro cui le notizie si misurano.
            riga.ordiniDelGoverno = ordiniDelGoverno
            riga.forzeProprieDopo = modalita.misura(stato.forze)
            riga.acquisizioni = stato.acquisizioni?.count ?? 0
            riga.faseAntica = stato.fase > .arcaica ? true : nil
            riga.acquisizioniAvversarie = stato.regnoAvversario?.regno.acquisizioni?.count ?? 0
            if let avversario = stato.regnoAvversario {
                riga.forzeAvversarieDopo = modalita.misura(avversario.regno.forze)
                for indice in notizie.indices {
                    // Il vero: ciò che il presidio di quel territorio ha in primavera; la riserva, com'era prima
                    // che il governo la mandasse a contrattaccare.
                    notizie[indice].vero = notizie[indice].fronte == Notizia.riserva
                        ? avversario.riserva.consistenzaInArmi.misura
                        : avversario.forze(sul: notizie[indice].fronte).consistenzaInPrimavera.misura
                }
            }
            riga.notizie = notizie
            riga.violazioni = violazioni.sorted()
            giocati.append(riga)
            // VINTO IL REGNO AVVERSARIO la corsa è finita: finché il mondo ha un regno solo non resta nessuno
            // contro cui aprire un fronte (progetto d'insieme §4.2).
            // Dall'incarico 42 i regni vengono uno dopo l'altro: la corsa si ferma a quello che le si chiede, il primo se
            // non le si chiede altro, e all'ultimo comunque.
            if riga.regnoVinto == true, (riga.regniVintiDopo ?? 1) >= regni || stato.regnoAvversario?.eVinto == true { break }
        }
        return (giocati, traccia)
    }

    static let apre = "apre"
    static let attende = "attende"
    static let preso = "preso"
    static let nonPreso = "non_preso"
    static let tenuto = "tenuto"
    static let perduto = "perduto"
    static let tipoChiamata = "chiamata"
    static let tipoSenzaDifesa = "senza_difesa"
    static let tipoContrattacco = "contrattacco"
    static let scartoSuperato = "scarto_fra_i_fronti_superato"
    static let frontiTuttiBloccati = "fronti_tutti_bloccati"
}

extension ModalitaDelleCorse {
    /// La campagna di un fronte che la modalità ha finito di giocare.
    func giocataDelFronte(_ fronte: any FronteDelleCorse, _ territorio: IdentificatoreDati) -> CampagnaGiocata {
        fronte.giocata(fronte: territorio)
    }
}
