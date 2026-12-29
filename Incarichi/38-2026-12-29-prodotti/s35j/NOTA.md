# S35j — le battaglie che si fermano: è il tester, non il gioco

Incarico 38, 29 dicembre 2026. I numeri vengono dai diari (`diario.jsonl`) dell'incarico 37 e di questa cartella, letti con Python; lo strumento è detto dove compare.

## Che cosa dicono i diari dell'incarico 37

Le sei battaglie arrivate al tetto dei quaranta turni (`Incarichi/37-2026-12-28-prodotti/tester/*/*/diario.jsonl`, voci `resoconto_della_battaglia`) hanno tutte la stessa firma, e nessuna delle altre sette l'ha:

| partita, battaglia | mazzo all'apertura (tessere) | perdite proprie | riserve mai schierate |
|---|---|---|---|
| pianura lunga, 2 | fanteria pesante da 12 × 2, cavalleria da 9, cavalleria da 3 | 1680 su 1680 impegnati | 3 |
| istmo, 3 | cavalleria da 9, cavalleria da 3, fanteria pesante da 4 × 4 | 990 su 990 | 5 |
| istmo, 4 | cavalleria da 3, fanteria pesante da 4 × 4 | 890 su 890 | 3 |
| istmo, 5 | fanteria pesante da 4 × 3 | 560 su 560 | 2 |
| istmo, 6 | fanteria pesante da 4 × 2 | 560 su 560 | 1 |
| guado senza guardia, 3 | fanteria pesante da 12 × 2, cavalleria da 9, cavalleria da 3 | 1680 su 1680 | 3 |

In tutte, ciò che il tester aveva messo in campo è perduto per intero e gli restano riserve mai scese. Da quel momento il tester non ha reparti da comandare e non schiera; l'avversario non ha un nemico sul campo verso cui muovere (`TatticoBattaglia.comandoDiReparto` restituisce nulla se non ci sono reparti nemici) e chiude il turno; la battaglia non è conclusa perché chi ha riserve schierabili non è annientato (`MotoreBattaglia.haRiserveSchierabili`, 01 §15.2.3). È ciò che si sentiva: «Turno N, agisce l'avversario. Turno N, tocca a te». Nelle sette battaglie finite prima del tetto le riserve mai schierate sono 0, 0, 0, 0, 3, 4 e 4: le tre con riserve sono finite col reparto in campo ancora vivo (perdite proprie 804 su 1680, 241 su 990 e 241 su 990).

## Perché il tester non schierava

Due errori di `scripts/tester.py` (funzione `battaglia`, com'era alla build 37: `tester-della-build-37.py` in questa cartella), nati quando gli assetti hanno portato in battaglia tessere con più esemplari e più tessere della stessa specie (incarico 33):

1. **Il doppio tocco su una tessera già scelta la lascia** (`SchermataBattaglia.toccaElementoDeck`: `.deseleziona` se la tessera è quella selezionata). Dopo il primo esemplare di una tessera da due la tessera resta scelta; il tester la riattivava per piazzare il secondo, e così la lasciava; non vedendo celle che la accettassero la riattivava ancora, e usciva dal giro con la tessera SCELTA. Con una tessera scelta il doppio tocco su un proprio reparto è un piazzamento su una cella occupata: il gioco risponde «occupata» (lo si sente nei diari a ogni turno) e il reparto non riceve l'ordine. Così il tester non schierava il secondo esemplare e non comandava più nessuno.
2. **Due tessere della stessa specie hanno la stessa etichetta** («cavalleria manovrata», col valore che le distingue). Il tester attivava una tessera per la sola etichetta, e il pilota toccava la prima che la porta: esaurita la cavalleria da nove, ogni tentativo di scegliere quella da tre cadeva sulla tessera esaurita («bersaglio non valido»), e lo schieramento si fermava lì, anche per le tessere che la seguono.

## La riproduzione col pilota, e la prova della correzione

Lo scontro di prova (`scenari.json`) ha nel mazzo del giocatore le due cose: fanteria leggera × 3, fanteria pesante × 2, e due tessere «tiratori». `corri.sh` accende il pilota con VoiceOver su un simulatore di WarSense, apre lo scontro e lo fa combattere a una versione del tester (`scontro-col-tester.py`). App e pilota compilati dal commit `5f254b8` (`compilazione.txt`: stessa impronta dei sorgenti al commit di questo incarico).

| corsa | tester | sciami schierati | turni | esito |
|---|---|---|---|---|
| `iphone-tester-della-build-37/` (iPhone Air · 2) | build 37 | 1 su 7 (`schieramenti`: 1) | 40, tetto | BLOCCO «la battaglia non finisce»; resoconto: perdite 500 su 500 impegnati, riserve mai schierate 6; «occupata» al turno 20; dal turno 25 soltanto il cambio di turno |
| `ipad-tester-corretto/` (iPad Pro 13 · 2) | corretto | 7 su 7 (5 al primo turno, 2 al secondo) | 27 | conclusa per annientamento, senza blocchi: «Sconfitta: le tue forze sono state annientate», durata 28 turni, perdite 3700 su 3700, inflitte 2883, riserve mai schierate 0 (schermata `resoconto-anno-0-giorno-0.png`) |

Nella corsa corretta gli esiti del pilota mostrano ciò che il tester ora legge: dopo il primo piazzamento la tessera «fanteria leggera» porta il tratto `selezionato` e il valore «…, 2 esemplari, selezionata», e il tester piazza il secondo e il terzo esemplare senza riattivarla; le due tessere «tiratori» si distinguono per l'indice; a fine schieramento nessuna tessera resta scelta.

## Conclusione

È un limite del tester. Il gioco fa ciò che le regole dicono: chi ha riserve schierabili non è annientato, e finché non le schiera o non dichiara la resa la battaglia resta sua da giocare; l'avversario senza un nemico in campo non muove. Un giocatore che ascolta ha tre segni di dov'è: la tessera scelta dice «selezionata» nel proprio valore, le celle dicono «bersaglio non valido» o «libera, costa…» finché una tessera è scelta, e l'attivazione di una cella occupata dice «occupata».

Corretto in `scripts/tester.py`: `tessere_del_mazzo` (legge nome, valore, esemplari e tratto `selezionato`, e l'indice fra le tessere con lo stesso nome), `schiera` (piazza la tessera scelta; lascia e salta quella che nessuna cella accetta; a fine schieramento lascia ogni tessera scelta), e l'attesa che la voce taccia prima di leggere il resoconto (sull'iPad il giro della schermata, fatto mentre VoiceOver diceva ancora la coda dei colpi, riportava gli annunci e non le voci del resoconto: `diario.jsonl` della corsa corretta).

Non verificato qui: una battaglia nata da una campagna, col tester corretto. La verificano le partite intere di questo incarico (`../tester/`).
