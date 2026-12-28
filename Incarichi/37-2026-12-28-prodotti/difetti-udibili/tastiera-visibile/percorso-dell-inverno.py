#!/usr/bin/env python3
"""IL PERCORSO DELL'INVERNO, CON E SENZA LE COPIE NEGLI APPUNTI (incarico 37): la riproduzione di «Tastiera
visibile» sull'iPad, e la verifica dopo la correzione del pilota.

Attraverso il pilota già acceso (`scripts/sessione-da-tester.sh pilota ipad <istanza> <nome>`): regno nuovo,
«Attendi l'inverno», le quattro schermate dell'inverno, la primavera. A ogni passo si riporta ciò che VoiceOver
dice (le pronunce del servizio delle prove, troncate a 64 caratteri, con l'istante) e, con «con», anche le
pronunce intere lette dagli appunti: il pilota le chiede con la via del proprio apparecchio — fino alla build
36 sempre dalla tastiera; dall'incarico 37, sull'iPad, col gesto di VoiceOver. In coda il conto delle pronunce
che nominano la tastiera.

Uso: python3 percorso-dell-inverno.py <cartella del pilota> con|senza <file d'uscita>
"""
import json, pathlib, sys, time

CARTELLA = pathlib.Path(sys.argv[1])
CON_COPIE = sys.argv[2] == "con"
USCITA = pathlib.Path(sys.argv[3])
COMANDI, ESITI = CARTELLA / "comandi.jsonl", CARTELLA / "esiti.jsonl"
numero = len(COMANDI.read_text(encoding="utf-8").splitlines()) if COMANDI.exists() else 0
righe, tastiera, copie = [], [], []

def scrivi(t=""):
    print(t, flush=True); righe.append(t)

def manda(comando, attesa=None):
    # Se il pilota non risponde entro il tempo dell'ascolto più un margine largo, è caduto: ci si ferma.
    attesa = attesa or comando.get("ascolto", 2) + 240
    global numero
    numero += 1
    comando = dict(comando, n=numero)
    with COMANDI.open("a", encoding="utf-8") as f:
        f.write(json.dumps(comando, ensure_ascii=False) + "\n")
    limite = time.time() + attesa
    while time.time() < limite:
        if ESITI.exists():
            for riga in ESITI.read_text(encoding="utf-8").splitlines():
                try: e = json.loads(riga)
                except json.JSONDecodeError: continue
                if e.get("n") == numero: return e
        time.sleep(0.2)
    scrivi(f"IL PILOTA NON RISPONDE al comando {numero} ({comando.get('azione')} {comando.get('etichetta', '')}): ci si ferma")
    USCITA.write_text("\n".join(righe) + "\n", encoding="utf-8")
    sys.exit(1)

def passo(nome, comando):
    if CON_COPIE and comando["azione"] != "termina":
        comando = dict(comando, intere="ogni")
    e = manda(comando)
    scrivi(f"== {nome}" + (f"  [ERRORE: {e['errore']}]" if e.get("errore") else ""))
    tt = e.get("ascoltate_t", [])
    for i, p in enumerate(e.get("ascoltate", [])):
        scrivi(f"   [{tt[i] if i < len(tt) else '?':>6}] {p}")
        if "astiera" in p: tastiera.append((nome, p))
    for x in e.get("intere", []):
        durata = round(x.get("t", 0) - x.get("t_richiesta", 0), 2)
        copie.append(durata)
        scrivi(f"   copia chiesta a {x.get('t_richiesta')} s, tornata dopo {durata} s: {x.get('testo')}")
        if "astiera" in (x.get("testo") or ""): tastiera.append((nome, x.get("testo")))
    return e

scrivi(f"il percorso dell'inverno, {time.strftime('%Y-%m-%d %H:%M:%S')}; pilota: {CARTELLA.name}; copie negli appunti: {'sì' if CON_COPIE else 'no'}")
manda({"azione": "termina", "ascolto": 0.5})
passo("avvia", {"azione": "avvia", "ascolto": 2})
passo("VoiceOver acceso", {"azione": "vo_accendi", "ascolto": 2})
passo("Nuovo regno", {"azione": "attiva", "rapido": True, "etichetta": "Nuovo regno", "tipo": "pulsante", "ascolto": 8, "quiete": 4})
passo("Attendi l'inverno", {"azione": "attiva", "rapido": True, "etichetta": "Attendi l'inverno", "tipo": "pulsante", "ascolto": 60, "quiete": 14})
for s in (2, 3, 4):
    passo(f"Prosegui alla schermata {s} di 4", {"azione": "attiva", "rapido": True, "etichetta": f"Prosegui alla schermata {s} di 4", "tipo": "pulsante", "ascolto": 60, "quiete": 14})
passo("Prosegui alla primavera", {"azione": "attiva", "rapido": True, "etichetta": "Prosegui alla primavera", "tipo": "pulsante", "ascolto": 90, "quiete": 20})
scrivi()
scrivi(f"pronunce che nominano la tastiera: {len(tastiera)}" + "".join(f"\n   dopo «{n}»: {p}" for n, p in tastiera))
if copie:
    scrivi(f"copie negli appunti: {len(copie)}; durata di ciascuna, in secondi: {copie}")
e = manda({"azione": "termina", "ascolto": 0.5})
if "gesti_di_copia" in e:
    scrivi(f"gesti di copia dati dal pilota: {e['gesti_di_copia']}; volte in cui non c'era un comando su cui darli: {e['gesti_senza_bersaglio']}")
USCITA.write_text("\n".join(righe) + "\n", encoding="utf-8")
