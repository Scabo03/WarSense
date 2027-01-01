#!/usr/bin/env python3
"""IL BILANCIAMENTO, in uno strumento solo (incarico 36).

Fa correre i giocatori simulati sul gioco com'è nel repo, e dai dati grezzi ricava il rapporto di
bilanciamento e il confronto con la linea di base.

  scripts/bilanciamento.py confronta            il comando di ogni incarico: corre il piano di base sul codice di
                                                adesso e dice che cosa è cambiato rispetto alla linea di base
  scripts/bilanciamento.py corri                corre il piano e scrive dati grezzi, metriche e rapporto
  scripts/bilanciamento.py rapporto <cartella>  rifà metriche e rapporto dai dati grezzi di una cartella
  scripts/bilanciamento.py base                 corre il piano e ne fa la linea di base nuova
  scripts/bilanciamento.py ritrova              la prova che il sistema ritrova da solo i difetti noti
  scripts/bilanciamento.py specchio [campagne]  lo specchio: i fronti a forze pari e a condotta pari

Opzioni: --piano <file> (predefinito Bilanciamento/piano.json), --profili <file> (Bilanciamento/profili.json),
--uscita <cartella> (predefinita Bilanciamento/ultima-corsa, che git ignora), --senza-compilare.

Come è fatto. Il motore delle corse è in Swift, dentro il pacchetto del gioco (`Codice/Sources/Verifica/
Bilanciamento/`, comando `StrumentoVerifica --corse`): gioca col Motore vero, per i comandi che il gioco dà a
chi gioca, e scrive UN formato di dati grezzi, una riga JSON per anno di ogni corsa. Tutto il resto — le
grandezze, le tabelle, il confronto — sta qui, e legge soltanto quelle righe. Le corse sono riproducibili:
stesso codice, stessi profili, stesso piano, stesse righe byte per byte.

I file: `Bilanciamento/profili.json` (i giocatori simulati), `Bilanciamento/piano.json` (quali profili, quanti
semi, quanti anni, quali bivi), `Bilanciamento/difetti-noti.json` (i difetti che il sistema deve ritrovare),
`Bilanciamento/linea-di-base/` (le metriche e il rapporto con cui ogni corsa si confronta).
"""
import argparse
import collections
import gzip
import hashlib
import json
import pathlib
import statistics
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
# Una campagna «d'attesa»: finita con l'inverno, senza una battaglia, con un gruppo armato del giocatore rimasto
# accanto al quartier generale avversario per almeno queste chiusure di giornata.
GIORNATE_D_ATTESA = 30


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


def leggi(cartella):
    """L'intestazione e le righe degli anni dai dati grezzi di una cartella."""
    file = cartella / "corse.jsonl"
    apri = open
    if not file.exists():
        file, apri = cartella / "corse.jsonl.gz", gzip.open
    intestazione, anni = None, []
    with apri(file, "rt", encoding="utf-8") as f:
        for riga in f:
            r = json.loads(riga)
            if r.get("tipo") == "intestazione":
                intestazione = r
            elif r.get("tipo") == "anno":
                anni.append(r)
    return intestazione, anni


def comprimi(cartella):
    """Comprime i dati grezzi di una corsa: le righe degli anni e quelle dello specchio. Sono i file che, per la
    linea di base, si versionano (incarico 37): da essi `rapporto` rifà metriche e rapporto senza il Motore.

    Le notizie si misurano sul tronco dei profili (`metriche`): nelle righe dei bivi nessuna grandezza le legge, e
    pesavano la metà del file. Lì si tolgono (incarico 41): la linea di base era arrivata a 58 MB."""
    corse = cartella / "corse.jsonl"
    if corse.exists():
        snella = cartella / "corse.snelle"
        with open(corse, encoding="utf-8") as origine, open(snella, "w", encoding="utf-8") as uscita:
            for riga in origine:
                a = json.loads(riga)
                if a.get("bivio"):
                    a.pop("notizie", None)
                    riga = json.dumps(a, ensure_ascii=False, separators=(",", ":")) + "\n"
                uscita.write(riga)
        snella.replace(corse)
    for nome in ("corse.jsonl", "specchio.jsonl"):
        file = cartella / nome
        if file.exists():
            # `mtime=0`: lo stesso contenuto dà lo stesso file compresso, byte per byte.
            with open(file, "rb") as origine, open(cartella / (nome + ".gz"), "wb") as grezzo, \
                    gzip.GzipFile(filename="", mode="wb", fileobj=grezzo, compresslevel=9, mtime=0) as meta:
                while True:
                    pezzo = origine.read(1 << 22)
                    if not pezzo:
                        break
                    meta.write(pezzo)
            file.unlink()


# ------------------------------------------------------------------ le grandezze

