#!/usr/bin/env python3
"""DUE DIARI DELLA STESSA PARTITA (richiesta del titolare del 2027-01-01): quella già giocata e la sua ripetizione col simulatore
muto. Confronta riga per riga ciò che il tester ha fatto e ciò che ha sentito, senza l'ora e i secondi; il più corto dei due fa la
lunghezza, perché la ripetizione può fermarsi prima.
Uso: confronta-diari.py <diario di riferimento> <diario della ripetizione> [fino all'ora HH:MM:SS del riferimento]"""
import json, re, sys
SENZA = {"ora", "secondi", "comando", "schermata"}
def leggi(f): return [json.loads(l) for l in open(f, encoding="utf-8")]
def nuda(v): return {k: x for k, x in v.items() if k not in SENZA}
def chiusa(v): return re.search(r"comincia il giorno|Giornata chiusa|Fronte concluso|comincia l'inverno", str(v.get("sentito", ""))) is not None
def pezzi(s): return {p.strip() for p in str(s).split(" | ") if p.strip()}
def main():
    a, b = leggi(sys.argv[1]), leggi(sys.argv[2])
    if len(sys.argv) > 3: a = [r for r in a if r["ora"] < sys.argv[3]]
    fine = lambda R: [r for r in R if r["tipo"] not in ("conti", "conti_finali", "fine", "partita_ferma")]
    a, b = fine(a), fine(b); n = min(len(a), len(b))
    print(f"riferimento {len(a)} righe, ripetizione {len(b)}; confrontate le prime {n}")
    diverse = [(i, x, y) for i, (x, y) in enumerate(zip(a[:n], b[:n])) if nuda(x) != nuda(y)]
    atti = lambda r: {k: v for k, v in nuda(r).items() if not re.match(r"sentito|letto|letta|pronunce|annunciate|stato|righe", k)}
    print(f"righe uguali {n - len(diverse)}; con un'azione diversa {sum(atti(x) != atti(y) for _, x, y in diverse)}; con la sola voce diversa {sum(atti(x) == atti(y) for _, x, y in diverse)}")
    for i, x, y in diverse:
        for k in sorted(set(nuda(x)) | set(nuda(y))):
            if x.get(k) != y.get(k):
                p, q = pezzi(x.get(k)), pezzi(y.get(k))
                print(f"  riga {i + 1}, {x['tipo']} / {y['tipo']}, «{k}»: solo nel riferimento {sorted(p - q)}; solo nella ripetizione {sorted(q - p)}"[:700])
    for nome, R in (("riferimento", a[:n]), ("ripetizione", b[:n])):
        c = [r for r in R if r["tipo"] == "giornata_chiusa"]
        print(f"chiusure di giornata, {nome}: {len(c)}, sentite {sum(map(chiusa, c))}")
main()
