# Lo stratega dell'avversario: la proposta misurata

**Stato al 28 dicembre 2026 (incarico 36; RDA-207).** Le dieci domande sono chiuse: tre decise dal titolare, sette da chi costruisce, tutte nel senso consigliato (`Proposte/domande-per-il-titolare-sullo-stratega.md`, in testa). La domanda 1 è costruita; il resto è il primo punto dell'ordine di lavoro di `Bilanciamento/primo-rapporto.md`. Le misure di questo documento vengono dal banco dell'incarico 35, sulle mappe e con l'apertura di allora: i numeri di oggi sono nella linea di base del sistema nuovo.

Documento di lavoro dell'incarico 35 (2026-12-06), compagno di `Proposte/domande-per-il-titolare-sullo-stratega.md`. È una proposta: nulla di ciò che descrive è costruito sul principale, e nessuna regola cambia finché il titolare non decide. Il registro è tecnico; le domande per il titolare, in lingua piana, stanno nell'altro documento.

`P/` sta per `Incarichi/35-2026-12-06-prodotti/`. Ogni numero viene da `StrumentoVerifica` — il banco del regno (`--regno 200 --anni 5`: 200 partite di cinque anni per condotta, cioè mille anni per condotta) e la misura della frequenza (`--frequenza-battaglie 200 --giornate-massime 730`: 200 partite per mappa e per condotta) —, col tattico di serie salvo dove è scritto «tattico pari», ed è letto dalle tabelle che `P/misure/tabelle.py` produce dai dati grezzi: `P/misure/tabelle.txt` per fronte e per mappa, `P/misure/confronto.txt` per variante. I nomi fra parentesi in carattere fisso sono le cartelle dei dati in `P/misure/`.

## 1. I vincoli, e come li legge la proposta

- **Determinismo** (01 §12.1, 05 §4.3): ogni regola proposta è una funzione dello stato e dei dati, senza estrazioni; le parità si rompono per ordine.
- **Conoscenza** (05 §5.1, 01 §5.11.1): l'avversario decide su ciò che osserva e su ciò che gli è accaduto. Dove un'opzione gli dà una conoscenza che oggi non ha, è scritto.
- **Simmetria** (01 §5.9.1.8): stesse risorse e stesse regole del giocatore. Dove un'opzione darebbe all'avversario una regola che il giocatore non ha, è scritto, con la forma simmetrica accanto.
- **Difficoltà separata dal comportamento** (01 §14.4, 05 §5.4): nessuna opzione tocca `avversari.quota_entrata`. Le misure dicono però fin dove il solo comportamento arriva (§7).
- **Due modalità** (01 §1.2): il livello del regno non nomina reparti né mappe e vale identico; quello della campagna è della modalità a sciami (§6).

## 2. Che cosa fa oggi l'avversario

### 2.1 Nel regno

`MotoreRegno.assegnaAiFronti`: ogni unità che il regno avversario recluta va al fronte dove ha meno atomi in armi; i presidi non si spostano mai; non c'è riserva (S31q). `ForzeDelRegno.sulFronteInPrimavera`: le reclute pronte in estate e in autunno non raggiungono il fronte nell'anno (S31m). Il governo (`MotoreRegno.ordiniDelGoverno`) spende, e non decide dove stanno le forze (05 §5.3.1).

Misurato (`oggi`, condotta ingenua, mediane per anno): il giocatore parte con 75, 99, 119, 133, 147 atomi; sul fronte che attacca ne trova 26 ogni anno; il regno avversario ne ha in tutto 76, 76, 66, 88, 95,5 alla primavera seguente. Il rapporto sul fronte va da uno a tre a uno a cinque e mezzo (calcolato a mano da 75 e 147 su 26).

### 2.2 In campagna

`CondottaAvversaria.comando` ha cinque pesi nei dati (`condotta-campagna.json`: aggressività 100, minaccia al rifornimento 300, difesa del quartier generale 600 entro la soglia di 3 caselle, presa del quartier generale 400), non uno. Ne discendono due comportamenti, e nessun altro:

1. **Finché non sa di una formazione armata entro tre caselle dal proprio quartier generale**, il gruppo armato avanza verso quello del giocatore aggirando ciò che vede, e vi entra. È così che l'avversario cerca la battaglia oggi: contro la condotta competente, che vaga, 1154 battaglie su 1338 le ha cercate lui, e ha preso il quartier generale del giocatore 243 volte su mille anni, 61 delle quali senza una battaglia (`oggi`).
2. **Appena ne sa una**, il peso della difesa (600 per casella) supera ogni altro: il gruppo torna sul proprio quartier generale e vi resta, appostato se ha il giocatore accanto. Da lì non esce più, qualunque cosa il giocatore faccia.

