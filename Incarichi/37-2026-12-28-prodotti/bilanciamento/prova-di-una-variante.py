#!/usr/bin/env python3
"""Prova rapida di una variante di valori: copia i Valori, applica le sostituzioni, corre un piano ridotto, stampa le grandezze chiave.
uso: prova.py nome 'file.json:chiave.sotto=valore' ...   (valore in JSON)"""
import json, pathlib, shutil, subprocess, sys, importlib.util
RADICE = pathlib.Path("/Users/lucascabini/Developer/WarSense")
S = pathlib.Path("/private/tmp/claude-501/s/196845142761/scratchpad/lab")
spec = importlib.util.spec_from_file_location("bil", RADICE / "scripts/bilanciamento.py"); bil = importlib.util.module_from_spec(spec); spec.loader.exec_module(bil)
nome = sys.argv[1]
cartella = S / ("valori-" + nome)
shutil.rmtree(cartella, ignore_errors=True)
shutil.copytree(RADICE / "Codice/Sources/Contenuti/Valori", cartella)
for s in sys.argv[2:]:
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
piano = S / "piano-prova.json"
piano.write_text(json.dumps({"anni": 10, "semi": 60, "profili": ["metodico", "diretto", "attendista", "difensore", "principiante", "prudente", "distratto"],
  "bivi": [
   {"identificatore": "quanti_gruppi", "profili": ["metodico"], "semi": 40, "rami": [{"identificatore": r, "forzature": [{"punto": "armate", "valore": v}]} for r, v in (("non_riunisce","0"),("uno","1"),("tre","3"))]},
   {"identificatore": "guardia", "profili": ["metodico", "diretto"], "semi": 40, "rami": [{"identificatore": r, "forzature": [{"punto": "guardie", "valore": v}]} for r, v in (("nessuna","0"),("una","1"))]}
  ], "varianti": []}))
uscita = S / ("corsa-" + nome)
shutil.rmtree(uscita, ignore_errors=True)
e = subprocess.run([str(RADICE / "Codice/.build/bilanciamento/release/StrumentoVerifica"), "--corse", "--valori", str(cartella), "--profili", str(RADICE / "Bilanciamento/profili.json"), "--piano", str(piano), "--uscita", str(uscita)], capture_output=True, text=True, cwd=RADICE / "Codice")
print(nome, "|", e.stdout.strip().split("\n")[0], e.stderr.strip()[:300])
intest, anni = bil.leggi(uscita)
m = bil.metriche(intest, anni)
k = ["campagne_vinte_pct","campagne_perse_pct","campagne_interrotte_dall_inverno_pct","battaglie_per_anno","battaglie_vinte_pct","prese_senza_battaglia","rapporto_di_forze_sul_fronte_mediana","giornate_mediana_delle_decise","occupazioni_respinte_pct","perse_per_presa_pct","forze_proprie_dopo_l_ultimo_anno_mediana","forze_avversarie_dopo_l_ultimo_anno_mediana","anni_con_scioglimenti_pct","anni_con_scioglimenti_avversari_pct"]
print("  profilo       vinte perse inver b/anno bvinte presesb rapp giorni occresp persepresa forze avv sciogl sciavv")
for n, v in m["profili"].items():
    print("  " + n[:12].ljust(13) + " ".join(str(v.get(x)).rjust(5) for x in k))
    print("      anno v/p: " + " ".join(f"{a}:{x['campagne_vinte_pct']:.0f}/{x['campagne_perse_pct']:.0f}" for a, x in v["per_anno"].items()))
    print("      fronte v/p/i (n): " + "  ".join(f"{f}:{x['campagne_vinte_pct']}/{x['campagne_perse_pct']}/{x['campagne_interrotte_dall_inverno_pct']} ({x['campagne']})" for f, x in v["per_fronte"].items()))
for b, profili in m["bivi"].items():
    for p, rami in profili.items():
        print("  ", b, p, "  ".join(f"{r}: {v['campagne_vinte_pct']}/{v['campagne_perse_pct']}/{v['campagne_interrotte_dall_inverno_pct']}" for r, v in rami.items()))
