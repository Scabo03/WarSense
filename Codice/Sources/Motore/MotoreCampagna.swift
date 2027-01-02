import Foundation
import Dati

/// Le regole della campagna: validazione e applicazione dei comandi (05 §3.1).
/// Deterministico: stesso comando su stesso stato, stesso esito e stessi eventi
/// (00 §3.1). Nessun numero di gioco vive qui (00 §13.1).
public struct MotoreCampagna: Sendable {
    public let valori: ValoriDiGioco
    public let valoriCampagna: ValoriCampagna

    public init(valori: ValoriDiGioco, valoriCampagna: ValoriCampagna) {
        self.valori = valori
        self.valoriCampagna = valoriCampagna
    }

    /// Il motore per un fronte nato con quelle regole (incarico 44; RDA-275): uno nato prima dell'ottava edizione consuma i
    /// viveri, guarisce i feriti e ha davanti un avversario coi numeri di allora, fino alla fine.
    public init(per regole: RegoleDiCampagna?, valori: ValoriDiGioco, valoriCampagna: ValoriCampagna) {
        let diPrima = regole?.ottavaEdizione == false ? valoriCampagna.diPrima?.valori : nil
        self.init(valori: valori, valoriCampagna: diPrima ?? valoriCampagna)
    }

    // MARK: - Validazione (05 §3.1, §3.2)

    /// Nessuna mutazione: dice se il comando è ammissibile e, se non lo è, perché,
    /// con un motivo del vocabolario chiuso. Un solo percorso di codice produce sia
    /// il controllo sia l'annuncio, e i due non possono divergere (05 §3.2).
    public func valida(_ comando: ComandoCampagna, parte: Parte,
                       stato: StatoCampagna) -> EsitoValidazioneCampagna {
        // Il BLOCCO della campagna in sospeso (01 §6.3, §6.4, incarico 24): finché una battaglia
        // non è conclusa, in questa campagna nulla avanza — nessun movimento, nessuna azione, per
        // nessuna delle due parti. Ogni comando è respinto col MEDESIMO motivo, così che il
        // giocatore non debba ricostruirlo per tentativi (02 §6.5). È il primo controllo, prima di
        // ogni altro: nessun comando di campagna scavalca una battaglia in sospeso. L'apertura
        // della battaglia non passa di qui — non è un comando di campagna ma il passaggio di
        // schermata (01 §6.2). Il dirottamento dei superstiti (01 §6.9) non è costruito (S24c).
        // La campagna CONCLUSA (incarico 30, RDA-164): nulla vi avanza più, e ogni comando è respinto
        // col medesimo motivo. Precede ogni altro controllo, come il blocco qui sotto.
        if stato.conclusione != nil {
            return .nonValido(.campagnaConclusa)
        }
        if !stato.battaglieInSospeso.isEmpty {
            return .nonValido(.battagliaInSospeso)
        }
        // IL FRONTE BLOCCATO dallo scarto fra i calendari (01 §5.6.9.1; incarico 38): tutto vi resta fermo
        // finché i fronti rimasti indietro non lo raggiungono. Lo stesso motivo per ogni comando.
        if stato.eBloccato {
            return .nonValido(.fronteBloccato)
        }
        switch comando {
        case .marcia(let idGruppo, let destinazione, let giorni):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // Un gruppo che ha concluso la giornata non riceve ordini, e un gruppo
            // in marcia lunga ha concluso la giornata anche quando l'azione non è
            // spesa dal giocatore (01 §5.16.1): a distinguerlo serve
            // `haConclusoLaGiornata`. È l'invariante «un gruppo in marcia non riceve
            // mai un ordine» reso impossibile qui, non soltanto sorvegliato.
            guard !gruppo.haConclusoLaGiornata else { return .nonValido(.azioneGiaSpesa) }
            // Il taglio non paralizza ma toglie la marcia finché la sosta è dovuta
            // (01 §5.2.2.4): la sosta non si elude marciando (invariante).
            guard !gruppo.deveRifornirsi else { return .nonValido(.deveRifornirsi) }
            guard stato.griglia.contiene(destinazione) else { return .nonValido(.fuoriMappa) }
            guard stato.griglia.adiacenti(gruppo.posizione, destinazione) else {
                return .nonValido(.nonAdiacente)
            }
            // Ogni casella ospita al massimo una formazione della stessa parte
            // (01 §5.6.0.2). La casella di arrivo dev'essere libera ADESSO e non
            // già puntata da un'altra marcia in corso: due marce verso la stessa
            // casella si scontrerebbero alla risoluzione, e il gruppo in marcia
            // resta nella casella di partenza fino a compimento, sicché la sua
            // destinazione è prenotata quanto una casella occupata.
            guard stato.occupante(di: destinazione, parte: parte) == nil else {
                return .nonValido(.occupata)
            }
            guard !stato.gruppi.values.contains(where: {
                $0.parte == parte && $0.marcia?.destinazione == destinazione
            }) else {
                return .nonValido(.occupata)
            }
            // Il costo dichiarato dal comando dev'essere quello che i dati
            // prescrivono per quello scatto: un comando che ne porti un altro non
            // è un comando del gioco (01 §5.6.3.1, RDA-75).
            guard giorni == costoInGiorni(da: gruppo.posizione, a: destinazione,
                                          parte: parte, stato: stato) else {
                return .nonValido(.costoNonCoerente)
            }
            guard gruppo.categoria.eArmata || !eChiusa(destinazione, a: parte, stato: stato) else { return .nonValido(.fortezzaChiusa) }
            return .valido

        case .presidio(let idGruppo):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            guard !gruppo.haConclusoLaGiornata else { return .nonValido(.azioneGiaSpesa) }
            // Il PRIMO turno di sosta è dedicato al rifornimento (01 §5.2.2.4): con
            // due soste dovute solo la sosta con raccolta è ammessa; dal secondo turno
            // (una sosta dovuta) un'altra azione non di marcia, come il presidio, va bene.
            guard gruppo.sostaDovuta < 2 else { return .nonValido(.deveRifornirsi) }
            return .valido

        case .revocaMarcia(let idGruppo):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // La revoca si compie solo su una marcia in corso (01 §5.6.3.3). Non
            // controlla `azioneSpesa`: la revoca non è un'azione e si può compiere
            // in qualunque momento, anche nel giorno stesso dell'ordine.
            guard gruppo.inMarcia else { return .nonValido(.gruppoNonInMarcia) }
            return .valido

        case .divisione(let idGruppo, let repartiStaccati, let destinazione):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // L'inchiodamento si controlla PRIMA dell'azione spesa, così che il
            // giocatore senta «inchiodato» e non «azione già spesa» (01 §5.6.3.5).
            guard !gruppo.inMarcia else { return .nonValido(.gruppoInchiodato) }
            guard !gruppo.azioneSpesa else { return .nonValido(.azioneGiaSpesa) }
            // La divisione colloca il distaccamento con uno spostamento: come la marcia,
            // non si compie finché la sosta di rifornimento è dovuta (01 §5.2.2.4).
            guard !gruppo.deveRifornirsi else { return .nonValido(.deveRifornirsi) }
            guard stato.griglia.contiene(destinazione) else { return .nonValido(.fuoriMappa) }
            // Il distaccamento nasce in una casella ADIACENTE, mai in quella di origine
            // (01 §5.6.0.2): l'origine non è adiacente a sé, sicché il controllo di
            // adiacenza la esclude già.
            guard stato.griglia.adiacenti(gruppo.posizione, destinazione) else {
                return .nonValido(.nonAdiacente)
            }
            guard stato.occupante(di: destinazione, parte: parte) == nil,
                  !stato.gruppi.values.contains(where: {
                      $0.parte == parte && $0.marcia?.destinazione == destinazione }) else {
                return .nonValido(.occupata)
            }
            guard !eChiusa(destinazione, a: parte, stato: stato) else { return .nonValido(.fortezzaChiusa) }
            // Reparti interi, nessuna parte vuota (01 §5.6.0.2): indici distinti, tutti
            // esistenti, almeno uno staccato e almeno uno tenuto.
            let indici = Set(repartiStaccati)
            guard indici.count == repartiStaccati.count,
                  !indici.isEmpty, indici.count < gruppo.composizione.count,
                  indici.allSatisfy({ $0 >= 0 && $0 < gruppo.composizione.count }) else {
                return .nonValido(.divisioneImpropria)
            }
            // Ciascuna delle due parti deve poter combattere (incarico 42): un gruppo armato che non forma uno sciame
            // darebbe battaglie senza un colpo (S31j).
            if stato.sestaEdizione, gruppo.categoria.eArmata {
                let parti = Dictionary(grouping: gruppo.composizione.indices) { indici.contains($0) }.values.map { $0.map { gruppo.composizione[$0] } }
                guard parti.allSatisfy({ regoleDegliAssetti.schierabili($0) > 0 }) else { return .nonValido(.divisioneImpropria) }
            }
            // Il distaccamento ha bisogno di un nome dalla lista chiusa (01 §5.6.0.4).
            // Esaurita la lista, la divisione è rifiutata (S16).
            guard prossimoNomeLibero(stato) != nil else {
                return .nonValido(.nomiEsauriti)
            }
            return .valido

        case .riunione(let idGruppo, let idAltro):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte,
                  let altro = stato.gruppi[idAltro], altro.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            guard idGruppo != idAltro else { return .nonValido(.riunioneImpropria) }
            // La riunione non costa l'azione, ma un gruppo in marcia è inchiodato e non
            // può confluire (01 §5.6.3.5): l'inchiodamento vince sull'adiacenza.
            guard !gruppo.inMarcia, !altro.inMarcia else { return .nonValido(.gruppoInchiodato) }
            guard stato.griglia.adiacenti(gruppo.posizione, altro.posizione) else {
                return .nonValido(.nonAdiacente)
            }
            return .valido

        case .sostaConRaccolta(let idGruppo):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // La sosta con raccolta è un'azione (01 §5.6.8.1): la può ordinare un gruppo
            // che non ha concluso la giornata — un gruppo in marcia è inchiodato. Vale
            // sia per l'autonomia sia per la sosta imposta dal taglio (01 §5.6.5).
            guard !gruppo.haConclusoLaGiornata else { return .nonValido(.azioneGiaSpesa) }
            return .valido

        case .esplorazione(let idGruppo):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // Riservata alle formazioni di ricognizione (01 §5.6.8.1). Gli esploratori NON
            // sono soggetti al taglio (01 §5.15): nessun controllo di sosta li riguarda.
            guard gruppo.categoria.eRicognizione else { return .nonValido(.categoriaNonAmmessa) }
            guard !gruppo.haConclusoLaGiornata else { return .nonValido(.azioneGiaSpesa) }
            return .valido

        case .imboscata(let idGruppo):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // Riservata ai gruppi armati (01 §5.11, §5.6.8.1).
            guard gruppo.categoria.eArmata else { return .nonValido(.categoriaNonAmmessa) }
            guard !gruppo.haConclusoLaGiornata else { return .nonValido(.azioneGiaSpesa) }
            // Come il presidio: un gruppo tenuto fermo dal taglio (due soste) non si appòsta,
            // solo si rifornisce; dal secondo turno (una sosta) l'agguato va bene.
            guard gruppo.sostaDovuta < 2 else { return .nonValido(.deveRifornirsi) }
            return .valido

        case .sabotaggio(let idGruppo):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // Gruppi armati o esploratori, mai una formazione non armata (01 §5.10.2).
            guard !gruppo.categoria.eNonArmata else { return .nonValido(.categoriaNonAmmessa) }
            guard !gruppo.haConclusoLaGiornata else { return .nonValido(.azioneGiaSpesa) }
            guard gruppo.sostaDovuta < 2 else { return .nonValido(.deveRifornirsi) }
            // Serve una formazione non armata avversaria co-locata (01 §5.10, §6.1).
            guard bersaglioNonArmato(su: gruppo.posizione, parte: parte, stato: stato) != nil else {
                return .nonValido(.nessunBersaglio)
            }
            return .valido

        case .studioApprofondito(let idGruppo):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // Riservato alle formazioni di ricognizione (01 §5.10.2), esenti dal taglio.
            guard gruppo.categoria.eRicognizione else { return .nonValido(.categoriaNonAmmessa) }
            guard !gruppo.haConclusoLaGiornata else { return .nonValido(.azioneGiaSpesa) }
            guard bersaglioNonArmato(su: gruppo.posizione, parte: parte, stato: stato) != nil else {
                return .nonValido(.nessunBersaglio)
            }
            return .valido

        case .riordino(let idGruppo, let ripartizioni):
            guard let gruppo = stato.gruppi[idGruppo], gruppo.parte == parte else {
                return .nonValido(.gruppoIgnoto)
            }
            // Il riordino è un'azione da fermi (01 §5.6.0.6: «restare fermo … per riordinarsi»): come la
            // divisione, un gruppo in marcia è inchiodato e lo sente; e come il presidio, col primo turno
            // di sosta dovuto al rifornimento non si fa altro (01 §5.2.2.4).
            guard !gruppo.inMarcia else { return .nonValido(.gruppoInchiodato) }
            guard !gruppo.azioneSpesa else { return .nonValido(.azioneGiaSpesa) }
            guard gruppo.sostaDovuta < 2 else { return .nonValido(.deveRifornirsi) }
            guard riordinata(gruppo.composizione, ripartizioni) != nil else {
                return .nonValido(.riordinoImproprio)
            }
            return .valido

        case .marciaForzata(let idGruppo, let destinazione, let giorni):
            // Prima di tutto è una marcia, e vale per lei tutto ciò che vale per la marcia (01 §5.6.4).
            let marcia = valida(.marcia(gruppo: idGruppo, a: destinazione, giorni: giorni), parte: parte, stato: stato)
            guard marcia.eValido else { return marcia }
            guard giorni > 1, let tetto = tettoDelleMarceForzate(stato) else { return .nonValido(.nullaDaForzare) }
            guard stato.gruppi[idGruppo]!.turniMarciaForzata < tetto else { return .nonValido(.troppoStanco) }
            return .valido

        case .riposo(let idGruppo):
            let presidio = valida(.presidio(gruppo: idGruppo), parte: parte, stato: stato)
            guard presidio.eValido else { return presidio }
            guard stato.gruppi[idGruppo]!.turniMarciaForzata > 0 else { return .nonValido(.nonEStanco) }
            return .valido

        case .manutenzione(let idGruppo):
            let presidio = valida(.presidio(gruppo: idGruppo), parte: parte, stato: stato)
            guard presidio.eValido else { return presidio }
            let gruppo = stato.gruppi[idGruppo]!
            guard let macchine = statoDelleMacchine(di: gruppo, stato: stato), macchine != .efficienti else { return .nonValido(.macchineEfficienti) }
            guard macchine != .guaste || siRiparaQui(gruppo, stato: stato) else { return .nonValido(.siRiparaACasa) }
            return .valido

        case .rinforzo(let idGruppo):
            let presidio = valida(.presidio(gruppo: idGruppo), parte: parte, stato: stato)
            guard presidio.eValido else { return presidio }
            guard stato.gruppi[idGruppo]!.categoria.eArmata else { return .nonValido(.categoriaNonAmmessa) }
            guard stato.sestaEdizione, valori.combattimento.riparo != nil,
                  stato.gruppi[idGruppo]!.rinforzatoDal == nil else { return .nonValido(.giaRinforzata) }
            return .valido
        }
    }

    /// Quante marce forzate si possono fare prima di riposare, in questa campagna; nullo dove nessuno forza: nelle
    /// campagne nate prima della quinta edizione delle regole, e nei valori che non lo dichiarano.
    public func tettoDelleMarceForzate(_ stato: StatoCampagna) -> Int? {
        stato.quintaEdizione ? valoriCampagna.marcia.marceForzatePrimaDelRiposo : nil
    }

    // MARK: - Assetti e riordino (01 §4.7–§4.11; incarico 33)

    /// Le regole degli assetti, coi dati di questa partita.
    public var regoleDegliAssetti: RegoleDegliAssetti { RegoleDegliAssetti(valori.assetti) }

    /// I TOTALI di una composizione per specie (01 §4.9): i reparti della stessa specie sommati in uno,
    /// nell'ordine in cui compaiono. Il totale di una specie che era in un reparto solo conserva la
    /// ripartizione di quel reparto; quello che ne riunisce più d'uno si raggruppa da sé.
    public func totali(di composizione: [Reparto]) -> [Reparto] {
        regoleDegliAssetti.totali(di: composizione)
    }

    /// Gli sciami di una composizione, come multinsieme: specie e taglia, coi resti per specie. Due
    /// composizioni con gli stessi sciami e gli stessi resti scendono in battaglia identiche.
    private func sciamiFormati(_ composizione: [Reparto]) -> [String: Int] {
        let regole = regoleDegliAssetti
        var conto: [String: Int] = [:]
        for reparto in regole.totali(di: composizione) {
            let specie = [reparto.archetipo, reparto.miglioramento ?? "", reparto.leva.map(String.init) ?? ""].joined(separator: "|")
            for taglia in regole.effettiva(reparto) { conto[specie + "|" + String(taglia), default: 0] += 1 }
            conto[specie + "|resti", default: 0] += regole.resti(reparto)
        }
        return conto.filter { $0.value != 0 }
    }

    /// La composizione che il riordino dà, oppure nulla se non è ammesso: le ripartizioni devono essere
    /// tante quanti i totali per specie, ciascuna ammessa dagli assetti, e almeno uno sciame deve cambiare.
    /// È il solo luogo che lo decide: la validazione lo interroga e l'applicazione lo esegue.
    func riordinata(_ composizione: [Reparto], _ ripartizioni: [[Int]]) -> [Reparto]? {
        let regole = regoleDegliAssetti
        let totali = totali(di: composizione)
        guard ripartizioni.count == totali.count else { return nil }
        var nuova: [Reparto] = []
        for (reparto, ripartizione) in zip(totali, ripartizioni) {
            guard regole.ammessa(ripartizione, archetipo: reparto.archetipo, atomi: reparto.atomi) else { return nil }
            nuova.append(reparto.con(ripartizione: regole.canonica(ripartizione, archetipo: reparto.archetipo,
                                                                   atomi: reparto.atomi)))
        }
        return sciamiFormati(nuova) == sciamiFormati(composizione) ? nil : nuova
    }

    /// La formazione non armata AVVERSARIA co-locata con una casella, se c'è (01 §5.10, §6.1):
    /// il bersaglio del sabotaggio e dello studio approfondito, che agiscono sulla formazione
    /// non armata della parte OPPOSTA presente nella stessa casella per compresenza. Nil se la
    /// casella non ospita una formazione non armata avversaria.
    public func bersaglioNonArmato(su casella: Cella, parte: Parte,
                                   stato: StatoCampagna) -> Gruppo? {
        let avversa: Parte = parte == .giocatore ? .avversario : .giocatore
        guard let bersaglio = stato.occupante(di: casella, parte: avversa),
              bersaglio.categoria.eNonArmata else { return nil }
        return bersaglio
    }

    // MARK: - Volume della colonna (01 §5.6.0, §5.6.3, §3.4.4)