### 2.3 Le premesse dell'incarico, verificate

- «Perde il proprio quartier generale 238 volte su mille anni, 62 delle quali senza combattere»: sono i numeri della build 34 (`Incarichi/33-2026-12-04-prodotti/misure/4-con-il-regno-avversario`, contati sui dati grezzi). Sulla build 35 sono 243 e 61 (`oggi`).
- «I suoi gruppi arrivano davanti al quartier generale avversario senza provviste e si fermano»: nel Motore non esiste un'autonomia in giorni di viveri (01 §5.6.5 non è costruito: `valori-provvisori.md`, «Rifornimento»; 03 §4.3.2–4.3.3). L'unica cosa che toglie le provviste è il TAGLIO (01 §5.2.2.2): una formazione avversaria di qualunque categoria nelle sei caselle alle spalle, che comprendono la riga del gruppo. Accanto al quartier generale avversario il gruppo sta sulla riga del presidio, della ricognizione e della formazione non armata avversarie, ed è tagliato a ogni chiusura.
- «Il tester ha giocato due volte due anni interi senza combattere»: dai diari (`Incarichi/34-2026-12-06-prodotti/tester/*/due-anni/diario-piccola.jsonl`) il tester ha dato ordini nelle prime 12 giornate di ogni campagna, marciando ogni gruppo verso nord nella propria colonna, e ha chiuso le altre 78 col comando; Lupo è rimasto in riga 1, casella 3, accanto al quartier generale avversario, e non vi è mai entrato. Il presidio, che lo aveva accanto, non è mai uscito.
- «La condotta ha un solo valore di carattere»: ne ha cinque, tutti del regno e nessuno dell'ufficiale (§2.2). Gli ufficiali esistono soltanto in battaglia: `ufficiali.json` ne dichiara due, il tattico ne usa i cinque parametri (`TatticoBattaglia`), e ogni battaglia nata in campagna usa lo stesso (S24e).

### 2.4 Le quattro condotte, e la quinta di laboratorio

La quarta condotta del giocatore, l'**ingenua** (`Codice/Sources/Verifica/CondottaIngenua.swift`), è nel banco sul principale: ogni gruppo armato marcia verso il quartier generale avversario per la casella che più lo avvicina, senza aggirare; non entra dove vede una formazione armata che non sia sul quartier generale; chi è senza provviste o deve una sosta ordina la sosta con raccolta; arrivata accanto al quartier generale vi entra. Un giorno su quattro, a sorte col seme, un gruppo che avanzerebbe resta (senza, le partite di un fronte sarebbero una sola).

**L'ingenua non riproduce la partita senza battaglie.** Chi marcia dritto ed entra nel quartier generale avversario combatte e vince: 1605 battaglie su mille anni (1,60 l'anno), 1439 cercate da lei; 915 campagne vinte, nessuna perduta, 85 interrotte dall'inverno; 192 anni senza una battaglia (`oggi`; col tattico pari 1417, 981, 0, 19).

La partita del tester la riproduce una variante che esiste soltanto nella copia di laboratorio, **in attesa**: la stessa condotta, che però non entra nel quartier generale avversario quando lo vede difeso. Sul gioco di oggi (`oggi-con-la-condotta-in-attesa`): 526 battaglie su mille anni, 937 campagne interrotte dall'inverno, 735 anni senza una battaglia, 79 834 chiusure di giornata passate fronte a fronte. Nella misura della frequenza, sulle mappe media e grande, nessuna battaglia in 200 partite di 730 giornate.

| condotta (`oggi`, tattico di serie) | battaglie su mille anni | cercate dal giocatore, dall'avversario, da entrambi | campagne vinte, perse, interrotte | prese del giocatore, dell'avversario | senza un colpo | anni senza battaglie |
|---|---|---|---|---|---|---|
| competente | 1338 | 52, 1154, 132 | 215, 243, 542 | 54, 243 | 13 | 412 |
| prudente | 2021 | 1908, 62, 51 | 385, 1, 614 | 84, 1 | 0 | 284 |
| mirata | 1339 | 1219, 55, 65 | 854, 0, 146 | 279, 0 | 0 | 283 |
| ingenua | 1605 | 1439, 90, 76 | 915, 0, 85 | 366, 0 | 0 | 192 |
| in attesa (laboratorio) | 526 | 154, 165, 207 | 61, 2, 937 | 48, 2 | 0 | 735 |

