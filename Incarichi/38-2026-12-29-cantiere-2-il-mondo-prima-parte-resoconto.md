# Incarico 38 — resoconto

Il cantiere 2 del progetto d'insieme, «il mondo, prima parte»: costruito e misurato, salvo ciò che `Fondamenta/progetto-d-insieme.md` §11 dichiara. LA BUILD 38 È USCITA (treno 1.1.0, dal commit `ab8e1d2`), è valida su App Store Connect e in prova nel gruppo interno. `principale` e `origin/principale` coincidono; il ramo `incarico-38` è fuso e cancellato.

Sostituisce il resoconto dell'interruzione che stava in questo file fino al commit `a1e7a8e` (la sessione si era fermata il 29 dicembre verso le 22:30 per il limite d'uso, ed è ripresa verso le 23:40 quando il limite si è azzerato: sotto è raccontato come fatto dell'esecuzione).

## Le modifiche, col commit e il percorso

- `a056e38` — l'incarico archiviato verbatim e l'indice (`Incarichi/`).
- `b5bd6d6` — S35j accertato e chiuso (`scripts/tester.py`, `registro-scostamenti.md`, `Incarichi/38-2026-12-29-prodotti/s35j/`).
- `de157cd` — `Fondamenta/progetto-d-insieme.md` 1.2: il mondo precisato per costruirlo.
- `dda3b47` — il mondo nel Motore, nella Sessione e nel banco (`Codice/Sources/{Dati,Motore,Sessione,Verifica}`, `Codice/Sources/Contenuti/Valori/`, `Codice/Tests/`, `Bilanciamento/{profili,piano}.json`, `scripts/bilanciamento.py`).
- `67ad9d5`, `a8c7a76` — il mondo nell'app e nei testi (`Applicazione/Sorgenti/{SchermataCampagne,SchermataPatria,PartitaRegno,SchermataMappaCampagna,SchermateContorno}.swift`, `Codice/Sources/Contenuti/Testi/`, `Codice/Sources/Segnali/SignificatiRegno.swift`).
- `aa11659`, `03b4151`, `e4ccab5` — le prove ospitate sul flusso patria, campagne, fronte (`Applicazione/ProveOspitate/FlussoDelMondo.swift` e le prove adeguate).
- `a1e7a8e` — l'interruzione: `Codice/Tests/SessioneTest/SessioneDelMondoTest.swift`, `Incarichi/38-2026-12-29-prodotti/bilanciamento/prova-di-una-variante.py`.
- `5bca714` — `Applicazione/ProveOspitate/MondoNellInterfacciaTest.swift`, `Codice/Tests/VerificaTest/MondoNelBancoTest.swift`, `Applicazione/ProveInterfaccia/FumoRegnoTest.swift`, `scripts/tester.py` portato nel mondo, il caricatore (`Codice/Sources/Dati/ValoriRegno.swift`), la guardia in difesa come scelta del profilo (`Codice/Sources/Verifica/Bilanciamento/`).
- `1fd5b57` — il contrattacco che non lascia il campo vuoto (`Codice/Sources/Motore/{MotoreRegno,StrategaDiFronte}.swift`, `Codice/Sources/Contenuti/Valori/regno.json`).
- `0a95636` — la linea di base (`Bilanciamento/linea-di-base/`), `Bilanciamento/traguardi.json`, `Fondamenta/registro-decisioni-architetturali.md` (RDA-214–220), `registro-scostamenti.md` (S36), `Fondamenta/{01,02,03,05}-*.md`, `Fondamenta/progetto-d-insieme.md` 1.3, `valori-provvisori.md`, `Bilanciamento/LEGGIMI.md`.
- `d5e9c06` — `Codice/Tests/MotoreTest/RegniAvversariTest.swift`, l'oro del regno rigenerato (`Codice/Tests/SessioneTest/RiproduzioneOroRegno/giornale.jsonl`).
- `61f86a5` — l'annuncio dell'inverno coi territori (`Codice/Sources/Segnali/SignificatiRegno.swift`), il pilota (`Applicazione/Esplorazione/SessioneInterattivaTest.swift`), `scripts/sessione-da-tester.sh`.
- `228f187`, `1e89c85` — `scripts/sessione-da-tester.sh`, `Applicazione/ProveOspitate/CompletamentoDellaCampagnaTest.swift`, `scripts/tester.py`.
- `0d3a225`, `67b8a05` — `note-di-rilascio.txt`, `nota-per-il-titolare-il-mondo-prima-parte.md`, `memoria-infrastruttura.md`.
- `d70f26d` — l'avviso e il blocco dello scarto, il pannello del fronte bloccato (`Applicazione/Sorgenti/SchermataMappaCampagna.swift`).
- `853badd` — le righe delle forze in patria (`Applicazione/Sorgenti/SchermataPatria.swift`).
- `b56b674` e i commit di consegna — `Incarichi/38-2026-12-29-prodotti/`, questo resoconto, `build-caricate.md`, `esiti-sessioni-complete/`.