def mediana(valori):
    return statistics.median(valori) if valori else None


def quota(parte, tutto):
    """Per cento, con un decimale; nulla se non c'è di che dividere."""
    return round(100 * parte / tutto, 1) if tutto else None


def media(valori):
    return round(sum(valori) / len(valori), 2) if valori else None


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


def ultimi_anni(anni):
    """L'ultimo anno giocato di ogni corsa: una corsa finisce prima dell'ultimo anno del piano se il regno
    avversario è vinto, o se una campagna si ferma."""
    ultimi = {}
    for a in anni:
        k = chiave_della_corsa(a)
        if k not in ultimi or a["anno"] > ultimi[k]["anno"]:
            ultimi[k] = a
    return list(ultimi.values())


def misure(anni, territorio=None):
    """Le grandezze di un insieme di anni giocati: ciò che il rapporto dice di un profilo, di un fronte, di un ramo.
    Con `territorio`, le grandezze delle campagne sono dei soli fronti su quel territorio, e quelle dei regni
    degli anni in cui vi si è combattuto."""
    m = collections.OrderedDict()
    if territorio is not None:
        anni = [a for a in anni if any(f["territorio"] == territorio for f in fronti_di(a))]

    def fronti_dell_anno(a):
        return [f for f in fronti_di(a) if territorio is None or f["territorio"] == territorio]

    # Le campagne sono i fronti che sono diventati una campagna: non il territorio preso senza difesa.
    veri = [f for a in anni for f in fronti_dell_anno(a) if not f.get("senza_difesa")]
    campagne = [f["campagna"] for f in veri]
    battaglie = [b for c in campagne for b in c["battaglie"]]
    concluse = [b for b in battaglie if b["conclusa"]]

    def battaglie_dell_anno(a):
        return sum(len(f["campagna"]["battaglie"]) for f in fronti_dell_anno(a))

    def conta(c, conclusione=None, vincitore=None):
        return sum(1 for x in c if (conclusione is None or x["conclusione"] == conclusione)
                   and (vincitore is None or x.get("vincitore") == vincitore))

    def somma(chiave):
        return sum(c["misure"].get(chiave, 0) for c in campagne)

    m["anni"] = len(anni)
    m["corse"] = len({chiave_della_corsa(a) for a in anni})
    m["campagne"] = len(campagne)
    m["anni_senza_campagna_pct"] = quota(
        sum(1 for a in anni if not any(not f.get("senza_difesa") for f in fronti_dell_anno(a))), len(anni))
    # Come finiscono le campagne.
    vinte = conta(campagne, vincitore=GIOCATORE)
    # Il richiamo è del giocatore, che si ritira, oppure — dall'incarico 40 — del governo avversario che ritira un
    # contrattacco battuto: quello è un fronte vinto da chi difende, e sta fra le vinte.
    richiami = conta(campagne, "richiamo", AVVERSARIO)
    perse = conta(campagne, vincitore=AVVERSARIO) - richiami
    m["campagne_vinte_pct"] = quota(vinte, len(campagne))
    m["campagne_perse_pct"] = quota(perse, len(campagne))
    m["campagne_interrotte_dall_inverno_pct"] = quota(conta(campagne, "inverno"), len(campagne))
    m["campagne_richiamate_pct"] = quota(richiami, len(campagne))
    m["campagne_ferme"] = conta(campagne, "ferma")
    m["vinte_per_presa_pct"] = quota(conta(campagne, "presa", GIOCATORE), len(campagne))
    m["vinte_per_annientamento_pct"] = quota(conta(campagne, "annientamento", GIOCATORE), len(campagne))
    m["vinte_per_ritirata_avversaria_pct"] = quota(conta(campagne, "richiamo", GIOCATORE), len(campagne))
    m["perse_per_presa_pct"] = quota(conta(campagne, "presa", AVVERSARIO), len(campagne))
    m["perse_per_annientamento_pct"] = quota(conta(campagne, "annientamento", AVVERSARIO), len(campagne))
    # Quanto durano.
    m["giornate_mediana"] = mediana([durata(f) for f in veri])
    m["giornate_mediana_delle_decise"] = mediana([durata(f) for f in veri
                                                  if f["campagna"]["conclusione"] in ("presa", "annientamento")
                                                  or (f["campagna"]["conclusione"] == "richiamo"
                                                      and f["campagna"].get("vincitore") == GIOCATORE)])
    # Le battaglie.
    m["battaglie_per_anno"] = media([battaglie_dell_anno(a) for a in anni])
    m["anni_senza_battaglie_pct"] = quota(sum(1 for a in anni if not battaglie_dell_anno(a)), len(anni))
    m["battaglie"] = len(battaglie)
    m["battaglie_vinte_pct"] = quota(sum(1 for b in concluse if b.get("sconfitto") == AVVERSARIO), len(concluse))
    m["battaglie_cercate_dal_giocatore_pct"] = quota(sum(1 for b in battaglie if b["cercata"] == GIOCATORE), len(battaglie))
    m["battaglie_cercate_dall_avversario_pct"] = quota(sum(1 for b in battaglie if b["cercata"] == AVVERSARIO), len(battaglie))
    m["battaglie_senza_un_colpo"] = sum(1 for b in concluse if b["senza_colpi"])
    m["battaglie_senza_un_colpo_pct"] = quota(m["battaglie_senza_un_colpo"], len(concluse))
    m["battaglie_non_concluse"] = sum(1 for b in battaglie if not b["conclusa"])
    m["battaglie_chiuse_per_stallo"] = sum(1 for b in concluse if b["per_stallo"])
    m["battaglie_sul_proprio_quartier_generale_pct"] = quota(
        sum(1 for b in battaglie if b.get("sul_quartier_generale_di") == GIOCATORE), len(battaglie))
    m["battaglie_sul_quartier_generale_avversario_pct"] = quota(
        sum(1 for b in battaglie if b.get("sul_quartier_generale_di") == AVVERSARIO), len(battaglie))
    m["giri_per_battaglia_mediana"] = mediana([b["giri"] for b in concluse])
    m["perdite_proprie_per_battaglia"] = media([b["perdite_giocatore"] for b in concluse])
    m["perdite_avversarie_per_battaglia"] = media([b["perdite_avversario"] for b in concluse])
    # LA PRIVAZIONE IN BATTAGLIA (01 §5.7, §5.8; incarico 39; RDA-226): le battaglie in cui una sola delle due parti
    # è scesa senza provviste, contro quelle in cui tutte e due erano rifornite. Perse e vinte dal giocatore.
    def affamato(b, chi):
        return (b.get("privazione_" + chi) or 0) > 0
    senza = [b for b in concluse if affamato(b, GIOCATORE) and not affamato(b, AVVERSARIO)]
    rifornite = [b for b in concluse if not affamato(b, GIOCATORE) and not affamato(b, AVVERSARIO)]
    contro = [b for b in concluse if affamato(b, AVVERSARIO) and not affamato(b, GIOCATORE)]
    m["battaglie_senza_provviste"] = len(senza)
    m["battaglie_senza_provviste_pct"] = quota(len(senza), len(concluse))
    m["battaglie_senza_provviste_perse_pct"] = quota(sum(1 for b in senza if b.get("sconfitto") == GIOCATORE), len(senza))
    m["battaglie_rifornite_perse_pct"] = quota(sum(1 for b in rifornite if b.get("sconfitto") == GIOCATORE), len(rifornite))
    m["battaglie_contro_chi_e_senza_provviste"] = len(contro)
    m["battaglie_contro_chi_e_senza_provviste_pct"] = quota(len(contro), len(concluse))
    m["battaglie_contro_chi_e_senza_provviste_vinte_pct"] = quota(
        sum(1 for b in contro if b.get("sconfitto") == AVVERSARIO), len(contro))
    m["battaglie_rifornite_vinte_pct"] = quota(sum(1 for b in rifornite if b.get("sconfitto") == AVVERSARIO), len(rifornite))
    # I quartieri generali.
    m["aperture_col_quartier_generale_avversario_scoperto"] = somma("apertura_scoperta")
    m["aperture_col_proprio_quartier_generale_scoperto"] = somma("apertura_scoperta_propria")
    m["prese_senza_battaglia"] = somma("presa_senza_battaglia")
    # Il traguardo è scritto per duemila campagne: il conto assoluto cresce coi semi del tronco (incarico 42).
    m["prese_senza_battaglia_per_duemila_campagne"] = round(2000 * m["prese_senza_battaglia"] / len(campagne), 1) if campagne else None
    m["occupazioni_del_proprio_quartier_generale_per_cento_campagne"] = quota(
        somma("occupazioni_del_proprio_quartier_generale"), len(campagne))
    m["occupazioni_respinte_pct"] = quota(somma("occupazioni_respinte"), somma("occupazioni_del_proprio_quartier_generale"))
    m["giornate_col_quartier_generale_scoperto_per_campagna"] = media(
        [c["misure"].get("giornate_col_quartier_generale_scoperto", 0) for c in campagne])
    m["giornate_fronte_a_fronte_per_campagna"] = media([c["misure"].get("giornate_fronte_a_fronte", 0) for c in campagne])
    m["giornate_accanto_al_quartier_generale_avversario_per_campagna"] = media(
        [c["misure"].get("giornate_accanto_al_quartier_generale_avversario", 0) for c in campagne])
    attesa = sum(1 for c in campagne if c["conclusione"] == "inverno" and not c["battaglie"]
                 and c["misure"].get("giornate_accanto_al_quartier_generale_avversario", 0) >= GIORNATE_D_ATTESA)
    m["campagne_d_attesa"] = attesa
    m["campagne_d_attesa_pct"] = quota(attesa, len(campagne))
    # Le ATTESE: le campagne in cui un gruppo armato del giocatore resta accanto al quartier generale avversario
    # per almeno GIORNATE_D_ATTESA chiusure. Un'attesa è «senza battaglia» se finisce con l'inverno e da quando
    # l'attesa comincia non nasce più una battaglia: è il difetto di chi aspetta e non combatte (S32c).
    attese = [c for c in campagne
              if c["misure"].get("giornate_accanto_al_quartier_generale_avversario", 0) >= GIORNATE_D_ATTESA]
    ferme = [c for c in attese if c["conclusione"] == "inverno" and not any(
        b.get("giorno", 0) > c["misure"].get("prima_giornata_accanto_al_quartier_generale_avversario", 0)
        for b in c["battaglie"])]
    m["attese"] = len(attese)
    m["attese_pct"] = quota(len(attese), len(campagne))
    m["attese_senza_battaglia"] = len(ferme)
    m["attese_senza_battaglia_pct"] = quota(len(ferme), len(attese))
    m["attese_finite_con_l_inverno_pct"] = quota(sum(1 for c in attese if c["conclusione"] == "inverno"), len(attese))
    # PERCHÉ LA SORTITA NON SCATTA (incarico 40): che cosa ne decide chi presidia il quartier generale avversario in
    # ogni giornata in cui un gruppo armato del giocatore gli sta accanto (`StrategaDiFronte.EsitoDellaSortita`).
    prefisso = "sortita_"
    motivi = sorted({k for c in campagne for k in c["misure"] if k.startswith(prefisso)})
    giornate_d_assedio = sum(somma(k) for k in motivi)
    m["giornate_d_assedio"] = giornate_d_assedio
    m["sortita_per_motivo_pct"] = {k[len(prefisso):]: quota(somma(k), giornate_d_assedio) for k in motivi}
    # L'ANDIRIVIENI dello stratega (S37i): delle marce compiute dai gruppi armati avversari, quelle che ripetono la
    # marcia di due marce prima, senza una battaglia in mezzo; e quelle che disfano la precedente.
    m["marce_avversarie"] = somma("marce_avversarie")
    m["passi_disfatti_avversari_pct"] = quota(somma("passi_disfatti_avversari"), somma("marce_avversarie"))
    m["andirivieni_avversari_pct"] = quota(somma("andirivieni_avversari"), somma("marce_avversarie"))
    m["giornate_senza_provviste_per_campagna"] = media([c["misure"].get("giornate_senza_provviste", 0) for c in campagne])
    # Chi gioca: quanto ordina, che cosa sbaglia.
    m["ordini_per_campagna"] = media([c["misure"].get("ordini", 0) for c in campagne])
    m["giornate_con_marce_per_campagna"] = media([c["misure"].get("giornate_con_marce", 0) for c in campagne])
    m["giornate_chiuse_col_comando_per_campagna"] = media([c["misure"].get("giornate_chiuse_col_comando", 0) for c in campagne])
    m["gruppi_dimenticati_per_campagna"] = media([c["misure"].get("gruppi_dimenticati", 0) for c in campagne])
    m["marce_sbagliate_per_campagna"] = media([c["misure"].get("marce_sbagliate", 0) for c in campagne])
    m["riunioni_per_campagna"] = media([c["misure"].get("riunioni", 0) for c in campagne])
    m["richiami_impediti_per_campagna"] = media([c["misure"].get("richiami_impediti", 0) for c in campagne])
    m["gruppi_rientrati_in_patria_per_cento_campagne"] = quota(somma("gruppi_rientrati"), len(campagne))
    m["proposte_avversarie_respinte"] = somma("proposte_avversarie_respinte")
    # I due regni.
    m["anni_con_scioglimenti_pct"] = quota(sum(1 for a in anni if a["sciolti"] > 0), len(anni))
    m["misura_sciolta_per_anno"] = media([a["misura_sciolta"] for a in anni])
    m["anni_con_scioglimenti_avversari_pct"] = quota(sum(1 for a in anni if a["sciolti_avversari"] > 0), len(anni))
    m["misura_sciolta_avversaria_per_anno"] = media([a["misura_sciolta_avversaria"] for a in anni])
    m["misura_reclutata_per_anno"] = media([a["misura_reclutata"] for a in anni])
    m["mantenimento_mediana"] = mediana([a["mantenimento"] for a in anni])
    primi = [a for a in anni if a["anno"] == 1]
    ultimi = ultimi_anni(anni)
    m["forze_proprie_al_primo_anno_mediana"] = mediana([a["forze_proprie"]["misura"] for a in primi])
    m["forze_proprie_dopo_l_ultimo_anno_mediana"] = mediana([a["forze_proprie_dopo"]["misura"] for a in ultimi])
    m["forze_avversarie_al_primo_anno_mediana"] = mediana([a["forze_avversarie"]["misura"] for a in primi])
    m["forze_avversarie_dopo_l_ultimo_anno_mediana"] = mediana([a["forze_avversarie_dopo"]["misura"] for a in ultimi])
    m["unita_proprie_dopo_l_ultimo_anno_mediana"] = mediana([a["forze_proprie_dopo"]["unita"] for a in ultimi])
    m["unita_avversarie_dopo_l_ultimo_anno_mediana"] = mediana([a["forze_avversarie_dopo"]["unita"] for a in ultimi])
    # Le acquisizioni che i due regni hanno alla fine della corsa (incarico 41; RDA-245).
    m["acquisizioni_dopo_l_ultimo_anno_mediana"] = mediana([a.get("acquisizioni", 0) for a in ultimi])
    m["acquisizioni_avversarie_dopo_l_ultimo_anno_mediana"] = mediana([a.get("acquisizioni_avversarie", 0) for a in ultimi])
    # Il rapporto di forze sul fronte: ciò che parte contro ciò che l'avversario vi ha E vi fa accorrere — il
    # presidio più la riserva che il suo governo chiama (incarico 37). Il solo presidio resta accanto.
    # Si misura sui fronti che il giocatore apre: nel contrattacco il rapporto è un'altra cosa, e ha la sua riga.
    def contro(f):
        return f["forze_avversarie"]["misura"] + (f.get("riserva_accorsa") or {}).get("misura", 0)
    attacchi = [f for f in veri if f["attaccante"] == GIOCATORE]
    m["rapporto_di_forze_sul_fronte_mediana"] = mediana(
        [round(f["forze_proprie"]["misura"] / contro(f), 2) for f in attacchi if contro(f) > 0])
    m["rapporto_di_forze_col_solo_presidio_mediana"] = mediana(
        [round(f["forze_proprie"]["misura"] / f["forze_avversarie"]["misura"], 2)
         for f in attacchi if f["forze_avversarie"]["misura"] > 0])
    m["riserva_avversaria_mediana"] = mediana([(a.get("riserva_avversaria") or {}).get("misura", 0)
                                              for a in anni if fronti_dell_anno(a)])
    # IL MONDO (progetto d'insieme §4; incarico 38): i fronti dell'anno, i territori, la guerra che finisce.
    tutti = [f for a in anni for f in fronti_dell_anno(a)]
    difese = [f for f in veri if f["attaccante"] == AVVERSARIO]
    # IL FRONTE DI DIFESA VUOTO (S37h): fra i contrattacchi in cui chi difende ha vinto almeno una battaglia, quelli
    # rimasti aperti fino all'inverno; e quante giornate passano, in media, dall'ultima battaglia alla conclusione.
    respinti = [f for f in difese if any(b.get("sconfitto") == AVVERSARIO for b in f["campagna"]["battaglie"])]
    m["difese_con_una_battaglia_vinta"] = len(respinti)
    m["difese_vinte_e_aperte_fino_all_inverno_pct"] = quota(
        sum(1 for f in respinti if f["campagna"]["conclusione"] == "inverno"), len(respinti))
    m["giornate_dopo_l_ultima_battaglia_in_difesa"] = media(
        [f["campagna"]["giornate"] - max(b["giorno"] for b in f["campagna"]["battaglie"]) for f in respinti])
    m["fronti_per_anno"] = media([len(fronti_dell_anno(a)) for a in anni])
    m["anni_con_due_fronti_pct"] = quota(sum(1 for a in anni if len(fronti_dell_anno(a)) >= 2), len(anni))
    m["giornate_di_guerra_mediana"] = mediana(
        [a["giornate_di_guerra"] if a.get("giornate_di_guerra") is not None
         else max([f["chiusura"] for f in fronti_di(a)], default=0) for a in anni])
    m["fronti_aperti_dal_giocatore"] = len([f for f in tutti if f["attaccante"] == GIOCATORE])
    m["territori_presi_pct"] = quota(sum(1 for f in tutti if f["territorio_esito"] == "preso"),
                                     len([f for f in tutti if f["attaccante"] == GIOCATORE]))
    m["territori_presi_senza_difesa"] = sum(1 for f in tutti if f.get("senza_difesa"))
    m["contrattacchi"] = len(difese)
    m["contrattacchi_per_cento_anni"] = quota(len(difese), len(anni))
    m["contrattacchi_respinti_pct"] = quota(sum(1 for f in difese if f["territorio_esito"] == "tenuto"), len(difese))
    m["contrattacchi_senza_difensori_pct"] = quota(
        sum(1 for f in difese if f["forze_proprie"]["unita"] == 0), len(difese))
    m["rapporto_di_forze_nel_contrattacco_mediana"] = mediana(
        [round(f["forze_proprie"]["misura"] / f["forze_avversarie"]["misura"], 2)
         for f in difese if f["forze_avversarie"]["misura"] > 0])
    m["chiamate_per_cento_fronti"] = quota(sum(f.get("chiamate", 0) for f in tutti), len(tutti))
    m["territori_dopo_l_ultimo_anno_mediana"] = mediana(
        [a["territori_dopo"] for a in ultimi if a.get("territori_dopo") is not None])
    corse = {chiave_della_corsa(a) for a in anni}
    # Dall'incarico 42 i regni vengono uno dopo l'altro, e una corsa lunga ne può vincere due: qui il primo.
    vinte_le_guerre = [a["anno"] for a in anni if a.get("regno_vinto") and (a.get("regni_vinti_dopo") or 1) == 1]
    m["regni_vinti_pct"] = quota(len(vinte_le_guerre), len(corse))
    m["anno_del_regno_vinto_mediana"] = mediana(vinte_le_guerre)
    # IL SECONDO REGNO (RDA-253, RDA-254): quante corse lo vincono, quando, quanto dura, e quante volte attacca lui.
    primo = {chiave_della_corsa(a): a["anno"] for a in anni if a.get("regno_vinto") and (a.get("regni_vinti_dopo") or 1) == 1}
    secondo = {chiave_della_corsa(a): a["anno"] for a in anni if a.get("regno_vinto") and (a.get("regni_vinti_dopo") or 1) == 2}
    m["secondi_regni_vinti_pct"] = quota(len(secondo), len(corse))
    m["anno_del_secondo_regno_vinto_mediana"] = mediana(list(secondo.values()))
    m["anni_contro_il_secondo_regno_mediana"] = mediana([secondo[c] - primo[c] for c in secondo if c in primo])
    col_secondo = [a for a in anni if a["anno"] > primo.get(chiave_della_corsa(a), a["anno"])]
    m["anni_col_secondo_regno"] = len(col_secondo)
    # IL PASSAGGIO ALLA FASE ANTICA (01 §2.6.3; RDA-257): quante corse vi arrivano, in che anno, e a che punto della
    # partita, contata fino all'ultimo anno giocato.
    passaggio = {}
    for a in anni:
        if a.get("fase_antica"):
            c = chiave_della_corsa(a)
            passaggio[c] = min(a["anno"], passaggio.get(c, a["anno"]))
    fine = {chiave_della_corsa(a): a["anno"] for a in ultimi}
    m["passaggi_di_fase_pct"] = quota(len(passaggio), len(corse))
    m["anno_del_passaggio_mediana"] = mediana(list(passaggio.values()))
    m["passaggio_a_quale_punto_pct_mediana"] = mediana([round(100 * passaggio[c] / fine[c]) for c in passaggio])
    m["attacchi_del_secondo_regno_per_cento_anni"] = quota(
        sum(1 for a in col_secondo for f in fronti_dell_anno(a) if f["attaccante"] == AVVERSARIO), len(col_secondo))
    # LE FORTEZZE (01 §5.14.3, §8 bis; RDA-250, RDA-251): i territori difesi che ne hanno una, e quelli da prendere.
    def con(f, chiave):
        return (f["campagna"]["misure"].get(chiave) or 0) > 0
    fortificate = [f for f in difese if con(f, "fortezza_propria")]
    m["difese_con_la_fortezza"] = len(fortificate)
    m["difese_con_la_fortezza_tenute_pct"] = quota(sum(1 for f in fortificate if f["territorio_esito"] == "tenuto"), len(fortificate))
    nude = [f for f in difese if not con(f, "fortezza_propria")]
    m["difese_senza_fortezza_tenute_pct"] = quota(sum(1 for f in nude if f["territorio_esito"] == "tenuto"), len(nude))
    assedi = [f for f in attacchi if con(f, "fortezza_avversaria")]
    m["assedi"] = len(assedi)
    m["assedi_con_la_fortezza_presa_pct"] = quota(sum(1 for f in assedi if con(f, "fortezza_presa")), len(assedi))
    m["assedi_vinti_pct"] = quota(sum(1 for f in assedi if f["campagna"].get("vincitore") == GIOCATORE), len(assedi))
    m["assedi_con_una_sortita_pct"] = quota(sum(1 for f in assedi if con(f, "sortite_della_guarnigione")), len(assedi))
    m["rendita_dopo_l_ultimo_anno_mediana"] = mediana([a["rendita"] for a in ultimi if a.get("rendita") is not None])
    m["rendita_avversaria_dopo_l_ultimo_anno_mediana"] = mediana(
        [a["rendita_avversaria"] for a in ultimi if a.get("rendita_avversaria") is not None])
    # L'ANNO DELLE SOLE RECLUTE (incarico 39; RDA-224): chi ha perduto l'esercito ha in armi soltanto ciò che ha
    # reclutato d'inverno. Dalla build 39 può aprire il fronte; il profilo dice se lo fa (`sole_reclute`).
    m["anni_senza_fronti_pct"] = quota(sum(1 for a in anni if not fronti_dell_anno(a)), len(anni))
    reclute = [a for a in anni if a.get("sole_reclute")]
    aperti = [a for a in reclute if a["sole_reclute"] == "apre"]
    m["anni_delle_sole_reclute_pct"] = quota(len(reclute), len(anni))
    m["anni_delle_sole_reclute_con_un_fronte_pct"] = quota(len(aperti), len(reclute))
    delle_reclute = [f for a in aperti for f in fronti_dell_anno(a)[:]
                     if f["attaccante"] == GIOCATORE and not f.get("senza_difesa")]
    m["fronti_delle_sole_reclute"] = len(delle_reclute)
    m["fronti_delle_sole_reclute_vinti_pct"] = quota(
        sum(1 for f in delle_reclute if f["campagna"].get("vincitore") == GIOCATORE), len(delle_reclute))
    m["fronti_delle_sole_reclute_perduti_pct"] = quota(
        sum(1 for f in delle_reclute if f["campagna"].get("vincitore") == AVVERSARIO), len(delle_reclute))
    # Le notizie.
    scelte = [a for a in anni if a.get("fronte_davvero_piu_debole") is not None]
    m["fronte_davvero_piu_debole_pct"] = quota(sum(1 for a in scelte if a["fronte_davvero_piu_debole"]), len(scelte))
    # Gli invarianti.
    m["anni_con_violazioni"] = sum(1 for a in anni if a["violazioni"])
    return m


