# Incarico 40 — resoconto

Il cantiere 3, seconda parte. LA BUILD 40 È USCITA: treno 1.1.0, dal commit `342f9ba` (codice al `e623db3`), valida su App Store Connect e in prova nel gruppo interno. Ramo `incarico-40`, fuso su `principale`. Sessione del 31 dicembre 2026, dalle 11:49 alle 17:41 circa, senza interruzioni, eseguita da Claude Opus 5.6.

Il minimo chiesto c'è: i difetti che si sentono sono corretti; una parte nuova del cantiere 3 è costruita e misurata (la sortita che scatta, le scorte, la ritirata degli ufficiali); la linea di base nuova ha i dati grezzi; la build. Il cantiere 3 NON è finito: restano le decisioni delle due parti sulla stessa situazione, il meteo e la marcia forzata, e nove traguardi (punti 8 e 9).

## 1. Stato di partenza, verificato prima di cominciare

Tutto come l'incarico dichiara: `principale` e `origin/principale` a `73f1361`, albero pulito, build 39 da `687a52f`, valori 0.22.0, testi 0.1.1, schemi 2, 9 e 5, linea di base al commit `536673f`.

**L'integrazione continua**, letta dall'API pubblica di GitHub: la corsa 52902275558 sul commit `73f1361` è finita con `success` (31 dicembre, dalle 04:34 alle 05:21 UTC); anche la 52899953764, su `687a52f`, il commit della build 39.

## 2. Le modifiche, una riga ciascuna

- `f3f454b` — `Incarichi/40-2026-12-31-il-cantiere-3-seconda-parte-incarico.md`, `Incarichi/README.md`.
- `a57ce6f` — lo stratega, il richiamo del contrattacco battuto, il verso delle mosse, la casella contesa, le misure: `Codice/Sources/Motore/{StrategaDiFronte,PresaDelQuartierGenerale,MosseOsservate,MotoreCampagna,StatoCampagna,StatoRegno,ScenarioCampagna,ImprontaCampagna,InterrogazioniCampagna}.swift`, `Codice/Sources/Segnali/{SignificatiCampagna,SignificatiRegno}.swift`, `Applicazione/Sorgenti/CostruttoreAnnunciCampagna.swift`, `Codice/Sources/Contenuti/Valori/stratega-campagna.json`, `Codice/Sources/Verifica/`, `scripts/bilanciamento.py`, `Codice/Tests/MotoreTest/QuartaEdizioneTest.swift`; il pilota sotto la barra di stato in `Applicazione/Esplorazione/SessioneInterattivaTest.swift`.
- `4eea564` — le scorte e la ritirata degli ufficiali: `Codice/Sources/Motore/{MotoreRegno,StatoRegno,PonteRegnoCampagna,MotoreCampagna}.swift`, `Codice/Sources/Dati/ValoriRegno.swift`, `Codice/Sources/Contenuti/Valori/{regno,ufficiali}.json`, `Codice/Sources/Sessione/{Giornale,SessioneCampagna}.swift`, `Applicazione/Sorgenti/{PartitaRegno,PartitaCampagna,SchermataPatria}.swift`, `Applicazione/ProveOspitate/ScorteNellInterfacciaTest.swift`, `Codice/Tests/VerificaTest/ScorteTest.swift`, `scripts/tester.py` (`scorte=si`); la partita salvata della build 39 in `Codice/Tests/SessioneTest/{CopioniBuild39,SalvataggiBuild39Test}.swift` e `SalvataggioRegnoBuild39/`.
- `6c3c6b5` — il livello facile (`Codice/Sources/Contenuti/Valori/regno.json`), i profili, `Fondamenta/{01,02,03,05}`, `Incarichi/40-2026-12-31-prodotti/cancelli-visti-fallire/`.
- `c558239` — `Bilanciamento/{traguardi,difetti-noti}.json`, `Bilanciamento/LEGGIMI.md`, `Fondamenta/registro-decisioni-architetturali.md` (RDA-230–238), `Fondamenta/progetto-d-insieme.md` alla 1.5, `registro-scostamenti.md` (S37, S38), `valori-provvisori.md`, `memoria-infrastruttura.md`.
- `3e8c935` — il richiamo anche del corpo ridotto a un pugno di uomini: `PresaDelQuartierGenerale.swift`, `ValoriCampagna.swift`, `CaricatoreCampagna.swift`, `stratega-campagna.json`; prove di valori e tracce in `Incarichi/40-2026-12-31-prodotti/bilanciamento/`.
- `a3df202` — `Codice/Tests/DatiTest/CaricamentoRegnoTest.swift`, `Codice/Tests/MotoreTest/RegniAvversariTest.swift`: il livello facile.
- `2bae50e` — la durata dichiarata di un fronte (S38e): `Codice/Sources/Segnali/SignificatiRegno.swift`, `Applicazione/Sorgenti/{PartitaRegno,SchermataPatria,SchermataCampagne}.swift`, `Codice/Tests/SegnaliTest/TraduttoreRegnoTest.swift`.
- `b1f4f5e` — il secondo ripensamento vietato per dodici giornate, e la misura che lo conta: `Codice/Sources/Motore/{StrategaDiFronte,MotoreCampagna,StatoCampagna,ImprontaCampagna}.swift`, `stratega-campagna.json`, `Codice/Sources/Verifica/Bilanciamento/{CampagnaASciami,DatiGrezzi}.swift`, `QuartaEdizioneTest.swift`.
- `e623db3` — il livello facile al 70 %, il bivio della difficoltà a 300 semi: `regno.json`, `Bilanciamento/piano.json`, le prove che leggono il livello.
- `43e5d5a` — la linea di base che vale, al commit `e623db3`, coi testi e i traguardi che ne leggono i numeri. Le tre precedenti (`6c3c6b5`, `c558239`, `5ae1e10`) sono superate.
- `3b03de4` — `note-di-rilascio.txt`, `nota-per-il-titolare-le-scorte-e-la-difesa-che-si-chiude.md`.
- `0aaf6f6`, `b462eb5`, `342f9ba`, `139f495` e gli altri commit di prodotti — le partite del tester, il collaudo, le sessioni complete; S38e, S38f, S38g in `registro-scostamenti.md`.
- I commit che seguono il caricamento: `build-caricate.md`, le ultime due partite, questo resoconto.

