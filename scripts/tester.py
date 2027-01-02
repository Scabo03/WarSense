#!/usr/bin/env python3
"""IL TESTER CON VOICEOVER, rifatto (incarico 36) e portato nel mondo (incarico 38): una PARTITA INTERA del regno
giocata attraverso l'interfaccia, come la gioca una persona che ascolta.

Che cosa fa. Con VoiceOver acceso, attraverso il pilota (`Applicazione/Esplorazione/SessioneInterattivaTest.swift`):
apre un regno nuovo e sceglie la difficoltà; in primavera ascolta le notizie, tiene in patria la formazione non
armata, passa alla schermata delle campagne e apre un fronte contro un territorio — la capitale se vi si arriva,
poi l'interno, poi il confine che le notizie danno più debole —; sulla mappa DÀ ORDINI OGNI GIORNATA a ogni gruppo
che attende — il primo
giorno riordina gli assetti del gruppo più grosso; i gruppi armati marciano verso il quartier generale avversario
girando attorno alle formazioni armate che la mappa mostra, e VI ENTRANO; il più piccolo resta di guardia sul
proprio; se il proprio quartier generale è occupato il gruppo più vicino torna; la ricognizione esplora; chi non
combatte fa strada — ascolta ciò che ogni chiusura di giornata annuncia; COMBATTE OGNI BATTAGLIA FINO ALLA FINE;
ascolta la dichiarazione di conclusione, che dice che ne è del territorio, torna alle campagne e di lì in patria;
d'inverno ascolta le notizie a ogni schermata, paga il mantenimento dei miglioramenti, addestra un reparto il primo
inverno, ordina le leve che può pagare; e ricomincia, per gli anni chiesti.

IL MONDO (incarico 38; 01 §5.6.9, §5.6.10; progetto d'insieme §4, §5.2). Con `secondo_fronte=dopo`, vinto un fronte
prima della giornata 60, ne apre un altro nello stesso anno. Con `secondo_fronte=insieme` tiene in patria il gruppo
armato più piccolo, apre il primo fronte con gli altri, torna in patria, destina quel gruppo e apre con lui un
secondo fronte, su cui sta in difesa: gioca il secondo finché il calendario lo BLOCCA sull'altro (ne ascolta
l'avviso e il blocco), poi porta avanti il primo, e così via. Se in primavera l'avversario ha aperto un fronte
contro un territorio preso, con `difendi=si` (di serie) chiama dalla patria i gruppi armati, uno alla volta, chiude
le giornate del viaggio e difende; conclusa la difesa apre il proprio fronte, se restano giornate. Con `difendi=no`
non chiama nessuno, apre il proprio fronte e porta avanti l'altro quando il calendario lo chiede.

Non conosce lo stato del gioco se non per ciò che si sente e si legge: le etichette degli elementi, gli annunci,
l'informazione di stato. Ciò che non riesce a fare lo scrive nel diario come BLOCCO, col punto in cui è accaduto.

Fino alla build 35 il tester dava ordini nelle prime dodici giornate di ogni campagna e chiudeva le altre col
comando: quel programma è `scripts/tester-fino-alla-build-35.py`. I lanciatori degli incarichi dal 28 al 34
(`Incarichi/*-prodotti/tester/corri.sh`) chiamavano `scripts/tester.py` con gli argomenti di allora: chi volesse
rifare una di quelle sessioni vi indichi il programma di prima.

I MODI DI GIOCARE (incarico 37; progetto d'insieme §10.7): perché le partite non si ripetano, il tester ha più
di un modo di condurre i gruppi armati, e li si sceglie con `modo=`.
  assalto        (di serie) marcia sul quartier generale avversario e vi entra; il più piccolo resta di guardia.
  senza_guardia  come l'assalto, ma nessuno resta sul proprio quartier generale.
  attesa         marcia fino accanto al quartier generale avversario e NON vi entra: aspetta lì.
  difesa         non esce: ogni gruppo armato sta sul proprio quartier generale o gli torna accanto.

Uso:
  python3 scripts/tester.py <cartella del pilota> [anni=2] [primo_fronte=guado|istmo|pianura_lunga]
                            [giornate=90] [turni=40] [rapido=si|no] [modo=assalto|senza_guardia|attesa|difesa]
                            [ordini_fino_a=N] [difficolta=facile|media|difficile] [secondo_fronte=mai|dopo|insieme]
                            [difendi=si|no] [cambia_difficolta=facile|media|difficile] [fino_al_blocco=si|no]
                            [chiama_e_ferma=si|no] [scorte=si|no] [rinforza=si|no] [costruisce=si|no]
                            [assedio=assalta|blocca] [riprendi=si|no] [comincia=primavera|inverno]
`rinforza=si`, `costruisce=si`, `assedio=blocca` (incarico 42): chi resta fermo rinforza la postazione; alla prima schermata
dell'inverno si ordina una fortezza sul primo territorio che la scelta offre; davanti a una fortezza che ha la guarnigione
si aspetta la sortita invece di assaltarla. `acquisisce_tutte=si` ordina in un inverno tutte quelle dell'elenco che può pagare. `riprendi=si` riprende il regno salvato, messo nel simulatore da
`TESTER_PREPARA`; `comincia=inverno` non apre fronti nel primo anno giocato.
`scorte=si`: in primavera, prima di aprire i fronti, compra scorte e derrate dal comando della patria (incarico 40).
`cambia_difficolta=L`: nel primo inverno cambia la difficoltà del regno al livello L, dal comando della patria.
`ordini_fino_a=N`: dalla giornata N+1 il tester non dà più ordini e chiude ogni giornata col comando «Chiudi la
giornata», come chi aspetta o difende e non ha altro da ordinare (il passo sempre possibile, 01 §5.6.0.6); una
battaglia che nasce la combatte lo stesso. Serve ai modi «attesa» e «difesa», che altrimenti danno un ordine a ogni
gruppo per novanta giornate: quasi un'ora e mezza per anno.
Il diario va in <cartella>/diario.jsonl, oppure dove dice TESTER_DIARIO; alla fine stampa i conti della partita.
Lo lancia `scripts/sessione-da-tester.sh`, che accende il simulatore e il pilota.
"""
import collections
import heapq
import json
import os
import pathlib
import re
import sys
import time

CARTELLA = pathlib.Path(sys.argv[1])
OPZIONI = dict(o.split("=", 1) for o in sys.argv[2:] if "=" in o)
ANNI = int(OPZIONI.get("anni", "2"))
PRIMO_FRONTE = OPZIONI.get("primo_fronte")
GIORNATE_MASSIME = int(OPZIONI.get("giornate", "90"))
TURNI_MASSIMI = int(OPZIONI.get("turni", "40"))
DIARIO = pathlib.Path(os.environ.get("TESTER_DIARIO") or CARTELLA / "diario.jsonl")
RAPIDO = OPZIONI.get("rapido", "si") != "no"
MODI = ("assalto", "senza_guardia", "attesa", "difesa")
MODO = OPZIONI.get("modo", "assalto")
ORDINI_FINO_A = int(OPZIONI.get("ordini_fino_a", "0")) or None
if MODO not in MODI:
    sys.exit(f"tester: modo «{MODO}» sconosciuto; i modi sono: {', '.join(MODI)}")
LIVELLI = ("facile", "media", "difficile")
DIFFICOLTA = OPZIONI.get("difficolta", "media")
CAMBIA_DIFFICOLTA = OPZIONI.get("cambia_difficolta")
SECONDO_FRONTE = OPZIONI.get("secondo_fronte", "mai")
DIFENDI = OPZIONI.get("difendi", "si") != "no"
SCORTE = OPZIONI.get("scorte", "no") == "si"
# Le scelte della build 41 (incarico 41): `forza=si` forza la marcia dei gruppi armati quando fa arrivare oggi dove
# servirebbero più giorni, e riposa chi è stanco se nessuno gli sta accanto; `agguato=si` mette in agguato chi resta
# fermo — la guardia, chi difende, chi aspetta — e rinnova l'ordine; `acquisisce=Nome,Nome` ordina d'inverno la prima
# acquisizione dell'elenco che la schermata offre, col nome che si legge.
FORZA = OPZIONI.get("forza", "no") == "si"
AGGUATO = OPZIONI.get("agguato", "no") == "si"
# Le scelte della build 42 (incarico 42).
RINFORZA = OPZIONI.get("rinforza", "no") == "si"
COSTRUISCE = OPZIONI.get("costruisce", "no") == "si"
ASSEDIO = OPZIONI.get("assedio", "assalta")
RIPRENDI = OPZIONI.get("riprendi", "no") == "si"
COMINCIA = OPZIONI.get("comincia", "primavera")
if ASSEDIO not in ("assalta", "blocca") or COMINCIA not in ("primavera", "inverno"):
    sys.exit("tester: assedio vale assalta o blocca, comincia primavera o inverno")
ACQUISISCE_TUTTE = OPZIONI.get("acquisisce_tutte", "no") == "si"
ACQUISISCE = [x for x in OPZIONI.get("acquisisce", "").split(",") if x]
# Con `fino_al_blocco=si` la partita finisce al primo blocco del calendario: serve a riascoltare, in pochi minuti,
# l'avviso e il blocco di due fronti aperti insieme.
FINO_AL_BLOCCO = OPZIONI.get("fino_al_blocco", "no") == "si"
# Con `chiama_e_ferma=si` (insieme a `secondo_fronte=insieme`) la formazione tenuta in patria non apre un secondo
# fronte: la si CHIAMA sul primo dalla schermata delle campagne, si giocano le giornate del viaggio fino al suo
# arrivo, e la partita finisce. Serve ad ascoltare in pochi minuti la chiamata dalla patria.
CHIAMA_E_FERMA = OPZIONI.get("chiama_e_ferma", "no") == "si"
# Il giorno a cui `gioca` si ferma, quando chi la chiama vuole giocare soltanto alcune giornate.
GIORNO_DI_FERMATA = None
if DIFFICOLTA not in LIVELLI or CAMBIA_DIFFICOLTA not in LIVELLI + (None,):
    sys.exit(f"tester: livello di difficoltà sconosciuto; i livelli sono: {', '.join(LIVELLI)}")
if SECONDO_FRONTE not in ("mai", "dopo", "insieme"):
    sys.exit(f"tester: secondo_fronte «{SECONDO_FRONTE}» sconosciuto; vale mai, dopo o insieme")
# Il modo in cui si conduce il fronte su cui si è, quando non è quello chiesto: la difesa, sul fronte che ha
# aperto l'avversario e sul secondo dei due fronti aperti insieme.
MODO_DEL_FRONTE = None
# Oltre questa giornata il tester non apre un altro fronte nello stesso anno: non resterebbe il tempo di condurlo.
ULTIMA_GIORNATA_PER_APRIRE = 60

PROPRIO = re.compile(r"\btu(o|a|oi|e) ")
TERRITORI = {"guado": "del guado", "istmo": "dell'istmo", "pianura_lunga": "della pianura lunga",
             "selva": "della selva", "capitale": "della capitale",
             # Il secondo regno (incarico 42).
             "colline": "delle colline", "delta": "del delta", "altopiano": "dell'altopiano", "valico": "del valico",
             "citta_alta": "della città alta",
             # Il regno lontano, e la patria su cui l'avversario marcia (incarico 43).
             "steppa": "della steppa", "laguna": "della laguna", "miniere": "delle miniere", "gole": "delle gole",
             "rocca": "della rocca", "patria": "della patria"}
FRONTI = {t: "fronte " + nome for t, nome in TERRITORI.items()}
CAMPAGNE = "Campagne"
APRI_UN_FRONTE = "Apri un fronte"
TORNA_ALLE_CAMPAGNE = "Torna alle campagne"
TORNA_IN_PATRIA = "Torna in patria"
BLOCCATO = "Fronte bloccato"
P_MARCIA = "Marcia: scegli la casella sulla mappa"
P_PRESIDIO = "Presidia: resta fermo in guardia"
P_SOSTA = "Sosta con raccolta: resta fermo e raccogli provviste"
P_ESPLORA = "Esplora la zona"
P_APRI = "Apri la battaglia"
P_CHIUDI = "Chiudi il pannello"
P_AGGUATO = "Mettiti in agguato: da domani l'avversario non ti vede, se l'ordine si rinnova"
P_RESTA_IN_AGGUATO = "Resta in agguato: l'avversario continua a non vederti"
P_FORZA = "Forza la marcia: arriva oggi dove servirebbero più giorni, e si stanca"
P_RIPOSO = "Riposa: resta fermo, e la stanchezza passa"
P_MANUTENZIONE = "Ripara le macchine: resta fermo, e tornano efficienti"   # incarico 43
P_RIORDINA = "Riordina gli assetti"
P_RINFORZA = "Rinforza la postazione: da domani chi vi attacca qui fa meno danno, finché non ti sposti"
BATTAGLIA_IN = re.compile(r"[Bb]attaglia in sospeso(?: da imboscata)? in riga (\d+), casella (\d+)")
CHIUDI_GIORNATA = "Chiudi la giornata"
REGISTRO = "Registro del fronte"
CONCLUSA = "Fronte concluso"
RISERVA = re.compile(r"^(monete di bronzo|uomini|metalli|materiale da costruzione|animali): \d+$")
RIGA_FORZE = re.compile(r"^(\w+), (gruppo armato|formazione di ricognizione|formazione non armata)"
                        r"(, reclute dell'inverno)?: (.*)\. ([^.]+)$")
