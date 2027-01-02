import Foundation
import Dati
import Motore

/// Gli invarianti della campagna: ciò che non deve MAI accadere, quali che siano le
/// giornate generate (incarico, sezione 6). La sonda è separata dal Motore di
/// proposito: il Motore non deve controllare se stesso, altrimenti l'invariante e
/// la realizzazione condividerebbero i punti ciechi.
///
/// Ogni invariante è formulato in modo da poter essere VIOLATO: la sonda accetta
/// dall'esterno ciò che deve giudicare — lo stato, la transizione, la sequenza del
/// salto, la funzione di adiacenza — così che una prova possa darle in pasto un
/// caso guasto e accertare che se ne accorga. Un invariante che non si è mai visto
/// violare non è un invariante.
public struct SondaInvariantiCampagna: Sendable {

    /// Le violazioni possibili, una per invariante dell'incarico.
    public enum Violazione: Hashable, Sendable, CustomStringConvertible {
        case gruppoInPiuCaselle(gruppo: Int, caselle: Int)
        case dueGruppiNellaStessaCasella(riga: Int, colonna: Int)
        case gruppoFuoriDallaMappa(gruppo: Int)
        case azioneSpesaDueVolte(gruppo: Int)
        case azioneNonRegistrata(gruppo: Int)
        case gruppoEstraneoHaAgito(gruppo: Int)
        case saltoHaDimenticatoUnGruppo(gruppo: Int)
        case saltoHaPropostoUnGruppoCheHaAgito(gruppo: Int)
        case saltoHaRipetutoUnGruppo(gruppo: Int)
        case giornoNonAvanzato(prima: Int, dopo: Int)
        case giornoAvanzatoSenzaChiusura(prima: Int, dopo: Int)
        case azioniNonAzzerateAllaChiusura(gruppo: Int)
        case movimentoFraCaselleNonAdiacenti(da: String, a: String)
        case casellaPercorribileIrraggiungibile(riga: Int, colonna: Int)
        case registroFuoriOrdine(voce: Int)
        // Invarianti della marcia lunga e della risoluzione di fine giornata.
        /// Un gruppo in marcia ha i giorni compiuti pari o superiori ai totali: è
        /// arrivato senza muoversi, cioè fra due caselle (01 §5.6.3.3).
        case gruppoFraDueCaselle(gruppo: Int)
        /// I giorni compiuti di una marcia escono da [0, totali]: i giorni mancanti
        /// sono negativi o superiori ai totali.
        case giorniMancantiFuoriIntervallo(gruppo: Int, mancanti: Int, totali: Int)
        /// La posizione visiva mostrata non è quella derivata dalla proporzione dei
        /// giorni (01 §5.6.3.4): il piano visivo diverge dalla grandezza di origine.
        case posizioneVisivaIncoerente(gruppo: Int, mostrata: Int, attesa: Int)
        /// Un gruppo in marcia ha ricevuto un ordine (01 §5.6.3.3).
        case gruppoInMarciaHaRicevutoOrdine(gruppo: Int)
        /// Una revoca non ha lasciato il gruppo nella casella di partenza con la
        /// giornata spesa e senza marcia residua (01 §5.6.3.3, RDA-100).
        case revocaNonConforme(gruppo: Int)
        // Invarianti della composizione e del volume (01 §5.6.0, §5.6.3).
        /// Un gruppo senza reparti, o con un reparto a atomi non positivi: nessun
        /// gruppo può essere vuoto (01 §5.6.0.2).
        case gruppoVuoto(gruppo: Int)
        /// Il volume riportato di un gruppo non è la somma di ciò che lo compone
        /// (01 §5.6.3): il volume diverge dalla composizione. Il valore riportato
        /// arriva dall'esterno, come la posizione visiva, così che una prova possa
        /// darne uno divergente e accertare che la sonda se ne accorga.
        case volumeIncoerente(gruppo: Int, riportato: Int, atteso: Int)
        // Invarianti della divisione e della riunione (01 §5.6.0.2, §5.6.0.3).
        /// La somma dei reparti del gruppo di origine e del distaccamento, dopo una
        /// divisione, non eguaglia i reparti del gruppo di prima: la divisione ha
        /// perso o inventato un reparto (01 §5.6.0.2).
        case divisioneNonConserva(gruppo: Int)
        /// Il riordino degli assetti ha cambiato gli atomi di una specie, o ha lasciato reparti della
        /// stessa specie separati (01 §4.8, §4.9; incarico 33): sposta atomi fra sciami, non ne crea e
        /// non ne toglie.
        case riordinoNonConserva(gruppo: Int)
        /// Un reparto porta una ripartizione che gli assetti non ammettono (01 §4.7, §4.10; incarico
        /// 33): una taglia che non è un assetto del suo archetipo, più atomi negli sciami di quanti ne
        /// ha, o fuori dagli sciami atomi che basterebbero all'assetto più piccolo.
        case ripartizioneNonAmmessa(gruppo: Int)
        /// Un gruppo diviso o riunito ha guadagnato un'azione: il gruppo di origine o
        /// il distaccamento non risulta avere agito dopo la divisione, oppure il
        /// risultante di una riunione non ha l'azione spesa se e solo se almeno uno
        /// dei due la aveva (01 §5.6.0.2, §5.6.0.3). Regalerebbe una giornata.
        case guadagnoDiAzione(gruppo: Int)
        // Invarianti del rifornimento (01 §5.2.2).
        /// I contatori del rifornimento escono da [0, 2]: nessun gruppo può restare
        /// senza provviste, o dover sosta, per più di due turni (01 §5.2.2.4).
        case rifornimentoFuoriIntervallo(gruppo: Int, senza: Int, sosta: Int)
        /// Il contatore della marcia forzata è stato alimentato: questa unità lo tiene
        /// DISTINTO da quello delle provviste e non lo tocca (01 §5.2.2.5). L'invariante
        /// cade quando la marcia forzata sarà costruita e alimenterà il proprio conto.
        case marciaForzataInattesa(gruppo: Int, turni: Int)
        /// Un gruppo che DEVE rifornirsi ha ricevuto un ordine di marcia: la sosta
        /// dovuta non si elude marciando (01 §5.2.2.4).
        case sostaElusaMarciando(gruppo: Int)
        /// Un gruppo in una zona di rifornimento risulta senza provviste dopo la
        /// chiusura della giornata: in zona il taglio non ha effetto (01 §5.2.2.6).
        case zonaTagliata(gruppo: Int)
        /// Il rifornimento di un gruppo si è interrotto senza che una forza nemica fosse
        /// in una delle sue caselle alle spalle: il taglio dipende SOLO da quelle
        /// (01 §5.2.2.2). La sonda ricava le caselle per conto proprio.
        case taglioDaCasellaNonPrescritta(gruppo: Int)
        /// I VIVERI di un gruppo non sono quelli che la regola vuole (01 §5.6.5; incarico 39; RDA-225): contati
        /// in una campagna che non li ha, fuori dall'intervallo, contati dentro la portata della catena, non
        /// consumati oltre, cresciuti senza una raccolta, o finiti senza che il gruppo resti senza provviste.
        case viveriFuoriRegola(gruppo: Int, motivo: String)
        /// LA PRIVAZIONE con cui una battaglia in sospeso nasce non è quella dei due gruppi nel momento
        /// dell'innesco (01 §5.7, §5.8; incarico 39; RDA-226).
        case privazioneFuoriRegola(battaglia: String)
        // Invarianti della conoscenza incompleta (01 §5.3, §12).
        /// La memoria di conoscenza è cambiata senza che una giornata si chiudesse: un
        /// ricordo non retrocede mai da confermato se non col passare del tempo, e il
        /// tempo passa solo alla chiusura della giornata (01 §5.3, §5.6.11).
        case conoscenzaRegreditaSenzaTempo(parte: String)
        /// Un'età dell'informazione negativa: sarebbe conoscenza dal futuro, cioè il
        /// gioco che dichiara il falso su uno stato di conoscenza (01 §12), il che non
        /// è mai ammesso.
        case conoscenzaFalsa(parte: String, riga: Int, colonna: Int)
        // Invarianti dell'avversario (01 §5.6.11, §5.11.1, incarico 18).
        /// Il registro del giocatore ha acquisito un fatto che la sua conoscenza non gli
        /// ha dato: un avvistamento avversario su una casella che NON osserva, o un fatto
        /// di rifornimento di un gruppo AVVERSARIO. Nessuna informazione deve raggiungere
        /// il giocatore se non dai suoi stati di conoscenza e dal registro dei fatti che
        /// gli competono (01 §5.6.11). La sonda ricava l'osservazione da fuori.
        case registroRivelaIgnoto(voce: Int)
        /// La vista dell'avversario contiene una casella del giocatore che l'avversario
        /// NON osserva: deciderebbe su informazione che non possiede (01 §5.11.1). È il
        /// controllo che rende impossibile — non solo sconsigliato — leggere lo stato
        /// reale: se la proiezione perde tenuta, questa sonda se ne accorge.
        case vistaAvversariaRivelaIgnoto(riga: Int, colonna: Int)
        // Invarianti della ricognizione, delle imboscate e dello studio (incarico 19).
        /// Un ESPLORATORE è l'intruso di un'imboscata scattata in sospeso: gli esploratori non
        /// inneschiano MAI una battaglia (01 §5.4.1), e l'unica battaglia della campagna è
        /// quella da imboscata.
        case esploratoriInBattaglia(gruppo: Int)
        /// Un'imboscata è scattata all'ingresso di un gruppo NON armato: scatta soltanto
        /// all'ingresso di un gruppo armato (01 §5.11).
        case imboscataDaIngressoNonArmato(intruso: Int)
        /// Un sabotaggio RIUSCITO non ha disperso la formazione bersaglio: il sabotaggio la
        /// disperde e ne perde il carico (01 §5.10.2).
        case sabotaggioNonDisperde(riga: Int, colonna: Int)
        /// Lo studio approfondito ha portato a confermato più della sola formazione co-locata,
        /// o una che non ne è bersaglio lecito (01 §5.10.2).
        case studioConfermatoIndebito(gruppo: Int)
        /// Una nuova azione (esplorazione, imboscata, sabotaggio, studio) non ha consumato la
        /// giornata dell'agente: una giornata guadagnata (01 §5.6.0.5).
        case nuovaAzioneNonConclude(gruppo: Int)
        /// Una formazione dichiarata STUDIATA non è una formazione non armata avversaria: il
        /// gioco dichiarerebbe il falso su una conoscenza (01 §12, §5.10.2).
        case studiatoNonAvversario(gruppo: Int)
        /// Un gruppo APPOSTATO che non ha speso l'azione (01 §5.11, incarico 21): l'imboscata è
        /// un'azione che CONSUMA la giornata, sicché ogni appostato ha `azioneSpesa`. Un appostato
        /// senza azione spesa non si azzererebbe all'apertura e riaprirebbe la cascata (incarico 20).
        case appostatoConAzioneNonSpesa(gruppo: Int)
        /// L'OCCULTAMENTO violato (01 §5.11.1, incarico 21): la casella di un gruppo appostato è
        /// CONFERMATA per l'avversario che non l'ha scoperta — il gioco dichiarerebbe il falso, o
        /// mostrerebbe l'appostato che dovrebbe restare occulto. La conoscenza dell'altra parte,
        /// su una casella con un appostato non scoperto, non è mai confermato.
        case occultamentoViolato(parte: String, riga: Int, colonna: Int)
        /// Una PARTITA non terminata entro il numero dichiarato di giornate (01 §5.6.0.6, incarico
        /// 21): il turno dell'avversario, o la cascata delle chiusure, non si è fermato nel limite.
        /// È il difetto dell'incarico 20 reso un cancello che FALLISCE invece di appendere.
        case partitaNonTerminata(giornate: Int)
        // Invarianti dell'avvistamento (01 §5.6.11, incarico 22).
        /// In una partita CONTRO l'avversario il giocatore non ha avvistato NEMMENO UNA formazione
        /// avversaria dal principio alla fine (incarico 22): è il difetto che il collaudo non aveva
        /// visto e che il titolare ha visto giocando — un avversario che non si manifesta mai
        /// equivale a non esserci. Con un raggio di osservazione troppo piccolo accadeva; ora è un
        /// cancello che FALLISCE. Vale solo dove un avversario c'è: senza, non c'è nulla da avvistare.
        case nessunAvvistamentoInPartita
        /// Un AVVISTAMENTO dichiarato a cui non corrisponde una formazione avversaria realmente
        /// osservata su quella casella (incarico 22): il gioco dichiarerebbe il falso, la violazione
        /// più grave. L'avvistamento nasce solo dove il giocatore OSSERVA e una formazione avversaria
        /// è arrivata (01 §5.6.11); se il fatto compare senza la formazione, l'annuncio mentirebbe.
        case avvistamentoSenzaFormazione(riga: Int, colonna: Int)
        /// Una MOSSA AVVERSARIA detta col suo senso che NON È VERA (01 §14.5; progetto d'insieme §5.4; incarico
        /// 39): nella casella in cui il registro la dà non c'è una formazione armata avversaria; oppure la dà
        /// per uscita di vista e nella casella lasciata un avversario c'è ancora; oppure il senso non è quello
        /// che la geografia dà, l'ufficiale non è quello del fronte, o la campagna è nata prima della terza
        /// edizione delle regole, che è la sola a dirle. Il `motivo` dice quale. Che la mossa non riveli ciò che
        /// il giocatore non osserva lo dice già `registroRivelaIgnoto`.
        case mossaNonVera(voce: Int, motivo: String)
        /// IL METEO non segue la regola (01 §12.2.1; incarico 41): piove senza che la previsione l'avesse dato
        /// possibile, le estrazioni non sono due per giornata aperta, un fronte ha il meteo senza le regole che lo
        /// danno, o il registro annota un tempo che non è quello che fa.
        case meteoFuoriRegola(motivo: String)
        case macchineFuoriRegola(motivo: String)
        // Invariante dello scenario iniziale (01 §5.2, incarico 23).
        /// Uno scenario di campagna GIOCABILE non schiera una delle tre categorie per una delle due
        /// parti (incarico 23): è il difetto che ha reso inutili due build — lo scenario che arriva
        /// in mano al giocatore conteneva soltanto gruppi armati, senza avversario, senza
        /// ricognizione, senza formazioni non armate, sicché gli esploratori non esistevano in
        /// partita e il nemico non si incontrava. Reso un cancello, non più un'omissione silenziosa.
        case categoriaMancanteNelloScenario(scenario: String, parte: String, categoria: String)
        // Invarianti del passaggio alla battaglia e del ritorno (01 §6, §15, incarico 24).
        /// Le forze che TORNANO in campagna non coincidono coi superstiti della battaglia (01
        /// §15.7): una forza si è persa o si è duplicata nel passaggio fra i due piani. È
        /// l'invariante principale del passaggio — nessun atomo si crea né sparisce nella traduzione.
        case forzaNonConservataNelPassaggio(parte: String, superstiti: Int, riportata: Int)
        /// Il ritorno in campagna è scorretto (01 §15.2.3, §15.5, §10.6): un gruppo annientato è
        /// rimasto sulla mappa, o un superstite è sparito, o la sua composizione ridotta non
        /// combacia coi superstiti, o il vincitore non è nella casella contesa, o lo sconfitto non
        /// è arretrato. Il `motivo` dice quale.
        case ritornoInCampagnaScorretto(gruppo: Int, motivo: String)
        /// Il BLOCCO della battaglia in sospeso non blocca ciò che deve, o blocca ciò che non deve
        /// (01 §6.4): con una battaglia in sospeso un comando di campagna non è respinto col motivo
        /// dovuto, oppure — senza battaglia — un comando è respinto proprio con quel motivo.
        case bloccoBattagliaNonEffettivo(atteso: Bool)
        /// L'esito di una battaglia RIGIOCATA dai suoi comandi diverge dall'originale (05 §6.3): la
        /// battaglia non è deterministica, e il giornale non la riproduce identica.
        case rigiocaturaBattagliaDivergente(casella: String)
        // Invariante della GIOCABILITÀ (01 §5.6.0.6, incarico 25).
        /// Un gruppo NON ha agito e NON è in marcia, ma per esso non è disponibile ALCUNA azione:
        /// è un blocco irreversibile (la giornata non si chiude e il gruppo non si può ordinare), la
        /// causa vera del blocco che il titolare ha visto dopo la battaglia. Va reso impossibile per
        /// costruzione, non evitato per disciplina: 01 §5.6.0.6 vuole che «un gruppo che non ha agito
        /// è sempre un gruppo che attende una decisione», cioè ordinabile.
        case gruppoBloccatoSenzaAzioni(gruppo: Int, parte: String)
        // Invariante della conclusione della battaglia (01 §15.2.3, incarico 26).
        /// Una BATTAGLIA non si è conclusa entro il limite dichiarato di giri: è un blocco della
        /// stessa specie di quello della campagna, dentro la battaglia. Accadeva in una battaglia
        /// molto sbilanciata dove la parte perdente conservava una riserva troppo grande per il
        /// budget — mai schierabile, mai annientata, mai in resa —, e nessuna delle vie previste
        /// (01 §15.2.3) chiudeva lo scontro. Reso un cancello che FALLISCE: ogni battaglia deve
        /// concludersi in un numero finito di turni.
        case battagliaNonConclusaNelLimite(giri: Int, limite: Int)
        // Invariante del turno dell'avversario (incarico 28).
        /// Un gruppo AVVERSARIO che attendeva prima di un gesto del giocatore ha perso la propria
        /// azione: dopo il gesto e il turno avversario che ne segue la sua giornata è conclusa — o
        /// la giornata è passata — senza che abbia agito con un proprio comando. È il difetto del
        /// tasto «Chiudi la giornata» fino alla build 28, che segnava spesa la giornata di TUTTI i
        /// gruppi non-agiti, compresi quelli dell'avversario: ripetuto ogni giorno, l'avversario non
        /// muoveva mai. Nessun comando del giocatore può togliere un'azione all'altra parte.
        case azioneAvversariaSottratta(gruppo: Int)
        // Invarianti della presa del quartier generale (01 §5.18.3, incarico 32).
        /// Un'OCCUPAZIONE in corso non regge: la campagna non dichiara la regola, la casella non è un
        /// quartier generale dell'altra parte o è già presa, ve ne sono due sulla stessa, il conteggio
        /// esce da [0, giornate della regola), oppure nessun gruppo armato dell'occupante vi sta.
        case occupazioneIncoerente(riga: Int, colonna: Int, motivo: String)
        /// Una PRESA non regge: una parte ha perduto tutti i propri quartieri generali e la campagna non
        /// è conclusa, oppure è conclusa per presa e chi ha perduto ne tiene ancora uno.
        case presaIncoerente(motivo: String)
        /// Una FORTEZZA non regge (01 §5.14.3, §8 bis; incarico 42): una guarnigione in campo senza la battaglia che
        /// combatte, o due volte nello stesso stato; un blocco senza chi blocca; una guarnigione in una fortezza presa.
        case fortezzaIncoerente(riga: Int, colonna: Int, motivo: String)
        /// Una giornata di occupazione contata a chi non la teneva, o contata due volte: fra uno stato e
        /// il successivo il conteggio di un'occupazione sale al più delle giornate che si sono chiuse.
        case occupazioneContataTroppo(riga: Int, colonna: Int)

