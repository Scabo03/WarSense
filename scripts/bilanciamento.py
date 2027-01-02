#!/usr/bin/env python3
"""IL BILANCIAMENTO, in uno strumento solo (incarico 36).

Fa correre i giocatori simulati sul gioco com'è nel repo, e dai dati grezzi ricava il rapporto di
bilanciamento e il confronto con la linea di base.

  scripts/bilanciamento.py confronta            il comando di ogni incarico: corre il piano di base sul codice di
                                                adesso e dice che cosa è cambiato rispetto alla linea di base
  scripts/bilanciamento.py corri                corre il piano e scrive dati grezzi, metriche e rapporto
  scripts/bilanciamento.py rapporto <cartella>  rifà metriche e rapporto dai dati grezzi di una cartella
  scripts/bilanciamento.py base                 corre il piano e ne fa la linea di base nuova
  scripts/bilanciamento.py rileggi [cartella]   rifiuta la linea di base i cui dati grezzi non rifanno le sue metriche
  scripts/bilanciamento.py ritrova              la prova che il sistema ritrova da solo i difetti noti
  scripts/bilanciamento.py specchio [campagne]  lo specchio: i fronti a forze pari e a condotta pari

Opzioni: --piano <file> (predefinito Bilanciamento/piano.json), --profili <file> (Bilanciamento/profili.json),
--uscita <cartella> (predefinita Bilanciamento/ultima-corsa, che git ignora), --senza-compilare.

Come è fatto. Il motore delle corse è in Swift, dentro il pacchetto del gioco (`Codice/Sources/Verifica/
Bilanciamento/`, comando `StrumentoVerifica --corse`): gioca col Motore vero, per i comandi che il gioco dà a
chi gioca, e scrive UN formato di dati grezzi, una riga JSON per anno di ogni corsa. Tutto il resto — le
grandezze, le tabelle, il confronto — sta qui, e legge soltanto quelle righe, a flusso; compresse, le stesse righe
stanno a colonne (`in_colonne`). Le corse sono riproducibili:
stesso codice, stessi profili, stesso piano, stesse righe byte per byte.

I file: `Bilanciamento/profili.json` (i giocatori simulati), `Bilanciamento/piano.json` (quali profili, quanti
semi, quanti anni, quali bivi), `Bilanciamento/difetti-noti.json` (i difetti che il sistema deve ritrovare),
`Bilanciamento/linea-di-base/` (le metriche e il rapporto con cui ogni corsa si confronta).
"""
import argparse
import collections
import concurrent.futures
import gzip
import hashlib
import itertools
import json
import os
import pathlib
import random
import re
import resource
import subprocess
import sys
import time

RADICE = pathlib.Path(__file__).resolve().parent.parent
BILANCIAMENTO = RADICE / "Bilanciamento"
CODICE = RADICE / "Codice"
# I prodotti di compilazione dello strumento stanno in una cartella propria dentro `Codice/.build`, perché una
# corsa del bilanciamento non contenda la compilazione al collaudo che gira nello stesso momento.
COMPILAZIONE = CODICE / ".build" / "bilanciamento"
STRUMENTO = COMPILAZIONE / "release" / "StrumentoVerifica"
GIOCATORE, AVVERSARIO = "giocatore", "avversario"
# Il fronte della patria (incarico 43; RDA-261): non è un territorio, e ha le sue grandezze.
PATRIA = "patria"
# Una campagna «d'attesa»: finita con l'inverno, senza una battaglia, con un gruppo armato del giocatore rimasto
# accanto al quartier generale avversario per almeno queste chiusure di giornata.
GIORNATE_D_ATTESA = 30
# Le giornate vuote di fila che chi difende può chiudere senza che il gioco gli stia facendo perdere tempo (S41a; incarico 44).
GIORNATE_VUOTE_TOLLERATE = 7


# ------------------------------------------------------------------ lo strumento

def esegui(comando, cwd=None):
    return subprocess.run(comando, cwd=cwd, capture_output=True, text=True)


def compila():
    t0 = time.time()
    esito = esegui(["swift", "build", "-c", "release", "--product", "StrumentoVerifica",
                    "--scratch-path", str(COMPILAZIONE)], cwd=CODICE)
    if esito.returncode != 0:
        sys.stderr.write(esito.stdout[-4000:] + esito.stderr[-4000:])
        sys.exit("bilanciamento: lo strumento non compila")
    return time.time() - t0


def commit():
    c = esegui(["git", "rev-parse", "--short", "HEAD"], cwd=RADICE).stdout.strip()
    sporco = esegui(["git", "status", "--porcelain", "--", "Codice/Sources", "Bilanciamento/profili.json",
                     "Bilanciamento/piano.json"], cwd=RADICE).stdout.strip()
    return c + ("+modifiche" if sporco else "")


def corri(piano, profili, uscita):
    uscita.mkdir(parents=True, exist_ok=True)
    for vecchio in ("corse.jsonl", "corse.jsonl.gz"):
        (uscita / vecchio).unlink(missing_ok=True)
    t0 = time.time()
    esito = esegui([str(STRUMENTO), "--corse", "--profili", str(profili), "--piano", str(piano),
                    "--uscita", str(uscita)], cwd=CODICE)
    sys.stdout.write(esito.stdout)
    if esito.returncode != 0:
        sys.stderr.write(esito.stderr[-4000:])
        sys.exit("bilanciamento: le corse non sono arrivate in fondo")
    return time.time() - t0


# ------------------------------------------------------------------ i dati grezzi, a flusso
#
# Il motore delle corse scrive una riga per anno (`corse.jsonl`). La linea di base ne ha mezzo milione: lette tutte
# insieme chiedevano otto gigabyte, e chi verifica dal repo ne ha sei (incarico 43). Qui passano A BLOCCHI di corse
# intere: ogni blocco lo lavora un processo, che ne ricava le somme (`Raccolta`) e, se si sta comprimendo, il blocco
# scritto A COLONNE; in memoria restano i soli blocchi in lavorazione e le somme.

# Quanti anni al più in un blocco: un blocco finisce alla prima corsa che lo passa, sicché nessuna corsa sta in due.
ANNI_PER_BLOCCO = 4000
# Un file della linea di base non passa questo peso (GitHub consiglia di non passare i 50 MB): lo rifiuta `traguardi`.
PESO_MASSIMO_DEI_DATI_GREZZI = 50_000_000
# I MB che rileggere la linea di base può chiedere, fra tutti i processi: chi verifica dal repo ne ha seimila.
MEMORIA_MASSIMA = 2000


def in_colonne(valori):
    """Un elenco di valori JSON scritto a colonne, senza perdere nulla: degli oggetti ogni campo col suo elenco di
    valori — e, se non tutti lo hanno, chi lo ha —; degli elenchi le lunghezze e i valori di seguito. I valori simili
    stanno accanto, e il file compresso pesa poco più di un terzo."""
    if valori and all(type(x) is dict for x in valori):
        campi = {}
        for k in sorted({k for x in valori for k in x}):
            chi = "".join("1" if k in x else "0" for x in valori)
            colonna = in_colonne([x[k] for x in valori if k in x])
            campi[k] = colonna if "0" not in chi else {"chi": chi, "valori": colonna}
        return {"quanti": len(valori), "campi": campi}
    if valori and all(type(x) is list for x in valori):
        return {"lunghezze": [len(x) for x in valori], "valori": in_colonne([y for x in valori for y in x])}
    return valori


def dalle_colonne(colonna):
    """L'inverso di `in_colonne`."""
    if type(colonna) is list:
        return colonna
    if "lunghezze" in colonna:
        di_seguito, esito, i = dalle_colonne(colonna["valori"]), [], 0
        for n in colonna["lunghezze"]:
            esito.append(di_seguito[i:i + n])
            i += n
        return esito
    esito = [{} for _ in range(colonna["quanti"])]
    for k, c in colonna["campi"].items():
        if type(c) is dict and "chi" in c:
            valori = iter(dalle_colonne(c["valori"]))
            for x, ce in zip(esito, c["chi"]):
                if ce == "1":
                    x[k] = next(valori)
        else:
            for x, v in zip(esito, dalle_colonne(c)):
                x[k] = v
    return esito


def file_delle_corse(cartella):
    file = cartella / "corse.jsonl"
    return file if file.exists() else cartella / "corse.jsonl.gz"


def righe_delle_corse(file):
    with (gzip.open if file.suffix == ".gz" else open)(file, "rt", encoding="utf-8") as f:
        yield from f


def blocchi(righe):
    """I blocchi di corse intere, come testo: una riga già a colonne è un blocco; le righe d'un anno si raccolgono."""
    # Gli anni di una corsa stanno di seguito e crescono: dove l'anno non cresce comincia un'altra corsa.
    quale_anno = re.compile(r'"anno":(\d+)')
    raccolte, ultimo = [], 0
    for riga in righe:
        if riga.startswith('{"tipo":"blocco"'):
            yield [riga]
            continue
        questo = int(quale_anno.search(riga).group(1))
        if len(raccolte) >= ANNI_PER_BLOCCO and questo <= ultimo:
            yield raccolte
            raccolte = []
        raccolte.append(riga)
        ultimo = questo
    if raccolte:
        yield raccolte


def anni_del_blocco(righe):
    if righe[0].startswith('{"tipo":"blocco"'):
        return dalle_colonne(json.loads(righe[0])["anni"])
    return [a for a in map(json.loads, righe) if a.get("tipo") == "anno"]


def lavora_blocco(righe, comprimi):
    """Il lavoro di un processo: le somme di un blocco e, se si comprime, il blocco a colonne già compresso."""
    anni = anni_del_blocco(righe)
    compresso = None
    if comprimi:
        # Le notizie si misurano sul tronco: nelle righe dei bivi nessuna grandezza le legge (incarico 41).
        snelli = [{k: v for k, v in a.items() if k != "notizie"} if a.get("bivio") else a for a in anni]
        testo = '{"tipo":"blocco","anni":' + json.dumps(in_colonne(snelli), ensure_ascii=False, separators=(",", ":")) + "}\n"
        # Un membro gzip per blocco: messi di seguito sono un file gzip solo. `mtime=0`: stesso contenuto, stessi byte.
        compresso = gzip.compress(testo.encode("utf-8"), 9, mtime=0)
    return Raccolte().aggiungi(anni), compresso


def processi():
    """Quanti processi leggono insieme: pochi, perché la memoria di tutti stia larga sotto i due gigabyte."""
    return max(1, min(int(os.environ.get("WARSENSE_PROCESSORI") or 6), 6, os.cpu_count() or 1))


def memoria_usata():
    """Quanti MB ha chiesto al più la lettura: il massimo di questo processo, più quello del più grande dei processi
    che leggono, contato per tutti. È una stima per eccesso."""
    unita = 1 if sys.platform == "darwin" else 1024
    proprio = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss * unita
    di_uno = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss * unita
    return round((proprio + processi() * di_uno) / 1e6)


def raccogli(cartella, comprimi=False):
    """L'intestazione e le somme dei dati grezzi di una cartella, letti a flusso. Con `comprimi` scrive accanto
    `corse.jsonl.gz`, a colonne, e toglie le righe da cui viene: è il file che, per la linea di base, si versiona
    (incarico 37), e da cui `rapporto` rifà metriche e rapporto senza il Motore."""
    file = file_delle_corse(cartella)
    righe = righe_delle_corse(file)
    prima = next(righe)
    intestazione = json.loads(prima)
    tutte = Raccolte()
    nuovo = cartella / "corse.jsonl.gz.nuovo"
    uscita = open(nuovo, "wb") if comprimi else None
    if uscita:
        uscita.write(gzip.compress(prima.encode("utf-8"), 9, mtime=0))
    quanti = processi()
    with concurrent.futures.ProcessPoolExecutor(quanti) as gruppo:
        in_corso = collections.deque()

        def ritira():
            # In ordine: i rami di un bivio stanno nel rapporto nell'ordine in cui compaiono nei dati grezzi.
            somme, compresso = in_corso.popleft().result()
            tutte.unisci(somme)
            if uscita:
                uscita.write(compresso)
        for blocco in blocchi(righe):
            in_corso.append(gruppo.submit(lavora_blocco, blocco, comprimi))
            if len(in_corso) > 2 * quanti:
                ritira()
        while in_corso:
            ritira()
    if intestazione.get("corse") not in (None, tutte.corse):
        sys.exit(f"bilanciamento: i dati grezzi hanno {tutte.corse} corse, e l'intestazione ne dichiara {intestazione['corse']}")
    if uscita:
        uscita.close()
        nuovo.replace(cartella / "corse.jsonl.gz")
        (cartella / "corse.jsonl").unlink(missing_ok=True)
        comprimi_lo_specchio(cartella)
    return intestazione, tutte


def comprimi_lo_specchio(cartella):
    file = cartella / "specchio.jsonl"
    if file.exists():
        (cartella / "specchio.jsonl.gz").write_bytes(gzip.compress(file.read_bytes(), 9, mtime=0))
        file.unlink()


