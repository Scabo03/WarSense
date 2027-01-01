#!/usr/bin/env python3
"""LA PARTITA GIÀ AVANTI per il tester (incarico 42). `TESTER_PREPARA=<questo file>` e `REGNO_AVANTI=<cartella dello slot>`:
mette nel simulatore lo slot di regno che `StrumentoVerifica --partita-avanti` ha scritto. Lo slot è un giornale del regno come
gli altri: il gioco lo riprende da «Riprendi il regno», e non sa che non l'ha scritto lui."""
import os, pathlib, shutil, sys
slot = pathlib.Path(os.environ["REGNO_AVANTI"])
regno = pathlib.Path(sys.argv[1]).parent / "Partite/regno"   # Ambiente.cartellaPartite, PartitaRegno.cartellaRegno
shutil.rmtree(regno, ignore_errors=True)
shutil.copytree(slot, regno)
print(f"regno già avanti da «{slot.name}»: {sorted(p.name for p in regno.iterdir())}")
