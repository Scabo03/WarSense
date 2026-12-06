#!/usr/bin/env python3
"""Il confronto delle misure dell'incarico 34 (i superstiti che tornano in patria), dai dati grezzi di StrumentoVerifica.

Uso: python3 confronta.py <cartella della build 34> <cartella dopo> [<altra cartella dopo> …]
Ogni cartella ha le sottocartelle regno, regno-tattico-pari (banco-del-regno.jsonl) e frequenza, frequenza-tattico-pari
(frequenza-battaglie.jsonl), come le scrive `StrumentoVerifica --regno 200 --anni 5 [--tattico-pari] --uscita …` e
`--frequenza-battaglie 200 --giornate-massime 730 [--tattico-pari] --uscita …`. La cartella della build 34 non si consegna:
i suoi dati grezzi sono identici byte per byte a quelli dello stadio 4 dell'incarico 33
(`Incarichi/33-2026-12-04-prodotti/misure/4-con-il-regno-avversario/`, verificato con `cmp`), e si usa quella.
"""
import filecmp, json, pathlib, sys

def anni(f):
    return [json.loads(r) for r in open(f, encoding="utf-8")]

cartelle = [pathlib.Path(c) for c in sys.argv[1:]]
for t in ["frequenza", "frequenza-tattico-pari"]:
    base = cartelle[0] / t / "frequenza-battaglie.jsonl"
    for c in cartelle[1:]:
        f = c / t / "frequenza-battaglie.jsonl"
        uguale = filecmp.cmp(base, f, shallow=False)
        partite = anni(f)
        senza = {}
        for p in partite:
            senza[(p["formato"], p["condotta"])] = senza.get((p["formato"], p["condotta"]), 0) + p.get("senza_colpi", 0)
        print(f"{t} | {c.name}: dati grezzi {'identici' if uguale else 'DIVERSI'} da quelli della build 34; "
              f"battaglie senza un colpo per cella: " + ", ".join(f"{k[0]}/{k[1]} {v}" for k, v in sorted(senza.items()) if v))
print()
print("banco | cartella | condotta | anni | vinte | perse | battaglie | senza un colpo | uscite per stallo | ferme | anni con violazioni | "
      "anni con rientri | gruppi rientrati | atomi rientrati | atomi nella primavera seguente | gruppi avversari | atomi avversari")
for t in ["regno", "regno-tattico-pari"]:
    for c in cartelle:
        dati = anni(c / t / "banco-del-regno.jsonl")
        for condotta in ["competente", "prudente", "mirata"]:
            g = [a for a in dati if a["condotta"] == condotta]
            r = [a["rientrati_in_patria"] for a in g if a.get("rientrati_in_patria")]
            print(" | ".join(str(x) for x in [
                t, c.name, condotta, len(g),
                sum(1 for a in g if a.get("vincitore") == "giocatore"), sum(1 for a in g if a.get("vincitore") == "avversario"),
                sum(a.get("battaglie", 0) for a in g), sum(a.get("senza_colpi", 0) for a in g),
                sum(a.get("uscite_per_stallo", 0) for a in g), sum(1 for a in g if a.get("conclusione") == "ferma"),
                sum(1 for a in g if a.get("violazioni")), len(r),
                sum(x["gruppi"] for x in r), sum(x["atomi"] for x in r), sum(x["atomi_in_primavera"] for x in r),
                sum(x["gruppi_avversari"] for x in r), sum(x["atomi_avversari"] for x in r)]))
