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

`scripts/tester.py`, adattato alla patria e alla build di oggi (`dbfeabe`: le righe «Resta in patria» e «Parte per il fronte», il riordino dal pannello del gruppo, il passo che spende tutto il turno, l'ascolto delle notizie a ogni schermata e in primavera, il rientro in patria dopo l'esito, i conteggi in coda al diario), lanciato da `P/tester/corri.sh` (un comando per apparecchio, sul secondo iPhone e sul secondo iPad, e sul terzo iPhone per l'ultima sessione), con VoiceOver acceso e l'app installata da zero. Ogni sessione ha la sua cartella `P/tester/<apparecchio>/<sessione>/`: `diario-piccola.jsonl` (ciò che il tester ha fatto e sentito), `esiti-della-sessione-del-pilota.jsonl`, `tester.log`, `tempi.txt`. Sintesi dei due anni: `P/tester/sintesi-due-anni.txt` (`P/tester/sintesi.py`).

| sessione | apparecchio | anni e campagne | battaglie, tutte fino alla fine | durata della partita (`tempi.txt`) |
|---|---|---|---|---|
| `due-anni` | iPhone 2, iPad 2 | due anni interi, dalla primavera dell'anno 1 a quella dell'anno 3; due campagne sul guado, interrotte dall'inverno dopo 90 giornate (la seconda contro il presidio rinforzato: 40–48 atomi annunciati, erano 24–32) | 0 | 4626 s e 4670 s |
| `presa` | iPhone 2, iPad 2 | una campagna, 40 giornate | 0 | 2013 s e 2021 s |
| `presa-preparata` | iPhone 2, iPad 2 | una campagna, conclusa in 15 giornate con la vittoria | 2 per apparecchio | 3400 s e 3409 s |
<!-- SESSIONI MIRATE -->

**Perché i due anni e la prima «presa» non hanno avuto battaglie.** Il tester perdeva di vista i propri gruppi arrivati in una casella dove stava anche una formazione avversaria non armata o di ricognizione: l'etichetta della casella comincia da quella, e il tester cercava il proprio gruppo soltanto in testa (`proprie_armate`). I gruppi restavano fermi accanto al quartier generale avversario fino all'inverno. Corretto in `babcb48`; la riprova sono le battaglie della sessione preparata. Non è un difetto del gioco: l'etichetta dice entrambe le formazioni, e chi ascolta sente il proprio gruppo.

**La preparazione, come fa chi tara** (`prepara_come_chi_tara` in `scripts/tester.py`, dichiarata nel diario alla riga `preparato_come_chi_tara` con i file scritti). L'app si chiude, il tester scrive nella cartella Documenti del simulatore (`Documents/Valori/scenari-campagna.json`, `regno.json`), l'app si riapre: è la via con cui si mettono a punto i valori. «vicino»: il presidio armato avversario del guado comincia in riga 3, casella 3, invece che sul quartier generale; «piccolo»: la prima formazione del regno, Corvo, ha quattro fanti leggeri invece di sei. Corvo comincia sul proprio quartier generale, fra Orso, Cervo e Lupo, e non ha mai avuto una casella in cui marciare: il pannello non offre la marcia (02 §9.5), e la formazione piccola non è andata in battaglia.

**Le battaglie della sessione preparata** (uguali sui due apparecchi: la stessa partita). Prima: Lupo (18 fanti leggeri e 8 pesanti) contro il presidio in riga 3, casella 3, vinta in 12 turni, «Vittoria: l'avversario si è ritirato», perdite 762 punti su 2920 impegnati, inflitte 2483; Lupo torna con 10 fanti leggeri e 7 pesanti. Seconda: Lupo contro ciò che restava del presidio, sul quartier generale avversario; il tester ha schierato un solo sciame (al secondo tentativo non ha trovato celle libere: le tre riserve sono rimaste fuori, «Riserve mai schierate: 3»), ha dichiarato la resa al turno 14, e la ritirata si è compiuta al turno 25: «Sconfitta: si è ritirato» — la frase senza soggetto corretta nella quarta parte —, perdite 300 su 300, inflitte 300. Il presidio è rimasto senza uomini e la campagna si è conclusa con la vittoria del giocatore: «Campagna conclusa: l'avversario non ha più gruppi armati. Hai vinto». L'esito della seconda battaglia non si è sentito: la conclusione supera i fatti del fronte non ancora pronunciati (05 §11.6, RDA-172), e la dichiarazione di conclusione dice com'è andata («Battaglie vinte: 1. Battaglie perse: 1»). Nessun gruppo è rientrato in patria: lo dice il giornale del regno scritto nel simulatore (`Documents/Partite/regno/giornale.jsonl` dell'iPhone 2, letto dopo la sessione: nell'esito della campagna non c'è `rientratiInPatria`, e fra i superstiti avversari ci sono soltanto la ricognizione e la formazione non armata). Il passo di tutto il turno non è nato: Falco, la cavalleria, non ha combattuto.

<!-- SESSIONI MIRATE, RACCONTO -->

### Dove si è bloccato, che cosa l'ha confuso

- Le notizie della prima schermata dell'inverno e della primavera non si sentivano, sui due apparecchi e nei due anni (6 annunci su 10 attesi): corretto (quarta parte, punto 2).
- «Sconfitta: si è ritirato», senza soggetto, nel resoconto della battaglia persa con la resa: corretto (quarta parte, punto 5).
- «Avviso!» a ogni apertura di un pannello sull'iPhone, 81 volte nei due anni: è la voce di VoiceOver per un avviso di sistema (il pannello è un `UIAlertController`), prima del titolo «Azioni per …». Non blocca; lo segnalo come rumore.
- Sull'iPad, all'apertura del riordino VoiceOver dice prima «Ridimensiona WarSense In basso a destra, Tocca due volte e tieni» e «Tastiera visibile», e all'apertura delle battaglie alterna «Tastiera nascosta» e «Tastiera visibile»: sono voci di iPadOS sulla finestra e sulla tastiera, non del gioco.
- Il pannello di Corvo, senza alcuna casella in cui marciare, non offre la marcia e non dice perché (02 §9.5: un'azione impossibile in ogni sua forma non compare). Chi gioca sente soltanto «Azioni per Corvo» e il congedo.
- Nella seconda battaglia il tester ha ripetuto per otto turni «Dichiara la resa», ormai oscurato dopo la resa: è il ciclo del tester; il gioco ha detto correttamente che il comando non era più disponibile.

### Ciò che il tester ha sentito delle notizie, per livello

Dai diari dei due anni (`P/tester/*/due-anni/diario-piccola.jsonl`, righe `notizie`): la frase com'è stata pronunciata, letta dagli appunti del simulatore sull'iPhone; quando l'annuncio non si è sentito — alla prima schermata e in primavera, prima della correzione di RDA-201 — la riga che la patria mostrava. Sull'iPad le pronunce intere non sono arrivate dagli appunti (sotto, «Che cosa è successo», punto 9): del suo annuncio il diario ha i primi 64 caratteri, uguali a quelli dell'iPhone, e le frasi qui sotto sono le sue righe. Il livello «per notizie molto precise» non è comparso: richiede la presa del quartier generale avversario o molti punti, che due anni senza battaglie non danno.

#### per voci corse: 3 frasi diverse
- «Sul fronte dell'istmo, per voci corse: l'avversario ha fra 32 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 1, schermata 2, sentita; iphone, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 2, sentita; ipad, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); ipad, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per voci corse: l'avversario ha fra 16 e 32 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 1, schermata 2, sentita; ipad, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per voci corse: l'avversario ha fra 32 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 2, sentita; ipad, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito))
#### per notizie incerte: 3 frasi diverse
- «Sul fronte dell'istmo, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 3, sentita; iphone, anno 1, schermata 4, sentita; iphone, anno 2, schermata 3, sentita; iphone, anno 2, schermata 4, sentita)
- «Sul fronte della pianura lunga, per notizie incerte: l'avversario ha fra 24 e 36 atomi in armi, comprese le leve per la primavera» (iphone, anno 1, schermata 3, sentita; iphone, anno 1, schermata 4, sentita)
- «Sul fronte della pianura lunga, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera» (iphone, anno 2, schermata 3, sentita; iphone, anno 2, schermata 4, sentita)
#### per notizie attendibili: 5 frasi diverse
- «Sul fronte del guado, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito); ipad, anno 1, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte del guado, per notizie attendibili: l'avversario ha fra 40 e 48 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 1, schermata 2, sentita; iphone, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 2, sentita; ipad, anno 2, schermata 1, riga in patria (l'annuncio non si è sentito))
- «Sul fronte dell'istmo, per notizie attendibili: l'avversario ha fra 32 e 40 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 2, primavera, riga in patria (l'annuncio non si è sentito); iphone, anno 3, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 2, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 3, primavera, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 2, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 2, primavera, riga in patria (l'annuncio non si è sentito))
- «Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 40 e 48 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (iphone, anno 3, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 3, primavera, riga in patria (l'annuncio non si è sentito))
#### per notizie precise: 1 frasi diverse
- «Sul fronte del guado, per notizie precise: l'avversario ha fra 36 e 42 atomi in armi, comprese le leve per la primavera; le formazioni armate sono 1 o 2» (iphone, anno 1, schermata 3, sentita; iphone, anno 1, schermata 4, sentita; iphone, anno 2, primavera, riga in patria (l'annuncio non si è sentito); iphone, anno 2, schermata 3, sentita; iphone, anno 2, schermata 4, sentita; iphone, anno 3, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 2, primavera, riga in patria (l'annuncio non si è sentito); ipad, anno 3, primavera, riga in patria (l'annuncio non si è sentito))
#### per notizie molto precise: 0 frasi diverse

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
5. **«Sconfitta: si è ritirato»**, una frase senza soggetto (seconda parte, tester): «Sconfitta: le tue forze si sono ritirate», «… sono state annientate» (`7287f10`). Vista fallire: `P/cancelli-visti-fallire/resoconto-della-sconfitta-senza-soggetto-prima.txt`; la prova è `AnnunciEFuocoTest.test_01_15_3_1_la_sconfitta_dice_chi_si_e_ritirato`, ospitata.

