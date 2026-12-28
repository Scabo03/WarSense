# Il progetto d'insieme

Documento di piano — versione 1.0 (2026-12-28, incarico 37)

## A che cosa serve

Dice com'è fatto il gioco FINITO, che cosa del gioco di oggi non regge e come si cambia, l'architettura che porta fin lì, e in quale ordine lo si costruisce. Non è una proposta: è il piano che gli incarichi seguono. Chi riceve un incarico lo legge per primo, costruisce il cantiere che l'incarico indica, misura il suo traguardo con il sistema del bilanciamento (`Bilanciamento/LEGGIMI.md`) e aggiorna la sezione 10 con ciò che ha trovato.

Sta sotto la carta dei principi (`00`), che prevale su tutto, e sotto ciò che i documenti dichiarano stabilito dal titolare. Dove questo piano rivede una decisione di progetto presa in un incarico precedente lo dice, col motivo e con la misura che l'ha fatta rivedere (CLAUDE.md, «Chi decide»). Dove un punto dei documenti da 01 a 05 dice una cosa diversa da questo piano e non è del titolare, vale il piano finché il documento non viene riallineato dal cantiere che costruisce quella parte.

Rinvii: `01 §n`, `02 §n`, `03 §n`, `A §n` (documento 05), `MC §n` (`modalita-a-campioni.md`), `RDA-n`, `S…` (registro degli scostamenti), `P §n` (questo documento). I numeri vengono dal sistema del bilanciamento, e portano lo strumento.

## 1. Il gioco finito, in una pagina

Un regno, per decenni. Ogni anno ha novanta giornate di guerra e un inverno di quattro schermate. In guerra il giocatore conduce al più due CAMPAGNE, cioè due guerre contro due regni nemici, e in tutto tre o quattro FRONTI; ogni fronte è un territorio che si contende. D'inverno spende ciò che il regno rende: tiene in armi ciò che ha, recluta, addestra, acquisisce le capacità nuove, costruisce nei territori presi. Le due cose si reggono a vicenda: i territori presi alzano la rendita, la rendita paga un esercito più grande, e un esercito più grande costa ogni inverno.

Davanti ha regni che giocano con le sue stesse regole: le stesse cinque risorse, lo stesso mantenimento, gli stessi tetti d'epoca. Ciascuno ha un GOVERNO, che spende d'inverno e decide dove tenere le forze; su ogni fronte un UFFICIALE, col suo nome e la sua fama, che è lo stratega di quel fronte e il tattico delle sue battaglie; e nessuno di loro sa nulla che la ricognizione non gli abbia dato.

Le battaglie si combattono in una delle due modalità scelte all'inizio della partita: a sciami sulla griglia esagonale, con un fronte che ha una mappa, marce, rifornimenti, ricognizione e agguati; a campioni su due linee, con un fronte senza mappa e il caso dentro lo scontro. Il regno è lo stesso nelle due.

La partita ha un arco: i regni confinanti, poi il regno lontano, che si avvicina man mano che il giocatore si espande e che si è specializzato dove il giocatore è più debole; in mezzo, il passaggio dalla fase arcaica alla fase antica, che cambia la forma del mondo e non la potenza delle cose.

Tutto questo si gioca senza vedere lo schermo, con lo stesso numero di operazioni e lo stesso grado di certezza di chi lo vede (00 §1.2).

## 2. Che cosa c'è oggi

Alla build 36: la battaglia a sciami completa; il fronte con mappa, con quasi tutte le azioni di giornata, il taglio dei rifornimenti, la conoscenza incompleta, le quattro vie di conclusione; il regno fino alla tappa 3 del suo piano (`Proposte/piano-del-regno.md`): l'anno, l'inverno con leve, addestramento e mantenimento, le formazioni col loro nome, gli assetti, un regno avversario con un governo che spende e le notizie d'inverno; tre fronti, uno per anno; il sistema del bilanciamento; il tester con VoiceOver.

