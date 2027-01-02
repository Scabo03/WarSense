import Foundation
import Dati

/// LO STRATEGA DI FRONTE (progetto d'insieme §5.3, §8.2; incarico 37): l'organo dell'avversario che decide
/// le mosse dei suoi gruppi su un fronte (05 §5.3). È l'ufficiale di quel fronte, coi suoi parametri.
///
/// Non somma pesi per un gruppo alla volta, come la condotta che sostituisce (`CondottaAvversaria`, che resta
/// per le campagne nate prima): ASSEGNA COMPITI. Ogni giornata, sulla vista ristretta dell'avversario —
/// i propri gruppi, la geografia, le formazioni del giocatore che osserva ora e quelle armate che ricorda —
/// stabilisce chi presidia, chi esce, chi soccorre e chi va all'offensiva, e dà a ciascun gruppo l'ordine
/// del suo compito.
///
/// - **Il presidio.** Sul proprio quartier generale sta un gruppo armato, e finché il fronte ne ha uno il
///   quartier generale non resta vuoto: chi vi sta lo tiene, e se nessuno vi sta vi torna il gruppo armato
///   che arriva prima. Chi presidia non esce: i valori di ogni grado (`sortita_del_presidio`) lo vietano,
///   perché le misure dell'incarico 37 hanno mostrato che ogni uscita del presidio regalava il quartier
///   generale; la via resta nel codice, dietro quel valore.
/// - **Il soccorso.** Chi sa occupato il proprio quartier generale vi torna per la via più breve in
///   giornate, ed entra; il gruppo battuto che vi sta ancora confluisce in chi arriva, o gli fa posto.
/// - **La dottrina dell'ufficiale**, per ciò che non serve al presidio, secondo la sua fama
///   (`ValoriStratega.Grado`): il *prudente* riunisce tutto al presidio; l'*intraprendente* marcia sul
///   quartier generale del giocatore finché lo crede libero, vi entra, e se lo sa tenuto torna a coprire
///   il proprio; l'*irruente* fa lo stesso, e in più esce contro la formazione armata che sa entro il suo
///   raggio e assalta il quartier generale tenuto, finché non si vede in inferiorità.
/// - **L'inferiorità** si conta in formazioni armate, non in uomini: nessuna delle due parti conosce la
///   consistenza di ciò che vede (02 §6.4.1). Fra le formazioni contano quelle osservate ora e quelle
///   ricordate (`VistaAvversario.Stratega.ricordate`).
///
/// Deterministico: nessuna estrazione, parità rotte per ordine di lettura (01 §12.1). Decide soltanto su ciò
/// che l'avversario sa (05 §5.1): non riceve lo stato della campagna. Restituisce sempre un comando che la
/// validazione accetta, perché ogni marcia viene da `VistaAvversario.comandoDiMarcia` e l'ultimo riparo è
/// restare.
public struct StrategaDiFronte: Sendable {
    public init() {}

    /// La decisione per un gruppo.
    public func comando(per gruppo: Gruppo, vista: VistaAvversario, stratega: VistaAvversario.Stratega) -> ComandoCampagna {
        // Chi deve rifornirsi non ha altra azione (01 §5.2.2.4); gli esploratori esplorano (01 §5.4); le
        // formazioni non armate stanno dove sono (01 §5.2).
        if gruppo.deveRifornirsi { return .sostaConRaccolta(gruppo: gruppo.id) }
        // CHI NON COMBATTE FA STRADA (incarico 40): dalla casella in cui è entrata una formazione armata del
        // giocatore se ne va, perché finché vi sta nessun gruppo armato della sua parte può entrarvi a dare
        // battaglia (01 §5.6.0.2: una formazione per parte).
        if !gruppo.categoria.eArmata, let comando = Piano(vista: vista, s: stratega).faStrada(gruppo) { return comando }
        if gruppo.categoria.eRicognizione { return .esplorazione(gruppo: gruppo.id) }
        // CHI HA FINITO I VIVERI SI FERMA A RACCOGLIERNE (01 §5.6.5; incarico 39): oltre la portata della
        // propria catena, al primo giorno senza provviste, la sosta con raccolta dura una giornata e ridà i
        // giorni della raccolta. Non va all'assalto affamato, e non aspetta la sosta imposta di due turni.
        // Chi è stato tagliato nella propria metà non raccoglie: si toglie da lì, come sempre.
        if gruppo.privazione > 0, gruppo.viveri != nil { return .sostaConRaccolta(gruppo: gruppo.id) }
        if gruppo.categoria.eNonArmata { return .presidio(gruppo: gruppo.id) }
        return Piano(vista: vista, s: stratega).ordine(per: gruppo)
    }

    /// Il compito che lo stratega dà a un gruppo armato: serve a chi misura e a chi racconta le mosse.
    public enum Compito: String, Sendable, CaseIterable {
        case presidio, rientro, sortita, soccorso, offensiva, assalto, copertura, tiene, riunione
    }

