# Il progetto d'insieme

Documento di piano — versione 1.1 (2026-12-28, incarico 37: il cantiere 1 costruito e misurato)

## A che cosa serve

Dice com'è fatto il gioco FINITO, che cosa del gioco di oggi non regge e come si cambia, l'architettura che porta fin lì, e in quale ordine lo si costruisce. Non è una proposta: è il piano che gli incarichi seguono. Chi riceve un incarico lo legge per primo, costruisce il cantiere che l'incarico indica, misura il suo traguardo con il sistema del bilanciamento (`Bilanciamento/LEGGIMI.md`) e aggiorna la sezione 11 con ciò che ha trovato.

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

**3.12 Chi entra in una casella tenuta è svantaggiato, e a parità nessuno ha motivo di farlo** (misure dell'incarico 37, `Bilanciamento/linea-di-base/rapporto.md` al commit `10f5f1b`). In battaglia agisce per primo chi occupava la casella, e le perdite si scambiano all'incirca uno a uno: una sortita o un assalto decisi contando le formazioni sono spesso un suicidio. Con la sortita del presidio accesa il quartier generale avversario si prendeva ancora senza battaglia 178 volte sul guado; spenta, mai. Allo specchio a forze e a condotta pari l'86–95 % delle campagne finisce con l'inverno. È la stessa radice di 3.9: finché aspettare non costa, la guerra fra pari non si decide.

**3.13 Il regno avversario si dissangua.** Con un fronte per anno il giocatore porta tutto dove l'avversario è più debole, e chi perde il fronte vi perde presidio e riserva: in dieci anni le forze del metodico passano da 68 a 112 atomi, quelle avversarie da 124 a 88, e le campagne vinte dal 74 % del primo anno al 92 del decimo (alla build 36 scendevano dal 100 al 54). Il rapporto di forze sul fronte è sceso da 3,8 a 2,0 e non oltre. Lo cura l'esito territoriale (4.4): un fronte perduto non si ripresidia, è un territorio in meno.

**3.14 La geografia pesa attorno ai quartieri generali.** Giocata dai due capi della mappa, a forze pari, la stessa campagna dà a chi attacca l'85 e il 62 % sul guado, il 95 e il 94 sull'istmo, l'85 e l'87 sulla pianura lunga; con l'acqua entro due caselle attorno a un solo quartier generale la pianura dà il 2,5 e l'82,5 (prova `BilanciamentoTest`). Le mappe dei territori si disegnano guardando quella misura.

## 4. Il mondo: regni, territori, campagne, fronti

4.1 **Il territorio.** Il mondo è fatto di territori. Ogni territorio appartiene a un regno, e nella modalità a sciami ha la sua mappa. Un fronte è la guerra dell'anno su un territorio: lo si apre contro un territorio nemico che confina con uno dei propri, e l'avversario può aprirne uno contro un territorio che il giocatore ha preso. La patria del giocatore non è un territorio contendibile: un inverno da giocare c'è sempre (01 §5.5.1.6).

4.2 **Un regno nemico** ha cinque territori (01 §5.6.9: almeno cinque mappe per campagna): tre di confine, uno interno, la capitale. L'interno si attacca avendo preso un confine; la capitale avendo preso l'interno. I tre fronti di oggi — guado, istmo, pianura lunga — sono i tre confini del primo regno. Presa la capitale il regno è vinto: i territori che gli restano passano al giocatore, e il mondo si muove (4.6).

4.3 **La campagna** è la guerra contro un regno, e dura finché quel regno esiste; in un anno se ne conducono al più due, e i fronti aperti sono al più tre o quattro (01 §5.6.9.0). Ogni fronte ha il suo calendario; lo scarto massimo fra i fronti aperti è di due settimane (01 §5.6.9.1). Chiuso un fronte, nello stesso anno se ne può aprire un altro finché restano giornate: è ciò che riempie l'anno (3.10).

4.4 **L'esito territoriale.** Un fronte vinto — per presa o per annientamento — dà il territorio a chi l'ha vinto, dall'inverno che segue; un fronte perduto da chi attaccava non cambia nulla; l'inverno e il richiamo non cambiano nulla (01 §5.18.1, §5.18.2). Il territorio dà rendita a chi lo possiede (01 §5.5.1.6.1): la rendita del regno è quella della patria più quella dei territori presi, e il premio una tantum della campagna vinta scompare quando l'esito territoriale esiste. Restano i premi delle battaglie vinte. Nei territori presi si ordinano le opere permanenti (01 §5.14.2).

4.5 **I regni.** La prima versione ne ha tre: due confinanti e il regno lontano (01 §14.6.1). Differiscono per ciò che i dati fissano una volta (00 §13.2.3): la dottrina del governo (5.2), gli ufficiali, la composizione delle forze, e per il lontano la specializzazione.

4.6 **L'arco della partita.** Vinti i due confinanti il regno lontano diventa confinante; la sua specializzazione si è fissata prima, sull'ambito in cui il giocatore era più debole (01 §14.6.2). Il passaggio di fase cambia il mondo attorno (01 §2.6.4). La partita è compiuta quando cade la capitale del regno lontano; dopo si può continuare a giocare il regno.

4.7 **La modalità a campioni** ha gli stessi regni, gli stessi territori e gli stessi fronti, senza mappa (MC §2.2). La giornata di un suo fronte (MC §11.7) la decide il cantiere che costruisce la modalità, su questa traccia: il fronte è una scala di tre luoghi — avamposto, campo, quartier generale —; ogni giornata vi si combatte al più uno scontro fra chi le due parti hanno destinato a quel fronte; chi vince avanza di un luogo, e vincere al quartier generale avversario è la presa. Così le vie di conclusione, il calendario, lo scarto fra i fronti e l'esito territoriale sono gli stessi delle due modalità.

## 5. L'avversario

5.1 **Tre livelli, una struttura** (A §5.3). Il governo decide per il regno, d'inverno e all'apertura delle campagne. Lo stratega decide per un fronte, ogni giornata. Il tattico decide in battaglia, ogni turno. Tutti e tre sono funzioni deterministiche di una vista ristretta — ciò che quel livello sa — e dei dati; producono i comandi ordinari che ha anche il giocatore, iscritti nei giornali; e nessuno ha una regola che il giocatore non ha (01 §5.9.1.8). Dove serve una regola nuova per l'avversario, la riceve anche il giocatore: la riserva che accorre è la chiamata dalla patria, per tutte e due le parti. Il cantiere 1 l'ha costruita per l'avversario; il comando del giocatore — chiamare a campagna aperta le formazioni tenute in patria, con le stesse giornate di viaggio — lo costruisce il cantiere 2, ed è lo scostamento S35a finché manca.

5.2 **Il governo.** Tre compiti.

- *La spesa*, com'è oggi: mantiene, recluta, addestra; coi cantieri 4 e 5 acquisisce e costruisce, entro i tetti d'epoca.
- *La distribuzione* (decisione del titolare: la decide il governo): ogni fronte ha un presidio; il resto è la RISERVA, che sta in patria. Un fronte rimasto senza nulla in armi riceve per primo: le reclute di primavera, o altrimenti la formazione maggiore della riserva. Poi ciò che si recluta va alla riserva finché la riserva è sotto la sua quota di TUTTO ciò che il regno ha in armi, e oltre la quota al fronte più debole. Quota e criterio sono la DOTTRINA del regno, nei dati (`regno.json`, `avversari.quota_riserva`): il primo regno tiene in riserva la metà. La quota è del totale e non di ciò che si recluta: con una leva per inverno, una quota delle reclute mandava ogni leva alla riserva e i fronti non crescevano mai (misura dell'incarico 37).
- *La chiamata* (decisione del titolare: una riserva che accorre): quando una campagna si apre su un suo fronte il governo vi chiama la riserva, che arriva dopo le giornate di viaggio dei valori — cinque — al quartier generale di quel fronte, riunita in una formazione sola; a campagna conclusa ciò che ne resta torna riserva. Le reclute avversarie dell'estate e dell'autunno raggiungono il fronte nell'anno, con la regola del giocatore (chiude S31m). Il giocatore avrà lo stesso comando per le formazioni che ha tenuto in patria (cantiere 2). Con più fronti aperti la riserva va dove il governo sa la minaccia maggiore, e una volta chiamata resta su quel fronte fino all'inverno: è ciò che dà senso all'aprire due fronti.

Le notizie d'inverno dicono anche la riserva, per intervalli come il resto (01 §5.9.1.7.1).

5.3 **Lo stratega di un fronte** non somma pesi: assegna compiti (`StrategaDiFronte`). Ogni giornata, sulla vista dell'avversario:

- *Il presidio.* Sul quartier generale sta un gruppo armato, e finché il fronte ne ha uno il quartier generale non resta vuoto: comincia la formazione più numerosa (decisione del titolare), e se nessuno vi sta vi torna il gruppo armato che arriva prima. Chi presidia NON ESCE: si apposta se ha il nemico accanto e l'ufficiale è incline all'agguato, e altrimenti tiene. La prima stesura di questo piano lo faceva uscire contro chi gli stava accanto; le misure hanno mostrato che ogni uscita regalava il quartier generale (3.12), e la via resta nel codice dietro un valore spento (`sortita_del_presidio`).
- *Il soccorso.* Chi sa occupato il proprio quartier generale vi torna per la via più breve in giornate, ed entra; il gruppo battuto che vi sta ancora confluisce in chi arriva, o gli fa posto.
- *La dottrina dell'ufficiale*, per ciò che non serve al presidio — la riserva arrivata, le reclute —, secondo la sua fama (5.4): il *prudente* riunisce tutto al presidio; l'*intraprendente* marcia sul quartier generale del giocatore finché lo crede libero, vi entra, e se lo sa tenuto torna a coprire il proprio; l'*irruente* fa lo stesso, e in più esce contro la formazione armata che sa entro il suo raggio e assalta il quartier generale tenuto, finché non si vede in inferiorità. L'inferiorità si conta in formazioni armate e non in uomini: nessuna delle due parti conosce la consistenza di ciò che vede (02 §6.4.1).
- *La memoria.* Lo stratega ricorda dove ha visto l'ultima volta ogni formazione armata, per le giornate dei valori — sei —, e ragiona su quelle posizioni come su quelle che osserva; un ricordo la cui casella osserva ancora, vuota, lo cancella.

La ricognizione avversaria esplora; le formazioni non armate stanno dove sono. Ciò che la prima stesura prevedeva e NON è costruito: il taglio dei rifornimenti cercato di proposito alle spalle di chi è uscito, e il riordino degli sciami (S31i resta aperto per lo stratega: le forze avversarie nascono già organizzate nei dati).

5.4 **Gli ufficiali** sono parte del disegno. Ogni regno ne ha un elenco nei dati: nome, e i cinque parametri di 01 §14.3. Il governo ne assegna uno a ogni fronte; resta finché il fronte non è perduto. In campagna contano due parametri: la propensione all'attacco — fin dove esce, se assalta un quartier generale tenuto, se prende l'offensiva — e la propensione all'imboscata. In battaglia contano gli altri tre, come già oggi, e l'ufficiale del fronte è il tattico di ogni battaglia di quel fronte (chiude S24e). La fama è un termine chiuso per gradino della propensione all'attacco: prudente, intraprendente, irruente — tre termini che non cambiano col genere di chi li porta. Il primo regno ha Ardan al guado (intraprendente), Velko all'istmo (prudente), Tisa alla pianura lunga (irruente): nomi inventati (00 §12). Per ora i tre combattono in battaglia con gli stessi parametri: differenziarli lì è materia del cantiere 9.

Chi ascolta lo sa dagli stessi indizi di chi guarda (01 §14.5). Costruito: il nome e la fama in coda all'informazione di stato della campagna, che si sente all'apertura e ogni volta che la si chiede. Da costruire (cantiere 2): l'ufficiale nella scelta del fronte e nelle notizie d'inverno, la presentazione prima di ogni battaglia, e le mosse osservate dette col loro senso — esce dal quartier generale, vi torna, marcia sul tuo —, nel registro. Ciò che non si osserva non si dice.

Più avanti (cantiere 7): ufficiali che cadono in battaglia e vengono sostituiti, e la fama che comincia vaga e si precisa.

5.5 **La difficoltà** è la quota dell'entrata che il regno avversario riceve (01 §14.1.1), e nient'altro: non tocca mai il comportamento (01 §14.4). Tre livelli nelle impostazioni, coi valori nei dati; il livello si sceglie alla nascita del regno e si può cambiare d'inverno, con effetto dall'entrata seguente. Il livello di riferimento, a cui si tarano i traguardi della sezione 9, è quello di mezzo: quota uno.

5.6 **I vantaggi nascosti** restano quelli di 01 §13.2, e **lo specchio** misura due cose distinte, sempre a forze pari. *Dai due capi*: chi attacca gioca la stessa campagna dal proprio quartier generale e, sulla mappa capovolta, da quello avversario, contro lo stratega e l'ufficiale di quel fronte: dice se la mappa decide (3.14), e il cancello vuole lo scarto fra i due capi entro un terzo. *A condotta pari*: le due parti hanno lo stesso stratega e lo stesso ufficiale: dice se fra pari qualcosa accade (3.12), e quanto pesano i vantaggi nascosti nelle battaglie (dal 36 al 54 % vinte dalla parte del giocatore). Sostituisce lo specchio dell'incarico 36, che dava alle due parti la condotta a pesi, e la prima stesura di questo punto, che lo voleva misurato coi vantaggi e senza.

## 6. Il regno completo

6.1 **L'economia.** Entrata: la rendita della patria e dei territori, più i premi delle battaglie vinte. Uscite, in ordine di precedenza: il mantenimento di ciò che si tiene in armi, prelevato da sé all'inizio dell'inverno; il mantenimento dei miglioramenti; le leve; l'addestramento; le acquisizioni; le opere; e fuori dall'inverno, sul riporto, le tre voci brevi (01 §5.5.1.4.1). Il riporto è al più un decimo.

6.2 **Il freno alla crescita è il mantenimento** (01 §4.14.1), e deve mordere: *le forze crescono col territorio, non col tempo.* A territorio fermo un regno che recluta tutto ciò che può arriva a un tetto e vi resta; se un anno la guerra non rende, scioglie. La quota è una moneta l'anno per atomo (era 0,4): a territorio fermo un regno non tiene più uomini di quanti la rendita ne mantiene — 200 monete, e di fatto 180 atomi —, e chi combatte ogni anno sta sotto il doppio delle forze con cui è cominciato (il metodico va da 68 a 112). Nessuno scioglie: si smette di reclutare prima di dover sciogliere, e lo scioglimento comparirà quando un territorio perduto abbasserà la rendita (cantiere 2), dove la quota si ritara. La decisione del titolare del 5 dicembre teneva la quota di allora fino a che si fosse giocato: la cambia questo piano, e la nota per il titolare lo dice. Coi territori la rendita sale e il tetto con essa.

6.3 **Le tappe che restano del piano del regno**, e il cantiere che le costruisce:

- *Tappa 4 — fuori dall'inverno, e ciò che logora* (cantiere 3): l'autonomia in giorni di viveri e la sosta con raccolta come valvola; scorte e derrate; l'avvio del reclutamento con arrivo differito; lo stato di manutenzione delle macchine, il guasto estratto col seme e dichiarato prima come possibilità, la riparazione; l'effetto dell'approvvigionamento e della marcia forzata sull'efficacia in battaglia (01 §5.7, §5.8); il meteo con la sua previsione (01 §12.2.1). È la tappa che dà un costo all'attesa (3.9).
- *Tappa 5 — acquisizioni e passaggio di fase* (cantiere 4): i cinque ambiti, i tetti d'epoca, la soglia distribuita senza quadro che la dichiari, il riquadro del passaggio, gli archetipi nuovi, le macchine da tiro; il governo avversario che acquisisce.
- *Tappa 6 — le opere permanenti* (cantiere 5): fortezza con l'assedio di 01 §8 bis, torre, magazzino, ponte, guado attrezzato, palizzata, vie; chiede l'esito territoriale del cantiere 2.

6.4 **Le due modalità nel regno.** Una sola cucitura: la forma delle forze e i ganci delle voci militari (`ForzeDelRegno`, `EffettoMilitare`). Tutto ciò che questo piano dice del governo, della riserva, della chiamata, dei territori e della difficoltà parla di unità e di misure, e vale identico.

## 7. Le campagne e le battaglie: che cosa cambia nelle regole

Le decisioni che questo piano prende sulle regole di oggi. Ciascuna è nel registro delle decisioni col suo motivo; i numeri sono nei file dei valori.

7.1 **L'annientamento reciproco.** Se una battaglia lascia le due parti senza gruppi armati sul fronte, il fronte è di chi ha vinto quella battaglia. L'annientamento simultaneo dentro la battaglia resta al giocatore (01 §15.2.5, decisione del titolare), e la campagna lo segue. Sostituisce la lettura dell'incarico 32, che dava il fronte al giocatore in ogni caso (3.5).

7.2 **Il quartier generale rifornisce chi gli sta attorno.** Il proprio quartier generale, finché non è occupato, è una zona di rifornimento come una fortezza (01 §5.2.2.6): chi sta sulla casella o in una delle otto attorno non è tagliato. È l'origine dei rifornimenti (01 §5.2.1): un presidio non resta senza viveri in casa propria.

7.3 **Il passo delle colonne.** La soglia di volume per giornata aggiuntiva sale da 250 a 600, perché una formazione grande sia più lenta di una piccola ma non tre o cinque volte: il rapporto fra la più lenta e la più veloce delle formazioni con cui un regno comincia non supera due. Il passo è una delle regole con cui una campagna nasce: una campagna della prima edizione conserva la soglia di allora (`soglia_volume_della_prima_edizione`).

7.4 **Le decisioni delle due parti sulla stessa situazione.** L'avversario decide su ciò che sapeva all'apertura della giornata: gli ordini che il giocatore ha dato nella giornata — un agguato, una divisione — non glieli rivela nessuno, e nemmeno glieli nasconde (3.7). Un gruppo appostato resta occulto finché non dà un ordine diverso o non viene scoperto. NON costruita nel cantiere 1: va col cantiere 3, che tocca l'ordine di risoluzione della giornata.

7.5 **La presa in tre giornate resta** (decisione del titolare). Ciò che la rende difendibile non è il numero: è il presidio che non esce (5.3), la zona di rifornimento (7.2), il passo (7.3) e la chiamata (5.2).

7.6 **La battaglia a sciami** conserva l'ossatura. Restano da costruire: l'effetto di approvvigionamento e stanchezza all'apertura (cantiere 3); la caratteristica del campo ricavata dalla casella in cui si combatte, e le opere da campo (cantiere 5); le macchine (cantieri 3 e 4); la taratura degli archetipi e della resa (cantiere 9).

7.7 **La battaglia a campioni** si costruisce come si costruì quella a sciami (00 §16.4): prima uno scontro solo, accessibile da capo a fondo, ai tester; poi il suo regno e i suoi fronti (cantieri 7 e 8).

## 8. L'architettura

8.1 **Gli strati.** Battaglia, fronte, regno: tre strati con Motore, Sessione e giornale propri, ciascuno riceve dal sottostante un esito autosufficiente (RDA-162). Il mondo non è un quarto strato: è stato del regno — i regni, i territori, chi li possiede, le campagne dell'anno coi loro fronti —, e i fronti aperti sono slot annidati nello slot del regno, uno per fronte. Lo scarto fra i calendari è una regola del regno, che dice a ogni fronte se può avanzare.

8.2 **L'avversario** sta nel Motore, in tre organi con la stessa forma: una vista ristretta in ingresso, comandi ordinari in uscita.

- Il governo: riceve lo stato del proprio regno e ciò che sa dei fronti; dà ordini di spesa, di destinazione e di chiamata. Oggi sta in `MotoreRegno` (`ordiniDelGoverno`, `assegnaAiFronti`) e nel ponte che apre la campagna (`PonteRegnoCampagna.scenario`); diventa un tipo a sé, `GovernoAvversario`, col mondo (cantiere 2), quando i regni sono più d'uno.
- `StrategaDiFronte`: riceve la `VistaAvversario` — i propri gruppi, la geografia, le formazioni note con l'età della notizia, l'ufficiale — e dà il prossimo comando di campagna. Sostituisce la somma di pesi di `CondottaAvversaria`, che resta per le campagne nate prima e per le campagne di prova.
- `TatticoBattaglia`: com'è, con l'ufficiale del fronte.

Una campagna dichiara le regole con cui è nata (`RegoleDiCampagna`, con l'EDIZIONE e l'ufficiale): una campagna cominciata prima di una regola nuova prosegue con le sue (00 §15). La seconda edizione è quella di questo piano: lo stratega, gli arrivi dell'avversario, 7.1, 7.2, 7.3. Lo strumento del bilanciamento può far nascere una campagna con la prima (variante `regole_di_prima`): è così che ritrova un difetto già corretto.

8.3 **La simmetria per costruzione.** Ogni cosa che l'avversario fa passa per un comando che ha anche il giocatore e per la stessa validazione. Le sonde degli invarianti lo sorvegliano: un arrivo, una chiamata, un presidio che non siano quelli che il regno ha sono una violazione.

8.4 **I dati.** `regno.json` oggi tiene insieme il regno del giocatore, il regno avversario e i fronti. Col mondo (cantiere 2) si divide: il mondo — regni, territori, confini, mappe —, e per ogni regno la dottrina, gli ufficiali e le forze con cui comincia. Nessun numero di gioco entra nel codice (00 §13.1).

8.5 **Le versioni.** La versione dei valori sale a ogni regola che cambia come prosegue una partita in corso. Gli schemi dei giornali salgono soltanto quando uno stato non si rilegge più, o quando rigiocarlo darebbe un'altra storia: i campi nuovi sono facoltativi finché si può, come dall'incarico 34. Col cantiere 1: valori 0.20.0, con le versioni dalla 0.16.0 fra le compatibili per battaglie e campagne, che proseguono con la loro edizione; schema del giornale del regno da 3 a 4, perché un regno di prima rigiocato con la riserva e il mantenimento nuovi non è più quello lasciato.

8.5.1 **I nomi.** La lista chiusa dei nomi (01 §5.6.0.4) ne lascia sempre sei all'avversario (`nomi_per_l_avversario`): le unità del regno del giocatore sono al più i nomi della lista meno quelli, e raggiunto il tetto le reclute confluiscono. Senza, un regno che teneva in patria quasi tutte le sue unità non poteva più aprire una campagna (una corsa su 9 900, incarico 37).

8.6 **Le due modalità.** Il regno comune non nomina la modalità (cancello dei confini, A §14.5). Il mondo, il governo, la riserva, la difficoltà e il motore delle corse stanno dalla parte comune; lo stratega di fronte e la mappa stanno dalla parte degli sciami.

## 9. I cantieri, e il loro traguardo

Ogni cantiere è un incarico, o più d'uno. Il traguardo è una grandezza del rapporto di bilanciamento con la fascia in cui deve stare; i traguardi stanno in `Bilanciamento/traguardi.json`, ciascuno con lo stato — raggiunto, o da raggiungere dal cantiere che lo ha in carico —, e `scripts/bilanciamento.py traguardi`, che il collaudo esegue sulla linea di base, rifiuta il traguardo raggiunto che esce dalla fascia e quello da raggiungere che vi è entrato. Un traguardo che non si raggiunge si cambia strada o si rivede, scrivendo il motivo qui (sezione 11) e nel registro.

**La difficoltà di riferimento.** A quota uno, sul piano di base: chi gioca bene (metodico, manovriero) vince fra il 50 e il 75 % delle campagne e ne perde fra il 10 e il 25; chi gioca male (principiante, distratto) ne vince fra il 20 e il 50 e ne perde fra il 20 e il 50; nessun profilo che cerca la battaglia passa più di un anno su dieci senza combattere. Sono le fasce contro cui si tara tutto il resto.

| cantiere | che cosa costruisce | traguardo |
|---|---|---|
| **1 — L'avversario che fa la guerra** (incarico 37; costruito, salvo ciò che la sezione 11 dichiara) | il governo che distribuisce e chiama la riserva, lo stratega di fronte, gli ufficiali; 7.1, 7.2, 7.3; il freno del mantenimento; lo specchio dai due capi; i traguardi come cancello | RAGGIUNTI: prese senza battaglia sotto 50 su 2 000 campagne (0); bivio «quanti gruppi» entro venti punti fra «non riunisce» e «tre» (13,0 e 2,7); scarto dello specchio fra i due capi entro un terzo (23,0; 1,0; 2,3); forze del decimo anno sotto il doppio per chi gioca bene (1,65); nessun invariante violato. PASSATI AD ALTRI CANTIERI, col motivo nella sezione 11: rapporto di forze sotto 2, difensore attaccato, guardia che paga, mediana delle campagne decise, freno per ogni profilo (cantiere 2); attese senza battaglia, inverno dell'attendista, occupazioni respinte, condotta pari che decide (cantiere 3) |
| **2 — Il mondo, prima parte** | territori ed esito territoriale, rendita dei territori, due fronti nello stesso anno con lo scarto fra i calendari, la schermata delle campagne, il contrattacco avversario su un territorio preso, la chiamata dalla patria per il giocatore, l'ufficiale nella scelta del fronte e le sue mosse dette col loro senso, la scelta della difficoltà, la quota del mantenimento ritarata sulla rendita dei territori | giornate di guerra giocate per anno sopra 45 (mediana) e mediana delle campagne decise sopra 30 giornate; anni con due fronti sopra il 30 % per i profili che li aprono; rapporto di forze sul fronte sotto 2 (oggi 2,0); il difensore combatte almeno un anno su due (oggi uno su tre); una guardia non fa vincere meno campagne che nessuna (oggi 83,7 contro 87,9); forze del decimo anno sotto il doppio per ogni profilo che combatte (oggi fino a 150 da 68); le fasce di riferimento tengono ai tre livelli di difficoltà, ciascuno con le sue (oggi il metodico vince l'83,5 % e perde l'1,1; il principiante il 64,6 e il 26,7). Già raggiunto: il bivio «notizie» vale almeno dieci punti (26,8) |
| **3 — Ciò che logora** (tappa 4) | autonomia, scorte, voci fuori dall'inverno, macchine e guasti, approvvigionamento e marcia forzata in battaglia, meteo; le decisioni delle due parti sulla stessa situazione (7.4) | attese senza più una battaglia sotto il 50 % (oggi 79,4) e campagne dell'attendista finite con l'inverno sotto il 20 % (oggi 77,5); occupazioni del proprio quartier generale respinte almeno una su cinque (oggi nessuna); allo specchio a condotta pari almeno una campagna su cinque decisa (oggi dal 5 al 14 %); battaglie combattute senza provviste perse almeno dieci punti più delle altre; nessuna corsa ferma col caso acceso su 1 000 semi |
| **4 — Le acquisizioni e il passaggio di fase** (tappa 5) | ambiti, tetti, soglia distribuita, riquadro, archetipi nuovi, governo che acquisisce | il passaggio cade fra il decimo e il ventesimo anno per chi gioca bene; nessun ambito porta da solo oltre dieci punti di campagne vinte; chi rinvia il passaggio non vince più di chi non lo rinvia |
| **5 — Le opere e l'assedio** (tappa 6) | fortezza, torre, magazzino, ponte, guado, palizzata, vie; assedio; caratteristica del campo dalla casella | chi difende un territorio con una fortezza presidiata lo tiene almeno due volte su tre contro forze pari; i formati minori con una torre non superano i due terzi (01 §5.14.5.2) |
| **6 — Il mondo, seconda parte** | il secondo regno confinante, il regno lontano e la specializzazione, il mondo che cambia al passaggio di fase, le dottrine dei governi, gli ufficiali che cadono | una partita intera — dalla nascita alla capitale del regno lontano — si conclude fra i 25 e i 45 anni per chi gioca bene; nessuna dottrina di governo è battuta da una sola condotta in più di tre campagne su quattro |
| **7 — Lo scontro a campioni** | lo scontro su due linee, solo, accessibile, ai tester; il suo banco | morti ogni cento scontri nella fascia che il cantiere fissa (MC §10); nessuna composizione vince più di due scontri su tre contro tutte le altre (MC §10.5) |
| **8 — La modalità a campioni nel gioco** | le forze e i ganci dei campioni, il fronte senza mappa, la modalità nel motore delle corse | le fasce di riferimento valgono nella seconda modalità sul suo piano di base |
| **9 — La taratura della battaglia a sciami** | archetipi, munizioni e protezioni, resa e ritirata, vantaggio della sorpresa | nessuna leva porta da sola oltre dieci punti di campagne vinte (bivio «che cosa reclutare»); la resa di serie non perde più di cinque punti di battaglie rispetto al non arrendersi mai; un gruppo di forza doppia vince fra l'80 e il 95 % delle battaglie |
| **10 — La rifinitura** | lingua inglese, verbosità, apprendimento dei segnali, rigiocatura, predisposizione alla partita fra dispositivi | le fasce di riferimento tengono sugli estremi delle forbici (00 §13.2.4); nessuna corsa ferma e nessun invariante violato su un milione di anni |

L'ordine fra 2, 3, 4 e 5 è di dipendenza: il 5 chiede il 2; il 4 chiede il 3 per le macchine; il 6 chiede 2 e 4. Il 7 non dipende da nulla dopo l'1 e si può anticipare.

## 10. Come deve crescere il sistema delle prove

10.1 **I traguardi come cancello** (cantiere 1, costruito): `Bilanciamento/traguardi.json` e il comando `traguardi`, nel collaudo. Ogni cantiere vi aggiunge i propri quando costruisce la grandezza che li misura.

10.2 **Lo specchio in due misure** (cantiere 1, costruito): dai due capi della mappa e a condotta pari (5.6). Le righe dello specchio portano la misura a cui appartengono.

10.3 **I profili usano i comandi nuovi.** A ogni comando che il giocatore riceve, un profilo che lo usa e un bivio che ne misura l'effetto: la chiamata dalla patria e il secondo fronte (cantiere 2), le scorte (3), l'ordine delle acquisizioni (4), le opere (5).

10.3.1 **I dati grezzi della linea di base si versionano**, compressi (`Bilanciamento/linea-di-base/corsa/`, circa 13 MB): chi verifica rifà metriche e rapporto con `scripts/bilanciamento.py rapporto Bilanciamento/linea-di-base/corsa`, senza compilare il Motore.

10.4 **Le varianti di valori.** Il piano può nominare una cartella di valori sovrapposti a quelli del gioco: i tre livelli di difficoltà (cantiere 2), gli estremi delle forbici (cantiere 10).

10.5 **Le partite lunghe.** Oltre i dieci anni, fino alla conclusione che il gioco prevede, quando il mondo la dà (cantieri 4 e 6).

10.6 **La seconda modalità** entra come seconda realizzazione di `ModalitaDelleCorse` (cantiere 8).

10.7 **Il tester con VoiceOver** gioca modi diversi e fronti diversi, non una partita ripetuta: i suoi modi di giocare sono dati (`scripts/tester.py`), e a ogni cantiere ne riceve uno che usa ciò che il cantiere aggiunge.

10.8 **I difetti noti**: ogni difetto corretto resta in `Bilanciamento/difetti-noti.json` con la variante di laboratorio che lo rimette, e il sistema deve continuare a ritrovarlo lì e a non trovarlo nel gioco. Col cantiere 1 vi è entrato il quartier generale preso senza battaglia, che la variante `regole_di_prima` rimette (398 prese su 2 000 campagne, contro zero).

## 11. Lo stato dei cantieri

Si aggiorna alla fine di ogni incarico: che cosa è costruito, con quali misure, che cosa resta.

*Cantiere 1 (incarico 37).* Costruito e misurato; linea di base nuova al commit `10f5f1b` (valori 0.20.0), 9 900 corse, nessuna violazione, nessuna corsa ferma. I numeri vengono da `scripts/bilanciamento.py base` e `traguardi`.

Che cosa c'è: lo stratega di fronte con l'ufficiale e la sua fama (5.3, 5.4); la riserva del governo avversario, la quota del totale, il presidio di ogni fronte, la chiamata all'apertura con cinque giornate di viaggio, la notizia della riserva (5.2); le reclute avversarie che arrivano nell'anno; la seconda edizione delle regole di campagna (7.1, 7.2, 7.3); il mantenimento a una moneta per atomo (6.2); i sei nomi lasciati all'avversario (8.5.1); lo specchio dai due capi col suo cancello (5.6); i traguardi come cancello (10.1); il difetto delle prese senza battaglia fra i difetti noti (10.8).

Che cosa è cambiato rispetto alla linea di base della build 36 (campagne vinte e perse, per cento): metodico da 77,1 e 9,4 a 83,5 e 1,1; manovriero da 75,8 e 8,3 a 87,8 e 0,4; diretto da 45,1 e 53,4 a 74,0 e 19,9; principiante da 95,7 e 2,6 a 64,6 e 26,7; distratto da 75,2 e 15,3 a 80,6 e 7,4; attendista da 19,6 e 39,7 a 0 e 22,5; difensore da 20,0 e 0 a 0 e 3,3. Le prese senza battaglia da 303–553 a zero per ogni profilo. Il rapporto di forze sul fronte da 2,2–3,8 a 0,8–2,75. Il bivio «quanti gruppi» del metodico da 90,0 (non riunisce), 26,8 (uno) e 77,0 (tre) a 70,7, 89,6 e 83,7. Il bivio «notizie» da 77,0 contro 73,4 a 83,7 contro 56,9. Le battaglie cercate dall'avversario dal 33 al 6 % (metodico): l'avversario non esce più a perdere.

Le grandezze dell'ordine di lavoro del primo rapporto che NON sono raggiunte, e perché sono passate a un altro cantiere anziché inseguite qui:

- *Il presidio che esce* (attese senza battaglia sotto il 50 %, inverno dell'attendista sotto il 20). Cambiata strada: il presidio non esce. Uscendo perdeva il quartier generale o la battaglia (3.12); fermo, chi aspetta non combatte — 79,4 % delle attese, 77,5 % di inverni. A deciderla dev'essere il costo dell'attesa, per chi assedia e per chi è assediato: cantiere 3.
- *Il difensore attaccato* almeno un anno su due: combatte un anno su tre. L'ufficiale assalta un quartier generale tenuto soltanto se è irruente e non si vede in inferiorità, e a ragione (3.12). Lo dà il contrattacco avversario su un territorio preso: cantiere 2.
- *La difesa del quartier generale* (occupazioni respinte sopra il 20 %, guardia non peggiore di nessuna guardia). Chi occupa ora è la riserva riunita, non un gruppo sbandato: riprenderlo vuol dire vincerla entrando, e non accade (nessuna respinta); la guardia costa ancora quattro punti di campagne vinte al metodico, perché l'incursione è rara (0,9 occupazioni ogni cento campagne). Cantieri 3 e 2.
- *Il vantaggio a forze pari* (specchio entro due a uno). Rivista la grandezza: lo specchio a condotta pari non decide quasi nulla (3.12), e delle battaglie la parte del giocatore vince dal 36 al 54 %: fra pari la battaglia è equa. Lo scarto vero era il pareggio dato al giocatore (3.5), tolto da 7.1. Al suo posto, lo scarto fra i due capi (raggiunto) e la quota di campagne decise a condotta pari (cantiere 3).
- *Il freno alla crescita* (anni con scioglimenti sopra zero). Rivista: a rendita ferma si smette di reclutare prima di dover sciogliere (6.2). Resta il doppio delle forze per ogni profilo che combatte, che l'aggiratore passa (150): cantiere 2.
- *L'anno che finisce presto* (mediana delle campagne decise sopra 30 giornate): è scesa a 15. Con un fronte per anno la campagna si decide al primo scontro sul quartier generale; la riempie il mondo: cantiere 2.
- *Le fasce di riferimento*: chi gioca bene vince troppo e non perde mai (3.13). Cantiere 2, con la difficoltà.

Provata e scartata: la dottrina in cui chi non presidia si raccoglie al presidio quando sa una formazione entro la soglia di difesa. Su 700 corse (`Incarichi/37-2026-12-28-prodotti/bilanciamento/prova-di-una-variante.py`) porta il metodico sul guado dal 97,7 al 95,7 % di campagne vinte e il principiante dal 63,7 al 66,9: non vale un valore in più.

Che cosa del cantiere 1 NON è costruito, e chi lo costruisce: la chiamata dalla patria per il giocatore, l'ufficiale nella scelta del fronte e nelle notizie, la presentazione prima di ogni battaglia e le mosse dette col loro senso (cantiere 2); le decisioni delle due parti sulla stessa situazione, 7.4 (cantiere 3); il riordino degli sciami da parte dello stratega (cantiere 9); la scelta della difficoltà (cantiere 2). Da qui riprende l'incarico successivo: il cantiere 2.

