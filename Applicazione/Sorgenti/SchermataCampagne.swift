import UIKit
import Dati
import Motore
import Segnali
import Sessione

/// LA SCHERMATA DELLE CAMPAGNE (01 §5.6.10, §5.6.10.1, §5.6.10.2; 02 §6.5.4.1; progetto d'insieme §4.3.1;
/// incarico 38): il livello di mezzo dell'architettura dei luoghi — patria, campagne, fronte. È il solo punto
/// in cui i fronti aperti si vedono tutti insieme: di ciascuno dice la data, quanti gruppi attendono un
/// ordine, se è bloccato e quale è rimasto indietro. Da qui si apre un fronte contro un territorio, si entra
/// in un fronte aperto, e vi si chiamano le formazioni dalla patria; e qui si vede il mondo: di chi è ogni
/// territorio, chi lo comanda, che cosa rende, come vi si arriva.
///
/// Il linguaggio è quello della patria (00 §7): una colonna che scorre, letta nell'ordine in cui è disposta;
/// il tocco magico per l'informazione di stato complessiva; il gesto di fuga per risalire in patria.
/// L'interfaccia non calcola un dato di gioco (00 §3.2): le date e i limiti li chiede alla partita del regno,
/// e le frasi le compone il traduttore dei Segnali.
@MainActor
final class SchermataCampagne: UIViewController {

    private let partita: PartitaRegno
    private var stato: StatoRegno?
    private var aperti: [PartitaRegno.FronteAperto] = []
    private var situazioni: [IdentificatoreDati: SituazioneDelFronte] = [:]
    var alTermine: (() -> Void)?

    private let colonna = UIStackView()
    private var scorrimento: UIScrollView?
    private let titolo = UILabel()
    private let etichettaStato = UILabel()
    private let corpo = UIStackView()
    private var fuocoDApertura = false

    init(partita: PartitaRegno) {
        self.partita = partita
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { nil }

    private var testi: Testi { partita.ambiente.testi }
    private var traduttore: TraduttoreEventiRegno { TraduttoreEventiRegno(testi: testi) }
    private var segnali: PuntoSegnali { partita.ambiente.segnali }
    private var fase: Fase { stato?.fase ?? partita.valori.faseIniziale }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        colonna.axis = .vertical
        colonna.spacing = 12
        scorrimento = ColonnaScorrevole.monta(colonna, in: view, centrata: false)
        titolo.text = testi.frase("campagne.titolo").testo
        TestoDinamico.applica(titolo, stile: .largeTitle)
        titolo.accessibilityTraits = .header
        colonna.addArrangedSubview(titolo)
        colonna.addArrangedSubview(TestoDinamico.applica(etichettaStato, stile: .title3))
        etichettaStato.accessibilityIdentifier = "campagne.stato"
        corpo.axis = .vertical
        corpo.spacing = 12
        colonna.addArrangedSubview(corpo)
        Task { await carica() }
    }