        /// Il codice della violazione, senza spazi: l'uscita del programma di
        /// verifica è dato per chi sviluppa e non testo di prodotto (05 §12.6),
        /// e il collaudo dei confini sorveglia che nessuna frase per l'utente
        /// viva nel codice (00 §14.1). Il codice resta leggibile in una riga CSV.
        public var description: String {
            switch self {
            case .gruppoInPiuCaselle(let g, let n): return "gruppo_in_piu_caselle:gruppo=\(g):caselle=\(n)"
            case .dueGruppiNellaStessaCasella(let r, let c): return "due_gruppi_stessa_casella:riga=\(r):casella=\(c)"
            case .gruppoFuoriDallaMappa(let g): return "gruppo_fuori_dalla_mappa:gruppo=\(g)"
            case .azioneSpesaDueVolte(let g): return "azione_spesa_due_volte:gruppo=\(g)"
            case .azioneNonRegistrata(let g): return "azione_non_registrata:gruppo=\(g)"
            case .gruppoEstraneoHaAgito(let g): return "gruppo_ha_agito_da_se:gruppo=\(g)"
            case .saltoHaDimenticatoUnGruppo(let g): return "salto_ha_dimenticato:gruppo=\(g)"
            case .saltoHaPropostoUnGruppoCheHaAgito(let g): return "salto_ha_proposto_chi_ha_agito:gruppo=\(g)"
            case .saltoHaRipetutoUnGruppo(let g): return "salto_ha_ripetuto:gruppo=\(g)"
            case .giornoNonAvanzato(let a, let b): return "giorno_non_avanzato:prima=\(a):dopo=\(b)"
            case .giornoAvanzatoSenzaChiusura(let a, let b): return "giorno_avanzato_senza_chiusura:prima=\(a):dopo=\(b)"
            case .azioniNonAzzerateAllaChiusura(let g): return "azione_non_azzerata:gruppo=\(g)"
            case .movimentoFraCaselleNonAdiacenti(let a, let b): return "movimento_non_adiacente:da=\(a):a=\(b)"
            case .casellaPercorribileIrraggiungibile(let r, let c): return "casella_irraggiungibile:riga=\(r):casella=\(c)"
            case .registroFuoriOrdine(let v): return "registro_fuori_ordine:voce=\(v)"
            case .gruppoFraDueCaselle(let g): return "gruppo_fra_due_caselle:gruppo=\(g)"
            case .giorniMancantiFuoriIntervallo(let g, let m, let t): return "giorni_mancanti_fuori_intervallo:gruppo=\(g):mancanti=\(m):totali=\(t)"
            case .posizioneVisivaIncoerente(let g, let m, let a): return "posizione_visiva_incoerente:gruppo=\(g):mostrata=\(m):attesa=\(a)"
            case .gruppoInMarciaHaRicevutoOrdine(let g): return "gruppo_in_marcia_ordinato:gruppo=\(g)"
            case .revocaNonConforme(let g): return "revoca_non_conforme:gruppo=\(g)"
            case .gruppoVuoto(let g): return "gruppo_vuoto:gruppo=\(g)"
            case .volumeIncoerente(let g, let r, let a): return "volume_incoerente:gruppo=\(g):riportato=\(r):atteso=\(a)"
            case .divisioneNonConserva(let g): return "divisione_non_conserva:gruppo=\(g)"
            case .riordinoNonConserva(let g): return "riordino_non_conserva:gruppo=\(g)"
            case .ripartizioneNonAmmessa(let g): return "ripartizione_non_ammessa:gruppo=\(g)"
            case .guadagnoDiAzione(let g): return "guadagno_azione:gruppo=\(g)"
            case .rifornimentoFuoriIntervallo(let g, let s, let d): return "rifornimento_fuori_intervallo:gruppo=\(g):senza=\(s):sosta=\(d)"
            case .marciaForzataInattesa(let g, let t): return "marcia_forzata_inattesa:gruppo=\(g):turni=\(t)"
            case .sostaElusaMarciando(let g): return "sosta_elusa_marciando:gruppo=\(g)"
            case .zonaTagliata(let g): return "zona_tagliata:gruppo=\(g)"
            case .taglioDaCasellaNonPrescritta(let g): return "taglio_da_casella_non_prescritta:gruppo=\(g)"
            case .viveriFuoriRegola(let g, let m): return "viveri_fuori_regola:gruppo=\(g):motivo=\(m)"
            case .privazioneFuoriRegola(let b): return "privazione_fuori_regola:battaglia=\(b)"
            case .conoscenzaRegreditaSenzaTempo(let p): return "conoscenza_regredita_senza_tempo:parte=\(p)"
            case .conoscenzaFalsa(let p, let r, let c): return "conoscenza_falsa:parte=\(p):riga=\(r):casella=\(c)"
            case .registroRivelaIgnoto(let v): return "registro_rivela_ignoto:voce=\(v)"
            case .vistaAvversariaRivelaIgnoto(let r, let c): return "vista_avversaria_rivela_ignoto:riga=\(r):casella=\(c)"
            case .esploratoriInBattaglia(let g): return "esploratori_in_battaglia:gruppo=\(g)"
            case .imboscataDaIngressoNonArmato(let i): return "imboscata_da_ingresso_non_armato:intruso=\(i)"
            case .sabotaggioNonDisperde(let r, let c): return "sabotaggio_non_disperde:riga=\(r):casella=\(c)"
            case .studioConfermatoIndebito(let g): return "studio_confermato_indebito:gruppo=\(g)"
            case .nuovaAzioneNonConclude(let g): return "nuova_azione_non_conclude:gruppo=\(g)"
            case .studiatoNonAvversario(let g): return "studiato_non_avversario:gruppo=\(g)"
            case .appostatoConAzioneNonSpesa(let g): return "appostato_senza_azione:gruppo=\(g)"
            case .occultamentoViolato(let p, let r, let c): return "occultamento_violato:parte=\(p):riga=\(r):casella=\(c)"
            case .partitaNonTerminata(let g): return "partita_non_terminata:giornate=\(g)"
            case .nessunAvvistamentoInPartita: return "nessun_avvistamento_in_partita"
            case .avvistamentoSenzaFormazione(let r, let c): return "avvistamento_senza_formazione:riga=\(r):casella=\(c)"
            case .mossaNonVera(let v, let m): return "mossa_non_vera:voce=\(v):motivo=\(m)"
            case .meteoFuoriRegola(let m): return "meteo_fuori_regola:motivo=\(m)"
            case .macchineFuoriRegola(let m): return "macchine_fuori_regola:motivo=\(m)"
            case .categoriaMancanteNelloScenario(let s, let p, let c): return "categoria_mancante_nello_scenario:scenario=\(s):parte=\(p):categoria=\(c)"
            case .forzaNonConservataNelPassaggio(let p, let s, let r): return "forza_non_conservata_nel_passaggio:parte=\(p):superstiti=\(s):riportata=\(r)"
            case .ritornoInCampagnaScorretto(let g, let m): return "ritorno_in_campagna_scorretto:gruppo=\(g):motivo=\(m)"
            case .bloccoBattagliaNonEffettivo(let a): return "blocco_battaglia_non_effettivo:atteso=\(a)"
            case .rigiocaturaBattagliaDivergente(let c): return "rigiocatura_battaglia_divergente:casella=\(c)"
            case .gruppoBloccatoSenzaAzioni(let g, let p): return "gruppo_bloccato_senza_azioni:gruppo=\(g):parte=\(p)"
            case .battagliaNonConclusaNelLimite(let g, let l): return "battaglia_non_conclusa_nel_limite:giri=\(g):limite=\(l)"
            case .azioneAvversariaSottratta(let g): return "azione_avversaria_sottratta:gruppo=\(g)"
            case .occupazioneIncoerente(let r, let c, let m): return "occupazione_incoerente:riga=\(r):casella=\(c):motivo=\(m)"
            case .fortezzaIncoerente(let r, let c, let m): return "fortezza_incoerente:riga=\(r):casella=\(c):motivo=\(m)"
            case .presaIncoerente(let m): return "presa_incoerente:motivo=\(m)"
            case .occupazioneContataTroppo(let r, let c): return "occupazione_contata_troppo:riga=\(r):casella=\(c)"
            }
        }
    }

