#!/usr/bin/env python3
"""Le tabelle delle misure dell'incarico 35, dai dati grezzi che `corri.sh` scrive.

Uso:
  tabelle.py                      tutte le varianti che trova accanto a sé: scrive tabelle.txt e confronto.txt
  tabelle.py <variante> […]       soltanto quelle, sull'uscita

Per ogni variante, per ciascuno dei due tattici e per ogni condotta del giocatore:
  - banco del regno (mille anni per condotta), per fronte e in tutto: le battaglie, le battaglie per anno, chi
    le ha cercate; le campagne vinte, perse e interrotte dall'inverno; le prese del quartier generale nelle due
    direzioni e gli annientamenti; le battaglie senza un colpo; le campagne ferme su una battaglia che non
    finisce; gli anni senza una battaglia; le giornate fronte a fronte e le giornate-gruppo senza provviste;
  - banco del regno, il quartier generale avversario all'apertura (dove i dati lo portano, cioè nella copia di
    laboratorio): le campagne aperte senza una formazione armata sul quartier generale avversario, e le prese
    del quartier generale senza una battaglia, nelle due direzioni;
  - banco del regno, la durata: per fronte, le campagne concluse prima dell'inverno e la mediana delle loro
    giornate;
  - misura della frequenza (200 partite per mappa e per condotta): le stesse cose per mappa, con la mediana
    della giornata della prima battaglia.
Ogni numero è una somma o un conto sulle righe dei dati grezzi; nessuno è calcolato altrove.
"""
import gzip, json, pathlib, sys, statistics

QUI = pathlib.Path(__file__).resolve().parent
CONDOTTE = ["competente", "prudente", "mirata", "ingenua", "in_attesa"]
TATTICI = [("di serie", ""), ("pari", "-tattico-pari")]


def leggi(percorso):
    # Un file uguale byte per byte a quello di un'altra variante è sostituito da un rimando (alleggerisci.py).
    rimando = percorso.with_name(percorso.name + ".uguale-a")
    if not percorso.exists() and rimando.exists():
        percorso = QUI / rimando.read_text(encoding="utf-8").strip()
    if not percorso.exists():
        return []
    with gzip.open(percorso, "rt", encoding="utf-8") as f:
        return [json.loads(riga) for riga in f if riga.strip()]


def colonne(righe, intestazione):
    larghezze = [max(len(str(r[i])) for r in [intestazione] + righe) for i in range(len(intestazione))]
    out = [" | ".join(str(v).ljust(larghezze[i]) for i, v in enumerate(intestazione))]
    for r in righe:
        out.append(" | ".join(str(v).rjust(larghezze[i]) if i >= 2 else str(v).ljust(larghezze[i])
                              for i, v in enumerate(r)))
    return out


def riga_regno(gruppo):
    v = lambda r: r.get("vincitore")
    conta = lambda f: sum(1 for r in gruppo if f(r))
    somma = lambda k: sum(r.get(k, 0) for r in gruppo)
    battaglie = somma("battaglie")
    return [len(gruppo), battaglie, f"{battaglie / len(gruppo):.2f}",
            somma("cercate_dal_giocatore"), somma("cercate_dall_avversario"), somma("cercate_da_entrambi"),
            conta(lambda r: v(r) == "giocatore"), conta(lambda r: v(r) == "avversario"),
            conta(lambda r: r["conclusione"] == "inverno"),
            conta(lambda r: r["conclusione"] == "presa" and v(r) == "giocatore"),
            conta(lambda r: r["conclusione"] == "presa" and v(r) == "avversario"),
            conta(lambda r: r["conclusione"] == "annientamento" and v(r) == "giocatore"),
            conta(lambda r: r["conclusione"] == "annientamento" and v(r) == "avversario"),
            somma("senza_colpi"), conta(lambda r: r["conclusione"] == "ferma"),
            conta(lambda r: r["battaglie"] == 0),
            somma("giornate_fronte_a_fronte"), somma("giornate_senza_provviste"),
            sum(1 for r in gruppo if r.get("violazioni"))]


INTESTAZIONE_REGNO = ["condotta", "fronte", "anni", "battaglie", "per anno", "cercate dal giocatore",
                      "dall'avversario", "da entrambi", "campagne vinte", "perse", "interrotte dall'inverno",
                      "prese del giocatore", "prese dell'avversario", "annientamenti del giocatore",
                      "annientamenti dell'avversario", "battaglie senza un colpo", "campagne ferme",
                      "anni senza battaglie", "giornate fronte a fronte", "giornate-gruppo senza provviste",
                      "anni con violazioni"]