Nessuna battaglia che non finisce (campagne ferme: 0) e nessuna violazione degli invarianti, in questa e in tutte le varianti.

### 2.5 Un difetto trovato misurando: il quartier generale senza presidio

`PonteRegnoCampagna.scenario` mette le formazioni avversarie nelle caselle dello scenario nell'ordine in cui il regno le conserva. Quando la formazione armata originaria di un fronte è caduta, la prima della lista è la ricognizione, e sul quartier generale comincia lei; la formazione armata reclutata dopo comincia due caselle più in là. Sul gioco di oggi il quartier generale avversario si apre senza una formazione armata in 324 campagne su mille contro l'ingenua e in 372 contro la mirata, e tutte le prese senza battaglia del giocatore — 186 e 151 — cadono in quelle campagne (`oggi-con-la-condotta-in-attesa`, campo `armata_sul_quartier_generale`). Con la formazione armata più numerosa sul quartier generale (`campagna-presidio-sul-quartier-generale`) le aperture senza presidio sono zero, le prese senza battaglia dell'ingenua scendono a 1, le sue battaglie salgono da 1605 a 2472 e i suoi anni senza battaglie da 192 a 9; vince 938 campagne e ne perde 5.

## 3. Il regno

### 3.1 Chi decide: un compito del governo

05 §5.3 dà tre organi — governo, stratega, tattico — e nessuno distribuisce le forze. **Raccomandazione: un compito del governo, non un quarto organo.** Il governo decide già d'inverno, sullo stato del regno, con comandi ordinari iscritti nel giornale (`OrdineDelGoverno`); dove stanno le forze si decide nello stesso momento, sugli stessi dati, e il comando esiste già per il giocatore: `ComandoRegno.destina(unita:alFronte:)`, con cui una formazione parte o resta in patria. Una formazione avversaria «tenuta in patria» è la riserva, senza un concetto nuovo. A 05 §5.3 basta una frase in più; lo «stratega» resta l'organo della campagna, che è ciò che il nome dice nel documento. L'alternativa, un organo proprio, serve soltanto se un giorno la distribuzione dovrà avere parametri di carattere distinti da quelli della spesa.

Nella modalità a campioni lo stesso compito distribuisce combattenti ed eroi fra i fronti (MC §2.3): `ForzeDelRegno` è già il solo punto che dipende dalla modalità, e il governo lavora sulle unità e sulla loro misura, non sui reparti.

### 3.2 Dove si concentra, e la riserva