# ------------------------------------------------------------------ le grandezze

def mediana(conti):
    """La mediana di un insieme di valori dato coi loro conti (valore → quante volte): quella di `statistics.median`."""
    quanti = sum(conti.values())
    if not quanti:
        return None
    sotto, visti = None, 0
    for valore in sorted(conti):
        visti += conti[valore]
        if sotto is None and visti > (quanti - 1) // 2:
            sotto = valore
        if visti > quanti // 2:
            return sotto if quanti % 2 else (sotto + valore) / 2


def quota(parte, tutto):
    """Per cento, con un decimale; nulla se non c'è di che dividere."""
    return round(100 * parte / tutto, 1) if tutto else None


def media(somma, quanti):
    return round(somma / quanti, 2) if quanti else None


def fronti_di(a):
    """I fronti di un anno. Dal formato 2 (incarico 38) l'anno li porta tutti; per le righe di prima il fronte
    dell'anno è uno, quello della sola campagna."""
    if a.get("fronti") is not None:
        return a["fronti"]
    if not a.get("campagna"):
        return []
    c = a["campagna"]
    preso = c.get("vincitore") == GIOCATORE and c["conclusione"] in ("presa", "annientamento")
    return [dict(territorio=a.get("fronte"), attaccante=GIOCATORE, apertura=1, chiusura=c["giornate"],
                 forze_proprie=a["forze_partite"], forze_avversarie=a["forze_avversarie_sul_fronte"],
                 riserva_accorsa=a.get("riserva_avversaria"), chiamate=0, senza_difesa=False,
                 territorio_esito="preso" if preso else "non_preso", campagna=c)]


def durata(f):
    """Le giornate che un fronte è durato: da quella con cui si è aperto a quella in cui si è concluso."""
    return f["chiusura"] - f["apertura"] + 1


def chiave_della_corsa(a):
    return (a["profilo"], a["seme"], a.get("bivio"), a.get("ramo"))


class Raccolta:
    """Le SOMME di un insieme di corse: ciò da cui `misure` ricava le grandezze (incarico 43). `quanti` sono conti e
    somme di interi; `valori` tiene, per ogni grandezza di cui serve la mediana, quante volte compare ciascun valore.
    Due raccolte si uniscono sommandole: l'ordine non conta, e chi legge a blocchi ottiene gli stessi numeri di chi
    leggeva tutto insieme."""

    def __init__(self):
        self.quanti = collections.Counter()
        self.valori = collections.defaultdict(collections.Counter)

    def unisci(self, altra):
        self.quanti.update(altra.quanti)
        for nome, conti in altra.valori.items():
            self.valori[nome].update(conti)
        return self

    def corsa(self, corsa, territorio=None):
        """Aggiunge gli anni di UNA corsa. Con `territorio`, le grandezze delle campagne sono dei soli fronti su quel
        territorio, e quelle dei regni degli anni in cui vi si è combattuto."""
        anni = []
        for a in corsa:
            fronti = fronti_di(a)
            if territorio is not None:
                fronti = [f for f in fronti if f["territorio"] == territorio]
                if not fronti:
                    continue
            anni.append((a, fronti))
        if not anni:
            return
        n, v = self.quanti, self.valori
        n["corse"] += 1
        # Dall'incarico 42 i regni vengono uno dopo l'altro, e una corsa lunga ne può vincere più d'uno.
        vinto = {(a.get("regni_vinti_dopo") or 1): a["anno"] for a, _ in anni if a.get("regno_vinto")}
        for a, _ in anni:
            if a.get("regno_vinto") and (a.get("regni_vinti_dopo") or 1) == 1:
                v["anno_del_regno_vinto"][a["anno"]] += 1
        if 2 in vinto:
            v["anno_del_secondo_regno_vinto"][vinto[2]] += 1
            if 1 in vinto:
                v["anni_contro_il_secondo_regno"][vinto[2] - vinto[1]] += 1
        if 3 in vinto:
            # IL REGNO LONTANO (incarico 43; RDA-262): il terzo della fila, e con lui la partita compiuta.
            v["anno_del_terzo_regno_vinto"][vinto[3]] += 1
            if 2 in vinto:
                v["anni_contro_il_terzo_regno"][vinto[3] - vinto[2]] += 1
        ultimo = max((a for a, _ in anni), key=lambda a: a["anno"])
        della_fase = [a["anno"] for a, _ in anni if a.get("fase_antica")]
        if della_fase:
            v["anno_del_passaggio"][min(della_fase)] += 1
            v["passaggio_a_quale_punto"][round(100 * min(della_fase) / ultimo["anno"])] += 1
        v["forze_proprie_dopo"][ultimo["forze_proprie_dopo"]["misura"]] += 1
        v["forze_avversarie_dopo"][ultimo["forze_avversarie_dopo"]["misura"]] += 1
        v["unita_proprie_dopo"][ultimo["forze_proprie_dopo"]["unita"]] += 1
        v["unita_avversarie_dopo"][ultimo["forze_avversarie_dopo"]["unita"]] += 1
        v["acquisizioni"][ultimo.get("acquisizioni", 0)] += 1
        v["acquisizioni_avversarie"][ultimo.get("acquisizioni_avversarie", 0)] += 1
        for chiave in ("territori_dopo", "rendita", "rendita_avversaria"):
            if ultimo.get(chiave) is not None:
                v["ultimo_" + chiave][ultimo[chiave]] += 1
        for a, fronti in anni:
            self.anno(a, fronti, col_secondo=vinto.get(1, a["anno"]) < a["anno"] <= vinto.get(2, a["anno"]),
                      col_terzo=a["anno"] > vinto.get(2, a["anno"]))

    def anno(self, a, fronti, col_secondo, col_terzo):
        n, v = self.quanti, self.valori
        veri = [f for f in fronti if not f.get("senza_difesa")]
        battaglie = sum(len(f["campagna"]["battaglie"]) for f in fronti)
        n["anni"] += 1
        n["anni_senza_campagna"] += not veri
        n["battaglie_dell_anno"] += battaglie
        n["anni_senza_battaglie"] += not battaglie
        # I due regni.
        n["anni_con_scioglimenti"] += a["sciolti"] > 0
        n["misura_sciolta"] += a["misura_sciolta"]
        n["anni_con_scioglimenti_avversari"] += a["sciolti_avversari"] > 0
        n["misura_sciolta_avversaria"] += a["misura_sciolta_avversaria"]
        n["misura_reclutata"] += a["misura_reclutata"]
        v["mantenimento"][a["mantenimento"]] += 1
        if a["anno"] == 1:
            v["forze_proprie_al_primo_anno"][a["forze_proprie"]["misura"]] += 1
            v["forze_avversarie_al_primo_anno"][a["forze_avversarie"]["misura"]] += 1
        if fronti:
            v["riserva_avversaria"][(a.get("riserva_avversaria") or {}).get("misura", 0)] += 1
        n["fronti"] += len(fronti)
        n["anni_con_due_fronti"] += len(fronti) >= 2
        n["anni_senza_fronti"] += not fronti
        v["giornate_di_guerra"][a["giornate_di_guerra"] if a.get("giornate_di_guerra") is not None
                                else max([f["chiusura"] for f in fronti_di(a)], default=0)] += 1
        n["anni_con_violazioni"] += bool(a["violazioni"])
        if a.get("fronte_davvero_piu_debole") is not None:
            n["scelte_del_fronte"] += 1
            n["scelte_del_piu_debole"] += bool(a["fronte_davvero_piu_debole"])
        if col_secondo:
            n["anni_col_secondo_regno"] += 1
            n["attacchi_del_secondo_regno"] += sum(1 for f in fronti if f["attaccante"] == AVVERSARIO)
        if col_terzo:
            n["anni_col_terzo_regno"] += 1
            n["attacchi_del_terzo_regno"] += sum(1 for f in fronti if f["attaccante"] == AVVERSARIO)
        # L'ANNO DELLE SOLE RECLUTE (incarico 39; RDA-224): chi ha perduto l'esercito ha in armi soltanto ciò che ha
        # reclutato d'inverno. Dalla build 39 può aprire il fronte; il profilo dice se lo fa (`sole_reclute`).
        if a.get("sole_reclute"):
            n["anni_delle_sole_reclute"] += 1
            if a["sole_reclute"] == "apre":
                n["anni_delle_sole_reclute_con_un_fronte"] += 1
                for f in veri:
                    if f["attaccante"] == GIOCATORE:
                        n["fronti_delle_sole_reclute"] += 1
                        n["fronti_delle_sole_reclute_vinti"] += f["campagna"].get("vincitore") == GIOCATORE
                        n["fronti_delle_sole_reclute_perduti"] += f["campagna"].get("vincitore") == AVVERSARIO
        for f in fronti:
            self.fronte(f)

    def fronte(self, f):
        n, v = self.quanti, self.valori
        attacco, difesa = f["attaccante"] == GIOCATORE, f["attaccante"] == AVVERSARIO
        n["fronti_aperti_dal_giocatore"] += attacco
        n["territori_presi"] += f["territorio_esito"] == "preso"
        n["chiamate"] += f.get("chiamate", 0)
        if f.get("senza_difesa"):
            # Il territorio preso senza difesa non è una campagna.
            n["territori_presi_senza_difesa"] += 1
            return
        c = f["campagna"]
        misure_della_campagna, conclusione, vincitore = c["misure"], c["conclusione"], c.get("vincitore")
        n["campagne"] += 1
        n["conclusa_" + conclusione] += 1
        # Come finiscono. Il richiamo è del giocatore, che si ritira, oppure — dall'incarico 40 — del governo
        # avversario che ritira un contrattacco battuto: quello è un fronte vinto da chi difende, e sta fra le vinte.
        if vincitore in (GIOCATORE, AVVERSARIO):
            n["vince_" + vincitore] += 1
            n[f"vince_{vincitore}_per_{conclusione}"] += 1
        v["giornate"][durata(f)] += 1
        if conclusione in ("presa", "annientamento") or (conclusione == "richiamo" and vincitore == GIOCATORE):
            v["giornate_delle_decise"][durata(f)] += 1
            # Quante battaglie ci sono volute (incarico 44): una guerra che si decide al primo scontro è una corsa.
            n["decise"] += 1
            n["decise_da_una_battaglia"] += len(c["battaglie"]) <= 1
            n["battaglie_delle_decise"] += len(c["battaglie"])
        for k, valore in misure_della_campagna.items():
            n["misura_" + k] += valore
        # L'allarme in casa (incarico 44): il quartier generale scoperto con una formazione armata avversaria che si vede
        # arrivare. Sventato se la campagna non si chiude con la sua presa.
        if misure_della_campagna.get("allarme_in_casa"):
            n["allarmi"] += 1
            n["allarmi_sventati"] += not (conclusione == "presa" and vincitore == AVVERSARIO)
        # Una campagna «d'attesa»: finita con l'inverno, senza una battaglia, accanto al quartier generale avversario
        # per almeno GIORNATE_D_ATTESA chiusure. Un'ATTESA è «senza battaglia» se finisce con l'inverno e da quando
        # comincia non nasce più una battaglia: è il difetto di chi aspetta e non combatte (S32c).
        if misure_della_campagna.get("giornate_accanto_al_quartier_generale_avversario", 0) >= GIORNATE_D_ATTESA:
            n["attese"] += 1
            if conclusione == "inverno":
                n["attese_con_l_inverno"] += 1
                n["campagne_d_attesa"] += not c["battaglie"]
                dal = misure_della_campagna.get("prima_giornata_accanto_al_quartier_generale_avversario", 0)
                n["attese_senza_battaglia"] += not any(b.get("giorno", 0) > dal for b in c["battaglie"])
        for b in c["battaglie"]:
            self.battaglia(b)

        def con(chiave):
            return (misure_della_campagna.get(chiave) or 0) > 0
        proprie, avversarie = f["forze_proprie"]["misura"], f["forze_avversarie"]["misura"]
        if attacco:
            # Il rapporto di forze sul fronte: ciò che parte contro ciò che l'avversario vi ha E vi fa accorrere — il
            # presidio più la riserva che il suo governo chiama (incarico 37). Il solo presidio resta accanto.
            contro = avversarie + (f.get("riserva_accorsa") or {}).get("misura", 0)
            if contro > 0:
                v["rapporto_di_forze"][round(proprie / contro, 2)] += 1
            if avversarie > 0:
                v["rapporto_col_solo_presidio"][round(proprie / avversarie, 2)] += 1
            if con("fortezza_avversaria"):
                n["assedi"] += 1
                n["assedi_con_la_fortezza_presa"] += con("fortezza_presa")
                n["assedi_vinti"] += vincitore == GIOCATORE
                n["assedi_con_una_sortita"] += con("sortite_della_guarnigione")
        if difesa:
            # S41a (incarico 44): su un fronte che l'avversario ha aperto, le giornate di fila in cui non accade nulla.
            vuote = misure_della_campagna.get("giornate_vuote_di_fila") or 0
            n["fronti_dell_avversario"] += 1
            n["fronti_dell_avversario_vuoti"] += vuote > GIORNATE_VUOTE_TOLLERATE
            v["giornate_vuote_di_fila"][vuote] += 1
        if difesa and f["territorio"] == PATRIA:
            n["attacchi_alla_patria"] += 1
            n["attacchi_alla_patria_respinti"] += f["territorio_esito"] == "tenuto"
            n["attacchi_alla_patria_senza_difensori"] += f["forze_proprie"]["unita"] == 0
        elif difesa:
            tenuto = f["territorio_esito"] == "tenuto"
            n["difese"] += 1
            n["difese_tenute"] += tenuto
            n["difese_senza_difensori"] += f["forze_proprie"]["unita"] == 0
            if avversarie > 0:
                v["rapporto_nel_contrattacco"][round(proprie / avversarie, 2)] += 1
            # IL FRONTE DI DIFESA VUOTO (S37h): fra i contrattacchi in cui chi difende ha vinto almeno una battaglia,
            # quelli rimasti aperti fino all'inverno; e quante giornate passano dall'ultima battaglia alla conclusione.
            if any(b.get("sconfitto") == AVVERSARIO for b in c["battaglie"]):
                n["difese_con_una_battaglia_vinta"] += 1
                n["difese_vinte_e_aperte"] += conclusione == "inverno"
                n["giornate_dopo_l_ultima_battaglia"] += c["giornate"] - max(b["giorno"] for b in c["battaglie"])
            con_o_senza = "con" if con("fortezza_propria") else "senza"
            n[f"difese_{con_o_senza}_fortezza"] += 1
            n[f"difese_{con_o_senza}_fortezza_tenute"] += tenuto

    def battaglia(self, b):
        n, v = self.quanti, self.valori
        n["battaglie"] += 1
        n["battaglie_cercate_" + b["cercata"]] += 1
        if b.get("sul_quartier_generale_di"):
            n["battaglie_sul_quartier_generale_" + b["sul_quartier_generale_di"]] += 1
        if not b["conclusa"]:
            n["battaglie_non_concluse"] += 1
            return
        sconfitto = b.get("sconfitto")
        n["concluse"] += 1
        # Chi scende col doppio degli uomini (fra 1,8 e 2,2 volte), chiunque sia, e quante volte vince (incarico 44).
        forze = {GIOCATORE: b["forze_giocatore"], AVVERSARIO: b["forze_avversario"]}
        for forte, debole in ((GIOCATORE, AVVERSARIO), (AVVERSARIO, GIOCATORE)):
            if 1.8 * forze[debole] <= forze[forte] <= 2.2 * forze[debole]:
                n["col_doppio"] += 1
                n["col_doppio_vinte"] += sconfitto == debole
        n["concluse_vinte"] += sconfitto == AVVERSARIO
        n["senza_un_colpo"] += bool(b["senza_colpi"])
        n["per_stallo"] += bool(b["per_stallo"])
        v["giri"][b["giri"]] += 1
        n["perdite_giocatore"] += b["perdite_giocatore"]
        n["perdite_avversario"] += b["perdite_avversario"]
        # LA PRIVAZIONE IN BATTAGLIA (01 §5.7, §5.8; incarico 39; RDA-226): le battaglie in cui una sola delle due
        # parti è scesa senza provviste, contro quelle in cui tutte e due erano rifornite.
        affamati = ((b.get("privazione_" + GIOCATORE) or 0) > 0, (b.get("privazione_" + AVVERSARIO) or 0) > 0)
        genere = {(True, False): "affamato", (False, False): "rifornite", (False, True): "contro_affamato"}.get(affamati)
        if genere:
            n["privazione_" + genere] += 1
            if sconfitto in (GIOCATORE, AVVERSARIO):
                n[f"privazione_{genere}_sconfitto_{sconfitto}"] += 1


