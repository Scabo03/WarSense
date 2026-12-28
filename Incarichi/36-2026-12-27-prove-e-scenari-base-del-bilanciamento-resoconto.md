# Incarico 36 — resoconto

`P/` sta per `Incarichi/36-2026-12-27-prodotti/`. Ramo di lavoro `incarico-36`, partito da `principale` a `afc5c83`. Sessione del 27 e 28 dicembre 2026, con il titolare assente dalla tarda sera del 27; nessuna domanda è stata posta e questo resoconto non ne contiene.

## In testa

- **La build 36 è uscita**: numero 36, treno 1.1.0, caricata il 28 dicembre alle 03:13:16 (02:13:16 dell'ora universale, quella del registro) dal commit `ccb3e33`; stato `VALID`, non scaduta, `IN_BETA_TESTING` nel gruppo interno «WarLab», che ha accesso a tutte le build; nota allegata uguale a `note-di-rilascio.txt`; registro `build-caricate.md` concorde, 36 build (`P/collaudo/app-store-connect.txt`). Dopo quel commit il pacchetto, l'app e le loro prove non sono cambiati (`git diff --stat ccb3e33 -- Codice Applicazione/Sorgenti Applicazione/Risorse Applicazione/project.yml Applicazione/ProveOspitate Applicazione/ProveInterfaccia`: vuoto): sono cambiati il pilota del tester, `scripts/tester.py`, i documenti e i prodotti.
- **Il sistema del bilanciamento** sta in `Bilanciamento/` (profili, piano, difetti noti, linea di base, `LEGGIMI.md`), in `Codice/Sources/Verifica/Bilanciamento/` (il motore delle corse) e in `scripts/bilanciamento.py` (lo strumento). **Il confronto con la linea di base** è un comando: `python3 scripts/bilanciamento.py confronta`.
- **Il primo rapporto** è `Bilanciamento/primo-rapporto.md`: quattordici cose che i numeri mostrano e nove voci d'ordine di lavoro, ciascuna con la grandezza che dirà se ha funzionato. Le tabelle sono in `Bilanciamento/linea-di-base/rapporto.md`.
- **La linea di base**: 9 900 corse, 99 000 anni di gioco, nessun invariante violato, nessuna corsa ferma, in 166,1 secondi (`corse.secondi` dello strumento, `P/bilanciamento/base.txt`), al commit `4ce4cd8`. Rifatta tre volte nella sessione: le metriche sono uguali byte per byte, salvo il commit e l'ora.
- **I difetti noti sono ritrovati, tre su tre** (`P/bilanciamento/ritrova.txt`): il quartier generale avversario scoperto, 0 aperture sul gioco e 346 su 2 000 sulla variante che lo rimette; chi aspetta accanto al quartier generale, 91,7 % delle attese senza una battaglia; chi dà ordini per dodici giornate, 30,1 % di anni senza battaglie. Alla prima corsa il secondo NON era ritrovato: la grandezza era sbagliata, non il sistema (sotto).
- **Il tester con VoiceOver ha giocato quattro partite intere di due anni** attraverso l'interfaccia, su iPhone e su iPad: otto campagne, tutte concluse e tutte vinte, sei battaglie combattute fino al resoconto (tre vinte, tre perdute), otto inverni. Nessun blocco è venuto dal gioco. I blocchi che i diari riportano sono del tester, e sono spiegati uno per uno sotto; il più grave, un difetto del pilota che su iPhone faceva cadere il doppio tocco su «Chiudi la giornata», ha guastato cinque corse di una partita prima di essere tolto (`P/tester/riepilogo.txt`).
- **Collaudo completo sul ramo: tutto verde**, 174 prove ospitate e d'interfaccia su 174 (`P/collaudo/collaudo-completo.txt`). **Sessioni complete**: esito «successo» al commit `9bd0370` — 144 campagne per l'interfaccia e la corsa senza schermo con le 32 battaglie al Motore —, fresco per il cancello del caricamento (`P/collaudo/sessioni-complete.txt`, `esito-sessioni-complete.json`).
- **Versioni**: valori 0.19.0, con 0.18.0, 0.17.0 e 0.16.0 compatibili; testi 0.1.1; schemi 2, 9 e 3 invariati (RDA-206).
- **La regola «Chi decide»** è in `CLAUDE.md` col suo cancello (`scripts/controlla-deleghe.py`, passo 0d del collaudo), e i punti che i documenti riservavano al titolare sono chiusi (RDA-207).

## Lo stato di partenza

`git fetch`, `git rev-parse principale origin/principale`: `afc5c83` entrambi; `git status`: albero pulito. Valori 0.18.0 con 0.17.0 e 0.16.0 fra le compatibili, testi 0.1.1 (i due `manifest.json`); `schemaCorrente` 2, 9 e 3; ultimo RDA 202, ultimo scostamento S32e. Su App Store Connect le build 35, 34 e 33 sul treno 1.1.0, valide (`scripts/asc_api.py`). Come l'incarico dichiara.

## Le versioni della macchina

macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4 (`sw_vers`, `xcodebuild -version`, `swift --version`); quindici processori (`sysctl -n hw.ncpu`). Rispetto all'incarico 35 Xcode è passato da 27.2 a 27.3 e c'è un runtime in più, iOS 27.2 (24B8117) (`xcrun simctl list runtimes`). `scripts/simulatore-warsense.sh` sceglie il runtime più recente, e ha perciò CREATO simulatori nuovi di WarSense: «WarSense iPhone Air» `0E969D9F…` (collaudo e sessioni), «· 2» `4A190E3B…` e «· 3» `B8A05A64…`, «WarSense iPad Pro 13» `70C1DEFB…` e «· 2» `8FF74025…` (tester). Quelli sui runtime precedenti sono rimasti spenti. Su questi simulatori il servizio VoiceOver delle prove restituisce i tratti in inglese («Button», «Heading») pur con lingua e regione italiane (S33j).

## Una riga per modifica

- `c1a2cbe` — `Incarichi/36-2026-12-27-prove-e-scenari-base-del-bilanciamento-incarico.md`
- `b1e6fcc` — `Codice/Sources/Contenuti/Valori/regno.json`, `Valori/Mappe/fronte-guado.json`, `fronte-istmo.json`, `fronte-pianura-lunga.json`, i due `manifest.json`, `Contenuti/Testi/it.lproj/Annunci.strings`; `Codice/Sources/Dati/ValoriRegno.swift`, `Motore/MotoreRegno.swift`, `Motore/PonteRegnoCampagna.swift`, `Verifica/BancoRegno.swift`; `Applicazione/Sorgenti/PartitaRegno.swift`, `Servizi.swift`, `PartitaCampagna.swift`; `Codice/Tests/MotoreTest/FrontiDelRegnoTest.swift` (nuovo) e le prove allineate in `MotoreTest`, `SessioneTest`, `VerificaTest`
- `6bdf9b9` — `Codice/Sources/Verifica/Bilanciamento/` (`Sorte.swift`, `Profilo.swift`, `DatiGrezzi.swift`, `CampagnaASciami.swift`, `MotoreDelleCorse.swift`, `EsecuzioneDelleCorse.swift`), `StrumentoVerifica/main.swift`, `scripts/bilanciamento.py`, `Bilanciamento/profili.json`, `piano.json`, `difetti-noti.json`, `Codice/Tests/VerificaTest/BilanciamentoTest.swift`; `Motore/MappaCampagna.swift`, `PonteRegnoCampagna.swift`, `Valori/formati-mappa.json` e le tre mappe ridisegnate; `Applicazione/ProveOspitate/CompletamentoDellaCampagnaTest.swift`, `SecondaTappaDelRegnoTest.swift`; `.gitignore`; `Incarichi/36-…-precisazione.md`
- `4d0633a` — `scripts/tester.py` (rifatto), `scripts/tester-fino-alla-build-35.py` (quello di prima), `scripts/sessione-da-tester.sh`; `Applicazione/ProveOspitate/SecondaTappaDelRegnoTest.swift`, `PatriaTest.swift`, `Applicazione/ProveInterfaccia/FumoRegnoTest.swift`
- `a3d34a3` — `CLAUDE.md`, `scripts/controlla-deleghe.py`, `scripts/collaudo-completo.sh`; `Fondamenta/01-progetto-del-gioco.md`, `Fondamenta/modalita-a-campioni.md`; `Bilanciamento/linea-di-base/`; `Verifica/Bilanciamento/DatiGrezzi.swift`, `CampagnaASciami.swift`, `scripts/bilanciamento.py`, `Bilanciamento/difetti-noti.json`, `BilanciamentoTest.swift`; `Applicazione/Esplorazione/SessioneInterattivaTest.swift`
- `a245dbe` — `Bilanciamento/LEGGIMI.md`, `Bilanciamento/primo-rapporto.md`; `Fondamenta/registro-decisioni-architetturali.md` (RDA-203–207), `registro-scostamenti.md` (S33; chiusure di S5, S32a, S32d), `Fondamenta/03-dati.md`, `Fondamenta/05-architettura-tecnica.md`, `Fondamenta/matrice-di-copertura.md`, `valori-provvisori.md`, `Proposte/domande-per-il-titolare-sullo-stratega.md`, `Proposte/stratega-dell-avversario.md`; `Codice/Tests/MotoreTest/FrontiDelRegnoTest.swift`; `P/cancelli-visti-fallire/`
- `4ce4cd8` — `nota-per-il-titolare-i-fronti-rifatti.md`, `note-di-rilascio.txt`, `Incarichi/README.md`, `memoria-infrastruttura.md`
- `9bd0370` — `Bilanciamento/linea-di-base/` al commit `4ce4cd8`, `scripts/tester.py`
- `f1b76fe` — `P/README.md`, `P/bilanciamento/`, `P/tester/` (le prime due partite, `sintesi.py`, `misura-del-tocco.txt`, `prova-delle-notizie-di-primavera/`), `note-di-rilascio.txt`, `scripts/tester.py`
- `a394dcf` — `Applicazione/Esplorazione/SessioneInterattivaTest.swift`, `scripts/tester.py`, `P/collaudo/collaudo-completo.txt`, `sessioni-complete.txt`, `esito-sessioni-complete.json`, `P/tester/ipad/seconda-partita/`, le prime tre corse guaste, `registro-scostamenti.md` (S33k–m), `nota-per-il-titolare-i-fronti-rifatti.md`, `memoria-infrastruttura.md`
- `ccb3e33`, il commit della build 36 — `SessioneInterattivaTest.swift` (chi copre il bersaglio), la quarta corsa guasta, `Fondamenta/registro-decisioni-architetturali.md` (RDA-205), `memoria-infrastruttura.md`
- `d226a32` — `SessioneInterattivaTest.swift` (la regola definitiva), `build-caricate.md`, `P/collaudo/caricamento.txt`, `app-store-connect.txt`, la quinta corsa guasta, `P/tester/riepilogo.py`, `scripts/tester.py`
- il commit che porta questo resoconto — `P/tester/iphone/seconda-partita/`, `P/tester/riepilogo.txt`, `registro-scostamenti.md`, `scripts/tester.py`, `memoria-infrastruttura.md`

## Che cosa è successo, e non si vede dal repo

### Gli scenari

La prima stesura (`b1e6fcc`) dava ai fronti tre mappe SIMMETRICHE con un cancello di simmetria, e teneva il guado quattro per quattro. Due cose l'hanno cambiata. La precisazione del titolare — equilibrate vuol dire né vinte né perse in partenza, non somiglianti — ha tolto il cancello di simmetria. E il motore delle corse, appena ha giocato dieci anni, ha fatto scattare l'invariante nuovo dell'apertura: al decimo anno l'attendista apriva il guado con propri gruppi sul quartier generale avversario. Da lì la regola della propria metà; con la propria metà di otto caselle e trecento campagne su trecento finite con l'inverno allo specchio, il guado è passato all'otto per otto (RDA-203).

Fallimenti lungo la strada, tutti risolti: il cancello dei confini ha rifiutato il regno comune che nominava la modalità di battaglia (`formazione` in `MotoreRegno.swift`: spostato nel ponte); undici prove del pacchetto dopo il cambio degli scenari (posizioni, versioni, la prova «il primo anno è lo scenario di sempre», riscritta); il primo collaudo completo (23:36–23:44) con 5 prove ospitate rosse su 174 — tre di `CompletamentoDellaCampagnaTest` preparavano la situazione alterando lo scenario di prova, che il regno non legge più, e ora preparano un regno salvato —; il secondo (00:27–00:39) di nuovo con 5 rosse, per l'otto per otto: due caselle attese, l'etichetta «mappa 4 per 4» in `PatriaTest` e `FumoRegnoTest`, e `test_incarico_31_il_reparto_migliorato…`, dove Falco inseguiva con marce lunghe un avversario che intanto gli girava intorno e prendeva il quartier generale vuoto: sull'otto per otto la battaglia non nasceva più. Ora insegue un passo alla volta. Le cinque, più le loro classi, 21 su 21 in una corsa mirata; poi il terzo collaudo, verde.

### Il sistema del bilanciamento

I profili sono stati messi a punto leggendo le tracce (`StrumentoVerifica --traccia`), e quattro difetti erano dei profili, non del gioco: una formazione non armata ferma sulla casella della strada bloccava la colonna per tutta la campagna; la guardia e chi occupava il quartier generale si aspettavano a vicenda; chi era in marcia lunga non tornava a riprendere il quartier generale; il profilo a specchio ereditava la revoca della marcia. Corretti nei profili.

La prova dei difetti noti, alla prima corsa sul gioco definitivo (00:51), ha dato «chi_aspetta_non_combatte_mai: NON RITROVATO (campagne_d_attesa_pct: gioco 17.8)», soglia 25. Dai dati grezzi: 794 campagne dell'attendista su 2 000 sono attese, tutte finite con l'inverno, 743 senza una battaglia da quando l'attesa comincia; ma l'attendista sulle mappe nuove perde il 39,7 % delle campagne prima di arrivare ad aspettare, e la grandezza diluiva il difetto su tutte le campagne. Il motore ora annota quando l'attesa comincia e lo strumento misura le attese (`P/cancelli-visti-fallire/ritrova-prima-grandezza.txt`).

Tre mutazioni viste uccidere (`P/cancelli-visti-fallire/`). La seconda, l'apertura oltre la propria metà, alla prima corsa la uccideva soltanto la prova del tetto: la prova dedicata passava, perché con diciotto formazioni per parte i nomi dei gruppi finivano prima delle caselle. Rifatta con venti formazioni da una parte e una dall'altra, e rivista fallire.

### Il tester con VoiceOver

Prima di lanciarlo ho letto `MotoreCampagna.chiudiLaGiornataSeServe`: la giornata si chiude con l'ultimo ordine. La prima stesura dava gli ordini e poi attivava «Chiudi la giornata»: avrebbe saltato una giornata su due. Corretto senza averlo visto sbagliare.

La prima prova (00:44) andava a 100 secondi per giornata. Dai tempi del pilota e dal suo registro delle attività: con VoiceOver acceso il tocco semplice sintetico dura 5,3 secondi, sempre (24 tocchi su 24 fra 5,32 e 5,47 s), dentro «Synthesize event»; il doppio tocco mezzo secondo. La ricerca dell'elemento dall'istantanea non toglieva nulla (0,02 s: il tempo non era lì); una pressione breve dura quanto il tocco; il tocco su un'altra coda ha fatto cadere il pilota («TEST EXECUTE FAILED»). La via buona è venuta da un errore: una variante che spostava il fuoco coi passi del servizio VoiceOver e dava il doppio tocco al centro della finestra ha attivato due volte la voce che stava al centro — Falco riunito a Corvo, poi la schermata «Dividi Lupo» — invece di quella col fuoco. Il doppio tocco sintetico attiva dunque ciò che sta sotto il dito: fatto cadere sul bersaglio, senza il tocco, un'attivazione passa da 6,80 secondi a 0,70 (`P/tester/misura-del-tocco.txt`, medie di 34 e di 374 attivazioni lette dagli esiti del pilota). Una partita di due anni dura da mezz'ora a tre quarti d'ora; alla velocità della prima prova sarebbero state ore (stima a mente: 100 secondi a giornata, senza contare le battaglie).

Un secondo difetto del pilota, trovato giocando, e cinque corse per toglierlo. Nella seconda partita sull'iPhone, sulla pianura lunga, dal giorno 17 sette pannelli non si sono aperti. Dagli esiti del pilota: la mappa dieci per dieci scorre dentro il proprio riquadro, e le caselle della decima riga, scorse sotto i comandi che stanno sotto la mappa, avevano il centro della cornice sopra «Chiudi la giornata»; cinque doppi tocchi sono caduti lì («Giornata chiusa. 4 gruppi non avevano agito e restano fermi»). Poiché il doppio tocco attiva ciò che sta sotto il dito, un bersaglio coperto fa attivare chi lo copre. Mi sono servite cinque correzioni, rigiocando ogni volta la partita:

1. il centro dentro la cornice di tutti i contenitori: nell'istantanea il riquadro che scorre non contiene le caselle; due doppi tocchi ancora sul comando;
2. `isHittable` di XCUITest prima di toccare: era vero; uno;
3. il doppio tocco dato da XCUITest sull'elemento (`XCUIElement.doubleTap()`): è caduto nello stesso punto; due;
4. guardare sull'istantanea chi copre il bersaglio e, se è coperto, portarvi il fuoco di VoiceOver scorrendo gli elementi, che è ciò che fa scorrere la casella in vista per chi gioca. Ha tolto il difetto — al giorno 17 «coperto da: Chiudi la giornata», cinquanta passi del fuoco, pannello di Corvo aperto —, ma guardava ogni elemento sovrapposto, e in battaglia ha dichiarato coperti la tessera e «Fine del turno»: venti turni a vuoto;
5. copre soltanto un pulsante che nell'albero viene dopo il bersaglio, cioè gli sta sopra. Provata a mano sui due schermi prima di rigiocare, poi la sesta corsa.

Dalla seconda corsa il tester si accorgeva da sé dell'errore e lo scriveva nel diario come proprio. Le cinque corse guaste sono in `P/tester/iphone/partita-guastata-dal-tocco-del-tester*/`, ciascuna col suo `LEGGIMI.txt`. Sugli esiti del pilota delle altre partite nessuna attivazione di una casella è seguita dalla voce di un altro comando (script di controllo scritto a mano, non conservato: cercava «Giornata chiusa.», il registro, l'annullamento, l'azzeramento, il richiamo, la barra di stato). La storia intera è in RDA-205.

#### Le partite

Quattro partite valide di due anni e cinque corse guaste. Una riga per anno, da `P/tester/riepilogo.py` sui diari (`P/tester/riepilogo.txt`):

```
iphone/partita-di-due-anni: dalle 01:16:10 alle 01:47:08; 1912 s di gioco (tempi.txt); attivazioni 384, di cui rapide 374; comandi al pilota 759; finita dal tester: sì
  anno 1, guado: Vittoria: il quartier generale avversario sul fronte del guado è caduto; 15 giornate; battaglie vinte 0, perse 0; giornate chiuse dal tester 15, ordini 48, senza un ordine 0
  anno 2, pianura_lunga: Vittoria: l'avversario non ha più gruppi armati sul fronte della pianura lunga; 12 giornate; battaglie vinte 0, perse 1 (turni giocati dal tester: 16); giornate chiuse dal tester 11, ordini 44, senza un ordine 0
  blocchi: 2 × leva non confermata; 2 × notizie non annunciate; 1 × riordino non confermato; pannelli non aperti al primo colpo: 0; chiusure lette dalla mappa perché non sentite: 1
  notizie: sentite 8 volte su 10; non sentite: primavera dell'anno 2; non sentite: primavera dell'anno 3
ipad/partita-di-due-anni: dalle 01:17:22 alle 01:56:53; 2420 s di gioco (tempi.txt); attivazioni 527, di cui rapide 524; comandi al pilota 1116; finita dal tester: sì
  anno 1, istmo: Vittoria: il quartier generale avversario sul fronte dell'istmo è caduto; 17 giornate; battaglie vinte 1, perse 0 (turni giocati dal tester: 18); giornate chiuse dal tester 17, ordini 46, senza un ordine 0
  anno 2, istmo: Vittoria: l'avversario non ha più gruppi armati sul fronte dell'istmo; 18 giornate; battaglie vinte 2, perse 0 (turni giocati dal tester: 10, 16); giornate chiuse dal tester 17, ordini 54, senza un ordine 0
  blocchi: 4 × leva non confermata; 1 × notizie non annunciate; 2 × riordino non confermato; pannelli non aperti al primo colpo: 0; chiusure lette dalla mappa perché non sentite: 2
  notizie: sentite 9 volte su 10; non sentite: primavera dell'anno 2
ipad/seconda-partita: dalle 02:00:16 alle 02:34:12; 2080 s di gioco (tempi.txt); attivazioni 383, di cui rapide 381; comandi al pilota 801; finita dal tester: sì
  anno 1, guado: Vittoria: il quartier generale avversario sul fronte del guado è caduto; 15 giornate; battaglie vinte 0, perse 0; giornate chiuse dal tester 15, ordini 48, senza un ordine 0
  anno 2, pianura_lunga: Vittoria: l'avversario non ha più gruppi armati sul fronte della pianura lunga; 12 giornate; battaglie vinte 0, perse 1 (turni giocati dal tester: 16); giornate chiuse dal tester 11, ordini 44, senza un ordine 0
  blocchi: 2 × riordino non confermato; pannelli non aperti al primo colpo: 0; chiusure lette dalla mappa perché non sentite: 6
  notizie: sentite 10 volte su 10
iphone/seconda-partita: dalle 03:49:02 alle 04:34:20; 2760 s di gioco (tempi.txt); attivazioni 415, di cui rapide 414; comandi al pilota 840; finita dal tester: sì
  anno 1, pianura_lunga: Vittoria: il quartier generale avversario sul fronte della pianura lunga è caduto; 20 giornate; battaglie vinte 0, perse 0; giornate chiuse dal tester 20, ordini 62, senza un ordine 0
  anno 2, pianura_lunga: Vittoria: l'avversario non ha più gruppi armati sul fronte della pianura lunga; 12 giornate; battaglie vinte 0, perse 1 (turni giocati dal tester: 16); giornate chiuse dal tester 11, ordini 44, senza un ordine 0
  blocchi: nessuno; pannelli non aperti al primo colpo: 1; chiusure lette dalla mappa perché non sentite: 0
  notizie: sentite 10 volte su 10
```

Il tester fa sempre lo stesso: tiene in patria la formazione non armata, apre il primo anno il fronte chiesto e poi quello che le notizie danno più debole, riordina il gruppo con la cavalleria, lascia il gruppo armato più piccolo di guardia, e porta gli altri un passo alla volta verso il quartier generale avversario girando attorno alle formazioni armate che vede. In nessuna delle otto campagne una giornata è passata senza ordini, salvo nelle corse guaste.

La seconda partita dell'iPhone è la sesta corsa, col pilota definitivo: 415 attivazioni, di cui 397 rapide senza scorrimento, in media 0,77 secondi (da 0,42 a 1,21), e 17 in cui il pilota ha trovato il bersaglio coperto o fuori dalla finestra e vi ha portato il fuoco — quattro volte «riga 10, casella 5» sotto «Chiudi la giornata», tre volte «riga 1, casella 6» fuori dalla finestra, le altre i comandi della patria sotto il bordo —, con da 6 a 111 passi e da 4 a 60 secondi l'una; nessun doppio tocco caduto su un altro comando, nessun errore del pilota, nessun blocco (conti dello script scritto a mano sugli esiti del pilota, lo stesso delle altre partite).

#### Che cosa il tester ha sentito

Le sintesi (`sintesi.txt` in ogni cartella, da `P/tester/sintesi.py`) contano per specie ciò che ogni chiusura di giornata ha fatto sentire, con un esempio. In breve:

- **All'apertura**: «Mappa Guado, 8 righe per 8 caselle. Il tuo quartier generale è in riga 8, casella 5», e lo stato: «Anno 1, primavera, mancano 89 giornate all'inverno. Giorno 1. Nessun gruppo ha ancora agito, sono 4».
- **A ogni chiusura**: gli arrivi dei gruppi («Lupo è arrivato in riga 6, casella 5»), gli avvistamenti («Formazione avversaria avvistata in riga 4, casella 4»), il rifornimento interrotto e ripreso, la sosta di rifornimento, e «Giornata conclusa: comincia il giorno N».
- **La presa**: «Occupi il quartier generale avversario, in riga 1, casella 4: se lo tieni sarà preso fra 3 giornate», poi «Tieni il quartier generale avversario: sarà preso fra 2 giornate», «fra 1 giornata», e «Campagna conclusa: il quartier generale avversario è caduto. Hai vinto».
- **La battaglia**: «Battaglia in sospeso in riga 2, casella 3», le tessere con atomi e volume, i turni («Turno 1, agisce l'avversario», «Entra in campo fanteria pesante A avversaria in riga 1, cella 5», «Esito delle mischie, 3 contatti: …»), il resoconto («Vittoria: l'avversario si è ritirato», «Durata: 18 turni», le perdite), e al ritorno «Battaglia vinta in riga 2, casella 3».
- **I superstiti che tornano in patria**, per la prima volta attraverso l'interfaccia (nell'incarico 34 il tester non li aveva incontrati): «Lupo esce dalla battaglia con 5 atomi, che non bastano a formare uno sciame, e rientra in patria», e nella dichiarazione di conclusione «Lupo è rientrato in patria con 2 atomi di fanteria leggera, e Corvo ne accoglie gli uomini».
- **L'inverno**: «Comincia l'inverno dell'anno 1. Entrate: … Mantenimento dell'esercito: monete di bronzo 27», poi le notizie a ogni schermata, per intero («Sul fronte del guado, per notizie molto precise: fra 24 e 28; le formazioni armate sono 1 o 2»); «Addestramento mirato ordinato per 3 atomi di fanteria leggera di Orso: pronto in primavera»; «Leva di fanteria pesante ordinata: pronta in primavera»; e il rifiuto, «Non si può ordinare: mancano monete di bronzo».
- **La primavera**: «Comincia la primavera dell'anno 2. Il riporto ha tolto: … Lince nasce dalle reclute dell'inverno, con 8 atomi di fanteria pesante, 6 atomi di fanteria leggera, ed entra sul fronte in primavera, al quartier generale o nella casella libera più vicina. Aquila nasce …».

