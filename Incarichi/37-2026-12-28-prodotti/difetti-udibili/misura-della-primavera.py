#!/usr/bin/env python3
"""LA MISURA DELLE NOTIZIE DI PRIMAVERA (incarico 37, S33l): quanto passa, con VoiceOver acceso, fra il comando
«Prosegui alla primavera» e l'inizio delle notizie sull'avversario, con due formazioni di reclute.

Attraverso il pilota (`Applicazione/Esplorazione/SessioneInterattivaTest.swift`), già acceso su un simulatore di
WarSense con `scripts/sessione-da-tester.sh pilota <iphone|ipad> <istanza> <nome>`:
regno nuovo; «Attendi l'inverno» senza aprire la campagna; alla prima schermata una leva di fanteria leggera, una di
fanteria pesante e una di cavalleria manovrata; alla seconda un'altra di fanteria leggera; poi le schermate fino
alla quarta, ASPETTANDO ogni volta che la voce taccia; poi «Prosegui alla primavera», e si ascolta.
Le reclute sono così due formazioni: una pronta in primavera (fanteria leggera due volte, fanteria pesante) e una
pronta in estate (cavalleria).

Con «subito» come terzo argomento la primavera si chiede SENZA aspettare che la voce taccia alla quarta schermata:
serve a vedere in quale ordine arrivano l'annuncio di primavera e le notizie quando chi gioca prosegue in fretta.

Nessuna copia negli appunti: le pronunce sono quelle del servizio VoiceOver delle prove, troncate a 64 caratteri,
con l'istante in cui ciascuna è diventata la pronuncia corrente (secondi dall'inizio dell'ascolto, che comincia
alla fine del doppio tocco: la durata del doppio tocco è riportata a parte).

Uso: python3 misura-della-primavera.py <cartella del pilota> <file d'uscita> [subito]
"""
import json
import pathlib
import sys
import time

CARTELLA = pathlib.Path(sys.argv[1])
USCITA = pathlib.Path(sys.argv[2])
SUBITO = len(sys.argv) > 3 and sys.argv[3] == "subito"
COMANDI, ESITI = CARTELLA / "comandi.jsonl", CARTELLA / "esiti.jsonl"
numero = len(COMANDI.read_text(encoding="utf-8").splitlines()) if COMANDI.exists() else 0
righe = []


def scrivi(testo=""):
    print(testo, flush=True)
    righe.append(testo)


def manda(comando, attesa=400):
    global numero
    numero += 1
    comando = dict(comando, n=numero)
    with COMANDI.open("a", encoding="utf-8") as f:
        f.write(json.dumps(comando, ensure_ascii=False) + "\n")
    limite = time.time() + attesa
    while time.time() < limite:
        if ESITI.exists():
            for riga in ESITI.read_text(encoding="utf-8").splitlines():
                try:
                    e = json.loads(riga)
                except json.JSONDecodeError:
                    continue
                if e.get("n") == numero:
                    return e
        time.sleep(0.2)
    return {"errore": "nessun esito"}


def attiva(nome, ascolto, quiete=None, **chi):
    c = dict({"azione": "attiva", "rapido": True, "tipo": "pulsante", "ascolto": ascolto}, **chi)
    if quiete:
        c["quiete"] = quiete
    e = manda(c)
    tempi = e.get("ascoltate_t", [])
    scrivi(f"== {nome}" + (f"  [ERRORE: {e['errore']}]" if e.get("errore") else ""))
    scrivi(f"   doppio tocco: {e.get('doppio_tocco_s')} s; ascolto: {e.get('ascolto_s')} s")
    for i, p in enumerate(e.get("ascoltate", [])):
        scrivi(f"   [{tempi[i] if i < len(tempi) else '?':>6}] {p}")
    return e


def primo(e, inizio):
    tempi = e.get("ascoltate_t", [])
    for i, p in enumerate(e.get("ascoltate", [])):
        if p.startswith(inizio) and i < len(tempi):
            return tempi[i]
    return None


scrivi(f"misura delle notizie di primavera, {time.strftime('%Y-%m-%d %H:%M:%S')}; pilota: {CARTELLA.name}; "
       f"{'senza attendere la quiete alla quarta schermata' if SUBITO else 'attendendo la quiete a ogni schermata'}")
manda({"azione": "termina", "ascolto": 0.5})
manda({"azione": "avvia", "ascolto": 2})
manda({"azione": "vo_accendi", "ascolto": 2})
attiva("Nuovo regno", 8, 4, etichetta="Nuovo regno")
attiva("Attendi l'inverno", 60, 16, etichetta="Attendi l'inverno")
for voce in ("Leva di fanteria leggera.", "Leva di fanteria pesante.", "Leva di cavalleria manovrata."):
    attiva(voce, 12, 5, prefisso=voce)
attiva("Prosegui alla schermata 2 di 4", 60, 16, etichetta="Prosegui alla schermata 2 di 4")
attiva("Leva di fanteria leggera.", 12, 5, prefisso="Leva di fanteria leggera.")
attiva("Prosegui alla schermata 3 di 4", 60, 16, etichetta="Prosegui alla schermata 3 di 4")
if SUBITO:
    attiva("Prosegui alla schermata 4 di 4 (ascolto breve: la voce sta ancora dicendo le notizie)", 3,
           etichetta="Prosegui alla schermata 4 di 4")
else:
    attiva("Prosegui alla schermata 4 di 4", 60, 16, etichetta="Prosegui alla schermata 4 di 4")
# Settantacinque secondi di quiete, come nella misura dell'incarico 36: finché VoiceOver dice un annuncio lungo la
# pronuncia corrente non cambia, e con l'annuncio di prima le notizie cominciavano dopo più di mezzo minuto.
e = attiva("PROSEGUI ALLA PRIMAVERA", 240, 75, etichetta="Prosegui alla primavera")
t_primavera = primo(e, "Comincia la primavera")
t_notizie = None
tempi = e.get("ascoltate_t", [])
# Le notizie di primavera sono quelle che seguono l'annuncio di primavera: se la voce stava ancora dicendo quelle
# della schermata precedente, la prima pronuncia «Notizie sull'avversario» può essere la loro.
visto_primavera = False
for i, p in enumerate(e.get("ascoltate", [])):
    if p.startswith("Comincia la primavera"):
        visto_primavera = True
    if p.startswith("Notizie sull'avversario") and visto_primavera and i < len(tempi):
        t_notizie = tempi[i]
        break
scrivi()
scrivi(f"ordine delle pronunce dopo «Prosegui alla primavera»: "
       + " -> ".join(p[:28] for p in e.get("ascoltate", [])))
scrivi(f"l'annuncio di primavera diventa la pronuncia corrente a {t_primavera} s dall'inizio dell'ascolto")
scrivi(f"le notizie di primavera cominciano a {t_notizie} s dall'inizio dell'ascolto"
       + (f", cioè {round(t_notizie + (e.get('doppio_tocco_s') or 0), 2)} s dopo il comando" if t_notizie is not None else ""))
elementi = manda({"azione": "albero", "ascolto": 0.1}).get("albero", [])
reclute = [r.split(" [")[0] for r in elementi if "reclute dell'inverno" in r]
scrivi("le righe delle reclute in patria: " + " | ".join(dict.fromkeys(reclute)))
manda({"azione": "termina", "ascolto": 0.5})
USCITA.write_text("\n".join(righe) + "\n", encoding="utf-8")