NOTIZIA = re.compile(r"^Sul (fronte [^,]+), ([^:]+): (?:l'avversario ha )?fra (\d+) e (\d+)")

CONTI = collections.Counter()
# I gruppi che il tester ha già riordinato in questa partita: gli assetti restano da un anno all'altro.
RIORDINATI = set()


# ------------------------------------------------------------------ il canale col pilota

class Canale:
    """I comandi al pilota e i suoi esiti. Gli esiti si leggono dal punto in cui si era arrivati: in una partita
    intera il file cresce a decine di megabyte, e rileggerlo da capo a ogni attesa lo renderebbe la cosa più lenta."""

    def __init__(self, cartella):
        self.comandi = cartella / "comandi.jsonl"
        self.esiti = cartella / "esiti.jsonl"
        self.posizione = 0
        self.resto = b""
        self.numero = len(self.comandi.read_text(encoding="utf-8").splitlines()) if self.comandi.exists() else 0

    def _nuovi(self):
        if not self.esiti.exists():
            return []
        with self.esiti.open("rb") as f:
            f.seek(self.posizione)
            dati = f.read()
            self.posizione = f.tell()
        righe = (self.resto + dati).split(b"\n")
        self.resto = righe.pop()
        esiti = []
        for riga in righe:
            try:
                esiti.append(json.loads(riga))
            except json.JSONDecodeError:
                pass
        return esiti

    def manda(self, comando, attesa=240):
        self.numero += 1
        comando = dict(comando, n=self.numero)
        with self.comandi.open("a", encoding="utf-8") as f:
            f.write(json.dumps(comando, ensure_ascii=False) + "\n")
        limite = time.time() + attesa
        while time.time() < limite:
            for esito in self._nuovi():
                if esito.get("n") == self.numero:
                    return esito
                if esito.get("azione") in ("fine", "inerzia"):
                    return {"n": self.numero, "errore": "il pilota è finito"}
            time.sleep(0.1)
        return {"n": self.numero, "errore": "nessun esito"}


CANALE = None


def cmd(c, attesa=240):
    CONTI["comandi_al_pilota"] += 1
    return CANALE.manda(c, attesa)


SEGNAPOSTO = "‼️"   # `Testi.segnaposto`: una frase che manca dai testi


def diario(tipo, **dati):
    riga = json.dumps(dict(tipo=tipo, ora=time.strftime("%H:%M:%S"), **dati), ensure_ascii=False)
    with DIARIO.open("a", encoding="utf-8") as f:
        f.write(riga + "\n")
    if SEGNAPOSTO in riga and tipo != "BLOCCO":  # incarico 43: letto sull'iPad, e nessuno lo cercava
        i = riga.index(SEGNAPOSTO)
        blocco("si legge il segno di una frase che manca dai testi", attorno=riga[max(0, i - 80):i + 60])


def blocco(dove, **dati):
    """Qualcosa che il tester voleva fare e non è riuscito a fare: è ciò che il resoconto riporta per primo."""
    CONTI["blocchi"] += 1
    diario("BLOCCO", dove=dove, **dati)


def sentito(e):
    """Ciò che si è sentito dopo un'azione: le pronunce intere lette dagli appunti, dove ci sono, poi quelle che il
    servizio delle prove tronca a 64 caratteri."""
    piene = [x.get("testo", "") for x in e.get("intere", []) if x.get("testo")]
    return " | ".join(piene + [a for a in e.get("ascoltate", []) if not any(p.startswith(a[:60]) for p in piene)]) \
        or e.get("dopo", "")


def attiva(ascolto=1.2, intere=False, quiete=None, lento=False, **chi):
    """Attiva un elemento col doppio tocco. Con «rapido» il pilota dà il solo doppio tocco, sull'elemento, senza il
    tocco di fuoco che lo precede: VoiceOver porta il fuoco su ciò che sta sotto il dito e lo attiva, e l'attivazione
    dura meno di un secondo invece di sei (con VoiceOver acceso il tocco sintetico ne costa cinque). Con «lento» la
    via ordinaria: tocco, poi doppio tocco."""
    c = dict({"azione": "attiva", "ascolto": ascolto}, **chi)
    if RAPIDO and not lento:
        c.update(rapido=True)
    if intere:
        c["intere"] = "ogni"
    if quiete:
        c["quiete"] = quiete
    e = cmd(c)
    CONTI["attivazioni"] += 1
    if e.get("rapido"):
        CONTI["attivazioni_rapide"] += 1
    if e.get("errore") and "non toccato" in str(e.get("errore")) and RAPIDO and not lento:
        # L'elemento è rimasto fuori dalla finestra o coperto anche dopo avervi portato il fuoco: lo si dice, e si
        # riprova per la via ordinaria — tocco, poi doppio tocco —, in cui è XCUITest a portarlo in vista.
        diario("attivazione_riprovata", chi=chi, errore=e.get("errore"), percorso=e.get("fuoco_percorso"))
        CONTI["attivazioni_riprovate"] += 1
        c.pop("rapido", None)
        e = cmd(c)
    if e.get("errore"):
        CONTI["attivazioni_non_riuscite"] += 1
    return e


class PartitaFerma(Exception):
    """Il gioco non è dove il tester crede: si ferma, invece di giocare un anno che non c'è."""


def etichette():
    righe = cmd({"azione": "albero", "ascolto": 0.1}).get("albero", [])
    return [re.sub(r" \[.*$", "", r) for r in righe]


def albero_con_valori():
    return cmd({"azione": "albero", "ascolto": 0.1}).get("albero", [])


def letta_per_intero():
    """La schermata letta dall'inizio alla fine come la legge VoiceOver, con le pronunce intere."""
    e = cmd({"azione": "giro", "ascolto": 0.3, "intere": True}, attesa=900)
    piene, troncate = e.get("pronunce_intere", []), e.get("pronunce", [])
    return [(piene[i] if i < len(piene) and piene[i] else t) for i, t in enumerate(troncate)]


def tocco_magico(bersagli=(REGISTRO, "Fine del turno", CHIUDI_GIORNATA), ascolto=4.0):
    """L'informazione di stato: il doppio tocco a due dita, su un elemento che ha coordinate."""
    nomi = etichette()
    if P_CHIUDI in nomi and not any(n in nomi for n in bersagli):
        attiva(etichetta=P_CHIUDI, tipo="pulsante", ascolto=0.5)  # un pannello rimasto aperto copre la mappa
        nomi = etichette()
    bersaglio = next((n for n in bersagli if n in nomi), None)
    if not bersaglio:
        # Senza un pulsante visibile il tocco a due dita non ha coordinate su cui cadere.
        return ""
    c = {"azione": "multi_tocco", "tocchi": 2, "dita": 2, "etichetta": bersaglio, "tipo": "pulsante",
         "ascolto": ascolto, "intere": "ogni"}
    e = cmd(c)
    if e.get("errore"):
        time.sleep(2)
        e = cmd(c)
    return sentito(e)


# ------------------------------------------------------------------ la mappa, come si legge

def caselle(nomi=None):
    """Le caselle della mappa come si leggono: (riga, casella) -> il resto dell'etichetta."""
    out = {}
    for n in nomi if nomi is not None else etichette():
        m = re.match(r"^riga (\d+), casella (\d+), (.*)$", n)
        if m:
            out.setdefault((int(m.group(1)), int(m.group(2))), m.group(3))
    return out


def atomi_in(testo):
    return sum(int(x) for x in re.findall(r"(\d+) atom[oi] di", testo))


def proprio_in(etichetta):
    """Il proprio gruppo che sta in una casella, se c'è: nome, se è armato, se attende, atomi. In una casella che
    ospita anche una formazione avversaria l'etichetta comincia da quella: il proprio gruppo si cerca dov'è. «Tuo
    quartier generale» non è un gruppo."""
    for m in PROPRIO.finditer(etichetta):
        testo = etichetta[m.start():]
        if testo.startswith("tuo quartier generale"):
            continue
        parti = testo.split(", ")
        nome = parti[0].split(" ", 1)[1] if " " in parti[0] else parti[0]
        sostegno = len(parti) > 1 and parti[1].startswith("formazione")
        return dict(nome=nome, armato=not sostegno, ricognizione=sostegno and "ricognizione" in parti[1],
                    attende=", in attesa" in testo, in_marcia="in marcia" in testo, atomi=atomi_in(testo), testo=testo)
    return None


def armata_avversaria(etichetta):
    """Vero se la casella mostra una formazione ARMATA avversaria: «formazione avversaria», senza altra categoria."""
    return re.search(r"(^|, )formazione avversaria(,|$)", etichetta) is not None


def quartieri_generali(mappa):
    mio = next((c for c, e in mappa.items() if "tuo quartier generale" in e), None)
    suo = next((c for c, e in mappa.items() if "quartier generale avversario" in e), None)
    return mio, suo


def fortezza_da_prendere(mappa):
    """La casella della fortezza avversaria finché non è presa (incarico 42): va presa prima del quartier generale. Una
    fortezza presa, o propria, non è una meta."""
    return next((c for c, e in mappa.items() if "fortezza avversaria" in e and "presa, fuori uso" not in e), None)


def costo_udito(etichetta):
    """Quanto costa entrare in una casella, per ciò che la casella dice di sé: chi ascolta sa che l'acqua e il bosco
    rallentano e che la strada aiuta, non i numeri."""
    costo = 2
    if "acqua" in etichetta or "guado" in etichetta or "fiume" in etichetta:
        costo += 4
    if "bosco" in etichetta:
        costo += 2
    if "strada" in etichetta or "via " in etichetta:
        costo -= 1
    if "strettoia" in etichetta:
        costo += 1
    return max(1, costo)


def distanze(mappa, meta, evitando=()):
    """Quanto dista ogni casella dalla meta, per ciò che la mappa dice: la via che una persona si costruisce in
    testa ascoltando le caselle. Le caselle da evitare non si attraversano."""
    d = {meta: 0}
    coda = [(0, meta)]
    while coda:
        qui, c = heapq.heappop(coda)
        if qui > d.get(c, 1e9):
            continue
        for dr, dc in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            v = (c[0] + dr, c[1] + dc)
            if v not in mappa or (v in evitando and v != meta):
                continue
            nuovo = qui + costo_udito(mappa[c])
            if nuovo < d.get(v, 1e9):
                d[v] = nuovo
                heapq.heappush(coda, (nuovo, v))
    return d


def vicine(c):
    return [(c[0] - 1, c[1]), (c[0] + 1, c[1]), (c[0], c[1] - 1), (c[0], c[1] + 1)]


# ------------------------------------------------------------------ gli ordini sulla mappa

def apri_pannello(casella):
    """Il pannello delle azioni di una casella. Se il doppio tocco rapido non lo apre — la casella è coperta, o il
    tocco è caduto altrove — lo si dice e si riprova per la via ordinaria, che porta la casella in vista."""
    bersaglio = f"riga {casella[0]}, casella {casella[1]},"
    e = attiva(contiene=bersaglio, ascolto=0.8)
    voci = etichette()
    if P_CHIUDI not in voci and caselle(voci):
        s = sentito(e)
        CONTI["pannelli_non_aperti_al_primo_colpo"] += 1
        diario("pannello_non_aperto", casella=casella, sentito=s[:300])
        if "Giornata chiusa." in s:
            blocco("il doppio tocco è caduto su «Chiudi la giornata»: errore del tester, non del gioco", casella=casella, sentito=s[:300])
        e = attiva(contiene=bersaglio, ascolto=0.8, lento=True)
        voci = etichette()
    return e, voci


def chiudi_pannello(voci=None):
    if P_CHIUDI in (voci if voci is not None else etichette()):
        attiva(etichetta=P_CHIUDI, tipo="pulsante", ascolto=0.5)


def ascolto_dell_ordine(ultimo, giorno):
    """Quanto si ascolta dopo un ordine. L'ULTIMO ordine della giornata la chiude (01 §5.6.0.6): si ascolta finché
    la voce tace, perché è lì che si sentono le mosse dell'avversario, gli arrivi, le occupazioni e la battaglia
    che nasce; la chiusura che apre l'estate o l'autunno dice di più, e le si lascia più quiete."""
    if not ultimo:
        return dict(ascolto=1.5, intere=True)
    # Nove secondi di quiete: l'annuncio dell'occupazione di un quartier generale dura sette secondi, e con sei
    # l'ascolto si chiudeva prima di «Giornata conclusa», che lo segue (partite dell'incarico 36).
    # Dall'incarico 43 dodici: una frase di centoventi caratteri dura nove secondi, e con nove di quiete l'ascolto finiva su di lei.
    return dict(ascolto=50, quiete=13, intere=True) if giorno % 30 == 0 else dict(ascolto=40, quiete=12, intere=True)


