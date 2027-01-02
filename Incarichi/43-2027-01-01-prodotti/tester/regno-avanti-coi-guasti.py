#!/usr/bin/env python3
"""LA PARTITA GIÀ AVANTI, CON GUASTI FREQUENTI (incarico 43; RDA-266): come `regno-avanti.py`, e in più alza la probabilità di guasto
nei valori di QUESTA partita, perché in un anno solo se ne senta qualcuno. Coi valori del gioco sono dieci ogni cento campagne."""
import json, pathlib, runpy, sys
runpy.run_path(str(pathlib.Path(__file__).with_name("regno-avanti.py")), run_name="__main__")
f = pathlib.Path(sys.argv[1]) / "macchine-campagna.json"; v = json.loads(f.read_text())
v["guasto_da_efficiente"], v["guasto_da_logora"] = 0.25, 0.5
f.write_text(json.dumps(v)); print("probabilità di guasto di questa partita:", v["guasto_da_efficiente"], v["guasto_da_logora"])
