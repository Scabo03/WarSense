# Incarico 42 — resoconto

LA BUILD 42 È USCITA: treno 1.1.0, dal commit `6078f4b` (codice al `c686766`), valida su App Store Connect e in prova nel gruppo interno. Ramo `incarico-42`, fuso su `principale`. Sessione del 1° gennaio 2027, dalle 04:03 alle 17:55 circa, eseguita da Claude Opus 5.6.

Il cantiere 5 è chiuso: la fortezza, l'assedio, la postazione rinforzata, il campo di battaglia dalla casella. Del cantiere 6 c'è il secondo regno. Del cantiere 4 c'è tutto, salvo i guasti delle macchine: il passaggio alla fase antica, cinque acquisizioni, i tiratori e le macchine da tiro. L'ordine di ripresa è in `Fondamenta/progetto-d-insieme.md` §11.

## 1. Stato di partenza

L'incarico 41 era chiuso: build 41 (treno 1.1.0, da `a8cbc61`, codice al `a3f4e62`) valida e in prova, `principale` e `origin/principale` a `120bc8a`, albero pulito. Valori 0.24.0, testi 0.1.1, schemi 2, 9 e 5, quinta edizione delle regole di campagna, linea di base al commit `774db0e` (42 traguardi, 35 raggiunti).

**L'integrazione continua**, dall'API pubblica di GitHub: la corsa 53079602192 sull'ultimo commit del principale, `120bc8a`, è finita con `success` (1° gennaio, 03:02–03:53 UTC). La 53077947792 su `a8cbc61` era `failure` senza una prova fallita: «The job was not acquired by Runner of type hosted even after multiple attempts».

**Le grandezze sul filo**, guardate per prime: in §8.

## 2. Le modifiche, una riga ciascuna

- `09234c7` — `Incarichi/42-2027-01-01-il-cantiere-5-e-oltre-incarico.md`, `Incarichi/README.md`.
- `22c0c2a`, `0accc3f` — la postazione rinforzata e la sesta edizione (RDA-249): `Codice/Sources/Motore/{MotoreCampagna,MotoreBattaglia,StrategaDiFronte}.swift`, `combattimento.json`, `Codice/Tests/MotoreTest/PostazioneRinforzataTest.swift`.
- `1359583`, `943877a` — la fortezza, l'assedio, il blocco, la sortita (RDA-250, RDA-251): `Codice/Sources/Motore/{Fortezza,PresaDelQuartierGenerale,MotoreRegno}.swift`, `fortezza-campagna.json`, `regno.json`, `Valori/Mappe/`, `Applicazione/Sorgenti/{SchermataMappaCampagna,SchermataPatria,SchermataCampagne}.swift`, `FortezzaTest`, `OpereDelRegnoTest`, `FortezzaNellInterfacciaTest`.
- `d05c625` — il campo dalla casella (RDA-252): `Codice/Sources/Motore/PonteCampagnaBattaglia.swift`.
- `08810ce` — pochi feriti non rifanno un gruppo (RDA-256): `Codice/Sources/Motore/ForzeDelRegno.swift`.
- `b9a957a` — il secondo regno e il suo governo (RDA-253, RDA-254): `regno.json` (`altri_regni`), cinque mappe, `SecondoRegnoTest`.
- `f300628` — valori 0.25.0, l'edizione delle regole del regno (RDA-255), la partita salvata della build 41: `Codice/Sources/Sessione/SessioneRegno.swift`, `SalvataggiBuild41Test`.
- `0c09982` — `Codice/Sources/Verifica/PartitaAvanti.swift`, `Applicazione/ProveOspitate/MondoNellInterfacciaTest.swift`.
- `ae63124`, `2130c6a` — misure e traguardi: `Bilanciamento/{piano,profili,traguardi}.json`, `scripts/bilanciamento.py`, `scripts/tester.py`.
- `b1c7c9c` — la fase antica (RDA-257, RDA-258): `Codice/Sources/Dati/ValoriAcquisizioni.swift`, `Codice/Sources/Motore/MotoreRegno.swift`, `archetipi.json`, `Applicazione/Sorgenti/{PartitaRegno,SchermataPatria}.swift`, `FaseAnticaTest`.
- `3b76db5` — la fortezza a venti monete, il riparo a 0,92; `Fondamenta/{01,02,03,05}`, piano 1.7.
- `8ef8943` — registro RDA-249–258, scostamenti S40, `Bilanciamento/LEGGIMI.md`, le note.
- `17319c3` — chi non forma uno sciame non va al fronte (RDA-256): `MotoreRegno.swift`, `GruppiTroppoPiccoliTest`.
- `14ba79d` — `Incarichi/42-2027-01-01-prodotti/cancelli-visti-fallire/`, `tester/sintesi.py`.
- `5d6325f` — l'esercito che non osa, richiamato (RDA-259): `Codice/Sources/Motore/PresaDelQuartierGenerale.swift`, `stratega-campagna.json`, `EsercitoCheNonOsaTest`.
- `634bb25` — la linea di base che vale; `Bilanciamento/traguardi.json`, piano, registro.
- `c686766` — il separatore degli ambiti dai testi: `Codice/Sources/Segnali/SignificatiRegno.swift`.
- Gli altri commit: scostamenti S40h e S40i (`f55ec72`), le prove del richiamo (`fe4e8aa`, `f1f65ae`), diari, note, esiti.

