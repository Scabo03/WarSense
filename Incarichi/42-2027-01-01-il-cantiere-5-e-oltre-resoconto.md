# Incarico 42 — resoconto

ESITO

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
ALTRI_COMMIT

## 3. Che cosa è successo durante l'esecuzione

**Due misure che ingannavano.** La prima linea di base è stata rifiutata dal cancello dei traguardi: le forze del prudente a 137,5, massimo 135. Con duecento semi quella mediana andava da 124 a 145; con mille vale 133. Ho portato il tronco a mille semi e non ho toccato la fascia. La seconda è più seria: la fortezza a trenta monete, buona con duecento semi, con seicento era una trappola per tutti (chi ne costruiva una ogni inverno vinceva dal 7 al 16 per cento di regni in meno). Costa venti, e il governo avversario ne tiene ottanta per le leve.

**Un traguardo contava male.** `prese_senza_battaglia` è scritto per duemila campagne e leggeva il conto assoluto: con cinque volte i semi usciva dalla fascia senza che nulla fosse cambiato. Ora legge quello che dice.

**Il passaggio di fase** non era nel mio piano della mattina. Il codice delle acquisizioni conosceva già le fasi, e restava capacità. Con la soglia a quattro cadeva al quarto anno; a cinque, al quinto.

**Il regno già vinto.** Un regno si riapre rigiocando il giornale. Chi aveva vinto con la build 41 avrebbe visto comparire Moldar in un inverno già giocato, e il giornale si sarebbe rotto: l'ho visto accadere nella prova (`giornaleCorrotto`), e da lì viene l'edizione delle regole del regno.

**Che cosa ha trovato il tester**: in §4.

**I cancelli visti fallire**: quattordici guasti di proposito, tutti rifiutati, con l'uscita in `Incarichi/42-2027-01-01-prodotti/cancelli-visti-fallire/`.

**Errori miei.** ERRORI

## 4. Il tester con VoiceOver

TESTER

## 5. Lo stato su App Store Connect

ASC

## 6. Versioni

Valutazione in RDA-255: valori da 0.24.0 a 0.25.0, con la 0.24.0 fra le compatibili, perché cambiano regole che incidono su una partita in corso; testi fermi a 0.1.1, con le impronte rigenerate; schemi fermi a 2, 9 e 5, coi campi nuovi facoltativi; sesta edizione delle regole di campagna e seconda di quelle del regno, scritta nel giornale. Versione di marketing non toccata. MACCHINA

## 7. Le decisioni prese da soli

RDA-249 la postazione; RDA-250 la fortezza; RDA-251 le mura, il blocco, la sortita; RDA-252 il campo; RDA-253 i regni uno dopo l'altro, invece dei due insieme che voleva il piano; RDA-254 il governo che attacca; RDA-255 le versioni; RDA-256 le altre opere che non si costruiscono, e i gruppi troppo piccoli; RDA-257 il passaggio di fase, col suo traguardo corretto e i feriti a 0,19; RDA-258 i tiratori e le macchine da tiro.

## 8. Le misure: raggiunto, non raggiunto, peggiorato

MISURE

## 9. In coda

CODA