    /// Il volume complessivo di un gruppo: la somma, sui reparti, di atomi per
    /// `volume_per_atomo` dell'archetipo. È la STESSA grandezza del volume di
    /// battaglia (`MotoreBattaglia.volume(di sciame:)`, `atomi × volume_per_atomo`):
    /// 01 §3.4.4 la dichiara «unica e stabile per archetipo», e qui si legge lo
    /// stesso campo dell'archetipo. Non è mai un campo dello stato: derivarla dalla
    /// composizione rende impossibile che diverga da ciò che compone il gruppo
    /// (invariante «il volume è la somma di ciò che lo compone»). Gli archetipi sono
    /// noti per costruzione, perché la fabbrica respinge lo scenario che ne nomini
    /// uno ignoto; l'accesso forzato rispecchia `MotoreBattaglia`.
    public func volume(di gruppo: Gruppo) -> Int64 {
        gruppo.composizione.reduce(0) { somma, reparto in
            somma + Int64(reparto.atomi) * valori.archetipi[reparto.archetipo]!.volumePerAtomo
        }
    }

    // MARK: - Rifornimento: catena, taglio, zone (01 §5.2.2)

    /// Le caselle DIETRO la colonna (01 §5.2.2.2): le tre colonne centrate su quella
    /// occupata, prese sulla riga della colonna stessa e su quella immediatamente
    /// retrostante — retrostante DALLA PARTE DEL PROPRIO QUARTIER GENERALE. La
    /// direzione è ricavata dalla posizione REALE del quartier generale del gruppo, mai
    /// da un'assunzione sulla geometria della mappa né dall'allineamento dei due
    /// quartier generali (RDA-107). Le due condizioni di bordo cadono da sé filtrando
    /// le caselle inesistenti: sull'ultima riga verso il proprio quartier generale la
    /// riga retrostante non esiste e restano le sole caselle esistenti; su una colonna
    /// di bordo la fascia si restringe a due caselle anziché tre.
    public func caselleAlleSpalle(di gruppo: Gruppo, mappa: MappaCampagna) -> [Cella] {
        Self.caselleAlleSpalle(di: gruppo.posizione,
                               qg: mappa.quartierGenerale(di: gruppo.parte),
                               griglia: mappa.griglia)
    }

    /// La geometria PURA delle caselle alle spalle di una posizione, dato il proprio
    /// quartier generale (01 §5.2.2.2): dipende solo dalla griglia e da due caselle,
    /// mai dalle posizioni delle parti. Estratta perché la condotta dell'avversario
    /// possa ragionare sulle spalle di una formazione del giocatore che OSSERVA — la
    /// casella nota e il quartier generale del giocatore, entrambi geografia nota —
    /// senza accedere allo stato reale (incarico 18, RDA-114).
    public static func caselleAlleSpalle(di pos: Cella, qg: Cella,
                                         griglia: GrigliaCampagna) -> [Cella] {
        let passo = qg.riga == pos.riga ? 0 : (qg.riga > pos.riga ? 1 : -1)
        let righe = passo == 0 ? [pos.riga] : [pos.riga, pos.riga + passo]
        var caselle: [Cella] = []
        for r in righe {
            for c in [pos.colonna - 1, pos.colonna, pos.colonna + 1] {
                let cella = Cella(riga: r, colonna: c)
                if griglia.contiene(cella) { caselle.append(cella) }
            }
        }
        return caselle
    }

    /// Vero se la casella è in una ZONA di rifornimento (01 §5.2.2.6): la casella di
    /// una struttura o una delle otto che la circondano — le nove caselle del blocco
    /// tre per tre (distanza di Čebyšëv al più uno), diagonali comprese. La fortezza
    /// isolata rifornisce comunque, perché conta la prossimità e non il collegamento
    /// con la patria (01 §5.2.2.7): la regola non guarda chi possiede l'intorno.
    public func inZonaDiRifornimento(_ cella: Cella, stato: StatoCampagna) -> Bool {
        stato.struttureDiRifornimento.contains {
            max(abs($0.riga - cella.riga), abs($0.colonna - cella.colonna)) <= 1
        }
    }

    /// Le caselle occupate da forze OSTILI a una parte (01 §5.2.2.2): i gruppi della
    /// parte OPPOSTA, più — per il solo giocatore — le forze nemiche FERME dichiarate
    /// dallo scenario (dati minimi di verifica, incarico 16). È relativa alla parte e
    /// mai fissa su una sola (incarico 18, RDA-112): ciò che taglia il giocatore sono i
    /// gruppi avversari e le forze ferme, ciò che taglia l'avversario sono i gruppi del
    /// giocatore. La simmetria è voluta (01 §5.2.3, §5.9.1.8) e sostituisce l'uso
    /// diretto di `stato.forzeNemiche`, che presupponeva il giocatore come unica vittima.
    public func caselleOstili(a parte: Parte, stato: StatoCampagna) -> Set<Cella> {
        var celle = Set(stato.gruppi.values.lazy.filter { $0.parte != parte }.map(\.posizione))
        if parte == .giocatore { celle.formUnion(stato.forzeNemiche) }
        return celle
    }

    /// IL PROPRIO QUARTIER GENERALE RIFORNISCE CHI GLI STA ATTORNO (progetto d'insieme §7.2; incarico 37): è
    /// l'origine dei rifornimenti (01 §5.2.1), e chi sta sulla sua casella o in una delle otto attorno non
    /// resta senza viveri, come attorno a una fortezza (01 §5.2.2.6) — finché un gruppo armato dell'altra
    /// parte non lo occupa. Vale per le due parti, nelle campagne nate con la seconda edizione delle regole.
    public func nellaZonaDelProprioQuartierGenerale(_ gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        guard stato.secondaEdizione else { return false }
        return Self.nellaZonaDelQuartierGenerale(gruppo.posizione, di: gruppo.parte, stato: stato)
    }

    /// La geometria della zona: la casella del quartier generale di quella parte e le otto attorno, se
    /// nessun gruppo armato dell'altra parte lo occupa.
    public static func nellaZonaDelQuartierGenerale(_ casella: Cella, di parte: Parte, stato: StatoCampagna) -> Bool {
        let qg = stato.mappa.quartierGenerale(di: parte)
        guard max(abs(qg.riga - casella.riga), abs(qg.colonna - casella.colonna)) <= 1 else { return false }
        return !stato.quartierGeneraleOccupato(su: qg, da: parte.avversaria)
    }

    /// Vero se il gruppo è rifornito da una zona: una struttura, oppure il proprio quartier generale.
    public func rifornitoDaUnaZona(_ gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        inZonaDiRifornimento(gruppo.posizione, stato: stato) || nellaZonaDelProprioQuartierGenerale(gruppo, stato: stato)
            || rifornitoDallaFortezza(gruppo, stato: stato)
    }

    /// I VIVERI CHE VALGONO IN QUESTA CAMPAGNA (01 §5.6.5; progetto d'insieme §7.8; incarico 39; RDA-225): quelli
    /// dei valori, nelle campagne nate con la terza edizione delle regole. Nulli nelle altre, che proseguono
    /// con le regole con cui sono nate (00 §15): nessun gruppo vi consuma viveri.
    public func viveri(per stato: StatoCampagna) -> ValoriViveri? {
        stato.terzaEdizione ? valoriCampagna.viveri : nil
    }

    /// I GIORNI DI VIVERI CHE UN GRUPPO DI QUELLA PARTE PORTA quando lascia la portata dei propri rifornimenti:
    /// l'autonomia, uguale per tutti, più i giorni delle scorte che il regno del giocatore ha comprato (01
    /// §5.6.5.2; incarico 40; RDA-234). Il governo avversario non ne compra: è materia delle sue dottrine
    /// (progetto d'insieme, cantiere 6). Nulli dove i viveri non valgono.
    public func autonomia(di parte: Parte, stato: StatoCampagna) -> Int? {
        viveri(per: stato).map { $0.autonomia + (parte == .giocatore ? stato.scorte ?? 0 : stato.regole?.viveriAvversari ?? 0) }
    }

    /// LE SCORTE CHE IL REGNO HA COMPRATO A FRONTE APERTO (01 §5.6.5.2; incarico 40): da adesso chi lascia la
    /// portata dei rifornimenti ne ha i giorni. Senza effetto nelle campagne nate prima della quarta edizione.
    /// Vero se qualcosa è cambiato.
    @discardableResult
    public func imponi(scorte: Int?, a stato: inout StatoCampagna) -> Bool {
        guard stato.quartaEdizione, stato.conclusione == nil, stato.scorte != scorte else { return false }
        stato.scorte = scorte
        return true
    }

    /// LA PORTATA DELLA CATENA (incarico 39; RDA-225). La catena dei rifornimenti (01 §5.2.2) arriva alla
    /// propria metà della mappa — le righe più vicine al proprio quartier generale che a quello dell'altra
    /// parte (01 §5.2.1.1.1) — e alle zone di rifornimento, dovunque siano (01 §5.2.2.6). Vero se la casella è
    /// OLTRE: né nella propria metà né in una zona. Là un gruppo vive di ciò che porta. Falso sempre nelle
    /// campagne senza viveri, dove la catena arriva dovunque, com'era.
    public func oltreLaCatena(_ gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        guard viveri(per: stato) != nil, !gruppo.esenteDalTaglio else { return false }
        return !stato.mappa.nellaMeta(di: gruppo.parte, gruppo.posizione) && !rifornitoDaUnaZona(gruppo, stato: stato)
    }

    /// La geometria della portata della catena per una casella qualunque: serve a chi dichiara una
    /// destinazione prima di marciarvi (02 §9.2.2) e a chi ragiona sulle posizioni dell'altra parte.
    public func oltreLaCatena(_ casella: Cella, di parte: Parte, stato: StatoCampagna) -> Bool {
        guard viveri(per: stato) != nil else { return false }
        if stato.mappa.nellaMeta(di: parte, casella) || inZonaDiRifornimento(casella, stato: stato) { return false }
        return !(stato.secondaEdizione && Self.nellaZonaDelQuartierGenerale(casella, di: parte, stato: stato))
    }

    /// Vero se il rifornimento del gruppo è tagliato (01 §5.2.2.2): forze OSTILI alla
    /// sua parte in una delle caselle alle spalle. In una zona di rifornimento il taglio
    /// non produce effetto (01 §5.2.2.6): la zona vince sul taglio, e un gruppo in zona
    /// non risulta mai tagliato (invariante). Dalla terza edizione (incarico 39) non è tagliato nemmeno chi
    /// sta oltre la portata della catena: là non c'è una catena da tagliare, e il gruppo vive dei suoi viveri.
    public func rifornimentoTagliato(di gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        !oltreLaCatena(gruppo, stato: stato) && nemicoAlleSpalle(di: gruppo, stato: stato)
    }

    /// IL NEMICO ALLE SPALLE: forze ostili alla sua parte in una delle caselle alle spalle del gruppo, e
    /// nessuna zona di rifornimento a coprirlo. È la geometria del taglio (01 §5.2.2.2) a QUALUNQUE
    /// profondità, anche oltre la portata della catena, dove il taglio non toglie più viveri (incarico 39).
    /// Su di essa sta la regola del richiamo, che il titolare ha stabilito (01 §5.18.2): ci si ritira
    /// finché si può, e non quando si è già presi — dovunque si sia.
    public func nemicoAlleSpalle(di gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        guard !rifornitoDaUnaZona(gruppo, stato: stato) else { return false }
        let ostili = caselleOstili(a: gruppo.parte, stato: stato)
        return caselleAlleSpalle(di: gruppo, mappa: stato.mappa).contains(where: ostili.contains)
    }

    /// Lo stato di rifornimento del gruppo per il vocabolario chiuso (02 §4.4.5), con
    /// la precedenza fissa: sosta, poi zona, poi senza provviste, poi i viveri che restano a chi è oltre la
    /// portata della catena (incarico 39). Il gruppo RIFORNITO è la condizione ordinaria e restituisce nil,
    /// perché non si annuncia (02 §8.7).
    public func statoDiRifornimento(di gruppo: Gruppo, stato: StatoCampagna) -> StatoRifornimento? {
        if gruppo.sostaDovuta > 0 { return .inSosta(giorniDovuti: gruppo.sostaDovuta) }
        if rifornitoDaUnaZona(gruppo, stato: stato) { return .inZona }
        if gruppo.turniSenzaProvviste > 0 { return .senzaProvviste(giorno: gruppo.turniSenzaProvviste) }
        if let giorni = gruppo.viveri { return .viveri(giorni: giorni) }
        return nil
    }

    /// CIÒ CHE UNA MARCIA CAMBIA NEI RIFORNIMENTI DI UN GRUPPO (incarico 39): la casella di destinazione lo
    /// dichiara prima della conferma, quando il gruppo passerebbe la portata della propria catena (01 §5.6.3.5:
    /// il gioco dichiara la conseguenza prima, e non la lascia scoprire dopo). Chi ne esce porta i giorni di
    /// viveri della sua autonomia; chi vi rientra è di nuovo rifornito. Nullo se la marcia non cambia nulla,
    /// se il gruppo è un esploratore, o se la campagna non ha viveri.
    public enum PassaggioDellaCatena: Hashable, Sendable {
        case esce(giorniDiViveri: Int)
        case rientra
    }

    public func passaggioDellaCatena(di gruppo: Gruppo, verso casella: Cella, stato: StatoCampagna) -> PassaggioDellaCatena? {
        guard let autonomia = autonomia(di: gruppo.parte, stato: stato), !gruppo.esenteDalTaglio else { return nil }
        let ora = oltreLaCatena(gruppo, stato: stato)
        let poi = oltreLaCatena(casella, di: gruppo.parte, stato: stato)
        guard ora != poi else { return nil }
        return poi ? .esce(giorniDiViveri: gruppo.viveri ?? autonomia) : .rientra
    }

    // MARK: - Conoscenza incompleta (01 §5.3)

    /// Vero se la casella è OSSERVATA ORA da una parte: entro il raggio di osservazione
    /// (distanza ortogonale, 03 §4.8.2) da una delle sue formazioni. È la conoscenza
    /// corrente, derivata dalle posizioni; il ricordo che invecchia sta nello stato.
    public func osservata(_ cella: Cella, da parte: Parte, stato: StatoCampagna) -> Bool {
        if stato.siVedeDallaFortezza(cella, di: parte) { return true }
        let raggio = valoriCampagna.conoscenza.raggioOsservazione
        return stato.gruppi.values.contains {
            $0.parte == parte && stato.griglia.distanza($0.posizione, cella) <= raggio
        }
    }

    /// Le caselle che una parte osserva ora: l'insieme, per chi deve percorrerlo tutto
    /// (l'invecchiamento di fine giornata e i rotori). Deriva dalle posizioni.
    public func caselleOsservate(da parte: Parte, stato: StatoCampagna) -> Set<Cella> {
        let raggio = valoriCampagna.conoscenza.raggioOsservazione
        var viste = Set<Cella>()
        for gruppo in stato.gruppi.values where gruppo.parte == parte {
            let p = gruppo.posizione
            for dr in -raggio...raggio {
                for dc in -raggio...raggio where abs(dr) + abs(dc) <= raggio {
                    let cella = Cella(riga: p.riga + dr, colonna: p.colonna + dc)
                    if stato.griglia.contiene(cella) { viste.insert(cella) }
                }
            }
        }
        if stato.fortezze != nil { viste.formUnion(stato.griglia.tutteLeCaselle.filter { stato.siVedeDallaFortezza($0, di: parte) }) }
        return viste
    }

    /// Lo stato di conoscenza di una casella per una parte (01 §5.3): confermato se
    /// osservato ora, altrimenti derivato dal ricordo che invecchia. Il gioco non
    /// dichiara mai il falso — la mancanza di conoscenza è inesplorato, non menzogna
    /// (01 §12). Il presunto nasce solo dalla deduzione dell'itinerario (01 §5.10.1,
    /// blocco successivo) e non da qui.
    public func conoscenza(di cella: Cella, per parte: Parte, stato: StatoCampagna) -> StatoConoscenza {
        let soglia = valoriCampagna.conoscenza.sogliaConfermatoInAvvistato
        // L'OCCULTAMENTO dell'imboscata (01 §5.11.1, incarico 21): se nella casella c'è un gruppo
        // AVVERSARIO APPOSTATO che questa parte non ha ancora SCOPERTO con la ricognizione, la
        // parte NON può confermarla — un gruppo nascosto non si individua osservando (§5.11.1) — e
        // la sua conoscenza RETROCEDE al solo ricordo, mai a confermato. Non è un'eccezione alla
        // visibilità: è la conoscenza che retrocede. Il gioco non dichiara il falso: non annuncia
        // mai «vuoto» né «confermato», ma «avvistato» (notizia non più certa) o meno. Vale
        // simmetricamente per le due parti. La scoperta (imboscateScoperte) leva l'occultamento.
        let avversa: Parte = parte == .giocatore ? .avversario : .giocatore
        // CHI POSSIEDE UN QUARTIER GENERALE SA SEMPRE CHE È OCCUPATO (01 §5.18.3.3, incarico 32), anche
        // se nessuna sua formazione lo osserva e anche se l'occupante vi sta appostato: non deve
        // scoprire la caduta quando è già avvenuta.
        if stato.quartierGeneraleOccupato(su: cella, da: avversa) { return .confermato }
        let appostatoNascosto = stato.occupante(di: cella, parte: avversa).map { eNascosto($0, stato: stato) } == true
            && stato.imboscateScoperte[parte]?.contains(cella) != true
        if appostatoNascosto {
            let base = statoDalRicordo(di: cella, per: parte, stato: stato, soglia: soglia)
            // Un ricordo ancora fresco (confermato per età) retrocede al limite dell'avvistato: il
            // gruppo si è nascosto, sicché la certezza recente non vale più. Mai «vuoto», mai il falso.
            if case .confermato = base { return .avvistato(turni: soglia) }
            return base
        }
        if osservata(cella, da: parte, stato: stato) { return .confermato }
        return statoDalRicordo(di: cella, per: parte, stato: stato, soglia: soglia)
    }

    /// Lo stato di conoscenza dal solo RICORDO, senza l'osservazione corrente (01 §5.3): un ricordo
    /// reale — anche invecchiato in avvistato — prevale sulla deduzione, chi ha visto sa più di chi
    /// presume; il PRESUNTO (01 §5.10.1, RDA-110) interviene solo dove non c'è alcun ricordo.
    private func statoDalRicordo(di cella: Cella, per parte: Parte, stato: StatoCampagna,
                                 soglia: Int) -> StatoConoscenza {
        if let eta = stato.conoscenza[parte]?[cella] {
            return StatoConoscenza.da(eta: eta, sogliaConfermato: soglia)
        }
        if stato.presunti[parte]?.contains(cella) == true { return .presunto }
        return .inesplorato
    }

    /// L'invecchiamento e il decadimento della conoscenza (01 §5.6.11, §5.3): passo di
    /// fine giornata. Per ciascuna parte, ogni ricordo invecchia di un turno; poi le
    /// caselle osservate a fine giornata si riportano a zero, appena viste. Non produce
    /// eventi: ciò che il giocatore apprende passa dagli stati di conoscenza e dal
    /// registro, mai da un annuncio dell'invecchiamento (01 §5.6.11). Un ricordo non
    /// retrocede mai da confermato senza il passare del tempo (invariante).
    func invecchiaLaConoscenza(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        for parte in [Parte.giocatore, .avversario] {
            var memoria = stato.conoscenza[parte] ?? [:]
            for cella in memoria.keys { memoria[cella]! += 1 }
            for cella in caselleOsservate(da: parte, stato: stato) { memoria[cella] = 0 }
            stato.conoscenza[parte] = memoria
        }
        ricordaLeFormazioni(&stato)
        return []
    }

