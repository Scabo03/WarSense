#!/usr/bin/env python3
"""Un regno che comincia con un solo gruppo armato e senza altre formazioni (incarico 43): ogni ordine chiude la giornata. Serve ad
ascoltare decine di chiusure in pochi minuti. Riceve la cartella dei valori dell'app, come ogni `TESTER_PREPARA`."""
import json, pathlib, sys
f = pathlib.Path(sys.argv[1]) / "regno.json"; r = json.loads(f.read_text())
r["forze_iniziali"] = [x for x in r["forze_iniziali"] if x["categoria"] == "armato"][1:2]
f.write_text(json.dumps(r)); print("forze iniziali:", r["forze_iniziali"])