def per_anno(anni):
    """La crescita delle forze dei due regni, anno per anno: le mediane a ogni primavera."""
    esito = collections.OrderedDict()
    for anno in sorted({a["anno"] for a in anni}):
        suoi = [a for a in anni if a["anno"] == anno]
        veri = [f for a in suoi for f in fronti_di(a) if not f.get("senza_difesa")]
        campagne = [f["campagna"] for f in veri]
        esito[str(anno)] = collections.OrderedDict(
            corse=len(suoi),
            forze_proprie=mediana([a["forze_proprie"]["misura"] for a in suoi]),
            unita_proprie=mediana([a["forze_proprie"]["unita"] for a in suoi]),
            forze_avversarie=mediana([a["forze_avversarie"]["misura"] for a in suoi]),
            unita_avversarie=mediana([a["forze_avversarie"]["unita"] for a in suoi]),
            forze_avversarie_sul_fronte=mediana([f["forze_avversarie"]["misura"] for f in veri if f["attaccante"] == GIOCATORE]),
            territori=mediana([a["territori"] for a in suoi if a.get("territori") is not None]),
            giornate_di_guerra=mediana([a["giornate_di_guerra"] for a in suoi if a.get("giornate_di_guerra") is not None]),
            campagne_vinte_pct=quota(sum(1 for c in campagne if c.get("vincitore") == GIOCATORE), len(campagne)),
            campagne_perse_pct=quota(sum(1 for c in campagne if c.get("vincitore") == AVVERSARIO and c["conclusione"] != "richiamo"), len(campagne)),
            battaglie=media([len(c["battaglie"]) for c in campagne]))
    return esito