Quattro regole provate, oltre a quella di oggi. Il banco di oggi fa ruotare i fronti al giocatore (S31r), e contro chi ruota «seguire la minaccia» non può mostrare nulla: per questo la copia di laboratorio ha altre due scelte del fronte, **stesso** (ogni anno lo stesso fronte, come il tester) e **debole** (il fronte dove le ultime notizie danno l'avversario più debole).

| regola | variante | competente: vinte, perse | ingenua: vinte, perse, interrotte | in attesa: vinte, perse, interrotte | battaglie dell'ingenua |
|---|---|---|---|---|---|
| oggi, fronti a rotazione | `oggi-con-la-condotta-in-attesa` | 215, 243 | 915, 0, 85 | 61, 2, 937 | 1605 |
| oggi, stesso fronte | `banco-fronte-stesso` | 206, 393 | 891, 25, 84 | 35, 1, 964 | 1568 |
| oggi, fronte più debole | `banco-fronte-debole` | 207, 280 | 951, 25, 24 | 76, 0, 924 | 1815 |
| segue la minaccia, stesso fronte | `regno-segue-la-minaccia-fronte-stesso` | 131, 600 | 886, 26, 88 | 60, 11, 929 | 2411 |
| segue la minaccia, fronte più debole | `regno-segue-la-minaccia-fronte-debole` | 344, 206 | 971, 23, 6 | 77, 0, 923 | 1227 |
| riserva, sul fronte in 5 giornate | `regno-riserva-in-5-giornate` | 146, 471 | 778, 19, 203 | 22, 85, 893 | 2205 |
| riserva di metà, in 5 giornate | `regno-riserva-meta-in-5-giornate` | 118, 467 | 851, 15, 134 | 29, 56, 915 | 2045 |
| riserva, fronte più debole | `regno-riserva-in-5-giornate-fronte-debole` | 171, 581 | 780, 24, 196 | 40, 9, 951 | 661 |
| tutti accorrono, in 5 giornate | `regno-accorre-in-5-giornate` | 139, 704 | 660, 6, 239 | 610, 16, 374 | 1245 |

- **Segue la minaccia** (`distribuzione=minaccia`): ciò che si recluta va al fronte attaccato per ultimo. Usa soltanto ciò che il regno sa. Punisce chi insiste sullo stesso fronte quando gioca male (competente: da 393 a 600 campagne perse) e non chi gioca bene (ingenua: 886 vinte contro 891), e chi legge le notizie la aggira: con «debole» l'ingenua vince 971 campagne. Con lo spostamento d'inverno delle formazioni oltre la prima (`…-e-sposta-…`) e il giocatore che sceglie il fronte debole, il giocatore in attesa non combatte una battaglia in mille anni.
- **Riserva** (`distribuzione=riserva`): ogni fronte tiene la sua prima formazione armata, il resto sta in riserva e raggiunge il fronte su cui il giocatore apre la campagna. È la sola regola che non si aggira scegliendo il fronte (780 con «debole» contro 778 a rotazione).
- **Riserva di metà** (`riserva_meta=1`): i presidi restano com'erano e ciò che si recluta va metà in riserva e metà al fronte più debole. Rende quasi quanto la riserva intera contro chi gioca male (467 campagne perse contro 471) e meno contro l'ingenua (851 vinte contro 778); lascia ai fronti presidi diversi, sicché le notizie d'inverno restano indizi (01 §5.9.1.8).
- **Tutti accorrono** (`accorre=D`): i presidi restano uguali, e quando la campagna si apre le formazioni armate degli altri fronti raggiungono quello attaccato. Con una sola campagna l'anno gli altri fronti non rischiano nulla, ed è la concentrazione più forte: nel primo anno l'ingenua vince 147 campagne su 200 e ne perde 6 (oggi 200 e 0), la mirata 70 e 11 (oggi 199 e 0). Ma chi perde perde tutto: dal secondo anno il regno avversario non ha più forze, 95 anni su mille la campagna non si può aprire perché sul fronte non c'è nulla in armi, e il giocatore prende 605 quartieri generali, 425 dei quali senza una battaglia (`tabelle.txt`, «il quartier generale avversario all'apertura»). È una regola che vuole un giudizio — accorrere soltanto quando conviene — che la variante provata non ha.

**Raccomandazione: la riserva, di metà.** È la regola che regge alla scelta del fronte, non svuota il regno se la campagna va male, e conserva alle notizie il loro senso. Chiede due cose nuove: la notizia d'inverno sulla riserva, accanto a quelle dei fronti, e gli arrivi avversari a campagna aperta (§3.3).

### 3.3 Quando la riserva arriva

| arrivo | variante | competente: vinte, perse | ingenua: vinte, perse, interrotte | in attesa: prese dell'avversario |
|---|---|---|---|---|
| già sul fronte dalla prima giornata | `regno-riserva-subito` | 121, 532 | 813, 12, 175 | 16 |
| all'apertura della sesta giornata | `regno-riserva-in-5-giornate` | 146, 471 | 778, 19, 203 | 85 |
| all'apertura dell'undicesima | `regno-riserva-in-10-giornate` | 167, 435 | 853, 12, 135 | 170 |
| con l'estate, giornata 31 | `regno-riserva-con-l-estate` | 226, 282 | 946, 0, 54 | 200 |

Le campagne dell'ingenua che si concludono prima dell'inverno durano, nel caso mediano, 11,5 giornate sul guado, 17 sull'istmo e 28 sulla pianura lunga (`oggi`, banco del regno, tabella «la durata delle campagne»), e nella misura della frequenza la sua prima battaglia nasce, nel caso mediano, alla giornata 3, 8 e 23 sulle tre mappe (`oggi`, ultima colonna). Una riserva che arriva con la stagione, cioè con la regola che oggi vale per le reclute del giocatore (01 §5.2.1), arriva a cose fatte: contro l'ingenua non cambia nulla (946 campagne vinte contro 915). Contro chi aspetta, invece, arriva e gli prende il quartier generale 200 volte su mille.

La regola simmetrica non è quindi «con la stagione». Tre forme:

- **A. Un viaggio di N giornate dalla chiamata, per le due parti** (raccomandata, N = 5): il regno avversario chiama la riserva quando la campagna si apre sul suo fronte; il giocatore riceve lo stesso comando per le formazioni che ha tenuto in patria. La simmetria è piena, e la scelta di chi tenere in patria, che oggi non ha contropartita, ne acquista una. Costo: un comando nuovo della patria a campagna aperta, con annuncio, registro e giornale.
- **B. Con la stagione, come oggi**: nessuna regola nuova per il giocatore, e la riserva non conta contro chi attacca presto.
- **C. Subito**: la riserva è sul fronte dalla prima giornata. Equivale a far scegliere l'avversario dopo il giocatore senza alcun costo; il giocatore non ha nulla di simile.

**Le reclute d'estate e d'autunno** (`regno-leve-tardive`): con la regola del giocatore — al quartier generale del fronte aperto, alla prima giornata della stagione — cambiano poco finché le campagne sono brevi: ingenua identica (915, 0, 85), competente 203 vinte e 266 perse (oggi 215 e 243). **Raccomandazione: costruirle comunque**, perché chiudono S31m, la sola regola dell'inverno che non è la stessa per le due parti, e usano lo stesso meccanismo della riserva.

### 3.4 Che cosa il regno avversario deve sapere

Per la riserva e per chi accorre: che una campagna si è aperta su un suo fronte. Lo stato lo porta già (`regnoAvversario.regno.campagna`); la forma più stretta, coerente con 05 §5.1, fa partire la chiamata quando una sua formazione OSSERVA la prima formazione armata del giocatore. Sulle tre mappe il giocatore entra nel raggio di osservazione nei primi giorni: la differenza è piccola e non è stata misurata. Per «segue la minaccia»: dove è stato attaccato, che sa. Nessuna regola provata usa la consistenza delle forze del giocatore.

## 4. La campagna

### 4.1 Dove comincia il presidio

**Raccomandazione: la formazione armata più numerosa comincia sul proprio quartier generale** (§2.5). È un'opzione di schieramento, non di carattere, e corregge un difetto: da sola porta le battaglie dell'ingenua da 1,60 a 2,47 l'anno.

### 4.2 Quando un gruppo esce a cercare la battaglia

La sortita provata (`sortita=R`): un gruppo armato esce contro la formazione armata nota più vicina al proprio quartier generale, se è entro R caselle da quello; oltre non insegue, e torna per la regola di oggi. Le condizioni provate:

| regola | variante | in attesa: battaglie, cercate dall'avversario | in attesa: vinte, perse, interrotte | ingenua: battaglie | ingenua: vinte, perse | competente: vinte, perse |
|---|---|---|---|---|---|---|
| mai (oggi) | `oggi-con-la-condotta-in-attesa` | 526, 165 | 61, 2, 937 | 1605 | 915, 0 | 215, 243 |
| sempre, accanto al quartier generale | `campagna-sortita-1` | 1445, 1102 | 947, 0, 53 | 1765 | 898, 0 | 370, 253 |
| sempre, entro 3 caselle | `campagna-sortita-3` | 1870, 1109 | 969, 1, 30 | 1933 | 948, 0 | 548, 238 |
| entro 3, se un altro tiene il quartier generale | `campagna-sortita-3-con-guardia` | 1502, 834 | 411, 5, 584 | 2071 | 926, 0 | 368, 208 |
| entro 3, contro chi non lo supera | `campagna-sortita-3-contro-chi-non-lo-supera` | 1933, 1055 | 751, 7, 242 | 1835 | 951, 2 | 356, 345 |
| entro 3, se ha una volta e mezza la forza | `campagna-sortita-3-se-ha-una-volta-e-mezza-la-forza` | 1656, 890 | 414, 0, 586 | 1724 | 928, 3 | 304, 355 |
| accanto, contro chi non lo supera | `campagna-sortita-1-contro-chi-non-lo-supera` | 1712, 1225 | 621, 3, 376 | 1721 | 916, 0 | 277, 276 |
| entro 3, se non vede più formazioni armate di quante ne ha | `campagna-sortita-3-se-non-vede-piu-formazioni-di-quante-ne-ha` | 1084, 501 | 269, 3, 728 | 1683 | 905, 0 | 438, 285 |

Tre cose si leggono.

