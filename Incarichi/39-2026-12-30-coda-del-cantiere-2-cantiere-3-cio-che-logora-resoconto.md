# Incarico 39 — resoconto

Coda del cantiere 2, poi il cantiere 3 «ciò che logora», prima parte. Ramo `incarico-39`, fuso su `principale`. Sessione del 30 e 31 dicembre 2026.

## 1. Stato di partenza, verificato prima di cominciare

`git rev-parse principale origin/principale`: `bec49b6` tutti e due; albero pulito (`git status --short` vuoto). Build 38 da `ab8e1d2` (`build-caricate.md`); `git diff --stat ab8e1d2 bec49b6 -- Codice Applicazione` è vuoto: il codice del principale era quello della build 38. Valori 0.21.0 e testi 0.1.1 (i due `manifest.json`), schemi 2, 9 e 5 (`SalvataggiBuild33Test`), linea di base al commit `1fd5b57` (`Bilanciamento/linea-di-base/metriche.json`, voce `origine`). Tutto come l'incarico dichiarava.

## 2. Le modifiche, una riga ciascuna

Coda del cantiere 2.

- `7660138` — `Incarichi/39-2026-12-30-coda-del-cantiere-2-cantiere-3-cio-che-logora-incarico.md`, `Incarichi/README.md`: l'incarico verbatim e l'indice.
- `57f9006` — `Codice/Sources/Motore/ScenarioCampagna.swift`, `StatoCampagna.swift`: la terza edizione delle regole di campagna, vuota, base comune ai due rami.
- `1a49859` — `Codice/Sources/Motore/ForzeDelRegno.swift`, `MotoreRegno.swift`, `PonteRegnoCampagna.swift`, `Codice/Sources/Verifica/BancoRegno.swift`, `Verifica/Bilanciamento/{Profilo,MotoreDelleCorse,DatiGrezzi}.swift`, `scripts/bilanciamento.py`, `Bilanciamento/{piano,profili}.json`, `Codice/Tests/MotoreTest/ReclutePronteTest.swift`: S36i.
- `f1acf64`, `942946d`, `cbfd7d9` — `Codice/Sources/Motore/MosseOsservate.swift` e ciò che la usa, i testi delle voci d'avvio, `Codice/Tests/MotoreTest/MosseOsservateTest.swift`, la sonda `mossa_non_vera`: S36a e la prima parte di S36b (sotto-agente).
- `6224fd4` — la presentazione dell'ufficiale in `Applicazione/Sorgenti/SchermataBattaglia.swift` e nella vista: seconda parte di S36b (sotto-agente).
- `6ce8f81`, `8f383c3`, `bfa7aaa` — il rotore «Fronti attivi» in `Applicazione/Sorgenti/SchermataMappaCampagna.swift` e `SchermataCampagne.swift`, le prove ospitate, `Fondamenta/02-accessibilita.md` alla 2.16, RDA-221–223, i prodotti in `Incarichi/39-2026-12-30-prodotti/coda-del-cantiere-2/`: S36g (sotto-agente).
- `fb46623` — la fusione di `incarico-39-interfaccia` in `incarico-39`.

Cantiere 3.

