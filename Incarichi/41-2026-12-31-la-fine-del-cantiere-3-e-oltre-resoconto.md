# Incarico 41 — resoconto

La fine del cantiere 3 e la prima parte del 4. LA BUILD 41 È USCITA: treno 1.1.0, dal commit `a8cbc61` (codice al `a3f4e62`), valida su App Store Connect e in prova nel gruppo interno. Ramo `incarico-41`, fuso su `principale`. Sessione dal 31 dicembre 2026, 17:49, alle 04:05 circa del 1° gennaio 2027, senza interruzioni, eseguita da Claude Opus 5.6.

Il cantiere 3 è chiuso: le decisioni sulla stessa situazione, il meteo, la marcia forzata, e il traguardo delle sconfitte di chi gioca male (45,0 %, fascia fino a 50; era 55,3). Del cantiere 4 ci sono le cinque acquisizioni della fase arcaica, per le due parti. I due annunci che non si sentivano erano del gioco. L'ordine di ripresa è in `Fondamenta/progetto-d-insieme.md` §11.

## 1. Stato di partenza

Tutto come l'incarico dichiara: `principale` e `origin/principale` a `a02a0e7`, albero pulito, build 40 da `342f9ba`, valori 0.23.0, testi 0.1.1, schemi 2, 9 e 5, linea di base al commit `e623db3`.

**L'integrazione continua**, dall'API pubblica di GitHub: la corsa 53001635855 sul commit `a02a0e7` è finita con `success` (31 dicembre, 16:41–17:24 UTC). Due corse precedenti risultano `failure` senza che una prova sia fallita: la 53001557145 (`421fa08`) e la 52991902140 (`342f9ba`) sono state annullate dopo quindici minuti esatti con zero passi eseguiti, cioè non hanno mai avuto una macchina.

## 2. Le modifiche, una riga ciascuna

