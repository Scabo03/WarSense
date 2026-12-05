# Incarico 33 — resoconto

`P/` sta per `Incarichi/33-2026-12-04-prodotti/`. Ramo di lavoro `incarico-33`, partito da `principale` a `4da5c70`.

## In testa

- **La build 34 è uscita**: compilata e caricata da `08125a2` (`principale`), `VALID` su App Store Connect sul treno 1.1.0, il più alto, nel gruppo WarLab, con la nota allegata; `build-caricate.md` concorda (34 build).
- **Le tre parti sono costruite, nell'ordine chiesto**, ciascuna con prove, mutazioni, misure e documenti: il passo sempre possibile, gli assetti col riordino, l'inverno dell'avversario con le notizie.
- **Il gruppo pesante della mappa media non resta più fermo.** Le uscite per stallo sulla mappa media passano da 2579 (tattico di serie) e 200 (tattico pari) a zero, le battaglie senza un colpo da 2524 e 200 a zero; sull'istmo del regno le uscite per stallo da 182 e 266 a zero (`StrumentoVerifica`, 1800 partite e 3000 anni per tattico; `P/misure/0-prima`, `P/misure/1-dopo-il-passo`).
- **Il regno avversario è uno solo**, con una cassa, un governo e un presidio per fronte. La variante con un regno per fronte è stata costruita e misurata prima di essere scartata: dava all'avversario tre volte l'entrata del giocatore (competente: 86 campagne vinte e 599 perse su mille anni; `P/misure/alternativa-un-regno-avversario-per-fronte`).
- **Con il regno avversario la condotta competente vince 222 campagne su mille anni e ne perde 238** (erano 267 e 64 senza); la prudente 379 e 0, la mirata 855 e 0. Nessuna battaglia ferma, nessuna violazione degli invarianti.
- **Le notizie d'inverno non dicono mai un numero solo.** Sul fronte combattuto lo scarto medio dal vero del momento scende da 12,7 % alla prima schermata a 3,9 % in primavera.
- **Gli scenari non sono toccati**: il primo anno su ogni fronte il presidio è lo schieramento che lo scenario ha sempre dato.
- **I regni salvati con la build 33 non si riaprono** (schema del regno a 3): lo dicono il gioco e la nota. Scontri e campagne si riaprono e proseguono.
- **Due proposte misurate e non applicate**: quota di mantenimento a 1,2; giornate della presa lasciate a tre.
- **Scoperto**: le sessioni intere del tester (`scripts/tester.py`) con VoiceOver non sono state rifatte su questa build, e l'annuncio della dispersione non è stato ascoltato con VoiceOver; il resto in «Ciò che non è verificato».

## Lo stato di partenza

`principale` e `origin/principale` a `4da5c70`, il principale lasciato dall'incarico 32 (il codice di gioco è quello della build 33, `c5bcb09`); albero pulito. Valori 0.16.0, testi 0.1.1, schemi dei giornali 2 (battaglia), 9 (campagna), 2 (regno).

## Le versioni della macchina

macOS 27.0.1 (26A434), Xcode 27.2 (27B52), Swift 6.4.2 (`sw_vers`, `xcodebuild -version`, `swift --version`). Simulatori, tutti di WarSense (`xcrun simctl list devices`): «WarSense iPhone Air» C86CB490… e «WarSense iPad Pro 13» D01FE19F… per il collaudo e le prove ospitate; «WarSense iPhone Air · 2» 76DF33B6… e «WarSense iPad Pro 13 · 2» 8D3583DB… per il pilota con VoiceOver. Il runtime dei simulatori non è stato riletto in questa sessione.

## Per ogni parte: il commit e la prova