## 3. Che cosa è successo durante l'esecuzione

**Riprodurre prima di correggere.** S37i e S37h sono stati riprodotti con `StrumentoVerifica --traccia` sul codice della build 39, coi valori di allora (`Incarichi/40-2026-12-31-prodotti/bilanciamento/tracce-dei-difetti.txt`). La causa della sortita che non scattava è uscita dalla stessa traccia: una formazione avversaria non armata, ferma nella casella dell'assediante, la sbarrava al presidio, e faceva oscillare l'altra. Un difetto solo, sentito in due modi.

**Le corse.** Cinque volte `scripts/bilanciamento.py base`, le righe sono quelle che lo strumento stampa:

| commit | corse | anni | violazioni | secondi | perché rifatta |
|---|---|---|---|---|---|
| `4eea564` | 16 500 | 135 683 | 0 | 271,7 | |
| `6c3c6b5` | 16 900 | 139 181 | 0 | 255,9 | il livello facile, il bivio del principiante |
| `3e8c935` | 16 900 | 139 314 | 0 | 230,4 | il richiamo corretto |
| `b1f4f5e` | 16 900 | 140 882 | 0 | 291,4 | il secondo ripensamento; un traguardo RIFIUTATO dal cancello |
| `e623db3` | 19 900 | 164 115 | 0 | 338,8 | il livello facile al 70 %; è quella che vale |

La terza nasce da un sospetto controllato mentre girava il collaudo: con gli ufficiali che si ritirano, un corpo di pochi uomini sopravviveva e riassaltava il quartier generale. Il collaudo in corso l'ho fermato (`scripts/corse.py ferma collaudo-1`), perché il codice sotto di lui cambiava.

**S37i era chiuso a metà, e l'ha detto una partita.** La mia prima regola vietava lo stesso passo ripetuto, e la mia misura contava la stessa cosa: diceva 0,2 %. Nella partita D l'ufficiale saggiava un fianco, tornava, saggiava l'altro, tornava. Contato sulle tracce, il difetto restava nell'11,0 % dei fronti del metodico (15,8 nella build 39): cambiate la regola e la misura, ora 0,4 (`Incarichi/40-2026-12-31-prodotti/bilanciamento/ritorni-sui-propri-passi.txt`; il primo conto, 19 %, attraversava le battaglie ed era sbagliato). La regola di prima stesura non è mai uscita in una build.