- `d366f73` — `Incarichi/41-2026-12-31-la-fine-del-cantiere-3-e-oltre-incarico.md`, `Incarichi/README.md`.
- `191bddd` — l'annuncio caduto (RDA-240): `Codice/Sources/Segnali/{CodaAnnunci,PuntoSegnali}.swift`; la quinta edizione delle regole e P §7.4 (RDA-239): `Codice/Sources/Motore/{MotoreCampagna,StatoCampagna,CondottaAvversaria,ImprontaCampagna,InterrogazioniCampagna}.swift`, `Codice/Tests/MotoreTest/QuintaEdizioneTest.swift`.
- `9ecfb42` — il meteo (RDA-241): `Codice/Sources/Motore/Meteo.swift`, `Codice/Sources/Dati/ValoriMeteo.swift`, `Codice/Sources/Contenuti/Valori/meteo-campagna.json`; S38g: `Codice/Sources/Segnali/SignificatiRegno.swift`; valori 0.24.0 e la partita salvata della build 40 (RDA-242): `Codice/Tests/SessioneTest/{CopioniBuild40,SalvataggiBuild40Test}.swift`, `SalvataggioRegnoBuild40/`.
- `5658a8d`, `786a1da` — i feriti (RDA-243): `MotoreCampagna.swift`, `Codice/Sources/Dati/ValoriFeriti.swift`, `feriti-campagna.json`, `Codice/Tests/MotoreTest/FeritiTest.swift`.
- `af0846e` — la marcia forzata e il riposo (RDA-244): `MotoreCampagna.swift`, `CondottaAvversaria.swift`, `marcia-campagna.json`, `combattimento.json`, `Applicazione/Sorgenti/SchermataMappaCampagna.swift`, `Codice/Tests/MotoreTest/MarciaForzataTest.swift`.
- `7ae4cf4`, `5aa02bc` — le acquisizioni (RDA-245): `Codice/Sources/Dati/ValoriAcquisizioni.swift`, `Codice/Sources/Motore/{MotoreRegno,StatoRegno,PonteRegnoCampagna}.swift`, `regno.json`, `Applicazione/Sorgenti/SchermataPatria.swift`, `Codice/Tests/VerificaTest/AcquisizioniTest.swift`, `Codice/Tests/SegnaliTest/CioCheSiSenteDallaBuild41Test.swift`, `Bilanciamento/{piano,profili}.json`.
- `fae525a` — `Applicazione/ProveOspitate/NovitaDellaBuild41InterfacciaTest.swift`, `scripts/tester.py` (`forza`, `agguato`, `acquisisce`), `Incarichi/41-2026-12-31-prodotti/cancelli-visti-fallire/mutanti.py`.
- `b79fa52` — il livello difficile (RDA-246), `Bilanciamento/traguardi.json`, `Fondamenta/{01,02,03,05}`, registro RDA-239–245, S38 e S39, `valori-provvisori.md`.
- `662495f` — `scripts/bilanciamento.py` (dati grezzi snelliti), `Fondamenta/progetto-d-insieme.md` alla 1.6, `Bilanciamento/LEGGIMI.md`, le note della build.
- `40fad18` — le giornate di viaggio di ciascuno nella frase del contrattacco: `MotoreRegno.swift`, `StatoRegno.swift`, `SignificatiRegno.swift`, `Annunci.stringsdict`.
- `e077e4e`, `a7192d4` — la coda che non resta ferma (RDA-247): `CodaAnnunci.swift`, `PuntoSegnali.swift`, `Codice/Tests/SegnaliTest/CodaAnnunciTest.swift`; `Incarichi/41-2026-12-31-prodotti/annunci-caduti/`.
- `c1615bc` — la frase dei feriti accolti: `Annunci.strings`.
- `cda2ad0` — il pilota non più sordo: `Applicazione/Esplorazione/SessioneInterattivaTest.swift`; le note riviste.
- `a3f4e62` — chi è in agguato vi resta (RDA-248): `Codice/Sources/Motore/StrategaDiFronte.swift`, `QuintaEdizioneTest.swift`.
- `774db0e` — le partite C e D; il commit seguente, la linea di base che vale, presa su di esso.
- Gli altri commit: prodotti, attese di prove, documenti (`098affe`, `12692d9`, `f181c88`, `a8cbc61`).

## 3. Che cosa è successo durante l'esecuzione

**Il giorno 30: era il gioco.** Riprodotto con la copia strumentata dell'app (lo strumento dell'incarico 34) e una partita con stagioni di quattro giornate. VoiceOver scarta l'annuncio che riceve mentre comincia a leggere l'elemento appena messo a fuoco, e lo dichiara concluso dopo 0,03–0,16 s. Prima della correzione 11 annunci caduti con la copia da tastiera, fra cui tre «Giornata conclusa» su undici; dopo, nessuna chiusura perduta (`annunci-caduti/conta.py`, `esito.txt`).

**Un secondo difetto della stessa famiglia, trovato dal tester.** Nella partita B quattro chiusure su 48 risultavano non sentite, tutte seguite da un cambio del tempo. Cercandone la causa con la copia strumentata è emerso altro: 54 secondi in cui l'app non pubblicava niente, perché la coda aspettava la fine di un annuncio tagliato dalla lettura di una casella, e VoiceOver la notifica soltanto quando ne arriva uno nuovo. C'era già nei registri raccolti per il giorno 30 (29 e 34 s), e non l'avevo visto: guardavo gli annunci caduti, non quelli mai finiti. Dopo la correzione: 133 annunci, nessuno appeso, undici chiusure su undici dette intere (`annunci-caduti/ferme.py`, `coda-ferma.txt`). Le quattro della partita B invece erano dette: il pilota era occupato a copiare una frase lunga per sei secondi, e la sequenza identica nella partita strumentata le mostra a 4 secondi (`finestra-del-pilota.txt`; S39e). Il pilota ora legge dall'albero dell'accessibilità le etichette che prima copiava: nella partita di prova, dodici chiusure su dodici sentite, e 32 copie in tutto invece di oltre millecinquecento.