    /// I codici di TUTTI gli invarianti sorvegliati, in ordine fisso. Esiste perché
    /// il collaudo possa pretendere che ciascuno abbia il proprio mutante: senza
    /// questo elenco, un invariante aggiunto senza mutante passerebbe inosservato,
    /// ed è esattamente ciò che era accaduto a due di essi nella prima unità.
    /// Aggiungere un caso all'enumerativo senza aggiungerlo qui fa fallire il
    /// collaudo, perché il numero dichiarato non corrisponderebbe.
    public static let codiciNoti: [String] = [
        "gruppo_in_piu_caselle",
        "due_gruppi_stessa_casella",
        "gruppo_fuori_dalla_mappa",
        "azione_spesa_due_volte",
        "azione_non_registrata",
        "gruppo_ha_agito_da_se",
        "salto_ha_dimenticato",
        "salto_ha_proposto_chi_ha_agito",
        "salto_ha_ripetuto",
        "giorno_non_avanzato",
        "giorno_avanzato_senza_chiusura",
        "azione_non_azzerata",
        "movimento_non_adiacente",
        "casella_irraggiungibile",
        "registro_fuori_ordine",
        "gruppo_fra_due_caselle",
        "giorni_mancanti_fuori_intervallo",
        "posizione_visiva_incoerente",
        "gruppo_in_marcia_ordinato",
        "revoca_non_conforme",
        "gruppo_vuoto",
        "volume_incoerente",
        "divisione_non_conserva",
        "riordino_non_conserva",
        "ripartizione_non_ammessa",
        "guadagno_azione",
        "rifornimento_fuori_intervallo",
        "marcia_forzata_inattesa",
        "sosta_elusa_marciando",
        "zona_tagliata",
        "taglio_da_casella_non_prescritta",
        "viveri_fuori_regola",
        "privazione_fuori_regola",
        "conoscenza_regredita_senza_tempo",
        "conoscenza_falsa",
        "meteo_fuori_regola", "macchine_fuori_regola",
        "registro_rivela_ignoto",
        "vista_avversaria_rivela_ignoto",
        "esploratori_in_battaglia",
        "imboscata_da_ingresso_non_armato",
        "sabotaggio_non_disperde",
        "studio_confermato_indebito",
        "nuova_azione_non_conclude",
        "studiato_non_avversario",
        "appostato_senza_azione",
        "occultamento_violato",
        "partita_non_terminata",
        "nessun_avvistamento_in_partita",
        "avvistamento_senza_formazione",
        "mossa_non_vera",
        "categoria_mancante_nello_scenario",
        "forza_non_conservata_nel_passaggio",
        "ritorno_in_campagna_scorretto",
        "blocco_battaglia_non_effettivo",
        "rigiocatura_battaglia_divergente",
        "gruppo_bloccato_senza_azioni",
        "battaglia_non_conclusa_nel_limite",
        "azione_avversaria_sottratta",
        "occupazione_incoerente",
        "presa_incoerente",
        "fortezza_incoerente",
        "occupazione_contata_troppo",
    ]

    /// Il codice nudo, senza i valori: la parte prima dei due punti.
    public static func codice(di violazione: Violazione) -> String {
        String(violazione.description.split(separator: ":")[0])
    }

    /// Le taglie degli assetti per archetipo (01 §4.7; incarico 33), date dall'esterno come ogni altra
    /// cosa che la sonda giudica: con esse la sonda controlla, con la propria aritmetica e senza chiamare
    /// il Motore, che ogni ripartizione dichiarata sia ammessa. Nulle, quel controllo tace.
    public let taglie: [IdentificatoreDati: [Int]]?

    /// I valori dei viveri (01 §5.6.5; incarico 39), dati dall'esterno come le taglie: con essi la sonda
    /// rifà, con la propria geometria e la propria aritmetica, il conto dei viveri di ogni gruppo a ogni
    /// chiusura di giornata. Nulli: nelle campagne della terza edizione nessun gruppo deve contarne.
    public let viveri: ValoriViveri?

    public init(taglie: [IdentificatoreDati: [Int]]? = nil, viveri: ValoriViveri? = nil) {
        self.taglie = taglie; self.viveri = viveri
    }

    /// I giorni di viveri in più delle scorte che il regno del giocatore ha comprato (01 §5.6.5.2; incarico 40): del
    /// solo giocatore, e nelle sole campagne della quarta edizione.
    private func scorte(di parte: Parte, in stato: StatoCampagna) -> Int {
        // Dell'avversario, i giorni che le acquisizioni del suo regno gli danno (incarico 41).
        if parte == .avversario { return stato.regole?.viveriAvversari ?? 0 }
        return (stato.regole?.edizione ?? 1) >= 4 ? stato.scorte ?? 0 : 0
    }

    /// I viveri che valgono in quella campagna: quelli dati, se la campagna è nata con la terza edizione
    /// delle regole. La sonda legge l'edizione dallo stato, non la chiede al Motore.
    private func viveri(in stato: StatoCampagna) -> ValoriViveri? {
        (stato.regole?.edizione ?? 1) >= 3 ? viveri : nil
    }

    /// OLTRE LA PORTATA DELLA CATENA, per la sonda (incarico 39): il gruppo non è un esploratore, la sua
    /// casella non sta nella metà della mappa più vicina al suo quartier generale — contando le sole righe —,
    /// non è accanto a una struttura di rifornimento, e non è sul proprio quartier generale o in una delle
    /// otto caselle attorno finché nessun gruppo armato dell'altra parte lo occupa.
    private func oltreLaCatena(_ gruppo: Gruppo, in stato: StatoCampagna) -> Bool {
        guard viveri(in: stato) != nil, !gruppo.categoria.eRicognizione else { return false }
        let mio = stato.mappa.quartierGenerale(di: gruppo.parte)
        let suo = stato.mappa.quartierGenerale(di: gruppo.parte.avversaria)
        if abs(gruppo.posizione.riga - mio.riga) < abs(gruppo.posizione.riga - suo.riga) { return false }
        if inZonaDiRifornimento(gruppo.posizione, stato) || rifornitoDallaFortezza(gruppo, stato) { return false }
        let accantoAlProprio = max(abs(gruppo.posizione.riga - mio.riga), abs(gruppo.posizione.colonna - mio.colonna)) <= 1
        let occupato = stato.gruppi.values.contains {
            $0.parte != gruppo.parte && $0.categoria.eArmata && $0.posizione == mio
        }
        return !(accantoAlProprio && !occupato)
    }

    /// Vero se la ripartizione dichiarata da un reparto è ammessa, con la sola aritmetica dei documenti
    /// (01 §4.8, §4.10): taglie che sono assetti dell'archetipo, non più atomi di quanti il reparto ne
    /// ha, e fuori dagli sciami meno atomi di quanti ne vuole l'assetto più piccolo.
    static func ripartizioneAmmessa(_ reparto: Reparto, taglie: [IdentificatoreDati: [Int]]) -> Bool {
        guard let dichiarata = reparto.ripartizione else { return true }
        guard let ammesse = taglie[reparto.archetipo], let minima = ammesse.min() else { return dichiarata.isEmpty }
        let negliSciami = dichiarata.reduce(0, +)
        return dichiarata.allSatisfy(ammesse.contains) && negliSciami <= reparto.atomi
            && reparto.atomi - negliSciami < minima
    }

    // MARK: - Invarianti dello stato

    /// Che un gruppo si trovi in due caselle; che due gruppi condividano una
    /// casella (01 §5.6.0.2); che un gruppo esca dai confini; che il registro sia
    /// fuori ordine di accadimento.
    public func controlla(stato: StatoCampagna) -> [Violazione] {
        var violazioni: [Violazione] = []
        if let taglie {
            for gruppo in stato.gruppiOrdinati
            where gruppo.composizione.contains(where: { !Self.ripartizioneAmmessa($0, taglie: taglie) }) {
                violazioni.append(.ripartizioneNonAmmessa(gruppo: gruppo.id.numero))
            }
        }
        var caselleDelGruppo: [IdGruppo: Int] = [:]
        // Gli occupanti si contano PER PARTE: una casella ospita al più una formazione
        // della stessa parte (01 §5.6.0.2), ma la compresenza di un gruppo del giocatore
        // e di uno avversario è ammessa (01 §6.1), sicché due gruppi di parti DIVERSE
        // nella stessa casella non sono una violazione (incarico 18).
        var occupanti: [Cella: [Parte: Int]] = [:]
        for casella in stato.griglia.tutteLeCaselle {
            for gruppo in stato.gruppi.values where gruppo.posizione == casella {
                caselleDelGruppo[gruppo.id, default: 0] += 1
                occupanti[casella, default: [:]][gruppo.parte, default: 0] += 1
            }
        }
        for gruppo in stato.gruppiOrdinati {
            let quante = caselleDelGruppo[gruppo.id] ?? 0
            if quante != 1 {
                violazioni.append(quante == 0
                    ? .gruppoFuoriDallaMappa(gruppo: gruppo.id.numero)
                    : .gruppoInPiuCaselle(gruppo: gruppo.id.numero, caselle: quante))
            }
            // Marcia lunga: nessuno stato intermedio fra due caselle, e giorni
            // compiuti sempre in [0, totali) (01 §5.6.3.3). Un gruppo con i giorni
            // compiuti pari o superiori ai totali è arrivato ma non mosso, cioè fra
            // due caselle; giorni compiuti fuori da [0, totali] sono impossibili.
            if let m = gruppo.marcia {
                if m.giorniCompiuti >= m.giorniTotali {
                    violazioni.append(.gruppoFraDueCaselle(gruppo: gruppo.id.numero))
                }
                if m.giorniCompiuti < 0 || m.giorniCompiuti > m.giorniTotali {
                    violazioni.append(.giorniMancantiFuoriIntervallo(
                        gruppo: gruppo.id.numero, mancanti: m.giorniMancanti, totali: m.giorniTotali))
                }
            }
            // Nessun gruppo vuoto (01 §5.6.0.2): composizione non vuota e ogni reparto
            // con atomi positivi. La fabbrica lo rende impossibile; la sonda lo
            // sorveglia perché la divisione dell'unità successiva vi lavorerà sopra.
            if gruppo.composizione.isEmpty || gruppo.composizione.contains(where: { $0.atomi <= 0 }) {
                violazioni.append(.gruppoVuoto(gruppo: gruppo.id.numero))
            }
            // Rifornimento (01 §5.2.2.4): i due contatori restano in [0, 2] — oltre il
            // secondo turno non si prosegue. La marcia forzata è un contatore DISTINTO
            // (§5.2.2.5) che questa unità non alimenta: resta a zero, e se non lo è,
            // qualcosa lo ha confuso con quello delle provviste.
            if gruppo.turniSenzaProvviste < 0 || gruppo.turniSenzaProvviste > 2
                || gruppo.sostaDovuta < 0 || gruppo.sostaDovuta > 2 {
                violazioni.append(.rifornimentoFuoriIntervallo(
                    gruppo: gruppo.id.numero,
                    senza: gruppo.turniSenzaProvviste, sosta: gruppo.sostaDovuta))
            }
            // Le marce forzate dall'ultimo riposo (01 §5.6.4; incarico 41): nessuna prima della quinta edizione, e mai
            // più di tre, che è il tetto più alto che i documenti ammettono.
            if gruppo.turniMarciaForzata != 0, (stato.regole?.edizione ?? 1) < 5 || !(1...3).contains(gruppo.turniMarciaForzata) {
                violazioni.append(.marciaForzataInattesa(gruppo: gruppo.id.numero,
                                                         turni: gruppo.turniMarciaForzata))
            }
            // I viveri (01 §5.6.5; incarico 39): nessun gruppo ne conta in una campagna che non li ha, e
            // dove li ha stanno fra zero e i giorni dell'autonomia; gli esploratori non ne contano mai.
            if let contati = gruppo.viveri {
                if let regola = viveri(in: stato) {
                    if contati < 0 || contati > regola.autonomia + scorte(di: gruppo.parte, in: stato) {
                        violazioni.append(.viveriFuoriRegola(gruppo: gruppo.id.numero, motivo: "fuori_intervallo"))
                    }
                    if gruppo.categoria.eRicognizione {
                        violazioni.append(.viveriFuoriRegola(gruppo: gruppo.id.numero, motivo: "contati_a_un_esploratore"))
                    }
                } else {
                    violazioni.append(.viveriFuoriRegola(gruppo: gruppo.id.numero, motivo: "campagna_senza_viveri"))
                }
            }
        }
        for casella in occupanti.keys.sorted()
        where occupanti[casella]!.values.contains(where: { $0 > 1 }) {
            violazioni.append(.dueGruppiNellaStessaCasella(riga: casella.riga, colonna: casella.colonna))
        }
        var precedente = Int.min
        for voce in stato.registro {
            if voce.giorno < precedente { violazioni.append(.registroFuoriOrdine(voce: voce.numero)) }
            precedente = voce.giorno
        }
        // La memoria di conoscenza non porta mai un'età negativa: un'età è i turni
        // trascorsi dall'ultima osservazione, che non può essere il futuro (01 §12).
        for parte in Parte.allCases {
            for (cella, eta) in stato.conoscenza[parte] ?? [:] where eta < 0 {
                violazioni.append(.conoscenzaFalsa(parte: parte.rawValue,
                                                   riga: cella.riga, colonna: cella.colonna))
            }
        }
        // Le imboscate scattate in attesa di battaglia (01 §5.11, incarico 19): l'intruso è
        // sempre un gruppo ARMATO — l'imboscata scatta solo all'ingresso di un armato (§5.11) —
        // e mai un esploratore, che non innesca battaglia (§5.4.1). La sonda lo verifica sullo
        // stato, dove lo scatto ha lasciato traccia. Un intruso già rimosso non si controlla.
        for imboscata in stato.imboscateInSospeso {
            guard let intruso = stato.gruppi[imboscata.intruso] else { continue }
            if intruso.categoria.eRicognizione {
                violazioni.append(.esploratoriInBattaglia(gruppo: intruso.id.numero))
            }
            if !intruso.categoria.eArmata {
                violazioni.append(.imboscataDaIngressoNonArmato(intruso: intruso.id.numero))
            }
        }
        // Le formazioni STUDIATE (01 §5.10.2, incarico 19): ciascuna, se esiste ancora, è una
        // formazione non armata AVVERSARIA — lo studio riguarda il nemico. Dichiararne studiata
        // una propria o una armata sarebbe dichiarare il falso su una conoscenza (01 §12). Una
        // studiata poi sabotata sparisce da `studiati`: un id che non c'è più è lecito.
        for parte in Parte.allCases {
            for id in stato.studiati[parte] ?? [] {
                guard let g = stato.gruppi[id] else { continue }
                if g.parte == parte || !g.categoria.eNonArmata {
                    violazioni.append(.studiatoNonAvversario(gruppo: id.numero))
                }
            }
        }
        // L'imboscata CONSUMA l'azione (01 §5.11, incarico 21): un gruppo appostato ha sempre
        // `azioneSpesa`. È ciò che garantisce che si azzeri all'apertura della giornata e che la
        // cascata delle chiusure termini (il difetto dell'incarico 20). Un appostato senza azione
        // spesa la violerebbe.
        for gruppo in stato.gruppiOrdinati where gruppo.ordineImboscata && !gruppo.azioneSpesa {
            violazioni.append(.appostatoConAzioneNonSpesa(gruppo: gruppo.id.numero))
        }
        violazioni.append(contentsOf: controllaLaPresa(stato))
        violazioni.append(contentsOf: controllaLeFortezze(stato))
        return violazioni
    }