    /// Il compito del gruppo e l'ordine che ne discende.
    public func compito(per gruppo: Gruppo, vista: VistaAvversario, stratega: VistaAvversario.Stratega) -> Compito? {
        guard gruppo.categoria.eArmata, !gruppo.deveRifornirsi, !(gruppo.privazione > 0 && gruppo.viveri != nil)
        else { return nil }
        return Piano(vista: vista, s: stratega).scelta(per: gruppo).compito
    }

    /// PERCHÉ CHI PRESIDIA NON ESCE contro chi gli sta accanto (incarico 40; progetto d'insieme §11): il primo
    /// impedimento, in ordine fisso, oppure `nessuno` se la sortita si fa. È la stessa funzione che decide la
    /// sortita, sicché la misura e la condotta non possono dire due cose diverse.
    public enum EsitoDellaSortita: String, Sendable, CaseIterable {
        case nessuno = "esce"
        /// Nessun gruppo armato sta sul quartier generale.
        case nessunPresidio = "nessun_presidio"
        /// Accanto al quartier generale non osserva nessuna formazione armata: non c'è, oppure è appostata.
        case nessunoInVista = "nessuno_in_vista"
        /// Chi gli sta accanto ha di che vivere.
        case tuttiSazi = "tutti_sazi"
        /// Chi dovrebbe uscire è senza provviste, o deve rifornirsi.
        case senzaProvviste = "presidio_senza_provviste"
        /// Entro la soglia di difesa ci sono altre minacce, sazie o ricordate, più di quante l'ufficiale ne tolleri.
        case altreMinacce = "altre_minacce"
        /// La casella del bersaglio non è raggiungibile adesso: vi sta un'altra formazione della sua parte, o ne
        /// è già la meta.
        case casellaSbarrata = "casella_sbarrata"
        /// L'andata o il ritorno durano più delle giornate della presa.
        case troppoLontano = "troppo_lontano"
        /// L'ufficiale non fa sortite del genere.
        case nonAmmessa = "non_ammessa"
    }

    /// Che cosa decide della sortita, adesso, chi presidia il quartier generale: serve a chi misura.
    public func esitoDellaSortita(vista: VistaAvversario, stratega: VistaAvversario.Stratega) -> EsitoDellaSortita {
        let piano = Piano(vista: vista, s: stratega)
        guard let presidio = piano.presidio else { return .nessunPresidio }
        return piano.sortitaDelPresidio(presidio).esito
    }

    /// Il piano di una giornata: ciò che si ricava una volta dalla vista, e l'ordine di ciascun gruppo.
    struct Piano {
        let vista: VistaAvversario
        let s: VistaAvversario.Stratega
        let grado: ValoriStratega.Grado
        let armati: [Gruppo]
        let qg: Cella
        let qgNemico: Cella
        /// Vero se ciò che va preso ha una guarnigione dentro le mura: chi vi entra combatte (01 §8b.2).
        let presidiatoIlSuo: Bool
        /// Le caselle delle formazioni ARMATE del giocatore che l'avversario osserva ora.
        let viste: Set<Cella>
        /// Le formazioni armate su cui ragiona: quelle che vede e quelle che ricorda.
        let minacce: Set<Cella>
        /// Chi sta sul proprio quartier generale, se c'è.
        let presidio: Gruppo?
        /// Chi vi deve tornare, quando nessuno vi sta.
        let designato: IdGruppo?

        init(vista: VistaAvversario, s: VistaAvversario.Stratega) {
            self.vista = vista
            self.s = s
            grado = s.valori.grado(s.valori.fama(per: s.ufficiale.propensioneAttacco))
            armati = vista.gruppiPropri.filter { $0.categoria.eArmata }.sorted { $0.id < $1.id }
            qg = vista.qgProprio
            // Ciò che va preso adesso: la fortezza del giocatore, se ne ha una, e poi il quartier generale (incarico 42).
            qgNemico = vista.obiettivo
            presidiatoIlSuo = vista.fortezze.map { $0.delGiocatore != nil && $0.presidiata } ?? false
            let armateViste = vista.presa?.armateNote ?? vista.formazioniGiocatoreNote
            viste = armateViste
            minacce = armateViste.union(s.ricordate.keys)
            let sulQuartierGenerale = armati.first { $0.posizione == vista.qgProprio }
            presidio = sulQuartierGenerale
            if sulQuartierGenerale == nil {
                // Il gruppo armato che arriva prima al proprio quartier generale; a parità, l'identificatore minore.
                var migliore: (id: IdGruppo, giornate: Int)?
                for g in armati {
                    let giornate = MotoreCampagna.giornate(verso: vista.qgProprio, volumeColonna: vista.volumi[g.id] ?? 0,
                                                           mappa: vista.mappa, marcia: vista.marcia)[g.posizione] ?? Int.max
                    if migliore.map({ giornate < $0.giornate }) ?? true { migliore = (g.id, giornate) }
                }
                designato = migliore?.id
            } else {
                designato = nil
            }
        }