def ordina(voce, voci, ultimo, giorno):
    """Un ordine dal pannello del gruppo: ciò che si è sentito, o nulla se il pannello non lo offriva."""
    if voce not in voci:
        return None
    e = attiva(etichetta=voce, tipo="pulsante", **ascolto_dell_ordine(ultimo, giorno))
    if e.get("errore"):
        return None
    CONTI["ordini"] += 1
    return sentito(e) or "ordine dato"


def rinforza(voci, ultimo, giorno):
    """La postazione rinforzata (incarico 42): il pannello la offre una volta sola, finché il gruppo non si sposta."""
    if not RINFORZA:
        return None
    s = ordina(P_RINFORZA, voci, ultimo, giorno)
    if s:
        CONTI["postazioni_rinforzate"] += 1
    return s


def in_agguato(voci, ultimo, giorno):
    """L'agguato, da cominciare o da rinnovare: il pannello offre l'uno o l'altro (incarico 41)."""
    s = ordina(P_AGGUATO, voci, ultimo, giorno)
    if s:
        CONTI["agguati"] += 1
        return s
    s = ordina(P_RESTA_IN_AGGUATO, voci, ultimo, giorno)
    if s:
        CONTI["agguati_rinnovati"] += 1
    return s


def marcia_forzata(casella, meta_di, voci, ultimo, giorno):
    """La marcia forzata (incarico 41): le destinazioni che la mappa dice «raggiungibili oggi, invece che in N giorni»."""
    if P_FORZA not in voci:
        return None
    attiva(etichetta=P_FORZA, tipo="pulsante", ascolto=1.0)
    lette = caselle()
    raggiungibili = {}
    for c, e in lette.items():
        m = re.search(r"raggiungibile oggi, invece che in (\d+) giorn", e)
        if m:
            raggiungibili[c] = 1
    scelta = meta_di(raggiungibili) if raggiungibili else None
    if scelta is None:
        attiva(contiene=f"riga {casella[0]}, casella {casella[1]},", ascolto=0.6)
        chiudi_pannello()
        return None
    e = attiva(contiene=f"riga {scelta[0]}, casella {scelta[1]},", **ascolto_dell_ordine(ultimo, giorno))
    s = sentito(e)
    CONTI["ordini"] += 1
    CONTI["marce_forzate"] += 1
    diario("marcia_forzata", giorno=giorno, da=casella, verso=scelta, sentito=s[:400], destinazione_letta=lette[scelta][:300])
    return s or "marcia forzata ordinata"


def marcia(casella, meta_di, voci, ultimo, giorno):
    """L'ordine di marcia verso una casella scelta fra quelle che la mappa dichiara raggiungibili: la designazione,
    la lettura delle caselle raggiungibili coi loro giorni, la scelta, la conferma ascoltata. `meta_di` riceve le
    caselle raggiungibili {casella: giorni} e restituisce quella voluta, o nulla."""
    if P_MARCIA not in voci:
        return None
    attiva(etichetta=P_MARCIA, tipo="pulsante", ascolto=1.0)
    lette = caselle()
    raggiungibili = {}
    for c, e in lette.items():
        m = re.search(r"raggiungibile in (\d+) giorn", e)
        if m:
            raggiungibili[c] = int(m.group(1))
    scelta = meta_di(raggiungibili) if raggiungibili else None
    if scelta is None:
        # Nessuna casella utile: si toglie la designazione riattivando la propria casella.
        attiva(contiene=f"riga {casella[0]}, casella {casella[1]},", ascolto=0.6)
        chiudi_pannello()
        return None
    e = attiva(contiene=f"riga {scelta[0]}, casella {scelta[1]},", **ascolto_dell_ordine(ultimo, giorno))
    s = sentito(e)
    CONTI["ordini"] += 1
    CONTI["marce"] += 1
    # L'etichetta della casella scelta, com'era durante la designazione: è ciò che VoiceOver legge a chi vi porta
    # il fuoco prima di confermare, e porta la nota dei rifornimenti quando la marcia ne passa la portata
    # (02 §6.5.10.1; incarico 39).
    diario("marcia", giorno=giorno, da=casella, verso=scelta, giorni=raggiungibili[scelta], sentito=s[:400],
           destinazione_letta=lette[scelta][:300])
    if "oltre i rifornimenti" in lette[scelta] or "dentro i rifornimenti" in lette[scelta]:
        CONTI["destinazioni_coi_rifornimenti_lette"] += 1
    if "quartier generale avversario" in lette.get(scelta, ""):
        CONTI["marce_sul_quartier_generale_avversario"] += 1
    # La conferma a voce («… marcia verso …») arriva dopo che VoiceOver ha letto la casella su cui il doppio tocco
    # ha portato il fuoco: nell'ascolto breve di un ordine che non chiude la giornata spesso non c'è ancora. Che la
    # marcia sia partita lo dice la mappa alla giornata dopo; qui si conta soltanto quante volte la si è sentita.
    if "marcia verso" in s or chiusa(s):
        CONTI["marce_confermate_a_voce"] += 1
    return s or "marcia ordinata"


def chiusa(s):
    """Vero se ciò che si è sentito dice che la giornata si è chiusa, che è nata una battaglia o che la campagna è finita."""
    return "comincia il giorno" in s or "Giornata chiusa" in s or CONCLUSA in s or BATTAGLIA_IN.search(s) is not None


def riordina(mappa, anno):
    """Il riordino degli assetti dal pannello di un gruppo, il primo giorno: per primo quello con la cavalleria,
    poi il più grosso. Sceglie la taglia più grande che la schermata offre e conferma."""
    candidati = sorted(((c, p) for c, e in mappa.items() for p in [proprio_in(e)]
                        if p and p["armato"] and p["attende"] and p["nome"] not in RIORDINATI),
                       key=lambda x: (0 if "cavalleria" in x[1]["testo"] else 1, -x[1]["atomi"]))
    for casella, gruppo in candidati[:2]:
        _, voci = apri_pannello(casella)
        if P_RIORDINA not in voci:
            chiudi_pannello(voci)
            continue
        e = attiva(etichetta=P_RIORDINA, tipo="pulsante", ascolto=3.0, intere=True)
        righe = [n for n in etichette() if n.startswith("Sciami da ") or n.startswith("Il resto")]
        diario("riordino_aperto", anno=anno, gruppo=gruppo["nome"], sentito=sentito(e), righe=righe)
        # Chi ha la cavalleria sceglie uno sciame da nove, togliendo prima quelli da sei; gli altri cambiano la
        # prima taglia che la schermata offre. Il resto si raggruppa da sé.
        if "Sciami da 9 atomi: nessuno" in righe:
            for _ in range(4):
                sei = next((n for n in etichette() if n.startswith("Sciami da 6 atomi: ") and not n.endswith("nessuno")), None)
                if not sei:
                    break
                attiva(etichetta=sei, tipo="pulsante", ascolto=1.5)
            attiva(etichetta="Sciami da 9 atomi: nessuno", tipo="pulsante", ascolto=2.0)
        else:
            riga = next((n for n in righe if n.startswith("Sciami da ")), None)
            if riga:
                attiva(etichetta=riga, tipo="pulsante", ascolto=2.0)
        scelte = [n for n in etichette() if n.startswith("Sciami da ") or n.startswith("Il resto")]
        e = attiva(etichetta="Conferma il riordino: spende la giornata", tipo="pulsante", ascolto=4.0, intere=True)
        s = sentito(e)
        riuscito = "riordina gli assetti" in s or "riordinano gli assetti" in s
        gia_cosi = "Nessun cambiamento" in s
        if not riuscito and not gia_cosi:
            # La conferma a voce può arrivare dopo l'ascolto: che il riordino sia avvenuto lo dice la mappa, dove
            # il gruppo risulta aver agito.
            dopo = proprio_in(caselle().get(casella, ""))
            if dopo and "ha agito" in dopo["testo"]:
                riuscito = True
                CONTI["riordini_confermati_dalla_sola_mappa"] += 1
        diario("riordino", anno=anno, gruppo=gruppo["nome"], scelte=scelte, sentito=s,
               esito="riordinato" if riuscito else "già così: gli sciami scelti sono quelli che ha" if gia_cosi else "NON RIORDINATO")
        if riuscito:
            CONTI["riordini"] += 1
            RIORDINATI.add(gruppo["nome"])
            return True
        if "Annulla il riordino" in etichette():
            attiva(etichetta="Annulla il riordino", tipo="pulsante", ascolto=0.8)
        if gia_cosi:
            # Il gruppo porta ancora gli sciami scelti l'anno prima: non c'è nulla da riordinare, e la giornata resta.
            CONTI["riordini_gia_fatti"] += 1
            return False
        blocco("riordino non confermato", anno=anno, gruppo=gruppo["nome"], sentito=s)
    return False


