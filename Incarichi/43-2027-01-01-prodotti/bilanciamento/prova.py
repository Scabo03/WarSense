#!/usr/bin/env python3
"""UNA PROVA DI VALORI IN POCHI SECONDI (incarico 43; da quella dell'incarico 40, coi dati letti a flusso).

prova.py <nome> <binario> [--profili a,b] [--semi n] [--anni n] [--regni n] [--bivi a,b] [--dei a,b: i soli profili dei bivi] [file.json:chiave=valore ...]
Corre un piano ridotto coi valori del repo cambiati come si dice, e stampa le fasce. WARSENSE_PROCESSORI limita i processori."""
import importlib.util, json, os, pathlib, shutil, subprocess, sys, tempfile, time
R = pathlib.Path(__file__).resolve().parents[3]
L = pathlib.Path(os.environ.get("PROVE", tempfile.gettempdir())) / "prove-warsense"
sys.path.insert(0, str(R / "scripts"))
import bilanciamento as bil
if __name__ == "__main__":
    L.mkdir(parents=True, exist_ok=True)
    a = sys.argv[1:]; nome = a.pop(0); binario = a.pop(0)
    prof, semi, anni, regni, bivi, dei, val = "metodico,manovriero,diretto,principiante,distratto,prudente,difensore".split(","), 100, 10, 1, [], [], []
    while a:
        x = a.pop(0)
        if x == "--profili": prof = a.pop(0).split(",")
        elif x == "--semi": semi = int(a.pop(0))
        elif x == "--anni": anni = int(a.pop(0))
        elif x == "--regni": regni = int(a.pop(0))
        elif x == "--bivi": bivi = a.pop(0).split(",")
        elif x == "--dei": dei = a.pop(0).split(",")
        else: val.append(x)
    c = L / ("v-" + nome); shutil.rmtree(c, ignore_errors=True); shutil.copytree(R / "Codice/Sources/Contenuti/Valori", c)
    for s in val:
        p, v = s.split("=", 1); f, k = p.split(":", 1); d = json.loads((c / f).read_text()); x = d; ks = k.split(".")
        for q in ks[:-1]: x = x[int(q)] if isinstance(x, list) else x[q]
        x[int(ks[-1]) if isinstance(x, list) else ks[-1]] = json.loads(v); (c / f).write_text(json.dumps(d))
    pb = json.load(open(R / "Bilanciamento/piano.json"))
    bv = [dict(b, semi=semi, profili=[q for q in b["profili"] if not dei or q in dei]) for b in pb["bivi"] if b["identificatore"] in bivi]
    if regni > 1:   # una partita lunga si chiede con un bivio dal ramo solo
        bv = [dict(identificatore="lunga", profili=prof, semi=semi, anni=anni, regni=regni, rami=[dict(identificatore="media", forzature=[])])]
    piano = L / f"p-{nome}.json"
    piano.write_text(json.dumps(dict(anni=1 if regni > 1 else anni, semi=1 if regni > 1 else semi, profili=prof, bivi=bv, varianti=[])))
    u = L / ("c-" + nome); shutil.rmtree(u, ignore_errors=True); t = time.time()
    e = subprocess.run([binario, "--corse", "--valori", str(c), "--profili", os.environ.get("PROFILI", str(R / "Bilanciamento/profili.json")),
                        "--piano", str(piano), "--uscita", str(u)], capture_output=True, text=True)
    print("==", nome, " ".join(val), "|", e.stdout.strip().split("\n")[0], e.stderr.strip()[:400], "%.0fs" % (time.time() - t))
    i, racc = bil.raccogli(u); m = bil.metriche(i, racc)
    K = [("vinte", "campagne_vinte_pct"), ("perse", "campagne_perse_pct"), ("inverno", "campagne_interrotte_dall_inverno_pct"),
         ("senzaBat", "anni_senza_battaglie_pct"), ("2fr", "anni_con_due_fronti_pct"), ("guerra", "giornate_di_guerra_mediana"),
         ("forze", "forze_proprie_dopo_l_ultimo_anno_mediana"), ("contr", "contrattacchi_per_cento_anni"), ("contrResp", "contrattacchi_respinti_pct"),
         ("patria", "attacchi_alla_patria_per_cento_anni"), ("patriaOK", "attacchi_alla_patria_respinti_pct"), ("nuda", "attacchi_alla_patria_senza_difensori_pct"),
         ("r1", "regni_vinti_pct"), ("a1", "anno_del_regno_vinto_mediana"), ("r2", "secondi_regni_vinti_pct"), ("a2", "anno_del_secondo_regno_vinto_mediana"),
         ("r3", "terzi_regni_vinti_pct"), ("a3", "anno_del_terzo_regno_vinto_mediana"), ("att3", "attacchi_del_terzo_regno_per_cento_anni"), ("macch", "giornate_con_macchine_per_campagna"), ("guasti", "guasti_per_cento_campagne"), ("ripar", "manutenzioni_per_cento_campagne"), ("ferme%", "giornate_con_macchine_ferme_pct"), ("viol", "anni_con_violazioni"), ("ferme", "campagne_ferme")]
    g = lambda x: "%.1f" % x if isinstance(x, float) else "–" if x is None else str(x)
    print("  %-22s" % "profilo" + " ".join(n.rjust(8) for n, _ in K))
    righe = [] if regni > 1 else list(m["profili"].items())
    righe += [(f"{p}/{r}", v) for b, pp in m["bivi"].items() for p, rr in pp.items() for r, v in rr.items()]
    for n, v in righe: print("  %-22s" % n[:22] + " ".join(g(v.get(k)).rjust(8) for _, k in K))
    viol = [x for x in u.glob("corse.jsonl")]
    if any(v.get("anni_con_violazioni") for _, v in righe):
        import collections
        conto = collections.Counter(z for r in viol[0].open() if '"violazioni":["' in r for z in json.loads(r)["violazioni"])
        print("  violazioni:", dict(conto))
    shutil.rmtree(c, ignore_errors=True); shutil.rmtree(u, ignore_errors=True)
