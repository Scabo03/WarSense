#!/usr/bin/env python3
"""Tre uguaglianze sui dati grezzi dell'incarico 35, riga per riga e campo per campo.

  1. Le tre condotte di prima (competente, prudente, mirata) sul principale di oggi contro i dati grezzi
     dell'incarico 34 (`Incarichi/34-2026-12-06-prodotti/misure/3-regola-definitiva`): devono essere le stesse
     partite. I campi aggiunti dall'incarico 35 non c'erano e non si confrontano. Dell'incarico 34 sono
     consegnati i dati grezzi del solo banco del regno; della misura della frequenza si confronta il rapporto in
     testo, colonna per colonna fino a quelle di allora.
  2. Le quattro condotte del principale di oggi (`oggi`) contro la copia di laboratorio senza opzioni
     (`oggi-con-la-condotta-in-attesa`): la copia, a varianti spente, gioca come il principale.
  3. In ogni riga di ogni variante la somma di chi ha cercato le battaglie è il numero delle battaglie.

Uso: uguaglianza.py            scrive uguaglianza.txt accanto a sé ed esce con 1 se una delle tre non regge.
"""
import gzip, json, pathlib, sys

QUI = pathlib.Path(__file__).resolve().parent
TRENTAQUATTRO = QUI.parent.parent / "34-2026-12-06-prodotti" / "misure" / "3-regola-definitiva"
NUOVI = {"cercate_dal_giocatore", "cercate_dall_avversario", "cercate_da_entrambi",
         "giornate_fronte_a_fronte", "giornate_senza_provviste"}
DI_LABORATORIO = {"atomi_in_arrivo", "atomi_in_riserva", "armata_sul_quartier_generale"}
CORSE = [("regno", "banco-del-regno"), ("regno-tattico-pari", "banco-del-regno"),
         ("frequenza", "frequenza-battaglie"), ("frequenza-tattico-pari", "frequenza-battaglie")]


def leggi(percorso):
    # Un file uguale byte per byte a quello di un'altra variante è sostituito da un rimando (alleggerisci.py).
    rimando = percorso.with_name(percorso.name + ".uguale-a")
    if not percorso.exists() and rimando.exists():
        percorso = QUI / rimando.read_text(encoding="utf-8").strip()
    apri = gzip.open if percorso.suffix == ".gz" else open
    with apri(percorso, "rt", encoding="utf-8") as f:
        return [json.loads(r) for r in f if r.strip()]


def senza(riga, campi):
    riga = {k: v for k, v in riga.items() if k not in campi}
    if isinstance(riga.get("avversari"), dict):
        riga["avversari"] = {k: v for k, v in riga["avversari"].items() if k not in DI_LABORATORIO}
    return riga


righe, regge = [], True
righe.append("# Prodotto da uguaglianza.py sui dati grezzi; «identiche» vuol dire stesso numero di righe e ogni campo uguale.")
righe.append("")
righe.append("== 1. Le tre condotte di prima, oggi, contro i dati dell'incarico 34")
for cartella, nome in CORSE:
    oggi = [r for r in leggi(QUI / "oggi" / cartella / f"{nome}.jsonl.gz") if r["condotta"] != "ingenua"]
    grezzi = TRENTAQUATTRO / cartella / f"{nome}.jsonl"
    if grezzi.exists():
        allora = leggi(grezzi)
        uguali = len(allora) == len(oggi) and all(senza(a, NUOVI) == b for a, b in zip(oggi, allora))
        righe.append(f"   {cartella}: {len(allora)} righe allora, {len(oggi)} oggi senza l'ingenua: "
                     f"{'identiche' if uguali else 'DIVERSE'}")
    else:
        # Soltanto il rapporto in testo: le righe delle tre condotte, fino all'ultima colonna di allora.
        def tabella(percorso):
            out = {}
            for riga in percorso.read_text(encoding="utf-8").splitlines():
                celle = riga.split("|")
                if len(celle) > 5 and celle[1] in ("competente", "prudente", "mirata"):
                    out[(celle[0], celle[1])] = celle
            return out
        allora = tabella(TRENTAQUATTRO / cartella / f"{nome}.txt")
        adesso = tabella(QUI / "oggi" / cartella / f"{nome}.txt")
        uguali = bool(allora) and allora.keys() == adesso.keys() and all(
            adesso[k][:len(v)] == v for k, v in allora.items())
        righe.append(f"   {cartella}: rapporto in testo, {len(allora)} righe allora e {len(adesso)} oggi per le tre "
                     f"condotte, confrontate sulle colonne di allora: {'identiche' if uguali else 'DIVERSE'}")
    regge = regge and uguali
righe.append("")
righe.append("== 2. Il principale di oggi contro la copia di laboratorio senza opzioni")
for cartella, nome in CORSE:
    oggi = leggi(QUI / "oggi" / cartella / f"{nome}.jsonl.gz")
    copia = [r for r in leggi(QUI / "oggi-con-la-condotta-in-attesa" / cartella / f"{nome}.jsonl.gz")
             if r["condotta"] != "in_attesa"]
    uguali = len(oggi) == len(copia) and all(senza(c, set()) == o for c, o in zip(copia, oggi))
    righe.append(f"   {cartella}: {len(oggi)} righe sul principale, {len(copia)} nella copia senza la condotta in "
                 f"attesa: {'identiche' if uguali else 'DIVERSE'}")
    regge = regge and uguali
righe.append("")
righe.append("== 3. In ogni riga la somma di chi ha cercato le battaglie è il numero delle battaglie")
varianti = sorted(p.name for p in QUI.iterdir() if p.is_dir() and (p / "corsa.txt").exists())
quante, storte = 0, 0
for variante in varianti:
    for cartella, nome in CORSE:
        percorso = QUI / variante / cartella / f"{nome}.jsonl.gz"
        if not percorso.exists() and not percorso.with_name(percorso.name + ".uguale-a").exists():
            continue
        for r in leggi(percorso):
            quante += 1
            if r["cercate_dal_giocatore"] + r["cercate_dall_avversario"] + r["cercate_da_entrambi"] != r["battaglie"]:
                storte += 1
righe.append(f"   {len(varianti)} varianti, {quante} righe, {storte} righe in cui la somma non torna")
regge = regge and storte == 0 and quante > 0
righe.append("")
righe.append("ESITO: " + ("le tre uguaglianze reggono" if regge else "UNA DELLE UGUAGLIANZE NON REGGE"))
(QUI / "uguaglianza.txt").write_text("\n".join(righe) + "\n", encoding="utf-8")
print("\n".join(righe))
sys.exit(0 if regge else 1)