Non c'è: il mondo (più regni, territori, più fronti nello stesso anno, l'esito territoriale); le tappe 4, 5 e 6 del regno (autonomia e scorte, macchine e guasti, acquisizioni e passaggio di fase, opere permanenti); il meteo; la modalità a campioni; la scelta della difficoltà; la lingua inglese.

## 3. Che cosa non regge, e perché

Ogni voce porta la misura che la mostra. Linea di base dell'incarico 36 (`Bilanciamento/primo-rapporto.md`), più le misure dell'incarico 37 dove è scritto.

**3.1 La campagna è una corsa a un quartier generale vuoto, non una guerra fra eserciti.** Il presidio avversario lascia il proprio quartier generale per marciare su quello del giocatore, e non torna in tempo: il quartier generale avversario si prende senza combattere in una campagna su cinque (da 303 a 553 su 2 000 secondo il profilo). Nella traccia di una campagna a specchio (`StrumentoVerifica --traccia-specchio fronte_guado --seme 4`) il presidio di 32 atomi esce alla seconda giornata, e un gruppo di 12 gli passa accanto ed entra.

**3.2 La condotta dell'avversario è una somma di pesi per un gruppo alla volta, senza memoria.** Decide su ciò che osserva nell'istante, e appena smette di vedere una formazione se ne dimentica: davanti a un quartier generale tenuto oscilla fra due caselle fino all'inverno (traccia del difensore, seme 2: dalla giornata 12 fra riga 7, casella 5 e riga 7, casella 4). È il motivo per cui chi difende non viene attaccato (nessuna battaglia in 666 campagne sulla pianura lunga) e chi aspetta non combatte più (92,3 % delle attese).

**3.3 Il regno avversario non si concentra.** Tiene un presidio per fronte e nient'altro; il giocatore porta tutto su un fronte, con un rapporto di forze da 2,2 a 3,8.

**3.4 Piccolo e veloce batte grande e lento.** Il costo in giornate di uno scatto cresce di una giornata ogni 250 di volume: sei atomi di fanteria leggera fanno una casella al giorno, la formazione maggiore con cui il regno comincia una ogni tre, l'esercito riunito una ogni cinque. Con tre giornate per la presa, chi è grande non arriva mai in tempo, né a prendere né a riprendere. È la sostanza del bivio «quanti gruppi» (metodico: 90,0 % di campagne vinte senza riunire, 26,8 riunito in un gruppo).

