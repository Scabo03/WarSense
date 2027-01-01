#!/usr/bin/env python3
"""I SILENZI DELLA VOCE (incarico 43): nei registri grezzi del pilota (`esiti.jsonl`) cerca gli ascolti in cui, dopo la
conferma di un ordine, la voce tace a lungo benché ci fosse altro da dire. Una frase dura circa 0,09 secondi a carattere alla
voce del simulatore: il silenzio è ciò che passa dalla fine stimata di una pronuncia all'inizio della seguente, o alla fine
dell'ascolto. Conta anche gli ascolti di fine giornata — l'ultimo ordine, o «Chiudi la giornata» — in cui la chiusura si è
sentita, e dopo quanto. Uso: silenzi.py <esiti.jsonl> [secondi=3]"""
import json, sys
AL_CARATTERE = 0.09
def ordine(t): return any(x in t for x in (" marcia verso ", " presidia in ", " rinforza la postazione", " ha esplorato ", " resta in agguato", " si mette in agguato"))
def main():
    soglia = float(sys.argv[2]) if len(sys.argv) > 2 else 3.0
    ascolti = fermi = 0
    for riga in open(sys.argv[1], encoding="utf-8"):
        e = json.loads(riga); v = list(zip(e.get("ascoltate_t", []), e.get("ascoltate", [])))
        if e.get("azione") != "attiva" or (e.get("ascolto_s") or 0) < 9 or not any(ordine(a) for _, a in v): continue
        ascolti += 1
        for i, (t, a) in enumerate(v):
            dopo = v[i + 1][0] if i + 1 < len(v) else e["ascolto_s"]
            # L'ultima pronuncia è troncata a 64 caratteri: di una frase troncata la durata non si sa.
            if not ordine(a) or len(a) >= 64: continue
            silenzio = dopo - t - len(a) * AL_CARATTERE
            if silenzio >= soglia:
                fermi += 1
                print(f"  comando {e['n']}: {silenzio:.1f} s dopo «{a}», poi {'«' + v[i+1][1][:60] + '»' if i + 1 < len(v) else 'più nulla in questo ascolto'}")
    print(f"{sys.argv[1].split('/')[-2]}: {ascolti} ascolti lunghi con un ordine, {fermi} silenzi di almeno {soglia:g} s")


def chiusure():
    CONFERME = (" marcia verso ", " presidia in ", " rinforza la postazione", " resta in agguato", " si mette in agguato", " forza la marcia")
    con, senza = [], 0
    for riga in open(sys.argv[1], encoding="utf-8"):
        e = json.loads(riga); v = list(zip(e.get("ascoltate_t", []), e.get("ascoltate", [])))
        if e.get("azione") != "attiva" or (e.get("ascolto_s") or 0) < 9: continue
        if "Chiudi la giornata" not in (e.get("elemento") or "") and not any(k in a for _, a in v for k in CONFERME): continue
        detta = next((t for t, a in v if "comincia il giorno" in a or "Fronte concluso" in a), None)
        if detta is None: senza += 1
        else: con.append(detta)
    con.sort()
    print(f"{sys.argv[1].split('/')[-2]}: ascolti di fine giornata {len(con) + senza}, con la chiusura sentita {len(con)}"
          + (f", dopo {con[len(con) // 2]:.1f} s di mediana e {con[-1]:.1f} al più" if con else ""))


main()
chiusure()