1. **La sortita fa nascere le battaglie**: contro chi aspetta, da 526 a 1445–1933 su mille anni, due terzi cercate dall'avversario.
2. **Uscire sempre regala la campagna**: il presidio esce in uno contro tre, perde, e il giocatore che non ha fatto nulla vince 947–969 campagne su mille invece di 61. Con le forze di oggi restare appostato sul quartier generale è, per il presidio, la mossa giusta: la partita senza battaglie non è un errore della condotta, è la conseguenza della distribuzione del regno.
3. **Uscire soltanto quando non ci si vede in inferiorità** fa combattere senza buttarsi via. Due forme provate. La prima guarda la consistenza della formazione che ha davanti («contro chi non lo supera»): punisce chi sparpaglia gruppi piccoli, ma presuppone che l'avversario conosca gli atomi delle formazioni che osserva, e oggi non li conosce — 02 §6.4.1 e 01 §9.3.7 vietano che il volume dell'avversario compaia in alcuna forma, per il giocatore, e darlo al solo avversario sarebbe un'asimmetria. La seconda conta: esce chi non vede più formazioni armate di quanti gruppi armati ha. Usa soltanto ciò che l'avversario sa già, e contro chi aspetta regala meno (269 campagne vinte dal giocatore contro 751), facendo combattere meno (1084 battaglie contro 1933).

**Raccomandazione.** La sortita come tratto dell'ufficiale (§5), nella forma che conta le formazioni: nessun documento consolidato cambia, e nell'insieme dei due livelli (§7) rende quanto l'altra. La forma che guarda la consistenza, con una stima a grandi linee — piccola, media, grande — data alle DUE parti, resta l'alternativa: cambierebbe 02 §6.4.1 e 01 §9.3.7, e per questo è una domanda a sé per il titolare.

### 4.3 Quando torna a difendere

Non serve una regola nuova. Oltre il raggio di sortita valgono i pesi di oggi: la difesa riporta il gruppo sul quartier generale appena sa di una formazione armata entro la soglia, e `comandoPerLaPresa` lo riporta a riprenderlo se è occupato (01 §5.18.3.5). Il raggio di sortita e la soglia di difesa sono due numeri dei dati; la proposta è che il primo non superi il secondo.

## 5. Gli ufficiali

Che cosa prevedono i documenti: ogni ufficiale è un insieme di cinque parametri (01 §14.3, 05 §5.2, 03 §6.5), una sola intelligenza; due battaglie contro ufficiali dello stesso regno possono essere diversamente dure (01 §14.2); la propensione all'attacco governa anche il rifiuto della battaglia in campagna (01 §6.1.3, 03 §6.5.2); l'ufficiale è presentato prima della battaglia con nome e reputazione, e le sue mosse si annunciano in modo che il carattere si senta (01 §14.5).

**Che cosa serve adesso** (raccomandazione):

1. **Un ufficiale per fronte**, cioè per presidio, con i cinque parametri che i dati hanno già. Nome dalla lista dei dati, come i gruppi.
2. **Due parametri agiscono in campagna.** La propensione all'attacco decide la sortita: sotto una soglia l'ufficiale non esce mai (il comportamento di oggi); sopra, esce accanto al quartier generale; più su, fino al raggio pieno, e accetta un rapporto di forze peggiore. La propensione all'imboscata decide se chi resta si apposta o presidia allo scoperto. Le misure del §4.2 sono i tre gradini: `oggi…`, `campagna-sortita-1-…`, `campagna-sortita-3-…`.
3. **Lo stesso ufficiale comanda le battaglie di quel fronte**: tolleranza alle perdite, accerchiamento e ritirata agiscono già nel tattico, oggi con un ufficiale solo per ogni battaglia (S24e). Legarlo al fronte chiude quello scostamento.
4. **La presentazione**, prima cosa che il giocatore sente di lui (§5.1).

**Che cosa può aspettare**: più ufficiali su un fronte, uno per gruppo; ufficiali che cadono, sono sostituiti, fanno carriera; la reputazione che cambia con ciò che il giocatore ha visto fare; il carattere del governo; la specializzazione del regno lontano (01 §14.6.1).

### 5.1 Come il giocatore lo sente

La regola è 01 §14.5 con 00 §1.2: ciò che chi guarda intuisce dal comportamento sulla mappa, chi ascolta lo riceve dagli stessi indizi.

- **All'apertura della campagna**, nell'annuncio e nell'informazione di stato: il nome e la reputazione, per esempio «Sul fronte del guado comanda Arrio, che ha fama di prudente». La reputazione è un termine chiuso per gradino della propensione all'attacco (tre termini: per esempio «prudente», «risoluto», «irruento»), e dice soltanto ciò che il regno sa di lui: come le notizie d'inverno, può cominciare vaga e precisarsi dopo il primo incontro.
- **Prima di ogni battaglia**, nella schermata di schieramento: lo stesso nome e la stessa reputazione (01 §14.5).
- **Le mosse che il giocatore osserva** si annunciano dicendo ciò che significano, e non soltanto dove: «Il presidio avversario lascia il quartier generale e marcia verso Lupo», «Una formazione avversaria torna al proprio quartier generale». Oggi l'annuncio è «Formazione avversaria avvistata in riga 2, casella 2», che a chi ascolta non dice né da dove viene né verso chi va; chi guarda lo vede.
- **Ciò che non si osserva non si annuncia**: l'agguato resta occulto (01 §5.11.1).
- **Il registro** tiene presentazione e mosse osservate, come gli altri fatti non decisi dal giocatore (01 §5.17.1).