## La build 35

- **Valori 0.18.0**, con la 0.17.0 fra le compatibili (RDA-200): la regola dei superstiti cambia l'esito di una battaglia di una campagna in corso, e una partita salvata con la build 34 prosegue con la regola nuova (regola 5). Le righe già scritte con la 0.17.0 si rigiocano com'erano: lo provano `AssettiInBattagliaTest.test_01_4_10_2_una_riga_della_build_34_senza_i_reparti_si_rigioca_com_era` e i salvataggi dal vivo (terza parte).
- **Testi 0.1.1**, fermi come vuole la regola; le impronte rigenerate con `scripts/rigenera-impronte.py` a ogni modifica dei Contenuti.
- **Schemi: scontro 2, campagna 9, regno 3, invariati.** I campi nuovi (`rientratiGiocatore`, `rientratiAvversario`, `rientratiInPatria`, il fatto `superstitiRientrati` del registro e della patria) sono facoltativi e si scrivono soltanto quando ci sono: una riga della build 34 si legge senza conversione (`CompatibilitaGiornaleTest`, righe 46 e 47 dei campioni; i salvataggi dal vivo), e una riga senza rientri è byte per byte quella di prima.
- **Versione di marketing** invariata (nessuna richiesta del titolare); **numero di build** dato da `scripts/carica-testflight.sh`.
- Collaudo completo sul commit della build (`7287f10`, poi `c5c83f3` che aggiunge soltanto prodotti, resoconto e lo script del tester): tutto verde, 174 prove ospitate e d'interfaccia su 174, pacchetto verde (`P/collaudo/collaudo-completo.txt`); corsa delle sessioni complete: successo, «girata su 7287f10, codice a 7287f10» (`scripts/controlla-sessioni.py`; `P/collaudo/sessioni-complete.txt`); `scripts/controlla-note.py`: «i documenti consegnati reggono a tutti i controlli».
<!-- CARICAMENTO -->