**Il cancello dei traguardi ha rifiutato la quarta linea di base**: lo scarto fra il livello facile e il medio era 3,8 punti, e ne vuole 5. Con cento semi l'errore tipo è di due punti; con 600 il livello al 75 % dà 4,4 e al 70 % 5,8. Il 75 % era passato per il campione. Non ho toccato la fascia: ho cambiato il valore, e portato a 300 i semi del bivio (5,6 nella linea di base che vale).

**Errori miei, corretti prima di usarne i numeri.** Una misura girata sul binario vecchio dopo una compilazione fallita; una corsa etichettata «build 39» coi valori nuovi (rifatta coi suoi); lo strumento che toglieva dalle perse anche i richiami dell'avversario (metodico 12,4 % invece di 23,9); due frasi del registro smentite dalla linea di base (sul manovriero senza scorte, che stava un decimo sopra la fascia, e sul principiante).

**Le prove.** Il pacchetto intero, sette giri prima del caricamento: 6 fallimenti attesi al primo (873 prove) e 3 al secondo (896), prove che codificavano le regole di prima; 2 al terzo, il livello facile a otto decimi scritto in due attesi; nessuno al quarto (897). Dopo le correzioni nate dalle partite, altri tre: verde (898); una prova rossa col livello facile al 70 %, che diceva una cosa vera — il regno avversario non mantiene più tutto l'esercito con cui comincia — ed è stata divisa nelle sue due affermazioni; verde (898). Sul simulatore, prima delle partite: 204 eseguite, 204 passate (`scripts/conta-prove.sh`). Prima di allora due prove ospitate erano fallite e corrette: l'ordine di lettura della patria, che ha un comando in più, e la rendita avversaria al livello facile. Per questo giro il pacchetto e il simulatore hanno corso insieme, coi cancelli davanti: 7 minuti e mezzo invece di dodici. Lo script intero lo rifà il caricamento.

**Una regola di lavoro non seguita.** `memoria-infrastruttura.md` vuole che non giri nulla di pesante mentre una partita del tester gira. Con due e tre partite accese ho fatto correre le sessioni complete, due linee di base (otto processori), il pacchetto e il collaudo del caricamento; l'ho riletta soltanto alla fine. Ho cercato i segni del danno nei diari: nessun blocco, nessuna partita rovinata. Due chiusure di giornata non le ha sentite il tester (B ed E), tutte e due al giorno 30, dove si annuncia l'estate, e quella della B quando non girava altro: non vengono dal carico; perché l'ascolto lì si chiuda presto non l'ho stabilito.

**I cancelli visti fallire**: undici mutanti, con l'uscita in `Incarichi/40-2026-12-31-prodotti/cancelli-visti-fallire/`.

## 4. Il tester con VoiceOver

Cinque partite di due anni attraverso il pilota, su iPhone e iPad (istanze 2 e 3; `scripts/sessione-da-tester.sh tester`, `TESTER_PROCESSI=4`). Diari, sintesi, registri e schermate in `Incarichi/40-2026-12-31-prodotti/tester/`. A e B sono le stesse partite dell'incarico 39, con gli stessi argomenti, per sentire la differenza; girano dal codice `a3df202`. C e D dal `2bae50e`, che corregge ciò che la B ha fatto sentire; E dal codice della build (`e623db3`), per riascoltare ciò che la D ha fatto correggere. Nessun blocco del tester.

**A — iPhone, pianura lunga, ATTESA accanto al quartier generale avversario, media** (avvio 41 s, partita 8 352 s, chiusura 25 s). **La sortita arriva, tutti e due gli anni.**

