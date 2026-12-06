# Incarico 35 — resoconto

`P/` sta per `Incarichi/35-2026-12-06-prodotti/`. Ramo di lavoro `incarico-35`, partito da `principale` a `fcb3403`.

## In testa

- **Non c'è build.** Nessun caricamento, nessuna versione toccata: valori 0.18.0, testi 0.1.1, schemi 2, 9 e 3 come all'inizio. Il gioco sul principale non è cambiato: le sole modifiche al codice sono nel modulo `Verifica` (il banco) e nel flusso dell'integrazione continua.
- **La proposta** è `Proposte/stratega-dell-avversario.md`; **le domande per il titolare**, dieci, sono `Proposte/domande-per-il-titolare-sullo-stratega.md`.
- **La condotta ingenua è nel banco sul principale** (`79c14b0`), con la misura di chi ha cercato ogni battaglia. Sulla build di oggi, banco del regno, tattico di serie, mille anni: 1605 battaglie, 1439 cercate da lei, 915 campagne vinte, nessuna perduta, 85 interrotte dall'inverno (`P/misure/tabelle.txt`, variante `oggi`).
- **L'ingenua, com'è definita dall'incarico, non riproduce la partita senza battaglie.** Chi entra nel quartier generale avversario combatte e vince. La partita del tester la riproduce una condotta che arriva accanto e non entra, che ho tenuto nella sola copia di laboratorio («in attesa»): 937 campagne su mille interrotte dall'inverno, e nella misura della frequenza nessuna battaglia in 200 partite di 730 giornate sulle mappe media e grande.
- **Tre premesse dell'incarico non reggono come sono scritte**; sono in «Le premesse», sotto.
- **Un difetto del gioco di oggi trovato misurando, non corretto**: il quartier generale avversario si apre senza una formazione armata in 324 campagne su mille contro l'ingenua (S32a; domanda 1).
- **Trentasei varianti misurate**, tutte quelle di laboratorio con lo stesso binario. La copia di laboratorio è consegnata come differenza, e la differenza ricostruita ridà una variante byte per byte.
- **Collaudo completo in locale: tutto verde**, 174 prove ospitate e d'interfaccia su 174 (`P/collaudo/collaudo-completo.txt`). L'integrazione continua non l'ho attesa.

## Lo stato di partenza

`git fetch`, poi `git rev-parse principale origin/principale`: `fcb3403` entrambi; `git status`: albero pulito; un solo ramo remoto. Valori 0.18.0 con la 0.17.0 e la 0.16.0 fra le compatibili, testi 0.1.1 (`Codice/Sources/Contenuti/*/manifest.json`); `schemaCorrente` 2, 9 e 3 (`Codice/Sources/Sessione/Giornale.swift`); ultimo RDA 201, ultimo scostamento S31r. Come l'incarico dichiara.

## Le versioni della macchina

macOS 27.0.1 (26A434), Xcode 27.2 (27B52), Swift 6.4.2 (`sw_vers`, `xcodebuild -version`, `swift --version`); runtime dei simulatori iOS 27.0 (24A434) e iOS 26.5 (`xcrun simctl list runtimes`). Un solo simulatore usato, dal collaudo: «WarSense iPhone Air» C86CB490…; a collaudo finito era acceso e l'ho spento (`xcrun simctl shutdown` su quel solo identificativo); alle 16:17 e alle 16:21 non ne risultava acceso nessun altro (`xcrun simctl list devices`). Che cosa fosse acceso durante il collaudo non l'ho guardato.

## Dove stanno la proposta e le domande

- `Proposte/stratega-dell-avversario.md` — la proposta, in registro tecnico: che cosa fa oggi l'avversario, i due livelli con le opzioni misurate e la raccomandazione, gli ufficiali, le due modalità, le scorte, che cosa toccherebbe la costruzione, i limiti delle misure.
- `Proposte/domande-per-il-titolare-sullo-stratega.md` — dieci domande in lingua piana, ciascuna con l'opzione consigliata per prima.

## Una riga per modifica