## Lo stato di partenza e S35j

Lo stato di partenza era quello dichiarato dall'incarico: `principale` a `7f2e191`, build 37, valori 0.20.0, testi 0.1.1, schemi 2, 9 e 4, RDA-213, S35j aperto.

S35j era il tester, non il gioco: riattivava una tessera già scelta e così la lasciava, e attivava per sola etichetta una tessera che ne ha un'altra uguale accanto; restava con riserve mai schierate, e l'avversario non aveva un nemico in campo verso cui muovere. Riprodotto col pilota sullo scontro di prova: col tester della build 37 uno sciame schierato su sette e quaranta turni; col tester corretto sette su sette e la battaglia conclusa al ventisettesimo. Accertamento in `Incarichi/38-2026-12-29-prodotti/s35j/NOTA.md`.

## Ciò che è successo durante l'esecuzione

**L'interruzione e il sotto-agente.** Le prove ospitate le adeguava un sotto-agente in un albero di lavoro proprio (ramo `incarico-38-interfaccia`), mentre la sessione costruiva banco e bilanciamento. Al limite d'uso è stato fermato con tutto committato; alla ripresa il ramo è stato fuso (`e4ccab5`) e cancellato in locale e in remoto. Aveva scritto il flusso comune delle prove (`FlussoDelMondo`), aggiunto i ganci d'uscita della mappa e adeguato una parte delle classi; alla prima corsa dopo la fusione otto prove su ventidue fallivano ancora, e le ha finite la sessione. Una classe (`CompletamentoDellaCampagnaTest`) è emersa soltanto alla prima corsa intera delle prove ospitate.

**Difetti del gioco trovati dalle misure, tutti corretti.** Strumento: `scripts/bilanciamento.py corri`, sonda del regno e cancello dei traguardi.
- Chiuso un contrattacco a cui il giocatore non aveva mandato nessuno, il regno perdeva le formazioni che sarebbero partite (violazione `formazione_in_patria_cambiata`, 200 anni).
- Il presidio di un territorio perduto restava annotato su quel territorio, e le notizie dicevano il falso (`notizia_falsa`, 1 078 anni).
- Il contrattacco stava sul fronte dalla prima giornata e prendeva il quartier generale vuoto (8 717 territori perduti su 10 531 contrattacchi): ora paga le giornate di viaggio.
- La giornata non si chiudeva sul fronte vuoto (corse ferme, `passi_oltre_il_tetto`).
- L'esercito riunito lasciava vuoto il proprio campo (204 difese su 511 vinte per presa senza battaglia): la formazione minore fa da guardia.
- Il campo restava vuoto lo stesso quando la riserva era una sola formazione, e quando la guardia usciva dopo la distruzione del corpo: il cancello dei traguardi ha rifiutato `prese_senza_battaglia` (da 30 a 88 per profilo, fascia 49). Ora il governo contrattacca con almeno due unità in armi, l'ultimo gruppo armato non lascia il campo, la riserva comincia in due formazioni: fra 0 e 2.

