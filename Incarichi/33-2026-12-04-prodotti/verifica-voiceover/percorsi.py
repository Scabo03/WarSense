#!/usr/bin/env python3
"""I percorsi a controlli dell'incarico 33, con VoiceOver acceso, attraverso il pilota (SessioneInterattivaTest).

Ogni percorso gioca l'interfaccia come chi ascolta — un comando alla volta, le pronunce intere di VoiceOver — e su ciò
che sente e trova fa i propri controlli, ciascuno con il proprio esito in una riga del diario. I percorsi che vogliono
le formazioni in un punto preciso mettono a punto gli scenari nella cartella Documenti dell'app, come farebbe chi tara
dall'iPad (00 §15.4): nessun canale esiste per il solo collaudo.

Uso: percorsi.py <cartella del pilota> <udid> <iphone|ipad> <uscita.jsonl> [percorsi…]
Percorsi: inverno precise riordino intermedie. Con `PERCORSI_SCHERMATE=<cartella>` nell'ambiente scatta una schermata a ogni
controllo. L'impianto — i comandi al pilota, i controlli, il diario — è quello dei percorsi dell'incarico 32.
"""
import json
import os
import pathlib
import re
import subprocess
import sys
import time

CARTELLA, UDID, APPARECCHIO = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]
USCITA = pathlib.Path(sys.argv[4])
APP = "com.scabo.warsense"
TUTTI = ["inverno", "precise", "riordino", "intermedie"]
SCHERMATE = os.environ.get("PERCORSI_SCHERMATE")
PERCORSO = ""
conto = {"si": 0, "no": 0}
_letti, _esiti, _prossimo = 0, {}, None


def _leggi():
    global _letti
    f = CARTELLA / "esiti.jsonl"
    if not f.exists():
        return
    with f.open("rb") as h:
        h.seek(_letti)
        pezzo = h.read()
    fine = pezzo.rfind(b"\n")
    if fine < 0:
        return
    for riga in pezzo[:fine].split(b"\n"):
        try:
            e = json.loads(riga.decode("utf-8"))
        except (json.JSONDecodeError, UnicodeDecodeError):
            continue
        _esiti[e.get("n")] = e
    _letti += fine + 1


def cmd(c, attesa=300):
    global _prossimo
    fc = CARTELLA / "comandi.jsonl"
    if _prossimo is None:
        _prossimo = len(fc.read_text(encoding="utf-8").splitlines()) + 1 if fc.exists() else 1
    n = _prossimo
    _prossimo += 1
    with fc.open("a", encoding="utf-8") as f:
        f.write(json.dumps(dict(c, n=n), ensure_ascii=False) + "\n")
    limite = time.time() + attesa
    while time.time() < limite:
        _leggi()
        if n in _esiti:
            return _esiti[n]
        time.sleep(0.05)
    return {"n": n, "errore": "nessun esito"}


def scrivi(tipo, **dati):
    with USCITA.open("a", encoding="utf-8") as f:
        f.write(json.dumps(dict(apparecchio=APPARECCHIO, percorso=PERCORSO, tipo=tipo, ora=time.strftime("%H:%M:%S"), **dati),
                           ensure_ascii=False) + "\n")


def controlla(che_cosa, esito, **dati):
    conto["si" if esito else "no"] += 1
    if SCHERMATE:  # una schermata a ogni controllo, numerata: se ne consegna una selezione
        dati["schermata"] = "%s-%s-%02d.png" % (APPARECCHIO, PERCORSO, sum(conto.values()))
        subprocess.run(["xcrun", "simctl", "io", UDID, "screenshot", str(pathlib.Path(SCHERMATE) / dati["schermata"])],
                       capture_output=True, timeout=60)
    scrivi("controllo", che_cosa=che_cosa, esito=bool(esito), **dati)
    print(("  si  " if esito else "  NO  ") + che_cosa + ("" if esito else "   " + json.dumps(dati, ensure_ascii=False)[:400]), flush=True)


def albero():
    return [re.sub(r" \[.*$", "", r) for r in cmd({"azione": "albero", "ascolto": 0.2}).get("albero", [])]


def sentito(e):
    piene = [x.get("testo", "") for x in e.get("intere", []) if x.get("testo")]
    return piene + e.get("ascoltate", [])