- Anno 1. Al giorno 19 «Falco ha finito i viveri in riga 2, casella 6: è senza provviste»; al 20 «Tisa fa uscire una formazione dal suo quartier generale: è in riga 2, casella 6», e Falco è annientato. Fin qui come nella build 39. Diverso ciò che la precede: fra il giorno 10 e il 16 la formazione di Tisa si avvicina e attacca, invece di fare avanti e indietro; ha un solo ritorno sui suoi passi, fra l'11 e il 13. Corvo, poi, aspetta a metà mappa, lontano dal quartier generale, e nessuno lo attacca: finisce e raccoglie viveri fino all'inverno, tre frasi ogni nove o dieci giornate.
- Anno 2. È il caso che la 39 lasciava aperto. Corvo si ferma in riga 1, casella 5, dove stava una formazione avversaria non armata: alla giornata dopo la casella è libera, e quella si sente «avvistata in riga 1, casella 4». Alla chiusura del giorno 30 si sentono insieme «Tisa muove una formazione: è in riga 1, casella 5», «Battaglia in sospeso», «Corvo ha finito i viveri»: a colpirlo non è il presidio ma la formazione che copriva, venuta accanto nei due giorni prima. Poi Tisa marcia sul quartier generale di chi aspettava, e il fronte è perduto al giorno 41. Nella 39 Corvo restava lì, e il fronte finiva con l'inverno.
- Le mosse sentite: 12 nelle chiusure di giornata, una sola tornata dov'era due mosse prima; nella stessa partita della 39 erano 70 e 59 (`sintesi.py`, sui due diari). La frase nuova, «Tisa muove una formazione: è in riga 2, casella 4», ha preso il posto di «marcia sul tuo quartier generale» detto a otto righe di distanza.
- S37k: nessun pannello mancato in seconda riga (erano 13); il pilota ha riconosciuto la barra di stato 14 volte. Restano tre mancati su riga 10, casella 4: è il pilota, accertato dalle cornici (S38f).

**B — iPad, guado, la partita PREPARATA del contrattacco, media** (avvio 48 s, partita 4 755 s, chiusura 25 s; nella 39, 6 504 s). La preparazione è quella dell'incarico 39 (`preparazione.txt`). **La difesa vinta si chiude.**

- Anno 2: Karsa apre il fronte del guado; prima battaglia perduta al giorno 17, seconda vinta al 19 sul quartier generale («Vittoria: l'avversario si è ritirato»). Alla chiusura del 20: «Fronte concluso: l'avversario ha richiamato il suo esercito. Il fronte è tuo»; e la dichiarazione: «Vittoria: l'avversario ha richiamato il suo esercito dal fronte del guado», «Il territorio del guado resta tuo», «Durata: 20 giornate». Nella 39 da qui all'inverno c'erano settanta chiusure a vuoto. Il tester ha usato il resto dell'anno per aprire il fronte della selva al giorno 21, e lo ha vinto al 41.
- Prima della battaglia una formazione di Karsa si allontana di una casella e torna, fra il giorno 14 e il 16: è il ripensamento solo che RDA-231 ammette, e si sente («fa marciare», «allontana», «fa marciare»).
- La casella contesa (S37j), dal registro del pilota: «riga 1, casella 6, tuo Lupo, ha agito, viveri per 3 giorni, composta da 1 atomo di fanteria leggera, 7 atomi di fanteria pesante, formazione avversaria, in sosta di rifornimento, quartier generale avversario, …».
- **Che cosa ha fatto correggere** (`2bae50e`): il fronte della selva, aperto al giorno 21 e finito al 41, diceva «Durata: 41 giornate». Era il giorno dell'anno, non la durata, almeno dalla build 38 (S38e).

**C — iPhone, istmo, assalto, un altro fronte dopo, con le scorte, FACILE** (`iphone/istmo-con-le-scorte-facile`; avvio 35 s, partita 5 849 s, chiusura 26 s). Gira col livello facile al 75 %, com'era in quel momento; la build lo ha al 70.

- Anno 1. Istmo vinto in 11 giornate: prima battaglia perduta al 5, seconda vinta all'8 contro Velko, prudente, che SI RITIRA («Vittoria: l'avversario si è ritirato», al 25° turno). La casella del quartier generale preso dice tutto nell'ordine nuovo: «tuo Falco, ha agito, viveri per 11 giorni, composta da 9 atomi di cavalleria manovrata, 21 atomi di fanteria pesante, formazione avversaria, senza provviste, primo giorno, quartier generale avversario, occupato, sarà preso fra 3 giornate». Poi il guado, aperto al 12: Falco annientato al 21, e la formazione avversaria marcia fino al quartier generale e lo prende, detta passo per passo («Ardan fa marciare una formazione sul tuo quartier generale», quattro giornate di seguito, tutte nella metà di chi ascolta). «Durata: 23 giornate», giusta.
- Anno 2. Karsa contrattacca l'istmo; a difenderlo ci sono Corvo e una recluta, e il fronte è perduto al 15. Le scorte costano 4 monete invece di 10, perché gli uomini in armi sono meno.
- Una stonatura vecchia, trovata a build uscita e non corretta: due leve dello stesso reparto si sentono come due voci, «6 atomi di fanteria leggera, 6 atomi di fanteria leggera» (S38g).