- `0946487` — i viveri e la privazione nel Motore: `Codice/Sources/Motore/{MotoreCampagna,StatoCampagna,ComandiCampagna,ImprontaCampagna,StrategaDiFronte,CondottaAvversaria,InterrogazioniCampagna,MotoreBattaglia,ScenarioBattaglia,StatoBattaglia,Impronta,PonteCampagnaBattaglia}.swift`, `Codice/Sources/Dati/{Valori,ValoriCampagna,CaricatoreValori,CaricatoreCampagna}.swift`, `Codice/Sources/Contenuti/Valori/{viveri-campagna,combattimento,stratega-campagna}.json`, i testi, `Codice/Sources/Verifica/InvariantiCampagna.swift` e il banco, `Codice/Tests/MotoreTest/ViveriTest.swift`.
- `2f0d2de` — i viveri nell'interfaccia (`Applicazione/Sorgenti/{CostruttoreAnnunci,CostruttoreAnnunciCampagna,SchermataBattaglia}.swift`), `Applicazione/ProveOspitate/ViveriNellInterfacciaTest.swift`, `scripts/tester.py`, i valori a 0.22.0, `Codice/Tests/SessioneTest/{CopioniBuild38,SalvataggiBuild38Test}.swift` con la fixture `SalvataggioRegnoBuild38/`.
- `61861bf` — la regola scelta della sortita (`Codice/Sources/Motore/StrategaDiFronte.swift`), `Bilanciamento/{profili,difetti-noti}.json`, la variante di laboratorio in `Verifica/Bilanciamento/{Profilo,MotoreDelleCorse}.swift`, `scripts/sessione-da-tester.sh` (`TESTER_PREPARA`), `Fondamenta/01-progetto-del-gioco.md` alla 3.17.
- `536673f` — il richiamo oltre la portata della catena: `Codice/Sources/Motore/{MotoreCampagna,PresaDelQuartierGenerale}.swift`, `Codice/Sources/Segnali/SignificatiCampagna.swift`, il testo `richiamo.nemico_alle_spalle`, le prove.
- `c72d0ba`, `4f53867` — `Bilanciamento/linea-di-base/` (la seconda è quella che vale, al commit `536673f`), `Bilanciamento/traguardi.json`, `Bilanciamento/LEGGIMI.md`, `Fondamenta/{02-accessibilita,03-dati,05-architettura-tecnica}.md`, `memoria-infrastruttura.md`.
- `70b4c90` — `Fondamenta/registro-decisioni-architetturali.md` (RDA-224–229), `registro-scostamenti.md` (S36i chiuso, S37), `Fondamenta/progetto-d-insieme.md` alla 1.4, `valori-provvisori.md`, `Incarichi/39-2026-12-30-prodotti/tester/sintesi.py`.
⟦COMMIT FINALI⟧

## 3. Che cosa è successo durante l'esecuzione

**Due rami in parallelo.** La coda d'interfaccia del cantiere 2 (S36a, S36b, S36g) l'ha costruita un sotto-agente in un albero di lavoro suo (`.claude/worktrees/`, ramo `incarico-39-interfaccia`), mentre il ramo principale dell'incarico faceva S36i e il cantiere 3. I due rami partivano da `57f9006`, che dà a entrambi la terza edizione delle regole senza regole. Il sotto-agente ha riferito `swift test -j 4`: 838 passate, 0 fallite, 6 saltate; 181 prove ospitate su 181 senza le 144 sessioni complete; 14 d'interfaccia su 14; sette cancelli visti fallire. Di quei numeri ho ricontrollato soltanto ciò che il collaudo completo ricontrolla sul ramo fuso (qui sotto). La fusione (`fb46623`) ha dovuto comporre a mano i file che i due rami avevano toccato entrambi — eventi, registro, impronta e sonda di campagna, i testi, e le prove che li elencano (`git show --name-only fb46623`) —; impronte dei Contenuti e progetto Xcode rigenerati dopo. Sul ramo fuso `swift test -j 6` ha dato 861 passate e 0 fallite prima di proseguire.

**L'interruzione.** Il 30 dicembre verso le 20:05 la sessione ha raggiunto il limite d'uso, coi viveri costruiti nel Motore e non misurati. Ho committato e spinto lo stato com'era (`0946487`), con una nota di ripresa nella sezione 11 del progetto d'insieme, e avvisato il sotto-agente. Alla ripresa la nota è stata sostituita dallo stato vero (`70b4c90`).

**Le corse del bilanciamento.** Sei corse di prova con `scripts/bilanciamento.py confronta` contro la linea di base della build 38, poi due volte `base`. Tutte con `WARSENSE_PROCESSORI=6`, avviate con `scripts/corse.py`.