    /// I quartieri generali di una parte, ricavati QUI dalla mappa e dalle fortezze.
    private func quartieriGenerali(di parte: Parte, in stato: StatoCampagna) -> [Cella] {
        [parte == .giocatore ? stato.mappa.quartierGeneraleGiocatore : stato.mappa.quartierGeneraleAvversario]
            + (stato.fortezze ?? []).filter { $0.parte == parte }.map { Cella(riga: $0.riga, colonna: $0.colonna) }
    }

    /// Vero se nella casella sta un gruppo armato di `occupante` e la casella è un quartier generale
    /// dell'altra parte, in una campagna che dichiara la regola: chi lo possiede lo sa sempre.
    private func quartierGeneraleOccupato(_ cella: Cella, da occupante: Parte, in stato: StatoCampagna) -> Bool {
        let altra: Parte = occupante == .giocatore ? .avversario : .giocatore
        return stato.regole != nil && quartieriGenerali(di: altra, in: stato).contains(cella)
            && stato.gruppi.values.contains { $0.parte == occupante && $0.posizione == cella && $0.categoria.eArmata }
    }

    /// La presa dei quartieri generali (01 §5.18.3; incarico 32), ricavata QUI dalla mappa e dalle
    /// fortezze e non chiesta al Motore: ogni occupazione in corso sta su un quartier generale dell'altra
    /// parte non ancora preso, una per casella, con il conteggio dentro la regola e un gruppo armato
    /// dell'occupante sul posto; e la campagna è conclusa per presa se e solo se a una parte non resta
    /// alcun quartier generale.
    private func controllaLaPresa(_ stato: StatoCampagna) -> [Violazione] {
        var violazioni: [Violazione] = []
        let presi = Set(stato.quartieriGeneraliPresi ?? [])
        var viste = Set<Cella>()
        for o in stato.occupazioni ?? [] {
            func viola(_ motivo: String) {
                violazioni.append(.occupazioneIncoerente(riga: o.casella.riga, colonna: o.casella.colonna, motivo: motivo))
            }
            guard let regole = stato.regole else { viola("senza_regola"); continue }
            if !viste.insert(o.casella).inserted { viola("doppia") }
            let altra: Parte = o.occupante == .giocatore ? .avversario : .giocatore
            if !quartieriGenerali(di: altra, in: stato).contains(o.casella) { viola("non_e_un_quartier_generale") }
            if presi.contains(o.casella) { viola("gia_preso") }
            if o.giornate < 0 || o.giornate >= (stato.fortezze?.first { $0.casella == o.casella }?.giornatePerLaPresa ?? regole.giornatePerLaPresa) { viola("conteggio") }
            if !stato.gruppi.values.contains(where: {
                $0.parte == o.occupante && $0.posizione == o.casella && $0.categoria.eArmata
            }) { viola("senza_occupante") }
        }
        let perdenti = Parte.allCases.filter { parte in quartieriGenerali(di: parte, in: stato).allSatisfy(presi.contains) }
        switch stato.conclusione?.modo {
        case .presa?:
            if perdenti.isEmpty { violazioni.append(.presaIncoerente(motivo: "conclusa_con_un_quartier_generale_in_piedi")) }
            else if let vincitore = stato.conclusione?.vincitore, perdenti.contains(vincitore) {
                violazioni.append(.presaIncoerente(motivo: "ha_vinto_chi_ha_perduto_i_propri"))
            }
        default:
            if !perdenti.isEmpty { violazioni.append(.presaIncoerente(motivo: "tutti_presi_e_non_conclusa")) }
        }
        return violazioni
    }

    /// Il conteggio fra uno stato e il successivo (01 §5.18.3.1): sale al più di una giornata per
    /// ciascuna chiusura, e chi comincia adesso parte da zero.
    public func controllaConteggioDellOccupazione(prima: StatoCampagna, dopo: StatoCampagna,
                                                  giornateChiuse: Int) -> [Violazione] {
        (dopo.occupazioni ?? []).compactMap { o in
            let gia = prima.occupazioni?.first { $0.casella == o.casella && $0.occupante == o.occupante }?.giornate
            // Chi non la occupava ancora: la chiusura in cui comincia non conta.
            let massimo = gia.map { $0 + giornateChiuse } ?? max(0, giornateChiuse)
            return o.giornate > massimo
                ? .occupazioneContataTroppo(riga: o.casella.riga, colonna: o.casella.colonna) : nil
        }
    }

    /// La portata della vista da una fortezza in funzione (01 §5.14.5), riletta QUI: tutta la mappa, tranne le due righe del
    /// nemico nei formati oltre il sei per sei.
    private func sottoUnaFortezza(_ cella: Cella, di parte: Parte, in stato: StatoCampagna) -> Bool {
        guard (stato.regole?.edizione ?? 1) >= 6 else { return false }
        let inFunzione = (stato.fortezze ?? []).contains { f in
            f.parte == parte && stato.quartieriGeneraliPresi?.contains(f.casella) != true
                && !stato.gruppi.values.contains { $0.parte != parte && $0.categoria.eArmata && $0.posizione == f.casella }
        }
        let righe = stato.griglia.righe
        return inFunzione && (righe <= 6 || (parte == .giocatore ? cella.riga >= 3 : cella.riga <= righe - 2))
    }

    /// L'OCCULTAMENTO dell'imboscata (01 §5.11.1, incarico 21): su una casella con un gruppo
    /// APPOSTATO, la conoscenza dell'ALTRA parte — che questa sonda riceve dall'esterno, così da
    /// giudicarla senza rifarla col medesimo codice — non è mai «confermato», a meno che quella
    /// parte non abbia SCOPERTO l'imboscata con la ricognizione. Se lo fosse, il gioco dichiarerebbe
    /// il falso o mostrerebbe l'appostato che deve restare occulto. Vale simmetricamente.
    public func controllaOccultamento(stato: StatoCampagna,
                                      conoscenzaDelNemico: (Parte, Cella) -> StatoConoscenza) -> [Violazione] {
        var violazioni: [Violazione] = []
        // Dalla quinta edizione (incarico 41) è nascosto chi era in agguato già ieri, e lo resta mentre attende di
        // rinnovare l'ordine; prima, chi ha l'ordine oggi. La regola è scritta QUI, e non chiesta al Motore.
        for gruppo in stato.gruppiOrdinati
        where stato.quintaEdizione ? (gruppo.nascostoDal ?? stato.giorno) < stato.giorno : gruppo.ordineImboscata {
            let nemico: Parte = gruppo.parte == .giocatore ? .avversario : .giocatore
            let cella = gruppo.posizione
            guard stato.imboscateScoperte[nemico]?.contains(cella) != true else { continue }
            // Chi possiede un quartier generale sa sempre che è occupato, anche da un appostato (01
            // §5.18.3.3, incarico 32): è la sola eccezione all'occultamento.
            guard !quartierGeneraleOccupato(cella, da: gruppo.parte, in: stato) else { continue }
            // E chi sta sotto una fortezza nemica in funzione lo vedono da lassù (01 §5.14.5.2; incarico 42).
            guard !sottoUnaFortezza(cella, di: nemico, in: stato) else { continue }
            if case .confermato = conoscenzaDelNemico(nemico, cella) {
                violazioni.append(.occultamentoViolato(parte: nemico.rawValue,
                                                       riga: cella.riga, colonna: cella.colonna))
            }
        }
        return violazioni
    }

    /// LE MACCHINE (01 §5.7.1, §12.2; incarico 43), fra due stati della stessa campagna: le porta soltanto chi ne ha, e soltanto nei
    /// fronti che le logorano; senza una manutenzione non ringiovaniscono e non si aggiustano; e al più una prova di guasto per
    /// gruppo a ogni giornata chiusa, con la sequenza di sempre.
    public func controllaLeMacchine(prima: StatoCampagna, dopo: StatoCampagna, valori: ValoriMacchine?) -> [Violazione] {
        var violazioni: [Violazione] = []
        for (id, gruppo) in dopo.gruppi {
            guard let macchine = gruppo.macchine else { continue }
            if !dopo.settimaEdizione { violazioni.append(.macchineFuoriRegola(motivo: "edizione")) }
            let note = Set(valori?.archetipi ?? [])
            if !gruppo.composizione.contains(where: { note.contains($0.archetipo) }) { violazioni.append(.macchineFuoriRegola(motivo: "senza_macchine")) }
            if !note.isSuperset(of: macchine.guaste ?? []) { violazioni.append(.macchineFuoriRegola(motivo: "guasto_ignoto")) }
            // Chi le ha riparate non porta più nulla (nullo), e non passa di qui.
            if let ieri = prima.gruppi[id]?.macchine {
                if macchine.logorio < ieri.logorio { violazioni.append(.macchineFuoriRegola(motivo: "ringiovanite")) }
                if !Set(macchine.guaste ?? []).isSuperset(of: (ieri.guaste ?? []).filter { a in gruppo.composizione.contains { $0.archetipo == a } }) {
                    violazioni.append(.macchineFuoriRegola(motivo: "aggiustate_da_se"))
                }
            }
        }
        if let ieri = prima.guasti {
            // Una giornata si risolve, con le sue prove, anche prima che il giorno avanzi: quando vi nasce una battaglia, o
            // quando il fronte si conclude.
            let giornate = max(0, dopo.giorno - prima.giorno) + 1, prove = (dopo.guasti?.estrazioni ?? -1) - ieri.estrazioni
            if dopo.guasti?.seme != ieri.seme || prove < 0 || prove > giornate * (prima.gruppi.count + dopo.gruppi.count) {
                violazioni.append(.macchineFuoriRegola(motivo: "estrazioni"))
            }
        }
        return violazioni
    }

    /// IL METEO (01 §12.2.1; 05 §4.2; incarico 41), fra due stati della stessa campagna: ciò che accade era dichiarato
    /// possibile il giorno prima, e le estrazioni sono due per ogni giornata che si è aperta — una in più o in meno
    /// e il giornale non si rigioca identico.
    public func controllaIlMeteo(prima: StatoCampagna, dopo: StatoCampagna) -> [Violazione] {
        var violazioni: [Violazione] = []
        guard let meteo = dopo.meteo else {
            return dopo.regole?.semeDelMeteo != nil && prima.meteo != nil ? [.meteoFuoriRegola(motivo: "perduto")] : []
        }
        if (dopo.regole?.edizione ?? 1) < 5 { violazioni.append(.meteoFuoriRegola(motivo: "edizione")) }
        guard let ieri = prima.meteo, dopo.conclusione == nil else { return violazioni }
        // Il giorno oltre l'ultimo dell'anno non è una giornata che si apre: aspetta l'ultima battaglia (01 §5.9).
        let ultima = dopo.calendario?.ultimaGiornata ?? dopo.giorno
        let aperte = min(dopo.giorno, ultima) - min(prima.giorno, ultima)
        if meteo.caso.estrazioni != ieri.caso.estrazioni + 2 * aperte || meteo.caso.seme != ieri.caso.seme {
            violazioni.append(.meteoFuoriRegola(motivo: "estrazioni"))
        }
        if aperte == 1, meteo.piove, ieri.domani == nil {
            violazioni.append(.meteoFuoriRegola(motivo: "pioggia_non_prevista"))
        }
        if aperte == 0, meteo != ieri { violazioni.append(.meteoFuoriRegola(motivo: "cambia_senza_una_giornata")) }
        return violazioni
    }

    /// La TERMINAZIONE (01 §5.6.0.6, incarico 21): una partita si chiude entro il numero DICHIARATO
    /// di giornate. Se i giorni trascorsi eccedono il limite, il turno dell'avversario o la cascata
    /// delle chiusure non si è fermato — il difetto dell'incarico 20 — e questo è un cancello che
    /// FALLISCE. Con l'imboscata che consuma l'azione (decisione 1) non accade; se accadesse, lo
    /// scenario che lo produce va dichiarato, non nascosto con un freno.
    public func controllaTerminazione(giorniTrascorsi: Int, limite: Int) -> [Violazione] {
        giorniTrascorsi > limite ? [.partitaNonTerminata(giornate: giorniTrascorsi)] : []
    }

    /// LA CONCLUSIONE DELLA BATTAGLIA (01 §15.2.3, incarico 26): ogni battaglia si chiude in un
    /// numero finito di turni, per una delle vie previste. Se lo scontro non è concluso e i giri
    /// giocati eccedono il limite dichiarato, la battaglia non è terminata — il difetto della
    /// battaglia sbilanciata dove la riserva troppo grande per il budget non usciva mai e la parte
    /// non veniva mai annientata. La sonda riceve dall'esterno l'esito e i giri (li produce il
    /// banco che gioca la battaglia), così da giudicare senza rigiocarla col medesimo codice.
    public func controllaConclusioneBattaglia(concluso: Bool, giri: Int, limite: Int) -> [Violazione] {
        (!concluso && giri >= limite) ? [.battagliaNonConclusaNelLimite(giri: giri, limite: limite)] : []
    }