        var griglia: GrigliaCampagna { vista.griglia }

        /// NON SI VEDE IN INFERIORITÀ: i propri gruppi armati, più il margine che l'ufficiale tollera, non
        /// sono meno delle formazioni armate del giocatore di cui sa. Conta le formazioni e non gli uomini:
        /// nessuna delle due parti conosce la consistenza di ciò che vede (02 §6.4.1).
        var nonInInferiorita: Bool { armati.count + grado.margineDiInferiorita >= minacce.count }

        /// Vero se una formazione nota in quella casella è SENZA PROVVISTE per mano dell'avversario: un
        /// proprio gruppo le sta alle spalle (01 §5.2.2.2), e non è nella zona in cui il quartier generale
        /// del giocatore rifornisce comunque (progetto d'insieme §7.2). È geografia più le proprie posizioni.
        func tagliata(_ casella: Cella) -> Bool {
            if s.zonaDelQuartierGeneraleNemicoAttiva,
               max(abs(casella.riga - qgNemico.riga), abs(casella.colonna - qgNemico.colonna)) <= 1 { return false }
            let spalle = Set(MotoreCampagna.caselleAlleSpalle(di: casella, qg: qgNemico, griglia: griglia))
            return vista.gruppiPropri.contains { spalle.contains($0.posizione) }
        }

        /// Chi tiene una casella: si apposta se ha una formazione nota accanto e l'ufficiale vi è incline,
        /// altrimenti presidia.
        func tieni(_ gruppo: Gruppo) -> ComandoCampagna {
            // Chi è stanco delle marce forzate riposa, se non sa di nessuno abbastanza vicino da coglierlo domani
            // (01 §5.6.4.4; incarico 41).
            if vista.forzaLaMarcia, gruppo.turniMarciaForzata > 0,
               !minacce.contains(where: { griglia.distanza($0, gruppo.posizione) <= 2 }) { return .riposo(gruppo: gruppo.id) }
            // Chi ha macchine logore o guaste le rimette in ordine, alla stessa condizione (01 §5.7.1; incarico 43).
            if vista.daRiparare.contains(gruppo.id),
               !minacce.contains(where: { griglia.distanza($0, gruppo.posizione) <= 2 }) { return .manutenzione(gruppo: gruppo.id) }
            // Chi è già in agguato vi resta anche se perde di vista chi aveva accanto, finché se ne ricorda: rialzarsi
            // appena l'altro si nasconde dava ogni giorno l'annuncio opposto (incarico 41; RDA-248). `nascostoDal`
            // esiste soltanto dalla quinta edizione delle regole: prima la scelta è quella di allora.
            let accanto = vista.formazioniGiocatoreNote.contains { griglia.distanza($0, gruppo.posizione) == 1 }
                || (gruppo.nascostoDal != nil && s.ricordate.keys.contains { griglia.distanza($0, gruppo.posizione) == 1 })
            if accanto, s.ufficiale.propensioneImboscata >= s.valori.sogliaImboscata { return .imboscata(gruppo: gruppo.id) }
            // IL RINFORZO (01 §5.14.1; incarico 42; RDA-249): chi presidia il proprio quartier generale, quando VEDE una
            // formazione armata ACCANTO (un ricordo non basta, come per l'agguato). Chi arriva e assalta il giorno dopo lo trova impreparato; chi si ferma davanti a
            // guardare gli dà il tempo di lavorare. Rinforzando da lontano, o appena il fronte si apre, ogni assalto
            // trovava il riparo, e attaccare costava fino a sei punti di campagne vinte. Chi occupa il quartier generale
            // del giocatore non vi lavora: riprenderlo è già difficile. Chi è incline all'agguato si apposta e non scava:
            // sono due ufficiali diversi, e chi attacca li riconosce.
            if vista.rinforza, gruppo.rinforzatoDal == nil, gruppo.posizione == qg,
               viste.contains(where: { griglia.distanza($0, qg) == 1 }) { return .rinforzo(gruppo: gruppo.id) }
            return .presidio(gruppo: gruppo.id)
        }

        /// Le giornate per raggiungere una meta da ogni casella, per la colonna di quel gruppo.
        func giornate(di gruppo: Gruppo, verso meta: Cella, evitando: Set<Cella> = []) -> [Cella: Int] {
            MotoreCampagna.giornate(verso: meta, volumeColonna: vista.volumi[gruppo.id] ?? 0, mappa: vista.mappa,
                                    marcia: vista.marcia, evitando: evitando.subtracting([meta, gruppo.posizione]))
        }

