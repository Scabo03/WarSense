#!/usr/bin/env python3
"""I ritorni sui propri passi dei gruppi armati avversari, dalle tracce di `StrumentoVerifica --traccia` (incarico 40):
quante volte una marcia riporta un gruppo nella casella che ha appena lasciato, e in quanti fronti accade almeno due volte
allo stesso gruppo in dodici giornate senza una battaglia in mezzo. Conta anche i ritorni che la regola lascia liberi
(chi torna al quartier generale, chi soccorre). Uso: ritorni-sui-propri-passi.py <cartella di tracce>"""
import collections, glob, sys

fronti = marce = ritorni = con_due = con_tre = 0
for nome in sorted(glob.glob(sys.argv[1] + '/*.txt')):
    ultima, giorni, massimo, aperto = {}, collections.defaultdict(list), 0, False
    for riga in list(open(nome)) + ['apertura|fine']:
        p = riga.strip().split('|')
        if p[0] == 'apertura' or (len(p) > 1 and p[1] == 'battaglia'):
            for g in giorni.values():
                massimo = max([massimo] + [sum(1 for y in g if x <= y <= x + 12) for x in g])
            ultima, giorni = {}, collections.defaultdict(list)
            if p[0] == 'apertura':
                if aperto:
                    fronti += 1; con_due += massimo >= 2; con_tre += massimo >= 3
                massimo, aperto = 0, True
            continue
        if len(p) < 2 or not p[1].startswith('marcia:a'):
            continue
        campi = p[1].split(':'); gruppo = campi[1].split('/'); da, a = gruppo[2], campi[2]
        marce += 1
        if ultima.get(gruppo[0]) == (a, da):
            ritorni += 1; giorni[gruppo[0]].append(int(p[0]))
        ultima[gruppo[0]] = (da, a)
print(sys.argv[1].rstrip('/').split('/')[-1], f"fronti {fronti}, marce {marce}, ritorni {ritorni} ({100*ritorni/max(marce,1):.1f}%); "
      f"fronti con almeno due ritorni dello stesso gruppo in dodici giornate {con_due} ({100*con_due/max(fronti,1):.1f}%), con almeno tre {con_tre} ({100*con_tre/max(fronti,1):.1f}%)")
