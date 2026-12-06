#!/usr/bin/env python3
"""La prova, in locale, del passo che scarica xcodegen nell'integrazione continua (incarico 35).

Estrae dal file `.github/workflows/collaudo.yml` il blocco di comandi del download — dalla riga `indirizzo=`
alla riga che precede `unzip` — e lo esegue con `bash -e`, com'è eseguito un passo di GitHub Actions, contro
un servitore locale che risponde come dice ciascun caso. Del blocco si cambiano soltanto l'indirizzo, l'impronta
e l'attesa fra i tentativi (zero, per non aspettare cento secondi): la logica è quella del file.

Uso: prova-del-download.py <radice del repo>
"""
import hashlib, http.server, os, pathlib, subprocess, sys, tempfile, threading

radice = pathlib.Path(sys.argv[1])
righe = (radice / ".github/workflows/collaudo.yml").read_text(encoding="utf-8").splitlines()
inizio = next(i for i, r in enumerate(righe) if r.strip().startswith("indirizzo="))
fine = next(i for i, r in enumerate(righe) if i > inizio and r.strip().startswith("unzip "))
blocco = [r[10:] if r.startswith(" " * 10) else r.strip() for r in righe[inizio:fine]]
CONTENUTO = b"archivio di prova dell'incarico 35\n"
IMPRONTA = hashlib.sha256(CONTENUTO).hexdigest()


def caso(nome, risposte, impronta, atteso):
    """`risposte`: per ogni richiesta, in ordine, il codice HTTP (l'ultimo vale per le successive)."""
    richieste = []

    class Gestore(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            codice = risposte[min(len(richieste), len(risposte) - 1)]
            richieste.append(codice)
            self.send_response(codice)
            self.send_header("Content-Length", str(len(CONTENUTO) if codice == 200 else 0))
            self.end_headers()
            if codice == 200:
                self.wfile.write(CONTENUTO)

        def log_message(self, *a):
            pass

    servitore = http.server.HTTPServer(("127.0.0.1", 0), Gestore)
    threading.Thread(target=servitore.serve_forever, daemon=True).start()
    porta = servitore.server_address[1]
    with tempfile.TemporaryDirectory() as temp:
        comandi = []
        for r in blocco:
            if r.startswith("indirizzo="):
                r = f"indirizzo=http://127.0.0.1:{porta}/xcodegen.zip"
            elif r.startswith("impronta="):
                r = f"impronta={impronta}"
            elif r.startswith("attesa="):
                r = "attesa=0"
            comandi.append(r)
        esito = subprocess.run(["bash", "-e", "-c", "\n".join(comandi)], capture_output=True, text=True,
                               env=dict(os.environ, RUNNER_TEMP=temp))
        scaricato = (pathlib.Path(temp) / "xcodegen.zip").exists()
    servitore.shutdown()
    riuscito = esito.returncode == atteso
    print(f"== {nome}")
    print(f"   risposte del servitore: {richieste}")
    print(f"   uscita del blocco: {esito.returncode} (attesa {atteso}); archivio rimasto: {'sì' if scaricato else 'no'}")
    for r in (esito.stdout + esito.stderr).strip().splitlines():
        print("   | " + r.replace(temp, "$RUNNER_TEMP"))
    print(f"   {'COME ATTESO' if riuscito else 'DIVERSO DALL ATTESO'}")
    return riuscito


print("# Il blocco estratto da .github/workflows/collaudo.yml:")
for r in blocco:
    print("#   " + r)
print()
esiti = [
    caso("A. il servitore non risponde mai bene (503): cinque tentativi, poi il passo fallisce", [503], IMPRONTA, 1),
    caso("B. due risposte 503 e poi l'archivio giusto: il terzo tentativo riesce", [503, 503, 200], IMPRONTA, 0),
    caso("C. l'archivio arriva ma l'impronta non è quella verificata: rifiutato cinque volte, il passo fallisce",
         [200], "0" * 64, 1),
    caso("D. l'archivio giusto al primo tentativo: una sola richiesta", [200], IMPRONTA, 0),
]
print()
print(f"casi {len(esiti)}, come attesi {sum(esiti)}")
sys.exit(0 if all(esiti) else 1)