    /// Vero se l'avversario SA ORA dov'è quel gruppo del giocatore: lo osserva, e non è appostato senza essere
    /// stato scoperto (01 §5.11.1); oppure è il gruppo che gli occupa il quartier generale, che sa sempre
    /// (01 §5.18.3.3). È la sola porta da cui una posizione del giocatore arriva all'avversario.
    func notaAllAvversario(_ g: Gruppo, stato: StatoCampagna) -> Bool {
        notaAllAvversario(casella: g.posizione, nascosta: eNascosto(g, stato: stato), stato: stato)
    }

    private func notaAllAvversario(casella: Cella, nascosta: Bool, stato: StatoCampagna) -> Bool {
        let confermata = nascosta
            ? stato.imboscateScoperte[.avversario]?.contains(casella) == true
            : osservata(casella, da: .avversario, stato: stato)
        return confermata || stato.quartierGeneraleOccupato(su: casella, da: .giocatore)
    }

    // MARK: - Chi è nascosto, e la situazione su cui l'avversario decide (progetto d'insieme §7.4; incarico 41)

    /// Vero se il gruppo è NASCOSTO all'altra parte (01 §5.11.1): in agguato da una giornata precedente. Chi vi si
    /// mette oggi è ancora dov'era per chi decide sulla stessa giornata, e domani non lo è più. Nelle campagne nate
    /// prima della quinta edizione è nascosto chi ha oggi l'ordine, com'era.
    public func eNascosto(_ g: Gruppo, stato: StatoCampagna) -> Bool {
        // Chi sta sotto una fortezza nemica in funzione lo vedono da lassù (01 §5.14.5.2; incarico 42).
        if stato.siVedeDallaFortezza(g.posizione, di: g.parte.avversaria) { return false }
        return stato.quintaEdizione ? g.nascostoDal.map { $0 < stato.giorno } ?? false : g.ordineImboscata
    }

    /// Il gruppo com'è ora, nella forma di ciò che l'avversario ne può sapere.
    private func comEAdesso(_ g: Gruppo, stato: StatoCampagna) -> FormazioneAllApertura {
        FormazioneAllApertura(gruppo: g.id, casella: g.posizione, armata: g.categoria.eArmata,
                              nascosta: eNascosto(g, stato: stato), senzaProvviste: g.privazione > 0)
    }

    /// LE FORMAZIONI DEL GIOCATORE SU CUI L'AVVERSARIO DECIDE (RDA-239): quelle dell'apertura della giornata. Le
    /// posizioni non cambiano prima della chiusura; ciò che gli ordini di oggi hanno cambiato — chi si è staccato,
    /// chi si è riunito — si toglie e si rimette com'era.
    private func formazioniPerLAvversario(_ stato: StatoCampagna) -> [FormazioneAllApertura] {
        let riuniti = stato.riunitiOggi ?? []
        return riuniti + stato.gruppi(di: .giocatore).filter { g in
            g.distaccatoIl != stato.giorno && !riuniti.contains { $0.gruppo == g.id }
        }.map { comEAdesso($0, stato: stato) }
    }

    /// CHI SI NASCONDE E CHI SI MOSTRA, all'apertura della giornata nuova (RDA-239): chi ieri non ha avuto
    /// l'ordine d'agguato non è più nascosto; chi l'ha avuto lo è da adesso, o lo resta. Una scoperta degli
    /// esploratori vale finché chi è stato scoperto sta lì nascosto. Al giocatore si dice ciò che la sua mappa
    /// cambia: la formazione che vedeva e che non vede più, benché nessuno se ne sia andato; quella che
    /// ricompare. Gli eventi sono suoi soltanto, e soltanto per le caselle che osserva.
    private func aggiornaChiENascosto(_ stato: inout StatoCampagna, chiuso: Int) -> [EventoCampagna] {
        guard stato.quintaEdizione else { return [] }
        var eventi: [EventoCampagna] = []
        for id in stato.gruppi.keys.sorted() {
            let g = stato.gruppi[id]!
            guard let dal = g.nascostoDal else { continue }
            let eraNascosto = dal < chiuso
            let scoperto = stato.imboscateScoperte[g.parte.avversaria]?.contains(g.posizione) == true
            if !g.ordineImboscata { stato.gruppi[id]!.nascostoDal = nil }
            guard g.parte == .avversario, osservata(g.posizione, da: .giocatore, stato: stato),
                  !stato.siVedeDallaFortezza(g.posizione, di: .giocatore),
                  !stato.quartierGeneraleOccupato(su: g.posizione, da: .avversario),
                  stato.battagliaInSospeso(su: g.posizione) == nil else { continue }
            if !eraNascosto, g.ordineImboscata {
                eventi.append(.formazioneAvversariaNascosta(casella: g.posizione))
                annota(.formazioneAvversariaNascosta(casella: g.posizione), in: &stato)
            } else if eraNascosto, !g.ordineImboscata, !scoperto {
                eventi.append(.formazioneAvversariaAvvistata(casella: g.posizione))
                annota(.formazioneAvversariaAvvistata(casella: g.posizione), in: &stato)
            }
        }
        for parte in Parte.allCases {
            guard let scoperte = stato.imboscateScoperte[parte], !scoperte.isEmpty else { continue }
            let restano = scoperte.filter { stato.occupante(di: $0, parte: parte.avversaria)?.nascostoDal != nil }
            stato.imboscateScoperte[parte] = restano.isEmpty ? nil : restano
        }
        return eventi
    }

    /// LA MEMORIA DELLO STRATEGA (progetto d'insieme §5.3; incarico 37): passo di fine giornata, dentro la
    /// conoscenza. Ogni formazione del giocatore che l'avversario sa ora dov'è si ricorda lì, con la
    /// giornata; un ricordo la cui casella l'avversario osserva senza più trovarvi nessuno si cancella —
    /// sa che non c'è più —; e un ricordo più vecchio delle giornate dei valori si perde. Soltanto nelle
    /// campagne della seconda edizione, e soltanto se i valori dichiarano lo stratega.
    ///
    /// Il ricordo si prende DUE volte nella giornata: prima che le marce avanzino (`soloNota`), per ciò che
    /// l'avversario ha osservato mentre decideva — altrimenti un gruppo che vede una formazione e se ne
    /// allontana la dimenticherebbe nella stessa giornata in cui l'ha vista —, e a marce avanzate, quando si
    /// aggiorna ciò che ancora si osserva e si cancella ciò che non c'è più.
    func ricordaLeFormazioni(_ stato: inout StatoCampagna, soloNota: Bool = false) {
        guard stato.secondaEdizione, let stratega = valoriCampagna.stratega else { return }
        var ricordi = stato.ricordiAvversari ?? []
        let viste = soloNota ? [] : caselleOsservate(da: .avversario, stato: stato)
        var noti = Set<IdGruppo>()
        // Mentre decideva ha visto le formazioni dell'apertura; a marce avanzate, quelle di adesso.
        let formazioni = soloNota ? formazioniPerLAvversario(stato)
            : stato.gruppi(di: .giocatore).map { comEAdesso($0, stato: stato) }
        for f in formazioni where notaAllAvversario(casella: f.casella, nascosta: f.nascosta, stato: stato) {
            noti.insert(f.gruppo)
            let ricordo = RicordoDiFormazione(gruppo: f.gruppo, casella: f.casella, giorno: stato.giorno, armata: f.armata)
            if let posto = ricordi.firstIndex(where: { $0.gruppo == f.gruppo }) { ricordi[posto] = ricordo }
            else { ricordi.append(ricordo) }
        }
        if !soloNota {
            ricordi.removeAll { ricordo in
                if noti.contains(ricordo.gruppo) { return false }
                // La casella di chi si è nascosto dov'era non risulta vuota: non è più confermata (01 §5.11.1), e
                // il ricordo resta, finché invecchia (incarico 41).
                let nascostoLi = stato.quintaEdizione
                    && stato.gruppi[ricordo.gruppo].map { $0.posizione == ricordo.casella && $0.nascostoDal != nil } == true
                if viste.contains(ricordo.casella), !nascostoLi { return true }
                return stato.giorno - ricordo.giorno >= stratega.memoriaGiornate
            }
        }
        ricordi.sort { $0.gruppo < $1.gruppo }
        if !ricordi.isEmpty || stato.ricordiAvversari != nil { stato.ricordiAvversari = ricordi }
    }

    // MARK: - La vista ristretta dell'avversario (01 §5.6.11, §5.11.1, RDA-114)

    /// Costruisce la vista su cui decide l'avversario, proiettando lo stato reale
    /// attraverso la SUA conoscenza. È l'UNICO punto del programma in cui la condotta
    /// dell'avversario dipende dallo stato: qui si leggono le posizioni del giocatore, ma
    /// SOLTANTO per stabilire quali sono osservate ORA dall'avversario (entro il raggio
    /// di una sua formazione, cioè confermate per lui — 01 §5.3), e nella vista entra solo
    /// quell'insieme di caselle. Le posizioni che l'avversario non osserva non escono di
    /// qui: la condotta riceve la `VistaAvversario` e mai lo `StatoCampagna`, sicché non
    /// può decidere su ciò che non possiede (incarico 18, RDA-114). L'avversario decide
    /// sulla propria memoria e non sullo stato reale della mappa (01 §5.11.1).
    public func vistaAvversario(stato: StatoCampagna) -> VistaAvversario {
        let propri = stato.gruppi(di: .avversario)
        var volumi: [IdGruppo: Int64] = [:]
        for g in propri { volumi[g.id] = volume(di: g) }
        var note = Set<Cella>()
        var notiPerId = Set<IdGruppo>()
        var armateNote = Set<Cella>()
        for f in formazioniPerLAvversario(stato) {
            // Un gruppo del giocatore APPOSTATO resta occulto per l'avversario (01 §5.11.1,
            // incarico 21): non entra fra le note — l'avversario decide sulla propria conoscenza e
            // vi può cadere — finché i propri esploratori non lo SCOPRONO. Scoperto, l'avversario lo
            // tratta come ostacolo e ne sta alla larga (aggiramento). Un gruppo non appostato entra
            // fra le note appena l'avversario lo osserva, come sempre (incarico 18). Il proprio quartier
            // generale occupato lo sa sempre (01 §5.18.3.3), come il giocatore. Dalla quinta edizione (incarico
            // 41) le formazioni sono quelle dell'apertura della giornata: gli ordini che il giocatore vi ha dato
            // nessuno glieli rivela, e nessuno glieli nasconde (progetto d'insieme §7.4).
            if notaAllAvversario(casella: f.casella, nascosta: f.nascosta, stato: stato) {
                note.insert(f.casella)
                notiPerId.insert(f.gruppo)
                if f.armata { armateNote.insert(f.casella) }
            }
        }
        return VistaAvversario(mappa: stato.mappa, marcia: marcia(per: stato),
                               condotta: valoriCampagna.condotta,
                               gruppiPropri: propri, volumi: volumi,
                               formazioniGiocatoreNote: note, presa: presaNota(stato, armateNote: armateNote),
                               stratega: vistaDelloStratega(stato, notiPerId: notiPerId),
                               forzaLaMarcia: tettoDelleMarceForzate(stato) != nil,
                               rinforza: stato.sestaEdizione && valori.combattimento.riparo != nil,
                               daRiparare: Set(stato.gruppi(di: .avversario).filter { valida(.manutenzione(gruppo: $0.id), parte: .avversario, stato: stato).eValido }.map(\.id)),
                               fortezze: fortezzeNote(stato))
    }

    /// L'UFFICIALE CHE COMANDA IL FRONTE AVVERSARIO, con la fama che gli viene dalla propensione all'attacco
    /// (progetto d'insieme §5.4; incarico 37). Nullo se la campagna non è della seconda edizione, se i valori
    /// non dichiarano lo stratega, o se il fronte non ha un ufficiale noto.
    public func ufficialeDelFronte(_ stato: StatoCampagna) -> UfficialeDelFronte? {
        guard let regole = stato.regole, regole.secondaEdizione, let stratega = valoriCampagna.stratega,
              let id = regole.ufficiale, let ufficiale = valori.ufficiali[id] else { return nil }
        return UfficialeDelFronte(identificatore: id, fama: stratega.fama(per: ufficiale.propensioneAttacco))
    }

    /// CIÒ CHE LO STRATEGA DI FRONTE RICEVE in più della vista (progetto d'insieme §5.3, §8.2; incarico 37):
    /// l'ufficiale del fronte coi suoi valori, la giornata, le giornate della presa, e i RICORDI — le
    /// formazioni ARMATE del giocatore che l'avversario non osserva ora ma ha osservato, con le giornate
    /// passate da allora. Nulla se la campagna non è della seconda edizione, se i valori non dichiarano lo
    /// stratega, o se il fronte non ha un ufficiale noto: allora decide la condotta a pesi.
    func vistaDelloStratega(_ stato: StatoCampagna, notiPerId: Set<IdGruppo>) -> VistaAvversario.Stratega? {
        guard let regole = stato.regole, regole.secondaEdizione, let valoriStratega = valoriCampagna.stratega,
              let id = regole.ufficiale, let ufficiale = valori.ufficiali[id] else { return nil }
        var ricordate: [Cella: Int] = [:]
        for ricordo in stato.ricordiAvversari ?? [] where ricordo.armata && !notiPerId.contains(ricordo.gruppo) {
            let eta = max(1, stato.giorno - ricordo.giorno)
            ricordate[ricordo.casella] = min(ricordate[ricordo.casella] ?? eta, eta)
        }
        let prossimoArrivo = (stato.arriviInAttesa ?? []).filter { $0.diChi == .avversario && $0.categoria.eArmata }
            .map { max(0, $0.giorno - stato.giorno) }.min()
        // Le caselle attorno al quartier generale del giocatore in cui chi sta è rifornito comunque (§7.2):
        // geografia e regola pubblica, più ciò che l'avversario sa del proprio occupare quel quartier generale.
        let qgGiocatore = stato.mappa.quartierGenerale(di: .giocatore)
        let zonaAttiva = !stato.quartierGeneraleOccupato(su: qgGiocatore, da: .avversario)
        // CHI È SENZA PROVVISTE SI VEDE (incarico 39; RDA-227): delle formazioni armate del giocatore che
        // l'avversario sa ora dove sono, quelle in privazione. Soltanto dove valgono i viveri.
        var affamate = Set<Cella>()
        if viveri(per: stato) != nil {
            for f in formazioniPerLAvversario(stato) where f.armata && f.senzaProvviste && notiPerId.contains(f.gruppo) {
                affamate.insert(f.casella)
            }
        }
        return VistaAvversario.Stratega(valori: valoriStratega, ufficiale: ufficiale, giorno: stato.giorno,
                                        giornatePerLaPresa: regole.giornatePerLaPresa, ricordate: ricordate,
                                        giornateAlProssimoArrivo: prossimoArrivo,
                                        zonaDelQuartierGeneraleNemicoAttiva: zonaAttiva,
                                        offensiva: regole.attaccante == .avversario,
                                        senzaProvviste: affamate)
    }

    /// Ciò che l'avversario sa delle fortezze (01 §5.14.3; incarico 42): dove sono, se sono prese, se vi è una guarnigione.
    /// Vale per le due parti, come la regola: `chi` è la parte che guarda.
    public func fortezzeNote(_ stato: StatoCampagna, a chi: Parte = .avversario) -> VistaAvversario.Fortezze? {
        guard stato.sestaEdizione, let fortezze = stato.fortezze, !fortezze.isEmpty, let regole = stato.regole else { return nil }
        let sua = fortezze.first { $0.parte == chi.avversaria && !stato.ePresa($0) }
        let propria = fortezze.first { $0.parte == chi && !stato.ePresa($0) }
        let occupata = propria.flatMap { f -> VistaAvversario.Fortezze.Occupata? in
            guard stato.quartierGeneraleOccupato(su: f.casella, da: chi.avversaria) else { return nil }
            return .init(casella: f.casella, mancano: (f.giornatePerLaPresa ?? regole.giornatePerLaPresa) + 1 - (stato.occupazione(di: f.casella).map { $0.giornate + 1 } ?? 0))
        }
        return VistaAvversario.Fortezze(delGiocatore: sua?.casella, presidiata: sua.map(stato.haLaGuarnigione) ?? false,
                                        propria: occupata == nil ? propria?.casella : nil, propriaOccupata: occupata)
    }

    /// Ciò che l'avversario sa della presa dei quartieri generali (01 §5.18.3): il proprio occupato, e il
    /// conteggio della propria occupazione. Nulla se la campagna non dichiara la regola.
    private func presaNota(_ stato: StatoCampagna, armateNote: Set<Cella>) -> VistaAvversario.Presa? {
        guard let regole = stato.regole else { return nil }
        // Chiusure che mancano alla caduta: quelle della regola meno le giornate già contate, e una in più
        // se chi vi sta non ha ancora cominciato a occuparla, perché comincerà alla prossima chiusura.
        func mancano(_ casella: Cella, _ occupante: Parte) -> Int? {
            guard stato.quartierGeneraleOccupato(su: casella, da: occupante) else { return nil }
            let servono = stato.giornatePerLaPresa(di: casella) ?? regole.giornatePerLaPresa
            guard let occupazione = stato.occupazione(di: casella) else { return servono + 1 }
            return servono - occupazione.giornate
        }
        return VistaAvversario.Presa(
            mancanoAlGiocatore: mancano(stato.mappa.quartierGenerale(di: .avversario), .giocatore),
            mancanoAllAvversario: mancano(fortezzeNote(stato)?.delGiocatore ?? stato.mappa.quartierGenerale(di: .giocatore), .avversario),
            armateNote: armateNote)
    }

    /// Proietta una sequenza di eventi PER IL GIOCATORE (01 §5.6.11): passano gli eventi
    /// dei suoi gruppi, i confini di giornata e gli avvistamenti (già filtrati a monte
    /// dall'osservazione); gli eventi dei gruppi AVVERSARI — ordini, conferme, il loro
    /// rifornimento — non passano, o il giocatore apprenderebbe le mosse avversarie per
    /// una via diversa dalla conoscenza e dal registro. È l'ultima difesa, oltre alla
    /// soppressione già operata nelle risoluzioni: la Sessione vi passa tutti gli eventi
    /// del turno prima di consegnarli alla Presentazione.
    public func proiettaPerIlGiocatore(_ eventi: [EventoCampagna],
                                       stato: StatoCampagna) -> [EventoCampagna] {
        func diGiocatore(_ id: IdGruppo) -> Bool { stato.gruppi[id]?.parte == .giocatore }
        return eventi.filter { evento in
            switch evento {
            case .giornataChiusa, .giornataAperta, .formazioneAvversariaAvvistata, .formazioneAvversariaNascosta,
                 .mossaAvversariaOsservata,
                 .imboscataScattata, .direzioneDedotta,
                 .battagliaInnescata, .battagliaConclusa,
                 .stagioneCambiata, .tempoCambiato, .campagnaConclusa, .arrivoDallaPatria,
                 .quartierGeneraleOccupato, .occupazioneProsegue, .occupazioneInterrotta,
                 .quartierGeneralePreso, .fortezza:
                // Confini di giornata, avvistamenti, scatti d'imboscata (sempre fra parti
                // opposte, il giocatore è parte) e deduzioni (prodotte solo per lui). Le
                // battaglie innescate e concluse coinvolgono sempre il giocatore: si consegnano.
                // Gli arrivi dalla patria sono soltanto suoi (incarico 31). L'occupazione di un quartier
                // generale riguarda sempre entrambe le parti (01 §5.18.3.3).
                return true
            case .marciaOrdinata(let g, _, _, _, _), .presidioOrdinato(let g, _, _),
                 .marciaRevocata(let g, _, _, _), .marciaCompiuta(let g, _, _, _),
                 .gruppoDiviso(let g, _, _, _, _), .gruppiRiuniti(let g, _, _, _),
                 .rifornimentoInterrotto(let g, _, _), .sostaDiRifornimento(let g, _, _),
                 .rifornimentoRipreso(let g, _, _), .viveri(let g, _, _, _, _),
                 .imboscataOrdinata(let g, _, _), .sabotaggioCompiuto(let g, _, _, _),
                 .studioCompiuto(let g, _, _), .assettiRiordinati(let g, _, _, _, _),
                 .marciaForzataOrdinata(let g, _, _, _, _), .riposoOrdinato(let g, _, _), .rinforzoOrdinato(let g, _, _),
                 .manutenzioneOrdinata(let g, _, _), .macchinePeggiorate(let g, _, _, _):
                return diGiocatore(g)
            case .superstitiRientrati:
                // Il ritorno in patria dei superstiti segue una battaglia, di cui il giocatore è sempre parte
                // (incarico 34): si consegna anche quello dei superstiti avversari, perché un gruppo che il
                // giocatore aveva davanti non sparisca in silenzio.
                return true
            case .esplorazioneCompiuta(let p, _, _, _, _), .imboscataScoperta(let p, _):
                // L'esplorazione (il gruppo può essere stato rimosso, esito perduti) e la scoperta
                // di un'imboscata si consegnano guardando la PARTE: solo le proprie scoperte
                // raggiungono il giocatore, mai quelle dell'avversario (01 §5.11.1).
                return p == .giocatore
            }
        }
    }

