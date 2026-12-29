#!/usr/bin/env python3
"""Prova rapida di una variante di valori (incarico 38): copia i Valori del gioco in una cartella di lavoro,
applica le sostituzioni, corre un piano ridotto con lo strumento già compilato, e stampa le grandezze del mondo.

uso: prova-di-una-variante.py <cartella di lavoro> <nome> ['file.json:chiave.sotto=valore' ...]   (valore in JSON)

Il piano ridotto: sette profili per 80 semi per dieci anni, e tre bivi (guardia, difesa, difficoltà) a 50 semi.
Non è la linea di base: serve a scegliere fra varianti, e la scelta si rimisura poi sul piano intero.
Lo strumento va compilato prima (`python3 scripts/bilanciamento.py corri` lo fa), ed è quello dell'albero di lavoro."""
import importlib.util, json, os, pathlib, shutil, subprocess, sys

RADICE = pathlib.Path(__file__).resolve().parents[3]
spec = importlib.util.spec_from_file_location("bil", RADICE / "scripts/bilanciamento.py")
bil = importlib.util.module_from_spec(spec); spec.loader.exec_module(bil)

lavoro, nome = pathlib.Path(sys.argv[1]), sys.argv[2]
cartella = lavoro / ("valori-" + nome)
shutil.rmtree(cartella, ignore_errors=True)
shutil.copytree(RADICE / "Codice/Sources/Contenuti/Valori", cartella)
for s in sys.argv[3:]:
    percorso, valore = s.split("=", 1)
    file, chiavi = percorso.split(":", 1)
    d = json.loads((cartella / file).read_text())
    x = d
    parti = chiavi.split(".")
    for k in parti[:-1]:
        x = x[int(k)] if isinstance(x, list) else x[k]
    k = parti[-1]
    if isinstance(x, list): x[int(k)] = json.loads(valore)
    else: x[k] = json.loads(valore)
    (cartella / file).write_text(json.dumps(d, indent=1))

def bivio(nome, profili, punto, valori, semi=50):
    return {"identificatore": nome, "profili": profili, "semi": semi,
            "rami": [{"identificatore": i, "forzature": [{"punto": punto, "valore": v}]} for i, v in valori]}
piano = lavoro / "piano-prova.json"
piano.write_text(json.dumps({"anni": 10, "semi": 80,
    "profili": ["metodico", "manovriero", "diretto", "principiante", "distratto", "prudente", "aggiratore"],
    "bivi": [bivio("guardia", ["metodico"], "guardie", (("nessuna", "0"), ("una", "1"))),
             bivio("difesa", ["metodico"], "difesa", (("con_tutto", "tutto"), ("non_difende", "mai"))),
             bivio("difficolta", ["metodico", "principiante"], "difficolta",
                   (("facile", "facile"), ("media", "media"), ("difficile", "difficile")))],
    "varianti": []}))
uscita = lavoro / ("corsa-" + nome)
shutil.rmtree(uscita, ignore_errors=True)
ambiente = dict(os.environ)
ambiente.setdefault("WARSENSE_PROCESSORI", "8")
e = subprocess.run([str(RADICE / "Codice/.build/bilanciamento/release/StrumentoVerifica"), "--corse", "--valori", str(cartella),
                    "--profili", str(RADICE / "Bilanciamento/profili.json"), "--piano", str(piano), "--uscita", str(uscita)],
                   capture_output=True, text=True, cwd=RADICE / "Codice", env=ambiente)
print("==", nome, " ".join(sys.argv[3:]), "|", e.stdout.strip().split("\n")[0], e.stderr.strip()[:300])
intest, anni = bil.leggi(uscita)
m = bil.metriche(intest, anni)
k = [("vinte", "campagne_vinte_pct"), ("perse", "campagne_perse_pct"), ("2fronti", "anni_con_due_fronti_pct"),
     ("guerra", "giornate_di_guerra_mediana"), ("decise", "giornate_mediana_delle_decise"), ("presi%", "territori_presi_pct"),
     ("contr", "contrattacchi_per_cento_anni"), ("resp%", "contrattacchi_respinti_pct"), ("regni%", "regni_vinti_pct"),
     ("anno", "anno_del_regno_vinto_mediana"), ("forze", "forze_proprie_dopo_l_ultimo_anno_mediana"),
     ("presesb", "prese_senza_battaglia"), ("rapp", "rapporto_di_forze_sul_fronte_mediana"), ("viol", "anni_con_violazioni")]
def f(x): return ("%.1f" % x) if isinstance(x, float) else str(x)
print("  %-13s" % "profilo" + " ".join(n.rjust(7) for n, _ in k))
for n, v in m["profili"].items():
    print("  %-13s" % n[:13] + " ".join(f(v.get(c)).rjust(7) for _, c in k))
    print("      territorio preso %: " + "  ".join(f"{t}: {x['territori_presi_pct']} ({x['fronti_aperti_dal_giocatore']})" for t, x in v["per_fronte"].items()))
for b, profili in m["bivi"].items():
    for p, rami in profili.items():
        print("  ", b, p, "  ".join(f"{r}: {v['campagne_vinte_pct']}/{v['campagne_perse_pct']} regni {v['regni_vinti_pct']}@{v['anno_del_regno_vinto_mediana']}" for r, v in rami.items()))
shutil.rmtree(uscita, ignore_errors=True)
shutil.rmtree(cartella, ignore_errors=True)