## Le decisioni prese da solo, e perché

1. **Dove entrano gli uomini rientrati** (la scelta che l'incarico lasciava): nel totale della propria specie, nella formazione armata rientrata dalla stessa campagna che ne ha di più; i reparti la cui specie nessuna formazione rientrata ha restano una formazione a sé, col nome di prima, tenuta in patria. Perché le regole della seconda tappa vogliono il nome legato alla formazione e la specie legata al reparto, e perché la misura ha mostrato che un reparto minuscolo tenuto a sé dentro un gruppo, o una formazione senza uno sciame mandata al fronte, fanno battaglie senza un colpo (prima parte).
2. **La formazione avversaria rientrata conserva il segno «in patria»** che aveva: era il difetto della seconda stesura, e la regola chiede lo stesso trattamento per le due parti.
3. **L'avversario senza nome e senza voce del registro**: la frase del ritorno avversario non dice il nome (02 §6.4.1: il giocatore non conosce i nomi delle formazioni avversarie) e si annuncia soltanto, senza voce nel registro della campagna, che tiene i fatti dei propri gruppi (02 §6.5.7).
4. **Le righe scritte con la build 34 si rigiocano com'erano**: una dispersione già avvenuta resta tale, perché un giornale rigiocato deve dare la stessa partita.
5. **La priorità delle notizie decisa quando l'annuncio entra in coda** (RDA-201), e non quando esce: la prima forma della correzione, misurata, non bastava in primavera.
6. **L'annuncio delle notizie accorciato** (consentito dall'incarico se non cambia ciò che dice): l'intestazione dice una volta «atomi in armi, comprese le leve per la primavera», e ogni fronte conserva livello, intervalli e formazioni; le righe in patria e il registro restano frasi intere. Lo controlla `TraduttoreNotizieTest`.
7. **La sconfitta col soggetto «le tue forze»**, al femminile plurale, per non presumere il genere di chi gioca.
8. **La preparazione dalla cartella Documenti** del simulatore per far nascere battaglie, presidi piccoli e gruppi piccoli (seconda parte), dichiarata nel diario di ogni sessione.
9. **Le sessioni mirate fermate a metà** quando non potevano più dare ciò che cercavano (seconda parte), per liberare i simulatori senza superarne quattro accesi.

