#!/usr/bin/env python3
"""Ferma il solo scripts/tester.py figlio della corsa registrata da corse.py col nome dato: il lanciatore prosegue,
spegne VoiceOver e il simulatore. uso: ferma-tester.py <nome della corsa>"""
import subprocess, re, sys, os, signal
nome = sys.argv[1]
riga = [r for r in subprocess.run(["python3", "scripts/corse.py", "elenca"], capture_output=True, text=True).stdout.split("\n") if r.startswith(nome + ":")]
radice = int(re.search(r"processo (\d+)", riga[0]).group(1))
figli, comandi = {}, {}
for r in subprocess.run(["ps", "-axo", "pid=,ppid=,command="], capture_output=True, text=True).stdout.split("\n"):
    m = re.match(r"\s*(\d+)\s+(\d+)\s+(.*)", r)
    if m:
        figli.setdefault(int(m.group(2)), []).append(int(m.group(1))); comandi[int(m.group(1))] = m.group(3)
coda, discendenti = [radice], []
while coda:
    for f in figli.get(coda.pop(), []):
        discendenti.append(f); coda.append(f)
tester = [d for d in discendenti if "scripts/tester.py" in comandi.get(d, "")]
if len(tester) != 1:
    sys.exit(f"nessun tester, o più d'uno, sotto la corsa {nome}: {tester}")
os.kill(tester[0], signal.SIGTERM)
print(f"fermato il tester {tester[0]} della corsa {nome} ({radice})")