**Il cancello dei traguardi ha rifiutato la prima linea di base** in quattro punti: due traguardi raggiunti e dichiarati ancora da raggiungere, e due usciti dalla fascia di mezzo punto e di un decimo (il livello difficile; le scorte del principiante). Il secondo era il campione: con 300 semi lo scarto è 4,0, non 2,9. Il primo no: l'entrata avversaria del livello difficile è passata da 1,25 a 1,45.

| linea di base | corse | righe | violazioni | secondi | |
|---|---|---|---|---|---|
| su `fae525a` | 25 500 | 203 514 | 0 | 844,2 | rifiutata dal cancello |
| su `b79fa52` | 27 900 | 224 400 | 0 | 644,2 | superata da RDA-248 |
| `774db0e` | 27 900 | 224 127 | 0 | 368,3 | quella che vale |

La terza è stata presa ad albero pulito, a partite finite, su tutte le regole e i valori della build.

**Le acquisizioni hanno chiesto più giri.** Coi primi costi (70–100 monete) chi le comprava tutte vinceva meno di chi non ne comprava (62,9 contro 68,2 %, `prova.py`, 100 semi). Dimezzati, il metodico perdeva fino al 28,1 % (300 semi), fuori dalla sua fascia: ho cambiato la riserva del governo (da 30 a 80), l'ordine in cui compra e la quota dei feriti, provando dodici configurazioni (`bilanciamento/prove-di-valori.txt`). Ho anche cambiato il profilo: il metodico ne compra tre e non cinque.

**Errori miei.** Il traguardo dei feriti a 0,18, committato e poi superato da 0,20. Una corsa ospitata lanciata con dentro le 144 sessioni complete, e fermata. Il collaudo completo rifiutato una volta da una prova che portava ancora il livello difficile a 1,25: avevo cambiato il valore senza rilanciare quel modulo. Un albero di laboratorio tolto mentre una mia partita girava da lì: il pilota è rimasto orfano con VoiceOver acceso sul simulatore di WarSense, e l'ha spento la partita seguente. All'inizio della sessione ho compilato a pieno carico mentre due partite strumentate giravano (carico medio 33, e una volta 421): i numeri del paragrafo sul giorno 30 vengono da lì. La partita strumentata della sera, sul codice corretto e a carico basso, non ha chiusure perdute.

**I file di prova che dipendevano dal caso.** Con il meteo una partita nuova del regno ha un tempo diverso ogni volta. Quattro prove ospitate davano per certo il contrario (la frase di stato, il numero delle battaglie in sospeso): ora compongono l'atteso dallo stato.

**Il carico della macchina.** Durante le partite A e B altri progetti hanno portato il carico medio fino a 176; non li ho toccati. Mentre giravano ho compilato due volte con tre processori e priorità bassa, e acceso una terza partita strumentata.

**I cancelli visti fallire**: quattordici guasti di proposito, tutti rifiutati, con l'uscita in `Incarichi/41-2026-12-31-prodotti/cancelli-visti-fallire/`.

## 4. Il tester con VoiceOver

Partite di due anni attraverso il pilota (istanze 2; `scripts/sessione-da-tester.sh tester`). Diari, sintesi e schermate in `Incarichi/41-2026-12-31-prodotti/tester/`. A e B girano sul codice `098affe`; C e D sul `12692d9`, che contiene le correzioni nate dalle prime due. Nessun blocco del tester in nessuna.

**A — iPhone, guado e poi istmo, a marce forzate, media** (`iphone/guado-a-marce-forzate`; partita 7 396 s). 74 giornate, 7 battaglie, 15 marce forzate e 13 riposi.

