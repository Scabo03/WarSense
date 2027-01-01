#!/usr/bin/env python3
"""LE CHIUSURE, UNA DOPO L'ALTRA (incarico 43; RDA-260): un gruppo solo va avanti e indietro fra due caselle accanto al proprio
quartier generale, e ogni ordine chiude la giornata. Di ciascuna si scrive che cosa si è sentito e quando.
Uso: andirivieni.py <cartella del pilota> [giornate=40] [secondi di ascolto=14]   (usa le mani di `scripts/tester.py`)"""
import json, pathlib, re, sys, time
cartella, giornate, ascolto = pathlib.Path(sys.argv[1]), int((sys.argv[2:] or ["40"])[0]), float((sys.argv[3:] or ["14"])[0])
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[3] / "scripts"))
sys.argv = [sys.argv[0], str(cartella), "modo=difesa"]
import tester as T
T.CANALE = T.Canale(cartella)
e = T.attiva(etichetta="Nuovo regno", tipo="pulsante", ascolto=3.0)
T.attiva(prefisso="Difficoltà media:", tipo="pulsante", ascolto=4.0)
T.apri_le_campagne(1); T.attiva(etichetta=T.APRI_UN_FRONTE, tipo="pulsante", ascolto=2.5)
T.attiva(prefisso="Il territorio dell'istmo,", tipo="pulsante", ascolto=12.0)
sentite = 0
for g in range(giornate):
    mappa = T.caselle(); mia = next((c for c, v in mappa.items() if T.proprio_in(v)), None)
    if mia is None or T.conclusa(): print("fine: nessun gruppo sulla mappa", flush=True); break
    _, voci = T.apri_pannello(mia)
    if T.P_MARCIA not in voci: print("nessuna marcia:", voci[:6], flush=True); break
    T.attiva(etichetta=T.P_MARCIA, tipo="pulsante", ascolto=1.0)
    mete = {c: v for c, v in T.caselle().items() if "raggiungibile in 1 giorno" in v and c[0] >= 5 and "avversari" not in v}
    meta = sorted(mete, key=lambda c: (-c[0], c[1]))[g % min(2, len(mete))]
    e = T.attiva(contiene=f"riga {meta[0]}, casella {meta[1]},", ascolto=ascolto)
    v = list(zip(e.get("ascoltate_t", []), e.get("ascoltate", [])))
    detta = next((t for t, a in v if "comincia il giorno" in a), None); sentite += detta is not None
    print(json.dumps(dict(g=g + 1, comando=e.get("n"), conclusa_a=detta, sentito=[(t, a[:60]) for t, a in v]), ensure_ascii=False), flush=True)
print(f"chiusure sentite {sentite} su {g + 1}", flush=True)