def attiva(ascolto=5, **chi):
    e = cmd(dict({"azione": "attiva", "ascolto": ascolto, "intere": "ogni"}, **chi))
    scrivi("attiva", chi=chi, sentito=sentito(e), pronunce=e.get("ascoltate"), fuoco=e.get("dopo"), errore=e.get("errore"))
    return e


def puls(nome, ascolto=5):
    return attiva(ascolto, etichetta=nome, tipo="pulsante")


def detto(e, frase):
    """Vero se una pronuncia comincia come la frase: il servizio VoiceOver può troncare a 64 caratteri."""
    return any(p.startswith(frase[:60]) or frase in p for p in sentito(e))


def avvia():
    cmd({"azione": "termina", "ascolto": 0.3})
    cmd({"azione": "avvia", "ascolto": 2.5})
    cmd({"azione": "vo_accendi", "ascolto": 1.5})


def contenitore():
    r = subprocess.run(["xcrun", "simctl", "get_app_container", UDID, APP, "data"], capture_output=True, text=True, timeout=60)
    return pathlib.Path(r.stdout.strip()) if r.returncode == 0 else None


def valori_di_fabbrica():
    cmd({"azione": "termina", "ascolto": 0.3})
    c = contenitore()
    if c:
        (c / "Documents" / "Valori" / "manifest.json").unlink(missing_ok=True)


def sul_guado(giocatore, avversario):
    """Le formazioni dove il percorso le vuole sulla mappa del guado, un regno nuovo e la sua campagna aperta."""
    valori_di_fabbrica()
    avvia()
    cmd({"azione": "termina", "ascolto": 0.3})
    f = contenitore() / "Documents" / "Valori" / "scenari-campagna.json"
    d = json.loads(f.read_text(encoding="utf-8"))

    def reparto(atomi):
        return [{"archetipo": "fanteria_leggera", "atomi": atomi}]
    s = d["campagna_piccola"]
    s["gruppi_giocatore"] = [{"riga": r, "colonna": c, "composizione": reparto(6)} for r, c in giocatore]
    s["gruppi_avversario"] = [{"riga": r, "colonna": c, "composizione": reparto(6)} for r, c in avversario]
    f.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
    avvia()
    puls("Nuovo regno", 4)
    puls("Apri la campagna", 3)
    return puls("fronte del guado, mappa 4 per 4", 22)


def etichetta_di(riga, casella):
    return next((n for n in albero() if n.startswith(f"riga {riga}, casella {casella},")), "")


def stato():
    e = cmd({"azione": "multi_tocco", "tocchi": 2, "dita": 2, "etichetta": "Registro della campagna", "tipo": "pulsante",
             "ascolto": 24, "quiete": 4, "intere": "ogni"})
    scrivi("tocco_magico", sentito=sentito(e), errore=e.get("errore"))
    return e


def chiudi_giornata(ascolto=34):
    e = cmd({"azione": "attiva", "etichetta": "Chiudi la giornata", "tipo": "pulsante", "ascolto": ascolto, "quiete": 5, "intere": "ogni"})
    scrivi("giornata_chiusa", sentito=sentito(e), pronunce=e.get("ascoltate"), errore=e.get("errore"))
    return e


# ------------------------------------------------------------------------------------------ i percorsi
CODA = ", comprese le leve per la primavera"


def notizie_in_patria():
    """Le righe delle notizie come la patria le mostra, nell'ordine in cui VoiceOver le percorre."""
    return [n for n in albero() if n.startswith("Sul fronte ")]


def notizie_sentite(e):
    """L'annuncio delle notizie, com'è stato pronunciato per intero."""
    return [p for p in sentito(e) if p.startswith("Notizie sull'avversario")]


def trascrivi(quando, e):
    """Mette nel diario ciò che VoiceOver ha pronunciato delle notizie, e le righe che la patria mostra."""
    scrivi("notizie", quando=quando, pronunciato=notizie_sentite(e), righe=notizie_in_patria())


