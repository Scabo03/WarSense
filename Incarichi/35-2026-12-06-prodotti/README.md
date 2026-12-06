# Prodotti dell'incarico 35 — Lo stratega dell'avversario: una proposta misurata

Il resoconto è `../35-2026-12-06-stratega-dell-avversario-proposta-misurata-resoconto.md`. La proposta e le domande per il titolare sono `Proposte/stratega-dell-avversario.md` e `Proposte/domande-per-il-titolare-sullo-stratega.md`. Non c'è build.

## `misure/` — le misure, coi dati grezzi e lo strumento

Strumento: `StrumentoVerifica`. Ogni variante è una cartella con quattro corse — `regno/` e `regno-tattico-pari/` (banco del regno, 200 partite di 5 anni per condotta), `frequenza/` e `frequenza-tattico-pari/` (misura della frequenza, 200 partite per mappa e per condotta, 730 giornate al più) — e `corsa.txt`, che dice le opzioni, il binario, i secondi e l'ora. In ogni corsa: i dati grezzi `*.jsonl.gz`, una riga JSON per anno o per partita, e il rapporto in testo dello strumento.

- `corri.sh` — una variante: le quattro corse, e la compressione dei dati grezzi.
- `lotto.sh` — tutte le varianti di laboratorio con lo stesso binario; è l'elenco delle varianti con le loro opzioni.
- `alleggerisci.py` — sostituisce un file di dati grezzi uguale byte per byte a quello di un'altra variante con un rimando `*.jsonl.gz.uguale-a` (54 file su 144: le opzioni del regno non toccano la misura della frequenza).
- `tabelle.py` → `tabelle.txt` (per variante, tattico, condotta e fronte o mappa: le battaglie per anno e chi le ha cercate; le campagne vinte, perse e interrotte; le prese del quartier generale nelle due direzioni e quelle senza battaglia; le battaglie senza un colpo; le campagne ferme su una battaglia che non finisce; gli anni senza battaglie; l'avversario anno per anno; la durata delle campagne) e `confronto.txt` (una riga per variante, tattico e condotta, tutti i fronti).
- `uguaglianza.py` → `uguaglianza.txt`: le tre condotte di prima danno oggi le partite dell'incarico 34; la copia di laboratorio senza opzioni gioca come il principale; in ogni riga la somma di chi ha cercato le battaglie è il numero delle battaglie.

Le varianti:

- `oggi` — il principale (binario di `Codice/`), con le quattro condotte.
- `oggi-con-la-condotta-in-attesa` — la copia di laboratorio senza opzioni: il gioco di oggi, più la quinta condotta «in attesa» (la partita dei due anni del tester).
- `banco-fronte-stesso`, `banco-fronte-debole` — il gioco di oggi col giocatore che sceglie il fronte in altro modo.
- `campagna-*` — la condotta di campagna: la sortita in sette forme, e il presidio che comincia sul quartier generale.
- `regno-*` — il regno: segue la minaccia, riserva (intera e di metà, con quattro ritardi), tutti accorrono, reclute tardive.
- `stima-scorte-senza-taglio` — il limite superiore delle scorte della tappa 4.
- `insieme-*` — i due livelli insieme; `insieme-consigliato*` è l'insieme delle opzioni raccomandate, con le tre scelte del fronte.

## `laboratorio/` — la copia di laboratorio, come differenza

`LEGGIMI.md` dice che cos'è e le opzioni. `differenza.diff` è il suo codice come differenza dal commit in `base.txt`; `ricostruisci.sh` la rifà e la compila; `ricostruzione-provata.txt` è la prova che la copia ricostruita ridà una variante byte per byte; `varianti.txt` è l'elenco delle varianti con le opzioni.

## `cancelli-visti-fallire/`

- `condotta-ingenua-mutazioni.txt` (da `mutazioni.py`) — otto mutazioni della condotta ingenua e della misura di chi cerca la battaglia, tutte uccise da `CondottaIngenuaTest`.
- `uguaglianza-vista-rifiutare.txt` — `uguaglianza.py` su una copia dei dati alterata di proposito in una riga.

## `integrazione-continua/`

`prova-del-download.py` e `prova-del-download.txt`: il blocco di comandi del passo che scarica xcodegen, estratto da `.github/workflows/collaudo.yml` ed eseguito in locale contro un servitore che risponde come ciascuno dei quattro casi vuole, compreso quello in cui il passo deve fallire.

## `collaudo/`

`collaudo-completo.txt`: l'esito di `scripts/collaudo-completo.sh` sul codice consegnato.