        /// IL PASSO verso una meta, per la via più breve in giornate, senza attraversare le caselle da
        /// evitare. Si marcia soltanto se la casella scelta lascia meno giornate di quante ne restano da
        /// qui: chi non può avvicinarsi non si muove. `entrando` falso: la meta stessa non si varca.
        func passo(_ gruppo: Gruppo, verso meta: Cella, evitando: Set<Cella> = [], entrando: Bool = true,
                   ripensando: Bool = false) -> ComandoCampagna? {
            // NON SI RIPENSA DUE VOLTE (incarico 40; S37i): chi è tornato sui suoi passi nelle ultime
            // `giornate_fra_due_ripensamenti` non torna nella casella che ha appena lasciato. Un ripensamento ha un
            // motivo — il quartier generale trovato tenuto, una formazione venuta incontro —; il secondo è un
            // andirivieni, e chi ascolta lo sente, anche quando in mezzo c'è un passo diverso: un ufficiale che
            // saggia un fianco e poi l'altro tornando ogni volta al centro. Resta libero chi torna a casa, chi
            // soccorre e chi entra a dare battaglia (`ripensando`).
            var evitando = evitando
            if !ripensando, let passo = gruppo.ultimoPasso, let ripensato = passo.ripensatoIl, passo.lasciata != meta,
               let intervallo = s.valori.giornateFraDueRipensamenti, s.giorno - ripensato <= intervallo {
                evitando.insert(passo.lasciata)
            }
            let campo = giornate(di: gruppo, verso: meta, evitando: evitando)
            guard let adesso = campo[gruppo.posizione] else { return nil }
            var migliore: (comando: ComandoCampagna, giornate: Int)?
            for casella in griglia.vicini(di: gruppo.posizione).sorted() {
                if casella == meta, !entrando { continue }
                if casella != meta, evitando.contains(casella) { continue }
                guard let resto = campo[casella], resto < adesso,
                      let comando = vista.comandoDiMarcia(di: gruppo, a: casella) else { continue }
                let totale = vista.costoInGiorni(di: gruppo, a: casella) + resto
                if migliore.map({ totale < $0.giornate }) ?? true { migliore = (comando, totale) }
            }
            return migliore?.comando
        }

        /// LA CASELLA IN CUI SI SPOSTA CHI NON COMBATTE, quando nella sua è entrata una formazione armata del
        /// giocatore: fra le vicine in cui può marciare e in cui non sa di nessuno, quella che raggiunge prima;
        /// a parità quella con meno minacce accanto, poi la più vicina al proprio quartier generale, poi
        /// l'ordine di lettura. Nulla se nessuno gli è entrato in casa, o se non ha dove andare: allora resta.
        func faStrada(_ gruppo: Gruppo) -> ComandoCampagna? {
            guard viste.contains(gruppo.posizione) else { return nil }
            typealias Conto = (giorni: Int, minacce: Int, lontananza: Int)
            var migliore: (comando: ComandoCampagna, conto: Conto)?
            for casella in griglia.vicini(di: gruppo.posizione).sorted()
            where casella != qg && !minacce.contains(casella) && !vista.formazioniGiocatoreNote.contains(casella) {
                guard let comando = vista.comandoDiMarcia(di: gruppo, a: casella) else { continue }
                let conto: Conto = (vista.costoInGiorni(di: gruppo, a: casella),
                                    minacce.filter { griglia.distanza($0, casella) == 1 }.count, griglia.distanza(casella, qg))
                if migliore.map({ conto < $0.conto }) ?? true { migliore = (comando, conto) }
            }
            return migliore?.comando
        }

        struct Scelta {
            let compito: Compito
            let comando: ComandoCampagna
        }

        func ordine(per gruppo: Gruppo) -> ComandoCampagna { scelta(per: gruppo).comando }