## 3. Che cosa è successo durante l'esecuzione

**Due misure che ingannavano.** La prima linea di base è stata rifiutata dal cancello dei traguardi: le forze del prudente a 137,5, massimo 135. Con duecento semi quella mediana andava da 124 a 145; con mille vale 133. Ho portato il tronco a mille semi e non ho toccato la fascia. La seconda è più seria: la fortezza a trenta monete, buona con duecento semi, con seicento era una trappola per tutti (chi ne costruiva una ogni inverno vinceva dal 7 al 16 per cento di regni in meno). Costa venti, e il governo avversario ne tiene ottanta per le leve.

**Un traguardo contava male.** `prese_senza_battaglia` è scritto per duemila campagne e leggeva il conto assoluto: con cinque volte i semi usciva dalla fascia senza che nulla fosse cambiato. Ora legge quello che dice.

**Il passaggio di fase** non era nel mio piano della mattina. Il codice delle acquisizioni conosceva già le fasi, e restava capacità. Con la soglia a quattro cadeva al quarto anno; a cinque, al quinto.

**Il regno già vinto.** Un regno si riapre rigiocando il giornale. Chi aveva vinto con la build 41 avrebbe visto comparire Moldar in un inverno già giocato, e il giornale si sarebbe rotto: l'ho visto accadere nella prova (`giornaleCorrotto`), e da lì viene l'edizione delle regole del regno.

**Che cosa ha trovato il tester**: in §4.

**I cancelli visti fallire**: quattordici guasti di proposito, tutti rifiutati, con l'uscita in `Incarichi/42-2027-01-01-prodotti/cancelli-visti-fallire/`.

**Errori miei.** Una corsa della linea di base fermata a metà, e una buttata: avevo trovato un difetto del gioco dopo averla lanciata. Cinque in tutto, dove ne bastavano tre. Il costo della fortezza a trenta monete, scritto come buono nel registro e poi smentito. Nel registro avevo scritto che Moldar, con la rendita alla pari, «cadeva troppo presto»: le prove dicono un'altra cosa (attaccava meno del primo regno), e l'ho corretto prima del commit finale. Ho acceso altri due simulatori mentre girava la partita A, e lì quattro chiusure di giornata su 69 risultano non sentite; due cadono proprio in quei minuti. Una delle altre è nel registro del pilota poco dopo. Nelle altre tre partite nessuna su 383. La causa non è accertata.

## 4. Il tester con VoiceOver

Partite attraverso il pilota (`scripts/sessione-da-tester.sh tester`). Diari, sintesi e schermate in `Incarichi/42-2027-01-01-prodotti/tester/`. A, B e D cominciano da un regno già avanti, giocato dal motore (`StrumentoVerifica --partita-avanti`, slot in `tester/partenze/`): un tester non può giocare otto anni per incontrare il secondo regno. A e B girano sul codice `8ef8943`; C e D sul `17319c3`; E sul `634bb25`, che ha lo stesso codice della build. Nessun blocco del tester.