**3.5 Perdere una battaglia può far vincere la campagna.** Quando una battaglia lascia le due parti senza gruppi armati la campagna va al giocatore, qualunque delle due l'abbia vinta (S33k). Allo specchio sul guado sono 65 campagne su 300; e spegnendo i vantaggi nascosti le stesse campagne passano all'altra parte (69), perché la voce dei valori che li regola non spegne il pareggio ma lo rovescia (misura dell'incarico 37: `--specchio 300` con `vantaggi-nascosti.json` a falso).

**3.6 Lo scarto dello specchio è quasi tutto vantaggio nascosto.** Con i vantaggi accesi la parte del giocatore vince 144, 106 e 141 campagne su 300 e l'altra 24, 10 e 19; spenti, 89, 86 e 66 contro 80, 37 e 95 (stessa misura). Lo specchio dell'incarico 36 misurava insieme la mappa e i vantaggi nascosti: 01 §13.1 vuole che la verifica li conosca e li sappia togliere.

**3.7 L'agguato vale soltanto per chi ordina per primo.** Il giocatore dà gli ordini prima dell'avversario, e un gruppo appostato è occulto da subito: l'avversario entra negli agguati del giocatore 74 volte e il giocatore nei suoi 21 (specchio sul guado senza vantaggi, incarico 37). L'ordine d'agguato dell'avversario, dato dopo, il giocatore l'ha già visto come formazione ferma.

**3.8 Il mantenimento non frena nulla.** A 0,4 monete per atomo un regno che rende 200 monete l'anno non scioglie finché non passa i 500 atomi: zero anni con uno scioglimento su 99 000, e forze che in dieci anni vanno da 68 a 125–225.

**3.9 Il taglio dei rifornimenti e l'attesa non costano in battaglia.** L'effetto dell'approvvigionamento sull'efficacia (01 §5.8) e l'autonomia in giorni di viveri (01 §5.6.5) non sono costruiti: stare fermi davanti al nemico non logora nessuno.

**3.10 L'anno è una campagna sola, su un fronte solo.** Decisa la campagna — in 9–29 giornate nel caso mediano — il resto dell'anno si salta. Con un solo fronte per anno le notizie d'inverno scelgono fra tre presidi quasi uguali, e contano poco (bivio «notizie»: 77,0 % contro 73,4).

**3.11 La battaglia è ancora quella provvisoria.** Arrendersi non conviene mai (bivio «resa»: 90,6 % di battaglie vinte senza resa contro 78,2), la fanteria pesante domina (91,0 % di campagne vinte reclutando soltanto quella), lo stile conta poco. Si tara quando ci sono tutti gli archetipi (cantiere 9).

## 4. Il mondo: regni, territori, campagne, fronti

4.1 **Il territorio.** Il mondo è fatto di territori. Ogni territorio appartiene a un regno, e nella modalità a sciami ha la sua mappa. Un fronte è la guerra dell'anno su un territorio: lo si apre contro un territorio nemico che confina con uno dei propri, e l'avversario può aprirne uno contro un territorio che il giocatore ha preso. La patria del giocatore non è un territorio contendibile: un inverno da giocare c'è sempre (01 §5.5.1.6).

4.2 **Un regno nemico** ha cinque territori (01 §5.6.9: almeno cinque mappe per campagna): tre di confine, uno interno, la capitale. L'interno si attacca avendo preso un confine; la capitale avendo preso l'interno. I tre fronti di oggi — guado, istmo, pianura lunga — sono i tre confini del primo regno. Presa la capitale il regno è vinto: i territori che gli restano passano al giocatore, e il mondo si muove (4.6).

4.3 **La campagna** è la guerra contro un regno, e dura finché quel regno esiste; in un anno se ne conducono al più due, e i fronti aperti sono al più tre o quattro (01 §5.6.9.0). Ogni fronte ha il suo calendario; lo scarto massimo fra i fronti aperti è di due settimane (01 §5.6.9.1). Chiuso un fronte, nello stesso anno se ne può aprire un altro finché restano giornate: è ciò che riempie l'anno (3.10).

4.4 **L'esito territoriale.** Un fronte vinto — per presa o per annientamento — dà il territorio a chi l'ha vinto, dall'inverno che segue; un fronte perduto da chi attaccava non cambia nulla; l'inverno e il richiamo non cambiano nulla (01 §5.18.1, §5.18.2). Il territorio dà rendita a chi lo possiede (01 §5.5.1.6.1): la rendita del regno è quella della patria più quella dei territori presi, e il premio una tantum della campagna vinta scompare quando l'esito territoriale esiste. Restano i premi delle battaglie vinte. Nei territori presi si ordinano le opere permanenti (01 §5.14.2).

4.5 **I regni.** La prima versione ne ha tre: due confinanti e il regno lontano (01 §14.6.1). Differiscono per ciò che i dati fissano una volta (00 §13.2.3): la dottrina del governo (5.2), gli ufficiali, la composizione delle forze, e per il lontano la specializzazione.

4.6 **L'arco della partita.** Vinti i due confinanti il regno lontano diventa confinante; la sua specializzazione si è fissata prima, sull'ambito in cui il giocatore era più debole (01 §14.6.2). Il passaggio di fase cambia il mondo attorno (01 §2.6.4). La partita è compiuta quando cade la capitale del regno lontano; dopo si può continuare a giocare il regno.

4.7 **La modalità a campioni** ha gli stessi regni, gli stessi territori e gli stessi fronti, senza mappa (MC §2.2). La giornata di un suo fronte (MC §11.7) la decide il cantiere che costruisce la modalità, su questa traccia: il fronte è una scala di tre luoghi — avamposto, campo, quartier generale —; ogni giornata vi si combatte al più uno scontro fra chi le due parti hanno destinato a quel fronte; chi vince avanza di un luogo, e vincere al quartier generale avversario è la presa. Così le vie di conclusione, il calendario, lo scarto fra i fronti e l'esito territoriale sono gli stessi delle due modalità.

## 5. L'avversario

5.1 **Tre livelli, una struttura** (A §5.3). Il governo decide per il regno, d'inverno e all'apertura delle campagne. Lo stratega decide per un fronte, ogni giornata. Il tattico decide in battaglia, ogni turno. Tutti e tre sono funzioni deterministiche di una vista ristretta — ciò che quel livello sa — e dei dati; producono i comandi ordinari che ha anche il giocatore, iscritti nei giornali; e nessuno ha una regola che il giocatore non ha (01 §5.9.1.8). Dove serve una regola nuova per l'avversario, la riceve anche il giocatore: la riserva che accorre è la chiamata dalla patria, per tutte e due le parti.

5.2 **Il governo.** Tre compiti.

- *La spesa*, com'è oggi: mantiene, recluta, addestra; coi cantieri 4 e 5 acquisisce e costruisce, entro i tetti d'epoca.
- *La distribuzione* (decisione del titolare: la decide il governo): ogni fronte ha un presidio; il resto è la RISERVA, che sta in patria. Di ciò che recluta, una quota va alla riserva e il resto al fronte che il criterio indica. Quota e criterio sono la DOTTRINA del regno, nei dati: il primo regno tiene in riserva metà di ciò che recluta e rinforza il fronte più debole.
- *La chiamata* (decisione del titolare: una riserva che accorre): quando una campagna si apre su un suo fronte il governo vi chiama la riserva, che arriva dopo le giornate di viaggio dei valori — cinque — al quartier generale di quel fronte. Il giocatore ha lo stesso comando per le formazioni che ha tenuto in patria. Con più fronti aperti la riserva va dove il governo sa la minaccia maggiore, e una volta chiamata resta su quel fronte fino all'inverno: è ciò che dà senso all'aprire due fronti.

Le notizie d'inverno dicono anche la riserva, per intervalli come il resto (01 §5.9.1.7.1).

5.3 **Lo stratega di un fronte** non somma pesi: assegna compiti. Ogni giornata, sulla vista dell'avversario:

- *Il presidio.* Sul quartier generale sta un gruppo armato, e finché il fronte ne ha uno il quartier generale non resta vuoto: comincia la formazione più numerosa (decisione del titolare), e se cade o viene battuta lo sostituisce il gruppo armato che arriva prima. Chi presidia si apposta se ha il nemico accanto e l'ufficiale è incline all'agguato.
- *La sortita.* Un gruppo armato esce contro la formazione armata nota entro il raggio dell'ufficiale quando non si vede in inferiorità — non conta più formazioni armate nemiche di quanti gruppi armati ha, oppure sa il bersaglio senza provviste perché è lui a tagliarlo — e quando il quartier generale resta tenuto: da un altro gruppo, oppure perché chi esce può esservi di ritorno prima che qualunque formazione nota lo prenda.
- *Il soccorso.* Chi sa occupato o minacciato il proprio quartier generale vi torna per la via più breve in giornate, ed entra.
- *L'offensiva.* I gruppi armati che non servono al presidio marciano sul quartier generale del giocatore, girando attorno a ciò che non vogliono combattere; se lo trovano tenuto lo assaltano quando non si vedono in inferiorità, altrimenti si mettono alle spalle di chi è uscito e ne tagliano il rifornimento. Con un solo gruppo armato sul fronte l'ufficiale non attacca: tiene.
- *La memoria.* Lo stratega ricorda dove ha visto l'ultima volta ogni formazione, per le giornate dei valori, e ragiona su quelle posizioni come su posizioni presunte: non dimentica un difensore perché ha fatto un passo indietro.

La ricognizione avversaria esplora; le formazioni non armate stanno dove il presidio le copre.

5.4 **Gli ufficiali** sono parte del disegno. Ogni regno ne ha un elenco nei dati: nome, e i cinque parametri di 01 §14.3. Il governo ne assegna uno a ogni fronte; resta finché il fronte non è perduto. In campagna contano due parametri: la propensione all'attacco — fin dove esce, se assalta un quartier generale tenuto, se prende l'offensiva — e la propensione all'imboscata. In battaglia contano gli altri tre, come già oggi, e l'ufficiale del fronte è il tattico di ogni battaglia di quel fronte (chiude S24e). La fama è un termine chiuso per gradino della propensione all'attacco: prudente, risoluto, irruento.

Chi ascolta lo sa dagli stessi indizi di chi guarda (01 §14.5): la presentazione all'apertura della campagna e prima di ogni battaglia; le mosse osservate dette col loro senso — esce dal quartier generale, vi torna, marcia sul tuo —; tutto nel registro. Ciò che non si osserva non si dice.

Più avanti (cantiere 7): ufficiali che cadono in battaglia e vengono sostituiti, e la fama che comincia vaga e si precisa.

5.5 **La difficoltà** è la quota dell'entrata che il regno avversario riceve (01 §14.1.1), e nient'altro: non tocca mai il comportamento (01 §14.4). Tre livelli nelle impostazioni, coi valori nei dati; il livello si sceglie alla nascita del regno e si può cambiare d'inverno, con effetto dall'entrata seguente. Il livello di riferimento, a cui si tarano i traguardi della sezione 9, è quello di mezzo: quota uno.

5.6 **I vantaggi nascosti** restano quelli di 01 §13.2. Il sistema del bilanciamento misura lo specchio due volte: coi vantaggi, per dire quanto pesano; senza, per dire se una mappa è equilibrata. «Senza» vuol dire che nessuna regola guarda la parte: non che il pareggio va all'altra.

## 6. Il regno completo

6.1 **L'economia.** Entrata: la rendita della patria e dei territori, più i premi delle battaglie vinte. Uscite, in ordine di precedenza: il mantenimento di ciò che si tiene in armi, prelevato da sé all'inizio dell'inverno; il mantenimento dei miglioramenti; le leve; l'addestramento; le acquisizioni; le opere; e fuori dall'inverno, sul riporto, le tre voci brevi (01 §5.5.1.4.1). Il riporto è al più un decimo.

6.2 **Il freno alla crescita è il mantenimento** (01 §4.14.1), e deve mordere: *le forze crescono col territorio, non col tempo.* A territorio fermo un regno che recluta tutto ciò che può arriva a un tetto e vi resta; se un anno la guerra non rende, scioglie. La quota si tara perché a territorio fermo le forze del decimo anno stiano sotto il doppio di quelle del primo. Coi territori la rendita sale e il tetto con essa.

6.3 **Le tappe che restano del piano del regno**, e il cantiere che le costruisce:

- *Tappa 4 — fuori dall'inverno, e ciò che logora* (cantiere 3): l'autonomia in giorni di viveri e la sosta con raccolta come valvola; scorte e derrate; l'avvio del reclutamento con arrivo differito; lo stato di manutenzione delle macchine, il guasto estratto col seme e dichiarato prima come possibilità, la riparazione; l'effetto dell'approvvigionamento e della marcia forzata sull'efficacia in battaglia (01 §5.7, §5.8); il meteo con la sua previsione (01 §12.2.1). È la tappa che dà un costo all'attesa (3.9).
- *Tappa 5 — acquisizioni e passaggio di fase* (cantiere 4): i cinque ambiti, i tetti d'epoca, la soglia distribuita senza quadro che la dichiari, il riquadro del passaggio, gli archetipi nuovi, le macchine da tiro; il governo avversario che acquisisce.
- *Tappa 6 — le opere permanenti* (cantiere 5): fortezza con l'assedio di 01 §8 bis, torre, magazzino, ponte, guado attrezzato, palizzata, vie; chiede l'esito territoriale del cantiere 2.

6.4 **Le due modalità nel regno.** Una sola cucitura: la forma delle forze e i ganci delle voci militari (`ForzeDelRegno`, `EffettoMilitare`). Tutto ciò che questo piano dice del governo, della riserva, della chiamata, dei territori e della difficoltà parla di unità e di misure, e vale identico.

## 7. Le campagne e le battaglie: che cosa cambia nelle regole

Le decisioni che questo piano prende sulle regole di oggi. Ciascuna è nel registro delle decisioni col suo motivo; i numeri sono nei file dei valori.

7.1 **L'annientamento reciproco.** Se una battaglia lascia le due parti senza gruppi armati sul fronte, il fronte è di chi ha vinto quella battaglia. L'annientamento simultaneo dentro la battaglia resta al giocatore (01 §15.2.5, decisione del titolare), e la campagna lo segue. Sostituisce la lettura dell'incarico 32, che dava il fronte al giocatore in ogni caso (3.5).

7.2 **Il quartier generale rifornisce chi gli sta attorno.** Il proprio quartier generale, finché non è occupato, è una zona di rifornimento come una fortezza (01 §5.2.2.6): chi sta sulla casella o in una delle otto attorno non è tagliato. È l'origine dei rifornimenti (01 §5.2.1): un presidio non resta senza viveri in casa propria.

7.3 **Il passo delle colonne.** La soglia di volume per giornata aggiuntiva si alza, perché una formazione grande sia più lenta di una piccola ma non tre o cinque volte: il rapporto fra la più lenta e la più veloce delle formazioni con cui un regno comincia non supera due.

7.4 **Le decisioni delle due parti sulla stessa situazione.** L'avversario decide su ciò che sapeva all'apertura della giornata: gli ordini che il giocatore ha dato nella giornata — un agguato, una divisione — non glieli rivela nessuno, e nemmeno glieli nasconde (3.7). Un gruppo appostato resta occulto finché non dà un ordine diverso o non viene scoperto.

7.5 **La presa in tre giornate resta** (decisione del titolare). Ciò che la rende difendibile non è il numero: è il presidio che non esce (5.3), la zona di rifornimento (7.2), il passo (7.3) e la chiamata (5.2).

7.6 **La battaglia a sciami** conserva l'ossatura. Restano da costruire: l'effetto di approvvigionamento e stanchezza all'apertura (cantiere 3); la caratteristica del campo ricavata dalla casella in cui si combatte, e le opere da campo (cantiere 5); le macchine (cantieri 3 e 4); la taratura degli archetipi e della resa (cantiere 9).

7.7 **La battaglia a campioni** si costruisce come si costruì quella a sciami (00 §16.4): prima uno scontro solo, accessibile da capo a fondo, ai tester; poi il suo regno e i suoi fronti (cantieri 7 e 8).

## 8. L'architettura

8.1 **Gli strati.** Battaglia, fronte, regno: tre strati con Motore, Sessione e giornale propri, ciascuno riceve dal sottostante un esito autosufficiente (RDA-162). Il mondo non è un quarto strato: è stato del regno — i regni, i territori, chi li possiede, le campagne dell'anno coi loro fronti —, e i fronti aperti sono slot annidati nello slot del regno, uno per fronte. Lo scarto fra i calendari è una regola del regno, che dice a ogni fronte se può avanzare.

8.2 **L'avversario** sta nel Motore, in tre organi con la stessa forma: una vista ristretta in ingresso, comandi ordinari in uscita.

- `GovernoAvversario`: riceve lo stato del proprio regno e ciò che sa dei fronti; dà ordini di spesa, di destinazione e di chiamata.
- `StrategaDiFronte`: riceve la `VistaAvversario` — i propri gruppi, la geografia, le formazioni note con l'età della notizia, l'ufficiale — e dà il prossimo comando di campagna. Sostituisce la somma di pesi di `CondottaAvversaria`, che resta per le campagne nate prima e per le campagne di prova.
- `TatticoBattaglia`: com'è, con l'ufficiale del fronte.

Una campagna dichiara le regole con cui è nata (`RegoleDiCampagna`): una campagna cominciata prima di una regola nuova prosegue con le sue (00 §15). Lo strumento del bilanciamento può far nascere una campagna con le regole di prima: è così che ritrova un difetto già corretto.

8.3 **La simmetria per costruzione.** Ogni cosa che l'avversario fa passa per un comando che ha anche il giocatore e per la stessa validazione. Le sonde degli invarianti lo sorvegliano: un arrivo, una chiamata, un presidio che non siano quelli che il regno ha sono una violazione.

8.4 **I dati.** `regno.json` oggi tiene insieme il regno del giocatore, il regno avversario e i fronti. Col mondo (cantiere 2) si divide: il mondo — regni, territori, confini, mappe —, e per ogni regno la dottrina, gli ufficiali e le forze con cui comincia. Nessun numero di gioco entra nel codice (00 §13.1).

8.5 **Le versioni.** La versione dei valori sale a ogni regola che cambia come prosegue una partita in corso. Gli schemi dei giornali salgono soltanto quando uno stato non si rilegge più: i campi nuovi sono facoltativi finché si può, come dall'incarico 34.

8.6 **Le due modalità.** Il regno comune non nomina la modalità (cancello dei confini, A §14.5). Il mondo, il governo, la riserva, la difficoltà e il motore delle corse stanno dalla parte comune; lo stratega di fronte e la mappa stanno dalla parte degli sciami.

## 9. I cantieri, e il loro traguardo

Ogni cantiere è un incarico, o più d'uno. Il traguardo è una grandezza del rapporto di bilanciamento con la fascia in cui deve stare; i traguardi stanno in `Bilanciamento/traguardi.json`, e `scripts/bilanciamento.py traguardi` rifiuta la corsa che ne esce. Un traguardo che non si raggiunge si cambia strada o si rivede, scrivendo il motivo qui e nel registro.

**La difficoltà di riferimento.** A quota uno, sul piano di base: chi gioca bene (metodico, manovriero) vince fra il 50 e il 75 % delle campagne e ne perde fra il 10 e il 25; chi gioca male (principiante, distratto) ne vince fra il 20 e il 50 e ne perde fra il 20 e il 50; nessun profilo che cerca la battaglia passa più di un anno su dieci senza combattere. Sono le fasce contro cui si tara tutto il resto.

| cantiere | che cosa costruisce | traguardo |
|---|---|---|
| **1 — L'avversario che fa la guerra** (incarico 37) | il governo che distribuisce e chiama la riserva, la chiamata dalla patria per il giocatore, lo stratega di fronte, gli ufficiali; 7.1, 7.2, 7.3; il freno del mantenimento | rapporto di forze sul fronte sotto 2; prese senza battaglia sotto 50 su 2 000 campagne; attese senza battaglia sotto il 50 %; difensore attaccato in almeno una campagna su due; bivio «quanti gruppi» entro venti punti fra «non riunisce» e «tre»; occupazioni respinte sopra il 20 %; specchio senza vantaggi entro due a uno; anni con scioglimenti sopra zero e forze del decimo anno sotto il doppio; mediana delle campagne decise sopra 30 giornate |
| **2 — Il mondo, prima parte** | territori ed esito territoriale, rendita dei territori, due fronti nello stesso anno con lo scarto fra i calendari, la schermata delle campagne, il contrattacco avversario su un territorio preso, la scelta della difficoltà | giornate di guerra giocate per anno sopra 45 (mediana); anni con due fronti sopra il 30 % per i profili che li aprono; il bivio «notizie» vale almeno dieci punti di campagne vinte; le fasce di riferimento tengono ai tre livelli di difficoltà, ciascuno con le sue |
| **3 — Ciò che logora** (tappa 4) | autonomia, scorte, voci fuori dall'inverno, macchine e guasti, approvvigionamento e marcia forzata in battaglia, meteo | attese oltre le trenta giornate sotto il 10 % delle campagne; battaglie combattute senza provviste perse almeno dieci punti più delle altre; nessuna corsa ferma col caso acceso su 1 000 semi |
| **4 — Le acquisizioni e il passaggio di fase** (tappa 5) | ambiti, tetti, soglia distribuita, riquadro, archetipi nuovi, governo che acquisisce | il passaggio cade fra il decimo e il ventesimo anno per chi gioca bene; nessun ambito porta da solo oltre dieci punti di campagne vinte; chi rinvia il passaggio non vince più di chi non lo rinvia |
| **5 — Le opere e l'assedio** (tappa 6) | fortezza, torre, magazzino, ponte, guado, palizzata, vie; assedio; caratteristica del campo dalla casella | chi difende un territorio con una fortezza presidiata lo tiene almeno due volte su tre contro forze pari; i formati minori con una torre non superano i due terzi (01 §5.14.5.2) |
| **6 — Il mondo, seconda parte** | il secondo regno confinante, il regno lontano e la specializzazione, il mondo che cambia al passaggio di fase, le dottrine dei governi, gli ufficiali che cadono | una partita intera — dalla nascita alla capitale del regno lontano — si conclude fra i 25 e i 45 anni per chi gioca bene; nessuna dottrina di governo è battuta da una sola condotta in più di tre campagne su quattro |
| **7 — Lo scontro a campioni** | lo scontro su due linee, solo, accessibile, ai tester; il suo banco | morti ogni cento scontri nella fascia che il cantiere fissa (MC §10); nessuna composizione vince più di due scontri su tre contro tutte le altre (MC §10.5) |
| **8 — La modalità a campioni nel gioco** | le forze e i ganci dei campioni, il fronte senza mappa, la modalità nel motore delle corse | le fasce di riferimento valgono nella seconda modalità sul suo piano di base |
| **9 — La taratura della battaglia a sciami** | archetipi, munizioni e protezioni, resa e ritirata, vantaggio della sorpresa | nessuna leva porta da sola oltre dieci punti di campagne vinte (bivio «che cosa reclutare»); la resa di serie non perde più di cinque punti di battaglie rispetto al non arrendersi mai; un gruppo di forza doppia vince fra l'80 e il 95 % delle battaglie |
| **10 — La rifinitura** | lingua inglese, verbosità, apprendimento dei segnali, rigiocatura, predisposizione alla partita fra dispositivi | le fasce di riferimento tengono sugli estremi delle forbici (00 §13.2.4); nessuna corsa ferma e nessun invariante violato su un milione di anni |

L'ordine fra 2, 3, 4 e 5 è di dipendenza: il 5 chiede il 2; il 4 chiede il 3 per le macchine; il 6 chiede 2 e 4. Il 7 non dipende da nulla dopo l'1 e si può anticipare.

## 10. Come deve crescere il sistema delle prove

10.1 **I traguardi come cancello** (cantiere 1): `Bilanciamento/traguardi.json` e il comando `traguardi`.

10.2 **Lo specchio in due misure**, coi vantaggi nascosti e senza (cantiere 1).

10.3 **I profili usano i comandi nuovi.** A ogni comando che il giocatore riceve, un profilo che lo usa e un bivio che ne misura l'effetto: la chiamata dalla patria (cantiere 1), il secondo fronte (2), le scorte (3), l'ordine delle acquisizioni (4), le opere (5).

10.4 **Le varianti di valori.** Il piano può nominare una cartella di valori sovrapposti a quelli del gioco: i tre livelli di difficoltà (cantiere 2), gli estremi delle forbici (cantiere 10).

10.5 **Le partite lunghe.** Oltre i dieci anni, fino alla conclusione che il gioco prevede, quando il mondo la dà (cantieri 4 e 6).

10.6 **La seconda modalità** entra come seconda realizzazione di `ModalitaDelleCorse` (cantiere 8).

10.7 **Il tester con VoiceOver** gioca modi diversi e fronti diversi, non una partita ripetuta: i suoi modi di giocare sono dati (`scripts/tester.py`), e a ogni cantiere ne riceve uno che usa ciò che il cantiere aggiunge.

10.8 **I difetti noti**: ogni difetto corretto resta in `Bilanciamento/difetti-noti.json` con la variante di laboratorio che lo rimette, e il sistema deve continuare a ritrovarlo lì e a non trovarlo nel gioco.

## 11. Lo stato dei cantieri

Si aggiorna alla fine di ogni incarico: che cosa è costruito, con quali misure, che cosa resta.

*Cantiere 1 (incarico 37).* In costruzione: lo stato si scrive alla consegna.