**Difetti che si sentono, trovati dalle partite con VoiceOver, tutti corretti e riprovati.**
- «Il territorio … è tuo.» era un annuncio a sé: sull'iPhone si è sentito prima dell'annuncio dell'inverno, sull'iPad dopo le notizie. Ora sta in testa all'annuncio dell'inverno (`61f86a5`; riascoltato sull'iPad, due inverni).
- L'avviso dello scarto e la dichiarazione del blocco li faceva soltanto il comando «Chiudi la giornata»: chi chiudeva le giornate dando gli ordini non li sentiva, e alla quindicesima giornata il pannello del gruppo si apriva con la sola voce di chiusura. La prova ospitata di prima chiudeva col comando, e non lo vedeva. Corretto (`d70f26d`) e riascoltato: tre avvisi e il blocco in coda a «Giornata conclusa».
- La riga di una formazione annientata restava in patria col testo di prima («Lince», caduta sulla selva, si leggeva intera): col mondo il corpo della patria non si rifaceva più a fronte concluso. Corretto (`853badd`); è un difetto dello schermo, lo stato del regno era giusto. Non riascoltato con VoiceOver: lo prova `CompletamentoDellaCampagnaTest`.

**Un errore della sessione.** Il collaudo completo è stato lanciato alle 00:48 mentre giravano due partite: carico medio 39 su 15 processori. Sull'iPad il pilota non è riuscito a portare il fuoco su «Prosegui alla schermata 3 di 4», appena sotto la finestra, e il tester — che allora non controllava la data — ha creduto di essere in primavera: quella partita vale fino alla seconda schermata del primo inverno (`tester/ipad/senza-guardia-sulla-pianura-lunga-ferma-al-primo-inverno/NOTA.txt`) ed è stata rigiocata intera. Il collaudo è stato fermato; pilota e tester sono stati resi più robusti; la regola è in `memoria-infrastruttura.md`. Lo stesso lanciatore, modificato mentre una partita girava, ha dato a quella partita un errore di sintassi a consegna già fatta.

**Cancelli e prove nuove visti rifiutare** (`Incarichi/38-2026-12-29-prodotti/cancelli-visti-fallire/`, più `collaudo/pacchetto-prima-corsa-fallimenti.txt`): le impronte dei Contenuti; i due cancelli di `ConfiniTest` (annuncio prima dello spostamento del fuoco, elenco delle schermate col pannello); il governo che contrattacca con una sola unità e l'ultimo gruppo che esce; i traguardi con le dichiarazioni di prima e tre traguardi nuovi guastati; l'avviso e il blocco con la giornata chiusa dall'ordine; la patria con la riga di chi è caduto. I cinque invarianti nuovi della sonda hanno ciascuno il proprio mutante (`MondoNelBancoTest`).

## Le decisioni prese da soli

Stanno in RDA-214–220 col motivo. Quelle che non discendono dal progetto d'insieme: il possesso cambia in un momento solo, all'inizio dell'inverno; un fronte si apre alla giornata più avanzata raggiunta; il giocatore non tiene presidi e difende chiamando; il caricatore non rifiuta più, col mondo, un territorio senza formazioni armate; nessun profilo impone la guardia in difesa, che misurata non aiuta; lo scarto fra i fronti della build 37 è varietà voluta, e lo sorveglia lo specchio dai due capi sulle cinque mappe; «fronte» al posto di «campagna» nei testi di ciò che è di un fronte; lo scostamento S36i (l'anno senza fronti dopo un esercito annientato) è dichiarato e non corretto in questo incarico, perché cambia una regola del regno e sposta tutte le fasce.

## Il bilanciamento