class DellAnno:
    """La crescita delle forze dei due regni in un anno della corsa: una riga della tabella «anno per anno»."""

    def __init__(self):
        self.quanti, self.valori = collections.Counter(), collections.defaultdict(collections.Counter)

    unisci = Raccolta.unisci

    def aggiungi(self, a):
        n, v = self.quanti, self.valori
        n["corse"] += 1
        for chi in ("forze_proprie", "forze_avversarie"):
            v[chi][a[chi]["misura"]] += 1
            v["unita_di_" + chi][a[chi]["unita"]] += 1
        for chiave in ("territori", "giornate_di_guerra"):
            if a.get(chiave) is not None:
                v[chiave][a[chiave]] += 1
        for f in fronti_di(a):
            if f.get("senza_difesa"):
                continue
            c = f["campagna"]
            n["campagne"] += 1
            n["vinte"] += c.get("vincitore") == GIOCATORE
            n["perse"] += c.get("vincitore") == AVVERSARIO and c["conclusione"] != "richiamo"
            n["battaglie"] += len(c["battaglie"])
            if f["attaccante"] == GIOCATORE:
                v["sul_fronte"][f["forze_avversarie"]["misura"]] += 1


class DelleNotizie:
    """Quanto le notizie di un arrivo dicono il vero."""

    def __init__(self):
        self.quanti, self.valori = collections.Counter(), {}

    unisci = Raccolta.unisci

    def aggiungi(self, notizia):
        n = self.quanti
        n["notizie"] += 1
        n["contengono_il_vero"] += notizia["minimo"] <= notizia["vero"] <= notizia["massimo"]
        n["ampiezza"] += notizia["massimo"] - notizia["minimo"]
        n["scarto"] += abs((notizia["minimo"] + notizia["massimo"]) / 2 - notizia["vero"])
        n["livello"] += notizia["livello"]


class Raccolte:
    """Tutte le somme di una corsa del piano, per chiave: il profilo nel tronco, e dentro il profilo i fronti, gli anni
    e gli arrivi delle notizie; il bivio, il profilo e il ramo. Le chiavi restano nell'ordine in cui compaiono."""

    def __init__(self):
        self.per_chiave, self.anni, self.corse = {}, 0, 0

    def di(self, *chiave, genere=Raccolta):
        if chiave not in self.per_chiave:
            self.per_chiave[chiave] = genere()
        return self.per_chiave[chiave]

    def con(self, *inizio):
        """Le raccolte la cui chiave comincia così, con ciò che resta della chiave."""
        return [(k[len(inizio):], r) for k, r in self.per_chiave.items() if k[:len(inizio)] == inizio]

    def aggiungi(self, anni):
        corse = {}
        for a in anni:
            corse.setdefault(chiave_della_corsa(a), []).append(a)
        self.anni += len(anni)
        self.corse += len(corse)
        for (profilo, _, bivio, ramo), corsa in corse.items():
            if bivio:
                self.di("bivio", bivio, profilo, ramo).corsa(corsa)
                continue
            self.di("profilo", profilo).corsa(corsa)
            for fronte in {f["territorio"] for a in corsa for f in fronti_di(a) if f.get("territorio")}:
                self.di("fronte", profilo, fronte).corsa(corsa, territorio=fronte)
            for a in corsa:
                self.di("anno", profilo, a["anno"], genere=DellAnno).aggiungi(a)
                for notizia in a["notizie"]:
                    if notizia["vero"] >= 0:
                        self.di("notizie", profilo, notizia["arrivo"], genere=DelleNotizie).aggiungi(notizia)
        return self

    def unisci(self, altre):
        self.anni += altre.anni
        self.corse += altre.corse
        for chiave, raccolta in altre.per_chiave.items():
            self.di(*chiave, genere=type(raccolta)).unisci(raccolta)
        return self

    def del_tronco(self):
        """Tutti i profili insieme."""
        insieme = Raccolta()
        for _, raccolta in self.con("profilo"):
            insieme.unisci(raccolta)
        return insieme