## Ciò che non è verificato

- Che l'annuncio della conclusione copra anche la frase di un ritorno in patria quando lo scontro conclude la campagna: lo dice il codice (`SignificatiCampagna.supera`, 05 §11.6) e l'ho visto per l'esito di una battaglia, non per un ritorno.
- La causa delle poche pronunce intere sull'iPad (cronaca, punto 9).
- Lo stato dei nomi e delle voci di VoiceOver sui dispositivi veri: tutto è sul simulatore.
<!-- NON VERIFICATO, SEGUITO -->

## Che cosa è successo durante l'esecuzione

Le ore sono quelle della macchina (`date`, i registri di `scripts/corse.py`, i `tempi.txt`).

1. 00:54, lo stato di partenza verificato com'è scritto sopra; ramo `incarico-34`.
2. 01:00–01:20, la base della build 34 rieseguita col binario di `StrumentoVerifica` compilato da `93d7b19` (release, 29 s): banco del regno 4 s, frequenza 8 s per condotta. Il binario copiato fuori dalla cartella di compilazione non trovava i propri valori (`WarSense_Contenuti.bundle`): copiato accanto, la corsa è partita.
3. 01:16–01:22, la prima stesura della regola (`6c69b1c`). Il traduttore rifiutava i nomi di categoria dei soggetti passati come termini (`testi.termine` lascia il segnaposto irrisolto, ed è il cancello di `AccordoDiGenereTest`): la frase di conclusione è diventata di due proposizioni, ciascuna col suo soggetto accordato. Il passaggio dei valori a 0.18.0 ha fatto fallire `SalvataggiBuild33Test` e i campioni del giornale, che dichiarano la versione: aggiornati, e la riga di fondazione del regno rigenerata (`RIGENERA_CAMPIONE_REGNO=1`) dopo aver verificato in Python che differisce soltanto per le due voci nuove del registro e per il contatore delle voci. Pacchetto: 732 prove eseguite, 5 saltate, 0 fallite; collaudo completo 01:22–01:30, tutto verde, 173 prove ospitate e d'interfaccia su 173.
4. 01:22–01:45, la misura della prima stesura ha mostrato le battaglie senza un colpo in aumento; le copie di laboratorio (`lab-divisione`, `lab-propria`, `lab-corretta`, `lab-separati`) hanno separato le cause; la seconda stesura e la regola definitiva (`dbfeabe`), descritte nella prima parte.
5. 01:45–03:04, il tester dei due anni sul secondo iPhone e sul secondo iPad. Erano accesi anche i tre simulatori dell'altro progetto: cinque in tutto, al limite oltre il quale le voci di VoiceOver si allungano. Gli ascolti non sono falliti (tutte le richieste del pilota hanno avuto risposta, `esiti-della-sessione-del-pilota.jsonl`).
6. 02:30, dal diario del primo anno: le notizie della prima schermata dell'inverno non annunciate sui due apparecchi. Corretta la priorità (`0f6d7ed`), vista fallire col mutante.
7. 03:05–03:38, la misura degli annunci in tre corse per apparecchio, nove minuti ciascuna (`P/annunci/misure-grezze/tempi.txt`). Il primo avvio del lanciatore passava i blocchi come un argomento solo e lo strumento si è fermato con un `KeyError`: corretto con un vettore, rilanciato. La misura «dopo, prima stesura» ha smentito la prima forma della correzione (terza parte).
8. 03:06, la copia strumentata per la misura «prima» era quella di `dbfeabe`, compilata alle 01:48 durante il tester; per la misura «dopo» è stata ricompilata dal codice corretto.
9. Sull'iPad gli esiti del pilota portano le pronunce intere in 3 risposte, sull'iPhone in 43 (`esiti-della-sessione-del-pilota.jsonl` dei due anni), e il servitore degli appunti dell'iPad ne ha servite 27 contro 134 (`appunti.log` della corsa). Le notizie dell'iPad nel diario hanno quindi le sole prime 64 battute dell'ultima pronuncia; sono uguali a quelle dell'iPhone, e le righe della patria le completano. La causa non l'ho cercata.
10. 03:39–04:13, le sessioni «presa» sui due apparecchi e i salvataggi dal vivo sul terzo iPhone. Le «presa» non hanno avuto battaglie: il tester perdeva di vista i propri gruppi nelle caselle condivise (seconda parte), corretto in `babcb48` con la preparazione dalla cartella Documenti. Il primo avvio dei salvataggi dal vivo l'avevo fermato prima che scrivesse, per non accendere un sesto simulatore mentre giravano i tre dell'altro progetto; rifatto alle 03:39 con i soli simulatori di WarSense: 13 controlli su 13.
11. 03:48, il collaudo completo («collaudo-2») si è fermato alle prove del pacchetto: `ConfiniTest` rifiutava la chiave interpolata del conto di primavera in `BancoRegno.swift` come possibile testo rivolto al giocatore. Diventata una struttura (`babcb48`); «collaudo-3» 04:14–04:22, tutto verde, 173 su 173; la corsa delle sessioni complete 04:22–04:31, successo.
12. 04:14–05:12, la sessione preparata sui due apparecchi: due battaglie ciascuno, giocate fino alla fine (seconda parte).
13. 05:12, `scripts/controlla-note.py` ha rifiutato le note di rilascio, più vecchie dell'ultimo commit di codice: rilette contro il comportamento della sessione preparata, aggiunto il limite dell'esito coperto dalla conclusione.
14. 05:13–05:20, il giornale del regno letto nel contenitore dell'app del secondo iPhone, spento: nessun rientro nella campagna della sessione preparata. Corvo non aveva marciato perché il pannello non gli offriva la marcia: il tester ora sceglie per nome la formazione piccola e l'ordine in cui i gruppi marciano (`6db9335`).
15. 05:19 e 05:23, la sessione mirata sui due apparecchi e quella del rientro sul terzo iPhone; spento il simulatore del collaudo, perché ne restassero accesi quattro. Che il gruppo che perde ogni sciame sia annientato coi resti (01 §4.10.1) l'ho riletto dopo aver lanciato la mirata: per questo la sessione del rientro ha un gruppo piccolo che può vincere perdendo atomi, contro un presidio piccolo, e un secondo presidio per la cavalleria (`f72732f`).
16. 05:24–05:27, la frase «Sconfitta: si è ritirato» corretta (`7287f10`): la prova ospitata vista fallire in 35 s, verde in 39 s col resto di `AnnunciEFuocoTest` e `OsservazioniEsplorazioneTest` (16 su 16). «collaudo-4» 05:27–05:35, tutto verde, 174 su 174.
<!-- CRONACA, SEGUITO -->
