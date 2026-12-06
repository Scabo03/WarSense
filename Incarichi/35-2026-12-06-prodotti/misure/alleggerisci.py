#!/usr/bin/env python3
"""Toglie dai prodotti i dati grezzi DUPLICATI (incarico 35), lasciando al loro posto un rimando.

Molte varianti non possono cambiare una delle quattro corse: le opzioni del regno non toccano la misura della
frequenza, che gioca campagne senza regno, e alcune opzioni non hanno effetto con la scelta del fronte con cui
sono provate. Quei file sono byte per byte uguali a quelli di un'altra variante. Questo script, per ogni file
`.jsonl.gz` la cui impronta SHA-256 è già comparsa in una variante precedente (in ordine di nome), lo sostituisce
con un file di testo `<nome>.uguale-a` che contiene il percorso, relativo a questa cartella, del file identico.
`tabelle.py` e `uguaglianza.py` seguono il rimando. Nessun dato si perde: le tabelle prodotte prima e dopo
sono identiche (lo si verifica con `cmp`).

Uso: alleggerisci.py        dopo aver prodotto tutte le varianti con lotto.sh
"""
import hashlib, pathlib

QUI = pathlib.Path(__file__).resolve().parent
viste, tolti, risparmio = {}, 0, 0
for percorso in sorted(QUI.glob("*/*/*.jsonl.gz")):
    impronta = hashlib.sha256(percorso.read_bytes()).hexdigest()
    relativo = percorso.relative_to(QUI).as_posix()
    if impronta in viste:
        risparmio += percorso.stat().st_size
        percorso.with_name(percorso.name + ".uguale-a").write_text(viste[impronta] + "\n", encoding="utf-8")
        percorso.unlink()
        tolti += 1
    else:
        viste[impronta] = relativo
print(f"file distinti {len(viste)}, duplicati sostituiti da un rimando {tolti}, byte risparmiati {risparmio}")
