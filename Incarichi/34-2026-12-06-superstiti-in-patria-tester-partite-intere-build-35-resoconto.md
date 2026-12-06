# Incarico 34 — resoconto

`P/` sta per `Incarichi/34-2026-12-06-prodotti/`. Ramo di lavoro `incarico-34`, partito da `principale` a `93d7b19`.

<!-- STESURA IN CORSO: le sezioni segnate «IN CORSO» si completano a fine sessione. -->

## In testa

IN CORSO

## Lo stato di partenza

`git rev-parse principale origin/principale`: `93d7b19` entrambi; `git status`: albero pulito; un solo ramo remoto (`origin/principale`). Valori 0.17.0 con la 0.16.0 fra le compatibili, testi 0.1.1 (`Codice/Sources/Contenuti/*/manifest.json`); schemi 2, 9, 3 (`schemaCorrente` in `Codice/Sources/Sessione/Giornale.swift`); ultimo RDA 199, ultimo scostamento S31r. Tutto come l'incarico lo dichiara.

## Le versioni della macchina

macOS 27.0.1 (26A434), Xcode 27.2 (27B52), Swift 6.4.2 (`sw_vers`, `xcodebuild -version`, `swift --version`); runtime dei simulatori iOS 27.0 (24A434) (`xcrun simctl list runtimes`). Simulatori di WarSense usati: «WarSense iPhone Air» C86CB490… per il collaudo; «WarSense iPhone Air · 2» 76DF33B6… e «WarSense iPad Pro 13 · 2» 8D3583DB… per il tester e la misura degli annunci; «WarSense iPhone Air · 3» per i salvataggi dal vivo. Durante il tester erano accesi anche tre simulatori di un altro progetto («SR-s186», «SR-s238», «SR-s240», iPhone 15, iOS 27; `xcrun simctl list devices`), non toccati: cinque simulatori in tutto.

## Per ogni parte: il commit e la prova

