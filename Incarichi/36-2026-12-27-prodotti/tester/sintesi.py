#!/usr/bin/env python3
"""La sintesi di una partita del tester con VoiceOver (incarico 36): che cosa ha fatto, che cosa ha sentito, che
cosa lo ha bloccato. Legge il diario (`diario.jsonl`) che `scripts/tester.py` scrive, e non altro.

Uso: python3 sintesi.py <cartella della partita> [...]    stampa la sintesi; la si conserva in sintesi.txt
"""
import collections
import json
import pathlib
import re
import sys


def leggi(cartella):
    righe = []
    for riga in (cartella / "diario.jsonl").read_text(encoding="utf-8").splitlines():
        try:
            righe.append(json.loads(riga))
        except json.JSONDecodeError:
            pass
    return righe


def pezzi(sentito):
    return [p.strip() for p in sentito.split(" | ") if p.strip()]


# Gli annunci di una chiusura di giornata, per specie: il capo della frase, senza i nomi e i numeri.
SPECIE = [
    (r"comincia il giorno", "giornata conclusa, comincia il giorno seguente"),
    (r"è arrivat[oa] in riga|sono arrivat[ie] in riga", "un proprio gruppo è arrivato"),
    (r"arrivat[oa] dalla patria", "una formazione è arrivata dalla patria"),
    (r"[Ff]ormazione avversaria avvistata|avvistat[oa]", "formazione avversaria avvistata"),
    (r"[Ff]ormazione avversaria non più|non è più osservat|perso di vista", "formazione avversaria persa di vista"),
    (r"Rifornimento di .* interrotto", "rifornimento interrotto"),
    (r"Rifornimento di .* ripreso", "rifornimento ripreso"),
    (r"in sosta di rifornimento", "gruppo in sosta di rifornimento"),
    (r"Occupi il quartier generale avversario", "occupi il quartier generale avversario"),
    (r"Tieni il quartier generale avversario", "tieni il quartier generale avversario: giornate alla presa"),
    (r"occupa il tuo quartier generale|Il tuo quartier generale è occupato", "l'avversario occupa il tuo quartier generale"),
    (r"non occupa più il tuo quartier generale|non più occupato", "il tuo quartier generale non è più occupato"),
    (r"[Bb]attaglia in sospeso", "battaglia in sospeso"),
    (r"Campagna conclusa", "campagna conclusa"),
    (r"Comincia l'estate|Comincia l'autunno|estate|autunno", "cambio di stagione"),
    (r"presidia in riga|presidiano in riga", "conferma del presidio"),
    (r"marcia verso|marciano verso", "conferma della marcia"),
    (r"esplora|Esplorazione", "esito dell'esplorazione"),
    (r"sosta con raccolta|raccoglie provviste", "conferma della sosta"),
    (r"agguato", "conferma dell'agguato"),
    (r"^riga \d+, casella \d+", "lettura di una casella (il fuoco)"),
    (r"^Azioni per ", "titolo del pannello"),
]


def specie(pezzo):
    for modello, nome in SPECIE:
        if re.search(modello, pezzo):
            return nome
    return "altro"