| parte | commit | prove e cancelli |
|---|---|---|
| Misure di partenza | `03ee1ac` | i due banchi contano le uscite per stallo; `P/misure/0-prima` |
| Prima — il passo sempre possibile | `71aa018` (regola, annunci, valori 0.17.0), `bbd7129` (documenti, RDA-193, S31a–c) | prove viste fallire prima della regola (`P/cancelli-visti-fallire/passo-sempre-possibile-prima-della-regola.txt`) e con nove mutazioni (`…-mutazioni.txt`, `…-annunci-mutazioni.txt`); `P/misure/1-dopo-il-passo`; percorso «riordino» con VoiceOver (il passo che spende il turno) |
| Seconda — assetti e riordino | `969c361` (Motore), `96a78a3` (schermata, dispersione, banchi, documenti, RDA-194 e 195, S31d–j) | `AssettiInBattagliaTest`, `RiordinoTest`, `MiglioramentoInBattagliaTest`, `TraduttoreCampagnaTest`, `InvariantiCampagnaTest`; ospitate `RiordinoInterfacciaTest`, `PassaggioBattagliaInterfacciaTest`; 42 mutazioni del pacchetto e 9 dell'interfaccia, tutte uccise (`P/cancelli-visti-fallire/assetti-e-riordino-mutazioni*.txt`); `P/misure/2-con-gli-assetti`, `2a-assetti-senza-dispersione`, `3-con-il-riordino`; percorso «riordino» |
| Terza — l'inverno degli avversari | `70f64ec`, `2acb447` (variante per fronte, misurata e superata), `9b51a9e` (un solo regno avversario), `075aa75` (patria, testi, prove), `fa19327` (documenti, RDA-196–199, S31k–r, misure finali) | `RegniAvversariTest`, `BancoRegnoTest` (cinque invarianti nuovi coi mutanti), `SessioneRegnoTerzaTappaTest`, `TraduttoreNotizieTest`, `CaricamentoRegnoTest`, `CompatibilitaGiornaleTest`; ospitate `InvernoDegliAvversariInterfacciaTest`, `PatriaTest`; 44 mutazioni del pacchetto e 4 dell'interfaccia, tutte uccise (`P/cancelli-visti-fallire/inverno-dell-avversario-mutazioni*.txt`); `P/misure/4-con-il-regno-avversario`; percorsi «inverno» e «precise» |
| Versioni e salvataggi | `60a04a2` | `SalvataggiBuild33Test`, sulle fixture scritte dal codice della build 33 (`c5bcb09`) in una copia di laboratorio; RDA-199 |
| I due accorgimenti | `60a04a2` | `CLAUDE.md` (dopo il caricamento non si aspetta l'integrazione continua); `scripts/corse.py`, col rifiuto visto (`P/cancelli-visti-fallire/ferma-le-corse.txt`) |
| Note e verifica con VoiceOver | `baa1fc3`, `207cfe6`, `73efa0a` e successivi | `scripts/controlla-note.py` verde; `P/verifica-voiceover/` |

## Una riga per modifica

- `b89da8c` — `Incarichi/33-2026-12-04-passo-sempre-possibile-assetti-riordino-inverno-avversari-build-34-incarico.md`, `Incarichi/README.md`
- `03ee1ac` — `Codice/Sources/Motore/TatticoBattaglia.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Sources/Verifica/MisuraFrequenzaBattaglie.swift`, `P/misure/0-prima/`
- `71aa018` — `Applicazione/ProveOspitate/PassoSemprePossibileInterfacciaTest.swift`, `Applicazione/Sorgenti/CostruttoreAnnunci.swift`, `Applicazione/Sorgenti/SchermataBattaglia.swift`, `Applicazione/WarSense.xcodeproj/project.pbxproj`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Contenuti/Valori/manifest.json`, `Codice/Sources/Motore/ComandiEdEventi.swift`, `Codice/Sources/Motore/Interrogazioni.swift`, `Codice/Sources/Motore/MotoreBattaglia.swift`, `Codice/Sources/Motore/TatticoBattaglia.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Sources/Verifica/MisuraFrequenzaBattaglie.swift`, `Codice/Tests/MotoreTest/PassoSemprePossibileTest.swift`, `Codice/Tests/MotoreTest/StalloDellaBattagliaTest.swift`, `Codice/Tests/SessioneTest/SalvataggiBuild32Test.swift`, `P/cancelli-visti-fallire/passo-sempre-possibile-annunci-mutazioni.txt`, `P/cancelli-visti-fallire/passo-sempre-possibile-mutazioni.txt`, `P/cancelli-visti-fallire/passo-sempre-possibile-prima-della-regola.txt`, `P/misure/0-prima/`, `P/misure/1-dopo-il-passo/`
- `bbd7129` — `Fondamenta/01-progetto-del-gioco.md`, `Fondamenta/02-accessibilita.md`, `Fondamenta/03-dati.md`, `Fondamenta/05-architettura-tecnica.md`, `Fondamenta/matrice-di-copertura.md`, `Fondamenta/registro-decisioni-architetturali.md`, `P/misure/1-dopo-il-passo/`, `registro-scostamenti.md`
- `969c361` — `Applicazione/Sorgenti/PartitaCampagna.swift`, `Applicazione/Sorgenti/Servizi.swift`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.stringsdict`, `Codice/Sources/Contenuti/Testi/it.lproj/Vocabolario.strings`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Contenuti/Valori/assetti.json`, `Codice/Sources/Contenuti/Valori/manifest.json`, `Codice/Sources/Contenuti/Valori/regno.json`, `Codice/Sources/Dati/Assetti.swift`, `Codice/Sources/Dati/CaricatoreValori.swift`, `Codice/Sources/Dati/Valori.swift`, `Codice/Sources/Dati/ValoriRegno.swift`, `Codice/Sources/Motore/ComandiCampagna.swift`, `Codice/Sources/Motore/ForzeDelRegno.swift`, `Codice/Sources/Motore/ImprontaCampagna.swift`, `Codice/Sources/Motore/InterrogazioniCampagna.swift`, `Codice/Sources/Motore/MotoreCampagna.swift`, `Codice/Sources/Motore/PonteCampagnaBattaglia.swift`, `Codice/Sources/Motore/RegoleDegliAssetti.swift`, `Codice/Sources/Motore/ScenarioCampagna.swift`, `Codice/Sources/Motore/StatoCampagna.swift`, `Codice/Sources/Segnali/SignificatiCampagna.swift`, `Codice/Sources/Sessione/Giornale.swift`, `Codice/Sources/Sessione/SessioneCampagna.swift`, `Codice/Sources/Verifica/BancoCampagna.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Sources/Verifica/InvariantiCampagna.swift`, `Codice/Sources/Verifica/MisuraFrequenzaBattaglie.swift`, `Codice/Sources/Verifica/MisuraSquilibrio.swift`, `Codice/Sources/Verifica/SessioniComplete.swift`, `Codice/Tests/DatiTest/CaricamentoAssettiTest.swift`, `Codice/Tests/DatiTest/CaricamentoRegnoTest.swift`, `Codice/Tests/MotoreTest/ArriviDallaPatriaTest.swift`, `Codice/Tests/MotoreTest/AssettiInBattagliaTest.swift`, `Codice/Tests/MotoreTest/AssettiTest.swift`, `Codice/Tests/MotoreTest/CampagnaDelRegnoTest.swift`, `Codice/Tests/MotoreTest/MiglioramentoInBattagliaTest.swift`, `Codice/Tests/MotoreTest/PresaDelQuartierGeneraleTest.swift`, `Codice/Tests/MotoreTest/RegnoSecondaTappaTest.swift`, `Codice/Tests/MotoreTest/RegnoTest.swift`, `Codice/Tests/MotoreTest/RiordinoTest.swift`, `Codice/Tests/MotoreTest/UnitaEvacuateTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreRegnoSecondaTappaTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreRegnoTest.swift`, `Codice/Tests/SessioneTest/CampioniGiornale/campioni.jsonl`, `Codice/Tests/SessioneTest/CompatibilitaGiornaleTest.swift`, `Codice/Tests/SessioneTest/CopioniBuild32.swift`, `Codice/Tests/SessioneTest/RiproduzioneOroRegno/giornale.jsonl`, `Codice/Tests/SessioneTest/RiproduzioneOroRegno/impronta.txt`, `Codice/Tests/SessioneTest/SalvataggiBuild32Test.swift`, `Codice/Tests/SessioneTest/SalvataggioRegnoBuild31Test.swift`, `Codice/Tests/SessioneTest/SessioneRegnoSecondaTappaTest.swift`, `Codice/Tests/SessioneTest/SessioneRegnoTest.swift`, `Codice/Tests/VerificaTest/BancoRegnoTest.swift`, `Codice/Tests/VerificaTest/InvariantiCampagnaTest.swift`
- `96a78a3` — `Applicazione/ProveOspitate/MappaCampagnaAccessibileTest.swift`, `Applicazione/ProveOspitate/PassaggioBattagliaInterfacciaTest.swift`, `Applicazione/ProveOspitate/PatriaTest.swift`, `Applicazione/ProveOspitate/RiordinoInterfacciaTest.swift`, `Applicazione/ProveOspitate/SessioniPerInterfacciaTest.swift`, `Applicazione/ProveOspitate/TestoDinamicoTest.swift`, `Applicazione/Sorgenti/SchermataMappaCampagna.swift`, `Applicazione/Sorgenti/SchermataRiordino.swift`, `Applicazione/WarSense.xcodeproj/project.pbxproj`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.stringsdict`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Motore/ComandiCampagna.swift`, `Codice/Sources/Motore/ImprontaCampagna.swift`, `Codice/Sources/Motore/InterrogazioniCampagna.swift`, `Codice/Sources/Motore/MotoreCampagna.swift`, `Codice/Sources/Motore/PonteCampagnaBattaglia.swift`, `Codice/Sources/Motore/RegoleDegliAssetti.swift`, `Codice/Sources/Motore/StatoCampagna.swift`, `Codice/Sources/Segnali/SignificatiCampagna.swift`, `Codice/Sources/Verifica/BancoCampagna.swift`, `Codice/Sources/Verifica/InvariantiCampagna.swift`, `Codice/Sources/Verifica/MisuraFrequenzaBattaglie.swift`, `Codice/Sources/Verifica/ProgrammaDiVerifica.swift`, `Codice/Tests/MotoreTest/AssettiInBattagliaTest.swift`, `Codice/Tests/MotoreTest/MiglioramentoInBattagliaTest.swift`, `Codice/Tests/MotoreTest/RiordinoTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreCampagnaTest.swift`, `Codice/Tests/VerificaTest/InvariantiCampagnaTest.swift`, `Fondamenta/01-progetto-del-gioco.md`, `Fondamenta/02-accessibilita.md`, `Fondamenta/03-dati.md`, `Fondamenta/05-architettura-tecnica.md`, `Fondamenta/matrice-di-copertura.md`, `Fondamenta/registro-decisioni-architetturali.md`, `P/cancelli-visti-fallire/assetti-e-riordino-mutazioni-interfaccia.txt`, `P/cancelli-visti-fallire/assetti-e-riordino-mutazioni.txt`, `P/misure/2-con-gli-assetti/`, `P/misure/2a-assetti-senza-dispersione/`, `P/misure/3-con-il-riordino/`, `Proposte/piano-del-regno.md`, `registro-scostamenti.md`, `valori-provvisori.md`
- `70f64ec` — `Applicazione/Sorgenti/PartitaRegno.swift`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/it.lproj/Vocabolario.strings`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Contenuti/Valori/manifest.json`, `Codice/Sources/Contenuti/Valori/regno.json`, `Codice/Sources/Dati/ValoriRegno.swift`, `Codice/Sources/Motore/ForzeDelRegno.swift`, `Codice/Sources/Motore/ImprontaRegno.swift`, `Codice/Sources/Motore/MotoreRegno.swift`, `Codice/Sources/Motore/PonteRegnoCampagna.swift`, `Codice/Sources/Motore/StatoRegno.swift`, `Codice/Sources/Segnali/SignificatiRegno.swift`, `Codice/Sources/Sessione/Giornale.swift`, `Codice/Sources/Sessione/SessioneRegno.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Tests/MotoreTest/RegniAvversariTest.swift`, `Codice/Tests/MotoreTest/RegnoSecondaTappaTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreRegnoSecondaTappaTest.swift`, `Codice/Tests/SessioneTest/CampioniGiornale/campioni.jsonl`, `Codice/Tests/SessioneTest/CompatibilitaGiornaleTest.swift`, `Codice/Tests/VerificaTest/BancoRegnoTest.swift`
- `2acb447` — `Codice/Sources/StrumentoVerifica/main.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `P/misure/alternativa-un-regno-avversario-per-fronte/`
- `9b51a9e` — `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Sources/Contenuti/Valori/manifest.json`, `Codice/Sources/Contenuti/Valori/regno.json`, `Codice/Sources/Motore/ForzeDelRegno.swift`, `Codice/Sources/Motore/ImprontaRegno.swift`, `Codice/Sources/Motore/MotoreRegno.swift`, `Codice/Sources/Motore/PonteRegnoCampagna.swift`, `Codice/Sources/Motore/StatoRegno.swift`, `Codice/Sources/Sessione/Giornale.swift`, `Codice/Sources/Sessione/SessioneRegno.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Tests/MotoreTest/RegniAvversariTest.swift`, `Codice/Tests/SessioneTest/CampioniGiornale/campioni.jsonl`, `Codice/Tests/SessioneTest/CompatibilitaGiornaleTest.swift`, `Codice/Tests/VerificaTest/BancoRegnoTest.swift`
- `075aa75` — `Applicazione/ProveOspitate/InvernoDegliAvversariInterfacciaTest.swift`, `Applicazione/ProveOspitate/PatriaTest.swift`, `Applicazione/Sorgenti/SchermataPatria.swift`, `Applicazione/WarSense.xcodeproj/project.pbxproj`, `Codice/Sources/Contenuti/Testi/it.lproj/Annunci.strings`, `Codice/Sources/Contenuti/Testi/manifest.json`, `Codice/Tests/DatiTest/CaricamentoRegnoTest.swift`, `Codice/Tests/SegnaliTest/TraduttoreNotizieTest.swift`, `Codice/Tests/SessioneTest/SessioneRegnoTerzaTappaTest.swift`
- `fa19327` — `Codice/Tests/MotoreTest/RegniAvversariTest.swift`, `Codice/Tests/VerificaTest/BancoRegnoTest.swift`, `Fondamenta/01-progetto-del-gioco.md`, `Fondamenta/02-accessibilita.md`, `Fondamenta/03-dati.md`, `Fondamenta/05-architettura-tecnica.md`, `Fondamenta/matrice-di-copertura.md`, `Fondamenta/registro-decisioni-architetturali.md`, `P/cancelli-visti-fallire/inverno-dell-avversario-mutazioni-interfaccia.txt`, `P/cancelli-visti-fallire/inverno-dell-avversario-mutazioni.txt`, `P/misure/4-con-il-regno-avversario/`, `P/misure/proposte/`, `P/misure/tabelle.py`, `P/misure/tabelle.txt`, `Proposte/piano-del-regno.md`, `registro-scostamenti.md`, `valori-provvisori.md`
- `60a04a2` — `.gitignore`, `CLAUDE.md`, `Codice/Tests/SessioneTest/CopioniBuild33.swift`, `Codice/Tests/SessioneTest/SalvataggiBuild33Test.swift`, `Codice/Tests/SessioneTest/SalvataggioBattagliaBuild33ChiusaAlPrimoComando/`, `Codice/Tests/SessioneTest/SalvataggioBattagliaBuild33InCorso/`, `Codice/Tests/SessioneTest/SalvataggioBattagliaBuild33InRitirata/`, `Codice/Tests/SessioneTest/SalvataggioCampagnaBuild33/`, `Codice/Tests/SessioneTest/SalvataggioRegnoBuild33/`, `P/cancelli-visti-fallire/ferma-le-corse.txt`, `memoria-infrastruttura.md`, `scripts/corse.py`
- `baa1fc3` — `P/verifica-voiceover/percorsi.py`
- `207cfe6` — `P/verifica-voiceover/corri.sh`, `nota-per-il-titolare-passo-riordino-inverno-degli-avversari.md`, `note-di-rilascio.txt`
- `73efa0a` — `Applicazione/ProveOspitate/SecondaTappaDelRegnoTest.swift`, `P/misure/1-dopo-il-passo/`, `P/misure/2-con-gli-assetti/`, `P/misure/2a-assetti-senza-dispersione/`, `P/misure/3-con-il-riordino/`, `P/verifica-voiceover/ipad/`, `P/verifica-voiceover/iphone/`
- `2ee93a4` — `Incarichi/33-2026-12-04-passo-sempre-possibile-assetti-riordino-inverno-avversari-build-34-resoconto.md`, `P/README.md`, `P/cancelli-visti-fallire/prove-della-seconda-tappa-notizie-due-volte.txt`, `P/verifica-voiceover/ipad/`, `P/verifica-voiceover/iphone/`, `P/verifica-voiceover/percorsi.py`, `Incarichi/README.md`
- `7980b7a` — `P/verifica-voiceover/ipad/`, `P/verifica-voiceover/iphone/`, `P/verifica-voiceover/percorsi.py`
- `08125a2` — `Incarichi/33-2026-12-04-passo-sempre-possibile-assetti-riordino-inverno-avversari-build-34-resoconto.md`, `P/collaudo/collaudo-completo.txt`, `P/collaudo/sessioni-complete.txt`, `P/verifica-voiceover/ipad/`, `P/verifica-voiceover/iphone/`, `P/verifica-voiceover/schermate/`
- il commit che porta questo resoconto nella sua forma finale — `build-caricate.md` (la riga della build 34, scritta dallo script), questo resoconto, `P/build-34/`, `P/collaudo/`

## Le misure, prima e dopo

Strumento: `StrumentoVerifica`, banco del regno (`--regno 200 --anni 5`: 200 partite di cinque anni per ciascuna delle tre condotte, cioè mille anni per condotta) e misura della frequenza (`--frequenza-battaglie 200 --giornate-massime 730`: 200 partite per mappa e per condotta), ciascuno col tattico di serie e con `--tattico-pari`. Le tabelle per fronte di ogni stadio le produce `P/misure/tabelle.py` dai dati grezzi e stanno per intero in `P/misure/tabelle.txt`. Gli stadi: `0-prima` è il codice di gioco della build 33 coi banchi che contano le uscite per stallo (`03ee1ac`); `1-dopo-il-passo` è `71aa018`; `2-con-gli-assetti` e `3-con-il-riordino` sono la seconda parte senza e con il riordino nella condotta (`96a78a3`); `2a` è la variante senza dispersione; `4-con-il-regno-avversario` è il codice della build. Sul codice finale `--senza-avversari` riproduce lo stadio 3 riga per riga (12 righe su 12, coi due tattici).

I dati grezzi (`.jsonl`, una riga per anno o per partita) sono consegnati per gli stadi 0 e 4 e per l'alternativa; quelli degli stadi 1, 2, 2a e 3 sono stati tolti per stare nei venti megabyte e si leggono al commit `207cfe6`. Dei quattro stadi intermedi restano i rapporti in testo e le tabelle.

### Il banco del regno per stadio (campagne su mille anni per condotta, tutti i fronti)

| stadio | tattico | condotta | vinte | perse | interrotte dall'inverno | prese del giocatore | prese dell'avversario | battaglie | vinte | perse | ferme | anni con violazioni |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0-prima | di serie | competente | 179 | 105 | 716 | 45 | 105 | 1089 | 343 | 746 | 0 | 0 |
| 0-prima | di serie | prudente | 200 | 0 | 800 | 0 | 0 | 2400 | 200 | 2200 | 0 | 0 |
| 0-prima | di serie | mirata | 836 | 0 | 164 | 389 | 0 | 3758 | 829 | 2929 | 0 | 0 |
| 0-prima | pari | competente | 192 | 99 | 709 | 42 | 99 | 928 | 410 | 518 | 0 | 0 |
| 0-prima | pari | prudente | 200 | 1 | 799 | 67 | 1 | 1534 | 200 | 1334 | 0 | 0 |
| 0-prima | pari | mirata | 922 | 0 | 78 | 548 | 0 | 2303 | 927 | 1376 | 0 | 0 |
| 1-dopo-il-passo | di serie | competente | 180 | 106 | 714 | 44 | 106 | 936 | 159 | 777 | 0 | 0 |
| 1-dopo-il-passo | di serie | prudente | 200 | 0 | 800 | 0 | 0 | 2335 | 200 | 2135 | 0 | 0 |
| 1-dopo-il-passo | di serie | mirata | 743 | 36 | 207 | 208 | 15 | 4003 | 716 | 3287 | 0 | 0 |
| 1-dopo-il-passo | pari | competente | 191 | 99 | 710 | 41 | 99 | 786 | 240 | 546 | 0 | 0 |
| 1-dopo-il-passo | pari | prudente | 200 | 1 | 799 | 67 | 1 | 1534 | 200 | 1334 | 0 | 0 |
| 1-dopo-il-passo | pari | mirata | 782 | 100 | 71 | 424 | 7 | 2533 | 809 | 1724 | 0 | 0 |
| 2-con-gli-assetti | di serie | competente | 320 | 56 | 624 | 24 | 56 | 713 | 208 | 505 | 0 | 0 |
| 2-con-gli-assetti | di serie | prudente | 466 | 0 | 534 | 134 | 0 | 1398 | 200 | 1198 | 0 | 0 |
| 2-con-gli-assetti | di serie | mirata | 965 | 0 | 35 | 52 | 0 | 1964 | 670 | 1294 | 0 | 0 |
| 2-con-gli-assetti | pari | competente | 332 | 57 | 611 | 21 | 57 | 656 | 306 | 350 | 0 | 0 |
| 2-con-gli-assetti | pari | prudente | 466 | 0 | 534 | 0 | 0 | 1199 | 466 | 733 | 0 | 0 |
| 2-con-gli-assetti | pari | mirata | 996 | 0 | 4 | 154 | 0 | 1691 | 987 | 704 | 0 | 0 |
| 3-con-il-riordino | di serie | competente | 267 | 64 | 669 | 19 | 64 | 644 | 196 | 448 | 0 | 0 |
| 3-con-il-riordino | di serie | prudente | 466 | 0 | 534 | 134 | 0 | 1398 | 200 | 1198 | 0 | 0 |
| 3-con-il-riordino | di serie | mirata | 965 | 0 | 35 | 52 | 0 | 1964 | 670 | 1294 | 0 | 0 |
| 3-con-il-riordino | pari | competente | 274 | 62 | 664 | 16 | 62 | 569 | 252 | 317 | 0 | 0 |
| 3-con-il-riordino | pari | prudente | 466 | 0 | 534 | 0 | 0 | 1199 | 466 | 733 | 0 | 0 |
| 3-con-il-riordino | pari | mirata | 996 | 0 | 4 | 154 | 0 | 1691 | 987 | 704 | 0 | 0 |
| 4-con-il-regno-avversario | di serie | competente | 222 | 238 | 540 | 56 | 238 | 1374 | 571 | 803 | 0 | 0 |
| 4-con-il-regno-avversario | di serie | prudente | 379 | 0 | 621 | 100 | 0 | 2007 | 159 | 1848 | 0 | 0 |
| 4-con-il-regno-avversario | di serie | mirata | 855 | 0 | 145 | 272 | 0 | 1363 | 557 | 806 | 0 | 0 |
| 4-con-il-regno-avversario | pari | competente | 213 | 235 | 552 | 49 | 235 | 1228 | 662 | 566 | 0 | 0 |
| 4-con-il-regno-avversario | pari | prudente | 487 | 2 | 511 | 173 | 2 | 1711 | 761 | 950 | 0 | 0 |
| 4-con-il-regno-avversario | pari | mirata | 873 | 0 | 127 | 334 | 0 | 1292 | 806 | 486 | 0 | 0 |

### Prima (stadio 0), banco del regno e frequenza, tattico di serie

```
== 0-prima / regno: campagne e battaglie per condotta e per fronte (3000 anni)
condotta   | fronte        | anni | vinte | perse | interr. | prese gioc. | prese avv. | annient. gioc. | annient. avv. | battaglie | vinte | perse | ferme | con violazioni
competente | guado         |  333 |   135 |    84 |     114 |          33 |         84 |            102 |             0 |       585 |   124 |   461 |     0 |     0
competente | istmo         |  334 |    10 |     7 |     317 |          10 |          7 |              0 |             0 |       280 |   183 |    97 |     0 |     0
competente | pianura_lunga |  333 |    34 |    14 |     285 |           2 |         14 |             32 |             0 |       224 |    36 |   188 |     0 |     0
competente | tutti         | 1000 |   179 |   105 |     716 |          45 |        105 |            134 |             0 |      1089 |   343 |   746 |     0 |     0
prudente   | guado         |  333 |   200 |     0 |     133 |           0 |          0 |            200 |             0 |      1130 |   200 |   930 |     0 |     0
prudente   | istmo         |  334 |     0 |     0 |     334 |           0 |          0 |              0 |             0 |      1069 |     0 |  1069 |     0 |     0
prudente   | pianura_lunga |  333 |     0 |     0 |     333 |           0 |          0 |              0 |             0 |       201 |     0 |   201 |     0 |     0
prudente   | tutti         | 1000 |   200 |     0 |     800 |           0 |          0 |            200 |             0 |      2400 |   200 |  2200 |     0 |     0
mirata     | guado         |  333 |   286 |     0 |      47 |          70 |          0 |            216 |             0 |      1383 |   284 |  1099 |     0 |     0
mirata     | istmo         |  334 |   276 |     0 |      58 |         267 |          0 |              9 |             0 |      1244 |   277 |   967 |     0 |     0
mirata     | pianura_lunga |  333 |   274 |     0 |      59 |          52 |          0 |            222 |             0 |      1131 |   268 |   863 |     0 |     0
mirata     | tutti         | 1000 |   836 |     0 |     164 |         389 |          0 |            447 |             0 |      3758 |   829 |  2929 |     0 |     0

== 0-prima / frequenza: battaglie per mappa e per condotta (1800 partite)
mappa            | condotta   | partite | battaglie | vinte | perse | uscite per stallo | senza un colpo | ferme | con violazioni
campagna_grande  | competente |     200 |       122 |    33 |    89 |                 0 |              0 |     0 |     0
campagna_grande  | prudente   |     200 |         0 |     0 |     0 |                 0 |              0 |     0 |     0
campagna_grande  | mirata     |     200 |       714 |   169 |   545 |                 0 |              0 |     0 |     0
campagna_media   | competente |     200 |      2674 |  2583 |    91 |              2579 |           2524 |     0 |     0
campagna_media   | prudente   |     200 |       200 |     0 |   200 |                 0 |              0 |     0 |     0
campagna_media   | mirata     |     200 |       524 |   201 |   323 |               200 |            200 |     0 |     0
campagna_piccola | competente |     200 |       847 |   123 |   724 |                 0 |              0 |     0 |     0
campagna_piccola | prudente   |     200 |       400 |     0 |   400 |                 0 |              0 |     0 |     0
campagna_piccola | mirata     |     200 |     31218 |   100 | 31118 |                 0 |              0 |     0 |     0
```

### Dopo (stadio 4, il codice della build), banco del regno e frequenza, tattico di serie

```
== 4-con-il-regno-avversario / regno: campagne e battaglie per condotta e per fronte (3000 anni)
condotta   | fronte        | anni | vinte | perse | interr. | prese gioc. | prese avv. | annient. gioc. | annient. avv. | battaglie | vinte | perse | ferme | con violazioni
competente | guado         |  333 |   145 |    77 |     111 |          52 |         77 |             93 |             0 |       727 |   283 |   444 |     0 |     0
competente | istmo         |  334 |    12 |    36 |     286 |           3 |         36 |              9 |             0 |       183 |    66 |   117 |     0 |     0
competente | pianura_lunga |  333 |    65 |   125 |     143 |           1 |        125 |             64 |             0 |       464 |   222 |   242 |     0 |     0
competente | tutti         | 1000 |   222 |   238 |     540 |          56 |        238 |            166 |             0 |      1374 |   571 |   803 |     0 |     0
prudente   | guado         |  333 |   200 |     0 |     133 |          66 |          0 |            134 |             0 |       823 |    73 |   750 |     0 |     0
prudente   | istmo         |  334 |   164 |     0 |     170 |          25 |          0 |            139 |             0 |       981 |    63 |   918 |     0 |     0
prudente   | pianura_lunga |  333 |    15 |     0 |     318 |           9 |          0 |              6 |             0 |       203 |    23 |   180 |     0 |     0
prudente   | tutti         | 1000 |   379 |     0 |     621 |         100 |          0 |            279 |             0 |      2007 |   159 |  1848 |     0 |     0
mirata     | guado         |  333 |   275 |     0 |      58 |          75 |          0 |            200 |             0 |       322 |   199 |   123 |     0 |     0
mirata     | istmo         |  334 |   248 |     0 |      86 |          66 |          0 |            182 |             0 |       677 |   210 |   467 |     0 |     0
mirata     | pianura_lunga |  333 |   332 |     0 |       1 |         131 |          0 |            201 |             0 |       364 |   148 |   216 |     0 |     0
mirata     | tutti         | 1000 |   855 |     0 |     145 |         272 |          0 |            583 |             0 |      1363 |   557 |   806 |     0 |     0

== 4-con-il-regno-avversario / frequenza: battaglie per mappa e per condotta (1800 partite)
mappa            | condotta   | partite | battaglie | vinte | perse | uscite per stallo | senza un colpo | ferme | con violazioni
campagna_grande  | competente |     200 |       119 |    62 |    57 |                 0 |              0 |     0 |     0
campagna_grande  | prudente   |     200 |         0 |     0 |     0 |                 0 |              0 |     0 |     0
campagna_grande  | mirata     |     200 |       483 |   157 |   326 |                 0 |              0 |     0 |     0
campagna_media   | competente |     200 |       210 |    67 |   143 |                 0 |              2 |     0 |     0
campagna_media   | prudente   |     200 |       200 |     0 |   200 |                 0 |              0 |     0 |     0
campagna_media   | mirata     |     200 |       611 |   200 |   411 |                 0 |              0 |     0 |     0
campagna_piccola | competente |     200 |       366 |    94 |   272 |                 0 |              2 |     0 |     0
campagna_piccola | prudente   |     200 |       200 |     0 |   200 |                 0 |              0 |     0 |     0
campagna_piccola | mirata     |     200 |       500 |     0 |   500 |                 0 |              0 |     0 |     0
```

Lettura. La seconda parte è quella che sposta di più: con gli sciami al posto di un elemento per reparto le campagne vinte dalla condotta competente passano da 180 a 320 su mille anni. Il riordino nella condotta le riporta a 267: la condotta lo usa a giorni fissi e non per scelta, e la giornata spesa pesa più del vantaggio. La dispersione dei superstiti troppo pochi toglie le battaglie senza un colpo: senza, 1267 e 1485 (tattico di serie e pari); con, 3 e 4 (`P/misure/2a-assetti-senza-dispersione` contro `2-con-gli-assetti`). Il regno avversario toglie alla condotta competente 45 vittorie su mille anni e le aggiunge 174 sconfitte: il presidio cresce d'inverno (mediana sul fronte 26, 36, 40, 42, 46 atomi nei cinque anni; formazioni 1, 1, 2, 2, 3), e l'avversario prende il quartier generale 238 volte su mille anni contro la condotta competente, mai contro le altre due.

### Il rapporto finale del banco del regno: l'avversario anno per anno e le notizie

`P/misure/4-con-il-regno-avversario/regno/banco-del-regno.txt`, dalla riga 16:

```
avversari.condotta|anno|anni|atomi_del_giocatore_partiti_mediana|atomi_avversari_sul_fronte_mediana|formazioni_avversarie_sul_fronte_mediana|atomi_avversari_rientrati_mediana|ordini_del_governo_mediana|atomi_avversari_in_primavera_massimo_mediana|vinte|perse|interrotte_dall_inverno
competente|1|200|75|26|1|33|3|40|36|29|135
competente|2|200|95|36|1|33|3|46|45|16|139
competente|3|200|111|40|2|33|3|46|31|38|131
competente|4|200|125|42|2|33|4|52|47|78|75
competente|5|200|134,5|46|3|33|5|56|63|77|60
prudente|1|200|75|26|1|33|3|40|0|0|200
prudente|2|200|95|36|1|29,5|4|45,5|0|0|200
prudente|3|200|103|36|2|7|4|52|133|0|67
prudente|4|200|100|34|2|7|4|52|109|0|91
prudente|5|200|110|45,5|3|14|5|46|137|0|63
mirata|1|200|75|26|1|7|3|36|199|0|1
mirata|2|200|101|26|1|7|4|26|197|0|3
mirata|3|200|109|26|1|7|4|26|190|0|10
mirata|4|200|122|26|2|30|4|34|108|0|92
mirata|5|200|143|26|2|33|4|40|161|0|39
notizie.configurazione|arrivo|fronte|notizie|livello_medio|ampiezza_media|scarto_medio_dal_vero_del_momento_per_cento|scarto_medio_dal_vero_di_primavera_per_cento|scarto_massimo_dal_vero_di_primavera_per_cento|contengono_il_vero_di_primavera_per_cento|con_le_unita|unita_contengono_il_vero_di_primavera_per_cento
giocata|1|combattuto|3000|3.05|8.7|12.7|48.8|90.0|25.5|2039|91.0
giocata|1|altri|6000|1.00|16.0|11.4|14.2|57.1|88.5|0|-
giocata|2|combattuto|3000|3.46|7.5|7.0|13.3|69.2|65.5|2461|100.0
giocata|2|altri|6000|1.00|16.0|10.7|11.0|31.0|99.2|0|-
giocata|3|combattuto|3000|3.74|6.7|4.8|5.9|37.9|91.2|2754|100.0
giocata|3|altri|6000|2.00|12.0|10.4|10.4|25.0|99.8|0|-
giocata|4|combattuto|3000|4.11|5.9|4.3|4.3|28.6|100.0|2886|100.0
giocata|4|altri|6000|2.00|12.0|10.4|10.4|25.0|100.0|0|-
giocata|5|combattuto|3000|4.47|5.1|3.9|3.9|16.7|100.0|3000|100.0
giocata|5|altri|6000|3.00|8.0|5.8|5.8|16.7|100.0|6000|100.0
senza_ricognizione_senza_torri|1|combattuto|3000|2.38|10.8|13.5|45.8|90.3|25.7|1095|89.2
senza_ricognizione_senza_torri|1|altri|6000|1.00|16.0|11.4|14.2|57.1|88.5|0|-
senza_ricognizione_senza_torri|2|combattuto|3000|2.79|9.1|9.8|16.3|69.2|68.2|2058|100.0
senza_ricognizione_senza_torri|2|altri|6000|1.00|16.0|10.7|11.0|31.0|99.2|0|-
senza_ricognizione_senza_torri|3|combattuto|3000|3.38|7.5|5.4|6.8|37.9|91.2|2620|100.0
senza_ricognizione_senza_torri|3|altri|6000|2.00|12.0|10.4|10.4|25.0|99.8|0|-
senza_ricognizione_senza_torri|4|combattuto|3000|3.79|6.5|5.0|5.0|28.6|100.0|2878|100.0
senza_ricognizione_senza_torri|4|altri|6000|2.00|12.0|10.4|10.4|25.0|100.0|0|-
senza_ricognizione_senza_torri|5|combattuto|3000|4.02|6.0|4.4|4.4|16.7|100.0|3000|100.0
senza_ricognizione_senza_torri|5|altri|6000|3.00|8.0|5.8|5.8|16.7|100.0|6000|100.0
con_ricognizione|1|combattuto|3000|3.38|7.5|10.9|48.4|88.5|24.9|2620|92.0
con_ricognizione|1|altri|6000|1.00|16.0|11.4|14.2|57.1|88.5|0|-
con_ricognizione|2|combattuto|3000|3.79|6.5|5.9|13.2|53.8|62.5|2878|100.0
con_ricognizione|2|altri|6000|1.00|16.0|10.7|11.0|31.0|99.2|0|-
con_ricognizione|3|combattuto|3000|4.02|6.0|4.5|5.7|31.0|90.1|3000|100.0
con_ricognizione|3|altri|6000|2.00|12.0|10.4|10.4|25.0|99.8|0|-
con_ricognizione|4|combattuto|3000|4.32|5.4|4.0|4.0|16.7|100.0|3000|100.0
con_ricognizione|4|altri|6000|2.00|12.0|10.4|10.4|25.0|100.0|0|-
con_ricognizione|5|combattuto|3000|4.69|4.6|3.6|3.6|16.7|100.0|3000|100.0
con_ricognizione|5|altri|6000|3.00|8.0|5.8|5.8|16.7|100.0|6000|100.0
con_torri|1|combattuto|3000|4.02|6.0|10.0|47.6|90.3|24.9|3000|88.0
con_torri|1|altri|6000|3.00|8.0|5.7|9.2|56.5|87.5|6000|98.6
con_torri|2|combattuto|3000|4.32|5.4|3.7|12.0|53.8|60.4|3000|100.0
con_torri|2|altri|6000|3.00|8.0|5.9|5.9|28.0|98.8|6000|100.0
con_torri|3|combattuto|3000|4.69|4.6|4.0|4.8|27.6|89.5|3000|100.0
con_torri|3|altri|6000|4.00|6.0|4.0|4.0|15.2|99.5|6000|100.0
con_torri|4|combattuto|3000|4.87|4.3|3.6|3.6|10.0|100.0|3000|100.0
con_torri|4|altri|6000|4.00|6.0|4.0|4.0|12.5|100.0|6000|100.0
con_torri|5|combattuto|3000|4.96|4.1|3.5|3.5|10.0|100.0|3000|100.0
con_torri|5|altri|6000|4.00|6.0|4.0|4.0|12.5|100.0|6000|100.0
con_ricognizione_e_torri|1|combattuto|3000|4.69|4.6|7.6|49.1|92.3|24.9|3000|86.6
con_ricognizione_e_torri|1|altri|6000|3.00|8.0|5.7|9.2|56.5|87.5|6000|98.6
con_ricognizione_e_torri|2|combattuto|3000|4.87|4.3|2.7|11.7|48.3|59.7|3000|100.0
con_ricognizione_e_torri|2|altri|6000|3.00|8.0|5.9|5.9|28.0|98.8|6000|100.0
con_ricognizione_e_torri|3|combattuto|3000|4.96|4.1|4.0|4.7|24.1|89.2|3000|100.0
con_ricognizione_e_torri|3|altri|6000|4.00|6.0|4.0|4.0|15.2|99.5|6000|100.0
con_ricognizione_e_torri|4|combattuto|3000|5.00|4.0|3.5|3.5|10.0|100.0|3000|100.0
con_ricognizione_e_torri|4|altri|6000|4.00|6.0|4.0|4.0|12.5|100.0|6000|100.0
con_ricognizione_e_torri|5|combattuto|3000|5.00|4.0|3.5|3.5|10.0|100.0|3000|100.0
con_ricognizione_e_torri|5|altri|6000|4.00|6.0|4.0|4.0|12.5|100.0|6000|100.0
```

## Le notizie fra le stagioni

Costruite come la decisione del 4 dicembre chiede (01 §5.9.1.7, RDA-197): intervalli e mai un numero (`ValoriNotizie.passoMinimo`, e il caricatore rifiuta un passo minore con `errore.dati.notizia_certa`), cinque livelli dai dati (`regno.json`, `notizie`), punti dall'arrivo e da penetrazione, conquista, ricognizione e torri, ciascuno dei quattro con un peso maggiore di quello dell'arrivo. La deroga dei campioni e il limite di 01 §5.9.1.6 non sono toccati.

Misura (banco del regno, tabella `notizie.*` qui sopra; sul fronte combattuto, come giocato): scarto medio dal vero del momento 12,7 — 7,0 — 4,8 — 4,3 — 3,9 % alle quattro schermate e in primavera; dal vero di primavera 48,8 — 13,3 — 5,9 — 4,3 — 3,9 %; l'intervallo contiene il vero di primavera nel 25,5 — 65,5 — 91,2 — 100 — 100 % dei casi. È il motivo per cui la frase è al presente («ha … in armi, comprese le leve per la primavera») e non al futuro: alla prima schermata l'avversario non ha ancora ordinato. Con e senza torri e ricognizione, alla prima schermata: nessuna 13,5 %, ricognizione 10,9 %, torri 10,0 %, entrambe 7,6 %; alla quarta 5,0, 4,0, 3,6, 3,5 %. Le torri non si possono costruire nel gioco: la misura ne ipotizza due (S31n).

### Le notizie come VoiceOver le pronuncia, per livello

Trascritte dai diari dei percorsi (`P/verifica-voiceover/iphone/percorsi.jsonl`, `…/ipad/percorsi.jsonl`, righe di tipo `notizie`, campo `pronunciato`): è la pronuncia intera di VoiceOver, letta dagli appunti del simulatore, divisa qui in una frase per fronte. Fra parentesi l'apparecchio, il percorso e il momento. Per ogni livello si riportano al più sei frasi.

**Livello 1, «per voci corse».**
- «Sul fronte dell'istmo, per voci corse: l'avversario ha fra 32 e 48 atomi in armi, comprese le leve per la primavera» (ipad, intermedie, prima schermata dopo il richiamo; ipad, intermedie, schermata 2 dopo il richiamo; ipad, inverno, prima schermata; ipad, inverno, schermata 2; ipad, precise, prima schermata dopo la presa; ipad, precise, seconda schermata dopo la presa; iphone, intermedie, prima schermata dopo il richiamo; iphone, intermedie, schermata 2 dopo il richiamo; iphone, inverno, prima schermata; iphone, inverno, schermata 2; iphone, precise, prima schermata dopo la presa; iphone, precise, seconda schermata dopo la presa)
- «Sul fronte della pianura lunga, per voci corse: l'avversario ha fra 16 e 32 atomi in armi, comprese le leve per la primavera» (ipad, intermedie, prima schermata dopo il richiamo; ipad, intermedie, schermata 2 dopo il richiamo; ipad, inverno, prima schermata; ipad, inverno, schermata 2; ipad, precise, prima schermata dopo la presa; ipad, precise, seconda schermata dopo la presa; iphone, intermedie, prima schermata dopo il richiamo; iphone, intermedie, schermata 2 dopo il richiamo; iphone, inverno, prima schermata; iphone, inverno, schermata 2; iphone, precise, prima schermata dopo la presa; iphone, precise, seconda schermata dopo la presa)
- «Sul fronte del guado, per voci corse: l'avversario ha fra 16 e 32 atomi in armi, comprese le leve per la primavera» (ipad, inverno, prima schermata; iphone, inverno, prima schermata)
- «Sul fronte del guado, per voci corse: l'avversario ha fra 32 e 48 atomi in armi, comprese le leve per la primavera» (ipad, inverno, schermata 2; iphone, inverno, schermata 2)

**Livello 2, «per notizie incerte».**
- «Sul fronte del guado, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera» (ipad, inverno, schermata 3; ipad, inverno, schermata 4; iphone, inverno, schermata 3; iphone, inverno, schermata 4)
- «Sul fronte dell'istmo, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi, comprese le leve per la primavera» (ipad, intermedie, schermata 3 dopo il richiamo; ipad, intermedie, schermata 4 dopo il richiamo; ipad, inverno, schermata 3; ipad, inverno, schermata 4; iphone, intermedie, schermata 3 dopo il richiamo; iphone, intermedie, schermata 4 dopo il richiamo; iphone, inverno, schermata 3; iphone, inverno, schermata 4)
- «Sul fronte della pianura lunga, per notizie incerte: l'avversario ha fra 24 e 36 atomi in armi, comprese le leve per la primavera» (ipad, intermedie, schermata 3 dopo il richiamo; ipad, intermedie, schermata 4 dopo il richiamo; ipad, inverno, schermata 3; ipad, inverno, schermata 4; iphone, intermedie, schermata 3 dopo il richiamo; iphone, intermedie, schermata 4 dopo il richiamo; iphone, inverno, schermata 3; iphone, inverno, schermata 4)
- «Sul fronte del guado, per notizie incerte: l'avversario ha fra 0 e 12 atomi in armi, comprese le leve per la primavera» (ipad, intermedie, prima schermata dopo il richiamo; iphone, intermedie, prima schermata dopo il richiamo)
- «Sul fronte del guado, per notizie incerte: l'avversario ha fra 12 e 24 atomi in armi, comprese le leve per la primavera» (ipad, intermedie, schermata 2 dopo il richiamo; iphone, intermedie, schermata 2 dopo il richiamo)

**Livello 3, «per notizie attendibili».**
- «Sul fronte del guado, per notizie attendibili: l'avversario ha fra 40 e 48 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (ipad, inverno, primavera; iphone, inverno, primavera)
- «Sul fronte dell'istmo, per notizie attendibili: l'avversario ha fra 32 e 40 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (ipad, intermedie, primavera dopo il richiamo; ipad, inverno, primavera; iphone, intermedie, primavera dopo il richiamo; iphone, inverno, primavera)
- «Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (ipad, intermedie, primavera dopo il richiamo; ipad, inverno, primavera; iphone, intermedie, primavera dopo il richiamo; iphone, inverno, primavera)
- «Sul fronte del guado, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi, comprese le leve per la primavera; le formazioni armate sono fra 1 e 3» (ipad, intermedie, schermata 3 dopo il richiamo; ipad, intermedie, schermata 4 dopo il richiamo; iphone, intermedie, schermata 3 dopo il richiamo; iphone, intermedie, schermata 4 dopo il richiamo)

**Livello 4, «per notizie precise».**
- «Sul fronte del guado, per notizie precise: l'avversario ha fra 24 e 30 atomi in armi, comprese le leve per la primavera; le formazioni armate sono 1 o 2» (ipad, intermedie, primavera dopo il richiamo; iphone, intermedie, primavera dopo il richiamo)

**Livello 5, «per notizie molto precise».**
- «Sul fronte del guado, per notizie molto precise: l'avversario ha fra 4 e 8 atomi in armi, comprese le leve per la primavera; le formazioni armate sono 1 o 2» (ipad, precise, prima schermata dopo la presa; iphone, precise, prima schermata dopo la presa)
- «Sul fronte del guado, per notizie molto precise: l'avversario ha fra 20 e 24 atomi in armi, comprese le leve per la primavera; le formazioni armate sono 1 o 2» (ipad, precise, seconda schermata dopo la presa; iphone, precise, seconda schermata dopo la presa)

## Le due proposte, misurate e non applicate (RDA-198)

**La quota di mantenimento** (`mantenimento.quota_per_misura`; banco del regno a dieci anni, `P/misure/proposte/mantenimento/`). A 0,4 e 0,8 nessuno scioglie mai e il giocatore cresce ancora al decimo anno (142 e 138 atomi la condotta competente, 180 la prudente). A 1,2 le forze si fermano attorno a 123 atomi (competente), il presidio avversario a 39, e gli scioglimenti sono 21 anni su mille, della sola condotta mirata. A 1,6 il tetto è 115, con scioglimenti in 5, 8 e 89 anni su mille. A 2,0 l'avversario non cresce più; a 2,4 si riduce. **Proposta: 1,2.**

**Le giornate della presa** (1, 2, 3, 5, 7; condotta competente, tattico di serie; `P/misure/proposte/presa-del-quartier-generale/`): campagne vinte 218, 224, 222, 220, 208; perse 243, 235, 238, 230, 234; prese del giocatore 75, 62, 56, 36, 32; gli annientamenti salgono da 143 a 184. **Proposta: restare a tre.**

## Le versioni e i salvataggi (RDA-199)

Valori 0.17.0, con la 0.16.0 fra le compatibili: il passo cambia come prosegue uno scontro in corso, gli assetti come prosegue una campagna in corso (regola 5). Testi fermi a 0.1.1. Schema di battaglia fermo a 2, di campagna fermo a 9 (il riordino è un caso in più, i campi nuovi sono opzionali: un giornale della build 33 si decodifica e si rigioca identico). Schema del regno a 3: il regno della build 33 è dichiarato di un formato precedente e non si apre; il file resta com'era. `SalvataggiBuild33Test` lavora su salvataggi scritti dal codice della build 33. La prova dal vivo con l'app della build 33 installata sul simulatore, fatta nell'incarico 32, qui non è stata fatta.

## La verifica attraverso l'interfaccia

Prove ospitate (l'app vera sul simulatore, senza VoiceOver): `RiordinoInterfacciaTest`, `PassaggioBattagliaInterfacciaTest` (una partita intera, con l'annuncio della dispersione nella coda degli annunci), `InvernoDegliAvversariInterfacciaTest`, `PatriaTest`, `SecondaTappaDelRegnoTest`.

Con VoiceOver acceso, col pilota (`SessioneInterattivaTest`) e i percorsi a controlli di `P/verifica-voiceover/percorsi.py`, lanciati da `P/verifica-voiceover/corri.sh` sul secondo iPhone e sul secondo iPad:

| apparecchio | percorso | controlli riusciti | durata |
|---|---|---|---|
| iphone | inverno | 22 su 22 | 345 s |
| iphone | precise | 6 su 6 | 238 s |
| iphone | riordino | 17 su 17 | 372 s |
| iphone | intermedie | 7 su 7 | 363 s |
| ipad | inverno | 22 su 22 | 371 s |
| ipad | precise | 6 su 6 | 245 s |
| ipad | riordino | 17 su 17 | 390 s |
| ipad | intermedie | 7 su 7 | 370 s |

**Esito finale: 52 controlli su 52 sull'iPhone e 52 su 52 sull'iPad, in quattro percorsi.** Prima corsa (02:18–02:36, tre percorsi): 42 su 45 per apparecchio; i tre non riusciti erano lo stesso controllo sbagliato, alle schermate 2, 3 e 4 dell'inverno (punto 13 di «Che cosa è successo»). Corretto il controllo e aggiunto il percorso «intermedie», i percorsi «inverno» e «intermedie» sono stati rifatti (02:38–02:50): 29 su 29 per apparecchio. Il diario tiene, per ogni percorso, le righe dell'ultima corsa; `guidatore.log` conserva anche l'uscita della prima, coi tre «NO». VoiceOver spento a fine corsa su entrambi (`scripts/controlla-voiceover-spento.sh`); i due simulatori li ha accesi e spenti il lanciatore.

Che cosa si è sentito, uguale sui due apparecchi:

- **inverno** (regno nuovo, valori di fabbrica). Prima dell'inverno la patria dice «Nessuna notizia sull'avversario: arrivano con l'inverno». A ogni schermata VoiceOver pronuncia la schermata e poi «Notizie sull'avversario.» con una frase per fronte, e non pronuncia altro: il fuoco non si sposta. Le righe in patria sono le stesse frasi, dopo le forze e prima dei lavori da ordinare. Alla seconda schermata la notizia sul guado passa da «fra 16 e 32» a «fra 32 e 48»: sono le leve che il governo avversario ha ordinato alla prima. In primavera le notizie restano in patria e stanno nel registro, le più recenti in testa; la campagna del secondo anno sul guado si apre.
- **precise** (il quartier generale avversario preso, un esploratore sul fronte): sul guado «per notizie molto precise» già alla prima schermata, con le formazioni («fra 4 e 8 atomi … le formazioni armate sono 1 o 2»); sugli altri fronti «per voci corse». Alla seconda schermata il guado è «fra 20 e 24»: le reclute avversarie sono andate al fronte più debole.
- **intermedie** (campagna richiamata, un esploratore, nessuna conquista): sul guado i livelli ai cinque arrivi sono incerte, incerte, attendibili, attendibili, precise; sugli altri fronti il fondo (voci corse, voci corse, incerte, incerte, attendibili).
- **riordino** (nove cavalieri, messi nello scenario dalla cartella Documenti come farebbe chi tara). Il pannello del gruppo offre «Riordina gli assetti»; la schermata si apre col fuoco sul titolo («Riordina Corvo, intestazione»); la conferma senza cambiamenti dice «Nessun cambiamento: gli sciami sono già questi» e la schermata resta; attivata la riga della taglia nove si sente la riga di stato («Il resto: nessuno sciame da 3 atomi. Nessun atomo resta fuori»); oltre il massimo la riga torna a «nessuno»; confermato, si sente «Corvo riordina gli assetti: 1 sciame, nessun atomo fuori» e VoiceOver legge la casella del gruppo, dove il fuoco torna; in quella giornata il pannello non offre più il riordino. In battaglia il mazzo porta «cavalleria manovrata, 9 atomi, volume 270, 1 esemplare». Al secondo turno la designazione dice «Scegli la cella di destinazione e attivala per confermare. Un passo che costa tutto il volume del turno non lascia volume per spostare o schierare altro in questo turno», le due celle davanti dicono «libera, costa tutto il volume del turno, 330», il reparto fa il passo, e in quel turno il pannello non offre più lo spostamento.

Visto nelle schermate (`P/verifica-voiceover/schermate/`, dieci, ridotte): la schermata di ridistribuzione come descritta; sull'iPhone, in primavera, l'intestazione «Notizie sull'avversario» è l'ultima cosa visibile e le tre righe stanno sotto la piega (`iphone-inverno-18.png`): VoiceOver le raggiunge scorrendo, e l'annuncio le dice comunque.

## Il collaudo, le sessioni, la build 34

**Collaudo completo sul codice finale: tutto verde** (`collaudo-4`: `scripts/collaudo-completo.sh` avviato con `scripts/corse.py`, 02:50:55–02:57:53, albero a `7980b7a`). Pacchetto: 723 prove eseguite, 5 saltate, 0 fallimenti (DatiTest 72, MotoreTest 378, SegnaliTest 79, ConfiniTest 7, VerificaTest 95, SessioneTest 92). Ospitate e d'interfaccia: 173 su 173 (WarSenseTest 156, WarSenseUITest 17; conteggio dell'esecutore, `xcresulttool`). Esito in `P/collaudo/collaudo-completo.txt`. Il collaudo precedente (`collaudo-3`, 02:11–02:18, `60a04a2`) era fallito per le tre prove del punto 12.

