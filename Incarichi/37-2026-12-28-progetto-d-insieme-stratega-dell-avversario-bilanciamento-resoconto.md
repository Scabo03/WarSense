# Incarico 37 — resoconto

28 dicembre 2026. Macchina: macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4, 15 processori (`sw_vers`, `xcodebuild -version`, `swift --version`, `sysctl hw.ncpu`). Sessione cominciata alle 17:53.

**Il progetto d'insieme è `Fondamenta/progetto-d-insieme.md`** (versione 1.1): il gioco finito, ciò che non regge con la misura che lo mostra, l'architettura, dieci cantieri coi traguardi; la sezione 11 porta lo stato del cantiere 1 e da dove riprende l'incarico successivo. `CLAUDE.md` lo indica fra i documenti, e `scripts/controlla-deleghe.py` lo controlla.

## Stato di partenza

Verificato prima di ogni modifica: albero pulito, `principale` = `origin/principale` = `bb2412f` (`git status`, `git rev-parse`); valori 0.19.0 con le versioni dalla 0.8.0 alla 0.18.0 fra le compatibili (`Valori/manifest.json`: l'incarico ne nominava tre, la lista ne aveva undici), testi 0.1.1, schemi 2, 9 e 3 (`Giornale.swift`), ultimo numero RDA-207, ultimo scostamento S33m, linea di base al commit `4ce4cd8`. Nessuna differenza che fermasse il lavoro.

## I commit

Ramo `incarico-37`, e `incarico-37-difetti-udibili` per i difetti udibili (un sotto-agente, in un albero di lavoro a parte, fuso in `b729520`).

- `ee37332` — `Incarichi/37-…-incarico.md`, `Incarichi/README.md`.
- `7ff77ad` — `Fondamenta/progetto-d-insieme.md` (prima stesura), `CLAUDE.md`, `scripts/controlla-deleghe.py`, `StrumentoVerifica/main.swift` (`--traccia-specchio`).
- `6014e85` — il cantiere 1 nel pacchetto: `Motore/StrategaDiFronte.swift` (nuovo), `CondottaAvversaria.swift`, `MotoreCampagna.swift`, `ScenarioCampagna.swift`, `StatoCampagna.swift`, `ImprontaCampagna.swift`, `PonteRegnoCampagna.swift`, `PonteCampagnaBattaglia.swift`, `MotoreRegno.swift`, `StatoRegno.swift`, `ForzeDelRegno.swift`, `Dati/ValoriCampagna.swift`, `ValoriRegno.swift`, `CaricatoreCampagna.swift`, `Sessione/SessioneRegno.swift`, `Giornale.swift`, `Segnali/SignificatiRegno.swift`, `Valori/stratega-campagna.json` (nuovo), `ufficiali.json`, `regno.json`, `marcia-campagna.json`, `Verifica/Bilanciamento/*`, `BancoRegno.swift`, `scripts/bilanciamento.py`, e le prove del pacchetto.
- `2bc9ff6`, `4675572` — i difetti udibili (elenco dei file in `Incarichi/37-2026-12-28-prodotti/difetti-udibili/NOTA.md`).
- `b94b98d` — `Bilanciamento/traguardi.json`, `difetti-noti.json`, `scripts/bilanciamento.py` (`traguardi`), `scripts/collaudo-completo.sh`; i nomi lasciati all'avversario (`ValoriRegno.swift`, `ForzeDelRegno.swift`, `PonteRegnoCampagna.swift`, `regno.json`); la memoria presa prima delle marce (`MotoreCampagna.swift`, `CampagnaASciami.swift`); `Tests/MotoreTest/StrategaDiFronteTest.swift` (nuovo).
- `b729520` — la fusione dei difetti udibili.
- `de959e3` — l'ufficiale nell'informazione di stato: `InterrogazioniCampagna.swift`, `MotoreCampagna.swift`, `StrategaDiFronte.swift` (`UfficialeDelFronte`), `Annunci.strings`, `Vocabolario.strings`, `Applicazione/Sorgenti/CostruttoreAnnunciCampagna.swift`.
- `10f5f1b` — `.gitignore`, `scripts/bilanciamento.py` (dati grezzi compressi versionati, specchio compreso).
- `61a07fd` — `Bilanciamento/linea-di-base/` (metriche, rapporto, traguardi, `corsa/corse.jsonl.gz`, `corsa/specchio.jsonl.gz`).
- `5f254b8` — le prove ospitate e d'interfaccia adeguate (`Applicazione/ProveOspitate/`, `ProveInterfaccia/FumoRegnoTest.swift`), `Fondamenta/progetto-d-insieme.md` 1.1, `registro-decisioni-architetturali.md` (RDA-210…213), `registro-scostamenti.md` (S35), `Bilanciamento/LEGGIMI.md`, `scripts/tester.py` (`modo=`).
- `9964e0f` — `Incarichi/37-2026-12-28-prodotti/tester/`, `scripts/tester.py` (`ordini_fino_a`), `nota-per-il-titolare-l-avversario-che-fa-la-guerra.md`, `note-di-rilascio.txt`, `valori-provvisori.md`, `registro-scostamenti.md` (S35i, S35j), `Incarichi/README.md`, la bozza di questo resoconto.
- `854c4f8` — `Incarichi/37-2026-12-28-prodotti/collaudo/sessioni-complete.txt`. È il commit da cui è caricata la build 37.
- `997673f` e il commit che lo segue, l'ultimo di `principale` — questo resoconto, `Incarichi/37-2026-12-28-prodotti/collaudo/` (caricamento, App Store Connect), `Incarichi/37-2026-12-28-prodotti/README.md`, `build-caricate.md`, `memoria-infrastruttura.md`.

## Che cosa è successo: il cantiere 1, passo per passo

Ogni passo è una corsa di `python3 scripts/bilanciamento.py confronta` (9 900 corse, 99 000 anni, da 121 a 140 secondi su 15 processori) contro la linea di base della build 36, oppure di `Incarichi/37-2026-12-28-prodotti/bilanciamento/prova-di-una-variante.py` (700 corse in 8 secondi, per provare un valore). I numeri sono campagne vinte e perse per cento, dal rapporto di quella corsa.

**Prima di costruire: due tracce e una scomposizione.** `--traccia-specchio fronte_guado --seme 4`: il presidio di 32 atomi lascia il quartier generale alla seconda giornata e un gruppo di 12 vi entra. La traccia del difensore, seme 2: dalla dodicesima giornata l'avversario oscilla fra due caselle. Lo specchio sul guado coi vantaggi nascosti accesi e spenti: 65 campagne su 300 andavano al giocatore per un pareggio dopo una battaglia perduta, e 69 all'altra parte a voce spenta — la voce non spegneva il pareggio, lo rovesciava. Di qui le voci 3.1–3.7 del progetto.

**Prima corsa (stratega con la sortita del presidio, quota della riserva sulle reclute).** Dopo aver corretto tre sonde che rifacevano le regole di prima (97 800 anni con violazioni alla primissima corsa: `ritorno_avversario_non_conservato`, `notizia_falsa`, `rientrati_non_accolti`) e un conto dei nomi (gli arrivi avversari non erano nel tetto): metodico 79,9 e 8,9, ma ancora 202 prese senza battaglia. Sul guado, 178: il presidio usciva contro chi gli stava accanto e perdeva la battaglia o la casa.

**Seconda corsa (il presidio non esce; dottrina per fama).** Prese senza battaglia: 0, salvo 13 del diretto e 2 del principiante. Metodico 79,7 e 11,9; diretto 52,2 e 45,3; attese senza battaglia 82,1 %. Bivio «quanti gruppi» del metodico: 78,2 senza riunire, 52,1 in uno: lo sciame vinceva ancora.

**Terza corsa (passo delle colonne a 600, forze avversarie organizzate in sciami grandi, riserva iniziale di 36, mantenimento a 1).** Prese senza battaglia 0 per tutti; metodico 83,8 e 0,9; principiante da 95,7 e 2,6 a 61,8 e 29,1; «quanti gruppi» 70,9, 86,2, 91,7 e 83,7. In mezzo, varianti scartate sulle 700 corse: «tutti gli ufficiali riuniscono» (il giocatore vinceva sempre: allora la riserva non era ancora chiamata bene); gli ufficiali con lo schieramento ai fianchi (chi difendeva perdeva: i tre hanno ora in battaglia gli stessi parametri, S35d); la quota della riserva sulle reclute (con una leva per inverno ogni leva andava alla riserva: 24 % di anni senza campagna, perché i fronti restavano senza armati — di qui la regola «ogni fronte ha un presidio» e la quota sul totale).

**Una battaglia ferma.** Con la prima stesura degli ufficiali il prudente aveva propensione all'attacco 0,3: sotto 0,5 il tattico non ingaggia mai, e una battaglia a specchio fra due prudenti arrivava a 401 turni senza una perdita. Le soglie della fama sono a 0,65 e 0,8 e nessun ufficiale sta sotto 0,55.

**Quarta corsa: una corsa su 9 900 fermata.** `diretto:42:quanti_gruppi:tre:nomiInsufficienti(richiesti: 4, disponibili: 3)`: un regno con ventuno unità, quasi tutte tenute in patria, non lasciava all'avversario i quattro nomi che gli servono ora che la riserva accorre. Il difetto era latente dall'incarico 31 (con tre nomi), e un giocatore lo poteva incontrare: la campagna non nasceva. Corretto alla radice coi nomi lasciati all'avversario (RDA-211); la prova lo riproduce di proposito.

**La memoria.** Scrivendo le prove dello stratega: una formazione vista mentre l'avversario decideva, e non più a marce avanzate, non veniva ricordata affatto. Il ricordo si prende ora due volte nella giornata.

**Corsa finale e linea di base.** 9 900 corse, nessuna violazione, nessuna corsa ferma, nessun errore; le metriche della corsa finale e quelle della linea di base nuova (rifatta dopo, al commit `10f5f1b`) sono identiche voce per voce (`metriche.json` confrontati in Python). I risultati stanno in `Fondamenta/progetto-d-insieme.md` §11 e in `Bilanciamento/linea-di-base/rapporto.md`; il confronto intero con la build 36 in `Incarichi/37-2026-12-28-prodotti/bilanciamento/confronto-con-la-linea-di-base-della-build-36.md` (6 232 grandezze cambiate su 10 052).

**L'ordine di lavoro del primo rapporto, voce per voce** (linea di base nuova; `scripts/bilanciamento.py traguardi`):

| voce | grandezza attesa | vale | esito |
|---|---|---|---|
| 1 stratega | rapporto di forze sotto 2 | 2,0 (metodico; da 0,8 a 2,75) | non raggiunta, cantiere 2 |
| 1 | prese senza battaglia sotto 50 su 2 000 | 0 per ogni profilo | raggiunta |
| 1 | attese senza battaglia sotto il 50 % | 79,4 | non raggiunta, cantiere 3 |
| 1 | difensore attaccato una campagna su due | un anno su tre | non raggiunta, cantiere 2 |
| 2 presidio che esce | inverno dell'attendista sotto il 20 % | 77,5 | strada cambiata: il presidio non esce; cantiere 3 |
| 3 sciame | «quanti gruppi» entro venti punti | 13,0 (metodico), 2,7 (diretto) | raggiunta |
| 4 difesa del quartier generale | occupazioni respinte sopra il 20 % | 0 | non raggiunta, cantiere 3 |
| 4 | guardia «una» non peggiore di «nessuna» | 83,7 contro 87,9 | non raggiunta, cantiere 2 |
| 5 vantaggio a forze pari | specchio entro due a uno | grandezza rivista: scarto fra i due capi 23,0, 1,0 e 2,3 punti; a condotta pari 86–95 % di inverni | la nuova raggiunta; il resto al cantiere 3 |
| 6 freno | anni con scioglimenti sopra zero | 0 | grandezza rivista (progetto §6.2) |
| 6 | forze del decimo anno sotto il doppio | 1,65 (metodico); fino a 2,2 fra chi combatte | raggiunta per il metodico; cantiere 2 per gli altri |
| 7 anno che finisce presto | mediana delle decise sopra 30 giornate | 15 | non raggiunta, cantiere 2 |

I motivi di ogni rinvio sono nel progetto, §11. Raggiunta in anticipo una grandezza del cantiere 2: il bivio «notizie» vale 26,8 punti (era 3,6).

**Una dottrina provata e scartata alla fine.** Guardando i fronti uno per uno: il metodico vince il 97,7 % sul guado, il 51,1 sull'istmo, il 98,0 sulla pianura lunga. Ho provato a far raccogliere al presidio chi non presidia quando la minaccia è vicina a casa (`dottrina-che-si-raccoglie-variante-scartata.txt`): sul guado 95,7, e il principiante sale dal 63,7 al 66,9. Tolta: l'istmo è duro per la composizione del suo presidio e per la mappa, non per la dottrina.

## Decisioni prese da solo, e perché

Tutte nei registri (RDA-210…213, S35) e nel progetto; qui l'elenco, per chi verifica.

1. Il presidio non esce, contro la lettera dell'ordine di lavoro («il presidio che esce»): misurato.
2. La riserva è una quota del totale in armi, non di ciò che si recluta; ogni fronte ha un presidio.
3. Le campagne dichiarano un'EDIZIONE delle regole; il passo delle colonne ne fa parte, così una campagna in corso con la build 36 prosegue identica.
4. Il mantenimento a una moneta per atomo. È la sola decisione che tocca una scelta del titolare (5 dicembre: la quota restava finché non si fosse giocato): la nota per il titolare la dice, col ripiego già applicato.
5. Lo schema del giornale del regno sale a 4: un regno della build 36 non si riapre. La nota e le note di rilascio lo dicono.
6. I nomi degli ufficiali (Ardan, Velko, Tisa) sono inventati; la fama ha tre termini che non cambiano col genere.
7. Lo specchio è ridefinito in due misure; il cancello dell'incarico 36 è sostituito.
8. I traguardi non raggiunti non sono stati inseguiti con valori: sono scritti in `traguardi.json` col cantiere che li ha in carico, e il collaudo li sorveglia.
9. Il banco del regno di prima apre ora la campagna che apre il gioco.
10. Sei nomi della lista chiusa restano all'avversario; le unità del regno sono al più diciotto.

## Le versioni

Valori 0.20.0, con le versioni dalla 0.8.0 alla 0.19.0 fra le compatibili per battaglie e campagne (stesse impronte sui salvataggi delle build 31, 32, 33 e sulla build distribuita: `SalvataggiBuild33Test`, `SalvataggioBuildDistribuitaTest`, verdi). Testi 0.1.1, ferma. Schemi: battaglia 2, campagna 9, regno 4 (era 3). Motivo in RDA-212.

## I difetti che si sentono

Li ha corretti un sotto-agente sul ramo `incarico-37-difetti-udibili`, col collaudo completo verde sul suo ramo (8 minuti e 49 secondi) prima della fusione; il dettaglio — cause, file, prove, uscite viste fallire, ascolti prima e dopo — è in `Incarichi/37-2026-12-28-prodotti/difetti-udibili/NOTA.md`, che non ripeto. In breve, dalle sue misure col pilota: S33k, la conclusione dice il nesso con la battaglia perduta (prove ospitate; non risentito con VoiceOver perché il caso non si ottiene a comando); S33l, le notizie di primavera cominciano a 22,9 s dal comando sull'iPhone e 23,2 sull'iPad, contro 33,6 e 33,5; S33m, la mappa del guado sta intera nello schermo dell'iPhone Air, con caselle di 49,5 punti; i pannelli sono del gioco (`PannelloAzioni`) e VoiceOver ne dice il titolo; «Tastiera visibile» lo faceva dire il comando da tastiera del pilota, che sull'iPad ora chiede la pronuncia col gesto. Il sotto-agente si è fermato una volta al limite dei suoi turni con tutto il lavoro non committato; l'ho fatto riprendere chiedendogli per prima cosa il commit e la spinta.

La regola 7.1 toglie la radice di S33k per il caso in cui nessuna delle due parti ha più gruppi armati; resta, ed è detto col suo nesso, il caso in cui l'avversario vince la battaglia ed esce dal fronte coi resti mentre al giocatore restano altri gruppi.

## Dopo la fusione: sedici prove ospitate e d'interfaccia da adeguare

Il primo collaudo completo sull'albero fuso (uscita 65): 16 prove fallite su 185, tutte attese fissate sulle regole di prima — il mantenimento a 27 monete (ora 75) e le riserve che ne discendono in `PatriaTest`, `SecondaTappaDelRegnoTest`, `FumoRegnoTest`; la riga della riserva fra le notizie in `InvernoDegliAvversariInterfacciaTest`; l'ufficiale in coda allo stato in `CompletamentoDellaCampagnaTest`. Tre casi non erano numeri:

- `PassaggioBattagliaInterfacciaTest.portaAContatto`, l'attrezzo con cui le prove fanno nascere una battaglia, inseguiva l'armato avversario più vicino a caselle: col presidio che non esce e la riserva che arriva alle spalle, il gruppo restava senza provviste davanti al quartier generale avversario, l'attrezzo gli dava un ordine che il gioco respinge e la giornata non si chiudeva più. Ora naviga in giornate di marcia e dà l'ordine di restare che il gioco consente.
- `SecondaTappaDelRegnoTest` addestrava la cavalleria di Falco (150 monete): pagato il mantenimento ne restano 145. Addestra la fanteria pesante di Lupo.
- Le prove di S33k preparavano «l'ultimo gruppo armato avversario»: con la riserva non lo era più. La loro situazione preparata non ha riserva.

Secondo collaudo completo, verde: 185 prove ospitate e d'interfaccia su 185 (168 e 17), pacchetto senza fallimenti (`Incarichi/37-2026-12-28-prodotti/collaudo/`).

## Il tester con VoiceOver

Simulatori «WarSense iPhone Air» e «WarSense iPad Pro 13», istanze 2, iOS 27.2; app e pilota compilati dal commit `5f254b8`; lanciatore `scripts/sessione-da-tester.sh tester`, avviato con `scripts/corse.py`. Mentre le partite giravano non è corso nient'altro. Prodotti in `Incarichi/37-2026-12-28-prodotti/tester/`: per ogni partita il diario (`diario.jsonl`), la sintesi (`sintesi.txt`, da `sintesi.py`), i tempi, le schermate (24 PNG in tutto); `riepilogo.txt` le mette in fila. I numeri che seguono vengono da quei file.

Il tester ha ricevuto quattro MODI DI GIOCARE (`modo=assalto|senza_guardia|attesa|difesa`) e l'opzione `ordini_fino_a=N`. Cinque partite lanciate, su tre fronti e con tre modi; tre INTERE, di un anno, e due interrotte da me, non dal gioco:

| apparecchio | fronte, ufficiale | modo | esito | durata |
|---|---|---|---|---|
| iPhone | guado, Ardan | senza guardia | vittoria per annientamento alla giornata 23; battaglie vinte 2, perse 2 | 2 310 s |
| iPad | guado, Ardan | attesa | l'inverno interrompe la campagna, nessun vincitore; 90 giornate, nessuna battaglia | 3 045 s |
| iPad | pianura lunga, Tisa | assalto | vittoria per presa del quartier generale alla giornata 21; battaglie vinte 1, perse 2 | 2 360 s |
| iPhone | istmo, Velko | assalto | interrotta alla giornata 26 dopo 3 577 s: sei battaglie, una vinta e cinque perse | — |
| iPad | guado, Ardan | attesa | interrotta alla giornata 15 dopo 889 s | — |

Le due interruzioni. Il modo «attesa» dava un ordine a ogni gruppo per novanta giornate (quindici giornate in quindici minuti): fermata, ho aggiunto `ordini_fino_a` e l'ho rilanciata su un anno. L'assalto sull'istmo era alla sesta battaglia dopo un'ora, e sarebbe andato avanti fino all'inverno: fermata, e sostituita da una partita di un anno su un altro fronte. In tutti e due i casi ho terminato il solo processo `scripts/tester.py` figlio della corsa registrata (`tester/ferma-tester.py`), e il lanciatore ha spento VoiceOver e il simulatore. Di partite di due anni non ce n'è: non ne ho rilanciate, per il tempo.

**Che cosa il gioco fa di diverso dalla build 36.** Nelle quattro partite valide dell'incarico 36 ogni campagna era una vittoria: al primo anno per presa del quartier generale avversario senza una battaglia (15–20 giornate), al secondo «Vittoria» con una battaglia persa (S33k). Qui:

- Il quartier generale avversario non si è mai trovato vuoto: in tutte le partite la mappa vi dice una formazione armata, e chi vi entra combatte (13 battaglie nate dal tester entrando: 4 vinte, 9 perse).
- Sull'istmo contro Velko, prudente, cinque battaglie perse su sei: a ogni assalto dopo il primo si sente «Imboscata scattata in riga 1, casella 4» (5 volte nel diario): il presidio si apposta, come vuole la sua propensione all'agguato.
- Chi aspetta accanto al quartier generale avversario non viene attaccato, ma resta senza viveri: nella partita d'attesa «Rifornimento di Lupo interrotto» si sente 21 volte e «in sosta di rifornimento» 18, da quando la riserva avversaria è sul fronte (la si sente arrivare all'apertura della sesta giornata, come vuole il viaggio di cinque: «Giornata conclusa: comincia il giorno 6. Formazione avversaria avvistata in riga 2, casella 4»). La campagna finisce con l'inverno: è il difetto ancora presente (S33e, cantiere 3).
- Senza guardia sul guado, in 23 giornate Ardan non ha preso il quartier generale lasciato vuoto («col proprio quartier generale occupato: 0 giornate»): la campagna si è decisa prima sul suo.
- Le vittorie costano: dalla dichiarazione, «Lupo è rientrato in patria con 3 atomi di fanteria pesante, e Falco ne accoglie gli uomini».
- D'inverno restano 145 monete, col mantenimento a 75 (erano 193 e 27).