Linea di base nuova al commit `1fd5b57`: 14 100 corse, 120 899 anni, nessuna violazione, nessuna corsa ferma, 294 s di corse con sei processori (`scripts/bilanciamento.py base`); i quattro difetti noti ritrovati (`ritrova`). Dati grezzi versionati, 25 MB. Campagne vinte e perse, per cento, dalla linea di base della build 37 a questa: metodico da 83,5 e 1,1 a 63,4 e 23,1; principiante da 64,6 e 26,7 a 44,7 e 51,1; il resto in `Fondamenta/progetto-d-insieme.md` §11 e in `prodotti/bilanciamento/confronto-con-la-linea-di-base-della-build-37.md`. Il metodico vince il regno entro dieci anni in 89 corse su cento, all'ottavo anno di mediana.

Traguardi (`scripts/bilanciamento.py traguardi`): 31 letti, 19 raggiunti, 12 da raggiungere, nessun rifiuto. Non raggiunti e passati col motivo: giornate di guerra (40 su 45), mediana delle campagne decise (22 su 30), guardia che paga, difesa di un territorio che paga, sconfitte del principiante (51,1 su 50), un anno su dieci al più senza combattere (17,0 il metodico), difensore attaccato, peso delle notizie (5,7 punti su 10).

## Le partite con VoiceOver

Sei, su «WarSense iPhone Air · 2» e «WarSense iPad Pro 13 · 2» (iOS 27.2), col tester rifatto per il mondo; diari, sintesi e schermate in `Incarichi/38-2026-12-29-prodotti/tester/`, riepilogo in `riepilogo.txt`.

| partita | apparecchio, build del commit | che cosa ha giocato | durata |
|---|---|---|---|
| assalto sul guado e un altro fronte dopo | iPhone, `5bca714` | anno 1: guado vinto in 16 giornate, istmo aperto alla giornata 17 e perduto alla 30; inverno; anno 2: il gioco rifiuta di aprire un fronte, «nessun gruppo armato da mandare» (S36i) | 2 953 s |
| senza guardia sulla pianura lunga, facile | iPad, `228f187` | due anni interi: pianura lunga vinta in 20 giornate, difficoltà cambiata d'inverno, selva vinta in 22, secondo inverno, terza primavera; nessun blocco | 4 280 s |
| la stessa, ferma al primo inverno | iPad, `5bca714` | vale fino alla seconda schermata del primo inverno (errore della sessione, sopra) | 2 334 s |
| due fronti insieme, guado e istmo | iPhone, `228f187` | secondo fronte giocato fino al blocco alla giornata 15, guado vinto alla 22, rientro nell'istmo; fermata lì da chi la conduceva | 2 488 s |
| due fronti insieme, fino al blocco | iPhone, `d70f26d` | conferma della correzione: tre avvisi e il blocco | 436 s |
| chiamata dalla patria sul guado | iPhone, `d70f26d` | la chiamata, il viaggio, l'arrivo alla sesta giornata | 510 s |

**Ciò che si sente di nuovo rispetto alla build 37.** «Nuovo regno» apre «Con quale difficoltà?», tre voci che dicono ciò che fanno. La patria dice «Nessun territorio preso: hai la sola patria» e «Difficoltà media». «Campagne» porta alla schermata nuova: «Campagna contro il regno avversario. Nessun fronte aperto», i fronti dell'anno, «Apri un fronte», i cinque territori («Il territorio della selva è dell'avversario, e lo comanda Odran, intraprendente. Rendita: … Non lo puoi ancora attaccare: prima va preso il territorio del guado, il territorio dell'istmo o il territorio della pianura lunga»). La scelta «Contro quale territorio?» dice per ogni voce la mappa, l'ufficiale e, dal secondo anno, la notizia; preso un confine offre la selva. La dichiarazione di conclusione dice «Fronte concluso», l'esito, e «Il territorio del guado è tuo dall'inverno, con la sua rendita» oppure «Il territorio dell'istmo resta all'avversario»; il congedo è «Torna alle campagne». Il secondo fronte dello stesso anno si apre con «Giorno 17». L'inverno comincia con «Il territorio della pianura lunga è tuo. Comincia l'inverno dell'anno 1. Entrate: monete di bronzo 265, …» (200 della patria, 45 del territorio, 20 di una battaglia vinta), e al secondo inverno 320; le notizie non nominano più i territori presi. Con due fronti: «Questo fronte è avanti di 11 giornate sul fronte della pianura lunga: a 14 si blocca», e alla quindicesima «Fronte bloccato: è avanti di 14 giornate sul fronte della pianura lunga, che è rimasto indietro. Porta avanti quello, e questo si sblocca». La chiamata: «Corvo è chiamato sul fronte del guado: arriva al quartier generale fra 5 giornate.», poi «In viaggio dalla patria: Corvo, che vi arriva al giorno 6» nelle campagne e nell'informazione di stato, e «Corvo è arrivato dalla patria in riga 8, casella 6». Le notizie d'inverno e di primavera si sono sentite a ogni arrivo: 5 volte su 5 sull'iPhone, 10 su 10 nei due inverni dell'iPad (conti dei diari).

