#!/usr/bin/env python3
"""Sintesi dei diari del tester dell'incarico 34: per apparecchio e per corsa, ciò che il tester ha sentito delle notizie a
ogni schermata (col livello detto a parole), il riordino, gli avversari sulla mappa, le battaglie, i passi che spendono il
turno, i ritorni in patria, le osservazioni, e le pronunce di sistema che non vengono dal gioco.
Uso: sintesi.py <diario.jsonl> [<diario.jsonl> …]"""
import json, re, sys
LIVELLI = ["per voci corse", "per notizie incerte", "per notizie attendibili", "per notizie precise", "per notizie molto precise"]
for f in sys.argv[1:]:
    righe = [json.loads(r) for r in open(f, encoding="utf-8")]
    print(f"== {f}: {len(righe)} righe, dalle {righe[0].get('ora')} alle {righe[-1].get('ora')}")
    for d in righe:
        t = d.get("tipo")
        if t == "notizie":
            sentite = d.get("pronunciato") or []
            frasi = re.split(r"(?<=\.) (?=Sul fronte)", sentite[0]) if sentite else []
            print(f"  notizie, anno {d.get('anno')}, {d.get('quando')}: {d.get('esito')}")
            for frase in (frasi or [])[:4]:
                print(f"     sentito: {frase[:230]}")
            if not sentite:
                for riga in d.get("righe") or []:
                    print(f"     riga in patria: {riga[:230]}")
        elif t in ("riordino_confermato", "riordino_aperto"):
            print(f"  {t}, anno {d.get('anno')}: {(d.get('sentito') or '')[:200]} | fuoco: {d.get('fuoco')}")
        elif t == "avversari_sulla_mappa":
            print(f"  avversari sulla mappa all'apertura, anno {d.get('anno')}: {d.get('caselle')}")
        elif t in ("battaglia_aperta", "battaglia_aperta_dal_pannello", "passo_di_tutto_il_turno", "rientro_in_patria",
                   "rientri_nella_conclusione", "rientrati_in_primavera", "osservazione_tester", "conteggi", "nomi"):
            print(f"  {t}: {json.dumps({k: v for k, v in d.items() if k not in ('tipo', 'ora', 'prima', 'dopo')}, ensure_ascii=False)[:300]}")
        elif t == "dichiarazione_di_conclusione":
            print(f"  conclusione dell'anno {d.get('anno')}, battaglie {d.get('battaglie')}: {' | '.join(d.get('pronunce') or [])[:400]}")
    estranee = {}
    for d in righe:
        for chiave in ("sentito",):
            for pezzo in str(d.get(chiave) or "").split(" | "):
                if any(x in pezzo for x in ("Ridimensiona", "Tastiera", "Avviso!", "Centro di Controllo", "Dock")):
                    estranee[pezzo[:80]] = estranee.get(pezzo[:80], 0) + 1
    print(f"  pronunce di sistema sentite (non del gioco), con quante volte: {estranee}")
    print()
