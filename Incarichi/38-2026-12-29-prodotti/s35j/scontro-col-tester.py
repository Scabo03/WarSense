#!/usr/bin/env python3
"""S35J COL PILOTA (incarico 38): lo scontro di prova giocato da una versione del tester, con VoiceOver acceso.

Lo scontro di prova (`Contenuti/Valori/scenari.json`, `scenario_di_prova`) ha nel mazzo del giocatore ciò che
fermava il tester nelle partite dell'incarico 37: tessere con più esemplari (fanteria leggera, tre; fanteria
pesante, due) e due tessere con lo stesso nome («tiratori», di protezione diversa). Questo programma apre lo
scontro dalla schermata d'avvio e lo fa combattere alla funzione `battaglia` del tester indicato — quello della
build 37 (`tester-della-build-37.py`) o quello corretto (`scripts/tester.py`) —, e in coda al diario scrive che
cosa il mazzo mostra alla fine.

Uso: scontro-col-tester.py <cartella del pilota> <tester.py da usare> [turni=40]
Il diario va dove dice TESTER_DIARIO.
"""
import importlib.util
import json
import pathlib
import sys
import time

cartella, programma = sys.argv[1], sys.argv[2]
opzioni = sys.argv[3:]
sys.argv = [programma, cartella] + opzioni
spec = importlib.util.spec_from_file_location("tester_in_prova", programma)
t = importlib.util.module_from_spec(spec)
spec.loader.exec_module(t)

t.CANALE = t.Canale(t.CARTELLA)
inizio = time.time()
e = t.attiva(etichetta="Nuovo scontro di prova", tipo="pulsante", ascolto=4.0, intere=True)
t.diario("scontro_di_prova_aperto", programma=pathlib.Path(programma).name, sentito=t.sentito(e))
t.battaglia(0, 0)
elementi = t.cmd({"azione": "elementi", "ascolto": 0.1}).get("elementi", [])
t.diario("mazzo_alla_fine", tessere=[f"{x.get('etichetta')}: {x.get('valore')}"
                                     + (" [selezionato]" if x.get("selezionato") else "")
                                     for x in elementi if "esemplar" in str(x.get("valore", ""))])
t.CONTI["secondi"] = int(time.time() - inizio)
t.diario("conti_finali", **t.CONTI)
print("CONTI " + json.dumps(t.CONTI, ensure_ascii=False, sort_keys=True), flush=True)