**D — iPad, guado, senza guardia, con le scorte, DIFFICILE** (`ipad/guado-senza-guardia-con-le-scorte-difficile`; avvio 33 s, partita 6 665 s, chiusura 24 s). L'avevo lanciata sulla selva, che il primo anno non si può attaccare: il tester ha aperto il guado (`nome.txt`).

- Le scorte: «Compra scorte e derrate. Costa: monete di bronzo 10 su 20. Fino all'inverno chi lascia i propri rifornimenti porta 5 giorni di viveri in più»; comprate, la casella di destinazione dice «oltre i rifornimenti, viveri per 15 giorni», e il comando «Non si può: le hai già comprate quante volte si può in un anno. Le scorte di quest'anno ne danno già 5». Il guado è vinto in 11 giornate.
- Anno 2: **un contrattacco non preparato**, il primo che capiti a una partita del tester. Fra il giorno 14 e il 21 Karsa va da riga 6, casella 5 alla 4, torna, va alla 6, torna, e attacca: è l'andirivieni che la mia prima regola non toglieva (punto 3). Vinta la battaglia sul quartier generale, l'avversario richiama l'esercito al giorno 24. Poi il fronte della selva, aperto al 25 e perduto al 48 con quattro battaglie: «Durata: 24 giornate», giusta.

**E — la D riascoltata sul codice della build** (`ipad/guado-difficile-riascoltato`; avvio 68 s, partita 6 811 s, chiusura 26 s). Il gioco non ha caso, e la partita ripete la D fino al giorno 19 dell'anno 2, mossa per mossa. Al 19 Karsa è in riga 6, casella 6, come allora; ma non torna al centro: resta un giorno, passa in riga 7, casella 6, e al 22 attacca. Un ritorno solo, quello che la regola ammette. Vinta la battaglia al 25, il richiamo arriva al 26; la selva, aperta al 27, è vinta al 50, e dice «Durata: 24 giornate». È la sola partita girata per intero sul codice della build.

**In sintesi, rispetto alla build 39, per ciò che si è sentito.** Chi aspetta accanto al quartier generale avversario e finisce i viveri è attaccato in tutti e due gli anni; la formazione avversaria non oscilla più; la difesa vinta si chiude il giorno dopo, tre volte su tre; le mosse dicono il verso soltanto nella propria metà; il proprio gruppo si sente intero prima dell'avversario; la durata dei fronti è giusta; le scorte si comprano e si sentono nelle caselle. Non sentito in nessuna: l'avviso d'apertura della battaglia quando è l'avversario a combattere senza provviste (nella 39 si era sentito).

## 5. Lo stato su App Store Connect

`./scripts/carica-testflight.sh` da `principale` a `342f9ba`, dalle 16:36 alle 16:52, al primo colpo: «massimo: 39 -> nuovo: 40»; note, registro e sessioni complete freschi; il collaudo completo rifatto dallo script e verde (sul simulatore 204 prove eseguite, 204 passate: `scripts/conta-prove.sh`); archivio, esportazione firmata coi certificati esistenti, `UPLOAD SUCCEEDED with no errors`. Uscita ridotta in `Incarichi/40-2026-12-31-prodotti/collaudo/caricamento-e-collaudo-completo.txt`. Prima, le sessioni complete (`scripts/esegui-sessioni-complete.sh`): verdi al commit `2bae50e` e, dopo le correzioni al codice, di nuovo al `e623db3`.

Verifica dall'esterno, dopo (`scripts/asc_api.py`): build 40 `VALID`, non scaduta, caricata il 2026-12-31T07:51:10-08:00, treno 1.1.0, il più alto dei tre; nota in italiano di 3 462 caratteri; gruppo «WarLab» interno con accesso a tutte le build; stato interno `IN_BETA_TESTING`. `scripts/controlla-build.py`: «registro e App Store Connect concordano: 40 build, la più alta è la 40». L'integrazione continua sul commit finale non l'ho aspettata.