def notizie(anni):
    """Quanto le notizie dicono il vero: per arrivo, quante contengono ciò che la primavera mostra, e quanto sono larghe."""
    esito = collections.OrderedDict()
    for arrivo in range(1, 6):
        tutte = [n for a in anni for n in a["notizie"] if n["arrivo"] == arrivo and n["vero"] >= 0]
        if not tutte:
            continue
        esito[str(arrivo)] = collections.OrderedDict(
            notizie=len(tutte),
            contengono_il_vero_pct=quota(sum(1 for n in tutte if n["minimo"] <= n["vero"] <= n["massimo"]), len(tutte)),
            ampiezza_media=media([n["massimo"] - n["minimo"] for n in tutte]),
            scarto_medio=media([abs((n["minimo"] + n["massimo"]) / 2 - n["vero"]) for n in tutte]),
            livello_medio=media([n["livello"] for n in tutte]))
    return esito


def metriche(intestazione, anni, origine=None):
    """Tutte le grandezze di una corsa: per profilo, per fronte, per anno, per ramo di ogni bivio."""
    tronco = [a for a in anni if not a.get("bivio")]
    m = collections.OrderedDict(formato=2, intestazione=intestazione, origine=origine or {})
    m["profili"] = collections.OrderedDict()
    for profilo in intestazione["profili"]:
        suoi = [a for a in tronco if a["profilo"] == profilo]
        if not suoi:
            continue
        voce = misure(suoi)
        voce["per_fronte"] = collections.OrderedDict(
            (fronte, misure(suoi, territorio=fronte))
            for fronte in sorted({f["territorio"] for a in suoi for f in fronti_di(a) if f.get("territorio")}))
        voce["per_anno"] = per_anno(suoi)
        voce["notizie"] = notizie(suoi)
        m["profili"][profilo] = voce
    # TUTTI I PROFILI DEL TRONCO INSIEME (incarico 39): le grandezze che non sono di un modo di giocare ma del
    # gioco — quanto pesa in battaglia scendere senza provviste — si leggono su tutte le battaglie del tronco.
    m["tutti_i_profili"] = misure(tronco)
    m["bivi"] = collections.OrderedDict()
    for bivio in intestazione["bivi"]:
        suoi = [a for a in anni if a.get("bivio") == bivio]
        voce = collections.OrderedDict()
        for profilo in sorted({a["profilo"] for a in suoi}, key=intestazione["profili"].index if all(
                a["profilo"] in intestazione["profili"] for a in suoi) else None):
            rami = collections.OrderedDict()
            ordine = []
            for a in suoi:
                if a["profilo"] == profilo and a["ramo"] not in ordine:
                    ordine.append(a["ramo"])
            for ramo in ordine:
                rami[ramo] = misure([a for a in suoi if a["profilo"] == profilo and a["ramo"] == ramo])
            voce[profilo] = rami
        m["bivi"][bivio] = voce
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
                giornate_mediana=mediana([x["giornate"] for x in c]),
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
            _, anni = leggi(cartella)
            esiti[nome] = misure(anni)[d["grandezza"]] or 0
            comprimi(cartella)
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
    intestazione, anni = leggi(args.uscita)
    origine = collections.OrderedDict(
        commit=commit(), data=time.strftime("%Y-%m-%d %H:%M:%S"), secondi_delle_corse=round(secondi, 1),
        impronta_dei_profili=impronta(args.profili), impronta_del_piano=impronta(args.piano),
        righe=len(anni))
    m = metriche(intestazione, anni, origine)
    if con_specchio:
        m["specchio"] = specchio(args.campagne_a_specchio, args.uscita)
    scrivi(args.uscita, m)
    comprimi(args.uscita)
    return m