def misure(raccolta):
    """Le grandezze di una raccolta: ciò che il rapporto dice di un profilo, di un fronte, di un ramo."""
    n, v = raccolta.quanti, raccolta.valori
    m = collections.OrderedDict()
    campagne, anni, concluse, battaglie = n["campagne"], n["anni"], n["concluse"], n["battaglie"]
    m["anni"] = anni
    m["corse"] = n["corse"]
    m["campagne"] = campagne
    m["anni_senza_campagna_pct"] = quota(n["anni_senza_campagna"], anni)
    # Come finiscono le campagne.
    richiami = n[f"vince_{AVVERSARIO}_per_richiamo"]
    m["campagne_vinte_pct"] = quota(n["vince_" + GIOCATORE], campagne)
    m["campagne_perse_pct"] = quota(n["vince_" + AVVERSARIO] - richiami, campagne)
    m["campagne_interrotte_dall_inverno_pct"] = quota(n["conclusa_inverno"], campagne)
    m["campagne_richiamate_pct"] = quota(richiami, campagne)
    m["campagne_ferme"] = n["conclusa_ferma"]
    m["vinte_per_presa_pct"] = quota(n[f"vince_{GIOCATORE}_per_presa"], campagne)
    m["vinte_per_annientamento_pct"] = quota(n[f"vince_{GIOCATORE}_per_annientamento"], campagne)
    m["vinte_per_ritirata_avversaria_pct"] = quota(n[f"vince_{GIOCATORE}_per_richiamo"], campagne)
    m["perse_per_presa_pct"] = quota(n[f"vince_{AVVERSARIO}_per_presa"], campagne)
    m["perse_per_annientamento_pct"] = quota(n[f"vince_{AVVERSARIO}_per_annientamento"], campagne)
    # Quanto durano.
    m["giornate_mediana"] = mediana(v["giornate"])
    m["giornate_mediana_delle_decise"] = mediana(v["giornate_delle_decise"])
    # Le battaglie.
    m["battaglie_per_anno"] = media(n["battaglie_dell_anno"], anni)
    m["anni_senza_battaglie_pct"] = quota(n["anni_senza_battaglie"], anni)
    m["battaglie"] = battaglie
    m["battaglie_vinte_pct"] = quota(n["concluse_vinte"], concluse)
    m["battaglie_cercate_dal_giocatore_pct"] = quota(n["battaglie_cercate_" + GIOCATORE], battaglie)
    m["battaglie_cercate_dall_avversario_pct"] = quota(n["battaglie_cercate_" + AVVERSARIO], battaglie)
    m["battaglie_senza_un_colpo"] = n["senza_un_colpo"]
    m["battaglie_senza_un_colpo_pct"] = quota(n["senza_un_colpo"], concluse)
    m["battaglie_non_concluse"] = n["battaglie_non_concluse"]
    m["battaglie_chiuse_per_stallo"] = n["per_stallo"]
    m["battaglie_sul_proprio_quartier_generale_pct"] = quota(n["battaglie_sul_quartier_generale_" + GIOCATORE], battaglie)
    m["battaglie_sul_quartier_generale_avversario_pct"] = quota(n["battaglie_sul_quartier_generale_" + AVVERSARIO], battaglie)
    m["giri_per_battaglia_mediana"] = mediana(v["giri"])
    m["perdite_proprie_per_battaglia"] = media(n["perdite_giocatore"], concluse)
    m["perdite_avversarie_per_battaglia"] = media(n["perdite_avversario"], concluse)
    # La privazione in battaglia: perse e vinte dal giocatore.
    senza, rifornite, contro = n["privazione_affamato"], n["privazione_rifornite"], n["privazione_contro_affamato"]
    m["battaglie_senza_provviste"] = senza
    m["battaglie_senza_provviste_pct"] = quota(senza, concluse)
    m["battaglie_senza_provviste_perse_pct"] = quota(n["privazione_affamato_sconfitto_" + GIOCATORE], senza)
    m["battaglie_rifornite_perse_pct"] = quota(n["privazione_rifornite_sconfitto_" + GIOCATORE], rifornite)
    m["battaglie_contro_chi_e_senza_provviste"] = contro
    m["battaglie_contro_chi_e_senza_provviste_pct"] = quota(contro, concluse)
    m["battaglie_contro_chi_e_senza_provviste_vinte_pct"] = quota(n["privazione_contro_affamato_sconfitto_" + AVVERSARIO], contro)
    m["battaglie_col_doppio"] = n["col_doppio"]
    m["battaglie_col_doppio_vinte_dal_piu_forte_pct"] = quota(n["col_doppio_vinte"], n["col_doppio"])
    m["battaglie_rifornite_vinte_pct"] = quota(n["privazione_rifornite_sconfitto_" + AVVERSARIO], rifornite)
    # I quartieri generali.
    m["aperture_col_quartier_generale_avversario_scoperto"] = n["misura_apertura_scoperta"]
    m["aperture_col_proprio_quartier_generale_scoperto"] = n["misura_apertura_scoperta_propria"]
    m["prese_senza_battaglia"] = n["misura_presa_senza_battaglia"]
    # Il traguardo è scritto per duemila campagne: il conto assoluto cresce coi semi del tronco (incarico 42).
    m["prese_senza_battaglia_per_duemila_campagne"] = round(2000 * m["prese_senza_battaglia"] / campagne, 1) if campagne else None
    occupazioni = n["misura_occupazioni_del_proprio_quartier_generale"]
    m["occupazioni_del_proprio_quartier_generale_per_cento_campagne"] = quota(occupazioni, campagne)
    m["occupazioni_respinte_pct"] = quota(n["misura_occupazioni_respinte"], occupazioni)

    def per_campagna(chiave):
        return media(n["misura_" + chiave], campagne)
    m["giornate_col_quartier_generale_scoperto_per_campagna"] = per_campagna("giornate_col_quartier_generale_scoperto")
    m["giornate_fronte_a_fronte_per_campagna"] = per_campagna("giornate_fronte_a_fronte")
    m["giornate_accanto_al_quartier_generale_avversario_per_campagna"] = per_campagna(
        "giornate_accanto_al_quartier_generale_avversario")
    m["campagne_d_attesa"] = n["campagne_d_attesa"]
    m["campagne_d_attesa_pct"] = quota(n["campagne_d_attesa"], campagne)
    m["attese"] = n["attese"]
    m["attese_pct"] = quota(n["attese"], campagne)
    m["attese_senza_battaglia"] = n["attese_senza_battaglia"]
    m["attese_senza_battaglia_pct"] = quota(n["attese_senza_battaglia"], n["attese"])
    m["attese_finite_con_l_inverno_pct"] = quota(n["attese_con_l_inverno"], n["attese"])
    # PERCHÉ LA SORTITA NON SCATTA (incarico 40): che cosa ne decide chi presidia il quartier generale avversario in
    # ogni giornata in cui un gruppo armato del giocatore gli sta accanto (`StrategaDiFronte.EsitoDellaSortita`).
    prefisso = "misura_sortita_"
    motivi = sorted(k for k in n if k.startswith(prefisso))
    giornate_d_assedio = sum(n[k] for k in motivi)
    m["giornate_d_assedio"] = giornate_d_assedio
    m["sortita_per_motivo_pct"] = {k[len(prefisso):]: quota(n[k], giornate_d_assedio) for k in motivi}
    # L'ANDIRIVIENI dello stratega (S37i): delle marce compiute dai gruppi armati avversari, quelle che ripetono la
    # marcia di due marce prima, senza una battaglia in mezzo; e quelle che disfano la precedente.
    m["marce_avversarie"] = n["misura_marce_avversarie"]
    m["passi_disfatti_avversari_pct"] = quota(n["misura_passi_disfatti_avversari"], m["marce_avversarie"])
    m["allarmi_in_casa_per_cento_campagne"] = media(100 * n["allarmi"], n["campagne"])
    m["allarmi_in_casa_sventati_pct"] = quota(n["allarmi_sventati"], n["allarmi"])
    if campagne:
        m["campagne_vinte_meno_perse_pct"] = round(m["campagne_vinte_pct"] - m["campagne_perse_pct"], 1)
    m["fronti_decisi_da_una_sola_battaglia_pct"] = quota(n["decise_da_una_battaglia"], n["decise"])
    m["battaglie_per_fronte_deciso"] = media(n["battaglie_delle_decise"], n["decise"])
    m["fronti_dell_avversario_con_troppe_giornate_vuote_pct"] = quota(n["fronti_dell_avversario_vuoti"], n["fronti_dell_avversario"])
    m["giornate_vuote_di_fila_massime"] = max(v["giornate_vuote_di_fila"], default=0)
    m["andirivieni_avversari_pct"] = quota(n["misura_andirivieni_avversari"], m["marce_avversarie"])
    m["giornate_senza_provviste_per_campagna"] = per_campagna("giornate_senza_provviste")
    # Le macchine che si guastano (incarico 43; RDA-266): quante volte, quante si riparano, e per quanto restano ferme.
    m["guasti_per_cento_campagne"] = quota(n["misura_guasti_delle_macchine"], campagne)
    m["manutenzioni_per_cento_campagne"] = quota(n["misura_manutenzioni"], campagne)
    m["giornate_con_macchine_per_campagna"] = per_campagna("giornate_con_macchine")
    m["giornate_con_macchine_ferme_pct"] = quota(n["misura_giornate_con_macchine_ferme"], n["misura_giornate_con_macchine"])
    # Chi gioca: quanto ordina, che cosa sbaglia.
    for chiave in ("ordini", "giornate_con_marce", "giornate_chiuse_col_comando", "gruppi_dimenticati", "marce_sbagliate",
                   "riunioni", "richiami_impediti"):
        m[chiave + "_per_campagna"] = per_campagna(chiave)
    m["gruppi_rientrati_in_patria_per_cento_campagne"] = quota(n["misura_gruppi_rientrati"], campagne)
    m["proposte_avversarie_respinte"] = n["misura_proposte_avversarie_respinte"]
    # I due regni.
    m["anni_con_scioglimenti_pct"] = quota(n["anni_con_scioglimenti"], anni)
    m["misura_sciolta_per_anno"] = media(n["misura_sciolta"], anni)
    m["anni_con_scioglimenti_avversari_pct"] = quota(n["anni_con_scioglimenti_avversari"], anni)
    m["misura_sciolta_avversaria_per_anno"] = media(n["misura_sciolta_avversaria"], anni)
    m["misura_reclutata_per_anno"] = media(n["misura_reclutata"], anni)
    m["mantenimento_mediana"] = mediana(v["mantenimento"])
    m["forze_proprie_al_primo_anno_mediana"] = mediana(v["forze_proprie_al_primo_anno"])
    m["forze_proprie_dopo_l_ultimo_anno_mediana"] = mediana(v["forze_proprie_dopo"])
    m["forze_avversarie_al_primo_anno_mediana"] = mediana(v["forze_avversarie_al_primo_anno"])
    m["forze_avversarie_dopo_l_ultimo_anno_mediana"] = mediana(v["forze_avversarie_dopo"])
    m["unita_proprie_dopo_l_ultimo_anno_mediana"] = mediana(v["unita_proprie_dopo"])
    m["unita_avversarie_dopo_l_ultimo_anno_mediana"] = mediana(v["unita_avversarie_dopo"])
    # Le acquisizioni che i due regni hanno alla fine della corsa (incarico 41; RDA-245).
    m["acquisizioni_dopo_l_ultimo_anno_mediana"] = mediana(v["acquisizioni"])
    m["acquisizioni_avversarie_dopo_l_ultimo_anno_mediana"] = mediana(v["acquisizioni_avversarie"])
    # Si misura sui fronti che il giocatore apre: nel contrattacco il rapporto è un'altra cosa, e ha la sua riga.
    m["rapporto_di_forze_sul_fronte_mediana"] = mediana(v["rapporto_di_forze"])
    m["rapporto_di_forze_col_solo_presidio_mediana"] = mediana(v["rapporto_col_solo_presidio"])
    m["riserva_avversaria_mediana"] = mediana(v["riserva_avversaria"])
    # IL MONDO (progetto d'insieme §4; incarico 38): i fronti dell'anno, i territori, la guerra che finisce.
    respinti = n["difese_con_una_battaglia_vinta"]
    m["difese_con_una_battaglia_vinta"] = respinti
    m["difese_vinte_e_aperte_fino_all_inverno_pct"] = quota(n["difese_vinte_e_aperte"], respinti)
    m["giornate_dopo_l_ultima_battaglia_in_difesa"] = media(n["giornate_dopo_l_ultima_battaglia"], respinti)
    m["fronti_per_anno"] = media(n["fronti"], anni)
    m["anni_con_due_fronti_pct"] = quota(n["anni_con_due_fronti"], anni)
    m["giornate_di_guerra_mediana"] = mediana(v["giornate_di_guerra"])
    m["fronti_aperti_dal_giocatore"] = n["fronti_aperti_dal_giocatore"]
    m["territori_presi_pct"] = quota(n["territori_presi"], n["fronti_aperti_dal_giocatore"])
    m["territori_presi_senza_difesa"] = n["territori_presi_senza_difesa"]
    difese = n["difese"]
    m["contrattacchi"] = difese
    m["contrattacchi_per_cento_anni"] = quota(difese, anni)
    m["contrattacchi_respinti_pct"] = quota(n["difese_tenute"], difese)
    m["contrattacchi_senza_difensori_pct"] = quota(n["difese_senza_difensori"], difese)
    m["rapporto_di_forze_nel_contrattacco_mediana"] = mediana(v["rapporto_nel_contrattacco"])
    m["chiamate_per_cento_fronti"] = quota(n["chiamate"], n["fronti"])
    m["territori_dopo_l_ultimo_anno_mediana"] = mediana(v["ultimo_territori_dopo"])
    m["regni_vinti_pct"] = quota(sum(v["anno_del_regno_vinto"].values()), n["corse"])
    m["anno_del_regno_vinto_mediana"] = mediana(v["anno_del_regno_vinto"])
    # IL SECONDO REGNO (RDA-253, RDA-254): quante corse lo vincono, quando, quanto dura, e quante volte attacca lui.
    m["secondi_regni_vinti_pct"] = quota(sum(v["anno_del_secondo_regno_vinto"].values()), n["corse"])
    m["anno_del_secondo_regno_vinto_mediana"] = mediana(v["anno_del_secondo_regno_vinto"])
    m["anni_contro_il_secondo_regno_mediana"] = mediana(v["anni_contro_il_secondo_regno"])
    m["anni_col_secondo_regno"] = n["anni_col_secondo_regno"]
    # IL PASSAGGIO ALLA FASE ANTICA (01 §2.6.3; RDA-257): quante corse vi arrivano, in che anno, e a che punto della
    # partita, contata fino all'ultimo anno giocato.
    m["passaggi_di_fase_pct"] = quota(sum(v["anno_del_passaggio"].values()), n["corse"])
    m["anno_del_passaggio_mediana"] = mediana(v["anno_del_passaggio"])
    m["passaggio_a_quale_punto_pct_mediana"] = mediana(v["passaggio_a_quale_punto"])
    m["attacchi_del_secondo_regno_per_cento_anni"] = quota(n["attacchi_del_secondo_regno"], n["anni_col_secondo_regno"])
    # IL REGNO LONTANO E LA PATRIA (incarico 43; RDA-261, RDA-262).
    m["terzi_regni_vinti_pct"] = quota(sum(v["anno_del_terzo_regno_vinto"].values()), n["corse"])
    m["anno_del_terzo_regno_vinto_mediana"] = mediana(v["anno_del_terzo_regno_vinto"])
    m["anni_contro_il_terzo_regno_mediana"] = mediana(v["anni_contro_il_terzo_regno"])
    m["attacchi_del_terzo_regno_per_cento_anni"] = quota(n["attacchi_del_terzo_regno"], n["anni_col_terzo_regno"])
    m["attacchi_alla_patria"] = n["attacchi_alla_patria"]
    m["attacchi_alla_patria_per_cento_anni"] = quota(n["attacchi_alla_patria"], anni)
    m["attacchi_alla_patria_respinti_pct"] = quota(n["attacchi_alla_patria_respinti"], n["attacchi_alla_patria"])
    m["attacchi_alla_patria_senza_difensori_pct"] = quota(n["attacchi_alla_patria_senza_difensori"], n["attacchi_alla_patria"])
    # LE FORTEZZE (01 §5.14.3, §8 bis; RDA-250, RDA-251): i territori difesi che ne hanno una, e quelli da prendere.
    m["difese_con_la_fortezza"] = n["difese_con_fortezza"]
    m["difese_con_la_fortezza_tenute_pct"] = quota(n["difese_con_fortezza_tenute"], n["difese_con_fortezza"])
    m["difese_senza_fortezza_tenute_pct"] = quota(n["difese_senza_fortezza_tenute"], n["difese_senza_fortezza"])
    m["assedi"] = n["assedi"]
    m["assedi_con_la_fortezza_presa_pct"] = quota(n["assedi_con_la_fortezza_presa"], n["assedi"])
    m["assedi_vinti_pct"] = quota(n["assedi_vinti"], n["assedi"])
    m["assedi_con_una_sortita_pct"] = quota(n["assedi_con_una_sortita"], n["assedi"])
    m["rendita_dopo_l_ultimo_anno_mediana"] = mediana(v["ultimo_rendita"])
    m["rendita_avversaria_dopo_l_ultimo_anno_mediana"] = mediana(v["ultimo_rendita_avversaria"])
    # L'anno delle sole reclute.
    m["anni_senza_fronti_pct"] = quota(n["anni_senza_fronti"], anni)
    m["anni_delle_sole_reclute_pct"] = quota(n["anni_delle_sole_reclute"], anni)
    m["anni_delle_sole_reclute_con_un_fronte_pct"] = quota(n["anni_delle_sole_reclute_con_un_fronte"], n["anni_delle_sole_reclute"])
    m["fronti_delle_sole_reclute"] = n["fronti_delle_sole_reclute"]
    m["fronti_delle_sole_reclute_vinti_pct"] = quota(n["fronti_delle_sole_reclute_vinti"], n["fronti_delle_sole_reclute"])
    m["fronti_delle_sole_reclute_perduti_pct"] = quota(n["fronti_delle_sole_reclute_perduti"], n["fronti_delle_sole_reclute"])
    # Le notizie.
    m["fronte_davvero_piu_debole_pct"] = quota(n["scelte_del_piu_debole"], n["scelte_del_fronte"])
    # Gli invarianti.
    m["anni_con_violazioni"] = n["anni_con_violazioni"]
    return m