def inverno():
    """Le notizie d'inverno (01 §5.9.1.7; 02 §6.5.8): il fondo alla prima schermata, le successive a ogni schermata, le più
    nitide con la primavera; sempre nello stesso posto della patria; nel registro. Regno nuovo, valori di fabbrica."""
    valori_di_fabbrica()
    avvia()
    puls("Nuovo regno", 4)
    nomi = albero()
    controlla("prima dell'inverno la patria dice che le notizie non sono ancora arrivate",
              "Notizie sull'avversario" in nomi and "Nessuna notizia sull'avversario: arrivano con l'inverno" in nomi, nomi=nomi[:24])
    e = puls("Attendi l'inverno", 40)
    trascrivi("prima schermata", e)
    prime = ["Sul fronte del guado, per voci corse: l'avversario ha fra 16 e 32 atomi in armi" + CODA,
             "Sul fronte dell'istmo, per voci corse: l'avversario ha fra 32 e 48 atomi in armi" + CODA,
             "Sul fronte della pianura lunga, per voci corse: l'avversario ha fra 16 e 32 atomi in armi" + CODA]
    controlla("alla prima schermata si sente «Notizie sull'avversario» col fondo, per voci corse",
              any(p.startswith("Notizie sull'avversario. Sul fronte del guado, per voci corse: l'avversario ha fra 16 e 32 atomi in armi") for p in sentito(e)),
              sentito=sentito(e))
    controlla("l'annuncio dice i tre fronti, nell'ordine dei fronti",
              any("Sul fronte dell'istmo" in p and "Sul fronte della pianura lunga" in p and p.index("guado") < p.index("istmo") < p.index("pianura")
                  for p in notizie_sentite(e)), sentito=notizie_sentite(e))
    controlla("la patria mostra le stesse frasi, una riga per fronte", notizie_in_patria() == prime, righe=notizie_in_patria())
    nomi = albero()
    controlla("stanno dopo le forze e prima dei lavori da ordinare, sotto la propria intestazione",
              "Notizie sull'avversario" in nomi and "Forze" in nomi and "Lavori da ordinare" in nomi
              and nomi.index("Forze") < nomi.index("Notizie sull'avversario") < nomi.index("Lavori da ordinare"), nomi=nomi[:30])
    viste = [prime]
    for k in (2, 3, 4):
        e = puls(f"Prosegui alla schermata {k} di 4", 34)
        trascrivi(f"schermata {k}", e)
        controlla(f"alla schermata {k} si sente la schermata e poi le notizie",
                  detto(e, f"Inverno, schermata {k} di 4") and bool(notizie_sentite(e)), sentito=sentito(e))
        righe = notizie_in_patria()
        controlla(f"alla schermata {k} le righe della patria sono quelle pronunciate",
                  len(righe) == 3 and all(any(r in p for p in notizie_sentite(e)) for r in righe), righe=righe, sentito=notizie_sentite(e))
        # Il fuoco: se VoiceOver lo spostasse su un altro elemento lo leggerebbe. Dopo la schermata e le notizie non deve
        # pronunciare altro. (Il campo «dopo» del pilota è l'ultima pronuncia, non l'elemento col fuoco: il controllo
        # scritto per primo lo prendeva per il fuoco, e falliva a ogni schermata con le notizie come ultima pronuncia.)
        altre = [p for p in (e.get("ascoltate") or []) if not (p.startswith("Inverno, schermata") or p.startswith("Notizie sull'avversario")
                                                               or p.startswith("Prosegui alla schermata"))]
        controlla(f"alla schermata {k} VoiceOver non pronuncia altro che la schermata e le notizie: il fuoco non si sposta",
                  not altre and (e.get("dopo") or "").startswith("Notizie sull'avversario"), altre=altre, ultima=e.get("dopo"))
        viste.append(righe)
    controlla("alla seconda schermata la notizia sul guado conta le leve che l'avversario ha ordinato alla prima",
              viste[1][:1] == ["Sul fronte del guado, per voci corse: l'avversario ha fra 32 e 48 atomi in armi" + CODA], righe=viste[1])
    controlla("dalla terza schermata il livello sale: «per notizie incerte», col passo più stretto",
              viste[2] == ["Sul fronte del guado, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi" + CODA,
                           "Sul fronte dell'istmo, per notizie incerte: l'avversario ha fra 36 e 48 atomi in armi" + CODA,
                           "Sul fronte della pianura lunga, per notizie incerte: l'avversario ha fra 24 e 36 atomi in armi" + CODA], righe=viste[2])
    e = puls("Prosegui alla primavera", 50)
    trascrivi("primavera", e)
    di_primavera = ["Sul fronte del guado, per notizie attendibili: l'avversario ha fra 40 e 48 atomi in armi" + CODA + "; le formazioni armate sono fra 1 e 3",
                    "Sul fronte dell'istmo, per notizie attendibili: l'avversario ha fra 32 e 40 atomi in armi" + CODA + "; le formazioni armate sono fra 1 e 3",
                    "Sul fronte della pianura lunga, per notizie attendibili: l'avversario ha fra 24 e 32 atomi in armi" + CODA + "; le formazioni armate sono fra 1 e 3"]
    controlla("con la primavera si sente la primavera e poi le notizie più nitide",
              detto(e, "Comincia la primavera dell'anno 2") and bool(notizie_sentite(e)), sentito=sentito(e))
    controlla("in primavera le notizie restano in patria: «per notizie attendibili», con le formazioni", notizie_in_patria() == di_primavera,
              righe=notizie_in_patria())
    nomi = albero()
    controlla("in primavera si leggono prima di scegliere il fronte",
              "Notizie sull'avversario" in nomi and "Apri la campagna" in nomi and nomi.index("Notizie sull'avversario") < nomi.index("Apri la campagna"),
              nomi=nomi[:30])
    controlla("nessuna riga dice un numero solo, e nessuna dice «certo»",
              all(re.search(r"fra \d+ e \d+ atomi", r) and not re.search(r"\bcert", r) for v in viste + [di_primavera] for r in v))
    cmd({"azione": "schermata", "nome": f"notizie-primavera-{APPARECCHIO}", "ascolto": 0.3})
    puls("Registro della patria", 5)
    voci = [n for n in albero() if ": Sul fronte " in n]
    scrivi("registro_della_patria", voci=voci)
    controlla("il registro della patria conserva le notizie, con l'anno e la stagione, dal più recente",
              bool(voci) and voci[0].startswith("Anno 2, primavera: Sul fronte ") and any(v.startswith("Anno 1, inverno: Sul fronte del guado, per voci corse") for v in voci),
              voci=voci[:4], quante=len(voci))
    puls("Chiudi il registro", 4)
    # La campagna dell'anno nuovo sul fronte che l'avversario ha rinforzato: la mappa si apre, e la partita prosegue.
    puls("Apri la campagna", 4)
    e = puls("fronte del guado, mappa 4 per 4", 40)
    nomi = albero()
    controlla("la campagna del secondo anno sul guado si apre", "Chiudi la giornata" in nomi, nomi=nomi[:8])