- `b63910e` — `Incarichi/35-2026-12-06-stratega-dell-avversario-proposta-misurata-incarico.md`, `Incarichi/README.md`
- `79c14b0` — `Codice/Sources/Verifica/CondottaIngenua.swift`, `Codice/Sources/Verifica/MisuraFrequenzaBattaglie.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Codice/Tests/VerificaTest/CondottaIngenuaTest.swift`, `P/cancelli-visti-fallire/condotta-ingenua-mutazioni.txt`, `P/cancelli-visti-fallire/mutazioni.py`
- `8b10cdf` — `.github/workflows/collaudo.yml`, `P/integrazione-continua/prova-del-download.py`, `P/integrazione-continua/prova-del-download.txt`
- `f2336ab` — `P/misure/` (36 cartelle di variante, `corri.sh`, `lotto.sh`, `alleggerisci.py`, `tabelle.py`, `tabelle.txt`, `confronto.txt`, `uguaglianza.py`, `uguaglianza.txt`), `P/laboratorio/` (`LEGGIMI.md`, `differenza.diff`, `base.txt`, `ricostruisci.sh`, `ricostruzione-provata.txt`, `varianti.txt`), `P/cancelli-visti-fallire/uguaglianza-vista-rifiutare.txt`, `P/collaudo/collaudo-completo.txt`
- `2d4c9a4` — `Proposte/stratega-dell-avversario.md`, `Proposte/domande-per-il-titolare-sullo-stratega.md`
- `8afd432` — `Fondamenta/03-dati.md`, `Fondamenta/05-architettura-tecnica.md`, `Fondamenta/matrice-di-copertura.md`, `Fondamenta/registro-decisioni-architetturali.md`, `registro-scostamenti.md`
- il commit che porta questo resoconto e `P/README.md`

## Le premesse dell'incarico, verificate prima di misurare