    /// L'AVVISTAMENTO AVVENUTO (01 §5.6.11, incarico 22): in una partita CONTRO l'avversario il
    /// giocatore, muovendosi normalmente, avvista almeno una formazione avversaria dal principio
    /// alla fine. Se non ne avvista nessuna, l'avversario non si è mai manifestato — il difetto che
    /// il titolare vide giocando la build 23 e che il collaudo non aveva colto. Il conteggio arriva
    /// dall'esterno (lo produce il banco lungo la corsa), come per la terminazione, così che la
    /// sonda giudichi senza rifare la partita col medesimo codice. Negli scenari SENZA avversario
    /// non c'è nulla da avvistare e l'invariante tace.
    public func controllaAvvistamentoAvvenuto(avvistamenti: Int, conAvversario: Bool) -> [Violazione] {
        (conAvversario && avvistamenti == 0) ? [.nessunAvvistamentoInPartita] : []
    }

    /// LE TRE CATEGORIE NELLO SCENARIO INIZIALE (01 §5.2, incarico 23): uno scenario di campagna
    /// GIOCABILE deve schierare, per ENTRAMBE le parti, un gruppo armato, una formazione di
    /// ricognizione e una formazione non armata. È il difetto che il programma di verifica non
    /// vedeva — genera i propri scenari e non guarda ciò che arriva in mano al giocatore — e che ha
    /// reso inutili due build: gli esploratori costruiti nel Motore non esistevano nella partita, e
    /// l'avversario non c'era. La sonda riceve lo scenario dall'esterno, come gli altri cancelli
    /// parametrici, così da giudicare i tre scenari giocabili di `scenari-campagna.json`.
    public func controllaCategorieScenario(nome: String, scenario: ScenarioCampagna) -> [Violazione] {
        var violazioni: [Violazione] = []
        for (parte, gruppi) in [("giocatore", scenario.gruppiGiocatore),
                                ("avversario", scenario.gruppiAvversario)] {
            let categorie = Set(gruppi.map(\.categoria))
            for categoria in ["armato", "ricognizione", "non_armata"] where !categorie.contains(categoria) {
                violazioni.append(.categoriaMancanteNelloScenario(
                    scenario: nome, parte: parte, categoria: categoria))
            }
        }
        return violazioni
    }

    // MARK: - Invarianti della transizione

    /// Che un gruppo agisca due volte nella stessa giornata; che il giorno resti
    /// fermo o torni indietro alla chiusura, o avanzi senza chiusura; che le azioni
    /// non si azzerino alla giornata nuova; che un movimento avvenga fra caselle
    /// non adiacenti.
    public func controlla(prima: StatoCampagna, comando: ComandoCampagna,
                          dopo: StatoCampagna, eventi: [EventoCampagna],
                          adiacenti: (Cella, Cella) -> Bool) -> [Violazione] {
        var violazioni: [Violazione] = []
        // Il gruppo che AGISCE, per le verifiche generiche. La revoca e la riunione
        // NON sono azioni (01 §5.6.8.1) e non hanno un agente: le loro regole proprie
        // si controllano a parte, e le verifiche generiche dell'azione si saltano.
        var idAgente: IdGruppo? = nil
        // I gruppi che nascono in questa transizione (il distaccamento di una
        // divisione): sono ESENTI dalla regola «nessuno agisce da sé», perché nascono
        // legittimamente avendo già agito (01 §5.6.0.2).
        var natiOra = Set<IdGruppo>()
        // Se la transizione ha CHIUSO la giornata, l'azione spesa si azzera per la
        // giornata nuova (01 §5.6.0.6): le regole sull'azione della divisione e della
        // riunione si verificano sullo stato PRIMA di quell'azzeramento, cioè non si
        // controllano quando una chiusura è avvenuta. La conservazione dei reparti,
        // invece, non dipende dalla chiusura e si controlla sempre.
        let giornoChiuso = eventi.contains { if case .giornataChiusa = $0 { return true } else { return false } }

        switch comando {
        case .manutenzione(let id):
            // La manutenzione (01 §5.7.1; incarico 43): da fermi, e le macchine tornano efficienti.
            idAgente = id
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
            if let dopo = dopo.gruppi[id], dopo.macchine != nil { violazioni.append(.macchineFuoriRegola(motivo: "non_riparate")) }
        case .rinforzo(let id):
            // Il rinforzo della postazione (01 §5.14.1; incarico 42): da fermi, e da oggi.
            idAgente = id
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
        case .riposo(let id):
            // Il riposo (01 §5.6.4.4; incarico 41): da fermi, e la stanchezza passa tutta.
            idAgente = id
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
            if let dopo = dopo.gruppi[id], dopo.turniMarciaForzata != 0 {
                violazioni.append(.marciaForzataInattesa(gruppo: id.numero, turni: dopo.turniMarciaForzata))
            }
        case .marcia(let id, let destinazione, _), .marciaForzata(let id, let destinazione, _):
            idAgente = id
            // Forzare stanca di un gradino, marciare no (incarico 41).
            var forzate = prima.gruppi[id]?.turniMarciaForzata ?? 0
            if case .marciaForzata = comando { forzate += 1 }
            if let dopo = dopo.gruppi[id], dopo.turniMarciaForzata != forzate {
                violazioni.append(.marciaForzataInattesa(gruppo: id.numero, turni: dopo.turniMarciaForzata))
            }
            if let partenza = prima.gruppi[id]?.posizione, !adiacenti(partenza, destinazione) {
                violazioni.append(.movimentoFraCaselleNonAdiacenti(
                    da: "\(partenza.riga)-\(partenza.colonna)",
                    a: "\(destinazione.riga)-\(destinazione.colonna)"))
            }
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
            // La sosta dovuta non si elude marciando (01 §5.2.2.4): un gruppo che deve
            // rifornirsi non può ricevere un ordine di marcia.
            if prima.gruppi[id]?.deveRifornirsi == true {
                violazioni.append(.sostaElusaMarciando(gruppo: id.numero))
            }
        case .presidio(let id):
            idAgente = id
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
        case .revocaMarcia(let id):
            // La revoca lascia il gruppo nella casella di partenza, senza marcia
            // residua e con la giornata spesa (01 §5.6.3.3, RDA-100). Non è un'azione.
            if let g = dopo.gruppi[id] {
                let conforme = g.posizione == prima.gruppi[id]?.posizione
                    && g.marcia == nil && g.azioneSpesa
                if !conforme { violazioni.append(.revocaNonConforme(gruppo: id.numero)) }
            }
        case .divisione(let id, let repartiStaccati, _):
            idAgente = id
            // Il distaccamento nasce ora ed è esente dalla regola «nessuno agisce da sé».
            if case .gruppoDiviso(_, _, let distaccamento, _, _) = eventi.first(where: {
                if case .gruppoDiviso = $0 { return true } else { return false } }) {
                natiOra.insert(distaccamento)
            }
            violazioni.append(contentsOf: controllaDivisione(
                id: id, prima: prima, dopo: dopo, eventi: eventi, giornoChiuso: giornoChiuso))
        case .riunione(let id, let idAltro):
            violazioni.append(contentsOf: controllaRiunione(
                id: id, idAltro: idAltro, prima: prima, dopo: dopo, giornoChiuso: giornoChiuso))
        case .sostaConRaccolta(let id):
            // La sosta con raccolta è un'azione (01 §5.6.8.1) e ha un agente: spende la
            // giornata come marcia e presidio. Un gruppo in marcia non la può ordinare.
            idAgente = id
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
        case .esplorazione(let id):
            // Azione degli esploratori (01 §5.4). Con l'esito perduti l'esploratore è RIMOSSO:
            // in quel caso non c'è agente da controllare — non ha eluso una giornata, è sparito
            // — e le verifiche generiche dell'azione si saltano. Se resta, è l'agente. Che gli
            // esploratori non inneschino mai battaglia lo sorveglia `esploratori_senza_battaglia`.
            if dopo.gruppi[id] != nil { idAgente = id }
        case .imboscata(let id):
            // L'imboscata ora CONSUMA l'azione (incarico 21): il gruppo appostato è l'agente e la
            // giornata gli è spesa, come le altre azioni. Sorvegliato dalle verifiche generiche.
            idAgente = id
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
        case .sabotaggio(let id), .studioApprofondito(let id):
            // Azioni con un agente che resta (sabotaggio e studio non rimuovono chi agisce, ma
            // il bersaglio): spendono la giornata come le altre.
            idAgente = id
        case .riordino(let id, _):
            // Il riordino degli assetti (01 §4.8, §5.6.8.1; incarico 33) è un'azione da fermi: ha un
            // agente, spende la giornata, e un gruppo in marcia non lo riceve. Sposta atomi fra sciami:
            // gli atomi di ciascuna specie sono quelli di prima, il gruppo resta dov'è, e dopo ogni
            // specie sta in un reparto solo (i totali di 01 §4.9).
            idAgente = id
            if prima.gruppi[id]?.inMarcia == true {
                violazioni.append(.gruppoInMarciaHaRicevutoOrdine(gruppo: id.numero))
            }
            if let p = prima.gruppi[id], let d = dopo.gruppi[id] {
                func atomiPerSpecie(_ reparti: [Reparto]) -> [Reparto.Specie: Int] {
                    var conto: [Reparto.Specie: Int] = [:]
                    for r in reparti { conto[r.specie, default: 0] += r.atomi }
                    return conto
                }
                if atomiPerSpecie(p.composizione) != atomiPerSpecie(d.composizione)
                    || Set(d.composizione.map(\.specie)).count != d.composizione.count
                    || d.posizione != p.posizione {
                    violazioni.append(.riordinoNonConserva(gruppo: id.numero))
                }
            } else {
                violazioni.append(.riordinoNonConserva(gruppo: id.numero))
            }
        }

        // «Azione spesa due volte»: solo per i comandi-AZIONE (marcia, presidio,
        // divisione), che hanno un agente. La revoca e la riunione non sono azioni.
        if let idAgente, prima.gruppi[idAgente]?.azioneSpesa == true {
            violazioni.append(.azioneSpesaDueVolte(gruppo: idAgente.numero))
        }

        // Il sabotaggio RIUSCITO disperde la formazione bersaglio e il suo carico (01 §5.10.2):
        // dopo, nessuna formazione non armata avversaria occupa la casella dell'attore.
        if case .sabotaggio(let id) = comando,
           eventi.contains(where: { if case .sabotaggioCompiuto(_, _, _, true) = $0 { return true } else { return false } }),
           let attore = prima.gruppi[id] {
            let avversa: Parte = attore.parte == .giocatore ? .avversario : .giocatore
            if dopo.gruppi.values.contains(where: {
                $0.parte == avversa && $0.posizione == attore.posizione && $0.categoria.eNonArmata }) {
                violazioni.append(.sabotaggioNonDisperde(riga: attore.posizione.riga,
                                                         colonna: attore.posizione.colonna))
            }
        }
        // Lo studio confema SOLO la formazione co-locata (01 §5.10.2): la differenza di
        // `studiati` è al più quella formazione, avversaria, non armata e sulla casella
        // dell'attore. Portare a confermato più del dovuto è confermare ciò che i documenti
        // non prevedono.
        if case .studioApprofondito(let id) = comando, let attore = prima.gruppi[id] {
            let nuovi = (dopo.studiati[attore.parte] ?? []).subtracting(prima.studiati[attore.parte] ?? [])
            let leciti = nuovi.allSatisfy { idStudiato in
                guard let g = prima.gruppi[idStudiato] else { return false }
                return g.parte != attore.parte && g.categoria.eNonArmata && g.posizione == attore.posizione
            }
            if nuovi.count > 1 || !leciti {
                violazioni.append(.studioConfermatoIndebito(gruppo: id.numero))
            }
        }

        // Con la cascata (tutti i gruppi in marcia) una sola applicazione può
        // chiudere più giornate: il giorno avanza di TANTE quante le chiusure.
        let chiusure = eventi.reduce(0) {
            if case .giornataChiusa = $1 { return $0 + 1 } else { return $0 }
        }
        if chiusure > 0 {
            if dopo.giorno != prima.giorno + chiusure {
                violazioni.append(.giornoNonAvanzato(prima: prima.giorno, dopo: dopo.giorno))
            }
            for gruppo in dopo.gruppiOrdinati where gruppo.azioneSpesa {
                violazioni.append(.azioniNonAzzerateAllaChiusura(gruppo: gruppo.id.numero))
            }
            // Rifornimento a fine giornata (01 §5.2.2). La sonda ricava PER CONTO PROPRIO
            // le caselle alle spalle e le zone, così che un errore di geometria del
            // Motore non le sfugga (la sonda non chiama il Motore).
            for gruppo in dopo.gruppiOrdinati {
                // In zona il taglio non ha effetto: un gruppo in zona non resta senza
                // provviste dopo la chiusura (01 §5.2.2.6).
                if inZonaDiRifornimento(gruppo.posizione, dopo) || rifornitoDallaFortezza(gruppo, dopo), gruppo.turniSenzaProvviste > 0 {
                    violazioni.append(.zonaTagliata(gruppo: gruppo.id.numero))
                }
                // Il taglio dipende SOLO dalle caselle prescritte (01 §5.2.2.2): se le
                // provviste sono peggiorate, una forza nemica deve stare alle spalle e il
                // gruppo non deve essere in zona.
                let prima2 = prima.gruppi[gruppo.id]?.turniSenzaProvviste ?? 0
                let oltre = oltreLaCatena(gruppo, in: dopo)
                if gruppo.turniSenzaProvviste > prima2 {
                    let alleSpalle = caselleAlleSpalle(di: gruppo, in: dopo)
                    // Forze OSTILI alla parte DEL GRUPPO (incarico 18): per il giocatore i
                    // gruppi avversari e le forze ferme, per l'avversario i gruppi del
                    // giocatore. La sonda le ricava per conto proprio, senza chiamare il
                    // Motore, così che un errore di simmetria del Motore non le sfugga.
                    let ostili = caselleOstili(a: gruppo.parte, in: dopo)
                    // Oltre la portata della catena non c'è una catena da tagliare (incarico 39): là si
                    // resta senza provviste soltanto per aver finito i viveri.
                    let taglioLegittimo = !oltre && !inZonaDiRifornimento(gruppo.posizione, dopo) && !rifornitoDallaFortezza(gruppo, dopo)
                        && alleSpalle.contains(where: ostili.contains)
                    let viveriFiniti = oltre && prima.gruppi[gruppo.id]?.viveri == 0
                    if !taglioLegittimo && !viveriFiniti {
                        violazioni.append(.taglioDaCasellaNonPrescritta(gruppo: gruppo.id.numero))
                    }
                }
                // I VIVERI A FINE GIORNATA (01 §5.6.5; incarico 39; RDA-225), rifatti qui con la geometria e
                // l'aritmetica della sonda. Dentro la portata della catena nessun gruppo ne conta. Oltre, ne
                // conta sempre: uno di meno di ieri — dell'autonomia, se ieri era rifornito —; chi li ha
                // finiti resta a zero e un giorno di più senza provviste; chi compie la sosta ha i giorni
                // della raccolta, e finché la sosta dura il conto non si muove. L'aritmetica esatta vale per
                // la chiusura di una giornata sola: quando più giornate scorrono da sé restano i limiti.
                if let regola = viveri(in: dopo), !gruppo.categoria.eRicognizione {
                    let ieri = prima.gruppi[gruppo.id]
                    func fuori(_ motivo: String) {
                        violazioni.append(.viveriFuoriRegola(gruppo: gruppo.id.numero, motivo: motivo))
                    }
                    if !oltre {
                        if gruppo.viveri != nil { fuori("contati_dentro_la_catena") }
                    } else if let contati = gruppo.viveri {
                        if chiusure == 1, let ieri {
                            if ieri.sostaDovuta > 0 {
                                let attesi = ieri.sostaDovuta == 1 ? regola.giorniDallaRaccolta : ieri.viveri
                                if attesi != nil, contati != attesi { fuori("sosta_senza_la_raccolta") }
                            } else {
                                let aveva = ieri.viveri ?? regola.autonomia + scorte(di: gruppo.parte, in: prima)
                                if aveva > 0 {
                                    if contati != aveva - 1 { fuori("non_consumati") }
                                } else {
                                    if contati != 0 { fuori("cresciuti_senza_raccolta") }
                                    if gruppo.turniSenzaProvviste != min(2, ieri.turniSenzaProvviste + 1) {
                                        fuori("finiti_senza_privazione")
                                    }
                                }
                            }
                        }
                    } else {
                        fuori("non_contati_oltre_la_catena")
                    }
                }
            }
            // LA PRIVAZIONE DELLE BATTAGLIE NATE IN QUESTA CHIUSURA (01 §5.7, §5.8; incarico 39; RDA-226): è
            // quella che i due gruppi avevano all'innesco — i giorni senza provviste di prima della
            // valutazione dei rifornimenti —, e nulla in una campagna nata prima della terza edizione.
            if chiusure == 1 {
                let note = Set(prima.battaglieInSospeso.map(\.identificatore))
                let terza = (dopo.regole?.edizione ?? 1) >= 3
                for battaglia in dopo.battaglieInSospeso where !note.contains(battaglia.identificatore) {
                    for parte in Parte.allCases {
                        let giorni = prima.gruppi[battaglia.gruppo(di: parte)]?.turniSenzaProvviste ?? 0
                        let attesa: Int? = terza && giorni > 0 ? giorni : nil
                        if battaglia.privazione(di: parte) != attesa {
                            violazioni.append(.privazioneFuoriRegola(battaglia: battaglia.identificatore))
                        }
                    }
                }
            }
        } else {
            if dopo.giorno != prima.giorno {
                violazioni.append(.giornoAvanzatoSenzaChiusura(prima: prima.giorno, dopo: dopo.giorno))
            }
            if let idAgente, dopo.gruppi[idAgente]?.azioneSpesa != true {
                violazioni.append(.azioneNonRegistrata(gruppo: idAgente.numero))
            }
            // Le nuove azioni (esplorazione, imboscata, sabotaggio, studio) consumano la
            // giornata dell'agente (01 §5.6.0.5, incarico 19): senza chiusura, l'agente — se
            // ancora presente — ha CONCLUSO la giornata (azione spesa o in agguato). Un agente
            // che potrebbe ancora agire avrebbe guadagnato una giornata. L'esploratore perduto
            // è rimosso e non si controlla.
            switch comando {
            case .esplorazione(let id), .imboscata(let id),
                 .sabotaggio(let id), .studioApprofondito(let id):
                if let g = dopo.gruppi[id], !g.haConclusoLaGiornata {
                    violazioni.append(.nuovaAzioneNonConclude(gruppo: id.numero))
                }
            default: break
            }
            // Nessun gruppo PREESISTENTE (che non fosse l'agente) può aver speso
            // l'azione da sé. I gruppi nati ora sono esenti; la riunione non ha agente
            // e la sua regola sull'azione è controllata a parte.
            if let idAgente {
                for gruppo in dopo.gruppiOrdinati
                where gruppo.id != idAgente && !natiOra.contains(gruppo.id) {
                    if gruppo.azioneSpesa && prima.gruppi[gruppo.id]?.azioneSpesa != true {
                        violazioni.append(.gruppoEstraneoHaAgito(gruppo: gruppo.id.numero))
                    }
                }
            }
            // La memoria di conoscenza invecchia — REGREDISCE — solo alla chiusura della
            // giornata (01 §5.6.11, §5.3): senza chiusura può soltanto MIGLIORARE, mai
            // retrocedere. Un ricordo può nascere o rinfrescarsi a zero (esplorazione, studio,
            // esploratori notati: incarico 19), ma nessuna età esistente può CRESCERE e nessun
            // ricordo può SPARIRE senza il passare del tempo — quella è la regressione da
            // confermato che l'invariante vieta.
            for parte in Parte.allCases {
                let prima2 = prima.conoscenza[parte] ?? [:]
                let dopo2 = dopo.conoscenza[parte] ?? [:]
                for (cella, etaPrima) in prima2 {
                    guard let etaDopo = dopo2[cella] else {
                        violazioni.append(.conoscenzaRegreditaSenzaTempo(parte: parte.rawValue)); break
                    }
                    if etaDopo > etaPrima {
                        violazioni.append(.conoscenzaRegreditaSenzaTempo(parte: parte.rawValue)); break
                    }
                }
            }
        }
        return violazioni
    }