**Che cosa si sente di diverso.**

- «Comanda l'avversario Ardan, ufficiale intraprendente» (e Velko, prudente; Tisa, irruente) in coda all'informazione di stato: da 2 a 4 volte per partita.
- Le notizie hanno la riga della riserva: «In riserva, per voci corse: fra 32 e 48», poi «per notizie incerte: fra 48 e 60». Notizie sentite 5 volte su 5 in tutte e tre le partite intere (alla build 36 da 8 a 10 su 10).
- «Avviso»: zero occorrenze in tutti e cinque i diari (81 e 84 per partita all'incarico 34). I pannelli si annunciano col titolo: «Azioni per Corvo in riga 8, casella 6», «Su quale fronte?»; sui simulatori di iOS 27.2 VoiceOver vi aggiunge il tratto in inglese, «Heading» (S33j).
- «Tastiera visibile»: zero occorrenze nei due diari dell'iPad.
- Nessun blocco dell'interfaccia: nessun pannello non aperto al primo colpo, nessuna chiusura di giornata letta dalla mappa perché non sentita (alla build 36 da 0 a 6 per partita).

**Una cosa osservata e non indagata.** In sei battaglie su tredici il tester è arrivato al suo tetto di quaranta turni e ha dichiarato la resa (il diario le conta come blocchi: «la battaglia non finisce»). Dal ventiquattresimo turno circa si sente soltanto «Turno N, agisce l'avversario. Turno N, tocca a te»: nessuna delle due parti muove più. Alla build 36 le battaglie del tester finivano in 10–18 turni. Nelle corse del bilanciamento le battaglie si concludono tutte (nessuna non conclusa, nessuna chiusa per stallo, mediana 13 giri): può essere un limite del tattico del tester davanti a un avversario che ora difende in sciami grandi, oppure un modo in cui la battaglia si ferma per chi gioca. Non l'ho stabilito: è lo scostamento S35j.

## La build

**La build 37 è uscita**, caricata dal commit `854c4f8` di `principale` con `./scripts/carica-testflight.sh` (avviato con `scripts/corse.py`), dalle 23:01 alle 23:17. Prima del caricamento, nell'ordine: il collaudo completo verde sull'albero fuso (20:34–20:44), le partite del tester, la corsa delle sessioni complete verde (`scripts/esegui-sessioni-complete.sh`, 22:36–23:00: 144 sessioni di campagna per l'interfaccia e il giro headless con 32 battaglie al Motore; esito in `Incarichi/37-2026-12-28-prodotti/collaudo/sessioni-complete.txt`), la fusione in `principale` e la spinta. Lo script ha rifatto i suoi controlli preventivi e il collaudo completo: pacchetto 793 prove eseguite, 5 saltate, 0 fallite (Motore 403, Verifica 119, Segnali 97, Sessione 93, Dati 73, Confini 8: contate dalle righe «Executed» di `swift test` nell'uscita dello script); ospitate e d'interfaccia 185 su 185 (168 e 17, da `xcresulttool`); cancello dei traguardi: 20 letti, 8 raggiunti, 12 da raggiungere, 0 rifiuti. Uscite in `Incarichi/37-2026-12-28-prodotti/collaudo/caricamento.txt`.

**Su App Store Connect** (`scripts/asc_api.py`, 23:17; `collaudo/app-store-connect.txt`): build 37 `VALID`, non scaduta, sul treno 1.1.0, che è il più alto; `internalBuildState` `IN_BETA_TESTING`; gruppo «WarLab» interno con accesso a tutte le build; nota in italiano di 3 089 caratteri, uguale a `note-di-rilascio.txt`; `scripts/controlla-build.py`: registro e App Store Connect concordano, 37 build; `build-caricate.md` ha la riga della 37 col commit `854c4f8`. La versione di marketing non è stata toccata.

**Rami.** `incarico-37` e `incarico-37-difetti-udibili` fusi in `principale` e cancellati, in locale e sul remoto; rimosso l'albero di lavoro del sotto-agente. `git rev-parse principale` e `git rev-parse origin/principale` coincidono sul commit finale, quello che porta questo resoconto (il messaggio finale lo dice).

**I cancelli nuovi, visti fallire** (`Incarichi/37-2026-12-28-prodotti/cancelli-visti-fallire/`): i traguardi, in tre guasti di proposito e sulla linea di base della build 36, che ne rifiuta otto (`traguardi-*.txt`); lo specchio dai due capi su una mappa guastata di proposito (`specchio-la-mappa-guastata-di-proposito.txt`, e la prova che resta nel collaudo); i nomi, con la corsa vera che si è fermata (`nomi-…txt`) e la prova che la riproduce; il regno di schema 3 (`oro-del-regno-di-schema-3-…txt`, `SalvataggioRegnoSchema3Test`); i valori nuovi guasti respinti dal caricatore (`CaricamentoRegnoTest.test_incarico_37_…`: quota fuori da zero–uno, riserva incoerente, ufficiale di un fronte che non esiste, viaggio nullo, nomi insufficienti). Quelli dei difetti udibili sono diciassette, nella stessa cartella.

Dopo il caricamento sono cambiati soltanto documenti: questo resoconto, i prodotti del caricamento, `build-caricate.md`.

## Ciò che non è verificato, o non è fatto

- Lo stratega di fronte non è stato ascoltato con VoiceOver al di fuori delle partite del tester qui sopra: ciò che fa si legge nei diari per quello che la mappa e gli annunci ne dicono.
- La presentazione dell'ufficiale è nella sola informazione di stato (S35c).
- La chiamata dalla patria per il giocatore, la regola 7.4, il riordino da parte dello stratega, la scelta della difficoltà: non costruiti (progetto §11; S35a, S35b).
- I documenti da 01 a 05 non sono riallineati al piano (S35g): vale il piano.
- Le prove dello stratega sono sul Motore (`StrategaDiFronteTest`, 10) e sulle corse del bilanciamento; nelle prove ospitate lo si incontra dove una campagna del regno è giocata (`AnnoDelRegnoTest`, `InvernoDegliAvversariInterfacciaTest`, `SecondaTappaDelRegnoTest`).
- L'integrazione continua non è stata letta (regola: non la si aspetta).

## Fatto senza che fosse chiesto

- I nomi lasciati all'avversario e il tetto delle unità del regno (un difetto che fermava la nascita di una campagna).
- I quattro modi di giocare del tester (`modo=`).
- L'attrezzo `portaAContatto` rifatto sulle giornate di marcia.
- Il difetto delle prese senza battaglia fra i difetti noti, ritrovato sulla variante `regole_di_prima` (398 contro 0).
- `valori-provvisori.md` aggiornato coi valori nuovi.

## Chiesto e non fatto

- Partite del tester di due anni: le tre intere sono di un anno; due sono state interrotte (sopra).
- «Il presidio che esce senza lasciare vuoto il quartier generale»: costruito, misurato e spento; il presidio non esce.
- Delle sette voci dell'ordine di lavoro, quattro grandezze sono raggiunte e le altre sono passate ai cantieri 2 e 3 col motivo, senza che io abbia cercato un'altra strada dentro questo incarico oltre a quelle dette (la sortita, le tre dottrine, la quota della riserva, la dottrina che si raccoglie).
- La chiamata dalla patria per il giocatore e la regola 7.4, che il progetto mette nel cantiere 1.
- Lo stallo osservato in sei battaglie del tester non è indagato (S35j).

## Tempi

Dall'orologio dei comandi e dai messaggi degli strumenti.

- **Lettura ed esplorazione** (documenti, codice, tracce): dalle 17:53 alle 18:10 la prima stesura del progetto è committata; la costruzione e le misure del cantiere 1 fino alle 19:29.
- **Compilazione.** Pacchetto con le prove, incrementale: da 3 a 40 s. Strumento del bilanciamento in release: da 28 a 34 s. App e pilota per il tester: 8 s (già compilati dal collaudo).
- **Bilanciamento.** `confronta` e `base`: da 2 min 40 s a 2 min 45 s (corse da 121 a 140 s). `ritrova`: circa un minuto. `rapporto` dai dati compressi: 4 s. `traguardi`: meno di un secondo. Una variante su 700 corse: 8 s.
- **Collaudo.** Prove del pacchetto (`swift test`): due-tre minuti. Collaudo completo: 10 min 36 s (20:34:12–20:44:48); quello del sotto-agente sul suo ramo 8 min 49 s. Una classe di prove ospitate da sola: da uno a due minuti.
- **Sessioni complete:** 24 minuti (22:36–23:00).
- **Simulatore col tester:** 12 181 s di partita in cinque partite (3 577, 889, 3 045, 2 310, 2 360: `tempi.txt`), a due apparecchi per volta, dalle 20:45 alle 22:35; il sotto-agente, un'ora e mezza col pilota per i difetti udibili.
- **Caricamento:** 16 minuti (23:01–23:17), di cui una decina di collaudo.