def precise():
    """I livelli più alti (01 §5.9.1.7.1): una campagna che prende il quartier generale avversario con gli esploratori sul
    fronte porta la notizia su quel fronte al livello più alto già alla prima schermata; gli altri fronti restano al fondo.
    Le formazioni si mettono dove servono dagli scenari nella cartella Documenti, come farebbe chi tara (00 §15.4)."""
    sul_guado([(1, 2), (4, 1), (3, 1), (2, 1), (1, 1)], [(4, 4)])
    for _ in range(4):
        e = chiudi_giornata()
        if detto(e, "Campagna conclusa"):
            break
    controlla("la campagna si conclude con la presa del quartier generale avversario",
              detto(e, "Campagna conclusa: il quartier generale avversario è caduto. Hai vinto"), sentito=sentito(e))
    puls("Torna in patria", 8)
    e = puls("Attendi l'inverno", 40)
    trascrivi("prima schermata dopo la presa", e)
    righe = notizie_in_patria()
    controlla("sul fronte conquistato la notizia è «per notizie molto precise» già alla prima schermata, e dice le formazioni",
              bool(righe) and righe[0].startswith("Sul fronte del guado, per notizie molto precise: l'avversario ha fra ")
              and "; le formazioni armate sono " in righe[0], righe=righe)
    controlla("sugli altri fronti resta il fondo, «per voci corse»",
              len(righe) == 3 and all(", per voci corse: " in r for r in righe[1:]), righe=righe)
    m = re.search(r"fra (\d+) e (\d+) atomi", righe[0]) if righe else None
    controlla("l'intervallo più preciso ha il passo di quattro atomi, e non è un numero solo",
              bool(m) and int(m.group(2)) - int(m.group(1)) == 4, riga=righe[:1])
    controlla("l'annuncio pronuncia la stessa frase della riga", bool(righe) and any(righe[0] in p for p in notizie_sentite(e)),
              sentito=notizie_sentite(e))
    cmd({"azione": "schermata", "nome": f"notizie-precise-{APPARECCHIO}", "ascolto": 0.3})
    e = puls("Prosegui alla schermata 2 di 4", 34)
    trascrivi("seconda schermata dopo la presa", e)
    controlla("alla seconda schermata la notizia sul fronte conquistato resta al livello più alto",
              any(r.startswith("Sul fronte del guado, per notizie molto precise") for r in notizie_in_patria()), righe=notizie_in_patria())