**A — iPhone, due anni dal terzo, all'assalto delle fortezze** (`iphone/assedio-della-selva`; 7 036 s). 69 giornate, 12 battaglie.

- «Mappa Selva, 8 righe per 8 caselle. Il tuo quartier generale è in riga 8, casella 3. L'avversario ha una fortezza in riga 5, casella 4: vanno presi lei e il quartier generale». La casella: «fortezza avversaria, con la guarnigione, bloccata, sortita lontana, bosco, strada battuta».
- All'assalto: «Il campo è terreno rotto», «L'avversario combatte dentro le mura: subisce molti meno danni» (questa dal registro del pilota: il tester ascoltava l'apertura per due secondi e mezzo, ora quattordici). Poi «Sei dentro la fortezza avversaria, in riga 5, casella 4: se la tieni sarà presa fra 1 giornata» e «è presa, e fino all'inverno non serve più a nessuno: resta il quartier generale».
- La selva vinta in 28 giornate, l'istmo perduto; l'anno dopo la fortezza della capitale presa, e il fronte perduto. Due fortezze proprie ordinate e compiute.
- **Che cosa ha fatto correggere**: Falco, due cavalieri e due fanti pesanti, entra nella fortezza e la battaglia finisce in un turno: «Sconfitta: le tue forze sono state annientate […] 0 punti su 0 impegnati». Chi non forma uno sciame ora non parte (`17319c3`).

**B — iPad, tre inverni dal nono anno, il secondo regno e la fase antica** (`ipad/il-secondo-regno-e-la-fase-antica`; 19 802 s). 180 giornate, nessuna battaglia.

- D'inverno: «La capitale è caduta: il regno avversario è vinto», poi «Ora confini col regno di Moldar: ha i suoi territori e i suoi ufficiali, e il suo governo attacca anche ciò che non è mai stato suo».
- In primavera il riquadro, letto per intero: «Comincia la fase antica», «Il tuo regno è arrivato in fondo a ciò che sapeva fare, e comincia a fare cose diverse», gli ambiti, gli avversari, le truppe, «Prosegui». Soltanto dopo averlo chiuso si sente la primavera, e «L'avversario marcia sul territorio della pianura lunga: vi arriva fra 5 giornate». Le riserve dicono «monete di elettro».
- Negli inverni dopo: la fionda e la macchina da tiro comprate, «Leva di tiratori ordinata: pronta in primavera», «Leva di macchine da tiro ordinata: pronta in estate».
- **Che cosa ha fatto correggere**: Moldar attacca la pianura lunga, il tester chiama otto gruppi e li tiene fermi, e l'esercito avversario gli gira attorno per 90 giornate; l'anno dopo altre 90. Ora il governo lo richiama (RDA-259).

**C — iPhone, un regno da zero, facile** (`iphone/da-zero-con-la-fortezza`; 7 242 s). 73 giornate, 6 battaglie. Guado e istmo vinti il primo anno, in 11 giornate ciascuno; «Fortezza ordinata per il territorio del guado: pronta in primavera», e in primavera «La fortezza nel territorio del guado è compiuta». Il secondo anno la selva perduta dopo 51 giornate: «Feriti di Lince guariti: 1 atomo di fanteria pesante, 2 atomi di fanteria leggera, e Corvo li accoglie».

**D — iPad, due anni dal sesto, col blocco** (`ipad/il-blocco-della-capitale`; 10 916 s). 130 giornate, 8 battaglie.

- Il blocco intero: «Blocchi la fortezza avversaria in riga 6, casella 5: chi le sta attorno non riceve più rifornimenti, e se resti la guarnigione finirà per uscire»; sei giornate dopo «Sortita imminente: alla prossima chiusura la guarnigione della fortezza avversaria esce contro chi la blocca»; poi «è uscita contro di te, in riga 6, casella 6: combatte fuori dalle mura». Battaglia vinta, fortezza presa due giornate dopo.
- Il secondo anno la capitale cade, e confina Moldar.
- Il rifiuto nuovo: «i suoi uomini non bastano a formare uno sciame, e sul fronte non potrebbe combattere». Quattro gruppi così in un regno solo: S40i.

**E — la B riascoltata sul codice della build**, iPad, due inverni e un anno (`ipad/il-secondo-regno-riascoltato`; 8 065 s). 89 giornate, 4 battaglie, tutte le chiusure sentite.

- Stavolta Moldar combatte. I gruppi troppo piccoli non partono più, e con tre soli in difesa Brannek non si vede in inferiorità: gira attorno al quartier generale dal giorno 16 al 27, poi entra. Due battaglie perdute, «L'avversario combatte senza provviste, primo giorno: colpisce meno e regge meno», la terza vinta: «Fronte concluso: l'avversario ha richiamato il suo esercito. Il fronte è tuo». È il richiamo dell'esercito battuto, quello di RDA-232.
- Nello stesso anno si apre un fronte contro le colline, che sono di Moldar: 57 giornate, una battaglia perduta, e l'inverno.
- **Il richiamo dell'esercito che non osa, RDA-259, in una partita non si è sentito.** Lo provano `EsercitoCheNonOsaTest`, con i gruppi e le caselle della partita B, e le corse (nessuna difesa fino all'inverno su 9 500, 500 semi). Nella partita B sarebbe caduto attorno al giorno 32 o 34: al 25 l'esercito aveva un gruppo alle spalle, e il richiamo aspetta che ne esca.