def per_anno(raccolte, profilo):
    """La crescita delle forze dei due regni, anno per anno: le mediane a ogni primavera."""
    esito = collections.OrderedDict()
    for (anno,), r in sorted(raccolte.con("anno", profilo), key=lambda x: x[0]):
        n, v = r.quanti, r.valori
        esito[str(anno)] = collections.OrderedDict(
            corse=n["corse"],
            forze_proprie=mediana(v["forze_proprie"]),
            unita_proprie=mediana(v["unita_di_forze_proprie"]),
            forze_avversarie=mediana(v["forze_avversarie"]),
            unita_avversarie=mediana(v["unita_di_forze_avversarie"]),
            forze_avversarie_sul_fronte=mediana(v["sul_fronte"]),
            territori=mediana(v["territori"]),
            giornate_di_guerra=mediana(v["giornate_di_guerra"]),
            campagne_vinte_pct=quota(n["vinte"], n["campagne"]),
            campagne_perse_pct=quota(n["perse"], n["campagne"]),
            battaglie=media(n["battaglie"], n["campagne"]))
    return esito


def notizie(raccolte, profilo):
    """Quanto le notizie dicono il vero: per arrivo, quante contengono ciò che la primavera mostra, e quanto sono larghe."""
    esito = collections.OrderedDict()
    for (arrivo,), r in sorted(raccolte.con("notizie", profilo), key=lambda x: x[0]):
        n = r.quanti
        esito[str(arrivo)] = collections.OrderedDict(
            notizie=n["notizie"],
            contengono_il_vero_pct=quota(n["contengono_il_vero"], n["notizie"]),
            ampiezza_media=media(n["ampiezza"], n["notizie"]),
            scarto_medio=media(n["scarto"], n["notizie"]),
            livello_medio=media(n["livello"], n["notizie"]))
    return esito


def metriche(intestazione, raccolte, origine=None):
    """Tutte le grandezze di una corsa: per profilo, per fronte, per anno, per ramo di ogni bivio."""
    m = collections.OrderedDict(formato=2, intestazione=intestazione, origine=origine or {})
    m["profili"] = collections.OrderedDict()
    del_tronco = {profilo: r for (profilo,), r in raccolte.con("profilo")}
    for profilo in intestazione["profili"]:
        if profilo not in del_tronco:
            continue
        voce = misure(del_tronco[profilo])
        voce["per_fronte"] = collections.OrderedDict(
            (fronte, misure(r)) for (fronte,), r in sorted(raccolte.con("fronte", profilo), key=lambda x: x[0]))
        voce["per_anno"] = per_anno(raccolte, profilo)
        voce["notizie"] = notizie(raccolte, profilo)
        m["profili"][profilo] = voce
    # TUTTI I PROFILI DEL TRONCO INSIEME (incarico 39): le grandezze che non sono di un modo di giocare ma del
    # gioco — quanto pesa in battaglia scendere senza provviste — si leggono su tutte le battaglie del tronco.
    m["tutti_i_profili"] = misure(raccolte.del_tronco())
    m["bivi"] = collections.OrderedDict()
    for bivio in intestazione["bivi"]:
        per_profilo = {}
        for (profilo, ramo), r in raccolte.con("bivio", bivio):
            per_profilo.setdefault(profilo, collections.OrderedDict())[ramo] = misure(r)
        noti = all(profilo in intestazione["profili"] for profilo in per_profilo)
        m["bivi"][bivio] = collections.OrderedDict(
            (profilo, per_profilo[profilo]) for profilo in sorted(per_profilo, key=intestazione["profili"].index if noti else None))
    return m


# ------------------------------------------------------------------ il rapporto

def cella(valore):
    if valore is None:
        return "–"
    if isinstance(valore, float):
        return f"{valore:g}".replace(".", ",")
    return str(valore)


def tabella(intestazioni, righe):
    out = ["| " + " | ".join(intestazioni) + " |", "|" + "|".join("---" for _ in intestazioni) + "|"]
    for riga in righe:
        out.append("| " + " | ".join(cella(v) for v in riga) + " |")
    return "\n".join(out)


def sezione_delle_battaglie(b):
    """Il banco delle battaglie (incarico 44): due tattici, un campo, nessuna campagna attorno."""
    v, blocchi_ = b["in_breve"], {k: x for k, x in b.items() if k != "in_breve"}
    return ["", "## Il banco delle battaglie", "",
            "Battaglie isolate fra due tattici con gli stessi ufficiali, senza mappa né rifornimenti "
            "(`StrumentoVerifica --battaglie`). Il giocatore è chi la riga nomina. Chi perde e chi vince in per cento degli uomini "
            "con cui è sceso.", "",
            f"In breve: chi tende l'agguato vince {cella(v['vantaggio_dell_agguato'])} battaglie su cento più di chi aspetta; "
            f"la resa di serie ne costa {cella(v['costo_della_resa_di_serie'])} contro chi non si arrende mai; col doppio degli uomini "
            f"si vince il {cella(v['col_doppio_vince_pct'])} per cento. A pari annata di leva vincono "
            + ", ".join(f"{k} il {cella(v[f'leva_{k}_vince_pct'])}" for k in LEVE) + " per cento dei duelli contro gli altri tre.", "",
            tabella(["caso", "battaglie", "non concluse", "vince il giocatore %", "uomini perduti da chi vince %",
                     "uomini perduti da chi è sconfitto %", "giri"],
                    [[k.replace("_", " "), x["battaglie"], x["non_concluse"], x["vince_il_giocatore_pct"], x["perde_chi_vince_pct"],
                      x["perde_chi_e_sconfitto_pct"], x["giri"]] for k, x in blocchi_.items()])]