def riordino():
    """Gli assetti e il riordino (01 §4.8, §5.6.8.1; 02 §10.3.1), e il passo che spende tutto il turno (01 §9.5.0.4; 02
    §3.3.1, §9.2.3): nove cavalieri che si raggruppano da sé in tre sciami da tre si riordinano in uno sciame da nove; in
    battaglia il mazzo porta quello sciame, e al secondo turno il suo passo in avanti costa tutto il volume del turno."""
    valori_di_fabbrica()
    avvia()
    cmd({"azione": "termina", "ascolto": 0.3})
    f = contenitore() / "Documents" / "Valori" / "scenari-campagna.json"
    d = json.loads(f.read_text(encoding="utf-8"))
    s = d["campagna_piccola"]
    s["gruppi_giocatore"] = [{"riga": 2, "colonna": 2, "composizione": [{"archetipo": "cavalleria_manovrata", "atomi": 9}]},
                             {"riga": 4, "colonna": 4, "composizione": [{"archetipo": "fanteria_leggera", "atomi": 3}], "categoria": "ricognizione", "competenza": 5}]
    s["gruppi_avversario"] = [{"riga": 1, "colonna": 2, "composizione": [{"archetipo": "fanteria_pesante", "atomi": 8}]}]
    f.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
    avvia()
    puls("Nuova campagna, mappa piccola", 14)
    attiva(3, prefisso="riga 2, casella 2")
    voci = albero()
    controlla("il pannello del gruppo offre «Riordina gli assetti»", "Riordina gli assetti" in voci, voci=voci[:14])
    e = puls("Riordina gli assetti", 8)
    nomi = albero()
    scrivi("schermata_di_ridistribuzione", albero=nomi, sentito=sentito(e), fuoco=e.get("dopo"))
    controlla("si apre la schermata di ridistribuzione, col fuoco sul titolo", (e.get("dopo") or "").startswith("Riordina ")
              or any(p.startswith("Riordina ") for p in e.get("ascoltate", [])), fuoco=e.get("dopo"), pronunce=e.get("ascoltate"))
    controlla("una riga per ogni taglia che si può scegliere, nessuno sciame scelto",
              "Sciami da 9 atomi: nessuno" in nomi and "Sciami da 6 atomi: nessuno" in nomi, nomi=nomi)
    controlla("la riga di stato dice il resto: tre sciami da tre, nessuno fuori",
              "Il resto: 3 sciami da 3 atomi. Nessun atomo resta fuori" in nomi, nomi=nomi)
    e = puls("Conferma il riordino: spende la giornata", 6)
    controlla("la conferma che non cambia nulla lo dice, e la schermata resta",
              detto(e, "Nessun cambiamento: gli sciami sono già questi") and "Annulla il riordino" in albero(), sentito=sentito(e))
    e = attiva(6, etichetta="Sciami da 9 atomi: nessuno", tipo="pulsante")
    nomi = albero()
    controlla("attivata, la riga della taglia nove passa a uno", "Sciami da 9 atomi: 1" in nomi, nomi=nomi)
    controlla("e si sente la riga di stato: che cosa resta al raggruppamento automatico",
              any("resta fuori" in p or "restano fuori" in p for p in sentito(e)), sentito=sentito(e))
    e = attiva(6, etichetta="Sciami da 9 atomi: 1", tipo="pulsante")
    controlla("oltre il massimo la riga torna a nessuno", "Sciami da 9 atomi: nessuno" in albero(), nomi=albero())
    attiva(6, etichetta="Sciami da 9 atomi: nessuno", tipo="pulsante")
    e = puls("Conferma il riordino: spende la giornata", 10)
    controlla("confermato, si sente il riordino con gli sciami e i resti",
              any("riordina gli assetti: 1 sciame, nessun atomo fuori" in p or "riordinano gli assetti: 1 sciame, nessun atomo fuori" in p for p in sentito(e)),
              sentito=sentito(e))
    controlla("si torna sulla mappa, col fuoco sulla casella del gruppo",
              "Chiudi la giornata" in albero() and (e.get("dopo") or "").startswith("riga 2, casella 2"), fuoco=e.get("dopo"))
    attiva(3, prefisso="riga 2, casella 2")
    voci = albero()
    controlla("il gruppo ha speso la giornata: il pannello non offre più il riordino", "Riordina gli assetti" not in voci, voci=voci[:12])
    if "Chiudi il pannello" in voci:
        puls("Chiudi il pannello", 2)
    chiudi_giornata(24)
    attiva(3, prefisso="riga 2, casella 2")
    puls("Marcia: scegli la casella sulla mappa", 4)
    attiva(6, prefisso="riga 1, casella 2")
    for _ in range(6):
        e = chiudi_giornata(24)
        if any("attaglia in sospeso" in p for p in sentito(e)):
            break
    mio = next((n for n in albero() if re.match(r"^riga \d+, casella \d+, tu(o|a|oi|e) \w+, (?!formazione)", n)), "")
    m = re.match(r"^riga \d+, casella \d+", mio)
    attiva(3, prefisso=m.group(0) if m else "riga 1, casella 2")
    e = puls("Apri la battaglia", 12)
    mazzo = [n for n in cmd({"azione": "albero", "ascolto": 0.2}).get("albero", []) if "esemplar" in n]
    scrivi("mazzo", voci=mazzo)
    controlla("il mazzo porta lo sciame da nove del riordino, e non tre sciami da tre",
              any("9 atomi" in n for n in mazzo) and not any("3 atomi" in n and "cavalleria" in n for n in mazzo), mazzo=mazzo)
    # Primo turno: lo sciame si schiera nella cella più avanzata che il volume paga.
    tessera = next((n for n in mazzo if "9 atomi" in n and "0 esemplari" not in n), None)
    if tessera:
        attiva(2, etichetta=re.sub(r" \[.*$", "", tessera))
        valide = [n for n in albero() if re.search(r", libera, costa \d+, restano \d+$", n)]
        if valide:
            scelta = min(valide, key=lambda n: int(re.search(r"riga (\d+)", n).group(1)))
            attiva(4, prefisso=re.match(r"^riga \d+, cella \d+", scelta).group(0))
    puls("Fine del turno", 12)
    # Dal secondo turno: il passo in avanti costa più del volume del turno. Si designa lo spostamento e si ascolta.
    trovato = False
    for turno in range(4):
        if "Resoconto della battaglia" in albero():
            break
        mio = next((n for n in albero() if re.match(r"^riga \d+, cella \d+, tu(o|a|oi|e) ", n)), None)
        if not mio:
            break
        attiva(3, prefisso=re.match(r"^riga \d+, cella \d+", mio).group(0))
        voci = albero()
        if "Scegli la destinazione sulla griglia" not in voci:
            if "Chiudi il pannello" in voci:
                puls("Chiudi il pannello", 2)
            puls("Fine del turno", 12)
            continue
        e = puls("Scegli la destinazione sulla griglia", 8)
        celle = [n for n in albero() if "costa tutto il volume del turno" in n]
        scrivi("designazione", turno=turno + 2, sentito=sentito(e), celle=celle[:6])
        if celle:
            trovato = True
            controlla("la designazione dichiara una volta la conseguenza del passo che spende il turno",
                      any("costa tutto il volume del turno non lascia volume" in p for p in sentito(e)), sentito=sentito(e))
            controlla("la cella di destinazione dice «costa tutto il volume del turno» al posto del costo e del residuo",
                      all(re.search(r"costa tutto il volume del turno, \d+$", n) for n in celle), celle=celle[:4])
            avanti = min(celle, key=lambda n: int(re.search(r"riga (\d+)", n).group(1)))
            riga_prima = int(re.search(r"riga (\d+)", mio).group(1))
            e = attiva(6, prefisso=re.match(r"^riga \d+, cella \d+", avanti).group(0))
            dopo = next((n for n in albero() if re.match(r"^riga \d+, cella \d+, tu(o|a|oi|e) ", n)), "")
            controlla("confermato, il reparto ha fatto il passo", bool(dopo) and int(re.search(r"riga (\d+)", dopo).group(1)) < riga_prima,
                      prima=mio, dopo=dopo, sentito=sentito(e))
            attiva(3, prefisso=re.match(r"^riga \d+, cella \d+", dopo).group(0) if dopo else "riga 1, cella 1")
            voci = albero()
            controlla("in quel turno il reparto non può spostarsi ancora", "Scegli la destinazione sulla griglia" not in voci, voci=voci[:10])
            if "Chiudi il pannello" in voci:
                puls("Chiudi il pannello", 2)
            cmd({"azione": "schermata", "nome": f"passo-{APPARECCHIO}", "ascolto": 0.3})
            break
        # nessuna cella a tutto il turno: si avanza di un passo ordinario e si riprova al turno dopo
        mete = [n for n in albero() if re.search(r", libera, costa \d+, restano \d+$", n)]
        if mete:
            scelta = min(mete, key=lambda n: int(re.search(r"riga (\d+)", n).group(1)))
            attiva(4, prefisso=re.match(r"^riga \d+, cella \d+", scelta).group(0))
        else:
            attiva(3, prefisso=re.match(r"^riga \d+, cella \d+", mio).group(0))
        puls("Fine del turno", 12)
    controlla("in battaglia si incontra il passo che spende tutto il volume del turno", trovato)