def scrivi(cartella, m):
    cartella.mkdir(parents=True, exist_ok=True)
    (cartella / "metriche.json").write_text(json.dumps(m, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    (cartella / "rapporto.md").write_text(rapporto(m, m.get("specchio")) + "\n", encoding="utf-8")


def main():
    analizzatore = argparse.ArgumentParser(description="Il bilanciamento in uno strumento solo.")
    analizzatore.add_argument("comando", choices=["corri", "rapporto", "confronta", "base", "ritrova", "specchio",
                                                   "traguardi"])
    analizzatore.add_argument("argomento", nargs="?")
    analizzatore.add_argument("--piano", type=pathlib.Path, default=BILANCIAMENTO / "piano.json")
    analizzatore.add_argument("--profili", type=pathlib.Path, default=BILANCIAMENTO / "profili.json")
    analizzatore.add_argument("--uscita", type=pathlib.Path, default=BILANCIAMENTO / "ultima-corsa")
    analizzatore.add_argument("--campagne-a-specchio", type=int, default=600)
    analizzatore.add_argument("--senza-compilare", action="store_true")
    args = analizzatore.parse_args()
    args.piano, args.profili, args.uscita = args.piano.resolve(), args.profili.resolve(), args.uscita.resolve()

    if args.comando == "traguardi":
        return traguardi(args)
    if args.comando == "rapporto":
        cartella = pathlib.Path(args.argomento or args.uscita).resolve()
        intestazione, anni = leggi(cartella)
        vecchie = json.loads((cartella / "metriche.json").read_text(encoding="utf-8")) if (cartella / "metriche.json").exists() else {}
        m = metriche(intestazione, anni, vecchie.get("origine"))
        m["specchio"] = misure_dello_specchio(cartella) or vecchie.get("specchio")
        scrivi(cartella, m)
        print(f"scritti {cartella / 'metriche.json'} e {cartella / 'rapporto.md'}")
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
        return 0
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
