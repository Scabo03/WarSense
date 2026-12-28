#!/usr/bin/env python3
"""Il riepilogo delle partite del tester (incarico 36): una riga per anno di ogni partita, ricavata dai diari.
Uso: python3 riepilogo.py <cartella di una partita> [...]"""
import collections
import json
import pathlib
import re
import sys


def leggi(cartella):
    return [json.loads(r) for r in (cartella / "diario.jsonl").read_text(encoding="utf-8").splitlines() if r.strip()]


def riepilogo(cartella):
    righe = leggi(cartella)
    out = []
    finali = next((r for r in reversed(righe) if r["tipo"] == "conti_finali"), {})
    tempi = (cartella / "tempi.txt").read_text(encoding="utf-8") if (cartella / "tempi.txt").exists() else ""
    m = re.search(r"partita (\d+) s", tempi)
    out.append(f"{cartella}: dalle {righe[0]['ora']} alle {righe[-1]['ora']}; " + (f"{m.group(1)} s di gioco (tempi.txt); " if m else "")
               + f"attivazioni {finali.get('attivazioni', '?')}, di cui rapide {finali.get('attivazioni_rapide', '?')}; "
               + f"comandi al pilota {finali.get('comandi_al_pilota', '?')}; finita dal tester: {'sì' if any(r['tipo'] == 'fine' for r in righe) and finali.get('anni_finiti') else 'no'}")
    for anno in sorted({r["anno"] for r in righe if isinstance(r.get("anno"), int)}):
        a = [r for r in righe if r.get("anno") == anno]
        scelta = next((r for r in a if r["tipo"] == "scelta_del_fronte"), None)
        if not scelta:
            continue
        d = next((r for r in a if r["tipo"] == "dichiarazione_di_conclusione"), None)
        testo = " | ".join(d["pronunce"]) if d else ""
        esito = next((p for p in (d["pronunce"] if d else []) if p.startswith(("Vittoria", "Sconfitta", "L'inverno"))), "campagna non conclusa")
        durata = re.search(r"Durata: (\d+) giornate", testo)
        battaglie = re.search(r"Battaglie vinte: (\d+)\. Battaglie perse: (\d+)", testo)
        turni = [r["turni"] for r in a if r["tipo"] == "resoconto_della_battaglia"]
        chiuse = [r for r in a if r["tipo"] == "giornata_chiusa"]
        out.append(f"  anno {anno}, {scelta['fronte']}: {esito}; {durata.group(1) if durata else '?'} giornate; "
                   f"battaglie vinte {battaglie.group(1) if battaglie else '?'}, perse {battaglie.group(2) if battaglie else '?'}"
                   + (f" (turni giocati dal tester: {', '.join(map(str, turni))})" if turni else "")
                   + f"; giornate chiuse dal tester {len(chiuse)}, ordini {sum(r.get('ordini', 0) for r in chiuse)}, "
                   f"senza un ordine {sum(1 for r in chiuse if not r.get('ordini'))}")
    blocchi = collections.Counter(r["dove"] for r in righe if r["tipo"] == "BLOCCO")
    out.append("  blocchi: " + ("; ".join(f"{n} × {d}" for d, n in blocchi.items()) or "nessuno")
               + f"; pannelli non aperti al primo colpo: {sum(1 for r in righe if r['tipo'] == 'pannello_non_aperto')}"
               + f"; chiusure lette dalla mappa perché non sentite: {finali.get('chiusure_non_sentite', 0)}")
    notizie = [r for r in righe if r["tipo"] == "notizie"]
    out.append(f"  notizie: sentite {sum(1 for r in notizie if r['annunciate'])} volte su {len(notizie)}"
               + "".join(f"; non sentite: {r['quando']} dell'anno {r['anno']}" for r in notizie if not r["annunciate"]))
    return out


if __name__ == "__main__":
    for nome in sys.argv[1:]:
        print("\n".join(riepilogo(pathlib.Path(nome))))