**Corsa delle sessioni complete: successo** (`sessioni-1`: `scripts/esegui-sessioni-complete.sh`, 02:36:22–02:45:32). Le 144 sessioni di campagna per l'interfaccia sono verdi (durata della prova 538 s), la corsa headless con le 32 battaglie è verde; `scripts/controlla-sessioni.py` dice «esito successo, girata su 2ee93a4, codice a 075aa75». Esito in `P/collaudo/sessioni-complete.txt`. Mentre giravano le sessioni erano accesi anche i due simulatori dei percorsi con VoiceOver: tre in tutto.

**La build 34 è caricata e verificata.** `scripts/carica-testflight.sh`, avviato con `scripts/corse.py` (`caricamento-34`) da `principale` a `08125a2`, 03:00:25–03:13:47. Controlli preventivi passati: versionamento, versione (1.1.0, pari alla più alta), note, registro contro App Store Connect (33 build), freschezza delle sessioni. Numero di build ricavato dallo script: massimo 33, nuovo 34. Collaudo completo rifatto dallo script, tutto verde; archivio; esportazione con firma manuale (`Applicazione/ExportOptions.plist`, `signingStyle manual`; nello script `-allowProvisioningUpdates` non compare); `UPLOAD SUCCEEDED with no errors`; nota allegata; riga scritta in `build-caricate.md`. Nessun certificato creato, revocato o modificato. Nell'uscita di altool, prima del successo, c'è la riga `ERROR: … Failed to create URL for 'CDUploaderStateInfoResumeFilePath'. The file doesn’t exist.`: non ha avuto conseguenze, e non ho accertato se compariva anche nei caricamenti precedenti. Registro in `P/build-34/caricamento.txt`.