def giornata(anno, giorno):
    """Una giornata sulla mappa: un ordine a ogni gruppo che attende, nell'ordine di lettura; l'ultimo ordine
    chiude la giornata, e si ascolta ciò che la chiusura annuncia. Restituisce l'esito — «chiusa», «battaglia»,
    «conclusa», «da_chiudere» (resta chi non ha avuto un ordine: la chiude il comando), «senza_mappa» — con ciò che
    si è sentito e, per la battaglia, la casella."""
    nomi = etichette()
    if CONCLUSA in nomi:
        return dict(esito="conclusa")
    mappa = caselle(nomi)
    if not mappa:
        return dict(esito="senza_mappa", voci=list(dict.fromkeys(nomi))[:40])
    mio, suo = quartieri_generali(mappa)
    rocca = fortezza_da_prendere(mappa)
    if rocca:
        suo = rocca
        CONTI["giornate_con_una_fortezza_da_prendere"] += 1
    assediata = rocca is not None and ASSEDIO == "blocca" and "con la guarnigione" in mappa[rocca]
    gruppi = {c: p for c, e in mappa.items() for p in [proprio_in(e)] if p}
    armati = {c: p for c, p in gruppi.items() if p["armato"]}
    nemiche = {c for c, e in mappa.items() if armata_avversaria(e)}
    # Il proprio quartier generale è occupato quando la mappa vi mostra una formazione armata avversaria.
    occupato = mio is not None and armata_avversaria(mappa[mio])
    # La riga dello stato, che si legge ogni volta che ci si torna: il tempo di oggi e la previsione (incarico 41).
    stato = next((n for n in nomi if n.startswith("Anno ") and "giorno" in n), "")
    if "Piove." in stato:
        CONTI["giornate_di_pioggia_lette"] += 1
    if "Domani pioggia" in stato:
        CONTI["previsioni_lette"] += 1
    # La guardia: il gruppo armato più piccolo, se ce ne sono almeno due.
    guardia = min(armati, key=lambda c: (armati[c]["atomi"], c)) if len(armati) >= 2 and modo() != "senza_guardia" else None
    # Chi torna a riprendere il proprio quartier generale: il più vicino.
    torna = None
    if occupato and armati:
        d_casa = distanze(mappa, mio)
        torna = min(armati, key=lambda c: d_casa.get(c, 1e9))
    verso_il_suo = distanze(mappa, suo, evitando=nemiche) if suo else {}
    in_attesa = sorted(c for c, p in gruppi.items() if p["attende"])
    diario("giornata", anno=anno, giorno=giorno,
           gruppi={f"{c[0]},{c[1]}": p["nome"] + (" in attesa" if p["attende"] else " in marcia" if p["in_marcia"] else "") for c, p in sorted(gruppi.items())},
           armate_avversarie_viste=sorted(nemiche), altre_avversarie_viste=sorted(c for c, e in mappa.items() if "avversaria" in e and c not in nemiche),
           proprio_quartier_generale_occupato=occupato)
    if occupato:
        CONTI["giornate_col_proprio_quartier_generale_occupato"] += 1
    ordini, ultimo_sentito = 0, ""
    for indice, casella in enumerate(in_attesa):
        gruppo = gruppi[casella]
        ultimo = indice == len(in_attesa) - 1
        _, voci = apri_pannello(casella)
        if any(v.startswith(BLOCCATO) for v in voci):
            # Il pannello dice che il fronte è bloccato dal calendario: nessun ordine, e si porta avanti l'altro.
            fermo = next(v for v in voci if v.startswith(BLOCCATO))
            chiudi_pannello(voci)
            return dict(esito="bloccato", sentito=fermo)
        bloccato = next((v for v in voci if v.startswith("Nessun ordine possibile")), None)
        if P_APRI in voci or bloccato:
            m = re.search(r"in riga (\d+), casella (\d+)", bloccato or "")
            chiudi_pannello(voci)
            return dict(esito="battaglia", dove=(int(m.group(1)), int(m.group(2))) if m else casella, sentito=bloccato or "")
        if not any(v in voci for v in (P_MARCIA, P_PRESIDIO, P_SOSTA, P_ESPLORA)):
            blocco("pannello senza ordini", anno=anno, giorno=giorno, casella=casella, gruppo=gruppo["nome"], voci=voci[:12])
            chiudi_pannello(voci)
            continue
        s = None
        if not gruppo["armato"]:
            # Chi non combatte fa strada: se un gruppo armato vicino deve passare di qui, si sposta di lato.
            intralcia = any(a in vicine(casella) and a != guardia
                            and verso_il_suo.get(casella, 1e9) < verso_il_suo.get(a, 1e9) for a in armati)
            if intralcia:
                def di_lato(raggiungibili, casella=casella):
                    libere = [c for c in raggiungibili if raggiungibili[c] <= 2 and c not in gruppi and c not in nemiche
                              and verso_il_suo.get(c, 0) >= verso_il_suo.get(casella, 0)]
                    return max(libere, key=lambda c: (verso_il_suo.get(c, 0), c), default=None)

                s = marcia(casella, di_lato, voci, ultimo, giorno)
                if s:
                    CONTI["passi_di_lato"] += 1
                else:
                    _, voci = apri_pannello(casella)
            if s is None and gruppo["ricognizione"]:
                s = ordina(P_ESPLORA, voci, ultimo, giorno)
                if s:
                    CONTI["esplorazioni"] += 1
            s = s if s is not None else ordina(P_PRESIDIO, voci, ultimo, giorno)
            s = s if s is not None else ordina(P_SOSTA, voci, ultimo, giorno)
        elif P_MARCIA not in voci or "senza provviste" in gruppo["testo"].split("avversari")[0]:
            # Chi deve rifornirsi non può marciare: la sosta con raccolta. E chi ha finito i viveri oltre la portata
            # dei propri rifornimenti — la casella lo dice: «senza provviste, primo giorno» — si ferma a raccogliere
            # prima che la sosta gli sia imposta (incarico 39).
            s = ordina(P_SOSTA, voci, ultimo, giorno)
            if s:
                CONTI["soste"] += 1
            s = s if s is not None else ordina(P_PRESIDIO, voci, ultimo, giorno)
        elif P_MANUTENZIONE in voci and not any(v in nemiche for v in vicine(casella)):
            # Le macchine logore, o guaste dove si possono riparare (incarico 43): la voce c'è soltanto quando serve.
            s = ordina(P_MANUTENZIONE, voci, ultimo, giorno)
            if s:
                CONTI["manutenzioni"] += 1
                diario("manutenzione", anno=anno, giorno=giorno, gruppo=gruppo["testo"][:300], sentito=s[:400])
        else:
            meta, evitando = suo, nemiche
            # Chi ha le macchine guaste ed è ancora vicino a casa torna a ripararle.
            guasto = "macchine guaste" in gruppo["testo"] and mio is not None and casella not in [mio] + vicine(mio) \
                and distanze(mappa, mio, evitando=nemiche).get(casella, 1e9) <= 3
            if modo() == "difesa":
                # Chi difende non esce: sta sul proprio quartier generale, o gli torna accanto.
                meta, evitando = mio, set()
            if casella == torna and casella != mio:
                meta, evitando = mio, set()
                CONTI["ordini_di_ritorno_al_proprio_quartier_generale"] += 1
            elif guasto or casella == guardia and not (occupato and torna != casella):
                meta, evitando = mio, set()
                CONTI["ritorni_a_riparare"] += bool(guasto)
            if casella == meta or meta is None:
                # Sul proprio quartier generale la guardia resta; sul quartier generale avversario lo si tiene.
                s = rinforza(voci, ultimo, giorno)
                if s is None:
                    s = in_agguato(voci, ultimo, giorno) if AGGUATO or any(v in nemiche for v in vicine(casella)) else None
                s = s if s is not None else ordina(P_PRESIDIO, voci, ultimo, giorno)
                if casella == suo:
                    CONTI["giornate_sul_quartier_generale_avversario"] += 1
            else:
                campo = distanze(mappa, meta, evitando=evitando)
                qui = campo.get(casella, 1e9)

                def scegli(raggiungibili, campo=campo, qui=qui, meta=meta, evitando=evitando):
                    # Un passo alla volta, come chi ascolta che cosa cambia: fra le caselle a non più di due giorni
                    # quella che avvicina di più; se non ce n'è, la più vicina in giorni fra quelle che avvicinano.
                    # Chi aspetta non entra nel quartier generale avversario: gli si ferma accanto.
                    entra = not ((modo() == "attesa" or assediata) and meta == suo)
                    buone = [c for c in raggiungibili if ((c == meta and entra) or (c != meta and c not in evitando and c not in gruppi))
                             and campo.get(c, 1e9) < qui]
                    brevi = [c for c in buone if raggiungibili[c] <= 2]
                    if brevi:
                        return min(brevi, key=lambda c: (campo[c], raggiungibili[c], c))
                    return min(buone, key=lambda c: (raggiungibili[c], campo[c], c), default=None)

                s = None
                if FORZA and "stanchezza" in gruppo["testo"] and not any(v in nemiche for v in vicine(casella)):
                    s = ordina(P_RIPOSO, voci, ultimo, giorno)
                    if s:
                        CONTI["riposi"] += 1
                elif FORZA and P_FORZA in voci:
                    s = marcia_forzata(casella, scegli, voci, ultimo, giorno)
                    if s is None:
                        _, voci = apri_pannello(casella)
                s = s if s is not None else marcia(casella, scegli, voci, ultimo, giorno)
                if s is None:
                    _, voci = apri_pannello(casella)
                    s = rinforza(voci, ultimo, giorno)
                    if s is None:
                        s = in_agguato(voci, ultimo, giorno) if AGGUATO or any(v in nemiche for v in vicine(casella)) else None
                    s = s if s is not None else ordina(P_PRESIDIO, voci, ultimo, giorno)
                    s = s if s is not None else ordina(P_SOSTA, voci, ultimo, giorno)
                    if s:
                        CONTI["giornate_di_blocco" if assediata and rocca in vicine(casella) else "attese_senza_una_via"] += 1
        if s is None:
            blocco("nessun ordine dato", anno=anno, giorno=giorno, casella=casella, gruppo=gruppo["nome"], voci=voci[:12])
            chiudi_pannello()
            continue
        ordini += 1
        ultimo_sentito = s
        if chiusa(s):
            break
    m = BATTAGLIA_IN.search(ultimo_sentito)
    if chiusa(ultimo_sentito):
        return dict(esito="chiusa", sentito=ultimo_sentito, ordini=ordini,
                    dove=(int(m.group(1)), int(m.group(2))) if m else None)
    # La chiusura non si è sentita: la si legge dalla mappa. Se nessun gruppo risulta aver agito e qualcuno
    # attende di nuovo, la giornata nuova è cominciata; altrimenti resta chi non ha avuto un ordine.
    ora = etichette()
    if CONCLUSA in ora:
        return dict(esito="conclusa", sentito=ultimo_sentito)
    propri = [p for e in caselle(ora).values() for p in [proprio_in(e)] if p]
    if ordini and propri and not any("ha agito" in p["testo"] for p in propri):
        CONTI["chiusure_non_sentite"] += 1
        return dict(esito="chiusa", sentito=ultimo_sentito + " [la chiusura non si è sentita: letta dalla mappa]", ordini=ordini)
    return dict(esito="da_chiudere", sentito=ultimo_sentito, ordini=ordini)


def chiudi_la_giornata(anno, giorno):
    """La chiusura col comando, quando resta chi non ha avuto un ordine: si ascolta ciò che annuncia."""
    e = attiva(etichetta=CHIUDI_GIORNATA, tipo="pulsante", **ascolto_dell_ordine(True, giorno))
    s = sentito(e)
    CONTI["giornate_chiuse_col_comando"] += 1
    if e.get("errore"):
        blocco("chiusura della giornata", anno=anno, giorno=giorno, errore=e.get("errore"))
    return s


def ascolta_la_chiusura(anno, giorno, s, ordini=0):
    """Ciò che la chiusura di una giornata ha fatto sentire: lo si conserva tutto, e si contano le cose che contano."""
    diario("giornata_chiusa", anno=anno, giorno=giorno, ordini=ordini, sentito=s)
    for parola, conto in (("si sono guastate", "guasti_sentiti"), ("sono logore: marciando", "macchine_logore_sentite"),
                          ("sono di nuovo efficienti", "riparazioni_sentite"), ("arrivat", "arrivi_sentiti"), ("ccup", "occupazioni_sentite"), ("estate", "stagioni_sentite"),
                          ("autunno", "stagioni_sentite"), ("rifornimento", "tagli_sentiti"), ("avvistat", "avvistamenti_sentiti"),
                          ("osservat", "avvistamenti_sentiti"), ("mboscata", "imboscate_sentite"),
                          ("si blocca", "avvisi_dello_scarto_sentiti"), ("arrivato dalla patria", "arrivi_dalla_patria_sentiti"),
                          ("arrivata dalla patria", "arrivi_dalla_patria_sentiti"), ("non è più bloccato", "sblocchi_sentiti"),
                          # Ciò che la build 41 fa sentire di nuovo (incarico 41).
                          ("Comincia a piovere", "piogge_sentite"), ("Ha smesso di piovere", "schiarite_sentite"),
                          ("si è nascosta: non la vedi più", "formazioni_nascoste_sentite"),
                          # Ciò che la build 42 fa sentire di nuovo (incarico 42).
                          ("locchi la fortezza", "blocchi_sentiti"), ("blocca la tua fortezza", "blocchi_subiti_sentiti"),
                          ("Sortita imminente", "sortite_imminenti_sentite"), ("è uscita contro di te", "sortite_sentite"),
                          ("Sei dentro la fortezza", "fortezze_occupate_sentite"),
                          ("dentro la tua fortezza", "fortezze_subite_sentite"),
                          ("è presa, e fino all'inverno", "fortezze_prese_sentite"),
                          ("è caduta, e fino all'inverno", "fortezze_perdute_sentite"),
                          # Le mosse dell'ufficiale dette col loro senso (incarico 39): con chi comanda per
                          # soggetto, e senza.
                          ("fa uscire una formazione", "mosse_dell_ufficiale_sentite"),
                          ("riporta una formazione", "mosse_dell_ufficiale_sentite"),
                          ("fa marciare una formazione", "mosse_dell_ufficiale_sentite"),
                          ("allontana una formazione", "mosse_dell_ufficiale_sentite"),
                          ("muove una formazione", "mosse_dell_ufficiale_sentite"),
                          ("formazione avversaria esce", "mosse_dell_ufficiale_sentite"),
                          ("formazione avversaria torna", "mosse_dell_ufficiale_sentite"),
                          ("formazione avversaria marcia", "mosse_dell_ufficiale_sentite"),
                          ("formazione avversaria si allontana", "mosse_dell_ufficiale_sentite"),
                          ("formazione avversaria lascia", "mosse_dell_ufficiale_sentite")):
        if parola in s:
            CONTI[conto] += 1


# ------------------------------------------------------------------ la battaglia, fino alla fine

def evacua():
    for cella in [re.search(r"riga \d+, cella \d+", n).group(0) for n in etichette()
                  if re.search(r"riga \d+, cella \d+, tu(o|a|oi|e) ", n)][:8]:
        attiva(contiene=cella + ",", ascolto=0.6)
        v = next((v for v in etichette() if v.startswith("Evacua questa unità")), None)
        if v:
            attiva(etichetta=v, tipo="pulsante", ascolto=1.5)
        else:
            chiudi_pannello()


CELLA_CHE_ACCETTA = re.compile(r", libera, costa \d+, restano \d+$")


def tessere_del_mazzo():
    """Le tessere del mazzo come le dice VoiceOver: il nome, il valore («9 atomi, volume 270, 1 esemplare»), gli
    esemplari che restano, e se è la tessera scelta («selezionato»). Due sciami della stessa specie e di taglia
    diversa portano LO STESSO NOME: l'«indice» è il posto della tessera fra quelle col suo nome, e il pilota attiva
    quella. Fino alla build 37 il tester attivava una tessera per il solo nome, e fra due tessere di cavalleria
    toccava sempre la prima, anche esaurita: le riserve non scendevano più (S35j)."""
    visti = collections.Counter()
    tessere = []
    for e in cmd({"azione": "elementi", "ascolto": 0.1}).get("elementi", []):
        valore = e.get("valore", "")
        m = re.search(r"(\d+) esemplar", valore)
        if not m:
            continue
        nome = e.get("etichetta", "")
        tessere.append(dict(nome=nome, indice=visti[nome], esemplari=int(m.group(1)), valore=valore,
                            scelta=bool(e.get("selezionato")) or "selezionato" in (e.get("nomi_dei_tratti") or [])))
        visti[nome] += 1
    return tessere


def attiva_tessera(tessera, ascolto=0.7):
    return attiva(etichetta=tessera["nome"], indice=tessera["indice"], ascolto=ascolto)