1. **«238 volte su mille anni, 62 delle quali senza combattere»**: sono i numeri della build 34 (dati grezzi di `Incarichi/33-2026-12-04-prodotti/misure/4-con-il-regno-avversario/regno`, contati a mano con uno script non consegnato). Sulla build 35 sono 243 e 61 (`tabelle.txt`, `oggi`, tabella «il quartier generale avversario all'apertura»).
2. **«Arrivano davanti al quartier generale avversario senza provviste e si fermano»**: nel Motore non c'è un'autonomia in giorni di viveri (01 §5.6.5 non è costruito). Le provviste mancano soltanto per il taglio di 01 §5.2.2.2, e accanto al quartier generale avversario il gruppo è tagliato a ogni chiusura dalle formazioni avversarie sulla sua riga. S32b.
3. **«Due volte due anni interi senza combattere»**: letti i diari `Incarichi/34-2026-12-06-prodotti/tester/{iphone,ipad}/due-anni/diario-piccola.jsonl`. Il tester (argomenti «piccola 12 regno due-anni contatto») ha dato ordini nelle prime 12 giornate, marciando ogni gruppo verso nord nella propria colonna, e ha chiuso le altre 78 col comando. Lupo è rimasto in riga 1, casella 3, accanto al quartier generale avversario, senza entrarvi; il presidio non è uscito.
4. **«La condotta ha un solo valore di carattere, l'aggressività»**: `condotta-campagna.json` ne ha cinque (03 §4.12.2 nomina «gli altri pesi»). Nessuno è di un ufficiale. S32c.
5. **«Il presidio avversario non esce mai»**: non esce quando sa di una formazione armata entro tre caselle dal proprio quartier generale. Altrimenti marcia su quello del giocatore: contro la condotta competente 1154 battaglie su 1338 le ha cercate l'avversario.

## Le misure: la tabella, i dati grezzi, lo strumento

Strumento di tutte: `StrumentoVerifica`, banco del regno (`--regno 200 --anni 5`) e misura della frequenza (`--frequenza-battaglie 200 --giornate-massime 730`), ciascuno col tattico di serie e con `--tattico-pari`; lanciati da `P/misure/corri.sh`, una variante per chiamata, e per le varianti di laboratorio da `P/misure/lotto.sh`. Tabelle: `P/misure/tabelle.txt` (6916 righe) e `P/misure/confronto.txt`, prodotte da `P/misure/tabelle.py`. Dati grezzi: `P/misure/<variante>/{regno,regno-tattico-pari,frequenza,frequenza-tattico-pari}/*.jsonl.gz`.

| misura | variante (cartella dei dati) | binario |
|---|---|---|
| la build di oggi, quattro condotte | `oggi` | `Codice/.build/release/StrumentoVerifica`, principale |
| la build di oggi con la condotta «in attesa» | `oggi-con-la-condotta-in-attesa` | copia di laboratorio, senza opzioni |
| la build di oggi, altre due scelte del fronte | `banco-fronte-stesso`, `banco-fronte-debole` | copia di laboratorio |
| la sortita, sette forme | `campagna-sortita-1`, `-3`, `-3-con-guardia`, `-1-contro-chi-non-lo-supera`, `-3-contro-chi-non-lo-supera`, `-3-se-ha-una-volta-e-mezza-la-forza`, `-3-se-non-vede-piu-formazioni-di-quante-ne-ha` | copia di laboratorio |
| il presidio sul quartier generale | `campagna-presidio-sul-quartier-generale` | copia di laboratorio |
| segue la minaccia | `regno-segue-la-minaccia`, `-fronte-stesso`, `-fronte-debole`, `-e-sposta-fronte-stesso`, `-e-sposta-fronte-debole` | copia di laboratorio |
| la riserva | `regno-riserva-subito`, `-in-5-giornate`, `-in-10-giornate`, `-con-l-estate`, `-in-5-giornate-fronte-debole`, `regno-riserva-meta-in-5-giornate` | copia di laboratorio |
| tutti accorrono | `regno-accorre-in-5-giornate`, `-in-10-giornate`, `-con-l-estate` | copia di laboratorio |
| le reclute tardive | `regno-leve-tardive` | copia di laboratorio |
| le scorte, limite superiore | `stima-scorte-senza-taglio` | copia di laboratorio |
| i due livelli insieme | `insieme-consigliato`, `-fronte-debole`, `-fronte-stesso`, `insieme-riserva`, `-fronte-debole`, `insieme-riserva-senza-conoscere-la-forza`, `insieme-accorre`, `-fronte-debole` | copia di laboratorio |

Per ogni variante e ogni condotta `tabelle.txt` porta ciò che l'incarico chiede: le battaglie per anno e per fronte e chi le ha cercate; le campagne vinte, perse e interrotte; le prese del quartier generale nelle due direzioni; le battaglie senza un colpo e le campagne ferme su una battaglia che non finisce. In tutte le trentasei varianti del banco del regno, coi due tattici: nessuna campagna ferma e nessun anno con violazioni (`confronto.txt`, colonne «campagne ferme» e «anni con violazioni», somme zero); le battaglie senza un colpo sono della sola condotta competente, da 3 su mille anni (`regno-segue-la-minaccia-e-sposta-fronte-debole`) a 82 (`insieme-accorre`), e 13 in `oggi`. Nella misura della frequenza nessuna partita ferma e nessuna con violazioni, in nessuna variante (contato a mano sui dati grezzi con uno script non consegnato; le colonne sono in `tabelle.txt`).

**Le uguaglianze** (`P/misure/uguaglianza.txt`, da `uguaglianza.py`): le tre condotte di prima danno oggi i dati grezzi dell'incarico 34 campo per campo (banco del regno, 3000 righe per tattico) e lo stesso rapporto della frequenza; le 4000 e 2400 righe del principale sono identiche a quelle della copia senza opzioni; in 572 800 righe la somma di chi ha cercato è il numero delle battaglie. Lo script si è visto rifiutare su una copia alterata (`P/cancelli-visti-fallire/uguaglianza-vista-rifiutare.txt`). Prima di aggiungere la condotta, i dati grezzi del principale erano identici byte per byte a quelli dell'incarico 34 (`cmp`, non conservato fra i prodotti).

**Le scorte della tappa 4**: stimate senza costruirle. Da sole non cambierebbero il quadro di oggi, perché oggi nessun gruppo si ferma per l'autonomia (premessa 2) e le scorte non toccano il taglio (01 §5.6.5.2). Limite superiore misurato, col giocatore che non patisce mai il taglio (`stima-scorte-senza-taglio`): ingenua 923 campagne vinte contro 915, stesse 1605 battaglie; «in attesa» 66 contro 61, 505 battaglie contro 526.

## La copia di laboratorio: la differenza consegnata

Una copia sola, con le varianti a interruttore (`StrumentoVerifica --lab chiave=valore,…`): `P/laboratorio/differenza.diff` (765 righe, 13 file, 36 marcature `LABORATORIO`), da applicare al commit di `P/laboratorio/base.txt` (`79c14b0`); `P/laboratorio/ricostruisci.sh` la rifà e la compila; `P/laboratorio/LEGGIMI.md` elenca le opzioni; `P/laboratorio/varianti.txt` le varianti. Verificato: la differenza applicata al commit di base dà i sorgenti della copia file per file (`diff -r`), e la copia ricostruita e ricompilata rifà il banco del regno di `insieme-consigliato` identico byte per byte a quello consegnato (`P/laboratorio/ricostruzione-provata.txt`). La copia stava in `Applicazione/build-interattivo/lab35`, esclusa da `.gitignore`; a consegna fatta l'ho tolta dalla macchina.

## Che cosa è successo durante l'esecuzione

Le ore sono quelle della macchina (`date`, gli orari dei commit, i registri di `scripts/corse.py`).

1. 14:19–14:21, stato di partenza verificato, ramo, incarico archiviato (`b63910e`).
2. 14:22–14:24, `StrumentoVerifica` compilato in release dal principale (31,5 s) e la base rifatta: dati grezzi identici byte per byte a quelli dell'incarico 34 (banco del regno 5 s per tattico, frequenza 10 s).
3. 14:24–14:32, lette le regole del rifornimento e dell'innesco nel Motore e i diari del tester: da lì le premesse 2 e 3.
4. 14:32–14:37, la condotta ingenua e la misura di chi cerca la battaglia. Prima corsa: l'ingenua vince 915 campagne su mille. Non è la partita senza battaglie, e l'ho preso per un fatto da riferire e non per un errore della condotta, dopo aver riletto le tre frasi dell'incarico contro il codice.
5. 14:33–14:35, le otto prove nuove verdi al primo tentativo; otto mutazioni, otto uccise (34 s); pacchetto intero verde (52 s).
6. 14:37–14:44, la copia di laboratorio (prima compilazione 33 s). Senza opzioni riproduce il principale.
7. 14:45–14:53, primo lotto, dodici varianti. Tre cose ne sono uscite. La sortita «sempre» regala le campagne. Le varianti con gli arrivi avversari segnavano `rientrati_non_accolti`: era la sonda del banco, che contava fra gli arrivi del giocatore anche quelli avversari mai giunti; corretta nella copia, e tutte le varianti rifatte. «Segue la minaccia» non mostrava nulla, perché il banco fa ruotare i fronti (S31r): ho aggiunto alla copia le due altre scelte del fronte.
8. 14:53–15:03, secondo lotto, tredici varianti, con la sortita che guarda la forza e la stima delle scorte.
9. 15:03–15:10, guardando anno per anno la variante in cui tutti accorrono ho visto le prese senza battaglia concentrate negli anni dopo una sconfitta dell'avversario, e risalendo ho trovato che accade anche sul gioco di oggi: il quartier generale che si apre senza presidio (S32a). Aggiunta alla copia l'opzione che lo corregge, e il campo che lo misura.
10. 15:10–15:42, lotto di trenta varianti con la copia compilata allora.
11. 15:43–16:05, aggiunta la sortita che conta le formazioni, la sola che non dà all'avversario una conoscenza nuova; ricompilata la copia e rifatto l'INTERO lotto, trentadue varianti, perché tutte venissero dallo stesso binario. I 120 file di dati grezzi comuni ai due lotti sono identici per impronta SHA-256 (confronto fatto a mano con `shasum`, non conservato). Poi le tre varianti dell'insieme raccomandato, con lo stesso binario (33 s ciascuna).
12. La raccomandazione sulla conoscenza della forza è cambiata dopo quella misura: la prima stesura della proposta consigliava la stima a grandi linee per le due parti, che cambia 02 §6.4.1 e 01 §9.3.7; la sortita che conta le formazioni rende quanto l'altra nell'insieme dei due livelli e non tocca i documenti, ed è diventata la consigliata.
13. Nella prima stesura della proposta avevo scritto che nella variante «tutti accorrono» il giocatore prende 605 quartieri generali «quasi tutti senza battaglia»: la tabella dice 425 su 605, e il testo è corretto. Avevo anche scritto 12 giornate per la durata mediana sul guado: sono 11,5.
14. 16:09–16:17, collaudo completo, tutto verde. Nell'uscita compare più volte la riga di `xcodebuild` «error: the following command failed with exit code 0 but produced no further output», accanto a compilazioni che danno soltanto avvertenze: non ha avuto conseguenze; non ho accertato se compariva nei collaudi precedenti.
15. I prodotti erano a 19,97 megabyte. 54 file di dati grezzi su 144 erano uguali byte per byte a quello di un'altra variante (le opzioni del regno non toccano la misura della frequenza): sostituiti da un rimando (`alleggerisci.py`), con `tabelle.txt` e `confronto.txt` identici prima e dopo (`cmp`). Ora 17,7 megabyte (somma dei byte dei file, contata con `stat`).
16. `scripts/controlla-note.py --senza-programma`, com'è nell'integrazione continua: «i documenti consegnati reggono a tutti i controlli». Per intero rifiuta per la freschezza: `note-di-rilascio.txt` (`7287f10`) è più vecchia dell'ultimo commit che tocca il codice (`79c14b0`, il banco). Il comportamento del gioco non è cambiato e non ho toccato la nota: al prossimo caricamento va riletta, come a ogni build.

## Le decisioni prese da solo, e perché

1. **Come le tre frasi dell'incarico diventano la condotta ingenua** (RDA-202): «dritta» è la casella che più avvicina, con le righe che contano il doppio, come nel tester; «si ferma quando le provviste finiscono» è la sosta con raccolta già al primo giorno senza provviste, quando la marcia sarebbe ancora valida; «combatte soltanto quando lo raggiunge o quando viene raggiunta» è non entrare dove vede una formazione armata fuori dal quartier generale avversario. Un giorno su quattro, col seme, chi avanzerebbe resta, come nella condotta mirata: senza, ogni fronte darebbe una partita sola.
2. **La condotta «in attesa» soltanto nella copia di laboratorio.** L'incarico definisce la condotta che entra sul principale; quella che riproduce il tester è una seconda cosa, e l'ho tenuta fuori dal principale lasciando al titolare di dire se ci va.
3. **Chi ha cercato la battaglia lo dice il Motore**, non una ricostruzione del banco: il primo occupante della battaglia in sospeso, e gli eventi della chiusura per distinguere i due che arrivano insieme. Si contano le sole battaglie combattute.
4. **Una copia di laboratorio con le varianti a interruttore**, invece di una copia per variante: l'incarico chiede di misurare anche i due livelli insieme, e così ogni variante viene dallo stesso binario.
5. **Le due altre scelte del fronte nel banco di laboratorio**: senza, la distribuzione fra i fronti non si poteva misurare.
6. **Le varianti del regno provate**: quattro regole (segue la minaccia, riserva intera, riserva di metà, tutti accorrono), quattro ritardi, le reclute tardive. «Tutti accorrono» non era fra le cose chieste: l'ho provata perché con una campagna l'anno è la concentrazione più diretta, e ha mostrato il suo costo.
7. **L'insieme raccomandato misurato com'è raccomandato**, dopo aver visto che gli insiemi già misurati non coincidevano con le opzioni consigliate una per una.
8. **I dati grezzi compressi, e i duplicati sostituiti da un rimando**, per stare nei venti megabyte senza togliere varianti.
9. **Le registrazioni nei documenti**: 03 §10.15 e A §12.12 (il banco), RDA-202, S32. Nessun punto di gioco è toccato; le versioni dei documenti 03 e 05 salgono per il solo programma di verifica.
10. **Il download di xcodegen come ciclo esplicito**, e non con `curl --retry`: ogni tentativo riscarica da capo e vale soltanto con l'impronta verificata, sicché un archivio troncato non passa al tentativo dopo.
11. **Il simulatore del collaudo spento** a corsa finita, e la copia di laboratorio tolta dalla macchina: entrambe cose create da questa sessione.

## Ciò che non è verificato, nel punto in cui conta

- **Nessuna variante è stata giocata dall'interfaccia**, né ascoltata: sono misure di banco su una copia senza testi, annunci, giornali né schermate. La regola di lavoro «si verifica su partite giocate attraverso l'interfaccia» qui non ha oggetto sul principale, dove il gioco non cambia; l'avrà alla costruzione.
- **Le prove del pacchetto non sono state eseguite sulla copia di laboratorio.** Le sue sonde sono adattate in tre punti, dichiarati in `P/laboratorio/LEGGIMI.md`.
- **Gli ufficiali e il modo in cui si sentono** (proposta §5, domande 9 e 10) sono disegno: nulla è costruito, nulla è misurato, nessun tempo di pronuncia.
- **La stima a grandi linee della consistenza** (domanda 8, opzione B) è misurata con la consistenza esatta.
- **La chiamata della riserva al primo avvistamento**, invece che all'apertura della campagna, non è misurata; né la chiamata dalla patria per il giocatore, che nessuna condotta del banco userebbe.
- **Oltre i cinque anni** il banco non gioca.
- **La corsa #77 dell'integrazione continua non l'ho letta**: la correzione segue ciò che l'incarico ne dice. Il blocco di comandi è provato in locale con un servitore finto, non su GitHub; la prima corsa vera sarà quella della spinta di questo incarico, che non ho atteso.
- **Che cosa fosse acceso sulla macchina durante il collaudo** non l'ho guardato.

---

## Fatto senza che fosse chiesto

- La condotta «in attesa», nella copia di laboratorio.
- I due conti a ogni chiusura di giornata: le giornate fronte a fronte e le giornate-gruppo senza provviste.
- Il quartier generale senza presidio: trovato, misurato, con la variante che lo corregge (S32a, domanda 1).
- Le due altre scelte del fronte per il giocatore del banco, nella copia.
- La variante «tutti accorrono».
- `uguaglianza.py`, col suo rifiuto visto, e la prova di ricostruzione della copia.
- `alleggerisci.py`.
- S32, RDA-202, 03 §10.15, A §12.12, la riga della matrice.

## Chiesto e non fatto

- **La condotta ingenua che riproduce la partita senza battaglie.** La condotta chiesta è costruita com'è descritta, e non la riproduce; la riproduce l'altra, che è nella copia.
- **Varianti non provate**, o provate soltanto con un binario precedente e non consegnate: la sortita entro due caselle e la sortita accanto con la guardia (primo lotto, tolte); «segue la minaccia» con lo spostamento e i fronti a rotazione (tolta: contro chi ruota non dice nulla); la riserva di metà con ritardi diversi da cinque giornate; «tutti accorrono» con un giudizio su quando conviene; più ufficiali di carattere diverso nello stesso regno; la sortita che conta le formazioni col raggio di una casella.
- **Le battaglie «per anno e per fronte»** sono in `tabelle.txt` per fronte sulla somma dei cinque anni, e per anno sulla somma dei fronti nella tabella «l'avversario anno per anno», che porta le campagne e non le battaglie: l'incrocio anno per fronte delle battaglie non è tabulato. Si ricava dai dati grezzi.

## Tempi

- **Compilazione**: `StrumentoVerifica` in release dal principale 31,5 s, poi 13,8 s; la copia di laboratorio 33,1 s la prima volta e 12–31 s le sei successive; la copia ricostruita 33,0 s (tempi dichiarati da `swift build`).
- **Prove del pacchetto**: 52 s l'intero pacchetto (14:34:28–14:35:20, `date`); otto mutazioni in 34 s.
- **Collaudo completo**: 7 min 35 s (16:09:22–16:16:57, registro di `scripts/corse.py` e ora dell'ultima scrittura dell'uscita), tutto verde: pacchetto 743 prove eseguite (105, 92, 81, 386, 72 e 7 per bersaglio; somma fatta a mano), 5 saltate, 0 fallite; 174 ospitate e d'interfaccia su 174.
- **Simulatore**: soltanto quello del collaudo, dentro quei 7 min 35 s. Nessuna sessione con VoiceOver.
- **Banchi**: `oggi` 28 s per le quattro corse; le varianti di laboratorio da 16 a 89 s ciascuna (`corsa.txt`); i lotti 14:45:18–14:52:54 (dodici), 14:53:37–15:02:48 (tredici), 15:10:47–15:41:36 (trenta), 15:43:43–16:05:17 (trentadue).
- **Caricamento**: nessuno.
- **Esplorazione dell'interfaccia**: nessuna.
- L'intera sessione dalle 14:19 alle 16:30 circa.
