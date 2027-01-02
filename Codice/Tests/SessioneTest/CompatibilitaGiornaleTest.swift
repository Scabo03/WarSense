import XCTest
import Sessione
import Motore
import Dati

/// Blocco della codifica del giornale (incarico fase B): il giornale è anche il
/// formato di salvataggio, e se la codifica degli enumerativi con valori associati
/// si sposta, le partite aperte dei tester non si riaprono più (00 §15).
///
/// La composizione dei gruppi (01 §5.6.0) non aggiunge alcun caso agli enumerativi
/// del giornale, ma cambia la FORMA di `ScenarioCampagna` — ogni gruppo iniziale
/// porta ora la propria composizione — e quindi la codifica di `FondazioneCampagna`,
/// che lo iscrive. Il campione di `fondazioneCampagna` è stato perciò rigenerato con
/// la composizione, ed è il solo toccato; il suo `versione_schema` sale a 4, valore
/// che `FondazioneCampagna.schemaCorrente` porta perché un giornale di versione 3 —
/// gruppi senza composizione — non ha da dove leggere il volume e non si riapre
/// (00 §15.2). Gli altri campioni continuano a ricodificarsi byte per byte identici:
/// la codifica sintetizzata usa il NOME del caso come chiave, e i casi non sono
/// cambiati.
///
/// Storia dello schema di campagna: 2 da quando il comando di marcia trasporta il
/// costo (RDA-75); 3 dalla marcia lunga e dalla risoluzione di fine giornata; 4 dalla
/// composizione e dal volume.
///
/// ## Perché la copertura è imposta da una catena di errori di compilazione
///
/// La forma precedente di questa prova confrontava i casi trovati nei campioni con
/// un insieme di nomi scritto a mano. Un caso aggiunto all'enumerativo senza il
/// proprio campione non compariva né nei campioni né nel letterale, i due insiemi
/// restavano uguali e la prova PASSAVA: la protezione che `stato-avanzamento.md`
/// le attribuiva non esisteva per nessuno dei tre tipi.
///
/// La forma attuale lega ciascun tipo a uno SPECCHIO privo di valori associati e
/// quindi `CaseIterable`, con due funzioni totali ed esaustive per ciascuna
/// coppia. Aggiungere un caso al tipo vero non compila `specie(di:)`; aggiungerlo
/// allo specchio per far compilare quella non compila `esemplare(di:)`, che
/// obbliga a COSTRUIRE il valore; e a quel punto la prova pretende che la chiave
/// codificata di quel valore compaia nei campioni committati. Nessun anello della
/// catena si può saltare, e i primi due sono errori di compilazione.
///
/// Serve adesso e non alla prossima unità: RDA-76 e `impatto-marcia-lunga.md` §7
/// stabiliscono che la revoca della marcia introdurrà un caso nuovo proprio in
/// `VoceGiornale`, ed è il passaggio che rende irrecuperabili i salvataggi.
final class CompatibilitaGiornaleTest: XCTestCase {

    static let campioni = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("CampioniGiornale/campioni.jsonl")

    // MARK: - Gli specchi dei tre tipi che compongono il formato di salvataggio

    /// Specchio di `VoceGiornale`. I nomi dei casi DEVONO coincidere con quelli
    /// del tipo vero, perché è il nome del caso a essere la chiave codificata.
    enum SpecieDiVoce: String, CaseIterable {
        case fondazione, comando, inizioTurno, fondazioneCampagna
        case comandoCampagna, aperturaGiornata, annullamentoCampagna, risoluzioneGiornata
        case battagliaConclusa, giornataChiusaDalGiocatore
        case fondazioneRegno, comandoRegno, campagnaConclusaNelRegno, richiamoDellEsercito
        case ordineDelGoverno
        /// Incarico 38: il limite del calendario di un fronte e la chiamata dalla patria. Casi AGGIUNTI.
        case limiteDelCalendario, chiamataDallaPatria
        /// Incarico 40: le scorte che il regno compra a fronte aperto. Un caso AGGIUNTO.
        case scorteDallaPatria
        /// Incarico 42: l'edizione delle regole del regno. Un caso AGGIUNTO.
        case edizioneDelRegno
    }

    /// Specchio di `ComandoRegno` (incarico 30): il giornale del regno è anch'esso formato di
    /// salvataggio, e i suoi comandi hanno la stessa catena. Dalla seconda tappa (incarico 31) il
    /// comando che ordina porta un bersaglio facoltativo, ed esiste la scelta di chi parte.
    enum SpecieDiComandoRegno: String, CaseIterable {
        case apriCampagna, attendiInverno, ordina, destina, prosegui
        /// Incarico 38: il fronte aperto a una giornata data, la chiamata dalla patria, la difficoltà. Casi AGGIUNTI.
        case apriFronte, chiama, scegliDifficolta
        /// Incarico 40: l'acquisto di scorte e derrate, fuori dall'inverno. Un caso AGGIUNTO.
        case compraScorte
    }