def schiera():
    """Lo schieramento del turno: ogni tessera che ha esemplari, nella prima cella che la accetta, finché il volume
    del turno ne paga una. Restituisce quanti sciami sono scesi.

    Due cose il tester sbagliava fino alla build 37, e le battaglie si fermavano per lui (S35j). Il doppio tocco su
    una tessera GIÀ SCELTA la lascia: dopo il primo esemplare di una tessera da due la tessera resta scelta, e
    riattivarla per piazzare il secondo la lasciava; il giro seguente la risceglieva e si fermava lì, con la tessera
    scelta — e con una tessera scelta il doppio tocco su un proprio reparto è un piazzamento su una cella occupata
    («occupata»), sicché nessun reparto riceveva più un ordine. E una tessera che il volume del turno non paga
    fermava lo schieramento anche quando la successiva, più piccola, sarebbe scesa. Ora: se una tessera è scelta si
    piazza quella; la tessera che nessuna cella accetta si lascia e si prova la successiva; alla fine nessuna tessera
    resta scelta."""
    scesi = 0
    senza_cella = set()
    for _ in range(12):
        tessere = tessere_del_mazzo()
        tessera = next((t for t in tessere if t["scelta"]), None)
        if tessera is None:
            tessera = next((t for t in tessere if t["esemplari"] > 0 and (t["nome"], t["indice"]) not in senza_cella), None)
            if tessera is None:
                break
            attiva_tessera(tessera)
        valide = [n for n in etichette() if CELLA_CHE_ACCETTA.search(n)]
        m = re.search(r"riga \d+, cella \d+", valide[0]) if valide else None
        if not m:
            # Nessuna cella la accetta in questo turno: costa più del volume che resta. La si lascia.
            senza_cella.add((tessera["nome"], tessera["indice"]))
            if any(t["scelta"] for t in tessere_del_mazzo()):
                attiva_tessera(tessera, ascolto=0.5)
            continue
        attiva(contiene=m.group(0) + ",", ascolto=1.0)
        scesi += 1
        CONTI["schieramenti"] += 1
    for tessera in tessere_del_mazzo():
        if tessera["scelta"]:
            attiva_tessera(tessera, ascolto=0.5)
            CONTI["tessere_lasciate_dopo_lo_schieramento"] += 1
    return scesi


def battaglia(anno, giorno):
    """La battaglia combattuta fino alla fine: schieramento, ingaggi e tiri, avanzate; nessuna resa finché il
    tetto dei turni non dice che la battaglia non finisce — e allora la resa è un blocco, e lo si dichiara."""
    # Dopo la presentazione dell'ufficiale vengono il campo, le provviste, il riparo: con 2,5 secondi non si sentivano (incarico 42).
    e = cmd({"azione": "parla", "ascolto": 14, "intere": "ogni"})
    diario("battaglia_aperta", anno=anno, giorno=giorno, sentito=sentito(e),
           tessere=[r for r in albero_con_valori() if "esemplar" in r and "=" in r][:12])
    CONTI["battaglie"] += 1
    turni = 0
    for turno in range(1, TURNI_MASSIMI + 1):
        nomi = etichette()
        if "Resoconto della battaglia" in nomi:
            break
        turni = turno
        scesi = schiera()
        if scesi:
            diario("schieramento", anno=anno, giorno=giorno, turno=turno, scesi=scesi,
                   restano=[f"{t['nome']}: {t['valore']}" for t in tessere_del_mazzo() if t["esemplari"] > 0])
        # Ogni proprio reparto: ingaggia o tira se può, altrimenti avanza verso il nemico.
        nomi = etichette()
        propri = [re.search(r"riga \d+, cella \d+", n).group(0) for n in nomi if re.search(r"riga \d+, cella \d+, tu(o|a|oi|e) ", n)]
        # Per prima la cavalleria: lo sciame da nove del riordino fa il passo che costa tutto il volume del turno
        # soltanto se nel turno non si è ancora speso nulla (incarico 34).
        a_cavallo = {c for c in propri for n in nomi if n.startswith(c + ",") and "cavalleria" in n}
        # Poi chi tira (incarico 43): se ne comandano otto per turno, e chi sta in fondo non arrivava mai al suo ordine — nella
        # partita C tre batterie e tre sciami di tiratori, con l'avversario a tiro, per tredici turni.
        che_tirano = {c for c in propri for n in nomi if n.startswith(c + ",") and re.search(r"tirator|macchin[ae] da tiro", n)}
        propri.sort(key=lambda c: 0 if c in a_cavallo else 1 if c in che_tirano else 2)
        propri_detti = nomi
        for cella in propri[:8]:
            attiva(contiene=cella + ",", ascolto=0.6)
            voci = etichette()
            if "Resoconto della battaglia" in voci:
                break
            scelta = next((v for v in voci if v.startswith("Ingaggia") or v.startswith("Tira su")), None)
            if scelta:
                e = attiva(etichetta=scelta, tipo="pulsante", ascolto=3.0 if scelta.startswith("Tira su") else 1.5)
                CONTI["attacchi"] += 1
                if scelta.startswith("Tira su"):
                    # Il tiro dei tiratori e delle macchine (incarico 43): che cosa offre il pannello, e che cosa se ne sente.
                    CONTI["tiri"] += 1
                    chi = next((n for n in propri_detti if n.startswith(cella + ",")), cella)
                    diario("tiro", anno=anno, giorno=giorno, turno=turno, chi=chi, voce=scelta, sentito=sentito(e))
            elif "Scegli la destinazione sulla griglia" in voci:
                attiva(etichetta="Scegli la destinazione sulla griglia", tipo="pulsante", ascolto=1.0)
                ora = etichette()
                mete = [n for n in ora if re.search(r", libera, costa \d+, restano \d+$", n)]
                tutto = [n for n in ora if re.search(r"costa tutto il volume del turno, \d+$", n)]
                avanti = sorted(mete or tutto, key=lambda n: int(re.search(r"riga (\d+)", n).group(1)))
                if avanti:
                    attiva(contiene=re.search(r"riga \d+, cella \d+", avanti[0]).group(0) + ",", ascolto=1.2)
                    if not mete:
                        CONTI["passi_di_tutto_il_turno"] += 1
                else:
                    attiva(contiene=cella + ",", ascolto=0.5)
            else:
                chiudi_pannello(voci)
        if "Resoconto della battaglia" in etichette():
            break
        if turno == TURNI_MASSIMI:
            # Il tetto dei turni: la battaglia non finisce. Lo si dichiara, e se ne esce con la resa e la ritirata.
            blocco("la battaglia non finisce: resa dichiarata al tetto dei turni", anno=anno, giorno=giorno, turni=turno)
            for _ in range(14):
                voci = etichette()
                if "Resoconto della battaglia" in voci:
                    break
                if "Dichiara la resa" in voci:
                    attiva(etichetta="Dichiara la resa", tipo="pulsante", ascolto=3.0)
                evacua()
                if "Resoconto della battaglia" in etichette():
                    break
                attiva(etichetta="Fine del turno", tipo="pulsante", ascolto=3.0)
            break
        e = attiva(etichetta="Fine del turno", tipo="pulsante", ascolto=3.0, intere=(turno <= 3 or turno % 5 == 0))
        if turno <= 3 or turno % 5 == 0:
            diario("turno", anno=anno, giorno=giorno, numero=turno, sentito=sentito(e))
    # Una battaglia che finisce mentre si danno gli ordini ai reparti lascia in coda gli annunci dei colpi: finché
    # VoiceOver li dice, il giro della schermata riporta quelli e non le voci del resoconto (visto nell'incarico 38,
    # sull'iPad). Si aspetta che la voce taccia, e poi si legge.
    cmd({"azione": "parla", "ascolto": 45, "quiete": 3.0})
    resoconto = letta_per_intero()
    cmd({"azione": "schermata", "nome": f"resoconto-anno-{anno}-giorno-{giorno}", "ascolto": 0.2})
    diario("resoconto_della_battaglia", anno=anno, giorno=giorno, turni=turni, pronunce=resoconto)
    CONTI["turni_di_battaglia"] += turni
    if any("Vittoria" in p or "vinto" in p for p in resoconto):
        CONTI["battaglie_vinte"] += 1
    congedo = next((n for n in ("Torna sulla mappa", "Torna all'inizio") if n in etichette()), "Torna sulla mappa")
    e = attiva(etichetta=congedo, tipo="pulsante", ascolto=6.0, intere=True)
    tutto = [sentito(e)]
    voci = etichette()
    if CONCLUSA in voci:
        diario("ritorno_dalla_battaglia", anno=anno, giorno=giorno, sentito=tutto, stato="campagna conclusa")
        return
    if "Scegli dove ripiegare" in voci:
        mete = [v for v in voci if v.startswith("In riga ")]
        if mete:
            e = attiva(etichetta=mete[0], tipo="pulsante", ascolto=4.0, intere=True)
            tutto.append(sentito(e))
            CONTI["ripiegamenti"] += 1
    testo = " | ".join(tutto)
    if "rientr" in testo and "in patria" in testo:
        CONTI["rientri_in_patria_sentiti"] += 1
    diario("ritorno_dalla_battaglia", anno=anno, giorno=giorno, sentito=tutto)


def combatti(anno, giorno, dove=None):
    """La battaglia in sospeso si apre dal pannello del gruppo che vi è coinvolto: dalla casella che l'annuncio o
    il pannello di un gruppo bloccato hanno detto, oppure cercandola fra i propri gruppi."""
    mappa = caselle()
    candidati = ([dove] if dove else []) + sorted(c for c, e in mappa.items() if proprio_in(e))
    provate = set()
    while candidati:
        casella = candidati.pop(0)
        if casella in provate or casella not in mappa:
            continue
        provate.add(casella)
        _, voci = apri_pannello(casella)
        if P_APRI in voci:
            e = attiva(etichetta=P_APRI, tipo="pulsante", ascolto=3.0, intere=True)
            diario("battaglia_aperta_dal_pannello", anno=anno, giorno=giorno, casella=casella, sentito=sentito(e))
            battaglia(anno, giorno)
            return True
        bloccato = next((v for v in voci if v.startswith("Nessun ordine possibile")), None)
        m = re.search(r"in riga (\d+), casella (\d+)", bloccato or "")
        chiudi_pannello(voci)
        if m:
            candidati.insert(0, (int(m.group(1)), int(m.group(2))))
    blocco("battaglia in sospeso che non si riesce ad aprire", anno=anno, giorno=giorno, dove=dove)
    return False


# ------------------------------------------------------------------ la campagna dell'anno

def conclusa():
    return CONCLUSA in etichette()


def modo():
    """Il modo in cui si conduce il fronte su cui si è."""
    return MODO_DEL_FRONTE or MODO


def voci_nuove():
    """Le etichette della schermata, ciascuna una volta, nell'ordine in cui si leggono."""
    return list(dict.fromkeys(etichette()))


def fronti_aperti_letti():
    """I fronti aperti come la schermata li mostra, in patria o nelle campagne: territorio -> la sua riga."""
    out = {}
    for n in voci_nuove():
        m = re.match(r"^Aperto il (fronte [^:]+): ", n)
        territorio = next((k for k, v in FRONTI.items() if m and v == m.group(1)), None)
        if territorio:
            out[territorio] = n
    return out


def apri_le_campagne(anno, leggi=False):
    """Dalla patria alla schermata delle campagne (01 §5.6.10). Con `leggi` la si ascolta per intero."""
    e = attiva(etichetta=CAMPAGNE, tipo="pulsante", ascolto=3.0, intere=True)
    nomi = voci_nuove()
    if TORNA_IN_PATRIA not in nomi:
        blocco("le campagne non si aprono", anno=anno, sentito=sentito(e), voci=nomi[:12])
        return False
    CONTI["visite_alle_campagne"] += 1
    if leggi:
        cmd({"azione": "schermata", "nome": f"campagne-anno-{anno}", "ascolto": 0.2})
        diario("campagne", anno=anno, sentito=sentito(e), stato=tocco_magico(bersagli=(APRI_UN_FRONTE, TORNA_IN_PATRIA)),
               letta=letta_per_intero())
    else:
        diario("campagne", anno=anno, sentito=sentito(e), fronti=list(fronti_aperti_letti().values()))
    return True


def torna_in_patria(anno):
    e = attiva(etichetta=TORNA_IN_PATRIA, tipo="pulsante", ascolto=4.0, intere=True)
    nomi = voci_nuove()
    if CAMPAGNE not in nomi:
        blocco("dalle campagne non si torna in patria", anno=anno, sentito=sentito(e), voci=nomi[:12])
        return False
    diario("ritorno_in_patria", anno=anno, sentito=sentito(e), forze=[f["riga"] for f in forze_in_patria()],
           data=next((n for n in nomi if n.startswith(f"Anno {anno}, ")), None),
           fronti=[n for n in nomi if n.startswith(("Aperto il fronte", "Un fronte", "Nessun fronte")) or " fronti " in n])
    return True