    // MARK: - Costo in giorni dello scatto (01 §5.6.3.1, §5.6.3.2)

    /// I giorni necessari a entrare nella casella di arrivo venendo da quella di
    /// partenza. È UNA SOLA grandezza, come 01 §5.6.3.2 impone: vi confluiscono, per
    /// somma e senza regole separate che si sommino in modo opaco, il costo base, la
    /// natura della casella di partenza e quella di arrivo con pesi distinti, il tipo
    /// di strada della casella di arrivo, il costo fisso della strettoia e il VOLUME
    /// della colonna (quinto fattore di 01 §5.6.3.2). Il volume è quello del gruppo
    /// che occupa la casella di partenza — la colonna che marcia — letto dallo stato,
    /// senza spostare il punto di calcolo (RDA-75, `impatto-marcia-lunga.md` §1 ora
    /// superato): una colonna più voluminosa è più lunga e percorre meno strada in
    /// una giornata (01 §5.6.3), sicché il suo contributo è POSITIVO e cresce col
    /// volume. Se la casella di partenza non ha occupante il contributo è nullo: il
    /// costo esiste anche per una casella libera (anteprime, banco). Il costo non
    /// scende mai sotto uno, che 00 §13.6 fissa per impedire lo scatto gratuito.
    ///
    /// Il volume è quello del gruppo che marcia, cioè l'occupante di `partenza` DELLA
    /// PARTE indicata: con la compresenza (01 §6.1) una casella può ospitare un gruppo
    /// per parte, e la colonna che marcia è la propria. `parte` ha per difetto il
    /// giocatore, il caso ordinario e l'unico esercitato dalle prove; la validazione,
    /// l'applicazione e la vista passano la parte reale, sicché l'avversario paga il
    /// proprio volume e non quello del giocatore (incarico 18, RDA-112: rimosso il
    /// fisso `.giocatore` che era l'unica asimmetria del costo).
    public func costoInGiorni(da partenza: Cella, a arrivo: Cella,
                              parte: Parte = .giocatore, stato: StatoCampagna) -> Int {
        let volumeColonna = stato.occupante(di: partenza, parte: parte).map(volume(di:)) ?? 0
        return Self.costoInGiorni(da: partenza, a: arrivo, volumeColonna: volumeColonna,
                                  mappa: stato.mappa, marcia: marcia(per: stato))
    }

    /// I valori della marcia CHE VALGONO PER QUESTA CAMPAGNA: una campagna prosegue con le regole con cui è
    /// nata, e il passo delle colonne è una di quelle (progetto d'insieme §7.3; incarico 37). Chiunque calcoli
    /// un costo di marcia su uno stato passa di qui, sicché il motore, la vista e le condotte contano gli
    /// stessi giorni.
    public func marcia(per stato: StatoCampagna) -> ValoriMarcia {
        // Mentre piove, coi giorni che la pioggia aggiunge (03 §4.11.1; incarico 41): uno scatto ordinato oggi li
        // paga; una marcia già in corso ha il costo del giorno in cui è cominciata.
        if stato.meteo?.piove == true { return valoriCampagna.marciaSottoLaPioggia }
        return stato.secondaEdizione ? valoriCampagna.marcia : valoriCampagna.marcia.dellaPrimaEdizione
    }

    /// Il nucleo PURO del costo in giorni (01 §5.6.3.2): funzione soltanto della
    /// geometria della mappa (terreno, strada, strettoia, tutti PUBBLICI) e del VOLUME
    /// della colonna che marcia. Non tocca le posizioni di alcuna parte, sicché la vista
    /// dell'avversario può calcolare i propri costi senza accedere allo stato reale
    /// (incarico 18, RDA-114): è il punto in cui il costo cessa di dipendere dallo stato.
    public static func costoInGiorni(da partenza: Cella, a arrivo: Cella,
                                     volumeColonna: Int64, mappa: MappaCampagna,
                                     marcia m: ValoriMarcia) -> Int {
        var costo = m.costoGiorniBase
        costo += m.pesoTerrenoPartenza[mappa.terreno(di: partenza).rawValue] ?? 0
        costo += m.pesoTerrenoArrivo[mappa.terreno(di: arrivo).rawValue] ?? 0
        costo += m.pesoStradaArrivo[mappa.strada(di: arrivo).rawValue] ?? 0
        if mappa.strettoia == arrivo { costo += m.costoStrettoia }
        // Il volume entra sulla MEDESIMA grandezza, per somma: giorni aggiuntivi pari
        // al volume diviso la soglia (troncamento). Formula nel codice, coefficiente
        // nei dati (00 §13.1): la soglia è provvisoria. Il contributo è monotòno nel
        // volume e nullo per una colonna leggera sotto la soglia.
        costo += Int(volumeColonna / Int64(m.sogliaVolumePerGiornoAggiuntivo))
        return max(1, costo)
    }

    /// La posizione dell'avanzamento visivo, fra le `posizioni_visive` disposte a
    /// quadrato dentro la casella (01 §5.6.3.4): DERIVATA per troncamento dalla
    /// proporzione fra giorni compiuti e giorni totali, mai una grandezza autonoma.
    /// Chi ascolta riceve i giorni; questa è la sola grandezza che chi vede riceve,
    /// e non può divergere dai giorni perché è una funzione pura di essi. Restituisce
    /// un indice in `0 ..< posizioni_visive` per una marcia in corso.
    public func avanzamentoVisivo(giorniCompiuti: Int, giorniTotali: Int) -> Int {
        guard giorniTotali > 0 else { return 0 }
        return (giorniCompiuti * valoriCampagna.marcia.posizioniVisive) / giorniTotali
    }

    // MARK: - Applicazione (05 §3.1)