def rapporto(m, specchio=None):
    i = m["intestazione"]
    o = m.get("origine", {})
    p = m["profili"]
    r = []
    r.append("# Rapporto di bilanciamento")
    r.append("")
    r.append(f"Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). "
             f"Codice al commit `{o.get('commit', '?')}`, valori {i['versione_valori']}, modalità a {i['modalita']}. "
             f"Piano: {len(i['profili'])} profili per {i['semi']} semi per {i['anni']} anni nel tronco, "
             f"{len(i['bivi'])} bivi; {i['corse']} corse in tutto. "
             f"Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.")
    r.append("")
    r.append("Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui "
             "difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie "
             "sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché "
             "l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di "
             "una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in "
             "atomi delle formazioni armate, le unità sono le formazioni armate.")
    r.append("")
    r.append("## Come finiscono le campagne, per profilo")
    r.append("")
    r.append(tabella(
        ["profilo", "campagne", "vinte %", "perse %", "inverno %", "richiamo %", "vinte per presa %", "perse per presa %",
         "giornate (mediana)", "giornate delle decise", "ferme"],
        [[n, v["campagne"], v["campagne_vinte_pct"], v["campagne_perse_pct"], v["campagne_interrotte_dall_inverno_pct"],
          v["campagne_richiamate_pct"], v["vinte_per_presa_pct"], v["perse_per_presa_pct"], v["giornate_mediana"],
          v["giornate_mediana_delle_decise"], v["campagne_ferme"]] for n, v in p.items()]))
    r.append("")
    r.append("## Il mondo, per profilo")
    r.append("")
    r.append("I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio "
             "preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era "
             "aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.")
    r.append("")
    r.append(tabella(
        ["profilo", "fronti per anno", "anni con due fronti %", "giornate di guerra (mediana)",
         "fronti aperti dal giocatore", "territorio preso %", "presi senza difesa", "contrattacchi ogni 100 anni",
         "respinti %", "senza difensori %", "rapporto di forze nel contrattacco", "chiamate ogni 100 fronti",
         "territori dopo l'ultimo anno", "regni vinti %", "anno del regno vinto (mediana)"],
        [[n, v["fronti_per_anno"], v["anni_con_due_fronti_pct"], v["giornate_di_guerra_mediana"],
          v["fronti_aperti_dal_giocatore"], v["territori_presi_pct"], v["territori_presi_senza_difesa"],
          v["contrattacchi_per_cento_anni"], v["contrattacchi_respinti_pct"], v["contrattacchi_senza_difensori_pct"],
          v["rapporto_di_forze_nel_contrattacco_mediana"], v["chiamate_per_cento_fronti"],
          v["territori_dopo_l_ultimo_anno_mediana"], v["regni_vinti_pct"], v["anno_del_regno_vinto_mediana"]]
         for n, v in p.items()]))
    r.append("")
    r.append("## Le battaglie, per profilo")
    r.append("")
    r.append(tabella(
        ["profilo", "battaglie per anno", "anni senza battaglie %", "vinte %", "cercate dal giocatore %",
         "cercate dall'avversario %", "senza un colpo", "senza un colpo %", "non concluse", "chiuse per stallo",
         "giri (mediana)", "perdite proprie", "perdite avversarie"],
        [[n, v["battaglie_per_anno"], v["anni_senza_battaglie_pct"], v["battaglie_vinte_pct"],
          v["battaglie_cercate_dal_giocatore_pct"], v["battaglie_cercate_dall_avversario_pct"],
          v["battaglie_senza_un_colpo"], v["battaglie_senza_un_colpo_pct"], v["battaglie_non_concluse"],
          v["battaglie_chiuse_per_stallo"], v["giri_per_battaglia_mediana"], v["perdite_proprie_per_battaglia"],
          v["perdite_avversarie_per_battaglia"]] for n, v in p.items()]))
    if m.get("battaglie"):
        r += sezione_delle_battaglie(m["battaglie"])
    r.append("")
    r.append("## I quartieri generali, per profilo")
    r.append("")
    r.append(tabella(
        ["profilo", "aperture col QG avversario scoperto", "prese senza battaglia",
         "occupazioni del proprio QG ogni 100 campagne", "di cui respinte %", "giornate col proprio QG scoperto",
         "giornate accanto al QG avversario", "attese", "attese % delle campagne", "attese senza battaglia %",
         "attese finite con l'inverno %", "giornate fronte a fronte"],
        [[n, v["aperture_col_quartier_generale_avversario_scoperto"], v["prese_senza_battaglia"],
          v["occupazioni_del_proprio_quartier_generale_per_cento_campagne"], v["occupazioni_respinte_pct"],
          v["giornate_col_quartier_generale_scoperto_per_campagna"],
          v["giornate_accanto_al_quartier_generale_avversario_per_campagna"], v["attese"], v["attese_pct"],
          v["attese_senza_battaglia_pct"], v["attese_finite_con_l_inverno_pct"],
          v["giornate_fronte_a_fronte_per_campagna"]] for n, v in p.items()]))
    r.append("")
    r.append(f"Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale "
             f"avversario, senza entrarvi, per almeno {GIORNATE_D_ATTESA} chiusure di giornata. È «senza battaglia» se "
             "finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.")
    r.append("")
    r.append("## Lo stratega avversario, per profilo")
    r.append("")
    chiavi = sorted({k for v in p.values() for k in v["sortita_per_motivo_pct"]})
    r.append("Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del "
             "giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e "
             "quante sono il secondo ritorno dello stesso gruppo in dodici giornate (l'andirivieni); e i contrattacchi in cui chi difende ha vinto "
             "almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima "
             "battaglia alla conclusione.")
    r.append("")
    r.append(tabella(
        ["profilo", "giornate d'assedio"] + [k.replace("_", " ") + " %" for k in chiavi]
        + ["marce avversarie", "disfano la precedente %", "andirivieni %", "difese con una battaglia vinta",
           "aperte fino all'inverno %", "giornate dopo l'ultima battaglia"],
        [[n, v["giornate_d_assedio"]] + [v["sortita_per_motivo_pct"].get(k, 0) for k in chiavi]
         + [v["marce_avversarie"], v["passi_disfatti_avversari_pct"], v["andirivieni_avversari_pct"],
            v["difese_con_una_battaglia_vinta"], v["difese_vinte_e_aperte_fino_all_inverno_pct"],
            v["giornate_dopo_l_ultima_battaglia_in_difesa"]] for n, v in p.items()]))
    r.append("")
    r.append("## I due regni dopo l'ultimo anno, per profilo")
    r.append("")
    r.append(tabella(
        ["profilo", "forze proprie al primo anno", "dopo l'ultimo", "unità", "forze avversarie al primo anno",
         "dopo l'ultimo", "unità", "rapporto di forze sul fronte", "reclutato per anno", "anni con scioglimenti %",
         "sciolto per anno", "anni con scioglimenti avversari %", "sciolto per anno (avversario)"],
        [[n, v["forze_proprie_al_primo_anno_mediana"], v["forze_proprie_dopo_l_ultimo_anno_mediana"],
          v["unita_proprie_dopo_l_ultimo_anno_mediana"], v["forze_avversarie_al_primo_anno_mediana"],
          v["forze_avversarie_dopo_l_ultimo_anno_mediana"], v["unita_avversarie_dopo_l_ultimo_anno_mediana"],
          v["rapporto_di_forze_sul_fronte_mediana"], v["misura_reclutata_per_anno"], v["anni_con_scioglimenti_pct"],
          v["misura_sciolta_per_anno"], v["anni_con_scioglimenti_avversari_pct"],
          v["misura_sciolta_avversaria_per_anno"]] for n, v in p.items()]))
    r.append("")
    r.append("Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi "
             "manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.")
    r.append("")
    r.append("## La crescita delle forze, anno per anno")
    r.append("")
    anni = sorted({int(a) for v in p.values() for a in v["per_anno"]})
    r.append("Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.")
    r.append("")
    r.append(tabella(["profilo"] + [f"anno {a}" for a in anni],
                     [[n] + [f"{cella(v['per_anno'].get(str(a), {}).get('forze_proprie'))} / "
                             f"{cella(v['per_anno'].get(str(a), {}).get('forze_avversarie'))}" for a in anni]
                      for n, v in p.items()]))
    r.append("")
    r.append("Campagne vinte e perse, per cento, anno per anno.")
    r.append("")
    r.append(tabella(["profilo"] + [f"anno {a}" for a in anni],
                     [[n] + [f"{cella(v['per_anno'].get(str(a), {}).get('campagne_vinte_pct'))} / "
                             f"{cella(v['per_anno'].get(str(a), {}).get('campagne_perse_pct'))}" for a in anni]
                      for n, v in p.items()]))
    r.append("")
    r.append("## I fronti")
    r.append("")
    fronti = sorted({f for v in p.values() for f in v["per_fronte"]})
    for fronte in fronti:
        r.append(f"### {fronte}")
        r.append("")
        r.append(tabella(
            ["profilo", "campagne", "vinte %", "perse %", "inverno %", "giornate (mediana)", "battaglie per anno",
             "anni senza battaglie %", "battaglie vinte %", "rapporto di forze"],
            [[n, f["campagne"], f["campagne_vinte_pct"], f["campagne_perse_pct"], f["campagne_interrotte_dall_inverno_pct"],
              f["giornate_mediana"], f["battaglie_per_anno"], f["anni_senza_battaglie_pct"], f["battaglie_vinte_pct"],
              f["rapporto_di_forze_sul_fronte_mediana"]]
             for n, v in p.items() for f in [v["per_fronte"].get(fronte)] if f]))
        r.append("")
    if specchio:
        r.append("## Lo specchio: i fronti a forze pari")
        r.append("")
        r.append("Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un "
                 "gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con "
                 "l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore "
                 "parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno "
                 "dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla "
                 "parte del giocatore, tolte l'abilità, le forze e la mappa.")
        r.append("")
        nomi = {"com_e": "dal proprio capo", "capovolta": "dal capo avversario", "condotta_pari": "a condotta pari"}
        r.append(tabella(
            ["mappa", "misura", "campagne", "vince la parte del giocatore %", "vince la parte dell'avversario %", "inverno %",
             "senza battaglie %", "giornate (mediana)", "battaglie vinte dalla parte del giocatore %"],
            [[n, nomi[k], s["campagne"], s["vinte_dal_giocatore_pct"], s["vinte_dall_avversario_pct"], s["inverno_pct"],
              s["senza_battaglie_pct"], s["giornate_mediana"], s["battaglie_vinte_dal_giocatore_pct"]]
             for n, voce in specchio.items() for k, s in voce.items() if isinstance(s, dict)]))
        r.append("")
    r.append("## Chi gioca: quanto ordina e che cosa sbaglia")
    r.append("")
    r.append(tabella(
        ["profilo", "ordini per campagna", "giornate con marce", "giornate chiuse col comando", "gruppi dimenticati",
         "marce sbagliate", "riunioni", "richiami impediti", "giornate senza provviste",
         "gruppi rientrati in patria ogni 100 campagne"],
        [[n, v["ordini_per_campagna"], v["giornate_con_marce_per_campagna"], v["giornate_chiuse_col_comando_per_campagna"],
          v["gruppi_dimenticati_per_campagna"], v["marce_sbagliate_per_campagna"], v["riunioni_per_campagna"],
          v["richiami_impediti_per_campagna"], v["giornate_senza_provviste_per_campagna"],
          v["gruppi_rientrati_in_patria_per_cento_campagne"]] for n, v in p.items()]))
    r.append("")
    r.append("## Le notizie")
    r.append("")
    r.append("Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate "
             "dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.")
    r.append("")
    tutte = collections.OrderedDict()
    for v in p.values():
        for arrivo, n in v["notizie"].items():
            tutte.setdefault(arrivo, []).append(n)
    r.append(tabella(
        ["arrivo", "notizie", "contengono il vero %", "ampiezza media", "scarto medio dal vero", "livello medio"],
        [[a, sum(n["notizie"] for n in L),
          round(sum(n["contengono_il_vero_pct"] * n["notizie"] for n in L) / sum(n["notizie"] for n in L), 1),
          round(sum(n["ampiezza_media"] * n["notizie"] for n in L) / sum(n["notizie"] for n in L), 2),
          round(sum(n["scarto_medio"] * n["notizie"] for n in L) / sum(n["notizie"] for n in L), 2),
          round(sum(n["livello_medio"] * n["notizie"] for n in L) / sum(n["notizie"] for n in L), 2)]
         for a, L in tutte.items()]))
    r.append("")
    r.append("Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.")
    r.append("")
    r.append(tabella(["profilo", "fronte davvero più debole %"],
                     [[n, v["fronte_davvero_piu_debole_pct"]] for n, v in p.items()]))
    r.append("")
    if m["bivi"]:
        r.append("## I bivi")
        r.append("")
        r.append("Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono "
                 "la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.")
        r.append("")
        for bivio, profili in m["bivi"].items():
            r.append(f"### {bivio}")
            r.append("")
            r.append(tabella(
                ["profilo", "ramo", "campagne vinte %", "perse %", "inverno %", "battaglie per anno",
                 "anni senza battaglie %", "battaglie vinte %", "forze proprie dopo l'ultimo anno",
                 "forze avversarie dopo l'ultimo anno", "fronte davvero più debole %", "anni con scioglimenti %",
                 "anni con due fronti %", "giornate di guerra", "contrattacchi respinti %", "territori dopo l'ultimo anno",
                 "regni vinti %", "anno del regno vinto"],
                [[n, ramo, v["campagne_vinte_pct"], v["campagne_perse_pct"], v["campagne_interrotte_dall_inverno_pct"],
                  v["battaglie_per_anno"], v["anni_senza_battaglie_pct"], v["battaglie_vinte_pct"],
                  v["forze_proprie_dopo_l_ultimo_anno_mediana"], v["forze_avversarie_dopo_l_ultimo_anno_mediana"],
                  v["fronte_davvero_piu_debole_pct"], v["anni_con_scioglimenti_pct"],
                  v["anni_con_due_fronti_pct"], v["giornate_di_guerra_mediana"], v["contrattacchi_respinti_pct"],
                  v["territori_dopo_l_ultimo_anno_mediana"], v["regni_vinti_pct"], v["anno_del_regno_vinto_mediana"]]
                 for n, rami in profili.items() for ramo, v in rami.items()]))
            r.append("")
    r.append("## Gli invarianti e le corse ferme")
    r.append("")
    r.append(tabella(["profilo", "anni con violazioni", "campagne ferme", "battaglie non concluse",
                      "proposte avversarie respinte"],
                     [[n, v["anni_con_violazioni"], v["campagne_ferme"], v["battaglie_non_concluse"],
                       v["proposte_avversarie_respinte"]] for n, v in p.items()]))
    r.append("")
    return "\n".join(r)


# ------------------------------------------------------------------ lo specchio

# ------------------------------------------------------------------ la battaglia, da sola (incarico 44; cantiere 9)
#
# Una battaglia alla volta, fuori da ogni campagna: gli stessi due mazzi cambiando una cosa sola — chi attacca, la resa,
# l'agguato, il doppio degli uomini, l'archetipo. I casi sono sempre gli stessi, e durano un secondo.

LEVE = {"leggera": ("fanteria_leggera", 6, (18, 12, 6, 3)), "pesante": ("fanteria_pesante", 8, (12, 8, 4)),
        "cavalleria": ("cavalleria_manovrata", 6, (6, 3)), "tiratori": ("tiratori", 6, (6, 3))}
# Quante leve di ciascun tipo paga la rendita di un anno del primo regno: ciò che si può mettere contro ciò che si può.
LEVE_DI_UN_ANNO = {"leggera": 4, "pesante": 2, "cavalleria": 2, "tiratori": 4}
UFFICIALI_DEL_BANCO = ("ardan", "velko", "tisa")  # un intraprendente, un prudente, un irruente