- Anno 1. «Scegli la casella in cui arrivare oggi. La stanchezza pesa in battaglia, e passa con una giornata di riposo»; la casella: «acqua, strada battuta, raggiungibile oggi, invece che in 2 giorni», e sotto la pioggia, sull'acqua, «invece che in 5 giorni»; «Falco forza la marcia e arriva oggi in riga 4, casella 5: stanchezza lieve»; «Lupo riposa in riga 4, casella 5: la stanchezza passa». Una battaglia combattuta da stanchi: «I tuoi combattono con stanchezza lieve: colpiscono un poco meno» (dal registro del pilota, che tronca a 64 caratteri). Guado vinto in 11 giornate, istmo in 12.
- Alla fine dei fronti: «Lupo ritrova i suoi feriti guariti: 3 atomi di fanteria leggera», e «Dei feriti di Lupo guariscono 1 atomo di fanteria leggera, e Corvo li accoglie», che ho riscritto.
- D'inverno «Rete di stazioni e staffette. Costa: monete di bronzo 35 su 271, materiale da costruzione 11 su 53, animali 2 su 21. Chi chiami dalla patria arriva 2 giornate prima. Vale dalla primavera e per sempre»; in primavera «Acquisizione compiuta: Rete di stazioni e staffette».
- **Che cosa ha fatto correggere**: con le staffette, il contrattacco diceva ancora che le formazioni chiamate «impiegano lo stesso tempo» dell'avversario. Era falso, e solo da questa build poteva esserlo. Ora: «vi arriva fra 5 giornate […] chiama le formazioni dalla patria, che vi arrivano fra 3 giornate» (`40fad18`).
- Anno 2: due fronti perduti, e il territorio dell'istmo con essi. In primavera dell'anno 3 «Il regno avversario ha un'acquisizione nuova: Corpo permanente».

**B — iPad, istmo, in agguato, con le scorte, facile** (`ipad/istmo-in-agguato-facile`; partita 6 956 s). 59 giornate, 8 battaglie, 10 agguati e 54 rinnovi.

- «Anno 1, primavera, mancano 89 giornate all'inverno. Domani pioggia, possibilità alta. Giorno 1. Nessun gruppo ha ancora agito, sono 4. Comanda l'avversario Velko, ufficiale prudente»; alla chiusura «Comincia a piovere: chi si mette in marcia fuori dalle strade battute impiega un giorno in più», e due giorni dopo «Ha smesso di piovere».
- «riga 6, casella 2, tuo Corvo, in attesa, ancora in agguato, composta da 6 atomi di fanteria leggera»; e dall'altra parte, due volte, «La formazione avversaria in riga 1, casella 3 si è nascosta: non la vedi più».
- «Lupo, distrutto sul fronte, si ricompone con chi ne torna: 3 atomi di fanteria leggera, 1 atomo di fanteria pesante»: l'anno dopo Lupo c'è, e difende l'istmo.
- Anno 2: il contrattacco è respinto in 15 giornate («Vittoria: l'avversario ha richiamato il suo esercito dal fronte dell'istmo», «Il territorio dell'istmo resta tuo»); poi la selva, aperta al giorno 16 e perduta dopo 33 giornate.
- Una stonatura che lascio, e dichiaro: «Corvo, distrutto sul fronte, si ricompone con chi ne torna: 1 atomo di fanteria leggera». Un gruppo di un uomo solo è nella regola, ma chi gioca lo deve comandare ogni giornata. È scritta in S39f.
- **Che cosa ha fatto correggere**: la coda ferma (RDA-247), punto 3.

**C — iPad, pianura lunga e guado insieme, senza guardia, a marce forzate, difficile** (`ipad/pianura-lunga-e-un-altro-fronte-difficile`; partita 9 526 s). 214 giornate su quattro fronti, 25 marce forzate e 23 riposi.

- Due fronti nello stesso anno, due anni di fila: la pianura lunga vinta in 17 giornate, la selva in 19; il guado, tenuto da un gruppo solo, finisce ogni volta con l'inverno («L'inverno ha interrotto la guerra sul fronte del guado: nessun vincitore»). Il blocco si sente: «Bloccato: è avanti di 14 giornate sul fronte della pianura lunga, che è rimasto indietro».
- «Il regno avversario ha un'acquisizione nuova: Corpo permanente», già alla prima primavera: al livello difficile il governo ha di che comprare un anno prima.
- Nel diario 49 chiusure su 214 risultano non sentite: è la finestra sorda del pilota (punto 3), che ho tolto mentre questa partita girava. Ogni volta manca l'annuncio detto fra il secondo 1 e il 7.

