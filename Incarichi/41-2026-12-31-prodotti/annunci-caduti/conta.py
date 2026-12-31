#!/usr/bin/env python3
"""GLI ANNUNCI CHE NON SI SONO SENTITI (incarico 41). Legge il registro della copia strumentata dell'app (`lab.log`, lo
strumento dell'incarico 34: Incarichi/34-2026-12-06-prodotti/annunci/strumenta.sh) e per ogni annuncio pubblicato
misura quanto passa fra la pubblicazione e la conclusione che VoiceOver notifica. CADUTO: concluso entro mezzo secondo
senza riuscire, o entro due decimi comunque. Una frase caduta e pubblicata di nuovo dal gioco non conta, se poi si dice.

Uso: conta.py <lab.log> [altri…]"""
import re, sys
for f in sys.argv[1:]:
    aperti, detti, caduti, lunghi = {}, 0, [], 0
    for riga in open(f, encoding="utf-8"):
        m = re.match(r"([\d.]+) PUBBLICA (\w+) \(\d+\) «(.*)»", riga)
        if m:
            aperti[m.group(3)] = float(m.group(1)); continue
        m = re.match(r"([\d.]+) CONCLUSO riuscito=(\w+) «(.*)»", riga)
        if not m or m.group(3) not in aperti:
            continue
        durata, riuscito, testo = float(m.group(1)) - aperti.pop(m.group(3)), m.group(2) == "true", m.group(3)
        if durata < 0.2 or (not riuscito and durata < 0.5):
            caduti.append((testo, durata))
        else:
            caduti = [c for c in caduti if not (c[0] == testo and riuscito)]
            detti += riuscito; lunghi += not riuscito
    print(f"{f}: detti fino in fondo {detti}, interrotti dopo mezzo secondo o più {lunghi}, CADUTI {len(caduti)}")
    for testo, durata in caduti:
        print(f"   {durata:.2f} s  {testo[:110]}")