**In sintesi, rispetto alla build 41, per ciò che si è sentito.** Sulla mappa c'è un luogo in più che conta, e si può prendere in due modi. D'inverno c'è qualcosa da costruire. L'apertura di una battaglia dice dove si combatte e dietro che cosa. Vinto il primo regno la partita continua, con un avversario che viene a cercarti. Un'epoca nuova comincia, e si sente una volta sola.

## 5. Lo stato su App Store Connect

`./scripts/carica-testflight.sh` da `principale` a `6078f4b`, al primo colpo: note, registro e sessioni complete freschi; il collaudo completo rifatto dallo script e verde (sul simulatore 213 prove eseguite, 213 passate: `scripts/conta-prove.sh`); archivio, esportazione firmata coi certificati esistenti, «UPLOAD SUCCEEDED with no errors». Uscite ridotte in `Incarichi/42-2027-01-01-prodotti/collaudo/`.

Prima del caricamento: un collaudo completo rifiutato da `ConfiniTest` (una virgola scritta nel codice invece che nei testi), e uno verde sul `c686766`; le sessioni complete verdi sullo stesso commit (144 di campagna dall'interfaccia, e 32 di battaglia nel motore).

Verifica dall'esterno, dopo (`scripts/asc_api.py`): build 42 `VALID`, non scaduta, caricata il 2027-01-01T08:45:50-08:00, treno 1.1.0, il più alto dei tre; nota in italiano di 2 757 caratteri; gruppo «WarLab» interno con accesso a tutte le build; stato interno `IN_BETA_TESTING`. `scripts/controlla-build.py`: «registro e App Store Connect concordano: 42 build, la più alta è la 42». L'integrazione continua sul commit finale non l'ho aspettata.

## 6. Versioni

Valutazione in RDA-255: valori da 0.24.0 a 0.25.0, con la 0.24.0 fra le compatibili, perché cambiano regole che incidono su una partita in corso; testi fermi a 0.1.1, con le impronte rigenerate; schemi fermi a 2, 9 e 5, coi campi nuovi facoltativi; sesta edizione delle regole di campagna e seconda di quelle del regno, scritta nel giornale. Versione di marketing non toccata. Macchina: macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4, simulatori su iOS 27.2 (24B8117).

## 7. Le decisioni prese da soli

RDA-249 la postazione; RDA-250 la fortezza; RDA-251 le mura, il blocco, la sortita; RDA-252 il campo; RDA-253 i regni uno dopo l'altro, invece dei due insieme che voleva il piano; RDA-254 il governo che attacca; RDA-255 le versioni; RDA-256 le altre opere che non si costruiscono, e i gruppi troppo piccoli; RDA-257 il passaggio di fase, col suo traguardo corretto e i feriti a 0,19; RDA-258 i tiratori e le macchine da tiro; RDA-259 il richiamo dell'esercito che non osa.

## 8. Le misure: raggiunto, non raggiunto, peggiorato

Traguardi: 51 letti, 44 raggiunti, 7 da raggiungere, 0 rifiuti (`scripts/bilanciamento.py traguardi`). I sette difetti noti ritrovati (`ritrova`). Linea di base al commit `5d6325f`: 49 100 corse, 440 467 anni, nessuna violazione, nessuna corsa ferma. Il confronto con la build 41, profilo per profilo, è in `Incarichi/42-2027-01-01-prodotti/bilanciamento/confronto-con-la-build-41.md`.

- **Cantiere 5, raggiunti**: un territorio con un gruppo dentro la fortezza si tiene 87 volte su cento (minimo due su tre); costruire conviene a chi difende; assaltare e bloccare valgono uguale.
- **Cantiere 4, raggiunti**: il passaggio cade al 38 % della partita di chi gioca bene; rinviarlo non conviene; la fase antica non rende più forti di colpo.
- **Cantiere 6**: il secondo regno si vince, dura sette anni e attacca. NON raggiunti il peso delle notizie (3,1 punti, minimo 10), la condotta pari, il difensore attaccato, e la partita fra i 25 e i 45 anni: coi due regni finisce al quattordicesimo.
- **Non raggiunti, passati al cantiere 9**: la guardia che paga, il quartier generale che si riprende.
- **Peggiorati, e li dichiaro**: il diretto vince il regno in 42,8 corse su cento (erano 77,5), l'aggiratore in 75,1 (erano 84,0). L'ipotesi è la fortezza dell'interno e della capitale; non è misurata da un bivio a parte.
- **Le grandezze sul filo della sezione 11**, com'erano e come sono: giornate di guerra 46 → 49; vittorie del principiante 50,0 → 48,6; sconfitte del metodico 24,6 → 25,0, adesso sul limite; forze del prudente 134,5 → 130; scarto fra i due capi 32,0 → 12,3, misurato con il doppio delle campagne.

## 9. In coda

**Fatto senza che fosse chiesto.** `StrumentoVerifica --partita-avanti`, che scrive un regno salvato già avanti. Il tronco della linea di base a mille semi, e lo specchio a seicento campagne. Il traguardo delle prese senza battaglia letto per duemila campagne. Il tester che riprende un regno salvato, costruisce, blocca, rinforza.

**Chiesto e non fatto.** Del cantiere 6 mancano il regno lontano, la specializzazione, gli ufficiali che cadono; del cantiere 4 i guasti delle macchine. Mi sono fermato dopo una parte completa. Non ho un dato che dica esaurita la capacità della sessione: è una scelta, perché il regno lontano chiede altre cinque mappe, sei ufficiali e una taratura sua, cioè un altro giro intero di misure e di partite, e la build c'era. L'ordine di ripresa è in §11 del piano. Il richiamo dell'esercito che non osa non si è sentito in una partita (§4, E). Le macchine da tiro e i tiratori si sono ordinati dall'interfaccia, e non si sono portati in battaglia in una partita del tester: li provano le corse (un metodico che acquisisce tutto ne ha nell'esercito dall'ottavo anno: `--partita-avanti`, semi 30 e 150) e `PostazioneRinforzataTest`.

**Un peso da guardare.** I dati grezzi della linea di base sono 73 MB (erano 34), sopra i 50 che GitHub consiglia per un file, e sotto i 100 che rifiuta. Il prossimo giro deve snellirli prima di aggiungere bivi.

**I tempi.** Linea di base: quattro corse intere, 526, 838, 902 e 1 369 s (l'ultima a bassa priorità), e una fermata. Collaudo completo: uno rifiutato dopo 10 minuti; uno verde insieme alle sessioni; quello del caricamento, 17 minuti. Sessioni complete 43 minuti, col collaudo accanto (da sole ne prendono circa 25). Tester: A 7 036 s, B 19 802, C 7 242, D 10 916, E 8 065, fino a quattro insieme (`tempi.txt` di ciascuna). Caricamento, collaudo compreso, 22 minuti. Guasti di proposito: quattordici in 9 minuti.