Nulla di questo è costruito né misurato: è disegno. I tempi di pronuncia vanno misurati con lo strumento degli annunci quando i testi esisteranno.

## 6. Le due modalità

- **Il regno** vale identico: la distribuzione, la riserva, il viaggio e le reclute tardive parlano di unità, misure e fronti. Nella modalità a campioni sono combattenti ed eroi (MC §2.3), e le notizie, lì quasi certe (MC §3.1), rendono la riserva avversaria nota al giocatore.
- **La campagna** è della modalità a sciami. Nella modalità a campioni il fronte non ha mappa, non ci sono marce, aggiramenti né rifornimento (MC §2.2): sortita, raggio, ritorno a difendere e schieramento sul quartier generale non hanno oggetto. Resta l'ufficiale del fronte, col nome e la reputazione, e resta la sua propensione all'attacco come volontà di dare battaglia (01 §6.1.1); che cosa contenga la giornata di un fronte in quella modalità è il punto aperto MC §11.7, che non va colmato qui.

## 7. I due livelli insieme, e fin dove arriva il comportamento

| insieme | variante | battaglie su mille anni: competente, prudente, mirata, ingenua, in attesa | ingenua: cercate dal giocatore, dall'avversario, da entrambi | ingenua: vinte, perse, interrotte | in attesa: vinte, perse, interrotte | anni senza battaglie: ingenua, in attesa |
|---|---|---|---|---|---|---|
| oggi | `oggi-con-la-condotta-in-attesa` | 1338, 2021, 1339, 1605, 526 | 1439, 90, 76 | 915, 0, 85 | 61, 2, 937 | 192, 735 |
| **come raccomandato**: riserva di metà in 5 giornate, reclute tardive, presidio sul quartier generale, sortita entro 3 di chi non vede più formazioni di quante ne ha | `insieme-consigliato` | 2588, 3002, 2967, 2936, 1923 | 1329, 1136, 471 | 843, 2, 155 | 253, 11, 736 | 0, 213 |
| lo stesso, il giocatore sul fronte più debole | `insieme-consigliato-fronte-debole` | 2469, 2220, 2395, 2409, 2200 | 1103, 976, 330 | 912, 2, 86 | 278, 3, 719 | 3, 164 |
| lo stesso, il giocatore sempre sullo stesso fronte | `insieme-consigliato-fronte-stesso` | 2440, 2219, 2629, 2641, 1924 | 1292, 1024, 325 | 878, 1, 121 | 277, 20, 703 | 0, 203 |
| riserva intera, e sortita che conta le formazioni | `insieme-riserva-senza-conoscere-la-forza` | 2694, 2904, 2945, 2935, 2567 | 1297, 1114, 524 | 796, 12, 192 | 320, 13, 667 | 1, 183 |
| riserva intera, e sortita contro chi non lo supera | `insieme-riserva` | 2640, 2964, 2849, 2835, 2703 | 913, 1377, 545 | 819, 18, 163 | 525, 18, 457 | 47, 58 |
| tutti accorrono in 5 giornate, e sortita contro chi non lo supera | `insieme-accorre` | 2946, 3463, 3425, 3373, 3169 | 1318, 1518, 537 | 751, 19, 115 | 371, 89, 497 | 115, 67 |

Con l'insieme raccomandato le battaglie passano da 1,3–2,0 a 2,6–3,0 l'anno per le quattro condotte del principale, e da 0,5 a 1,9 per chi aspetta; contro l'ingenua l'avversario ne cerca 1136 su 2936, e altre 471 nascono da due marce che si incontrano. Gli anni senza una battaglia scendono da 192 a zero per chi marcia dritto e da 735 a 213 per chi aspetta. La competente perde 519 campagne invece di 243 e ne vince 255 invece di 215 (`confronto.txt`).