def casi_delle_battaglie():
    caso, casi = random.Random(44), []

    def uomini(leve):
        return sum(LEVE[k][1] * n for k, n in leve.items())

    def mazzo(leve):
        # Gli sciami più grandi che si possono formare, come fa chi riordina.
        reparti = []
        for k, n in leve.items():
            archetipo, quanti, taglie = LEVE[k]
            resto = quanti * n
            for taglia in taglie:
                if resto >= taglia:
                    reparti.append(dict(archetipo=archetipo, atomi=taglia, esemplari=resto // taglia))
                    resto %= taglia
        return reparti

    def eserciti(minime, massime):
        for n in range(minime, massime + 1):
            for c in itertools.combinations_with_replacement(("leggera", "pesante", "cavalleria"), n):
                yield dict(sorted(collections.Counter(c).items()))
    per_uomini = collections.defaultdict(list)
    for e in eserciti(1, 12):
        per_uomini[uomini(e)].append(e)

    def con_uomini(quanti):
        vicino = min(abs(k - quanti) for k in per_uomini)
        scelte = [e for k, ee in per_uomini.items() if abs(k - quanti) <= max(vicino, quanti * 0.05) for e in ee]
        return scelte[caso.randrange(len(scelte))]

    def aggiungi(blocco, mio, suo, primo, ufficiale, resa=0, **altro):
        giocatore = dict(mazzo=mazzo(mio))
        if resa is not None:
            giocatore["resa"] = resa
        casi.append(dict(identificatore=f"{blocco}/{len(casi)}", giocatore=giocatore, primo=primo, fase="arcaica",
                         avversario=dict(mazzo=mazzo(suo), ufficiale=ufficiale), **altro))
    for suo in eserciti(1, 5):
        for _ in range(3):
            pari, doppio = con_uomini(uomini(suo)), con_uomini(2 * uomini(suo))
            for ufficiale in UFFICIALI_DEL_BANCO:
                aggiungi("attacca", pari, suo, AVVERSARIO, ufficiale)
                aggiungi("attende", pari, suo, GIOCATORE, ufficiale)
                aggiungi("attacca_con_la_resa_di_serie", pari, suo, AVVERSARIO, ufficiale, resa=None)
                aggiungi("tende_l_agguato", pari, suo, GIOCATORE, ufficiale, agguato=True, riparo="agguato")
                aggiungi("cade_nell_agguato", pari, suo, AVVERSARIO, ufficiale, agguato=True, riparo="agguato")
                aggiungi("attacca_col_doppio", doppio, suo, AVVERSARIO, ufficiale, resa=None)
                aggiungi("attende_contro_il_doppio", suo, doppio, GIOCATORE, ufficiale, resa=None)
    for mia, sua in itertools.permutations(LEVE, 2):
        for anni in (1, 1.5, 2, 2.5, 3, 4):
            for primo in (GIOCATORE, AVVERSARIO):
                for ufficiale in UFFICIALI_DEL_BANCO:
                    aggiungi(f"leva_{mia}_contro_{sua}", {mia: round(LEVE_DI_UN_ANNO[mia] * anni)},
                             {sua: round(LEVE_DI_UN_ANNO[sua] * anni)}, primo, ufficiale)
    return casi


def le_battaglie(uscita):
    """Gioca i casi del banco e ne scrive gli esiti accanto ai dati grezzi."""
    uscita.mkdir(parents=True, exist_ok=True)
    casi, esiti = uscita / "casi-di-battaglia.jsonl", uscita / "battaglie.jsonl"
    casi.write_text("\n".join(json.dumps(c) for c in casi_delle_battaglie()) + "\n", encoding="utf-8")
    esito = esegui([str(STRUMENTO), "--battaglie", str(casi), "--uscita", str(esiti)], cwd=CODICE)
    casi.unlink()
    if esito.returncode != 0:
        sys.exit("bilanciamento: il banco delle battaglie non è arrivato in fondo\n" + esito.stderr[-2000:])
    (uscita / "battaglie.jsonl.gz").write_bytes(gzip.compress(esiti.read_bytes(), 9, mtime=0))
    esiti.unlink()
    return misure_delle_battaglie(uscita)


def misure_delle_battaglie(cartella):
    file = cartella / "battaglie.jsonl.gz"
    if not file.exists():
        return None
    blocchi_ = collections.OrderedDict()
    with gzip.open(file, "rt", encoding="utf-8") as f:
        for riga in f:
            e = json.loads(riga)
            blocchi_.setdefault(e["identificatore"].rsplit("/", 1)[0], []).append(e)

    def persi(e, chi):
        return 1 - e["superstiti"][chi] / e["atomi"][chi]
    altro = {GIOCATORE: AVVERSARIO, AVVERSARIO: GIOCATORE}
    m = collections.OrderedDict()
    for blocco, ee in blocchi_.items():
        finite = [e for e in ee if e.get("vince")]
        m[blocco] = collections.OrderedDict(
            battaglie=len(ee), non_concluse=len(ee) - len(finite),
            vince_il_giocatore_pct=quota(sum(e["vince"] == GIOCATORE for e in finite), len(finite)),
            perde_chi_vince_pct=quota(sum(persi(e, e["vince"]) for e in finite), len(finite)),
            perde_chi_e_sconfitto_pct=quota(sum(persi(e, altro[e["vince"]]) for e in finite), len(finite)),
            giri=media(sum(e["giri"] for e in ee), len(ee)))
    v = {k: x["vince_il_giocatore_pct"] for k, x in m.items()}
    m["in_breve"] = collections.OrderedDict(
        # L'agguato: quanto vince di più chi lo tende, per le due parti, a mazzi uguali e uguale chi agisce per primo.
        vantaggio_dell_agguato=round(((v["tende_l_agguato"] - v["attende"]) + (v["attacca"] - v["cade_nell_agguato"])) / 2, 1),
        costo_della_resa_di_serie=round(v["attacca"] - v["attacca_con_la_resa_di_serie"], 1),
        col_doppio_vince_pct=round((v["attacca_col_doppio"] + 100 - v["attende_contro_il_doppio"]) / 2, 1),
        **{f"leva_{k}_vince_pct": round(sum(v[f"leva_{k}_contro_{j}"] + 100 - v[f"leva_{j}_contro_{k}"] for j in LEVE if j != k)
                                        / (2 * (len(LEVE) - 1)), 1) for k in LEVE})
    return m


def specchio(campagne, uscita, mappe=None):
    uscita.mkdir(parents=True, exist_ok=True)
    comando = [str(STRUMENTO), "--specchio", str(campagne), "--uscita", str(uscita)]
    if mappe:
        comando += ["--mappe", ",".join(mappe)]
    esito = esegui(comando, cwd=CODICE)
    if esito.returncode != 0:
        sys.stderr.write(esito.stderr[-4000:])
        sys.exit("bilanciamento: lo specchio non è arrivato in fondo")
    return misure_dello_specchio(uscita)


def misure_dello_specchio(cartella):
    file, apri = cartella / "specchio.jsonl", open
    if not file.exists():
        file, apri = cartella / "specchio.jsonl.gz", gzip.open
    if not file.exists():
        return None
    per = collections.OrderedDict()
    with apri(file, "rt", encoding="utf-8") as f:
        righe_dello_specchio = f.read().splitlines()
    for riga in righe_dello_specchio:
        x = json.loads(riga)
        # Tre misure per mappa (incarico 37): la campagna giocata dai due capi — «com_e» e «capovolta» —, e
        # quella a condotta pari. Le righe scritte fino all'incarico 36 sono tutte a condotta pari.
        misura = x.get("orientamento") or "condotta_pari"
        per.setdefault(x["mappa"], collections.OrderedDict()).setdefault(misura, []).append(x)
    esito = collections.OrderedDict()
    for mappa, misure_della_mappa in per.items():
        voce = collections.OrderedDict()
        for misura in ("com_e", "capovolta", "condotta_pari"):
            righe = misure_della_mappa.get(misura)
            if not righe:
                continue
            c = [x["campagna"] for x in righe]
            b = [bb for x in c for bb in x["battaglie"] if bb["conclusa"]]
            voce[misura] = collections.OrderedDict(
                campagne=len(c),
                vinte_dal_giocatore_pct=quota(sum(1 for x in c if x.get("vincitore") == GIOCATORE), len(c)),
                vinte_dall_avversario_pct=quota(sum(1 for x in c if x.get("vincitore") == AVVERSARIO), len(c)),
                inverno_pct=quota(sum(1 for x in c if x["conclusione"] == "inverno"), len(c)),
                senza_battaglie_pct=quota(sum(1 for x in c if not x["battaglie"]), len(c)),
                giornate_mediana=mediana(collections.Counter(x["giornate"] for x in c)),
                battaglie_vinte_dal_giocatore_pct=quota(sum(1 for bb in b if bb.get("sconfitto") == AVVERSARIO), len(b)),
                anni_con_violazioni=sum(1 for x in righe if x["violazioni"]))
        if "com_e" in voce and "capovolta" in voce:
            a, bb = voce["com_e"]["vinte_dal_giocatore_pct"] or 0, voce["capovolta"]["vinte_dal_giocatore_pct"] or 0
            voce["scarto_fra_i_due_capi"] = round(abs(a - bb), 1)
        esito[mappa] = voce
    return esito


# ------------------------------------------------------------------ il confronto con la linea di base

def appiattisci(m):
    """Le grandezze di una corsa come un solo elenco di voci: «profilo/…/grandezza» → valore."""
    piatto = collections.OrderedDict()

    def scendi(prefisso, valore):
        if isinstance(valore, dict):
            for k, v in valore.items():
                scendi(prefisso + [str(k)], v)
        elif isinstance(valore, (int, float)) or valore is None:
            piatto["/".join(prefisso)] = valore

    scendi(["profili"], m.get("profili", {}))
    scendi(["tutti_i_profili"], m.get("tutti_i_profili") or {})
    scendi(["bivi"], m.get("bivi", {}))
    scendi(["specchio"], m.get("specchio") or {})
    scendi(["battaglie"], m.get("battaglie") or {})
    scendi(["campioni"], m.get("campioni") or {})
    return piatto


def confronto(base, ora):
    """Che cosa è cambiato fra la linea di base e la corsa di adesso."""
    a, b = appiattisci(base), appiattisci(ora)
    cambiate, nuove, tolte = [], [], []
    for voce, valore in b.items():
        if voce not in a:
            nuove.append(voce)
        elif a[voce] != valore:
            prima = a[voce]
            scarto = None if prima is None or valore is None else valore - prima
            relativo = None if not prima or scarto is None else abs(scarto) / abs(prima)
            cambiate.append((voce, prima, valore, scarto, relativo))
    for voce in a:
        if voce not in b:
            tolte.append(voce)
    r = ["# Confronto con la linea di base", ""]
    ob, oo = base.get("origine", {}), ora.get("origine", {})
    r.append(f"Linea di base: commit `{ob.get('commit', '?')}`, valori {base['intestazione']['versione_valori']}, "
             f"del {ob.get('data', '?')}. Adesso: commit `{oo.get('commit', '?')}`, valori "
             f"{ora['intestazione']['versione_valori']}.")
    r.append("")
    stesso = (base["intestazione"]["profili"], base["intestazione"]["semi"], base["intestazione"]["anni"],
              base["intestazione"]["bivi"]) == (ora["intestazione"]["profili"], ora["intestazione"]["semi"],
                                                ora["intestazione"]["anni"], ora["intestazione"]["bivi"])
    if not stesso or ob.get("impronta_dei_profili") != oo.get("impronta_dei_profili") \
            or ob.get("impronta_del_piano") != oo.get("impronta_del_piano"):
        r.append("**Il piano o i profili non sono quelli della linea di base**: le differenze qui sotto misurano anche "
                 "quel cambiamento, non soltanto quello del gioco.")
        r.append("")
    r.append(f"Grandezze confrontate: {len(b)}. Cambiate: {len(cambiate)}. Nuove: {len(nuove)}. Sparite: {len(tolte)}.")
    r.append("")
    if not cambiate and not nuove and not tolte:
        r.append("Nessuna grandezza è cambiata: le corse di adesso danno le stesse misure della linea di base.")
        return "\n".join(r) + "\n", 0
    # Le grandezze dei profili del tronco, profilo per profilo: è ciò che si legge per primo.
    tronco = [c for c in cambiate if c[0].startswith("profili/") and c[0].count("/") == 2]
    if tronco:
        r.append("## Le grandezze dei profili che sono cambiate")
        r.append("")
        r.append(tabella(["profilo", "grandezza", "linea di base", "adesso", "scarto"],
                         [[v.split("/")[1], v.split("/")[2], p, n, s] for v, p, n, s, _ in tronco]))
        r.append("")
    altro = [c for c in cambiate if c not in tronco]
    if altro:
        r.append("## Le altre grandezze cambiate (per fronte, per anno, notizie, bivi, specchio)")
        r.append("")
        r.append(f"Sono {len(altro)}; qui le cinquanta con lo scarto relativo più grande. Tutte stanno in `confronto.json`.")
        r.append("")
        ordinate = sorted(altro, key=lambda c: -(c[4] if c[4] is not None else float("inf")))[:50]
        r.append(tabella(["grandezza", "linea di base", "adesso", "scarto"],
                         [[v, p, n, s] for v, p, n, s, _ in ordinate]))
        r.append("")
    if nuove:
        r.append(f"## Grandezze nuove ({len(nuove)})")
        r.append("")
        r.append(", ".join(f"`{v}`" for v in nuove[:40]) + (" …" if len(nuove) > 40 else ""))
        r.append("")
    if tolte:
        r.append(f"## Grandezze sparite ({len(tolte)})")
        r.append("")
        r.append(", ".join(f"`{v}`" for v in tolte[:40]) + (" …" if len(tolte) > 40 else ""))
        r.append("")
    return "\n".join(r) + "\n", len(cambiate) + len(nuove) + len(tolte)


# ------------------------------------------------------------------ i difetti noti

def ritrova(args):
    """La prova che il sistema ritrova da solo i difetti già noti (`Bilanciamento/difetti-noti.json`).

    Ogni difetto dichiara i profili su cui si vede, la grandezza che lo misura e la soglia oltre la quale c'è. Un
    difetto ANCORA PRESENTE dev'essere ritrovato sul gioco com'è. Un difetto CORRETTO dev'essere ritrovato sulla
    variante di laboratorio che lo rimette, e NON sul gioco com'è: così la correzione resta sorvegliata, e la
    capacità di vederlo resta provata.
    """
    difetti = json.loads((BILANCIAMENTO / "difetti-noti.json").read_text(encoding="utf-8"))
    uscita = args.uscita / "difetti-noti"
    uscita.mkdir(parents=True, exist_ok=True)
    righe, falliti = [], 0
    for d in difetti:
        esiti = {}
        for nome, varianti in (("gioco", []), ("variante", [d["variante"]] if d.get("variante") else None)):
            if varianti is None:
                continue
            piano = uscita / f"piano-{d['identificatore']}-{nome}.json"
            piano.write_text(json.dumps(dict(anni=d["anni"], semi=d["semi"], profili=d["profili"], bivi=[],
                                             varianti=varianti)), encoding="utf-8")
            cartella = uscita / f"{d['identificatore']}-{nome}"
            corri(piano, args.profili, cartella)
            _, raccolte = raccogli(cartella, comprimi=True)
            esiti[nome] = misure(raccolte.del_tronco())[d["grandezza"]] or 0
        nel_gioco = esiti["gioco"] > d["soglia"]
        if d["stato"] == "presente":
            trovato = nel_gioco
            verdetto = "RITROVATO sul gioco com'è" if trovato else "NON RITROVATO"
        else:
            nella_variante = esiti.get("variante", 0) > d["soglia"]
            trovato = nella_variante and not nel_gioco
            verdetto = ("RITROVATO sulla variante che lo rimette, e assente dal gioco" if trovato
                        else "NON RITROVATO sulla variante" if not nella_variante else "ANCORA NEL GIOCO")
        falliti += 0 if trovato else 1
        righe.append([d["identificatore"], d["stato"], ", ".join(d["profili"]), d["grandezza"], d["soglia"],
                      esiti["gioco"], esiti.get("variante"), verdetto])
        print(f"{d['identificatore']}: {verdetto} ({d['grandezza']}: gioco {esiti['gioco']}"
              + (f", variante {esiti['variante']}" if "variante" in esiti else "") + ")")
    testo = ["# I difetti noti, ritrovati dal sistema", "",
             f"Prodotto da `scripts/bilanciamento.py ritrova` al commit `{commit()}`. Un difetto è ritrovato quando la "
             "sua grandezza supera la soglia: sul gioco com'è se è ancora presente, sulla variante di laboratorio che "
             "lo rimette — e non sul gioco — se è stato corretto.", "",
             tabella(["difetto", "stato", "profili", "grandezza", "soglia", "sul gioco", "sulla variante", "verdetto"], righe),
             ""]
    for d in difetti:
        testo += [f"**{d['identificatore']}** — {d['descrizione']}", ""]
    (uscita / "difetti-noti.md").write_text("\n".join(testo), encoding="utf-8")
    print(f"scritto {uscita / 'difetti-noti.md'}")
    return 1 if falliti else 0


def rifiuti_dei_dati_grezzi(cartella):
    """I dati grezzi che si versionano con quelle metriche non passano il peso dichiarato (incarico 43): a 73 MB chi
    verificava dal repo non li leggeva più."""
    return [f"{file.name} pesa {file.stat().st_size / 1e6:.1f} MB, al più {PESO_MASSIMO_DEI_DATI_GREZZI / 1e6:.0f}"
            for file in (cartella / "corsa" / "corse.jsonl.gz", cartella / "corse.jsonl.gz")
            if file.exists() and file.stat().st_size > PESO_MASSIMO_DEI_DATI_GREZZI]


def rileggi(cartella, m):
    """LA LINEA DI BASE SI RILEGGE DAL FILE CHE SI VERSIONA (incarico 43): le metriche rifatte da lì devono essere quelle
    appena scritte, e chiedere al più MEMORIA_MASSIMA. È ciò che farà chi verifica dal repo."""
    intestazione, raccolte = raccogli(cartella)
    rifatte = metriche(intestazione, raccolte, m["origine"])
    rifatte["specchio"] = misure_dello_specchio(cartella)
    rifatte["battaglie"] = misure_delle_battaglie(cartella)
    rifiuti = []
    if json.dumps(rifatte, ensure_ascii=False) != json.dumps(m, ensure_ascii=False):
        rifiuti.append("le metriche rifatte dai dati grezzi versionati non sono quelle della corsa")
    if memoria_usata() > MEMORIA_MASSIMA:
        rifiuti.append(f"rileggere i dati grezzi chiede {memoria_usata()} MB, al più {MEMORIA_MASSIMA}")
    return rifiuti


def traguardi(args):
    """IL CANCELLO DEI TRAGUARDI (progetto d'insieme §9, §10.1; incarico 37).

    `Bilanciamento/traguardi.json` dichiara, per ogni cantiere, le grandezze del rapporto con la fascia in cui
    devono stare e lo stato: «raggiunto» oppure «da_raggiungere». Il cancello legge le metriche di una corsa —
    quelle della linea di base, se non gli si dà una cartella — e RIFIUTA due stati sbagliati: un traguardo
    dichiarato raggiunto la cui grandezza è fuori dalla fascia (il gioco è tornato indietro), e un traguardo
    dichiarato da raggiungere la cui grandezza è dentro la fascia (il file non dice il vero: va dichiarato
    raggiunto, perché da lì in poi sia sorvegliato). Rifiuta anche la grandezza che la corsa non contiene.

    Una grandezza è una voce del rapporto appiattito («profili/metodico/prese_senza_battaglia»), oppure un
    elenco di voci con la misura che se ne ricava: «scarto» (la maggiore meno la minore), «massimo», «minimo»,
    «rapporto» (la prima divisa per la seconda), «differenza» (la prima meno la seconda).
    """
    file = BILANCIAMENTO / "traguardi.json"
    dichiarati = json.loads(file.read_text(encoding="utf-8"))
    cartella = pathlib.Path(args.argomento).resolve() if args.argomento else BILANCIAMENTO / "linea-di-base"
    m = json.loads((cartella / "metriche.json").read_text(encoding="utf-8"), object_pairs_hook=collections.OrderedDict)
    piatto = appiattisci(m)
    righe, rifiuti = [], []
    for voce in dichiarati["traguardi"]:
        nome, stato = voce["identificatore"], voce["stato"]
        if stato not in ("raggiunto", "da_raggiungere"):
            rifiuti.append(f"{nome}: stato «{stato}» sconosciuto")
            continue
        voci = voce["grandezza"] if isinstance(voce["grandezza"], list) else [voce["grandezza"]]
        mancanti = [v for v in voci if piatto.get(v) is None]
        if mancanti:
            rifiuti.append(f"{nome}: la corsa non contiene {', '.join(mancanti)}")
            continue
        valori = [piatto[v] for v in voci]
        misura = voce.get("misura", "valore")
        if misura == "valore" and len(valori) == 1:
            valore = valori[0]
        elif misura == "scarto":
            valore = round(max(valori) - min(valori), 2)
        elif misura == "massimo":
            valore = max(valori)
        elif misura == "minimo":
            valore = min(valori)
        elif misura == "rapporto" and len(valori) == 2 and valori[1]:
            valore = round(valori[0] / valori[1], 2)
        elif misura == "differenza" and len(valori) == 2:
            valore = round(valori[0] - valori[1], 2)
        else:
            rifiuti.append(f"{nome}: misura «{misura}» non applicabile a {len(valori)} voci")
            continue
        minimo, massimo = voce.get("minimo"), voce.get("massimo")
        dentro = (minimo is None or valore >= minimo) and (massimo is None or valore <= massimo)
        fascia = (f"da {minimo} a {massimo}" if minimo is not None and massimo is not None
                  else f"almeno {minimo}" if minimo is not None else f"al più {massimo}")
        if stato == "raggiunto" and not dentro:
            esito = "RIFIUTATO: dichiarato raggiunto, ma fuori dalla fascia"
            rifiuti.append(f"{nome}: vale {valore}, fascia {fascia}: dichiarato raggiunto, ma è fuori dalla fascia")
        elif stato == "da_raggiungere" and dentro:
            esito = "RIFIUTATO: dichiarato da raggiungere, ma è dentro la fascia"
            rifiuti.append(f"{nome}: vale {valore}, fascia {fascia}: è raggiunto, e il file lo dichiara da raggiungere")
        else:
            esito = "raggiunto" if dentro else "da raggiungere"
        righe.append([voce["cantiere"], nome, fascia, valore, esito])
    rifiuti += rifiuti_dei_dati_grezzi(cartella)
    origine = m.get("origine", {})
    testo = ["# I traguardi dei cantieri", "",
             f"Prodotto da `scripts/bilanciamento.py traguardi` sulle metriche di `{cartella.name}` "
             f"(commit `{origine.get('commit')}`, del {origine.get('data')}).", "",
             tabella(["cantiere", "traguardo", "fascia", "vale", "esito"], righe), ""]
    for voce in dichiarati["traguardi"]:
        testo += [f"**{voce['identificatore']}** — {voce['descrizione']}", ""]
    (cartella / "traguardi.md").write_text("\n".join(testo), encoding="utf-8")
    raggiunti = sum(1 for r in righe if r[4] == "raggiunto")
    print(f"traguardi: {len(righe)} letti su {cartella.name}, {raggiunti} raggiunti, "
          f"{sum(1 for r in righe if r[4] == 'da raggiungere')} da raggiungere, {len(rifiuti)} rifiuti")
    for r in rifiuti:
        print(f"traguardi: RIFIUTO — {r}")
    print(f"scritto {cartella / 'traguardi.md'}")
    return 1 if rifiuti else 0


# ------------------------------------------------------------------ i comandi

def impronta(file):
    return hashlib.sha256(pathlib.Path(file).read_bytes()).hexdigest()[:16]


def corsa_intera(args, con_specchio=True):
    """Corre il piano, e dai dati grezzi ricava metriche e rapporto nella cartella d'uscita."""
    secondi = corri(args.piano, args.profili, args.uscita)
    intestazione, raccolte = raccogli(args.uscita, comprimi=True)
    origine = collections.OrderedDict(
        commit=commit(), data=time.strftime("%Y-%m-%d %H:%M:%S"), secondi_delle_corse=round(secondi, 1),
        impronta_dei_profili=impronta(args.profili), impronta_del_piano=impronta(args.piano),
        righe=raccolte.anni)
    m = metriche(intestazione, raccolte, origine)
    if con_specchio:
        m["specchio"] = specchio(args.campagne_a_specchio, args.uscita)
        comprimi_lo_specchio(args.uscita)
        m["battaglie"] = le_battaglie(args.uscita)
    scrivi(args.uscita, m)
    return m


def scrivi(cartella, m):
    cartella.mkdir(parents=True, exist_ok=True)
    (cartella / "metriche.json").write_text(json.dumps(m, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    (cartella / "rapporto.md").write_text(rapporto(m, m.get("specchio")) + "\n", encoding="utf-8")


def main():
    analizzatore = argparse.ArgumentParser(description="Il bilanciamento in uno strumento solo.")
    analizzatore.add_argument("comando", choices=["corri", "rapporto", "confronta", "base", "ritrova", "specchio",
                                                   "traguardi", "rileggi"])
    analizzatore.add_argument("argomento", nargs="?")
    analizzatore.add_argument("--piano", type=pathlib.Path, default=BILANCIAMENTO / "piano.json")
    analizzatore.add_argument("--profili", type=pathlib.Path, default=BILANCIAMENTO / "profili.json")
    analizzatore.add_argument("--uscita", type=pathlib.Path, default=BILANCIAMENTO / "ultima-corsa")
    analizzatore.add_argument("--campagne-a-specchio", type=int, default=600)
    analizzatore.add_argument("--senza-compilare", action="store_true")
    analizzatore.add_argument("--comprimi", action="store_true",
                              help="con `rapporto`: riscrive a colonne i dati grezzi da cui legge")
    args = analizzatore.parse_args()
    args.piano, args.profili, args.uscita = args.piano.resolve(), args.profili.resolve(), args.uscita.resolve()

    if args.comando == "traguardi":
        return traguardi(args)
    if args.comando == "rileggi":
        cartella = pathlib.Path(args.argomento or BILANCIAMENTO / "linea-di-base" / "corsa").resolve()
        scritte = cartella.parent / "metriche.json" if cartella.name == "corsa" else cartella / "metriche.json"
        rifiuti = rileggi(cartella, json.loads(scritte.read_text(encoding="utf-8")))
        for r in rifiuti:
            print(f"rileggi: RIFIUTO — {r}")
        if not rifiuti:
            print(f"rileggi: le metriche rifatte sono identiche, con al più {memoria_usata()} MB")
        return 1 if rifiuti else 0
    if args.comando == "rapporto":
        cartella = pathlib.Path(args.argomento or args.uscita).resolve()
        intestazione, raccolte = raccogli(cartella, comprimi=args.comprimi)
        vecchie = json.loads((cartella / "metriche.json").read_text(encoding="utf-8")) if (cartella / "metriche.json").exists() else {}
        m = metriche(intestazione, raccolte, vecchie.get("origine"))
        m["specchio"] = misure_dello_specchio(cartella) or vecchie.get("specchio")
        m["battaglie"] = misure_delle_battaglie(cartella) or vecchie.get("battaglie")
        scrivi(cartella, m)
        print(f"scritti {cartella / 'metriche.json'} e {cartella / 'rapporto.md'}")
        print(f"memoria: al più {memoria_usata()} MB, fra questo processo e i {processi()} che leggono i blocchi")
        return 0

    if not args.senza_compilare:
        print(f"compilato in {compila():.1f} s")
    if args.comando == "specchio":
        m = specchio(int(args.argomento or args.campagne_a_specchio), args.uscita)
        print(json.dumps(m, ensure_ascii=False, indent=1))
        return 0
    if args.comando == "ritrova":
        return ritrova(args)
    if args.comando == "corri":
        corsa_intera(args)
        print(f"scritti dati grezzi, metriche e rapporto in {args.uscita}")
        return 0
    if args.comando == "base":
        args.uscita = BILANCIAMENTO / "linea-di-base" / "corsa"
        m = corsa_intera(args)
        base = BILANCIAMENTO / "linea-di-base"
        scrivi(base, m)
        print(f"linea di base nuova in {base}: commit {m['origine']['commit']}")
        # La rilettura gira in un processo suo: la memoria si misura da capo.
        rilettura = esegui([sys.executable, __file__, "rileggi", str(args.uscita), "--senza-compilare"], cwd=RADICE)
        print(rilettura.stdout.strip() or rilettura.stderr[-2000:])
        return rilettura.returncode
    if args.comando == "confronta":
        file = BILANCIAMENTO / "linea-di-base" / "metriche.json"
        if not file.exists():
            sys.exit("bilanciamento: non c'è una linea di base; la crea «scripts/bilanciamento.py base»")
        base = json.loads(file.read_text(encoding="utf-8"), object_pairs_hook=collections.OrderedDict)
        # Il confronto corre il piano e i profili DELLA LINEA DI BASE: quelli del repo, di cui la linea di base
        # porta l'impronta. Se sono cambiati, il confronto lo dichiara.
        m = corsa_intera(args)
        testo, quante = confronto(base, m)
        (args.uscita / "confronto.md").write_text(testo, encoding="utf-8")
        a, b = appiattisci(base), appiattisci(m)
        (args.uscita / "confronto.json").write_text(json.dumps(
            {v: [a.get(v), b.get(v)] for v in list(dict.fromkeys(list(a) + list(b))) if a.get(v) != b.get(v)},
            ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print(testo.split("\n## ")[0].strip())
        print(f"\nscritto {args.uscita / 'confronto.md'}")
        return 0
    return 2


if __name__ == "__main__":
    sys.exit(main())