    /// Specchio di `ComandoBattaglia`.
    enum SpecieDiComando: String, CaseIterable {
        case seleziona, deseleziona, piazza, muovi, tira
        case ingaggia, dichiaraResa, ritiraUnita, disingaggiaSuOrdine, fineTurno
    }

    /// Specchio di `ComandoCampagna`.
    enum SpecieDiComandoCampagna: String, CaseIterable {
        case marcia, presidio, revocaMarcia, divisione, riunione, sostaConRaccolta
        case esplorazione, imboscata, sabotaggio, studioApprofondito
        /// Incarico 33: il riordino degli assetti. Un caso AGGIUNTO: nessun giornale scritto prima lo
        /// contiene, e la codifica degli altri non si sposta.
        case riordino, marciaForzata, riposo
        /// Incarico 42: la postazione rinforzata. Un caso AGGIUNTO.
        case rinforzo
        case manutenzione
    }

    // MARK: - I due lati della catena: dal tipo vero allo specchio e ritorno

    /// Totale ed esaustiva: aggiungere un caso a `VoceGiornale` NON COMPILA.
    private func specie(di voce: VoceGiornale) -> SpecieDiVoce {
        switch voce {
        case .fondazione: return .fondazione
        case .comando: return .comando
        case .inizioTurno: return .inizioTurno
        case .fondazioneCampagna: return .fondazioneCampagna
        case .comandoCampagna: return .comandoCampagna
        case .aperturaGiornata: return .aperturaGiornata
        case .annullamentoCampagna: return .annullamentoCampagna
        case .risoluzioneGiornata: return .risoluzioneGiornata
        case .battagliaConclusa: return .battagliaConclusa
        case .giornataChiusaDalGiocatore: return .giornataChiusaDalGiocatore
        case .fondazioneRegno: return .fondazioneRegno
        case .comandoRegno: return .comandoRegno
        case .campagnaConclusaNelRegno: return .campagnaConclusaNelRegno
        case .richiamoDellEsercito: return .richiamoDellEsercito
        case .ordineDelGoverno: return .ordineDelGoverno
        case .limiteDelCalendario: return .limiteDelCalendario
        case .chiamataDallaPatria: return .chiamataDallaPatria
        case .scorteDallaPatria: return .scorteDallaPatria
        case .edizioneDelRegno: return .edizioneDelRegno
        }
    }

    /// Totale ed esaustiva: aggiungere un caso a `SpecieDiVoce` NON COMPILA finché
    /// non se ne costruisce l'esemplare, che è ciò che il campione deve portare.
    private func esemplare(di specie: SpecieDiVoce) -> VoceGiornale {
        switch specie {
        case .fondazione: return .fondazione(Self.fondazioneDiProva)
        case .comando: return .comando(parte: .giocatore, comando: .fineTurno)
        case .inizioTurno: return .inizioTurno(parte: .giocatore, giro: 1)
        case .fondazioneCampagna: return .fondazioneCampagna(Self.fondazioneCampagnaDiProva)
        case .comandoCampagna:
            return .comandoCampagna(parte: .giocatore, comando: .presidio(gruppo: IdGruppo(1)))
        case .aperturaGiornata: return .aperturaGiornata(giorno: 1)
        case .annullamentoCampagna: return .annullamentoCampagna(giorno: 1, azzeramento: false)
        case .risoluzioneGiornata: return .risoluzioneGiornata(giorno: 1)
        case .battagliaConclusa: return .battagliaConclusa(esito: Self.esitoInCampagnaDiProva)
        case .giornataChiusaDalGiocatore: return .giornataChiusaDalGiocatore(giorno: 1)
        case .fondazioneRegno: return .fondazioneRegno(Self.fondazioneRegnoDiProva)
        case .comandoRegno: return .comandoRegno(comando: .prosegui)
        case .campagnaConclusaNelRegno: return .campagnaConclusaNelRegno(esito: Self.esitoCampagnaDiProva)
        case .richiamoDellEsercito: return .richiamoDellEsercito(giorno: 1)
        case .ordineDelGoverno:
            return .ordineDelGoverno(ordine: OrdineDelGoverno(voce: "leva_fanteria_leggera"))
        case .limiteDelCalendario: return .limiteDelCalendario(giorno: 15)
        case .chiamataDallaPatria: return .chiamataDallaPatria(chiamata: Self.chiamataDiProva)
        case .scorteDallaPatria: return .scorteDallaPatria(giorni: 5)
        case .edizioneDelRegno: return .edizioneDelRegno(edizione: 2)
        }
    }