**Ciò che il comportamento non dà.** Chi marcia dritto con tutte le forze vince ancora 843 campagne su mille e ne perde 2. Il regno avversario comincia con 76 atomi contro 75, ma perde ogni anno ciò che manda sul fronte e non riceve i premi delle vittorie, che vanno al giocatore (01 §5.5.1.6): al quinto anno il giocatore parte con 147 atomi. Questo è il campo della difficoltà — la quota dell'entrata — e dell'esito territoriale delle campagne, non dello stratega: la proposta lo dichiara e non lo tocca.

## 8. Le scorte della tappa 4

Si può stimare senza costruirle. Le scorte allungano l'autonomia (01 §5.6.5.2) e per decisione del titolare non attenuano il taglio (ivi). Oggi nessun gruppo si ferma per l'autonomia, perché l'autonomia non è costruita (§2.3): le scorte, da sole, non cambierebbero nulla del quadro di oggi. Quando l'autonomia sarà costruita aggiungerà soste che oggi non ci sono, e le scorte ne toglieranno una parte.

Il limite superiore di qualunque aiuto al rifornimento è misurato togliendo del tutto il taglio al giocatore (`stima-scorte-senza-taglio`): l'ingenua vince 923 campagne invece di 915, con le stesse 1605 battaglie; chi aspetta ne vince 66 invece di 61 e combatte 505 battaglie invece di 526. Il rifornimento non è ciò che tiene ferma la partita senza battaglie.

## 9. Che cosa toccherebbe la costruzione

Per ordine di dipendenza; ogni voce è una stima, non un impegno.

1. **Il presidio sul quartier generale** (`PonteRegnoCampagna.scenario`): cambia soltanto le campagne che si aprono dopo. Versione dei valori: da valutare con la regola 5; i giornali no.
2. **Gli arrivi avversari a campagna aperta** (`ScenarioCampagna.arrivi`, `ArrivoInAttesa`, `MotoreCampagna.consegnaGliArrivi`, `PonteRegnoCampagna.esito`): servono alla riserva e alle reclute tardive. Toccano la conoscenza (un gruppo avversario che compare al suo quartier generale si annuncia soltanto se osservato) e il giornale di campagna: schema 10, o campi facoltativi come nell'incarico 34.
3. **La distribuzione e la riserva** (`MotoreRegno.assegnaAiFronti`, `RegnoAvversario`, un ordine del governo in più nel giornale del regno): schema del regno 4, o campi facoltativi. Le notizie d'inverno guadagnano la riga della riserva (01 §5.9.1.7.1, 02 §6.5, `TraduttoreNotizie`).
4. **La chiamata dalla patria per il giocatore**, se si sceglie la forma simmetrica del §3.3: `ComandoRegno`, la patria a campagna aperta, annunci, registro.
5. **Gli ufficiali di fronte**: dati (`ufficiali.json` con nomi e reputazioni, l'assegnazione ai fronti), `ValoriCondotta` che diventa dell'ufficiale, `CondottaAvversaria` con la sortita, il ponte verso la battaglia che porta l'ufficiale del fronte (chiude S24e), testi e annunci della presentazione e delle mosse osservate.
6. **La conoscenza della consistenza a grandi linee**, se decisa: `VistaAvversario`, `VistaCampagna`, 02 §6.4.1, 01 §9.3.7, i termini chiusi.

Ogni voce cambia come prosegue una partita in corso: la versione dei valori sale (regola 5), e ogni regola nuova vuole il suo invariante al banco, visto fallire.

## 10. Che cosa queste misure non dicono

- **Le varianti stanno in una copia di laboratorio** (`P/laboratorio/`), senza testi, annunci, giornali né prove: dicono come cambiano le partite al banco, non come si sentono. Nessuna è stata giocata dall'interfaccia.
- **Il giocatore del banco è una condotta**, non una persona. L'ingenua non riordina, non divide, non usa la ricognizione; la «in attesa» è costruita per riprodurre una partita, non per giocare bene.
- **Le battaglie le combatte il tattico del banco** per le due parti, col modello di scontro provvisorio; col tattico pari i numeri si spostano a favore del giocatore, e sono nelle tabelle.
- **Il banco gioca cinque anni**: oltre, il divario di forze del §7 cresce, e non è misurato.
- **La scelta del fronte «debole»** è una lettura sola delle notizie (il centro dell'intervallo); S31r resta aperto sul principale.
- **Gli ufficiali** non sono costruiti in nessuna forma: i tre gradini del §5 sono tre varianti diverse, non tre ufficiali nello stesso regno.
- **Il ritardo della chiamata** è provato a 5, 10 e 30 giornate dall'apertura della campagna, non dal primo avvistamento.