#### Che cosa lo ha bloccato

**Il gioco non lo ha mai bloccato.** Ogni campagna è arrivata alla dichiarazione di conclusione, ogni battaglia al resoconto (la più lunga 19 turni, sul tetto di 40 che il tester si dà), ogni inverno alla primavera; nessuna schermata è rimasta senza un'uscita, nessun pannello di un gruppo in attesa senza un ordine possibile.

I blocchi scritti nei diari sono tutti del tester. Li elenco perché chi legge i diari li trova:

- **«leva non confermata»** (2 nella prima partita dell'iPhone, 4 nella prima dell'iPad). Due volte il tester ha attivato una leva letta prima di ordinarne un'altra, che nel frattempo aveva tolto le monete: il gioco ha risposto «Non si può ordinare: mancano monete di bronzo», che è giusto. Le altre quattro la conferma è arrivata dopo l'ascolto, mentre VoiceOver finiva di leggere altro; tre di queste cadono fra le 01:50 e le 01:57, quando sulla macchina girava anche il confronto del bilanciamento (carico medio 106, `uptime`). Corretto: le voci si rileggono dopo ogni ordine, e l'ordine si conferma anche dalle riserve; nelle seconde partite non ricompare.
- **«riordino non confermato»** (1 nella prima dell'iPhone, 2 nella prima dell'iPad, 2 nella seconda dell'iPad). Al secondo anno il gruppo portava già gli sciami scelti il primo («Nessun cambiamento: gli sciami sono già questi»), oppure il riordino era avvenuto — sulla mappa il gruppo risultava aver agito — e la frase di conferma è arrivata dopo l'ascolto. Corretto: chi è già riordinato non si riprova, e il riordino si conferma anche dalla mappa. Nell'ultima partita, al secondo anno, il tester ha saltato Falco e riordinato Lupo senza blocchi; la conferma dalla mappa non è servita, e resta non provata.
- **«notizie non annunciate», in primavera** (2 nella prima dell'iPhone, 1 nella prima dell'iPad). È l'ascolto del tester che si chiudeva prima: con le reclute le notizie cominciano 37,8 secondi dopo aver proseguito, e il tester aspettava sedici secondi di quiete (S33l; `P/tester/prova-delle-notizie-di-primavera/esito.txt`). Con l'ascolto allungato, nelle seconde partite le notizie si sono sentite dieci volte su dieci; in tutto 37 su 40 (somma a mente delle quattro righe «notizie» del riepilogo).
- **Le chiusure «lette dalla mappa»** (1, 2, 6 e 0): l'annuncio «Giornata conclusa: comincia il giorno N» non è entrato nell'ascolto perché lo precedeva un annuncio lungo — l'occupazione del quartier generale dura sette secondi —; il tester ha letto dalla mappa che la giornata era cominciata. Non sono blocchi e non sono contati come tali.
- **«il doppio tocco è caduto su «Chiudi la giornata»»**: soltanto nelle corse guaste, sopra.

#### Che cosa le partite dicono del gioco

- **Il quartier generale avversario si prende senza combattere**, attraverso l'interfaccia come nelle corse: tre campagne su otto senza una battaglia — il guado in 15 giornate, due volte; la pianura lunga in 20 —, e una quarta, sull'istmo, dopo una sola battaglia. Il presidio avversario esce verso il fiume e non torna nei tre giorni dell'occupazione. È la voce 4 del primo rapporto.
- **Una battaglia perduta chiude la campagna con una vittoria**, in tre partite su quattro, al secondo anno sulla pianura lunga (S33k): «Sconfitta: le tue forze sono state annientate», e subito «Campagna conclusa: l'avversario non ha più gruppi armati. Hai vinto».
- **L'annuncio di primavera con le reclute è lungo, e le notizie lo seguono** (S33l): con due formazioni di reclute sono 594 caratteri, e le notizie cominciano 37,8 secondi dopo aver proseguito alla primavera (misurato nell'ultima partita, esiti del pilota); nella seconda partita dell'iPad sono venute prima dell'annuncio, perché il tester ha proseguito mentre VoiceOver diceva ancora le notizie della schermata precedente.
- **Sull'iPhone la mappa del guado, otto per otto, è più larga dello schermo** (S33m; `P/tester/iphone/partita-di-due-anni/schermate/campagna-anno-1-apertura.png`): sei colonne e parte della settima.
- **Le partite si ripetono.** Il gioco non ha caso fuori dal meteo, e il tester decide allo stesso modo: la seconda partita dell'iPad sul guado ha rifatto la prima dell'iPhone, quindici giornate e nessuna battaglia.
- **I tratti in inglese** sul runtime nuovo (S33j).