    /// La chiamata dalla patria del campione (incarico 38): una formazione del giocatore, col suo nome.
    static let chiamataDiProva = ChiamataDallaPatria(
        parte: .giocatore, giorno: 6, nome: "corvo",
        composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6)], categoria: .armato)

    /// Totale ed esaustiva: aggiungere un caso a `ComandoRegno` NON COMPILA.
    private func specie(di comando: ComandoRegno) -> SpecieDiComandoRegno {
        switch comando {
        case .apriCampagna: return .apriCampagna
        case .attendiInverno: return .attendiInverno
        case .ordina: return .ordina
        case .destina: return .destina
        case .prosegui: return .prosegui
        case .apriFronte: return .apriFronte
        case .chiama: return .chiama
        case .scegliDifficolta: return .scegliDifficolta
        case .compraScorte: return .compraScorte
        }
    }

    private func esemplare(di specie: SpecieDiComandoRegno) -> ComandoRegno {
        switch specie {
        case .apriCampagna: return .apriCampagna(fronte: "guado")
        case .attendiInverno: return .attendiInverno
        case .ordina: return .ordina(voce: "leva_fanteria_leggera", bersaglio: nil)
        case .destina: return .destina(unita: "lupo", alFronte: false)
        case .prosegui: return .prosegui
        case .apriFronte: return .apriFronte(territorio: "istmo", giorno: 24)
        case .chiama: return .chiama(unita: "lupo", fronte: "guado")
        case .scegliDifficolta: return .scegliDifficolta(livello: "media")
        case .compraScorte: return .compraScorte
        }
    }

    /// Totale ed esaustiva: aggiungere un caso a `ComandoBattaglia` NON COMPILA.
    private func specie(di comando: ComandoBattaglia) -> SpecieDiComando {
        switch comando {
        case .seleziona: return .seleziona
        case .deseleziona: return .deseleziona
        case .piazza: return .piazza
        case .muovi: return .muovi
        case .tira: return .tira
        case .ingaggia: return .ingaggia
        case .dichiaraResa: return .dichiaraResa
        case .ritiraUnita: return .ritiraUnita
        case .disingaggiaSuOrdine: return .disingaggiaSuOrdine
        case .fineTurno: return .fineTurno
        }
    }

    private func esemplare(di specie: SpecieDiComando) -> ComandoBattaglia {
        switch specie {
        case .seleziona: return .seleziona(indiceDeck: 0)
        case .deseleziona: return .deseleziona
        case .piazza: return .piazza(cella: Cella(riga: 1, colonna: 1))
        case .muovi: return .muovi(sciame: IdSciame(1), percorso: [Cella(riga: 1, colonna: 1)])
        case .tira: return .tira(sciame: IdSciame(1), bersaglio: IdSciame(2))
        case .ingaggia: return .ingaggia(sciame: IdSciame(1), bersaglio: IdSciame(2))
        case .dichiaraResa: return .dichiaraResa
        case .ritiraUnita: return .ritiraUnita(sciame: IdSciame(1))
        case .disingaggiaSuOrdine: return .disingaggiaSuOrdine(sciame: IdSciame(1))
        case .fineTurno: return .fineTurno
        }
    }

    /// Totale ed esaustiva: aggiungere un caso a `ComandoCampagna` NON COMPILA.
    private func specie(di comando: ComandoCampagna) -> SpecieDiComandoCampagna {
        switch comando {
        case .marcia: return .marcia
        case .presidio: return .presidio
        case .revocaMarcia: return .revocaMarcia
        case .divisione: return .divisione
        case .riunione: return .riunione
        case .sostaConRaccolta: return .sostaConRaccolta
        case .esplorazione: return .esplorazione
        case .imboscata: return .imboscata
        case .sabotaggio: return .sabotaggio
        case .studioApprofondito: return .studioApprofondito
        case .riordino: return .riordino
        case .marciaForzata: return .marciaForzata
        case .riposo: return .riposo
        case .rinforzo: return .rinforzo
        case .manutenzione: return .manutenzione
        }
    }

    private func esemplare(di specie: SpecieDiComandoCampagna) -> ComandoCampagna {
        switch specie {
        case .marcia:
            return .marcia(gruppo: IdGruppo(1), a: Cella(riga: 1, colonna: 1), giorni: 1)
        case .presidio: return .presidio(gruppo: IdGruppo(1))
        case .revocaMarcia: return .revocaMarcia(gruppo: IdGruppo(1))
        case .divisione:
            return .divisione(gruppo: IdGruppo(1), repartiStaccati: [1], a: Cella(riga: 1, colonna: 2))
        case .riunione:
            return .riunione(gruppo: IdGruppo(1), con: IdGruppo(2))
        case .sostaConRaccolta:
            return .sostaConRaccolta(gruppo: IdGruppo(1))
        case .esplorazione: return .esplorazione(gruppo: IdGruppo(1))
        case .imboscata: return .imboscata(gruppo: IdGruppo(1))
        case .sabotaggio: return .sabotaggio(gruppo: IdGruppo(1))
        case .studioApprofondito: return .studioApprofondito(gruppo: IdGruppo(1))
        case .riordino: return .riordino(gruppo: IdGruppo(1), ripartizioni: [[12, 8, 4], [6]])
        case .marciaForzata: return .marciaForzata(gruppo: IdGruppo(1), a: Cella(riga: 1, colonna: 1), giorni: 3)
        case .riposo: return .riposo(gruppo: IdGruppo(1))
        case .rinforzo: return .rinforzo(gruppo: IdGruppo(1))
        case .manutenzione: return .manutenzione(gruppo: IdGruppo(1))
        }
    }

    // MARK: - Gli esemplari che servono a costruire i due atti di fondazione

    static let fondazioneDiProva = Fondazione(
        versioneSchema: Fondazione.schemaCorrente, versioneValori: "0.0.0",
        versioneTesti: "0.0.0", seme: 1, identificatore: "specie",
        scenario: ScenarioBattaglia(formato: "quindici", caratteristica: "campo_aperto",
                                    primoOccupante: .giocatore, imboscata: false,
                                    deckGiocatore: [], deckAvversario: []))

    static let esitoInCampagnaDiProva = EsitoInCampagna(
        identificatore: "battaglia-1-1-1", casella: Cella(riga: 1, colonna: 1),
        sconfitto: .avversario, modo: .annientamento,
        gruppoGiocatore: IdGruppo(1), gruppoAvversario: IdGruppo(2),
        composizioneGiocatore: [Reparto(archetipo: "fanteria_leggera", atomi: 4)],
        composizioneAvversario: [],
        posizioneGiocatore: Cella(riga: 1, colonna: 1), posizioneAvversario: nil)

    /// L'esito di una battaglia da cui un gruppo del giocatore rientra in patria (01 §4.10.2; incarico 34): il
    /// numero degli atomi e i loro reparti, coi tratti. La sua codifica si fissa qui, col proprio campione.
    static let esitoInCampagnaConIRientrati = EsitoInCampagna(
        identificatore: "battaglia-2-1-1", casella: Cella(riga: 1, colonna: 1),
        sconfitto: .avversario, modo: .ritirataCompiuta,
        gruppoGiocatore: IdGruppo(1), gruppoAvversario: IdGruppo(2),
        composizioneGiocatore: [], composizioneAvversario: [Reparto(archetipo: "fanteria_leggera", atomi: 3)],
        posizioneGiocatore: nil, posizioneAvversario: Cella(riga: 2, colonna: 1),
        dispersiGiocatore: 3,
        rientratiGiocatore: [Reparto(archetipo: "fanteria_pesante", atomi: 2, leva: 1),
                             Reparto(archetipo: "fanteria_leggera", atomi: 1, miglioramento: "addestramento_mirato")])

    static let fondazioneCampagnaDiProva = FondazioneCampagna(
        versioneSchema: FondazioneCampagna.schemaCorrente, versioneValori: "0.0.0",
        versioneTesti: "0.0.0", seme: 1, identificatore: "specie",
        scenario: ScenarioCampagna(mappa: "guado",
                                   gruppiGiocatore: [.init(riga: 4, colonna: 2,
                                       composizione: [.init(archetipo: "fanteria_leggera", atomi: 6)])]))

    /// Le forze del regno nella forma della seconda tappa (incarico 31), con ciò che la codifica
    /// deve saper portare: il nome di ogni formazione; una formazione al fronte, una tenuta in
    /// patria, una di reclute ancora in arrivo; un reparto ordinario, uno col miglioramento, uno con
    /// l'anno di leva; la posizione nella lista dei nomi.
    static let forzeDiProva = ForzeDelRegno.sciami(formazioni: [
        FormazioneDelRegno(nome: "corvo", categoria: .armato,
                           composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 6),
                                          Reparto(archetipo: "fanteria_pesante", atomi: 8,
                                                  miglioramento: "addestramento_mirato")]),
        FormazioneDelRegno(nome: "lupo", categoria: .ricognizione(competenza: 5),
                           composizione: [Reparto(archetipo: "fanteria_leggera", atomi: 3)], inPatria: true),
        FormazioneDelRegno(nome: "falco", categoria: .armato,
                           composizione: [Reparto(archetipo: "cavalleria_manovrata", atomi: 6, leva: 1)],
                           arrivo: .estate),
    ], prossimoNome: 3)

    static let esitoCampagnaDiProva = EsitoCampagna(
        fronte: "guado", anno: 1, modo: .annientamento, vincitore: .giocatore, giornate: 12,
        battaglieVinte: 1, battagliePerse: 0, superstiti: forzeDiProva)

    /// Gli esiti dei modi nuovi dell'incarico 32, ciascuno col proprio campione: la loro codifica si fissa
    /// qui, perché un giornale del regno li porta per sempre.
    static let esitiDeiModiNuovi = [ConclusioneCampagna.Modo.presa, .richiamo].map { modo in
        EsitoCampagna(fronte: "guado", anno: 1, modo: modo, vincitore: .avversario, giornate: 12,
                      battaglieVinte: 1, battagliePerse: 0, superstiti: forzeDiProva)
    }

    /// L'esito di una campagna da cui rientrano gli uomini di gruppi che avevano lasciato il fronte (01 §4.10.2;
    /// incarico 34): uno accolto da una formazione, uno che resta una formazione a sé. Col proprio campione.
    static let esitoConIRientrati = EsitoCampagna(
        fronte: "guado", anno: 2, modo: .inverno, vincitore: nil, giornate: 90,
        battaglieVinte: 1, battagliePerse: 1, superstiti: forzeDiProva,
        rientratiInPatria: [Esemplari.rientroAccolto, Esemplari.rientroDaSolo])

    /// I fatti della patria del campione della fondazione: un esemplare per ciascun caso. I modi nuovi di
    /// conclusione hanno il proprio campione qui sopra, e il campione della fondazione resta com'era.
    static let fattiDelCampione = FattoDiPatria.casiDiRiferimento.filter {
        if case .campagnaConclusa(_, let modo, _) = $0 { return modo == .annientamento || modo == .inverno }
        return true
    }

    /// Il prelievo del mantenimento com'è nello stato: il solo denaro.
    static let mantenimentoDiProva = Riserve(["denaro": 5])

    static let fondazioneRegnoDiProva = FondazioneRegno(
        versioneSchema: FondazioneRegno.schemaCorrente, versioneValori: "0.0.0",
        versioneTesti: "0.0.0", seme: 1, identificatore: "specie",
        modalita: FondazioneRegno.modalitaASciami,
        statoIniziale: statoDelRegnoDiProva)

    /// Lo stato del campione: col mondo (incarico 38) porta i territori presi, il livello di difficoltà e i
    /// fronti dell'anno nella forma nuova — due, uno concluso e uno che l'avversario ha aperto —, che la forma
    /// di prima, con la sola campagna dell'anno, non sa dire.
    static let statoDelRegnoDiProva: StatoRegno = {
        var stato = StatoRegno(
            anno: 1, momento: .inverno(stazione: 2), fase: .arcaica,
            riserve: Riserve(["denaro": 20, "uomini": 2, "metalli": 3, "materiale": 3, "animali": 1]),
            entrataDellAnno: Riserve(["denaro": 200, "uomini": 24, "metalli": 30, "materiale": 30, "animali": 12]),
            forze: forzeDiProva, campagna: .conclusa(esitoCampagnaDiProva),
            // I tre ganci d'effetto, e il lavoro col bersaglio accanto a quello senza.
            lavori: [LavoroOrdinato(voce: "leva_fanteria_leggera",
                                    costo: Riserve(["denaro": 30, "uomini": 6, "metalli": 3]),
                                    stazione: 1,
                                    effetto: .reclutaReparto(archetipo: "fanteria_leggera", atomi: 6),
                                    pronto: .primavera),
                     LavoroOrdinato(voce: "addestramento_mirato", costo: Riserve(["denaro": 24]), stazione: 2,
                                    effetto: .miglioraReparto(miglioramento: "addestramento_mirato"),
                                    pronto: .primavera, bersaglio: BersaglioMilitare(unita: "corvo", elemento: 0)),
                     LavoroOrdinato(voce: "mantenimento_addestramento", costo: Riserve(["denaro": 8]), stazione: 2,
                                    effetto: .mantieniMiglioramento(miglioramento: "addestramento_mirato"),
                                    pronto: .primavera, bersaglio: BersaglioMilitare(unita: "corvo", elemento: 1)),
                     LavoroOrdinato(voce: "corpo_permanente", costo: Riserve(["denaro": 100]), stazione: 2,
                                    effetto: .acquisisci(acquisizione: "corpo_permanente"), pronto: .primavera),
                     LavoroOrdinato(voce: "fortezza", costo: Riserve(["denaro": 30, "materiale": 30]), stazione: 1,
                                    effetto: .costruisci(opera: .fortezza), pronto: .primavera, bersaglio: .territorio("guado"))],
            // Un esemplare per ciascun fatto della patria: il campione ne fissa la codifica, e la
            // prova pretende che nessun caso di `FattoDiPatria` ne resti fuori.
            registro: fattiDelCampione.enumerated().map { indice, fatto in
                VoceRegistroPatria(numero: indice, anno: 1, stagione: .inverno, fatto: fatto)
            },
            prossimoNumeroVoce: fattiDelCampione.count,
            mantenimento: mantenimentoDiProva, sciolti: [Esemplari.sciolto],
            territoriPresi: ["guado"], difficolta: "media")
        stato.opere = [OperaCostruita(opera: .fortezza, territorio: "capitale")]
        stato.frontiDellAnno.append(FronteDellAnno(territorio: "istmo", attaccante: .avversario, giornoDiApertura: 24))
        return stato
    }()

    // MARK: - La prova

    /// RIGENERAZIONE ESPLICITA del campione della fondazione del regno (incarico 33). Il campione è la
    /// codifica dell'esemplare di questa prova, che porta ogni fatto della patria: quando se ne aggiunge
    /// uno, e lo schema del giornale del regno è già salito, la riga va riscritta. Non gira mai da sé:
    /// soltanto con `RIGENERA_CAMPIONE_REGNO=1`, e riscrive la sola riga della fondazione del regno.
    func test_rigenerazione_esplicita_del_campione_della_fondazione_del_regno() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["RIGENERA_CAMPIONE_REGNO"] == "1",
                          "si rigenera soltanto su richiesta esplicita")
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let testo = try String(contentsOf: Self.campioni, encoding: .utf8)
        var righe = testo.split(separator: "\n").map(String.init)
        var riscritte = 0
        for indice in righe.indices {
            let voce = try JSONDecoder().decode(RigaGiornaleGrezza.self, from: Data(righe[indice].utf8))
            guard voce.voce.keys.contains("fondazioneRegno") else { continue }
            let nuova = RigaGiornale(numero: voce.numero, voce: .fondazioneRegno(Self.fondazioneRegnoDiProva))
            righe[indice] = String(decoding: try codificatore.encode(nuova), as: UTF8.self)
            riscritte += 1
        }
        XCTAssertEqual(riscritte, 1, "il campione della fondazione del regno è uno")
        try (righe.joined(separator: "\n") + "\n").write(to: Self.campioni, atomically: true, encoding: .utf8)
    }

    /// AGGIUNTA ESPLICITA dei campioni che mancano (incarico 38): per ogni caso di `VoceGiornale` e per ogni
    /// comando del regno che il file non ha ancora, una riga con l'esemplare di questa prova, in coda. Non gira
    /// mai da sé: soltanto con `AGGIUNGI_CAMPIONI=1`. I campioni che ci sono non si toccano: sono formato di
    /// salvataggio di build già uscite.
    func test_aggiunta_esplicita_dei_campioni_che_mancano() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["AGGIUNGI_CAMPIONI"] == "1",
                          "si aggiunge soltanto su richiesta esplicita")
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let testo = try String(contentsOf: Self.campioni, encoding: .utf8)
        var righe = testo.split(separator: "\n").map(String.init)
        var voci = Set<String>(), comandi = Set<String>(), diCampagna = Set<String>()
        var ultimo = 0
        for riga in righe {
            let voce = try JSONDecoder().decode(RigaGiornale.self, from: Data(riga.utf8))
            ultimo = max(ultimo, voce.numero)
            voci.insert(specie(di: voce.voce).rawValue)
            if case .comandoRegno(let comando) = voce.voce { comandi.insert(specie(di: comando).rawValue) }
            if case .comandoCampagna(_, let comando) = voce.voce { diCampagna.insert(specie(di: comando).rawValue) }
        }
        var aggiunte: [VoceGiornale] = []
        for mancante in SpecieDiVoce.allCases where !voci.contains(mancante.rawValue) { aggiunte.append(esemplare(di: mancante)) }
        for mancante in SpecieDiComandoRegno.allCases where !comandi.contains(mancante.rawValue) {
            aggiunte.append(.comandoRegno(comando: esemplare(di: mancante)))
        }
        for mancante in SpecieDiComandoCampagna.allCases where !diCampagna.contains(mancante.rawValue) {
            aggiunte.append(.comandoCampagna(parte: .giocatore, comando: esemplare(di: mancante)))
        }
        for voce in aggiunte {
            ultimo += 1
            righe.append(String(decoding: try codificatore.encode(RigaGiornale(numero: ultimo, voce: voce)), as: UTF8.self))
        }
        try (righe.joined(separator: "\n") + "\n").write(to: Self.campioni, atomically: true, encoding: .utf8)
        print("CAMPIONI aggiunti=\(aggiunte.count)")
    }

    /// La riga letta senza interpretarne la voce: il numero, e le chiavi di primo livello della voce.
    private struct RigaGiornaleGrezza: Decodable {
        struct Qualunque: Decodable { init(from decoder: any Decoder) throws {} }
        let numero: Int
        let voce: [String: Qualunque]
    }

    func test_00_15_i_campioni_committati_si_decodificano_e_ricodificano_identici() throws {
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let testo = try String(contentsOf: Self.campioni, encoding: .utf8)
        let righe = testo.split(separator: "\n")
        XCTAssertGreaterThanOrEqual(righe.count, SpecieDiVoce.allCases.count,
                                    "almeno un campione per ogni caso di voce")
        var casiComando = Set<String>()
        var casiComandoCampagna = Set<String>()
        var casiComandoRegno = Set<String>()
        var casiVoce = Set<String>()
        // Incarico 31: del comando che ordina servono i due modi — con e senza bersaglio —, della
        // scelta di chi parte i due versi, e dell'atto di fondazione del regno lo schema corrente.
        var ordiniSenzaBersaglio = 0, ordiniConBersaglio = 0
        var destinazioni = Set<Bool>()
        var fondazioniDelRegno: [FondazioneRegno] = []
        var esitiNelRegno: [EsitoCampagna] = []
        var esitiDiBattaglia: [EsitoInCampagna] = []
        for riga in righe {
            let dati = Data(riga.utf8)
            let voce: RigaGiornale
            do { voce = try JSONDecoder().decode(RigaGiornale.self, from: dati) }
            catch {
                return XCTFail("campione non piu decodificabile: la codifica del giornale si e spostata. Riga: \(riga.prefix(80))")
            }
            // La ricodifica deve produrre esattamente i byte del campione:
            // qualunque scarto e un cambiamento di formato di salvataggio.
            let ricodifica = try codificatore.encode(voce)
            XCTAssertEqual(String(data: ricodifica, encoding: .utf8), String(riga),
                           "la ricodifica differisce dal campione committato")
            if case .comando(_, let comando) = voce.voce {
                casiComando.insert(specie(di: comando).rawValue)
            }
            if case .comandoCampagna(_, let comando) = voce.voce {
                casiComandoCampagna.insert(specie(di: comando).rawValue)
            }
            if case .comandoRegno(let comando) = voce.voce {
                casiComandoRegno.insert(specie(di: comando).rawValue)
                switch comando {
                case .ordina(_, let bersaglio):
                    if bersaglio == nil { ordiniSenzaBersaglio += 1 } else { ordiniConBersaglio += 1 }
                case .destina(_, let alFronte): destinazioni.insert(alFronte)
                case .apriCampagna, .attendiInverno, .prosegui, .apriFronte, .chiama, .scegliDifficolta, .compraScorte: break
                }
            }
            if case .fondazioneRegno(let fondazione) = voce.voce { fondazioniDelRegno.append(fondazione) }
            if case .campagnaConclusaNelRegno(let esito) = voce.voce { esitiNelRegno.append(esito) }
            if case .battagliaConclusa(let esito) = voce.voce { esitiDiBattaglia.append(esito) }
            casiVoce.formUnion(try chiaviDiPrimoLivelloDellaVoce(dati))
        }

        // Ogni specie DEVE avere il proprio campione. L'insieme atteso non è più un
        // letterale ma la codifica degli esemplari: chi aggiunge un caso è passato
        // per due errori di compilazione e trova qui il terzo anello.
        XCTAssertEqual(casiVoce, try chiaviAttese(SpecieDiVoce.allCases) { esemplare(di: $0) },
                       "un caso di VoceGiornale è privo di campione, oppure è stato rinominato o spostato: i salvataggi esistenti non si riaprono (00 §15)")
        XCTAssertEqual(casiComando, Set(SpecieDiComando.allCases.map(\.rawValue)),
                       "casi di comando di battaglia senza campione committato")
        XCTAssertEqual(casiComandoCampagna, Set(SpecieDiComandoCampagna.allCases.map(\.rawValue)),
                       "casi di comando di campagna senza campione committato")
        XCTAssertEqual(casiComandoRegno, Set(SpecieDiComandoRegno.allCases.map(\.rawValue)),
                       "casi di comando del regno senza campione committato")

        // I campioni dei casi nuovi dell'incarico 31.
        XCTAssertGreaterThanOrEqual(ordiniSenzaBersaglio, 1, "manca il campione dell'ordine senza bersaglio (la leva)")
        XCTAssertGreaterThanOrEqual(ordiniConBersaglio, 1,
                                    "manca il campione dell'ordine CON bersaglio (addestramento, mantenimento)")
        XCTAssertEqual(destinazioni, [true, false], "mancano i campioni della scelta di chi parte, nei due versi")
        // L'ordine senza bersaglio si scrive come nella prima tappa: il campo nullo si omette, e il
        // campione scritto con lo schema 1 è rimasto identico al byte.
        XCTAssertTrue(testo.contains(#"{"comandoRegno":{"comando":{"ordina":{"voce":"leva_fanteria_leggera"}}}}"#),
                      "l'ordine senza bersaglio non ha più la forma della prima tappa")

        // L'atto di fondazione e l'esito del regno sono nello schema corrente, e sono proprio gli
        // esemplari di qui: chi cambia la forma delle forze o dello stato trova il campione vecchio.
        XCTAssertEqual(fondazioniDelRegno.map(\.versioneSchema), [FondazioneRegno.schemaCorrente])
        XCTAssertEqual(fondazioniDelRegno.first?.statoIniziale, Self.fondazioneRegnoDiProva.statoIniziale,
                       "il campione della fondazione del regno non è l'esemplare di questa prova: va rigenerato")
        XCTAssertEqual(esitiNelRegno, [Self.esitoCampagnaDiProva] + Self.esitiDeiModiNuovi + [Self.esitoConIRientrati],
                       "il campione dell'esito della campagna nel regno non è l'esemplare di questa prova")
        // Incarico 34: l'esito della battaglia con gli uomini che rientrano in patria ha il proprio campione.
        XCTAssertTrue(esitiDiBattaglia.contains(Self.esitoInCampagnaConIRientrati),
                      "manca il campione dell'esito di battaglia coi superstiti che rientrano in patria")
        // E l'esemplare porta ogni caso dei fatti della patria e ogni gancio d'effetto.
        let fattiNelCampione = Set(try (fondazioniDelRegno.first?.statoIniziale.registro ?? []).map {
            try chiaveDelCaso($0.fatto)
        })
        XCTAssertEqual(fattiNelCampione, Set(try FattoDiPatria.casiDiRiferimento.map { try chiaveDelCaso($0) }),
                       "un fatto della patria è privo di campione")
        XCTAssertEqual(fattiNelCampione.count, 22, "il gruppo accorpato d'inverno (incarico 44), il regno lontano e la partita compiuta (incarico 43), gli otto fatti della patria della seconda tappa, la notizia d'inverno (incarico 33), gli uomini rientrati (incarico 34), i cinque del mondo (incarico 38) l'acquisizione compiuta (incarico 41) l'opera compiuta, il regno che confina e la fase che comincia (incarico 42)")
        XCTAssertEqual(Set((fondazioniDelRegno.first?.statoIniziale.lavori ?? []).map(\.effetto.gancio)),
                       ["recluta_reparto", "migliora_reparto", "mantieni_miglioramento", "acquisisci", "costruisci"],
                       "un gancio d'effetto è privo di campione")
    }

    /// La chiave con cui il codificatore sintetizzato scrive il caso di un enumerativo: il suo nome.
    private func chiaveDelCaso<T: Encodable>(_ valore: T) throws -> String {
        let oggetto = try JSONSerialization.jsonObject(with: try JSONEncoder().encode(valore))
        return try XCTUnwrap((oggetto as? [String: Any])?.keys.first, "il valore non si codifica come un caso")
    }

    /// Lo specchio deve rispecchiare: `specie(di: esemplare(di: s))` è `s` per
    /// ogni specie, e il nome dello specchio è la chiave che il codificatore
    /// sintetizzato scrive. Senza questa prova un ramo mappato al caso sbagliato
    /// passerebbe inosservato e la copertura sarebbe apparente.
    func test_00_15_lo_specchio_dei_casi_coincide_con_gli_enumerativi_veri() throws {
        for specieAttesa in SpecieDiVoce.allCases {
            let valore = esemplare(di: specieAttesa)
            XCTAssertEqual(specie(di: valore), specieAttesa,
                           "l'esemplare di \(specieAttesa.rawValue) è di un altro caso")
            XCTAssertEqual(try chiaveCodificata(di: RigaGiornale(numero: 1, voce: valore),
                                                dentro: "voce"),
                           specieAttesa.rawValue,
                           "il nome dello specchio non è la chiave codificata")
        }
        for specieAttesa in SpecieDiComando.allCases {
            XCTAssertEqual(specie(di: esemplare(di: specieAttesa)), specieAttesa)
        }
        for specieAttesa in SpecieDiComandoCampagna.allCases {
            XCTAssertEqual(specie(di: esemplare(di: specieAttesa)), specieAttesa)
        }
        for specieAttesa in SpecieDiComandoRegno.allCases {
            XCTAssertEqual(specie(di: esemplare(di: specieAttesa)), specieAttesa)
        }
    }

    // MARK: - Attrezzi

    private func chiaviAttese(_ specie: [SpecieDiVoce],
                              _ costruisci: (SpecieDiVoce) -> VoceGiornale) throws -> Set<String> {
        Set(try specie.map {
            try chiaveCodificata(di: RigaGiornale(numero: 1, voce: costruisci($0)), dentro: "voce")
        })
    }

    /// La chiave di primo livello che il codificatore sintetizzato scrive per il
    /// caso: è il NOME del caso, ed è formato di salvataggio a tutti gli effetti.
    private func chiaveCodificata(di riga: RigaGiornale, dentro campo: String) throws -> String {
        let dati = try JSONEncoder().encode(riga)
        let chiavi = try chiaviDiPrimoLivelloDellaVoce(dati)
        return try XCTUnwrap(chiavi.first, "la voce non ha alcuna chiave di caso")
    }

    /// Le chiavi di primo livello dell'oggetto `voce`: il nome del caso codificato.
    private func chiaviDiPrimoLivelloDellaVoce(_ dati: Data) throws -> Set<String> {
        guard let radice = try JSONSerialization.jsonObject(with: dati) as? [String: Any],
              let voce = radice["voce"] as? [String: Any] else { return [] }
        return Set(voce.keys)
    }
}