**D — iPhone, istmo, in ATTESA e in agguato, con le scorte, media** (`iphone/istmo-in-attesa-e-in-agguato`; partita 13 320 s). 180 giornate, 7 battaglie, 365 ordini d'agguato.

- Chi aspetta finisce i viveri, e il presidio esce: sconfitta al giorno 18, poi tre volte «Vittoria: l'avversario si è ritirato», al 25, al 35 e al 40. I due anni finiscono con l'inverno, senza vincitore.
- Undici volte «La formazione avversaria […] si è nascosta: non la vedi più».
- **Che cosa ha fatto correggere**: il presidio si nascondeva e ricompariva a giorni alterni, tredici annunci in tredici giornate (RDA-248, `a3f4e62`). La sorveglia `QuintaEdizioneTest.test_chi_si_e_appostato_vi_resta_finche_si_ricorda_chi_aveva_accanto`.

**E — la D riascoltata sul codice della build**, iPhone, un anno di dodici giornate (`iphone/istmo-in-agguato-riascoltato-anno-breve`; partita 1 075 s). Il presidio si nasconde al giorno 6, come nella D, e fino all'inverno non si sente più; nella D ricompariva al 7 e si nascondeva di nuovo all'8. È la sola girata sul codice della build, ed è breve.

**In sintesi, rispetto alla build 40, per ciò che si è sentito.** Lo stato della mappa dice il tempo e la previsione. Un gruppo può arrivare oggi dove servivano giorni, e lo paga. Chi si nasconde resta nascosto, e si sente quando si nasconde l'altro. Alla fine di un fronte tornano dei feriti, e un gruppo distrutto ricompare più piccolo. D'inverno c'è qualcosa da comprare che resta. Due reparti uguali si sentono come uno. E gli annunci non restano più fermi dietro uno stato lasciato a metà.

## 5. Lo stato su App Store Connect

`./scripts/carica-testflight.sh` da `principale` a `a8cbc61`, al primo colpo: «massimo: 40 -> nuovo: 41»; note, registro e sessioni complete freschi; il collaudo completo rifatto dallo script e verde (sul simulatore 208 prove eseguite, 208 passate: `scripts/conta-prove.sh`); archivio, esportazione firmata coi certificati esistenti, `UPLOAD SUCCEEDED with no errors`. Uscita ridotta in `Incarichi/41-2026-12-31-prodotti/collaudo/caricamento-e-collaudo-completo.txt`. Prima, le sessioni complete (`scripts/esegui-sessioni-complete.sh`): verdi al `12692d9` e, dopo RDA-248, di nuovo al `f181c88`.

Verifica dall'esterno, dopo (`scripts/asc_api.py`): build 41 `VALID`, non scaduta, caricata il 2026-12-31T19:01:23-08:00, treno 1.1.0, il più alto dei tre; nota in italiano di 3 053 caratteri; gruppo «WarLab» interno con accesso a tutte le build; stato interno `IN_BETA_TESTING`. `scripts/controlla-build.py`: «registro e App Store Connect concordano: 41 build, la più alta è la 41». L'integrazione continua sul commit finale non l'ho aspettata.

## 6. Versioni