def tabella_regno(righe):
    fronti = []
    for r in righe:
        if r["fronte"] not in fronti:
            fronti.append(r["fronte"])
    out = []
    for condotta in CONDOTTE:
        for fronte in sorted(fronti) + ["tutti"]:
            gruppo = [r for r in righe if r["condotta"] == condotta and fronte in ("tutti", r["fronte"])]
            if gruppo:
                out.append([condotta, fronte] + riga_regno(gruppo))
    return out


INTESTAZIONE_ANNI = ["condotta", "anno", "anni", "atomi del giocatore partiti (mediana)",
                     "atomi avversari sul fronte dalla prima giornata (mediana)", "in arrivo a campagna aperta (mediana)",
                     "in riserva alla primavera seguente (mediana)", "atomi avversari in tutto alla primavera seguente (mediana)",
                     "campagne vinte", "perse", "interrotte"]


def tabella_anni(righe):
    out = []
    mediana = lambda v: (f"{statistics.median(v):g}" if v else "-")
    for condotta in CONDOTTE:
        for anno in sorted({r["anno"] for r in righe}):
            g = [r for r in righe if r["condotta"] == condotta and r["anno"] == anno and r.get("avversari")]
            if not g:
                continue
            a = [r["avversari"] for r in g]
            out.append([condotta, anno, len(g), mediana([r["atomi_partiti"] for r in g]),
                        mediana([x["atomi_sul_fronte"] for x in a]), mediana([x.get("atomi_in_arrivo", 0) for x in a]),
                        mediana([x.get("atomi_in_riserva", 0) for x in a]),
                        mediana([sum(x["atomi_in_primavera"].values()) + x.get("atomi_in_riserva", 0) for x in a]),
                        sum(1 for r in g if r.get("vincitore") == "giocatore"),
                        sum(1 for r in g if r.get("vincitore") == "avversario"),
                        sum(1 for r in g if r["conclusione"] == "inverno")])
    return out


INTESTAZIONE_QG = ["condotta", "fronte", "campagne aperte", "senza una formazione armata sul quartier generale avversario",
                   "prese del giocatore", "di cui senza battaglie", "di queste, col quartier generale senza armata all'apertura",
                   "prese dell'avversario", "di cui senza battaglie", "anni in cui la campagna non si è potuta aprire"]


def tabella_qg(righe):
    out = []
    v = lambda r: r.get("vincitore")
    for condotta in CONDOTTE:
        g = [r for r in righe if r["condotta"] == condotta]
        if not g:
            continue
        aperte = [r for r in g if r["conclusione"] != "nessuna"]
        nota = any("armata_sul_quartier_generale" in (r.get("avversari") or {}) for r in aperte)
        senza = [r for r in aperte if nota and not r["avversari"]["armata_sul_quartier_generale"]]
        mie = [r for r in aperte if r["conclusione"] == "presa" and v(r) == "giocatore"]
        sue = [r for r in aperte if r["conclusione"] == "presa" and v(r) == "avversario"]
        out.append([condotta, "tutti", len(aperte), len(senza) if nota else "-", len(mie),
                    sum(1 for r in mie if r["battaglie"] == 0),
                    sum(1 for r in mie if r["battaglie"] == 0 and r in senza) if nota else "-",
                    len(sue), sum(1 for r in sue if r["battaglie"] == 0), len(g) - len(aperte)])
    return out


INTESTAZIONE_DURATA = ["condotta", "fronte", "campagne", "concluse prima dell'inverno",
                       "giornate delle concluse prima dell'inverno (mediana)", "giornate di campagna in tutto"]


def tabella_durata(righe):
    out = []
    for condotta in CONDOTTE:
        for fronte in sorted({r["fronte"] for r in righe}):
            g = [r for r in righe if r["condotta"] == condotta and r["fronte"] == fronte and r["conclusione"] != "nessuna"]
            if not g:
                continue
            prima = [r["giornate"] for r in g if r["conclusione"] not in ("inverno", "ferma")]
            out.append([condotta, fronte, len(g), len(prima), f"{statistics.median(prima):g}" if prima else "-",
                        sum(r["giornate"] for r in g)])
    return out


