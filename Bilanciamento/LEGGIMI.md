# Il bilanciamento

Qui sta la base del bilanciamento del gioco (incarico 36): i giocatori simulati, il piano delle corse, i difetti che il sistema deve ritrovare da solo, la linea di base e i rapporti. Il motore che gioca sta nel pacchetto (`Codice/Sources/Verifica/Bilanciamento/`), lo strumento che misura è `scripts/bilanciamento.py`. La decisione e i suoi motivi sono in RDA-204; l'architettura in 05 §12.13.

## Il comando di ogni incarico

```
python3 scripts/bilanciamento.py confronta
```

Compila lo strumento, fa correre il piano sul codice com'è adesso, e scrive che cosa è cambiato rispetto alla linea di base: `Bilanciamento/ultima-corsa/confronto.md` (e `confronto.json`), accanto alle metriche e al rapporto della corsa. Dura circa tre minuti su quindici processori (9 900 corse, 99 000 anni di gioco). Un incarico che tocca regole o valori riporta nel resoconto quel confronto; se il cambiamento è voluto, fa della corsa la linea di base nuova con `base` e lo dichiara.

## Gli altri comandi

| comando | che cosa fa |
|---|---|
| `scripts/bilanciamento.py corri` | corre il piano e scrive dati grezzi, metriche e rapporto in `Bilanciamento/ultima-corsa/` |
| `scripts/bilanciamento.py rapporto <cartella>` | rifà metriche e rapporto dai dati grezzi di una cartella |
| `scripts/bilanciamento.py base` | corre il piano e ne fa la linea di base nuova (`Bilanciamento/linea-di-base/`) |
| `scripts/bilanciamento.py ritrova` | la prova che il sistema ritrova da solo i difetti noti (`difetti-noti.json`) |
| `scripts/bilanciamento.py specchio [campagne]` | lo specchio: ogni fronte a forze pari e a condotta pari |

Opzioni: `--piano <file>`, `--profili <file>`, `--uscita <cartella>`, `--senza-compilare`. Una corsa singola raccontata giornata per giornata: `Codice/.build/bilanciamento/release/StrumentoVerifica --traccia <profilo> --profili Bilanciamento/profili.json [--seme n] [--anni n]` (un esempio è `Incarichi/36-2026-12-27-prodotti/bilanciamento/traccia-metodico.txt`: l'apertura con le caselle e gli atomi di ogni gruppo, poi un ordine per riga, delle due parti).

## I file

- `profili.json` — i giocatori simulati. Un profilo è un insieme di scelte, dal regno alla battaglia: quale fronte apre (il più debole per le notizie, il più forte, a rotazione, sempre lo stesso, a caso), chi tiene in patria, che cosa recluta e quando spende, se addestra e mantiene; come muove (dritto, aggirando, difendendo, come l'avversario), se entra nel quartier generale avversario o aspetta accanto, se evita le formazioni armate, quante guardie lascia, in quanti gruppi riunisce l'esercito, se torna a riprendere il proprio quartier generale, quando si ritira, se riordina, esplora, tende agguati; come combatte e a quante perdite si arrende; e gli ERRORI di chi gioca ascoltando, in millesimi: il gruppo dimenticato, la casella sbagliata, l'avversario non visto, l'occupazione non sentita, le notizie non ascoltate, l'inverno interrotto a metà. Undici profili: `metodico`, `diretto`, `attendista`, `difensore`, `aggiratore`, `prudente`, `manovriero`, `principiante`, `distratto`, `ordini_per_dodici_giornate` (il tester della build 35), `specchio` (la condotta dell'avversario, giocata dalla parte del giocatore).
- `piano.json` — quali profili, quanti semi, quanti anni, quali BIVI. Un bivio prende un profilo e una scelta, e rigioca la stessa corsa con lo stesso seme una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta. Quindici bivi: il fronte del terzo anno, le notizie, chi resta in patria, che cosa reclutare, quando spendere, addestrare, come muoversi, entrare o attendere, la guardia al quartier generale, riprendere il quartier generale, in quanti gruppi, ritirarsi, riordinare, la resa in battaglia, come combattere.
- `difetti-noti.json` — i difetti che il sistema deve ritrovare da solo. Un difetto ancora presente dev'essere ritrovato sul gioco com'è; un difetto corretto dev'essere ritrovato sulla variante di laboratorio che lo rimette, e non sul gioco: così la correzione resta sorvegliata.
- `linea-di-base/` — `metriche.json` e `rapporto.md` della corsa con cui ogni corsa successiva si confronta. I dati grezzi (`linea-di-base/corsa/`) non sono versionati: si rifanno col comando, e sono gli stessi byte per byte.
- `primo-rapporto.md` — il primo rapporto di bilanciamento: che cosa mostrano i numeri della linea di base, e l'ordine di lavoro che se ne ricava.
- `ultima-corsa/` — l'uscita predefinita dei comandi; git la ignora.

## Come è fatto

- **Gioca col gioco vero.** Il motore delle corse usa `MotoreRegno`, `MotoreCampagna` e `MotoreBattaglia` per i soli comandi che il gioco dà a chi gioca, e l'avversario è la `CondottaAvversaria` del gioco. A ogni anno controlla gli invarianti del regno e dell'apertura (`SondaInvariantiRegno`): un anno con una violazione è contato a parte, e la linea di base ne ha zero.
- **Riproducibile.** Il caso di un profilo non ha stato: ogni estrazione è una funzione del seme e del punto in cui la si chiede (`Sorte`). Stesso codice, stessi profili, stesso piano: stesse righe, in qualunque ordine e su quanti processori si vuole.
- **Un formato solo.** Una riga JSON per anno di ogni corsa (`DatiGrezzi.swift`, formato 1): il regno prima e dopo, le notizie, la campagna con le sue battaglie, e una mappa aperta di misure. Tutte le grandezze del rapporto si ricavano da quelle righe, in Python.
- **Pronto per i campioni.** Il motore conosce la modalità di battaglia soltanto attraverso `ModalitaDelleCorse` (`MotoreDelleCorse.swift`): la modalità a sciami è una sua realizzazione, e quella a campioni vi entrerà come un'altra, con le proprie misure nella stessa mappa aperta e lo stesso strumento.
- **Lo specchio.** Che una mappa sia equilibrata — né vinta né persa in partenza — lo dice una misura: campagne a forze pari, con la condotta dell'avversario dalle due parti. È un cancello del collaudo (`BilanciamentoTest.test_nessun_fronte_e_vinto_o_perso_in_partenza`): nessuna parte oltre due campagne su tre, almeno una su cinque decisa.

## Che cosa il sistema non fa

- Non misura l'interfaccia: lo fa il tester con VoiceOver (`scripts/tester.py`, `scripts/sessione-da-tester.sh`), che gioca partite intere attraverso lo schermo e riporta ciò che si sente.
- I profili sono regole scritte a mano, non giocatori che imparano: dicono che cosa accade a chi gioca in un certo modo, non qual è il modo migliore di giocare. Un profilo nuovo si aggiunge in `profili.json`; una scelta nuova è un campo di `Profilo.swift` e un punto di `Forzatura`.