    /// La divisione conserva i reparti e non regala azioni (01 §5.6.0.2): i reparti
    /// del gruppo di origine dopo, PIÙ quelli del distaccamento, eguagliano come
    /// multiinsieme i reparti del gruppo di prima; e sia l'origine sia il distaccamento
    /// hanno l'azione spesa (nessuno dei due può agire ancora).
    private func controllaDivisione(id: IdGruppo, prima: StatoCampagna, dopo: StatoCampagna,
                                    eventi: [EventoCampagna], giornoChiuso: Bool) -> [Violazione] {
        var violazioni: [Violazione] = []
        guard case .gruppoDiviso(_, _, let idDistacco, _, _) = eventi.first(where: {
            if case .gruppoDiviso = $0 { return true } else { return false } }),
              let origineDopo = dopo.gruppi[id], let distacco = dopo.gruppi[idDistacco],
              let originePrima = prima.gruppi[id] else { return violazioni }
        func multiinsieme(_ reparti: [Reparto]) -> [Reparto: Int] {
            var conti: [Reparto: Int] = [:]
            for r in reparti { conti[r, default: 0] += 1 }
            return conti
        }
        if multiinsieme(origineDopo.composizione + distacco.composizione)
            != multiinsieme(originePrima.composizione) {
            violazioni.append(.divisioneNonConserva(gruppo: id.numero))
        }
        // Sia l'origine sia il distaccamento hanno l'azione spesa (nessuno può agire
        // ancora oggi), salvo che la giornata si sia chiusa e l'azione azzerata.
        if !giornoChiuso {
            if !origineDopo.azioneSpesa { violazioni.append(.guadagnoDiAzione(gruppo: id.numero)) }
            if !distacco.azioneSpesa { violazioni.append(.guadagnoDiAzione(gruppo: idDistacco.numero)) }
        }
        return violazioni
    }

    /// La riunione non regala un'azione (01 §5.6.0.3): il risultante ha l'azione spesa
    /// SE E SOLO SE almeno uno dei due confluiti la aveva. Il risultante è quello dei
    /// due che sopravvive in `dopo`.
    private func controllaRiunione(id: IdGruppo, idAltro: IdGruppo,
                                   prima: StatoCampagna, dopo: StatoCampagna,
                                   giornoChiuso: Bool) -> [Violazione] {
        // Chiusa la giornata, l'azione si azzera e la regola non si applica.
        guard !giornoChiuso, let a = prima.gruppi[id], let b = prima.gruppi[idAltro] else { return [] }
        let idRisultante = dopo.gruppi[id] != nil ? id : idAltro
        guard let risultante = dopo.gruppi[idRisultante] else { return [] }
        let attesa = a.azioneSpesa || b.azioneSpesa
        return risultante.azioneSpesa == attesa ? [] : [.guadagnoDiAzione(gruppo: idRisultante.numero)]
    }

    // MARK: - Geometria del rifornimento, ricavata dalla sonda per conto proprio

    /// Le caselle alle spalle di un gruppo (01 §5.2.2.2), RICAVATE QUI e non chieste al
    /// Motore: la sonda non deve condividere i punti ciechi di ciò che giudica. La
    /// direzione viene dal quartier generale reale della parte del gruppo, comprese le
    /// due condizioni di bordo (riga retrostante inesistente, colonna di bordo).
    private func caselleAlleSpalle(di gruppo: Gruppo, in stato: StatoCampagna) -> Set<Cella> {
        let pos = gruppo.posizione
        let qg = stato.mappa.quartierGenerale(di: gruppo.parte)
        let passo = qg.riga == pos.riga ? 0 : (qg.riga > pos.riga ? 1 : -1)
        let righe = passo == 0 ? [pos.riga] : [pos.riga, pos.riga + passo]
        var celle = Set<Cella>()
        for r in righe {
            for c in [pos.colonna - 1, pos.colonna, pos.colonna + 1] {
                let cella = Cella(riga: r, colonna: c)
                if stato.griglia.contiene(cella) { celle.insert(cella) }
            }
        }
        return celle
    }

    /// Vero se la casella è in una zona di rifornimento (01 §5.2.2.6): distanza di
    /// Čebyšëv al più uno da una struttura. Anche questa la sonda la ricava da sé.
    private func inZonaDiRifornimento(_ cella: Cella, _ stato: StatoCampagna) -> Bool {
        stato.struttureDiRifornimento.contains {
            max(abs($0.riga - cella.riga), abs($0.colonna - cella.colonna)) <= 1
        }
    }

    /// Vero se il gruppo lo rifornisce la propria fortezza (01 §5.2.2.7, §8b.5; incarico 42), ricavato QUI: la fortezza non è
    /// presa e nessun armato nemico vi è dentro; il gruppo vi sta, oppure le è accanto — diagonali comprese — e nessun
    /// armato nemico è in una delle quattro caselle che la toccano.
    private func rifornitoDallaFortezza(_ gruppo: Gruppo, _ stato: StatoCampagna) -> Bool {
        guard (stato.regole?.edizione ?? 1) >= 6 else { return false }
        return (stato.fortezze ?? []).contains { f in
            guard f.parte == gruppo.parte, stato.quartieriGeneraliPresi?.contains(f.casella) != true else { return false }
            let nemici = stato.gruppi.values.filter { $0.parte != gruppo.parte && $0.categoria.eArmata }.map(\.posizione)
            guard !nemici.contains(f.casella) else { return false }
            if gruppo.posizione == f.casella { return true }
            return max(abs(f.riga - gruppo.posizione.riga), abs(f.colonna - gruppo.posizione.colonna)) <= 1
                && !nemici.contains { abs($0.riga - f.riga) + abs($0.colonna - f.colonna) == 1 }
        }
    }

    /// Le fortezze (incarico 42): la guarnigione è in campo soltanto nella battaglia in sospeso che la riguarda, ed è in un
    /// posto solo; una fortezza presa non ne ha; il blocco che conta ha qualcuno che blocca.
    private func controllaLeFortezze(_ stato: StatoCampagna) -> [Violazione] {
        var violazioni: [Violazione] = []
        for f in stato.fortezze ?? [] {
            func viola(_ motivo: String) { violazioni.append(.fortezzaIncoerente(riga: f.riga, colonna: f.colonna, motivo: motivo)) }
            let inCampo = stato.gruppi.values.filter { $0.dellaFortezza == f.casella }
            if inCampo.count > 1 { viola("due_guarnigioni") }
            if let g = inCampo.first {
                if f.guarnigione != nil { viola("guarnigione_dentro_e_fuori") }
                if g.parte != f.parte { viola("guarnigione_dell_altra_parte") }
                if stato.conclusione == nil, !stato.battaglieInSospeso.contains(where: { $0.gruppoGiocatore == g.id || $0.gruppoAvversario == g.id }) {
                    viola("guarnigione_senza_battaglia")
                }
            }
            if stato.quartieriGeneraliPresi?.contains(f.casella) == true, f.guarnigione != nil { viola("guarnigione_in_una_fortezza_presa") }
            if let blocco = f.blocco, blocco < 1 { viola("blocco") }
        }
        for g in stato.gruppi.values where g.dellaFortezza != nil && stato.fortezza(su: g.dellaFortezza!) == nil {
            violazioni.append(.fortezzaIncoerente(riga: g.posizione.riga, colonna: g.posizione.colonna, motivo: "guarnigione_senza_fortezza"))
        }
        return violazioni
    }