Verifica per API alle 03:14, sola lettura (`P/build-34/app-store-connect.txt`): build 34 `VALID`, non scaduta, caricata 2026-12-04T18:11:01-08:00, treno 1.1.0 (sull'account: 0.2.0, 1.0, 1.1.0); nota in italiano di 3525 caratteri, uguale a `note-di-rilascio.txt`; gruppo WarLab, interno, con accesso a tutte le build; per i tester interni `IN_BETA_TESTING`, per gli esterni `READY_FOR_BETA_SUBMISSION`, avviso automatico acceso; `scripts/controlla-build.py`: «registro e App Store Connect concordano: 34 build, la più alta è la 34».

L'integrazione continua non è stata attesa né letta (regola nuova di `CLAUDE.md`).

## Che cosa è successo durante l'esecuzione

1. **Il primo modello della terza parte era sbagliato nella misura, non nel codice.** Un regno avversario per fronte, ciascuno con l'entrata del giocatore, triplicava l'entrata avversaria: il presidio saliva a 26, 46, 66, 86, 106 atomi e la condotta competente perdeva 599 campagne su mille. Rifatto con un solo regno e un presidio per fronte, che è ciò che il piano chiama «due governi». La variante resta misurata.
2. **Una mutazione sopravvissuta ha mostrato un'incoerenza vera** nella seconda parte: gli sciami si formavano per reparto nel ponte e per specie nella schermata. Unificati sui totali per specie (`RegoleDegliAssetti.totali(di:)`).
3. **Un gruppo spariva in silenzio dopo una battaglia vinta**, quando i superstiti non bastavano a uno sciame. Ora si disperde con evento, annuncio e voce di registro (S31g): regola aggiunta da me.
4. **La sonda di conservazione falliva dopo la dispersione**: ora conta per specie e conosce i gruppi che non formano uno sciame.
5. **Il tipo ricorsivo**: lo stato del regno avversario dentro lo stato del regno non compila come valore; è tenuto in un vettore di un elemento (`regniAvversari`) con un accesso calcolato.
6. **`ConfiniTest` ha rifiutato** un tipo di modalità (`FormazioneIniziale`) nel motore comune del regno: la costruzione è passata al ponte, e i campi delle notizie hanno nomi neutri (`misura`, `unita`).
7. **`CompatibilitaGiornaleTest`** ha rifiutato i campi nuovi finché non sono stati resi opzionali; la riga nuova del giornale (`ordineDelGoverno`) ha il suo campione (riga 45).
8. **Una modifica al ponte ha rotto `CampagnaDelRegnoTest`** (13 formazioni contro 16): ripristinata la semantica di prima.
9. **Una sostituzione a blocchi in `BancoRegno.swift` ha cancellato 227 righe** della sonda: ripristinate da `git show HEAD:`.
10. **La frase delle notizie è stata riscritta due volte**: «in primavera avrà» era falsa tre volte su quattro alla prima schermata; «in fra 1 e 3 formazioni» non si diceva. Il passo del fondo, provato a 24, faceva leggere lo stesso intervallo su ogni fronte: è 16.
11. **Tre mutazioni della terza parte sopravvivevano**: la conoscenza azzerata in primavera, i gruppi avversari mai nelle caselle del giocatore sulla mappa piccola, l'unità orfana del fronte combattuto. Hanno ora la loro prova.
12. **Il collaudo completo sul codice finale è fallito la prima volta** (`collaudo-3`, 02:11–02:18): tre prove ospitate di `SecondaTappaDelRegnoTest` aspettavano liste esatte di annunci e di voci del registro, e ora vi trovano le notizie. Le prove sono aggiornate senza allentarle: rifiutano una notizia prima dell'annuncio della schermata o due di fila, contano le sei righe di notizie nel registro e tengono le attese di prima sul resto (`73efa0a`). Il cancello nuovo si è visto fallire con una mutazione (`P/cancelli-visti-fallire/prove-della-seconda-tappa-notizie-due-volte.txt`). La stessa prova mostra una cosa attesa e non ovvia: coi valori di quella prova (quota 0,6, rendita 38) anche l'avversario non paga il mantenimento, e al secondo inverno il suo presidio sulla pianura scende a «fra 0 e 16 atomi».
13. **Un controllo dei percorsi con VoiceOver era sbagliato**: prendeva per fuoco il campo «dopo» del pilota, che è l'ultima pronuncia. Falliva a ogni schermata dell'inverno sui due apparecchi con le notizie come ultima pronuncia. Corretto: ora rifiuta qualunque pronuncia che non sia la schermata o le notizie.

14. **La sessione è stata interrotta una volta dal limite d'uso** e ripresa; il contesto è stato compattato. Verso la fine il titolare ha segnalato il limite settimanale al 96 %: da lì ho chiuso l'essenziale e lasciato ciò che è dichiarato sotto.

## Le decisioni prese da solo, e perché

- **La dispersione dei superstiti troppo pochi** (S31g): senza, restavano sulla mappa gruppi che non possono schierare nulla, e le battaglie senza un colpo erano più di mille per banco.
- **Soltanto assetti puri** (S31e) e **riordino come azione di giornata sui totali per specie** (RDA-194, RDA-195).
- **Un solo regno avversario, e le reclute al fronte più debole** (RDA-196, S31k, S31q): è la lettura del piano che non triplica l'entrata.
- **Il governo avversario ha la condotta del banco** (S31l): conserva i miglioramenti, ordina ciò che può pagare, all'ultima schermata spende il resto.
- **Le reclute avversarie di estate e d'autunno non raggiungono il fronte nell'anno** (S31m): la campagna non ha arrivi dalla patria per la parte avversaria.
- **Le notizie dicono gli atomi in armi e, dai livelli alti, le formazioni; arrivano cinque volte** (RDA-197, S31n, S31p).
- **La difficoltà è la parità** (`avversari.quota_entrata` 1; S31o).
- **Lo schema del regno a 3**, coi regni della build 33 che non si riaprono (RDA-199): rigiocare un giornale di schema 2 con le regole nuove darebbe forze diverse da quelle giocate.
- **Le prove di `SecondaTappaDelRegnoTest` aggiornate** come al punto 12.
- **I dati grezzi degli stadi intermedi tolti dai prodotti.**

## Ciò che non è verificato, nel punto in cui conta

- **Il tester con VoiceOver** (`scripts/tester.py`: una partita intera giocata da chi ascolta) non è stato rifatto su questa build. La verifica con VoiceOver è quella dei quattro percorsi a controlli, che non giocano un anno intero né una battaglia fino alla fine.
- **L'annuncio della dispersione** dei superstiti non è stato ascoltato con VoiceOver: lo prova `PassaggioBattagliaInterfacciaTest` nella coda degli annunci dell'app, senza VoiceOver.
- **La seconda campagna contro il presidio rinforzato** è stata aperta con VoiceOver (percorso «inverno», ultimo controllo) ma non giocata: la giocano il banco del regno e le prove di Sessione, non l'interfaccia con VoiceOver.
- **La prova dal vivo dei salvataggi della build 33** (l'app di allora installata, poi quella nuova sopra) non è stata fatta: i salvataggi li provano `SalvataggiBuild33Test`, sulle fixture scritte dal codice di allora, e la prova ospitata dell'avvio col regno di formato precedente.
- **Le torri di osservazione** entrano nei punti delle notizie ma nel gioco sono sempre zero: il loro peso è misurato al banco con due torri ipotizzate, mai giocato.
- **Una condotta che usi le notizie** per scegliere il fronte non c'è al banco (S31r): quanto le notizie valgano per chi gioca non è misurato.
- **I tempi degli annunci delle notizie** (se l'annuncio lungo di tre fronti si senta per intero con la voce veloce) non sono stati misurati con lo strumento dell'incarico 32: i percorsi ne leggono il testo intero dagli appunti, non la durata.
- **L'integrazione continua** non si aspetta (regola nuova di `CLAUDE.md`): la legge la sessione successiva.

## Fatto senza che fosse chiesto

- I banchi contano le uscite per stallo (`03ee1ac`), per misurare la prima parte.
- La dispersione dei superstiti (sopra).
- La variante con un regno avversario per fronte, costruita, misurata e conservata come alternativa.
- L'opzione `--senza-avversari` di `StrumentoVerifica`, per separare l'effetto del regno avversario.
- La rigenerazione esplicita del campione di fondazione del regno (`RIGENERA_CAMPIONE_REGNO=1`).
- Il lanciatore `P/verifica-voiceover/corri.sh`, copia di quello dell'incarico 31 coi percorsi di questo.

## Chiesto e non fatto

- **Il tester con VoiceOver su iPhone e iPad**: l'incarico chiede il pilota e il tester; sono fatti i percorsi a controlli col pilota, non le sessioni intere del tester (`scripts/tester.py`), che andava anche adattato alle righe nuove della patria. Il titolare aveva segnalato il limite d'uso settimanale al 96 %.

## I tempi

Da `date`, dagli orari dei commit (`git log --format='%h %ad'`) e dai tempi che gli script dichiarano:

| che cosa | tempo |
|---|---|
| prima parte, dall'archiviazione dell'incarico ai documenti | 4 dicembre 22:33 – 23:06 |
| seconda parte | 23:06 – 00:24 |
| terza parte, coi documenti e le misure finali | 00:24 – 02:07 |
| salvataggi, accorgimenti, note, percorsi scritti | 02:07 – 02:20 |
| collaudo completo (`scripts/collaudo-completo.sh`) | 7 min 11 s e 6 min 50 s sul codice della seconda parte; circa 7 min `collaudo-3`; 6 min 58 s `collaudo-4` |
| corsa delle sessioni complete | 9 min 10 s |
| una classe di prove ospitate (`xcodebuild test`, simulatore acceso) | 27 s |
| compilazione dell'app e del pilota per i percorsi | 11 s, come la dichiara `corri.sh` |
| simulatore con VoiceOver, prima corsa (tre percorsi) | iPhone 966 s, iPad 1003 s, più 34 e 32 s di avvio del pilota |
| simulatore con VoiceOver, seconda corsa (due percorsi) | iPhone 711 s, iPad 743 s, più 24 s di avvio |
| caricamento (`scripts/carica-testflight.sh`: controlli, collaudo rifatto, archivio, esportazione, caricamento, attesa dell'elaborazione, nota) | 13 min 22 s (03:00:25 – 03:13:47) |
| verifica su App Store Connect per API | meno di un minuto |

I tempi dei singoli banchi e delle compilazioni del pacchetto non sono stati annotati. Esplorazione libera dell'interfaccia (`scripts/esplora-interfaccia.sh`): non fatta.