    /// Applica soltanto comandi validi: la validazione è rieseguita internamente e
    /// un comando non valido è un errore di programmazione, non un caso d'uso.
    public func applica(_ comando: ComandoCampagna, parte: Parte,
                        stato: StatoCampagna) -> (StatoCampagna, [EventoCampagna]) {
        precondition(valida(comando, parte: parte, stato: stato).eValido,
                     "comando.di.campagna.non.valido.applicato")
        var nuovo = stato
        var eventi: [EventoCampagna] = []

        switch comando {
        case .marcia(let idGruppo, let destinazione, let giorni):
            let partenza = nuovo.gruppi[idGruppo]!.posizione
            let nome = nuovo.gruppi[idGruppo]!.nome
            // La marcia REGISTRA un ordine e spende l'azione, ma NON muove il gruppo:
            // con il costo maggiore di uno il movimento matura alla risoluzione di
            // fine giornata (01 §5.6.3.3). Con costo uno matura alla chiusura della
            // stessa giornata, ma passa comunque per la marcia in corso, sicché un
            // solo percorso vale per ogni durata.
            nuovo.gruppi[idGruppo]!.marcia = MarciaInCorso(destinazione: destinazione,
                                                           giorniTotali: giorni, giorniCompiuti: 0)
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            // L'evento fa l'annuncio immediato della conferma dell'ordine, che il
            // giocatore ascolta; NON entra nel registro. L'ordine di marcia è deciso
            // dal giocatore, e il registro annota i fatti che il giocatore NON ha
            // deciso (01 §5.17.1, ripristinato dalla correzione del titolare, RDA-104):
            // la deroga di RDA-72/RDA-101 (S8) è superata, perché il fatto non deciso
            // — l'arrivo — ora esiste.
            eventi.append(.marciaOrdinata(gruppo: idGruppo, nome: nome,
                                          da: partenza, a: destinazione, giorni: giorni))

        case .presidio(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            // Come la marcia: l'evento annuncia, il registro non annota un ordine.
            eventi.append(.presidioOrdinato(gruppo: idGruppo, nome: gruppo.nome,
                                            casella: gruppo.posizione))

        case .revocaMarcia(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            let giorniPersi = gruppo.marcia!.giorniCompiuti
            let casella = gruppo.posizione
            // La revoca cancella la marcia e con essa i giorni spesi; il gruppo resta
            // nella casella di partenza (01 §5.6.3.3). Non restituisce la giornata:
            // il gruppo l'ha già spesa con l'ordine di marcia e non compie altro
            // (decisione del titolare, RDA-100). `azioneSpesa` a vero lo dichiara.
            nuovo.gruppi[idGruppo]!.marcia = nil
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            eventi.append(.marciaRevocata(gruppo: idGruppo, nome: gruppo.nome,
                                          casella: casella, giorniPersi: giorniPersi))
            // La revoca del GIOCATORE resta nel registro per volontà del titolare
            // (RDA-104); quella dell'avversario — che la condotta non compie, ma la
            // validazione ammette per simmetria — non vi entra, o il registro darebbe al
            // giocatore un ordine avversario che la sua conoscenza non gli ha dato.
            if parte == .giocatore {
                annota(.marciaRevocata(gruppo: gruppo.nome, casella: casella), in: &nuovo)
            }

        case .divisione(let idGruppo, let repartiStaccati, let destinazione):
            let origine = nuovo.gruppi[idGruppo]!
            let staccati = Set(repartiStaccati)
            // Reparti tenuti e staccati per indice: la divisione lavora su reparti
            // INTERI, e la somma delle due parti eguaglia il gruppo di prima (invariante
            // `divisione_non_conserva`). L'ordine dei reparti tenuti si conserva.
            var tenuti: [Reparto] = []
            var distacco: [Reparto] = []
            for (indice, reparto) in origine.composizione.enumerated() {
                if staccati.contains(indice) { distacco.append(reparto) } else { tenuti.append(reparto) }
            }
            // Il gruppo di origine conserva id, nome e casella; spende l'azione (la
            // divisione COSTA la giornata, 01 §5.6.0.2) e perde i reparti staccati.
            nuovo.gruppi[idGruppo]!.composizione = tenuti
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            // Il distaccamento: id e nome nuovi dalla lista chiusa (i nomi non si
            // riusano). Nasce nella casella adiacente AVENDO GIÀ AGITO, perché il
            // collocamento è uno spostamento (01 §5.6.0.2); mai in marcia.
            let idNuovo = IdGruppo(nuovo.prossimoIdGruppo)
            let libero = prossimoNomeLibero(nuovo)!
            let nomeNuovo = libero.nome
            nuovo.gruppi[idNuovo] = Gruppo(id: idNuovo, parte: parte, nome: nomeNuovo,
                                           posizione: destinazione, composizione: distacco,
                                           azioneSpesa: true, marcia: nil)
            // Dalla terza edizione (incarico 39) il distaccamento porta con sé la fame e i viveri del gruppo
            // da cui si stacca: dividersi non rifornisce nessuno, e da quando la privazione pesa in battaglia
            // staccare un reparto alla vigilia dello scontro lo avrebbe mandato a combattere sazio.
            if nuovo.terzaEdizione {
                nuovo.gruppi[idNuovo]!.turniSenzaProvviste = origine.turniSenzaProvviste
                nuovo.gruppi[idNuovo]!.sostaDovuta = origine.sostaDovuta
                nuovo.gruppi[idNuovo]!.viveri = origine.viveri
            }
            macchineDopoLaDivisione(&nuovo, origine: origine, nuovo: idNuovo)
            nuovo.gruppi[idNuovo]!.turniMarciaForzata = origine.turniMarciaForzata // chi si stacca è stanco quanto lui
            // Oggi l'avversario non sa ancora che c'è (incarico 41).
            if nuovo.quintaEdizione, parte == .giocatore { nuovo.gruppi[idNuovo]!.distaccatoIl = nuovo.giorno }
            nuovo.prossimoIdGruppo += 1
            nuovo.prossimoIndiceNome = libero.indice + 1
            // Fatto DECISO dal giocatore: l'evento annuncia, il registro non annota.
            eventi.append(.gruppoDiviso(gruppo: idGruppo, nome: origine.nome,
                                        distaccamento: idNuovo, nomeDistaccamento: nomeNuovo,
                                        a: destinazione))

        case .riunione(let idGruppo, let idAltro):
            let a = nuovo.gruppi[idGruppo]!, b = nuovo.gruppi[idAltro]!
            // Il MAGGIORE dei due conserva nome, id e casella; a parità di volume vince
            // l'id minore, cioè il più antico (01 §5.6.0.4). L'altro è assorbito e
            // sparisce, e il suo nome non si riusa.
            let aMaggiore: Bool = {
                let va = volume(di: a), vb = volume(di: b)
                return va != vb ? va > vb : a.id < b.id
            }()
            let maggiore = aMaggiore ? a : b
            let assorbito = aMaggiore ? b : a
            // Il risultante si considera avere già agito se ALMENO UNO dei due lo era
            // (01 §5.6.0.3): la riunione non è un'azione, ma non deve regalare una
            // giornata a chi l'aveva spesa. La composizione è l'unione, il maggiore
            // per primo. Nessuno dei due è in marcia (la validazione lo esclude).
            nuovo.gruppi.removeValue(forKey: assorbito.id)
            nuovo.gruppi[maggiore.id]!.composizione = maggiore.composizione + assorbito.composizione
            nuovo.gruppi[maggiore.id]!.azioneSpesa = a.azioneSpesa || b.azioneSpesa
            // Oggi l'avversario li sa ancora dov'erano, tutti e due (incarico 41); chi si è staccato oggi non lo sa.
            if nuovo.quintaEdizione, parte == .giocatore {
                let gia = Set((nuovo.riunitiOggi ?? []).map(\.gruppo))
                nuovo.riunitiOggi = (nuovo.riunitiOggi ?? []) + [a, b].sorted { $0.id < $1.id }
                    .filter { $0.distaccatoIl != nuovo.giorno && !gia.contains($0.id) }
                    .map { comEAdesso($0, stato: stato) }
                if nuovo.riunitiOggi?.isEmpty == true { nuovo.riunitiOggi = nil }
            }
            // Resta nascosto soltanto chi nasce da due gruppi nascosti: l'altro lo si vedeva arrivare (incarico 41).
            if a.nascostoDal == nil || b.nascostoDal == nil { nuovo.gruppi[maggiore.id]!.nascostoDal = nil }
            macchineDopoLaRiunione(&nuovo, a, b, risultante: maggiore.id)
            nuovo.gruppi[maggiore.id]!.turniMarciaForzata = max(a.turniMarciaForzata, b.turniMarciaForzata)
            // Dalla terza edizione (incarico 39) chi si riunisce mette in comune la fame: il gruppo che ne
            // risulta ha la privazione, la sosta dovuta e i viveri del peggio messo dei due. Riunirsi non
            // rifornisce nessuno.
            if nuovo.terzaEdizione {
                nuovo.gruppi[maggiore.id]!.turniSenzaProvviste = max(a.turniSenzaProvviste, b.turniSenzaProvviste)
                nuovo.gruppi[maggiore.id]!.sostaDovuta = max(a.sostaDovuta, b.sostaDovuta)
                nuovo.gruppi[maggiore.id]!.viveri = [a.viveri, b.viveri].compactMap { $0 }.min()
            }
            eventi.append(.gruppiRiuniti(risultante: maggiore.id, nome: maggiore.nome,
                                         assorbito: assorbito.id, casella: maggiore.posizione))
            // Se il gruppo confluito altrove occupava un quartier generale, l'ha lasciato (01 §5.18.3.2).
            eventi.append(contentsOf: interrompiLeOccupazioniLasciate(&nuovo))

        case .sostaConRaccolta(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            // La sosta con raccolta è l'azione con cui un gruppo si ferma a rifornirsi
            // (01 §5.6.8.1): spende la giornata come le altre azioni. Ordinata di propria
            // iniziativa da un gruppo che ha già patito il taglio (turni senza provviste)
            // ma non è ancora costretto (nessuna sosta già dovuta), fissa i giorni di
            // sosta pari ai turni digiunati — il gruppo si ferma «con i giorni di sosta
            // dovuti» (02 §4.4.5) — e ne dà annuncio (fatto deciso: non si annota). La
            // sosta già imposta dal taglio non si tocca qui: la fine giornata la scala.
            // Ordinata da un gruppo rifornito è una semplice raccolta: spende la giornata
            // e nient'altro.
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            if gruppo.turniSenzaProvviste > 0 && gruppo.sostaDovuta == 0 {
                nuovo.gruppi[idGruppo]!.sostaDovuta = gruppo.turniSenzaProvviste
                eventi.append(.sostaDiRifornimento(gruppo: idGruppo, nome: gruppo.nome,
                                                   casella: gruppo.posizione))
            }

        case .esplorazione(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            let casella = gruppo.posizione
            // L'esito è DETERMINISTICO (01 §5.4, §12): si calcola sullo stato PRIMA di spendere
            // l'azione, dal confronto fra competenza e insidiosità della zona. Nessuna estrazione.
            let esito = esitoEsplorazione(di: gruppo, stato: stato)
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            switch esito {
            case .riuscita:
                // L'area attorno all'esploratore diventa conoscenza fresca (01 §5.3): memoria a
                // zero sulle caselle entro il raggio di esplorazione, più ampio dell'ordinario.
                rivelaArea(attorno: casella, per: parte,
                           raggio: valoriCampagna.ricognizione.raggioEsplorazione, in: &nuovo)
                // SCOPERTA DELLE IMBOSCATE (01 §5.11.1, incarico 21): l'esplorazione riuscita è il
                // SOLO modo di scoprire un'imboscata pendente. Ogni gruppo avversario appostato
                // nell'area scoperta viene rivelato — la sua casella entra fra le scoperte, che
                // levano l'occultamento, e il fatto entra nel registro col luogo.
                eventi.append(contentsOf: scopriLeImboscate(
                    attorno: casella, per: parte,
                    raggio: valoriCampagna.ricognizione.raggioEsplorazione, in: &nuovo))
            case .aManiVuote:
                break
            case .notati:
                // La casella dell'esploratore diventa avvistata PER L'AVVERSARIO (01 §5.4): la
                // sua memoria di quella casella si azzera, come se vi avesse una formazione.
                let avversa: Parte = parte == .giocatore ? .avversario : .giocatore
                nuovo.conoscenza[avversa, default: [:]][casella] = 0
                if parte == .giocatore {
                    annota(.esploratoriNotati(gruppo: gruppo.nome, casella: casella), in: &nuovo)
                }
            case .perduti:
                // La formazione va perduta: sparisce dalla mappa (01 §5.4.2). L'evento porta la
                // parte perché il gruppo non è più rintracciabile per la proiezione.
                nuovo.gruppi.removeValue(forKey: idGruppo)
                if parte == .giocatore {
                    annota(.esploratoriPerduti(gruppo: gruppo.nome, casella: casella), in: &nuovo)
                }
            }
            eventi.append(.esplorazioneCompiuta(parte: parte, gruppo: idGruppo, nome: gruppo.nome,
                                                casella: casella, esito: esito))

        case .imboscata(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            // Colloca il gruppo in agguato OGGI (01 §5.11) e CONSUMA l'azione (incarico 21):
            // `ordineImboscata` e `azioneSpesa` valgono per questa giornata e si azzerano insieme
            // all'apertura della prossima — l'ordine va rinnovato. L'occultamento è realizzato dalla
            // conoscenza che retrocede (§5.11.1, `conoscenza`): il gioco non dichiara il falso —
            // l'avversario non individua l'appostato perché la casella non è per lui confermata, non
            // perché il gioco menta. Fatto deciso dal giocatore: annuncio di conferma, non registro.
            nuovo.gruppi[idGruppo]!.ordineImboscata = true
            // Nascosto dalla giornata DOPO la prima della fila (incarico 41): chi rinnova resta nascosto.
            if nuovo.quintaEdizione { nuovo.gruppi[idGruppo]!.nascostoDal = gruppo.nascostoDal ?? nuovo.giorno }
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            eventi.append(.imboscataOrdinata(gruppo: idGruppo, nome: gruppo.nome, casella: gruppo.posizione))

        case .sabotaggio(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            let casella = gruppo.posizione
            let bersaglio = bersaglioNonArmato(su: casella, parte: parte, stato: stato)!
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            // Compiuto da un gruppo armato riesce SEMPRE; da esploratori solo se la competenza
            // raggiunge la soglia di protezione del bersaglio, altrimenti fallisce e gli
            // esploratori si fanno notare (01 §5.10.2). Deterministico, mai un'estrazione.
            let riuscito: Bool
            if gruppo.categoria.eArmata {
                riuscito = true
            } else if let competenza = gruppo.categoria.competenza,
                      let soglia = bersaglio.categoria.sogliaProtezione {
                riuscito = competenza >= soglia
            } else {
                riuscito = false
            }
            if riuscito {
                // Disperde la formazione bersaglio, il suo carico perduto (01 §5.10.2): sparisce
                // dalla mappa. Il sabotaggio è sempre fra parti opposte e tocca sempre il
                // giocatore — attore o vittima — sicché il fatto entra nel registro.
                nuovo.gruppi.removeValue(forKey: bersaglio.id)
                nuovo.studiati[parte]?.remove(bersaglio.id)
                nuovo.studiati[bersaglio.parte]?.remove(bersaglio.id)
                annota(.formazioneSabotata(casella: casella), in: &nuovo)
            } else {
                // Esploratori sotto soglia: si fanno notare, la loro casella avvistata per
                // l'avversario (01 §5.10.2). Il bersaglio resta.
                let avversa: Parte = parte == .giocatore ? .avversario : .giocatore
                nuovo.conoscenza[avversa, default: [:]][casella] = 0
                if parte == .giocatore {
                    annota(.esploratoriNotati(gruppo: gruppo.nome, casella: casella), in: &nuovo)
                }
            }
            eventi.append(.sabotaggioCompiuto(gruppo: idGruppo, nome: gruppo.nome,
                                              casella: casella, riuscito: riuscito))

        case .studioApprofondito(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            let casella = gruppo.posizione
            let bersaglio = bersaglioNonArmato(su: casella, parte: parte, stato: stato)!
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            // Porta a confermato la conoscenza della formazione studiata (01 §5.10.2): la sua
            // casella diventa conoscenza fresca (età zero), e la formazione entra fra le
            // `studiati`, sicché composizione, carico e direzione restano note anche quando
            // esce dall'osservazione — si è appreso ciò che quella colonna trasporta.
            nuovo.conoscenza[parte, default: [:]][casella] = 0
            nuovo.studiati[parte, default: []].insert(bersaglio.id)
            if parte == .giocatore {
                annota(.formazioneStudiata(casella: casella), in: &nuovo)
            }
            eventi.append(.studioCompiuto(gruppo: idGruppo, nome: gruppo.nome, casella: casella))

        case .riordino(let idGruppo, let ripartizioni):
            let gruppo = nuovo.gruppi[idGruppo]!
            // I totali per specie, ciascuno con la ripartizione scelta (01 §4.8, §4.9). Gli atomi non
            // cambiano: il riordino sposta atomi fra sciami, non ne crea e non ne toglie (invariante
            // `riordino_non_conserva`). Spende la giornata (01 §5.6.8.1).
            let composizione = riordinata(gruppo.composizione, ripartizioni)!
            nuovo.gruppi[idGruppo]!.composizione = composizione
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            let regole = regoleDegliAssetti
            // Fatto DECISO dal giocatore: l'evento annuncia, il registro non annota (01 §5.17.1).
            eventi.append(.assettiRiordinati(
                gruppo: idGruppo, nome: gruppo.nome, casella: gruppo.posizione,
                sciami: composizione.reduce(0) { $0 + regole.effettiva($1).count },
                resti: composizione.reduce(0) { $0 + regole.resti($1) }))

        case .marciaForzata(let idGruppo, let destinazione, let giorni):
            // Una marcia che matura oggi, qualunque sia il suo costo a passo sostenibile, e un gradino di stanchezza.
            let gruppo = nuovo.gruppi[idGruppo]!
            nuovo.gruppi[idGruppo]!.marcia = MarciaInCorso(destinazione: destinazione, giorniTotali: 1, giorniCompiuti: 0)
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            nuovo.gruppi[idGruppo]!.turniMarciaForzata += 1
            eventi.append(.marciaForzataOrdinata(gruppo: idGruppo, nome: gruppo.nome, a: destinazione, giorni: giorni,
                                                 stanchezza: gruppo.turniMarciaForzata + 1))

        case .riposo(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            nuovo.gruppi[idGruppo]!.turniMarciaForzata = 0
            eventi.append(.riposoOrdinato(gruppo: idGruppo, nome: gruppo.nome, casella: gruppo.posizione))

        case .manutenzione(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            nuovo.gruppi[idGruppo]!.macchine = nil
            eventi.append(.manutenzioneOrdinata(gruppo: idGruppo, nome: gruppo.nome, casella: gruppo.posizione))

        case .rinforzo(let idGruppo):
            let gruppo = nuovo.gruppi[idGruppo]!
            nuovo.gruppi[idGruppo]!.azioneSpesa = true
            nuovo.gruppi[idGruppo]!.rinforzatoDal = nuovo.giorno
            eventi.append(.rinforzoOrdinato(gruppo: idGruppo, nome: gruppo.nome, casella: gruppo.posizione))
        }

        eventi.append(contentsOf: chiudiLaGiornataSeServe(&nuovo))
        return (nuovo, eventi)
    }

    // MARK: - Il rischio deterministico della ricognizione (01 §5.4, §12)

    /// L'esito DETERMINISTICO di un'esplorazione (01 §5.4): la riuscita discende dalla
    /// COMPETENZA degli esploratori e dalle CONDIZIONI, mai da un'estrazione (01 §12). Le
    /// condizioni compongono l'INSIDIOSITÀ della zona: una base, la PROFONDITÀ dell'esploratore
    /// nel campo avversario (distanza ortogonale dal proprio quartier generale) e il numero di
    /// gruppi armati avversari VICINI. Il margine `competenza − insidiosità`, confrontato con lo
    /// zero e con due soglie, dà l'esito in ordine di gravità decrescente. I pesi e le soglie
    /// vengono dai dati (`ricognizione-campagna.json`), provvisori.
    ///
    /// La competenza si legge dalla categoria; se il gruppo non è un esploratore la funzione non
    /// dovrebbe essere chiamata (la validazione lo esclude) e l'insidiosità vince, ma non si
    /// forza: si tratta come competenza nulla.
    public func esitoEsplorazione(di gruppo: Gruppo, stato: StatoCampagna) -> EsitoEsplorazione {
        let r = valoriCampagna.ricognizione
        let competenza = gruppo.categoria.competenza ?? 0
        let qgProprio = stato.mappa.quartierGenerale(di: gruppo.parte)
        let profondita = stato.griglia.distanza(gruppo.posizione, qgProprio)
        let avversa: Parte = gruppo.parte == .giocatore ? .avversario : .giocatore
        let nemiciVicini = stato.gruppi.values.filter {
            $0.parte == avversa && $0.categoria.eArmata
                && stato.griglia.distanza($0.posizione, gruppo.posizione) <= r.raggioNemiciVicini
        }.count
        let insidiosita = r.insidiositaBase + r.pesoProfondita * profondita + r.pesoNemiciVicini * nemiciVicini
        let margine = competenza - insidiosita
        if margine >= 0 { return .riuscita }
        if margine >= -r.sogliaManiVuote { return .aManiVuote }
        if margine >= -r.sogliaNotati { return .notati }
        return .perduti
    }

    /// Rivela un'area come conoscenza FRESCA di una parte (01 §5.3, §5.4): la memoria di ogni
    /// casella entro il raggio (ortogonale) si azzera, come se la parte vi osservasse ora. È
    /// l'effetto dell'esplorazione riuscita, che vede più lontano del raggio ordinario.
    func rivelaArea(attorno centro: Cella, per parte: Parte, raggio: Int, in stato: inout StatoCampagna) {
        for dr in -raggio...raggio {
            for dc in -raggio...raggio where abs(dr) + abs(dc) <= raggio {
                let cella = Cella(riga: centro.riga + dr, colonna: centro.colonna + dc)
                if stato.griglia.contiene(cella) { stato.conoscenza[parte, default: [:]][cella] = 0 }
            }
        }
    }

    /// La chiusura del turno (01 §5.6.0.6): il turno si chiude automaticamente quando
    /// tutti i gruppi hanno CONCLUSO la giornata — spendendola o essendo in marcia
    /// lunga, che la consuma senza comando — e NON esiste alcun comando di fine
    /// giornata. La chiusura resta la conseguenza dell'ultimo ordine del giocatore e
    /// non un'iniziativa del programma.
    ///
    /// È un CICLO e non un solo passo: se tutti i gruppi restano in marcia lunga dopo
    /// l'apertura della giornata nuova, non c'è nulla da ordinare e le giornate
    /// scorrono da sé finché una marcia non si compie e libera un gruppo. Il ciclo
    /// termina perché ogni giro avanza tutte le marce di un giorno, e una marcia si
    /// compie entro i propri giorni totali.
    ///
    /// `ancheVuota` (incarico 38): sul fronte su cui non c'è ancora NESSUNO — quello che l'avversario ha aperto
    /// contro un territorio preso, finché il suo esercito e i difensori sono in viaggio (progetto d'insieme
    /// §5.2) — la giornata non si chiude da sé, perché nessun gruppo la conclude: la chiude il comando del
    /// giocatore, UNA alla volta, e fra una e l'altra si possono chiamare le formazioni dalla patria. Arrivato
    /// l'esercito avversario la regola è quella di sempre: la giornata si chiude quando ogni gruppo sulla mappa
    /// l'ha conclusa. Finché il giocatore non vi ha nessuno la conclude la mossa dell'avversario, e le giornate
    /// scorrono da sé fino all'arrivo di una formazione chiamata, al blocco o alla conclusione del fronte.
    func chiudiLaGiornataSeServe(_ stato: inout StatoCampagna, ancheVuota: Bool = false) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        // L'inverno già arrivato, rimasto in attesa di una battaglia nata dall'ultima risoluzione
        // dell'anno (incarico 30): conclusa quella, la campagna si conclude e nulla più si apre.
        if concludiPerInvernoSeServe(&stato, &eventi) { return eventi }
        var vuota = ancheVuota && stato.gruppi.isEmpty
        while !stato.gruppi.isEmpty || vuota,
              stato.conclusione == nil, // una campagna conclusa non avanza più (RDA-164)
              stato.battaglieInSospeso.isEmpty, // una battaglia in sospeso ferma il corso della campagna (01 §6.4)
              !stato.eBloccato, // sul fronte bloccato nessuna giornata si chiude, nemmeno da sé (01 §5.6.9.1)
              stato.gruppi.values.allSatisfy({ $0.haConclusoLaGiornata }) {
            vuota = false
            let chiuso = stato.giorno
            eventi.append(.giornataChiusa(giorno: chiuso))
            eventi.append(contentsOf: risolviFineGiornata(&stato))
            // Preso l'ultimo quartier generale la campagna è conclusa (01 §5.18.3.4): nulla più si apre.
            if stato.conclusione != nil { break }
            // Il contrattacco battuto si ritira (incarico 40): il governo avversario richiama ciò che ne resta.
            if let richiamo = richiamaLAvversarioSeServe(&stato) { eventi.append(richiamo); break }
            stato.giorno += 1
            // L'INVERNO (01 §5.9, incarico 30): chiusa l'ultima giornata operativa dell'anno la
            // giornata nuova NON si apre — d'inverno non si conduce campagna. Il giorno oltre
            // l'ultima giornata è il segno che l'anno operativo è finito; la campagna si conclude
            // subito, o appena si conclude la battaglia che quell'ultima risoluzione ha innescato.
            if let calendario = stato.calendario, stato.giorno > calendario.ultimaGiornata {
                _ = concludiPerInvernoSeServe(&stato, &eventi)
                break
            }
            // Le azioni si azzerano; le marce in corso restano e continuano a consumare la
            // giornata (01 §5.16.1). L'ORDINE DI IMBOSCATA si azzera con l'azione (incarico 21):
            // l'imboscata è un'azione che si RINNOVA, non uno stato che dura, sicché un gruppo
            // appostato torna in ATTESA il mattino dopo. È ciò che scioglie alla radice la
            // cascata infinita di uno stato di soli agguati (il difetto del banco, incarico 20):
            // un gruppo tornato in attesa non è più «concluso», e il ciclo si ferma. Nessun freno
            // che nasconda: la terminazione discende dalla natura dell'ordine. Le imboscate
            // SCOPERTE si azzerano con esse — ogni giornata è una nuova imboscata da scoprire (§5.4).
            let nascondigli = aggiornaChiENascosto(&stato, chiuso: chiuso)
            for id in stato.gruppi.keys.sorted() {
                stato.gruppi[id]!.azioneSpesa = false
                stato.gruppi[id]!.ordineImboscata = false
                stato.gruppi[id]!.distaccatoIl = nil
            }
            stato.riunitiOggi = nil
            if !stato.quintaEdizione { stato.imboscateScoperte = [:] }
            eventi.append(contentsOf: nascondigli)
            // L'apertura della giornata NON produce una voce di registro: il giorno è
            // una proprietà di ciascuna voce (02 §6.6) e non un fatto a sé. Resta
            // l'annuncio, che il cambiamento di stato rilevante richiede (00 §11.4).
            eventi.append(.giornataAperta(giorno: stato.giorno))
            // Il CAMBIO DI STAGIONE (01 §5.9, §5.17.1): fatto che il giocatore non ha deciso, entra
            // nel registro e si annuncia. Soltanto con un calendario.
            if let calendario = stato.calendario {
                let nuova = calendario.stagione(del: stato.giorno)
                if nuova != calendario.stagione(del: chiuso) {
                    annota(.stagioneCambiata(stagione: nuova), in: &stato)
                    eventi.append(.stagioneCambiata(stagione: nuova))
                }
            }
            // Il METEO della giornata (01 §5.6.11, §12.2.1; incarico 41): estratto con la probabilità dichiarata ieri.
            eventi.append(contentsOf: apriIlTempo(&stato))
            // Gli ARRIVI DALLA PATRIA di questa giornata (01 §5.2.1; incarico 31): raggiungono il
            // quartier generale all'apertura, dopo il cambio di stagione che li porta. Un gruppo
            // appena arrivato attende una decisione, e la giornata non si chiude da sé.
            let raggio = valoriCampagna.conoscenza.raggioOsservazione
            eventi.append(contentsOf: Self.consegnaGliArrivi(&stato, raggioDiOsservazione: raggio))
        }
        return eventi
    }

    // MARK: - I nomi e gli arrivi dalla patria (01 §5.6.0.4, §5.2.1; incarico 31)

    /// Il prossimo nome della lista chiusa che questa campagna può assegnare a un gruppo che nasce
    /// sul fronte (01 §5.6.0.4): il primo, dall'indice corrente in avanti, che il regno non tenga
    /// per una propria formazione. L'indice avanza soltanto, sicché un nome non si riusa dentro la
    /// campagna. Nulla se la lista è esaurita.
    public func prossimoNomeLibero(_ stato: StatoCampagna) -> (indice: Int, nome: IdentificatoreDati)? {
        let riservati = Set(stato.nomiRiservati ?? [])
        var indice = stato.prossimoIndiceNome
        while indice < valoriCampagna.nomiGruppi.count {
            let nome = valoriCampagna.nomiGruppi[indice]
            if !riservati.contains(nome) { return (indice, nome) }
            indice += 1
        }
        return nil
    }

    /// La CASELLA in cui entra una formazione che arriva dalla patria (01 §5.2.1: il quartier
    /// generale è «il punto di arrivo di truppe e asset militari inviati dalla patria»): il proprio
    /// quartier generale, oppure — se è occupato — la casella libera più vicina; a parità di distanza
    /// la più lontana da quello avversario (01 §5.2.1.1; incarico 32). Libera vuol dire senza alcuna
    /// formazione, propria o avversaria, senza forze nemiche ferme e non meta di una marcia propria: chi
    /// arriva non entra in contatto e non occupa un posto prenotato. Nulla se la mappa non ha una casella
    /// libera. Una campagna nata prima della build 33, che non dichiara regole, conserva l'ordine di
    /// allora — a parità di distanza il solo ordine di lettura —, o rigiocandola le reclute
    /// entrerebbero altrove.
    public static func casellaDiArrivo(_ stato: StatoCampagna, parte: Parte = .giocatore) -> Cella? {
        var occupate = Set(stato.gruppi.values.map(\.posizione)).union(stato.forzeNemiche)
        for gruppo in stato.gruppi.values where gruppo.parte == parte {
            if let meta = gruppo.marcia?.destinazione { occupate.insert(meta) }
        }
        guard stato.regole == nil else {
            // LA FORTEZZA È UN CENTRO DA CUI SI DISPIEGANO LE TRUPPE (01 §5.14.3; incarico 42; RDA-250): chi arriva vi entra,
            // se è in funzione, libera e non bloccata; altrimenti arriva al quartier generale, come sempre.
            if let fortezza = stato.fortezzeInFunzione(di: parte).first, !occupate.contains(fortezza.casella),
               stato.chiBlocca(fortezza).isEmpty { return fortezza.casella }
            return stato.mappa.caselleDallaPatria(di: parte).first { !occupate.contains($0) }
        }
        let quartierGenerale = stato.mappa.quartierGenerale(di: .giocatore)
        let griglia = stato.griglia
        return griglia.tutteLeCaselle
            .filter { !occupate.contains($0) }
            .min {
                let da = griglia.distanza(quartierGenerale, $0), db = griglia.distanza(quartierGenerale, $1)
                return da == db ? $0 < $1 : da < db
            }
    }

    /// Consegna gli ARRIVI DALLA PATRIA della giornata in corso (01 §5.2.1, §5.17.1; incarico 31):
    /// ciascuno diventa un gruppo del giocatore nella casella d'arrivo, con il nome che il regno gli
    /// ha dato, in attesa di una decisione; il fatto entra nel registro — il giocatore non l'ha
    /// deciso adesso — e si annuncia. Un arrivo per cui non c'è una casella libera attende la
    /// giornata successiva. Funzione dello stato soltanto: la usa la fabbrica per la prima
    /// giornata e l'apertura di ogni giornata successiva.
    ///
    /// Gli arrivi dell'AVVERSARIO (incarico 37) — la riserva che il suo governo ha chiamato, le sue reclute
    /// d'estate e d'autunno — entrano con la stessa regola, dalla parte del suo quartier generale. Il
    /// giocatore lo viene a sapere soltanto se osserva la casella in cui entrano: allora è un avvistamento
    /// come ogni altro, annunciato e nel registro; altrimenti nulla lo rivela (01 §5.6.11).
    public static func consegnaGliArrivi(_ stato: inout StatoCampagna, raggioDiOsservazione: Int? = nil) -> [EventoCampagna] {
        guard let attesa = stato.arriviInAttesa, !attesa.isEmpty else { return [] }
        var eventi: [EventoCampagna] = []
        var restano: [ArrivoInAttesa] = []
        for arrivo in attesa {
            guard arrivo.giorno <= stato.giorno, let casella = casellaDiArrivo(stato, parte: arrivo.diChi) else {
                restano.append(arrivo)
                continue
            }
            let id = IdGruppo(stato.prossimoIdGruppo)
            stato.gruppi[id] = Gruppo(id: id, parte: arrivo.diChi, nome: arrivo.nome, posizione: casella,
                                      composizione: arrivo.composizione, categoria: arrivo.categoria,
                                      azioneSpesa: false)
            stato.prossimoIdGruppo += 1
            guard arrivo.diChi == .giocatore else {
                let griglia = stato.griglia
                if let raggio = raggioDiOsservazione, stato.gruppi.values.contains(where: {
                    $0.parte == .giocatore && griglia.distanza($0.posizione, casella) <= raggio }) {
                    stato.registro.append(VoceRegistro(numero: stato.prossimoNumeroVoce, giorno: stato.giorno,
                                                       fatto: .formazioneAvversariaAvvistata(casella: casella)))
                    stato.prossimoNumeroVoce += 1
                    eventi.append(.formazioneAvversariaAvvistata(casella: casella))
                }
                continue
            }
            stato.registro.append(VoceRegistro(numero: stato.prossimoNumeroVoce, giorno: stato.giorno,
                                               fatto: .arrivoDallaPatria(gruppo: arrivo.nome, casella: casella)))
            stato.prossimoNumeroVoce += 1
            eventi.append(.arrivoDallaPatria(gruppo: id, nome: arrivo.nome, casella: casella))
        }
        stato.arriviInAttesa = restano
        return eventi
    }

    // MARK: - Il limite del calendario e le chiamate dalla patria (progetto d'insieme §4.3.1, §5.2; incarico 38)

    /// IMPONE IL LIMITE DEL CALENDARIO che il regno ha calcolato sugli altri fronti aperti (01 §5.6.9.1): la
    /// giornata alla quale questo fronte è bloccato, o nulla se nessuno lo trattiene. Se il limite si alza e la
    /// giornata era rimasta in sospeso — tutti i gruppi l'avevano conclusa, e il blocco le impediva di
    /// chiudersi —, si chiude adesso. Restituisce gli eventi di quelle chiusure.
    public func imponi(limite: Int?, a stato: inout StatoCampagna) -> [EventoCampagna] {
        guard stato.limiteDelGiorno != limite else { return [] }
        stato.limiteDelGiorno = limite
        return chiudiLaGiornataSeServe(&stato)
    }

    /// ACCOGLIE UNA CHIAMATA DALLA PATRIA (progetto d'insieme §5.2): chi è chiamato entra fra gli arrivi attesi
    /// e raggiunge il proprio quartier generale all'apertura della giornata dichiarata, con la regola di ogni
    /// arrivo (01 §5.2.1). Il nome di chi arriva dall'avversario lo dà il fronte: l'ultimo della lista chiusa
    /// che nessuno porta, attende o tiene per sé; se la lista non ne ha più, la chiamata non ha effetto — i
    /// nomi lasciati all'avversario bastano (`ValoriRegno.nomiPerLAvversario`), e le sonde lo sorvegliano.
    /// Vero se la chiamata è stata accolta.
    @discardableResult
    public func accogli(_ chiamata: ChiamataDallaPatria, in stato: inout StatoCampagna) -> Bool {
        guard stato.conclusione == nil, !chiamata.composizione.isEmpty else { return false }
        var tenuti = stato.nomiRiservati ?? []
        let inUso = Set(stato.gruppi.values.map(\.nome)).union((stato.arriviInAttesa ?? []).map(\.nome))
        let nome: IdentificatoreDati
        if chiamata.parte == .giocatore, let suo = chiamata.nome {
            guard !inUso.contains(suo) else { return false }
            nome = suo
        } else {
            guard let libero = valoriCampagna.nomiGruppi.last(where: { !inUso.contains($0) && !tenuti.contains($0) })
            else { return false }
            nome = libero
        }
        if !tenuti.contains(nome) { tenuti.append(nome); stato.nomiRiservati = tenuti }
        let arrivo = ArrivoInAttesa(giorno: chiamata.giorno, nome: nome, composizione: chiamata.composizione,
                                    categoria: chiamata.categoria,
                                    parte: chiamata.parte == .giocatore ? nil : chiamata.parte, chiamato: true)
        // Nell'ordine in cui arriveranno; a parità di giornata, dopo chi era già atteso.
        stato.arriviInAttesa = ((stato.arriviInAttesa ?? []) + [arrivo]).enumerated()
            .sorted { $0.element.giorno == $1.element.giorno ? $0.offset < $1.offset : $0.element.giorno < $1.element.giorno }
            .map(\.element)
        if chiamata.riserva == true { stato.riservaAvversaria = (stato.riservaAvversaria ?? []) + [nome] }
        return true
    }

    /// La campagna si CONCLUDE (01 §5.18): il modo, chi ha vinto, l'ultima giornata. Nessuna occupazione
    /// di un quartier generale prosegue oltre la campagna (incarico 32).
    static func concludi(_ stato: inout StatoCampagna, modo: ConclusioneCampagna.Modo, vincitore: Parte?,
                         giorno: Int) -> EventoCampagna {
        stato.conclusione = ConclusioneCampagna(modo: modo, vincitore: vincitore, giorno: giorno)
        if stato.occupazioni != nil { stato.occupazioni = [] }
        return .campagnaConclusa(modo: modo, vincitore: vincitore)
    }

    /// La conclusione per l'ARRIVO DELL'INVERNO (01 §5.9; incarico 30, RDA-164): la campagna che
    /// dichiara un calendario si conclude, senza vincitore, quando l'ultima giornata operativa è
    /// chiusa e nessuna battaglia resta in sospeso. Vero se ha concluso ora.
    private func concludiPerInvernoSeServe(_ stato: inout StatoCampagna,
                                           _ eventi: inout [EventoCampagna]) -> Bool {
        guard stato.conclusione == nil, let calendario = stato.calendario,
              stato.giorno > calendario.ultimaGiornata, stato.battaglieInSospeso.isEmpty else { return false }
        eventi.append(Self.concludi(&stato, modo: .inverno, vincitore: nil, giorno: calendario.ultimaGiornata))
        return true
    }

    /// La conclusione per ANNIENTAMENTO (01 §5.14.3.3; incarico 30, RDA-164): al ritorno da una
    /// battaglia, la campagna che dichiara un calendario si conclude se una delle due parti non ha
    /// più gruppi armati sul fronte, e vince l'altra. Se non ne ha più nessuna delle due — l'esito
    /// dell'annientamento simultaneo — vince il giocatore: è il vantaggio nascosto di 01 §15.2.5, e la
    /// sua voce di dati lo spegne anche qui (S28f, chiuso dall'incarico 32). Vero se ha concluso ora.
    private func concludiPerAnnientamentoSeServe(_ stato: inout StatoCampagna,
                                                 _ eventi: inout [EventoCampagna],
                                                 vincitoreDellaBattaglia: Parte) -> Bool {
        guard stato.conclusione == nil, let calendario = stato.calendario else { return false }
        let vincitore: Parte
        switch (!stato.haAncoraArmati(.giocatore), !stato.haAncoraArmati(.avversario)) {
        case (false, false): return false
        case (false, true): vincitore = .giocatore
        case (true, false): vincitore = .avversario
        case (true, true):
            // NESSUNA DELLE DUE PARTI HA PIÙ GRUPPI ARMATI. Dalla seconda edizione delle regole il fronte è
            // di chi ha vinto la battaglia che li ha tolti (progetto d'insieme §7.1; incarico 37): fino alla
            // build 36 andava al giocatore in ogni caso, anche quando quella battaglia l'aveva perduta (S33k).
            // L'annientamento simultaneo DENTRO la battaglia resta al giocatore (01 §15.2.5): lì il vincitore
            // della battaglia è lui, e il fronte lo segue.
            if stato.secondaEdizione {
                vincitore = vincitoreDellaBattaglia
            } else {
                vincitore = valori.vantaggi.annientamentoSimultaneoAlGiocatore ? .giocatore : .avversario
            }
        }
        eventi.append(Self.concludi(&stato, modo: .annientamento, vincitore: vincitore,
                                    giorno: min(stato.giorno, calendario.ultimaGiornata)))
        return true
    }

    /// L'ORDINE DI RESTARE per un gruppo che non ha concluso la giornata (incarico 28): «stare fermi è
    /// a sua volta un'azione ordinabile e non un'omissione» (01 §5.6.0.6). Il presidio, cioè restare
    /// fermi in guardia (01 §5.6.8.1), oppure — per un gruppo che deve rifornirsi, come fa la condotta
    /// dell'avversario — la sosta con raccolta, che è l'altro modo di restare (01 §5.6.5); se il primo
    /// non è valido si prova l'altro. Nulla se nessuno dei due vale: fuori da una battaglia in sospeso
    /// non accade, perché la sosta con raccolta è valida per ogni gruppo che non ha agito (invariante
    /// della giocabilità, RDA-137), sicché il nulla è il blocco colto sul fatto. Vale per le due parti.
    public func ordineDiRestare(per id: IdGruppo, parte: Parte, stato: StatoCampagna) -> ComandoCampagna? {
        guard let gruppo = stato.gruppi[id] else { return nil }
        let presidio = ComandoCampagna.presidio(gruppo: id)
        let sosta = ComandoCampagna.sostaConRaccolta(gruppo: id)
        for ordine in gruppo.deveRifornirsi ? [sosta, presidio] : [presidio, sosta]
        where valida(ordine, parte: parte, stato: stato).eValido {
            return ordine
        }
        return nil
    }

    /// La CHIUSURA ESPLICITA della giornata da parte del giocatore (incarico 26, decisione del
    /// titolare; corretta dall'incarico 28). Conclude la giornata dei SOLI gruppi del giocatore che
    /// non l'hanno conclusa, ciascuno con l'ordine di restare (`ordineDiRestare`), applicato come ogni
    /// altro ordine. I gruppi dell'AVVERSARIO non si toccano: il loro turno lo svolge poi la Sessione
    /// per la via di sempre (01 §5.6.11), e la giornata si chiude da sé con il loro ultimo comando —
    /// o subito, se l'avversario non ha gruppi in attesa. Fino alla build 28 questa funzione segnava
    /// spesa la giornata di TUTTI i gruppi, avversario compreso, e il tasto gli toglieva il turno.
    /// Un gruppo del giocatore per cui non esiste alcun ordine di restare — il blocco che l'invariante
    /// della giocabilità vuole impossibile — conclude la giornata senza ordine: è la via d'uscita che
    /// resta al giocatore quale che sia il difetto, e la diagnostica della Sessione lo dichiara. Una
    /// battaglia in sospeso non si scavalca (01 §6.4). Dipende solo dallo stato: rigiocata dal
    /// giornale dà lo stesso esito. Ritorna, per ciascun gruppo, l'ordine dato (nil: senza ordine).
    public func concludiLaGiornataDelGiocatore(_ stato: inout StatoCampagna)
        -> (ordini: [(gruppo: IdGruppo, ordine: ComandoCampagna?)], eventi: [EventoCampagna]) {
        guard stato.battaglieInSospeso.isEmpty, stato.conclusione == nil, !stato.eBloccato else { return ([], []) }
        let giorno = stato.giorno
        var ordini: [(gruppo: IdGruppo, ordine: ComandoCampagna?)] = []
        var eventi: [EventoCampagna] = []
        for id in stato.gruppiInAttesa(di: .giocatore).map(\.id).sorted() {
            // L'ultimo ordine di restare può chiudere la giornata (avversario senza gruppi in attesa):
            // da lì in poi la giornata è un'altra, e nessun gruppo le appartiene più.
            guard stato.giorno == giorno, stato.gruppi[id]?.haConclusoLaGiornata == false else { continue }
            if let ordine = ordineDiRestare(per: id, parte: .giocatore, stato: stato) {
                let (nuovo, ev) = applica(ordine, parte: .giocatore, stato: stato)
                stato = nuovo
                eventi += ev
                ordini.append((id, ordine))
            } else {
                stato.gruppi[id]!.azioneSpesa = true
                ordini.append((id, nil))
            }
        }
        if stato.giorno == giorno { eventi += chiudiLaGiornataSeServe(&stato, ancheVuota: true) }
        return (ordini, eventi)
    }

    /// Le risoluzioni di fine giornata (01 §5.6.11): un MOMENTO DICHIARATO E ORDINATO,
    /// non una funzione che fa una cosa sola. L'ordine è quello di 01 §5.6.11:
    /// avanzamento delle marce lunghe, SCATTO DELLE IMBOSCATE, valutazione dei tagli
    /// di rifornimento, completamenti di costruzione, invecchiamento e decadimento
    /// della conoscenza — di cui la DEDUZIONE DELL'ITINERARIO (01 §5.10.1) fa parte,
    /// perché produce il `presunto` dalle osservazioni fresche. Questa unità aggiunge lo
    /// scatto delle imboscate e la deduzione senza toccare gli altri passi (RDA-98, il
    /// passo già preparato). Restano da costruire i completamenti di costruzione.
    func risolviFineGiornata(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        // Le posizioni PRIMA dell'avanzamento: distinguono chi ENTRA in una casella, perché
        // l'imboscata scatta solo all'ingresso di un gruppo armato (01 §5.11), non su chi vi
        // stava già. Si legge sullo stato prima che le marce settino le nuove posizioni.
        let posizioniPrima = stato.gruppi.mapValues { $0.posizione }
        // Ciò che l'avversario ha osservato nella giornata, prima che qualcuno si muova (incarico 37).
        ricordaLeFormazioni(&stato, soloNota: true)
        let inMarcia = stato.gruppi.filter { $0.value.marcia != nil }.map(\.key)
        eventi.append(contentsOf: avanzaLeMarce(&stato))
        eventi.append(contentsOf: logoraLeMacchine(di: inMarcia, &stato))
        var arrivati = Set(stato.gruppi.compactMap { (id, g) -> IdGruppo? in
            posizioniPrima[id] != nil && posizioniPrima[id] != g.posizione ? id : nil
        })
        // Le fortezze (01 §5.14.3, §8 bis; incarico 42): la guarnigione si schiera contro chi vi è entrato; il blocco conta
        // la giornata, e la guarnigione che esce a romperlo arriva nella casella di chi blocca come ogni altro.
        schieraLeGuarnigioni(&stato, arrivati: arrivati)
        let assedi = avanzaGliAssedi(&stato)
        eventi.append(contentsOf: assedi.eventi)
        arrivati.formUnion(assedi.usciti)
        eventi.append(contentsOf: scattaLeImboscate(&stato, arrivati: arrivati))
        eventi.append(contentsOf: innescaLeBattaglie(&stato, arrivati: arrivati))
        // L'occupazione dei quartieri generali (01 §5.18.3): sulle posizioni raggiunte, dopo gli scontri
        // che vi nascono. Se l'ultimo cade, gli altri passi non hanno più oggetto.
        eventi.append(contentsOf: contaLeOccupazioni(&stato))
        if stato.conclusione != nil { return eventi }
        eventi.append(contentsOf: valutaITagliDiRifornimento(&stato))
        // Passo successivo (unità futura): completaLeCostruzioni(&stato)
        eventi.append(contentsOf: deduciGliItinerari(&stato))
        eventi.append(contentsOf: invecchiaLaConoscenza(&stato))
        return eventi
    }

    /// Lo SCATTO DELLE IMBOSCATE (01 §5.11, §5.6.11): passo di fine giornata. Un gruppo armato
    /// appostato la cui casella riceve, in questa risoluzione, l'INGRESSO di un gruppo armato
    /// avversario vede scattare la propria imboscata. «All'ingresso» è la chiave: `arrivati`
    /// sono i gruppi che si sono mossi in questa risoluzione, e l'imboscata scatta solo se
    /// l'intruso armato è fra loro — non su chi occupava già la casella per compresenza. Vale
    /// SIMMETRICAMENTE per entrambe le parti (l'avversario può tendere imboscate, e il giocatore
    /// vi può cadere). Il vantaggio dell'imboscante è materia della battaglia (01 §9.3.2, non
    /// costruita): qui si registra lo scatto in `imboscateInSospeso` e si annota il fatto, sempre
    /// consegnato al giocatore (lo scatto è fra parti opposte, il giocatore ne è parte). L'ordine
    /// è deterministico (per id). L'agguato scattato si spegne — è sorto e ha còlto il suo bersaglio.
    func scattaLeImboscate(_ stato: inout StatoCampagna, arrivati: Set<IdGruppo>) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        for id in stato.gruppi.keys.sorted() {
            guard let appostato = stato.gruppi[id], appostato.ordineImboscata else { continue }
            // Coglie di sorpresa chi non poteva vederlo (01 §5.11.1): dalla quinta edizione, chi si è appostato
            // oggi era ancora in vista per chi gli è entrato in casa, e lo scontro è quello ordinario (RDA-239).
            guard !stato.quintaEdizione || (eNascosto(appostato, stato: stato)
                && stato.imboscateScoperte[appostato.parte.avversaria]?.contains(appostato.posizione) != true) else { continue }
            let casella = appostato.posizione
            let avversa: Parte = appostato.parte == .giocatore ? .avversario : .giocatore
            guard let intruso = stato.occupante(di: casella, parte: avversa),
                  intruso.categoria.eArmata, arrivati.contains(intruso.id) else { continue }
            stato.gruppi[id]!.ordineImboscata = false
            stato.gruppi[id]!.nascostoDal = nil
            stato.imboscateInSospeso.append(ImboscataInSospeso(
                casella: casella, imboscante: appostato.parte, intruso: intruso.id, giorno: stato.giorno))
            annota(.imboscataScattata(casella: casella), in: &stato)
            eventi.append(.imboscataScattata(casella: casella))
            // Lo scatto RACCOLTO e REALIZZATO (incarico 24, RDA-98): l'imboscata diventa una
            // battaglia in sospeso col vantaggio della sorpresa (imboscante = l'appostato, che
            // occupava per primo e agirà per primo, 01 §9.3.2, §9.4.1). L'`imboscataScattata` sopra
            // resta il fatto di registro; la battaglia in sospeso è il record che il passaggio
            // consuma. L'evento dedicato dà l'allarme «nuova battaglia in sospeso» (02 §11.7.1).
            registraBattagliaInSospeso(casella: casella, primoOccupante: appostato.parte,
                                       imboscante: appostato.parte, in: &stato)
            eventi.append(.battagliaInnescata(casella: casella, daImboscata: true))
        }
        return eventi
    }

    /// L'INNESCO DELLE BATTAGLIE ORDINARIE (01 §6.1, §6.11, incarico 24): passo di fine giornata,
    /// gemello dello scatto delle imboscate. Un gruppo armato che ENTRA in una casella dove sta
    /// già un gruppo armato contrapposto impone lo scontro (01 §6.1.1: «chi arriva sceglie tempo e
    /// luogo»; chi voleva rifiutare doveva essersene andato prima, S24a). Vale SIMMETRICAMENTE per
    /// le due parti. Diversamente dall'imboscata non concede alcun vantaggio (01 §5.6.3.5). L'ordine
    /// dei turni: agisce per primo chi occupava per primo, cioè chi NON è fra gli arrivati (01
    /// §9.4.1); se entrambi sono arrivati nella stessa risoluzione, il vantaggio nascosto va al
    /// giocatore (S24d, coerente con 01 §13, §15.2.5). L'agguato ha la precedenza sul contatto
    /// ordinario nella stessa casella, col suo vantaggio. Ordine deterministico (per id, per casella).
    func innescaLeBattaglie(_ stato: inout StatoCampagna, arrivati: Set<IdGruppo>) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        var caselleViste = Set<Cella>()
        for id in stato.gruppi.keys.sorted() {
            guard let g = stato.gruppi[id], g.categoria.eArmata else { continue }
            let casella = g.posizione
            guard !caselleViste.contains(casella) else { continue }
            guard let nemico = stato.occupante(di: casella, parte: g.parte.avversaria),
                  nemico.categoria.eArmata else { continue }
            // La compresenza preesistente non innesca da sé: almeno uno dei due deve essere
            // entrato in QUESTA risoluzione (S24a, 01 §6.1 «due eserciti possono restare fronte
            // a fronte»). Chi era già lì e resta non impone nulla marcia dopo marcia.
            guard arrivati.contains(id) || arrivati.contains(nemico.id) else { continue }
            caselleViste.insert(casella)
            // L'agguato precede: se un'imboscata ha già registrato la battaglia qui, col suo
            // vantaggio, il contatto ordinario non la sostituisce né la duplica.
            guard stato.battagliaInSospeso(su: casella) == nil else { continue }
            let primoOccupante: Parte
            if !arrivati.contains(id) { primoOccupante = g.parte }
            else if !arrivati.contains(nemico.id) { primoOccupante = nemico.parte }
            else { primoOccupante = .giocatore }
            registraBattagliaInSospeso(casella: casella, primoOccupante: primoOccupante,
                                       imboscante: nil, in: &stato)
            annota(.battagliaInnescata(casella: casella), in: &stato)
            eventi.append(.battagliaInnescata(casella: casella, daImboscata: false))
        }
        return eventi
    }

    /// Registra una battaglia in sospeso nella casella, risolvendo i due gruppi contrapposti
    /// (incarico 24). Idempotente sulla casella: non ne registra due nella stessa. L'identificatore
    /// è deterministico dalla casella e dal giorno, così che nomini lo stesso slot su disco a ogni
    /// ripresa (05 §2.8). Non fa nulla se la casella non ospita entrambe le parti armate.
    private func registraBattagliaInSospeso(casella: Cella, primoOccupante: Parte,
                                            imboscante: Parte?, in stato: inout StatoCampagna) {
        guard stato.battagliaInSospeso(su: casella) == nil,
              let g = stato.occupante(di: casella, parte: .giocatore),
              let a = stato.occupante(di: casella, parte: .avversario) else { return }
        // LA PRIVAZIONE (01 §5.7, §5.8; incarico 39): chi è senza provviste scende in battaglia con meno offesa
        // e regge meno. Si fissa adesso, coi giorni di digiuno che ciascun gruppo ha in questo momento; nelle
        // campagne nate prima della terza edizione nessuno la porta.
        func privazione(_ gruppo: Gruppo) -> Int? {
            stato.terzaEdizione && gruppo.privazione > 0 ? gruppo.privazione : nil
        }
        // Con essa il lieve malus di chi è assediato (01 §8b.5; incarico 42).
        func stanchezza(_ gruppo: Gruppo) -> Int? {
            let giorni = max(gruppo.turniMarciaForzata, stancoDelBlocco(gruppo, stato: stato) ? 1 : 0)
            return giorni > 0 ? giorni : nil
        }
        // CHI TENDE L'AGGUATO COMBATTE COPERTO (01 §9.3.2; incarico 44; RDA-269): il luogo lo ha scelto lui. Chi sta
        // fra le mura ha già di meglio.
        func riparoInBattaglia(_ gruppo: Gruppo) -> Riparo? {
            let suo = riparo(di: gruppo, stato: stato)
            return stato.ottavaEdizione && gruppo.parte == imboscante && suo != .mura ? .agguato : suo
        }
        stato.battaglieInSospeso.append(BattagliaInSospeso(
            identificatore: BattagliaInSospeso.identificatore(casella: casella, giorno: stato.giorno),
            casella: casella, gruppoGiocatore: g.id, gruppoAvversario: a.id,
            primoOccupante: primoOccupante, imboscante: imboscante, giorno: stato.giorno,
            privazioneGiocatore: privazione(g), privazioneAvversario: privazione(a),
            // La stanchezza delle marce forzate (01 §5.7; incarico 41), fissata adesso come la privazione.
            stanchezzaGiocatore: stanchezza(g), stanchezzaAvversario: stanchezza(a),
            riparoGiocatore: riparoInBattaglia(g), riparoAvversario: riparoInBattaglia(a)))
    }

    /// IL RIPARO di un gruppo nella casella in cui sta (incarico 42; RDA-249): la postazione che vi ha rinforzato in una
    /// giornata precedente, o le mura della propria fortezza, che riparano di più; nulla per chi è allo scoperto.
    public func riparo(di gruppo: Gruppo, stato: StatoCampagna) -> Riparo? {
        if dietroLeMura(gruppo, stato: stato) { return .mura }
        return gruppo.rinforzatoDal.map { $0 < stato.giorno } == true ? .campo : nil
    }

    /// IL RITORNO IN CAMPAGNA (01 §15, incarico 24): piega sulla mappa l'esito di una battaglia
    /// conclusa. È PURO — funzione dei soli `esito` e `stato` — sicché rigiocare il giornale di
    /// campagna, dove l'esito è iscritto come una riga a sé, riproduce il ripiegamento identico
    /// senza rileggere i file della battaglia (05 §6.1, invariante «rigiocatura identica»). Per
    /// ciascuno dei due gruppi: se i superstiti sono vuoti il gruppo è annientato e SPARISCE dalla
    /// mappa (01 §15.2.3); altrimenti la sua composizione diventa quella dei superstiti già
    /// raggruppati (01 §4.11, §15.7) e la sua casella quella del ritorno — il vincitore nella
    /// casella contesa (01 §15.5), lo sconfitto arretrato (01 §10.6). La battaglia in sospeso si
    /// consuma, e la campagna si sblocca (01 §15.8). Il fatto entra nel registro col luogo e
    /// l'esito, sicché chi torna sulla mappa sa com'è andata anche riaprendo la campagna.
    public func applicaEsitoInCampagna(_ esito: EsitoInCampagna,
                                       in stato: inout StatoCampagna) -> [EventoCampagna] {
        // I superstiti troppo pochi per formare uno sciame (01 §4.10.2; decisione del titolare del 5 dicembre
        // 2026; incarico 34): il gruppo lascia subito la mappa come l'annientato, ma lo si dice, perché non lo è
        // stato, e i suoi uomini restano nella campagna fino alla conclusione, quando rientrano coi superstiti.
        // Una riga scritta dalla build 34 porta il solo numero dei dispersi e non i reparti: rigiocata, dà la
        // campagna di allora — il registro dice che il gruppo si è disperso, e nessun uomo resta da riportare.
        curaIFeriti(di: esito, in: &stato)
        var rientri: [EventoCampagna] = [], logorate: [EventoCampagna] = []
        var registroDeiRientri: [FattoRegistrato] = []
        for parte in [Parte.giocatore, .avversario] {
            let id = esito.gruppo(di: parte)
            let composizione = esito.composizione(di: parte)
            let gruppo = stato.gruppi[id]
            rientraLaGuarnigione(dopo: esito, di: gruppo, composizione: composizione, in: &stato)
            if gruppo?.dellaFortezza != nil {
                stato.gruppi.removeValue(forKey: id) // torna a essere la guarnigione, o non c'è più (RDA-250)
            } else if composizione.isEmpty {
                if let gruppo = stato.gruppi[id], let reparti = esito.rientrati(di: parte), !reparti.isEmpty {
                    let rientro = RientroInPatria(parte: parte, nome: gruppo.nome, categoria: gruppo.categoria,
                                                  composizione: reparti)
                    stato.rientratiInPatria = (stato.rientratiInPatria ?? []) + [rientro]
                    rientri.append(.superstitiRientrati(gruppo: id, nome: gruppo.nome, parte: parte,
                                                        casella: esito.casella, atomi: rientro.atomi))
                    if parte == .giocatore {
                        registroDeiRientri.append(.superstitiRientrati(gruppo: gruppo.nome, casella: esito.casella,
                                                                       atomi: rientro.atomi))
                    }
                } else if esito.dispersi(di: parte) != nil, let gruppo = stato.gruppi[id], parte == .giocatore {
                    registroDeiRientri.append(.superstitiDispersi(gruppo: gruppo.nome, casella: esito.casella))
                }
                stato.gruppi.removeValue(forKey: id) // annientato: sparisce dalla mappa (01 §15.2.3)
            } else if stato.gruppi[id] != nil {
                stato.gruppi[id]!.composizione = composizione
                if let posizione = esito.posizione(di: parte) {
                    if posizione != stato.gruppi[id]!.posizione { stato.gruppi[id]!.rinforzatoDal = nil }
                    stato.gruppi[id]!.posizione = posizione
                }
                // IL GRUPPO CHE HA COMBATTUTO SPENDE LA GIORNATA COMBATTENDO (regola del titolare,
                // 01 §5.6.0.5: «ogni azione consuma l'intera giornata del gruppo che la compie»): il
                // superstite risulta AGITO — `azioneSpesa` a vero —, non in attesa, e la giornata si
                // chiude di conseguenza (01 §5.6.0.6). È la causa vera del blocco della build 26, dove
                // il vincitore tornava non-agito e non-ordinabile: reso impossibile per costruzione.
                // La battaglia interrompe la marcia e ogni agguato.
                stato.gruppi[id]!.marcia = nil
                stato.gruppi[id]!.ordineImboscata = false
                stato.gruppi[id]!.nascostoDal = nil
                stato.gruppi[id]!.azioneSpesa = true
                stato.gruppi[id]!.ultimoPasso = nil
                logorate.append(contentsOf: logoraLeMacchine(dopoLaBattagliaDi: id, &stato))
            }
        }
        stato.battaglieInSospeso.removeAll { $0.identificatore == esito.identificatore }
        annota(.battagliaConclusa(casella: esito.casella,
                                  giocatoreSconfitto: esito.sconfitto == .giocatore), in: &stato)
        var eventi: [EventoCampagna] = [.battagliaConclusa(casella: esito.casella,
                                                           giocatoreSconfitto: esito.sconfitto == .giocatore)]
        // Il ritorno in patria dei propri superstiti è un fatto che il giocatore non ha deciso: entra nel
        // registro col nome del gruppo e gli atomi (01 §5.17.1). Quello dei superstiti avversari si annuncia
        // soltanto (02 §6.5.7).
        for fatto in registroDeiRientri { annota(fatto, in: &stato) }
        eventi.append(contentsOf: rientri)
        eventi.append(contentsOf: logorate)
        // L'ANNIENTAMENTO (incarico 30, RDA-164): se la battaglia ha tolto a una parte l'ultimo
        // gruppo armato, la campagna del regno si conclude qui e nulla più avanza.
        if concludiPerAnnientamentoSeServe(&stato, &eventi, vincitoreDellaBattaglia: esito.vincitore) { return eventi }
        // L'occupazione dei quartieri generali (01 §5.18.3.2): chi ha perduto la battaglia nata su quello
        // che occupava vede azzerarsi il conteggio, chi l'ha vinta contro il difensore la comincia.
        eventi.append(contentsOf: rivediLeOccupazioni(dopo: esito, &stato))
        // La battaglia ha cambiato la situazione: l'avversario decide da qui su ciò che ne resta (incarico 41).
        stato.riunitiOggi = nil
        // Sbloccata la campagna e speso il combattente, la giornata si chiude da sé se non resta
        // altro da fare (01 §5.6.0.6): i combattenti hanno agito, e se erano gli ultimi in attesa la
        // giornata avanza subito, senza che il giocatore debba dare un ordine di troppo al reduce.
        eventi.append(contentsOf: chiudiLaGiornataSeServe(&stato))
        return eventi
    }

    /// I FERITI di una battaglia (01 §15.2.5.1; incarico 41; RDA-243): di ogni specie, quanti uomini il gruppo aveva e
    /// non ha più, e di quelli la quota dei valori, per troncamento. Si mettono da parte come chi rientra in patria,
    /// e tornano al regno della loro parte con la conclusione del fronte. Dalla quinta edizione delle regole.
    private func curaIFeriti(di esito: EsitoInCampagna, in stato: inout StatoCampagna) {
        guard stato.quintaEdizione, let quota = valoriCampagna.feriti?.quotaDeiPerduti, quota > .zero else { return }
        for parte in [Parte.giocatore, .avversario] {
            guard let gruppo = stato.gruppi[esito.gruppo(di: parte)], gruppo.dellaFortezza == nil else { continue }
            var restano: [Reparto.Specie: Int] = [:]
            for reparto in esito.composizione(di: parte) + (esito.rientrati(di: parte) ?? []) {
                restano[reparto.specie, default: 0] += reparto.atomi
            }
            let feriti = regoleDegliAssetti.totali(di: gruppo.composizione).compactMap { prima -> Reparto? in
                let perduti = Int64(max(0, prima.atomi - (restano[prima.specie] ?? 0)))
                let guariranno = Int(perduti * quota.grezzo / Scalato.fattore)
                return guariranno > 0 ? Reparto(archetipo: prima.archetipo, atomi: guariranno,
                                                miglioramento: prima.miglioramento, leva: prima.leva) : nil
            }
            guard !feriti.isEmpty else { continue }
            stato.rientratiInPatria = (stato.rientratiInPatria ?? [])
                + [RientroInPatria(parte: parte, nome: gruppo.nome, categoria: gruppo.categoria, composizione: feriti, feriti: true)]
        }
    }

    /// La SCOPERTA delle imboscate (01 §5.11.1, incarico 21): dentro il raggio di un'esplorazione
    /// RIUSCITA, ogni gruppo avversario APPOSTATO non ancora scoperto viene rivelato. La sua casella
    /// entra in `imboscateScoperte[parte]`, che leva l'occultamento (`conoscenza` la torna
    /// confermata e la parte vi vede l'appostato), e il fatto è annotato nel registro col luogo —
    /// del solo giocatore, come gli altri fatti (l'avversario decide sulla propria conoscenza e il
    /// giocatore non apprende le sue scoperte). Deterministica: nessuna estrazione, discende dalla
    /// stessa riuscita dell'esplorazione (§5.4); l'ordine delle caselle è fisso (per id del gruppo).
    func scopriLeImboscate(attorno centro: Cella, per parte: Parte, raggio: Int,
                           in stato: inout StatoCampagna) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        let avversa: Parte = parte == .giocatore ? .avversario : .giocatore
        var scoperte = stato.imboscateScoperte[parte] ?? []
        for g in stato.gruppi(di: avversa)
        where eNascosto(g, stato: stato)
            && stato.griglia.distanza(g.posizione, centro) <= raggio
            && !scoperte.contains(g.posizione) {
            scoperte.insert(g.posizione)
            if parte == .giocatore {
                annota(.imboscataScoperta(casella: g.posizione), in: &stato)
            }
            eventi.append(.imboscataScoperta(parte: parte, casella: g.posizione))
        }
        stato.imboscateScoperte[parte] = scoperte
        return eventi
    }

    /// La DEDUZIONE DELL'ITINERARIO (01 §5.10.1): passo di fine giornata dentro la conoscenza.
    /// Il compito è degli ESPLORATORI (01 §5.10.1): per ciascuna parte, si guardano le colonne
    /// avversarie che una sua formazione di RICOGNIZIONE osserva ora. Se una colonna si è mossa
    /// lungo una strada per due caselle consecutive — la sua ultima posizione nota, adiacente e
    /// su strada, e quella attuale, anch'essa su strada, allineate — se ne deduce che segua
    /// quella strada «fino alla destinazione o a una ramificazione»: le caselle a valle diventano
    /// `presunto` per quella parte, e si annota la deduzione (del solo giocatore). Le presunzioni
    /// si RICALCOLANO ogni giornata dalle osservazioni fresche: una presunzione non più sostenuta
    /// svanisce. Deterministico: nessuna estrazione, ordine dei gruppi e delle caselle fisso.
    /// Simmetrico fra le parti; solo i fatti del giocatore raggiungono il suo registro.
    func deduciGliItinerari(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        for parte in [Parte.giocatore, .avversario] {
            let avversa: Parte = parte == .giocatore ? .avversario : .giocatore
            var nuoviPresunti = Set<Cella>()
            var memoria = stato.ultimaPosizioneNota[parte] ?? [:]
            for colonna in stato.gruppi(di: avversa) {
                let pos = colonna.posizione
                // Solo ciò che un ESPLORATORE della parte osserva ora abilita la deduzione.
                guard osservataDaEsploratore(pos, di: parte, stato: stato) else { continue }
                let precedente = memoria[colonna.id]
                memoria[colonna.id] = pos
                guard let prev = precedente, prev != pos,
                      stato.griglia.adiacenti(prev, pos),
                      stato.mappa.strada(di: prev) != .nessuna,
                      stato.mappa.strada(di: pos) != .nessuna else { continue }
                let proiettate = proiettaItinerario(da: pos, verso: (pos.riga - prev.riga, pos.colonna - prev.colonna),
                                                    stato: stato)
                guard !proiettate.isEmpty else { continue }
                nuoviPresunti.formUnion(proiettate)
                if parte == .giocatore {
                    annota(.direzioneDedotta(casella: pos), in: &stato)
                    eventi.append(.direzioneDedotta(casella: pos))
                }
            }
            stato.presunti[parte] = nuoviPresunti
            stato.ultimaPosizioneNota[parte] = memoria
        }
        return eventi
    }

    /// Vero se una formazione di RICOGNIZIONE della parte osserva ora la casella (01 §5.10.1):
    /// entro il raggio di osservazione ordinario da un proprio esploratore. È ciò che distingue
    /// la deduzione dell'itinerario, compito degli esploratori, dalla semplice osservazione.
    func osservataDaEsploratore(_ cella: Cella, di parte: Parte, stato: StatoCampagna) -> Bool {
        let raggio = valoriCampagna.conoscenza.raggioOsservazione
        return stato.gruppi.values.contains {
            $0.parte == parte && $0.categoria.eRicognizione
                && stato.griglia.distanza($0.posizione, cella) <= raggio
        }
    }

    /// Proietta l'itinerario dedotto lungo una strada, da una casella in una direzione ortogonale,
    /// «fino alla destinazione o a una ramificazione» (01 §5.10.1): le caselle successive finché
    /// sono su strada e dentro la mappa, includendo la ramificazione e fermandosi lì. Una
    /// ramificazione è una casella su strada con un'uscita su strada PERPENDICOLARE alla direzione
    /// di marcia: la colonna potrebbe svoltare, sicché il seguito oltre non è più presumibile. Il
    /// limite del numero di caselle della griglia impedisce ogni ciclo.
    func proiettaItinerario(da origine: Cella, verso direzione: (Int, Int),
                            stato: StatoCampagna) -> Set<Cella> {
        var proiettate = Set<Cella>()
        let (dr, dc) = direzione
        var corrente = Cella(riga: origine.riga + dr, colonna: origine.colonna + dc)
        let massimo = stato.griglia.righe * stato.griglia.colonne
        while proiettate.count < massimo,
              stato.griglia.contiene(corrente),
              stato.mappa.strada(di: corrente) != .nessuna {
            proiettate.insert(corrente)
            // Ramificazione: un'uscita su strada perpendicolare alla direzione. Vi ci si ferma.
            let perpendicolari = [Cella(riga: corrente.riga + dc, colonna: corrente.colonna + dr),
                                  Cella(riga: corrente.riga - dc, colonna: corrente.colonna - dr)]
            let ramifica = perpendicolari.contains {
                stato.griglia.contiene($0) && stato.mappa.strada(di: $0) != .nessuna
            }
            if ramifica { break }
            corrente = Cella(riga: corrente.riga + dr, colonna: corrente.colonna + dc)
        }
        return proiettate
    }

    /// Primo e unico passo realizzato della risoluzione: ogni marcia in corso avanza
    /// di un giorno; quella che raggiunge i giorni totali si compie e il gruppo entra
    /// nella casella di arrivo (01 §5.6.3.3). L'ordine è deterministico (per id). La
    /// casella di arrivo è libera per costruzione, perché la validazione impedisce
    /// che due marce puntino la stessa casella o che una punti una casella occupata.
    func avanzaLeMarce(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        // Le marce AVVERSARIE che si compiono questa giornata — da dove, verso dove, e se la formazione è
        // armata —: gli avvistamenti si valutano DOPO, sulle posizioni settlate (vedi sotto).
        var arriviAvversari: [(da: Cella, a: Cella, armata: Bool, nascosta: Bool)] = []
        // Ciò che il giocatore osservava PRIMA che qualcuno si muovesse (incarico 39): serve a dire il senso
        // di una mossa, che è di chi ha visto la formazione dov'era. Soltanto nelle campagne della terza
        // edizione delle regole: in quelle nate prima nulla cambia, nemmeno il costo di questo passo.
        let diceLeMosse = stato.terzaEdizione
        let vistePrima = diceLeMosse ? caselleOsservate(da: .giocatore, stato: stato) : []
        for id in stato.gruppi.keys.sorted() {
            guard var marcia = stato.gruppi[id]!.marcia else { continue }
            marcia.giorniCompiuti += 1
            if marcia.giorniCompiuti >= marcia.giorniTotali {
                let gruppo = stato.gruppi[id]!
                let partenza = gruppo.posizione
                let nome = gruppo.nome
                let arrivo = marcia.destinazione
                stato.gruppi[id]!.posizione = arrivo
                stato.gruppi[id]!.marcia = nil
                stato.gruppi[id]!.nascostoDal = nil
                stato.gruppi[id]!.rinforzatoDal = nil
                if gruppo.parte == .giocatore {
                    // L'ARRIVO si annuncia — l'evento e il richiamo tattile del completamento
                    // di marcia (02 §11.7.1) — ma NON entra più nel registro (seconda correzione
                    // del titolare, incarico 19): è un fatto che il giocatore ha deciso e già
                    // conosce, e il registro serve a recuperare ciò che è accaduto mentre
                    // guardava altrove. La voce di registro se ne va; l'annuncio resta.
                    eventi.append(.marciaCompiuta(gruppo: id, nome: nome, da: partenza, a: arrivo))
                } else {
                    // Chi parte da un agguato il giocatore non lo vedeva: dov'è arrivato è un avvistamento (incarico 41).
                    let nascosta = stato.quintaEdizione && eNascosto(gruppo, stato: stato)
                        && stato.imboscateScoperte[.giocatore]?.contains(partenza) != true
                    arriviAvversari.append((partenza, arrivo, gruppo.categoria.eArmata, nascosta))
                    // L'ultimo passo, per lo stratega (incarico 40): dove il gruppo stava, e quando è tornato
                    // l'ultima volta sui suoi passi.
                    if stato.quartaEdizione, gruppo.categoria.eArmata {
                        stato.gruppi[id]!.ultimoPasso = Gruppo.UltimoPasso(
                            lasciata: partenza, giorno: stato.giorno,
                            ripensatoIl: gruppo.ultimoPasso?.lasciata == arrivo ? stato.giorno : gruppo.ultimoPasso?.ripensatoIl)
                    }
                }
            } else {
                stato.gruppi[id]!.marcia = marcia
            }
        }
        // Gli avvistamenti si valutano quando TUTTE le marce si sono compiute, sulle
        // posizioni settlate: l'osservazione a metà del giro dipenderebbe dall'ordine
        // degli identificatori (un gruppo del giocatore nato da una divisione ha id
        // maggiore dell'avversario e si muoverebbe dopo di lui), e darebbe avvistamenti
        // incoerenti con lo stato finale. Una formazione avversaria compiutasi è
        // avvistata se il giocatore la OSSERVA ora (conoscenza confermato, 01 §5.6.11):
        // il fatto e il luogo, senza nome né volume (02 §6.4.1), annunciato e nel registro
        // (02 §8.2.1). Su una casella non osservata non esce nulla, e nessuna informazione
        // raggiunge il giocatore se non dalla sua conoscenza e dal registro.
        //
        // LE MOSSE DETTE COL LORO SENSO (01 §14.5; progetto d'insieme §5.4; incarico 39, chiude S36b), nelle
        // campagne della terza edizione delle regole. Se la formazione è ARMATA e il giocatore la vedeva dov'era
        // — osservava la casella di partenza prima che qualcuno si muovesse —, ciò che apprende non è un
        // avvistamento ma una MOSSA: esce dal proprio quartier generale, vi torna, marcia sul suo, se ne
        // allontana (`SensoDellaMossa`), e dov'è ora; con l'ufficiale che comanda il fronte. E se la vedeva
        // partire da una casella che osserva ancora, ora vuota, e non osserva quella in cui è entrata, apprende
        // che non è più in vista, e nient'altro: dove sia andata non si dice. Chi guarda la mappa vede le stesse
        // due cose — il segno che si sposta, il segno che sparisce —, e nessuna delle due dà più di ciò che la
        // conoscenza già mostra. La formazione che il giocatore NON vedeva partire resta un avvistamento, com'era;
        // così la ricognizione e le formazioni non armate, il cui muoversi non dice nulla dell'ufficiale.
        let ufficiale = diceLeMosse ? ufficialeDelFronte(stato)?.identificatore : nil
        let mappa = stato.mappa
        let riguardaChiOsserva: ((Cella) -> Bool)? = stato.quartaEdizione ? { mappa.nellaMeta(di: .giocatore, $0) } : nil
        for mossa in arriviAvversari {
            let inVista = osservata(mossa.a, da: .giocatore, stato: stato)
            guard diceLeMosse, mossa.armata, !mossa.nascosta, vistePrima.contains(mossa.da) else {
                if inVista {
                    eventi.append(.formazioneAvversariaAvvistata(casella: mossa.a))
                    annota(.formazioneAvversariaAvvistata(casella: mossa.a), in: &stato)
                }
                continue
            }
            // Non è più in vista soltanto se la mappa del giocatore non la mostra più: né dov'è entrata — che
            // un ricordo ancora fresco mostrerebbe (`conoscenza`) —, né dov'era, che osserva e trova vuota.
            guard inVista || (osservata(mossa.da, da: .giocatore, stato: stato)
                              && stato.occupante(di: mossa.da, parte: .avversario) == nil
                              && !ilGiocatoreVedra(mossa.a, stato: stato)) else { continue }
            guard let senso = SensoDellaMossa.di(da: mossa.da, a: inVista ? mossa.a : nil,
                                                 proprio: stato.mappa.quartierGenerale(di: .avversario),
                                                 altrui: stato.mappa.quartierGenerale(di: .giocatore),
                                                 griglia: stato.griglia, riguardaChiOsserva: riguardaChiOsserva) else {
                // Una mossa senza un senso da dire resta l'avvistamento di sempre.
                eventi.append(.formazioneAvversariaAvvistata(casella: mossa.a))
                annota(.formazioneAvversariaAvvistata(casella: mossa.a), in: &stato)
                continue
            }
            let detta = MossaOsservata(senso: senso, da: mossa.da, a: inVista ? mossa.a : nil, ufficiale: ufficiale)
            eventi.append(.mossaAvversariaOsservata(detta))
            annota(.mossaAvversariaOsservata(detta), in: &stato)
        }
        return eventi
    }

    /// Vero se, chiusa questa risoluzione, la mappa del giocatore mostrerà chi sta in quella casella anche senza
    /// osservarla: è un suo quartier generale occupato, che sa sempre (01 §5.18.3.3), oppure ne ha un ricordo
    /// che dopo l'invecchiamento della giornata sarà ancora fresco (`conoscenza`, 01 §5.3). Serve a non dire
    /// «non è più in vista» di una formazione che la mappa mostra ancora.
    func ilGiocatoreVedra(_ casella: Cella, stato: StatoCampagna) -> Bool {
        if stato.quartierGeneraleOccupato(su: casella, da: .avversario) { return true }
        guard let eta = stato.conoscenza[.giocatore]?[casella] else { return false }
        return StatoConoscenza.da(eta: eta + 1, sogliaConfermato: valoriCampagna.conoscenza.sogliaConfermatoInAvvistato) == .confermato
    }

    /// La valutazione dei tagli di rifornimento (01 §5.6.11, §5.2.2): il passo di fine
    /// giornata che, sulla posizione RAGGIUNTA da ciascun gruppo, aggiorna lo stato di
    /// rifornimento. Gira DOPO l'avanzamento delle marce, così una marcia compiuta si
    /// valuta già nella casella d'arrivo. Non decide nulla per il giocatore: registra
    /// fatti non decisi — il taglio, la sosta imposta, la ripresa — con il giorno e il
    /// salto al luogo (02 §6.6). L'ordine è deterministico (per id).
    ///
    /// La precedenza è fissa. Un gruppo IN SOSTA scala un giorno dovuto e, esaurita la
    /// sosta, torna rifornito. Un gruppo IN ZONA è rifornito comunque, perché in zona
    /// il taglio non ha effetto (01 §5.2.2.6). Un gruppo TAGLIATO accumula i turni
    /// senza provviste, mai oltre due: al primo il rifornimento si interrompe, al
    /// secondo scatta la sosta imposta di due turni (01 §5.2.2.4). Un gruppo di nuovo
    /// rifornito lungo la catena, che aveva patito il taglio senza arrivare alla sosta,
    /// riprende. Il malus dei turni senza provviste agisce altrove, sui parametri del
    /// reparto, e mai sul volume (01 §5.2.2.3): qui si tiene solo il conto.
    func valutaITagliDiRifornimento(_ stato: inout StatoCampagna) -> [EventoCampagna] {
        var eventi: [EventoCampagna] = []
        for id in stato.gruppi.keys.sorted() {
            let gruppo = stato.gruppi[id]!
            // Le formazioni di RICOGNIZIONE non sono soggette al taglio (01 §5.15): vivono di
            // autonomia, il loro costo è il rischio (01 §5.4). Si saltano, e i loro contatori
            // di rifornimento restano a zero (invariante `rifornimento_fuori_intervallo`).
            guard !gruppo.esenteDalTaglio else { continue }
            let casella = gruppo.posizione
            // Il rifornimento dell'AVVERSARIO segue le stesse regole (nessuna asimmetria,
            // 01 §5.2.2), ma i suoi fatti NON raggiungono il giocatore: non entrano nel
            // suo registro né nei suoi annunci, o gli darebbero informazione che la sua
            // conoscenza non gli ha dato (01 §5.6.11). Lo stato si aggiorna per entrambe
            // le parti; annuncio e registro sono del solo giocatore. `riporta` è il punto
            // unico che lo rende impossibile per costruzione, non per disciplina.
            func riporta(_ evento: EventoCampagna, _ fatto: FattoRegistrato) {
                guard gruppo.parte == .giocatore else { return }
                eventi.append(evento)
                annota(fatto, in: &stato)
            }

            // I VIVERI (01 §5.6.5; incarico 39; RDA-225): valgono nelle campagne della terza edizione. `oltre`
            // dice se il gruppo chiude la giornata oltre la portata della propria catena.
            let viveri = viveri(per: stato)
            let oltre = oltreLaCatena(gruppo, stato: stato)

            // In sosta: si scala un giorno dovuto. All'ultimo, il gruppo è di nuovo
            // rifornito e i turni senza provviste si azzerano; la ripresa si annota.
            if gruppo.sostaDovuta > 0 {
                stato.gruppi[id]!.sostaDovuta -= 1
                // Chi sosta dentro la portata della catena non conta viveri: una battaglia perduta può
                // averlo riportato nella propria metà a sosta cominciata.
                if !oltre { stato.gruppi[id]!.viveri = nil }
                if stato.gruppi[id]!.sostaDovuta == 0 {
                    stato.gruppi[id]!.turniSenzaProvviste = 0
                    if let viveri, oltre {
                        // LA RACCOLTA (01 §5.6.5: «oltre il raggio non si muore, ci si ferma»): chi compie la
                        // sosta oltre la portata della catena ha raccolto di che vivere per i giorni dei valori.
                        stato.gruppi[id]!.viveri = viveri.giorniDallaRaccolta
                        riporta(.viveri(gruppo: id, nome: gruppo.nome, casella: casella, fatto: .raccolti,
                                        giorni: viveri.giorniDallaRaccolta),
                                .viveri(gruppo: gruppo.nome, casella: casella, fatto: .raccolti,
                                        giorni: viveri.giorniDallaRaccolta))
                    } else {
                        stato.gruppi[id]!.viveri = nil
                        riporta(.rifornimentoRipreso(gruppo: id, nome: gruppo.nome, casella: casella),
                                .rifornimentoRipreso(gruppo: gruppo.nome, casella: casella))
                    }
                }
                continue
            }

            // In zona: rifornito comunque. Se veniva da un digiuno, la zona lo chiude e
            // il rifornimento riprende.
            if rifornitoDaUnaZona(gruppo, stato: stato) {
                stato.gruppi[id]!.viveri = nil
                if gruppo.turniSenzaProvviste > 0 {
                    stato.gruppi[id]!.turniSenzaProvviste = 0
                    riporta(.rifornimentoRipreso(gruppo: id, nome: gruppo.nome, casella: casella),
                            .rifornimentoRipreso(gruppo: gruppo.nome, casella: casella))
                }
                continue
            }

            // OLTRE LA PORTATA DELLA CATENA il gruppo consuma ciò che porta: un giorno di viveri per giornata
            // chiusa là. Il gioco lo dice quando esce dalla portata, e quando gli restano i giorni
            // dell'avviso. Finiti i viveri è senza provviste, col corso di sempre (01 §5.2.2.4): il primo
            // giorno, poi il secondo con la sosta imposta di due turni.
            if let viveri, oltre {
                let aveva = gruppo.viveri ?? autonomia(di: gruppo.parte, stato: stato) ?? viveri.autonomia
                if aveva > 0 {
                    let restano = aveva - 1
                    stato.gruppi[id]!.viveri = restano
                    // Chi era stato tagliato nella propria metà e ne è uscito mangia ciò che porta.
                    if gruppo.turniSenzaProvviste > 0 {
                        stato.gruppi[id]!.turniSenzaProvviste = 0
                        riporta(.rifornimentoRipreso(gruppo: id, nome: gruppo.nome, casella: casella),
                                .rifornimentoRipreso(gruppo: gruppo.nome, casella: casella))
                    }
                    var fatto: FattoDeiViveri?
                    if gruppo.viveri == nil { fatto = .oltreLaCatena }
                    else if restano == viveri.avvisoAGiorni, restano > 0 { fatto = .scarsi }
                    if let fatto {
                        riporta(.viveri(gruppo: id, nome: gruppo.nome, casella: casella, fatto: fatto, giorni: restano),
                                .viveri(gruppo: gruppo.nome, casella: casella, fatto: fatto, giorni: restano))
                    }
                } else {
                    switch gruppo.turniSenzaProvviste {
                    case 0:
                        stato.gruppi[id]!.turniSenzaProvviste = 1
                        riporta(.viveri(gruppo: id, nome: gruppo.nome, casella: casella, fatto: .finiti, giorni: 0),
                                .viveri(gruppo: gruppo.nome, casella: casella, fatto: .finiti, giorni: 0))
                    case 1:
                        stato.gruppi[id]!.turniSenzaProvviste = 2
                        stato.gruppi[id]!.sostaDovuta = 2
                        riporta(.sostaDiRifornimento(gruppo: id, nome: gruppo.nome, casella: casella),
                                .sostaDiRifornimento(gruppo: gruppo.nome, casella: casella))
                    default:
                        break
                    }
                }
                continue
            }
            // Dentro la portata della catena i viveri sono quelli dell'autonomia, per intero.
            if viveri != nil { stato.gruppi[id]!.viveri = nil }

            // Tagliato: si accumula un turno senza provviste, mai oltre due. Al primo il
            // rifornimento si interrompe; al secondo scatta la sosta imposta di due turni.
            if rifornimentoTagliato(di: gruppo, stato: stato) {
                switch gruppo.turniSenzaProvviste {
                case 0:
                    stato.gruppi[id]!.turniSenzaProvviste = 1
                    riporta(.rifornimentoInterrotto(gruppo: id, nome: gruppo.nome, casella: casella),
                            .rifornimentoInterrotto(gruppo: gruppo.nome, casella: casella))
                case 1:
                    stato.gruppi[id]!.turniSenzaProvviste = 2
                    stato.gruppi[id]!.sostaDovuta = 2
                    riporta(.sostaDiRifornimento(gruppo: id, nome: gruppo.nome, casella: casella),
                            .sostaDiRifornimento(gruppo: gruppo.nome, casella: casella))
                default:
                    // A due turni senza provviste senza sosta già dovuta non si arriva:
                    // il secondo taglio impone sempre la sosta, gestita dal ramo di sopra.
                    break
                }
                continue
            }

            // Rifornito lungo la catena: se veniva da un digiuno mai sfociato in sosta —
            // l'ha spezzato muovendosi al riparo — il rifornimento riprende.
            if gruppo.turniSenzaProvviste > 0 {
                stato.gruppi[id]!.turniSenzaProvviste = 0
                riporta(.rifornimentoRipreso(gruppo: id, nome: gruppo.nome, casella: casella),
                        .rifornimentoRipreso(gruppo: gruppo.nome, casella: casella))
            }
        }
        return eventi
    }

    /// Annota un fatto nel registro della campagna (01 §5.17, 02 §6.6). Il giorno
    /// è quello corrente al momento del fatto e resta scritto nella voce.
    public func annota(_ fatto: FattoRegistrato, in stato: inout StatoCampagna) {
        stato.registro.append(VoceRegistro(numero: stato.prossimoNumeroVoce,
                                           giorno: stato.giorno, fatto: fatto))
        stato.prossimoNumeroVoce += 1
    }
}