        func scelta(per gruppo: Gruppo) -> Scelta {
            let presa = vista.presa
            let occupatoIlProprio = presa?.mancanoAlGiocatore
            let tengoIlSuo = gruppo.posizione == qgNemico

            // 1. CHI OCCUPA IL QUARTIER GENERALE DEL GIOCATORE LO TIENE (01 §5.18.3.5) — salvo che il proprio
            // stia per cadere prima, che egli possa arrivarvi in tempo e che nessun altro vi stia tornando.
            if tengoIlSuo {
                if let scadenza = occupatoIlProprio, let mie = presa?.mancanoAllAvversario, mie >= scadenza,
                   armati.count == 1,
                   let ritorno = giornate(di: gruppo, verso: qg)[gruppo.posizione], ritorno <= scadenza,
                   let comando = passo(gruppo, verso: qg, evitando: minacce, ripensando: true) ?? passo(gruppo, verso: qg, ripensando: true) {
                    return Scelta(compito: .soccorso, comando: comando)
                }
                return Scelta(compito: .tiene, comando: tieni(gruppo))
            }

            // 2. IL SOCCORSO: il proprio quartier generale è occupato. Chi vi sta ancora — battuto senza una
            // casella in cui ripiegare (S25a) — tiene; ogni altro gruppo armato vi torna ed entra.
            if occupatoIlProprio != nil {
                if gruppo.posizione == qg {
                    // Finché sta nella casella nessun altro suo gruppo può entrarvi a dare battaglia (01
                    // §5.6.0.2: una formazione per parte). Se ha accanto un proprio gruppo armato non più
                    // piccolo vi confluisce — riunire non costa l'azione, e resta dov'è il maggiore (01
                    // §5.6.0.3) —, sicché quello può entrare oggi stesso; se chi può soccorrere è più piccolo o
                    // più lontano, gli fa posto uscendo dalla casella. Se è solo, tiene.
                    let altri = armati.filter { $0.id != gruppo.id }
                    if !gruppo.inMarcia,
                       let vicino = altri.first(where: { griglia.distanza($0.posizione, qg) == 1 && !$0.inMarcia
                           && (vista.volumi[$0.id] ?? 0) >= (vista.volumi[gruppo.id] ?? 0) }) {
                        return Scelta(compito: .riunione, comando: .riunione(gruppo: gruppo.id, con: vicino.id))
                    }
                    if !altri.isEmpty {
                        for casella in griglia.vicini(di: qg).sorted() where !vista.formazioniGiocatoreNote.contains(casella) {
                            if let comando = vista.comandoDiMarcia(di: gruppo, a: casella) {
                                return Scelta(compito: .soccorso, comando: comando)
                            }
                        }
                    }
                    return Scelta(compito: .tiene, comando: tieni(gruppo))
                }
                // Chi soccorre FORZA la marcia (incarico 41): la presa ha una scadenza, e la stanchezza no.
                if let comando = passo(gruppo, verso: qg, evitando: minacce, ripensando: true) ?? passo(gruppo, verso: qg, ripensando: true) {
                    return Scelta(compito: .soccorso, comando: vista.forzato(comando, di: gruppo))
                }
                return Scelta(compito: .tiene, comando: tieni(gruppo))
            }

            // 2 bis. IL FRONTE IN CUI È L'AVVERSARIO AD ATTACCARE (progetto d'insieme §5.3; incarico 38): nessuno
            // presidia, tutti marciano sul quartier generale del giocatore e vi entrano. Se lo sanno tenuto lo
            // assaltano quando non si vedono in inferiorità, o quando l'ufficiale è di quelli che assaltano
            // comunque; altrimenti gli stanno accanto, e chi vi è dentro resta tagliato dai rifornimenti.
            if s.offensiva {
                // LA GUARDIA DEL CAMPO: il gruppo armato minore tiene il proprio quartier generale, e vi torna se
                // ne è fuori. L'ULTIMO gruppo armato rimasto È la guardia: distrutto il corpo che attaccava, non
                // esce a perdere il campo a chi lo aggira — fino all'incarico 38 usciva, e il contrattacco si
                // respingeva entrando in un campo vuoto.
                if let guardia = armati.min(by: { (vista.volumi[$0.id] ?? 0, $0.id) < (vista.volumi[$1.id] ?? 0, $1.id) }),
                   guardia.id == gruppo.id {
                    if gruppo.posizione == qg { return Scelta(compito: .presidio, comando: tieni(gruppo)) }
                    if let comando = passo(gruppo, verso: qg, evitando: minacce, ripensando: true) ?? passo(gruppo, verso: qg, ripensando: true) {
                        return Scelta(compito: .rientro, comando: comando)
                    }
                    return Scelta(compito: .tiene, comando: tieni(gruppo))
                }
                let tenuto = presidiatoIlSuo || minacce.contains(qgNemico)
                if griglia.distanza(gruppo.posizione, qgNemico) == 1 {
                    if !tenuto, let comando = vista.comandoDiMarcia(di: gruppo, a: qgNemico) {
                        return Scelta(compito: .offensiva, comando: comando)
                    }
                    if tenuto, grado.assalta || nonInInferiorita,
                       let comando = vista.comandoDiMarcia(di: gruppo, a: qgNemico) {
                        return Scelta(compito: .assalto, comando: comando)
                    }
                    return Scelta(compito: .tiene, comando: tieni(gruppo))
                }
                if let comando = passo(gruppo, verso: qgNemico, evitando: minacce.subtracting([qgNemico]))
                    ?? passo(gruppo, verso: qgNemico) {
                    return Scelta(compito: .offensiva, comando: comando)
                }
                return Scelta(compito: .tiene, comando: tieni(gruppo))
            }

            // 3. IL PRESIDIO. Chi sta sul quartier generale lo tiene; esce soltanto contro chi gli sta
            // accanto, se l'ufficiale lo consente, se nessun'altra formazione armata nota è abbastanza
            // vicina da prendergli il posto, e se può essere di ritorno prima della presa.
            if let presidio, presidio.id == gruppo.id {
                if grado.sortitaDelPresidio, let bersaglio = bersaglioDelPresidio(gruppo),
                   let comando = vista.comandoDiMarcia(di: gruppo, a: bersaglio) {
                    return Scelta(compito: .sortita, comando: comando)
                }
                // LA SORTITA CONTRO CHI È SENZA PROVVISTE (incarico 39): chi assedia lontano dai propri
                // rifornimenti e ha finito i viveri combatte peggio (01 §5.7, §5.8), e chi presidia lo vede.
                if let comando = sortitaDelPresidio(gruppo).comando {
                    return Scelta(compito: .sortita, comando: comando)
                }
                return Scelta(compito: .presidio, comando: tieni(gruppo))
            }
            // Nessuno sta sul quartier generale: chi arriva prima vi rientra.
            if designato == gruppo.id {
                if let comando = passo(gruppo, verso: qg, evitando: minacce, ripensando: true) ?? passo(gruppo, verso: qg, ripensando: true) {
                    return Scelta(compito: .rientro, comando: comando)
                }
                return Scelta(compito: .tiene, comando: tieni(gruppo))
            }

            // 3 ter. LA PROPRIA FORTEZZA OCCUPATA (01 §5.14.3; incarico 42): ogni gruppo che non presidia il quartier
            // generale vi torna ed entra, se può arrivarvi prima della presa. È il secondo quartier generale: perduto
            // quello, ne resta uno.
            if let occupata = vista.fortezze?.propriaOccupata, grado.assalta || nonInInferiorita,
               let giorni = giornate(di: gruppo, verso: occupata.casella)[gruppo.posizione], giorni <= occupata.mancano,
               let comando = passo(gruppo, verso: occupata.casella, evitando: minacce.subtracting([occupata.casella]), ripensando: true) {
                return Scelta(compito: .soccorso, comando: vista.forzato(comando, di: gruppo))
            }

            // 3 bis. CHI COPRE E L'ASSEDIANTE (incarico 40). Il quartier generale resta tenuto da chi presidia, e un
            // altro gruppo armato va contro chi gli sta accanto quando è senza provviste: è la ragione della
            // sortita di 5.3, senza il prezzo di lasciare il quartier generale. Finché l'assediante mangia gli si
            // mette a contatto e vi RESTA: inseguirlo soltanto nel giorno in cui ha fame, e tornare indietro
            // quando ha raccolto, sarebbe un passo avanti e uno indietro a ogni giro di viveri. L'ufficiale che
            // riunisce tutto al presidio non va a cercare il contatto: colpisce chi ha già accanto, e poi riunisce.
            if let assediante = assedianteVicino(gruppo) {
                let affamato = s.senzaProvviste.contains(assediante)
                if griglia.distanza(gruppo.posizione, assediante) == 1 {
                    if affamato, let comando = vista.comandoDiMarcia(di: gruppo, a: assediante) {
                        return Scelta(compito: .sortita, comando: comando)
                    }
                    if !grado.riunisceAlPresidio, grado.raggioSortita == 0 || affamato {
                        return Scelta(compito: .tiene, comando: tieni(gruppo))
                    }
                } else if !grado.riunisceAlPresidio,
                          let comando = passo(gruppo, verso: assediante, evitando: minacce.subtracting([assediante]), entrando: false) {
                    return Scelta(compito: .copertura, comando: comando)
                }
            }

            // 4. LA RIUNIONE AL PRESIDIO: l'ufficiale che vuole un solo gruppo, più forte, sul quartier generale
            // vi riunisce chi gli arriva accanto (01 §5.6.0.3: riunire non costa l'azione). Resta dov'è il
            // maggiore dei due: se è chi arriva, il quartier generale resta vuoto per una giornata, e allora
            // la riunione aspetta che nessuna formazione armata nota sia entro la soglia di difesa.
            if grado.riunisceAlPresidio, let presidio, !gruppo.inMarcia, !presidio.inMarcia,
               griglia.distanza(gruppo.posizione, qg) == 1 {
                let soglia = vista.condotta.sogliaDifesaQuartierGenerale
                let restaSulQuartierGenerale = (vista.volumi[presidio.id] ?? 0) >= (vista.volumi[gruppo.id] ?? 0)
                if restaSulQuartierGenerale || !minacce.contains(where: { griglia.distanza($0, qg) <= soglia }) {
                    return Scelta(compito: .riunione, comando: .riunione(gruppo: gruppo.id, con: presidio.id))
                }
            }
            if grado.riunisceAlPresidio, presidio != nil,
               let comando = passo(gruppo, verso: qg, evitando: minacce, entrando: false) {
                return Scelta(compito: .copertura, comando: comando)
            }

            // 4 bis. LA SORTITA dei gruppi che non presidiano: contro la formazione armata nota più vicina entro
            // il raggio dell'ufficiale, quando non si vede in inferiorità.
            // Chi non può avanzare verso il bersaglio lo TIENE D'OCCHIO dov'è (incarico 40): passando invece
            // all'offensiva se ne allontanava, e il giorno dopo vi tornava — un passo avanti e uno indietro a ogni
            // giornata, fino all'inverno (S37i).
            if let bersaglio = bersaglioDellaSortita(gruppo) {
                if let comando = passo(gruppo, verso: bersaglio, evitando: minacce.subtracting([bersaglio])) {
                    return Scelta(compito: .sortita, comando: comando)
                }
                return Scelta(compito: .tiene, comando: tieni(gruppo))
            }

            // 5. L'OFFENSIVA: sul quartier generale del giocatore, con ciò che non serve al presidio.
            let soglia = vista.condotta.sogliaDifesaQuartierGenerale
            let minacciaInCasa = minacce.contains { griglia.distanza($0, qg) <= soglia }
            if grado.prendeLOffensiva, armati.count >= 2, !(minacciaInCasa && !nonInInferiorita) {
                if griglia.distanza(gruppo.posizione, qgNemico) == 1 {
                    let tenuto = presidiatoIlSuo || minacce.contains(qgNemico)
                    if !tenuto, let comando = vista.comandoDiMarcia(di: gruppo, a: qgNemico) {
                        return Scelta(compito: .offensiva, comando: comando)
                    }
                    if tenuto, grado.assalta, nonInInferiorita,
                       let comando = vista.comandoDiMarcia(di: gruppo, a: qgNemico) {
                        return Scelta(compito: .assalto, comando: comando)
                    }
                }
                // Il quartier generale del giocatore è tenuto, per ciò che ne sa, e l'ufficiale non lo assalta:
                // l'incursione non ha più oggetto, e il gruppo torna a coprire il proprio. Finché lo sa libero,
                // o non ne sa nulla, vi marcia.
                let loSaTenuto = presidiatoIlSuo || minacce.contains(qgNemico)
                if !loSaTenuto || (grado.assalta && nonInInferiorita) {
                    if let comando = passo(gruppo, verso: qgNemico, evitando: minacce.subtracting([qgNemico])) {
                        return Scelta(compito: .offensiva, comando: comando)
                    }
                    if griglia.distanza(gruppo.posizione, qgNemico) == 1 { return Scelta(compito: .tiene, comando: tieni(gruppo)) }
                }
            }

            // 6. LA COPERTURA: chi non ha un compito sta accanto al proprio quartier generale.
            if griglia.distanza(gruppo.posizione, qg) > s.valori.raggioDiCopertura,
               let comando = passo(gruppo, verso: qg, evitando: minacce, entrando: false) {
                return Scelta(compito: .copertura, comando: comando)
            }
            return Scelta(compito: .copertura, comando: tieni(gruppo))
        }