def preferito(offerti):
    """Fra i territori che la scelta offre: la capitale, poi l'interno, poi il confine che le notizie danno più
    debole — la voce di ciascuno porta la sua notizia, quando c'è."""
    for territorio in ("capitale", "citta_alta", "rocca", "selva", "valico", "gole"):
        if territorio in offerti:
            return territorio, "il più avanti verso la capitale"

    def peso(territorio):
        m = re.search(r"fra (\d+) e (\d+)", offerti[territorio])
        return int(m.group(1)) + int(m.group(2)) if m else None

    pesati = [x for x in offerti if peso(x) is not None]
    if pesati:
        scelto = min(pesati, key=peso)
        return scelto, f"il più debole per le notizie: {offerti[scelto]}"
    return next(iter(offerti)), "il primo che la scelta offre: nessuna notizia"


def apri_un_fronte(anno, chiesto=None, esclusi=(), come=None):
    """Dalla schermata delle campagne: «Apri un fronte», la scelta del territorio, la mappa. Restituisce il
    territorio e ciò che si è aperto — «mappa», oppure «preso» se nessuno lo difendeva e il fronte si è concluso
    aprendosi (progetto d'insieme §4.4.1) —, o (None, None) se non si è aperto nulla."""
    global MODO_DEL_FRONTE
    if APRI_UN_FRONTE not in voci_nuove():
        diario("nessun_fronte_da_aprire", anno=anno, voci=voci_nuove()[:16])
        return None, None
    e = attiva(etichetta=APRI_UN_FRONTE, tipo="pulsante", ascolto=2.5, intere=True)
    voci = [n for n in voci_nuove() if n.startswith("Il territorio ") and ", mappa " in n]
    offerti = {}
    for voce in voci:
        territorio = next((k for k, v in TERRITORI.items() if voce.startswith(f"Il territorio {v},")), None)
        if territorio and territorio not in esclusi:
            offerti[territorio] = voce
    if not offerti:
        if voci:
            diario("nessun_territorio_nuovo", anno=anno, voci=voci, esclusi=list(esclusi))
            chiudi_pannello()
        elif "nessun gruppo armato" in sentito(e):
            # Il gioco rifiuta col suo motivo, e la scelta non si apre (02 §6.5.4.6): non è un blocco del tester.
            diario("apertura_rifiutata", anno=anno, motivo=sentito(e),
                   forze=[n for n in voci_nuove() if RIGA_FORZE.match(n)])
            CONTI["aperture_rifiutate"] += 1
        else:
            blocco("la scelta del territorio non si apre", anno=anno, sentito=sentito(e), voci=voci_nuove()[:12])
        return None, None
    fronte, perche = (chiesto, "chiesto") if chiesto in offerti else preferito(offerti)
    diario("scelta_del_fronte", anno=anno, fronte=fronte, perche=perche, sentito=sentito(e), voci=voci)
    e = attiva(prefisso=f"Il territorio {TERRITORI[fronte]},", tipo="pulsante", ascolto=10.0, intere=True)
    nomi = etichette()
    CONTI["fronti_aperti"] += 1
    if CONCLUSA in nomi:
        diario("fronte_concluso_aprendosi", anno=anno, fronte=fronte, sentito=sentito(e))
        return fronte, "preso"
    mappa = caselle(nomi)
    if not mappa:
        blocco("il fronte non si è aperto", anno=anno, fronte=fronte, sentito=sentito(e), voci=list(dict.fromkeys(nomi))[:12])
        return None, None
    mio, suo = quartieri_generali(mappa)
    diario("campagna_aperta", anno=anno, fronte=fronte, sentito=sentito(e), caselle=len(mappa),
           proprio_quartier_generale=mio, quartier_generale_avversario=suo,
           proprie=[f"{c[0]},{c[1]}: {p['testo'][:90]}" for c, ee in sorted(mappa.items()) for p in [proprio_in(ee)] if p],
           avversarie_viste=[f"{c[0]},{c[1]}: {ee[:70]}" for c, ee in sorted(mappa.items()) if "avversari" in ee and "quartier generale avversario" not in ee])
    cmd({"azione": "schermata", "nome": f"fronte-anno-{anno}-{fronte}-apertura", "ascolto": 0.2})
    diario("stato_all_apertura", anno=anno, fronte=fronte, sentito=tocco_magico())
    MODO_DEL_FRONTE = come
    try:
        riordina(mappa, anno)
    finally:
        MODO_DEL_FRONTE = None
    return fronte, "mappa"


def entra_nel_fronte(anno, fronte):
    """Dalla schermata delle campagne nella mappa di un fronte aperto. Restituisce il giorno che la mappa dichiara."""
    e = attiva(etichetta=f"Entra nel {FRONTI[fronte]}", tipo="pulsante", ascolto=6.0, intere=True)
    nomi = etichette()
    if CONCLUSA in nomi:
        return 0
    if TORNA_ALLE_CAMPAGNE not in nomi:
        blocco("nel fronte non si entra", anno=anno, fronte=fronte, sentito=sentito(e), voci=list(dict.fromkeys(nomi))[:12])
        return None
    stato = tocco_magico()
    m = re.search(r"Giorno (\d+)", stato)
    diario("entrato_nel_fronte", anno=anno, fronte=fronte, sentito=sentito(e), stato=stato)
    CONTI["ingressi_in_un_fronte"] += 1
    return int(m.group(1)) if m else 1


def esci_dal_fronte(anno, fronte):
    """Dalla mappa alla schermata delle campagne, col fronte che resta aperto."""
    e = attiva(etichetta=TORNA_ALLE_CAMPAGNE, tipo="pulsante", ascolto=3.0, intere=True)
    if TORNA_IN_PATRIA not in voci_nuove():
        blocco("dal fronte non si torna alle campagne", anno=anno, fronte=fronte, sentito=sentito(e), voci=voci_nuove()[:12])
        return False
    diario("uscito_dal_fronte", anno=anno, fronte=fronte, sentito=sentito(e), fronti=list(fronti_aperti_letti().values()))
    return True


def chiama(anno, fronte, al_massimo=8):
    """Chiama sul fronte, dalla schermata delle campagne, i gruppi armati che sono in patria: uno alla volta, il
    più numeroso per primo (progetto d'insieme §5.2). Restituisce quanti ne ha chiamati."""
    chiamati = 0
    for _ in range(al_massimo):
        e = attiva(etichetta=f"Chiama una formazione sul {FRONTI[fronte]}", tipo="pulsante", ascolto=3.0, intere=True)
        voci = [n for n in voci_nuove() if RIGA_FORZE.match(n)]
        armate = [v for v in voci if ", gruppo armato" in v]
        if not armate:
            diario("nessuno_da_chiamare", anno=anno, fronte=fronte, sentito=sentito(e), voci=voci)
            if voci:
                # La scelta si è aperta, e offre soltanto chi non combatte: la si lascia.
                uscita = next((n for n in voci_nuove() if n.startswith(("Annulla", "Chiudi", "Torna", "Rinuncia"))), None)
                if uscita:
                    attiva(etichetta=uscita, tipo="pulsante", ascolto=1.5)
            break
        voce = max(armate, key=atomi_in)
        e = attiva(prefisso=voce.split(":")[0] + ":", tipo="pulsante", ascolto=7.0, intere=True)
        riga = fronti_aperti_letti().get(fronte)
        diario("chiamata", anno=anno, fronte=fronte, voce=voce, sentito=sentito(e), riga_del_fronte=riga)
        CONTI["chiamate"] += 1
        chiamati += 1
        if "chiamat" not in sentito(e) and not (riga and "In viaggio" in riga):
            blocco("chiamata non confermata", anno=anno, fronte=fronte, voce=voce, sentito=sentito(e))
            break
    return chiamati


def gioca_il_fronte(anno, fronte, giorno, come=None):
    """Gioca, dalla mappa aperta, il fronte finché si conclude o finché il calendario lo blocca sugli altri (01
    §5.6.9.1). Restituisce l'esito — «concluso», «bloccato», «fermo» — e il giorno a cui si è arrivati."""
    global MODO_DEL_FRONTE
    MODO_DEL_FRONTE = come
    try:
        return gioca(anno, fronte, giorno)
    finally:
        MODO_DEL_FRONTE = None


def gioca(anno, fronte, giorno):
    def bloccato(sentita):
        CONTI["blocchi_del_calendario_sentiti"] += 1
        diario("fronte_bloccato", anno=anno, fronte=fronte, giorno=giorno, sentito=sentita[:600])
        return "bloccato", giorno

    ferme = 0
    for _ in range(GIORNATE_MASSIME * 3):
        if GIORNO_DI_FERMATA and giorno >= GIORNO_DI_FERMATA:
            return "sospeso", giorno
        if ORDINI_FINO_A and giorno > ORDINI_FINO_A and not conclusa():
            # Chi aspetta non ha più nulla da ordinare: chiude la giornata col comando, e ascolta. Se la chiusura
            # dice una battaglia in sospeso, o non avviene perché ce n'è una, la giornata si gioca come le altre.
            sentita = chiudi_la_giornata(anno, giorno)
            if BLOCCATO in sentita and not chiusa(sentita):
                return bloccato(sentita)
            if chiusa(sentita) and not BATTAGLIA_IN.search(sentita):
                CONTI["giornate"] += 1
                ascolta_la_chiusura(anno, giorno, sentita, 0)
                annunciati = re.findall(r"comincia il giorno (\d+)", sentita)
                giorno = int(annunciati[-1]) if annunciati else giorno + 1
                if BLOCCATO in sentita:
                    return bloccato(sentita)
                continue
        g = giornata(anno, giorno)
        esito = g["esito"]
        if esito == "conclusa":
            return "concluso", giorno
        if esito == "bloccato":
            return bloccato(g.get("sentito") or "")
        if esito == "senza_mappa":
            # Davanti alla mappa c'è qualcosa che il tester non si aspettava: lo dice, e prova a toglierlo.
            ferme += 1
            voci = g.get("voci") or etichette()
            blocco("la mappa non si legge", anno=anno, fronte=fronte, giorno=giorno, voci=voci)
            uscita = next((v for v in voci if v.startswith(("Chiudi", "Annulla", "Rinuncia", "Torna sulla mappa"))), None)
            if uscita:
                attiva(etichetta=uscita, tipo="pulsante", ascolto=1.5)
            if ferme >= 6:
                return "fermo", giorno
            continue
        if esito == "battaglia":
            if not combatti(anno, giorno, g.get("dove")):
                ferme += 1
                if ferme >= 6:
                    return "fermo", giorno
            continue
        if esito == "da_chiudere":
            sentita = (g.get("sentito") or "") + " | " + chiudi_la_giornata(anno, giorno)
            if BLOCCATO in sentita and not chiusa(sentita):
                # Il calendario non lascia chiudere la giornata: non è un difetto, è il limite fra i fronti.
                return bloccato(sentita)
            if not chiusa(sentita) and not conclusa():
                ferme += 1
                blocco("la giornata non si chiude", anno=anno, fronte=fronte, giorno=giorno, sentito=sentita[:400])
                if ferme >= 6:
                    return "fermo", giorno
        else:
            sentita = g.get("sentito") or ""
        if g.get("ordini"):
            CONTI["giornate_con_ordini"] += 1
        CONTI["giornate"] += 1
        ascolta_la_chiusura(anno, giorno, sentita, g.get("ordini", 0))
        m = BATTAGLIA_IN.search(sentita)
        if m and not conclusa():
            combatti(anno, giorno, (int(m.group(1)), int(m.group(2))))
        # Il giorno è quello che la chiusura annuncia — l'ultimo, se più giornate sono scorse da sé con tutti i
        # gruppi in marcia —; se non lo si è sentito lo dice l'informazione di stato.
        annunciati = re.findall(r"comincia il giorno (\d+)", sentita)
        if annunciati:
            giorno = int(annunciati[-1])
        if not annunciati or giorno % 10 == 0:
            stato = tocco_magico()
            diario("stato", anno=anno, fronte=fronte, giorno_creduto=giorno, sentito=stato)
            if "Domani pioggia" in stato:
                CONTI["previsioni_sentite"] += 1
            m = re.search(r"Giorno (\d+)", stato)
            giorno = int(m.group(1)) if m else giorno + (0 if annunciati else 1)
            if "Bloccato" in stato and not conclusa():
                return bloccato(stato)
        if BLOCCATO in sentita and not conclusa():
            # La giornata nuova è cominciata oltre il limite: il fronte lo dichiara, e non si chiuderebbe.
            return bloccato(sentita)
    return ("concluso" if conclusa() else "fermo"), giorno