### Su App Store Connect

`./scripts/carica-testflight.sh`, lanciato alle 03:00:56 dal commit `ccb3e33` con `principale` già spinto: controlli preventivi passati (versione 1.1.0 non inferiore alla più alta; documenti consegnati; registro e server concordi a 35 build; sessioni complete fresche), numero di build 36 ricavato dallo script, collaudo completo verde dentro lo script (174 su 174), archivio, esportazione firmata, caricamento. Durante il caricamento `altool` ha scritto 20 387 righe «WILL RETRY PART … A server with the specified hostname could not be found» (contate dallo script che ha ridotto l'uscita), tutte alle 03:12:05, ha riprovato da sé e ha concluso con «UPLOAD SUCCEEDED with no errors»; lo script ha poi atteso l'elaborazione, allegato la nota e scritto la riga nel registro. Uscita 0 (`P/collaudo/caricamento.txt`).

Verificato dall'esterno alle 03:18 (`scripts/asc_api.py`, `P/collaudo/app-store-connect.txt`): build 36 `VALID`, non scaduta, sul treno 1.1.0, che è il più alto, caricata `2026-12-27T18:13:16-08:00`, scadenza `2027-03-27`; `internalBuildState` `IN_BETA_TESTING`; gruppo «WarLab» interno con `hasAccessToAllBuilds` vero; nota in italiano di 2 910 caratteri, uguale al file; `scripts/controlla-build.py`: «registro e App Store Connect concordano: 36 build, la più alta è la 36». Nessun certificato né profilo è stato toccato; la versione di marketing non è cambiata.

## Le decisioni prese da soli, e perché

Tutte nei documenti; qui l'elenco, col rimando.

- **Il guado all'otto per otto, il formato «otto», l'apertura nella propria metà, le mappe non simmetriche misurate allo specchio** (RDA-203; 01 §5.1, §5.2.1.1.1, §5.6.9.4). Le campagne di prova e le loro mappe non sono toccate: restano per le prove e per i salvataggi.
- **Il bilanciamento si misura col solo sistema nuovo; il banco vecchio resta per le prove del regno** (RDA-204). Rimuoverlo ora avrebbe voluto dire riscrivere le condotte che lo stratega cambierà.
- **Il motore in Swift nel pacchetto, le grandezze in Python sui dati grezzi; i bivi come corse rigiocate; le varianti di laboratorio nello strumento; il caso senza stato** (RDA-204).
- **La grandezza del difetto dell'attesa cambiata** dopo averla vista non ritrovare un difetto che c'è.
- **Il tester attiva col solo doppio tocco, e il pilota porta in vista ciò che è coperto** (RDA-205). Ne segue che subito dopo un'attivazione VoiceOver legge la casella toccata e la conferma dell'ordine viene dopo: negli ascolti brevi può mancare, e il tester non la conta come blocco.
- **I punti riservati al titolare chiusi** (RDA-207): i quattro di 01 §16.8, 11.10 e 11.11 della modalità a campioni, le sette domande sullo stratega che il titolare non ha deciso (tutte nel senso consigliato dalla proposta misurata), S5.
- **Le versioni** (RDA-206).
- **Nessun valore ritarato fuori dagli scenari.** Le forze dei due regni sono quelle di prima; il presidio avversario è lo stesso, dichiarato dal regno invece che dallo scenario.

## In coda

### Ciò che è stato fatto senza che fosse chiesto

- Il cancello delle deleghe (`scripts/controlla-deleghe.py`) nel collaudo.
- Il lanciatore del tester reso permanente (`scripts/sessione-da-tester.sh`), l'attivazione rapida nel pilota, la sezione sul bilanciamento e sul tester in `memoria-infrastruttura.md`.
- La matrice di copertura aggiornata, che gli ultimi tre incarichi non avevano toccato.
- La prova delle notizie di primavera con l'attivazione ordinaria (`P/tester/prova-delle-notizie-di-primavera/`), la misura del tocco (`P/tester/misura-del-tocco.txt`), e le seconde partite, giocate per avere diari col tester corretto.
- Nella nota per il titolare e nelle note di rilascio, che sull'iPhone la mappa del guado ora è più larga dello schermo: l'ho visto in una schermata del tester, e cambia qualcosa per chi gioca.

### Ciò che era chiesto e non è stato fatto, e ciò che resta scoperto

- **Il banco vecchio non è rimosso** (sopra; S33i).
- **La modalità a campioni non è nel sistema**: non esiste ancora. Il motore la conosce per `ModalitaDelleCorse`; che vi entri senza toccare il motore non è provato, perché non c'è una seconda realizzazione con cui provarlo.
- **I profili sono regole scritte a mano**: dicono che cosa accade a chi gioca in un certo modo, non qual è il modo migliore.
- **Che cosa il tester non fa**: non divide e non riunisce i gruppi, non sabota e non studia, non richiama l'esercito, non gioca in orizzontale né a testo ingrandito; si arrende in battaglia soltanto al tetto dei turni. Nelle otto campagne non ha mai visto il proprio quartier generale occupato, un richiamo, un arrivo d'estate a campagna aperta (le campagne finiscono prima), uno scioglimento d'inverno, una ritirata. Gioca sempre allo stesso modo, e il gioco non ha caso: due partite con lo stesso primo fronte sono la stessa partita, e delle quattro valide due lo sono. La conferma del riordino dalla mappa non è stata provata in una partita. Sull'iPad della seconda partita gli appunti del simulatore non hanno risposto, e le pronunce sono quelle troncate a 64 caratteri.
- **I salvataggi scritti dall'app della build 35 non sono stati riaperti dal vivo**: la compatibilità è provata rigiocando i giornali delle build 31, 32 e 33 (`SalvataggiBuild33Test`) e da una prova ospitata che riprende un regno con una campagna aperta sulla mappa di prima (`CompletamentoDellaCampagnaTest`).
- **L'integrazione continua non è stata attesa**, come prescrive `CLAUDE.md`.
- **Da dove venga il vantaggio di chi sta dalla parte del giocatore allo specchio** (S33a) non è accertato.

### I tempi

Ogni tempo porta lo strumento; gli orari sono quelli dell'orologio della macchina.

- **Compilazione**: lo strumento del bilanciamento in rilascio, 34,9 s la prima volta e 15,2 l'ultima (`compilato in` di `scripts/bilanciamento.py`); app e pilota del tester, fra 4 e 14 s secondo ciò che cambiava (`compilazione.txt` del lanciatore).
- **Collaudo completo**: tre corse sul ramo — 23:36–23:44 (5 rosse), 00:27–00:39 (5 rosse), 01:32–01:40 (verde; 397,5 s la sola parte sul simulatore, `IDETestOperationsObserverDebug`) —; `BilanciamentoTest` da sola 35 s; la corsa mirata di 21 prove ospitate e d'interfaccia, non cronometrata. Un quarto collaudo completo è girato dentro il caricamento, verde.
- **Bilanciamento**: la linea di base 157,9, 175,5 e 166,1 s nelle tre corse; la prova dei difetti noti una dozzina di secondi (somma a mente dei quattro `corse.secondi`); lo specchio dentro la linea di base.
- **Simulatore**: le quattro partite valide 1 912, 2 420, 2 080 e 2 760 secondi (`tempi.txt` del lanciatore: il solo gioco, senza avvio e chiusura); le cinque corse guaste fra dieci e quarantadue minuti l'una prima di essere fermate; le sessioni complete ventun minuti e tredici secondi, dalle 01:40:50 alle 02:02:03 (differenza fatta a mente fra l'ultima riga del collaudo e l'ultima delle sessioni), insieme a due partite del tester. Simulatori di WarSense accesi insieme: al più tre, fra le 01:32 e le 02:35, più un quarto per quattro minuti alle 01:42; dalle 02:35 alle 04:35 uno o due. A fine sessione li ho spenti uno per uno.
- **Caricamento**: dalle 03:00:56 (registro di `scripts/corse.py`) a prima delle 03:17:46, l'ora in cui l'ho trovato finito: al più sedici minuti e cinquanta (differenza fatta a mente), collaudo compreso, che dentro lo script non è cronometrato a parte. Il caricamento vero e proprio è delle 03:12–03:13 (righe datate di `altool`, e l'ora di caricamento su App Store Connect).
- **Esplorazione**: le prove del pilota per la misura del tocco, dalle 00:44 alle 01:10, quattro sessioni brevi; la prova delle notizie di primavera, 01:42–01:46.