        /// Il bersaglio di una sortita di chi PRESIDIA: una formazione armata osservata nella casella
        /// accanto, quando è la sola minaccia entro la soglia di difesa — nessun'altra può entrare nel
        /// quartier generale mentre è fuori —, quando chi esce può rientrare entro le giornate della presa, e
        /// quando non si vede in inferiorità oppure sa il bersaglio senza provviste.
        func bersaglioDelPresidio(_ gruppo: Gruppo) -> Cella? {
            let soglia = vista.condotta.sogliaDifesaQuartierGenerale
            let vicine = minacce.filter { griglia.distanza($0, qg) <= soglia }
            guard vicine.count == 1, let bersaglio = vicine.first, viste.contains(bersaglio),
                  griglia.distanza(bersaglio, qg) == 1 else { return nil }
            guard nonInInferiorita || tagliata(bersaglio) else { return nil }
            let andata = vista.costoInGiorni(di: gruppo, a: bersaglio)
            let ritorno = MotoreCampagna.costoInGiorni(da: bersaglio, a: qg, volumeColonna: vista.volumi[gruppo.id] ?? 0,
                                                       mappa: vista.mappa, marcia: vista.marcia)
            guard andata <= s.giornatePerLaPresa, ritorno <= s.giornatePerLaPresa else { return nil }
            return bersaglio
        }