| corsa | che cosa provava | corse | anni con violazioni | secondi |
|---|---|---|---|---|
| a | S36i, profili che aprono con le reclute | 14 700 | 26 738 | 302,9 |
| b | la stessa, sonda del regno corretta | 14 700 | 0 | 319,8 |
| c | i viveri, senza che le condotte ne tengano conto | 14 700 | 0 | 337,4 |
| d | regole complete; sortita contro una sola minaccia affamata; coefficienti 0,85/1,15 e 0,7/1,3 | 15 100 | 0 | 320,2 |
| e | sortita quando ogni minaccia è affamata, a una giornata; coefficienti 0,8/1,2 e 0,6/1,4; soglia delle reclute 1000 | 15 100 | 0 | 312,8 |
| f | la stessa, andata entro le giornate della presa; soglia delle reclute 750 | 15 100 | 0 | 302,9 |
| base, `61861bf` | la configurazione di f | 15 100 | 0 | 307,3 |
| base, `536673f` | dopo la correzione del richiamo | 15 100 | 0 | 309,0 |

I numeri della tabella sono le righe `corse.corse=…` e `corse.secondi=…` che lo strumento stampa, copiate in `Incarichi/39-2026-12-30-prodotti/bilanciamento/`. Nessuna corsa ferma in nessuna delle otto.

La corsa a ha riferito `chiamata_fuori_regola` in 26 738 anni: non era il gioco, era la sonda del regno, che codificava la regola di prima (una recluta non si chiama). Aggiornata la sonda, col suo mutante (`MondoNelBancoTest`).

La corsa f e la prima `base` danno le stesse grandezze (confrontate voce per voce: profili, bivi, specchio, tutti i profili): la corsa f girava sull'albero non ancora committato che è diventato `61861bf`. La seconda `base` differisce dalla prima in 778 grandezze su 21 283, tutte del profilo prudente — il solo del tronco che richiama l'esercito —, dei bivi «ritirarsi» e «chiamata dalla patria» del prudente, e dei totali di tutti i profili (conteggio fatto con uno script di confronto sui due `metriche.json`, non con lo strumento).

**Il collaudo completo, due giri.** Il primo (`70b4c90`): pacchetto verde, sul simulatore 202 prove eseguite, 201 passate, 1 fallita (`scripts/conta-prove.sh`, da xcresulttool), uscita 65. Falliva `CompletamentoDellaCampagnaTest.test_02_6_5_5_il_richiamo_impedito_dichiara_il_perche`, e aveva ragione: coi viveri, oltre la portata della catena `rifornimentoTagliato` è falso, e con lui era caduto l'impedimento del richiamo, che è una regola del titolare (01 §5.18.2). Corretto in `536673f` separando la geometria (`nemicoAlleSpalle`) dall'effetto sui viveri; oltre la portata il motivo è una frase nuova, «ha l'avversario alle spalle», e la prova ospitata aspetta quella. La prova del pacchetto che avrebbe dovuto accorgersene non esisteva: l'ho aggiunta (`ViveriTest`) e vista fallire con la regola sbagliata. Il secondo giro (`4f53867`): pacchetto 866 passate, 0 fallite, 7 saltate (contate sulle righe «Test Case» dell'uscita di `swift test`); simulatore 202 eseguite, 202 passate (185 ospitate, 17 d'interfaccia; `scripts/conta-prove.sh`); uscita 0. Le due uscite, ridotte, sono in `Incarichi/39-2026-12-30-prodotti/collaudo/`.

**Altri fallimenti, risolti.** `xcodebuild build-for-testing`, al primo giro dopo la fusione: quattordici righe «failed with exit code 0 but produced no further output» e uscita 0; il secondo giro pulito, senza toccare nulla. Non l'ho più rivisto e non ne conosco la causa. Un gruppo in sosta rientrato nella propria metà conservava i viveri contati: corretto prima del commit dei viveri (da che cosa sia emerso, se dalla sonda o da una prova, non lo ricordo: è accaduto prima dell'interruzione). La prova ospitata di S36i, nella prima stesura, preparava un regno senza formazioni armate iniziali: il caricatore lo rifiuta e ripiega sui valori di fabbrica; riscritta tenendo in patria i veterani e mandando la sola recluta, che è anche il gesto di chi gioca.

