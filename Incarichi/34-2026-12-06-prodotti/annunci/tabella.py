#!/usr/bin/env python3
"""La tabella della misura degli annunci delle notizie (incarico 34): per apparecchio, versione e passo, ogni annuncio che il
gioco ha pubblicato — l'annuncio della schermata e quello delle notizie —, con la priorità con cui è uscito, i caratteri, per
quanto la voce lo ha detto, come è finita la voce («intera» se la coda audio si è svuotata da sé, «troncata» se è stata
lasciata prima), se è detto per intero secondo il criterio dell'incarico 32 (voce finita da sé, e durata almeno sei decimi di
ciò che servirebbe a 17,5 caratteri al secondo), e i caratteri al secondo della voce.
Uso: tabella.py <misure-grezze/*.jsonl>"""
import json, sys
print("apparecchio | versione | passo | annuncio | priorità | caratteri | voce, secondi | fine della voce | detto per intero | caratteri al secondo")
for f in sys.argv[1:]:
    for riga in open(f, encoding="utf-8"):
        d = json.loads(riga)
        for a in d.get("annunci", []):
            testo = a["testo"].replace("\n", " ")
            nome = "NOTIZIE (" + testo[:60] + "…)" if testo.startswith("Notizie sull'avversario") else testo[:70]
            durata = a.get("voce_durata")
            cps = round(a["caratteri"] / durata, 1) if durata else "-"
            print(" | ".join(str(x) for x in [d.get("apparecchio"), d.get("versione"), d.get("passo"), nome, a.get("priorita"),
                                              a["caratteri"], durata, a.get("voce_modo"),
                                              "sì" if a.get("detto_per_intero") else "NO", cps]))
