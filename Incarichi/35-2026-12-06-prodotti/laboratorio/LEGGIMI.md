# La copia di laboratorio dell'incarico 35

Una sola copia del pacchetto `Codice/`, presa dal ramo `incarico-35` al commit scritto in `base.txt`, con TUTTE le
varianti provate dentro, ciascuna spenta finché un'opzione non la accende. Non è nel repository e non si fonde nel
principale: sta in `Applicazione/build-interattivo/lab35/Codice`, che `.gitignore` esclude. Qui ne è consegnata la
differenza dal principale.

- `differenza.diff` — `diff -ruN` fra `Codice/Sources` e `Codice/Package.swift` del commit di base e gli stessi
  della copia. Ogni riga aggiunta che cambia il comportamento è marcata `LABORATORIO` nel sorgente, col nome
  dell'opzione che la accende.
- `base.txt` — il commit da cui la copia è presa.
- `ricostruisci.sh` — rifà la copia da quel commit applicando la differenza, e la compila.
- `varianti.txt` — le varianti misurate: il nome della cartella dei dati in `../misure/` e le opzioni che la producono.

## Senza opzioni è il principale

Con le opzioni tutte spente la copia gioca come il principale: le righe dei dati grezzi delle quattro condotte
del principale sono identiche campo per campo (`../misure/uguaglianza.txt`, prodotto da `../misure/uguaglianza.py`).
Tutte le varianti consegnate sono prodotte dallo stesso binario, quello di questa differenza (`../misure/lotto.sh`).
In più la copia ha una quinta condotta del giocatore, `in_attesa`, che è l'ingenua che non entra nel quartier
generale avversario quando lo vede difeso: è la partita dei due anni del tester dell'incarico 34.

## Le opzioni (`StrumentoVerifica … --lab chiave=valore,chiave=valore`)

La campagna, cioè `CondottaAvversaria`:

| opzione | che cosa accende |
|---|---|
| `sortita=R` | un gruppo armato avversario esce contro la formazione armata nota più vicina al proprio quartier generale, se quella è entro R caselle dal quartier generale; marcia per la via più breve in giornate ed entra nella sua casella |
| `guardia=1` | con la sortita: chi sta sul proprio quartier generale non esce se nessun altro suo gruppo armato gli sta accanto |
| `sortita_conta=1` | con la sortita: esce soltanto se i propri gruppi armati sul fronte sono almeno quante le formazioni armate del giocatore che osserva. Usa soltanto ciò che l'avversario sa già oggi |
| `sortita_forza=P` | con la sortita: esce soltanto contro una formazione di cui conosce la consistenza e che non lo supera: i propri atomi sono almeno P centesimi dei suoi. Dà all'avversario una conoscenza che oggi non ha, gli atomi delle formazioni armate che osserva |
| `qg=1` | all'apertura della campagna la formazione armata avversaria con più atomi comincia sul proprio quartier generale; nel principale le formazioni entrano nelle caselle dello scenario nell'ordine in cui il regno le conserva |
| `senza_taglio=1` | i gruppi del giocatore non patiscono mai il taglio del rifornimento. Non è una regola proposta: è il limite superiore di ciò che un aiuto al rifornimento potrebbe dare (la stima delle scorte della tappa 4) |

Il regno, cioè `MotoreRegno.assegnaAiFronti` e ciò che gli sta attorno:

| opzione | che cosa accende |
|---|---|
| `distribuzione=minaccia` | ciò che il regno avversario recluta va al fronte su cui il giocatore ha condotto l'ultima campagna |
| `sposta=1` | con «minaccia»: in primavera le formazioni armate che gli altri fronti hanno oltre la prima passano al fronte attaccato per ultimo |
| `distribuzione=riserva` | ogni fronte tiene la sua prima formazione armata; ogni altra formazione armata sta in riserva, e vi entra ciò che si recluta. Quando il giocatore apre la campagna la riserva va su quel fronte; a campagna conclusa ciò che rientra oltre il presidio torna in riserva |
| `riserva_meta=1` | con «riserva»: i presidi restano quelli che sono e ciò che si recluta va metà in riserva e metà al fronte più debole |
| `riserva_giorni=D` | con «riserva»: la riserva entra dal quartier generale avversario all'apertura della giornata D+1 (0: è già sul fronte dalla prima giornata) |
| `accorre=D` | quando il giocatore apre la campagna su un fronte, le formazioni armate degli altri fronti lo raggiungono, entrando dal quartier generale avversario all'apertura della giornata D+1; a campagna conclusa chi è accorso torna dove il regno è più debole |
| `leve_tardive=1` | le reclute avversarie pronte in estate e in autunno raggiungono il fronte aperto alla prima giornata di quella stagione, come quelle del giocatore (S31m) |

Il banco, cioè come gioca il giocatore:

| opzione | che cosa accende |
|---|---|
| `fronte=stesso` | il giocatore apre la campagna ogni anno sullo stesso fronte, quello del seme; senza opzione ruota i fronti (S31r) |
| `fronte=debole` | il giocatore apre la campagna sul fronte dove le ultime notizie danno l'avversario più debole |

## Ciò che la copia non fa

Non ha testi, annunci, giornali né schermate per le cose nuove: gli arrivi avversari non si annunciano, la
riserva non compare nelle notizie, gli ufficiali non esistono. Le prove del pacchetto non sono state eseguite
sulla copia. Le sonde del banco del regno sono adattate dove la regola cambia (`controllaIlRitornoAvversario`,
`controllaGliUominiRientrati`), e con una distribuzione di laboratorio la sonda delle notizie non si interroga,
perché riconta con la regola del principale.