**I cancelli visti fallire.** Tredici, con l'uscita in `Incarichi/39-2026-12-30-prodotti/cancelli-visti-fallire/`: sette del sotto-agente (mosse, presentazione, rotore, voci d'avvio); la regola di prima delle reclute; il punto di forzatura nuovo senza la sua prova; i mutanti dei viveri e della privazione (due file); i viveri applicati a un fronte della build 38; il richiamo con la regola sbagliata.

## 4. Il tester con VoiceOver

Quattro partite con VoiceOver acceso, attraverso il pilota, due per volta (iPhone e iPad, istanza 2 di ciascuno; `scripts/sessione-da-tester.sh tester …` avviato con `scripts/corse.py`, `TESTER_PROCESSI=4`). Diari, sintesi, registri e schermate in `Incarichi/39-2026-12-30-prodotti/tester/`; `sintesi.py`, accanto, dice per ogni partita che cosa di nuovo si è sentito e che cosa no, con la prima frase per intero. Ciò che segue viene dai diari, cioè da ciò che VoiceOver ha pronunciato e dalle etichette lette; nessuno ha ascoltato l'audio.

**A — iPhone, guado, assalto, un altro fronte dopo, difficoltà media, due anni** (`iphone/assalto-sul-guado-e-un-altro-fronte-dopo`; avvio 54 s, partita 4 246 s, chiusura 25 s, da `tempi.txt`). È la stessa partita, con gli stessi argomenti, che nell'incarico 38 si era fermata al secondo anno. Anno 1: guado vinto in 14 giornate con due battaglie; secondo fronte sull'istmo, perduto con due battaglie perse per annientamento. Anno 2, quello dopo l'esercito perduto: la primavera annuncia «Reclute dell'inverno. Lince, 8 atomi di fanteria pesante, 6 atomi di fanteria leggera: al fronte in primavera»; il tester apre il fronte della selva, e la mappa si apre con Lince sul quartier generale dalla prima giornata. NELLA BUILD 38 allo stesso punto il gioco rispondeva «nessun gruppo armato da mandare» e l'anno passava senza un fronte (`Incarichi/38-2026-12-29-prodotti/tester/riepilogo.txt`). Il fronte con le sole reclute è perduto al giorno 16, una battaglia. Sentiti: l'uscita dalla portata dei rifornimenti cinque volte, la prima «Lupo è oltre la portata dei rifornimenti in riga 4, casella 5. Giorni di viveri: 9»; la casella del gruppo coi giorni che scendono («tuo Lupo, in attesa, viveri per 9 giorni, …», diciannove righe del diario); l'avviso una volta, «Lince ha pochi viveri in riga 1, casella 6. Giorni di viveri: 2»; quattro mosse dell'ufficiale — «Ardan fa marciare una formazione sul tuo quartier generale: è in riga 3, casella 4», «Ardan allontana una formazione dal tuo quartier generale: …», «Odran muove una formazione da riga 3, casella 4: non è più in vista» —; la presentazione prima di ciascuna delle cinque battaglie. Nessun blocco del tester. Non sentiti: i viveri finiti, la raccolta, la privazione in battaglia (nessun gruppo è rimasto oltre la portata più di dieci giorni).

**Che cosa questa partita ha fatto correggere.** La presentazione, dopo la prima battaglia, diceva «Comanda l'avversario Velko, ufficiale prudente. Su questo fronte, battaglie vinte: 0; perse: 1»: il conto è di chi gioca, ma detto subito dopo il nome dell'ufficiale si prende per il suo. Corretta in «battaglie vinte da te: 0; perse: 1» (`7fd924c`), e risentita così nella partita C.