    /// Le caselle occupate da forze ostili a una parte (01 §5.2.2.2), ricavate QUI e non
    /// chieste al Motore: i gruppi della parte opposta, più — per il solo giocatore — le
    /// forze ferme dello scenario (incarico 18). Serve alla legittimità del taglio, che
    /// è simmetrica: la sonda la ricalcola per conto proprio.
    private func caselleOstili(a parte: Parte, in stato: StatoCampagna) -> Set<Cella> {
        var celle = Set(stato.gruppi.values.lazy.filter { $0.parte != parte }.map(\.posizione))
        if parte == .giocatore { celle.formUnion(stato.forzeNemiche) }
        return celle
    }

    // MARK: - Invarianti dell'avversario (01 §5.6.11, §5.11.1, incarico 18)

    /// Che il registro del giocatore non acquisisca ciò che la sua conoscenza non gli ha
    /// dato (01 §5.6.11). Ogni fatto NUOVO — in `dopo` e non in `prima` — è ammesso solo
    /// se è un avvistamento avversario su una casella che il giocatore OSSERVA, oppure un
    /// fatto che riguarda un suo gruppo. Un avvistamento su casella non osservata, o un
    /// fatto di rifornimento di un gruppo AVVERSARIO, è una fuga d'informazione.
    /// L'osservazione arriva dall'esterno, così che la sonda non rifaccia il calcolo del
    /// Motore con lo stesso codice.
    public func controllaRegistro(prima: StatoCampagna, dopo: StatoCampagna,
                                  osservataDalGiocatore: (Cella) -> Bool) -> [Violazione] {
        var violazioni: [Violazione] = []
        // I nomi dei gruppi del giocatore, prima e dopo: un nome non si riusa fra le parti
        // (01 §5.6.0.4), sicché individua una sola parte e serve a dire se un fatto la tocca.
        var nomiGiocatore = Set(dopo.gruppi.values.filter { $0.parte == .giocatore }.map(\.nome))
        nomiGiocatore.formUnion(prima.gruppi.values.filter { $0.parte == .giocatore }.map(\.nome))
        guard dopo.registro.count > prima.registro.count else { return violazioni }
        for voce in dopo.registro.suffix(dopo.registro.count - prima.registro.count) {
            switch voce.fatto {
            case .formazioneAvversariaAvvistata(let casella):
                // L'avvistamento è del solo giocatore e senza nome: legittimo solo dove il
                // giocatore OSSERVA (01 §5.6.11). Un avvistamento su una casella che non osserva
                // è una fuga d'informazione; ma non basta osservare — a un avvistamento DEVE
                // corrispondere una formazione avversaria realmente su quella casella (incarico 22),
                // altrimenti il gioco dichiarerebbe il falso, la violazione più grave. Le due
                // condizioni sono distinte: la prima è ciò che il giocatore NON dovrebbe sapere, la
                // seconda ciò che NON è vero. La presenza dell'avversario si legge sullo stato dopo,
                // che è quello in cui il fatto è stato annotato (l'arrivo che l'ha prodotto).
                if !osservataDalGiocatore(casella) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                } else if !dopo.gruppi.values.contains(where: {
                    $0.parte == .avversario && $0.posizione == casella }) {
                    violazioni.append(.avvistamentoSenzaFormazione(riga: casella.riga, colonna: casella.colonna))
                }
            case .formazioneAvversariaNascosta(let casella):
                // CHI SI È NASCOSTO (progetto d'insieme §7.4; incarico 41): si dice soltanto dove il giocatore osserva
                // — altrimenti gli si rivelerebbe chi non vedeva —, e soltanto se lì sta davvero una formazione
                // armata avversaria in agguato. Come per la mossa, le posizioni valgono per l'ultima giornata chiusa.
                let fresca = voce.giorno >= dopo.giorno
                if fresca, !osservataDalGiocatore(casella) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                } else if fresca, !dopo.gruppi.values.contains(where: {
                    $0.parte == .avversario && $0.posizione == casella && $0.categoria.eArmata && $0.nascostoDal != nil }) {
                    violazioni.append(.avvistamentoSenzaFormazione(riga: casella.riga, colonna: casella.colonna))
                }
            case .mossaAvversariaOsservata(let mossa):
                // LA MOSSA COL SUO SENSO (01 §14.5; incarico 39) prende il posto dell'avvistamento e ne ha i due
                // obblighi, più i suoi. Ciò che il giocatore NON dovrebbe sapere: una formazione in una casella
                // che non osserva, o partita da una casella che non osserva più. Ciò che NON è vero: nessuna
                // formazione armata avversaria dove il registro la dà; un avversario ancora nella casella che
                // il registro dà per lasciata; un senso che non è quello della geografia; un ufficiale che non
                // è quello del fronte; una campagna che non è della terza edizione. La geografia la sonda la
                // rilegge da sé (`sensoAtteso`). Le posizioni si leggono soltanto per la voce dell'ultima
                // giornata chiusa: se un solo gesto ne ha chiuse altre, chi era stato visto può essersi mosso.
                let fresca = voce.giorno + 1 >= dopo.giorno
                if let arrivo = mossa.a {
                    if fresca, !osservataDalGiocatore(arrivo) {
                        violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                    } else if fresca, !dopo.gruppi.values.contains(where: {
                        $0.parte == .avversario && $0.posizione == arrivo && $0.categoria.eArmata }) {
                        violazioni.append(.mossaNonVera(voce: voce.numero, motivo: "arrivo_senza_formazione"))
                    }
                } else if fresca, !osservataDalGiocatore(mossa.da) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                } else if fresca, dopo.gruppi.values.contains(where: { $0.parte == .avversario && $0.posizione == mossa.da }) {
                    violazioni.append(.mossaNonVera(voce: voce.numero, motivo: "partenza_ancora_occupata"))
                }
                if mossa.senso != sensoAtteso(da: mossa.da, a: mossa.a, in: dopo) {
                    violazioni.append(.mossaNonVera(voce: voce.numero, motivo: "senso"))
                }
                if mossa.ufficiale != nil, mossa.ufficiale != dopo.regole?.ufficiale {
                    violazioni.append(.mossaNonVera(voce: voce.numero, motivo: "ufficiale"))
                }
                if (dopo.regole?.edizione ?? 1) < 3 {
                    violazioni.append(.mossaNonVera(voce: voce.numero, motivo: "edizione"))
                }
            case .formazioneStudiata(let casella), .direzioneDedotta(let casella):
                // Studio e deduzione dell'itinerario sono del solo giocatore e senza nome:
                // legittimi solo dove il giocatore OSSERVA — dove il suo esploratore è sulla
                // casella studiata, o entro il raggio della colonna dedotta (01 §5.6.11, §5.10.1).
                if !osservataDalGiocatore(casella) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                }
            case .marciaRevocata(let g, _),
                 .rifornimentoInterrotto(let g, _), .sostaDiRifornimento(let g, _),
                 .rifornimentoRipreso(let g, _), .viveri(let g, _, _, _),
                 .esploratoriPerduti(let g, _), .esploratoriNotati(let g, _),
                 .arrivoDallaPatria(let g, _), .superstitiDispersi(let g, _), .superstitiRientrati(let g, _, _):
                // Fatti che portano il nome di una formazione: devono riguardare un gruppo del
                // giocatore. Gli esploratori dell'AVVERSARIO che si perdono o si fanno notare
                // restano nel suo perimetro e non entrano nel registro del giocatore.
                if !nomiGiocatore.contains(g) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                }
            case .formazioneSabotata, .imboscataScattata, .imboscataScoperta,
                 .battagliaInnescata, .battagliaConclusa:
                // L'innesco e la conclusione di una battaglia sono sempre fra parti opposte e
                // coinvolgono sempre il giocatore (con due sole parti), a una casella di cui è
                // parte: nessun ignoto da rivelare, come per lo scatto d'imboscata e il sabotaggio.
                // Sabotaggio, scatto e SCOPERTA d'imboscata sono sempre fra parti opposte: con
                // due sole parti coinvolgono sempre il giocatore — come attore o come vittima — a
                // una casella di cui è parte (il suo bersaglio, la sua colonna, il suo agguato,
                // l'imboscata avversaria che i SUOI esploratori hanno scoperto). La scoperta è
                // annotata solo per il giocatore che scopre (scopriLeImboscate), sicché non c'è
                // ignoto da rivelare; e la casella può non essere più osservata col raggio
                // ordinario dopo la scoperta (l'esplorazione vede più lontano, §5.4), sicché non
                // se ne esige l'osservazione.
                break
            case .quartierGeneraleOccupato(let casella), .quartierGeneraleLiberato(let casella):
                // L'occupazione che il registro annota è quella subita: riguarda un quartier generale
                // del giocatore, che sa sempre com'è (01 §5.18.3.3).
                if !quartieriGenerali(di: .giocatore, in: dopo).contains(casella) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                }
            case .quartierGeneralePreso(let casella, let dalGiocatore):
                if !quartieriGenerali(di: dalGiocatore ? .avversario : .giocatore, in: dopo).contains(casella) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                }
            case .fortezza(let fatto):
                // Una fortezza è nota alle due parti (01 §5.14.3.3): il fatto riguarda una fortezza che c'è, di quella parte.
                if !(dopo.fortezze ?? []).contains(where: { $0.casella == fatto.casella && $0.parte == fatto.parte }) {
                    violazioni.append(.registroRivelaIgnoto(voce: voce.numero))
                }
            case .ordineAnnullato, .giornataAzzerata:
                break
            case .tempoCambiato(let piove):
                // Il tempo che il registro annota è quello che fa (incarico 41), per la voce dell'ultima apertura.
                if voce.giorno == dopo.giorno, dopo.meteo?.piove != piove {
                    violazioni.append(.meteoFuoriRegola(motivo: "registro"))
                }
            case .stagioneCambiata:
                // Il cambio di stagione riguarda il fronte intero e non rivela nulla dell'avversario
                // (01 §5.17.1; incarico 30).
                break
            }
        }
        return violazioni
    }

    /// Il senso che la geografia dà a una mossa avversaria (incarico 39), riletto QUI e non chiesto al Motore:
    /// entrare nel proprio quartier generale è tornarvi; lasciarlo è uscirne; altrimenti conta la distanza dal
    /// quartier generale del giocatore, che cala o cresce. Di chi non è più in vista si sa soltanto se è uscito
    /// dal proprio quartier generale.
    private func sensoAtteso(da partenza: Cella, a arrivo: Cella?, in stato: StatoCampagna) -> SensoDellaMossa? {
        let suo = stato.mappa.quartierGenerale(di: .avversario), mio = stato.mappa.quartierGenerale(di: .giocatore)
        guard let arrivo else { return partenza == suo ? .esceDalQuartierGenerale : .lasciaLaVista }
        if arrivo == suo { return .tornaAlQuartierGenerale }
        if partenza == suo { return .esceDalQuartierGenerale }
        let scarto = stato.griglia.distanza(arrivo, mio) - stato.griglia.distanza(partenza, mio)
        // Dalla quarta edizione (incarico 40) il verso si dice soltanto quando riguarda chi gioca: chi si avvicina
        // entrando o avanzando nella sua metà della mappa — le righe più vicine al suo quartier generale —, chi si
        // allontana uscendone o arretrandovi. Le altre si muovono, e basta.
        if (stato.regole?.edizione ?? 1) >= 4, scarto != 0 {
            let riga = (scarto < 0 ? arrivo : partenza).riga
            if abs(riga - mio.riga) >= abs(riga - suo.riga) { return .siMuove }
        }
        // A distanza pari la mossa non ha un senso, e il registro non può darne uno.
        return scarto < 0 ? .marciaSulQuartierGenerale : (scarto > 0 ? .siAllontana : nil)
    }

    /// Che la vista dell'avversario non riveli una posizione del giocatore che
    /// l'avversario non osserva (01 §5.11.1): ogni casella in `note` deve essere davvero
    /// osservata dall'avversario E ospitare un gruppo del giocatore. La vista e
    /// l'osservazione arrivano dall'esterno, così che la sonda giudichi la proiezione
    /// senza rifarla col medesimo codice. È il controllo che rende la cecità un
    /// invariante e non una disciplina.
    public func controllaVistaAvversario(stato: StatoCampagna, note: Set<Cella>,
                                         osservataDallAvversario: (Cella) -> Bool) -> [Violazione] {
        var violazioni: [Violazione] = []
        for cella in note.sorted() {
            let ospitaGiocatore = stato.gruppi.values.contains {
                $0.parte == .giocatore && $0.posizione == cella
            }
            // Il proprio quartier generale occupato l'avversario lo sa sempre (01 §5.18.3.3).
            let saputo = osservataDallAvversario(cella) || quartierGeneraleOccupato(cella, da: .giocatore, in: stato)
            if !saputo || !ospitaGiocatore {
                violazioni.append(.vistaAvversariaRivelaIgnoto(riga: cella.riga, colonna: cella.colonna))
            }
        }
        return violazioni
    }

    // MARK: - Invariante della posizione visiva derivata

    /// Che la posizione visiva MOSTRATA di un gruppo in marcia corrisponda a quella
    /// DERIVATA dalla proporzione fra giorni compiuti e giorni totali, con
    /// troncamento per difetto su `posizioni` posizioni (01 §5.6.3.4). La posizione
    /// mostrata arriva dall'esterno — la calcola chi disegna, cioè la Presentazione
    /// (nel banco, `MotoreCampagna.avanzamentoVisivo`) — così che una prova possa
    /// darne una divergente e accertare che la sonda se ne accorga. In produzione la
    /// posizione mostrata è funzione pura dei giorni e non può divergere; l'invariante
    /// sorveglia che nessuna sede la conservi come grandezza autonoma.
    public func controllaPosizioniVisive(stato: StatoCampagna, posizioni: Int,
                                         mostrate: [IdGruppo: Int]) -> [Violazione] {
        var violazioni: [Violazione] = []
        for gruppo in stato.gruppiOrdinati {
            guard let m = gruppo.marcia else { continue }
            let attesa = m.giorniTotali > 0 ? (m.giorniCompiuti * posizioni) / m.giorniTotali : 0
            guard let mostrata = mostrate[gruppo.id] else { continue }
            if mostrata != attesa {
                violazioni.append(.posizioneVisivaIncoerente(
                    gruppo: gruppo.id.numero, mostrata: mostrata, attesa: attesa))
            }
        }
        return violazioni
    }

    // MARK: - Invariante del volume come somma della composizione

    /// Che il volume RIPORTATO di ciascun gruppo coincida con la somma, sui reparti,
    /// di atomi per `volume_per_atomo` (01 §5.6.3, §3.4.4). Come per la posizione
    /// visiva, il valore riportato arriva dall'esterno — lo calcola chi lo usa, cioè
    /// il Motore (`MotoreCampagna.volume`) — così che una prova possa darne uno
    /// divergente e accertare che la sonda se ne accorga. La tabella `volumePerAtomo`
    /// arriva anch'essa dall'esterno, perché la sonda è separata dai dati come dal
    /// Motore. In produzione il volume è funzione pura della composizione e non può
    /// divergere; l'invariante sorveglia che nessuna sede lo conservi come grandezza
    /// autonoma.
    public func controllaVolumi(stato: StatoCampagna,
                                volumePerAtomo: [IdentificatoreDati: Int64],
                                volumiRiportati: [IdGruppo: Int64]) -> [Violazione] {
        var violazioni: [Violazione] = []
        for gruppo in stato.gruppiOrdinati {
            guard let riportato = volumiRiportati[gruppo.id] else { continue }
            let atteso = gruppo.composizione.reduce(Int64(0)) { somma, reparto in
                somma + Int64(reparto.atomi) * (volumePerAtomo[reparto.archetipo] ?? 0)
            }
            if riportato != atteso {
                violazioni.append(.volumeIncoerente(gruppo: gruppo.id.numero,
                                                    riportato: Int(riportato), atteso: Int(atteso)))
            }
        }
        return violazioni
    }

    // MARK: - Invariante del salto diretto

    /// Che il salto dimentichi un gruppo che non ha ancora agito, o ne proponga uno
    /// che ha già agito, o ne ripeta uno prima di aver percorso tutti gli altri.
    /// La sequenza arriva dall'esterno: così una prova può darne una guasta.
    public func controllaSalto(stato: StatoCampagna, sequenza: [IdGruppo],
                               parte: Parte = .giocatore) -> [Violazione] {
        var violazioni: [Violazione] = []
        let attesi = Set(stato.gruppiInAttesa(di: parte).map(\.id))
        var visti = Set<IdGruppo>()
        for id in sequenza {
            if let gruppo = stato.gruppi[id], gruppo.azioneSpesa {
                violazioni.append(.saltoHaPropostoUnGruppoCheHaAgito(gruppo: id.numero))
            }
            if !visti.insert(id).inserted {
                violazioni.append(.saltoHaRipetutoUnGruppo(gruppo: id.numero))
            }
        }
        for id in attesi.subtracting(visti).sorted() {
            violazioni.append(.saltoHaDimenticatoUnGruppo(gruppo: id.numero))
        }
        return violazioni
    }

    // MARK: - Invariante di percorribilità

    /// Che una casella dichiarata percorribile risulti irraggiungibile (01 §5.1.2:
    /// la mappa è interamente percorribile, non esistono caselle interdette).
    /// L'adiacenza arriva dall'esterno: così una prova può darne una guasta.
    public func controllaRaggiungibilita(griglia: GrigliaCampagna,
                                         da origine: Cella,
                                         vicini: (Cella) -> [Cella]) -> [Violazione] {
        var visitate: Set<Cella> = [origine]
        var fronte = [origine]
        while let corrente = fronte.popLast() {
            for vicino in vicini(corrente) where visitate.insert(vicino).inserted {
                fronte.append(vicino)
            }
        }
        return griglia.tutteLeCaselle
            .filter { !visitate.contains($0) }
            .map { .casellaPercorribileIrraggiungibile(riga: $0.riga, colonna: $0.colonna) }
    }

    // MARK: - Invarianti del passaggio alla battaglia e del ritorno (01 §6, §15, incarico 24)

    /// (1) Che NESSUNA FORZA si perda o si duplichi nel passaggio (01 §15.7): gli atomi che
    /// tornano in campagna per ciascuna parte coincidono con quelli dei superstiti della battaglia.
    /// I superstiti li conta il banco dallo stato finale della battaglia (sciami in campo e riserve)
    /// e li passa dall'esterno, così che la sonda giudichi la traduzione del Ponte senza rifarla.
    /// Dall'incarico 33 ai superstiti si aggiungono i RESTI (01 §4.10): gli atomi del gruppo che gli
    /// assetti non hanno raggruppato in sciami e che non sono scesi in campo, contati anch'essi dal
    /// banco — gli atomi del gruppo meno quelli entrati nel mazzo. Tornano con chi ha ancora
    /// qualcosa di schierabile; chi non ha superstiti è annientato, e i suoi resti con lui. E chi torna
    /// con atomi che non bastano più a formare nemmeno uno sciame lascia la mappa, ma i suoi uomini
    /// RIENTRANO IN PATRIA (01 §4.10.2; decisione del titolare del 5 dicembre 2026; incarico 34): non
    /// tornano sulla mappa, e l'esito li porta tutti fra i rientrati. Il banco dice, contandolo per conto
    /// proprio sulle taglie degli assetti, se i superstiti coi resti ne formano ancora uno
    /// (`formanoUnoSciame`; in sua assenza si assume di sì).
    public func controllaConservazioneForze(esito: EsitoInCampagna,
                                            superstiti: [Parte: Int],
                                            resti: [Parte: Int] = [:],
                                            formanoUnoSciame: [Parte: Bool] = [:]) -> [Violazione] {
        var violazioni: [Violazione] = []
        for parte in Parte.allCases {
            let sullaMappa = esito.composizione(di: parte).reduce(0) { $0 + $1.atomi }
            let inPatria = (esito.rientrati(di: parte) ?? []).reduce(0) { $0 + $1.atomi }
            let vivi = superstiti[parte] ?? 0
            let attesi = vivi == 0 ? 0 : vivi + (resti[parte] ?? 0)
            let rientrano = formanoUnoSciame[parte] == false
            if sullaMappa + inPatria != attesi || (rientrano ? sullaMappa : inPatria) != 0 {
                violazioni.append(.forzaNonConservataNelPassaggio(
                    parte: parte.rawValue, superstiti: attesi, riportata: sullaMappa + inPatria))
            }
        }
        return violazioni
    }

    /// (2) Che un gruppo ANNIENTATO sparisca dalla mappa e uno che RIPIEGA sopravviva ridotto e
    /// arretrato (01 §15.2.3, §15.5, §10.6): sullo stato di campagna DOPO il ritorno, ogni gruppo
    /// con superstiti vuoti nell'esito non c'è più; ogni gruppo con superstiti c'è ancora, con la
    /// composizione dei superstiti, e alla casella dovuta — il vincitore nella contesa, lo
    /// sconfitto arretrato. Lo sconfitto resta nella contesa soltanto se non esiste una casella in
    /// cui ripiegare (S25a): `senzaRipiegamento` lo dice chi la cerca, prima del ritorno.
    public func controllaRitornoInCampagna(inSospeso: BattagliaInSospeso, esito: EsitoInCampagna,
                                           dopo: StatoCampagna, senzaRipiegamento: Bool = false,
                                           guarnigioni: [IdGruppo: Cella] = [:]) -> [Violazione] {
        var violazioni: [Violazione] = []
        let vincitore = esito.vincitore
        for parte in Parte.allCases {
            let id = esito.gruppo(di: parte)
            let composizione = esito.composizione(di: parte)
            // LA GUARNIGIONE (01 §5.14.3.1; incarico 42) non resta un gruppo: se ha vinto è di nuovo nella sua fortezza, con
            // chi le resta; se ha perduto la fortezza non ne ha più.
            if let fortezza = guarnigioni[id] {
                let dentro = (dopo.fortezza(su: fortezza)?.guarnigione ?? []).reduce(0) { $0 + $1.atomi }
                let attesi = parte == vincitore ? composizione.reduce(0) { $0 + $1.atomi } : 0
                if dopo.gruppi[id] != nil || dentro != attesi {
                    violazioni.append(.ritornoInCampagnaScorretto(gruppo: id.numero, motivo: "guarnigione"))
                }
                continue
            }
            if composizione.isEmpty {
                if dopo.gruppi[id] != nil {
                    violazioni.append(.ritornoInCampagnaScorretto(gruppo: id.numero, motivo: "annientato_non_sparito"))
                }
                continue
            }
            guard let gruppo = dopo.gruppi[id] else {
                violazioni.append(.ritornoInCampagnaScorretto(gruppo: id.numero, motivo: "superstite_sparito"))
                continue
            }
            if gruppo.atomiTotali != composizione.reduce(0, { $0 + $1.atomi }) {
                violazioni.append(.ritornoInCampagnaScorretto(gruppo: id.numero, motivo: "superstite_non_ridotto"))
            }
            if parte == vincitore, gruppo.posizione != inSospeso.casella {
                violazioni.append(.ritornoInCampagnaScorretto(gruppo: id.numero, motivo: "vincitore_fuori_casella"))
            }
            if parte == esito.sconfitto, !senzaRipiegamento, gruppo.posizione == inSospeso.casella {
                violazioni.append(.ritornoInCampagnaScorretto(gruppo: id.numero, motivo: "sconfitto_non_arretrato"))
            }
        }
        return violazioni
    }

    /// (3) Che una battaglia in sospeso BLOCCHI ciò che deve e nient'altro (01 §6.4): con una
    /// battaglia in sospeso, la validazione di un comando di campagna deve respingerlo col motivo
    /// `battaglia_in_sospeso`; senza, non deve respingerlo con quel motivo. L'esito della
    /// validazione arriva dall'esterno, così che la sonda non rifaccia il Motore.
    public func controllaBloccoBattaglia(haBattagliaInSospeso: Bool,
                                         motivoDelComando: MotivoNonValidoCampagna?) -> [Violazione] {
        let bloccato = motivoDelComando == .battagliaInSospeso
        if haBattagliaInSospeso != bloccato {
            return [.bloccoBattagliaNonEffettivo(atteso: haBattagliaInSospeso)]
        }
        return []
    }

    /// (4) Che l'esito di una battaglia RIGIOCATA dai suoi comandi sia identico (05 §6.3): le due
    /// impronte — quella della battaglia giocata e quella rigiocata dalla stessa sequenza — le
    /// calcola il banco e le passa dall'esterno; se divergono, la battaglia non è deterministica.
    public func controllaRigiocaturaBattaglia(casella: Cella, improntaGiocata: String,
                                              improntaRigiocata: String) -> [Violazione] {
        improntaGiocata == improntaRigiocata ? []
            : [.rigiocaturaBattagliaDivergente(casella: "\(casella.riga)-\(casella.colonna)")]
    }

    // MARK: - Invariante della giocabilità (01 §5.6.0.6, incarico 25)

    /// Che NESSUN GRUPPO sia bloccato senza azioni (01 §5.6.0.6): per ogni gruppo che NON ha agito e
    /// NON è in marcia, deve esistere ALMENO UN'AZIONE disponibile, o la giornata non si chiude e il
    /// gruppo non si può ordinare — il blocco irreversibile del titolare dopo la battaglia. La
    /// validità dei comandi arriva dall'ESTERNO (`ordinabile`), così che la sonda giudichi senza
    /// rifare il Motore. Si controlla quando la campagna NON ha una battaglia in sospeso: una
    /// battaglia in sospeso è un blocco LEGITTIMO e temporaneo, che il giocatore scioglie aprendo la
    /// battaglia dalla casella (01 §6.2), non un blocco irreversibile — perciò non è una violazione.
    /// `ordinabile(gruppo)` è vero se per quel gruppo esiste almeno un comando di campagna valido.
    public func controllaGiocabilita(stato: StatoCampagna,
                                     ordinabile: (Gruppo) -> Bool) -> [Violazione] {
        guard stato.battaglieInSospeso.isEmpty else { return [] } // blocco legittimo: si apre la battaglia
        var violazioni: [Violazione] = []
        for gruppo in stato.gruppiOrdinati where !gruppo.haConclusoLaGiornata {
            if !ordinabile(gruppo) {
                violazioni.append(.gruppoBloccatoSenzaAzioni(gruppo: gruppo.id.numero,
                                                             parte: gruppo.parte.rawValue))
            }
        }
        return violazioni
    }

    // MARK: - Invariante del turno dell'avversario (incarico 28)

    /// Che NESSUN GESTO DEL GIOCATORE faccia perdere un'azione all'avversario: ogni gruppo avversario
    /// che ATTENDEVA prima del gesto — un ordine, un annullamento, un azzeramento, la chiusura
    /// esplicita della giornata — e che dopo il gesto, e il turno avversario che ne segue, non attende
    /// più nella stessa giornata (l'ha conclusa) o ha visto passare la giornata, deve avere agito con
    /// un PROPRIO comando nel frattempo. Un gruppo che non esiste più (disperso da un sabotaggio,
    /// assorbito da una riunione) non ha perso un'azione: non c'è più. I comandi avversari arrivano
    /// dall'ESTERNO — dal giornale nella Sessione, dal turno avversario nel banco —, così che la sonda
    /// giudichi senza rifare né la Sessione né il Motore.
    public func controllaAzioniAvversarie(attesaPrima: [IdGruppo], giornoPrima: Int,
                                          dopo: StatoCampagna,
                                          comandatiDallAvversario: Set<IdGruppo>) -> [Violazione] {
        var violazioni: [Violazione] = []
        for id in attesaPrima.sorted() {
            guard let gruppo = dopo.gruppi[id], gruppo.parte == .avversario else { continue }
            guard !comandatiDallAvversario.contains(id) else { continue }
            let ancoraInAttesa = dopo.giorno == giornoPrima && !gruppo.haConclusoLaGiornata
            if !ancoraInAttesa {
                violazioni.append(.azioneAvversariaSottratta(gruppo: id.numero))
            }
        }
        return violazioni
    }
}