        /// LA SORTITA DI CHI PRESIDIA CONTRO CHI È SENZA PROVVISTE (incarico 39): una formazione armata che osserva
        /// nella casella accanto, senza provviste o in sosta di rifornimento, quando OGNI minaccia entro la soglia
        /// di difesa è nello stesso stato, quando chi esce è rifornito e può andare e tornare entro le giornate
        /// della presa. Non guarda l'inferiorità: è la fame dell'altro a pareggiare il conto. Fra più bersagli, il
        /// primo in ordine di lettura che si può raggiungere.
        func sortitaDelPresidio(_ gruppo: Gruppo) -> (esito: EsitoDellaSortita, comando: ComandoCampagna?) {
            guard grado.sortitaControChiESenzaProvviste == true else { return (.nonAmmessa, nil) }
            let accanto = viste.filter { griglia.distanza($0, qg) == 1 }.sorted()
            guard !accanto.isEmpty else { return (.nessunoInVista, nil) }
            let affamati = accanto.filter(s.senzaProvviste.contains)
            guard !affamati.isEmpty else { return (.tuttiSazi, nil) }
            guard gruppo.privazione == 0, !gruppo.deveRifornirsi else { return (.senzaProvviste, nil) }
            let soglia = vista.condotta.sogliaDifesaQuartierGenerale
            let altre = minacce.filter { griglia.distanza($0, qg) <= soglia && !(viste.contains($0) && s.senzaProvviste.contains($0)) }
            guard altre.count <= (grado.minacceSazieTollerate ?? 0) else { return (.altreMinacce, nil) }
            var primo = EsitoDellaSortita.troppoLontano
            for bersaglio in affamati {
                let andata = vista.costoInGiorni(di: gruppo, a: bersaglio)
                let ritorno = MotoreCampagna.costoInGiorni(da: bersaglio, a: qg, volumeColonna: vista.volumi[gruppo.id] ?? 0,
                                                           mappa: vista.mappa, marcia: vista.marcia)
                guard andata <= s.giornatePerLaPresa, ritorno <= s.giornatePerLaPresa else { continue }
                if let comando = vista.comandoDiMarcia(di: gruppo, a: bersaglio) { return (.nessuno, comando) }
                primo = .casellaSbarrata
            }
            return (primo, nil)
        }

