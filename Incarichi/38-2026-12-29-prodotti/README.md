# Incarico 38 — i prodotti delle prove

Tutto in testo, salvo le schermate PNG del tester. Il resoconto è `../38-2026-12-29-cantiere-2-il-mondo-prima-parte-resoconto.md`.

- `s35j/` — l'accertamento delle battaglie del tester che si fermavano: era il tester (`NOTA.md`, le corse, la correzione).
- `bilanciamento/` — il confronto fra la linea di base della build 37 e quella nuova (`confronto-con-la-linea-di-base-della-build-37.md`, dalla funzione `confronto` di `scripts/bilanciamento.py` sulle due `metriche.json`); i traguardi letti sulla linea di base nuova; i difetti noti ritrovati; lo strumento delle varianti di valori (`prova-di-una-variante.py`).
- `cancelli-visti-fallire/` — ogni cancello e ogni prova nuova visti rifiutare lo stato sbagliato, con l'uscita: il contrattacco senza guardia sul codice di prima; i traguardi con le dichiarazioni dell'incarico 37 e tre traguardi nuovi guastati di proposito; l'avviso e il blocco con la giornata chiusa dall'ordine; la patria con la riga di chi è caduto.
- `collaudo/` — le due corse del pacchetto della prima parte della sessione (i fallimenti e la corsa verde), il collaudo completo finale, la corsa delle sessioni complete, il caricamento della build 38 e la verifica su App Store Connect.
- `tester/` — le partite con VoiceOver: per ciascuna `diario.jsonl`, `sintesi.txt`, `tempi.txt`, `tester.log`, `pilota.txt`, `compilazione.txt` (il commit su cui è stata compilata), le schermate; chi ha una `NOTA.txt` è stata interrotta, o è una partita breve di conferma, e la nota dice perché. `riepilogo.txt` le mette in fila; `sintesi.py` rifà sintesi e riepilogo dai diari; `ferma-tester.py` ferma il solo tester di una partita lanciata con `scripts/corse.py`.
