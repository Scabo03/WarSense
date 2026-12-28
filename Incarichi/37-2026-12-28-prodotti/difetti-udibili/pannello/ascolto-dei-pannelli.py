#!/usr/bin/env python3
"""L'ASCOLTO DEI PANNELLI E LA MAPPA DEL GUADO (incarico 37): che cosa dice VoiceOver quando si apre un pannello
delle azioni, che cosa si raggiunge scorrendo, dove torna il fuoco; e la schermata della mappa otto per otto.

Attraverso il pilota già acceso (`scripts/sessione-da-tester.sh pilota <iphone|ipad> <istanza> <nome>`): regno
nuovo; «Apri la campagna» (il pannello della scelta del fronte); il fronte del guado; la casella del primo
gruppo in attesa (il pannello del gruppo); «Chiudi il pannello». A ogni passo le pronunce del servizio VoiceOver
delle prove (troncate a 64 caratteri, con l'istante), e dopo l'apertura di un pannello gli elementi che si
sentono scorrendo in avanti finché la pronuncia non cambia più. Le schermate vanno nella cartella del pilota.

Uso: python3 ascolto-dei-pannelli.py <cartella del pilota> <file d'uscita>
"""
import json, pathlib, re, sys, time

CARTELLA, USCITA = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
COMANDI, ESITI = CARTELLA / "comandi.jsonl", CARTELLA / "esiti.jsonl"
numero = len(COMANDI.read_text(encoding="utf-8").splitlines()) if COMANDI.exists() else 0
righe = []

def scrivi(t=""):
    print(t, flush=True); righe.append(t)

def manda(comando):
    global numero
    numero += 1
    comando = dict(comando, n=numero)
    with COMANDI.open("a", encoding="utf-8") as f:
        f.write(json.dumps(comando, ensure_ascii=False) + "\n")
    limite = time.time() + comando.get("ascolto", 2) + 240
    while time.time() < limite:
        if ESITI.exists():
            for riga in ESITI.read_text(encoding="utf-8").splitlines():
                try: e = json.loads(riga)
                except json.JSONDecodeError: continue
                if e.get("n") == numero: return e
        time.sleep(0.2)
    scrivi(f"IL PILOTA NON RISPONDE al comando {numero}: ci si ferma")
    USCITA.write_text("\n".join(righe) + "\n", encoding="utf-8")
    sys.exit(1)

def attiva(nome, ascolto=6, quiete=3, **chi):
    e = manda(dict({"azione": "attiva", "rapido": True, "tipo": "pulsante", "ascolto": ascolto, "quiete": quiete}, **chi))
    scrivi(f"== {nome}" + (f"  [ERRORE: {e['errore']}]" if e.get("errore") else ""))
    tt = e.get("ascoltate_t", [])
    for i, p in enumerate(e.get("ascoltate", [])):
        scrivi(f"   [{tt[i] if i < len(tt) else '?':>6}] {p}")
    return e

def scorri(nome, volte):
    e = manda({"azione": "avanti", "volte": volte, "ascolto": 0.3})
    scrivi(f"== {nome}: scorrendo in avanti {volte} volte")
    for p in e.get("pronunce", []):
        scrivi(f"   {p}")
    return e.get("pronunce", [])

def schermata(nome):
    manda({"azione": "schermata", "nome": nome, "ascolto": 0.2})
    scrivi(f"   schermata: {nome}.png")

def albero():
    return manda({"azione": "albero", "ascolto": 0.1}).get("albero", [])

scrivi(f"l'ascolto dei pannelli, {time.strftime('%Y-%m-%d %H:%M:%S')}; pilota: {CARTELLA.name}")
manda({"azione": "termina", "ascolto": 0.5})
manda({"azione": "avvia", "ascolto": 2})
manda({"azione": "vo_accendi", "ascolto": 2})
attiva("Nuovo regno", 8, 4, etichetta="Nuovo regno")
attiva("Apri la campagna: IL PANNELLO DELLA SCELTA DEL FRONTE", 8, 4, etichetta="Apri la campagna")
dette = scorri("il pannello della scelta del fronte", 6)
schermata("pannello-scelta-del-fronte")
avvisi = [r for r in albero() if r.strip().startswith("avviso")]
scrivi(f"   elementi di tipo «avviso» nell'albero: {len(avvisi)}")
attiva("fronte del guado: SI APRE LA MAPPA OTTO PER OTTO", 12, 5, prefisso="fronte del guado")
schermata("mappa-del-guado-otto-per-otto")
righe_albero = albero()
attesa = next((m.group(0) for r in righe_albero if ", in attesa" in r for m in [re.search(r"riga \d+, casella \d+,", r)] if m), None)
scrivi(f"   il primo gruppo in attesa sta in: {attesa}")
if attesa:
    e = manda({"azione": "attiva", "rapido": True, "contiene": attesa, "ascolto": 8, "quiete": 4})
    scrivi("== la casella del gruppo: IL PANNELLO DEL GRUPPO" + (f"  [ERRORE: {e['errore']}]" if e.get("errore") else ""))
    tt = e.get("ascoltate_t", [])
    for i, p in enumerate(e.get("ascoltate", [])):
        scrivi(f"   [{tt[i] if i < len(tt) else '?':>6}] {p}")
    scorri("il pannello del gruppo", 9)
    schermata("pannello-del-gruppo")
    avvisi = [r for r in albero() if r.strip().startswith("avviso")]
    scrivi(f"   elementi di tipo «avviso» nell'albero: {len(avvisi)}")
    attiva("Chiudi il pannello: DOVE TORNA IL FUOCO", 6, 3, etichetta="Chiudi il pannello")
manda({"azione": "termina", "ascolto": 0.5})
USCITA.write_text("\n".join(righe) + "\n", encoding="utf-8")