**B — iPad, la partita PREPARATA del contrattacco, due anni** (`ipad/contrattacco-preparato-e-difesa`; avvio 69 s, partita 6 504 s, chiusura 25 s). Preparazione: `prepara-il-contrattacco.py` ha tolto dal guado la formazione armata e portato la soglia del contrattacco a 0,1 nei valori che l'app tiene in Documenti (`preparazione.txt`). Anno 1: «Nessuno difendeva il territorio del guado: lo hai preso senza combattere». Anno 2: in primavera «Aperto il fronte del guado: primavera, giorno 1 di 90. Lo ha aperto l'avversario: difendi il territorio del guado. Nessuna tua formazione è sul fronte. L'esercito avversario è in marcia: arriva fra 5 giornate». Il tester chiama quattro formazioni, una alla volta, e la riga del fronte le elenca man mano («In viaggio dalla patria: Falco, che vi arriva al giorno 6, …»); fra queste UNA RECLUTA: «Lince, gruppo armato, reclute dell'inverno: 8 atomi di fanteria pesante. Entra sul fronte in primavera, al quartier generale o nella casella libera più vicina», che nella build 38 non si poteva chiamare. Al giorno 5 arrivano tutte e quattro. Karsa, irruente, marcia sul quartier generale («Karsa fa marciare una formazione sul tuo quartier generale: è in riga 6, casella 5», quattro volte). Due battaglie: la prima perduta al giorno 17 (annientato chi stava in riga 7, casella 5), la seconda vinta al giorno 19 sul quartier generale («Vittoria: l'avversario si è ritirato»). Alla chiusura del giorno 19, con l'avversario entrato nel quartier generale, il rifornimento dei tre gruppi attorno è dichiarato interrotto, e ripreso il giorno dopo: è la regola della zona, che cade quando il quartier generale è conteso (progetto d'insieme §7.2), e non una novità. Poi più nulla: dal giorno 21 al 90 il tester chiude settanta giornate senza che l'avversario torni in vista, e il fronte finisce con «L'inverno ha interrotto la guerra sul fronte del guado: nessun vincitore. Il territorio del guado resta tuo». Nessun blocco del tester. Non sentiti: viveri e privazione (chi difende sta in casa propria, e dell'avversario si sente la privazione soltanto se lo si osserva: non era in vista).

**Che cosa questa partita mostra, e non è corretto.** Respinto il contrattacco, il fronte di difesa resta aperto fino all'inverno senza che accada nulla: settanta chiusure di giornata, sessantuno minuti di partita su centootto (calcolato a mano dalle ore del diario: dalla chiusura del giorno 20, alle 02:05:25, a quella del giorno 90, alle 03:06:16; partita dalle 01:23:15 alle 03:11:34). Che cosa facesse l'esercito avversario in quelle giornate il diario non lo dice, perché non era in vista. Scritto in S37h.

⟦TESTER C D⟧

## 5. Lo stato su App Store Connect

⟦ASC⟧

## 6. Versioni

Valutazione dichiarata in RDA-228. Valori da 0.21.0 a 0.22.0, perché cambiano regole che incidono su una partita in corso; la 0.21.0 resta fra le compatibili. Testi fermi a 0.1.1, con le impronte rigenerate. Schemi dei tre giornali fermi a 2, 9 e 5: i campi nuovi sono facoltativi e omessi quando nulli. Versione di marketing non toccata. Macchina: macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4, simulatori su iOS 27.2 (`sw_vers`, `xcodebuild -version`, `swift --version`, `xcrun simctl list runtimes`).

## 7. Le decisioni prese da soli

Stanno nel registro col loro motivo; qui soltanto quali sono.

- RDA-224: chi apre un fronte (le reclute pronte, soltanto se non parte nessuno che c'era già).
- RDA-225: la portata della catena è la propria metà della mappa più le zone; autonomia uguale per tutti; la raccolta soltanto a chi ha finito i viveri; il richiamo resta impedito a chi ha il nemico alle spalle.
- RDA-226: la privazione è fissata all'innesco della battaglia e agisce sui danni subiti, non sugli atomi.
- RDA-227: la privazione di una formazione osservata si vede, per le due parti; chi presidia esce contro chi è senza provviste. È una correzione del progetto d'insieme (§5.3 diceva «chi presidia non esce»), col motivo nella sezione 11.
- RDA-228: versioni.
- RDA-229: le scelte dei profili, tre traguardi nuovi, il traguardo dei due fronti riportato a «da raggiungere».
- Fuori dal registro: la partita del contrattacco è PREPARATA (`TESTER_PREPARA`), cambiando due valori nella cartella Documenti dell'app; l'incarico chiedeva una partita che incontrasse un contrattacco, e nelle partite non preparate dell'incarico 38 non ne era capitato nessuno. La preparazione è dichiarata nel nome della partita e in `preparazione.txt`.

## 8. Ciò che le misure dicono

Linea di base al commit `536673f`: `Bilanciamento/linea-di-base/`, coi dati grezzi. Confronto con quella della build 38: `Incarichi/39-2026-12-30-prodotti/bilanciamento/confronto-con-la-linea-di-base-della-build-38.md` (prodotto dalla funzione `confronto` dello strumento sulle due linee di base committate, senza una corsa nuova). Traguardi (`scripts/bilanciamento.py traguardi`): 34 letti, 22 raggiunti, 12 da raggiungere, nessun rifiuto. Difetti noti (`ritrova`): cinque su cinque ritrovati.

Raggiunto in questo incarico: gli anni senza battaglie di chi la cerca sotto uno su dieci (8,3 il più alto, del distratto); le battaglie senza provviste perse dieci punti più delle rifornite (10,5); il peso delle notizie (10,5 punti, mezzo punto sopra la soglia).

NON raggiunto, del cantiere 3: le attese senza battaglia (57,0 %, la fascia vuole meno di 50; erano 80,2), l'inverno dell'attendista (61,5, fascia sotto 20), le occupazioni respinte (nessuna), lo specchio a condotta pari sul guado e sull'istmo (90,3 % con l'inverno, fascia al più 80), le giornate di guerra (41, fascia 45), la mediana delle decise (22, fascia 30), la guardia che paga, la difesa di un territorio che paga (a un punto), le sconfitte del principiante (54,4, fascia fino a 50).

PEGGIORATO da questo incarico, e dichiarato nel cancello: gli anni con due fronti del manovriero (29,0, fascia almeno 30; erano 31,8), e le campagne perse dal manovriero (31,1 %, fascia di riferimento fino a 25; erano 24,7). Il secondo non era sorvegliato: il traguardo `chi_manovra_perde_qualcosa` nasce qui, da raggiungere. Le campagne perse dal principiante sono salite da 51,1 a 54,4. La causa prevalente, per ciò che le corse di prova mostrano, sono le reclute che aprono il fronte: con le sole reclute che aprono e senza viveri il manovriero perdeva già il 31,7 % (corsa b). Non è misurata con un bivio a parte.

Non misurato: perché la sortita non scatti in più di metà delle attese. Chi raccoglie e chi prosegue senza viveri hanno la stessa quota di attese senza battaglia (56,4 e 56,5 nel bivio). È il primo punto della ripresa (progetto d'insieme §11).

## 9. Ciò che non è verificato

- Il gesto del rotore «Fronti attivi» dal vivo con VoiceOver: la prova chiama la ricerca del rotore, un livello sotto il gesto (RDA-222).
- L'autonomia di dieci giorni, la raccolta di tre e l'avviso a due: un solo valore provato per ciascuno.
- La corsa dell'integrazione continua su `principale` dopo la spinta: non attesa, come le regole dicono.
⟦NON VERIFICATO DAL TESTER⟧

## 10. In coda

**Fatto senza che fosse chiesto.** Il traguardo `chi_manovra_perde_qualcosa`, che mette sotto il cancello una fascia di riferimento fin qui non sorvegliata. La voce «tutti i profili» nelle metriche. Il difetto noto di S36i con la sua variante di laboratorio. `TESTER_PREPARA` nel lanciatore del tester. La fixture della build 38 e `SalvataggiBuild38Test`. La frase «ha l'avversario alle spalle» per il richiamo impedito oltre la portata.

**Chiesto e non fatto.** Del cantiere 3: le scorte e le derrate, l'autonomia per volume, le voci fuori dall'inverno, le macchine e i guasti, la marcia forzata, il meteo, le decisioni delle due parti sulla stessa situazione (§7.4). I traguardi del cantiere 3 elencati al punto 8, e i due peggiorati. Il rotore delle battaglie in sospeso. Tutto in S37 e nella sezione 11 del progetto d'insieme, con l'ordine di ripresa.
⟦NON FATTO DEL TESTER⟧

**I tempi.** ⟦TEMPI⟧