INTESTAZIONE_FREQUENZA = ["condotta", "mappa", "partite", "battaglie", "per partita", "cercate dal giocatore",
                          "dall'avversario", "da entrambi", "vinte (avversario senza armati)",
                          "perse (giocatore senza armati)", "al limite delle giornate", "ferme",
                          "battaglie senza un colpo", "partite senza battaglie", "giornate fronte a fronte",
                          "giornate-gruppo senza provviste", "partite con violazioni",
                          "giornata della prima battaglia (mediana)"]


def tabella_frequenza(righe):
    out = []
    for condotta in CONDOTTE:
        for mappa in sorted({r["formato"] for r in righe}):
            g = [r for r in righe if r["condotta"] == condotta and r["formato"] == mappa]
            if not g:
                continue
            somma = lambda k: sum(r.get(k, 0) for r in g)
            fine = lambda f: sum(1 for r in g if r["fine"] == f)
            out.append([condotta, mappa, len(g), somma("battaglie"), f"{somma('battaglie') / len(g):.2f}",
                        somma("cercate_dal_giocatore"), somma("cercate_dall_avversario"), somma("cercate_da_entrambi"),
                        fine("avversario_senza_armati"), fine("giocatore_senza_armati"), fine("limite"), fine("ferma"),
                        somma("senza_colpi"), sum(1 for r in g if r["battaglie"] == 0),
                        somma("giornate_fronte_a_fronte"), somma("giornate_senza_provviste"),
                        sum(1 for r in g if r.get("violazioni")),
                        (lambda w: f"{statistics.median(w):g}" if w else "-")(
                            [r["prima_battaglia"] for r in g if r.get("prima_battaglia")])])
    return out


def variante(nome):
    cartella = QUI / nome
    out = [f"##### {nome}", (cartella / "corsa.txt").read_text(encoding="utf-8").strip() if (cartella / "corsa.txt").exists() else ""]
    sintesi = []
    for tattico, suffisso in TATTICI:
        regno = leggi(cartella / f"regno{suffisso}" / "banco-del-regno.jsonl.gz")
        frequenza = leggi(cartella / f"frequenza{suffisso}" / "frequenza-battaglie.jsonl.gz")
        if regno:
            out += ["", f"== {nome} / banco del regno / tattico {tattico} (dati: {nome}/regno{suffisso}/banco-del-regno.jsonl.gz)"]
            tabella = tabella_regno(regno)
            out += colonne(tabella, INTESTAZIONE_REGNO)
            for r in tabella:
                if r[1] == "tutti":
                    sintesi.append([nome, tattico] + [r[0]] + r[2:])
            out += ["", f"== {nome} / banco del regno / tattico {tattico} / l'avversario anno per anno"]
            out += colonne(tabella_anni(regno), INTESTAZIONE_ANNI)
            out += ["", f"== {nome} / banco del regno / tattico {tattico} / il quartier generale avversario all'apertura, e le prese senza battaglia"]
            out += colonne(tabella_qg(regno), INTESTAZIONE_QG)
            out += ["", f"== {nome} / banco del regno / tattico {tattico} / la durata delle campagne"]
            out += colonne(tabella_durata(regno), INTESTAZIONE_DURATA)
        if frequenza:
            out += ["", f"== {nome} / misura della frequenza / tattico {tattico} (dati: {nome}/frequenza{suffisso}/frequenza-battaglie.jsonl.gz)"]
            out += colonne(tabella_frequenza(frequenza), INTESTAZIONE_FREQUENZA)
    return out, sintesi


def main():
    nomi = sys.argv[1:] or sorted(p.name for p in QUI.iterdir() if p.is_dir() and (p / "corsa.txt").exists())
    tutto, sintesi = [], []
    for nome in nomi:
        righe, s = variante(nome)
        tutto += righe + [""]
        sintesi += s
    testo = "\n".join(tutto) + "\n"
    if sys.argv[1:]:
        sys.stdout.write(testo)
        return
    (QUI / "tabelle.txt").write_text(testo, encoding="utf-8")
    intestazione = ["variante", "tattico", "condotta"] + INTESTAZIONE_REGNO[2:]
    righe = ["# Il confronto fra le varianti: banco del regno, tutti i fronti, mille anni per condotta.",
             "# Prodotto da tabelle.py dai dati grezzi di ciascuna variante; le tabelle per fronte sono in tabelle.txt.", ""]
    righe += colonne(sintesi, intestazione)
    (QUI / "confronto.txt").write_text("\n".join(righe) + "\n", encoding="utf-8")
    print(f"scritte tabelle.txt ({len(tutto)} righe) e confronto.txt ({len(sintesi)} righe) per {len(nomi)} varianti")


if __name__ == "__main__":
    main()