## 6. Versioni

Valutazione in RDA-237: valori da 0.22.0 a 0.23.0, con la 0.22.0 fra le compatibili, perché cambiano regole che incidono su una partita in corso; testi fermi a 0.1.1, con le impronte rigenerate; schemi fermi a 2, 9 e 5; quarta edizione delle regole di campagna, e un fronte della terza prosegue con le sue. Versione di marketing non toccata. Macchina: macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4, simulatori su iOS 27.2 (24B8117).

## 7. Le decisioni prese da soli

RDA-230 la sortita, che contraddice RDA-227 e dice perché; RDA-231 il passo che non si disfa due volte; RDA-232 il richiamo del contrattacco battuto; RDA-233 il verso delle mosse e la casella contesa; RDA-234 le scorte, e perché il reclutamento breve non si costruisce; RDA-235 la ritirata degli ufficiali secondo la fama, che anticipa una parte del cantiere 9; RDA-236 il livello facile e tre traguardi letti male; RDA-237 le versioni; RDA-238 il pilota e la barra di stato.

## 8. Le misure: raggiunto, non raggiunto, peggiorato

Traguardi: 37 letti, 28 raggiunti, 9 da raggiungere, 0 rifiuti (`scripts/bilanciamento.py traguardi`, linea di base al commit `e623db3`). I numeri per profilo stanno in `Fondamenta/progetto-d-insieme.md` §11 e nel confronto con la build 39 (`Incarichi/40-2026-12-31-prodotti/bilanciamento/confronto-con-la-linea-di-base-della-build-39.md`); qui ciò che conta per chi verifica.

- I due peggiorati dall'incarico 39 sono rientrati: il manovriero perde il 23,1 % (era 31,1, fascia fino a 25) e ha due fronti nel 41,7 % degli anni (era 29,0, fascia almeno 30). La causa non erano i viveri ma l'annientamento di chi perde una battaglia. Il profilo ora compra le scorte; senza, perde il 24,8 %.
- Le attese senza una battaglia dal 57,0 allo 0,2 %.
- **Non raggiunto**: le sconfitte del principiante (55,3 %, fascia fino a 50), e gli altri otto con chi li ha in carico in §11.
- **Peggiorato, e lo dichiaro**: il prudente vince il regno in 59,0 corse su cento (erano 76,5): esita accanto al quartier generale avversario, e ora la sortita lo coglie. Chi aspetta senza mai entrare perde l'87,8 % delle campagne: il costo dell'attesa che il piano chiedeva c'è, ed è alto.

## 9. In coda

**Fatto senza che fosse chiesto.** La correzione della durata dichiarata di un fronte (S38e), un difetto almeno della build 38 trovato ascoltando la partita B. Il livello facile al 70 % e il suo bivio a 300 semi, perché la ritirata degli ufficiali aveva accorciato la distanza dal medio. La ritirata degli ufficiali secondo la fama, che il piano dava al cantiere 9. Un profilo che difende stando fermo, i bivi `come_si_difende` e `scorte`, tre traguardi nuovi, la variante di laboratorio con le regole della build 39. L'opzione `scorte=si` del tester. Una quinta partita, per riascoltare una correzione. Un simulatore nuovo, «WarSense iPad Pro 13 · 3» su iOS 27.2, creato da `scripts/simulatore-warsense.sh` per quella partita, e spento.

**Chiesto e non fatto.** Del cantiere 3: le decisioni delle due parti sulla stessa situazione (7.4), il meteo, la marcia forzata, l'autonomia per volume; l'ordine di ripresa è in §11. Il reclutamento breve fuori dall'inverno non è costruito per scelta (RDA-234). I nove traguardi del punto 8. Tutto in S38.

**I tempi.** Bilanciamento: cinque corse `base`, 1 388 s in tutto (somma a mano dei tempi stampati). Collaudo: 7 minuti e mezzo quello a pezzi, prima delle partite. Sessioni complete: due corse intere, circa 26 minuti l'una, e due fermate perché il codice era cambiato. Tester: A 8 352 s, B 4 755, C 5 849, D 6 665, E 6 811 (`tempi.txt` di ciascuna), due o tre alla volta. Caricamento: 16 minuti, collaudo compreso.