Valutazione in RDA-242: valori da 0.23.0 a 0.24.0, con la 0.23.0 fra le compatibili, perché cambiano regole che incidono su una partita in corso; testi fermi a 0.1.1, con le impronte rigenerate; schemi fermi a 2, 9 e 5, coi campi nuovi facoltativi e omessi quando nulli; quinta edizione delle regole di campagna, e un fronte già aperto prosegue con la sua. Versione di marketing non toccata. Macchina: macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4, simulatori su iOS 27.2 (24B8117).

## 7. Le decisioni prese da soli

RDA-239 le due parti sulla stessa situazione; RDA-240 e RDA-247 gli annunci; RDA-241 il meteo, con un fenomeno solo; RDA-242 le versioni; RDA-243 i feriti, che portano il traguardo del principiante dal cantiere 9 al 3; RDA-244 la marcia forzata, senza il secondo scatto di 01 §5.6.4; RDA-245 le acquisizioni, e perché il passaggio di fase aspetta; RDA-246 il livello difficile e i traguardi; RDA-248 chi è in agguato vi resta.

## 8. Le misure: raggiunto, non raggiunto, peggiorato

Traguardi: 42 letti, 35 raggiunti, 7 da raggiungere, 0 rifiuti (`scripts/bilanciamento.py traguardi`). I sette difetti noti ritrovati (`ritrova`). Il confronto intero con la build 40 è in `Incarichi/41-2026-12-31-prodotti/bilanciamento/confronto-con-la-linea-di-base-della-build-40.md`.

- **Raggiunti**: le sconfitte del principiante dal 55,3 al 45,0 %; le giornate di guerra da 39 a 46 (minimo 45); nessuna corsa ferma col caso acceso, né sulla linea di base né su mille semi del metodico a parte (`prova.py`, 35 s).
- **Cambiato molto**: le battaglie del metodico che nascono perché entra in un agguato avversario, da 1 330 su 5 162 a 232 su 5 460 (contate su `da_imboscata` nei dati grezzi delle due linee di base). Prima l'avversario appostava chi il giocatore aveva appena visto.
- **Peggiorato, e lo dichiaro**: il diretto, che attacca a testa bassa, perde il 60,4 % delle campagne (era 47,4) e vince il regno in 77,5 corse su cento (erano 93). La causa non è misurata; l'ipotesi è che i feriti tornano anche all'avversario.
- **Le acquisizioni valgono poco per chi gioca bene** (il metodico vince il 63,8 % senza nessuna e il 64,4 con tutte) e quattro punti per il principiante: la partita finisce prima che si ripaghino.
- **Sul filo**: cinque grandezze stanno a meno di un punto e mezzo dal limite della loro fascia. Sono elencate in §11.

## 9. In coda

**Fatto senza che fosse chiesto.** I feriti che guariscono, che il piano non prevedeva: sono la strada con cui il traguardo del principiante si è raggiunto senza toccare la battaglia. La coda ferma. Il livello difficile. I dati grezzi della linea di base da 58 a 34 MB, togliendo dalle righe dei bivi ciò che nessuna misura legge; le metriche rifatte da essi sono identiche. Cinque traguardi nuovi e due bivi.

**Chiesto e non fatto.** L'autonomia per volume, che la sezione 11 elencava ancora fra le voci del cantiere 3, passa al 9 (S39b). Del cantiere 4 restano la fase antica, il passaggio, gli archetipi e le macchine (S39c). I sette traguardi mancanti, con chi li ha in carico, sono in §11.

**I tempi.** Linea di base: tre corse, 844, 644 e 368 s. Collaudo completo: quattro giri verdi da 9 a 17 minuti, compreso quello del caricamento, e uno rifiutato. Sessioni complete: due corse, circa 25 minuti l'una. Tester: A 7 396 s, B 6 956, C 9 526, D 13 320, E 1 075, due alla volta (`tempi.txt` di ciascuna); le partite strumentate e la prova del pilota, altre cinque brevi. Le prove di valori: 37, da 25 s a tre minuti. Caricamento: dalle 03:46 alle 04:02, collaudo compreso.
