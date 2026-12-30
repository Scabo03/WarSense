#!/usr/bin/env python3
"""LA PREPARAZIONE DELLA PARTITA DEL CONTRATTACCO (incarico 39). Riceve la cartella dei valori dell'app
(Documenti/Valori) e cambia `regno.json` come fa la prova ospitata `MondoNellInterfacciaTest`: il territorio del
guado non ha nulla in armi a difenderlo — chi vi apre il fronte lo prende senza campagna —, e il governo avversario
contrattacca anche con una riserva piccola (soglia 0,1 invece di 0,25). Così al secondo anno il contrattacco c'è, e
la riserva che lo conduce è intatta: nelle partite non preparate dell'incarico 38 non se n'era incontrato nessuno.
Tutto il resto — la mappa, la riserva, l'ufficiale, le regole della difesa, i viveri — è quello del gioco."""
import json, pathlib, sys

cartella = pathlib.Path(sys.argv[1])
file = cartella / "regno.json"
valori = json.loads(file.read_text(encoding="utf-8"))
avversari = valori["avversari"]
prima = len(avversari["forze_iniziali"])
avversari["forze_iniziali"] = [f for f in avversari["forze_iniziali"]
                               if not (f.get("fronte") == "guado" and f.get("categoria") == "armato")]
avversari["soglia_del_contrattacco"] = 0.1
file.write_text(json.dumps(valori, ensure_ascii=False), encoding="utf-8")
print(f"regno.json: tolte {prima - len(avversari['forze_iniziali'])} formazioni armate dal guado, soglia del contrattacco a 0,1")