    /// Il fuoco d'apertura parte alla comparsa, sul titolo, che esiste da subito (05 §10.3, lettera f).
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard presentedViewController == nil, !fuocoDApertura else { return }
        fuocoDApertura = true
        Fuoco.sposta(a: titolo, perche: .schermataAperta)
    }

    // MARK: - Lettura e ricostruzione

    /// Legge il regno e i fronti aperti. Un fronte concluso il cui esito non era ancora arrivato in patria lo
    /// porta adesso, con la sua dichiarazione di conclusione.
    private func carica() async {
        let conclusi = (try? await partita.riportaGliEsiti()) ?? []
        await aggiorna()
        if !conclusi.isEmpty { mostraLeConclusioni(conclusi) }
    }

    /// Rilegge lo stato e ricostruisce la colonna: i fronti aperti cambiano di numero e di stato a ogni
    /// ritorno da un fronte, e la schermata è allora un'altra.
    private func aggiorna() async {
        stato = await partita.stato
        aperti = (try? await partita.frontiAperti()) ?? []
        var lette: [IdentificatoreDati: SituazioneDelFronte] = [:]
        for fronte in aperti { lette[fronte.territorio] = PonteRegnoCampagna.situazione(di: await fronte.partita.stato) }
        situazioni = lette
        ricostruisci()
    }

    /// Di quante giornate un fronte è avanti sul più arretrato degli altri aperti, e qual è; nullo se è solo.
    private func avanti(_ territorio: IdentificatoreDati) -> (giornate: Int, indietro: IdentificatoreDati)? {
        guard let mia = situazioni[territorio]?.data?.giorno else { return nil }
        var arretrato: (territorio: IdentificatoreDati, giorno: Int)?
        for fronte in aperti where fronte.territorio != territorio {
            guard let giorno = situazioni[fronte.territorio]?.data?.giorno else { continue }
            if arretrato.map({ giorno < $0.giorno }) ?? true { arretrato = (fronte.territorio, giorno) }
        }
        return arretrato.map { (max(0, mia - $0.giorno), $0.territorio) }
    }

    private func rigaDelFronte(_ fronte: PartitaRegno.FronteAperto) -> String {
        guard let situazione = situazioni[fronte.territorio] else {
            return testi.frase("patria.campagna_aperta", traduttore.fronte(fronte.territorio)).testo
        }
        return traduttore.fronteAperto(fronte.territorio, attaccante: fronte.attaccante, situazione: situazione,
                                       avantiDi: avanti(fronte.territorio))
    }

    private func intestazione(_ chiave: String) -> UILabel { intestazione(testo: testi.frase(chiave).testo) }
    private func intestazione(testo: String) -> UILabel {
        let etichetta = TestoDinamico.applica(UILabel(), stile: .title2)
        etichetta.text = testo
        etichetta.accessibilityTraits = .header
        return etichetta
    }

    private func riga(_ testo: String, identificatore: String) -> UILabel {
        let etichetta = TestoDinamico.applica(UILabel(), stile: .body)
        etichetta.text = testo
        etichetta.accessibilityIdentifier = identificatore
        return etichetta
    }

    private func comando(_ titolo: String, identificatore: String, _ azione: @escaping () -> Void) -> PulsanteMultiriga {
        let pulsante = PulsanteMultiriga.crea(titolo: titolo, stile: .body)
        pulsante.accessibilityIdentifier = identificatore
        pulsante.addAction(UIAction { _ in azione() }, for: .touchUpInside)
        return pulsante
    }

    private func ricostruisci() {
        guard let stato else { return }
        for vista in corpo.arrangedSubviews { vista.removeFromSuperview() }
        etichettaStato.text = statoComplessivo()

        // I FRONTI APERTI: di ciascuno la riga dello stato, e subito i suoi due comandi.
        corpo.addArrangedSubview(intestazione("patria.fronti_dell_anno"))
        if stato.frontiDellAnno.isEmpty {
            corpo.addArrangedSubview(riga(testi.frase("campagne.nessun_fronte").testo, identificatore: "campagne.nessun_fronte"))
        }
        for fronte in aperti {
            let territorio = fronte.territorio
            let nome = traduttore.fronte(territorio)
            corpo.addArrangedSubview(riga(rigaDelFronte(fronte), identificatore: "campagne.fronte." + territorio))
            corpo.addArrangedSubview(comando(testi.frase("campagne.entra", nome).testo,
                                             identificatore: "campagne.entra." + territorio) { [weak self] in
                self?.entra(nel: territorio)
            })
            corpo.addArrangedSubview(comando(testi.frase("campagne.chiama", nome).testo,
                                             identificatore: "campagne.chiama." + territorio) { [weak self] in
                self?.scegliChiChiamare(sul: territorio)
            })
        }
        // I fronti conclusi nell'anno: com'è finito ciascuno, e che cosa ha fatto del territorio.
        for concluso in stato.frontiDellAnno where !concluso.eAperto {
            corpo.addArrangedSubview(riga(traduttore.fronteConcluso(concluso, conIlMondo: partita.motore.haIlMondo),
                                          identificatore: "campagne.concluso." + concluso.territorio))
        }
        if !stato.momento.eInverno {
            corpo.addArrangedSubview(comando(testi.frase("campagne.apri_fronte").testo,
                                             identificatore: "campagne.apri_fronte") { [weak self] in
                Task { await self?.offriLaSceltaDelTerritorio() }
            })
        }

        // IL MONDO: ogni territorio, di chi è e come vi si arriva.
        if partita.motore.haIlMondo {
            // Dal secondo regno in poi i territori stanno sotto il nome di chi confina adesso, e quelli dei regni vinti in
            // coda sotto la loro intestazione (01 §5.6.10; incarico 42; chiude S36e): chi ascolta trova per primi quelli da
            // prendere.
            let confinante = stato.regnoAvversario?.identificatore
            if let confinante {
                corpo.addArrangedSubview(intestazione(testo: testi.frase("campagne.territori_del_regno", traduttore.regno(confinante)).testo))
            } else {
                corpo.addArrangedSubview(intestazione("campagne.territori"))
            }
            if stato.regnoAvversario?.eVinto == true {
                corpo.addArrangedSubview(riga(testi.frase("patria.regno_vinto").testo, identificatore: "campagne.regno_vinto"))
            }
            let delRegno = partita.valori.frontiDelRegno(dopo: stato.regniVinti ?? 0)
            let vinti = confinante == nil ? [] : partita.motore.mondo(stato).filter { voce in !delRegno.contains { $0.identificatore == voce.identificatore } }
            for (posto, voce) in (delRegno + vinti).enumerated() {
                if posto == delRegno.count { corpo.addArrangedSubview(intestazione("campagne.territori_vinti")) }
                let tuo = stato.possiede(voce.identificatore)
                corpo.addArrangedSubview(riga(
                    traduttore.territorio(voce, tuo: tuo, ufficiale: tuo ? nil : partita.ufficiale(del: voce.identificatore, stato: stato),
                                          raggiungibile: partita.motore.raggiungibile(voce, stato: stato),
                                          fortificato: stato.ce(.fortezza, su: voce.identificatore), fase: stato.fase),
                    identificatore: "campagne.territorio." + voce.identificatore))
            }
        }
        corpo.addArrangedSubview(comando(testi.frase("campagne.torna").testo, identificatore: "campagne.torna") { [weak self] in
            self?.alTermine?()
        })
    }

    /// L'INFORMAZIONE DI STATO COMPLESSIVA (01 §5.6.10.1): quanti fronti sono aperti, e di ciascuno la riga —
    /// la data, i gruppi da muovere, lo scarto, il blocco.
    private func statoComplessivo() -> String {
        var testo = stato?.regnoAvversario?.identificatore.map { testi.frase("campagne.contro_regno", traduttore.regno($0)).testo }
            ?? testi.frase("campagne.contro").testo
        guard !aperti.isEmpty else {
            return testi.frase("campagne.stato", testo, testi.frase("campagne.nessun_fronte").testo).testo
        }
        testo = testi.frase("campagne.stato", testo, testi.frase("campagne.fronti_aperti", aperti.count).testo).testo
        return testo
    }

    private func informazioneDiStato() -> String {
        var testo = statoComplessivo()
        for fronte in aperti { testo = testi.frase("campagne.stato", testo, rigaDelFronte(fronte)).testo }
        return testo
    }

    private func annuncia(_ testo: String, interrompente: Bool = false) {
        segnali.annuncia(TestoLocalizzato(testo: testo, lingua: testi.lingua), interrompente: interrompente)
    }

    private func elemento(_ identificatore: String) -> UIView? {
        corpo.arrangedSubviews.first { $0.accessibilityIdentifier == identificatore }
    }

    // MARK: - Aprire un fronte

    /// Se il regno rifiuterebbe un fronte su qualunque territorio, il rifiuto si dichiara PRIMA di aprire la
    /// scelta (S29q, punto c; incarico 32): il motivo è quello della validazione.
    private func offriLaSceltaDelTerritorio() async {
        guard let stato else { return }
        var motivo: MotivoNonValidoRegno?
        var attaccabili: [FronteDelRegno] = []
        for voce in partita.motore.mondo(stato) {
            let esito = await partita.anteprima(.apriCampagna(fronte: voce.identificatore))
            if esito.eValido { attaccabili.append(voce) } else if !stato.possiede(voce.identificatore) {
                // Fra i motivi si dice quello di un territorio che non è già del regno, e per primo quello
                // che non è la distanza: «non hai un gruppo armato da mandare» conta più di «non vi arrivi».
                if motivo == nil || motivo == .territorioNonRaggiungibile { motivo = esito.motivo ?? motivo }
            }
        }
        guard !attaccabili.isEmpty else {
            // L'annuncio di un rifiuto: il regno vinto, o il motivo della validazione. Nessun fuoco lo segue.
            let rifiuto = stato.regnoAvversario?.eVinto == true ? testi.frase("patria.regno_vinto").testo
                                                                 : motivo.map { traduttore.motivo($0, fase: fase).testo }
            if let rifiuto { annuncia(rifiuto) }
            return
        }
        var voci: [VocePannello] = []
        for voce in attaccabili {
            let formato = partita.mappa(delFronte: voce.identificatore)
            let titolo = traduttore.territorioDaAttaccare(voce.identificatore, righe: formato?.righe, colonne: formato?.colonne,
                                                          ufficiale: partita.ufficiale(del: voce.identificatore, stato: stato),
                                                          notizia: stato.notizia(di: voce.identificatore),
                                                          fortificato: stato.ce(.fortezza, su: voce.identificatore))
            voci.append(VocePannello(titolo: titolo, stile: .ordinaria) { [weak self] in
                // Il pannello si chiude e la schermata cambia: gli annunci dell'apertura li accompagnano.
                Fuoco.staPerSpostarsi()
                Task { await self?.apri(su: voce.identificatore) }
            })
        }
        // Chi rinuncia torna sul comando da cui la scelta si era aperta (02 §5.7).
        voci.append(VocePannello(titolo: testi.frase("pannello.chiudi").testo, stile: .congedo) { [weak self] in
            Fuoco.sposta(a: self?.elemento("campagne.apri_fronte"), perche: .schermataChiusa)
        })
        present(PannelloAzioni(titolo: testi.frase("patria.scegli_fronte").testo, voci: voci), animated: false)
    }

    private func apri(su territorio: IdentificatoreDati) async {
        do {
            let aperto = try await partita.apriFronte(su: territorio)
            if let motivo = aperto.esito.motivo {
                annuncia(traduttore.motivo(motivo, fase: fase).testo)
                return
            }
            await aggiorna()
            if let preso = aperto.presoSenzaDifesa {
                // Nessuno lo difendeva: nessuna mappa si apre, e il fronte si dichiara concluso.
                let concluso = stato?.frontiDellAnno.last { $0.territorio == territorio }
                mostraLeConclusioni([PartitaRegno.FronteConcluso(
                    esito: preso, sorte: concluso.flatMap { partita.sorte(di: $0) }, nesso: nil,
                    giornoDiApertura: concluso?.giornoDiApertura ?? preso.giornate)])
                return
            }
            guard let nuova = aperto.campagna else { return }
            // Il pannello della scelta si è appena congedato, e VoiceOver sta ancora rifocalizzando questa
            // schermata: presentata subito, la mappa perdeva il proprio fuoco d'apertura (incarico 32).
            try? await Task.sleep(nanoseconds: UInt64(Fuoco.attesaDelSistema * 1_000_000_000))
            presenta(nuova, territorio: territorio)
        } catch {
            annuncia(testi.frase("patria.campagna_non_apribile").testo, interrompente: true)
        }
    }

    // MARK: - Entrare in un fronte

    private func entra(nel territorio: IdentificatoreDati) {
        Task {
            await aggiorna()
            guard let fronte = aperti.first(where: { $0.territorio == territorio }) else {
                annuncia(testi.frase("patria.campagna_non_apribile").testo, interrompente: true)
                return
            }
            presenta(fronte.partita, territorio: territorio)
        }
    }

    /// Entra nel fronte: la mappa di campagna (02 §6.5.4). Uscendone si torna qui; se il fronte vi si conclude,
    /// la mappa lo dice e si torna qui con la dichiarazione di conclusione. La mappa riceve di che dire il
    /// blocco: di quanto il fronte è avanti, su quale, e a quante giornate si blocca (01 §5.6.9.3).
    private func presenta(_ campagna: PartitaCampagna, territorio: IdentificatoreDati) {
        let schermata = SchermataMappaCampagna(partita: campagna)
        schermata.modalPresentationStyle = .fullScreen
        schermata.scartoDelFronte = { [weak self] in await self?.scarto(del: territorio) }
        schermata.passaAlFronte = { [weak self] avanti in await self?.passa(dal: territorio, avanti: avanti) ?? .fronteUnico }
        schermata.alTermine = { [weak self] in
            self?.dismiss(animated: false) { Task { await self?.tornato(dal: territorio) } }
        }
        schermata.allaConclusione = { [weak self] in
            self?.dismiss(animated: false) { Task { await self?.tornato(dal: territorio) } }
        }
        present(schermata, animated: false)
        Fuoco.azzeraRegistro()
    }

    /// IL PASSAGGIO DIRETTO DA UN FRONTE ALL'ALTRO (02 §6.7, §7.3; incarico 39, chiude S36g): dalla mappa di un
    /// fronte, col rotore dei fronti attivi, si va al fronte aperto SUCCESSIVO che non sia bloccato — nell'ordine
    /// in cui si sono aperti, in giro; il precedente per chi scorre all'indietro — senza fermarsi su questa
    /// schermata, che resta sotto: la mappa che si lascia si congeda e quella dell'altro fronte compare, col suo
    /// fuoco d'apertura e i suoi annunci, che dicono dove si è arrivati. I limiti dei calendari si rileggono
    /// prima di scegliere, sicché «bloccato» è vero adesso. Un fronte già concluso non è attivo: il suo esito
    /// si dichiara tornando qui. Il gesto di fuga resta quello di sempre, e risale di un livello.
    private func passa(dal territorio: IdentificatoreDati, avanti: Bool) async -> SchermataMappaCampagna.PassaggioDiFronte {
        guard let aperti = try? await partita.frontiAperti(),
              let posto = aperti.firstIndex(where: { $0.territorio == territorio }) else { return .fronteUnico }
        var altri = Array(aperti[(posto + 1)...] + aperti[..<posto])
        if !avanti { altri.reverse() }
        var bloccati = 0
        for altro in altri {
            let stato = await altro.partita.stato
            guard stato.conclusione == nil else { continue }
            guard !stato.eBloccato else { bloccati += 1; continue }
            // La schermata cambia, e il fuoco andrà sulla mappa dell'altro fronte: i suoi annunci lo accompagnano.
            Fuoco.staPerSpostarsi()
            dismiss(animated: false) { [weak self] in self?.presenta(altro.partita, territorio: altro.territorio) }
            return .passato
        }
        return bloccati > 0 ? .altriBloccati : .fronteUnico
    }

    /// Lo scarto di un fronte dagli altri aperti, letto adesso: per ciò che la mappa dichiara entrandovi e a
    /// ogni giornata chiusa.
    private func scarto(del territorio: IdentificatoreDati) async -> SchermataMappaCampagna.ScartoDelFronte? {
        guard let mondo = partita.valori.mondo, let aperti = try? await partita.frontiAperti(), aperti.count > 1,
              let mio = aperti.first(where: { $0.territorio == territorio }) else { return nil }
        let giorno = await mio.partita.stato.giorno
        var arretrato: (territorio: IdentificatoreDati, giorno: Int)?
        for altro in aperti where altro.territorio != territorio {
            let suo = await altro.partita.stato.giorno
            if arretrato.map({ suo < $0.giorno }) ?? true { arretrato = (altro.territorio, suo) }
        }
        guard let arretrato else { return nil }
        return SchermataMappaCampagna.ScartoDelFronte(
            giornate: max(0, giorno - arretrato.giorno), indietro: traduttore.fronte(arretrato.territorio),
            massimo: mondo.scartoMassimoFraIFronti, avviso: mondo.avvisoDelloScarto,
            bloccato: await mio.partita.stato.eBloccato)
    }

    /// Al ritorno da un fronte: se si è concluso l'esito arriva in patria e si dichiara; altrimenti la schermata
    /// si aggiorna e il fuoco torna sul comando da cui si era entrati.
    private func tornato(dal territorio: IdentificatoreDati) async {
        let conclusi = (try? await partita.riportaGliEsiti()) ?? []
        await aggiorna()
        if !conclusi.isEmpty {
            mostraLeConclusioni(conclusi)
            return
        }
        Fuoco.sposta(a: elemento("campagne.entra." + territorio) ?? titolo, perche: .schermataChiusa)
    }

    /// Le dichiarazioni di conclusione dei fronti conclusi, una dopo l'altra (05 §9.3): voci in ordine fisso,
    /// una frase ciascuna, e fra esse ciò che il fronte fa del territorio. Congedata l'ultima il fuoco torna in testa.
    private func mostraLeConclusioni(_ conclusi: [PartitaRegno.FronteConcluso]) {
        guard let primo = conclusi.first else { return }
        let schermata = SchermataResoconto(
            voci: traduttore.dichiarazioneDiConclusione(primo.esito, premi: partita.premi(per: primo.esito), fase: fase,
                                                        apertoIlGiorno: primo.giornoDiApertura,
                                                        nesso: primo.nesso, territorio: primo.sorte),
            testi: testi, chiaveTitolo: "conclusione.titolo", chiaveCongedo: "campagne.torna_alle_campagne")
        schermata.modalPresentationStyle = .fullScreen
        let restanti = Array(conclusi.dropFirst())
        schermata.alTermine = { [weak self] in
            guard let self else { return }
            if restanti.isEmpty {
                self.scorrimento?.setContentOffset(.zero, animated: false)
                Fuoco.sposta(a: self.titolo, perche: .schermataAperta)
            } else {
                self.mostraLeConclusioni(restanti)
            }
        }
        present(schermata, animated: false)
    }

    // MARK: - Chiamare dalla patria

    /// La chiamata dalla patria (progetto d'insieme §5.2; chiude S35a): si sceglie fra le formazioni che sono in
    /// patria, ciascuna con ciò che ha; chiamata, arriva al quartier generale di quel fronte dopo le giornate
    /// di viaggio. Il fuoco torna sul comando da cui si era partiti.
    private func scegliChiChiamare(sul territorio: IdentificatoreDati) {
        guard let stato else { return }
        let origine = elemento("campagne.chiama." + territorio)
        let chiamabili = stato.forze.formazioni.filter { stato.forze.siPuoChiamare($0.nome) }
        guard !chiamabili.isEmpty else {
            annuncia(testi.frase("campagne.nessuna_da_chiamare").testo)
            return
        }
        let schermata = SchermataScelta(
            titolo: testi.frase("campagne.chiama", traduttore.fronte(territorio)).testo,
            domanda: testi.frase("campagne.scegli_formazione", traduttore.fronte(territorio)).testo,
            voci: chiamabili.map { traduttore.formazione($0) }, congedo: testi.frase("pannello.chiudi").testo)
        schermata.modalPresentationStyle = .fullScreen
        schermata.allaScelta = { [weak self] indice in
            Fuoco.sposta(a: origine, perche: .schermataChiusa)
            Task { await self?.chiama(chiamabili[indice].nome, sul: territorio) }
        }
        schermata.alCongedo = { Fuoco.sposta(a: origine, perche: .schermataChiusa) }
        sceltaAperta = schermata
        present(schermata, animated: false)
        Fuoco.sposta(a: nil, perche: .schermataAperta)
    }
    /// La scelta della formazione in corso, se ce n'è una: attrezzo per le prove ospitate.
    private weak var sceltaAperta: SchermataScelta?

    private func chiama(_ unita: IdentificatoreDati, sul territorio: IdentificatoreDati) async {
        guard let esito = try? await partita.chiama(unita, sul: territorio) else { return }
        if let motivo = esito.motivo {
            annuncia(traduttore.motivo(motivo, fase: fase).testo)
            return
        }
        // La riga del fronte cambia sul posto, e il fuoco resta dov'è (00 §11.3).
        stato = await partita.stato
        if let fronte = aperti.first(where: { $0.territorio == territorio }) {
            situazioni[territorio] = PonteRegnoCampagna.situazione(di: await fronte.partita.stato)
            (elemento("campagne.fronte." + territorio) as? UILabel)?.text = rigaDelFronte(fronte)
        }
    }

    // MARK: - Gesti (02 §6.7)

    /// Il tocco magico richiama l'informazione di stato complessiva senza lasciare la schermata.
    override func accessibilityPerformMagicTap() -> Bool {
        guard stato != nil else { return false }
        annuncia(informazioneDiStato(), interrompente: true)
        return true
    }

    /// Il gesto di fuga risale di un livello: dalle campagne alla patria.
    override func accessibilityPerformEscape() -> Bool {
        alTermine?()
        return true
    }

    // MARK: - Attrezzi per le prove ospitate

    func aggiornaPerProva() async { await carica() }
    func apriPerProva(su territorio: IdentificatoreDati) async { await apri(su: territorio) }
    func chiamaPerProva(_ unita: IdentificatoreDati, sul territorio: IdentificatoreDati) async { await chiama(unita, sul: territorio) }
    func tornatoPerProva(dal territorio: IdentificatoreDati) async { await tornato(dal: territorio) }
    func scegliChiChiamarePerProva(sul territorio: IdentificatoreDati) { scegliChiChiamare(sul: territorio) }
    func offriLaSceltaDelTerritorioPerProva() async { await offriLaSceltaDelTerritorio() }
    func informazioneDiStatoPerProva() -> String { informazioneDiStato() }
    var corpoPerProva: UIStackView { corpo }
    var colonnaPerProva: UIStackView { colonna }
    var sceltaPerProva: SchermataScelta? { sceltaAperta }
    var partitaPerProva: PartitaRegno { partita }
}