**Non verificato con VoiceOver.** Il contrattacco e la sua difesa: nessuna partita ne ha incontrato uno (il metodico delle corse ne incontra 24 ogni cento anni); li provano `MondoNellInterfacciaTest` (l'annuncio di primavera, la mappa vuota, la chiamata, l'arrivo delle due parti) e le corse. Il territorio preso senza difesa: nelle corse non si presenta, lo prova la stessa classe. La capitale e il regno vinto: fuori dalla portata di due anni; li provano `MondoDelRegnoTest` e le corse. Le tre correzioni fatte dopo le partite sono riascoltate, salvo le righe delle forze in patria e il pannello del fronte bloccato, che hanno la sola prova ospitata. Sull'iPad, nella lettura di ogni schermata, VoiceOver dice in coda «Ridimensiona WarSense, in basso a destra»: è il comando della finestra di iPadOS 27, non un elemento del gioco.

## Verifiche e build

**Collaudo completo** (`./scripts/collaudo-completo.sh`, sul commit `853badd`, dalle 02:11 alle 02:22, a macchina libera): tutto verde. I cinque cancelli d'ingresso passano (simboli, impronte, VoiceOver spento, deleghe su 21 documenti, traguardi). Pacchetto: 824 prove passate, 6 saltate, nessuna fallita (contate sulle righe «Test Case … passed» dell'uscita). Ospitate e d'interfaccia: 191 eseguite e passate, 174 di `WarSenseTest` e 17 di `WarSenseUITest` (xcresulttool, dal collaudo). Uscita in `prodotti/collaudo/collaudo-completo-finale.txt`. Dopo quel collaudo sono cambiati soltanto documenti, note e prodotti; lo script di caricamento lo ha rieseguito sul commit della build, con gli stessi conti.

**Corsa delle sessioni complete** (`scripts/esegui-sessioni-complete.sh`, dalle 02:22 alle 02:47): successo, 144 sessioni di campagna per l'interfaccia e la corsa headless con 32 di battaglia (`prodotti/collaudo/sessioni-complete.txt`, `sessioni-complete-esito.json`).

**Caricamento** (`./scripts/carica-testflight.sh`, da `principale`). Rifiutato due volte dal cancello dei documenti consegnati, a ragione: `note-di-rilascio.txt` era più vecchia dell'ultimo commit che ha toccato il codice (le tre correzioni nate dalle partite erano venute dopo), e la nota per il titolare portava due numeri senza provenienza, una data e un numero di build. Rilette e corrette (`6614350`, `1ea22fd`); le due uscite sono in `prodotti/collaudo/caricamento-rifiutato-*.txt`. Al terzo lancio (02:59–03:24): numero di build 38, il massimo dell'account più uno; collaudo interno verde; archivio, esportazione firmata, «UPLOAD SUCCEEDED with no errors» alle 03:18; nota allegata; riga scritta in `build-caricate.md`. Nessun certificato né profilo toccato.

