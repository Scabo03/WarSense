"""Stagioni di quattro giornate e un tempo che cambia quasi ogni giorno: per sentire in pochi minuti molte chiusure con
un cambio di stagione o di tempo in coda. Riceve la cartella dei valori installati nell'app (TESTER_PREPARA)."""
import json, sys, pathlib
c = pathlib.Path(sys.argv[1])
p = c / "regno.json"; d = json.loads(p.read_text()); prima = d["giornate_per_stagione"]; d["giornate_per_stagione"] = 4
p.write_text(json.dumps(d, ensure_ascii=False, indent=1))
p = c / "meteo-campagna.json"; m = json.loads(p.read_text())
for s in m["previsioni"].values(): s["possibilita_bassa"], s["possibilita_alta"] = 0.2, 0.7
p.write_text(json.dumps(m, ensure_ascii=False, indent=1))
print(f"giornate_per_stagione da {prima} a 4; previsioni: possibilità bassa 0,2 e alta 0,7 in ogni stagione")
