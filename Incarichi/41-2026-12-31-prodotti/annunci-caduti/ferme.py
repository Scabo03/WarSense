#!/usr/bin/env python3
"""LA CODA FERMA (incarico 41; RDA-247). Dal registro della copia strumentata: per ogni annuncio, quanto passa fra la
pubblicazione e la conclusione notificata, contro quanto dura a dirlo (0,075 secondi a carattere più uno, misurati sugli
annunci riusciti). Elenca le attese più lunghe del doppio, e dice di ogni «Giornata conclusa» se è stata detta intera.

Uso: ferme.py <lab.log> [altri…]"""
import re, sys
for f in sys.argv[1:]:
    pub, ferme, chiusure = [], [], []
    for riga in open(f, encoding="utf-8"):
        m = re.match(r"([\d.]+) PUBBLICA (\w+) \((\d+)\) «(.*)»", riga)
        if m:
            pub.append([float(m.group(1)), m.group(4), None, None]); continue
        m = re.match(r"([\d.]+) CONCLUSO riuscito=(\w+) «(.*)»", riga)
        if m:
            for p in pub:
                if p[1] == m.group(3) and p[2] is None:
                    p[2], p[3] = float(m.group(1)) - p[0], m.group(2) == "true"; break
    for t, testo, durata, riuscito in pub:
        atteso = 1 + 0.075 * len(testo)
        if durata is None or durata > 2 * atteso + 2: ferme.append((durata, atteso, testo))
        if testo.startswith("Giornata conclusa"): chiusure.append((durata, riuscito, testo))
    print(f"{f.split('/')[-1]}: annunci {len(pub)}, conclusioni in ritardo o mai arrivate {len(ferme)}; chiusure di giornata {len(chiusure)}, "
          f"dette per intero {sum(bool(r) for _, r, _ in chiusure)}")
    for durata, atteso, testo in ferme:
        print(f"   {'mai' if durata is None else '%.1f s' % durata} invece di {atteso:.1f} s  {testo[:90]}")