def dichiarazione(anno, fronte):
    """La dichiarazione di conclusione di un fronte, ascoltata per intero: l'esito, e che ne è del territorio. Poi
    si torna alle campagne. Restituisce vero se il fronte è vinto."""
    cmd({"azione": "schermata", "nome": f"fronte-anno-{anno}-{fronte}-conclusione", "ascolto": 0.2})
    pronunce = letta_per_intero()
    diario("dichiarazione_di_conclusione", anno=anno, fronte=fronte, pronunce=pronunce)
    testo = " ".join(pronunce)
    vinto = "Vittoria" in testo or "senza combattere" in testo
    CONTI["campagne_vinte" if vinto else "campagne_perdute" if "Sconfitta" in testo else "campagne_senza_vincitore"] += 1
    for parola, conto in (("è tuo dall'inverno", "territori_presi"), ("senza combattere", "territori_presi_senza_difesa"),
                          ("resta tuo", "territori_difesi"), ("torna all'avversario", "territori_perduti"),
                          ("resta all'avversario", "territori_non_presi"), ("La patria è salva", "patrie_salve"),
                          ("La patria è caduta", "patrie_cadute")):
        if parola in testo:
            CONTI[conto] += 1
    e = attiva(etichetta=TORNA_ALLE_CAMPAGNE, tipo="pulsante", ascolto=4.0, intere=True)
    diario("ritorno_alle_campagne", anno=anno, fronte=fronte, sentito=sentito(e), letta=voci_nuove()[:24])
    return vinto


def anno_di_guerra(anno):
    """La primavera, l'estate e l'autunno di un anno: i fronti che si aprono e si giocano, fino a che l'ultimo è
    concluso e si è di nuovo in patria. Restituisce falso se il tester si è fermato."""
    letti = fronti_aperti_letti()
    attaccati = [f for f, riga in letti.items() if "Lo ha aperto l'avversario" in riga]
    if attaccati:
        CONTI["fronti_aperti_dall_avversario"] += len(attaccati)
        diario("fronte_aperto_dall_avversario", anno=anno, righe=[letti[f] for f in attaccati])
    tenuta = chi_resta_in_patria(anno, tieni_una=SECONDO_FRONTE == "insieme" and not attaccati)
    if not apri_le_campagne(anno, leggi=anno == 1 or bool(attaccati)):
        return False
    aperti, come, dell_anno = {}, {}, []
    sulla_mappa = None

    def apri(chiesto=None, modo_del_fronte=None):
        """Apre un fronte e ne prende nota; se si conclude aprendosi ne ascolta la dichiarazione."""
        nonlocal sulla_mappa
        fronte, che = apri_un_fronte(anno, chiesto, esclusi=dell_anno, come=modo_del_fronte)
        if fronte is None:
            return None
        dell_anno.append(fronte)
        if che == "preso":
            dichiarazione(anno, fronte)
            return fronte
        stato = tocco_magico()
        m = re.search(r"Giorno (\d+)", stato)
        aperti[fronte] = int(m.group(1)) if m else 1
        if modo_del_fronte:
            come[fronte] = modo_del_fronte
        sulla_mappa = fronte
        return fronte

    for fronte in attaccati:
        aperti[fronte], come[fronte] = 1, "difesa"
        dell_anno.append(fronte)
        if DIFENDI:
            chiama(anno, fronte)
    if not (attaccati and DIFENDI):
        if apri(PRIMO_FRONTE if anno == 1 else None) is None and not aperti:
            # Nessun fronte si è potuto aprire: l'anno passa senza guerra, e resta l'inverno per ricostruire.
            CONTI["anni_senza_fronti"] += 1
            diario("anno_senza_fronti", anno=anno)
            return torna_in_patria(anno)
        if tenuta and sulla_mappa and CHIAMA_E_FERMA:
            # La chiamata dalla patria, ascoltata: la formazione rimasta si chiama sul fronte aperto, e si giocano
            # le giornate del viaggio fino al suo arrivo.
            global GIORNO_DI_FERMATA
            primo = sulla_mappa
            if not esci_dal_fronte(anno, primo):
                return False
            chiama(anno, primo, al_massimo=1)
            giorno = entra_nel_fronte(anno, primo)
            if giorno is None:
                return False
            GIORNO_DI_FERMATA = giorno + 7
            esito, giorno = gioca_il_fronte(anno, primo, giorno)
            diario("stato", anno=anno, fronte=primo, giorno_creduto=giorno, sentito=tocco_magico())
            esci_dal_fronte(anno, primo)
            torna_in_patria(anno)
            diario("partita_ferma", anno=anno, dove=f"dopo la chiamata dalla patria, al giorno {giorno}, come chiesto ({esito})")
            return False
        if tenuta and sulla_mappa:
            # Il secondo fronte nello stesso momento: si esce dal primo, in patria si destina chi era rimasto, e
            # con lui si apre l'altro.
            primo = sulla_mappa
            if not esci_dal_fronte(anno, primo) or not torna_in_patria(anno):
                return False
            sulla_mappa = None
            destina(anno, tenuta, True)
            if not apri_le_campagne(anno):
                return False
            if apri(modo_del_fronte="difesa"):
                CONTI["secondi_fronti_aperti"] += 1
    bloccati = set()
    for _ in range(60):
        if not aperti:
            break
        # Si gioca il fronte su cui si è; altrimenti l'ultimo aperto che il calendario non blocca.
        liberi = [f for f in aperti if f not in bloccati] or list(aperti)
        fronte = sulla_mappa if sulla_mappa in liberi else liberi[-1]
        if sulla_mappa != fronte:
            giorno = entra_nel_fronte(anno, fronte)
            if giorno is None:
                return False
            aperti[fronte] = giorno or aperti[fronte]
        esito, giorno = gioca_il_fronte(anno, fronte, aperti[fronte], come.get(fronte))
        sulla_mappa = None
        diario("fronte_lasciato", anno=anno, fronte=fronte, esito=esito, giorno=giorno, aperti=dict(aperti))
        if esito == "concluso":
            vinto = dichiarazione(anno, fronte)
            del aperti[fronte]
            bloccati.clear()
            propri = [f for f in dell_anno if f not in attaccati]
            vuole = not propri or (SECONDO_FRONTE == "dopo" and vinto and len(propri) < 2)
            if vuole and giorno <= ULTIMA_GIORNATA_PER_APRIRE:
                if apri(PRIMO_FRONTE if anno == 1 and not propri else None) and propri:
                    CONTI["secondi_fronti_aperti"] += 1
        elif esito == "bloccato":
            if FINO_AL_BLOCCO:
                diario("partita_ferma", anno=anno, dove="al primo blocco del calendario, come chiesto")
                return False
            if not esci_dal_fronte(anno, fronte):
                return False
            aperti[fronte] = giorno
            bloccati = {fronte}
        else:
            blocco("il fronte non si è concluso nelle giornate giocate", anno=anno, fronte=fronte, giorno=giorno)
            return False
    if aperti:
        blocco("l'anno non si chiude: restano fronti aperti", anno=anno, aperti=dict(aperti))
        return False
    return torna_in_patria(anno)


# ------------------------------------------------------------------ la patria

def forze_in_patria():
    righe = []
    for n in etichette():
        m = RIGA_FORZE.match(n)
        if m and not any(r["riga"] == n for r in righe):
            righe.append({"nome": m.group(1), "categoria": m.group(2), "reclute": bool(m.group(3)),
                          "reparti": m.group(4), "dove": m.group(5), "riga": n})
    return righe


def notizie_in_patria():
    """Le notizie come la patria le mostra, una per fronte: il fronte, e l'intervallo che dichiara."""
    out = {}
    for n in etichette():
        m = NOTIZIA.match(n)
        if m:
            out[m.group(1)] = (int(m.group(3)), int(m.group(4)), n)
    return out


def ascolta_le_notizie(anno, quando, e):
    dette = [p for p in ([x.get("testo", "") for x in e.get("intere", [])] + e.get("ascoltate", [])) if "Notizie sull'avversario" in p or p.startswith("Sul fronte")]
    righe = notizie_in_patria()
    CONTI["arrivi_di_notizie"] += 1
    if dette:
        CONTI["notizie_annunciate"] += 1
    elif CONTI["partite_compiute"] and not righe:
        pass  # vinti tutti i regni non c'è più nessuno di cui avere notizie (incarico 43)
    else:
        blocco("notizie non annunciate", anno=anno, quando=quando, sentito=sentito(e))
    diario("notizie", anno=anno, quando=quando, annunciate=dette, in_patria=[r[2] for r in righe.values()])
    return righe


def destina(anno, nome, al_fronte):
    """Attiva la riga di una formazione, che ne cambia la destinazione, e ascolta."""
    e = attiva(prefisso=nome + ",", tipo="pulsante", ascolto=2.5, intere=True)
    ora = next((r for r in forze_in_patria() if r["nome"] == nome), {})
    diario("destinazione", anno=anno, nome=nome, al_fronte=al_fronte, sentito=sentito(e), riga=ora.get("riga"))
    CONTI["destinazioni"] += 1
    if "non bastano a formare uno sciame" in sentito(e):
        CONTI["gruppi_troppo_piccoli_tenuti"] += 1  # il gioco lo rifiuta, e dice perché (incarico 42)
    elif ora.get("dove", "").startswith("Part") != al_fronte:
        blocco("destinazione non cambiata", anno=anno, nome=nome, riga=ora.get("riga"))


def chi_resta_in_patria(anno, tieni_una=False):
    """In primavera: la formazione non armata resta in patria, le altre partono. Con `tieni_una` resta anche il
    gruppo armato più piccolo, che aprirà il secondo fronte: se ne restituisce il nome."""
    forze = [f for f in forze_in_patria() if not f["reclute"]]
    armati = [f for f in forze if f["categoria"] == "gruppo armato"]
    tenuta = min(armati, key=lambda f: atomi_in(f["reparti"]))["nome"] if tieni_una and len(armati) >= 2 else None
    for f in forze:
        # Chi è su un fronte o in viaggio non si destina: la sua riga dice dov'è.
        if not f["dove"].startswith(("Part", "Rest")):
            continue
        vuole_partire = f["categoria"] != "formazione non armata" and f["nome"] != tenuta
        if vuole_partire != f["dove"].startswith("Part"):
            destina(anno, f["nome"], vuole_partire)
    return tenuta


def monete():
    """Le monete in riserva, come la patria le mostra."""
    for n in etichette():
        m = re.match(r"^monete di \w+: (\d+)$", n)
        if m:
            return int(m.group(1))
    return None


def costo_in_monete(voce):
    m = re.search(r"Costa: monete di \w+ (\d+) su (\d+)", voce)
    return (int(m.group(1)), int(m.group(2))) if m else None


