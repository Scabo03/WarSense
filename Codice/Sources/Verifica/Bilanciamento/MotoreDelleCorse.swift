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
    /// La campagna dell'anno sul fronte, giocata dal profilo fino alla conclusione.
    func campagna(fronte: FronteDelRegno, stato: StatoRegno, profilo: Profilo, sorte: Sorte,
                  varianti: [Variante], conTraccia: Bool) throws -> CampagnaGiocata
    /// I controlli che si possono fare soltanto dopo che l'esito è tornato in patria.
    func controlliDopoIlRientro(_ giocata: CampagnaGiocata, esito: EsitoCampagna, dopo: StatoRegno) -> [String]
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

    func misuraDiChiParte(_ forze: ForzeDelRegno) -> MisuraDelleForze {
        let armate = forze.formazioni.filter { $0.categoria.eArmata && $0.parteConLaCampagna && $0.arrivo == nil }
        return MisuraDelleForze(misura: armate.reduce(0) { $0 + $1.atomiTotali }, unita: armate.count)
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
        let presenti = forze.formazioni.filter { $0.arrivo == nil }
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

    func campagna(fronte: FronteDelRegno, stato: StatoRegno, profilo: Profilo, sorte: Sorte,
                  varianti: [Variante], conTraccia: Bool) throws -> CampagnaGiocata {
        let avversarie = stato.regnoAvversario?.forze(sul: fronte.identificatore)
        var scenario: ScenarioCampagna
        if varianti.contains(.regoleDiPrima) {
            scenario = try PonteRegnoCampagna.scenario(
                delFronte: MotoreRegno.base(del: fronte), forze: stato.forze, avversarie: avversarie,
                calendario: CalendarioDiCampagna(anno: stato.anno, giornatePerStagione: valoriRegno.giornatePerStagione),
                valori: valoriCampagna)
        } else {
            scenario = try PonteRegnoCampagna.scenario(delFronte: MotoreRegno.base(del: fronte),
                                                       fronte: fronte.identificatore, regno: stato,
                                                       valoriRegno: valoriRegno, valori: valoriCampagna)
        }
        var violazioni = Set<String>()
        if let avversarie {
            violazioni.formUnion(sonda.controllaLeForzeAvversarie(scenario: scenario, avversarie: avversarie)
                .map(SondaInvariantiRegno.codice(di:)))
        }
        violazioni.formUnion(sonda.controllaLApertura(scenario: scenario, valori: valoriCampagna)
            .map(SondaInvariantiRegno.codice(di:)))
        for variante in varianti {
            switch variante {
            case .aperturaInOrdineDElenco: scenario = CampagnaASciami.aperturaInOrdineDElenco(scenario)
            case .regoleDiPrima: break
            }
        }
        let giocata = try campagnaASciami.gioca(scenario: scenario, profilo: profilo, sorte: sorte, anno: stato.anno,
                                                limiteGiornate: valoriRegno.giornateOperative + 1, conTraccia: conTraccia)
        violazioni.formUnion(giocata.violazioni)
        let esito = giocata.campagna.motivoFerma == nil
            ? PonteRegnoCampagna.esito(da: giocata.stato, fronte: fronte.identificatore, assetti: valoriRegno.assetti) : nil
        return CampagnaGiocata(esito: esito, campagna: giocata.campagna, violazioni: violazioni, riservato: giocata.stato,
                               traccia: giocata.traccia)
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
    static let senzaNotizie = "senza_notizie"
    static let tipoAnno = "anno"

    /// La scelta del fronte in primavera. Fra i fronti su cui la campagna si può aprire; se quello che il
    /// criterio indica non si può aprire, il primo che lo segue nell'ordine dei fronti.
    func scegliIlFronte(stato: StatoRegno, profilo: Profilo, sorte: Sorte, forzato: String?) -> SceltaDelFronte {
        let fronti = valori.fronti
        func apribile(_ fronte: FronteDelRegno) -> Bool {
            motoreRegno.valida(.apriCampagna(fronte: fronte.identificatore), stato: stato).eValido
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
               bivio: String? = nil, ramo: String? = nil, varianti: [Variante] = []) throws -> [AnnoDellaCorsa] {
        try corriConTraccia(profilo: base, seme: seme, anni: anni, forzature: forzature, bivio: bivio, ramo: ramo,
                            varianti: varianti, conTraccia: false).anni
    }

    /// La stessa corsa, con la traccia di ogni campagna se la si chiede: una riga per ordine e per fatto.
    func corriConTraccia(profilo base: Profilo, seme: UInt64, anni: Int, forzature: [Forzatura] = [],
                         bivio: String? = nil, ramo: String? = nil, varianti: [Variante] = [],
                         conTraccia: Bool) throws -> (anni: [AnnoDellaCorsa], traccia: [String]) {
        var traccia: [String] = []
        let sorte = Sorte(seme: seme)
        var stato = try motoreRegno.statoIniziale()
        let giornateOperative = valori.giornateOperative
        let fronti = valori.fronti.map(\.identificatore)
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

            func sorveglia(_ prima: StatoRegno, _ passo: SondaInvariantiRegno.Passo) {
                violazioni.formUnion(sonda.controlla(prima: prima, dopo: stato, passo: passo,
                                                     giornateOperative: giornateOperative)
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
                    let quando = arrivo == Notizia.arrivoDiPrimavera ? primaDelComando : stato
                    if let avversario = quando.regnoAvversario {
                        violazioni.formUnion(sonda.controllaLeNotizie(arrivate, avversario: avversario, fronti: fronti,
                                                                      quotaRiserva: valori.avversari.quotaRiserva)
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
            for destinazione in modalita.destinazioni(profilo: profilo, forze: stato.forze) {
                let comando = ComandoRegno.destina(unita: destinazione.unita, alFronte: destinazione.alFronte)
                guard motoreRegno.valida(comando, stato: stato).eValido else { continue }
                let prima = stato
                _ = applica(comando)
                sorveglia(prima, .destinazione(unita: destinazione.unita, alFronte: destinazione.alFronte))
            }
            let forzeProprie = modalita.misura(stato.forze)
            let forzeAvversarie = stato.regnoAvversario.map { modalita.misura($0.regno.forze) } ?? .nulla
            let forzePartite = modalita.misuraDiChiParte(stato.forze)
            let tenuteInPatria = stato.forze.formazioni.filter(\.inPatria).count

            // 2. IL FRONTE, e la campagna dell'anno.
            let scelta = scegliIlFronte(stato: stato, profilo: profilo, sorte: sorte, forzato: fronteForzato)
            var campagna: CampagnaDellaCorsa?
            var forzeSulFronte = MisuraDelleForze.nulla
            var riservaAvversaria: MisuraDelleForze?
            if let avversario = stato.regnoAvversario, valori.avversari.quotaRiserva != nil {
                let chiamabile = avversario.riserva.scelte(Set(avversario.riserva.nomiDiChiSiPuoChiamare)).consistenzaInArmi
                riservaAvversaria = MisuraDelleForze(misura: chiamabile.misura, unita: chiamabile.unita)
            }
            var davveroPiuDebole: Bool?
            var ferma = false
            if let fronte = scelta.fronte {
                if let avversario = stato.regnoAvversario {
                    let vere = valori.fronti.map { avversario.forze(sul: $0.identificatore).consistenzaInPrimavera }
                    let sua = avversario.forze(sul: fronte.identificatore).consistenzaInPrimavera
                    forzeSulFronte = MisuraDelleForze(misura: sua.misura, unita: sua.unita)
                    davveroPiuDebole = sua.misura == vere.filter { $0.unita > 0 }.map(\.misura).min()
                }
                var prima = stato
                _ = applica(.apriCampagna(fronte: fronte.identificatore))
                sorveglia(prima, .aperturaDellaCampagna)
                let giocata = try modalita.campagna(fronte: fronte, stato: stato, profilo: profilo, sorte: sorte,
                                                    varianti: varianti, conTraccia: conTraccia)
                if conTraccia {
                    traccia.append([Self.tipoAnno, String(anno), fronte.identificatore, scelta.come].joined(separator: "|"))
                    traccia += giocata.traccia
                }
                violazioni.formUnion(giocata.violazioni)
                campagna = giocata.campagna
                if let esito = giocata.esito {
                    prima = stato
                    _ = motoreRegno.applicaEsito(esito, in: &stato)
                    sorveglia(prima, .rientroDallaCampagna(esito))
                    violazioni.formUnion(modalita.controlliDopoIlRientro(giocata, esito: esito, dopo: stato))
                    violazioni.formUnion(sonda.controllaIlRitornoAvversario(prima: prima, dopo: stato, esito: esito)
                        .map(SondaInvariantiRegno.codice(di:)))
                } else {
                    ferma = true
                }
            }
            var riga = AnnoDellaCorsa(
                tipo: Self.tipoAnno, modalita: modalita.identificatore, profilo: base.identificatore, seme: seme,
                bivio: bivio, ramo: ramo, anno: anno, fronte: scelta.fronte?.identificatore,
                sceltaDelFronte: scelta.come, fronteDavveroPiuDebole: davveroPiuDebole, forzeProprie: forzeProprie,
                forzeAvversarie: forzeAvversarie, forzeAvversarieSulFronte: forzeSulFronte,
                riservaAvversaria: riservaAvversaria, forzePartite: forzePartite,
                unitaTenuteInPatria: tenuteInPatria, campagna: campagna, entrata: 0, mantenimento: 0, sciolti: 0,
                misuraSciolta: 0, scioltiAvversari: 0, misuraScioltaAvversaria: 0, leveOrdinate: 0, misuraReclutata: 0,
                miglioramentiOrdinati: 0, mantenimentiOrdinati: 0, ordiniDelGoverno: 0, notizie: [],
                forzeProprieDopo: .nulla, forzeAvversarieDopo: .nulla, violazioni: [])
            if ferma {
                // Una campagna che non si conclude ferma la corsa: l'anno si registra com'è, e si dichiara.
                riga.violazioni = violazioni.sorted()
                giocati.append(riga)
                return (giocati, traccia)
            }

            // 3. L'INVERNO: l'entrata e il mantenimento; poi, schermata per schermata, le voci.
            var prima = stato
            var entrata = Riserve()
            for evento in applica(.attendiInverno) {
                if case .invernoCominciato(_, let e, let m, let sciolti) = evento {
                    entrata = e
                    riga.entrata = e[.denaro]
                    riga.mantenimento = m[.denaro]
                    riga.sciolti = sciolti.count
                    riga.misuraSciolta = modalita.misura(sciolti: sciolti)
                }
            }
            sorveglia(prima, .arrivoDellInverno(entrata: entrata, mantenimento: valori.mantenimento))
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
            if let avversario = stato.regnoAvversario {
                riga.forzeAvversarieDopo = modalita.misura(avversario.regno.forze)
                for indice in notizie.indices {
                    notizie[indice].vero = notizie[indice].fronte == Notizia.riserva
                        ? avversario.riserva.consistenzaInArmi.misura
                        : avversario.forze(sul: notizie[indice].fronte).consistenzaInPrimavera.misura
                }
            }
            riga.notizie = notizie
            riga.violazioni = violazioni.sorted()
            giocati.append(riga)
        }
        return (giocati, traccia)
    }
}