def sintesi(cartella):
    righe = leggi(cartella)
    if not righe:
        return [f"{cartella}: diario vuoto"]
    out = [f"== {cartella} ==", f"diario: {len(righe)} righe, dalle {righe[0].get('ora')} alle {righe[-1].get('ora')}"]
    finali = next((r for r in reversed(righe) if r["tipo"] == "conti_finali"), None)
    finita = any(r["tipo"] == "fine" for r in righe)
    out.append("partita finita dal tester: " + ("sì" if finita else "NO (diario interrotto)"))
    anni = sorted({r["anno"] for r in righe if isinstance(r.get("anno"), int)})
    for anno in anni:
        dell_anno = [r for r in righe if r.get("anno") == anno]
        scelta = next((r for r in dell_anno if r["tipo"] == "scelta_del_fronte"), None)
        aperta = next((r for r in dell_anno if r["tipo"] == "campagna_aperta"), None)
        if not scelta and not aperta:
            continue
        out.append("")
        out.append(f"--- anno {anno} ---")
        if scelta:
            out.append(f"fronte aperto: {scelta['fronte']} ({scelta['perche']})")
        for r in dell_anno:
            if r["tipo"] == "destinazione":
                out.append(f"in patria: {r['nome']} -> {'al fronte' if r['al_fronte'] else 'resta in patria'}; sentito: {pezzi(r['sentito'])[0] if r['sentito'] else ''}")
        if aperta:
            out.append(f"apertura: {aperta['caselle']} caselle; proprio quartier generale {aperta['proprio_quartier_generale']}, avversario {aperta['quartier_generale_avversario']}")
            out.append("  proprie formazioni: " + "; ".join(aperta["proprie"]))
            out.append("  avversarie viste all'apertura: " + ("; ".join(aperta["avversarie_viste"]) or "nessuna"))
            annuncio = next((p for p in pezzi(aperta["sentito"]) if p.startswith("Mappa ")), "")
            out.append(f"  annuncio d'apertura: {annuncio}")
        for r in dell_anno:
            if r["tipo"] == "riordino":
                out.append(f"riordino di {r['gruppo']}: {r['esito']}; sentito: {pezzi(r['sentito'])[0] if r['sentito'] else ''}")
        chiuse = [r for r in dell_anno if r["tipo"] == "giornata_chiusa"]
        giornate = [r for r in dell_anno if r["tipo"] == "giornata"]
        marce = [r for r in righe if r["tipo"] == "marcia" and giornate and giornate[0]["ora"] <= r["ora"] <= (chiuse[-1]["ora"] if chiuse else "99")]
        ordini = sum(r.get("ordini", 0) for r in chiuse)
        ultimo = max([r["giorno"] for r in giornate], default=0)
        out.append(f"giornate chiuse dal tester: {len(chiuse)} (fino al giorno {ultimo}); ordini dati: {ordini}; marce ordinate: {len(marce)}; "
                   f"giornate senza un ordine: {sum(1 for r in chiuse if not r.get('ordini'))}")
        viste = sum(1 for r in giornate if r.get("armate_avversarie_viste"))
        out.append(f"giornate con una formazione armata avversaria in vista: {viste} su {len(giornate)}; "
                   f"col proprio quartier generale occupato: {sum(1 for r in giornate if r.get('proprio_quartier_generale_occupato'))}")
        conto, esempi = collections.Counter(), {}
        for r in chiuse:
            for p in pezzi(r["sentito"]):
                s = specie(p)
                conto[s] += 1
                esempi.setdefault(s, p)
        out.append("che cosa si è sentito alle chiusure di giornata (specie, volte, un esempio):")
        for s, n in conto.most_common():
            out.append(f"  {n:4d}  {s}: «{esempi[s][:170]}»")
        non_sentite = sum(1 for r in chiuse if "non si è sentita" in r["sentito"])
        out.append(f"chiusure di cui non si è sentito l'annuncio («comincia il giorno»), lette dalla mappa: {non_sentite}")
        for r in dell_anno:
            if r["tipo"] == "battaglia_aperta":
                out.append(f"BATTAGLIA al giorno {r['giorno']}: tessere {r.get('tessere')}")
            if r["tipo"] == "resoconto_della_battaglia":
                out.append(f"  resoconto dopo {r['turni']} turni: " + " | ".join(r["pronunce"][:8]))
            if r["tipo"] == "ritorno_dalla_battaglia":
                testo = r["sentito"] if isinstance(r["sentito"], str) else " | ".join(r["sentito"])
                out.append("  al ritorno sulla mappa: " + " | ".join(p for p in pezzi(testo) if not p.startswith("riga "))[:600])
        for r in dell_anno:
            if r["tipo"] == "dichiarazione_di_conclusione":
                out.append("DICHIARAZIONE DI CONCLUSIONE: " + " | ".join(r["pronunce"]))
        notizie = [r for r in dell_anno if r["tipo"] == "notizie"]
        for r in notizie:
            dette = r["annunciate"][0][:330] if r["annunciate"] else "NON ANNUNCIATE"
            out.append(f"notizie, {r['quando']}: {dette}")
            if not r["annunciate"]:
                for riga in r["in_patria"]:
                    out.append(f"    riga in patria: {riga}")
        for r in dell_anno:
            if r["tipo"] == "inverno":
                out.append("inverno, riserve: " + ", ".join(r["riserve"]) + "; " + " ".join(r["mantenimento"]))
            if r["tipo"] in ("addestramento_mirato", "mantenimento_dell_addestramento"):
                out.append(f"{r['tipo']}: {r['scelta']} -> {pezzi(r['sentito'])[0]}")
            if r["tipo"] == "leva":
                out.append(f"leva: {r['voce']} -> {[p for p in pezzi(r['sentito']) if 'ordinat' in p or 'Non si può' in p][:1]}")
            if r["tipo"] == "primavera":
                out.append("primavera: " + r["sentito"][:520])
                out.append("  forze: " + "; ".join(r["forze"]))
    blocchi = [r for r in righe if r["tipo"] == "BLOCCO"]
    out.append("")
    out.append(f"--- BLOCCHI: {len(blocchi)} ---")
    per_specie = collections.defaultdict(list)
    for b in blocchi:
        per_specie[b["dove"]].append(b)
    for dove, elenco in per_specie.items():
        out.append(f"{len(elenco)} × {dove}")
        for b in elenco[:3]:
            resto = {k: v for k, v in b.items() if k not in ("tipo", "dove", "ora")}
            out.append(f"    {b['ora']} {json.dumps(resto, ensure_ascii=False)[:520]}")
    if finali:
        out.append("")
        out.append("--- CONTI ---")
        out.append(", ".join(f"{k} {v}" for k, v in sorted(finali.items()) if k not in ("tipo", "ora")))
    return out


if __name__ == "__main__":
    for nome in sys.argv[1:]:
        print("\n".join(sintesi(pathlib.Path(nome))))
        print()