def inverno(anno):
    """L'inverno: le notizie a ogni schermata; il mantenimento dei miglioramenti; un addestramento il primo
    inverno; le leve che si possono pagare, una per voce nelle prime tre schermate e tutte quelle che restano
    nell'ultima; poi la primavera, con le sue notizie."""
    # La quiete si misura sulle pronunce nuove: l'annuncio dell'inverno dura quattordici secondi a voce normale, e di
    # più se dice gli scioglimenti; con meno quiete l'ascolto si chiudeva prima delle notizie che lo seguono.
    e = attiva(etichetta="Attendi l'inverno", tipo="pulsante", ascolto=90, quiete=30, intere=True)
    compiuta = next((n for n in etichette() if n == "La partita è compiuta"), None)
    if compiuta:
        # L'ultima capitale è caduta (incarico 43): il riquadro si legge tutto, si chiude, e si ascolta l'inverno che aspettava.
        cmd({"azione": "schermata", "nome": f"partita-compiuta-anno-{anno}", "ascolto": 0.2})
        letto, prima = letta_per_intero(), sentito(e)
        e = attiva(etichetta="Prosegui", tipo="pulsante", ascolto=90, quiete=30, intere=True)
        diario("partita_compiuta", anno=anno, sentito_all_apertura=prima, letto=letto, sentito_dopo=sentito(e))
        CONTI["partite_compiute"] += 1
        if not notizie_in_patria():
            diario("nessuna_notizia", anno=anno, perche="non resta alcun regno avversario")
        else:
            ascolta_le_notizie(anno, "schermata 1", e)
    else:
        ascolta_le_notizie(anno, "schermata 1", e)
    nomi = etichette()
    diario("inverno", anno=anno, sentito=sentito(e), riserve=[n for n in nomi if RISERVA.match(n)],
           mantenimento=[n for n in nomi if n.startswith("Mantenimento dell'esercito") or "sciolt" in n],
           territori=[n for n in nomi if n.startswith(("Territori presi", "Nessun territorio", "Il regno avversario è vinto"))],
           forze=[f["riga"] for f in forze_in_patria()])
    for parola, conto in (("è tuo.", "territori_annunciati_propri"), ("torna all'avversario.", "territori_annunciati_perduti"),
                          ("il regno avversario è vinto", "regni_vinti"), ("Ora confini col", "regni_confinanti_sentiti"),
                          ("se ne sa soltanto il nome", "regno_lontano_nominato"), ("si dice che la sua forza", "regno_lontano_per_voci"),
                          ("La forza del regno", "regno_lontano_certo")):
        if parola in sentito(e):
            CONTI[conto] += 1
    if anno == 1 and CAMBIA_DIFFICOLTA:
        attiva(etichetta="Cambia la difficoltà", tipo="pulsante", ascolto=2.0)
        voci = [n for n in voci_nuove() if n.startswith("Difficoltà ") and ":" in n]
        scelta = attiva(prefisso=f"Difficoltà {CAMBIA_DIFFICOLTA}:", tipo="pulsante", ascolto=6.0, intere=True)
        diario("difficolta_cambiata", anno=anno, voci=voci, sentito=sentito(scelta),
               riga=next((n for n in voci_nuove() if n.startswith("Difficoltà ") and ":" not in n), None))
        CONTI["cambi_di_difficolta"] += 1
    if any("sciolt" in n for n in nomi):
        CONTI["inverni_con_scioglimenti"] += 1
    # Chi porta un miglioramento lo conserva soltanto se lo si mantiene (01 §4.14).
    for _ in range(6):
        if not any("da mantenere entro l'inverno" in f["riga"] for f in forze_in_patria()):
            break
        attiva(prefisso="Mantenimento dell'addestramento mirato.", tipo="pulsante", ascolto=1.5)
        scelte = [n for n in etichette() if re.match(r"^\w+: \d+ atomi di ", n) and "Non si può ordinare" not in n]
        if not scelte:
            chiudi_pannello()
            break
        e = attiva(prefisso=scelte[0].split(" Costa:")[0], tipo="pulsante", ascolto=3.0, intere=True)
        diario("mantenimento_dell_addestramento", anno=anno, scelta=scelte[0], sentito=sentito(e))
        CONTI["mantenimenti_ordinati"] += 1
    if anno == 1:
        attiva(prefisso="Addestramento mirato.", tipo="pulsante", ascolto=1.5)
        scelte = [(costo_in_monete(n), n) for n in etichette()
                  if re.match(r"^\w+: \d+ atomi di ", n) and "Non si può ordinare" not in n and costo_in_monete(n)]
        if scelte:
            scelta = min(scelte, key=lambda x: x[0][0])[1]
            e = attiva(prefisso=scelta.split(" Costa:")[0], tipo="pulsante", ascolto=3.0, intere=True)
            diario("addestramento_mirato", anno=anno, scelta=scelta, sentito=sentito(e))
            CONTI["addestramenti_ordinati"] += 1
        else:
            chiudi_pannello()

    # La fortezza (incarico 42): alla prima schermata, sul primo territorio che la scelta offre.
    voce = next((n for n in etichette() if n.startswith("Fortezza.")), None)
    diario("voce_della_fortezza", anno=anno, voce=voce)
    if COSTRUISCE and voce and "Si sceglie il territorio." in voce:
        aperta = attiva(prefisso="Fortezza.", tipo="pulsante", ascolto=2.5, intere=True)
        scelte = [n for n in etichette() if n.startswith("Il territorio ") and "Rendita:" in n]
        if scelte:
            e = attiva(prefisso=scelte[0].split(" Rendita:")[0], tipo="pulsante", ascolto=6.0, quiete=3, intere=True)
            diario("fortezza_ordinata", anno=anno, scelte=scelte, sentito=sentito(aperta) + " | " + sentito(e),
                   lavori=[n for n in etichette() if n.startswith("Fortezza per")])
            CONTI["fortezze_ordinate"] += 1
        else:
            blocco("la scelta del territorio da fortificare non si apre", anno=anno, sentito=sentito(aperta), voci=voci_nuove()[:12])
            chiudi_pannello()

    # L'acquisizione dell'inverno (incarico 41): la prima che si vuole fra quelle che la schermata offre e si può pagare.
    for nome in ACQUISISCE:
        voce = next((n for n in etichette() if n.startswith(nome + ".") and "Costa:" in n), None)
        if voce is None or "Non si può ordinare" in voce:
            diario("acquisizione_non_ordinabile", anno=anno, nome=nome, voce=voce)
            continue
        e = attiva(prefisso=nome + ".", tipo="pulsante", ascolto=6.0, quiete=3, intere=True)
        dopo = next((n for n in etichette() if n.startswith(nome + ".")), None)
        diario("acquisizione", anno=anno, voce=voce, sentito=sentito(e), dopo=dopo)
        if dopo and "Già ordinat" in dopo:
            CONTI["acquisizioni_ordinate"] += 1
        if not ACQUISISCE_TUTTE:
            break

    def ordina_le_leve(tutte):
        """Le leve che la schermata dice di poter ordinare: una per voce, e nell'ultima schermata finché ce n'è.
        Le voci si rileggono dopo ogni ordine: una leva ordinata toglie risorse alle altre, e una voce letta
        prima può non essere più ordinabile."""
        ordinate, provate = 0, set()
        for _ in range(24 if tutte else 6):
            voci = [n for n in dict.fromkeys(etichette())
                    if n.startswith("Leva di") and "Costa:" in n and "Non si può ordinare" not in n]
            voce = next((v for v in voci if tutte or v.split(".")[0] not in provate), None)
            if voce is None:
                break
            provate.add(voce.split(".")[0])
            prima = monete()
            e = attiva(prefisso=voce.split(".")[0] + ".", tipo="pulsante", ascolto=2.2, intere=True)
            s = sentito(e)
            # La conferma a voce può arrivare dopo che VoiceOver ha finito di leggere altro: se non la si è sentita,
            # che la leva sia ordinata lo dicono le riserve, che sono scese.
            dopo = monete()
            pagata = prima is not None and dopo is not None and dopo < prima
            diario("leva", anno=anno, voce=voce.split(".")[0], sentito=s, monete_prima=prima, monete_dopo=dopo)
            if "ordinat" in s or pagata:
                ordinate += 1
                CONTI["leve_ordinate"] += 1
                if "ordinat" not in s:
                    CONTI["leve_confermate_dalle_sole_riserve"] += 1
            else:
                blocco("leva non confermata", anno=anno, voce=voce, sentito=s)
                break
        return ordinate

    ordina_le_leve(False)
    for stazione in (2, 3, 4):
        e = attiva(etichetta=f"Prosegui alla schermata {stazione} di 4", tipo="pulsante", ascolto=40, quiete=6, intere=True)
        if f"Anno {anno}, inverno, schermata {stazione} di 4" not in etichette():
            blocco("l'inverno non avanza", anno=anno, stazione=stazione, errore=e.get("errore"), sentito=sentito(e),
                   data=[n for n in voci_nuove() if n.startswith(f"Anno {anno}")])
            raise PartitaFerma(f"inverno dell'anno {anno}, schermata {stazione}")
        ascolta_le_notizie(anno, f"schermata {stazione}", e)
        ordina_le_leve(stazione == 4)
    diario("lavori_ordinati", anno=anno, lavori=[n for n in etichette() if (n.startswith("Leva di") or n.startswith("Addestramento")) and "Costa" not in n])
    # In primavera l'annuncio dice anche le reclute nate dall'inverno, una frase per formazione, e le notizie lo
    # seguono. Con due formazioni di reclute sono 594 caratteri, e le notizie cominciano 37,8 secondi dopo
    # (misurato nell'incarico 36): in quel tempo nessuna pronuncia NUOVA comincia. Con 16 e poi con 30 secondi
    # di quiete l'ascolto si chiudeva prima delle notizie; con più reclute l'annuncio è più lungo ancora.
    e = attiva(etichetta="Prosegui alla primavera", tipo="pulsante", ascolto=240, quiete=75, intere=True)
    riquadro = next((n for n in etichette() if n.startswith("Comincia la fase ")), None)
    if riquadro:
        # Il passaggio di fase (incarico 42): lo si legge tutto, lo si chiude, e si ascolta la primavera che aspettava.
        cmd({"azione": "schermata", "nome": f"fase-anno-{anno + 1}", "ascolto": 0.2})
        letto = letta_per_intero()
        prima = sentito(e)
        e = attiva(etichetta="Prosegui", tipo="pulsante", ascolto=240, quiete=75, intere=True)
        diario("passaggio_di_fase", anno=anno + 1, sentito_all_apertura=prima, letto=letto, sentito_dopo=sentito(e))
        CONTI["passaggi_di_fase"] += 1
    if not any(n.startswith(f"Anno {anno + 1}, primavera") for n in etichette()):
        blocco("la primavera non arriva", anno=anno, errore=e.get("errore"), sentito=sentito(e),
               data=[n for n in voci_nuove() if n.startswith("Anno ")])
        raise PartitaFerma(f"primavera dell'anno {anno + 1}")
    ascolta_le_notizie(anno + 1, "primavera", e)
    for parola, conto in (("Acquisizione compiuta", "acquisizioni_sentite"),
                          ("Il regno avversario ha un'acquisizione nuova", "acquisizioni_avversarie_sentite"),
                          ("La fortezza nel", "fortezze_compiute_sentite"),
                          ("Il regno avversario ha costruito una fortezza", "fortezze_avversarie_sentite")):
        if parola in sentito(e):
            CONTI[conto] += 1
    diario("primavera", anno=anno + 1, sentito=sentito(e), riserve=[n for n in etichette() if RISERVA.match(n)],
           acquisizioni=next((n for n in etichette() if n.startswith("Acquisizioni del regno.")), None),
           forze=[f["riga"] for f in forze_in_patria()])
    cmd({"azione": "schermata", "nome": f"primavera-anno-{anno + 1}", "ascolto": 0.2})


def compra_le_scorte(anno):
    """Le scorte e le derrate (01 §5.6.5.2; incarico 40), dal comando della patria: ciò che il comando dice prima, ciò
    che si sente comprandole, e ciò che il comando dice dopo."""
    prima = next((n for n in etichette() if n.startswith("Compra scorte e derrate.")), None)
    if prima is None:
        blocco("la patria non offre le scorte", anno=anno)
        return
    monete_prima = monete()
    e = attiva(prefisso="Compra scorte e derrate.", tipo="pulsante", ascolto=8.0, quiete=4, intere=True)
    dopo = next((n for n in etichette() if n.startswith("Compra scorte e derrate.")), None)
    diario("scorte", anno=anno, comando=prima, sentito=sentito(e), dopo=dopo, monete_prima=monete_prima, monete_dopo=monete())
    if dopo and "Le scorte di quest'anno" in dopo:
        CONTI["scorte_comprate"] += 1


def riprendi():
    """Riprende il regno salvato (incarico 42): la voce dell'avvio, e l'anno che la patria dichiara."""
    e = attiva(etichetta="Riprendi il regno", tipo="pulsante", ascolto=6.0, intere=True)
    data = next((n for n in etichette() if re.match(r"^Anno \d+, ", n)), None)
    if e.get("errore") or data is None or CAMPAGNE not in etichette():
        blocco("il regno salvato non si riprende", errore=e.get("errore"), sentito=sentito(e), etichette=etichette()[:12])
        return None
    diario("regno_ripreso", data=data, sentito=sentito(e), letta=letta_per_intero())
    return int(re.search(r"\d+", data).group(0))


def partita():
    if RIPRENDI:
        primo = riprendi()
        if primo is None:
            return
        return anni_di_gioco(primo)
    e = attiva(etichetta="Nuovo regno", tipo="pulsante", ascolto=3.0, intere=True)
    voci = [n for n in voci_nuove() if n.startswith("Difficoltà ") and ":" in n]
    if e.get("errore") or not voci:
        blocco("la scelta della difficoltà non si apre", errore=e.get("errore"), sentito=sentito(e), etichette=etichette()[:12])
        return
    diario("scelta_della_difficolta", difficolta=DIFFICOLTA, sentito=sentito(e), voci=voci)
    e = attiva(prefisso=f"Difficoltà {DIFFICOLTA}:", tipo="pulsante", ascolto=4.0, intere=True)
    if e.get("errore") or CAMPAGNE not in etichette():
        blocco("il regno non si apre", errore=e.get("errore"), etichette=etichette()[:12])
        return
    diario("patria", anno=1, sentito=sentito(e), letta=letta_per_intero())
    anni_di_gioco(1)


def anni_di_gioco(primo):
    """Gli anni della partita, dal primo che si gioca."""
    for anno in range(primo, primo + ANNI):
        CONTI["anni_cominciati"] += 1
        if SCORTE:
            compra_le_scorte(anno)
        if COMINCIA == "inverno" and anno == primo:
            diario("anno_cominciato_dall_inverno", anno=anno)
        elif not anno_di_guerra(anno):
            break
        try:
            inverno(anno)
        except PartitaFerma as ferma:
            diario("partita_ferma", anno=anno, dove=str(ferma))
            break
        CONTI["anni_finiti"] += 1
        diario("conti", anno=anno, **CONTI)


def main():
    global CANALE
    CANALE = Canale(CARTELLA)
    inizio = time.time()
    try:
        partita()
    finally:
        CONTI["secondi"] = int(time.time() - inizio)
        diario("conti_finali", **CONTI)
        diario("fine")
        print("CONTI " + json.dumps(CONTI, ensure_ascii=False, sort_keys=True), flush=True)
        print(f"diario: {DIARIO}", flush=True)


if __name__ == "__main__":
    main()
