#!/usr/bin/env python3
"""LA PARTITA GIÀ AVANTI per il tester (incarico 42). `TESTER_PREPARA=<questo file>` e `REGNO_AVANTI=<cartella dello slot>`:
mette nel simulatore lo slot di regno che `StrumentoVerifica --partita-avanti` ha scritto, al posto di quello che c'è. Lo slot è
un giornale del regno come gli altri: il gioco lo riprende da «Riprendi il regno», e non sa che non l'ha scritto lui."""
import os, pathlib, shutil, sys
valori = pathlib.Path(sys.argv[1])
slot = pathlib.Path(os.environ["REGNO_AVANTI"])
regno = valori.parents[1] / "Library/Application Support/regno"
trovate = [p.parent for p in (valori.parents[1] / "Library").rglob("giornale.jsonl")]
destinazione = pathlib.Path(os.environ.get("REGNO_CARTELLA", regno))
shutil.rmtree(destinazione, ignore_errors=True)
destinazione.mkdir(parents=True)
shutil.copy(slot / "giornale.jsonl", destinazione / "giornale.jsonl")
print(f"regno già avanti da {slot.name} in {destinazione.relative_to(valori.parents[1])}; prima c'erano {len(trovate)} giornali")
