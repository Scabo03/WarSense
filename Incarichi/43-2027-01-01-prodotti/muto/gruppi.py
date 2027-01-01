#!/usr/bin/env python3
"""LA STESSA PARTITA A VOLUMI DIVERSI (richiesta del titolare del 2027-01-01): per ogni riga che non è uguale in tutti i diari, quali
partite vanno insieme. Una riga in cui le mute stanno tutte da una parte e quelle che suonano tutte dall'altra dipende dal volume;
una in cui si mescolano cambia da sé. E dei registri grezzi del pilota, se ci sono, i comandi e l'insieme delle pronunce.
Uso: gruppi.py nome=diario.jsonl[,esiti.jsonl] …   (la prima è il riferimento)"""
import json, sys
SENZA = {"ora", "secondi", "comando", "schermata"}
voci = [a.split("=", 1) for a in sys.argv[1:]]
R, E = {}, {}
for nome, f in voci:
    d, _, e = f.partition(",")
    R[nome] = [{a: b for a, b in r.items() if a not in SENZA} for r in map(json.loads, open(d, encoding="utf-8")) if r["tipo"] not in ("conti", "conti_finali", "fine")]
    if e: E[nome] = [json.loads(l) for l in open(e, encoding="utf-8")]
n = min(map(len, R.values())); print("righe:", {k: len(v) for k, v in R.items()}, "| confrontate", n)
diverse = 0
for i in range(n):
    gruppi = []
    for k in R:
        for g in gruppi:
            if R[g[0]][i] == R[k][i]: g.append(k); break
        else: gruppi.append([k])
    if len(gruppi) > 1:
        diverse += 1; print(f"  riga {i + 1}, {R[voci[0][0]][i]['tipo']}: " + "  |  ".join(" = ".join(g) for g in gruppi))
print(f"righe uguali in tutte: {n - diverse} su {n}")
if E:
    primo = voci[0][0]; az = lambda k: [(e["azione"], e.get("elemento")) for e in E[k]]; pr = lambda k: {u for e in E[k] for u in e.get("ascoltate", [])}
    for k in E:
        if k != primo: print(f"  {k} contro {primo}: comandi {len(E[k])} e {len(E[primo])}, stesso ordine {az(k) == az(primo)}; pronunce raccolte solo da una delle due: {sorted(pr(k) ^ pr(primo))}")