| parte | commit | prove e cancelli |
|---|---|---|
| Prima — i superstiti che tornano in patria | `6c69b1c` (prima stesura), `dbfeabe` (regola definitiva con le correzioni), `babcb48` (la chiave del banco) | `AssettiInBattagliaTest` (tre prove `01_4_10_2`), `SuperstitiInPatriaTest` (sette), `TraduttoreCampagnaTest.test_incarico_34_…`, `TraduttoreRegnoTest.test_incarico_34_…`, `InvariantiCampagnaTest` (la conservazione che conta i rientrati, coi due mutanti), `BancoRegnoTest.test_incarico_34_…` (l'invariante `rientrati_non_accolti`, tre mutanti), `CompatibilitaGiornaleTest` (righe 46 e 47 dei campioni), `PassaggioBattagliaInterfacciaTest` (ospitata); viste fallire: `P/cancelli-visti-fallire/superstiti-in-patria-prima-della-regola.txt`; misure in `P/misure/` |
| Prima — le decisioni sulla quota e sulla presa | `6c69b1c` | RDA-198, nessun valore cambiato |
| Seconda — il tester sulle partite intere | `dbfeabe` (tester adattato), `0f6d7ed`, `babcb48` (tester corretto e preparazione) | `P/tester/`: diari, `sintesi-due-anni.txt` |
| Terza — la durata degli annunci delle notizie | `561174e` (strumento), `b4af3c8`, `431a86d` (misure e correzioni) | `P/annunci/tabella.txt`, dati grezzi in `P/annunci/misure-grezze/` |
| Terza — i salvataggi dal vivo | `561174e` (strumento), `21eb1d2` (esito) | `P/salvataggi-build-34/`: 13 controlli su 13 |
| Quarta — le correzioni | `dbfeabe`, `0f6d7ed`, `b4af3c8`, `431a86d`, `babcb48` | `CodaAnnunciTest.test_02_5_5_1_…`, `TraduttoreNotizieTest`, `SuperstitiInPatriaTest`; viste fallire in `P/cancelli-visti-fallire/` |
| Versioni, note, build 35 | `561174e`, `21eb1d2`, il commit finale | RDA-200; `SalvataggiBuild33Test.test_incarico_34_alla_build_35_…`; `scripts/controlla-note.py` |

## Una riga per modifica

- `bc70794` — `Incarichi/34-2026-12-06-superstiti-in-patria-tester-partite-intere-build-35-incarico.md`, `Incarichi/README.md`
- `6c69b1c` — `Applicazione/ProveOspitate/PassaggioBattagliaInterfacciaTest.swift`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.stringsdict`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Contenuti/Valori/manifest.json`, `Codice/Sources/Motore/ComandiCampagna.swift`, `Codice/Sources/Motore/ForzeDelRegno.swift`, `Codice/Sources/Motore/ImprontaCampagna.swift`, `Codice/Sources/Motore/ImprontaRegno.swift`, `Codice/Sources/Motore/MotoreCampagna.swift`, `Codice/Sources/Motore/MotoreRegno.swift`, `Codice/Sources/Motore/PonteCampagnaBattaglia.swift`, `Codice/Sources/Motore/PonteRegnoCampagna.swift`, `Codice/Sources/Motore/StatoCampagna.swift`, `Codice/Sources/Motore/StatoRegno.swift`, `Codice/Sources/Segnali/SignificatiCampagna.swift`, `Codice/Sources/Segnali/SignificatiRegno.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Sources/Verifica/InvariantiCampagna.swift`, `Codice/Tests/MotoreTest/AssettiInBattagliaTest.swift`, `Codice/Tests/MotoreTest/SuperstitiInPatriaTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreCampagnaTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreRegnoSecondaTappaTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreRegnoTest.swift`, `Codice/Tests/SessioneTest/CampioniGiornale/campioni.jsonl`, `Codice/Tests/SessioneTest/CompatibilitaGiornaleTest.swift`, `Codice/Tests/SessioneTest/SalvataggiBuild33Test.swift`, `Codice/Tests/VerificaTest/BancoRegnoTest.swift`, `Codice/Tests/VerificaTest/InvariantiCampagnaTest.swift`, `Fondamenta/01-progetto-del-gioco.md`, `Fondamenta/02-accessibilita.md`, `Fondamenta/03-dati.md`, `Fondamenta/05-architettura-tecnica.md`, `Fondamenta/matrice-di-copertura.md`, `Fondamenta/registro-decisioni-architetturali.md`, `P/cancelli-visti-fallire/superstiti-in-patria-prima-della-regola.txt`, `registro-scostamenti.md`
- `dbfeabe` — `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Dati/ValoriRegno.swift`, `Codice/Sources/Motore/ForzeDelRegno.swift`, `Codice/Sources/Motore/PonteRegnoCampagna.swift`, `Codice/Sources/Sessione/SessioneRegno.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Tests/MotoreTest/SuperstitiInPatriaTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreRegnoTest.swift`, `Codice/Tests/VerificaTest/BancoRegnoTest.swift`, `Fondamenta/01-progetto-del-gioco.md`, `Fondamenta/02-accessibilita.md`, `Fondamenta/03-dati.md`, `Fondamenta/05-architettura-tecnica.md`, `Fondamenta/matrice-di-copertura.md`, `Fondamenta/registro-decisioni-architetturali.md`, `P/cancelli-visti-fallire/battaglie-senza-un-colpo-prima-della-correzione.txt`, `P/cancelli-visti-fallire/formazione-avversaria-in-patria-prima-della-correzione.txt`, `P/misure/1-prima-stesura-della-regola/`, `P/misure/2-seconda-stesura/`, `P/misure/3-regola-definitiva/`, `P/misure/confronta.py`, `P/misure/confronto.txt`, `P/misure/laboratorio.txt`, `P/tester/corri.sh`, `scripts/tester.py`
- `561174e` — `Fondamenta/registro-decisioni-architetturali.md`, `Incarichi/34-2026-12-06-superstiti-in-patria-tester-partite-intere-build-35-resoconto.md`, `nota-per-il-titolare-superstiti-in-patria.md`, `P/annunci/corri.sh`, `P/annunci/misura-annunci.py`, `P/annunci/Registro.swift`, `P/annunci/strumenta.sh`, `P/annunci/voce.py`, `P/README.md`, `P/salvataggi-build-34/corri.sh`, `P/salvataggi-build-34/salvataggi-build-34.py`
- `0f6d7ed` — `Codice/Sources/Segnali/CodaAnnunci.swift`, `Codice/Sources/Segnali/PuntoSegnali.swift`, `Codice/Tests/SegnaliTest/CodaAnnunciTest.swift`, `P/cancelli-visti-fallire/notizie-dietro-l-annuncio-lungo-mutante.txt`, `scripts/tester.py`
- `b4af3c8` — `Applicazione/ProveOspitate/InvernoDegliAvversariInterfacciaTest.swift`, `Applicazione/ProveOspitate/PatriaTest.swift`, `Applicazione/ProveOspitate/SecondaTappaDelRegnoTest.swift`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Segnali/SignificatiRegno.swift`, `Codice/Tests/SegnaliTest/TraduttoreNotizieTest.swift`, `Fondamenta/02-accessibilita.md`, `P/annunci/corri.sh`, `P/annunci/misure-grezze/`, `P/annunci/tabella.py`, `P/cancelli-visti-fallire/annuncio-delle-notizie-accorciato-prima.txt`, `P/tester/ipad/`, `P/tester/iphone/`, `P/tester/sintesi-due-anni.txt`, `P/tester/sintesi.py`
- `431a86d` — `Codice/Sources/Segnali/CodaAnnunci.swift`, `Codice/Sources/Segnali/PuntoSegnali.swift`, `Codice/Tests/SegnaliTest/CodaAnnunciTest.swift`, `Fondamenta/registro-decisioni-architetturali.md`, `P/annunci/misure-grezze/`, `P/annunci/tabella.txt`, `P/cancelli-visti-fallire/notizie-dietro-l-annuncio-lungo-seconda-stesura.txt`
- `21eb1d2` — `nota-per-il-titolare-superstiti-in-patria.md`, `note-di-rilascio.txt`, `P/salvataggi-build-34/compilazione-dell-app-nuova.txt`, `P/salvataggi-build-34/diario.jsonl`, `P/salvataggi-build-34/stato-scritto.json`, `P/salvataggi-build-34/tempi.txt`, `P/salvataggi-build-34/uscita-rileggi.txt`, `P/salvataggi-build-34/uscita-scrivi.txt`
- `babcb48` — `Codice/Sources/Verifica/BancoRegno.swift`, `P/tester/corri.sh`, `P/tester/ipad/`, `P/tester/iphone/`, `scripts/tester.py`
- il commit che porta questo resoconto nella sua forma finale — vedi «In testa»

## La prima parte: i superstiti che tornano in patria

La regola è scritta come decisa (01 §4.10.2, 02 §6.5.7). La scelta di come gli uomini si ricompongono nel regno è in 01 §4.10.2.1 e in RDA-194: ogni reparto entra nel totale della propria specie nella formazione armata rientrata dalla stessa campagna che ne ha di più; i reparti senza la loro specie restano una formazione propria col nome di prima, tenuta in patria. Il gruppo che lascia la mappa annuncia «Corvo esce dalla battaglia con 3 atomi, che non bastano a formare uno sciame, e rientra in patria» (l'avversario: «… e rientra nel suo regno»); la dichiarazione di conclusione e il registro della patria dicono chi accoglie gli uomini.

### Le misure (`StrumentoVerifica`; tabella `P/misure/confronto.txt`, prodotta da `P/misure/confronta.py` sui dati grezzi)

La base è la build 34: rieseguito il binario compilato da `93d7b19`, i dati grezzi del banco del regno e della frequenza, coi due tattici, sono identici byte per byte a quelli dello stadio 4 dell'incarico 33 (`cmp`). Banco del regno: 200 partite di cinque anni per condotta (mille anni); frequenza: 200 partite per mappa e condotta, 730 giornate.

| stadio | tattico | competente: battaglie senza un colpo | prudente | mirata | uscite per stallo, partite ferme, anni con violazioni |
|---|---|---|---|---|---|
| build 34 | di serie | 14 | 0 | 0 | 0, 0, 0 |
| prima stesura (`6c69b1c`) | di serie | 65 | 0 | 33 | 0, 0, 0 |
| regola definitiva (`dbfeabe`) | di serie | 13 | 0 | 0 | 0, 0, 0 |
| build 34 | pari | 12 | 0 | 0 | 0, 0, 0 |
| prima stesura | pari | 46 | 14 | 14 | 0, 0, 0 |
| regola definitiva | pari | 10 | 0 | 0 | 0, 0, 0 |

Alla misura della frequenza i dati grezzi della regola definitiva, e delle due stesure intermedie, sono identici byte per byte a quelli della build 34 coi due tattici (`cmp`; `confronto.txt`, prime righe): le campagne di prova non hanno un regno, e le battaglie senza un colpo restano due sulla mappa media e due sulla piccola con la condotta competente, col tattico di serie.

Gli uomini rientrati nella primavera seguente (banco del regno, regola definitiva, tattico di serie; colonne di `confronto.txt`): competente 418 gruppi in 439 anni su mille, 738 atomi, 738 fra le forze nella primavera seguente; prudente 1148 gruppi, 2056 atomi, 2056; mirata 436 gruppi, 893 atomi, 893. Col tattico pari: 147 su 147, 217 su 217, 107 su 107 atomi. I gruppi avversari rientrati nel loro regno: 301, 604 e 265 (tattico di serie). Le campagne della condotta competente: vinte 215 e perse 243 (erano 222 e 238); prudente 385 e 1 (379 e 0); mirata 854 e 0 (855 e 0).

### Il difetto della prima stesura, trovato dalla misura

Con la prima stesura le battaglie senza un colpo salivano (tabella qui sopra). Le copie di laboratorio, ciascuna con una sola modifica (`P/misure/laboratorio.txt`), hanno separato due cause. Senza la divisione nella condotta del banco, la build 34 non ha battaglie senza un colpo e la prima stesura ne ha 3, 0, 33 (di serie) e 2, 14, 14 (pari): la divisione, che stacca il primo reparto, lasciava nel gruppo il reparto minuscolo rientrato, che da solo non forma uno sciame. Togliendo anche la formazione propria nata quando dalla campagna non rientrava alcuna formazione armata, zero ovunque: quella formazione l'anno dopo scendeva sul fronte senza uno sciame. Le correzioni (`dbfeabe`): l'ingresso nel totale della specie, e la formazione propria tenuta in patria. Una seconda stesura conservava ancora 64 e 35 battaglie senza un colpo: il ritorno al regno avversario ricreava le formazioni senza il segno «in patria» (`ForzeDelRegno.dopoLaCampagnaAvversaria`), e la formazione avversaria senza uno sciame tornava a presidiare il fronte; e il reparto senza la sua specie, messo a sé nella formazione più numerosa, restava staccabile dalla divisione. Con le due cose corrette, la regola definitiva. Il conto «in primavera» del banco cercava ancora il reparto a sé, che dopo l'ingresso nel totale non esiste più (la seconda stesura ne dava 617 su 753): ora conta per specie.

## La seconda parte: il tester sulle partite intere

IN CORSO

### Ciò che il tester ha sentito delle notizie, per livello

Dai diari dei due anni (`P/tester/*/due-anni/diario-piccola.jsonl`, righe `notizie`): la frase com'è stata pronunciata, letta dagli appunti del simulatore sull'iPhone; quando l'annuncio non si è sentito — alla prima schermata e in primavera, prima della correzione di RDA-201 — la riga che la patria mostrava. Sull'iPad le pronunce intere non sono arrivate dagli appunti (sotto, «Che cosa è successo», punto 9): del suo annuncio il diario ha i primi 64 caratteri, uguali a quelli dell'iPhone, e le frasi qui sotto sono le sue righe. Il livello «per notizie molto precise» non è comparso: richiede la presa del quartier generale avversario o molti punti, che due anni senza battaglie non danno.

## per voci corse: 3 frasi diverse
- «Sul fronte dell'istmo, per voci corse: l'avversario ha fra 32 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 1, schermata 2, sentita; iphone, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 2, sentita; ipad, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); ipad, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per voci corse: l'avversario ha fra 16 e 32 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 1, schermata 2, sentita; ipad, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per voci corse: l'avversario ha fra 32 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 2, sentita; ipad, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito))
## per notizie incerte: 3 frasi diverse
- «Sul fronte dell'istmo, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 3, sentita; iphone, anno 1, schermata 4, sentita; iphone, anno 2, schermata 3, sentita; iphone, anno 2, schermata 4, sentita)
- «Sul fronte della pianura lunga, per notizie incerte: l'avversario ha fra 24 e 36 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 3, sentita; iphone, anno 1, schermata 4, sentita)
- «Sul fronte della pianura lunga, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 2, schermata 3, sentita; iphone, anno 2, schermata 4, sentita)
## per notizie attendibili: 5 frasi diverse
- «Sul fronte del guado, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); ipad, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte del guado, per notizie attendibili: l'avversario ha fra 40 e 48 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 1, schermata 2, sentita; iphone, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 2, sentita; ipad, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte dell'istmo, per notizie attendibili: l'avversario ha fra 32 e 40 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 2, primavera, riga in patria (l'annuncio non si è sentito); iphone, anno 3, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 2, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 3, primavera, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 2, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 2, primavera, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 40 e 48 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 3, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 3, primavera, riga in patria (l'annuncio non si è sentito))
## per notizie precise: 1 frasi diverse
- «Sul fronte del guado, per notizie precise: l'avversario ha fra 36 e 42 atomi in armi, comprese le leve per la primavera; le formazioni armate sono 1 o 2» (iphone, anno 1, schermata 3, sentita; iphone, anno 1, schermata 4, sentita; iphone, anno 2, primavera, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 3, sentita; iphone, anno 2, schermata 4, sentita; iphone, anno 3, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 2, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 3, primavera, riga in patria (l'annuncio non si è sentito))
## per notizie molto precise: 0 frasi diverse

## La terza parte

### La durata degli annunci delle notizie

Strumento: `P/annunci/misura-annunci.py`, quello dell'incarico 32 coi blocchi nuovi `notizie` e `notizie_veloce` (un regno nuovo, l'inverno senza campagna, le quattro schermate e la primavera; poi lo stesso con la voce al novanta per cento), sulla copia strumentata (`strumenta.sh`, che aggiunge il solo registro), sul secondo iPhone e sul secondo iPad insieme, con due soli simulatori accesi. Dati grezzi: `P/annunci/misure-grezze/{iphone,ipad}-{prima,dopo-prima-stesura,dopo}.jsonl`; tabella: `P/annunci/tabella.txt` (`tabella.py`). «Detto per intero» è il criterio dell'incarico 32, tarato sulla voce normale; alla voce veloce vale la fine naturale della voce («intera»).

| apparecchio | versione | schermata | caratteri | priorità | voce, s | fine della voce |
|---|---|---|---|---|---|---|
| iPhone, iPad | prima | schermate 1–4 dell'inverno, voce normale | 383–398 | ordinaria | 25,28–26,54 | intera |
| iPhone, iPad | prima | primavera, voce normale | 521 | ordinaria | 0,0 | troncata |
| iPhone, iPad | prima | schermate 1–4, voce al 90 % | 383–398 | ordinaria | 7,24–7,63 | intera |
| iPhone, iPad | prima | primavera, voce al 90 % | 521 | ordinaria | 9,56–9,58 | intera |
| iPhone, iPad | dopo | schermata 1, voce normale | 238 | alta | 17,72 e 18,02 | intera |
| iPhone, iPad | dopo | schermate 2–4, voce normale | 238–253 | ordinaria | 18,34–19,56 | intera |
| iPhone, iPad | dopo | primavera, voce normale | 376 | alta | 26,30 e 26,49 | intera |
| iPhone, iPad | dopo | schermate 1–4, voce al 90 % | 238–253 | alta (1), ordinaria (2–4) | 5,16–5,61 | intera |
| iPhone, iPad | dopo | primavera, voce al 90 % | 376 | alta | 7,54 | intera |

L'annuncio che precede, «Comincia l'inverno …» (175 caratteri) e «Comincia la primavera …» (141), esce a priorità alta e si sente per intero prima e dopo: 14,1–14,3 e 11,0–11,6 secondi a voce normale, 4,0–4,3 e 3,3 al novanta per cento. La voce normale dice 12–15 caratteri al secondo, la veloce 45–54 (colonna della tabella). Valutazione: l'annuncio di tre fronti era interrotto in primavera, e — nel tester — anche alla prima schermata; non per la lunghezza, ma per la priorità con cui usciva (RDA-201): corretto. Era lungo, venticinque secondi a voce normale, e un terzo erano ripetizioni: accorciato senza cambiare ciò che dice. Alla voce veloce lo si segue in cinque secondi e mezzo, sette e mezzo in primavera.

La misura «dopo, prima stesura» (`*-dopo-prima-stesura.jsonl`) ha smentito la prima forma della correzione: tutte le notizie intere, ma quelle di primavera uscite a priorità ordinaria; la conferma del fuoco alla comparsa della schermata (RDA-192) spostava la finestra. Corretta in `431a86d`, la misura «dopo» le dà alte.

### I salvataggi dal vivo

`P/salvataggi-build-34/` (`salvataggi-build-34.py`, copia di quello dell'incarico 32, e `corri.sh`), sul terzo iPhone. L'app della build 34 compilata da `08125a2` in una copia di laboratorio (30 s) ha scritto un regno a campagna aperta (giornale del regno di 2 righe, della campagna di 20), una campagna di prova (13 righe) e uno scontro (18 righe), tutti coi valori 0.17.0 (308 s). L'app di `431a86d` installata sopra, senza togliere quella vecchia (188 s): **13 controlli su 13**. L'avvio offre di riprendere il regno, la campagna e lo scontro; il regno si riapre in patria, le formazioni sono le stesse e dicono dove sono adesso, la campagna del regno è dov'era, offre il richiamo e chiude la giornata; la campagna di prova è dov'era, senza richiamo, e chiude la giornata; lo scontro è dov'era e chiude il turno; i giornali restano quelli scritti coi valori 0.17.0 e proseguono (campagna del regno da 20 a 26 righe, campagna di prova da 13 a 18, scontro da 18 a 27). Così lo vedrà chi aggiorna dalla build 34. Una dispersione avvenuta prima resta com'era: lo prova `AssettiInBattagliaTest.test_01_4_10_2_una_riga_della_build_34_senza_i_reparti_si_rigioca_com_era` (nel salvataggio dal vivo non ce n'erano).

## La quarta parte: le correzioni

1. **Le battaglie senza un colpo che la prima stesura della regola aumentava** (prima parte, misura): ingresso nel totale della specie; formazione propria tenuta in patria; segno «in patria» conservato dal regno avversario (`dbfeabe`). Viste fallire: `P/cancelli-visti-fallire/battaglie-senza-un-colpo-prima-della-correzione.txt`, `formazione-avversaria-in-patria-prima-della-correzione.txt`.
2. **Le notizie perse alla prima schermata dell'inverno e in primavera** (seconda parte, tester; terza parte, misura): priorità alta per l'annuncio accodato a finestra aperta, deciso all'ingresso (`0f6d7ed`, `431a86d`; RDA-201). Viste fallire: `notizie-dietro-l-annuncio-lungo-mutante.txt`, `notizie-dietro-l-annuncio-lungo-seconda-stesura.txt`.
3. **L'annuncio delle notizie troppo lungo** (terza parte): accorciato senza cambiare ciò che dice (`b4af3c8`). Vista fallire: `annuncio-delle-notizie-accorciato-prima.txt`.
4. **La chiave di testo nel banco del regno** che `ConfiniTest` rifiutava (collaudo, `babcb48`): una struttura.

