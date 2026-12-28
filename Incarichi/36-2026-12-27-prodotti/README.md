# Prodotti dell'incarico 36

Il resoconto è `../36-2026-12-27-prove-e-scenari-base-del-bilanciamento-resoconto.md`. Il sistema del bilanciamento, la linea di base e il primo rapporto non stanno qui ma in `Bilanciamento/` (vedi `Bilanciamento/LEGGIMI.md`), perché ogni incarico successivo li usa.

## `cancelli-visti-fallire/`

Ogni cancello nuovo visto rifiutare una volta di proposito, con l'uscita.

- `apertura-senza-la-formazione-piu-numerosa.txt` — la mutazione che rimette l'apertura nell'ordine dell'elenco (S32a): le prove che falliscono, riga per riga.
- `apertura-oltre-la-propria-meta.txt` — la mutazione che toglie la regola della propria metà. Dice anche che alla prima corsa la prova dedicata non la uccideva, e che è stata rifatta.
- `caricatore-senza-la-mappa-unica-per-fronte.txt` — la mutazione del caricatore.
- `dopo-le-mutazioni.txt` — le stesse prove, verdi, a mutazioni tolte.
- `deleghe-prima-della-chiusura.txt` — `scripts/controlla-deleghe.py` sui documenti com'erano prima delle chiusure: cinque righe rifiutate.
- `ritrova-prima-grandezza.txt` — la prova dei difetti noti con la prima grandezza scelta per l'attesa, che non ritrovava il difetto, e la correzione.

Il cancello dello specchio ha la sua prova permanente che lo vede rifiutare (`BilanciamentoTest.test_la_mappa_di_prova_quattro_per_quattro_non_passa_il_cancello`), e così la sonda dell'apertura (il mutante in `BancoRegnoTest` e in `BilanciamentoTest`).

## `bilanciamento/`

Le uscite dei comandi sul commit della consegna: `base.txt` (la linea di base), `ritrova.txt` e `difetti-noti.md` (i difetti noti ritrovati), `confronta.txt` e `confronto.md` (il confronto di una corsa con la linea di base: nessuna differenza, com'è atteso sullo stesso codice), `traccia-metodico.txt` (una corsa raccontata giornata per giornata).

## `tester/`

Le partite del tester con VoiceOver, giocate attraverso l'interfaccia (`scripts/tester.py`, lanciato da `scripts/sessione-da-tester.sh`).

- `iphone/partita-di-due-anni/`, `ipad/partita-di-due-anni/` — le prime due partite. `diario.jsonl` è ciò che il tester ha fatto e sentito, riga per riga; `sintesi.txt` lo riassume; `tempi.txt` i tempi del lanciatore; `compilazione.txt` da che codice sono compilati app e pilota; `schermate/` le schermate prese all'apertura e alla conclusione di ogni campagna, a ogni resoconto di battaglia e a ogni primavera.
- `iphone/seconda-partita/`, `ipad/seconda-partita/` — le seconde due, giocate col tester corretto dopo ciò che le prime hanno mostrato dei suoi ascolti.
- `iphone/partita-guastata-dal-tocco-del-tester/`, `…-2/`, `…-3/`, `…-4/` e `…-5/` — la seconda partita dell'iPhone alle prime cinque corse. Nelle prime quattro, sul dieci per dieci, alcuni doppi tocchi del pilota sono caduti su «Chiudi la giornata» — cinque, due, uno e due —, ogni volta dopo una correzione che non bastava; nella quinta il primo anno è buono e la battaglia del secondo è ferma, perché la regola nuova dichiarava coperti i comandi della battaglia. In ciascuna `LEGGIMI.txt` dice che cosa è successo e che cosa è stato corretto. Fermate tutte e cinque; la partita valida è `iphone/seconda-partita/`, la sesta corsa.
- `sintesi.py` — lo strumento che dal diario ricava la sintesi.
- `misura-del-tocco.txt` — quanto dura un'attivazione con VoiceOver acceso, per le tre vie, e come si è trovata la terza.
- `prova-delle-notizie-di-primavera/esito.txt` — il passaggio dall'inverno alla primavera rifatto con l'attivazione ordinaria, per distinguere un limite d'ascolto del tester da un difetto del gioco.

I comandi e gli esiti grezzi del pilota (alcuni megabyte per partita) non sono consegnati: restano in `Applicazione/build-interattivo/pilota/corse/`, che git ignora; `pilota.txt` in ogni cartella ne dice la misura.

## `collaudo/`

`collaudo-completo.txt` — l'uscita di `./scripts/collaudo-completo.sh` sul ramo prima della fusione; `sessioni-complete.txt` e `esito-sessioni-complete.json` — la corsa di `scripts/esegui-sessioni-complete.sh`; `caricamento.txt` — l'uscita di `./scripts/carica-testflight.sh`; `app-store-connect.txt` — la verifica dopo il caricamento.