**App Store Connect** (`scripts/asc_api.py`, `scripts/controlla-build.py`; `prodotti/collaudo/app-store-connect.txt`): build 38 caricata il 30 dicembre alle 02:20:53 UTC, stato VALID, non scaduta, treno 1.1.0, che è il più alto; `internalBuildState` IN_BETA_TESTING; gruppo «WarLab» interno con accesso a tutte le build; nota in italiano di 3 541 caratteri, uguale a `note-di-rilascio.txt`; registro e App Store Connect concordano su 38 build. La corsa dell'integrazione continua su questo commit non è stata attesa.

**Le versioni.** Valori 0.21.0: cambiano regole che incidono su una partita in corso (rendita dei territori, premio di campagna a zero, contrattacco, riserva in due formazioni); la 0.20.0 resta fra le compatibili per battaglie e campagne di prova. Schema del giornale del regno 5: un regno della build 37 si dichiara di un formato precedente e non si apre (RDA-218; `SalvataggioRegnoSchema4Test`). Schemi di battaglia e di campagna fermi a 2 e 9: i campi nuovi sono facoltativi e omessi quando nulli. Testi 0.1.1, fermi per regola. Versione di marketing non toccata.

**La macchina.** macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4, simulatori iOS 27.2. Sulla macchina girava un altro progetto con un suo simulatore acceso: non è stato toccato.

## Fatto senza che fosse chiesto

- Il riallineamento dei documenti 01, 02, 03 e 05 nei punti del mondo, e `valori-provvisori.md` (lo chiedeva S35g al cantiere 2).
- La correzione del pilota (`fuoco_percorso`, la terza pronuncia uguale), `TESTER_PROCESSI` nel lanciatore, due modi brevi del tester (`fino_al_blocco`, `chiama_e_ferma`), `WARSENSE_PROCESSORI` per le corse.
- `Incarichi/38-2026-12-29-prodotti/tester/sintesi.py`, che fa sintesi e riepilogo dai diari.
- L'oro del regno e il campione della fondazione rigenerati.

## Chiesto e non fatto

- Le mosse dell'ufficiale dette col loro senso e la sua presentazione prima di ogni battaglia: non costruite (S36b). C'è l'ufficiale nella scelta del territorio, nei territori e nelle notizie.
- I traguardi del cantiere elencati sopra come non raggiunti.
- Partite di due anni: una sola è di due anni interi (iPad); quella dell'iPhone ha un anno di guerra e il rifiuto del secondo. Nessuna partita su tre anni.
- Il contrattacco ascoltato con VoiceOver.
- Non costruiti, e dichiarati: il passaggio da un fronte all'altro col rotore (S36g), il fronte aperto con le sole reclute (S36i), le voci d'avvio rinominate (S36a).

## I tempi

- Compilazione: il pacchetto con le sue prove cinque minuti (`swift test`); il pilota delle partite 9–11 secondi, incrementale; una classe di prove ospitate fra uno e due minuti per giro, compilazione compresa.
- Collaudo: il completo undici minuti (02:11–02:22); le sessioni complete venticinque (02:22–02:47).
- Bilanciamento: 294 secondi di corse per la linea di base con sei processori; sette corse intere del piano nella sessione, più due linee di base (la prima rifatta dopo la correzione del contrattacco).
- Simulatore: sei partite con VoiceOver, 13 001 secondi di gioco in tutto (`tempi.txt` di ciascuna), più da 25 a 58 secondi d'avvio e da 21 a 39 di chiusura; le corse di S35j sono in `prodotti/s35j/`.
- Caricamento: venticinque minuti il lancio riuscito, di cui undici di collaudo, sette fra archivio, esportazione e invio, cinque d'attesa dell'elaborazione; i due lanci rifiutati tre minuti e mezzo e quattro.
- Esplorazione: nessuna sessione d'esplorazione oltre le partite del tester.
- La sessione: dalle 19:50 del 29 dicembre alle 03:30 del 30, con l'interruzione per il limite d'uso fra le 22:30 e le 23:40.