        /// L'ASSEDIANTE di cui si occupa chi non presidia: fra le formazioni armate che osserva accanto al proprio
        /// quartier generale, quella che il gruppo raggiunge prima, entro le giornate della presa; a parità quella
        /// senza provviste, poi la prima in ordine di lettura. Nulla se l'ufficiale non fa sortite contro gli
        /// affamati, se il gruppo è lui stesso senza provviste, o se nessuno presidia il quartier generale.
        func assedianteVicino(_ gruppo: Gruppo) -> Cella? {
            guard grado.sortitaControChiESenzaProvviste == true, presidio != nil, gruppo.privazione == 0 else { return nil }
            var migliore: (casella: Cella, giornate: Int, sazio: Int)?
            for casella in viste.sorted() where griglia.distanza(casella, qg) == 1 {
                guard let giornate = giornate(di: gruppo, verso: casella, evitando: minacce.subtracting([casella]))[gruppo.posizione],
                      giornate <= s.giornatePerLaPresa else { continue }
                let sazio = s.senzaProvviste.contains(casella) ? 0 : 1
                if migliore.map({ (giornate, sazio) < ($0.giornate, $0.sazio) }) ?? true { migliore = (casella, giornate, sazio) }
            }
            return migliore?.casella
        }

        /// Il bersaglio di una sortita di chi NON presidia: fra le formazioni armate note o ricordate entro
        /// il raggio dell'ufficiale dal proprio quartier generale, quella che il gruppo raggiunge prima; a
        /// parità la prima in ordine di lettura. Nulla se non ce ne sono, o se l'ufficiale si vede in
        /// inferiorità.
        func bersaglioDellaSortita(_ gruppo: Gruppo) -> Cella? {
            var migliore: (casella: Cella, giornate: Int)?
            for casella in minacce.sorted() where griglia.distanza(casella, qg) <= grado.raggioSortita {
                guard nonInInferiorita else { continue }
                guard let giornate = giornate(di: gruppo, verso: casella,
                                              evitando: minacce.subtracting([casella]))[gruppo.posizione] else { continue }
                if migliore.map({ giornate < $0.giornate }) ?? true { migliore = (casella, giornate) }
            }
            return migliore?.casella
        }
    }
}

/// L'ufficiale di un fronte come lo conosce chi gli sta davanti: chi è, e la fama che ha (progetto d'insieme
/// §5.4). La fama è il gradino della sua propensione all'attacco, e dice che cosa aspettarsi dai suoi gruppi.
public struct UfficialeDelFronte: Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    public let fama: FamaDellUfficiale
    public init(identificatore: IdentificatoreDati, fama: FamaDellUfficiale) {
        self.identificatore = identificatore; self.fama = fama
    }
    /// La chiave del nome proprio dell'ufficiale, nel vocabolario.
    public var chiaveDelNome: String { Self.chiaveDelNome(identificatore) }
    public static func chiaveDelNome(_ identificatore: IdentificatoreDati) -> String { "ufficiale.nome." + identificatore }
}