def intermedie():
    """I livelli intermedi (01 §5.9.1.7.1): una campagna richiamata, senza conquista e con gli esploratori sul fronte,
    porta sul fronte combattuto notizie più precise di quelle degli altri fronti ma non subito le più precise; salgono a
    ogni schermata, e fra esse c'è il livello «per notizie precise». Gli altri fronti seguono il fondo."""
    sul_guado([(4, 2), (4, 3), (4, 4), (4, 1), (3, 1)], [(1, 2)])
    attiva(12, prefisso="Richiama l'esercito in patria")
    e = puls("Conferma il richiamo", 18)
    controlla("la campagna si conclude col richiamo", detto(e, "Campagna conclusa: hai richiamato l'esercito in patria"), sentito=sentito(e))
    puls("Torna in patria", 8)
    ordine = ["per voci corse", "per notizie incerte", "per notizie attendibili", "per notizie precise", "per notizie molto precise"]

    def livello(riga):
        return next((k for k, l in enumerate(ordine) if f", {l}: " in riga), -1)
    visti = []
    e = puls("Attendi l'inverno", 40)
    trascrivi("prima schermata dopo il richiamo", e)
    righe = notizie_in_patria()
    visti.append([livello(r) for r in righe])
    controlla("sul fronte combattuto la notizia è più precisa che sugli altri già alla prima schermata",
              len(righe) == 3 and livello(righe[0]) > max(livello(righe[1]), livello(righe[2])), righe=righe)
    controlla("l'annuncio pronuncia la stessa frase della riga", bool(righe) and any(righe[0] in p for p in notizie_sentite(e)),
              sentito=notizie_sentite(e))
    for k in (2, 3, 4):
        e = puls(f"Prosegui alla schermata {k} di 4", 34)
        trascrivi(f"schermata {k} dopo il richiamo", e)
        visti.append([livello(r) for r in notizie_in_patria()])
    e = puls("Prosegui alla primavera", 50)
    trascrivi("primavera dopo il richiamo", e)
    visti.append([livello(r) for r in notizie_in_patria()])
    scrivi("livelli", per_arrivo=visti)
    guado = [v[0] for v in visti if v]
    controlla("le notizie arrivano cinque volte, una riga per fronte", [len(v) for v in visti] == [3] * 5, livelli=visti)
    controlla("sul fronte combattuto il livello non scende mai da un arrivo all'altro", len(guado) == 5 and guado == sorted(guado), livelli=visti)
    controlla("fra le notizie del fronte combattuto c'è il livello «per notizie precise»", 3 in guado, livelli=visti)
    controlla("gli altri fronti seguono il fondo: voci corse, voci corse, incerte, incerte, attendibili",
              [v[1:] for v in visti] == [[0, 0], [0, 0], [1, 1], [1, 1], [2, 2]], livelli=visti)


PERCORSI = dict(inverno=inverno, precise=precise, riordino=riordino, intermedie=intermedie)
USCITA.parent.mkdir(parents=True, exist_ok=True)
for nome in sys.argv[5:] or TUTTI:
    PERCORSO = nome
    print("== " + nome, flush=True)
    t0 = time.time()
    try:
        PERCORSI[nome]()
    except Exception as errore:  # un percorso caduto non ferma gli altri: si dichiara
        controlla("il percorso arriva in fondo", False, errore=repr(errore))
    scrivi("durata", secondi=round(time.time() - t0))
valori_di_fabbrica()
print(f"controlli: {conto['si']} su {conto['si'] + conto['no']}", flush=True)
scrivi("fine", controlli_riusciti=conto["si"], controlli=conto["si"] + conto["no"])
