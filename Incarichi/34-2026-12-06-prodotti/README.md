# Prodotti delle prove dell'incarico 34

Testo, JSON, script e una selezione di schermate; nessun fascicolo grezzo di risultati.

| cartella | che cosa contiene |
|---|---|
| `cancelli-visti-fallire/` | le prove viste fallire: la regola dei superstiti che tornano in patria prima della regola (`superstiti-in-patria-prima-della-regola.txt`); le due correzioni che la misura ha chiesto, prima della correzione (`battaglie-senza-un-colpo-prima-della-correzione.txt`, `formazione-avversaria-in-patria-prima-della-correzione.txt`) |
| `misure/` | banco del regno (`--regno 200 --anni 5`) e misura della frequenza (`--frequenza-battaglie 200 --giornate-massime 730`) di `StrumentoVerifica`, col tattico di serie e con `--tattico-pari`, in tre stadi: `1-prima-stesura-della-regola` (commit `6c69b1c`), `2-seconda-stesura` (le prime due correzioni, col segno «in patria» ancora perso dal regno avversario), `3-regola-definitiva` (il codice della build). `confronta.py` produce `confronto.txt` dai dati grezzi; `laboratorio.txt` riporta le copie di laboratorio che hanno separato le cause dell'aumento delle battaglie senza un colpo |
| `tester/` | il lanciatore (`corri.sh`) e, per apparecchio (`iphone/due-anni/`, `ipad/due-anni/`), il diario del tester (`diario-piccola.jsonl`: ogni comando, ciò che VoiceOver ha pronunciato, le notizie a ogni schermata, il riordino, il passo che spende il turno, i ritorni in patria, i conti finali), l'uscita del tester, i tempi, i comandi e gli esiti della sessione del pilota |
| `annunci/` | la misura degli annunci delle notizie: lo strumento dell'incarico 32 con due blocchi nuovi (`misura-annunci.py`), la copia strumentata (`strumenta.sh`, `Registro.swift`), il lettore dei tratti di voce (`voce.py`), il lanciatore (`corri.sh`), i dati grezzi in `misure-grezze/` |
| `salvataggi-build-34/` | la prova dal vivo dei salvataggi: l'app della build 34 compilata da `08125a2`, un regno, una campagna e uno scontro scritti con quella, poi l'app nuova installata sopra (`salvataggi-build-34.py`, `corri.sh`, il diario e lo stato scritto) |
| `collaudo/`, `build-35/` | gli esiti del collaudo completo e della corsa delle sessioni sul codice della build, il registro del caricamento della build 35 e la sua verifica su App Store Connect |

## I dati grezzi tolti

Delle misure restano i dati grezzi del banco del regno della regola definitiva (`misure/3-regola-definitiva/regno*/banco-del-regno.jsonl`). Quelli della misura della frequenza sono identici byte per byte a quelli della build 34, che sono già consegnati con l'incarico 33 (`Incarichi/33-2026-12-04-prodotti/misure/4-con-il-regno-avversario/frequenza*/`), e non si ripetono. Quelli degli stadi `1-prima-stesura-della-regola` e `2-seconda-stesura`, e i campioni delle notizie, sono stati tolti per stare nei venti megabyte: di quegli stadi restano i rapporti in testo dello strumento e le righe di `confronto.txt`, prodotte quando i dati c'erano. Le copie di laboratorio stanno fuori dal repo (`Applicazione/build-interattivo/lab34/`, ignorata da git) e non si consegnano: `laboratorio.txt` dice quale modifica porta ciascuna.
