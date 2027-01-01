#!/usr/bin/env python3
"""La sintesi delle partite del tester con VoiceOver dell'incarico 43: che cosa ha fatto, che cosa ha sentito, che
cosa lo ha bloccato. È quella dell'incarico 42 (`Incarichi/42-2027-01-01-prodotti/tester/sintesi.py`) con ciò che la
build 43 fa sentire di nuovo cercato per primo: la patria attaccata, il regno lontano, la partita compiuta. Elenca anche le
chiusure di giornata che non si sono sentite, e quando in media si è sentita «Giornata conclusa». Legge i diari (`diario.jsonl`) che
`scripts/tester.py` scrive, e non altro.

Uso: python3 sintesi.py [cartella di una partita ...]
Senza argomenti le prende tutte: scrive `sintesi.txt` in ciascuna e `riepilogo.txt` qui accanto.
"""
import collections
import json
import pathlib
import re
import sys

QUI = pathlib.Path(__file__).resolve().parent

# Ciò che una chiusura di giornata fa sentire, per specie: il capo della frase, senza i nomi e i numeri.
SPECIE = [
    (r"Fronte bloccato", "il fronte si dichiara bloccato"),
    (r"si blocca", "avviso: il fronte si avvicina al blocco"),
    (r"non è più bloccato", "il fronte non è più bloccato"),
    (r"arrivat[oaie] dalla patria", "una formazione chiamata è arrivata dalla patria"),
    (r"esercito avversario è arrivato|avversari[oa] .*arrivat", "l'esercito avversario è arrivato"),
    (r"oltre la portata dei rifornimenti", "un proprio gruppo esce dalla portata dei rifornimenti"),
    (r"ha pochi viveri|hanno pochi viveri", "un proprio gruppo ha pochi viveri"),
    (r"finito i viveri", "un proprio gruppo ha finito i viveri"),
    (r"raccolto viveri", "un proprio gruppo ha raccolto viveri"),
    (r"formazione dal suo quartier generale|esce dal suo quartier generale", "mossa: una formazione avversaria esce dal suo quartier generale"),
    (r"formazione al suo quartier generale|torna al suo quartier generale", "mossa: una formazione avversaria torna al suo quartier generale"),
    (r"sul tuo quartier generale: è in riga", "mossa: una formazione avversaria marcia sul tuo quartier generale"),
    (r"dal tuo quartier generale: è in riga", "mossa: una formazione avversaria si allontana dal tuo quartier generale"),
    (r"muove una formazione: è in riga|si muove: è in riga", "mossa: una formazione avversaria si muove, e il verso non riguarda chi ascolta"),
    (r"non è più in vista", "mossa: una formazione avversaria non è più in vista"),
    (r"comincia il giorno", "giornata conclusa, comincia il giorno seguente"),
    (r"è arrivat[oa] in riga|sono arrivat[ie] in riga", "un proprio gruppo è arrivato"),
    (r"avvistat", "formazione avversaria avvistata"),
    (r"Rifornimento di .* interrotto", "rifornimento interrotto"),
    (r"Rifornimento di .* ripreso", "rifornimento ripreso"),
    (r"Occupi il quartier generale avversario", "occupi il quartier generale avversario"),
    (r"Tieni il quartier generale avversario", "tieni il quartier generale avversario"),
    (r"occupa il tuo quartier generale|Il tuo quartier generale è occupato", "l'avversario occupa il tuo quartier generale"),
    (r"[Bb]attaglia in sospeso", "battaglia in sospeso"),
    (r"Fronte concluso", "fronte concluso"),
    (r"Comincia l'estate|Comincia l'autunno", "cambio di stagione"),
]


# Ciò che le build da 39 a 43 fanno sentire di nuovo, cercato in ogni testo del diario.
NOVITA = [
    ("la patria: l'attacco che si annuncia", r"[^|«»]*L'avversario marcia sulla patria[^|«»]*|[^|«»]*Aperto il fronte della patria[^|«»]*"),
    ("la patria: chi è chiamato arriva il giorno dopo", r"[^|«»]*sul fronte della patria: arriva al quartier generale[^|«»]*"),
    ("la patria: salva", r"[^|«»]*La patria è salva[^|«»]*"),
    ("la patria: caduta", r"[^|«»]*La patria è caduta[^|«»]*"),
    ("il regno lontano: il nome", r"[^|«»]*se ne sa soltanto il nome[^|«»]*"),
    ("il regno lontano: le voci", r"[^|«»]*(?:Arrivano voci dal|si dice che la forza del)[^|«»]*"),
    ("il regno lontano: la certezza", r"[^|«»]*(?:La|la) forza del regno di Vereth sta [^|«»]*"),
    ("il regno lontano: confina", r"[^|«»]*Ora confini col regno di Vereth[^|«»]*"),
    ("la partita compiuta", r"[^|«»]*La partita è compiuta[^|«»]*"),
    ("fortezza: l'apertura del fronte", r"[^|«»]*ha una fortezza in riga[^|«»]*|[^|«»]*Hai una fortezza in riga[^|«»]*"),
    ("fortezza: la casella", r"[^|«»]*fortezza avversaria, [^|«»]*|[^|«»]*tua fortezza[^|«»]*"),
    ("fortezza: il blocco", r"[^|«»]*Blocchi la fortezza[^|«»]*|[^|«»]*blocca la tua fortezza[^|«»]*"),
    ("fortezza: la sortita che si avvicina", r"[^|«»]*[Ss]ortita imminente[^|«»]*"),
    ("fortezza: la sortita", r"[^|«»]*è uscita contro di te[^|«»]*"),
    ("fortezza: dentro", r"[^|«»]*[Ss]ei dentro la fortezza[^|«»]*|[^|«»]*dentro la tua fortezza[^|«»]*"),
    ("fortezza: presa, o caduta", r"[^|«»]*fortezza[^|«»]*fino all'inverno[^|«»]*"),
    ("fortezza: la voce dell'inverno", r"Fortezza\. [^|«»]*"),
    ("fortezza: l'ordine, il compimento, quella dell'avversario", r"[^|«»]*Fortezza ordinata per[^|«»]*|[^|«»]*La fortezza nel territorio[^|«»]*|[^|«»]*ha costruito una fortezza[^|«»]*"),
    ("le mura in battaglia", r"[^|«»]*mura[^|«»]*"),
    ("postazione rinforzata", r"[^|«»]*(?:rinforza la postazione|postazione rinforzata)[^|«»]*"),
    ("il campo di battaglia", r"[^|«»]*Il campo è [^|«»]*"),
    ("il secondo regno", r"[^|«»]*Ora confini col[^|«»]*"),
    ("l'attacco dell'avversario", r"[^|«»]*L'avversario marcia sul territorio[^|«»]*"),
    ("la fase antica", r"[^|«»]*(?:Comincia la fase antica|arrivato in fondo a ciò che sapeva fare|acquisizioni nuove in questi ambiti)[^|«»]*"),
    ("i tiratori e le macchine da tiro", r"[^|«»]*(?:atomi di tiratori|macchin[ae] da tiro)[^|«»]*"),
    ("un gruppo troppo piccolo", r"[^|«»]*non bastano a formare uno sciame[^|«»]*"),
    ("meteo: la previsione", r"[^|«»]*Domani pioggia, possibilità[^|«»]*"),
    ("meteo: comincia a piovere", r"[^|«»]*Comincia a piovere[^|«»]*"),
    ("meteo: smette", r"[^|«»]*Ha smesso di piovere[^|«»]*"),
    ("marcia forzata: la destinazione", r"[^|«»]*raggiungibile oggi, invece che in[^|«»]*"),
    ("marcia forzata: l'ordine", r"[^|«»]*forza(?:no)? la marcia e arriva[^|«»]*"),
    ("stanchezza: la casella", r"[^|«»]*tu[oaie]i? [^|«»]*stanchezza (?:lieve|grave)[^|«»]*"),
    ("stanchezza: all'apertura della battaglia", r"[^|«»]*(?:combatt|battaglia)[^|«»]*stanc[^|«»]*"),
    ("riposo", r"[^|«»]*la stanchezza passa[^|«»]*"),
    ("agguato: ancora in agguato", r"[^|«»]*ancora in agguato[^|«»]*"),
    ("agguato: una formazione avversaria si è nascosta", r"[^|«»]*si è nascosta: non la vedi più[^|«»]*"),
    ("feriti: ritrovati dal proprio gruppo", r"[^|«»]*feriti guariti[^|«»]*"),
    ("feriti: accolti da un'altra formazione", r"[^|«»]*(?:Dei f|F)eriti di[^|«»]*"),
    ("feriti: un gruppo distrutto si ricompone", r"[^|«»]*si ricompon[^|«»]*"),
    ("acquisizioni: la voce dell'inverno", r"[^|«»]*Vale dalla primavera e per sempre[^|«»]*"),
    ("acquisizioni: compiuta", r"[^|«»]*Acquisizione compiuta[^|«»]*"),
    ("acquisizioni: la riga della patria", r"[^|«»]*Acquisizioni del regno[^|«»]*"),
    ("acquisizioni: dell'avversario", r"[^|«»]*Il regno avversario ha un'acquisizione nuova[^|«»]*"),
    ("scorte: il comando della patria", r"Compra scorte e derrate\. Costa[^|«»]*"),
    ("scorte: l'acquisto", r"[^|«»]*Scorte e derrate comprate[^|«»]*"),
    ("scorte: il comando dopo l'acquisto", r"Compra scorte e derrate\. Non si può[^|«»]*"),
    ("ufficiale: muove una formazione, e il verso non riguarda chi ascolta", r"[^|«»]*muove una formazione: è in riga[^|«»]*"),
    ("il richiamo dell'avversario", r"[^|«»]*ha richiamato il suo esercito[^|«»]*"),
    ("l'avversario si ritira dalla battaglia", r"[^|«»]*avversario si è (?:ritirato|arreso)[^|«»]*"),
    ("la casella contesa: la composizione propria prima della formazione avversaria", r"[^|«»]*tu[oa] [^|«»]*composta da [^|«»]*formazione avversaria[^|«»]*"),
    ("la casella contesa: la composizione propria DOPO la formazione avversaria (com'era)", r"[^|«»]*tu[oa] [^|«»]*formazione avversaria[^|«»]*composta da [^|«»]*"),
    ("viveri: l'uscita dalla portata dei rifornimenti", r"[^|«»]*oltre la portata dei rifornimenti[^|«»]*"),
    ("viveri: l'avviso dei pochi viveri", r"[^|«»]*pochi viveri[^|«»]*"),
    ("viveri: i viveri finiti", r"[^|«»]*finito i viveri[^|«»]*"),
    ("viveri: la raccolta", r"[^|«»]*raccolto viveri[^|«»]*"),
    ("viveri: la casella di un proprio gruppo coi giorni di viveri", r"[^|«»]*tu[oaie]i? [^|«»]*viveri per \d+ giorn[oi][^|«»]*"),
    ("viveri: la casella di un proprio gruppo coi viveri finiti", r"[^|«»]*tu[oaie]i? [^|«»]*viveri finiti[^|«»]*"),
    ("viveri: la destinazione oltre i rifornimenti", r"[^|«»]*oltre i rifornimenti, viveri per[^|«»]*"),
    ("viveri: la destinazione di nuovo dentro i rifornimenti", r"[^|«»]*di nuovo dentro i rifornimenti[^|«»]*"),
    ("privazione: un proprio gruppo senza provviste", r"[^|«»]*tu[oaie]i? [^|«»]*senza provviste[^|«»]*"),
    ("privazione: una formazione avversaria osservata senza provviste", r"[^|«»]*avversari[^|«»]*senza provviste[^|«»]*"),
    ("privazione in battaglia: i propri", r"[^|«»]*I tuoi combattono senza provviste[^|«»]*"),
    ("privazione in battaglia: l'avversario", r"[^|«»]*L'avversario combatte senza provviste[^|«»]*"),
    ("ufficiale: la presentazione prima della battaglia", r"[^|«»]*Comanda l'avversario[^|«»]*(?:prima battaglia su questo fronte|Su questo fronte, battaglie)[^|«»]*"),
    ("ufficiale: fa uscire una formazione dal suo quartier generale", r"[^|«»]*fa uscire una formazione dal suo quartier generale[^|«»]*"),
    ("ufficiale: riporta una formazione al suo quartier generale", r"[^|«»]*riporta una formazione al suo quartier generale[^|«»]*"),
    ("ufficiale: fa marciare una formazione sul tuo quartier generale", r"[^|«»]*fa marciare una formazione sul tuo quartier generale[^|«»]*"),
    ("ufficiale: allontana una formazione dal tuo quartier generale", r"[^|«»]*allontana una formazione dal tuo quartier generale[^|«»]*"),
    ("ufficiale: muove una formazione che non è più in vista", r"[^|«»]*muove una formazione da riga[^|«»]*"),
    ("mossa senza ufficiale nominato", r"[^|«»]*Una formazione avversaria (?:esce dal|torna al|marcia sul|si allontana|lascia)[^|«»]*"),
    ("VoiceOver offre il rotore «Fronti attivi» sulla mappa", r"Use the rotor to access[^|«»]*Fronti attivi"),
]


def testi(valore):
    """Ogni stringa che una riga del diario contiene, a qualunque profondità."""
    if isinstance(valore, str):
        yield valore
    elif isinstance(valore, dict):
        for v in valore.values():
            yield from testi(v)
    elif isinstance(valore, list):
        for v in valore:
            yield from testi(v)


def andirivieni_sentito(righe):
    """Quante volte una mossa sentita riporta una formazione avversaria dov'era due mosse prima — «marcia», «si
    allontana», «marcia» —, qualunque sia il numero di giornate senza mosse in mezzo (S37i). Una battaglia e un fronte
    nuovo fanno ricominciare il conto. Con più formazioni che si muovono insieme può contarne qualcuna di troppo."""
    modello = r"(?:marciare una formazione|allontana una formazione|muove una formazione|marcia sul|si allontana|si muove)[^|]*?: è in riga (\d+), casella (\d+)"
    ultime, mosse, ritorni = [], 0, 0
    for r in righe:
        if r.get("tipo") in ("battaglia_aperta", "campagna_aperta", "entrato_nel_fronte"):
            ultime = []
        if r.get("tipo") != "giornata_chiusa":
            continue
        for dove in re.findall(modello, str(r.get("sentito", ""))):
            mosse += 1
            ritorni += len(ultime) >= 2 and ultime[-2] == dove and ultime[-1] != dove
            ultime.append(dove)
    return f"mosse sentite nelle chiusure di giornata: {mosse}; tornate dov'erano due mosse prima: {ritorni}"


def novita(righe):
    """Per ciascuna specie nuova: quante righe del diario la contengono, e la prima frase per intero."""
    out = []
    for nome, modello in NOVITA:
        quante, prima = 0, None
        for r in righe:
            trovata = None
            for t in testi({k: v for k, v in r.items() if k not in ("tipo", "ora")}):
                m = re.search(modello, t)
                if m:
                    trovata = m.group(0).strip()
                    break
            if trovata:
                quante += 1
                if prima is None:
                    prima = (r.get("ora"), r.get("anno"), r.get("tipo"), trovata)
        if quante:
            out.append(f"  {quante:4d} righe — {nome}; la prima [{prima[0]}] anno {prima[1]}, riga «{prima[2]}»: «{corto(prima[3], 420)}»")
        else:
            out.append(f"     0 righe — {nome}: NON SENTITO in questa partita")
    return out


def leggi(cartella):
    righe = []
    for riga in (cartella / "diario.jsonl").read_text(encoding="utf-8").splitlines():
        try:
            righe.append(json.loads(riga))
        except json.JSONDecodeError:
            pass
    return righe


def pezzi(sentito):
    return [p.strip() for p in (sentito or "").split(" | ") if p.strip()]


def corto(testo, quanto=330):
    testo = re.sub(r" (Button|Heading)( Actions available.*)?$", "", testo or "")
    return testo if len(testo) <= quanto else testo[:quanto] + "…"


def sintesi(cartella):
    righe = leggi(cartella)
    if not righe:
        return [f"== {cartella.parent.name}/{cartella.name}: diario vuoto =="], {}
    out = [f"== {cartella.parent.name}/{cartella.name} =="]
    tempi = cartella / "tempi.txt"
    if tempi.exists():
        out.append("lancio: " + tempi.read_text(encoding="utf-8").strip().splitlines()[-1])
    finita = any(r["tipo"] == "fine" for r in righe)
    out.append(f"diario: {len(righe)} righe, dalle {righe[0].get('ora')} alle {righe[-1].get('ora')}; "
               f"partita finita dal tester: {'sì' if finita else 'NO (diario interrotto, o partita in corso)'}")
    specie = collections.Counter()
    battaglie = collections.Counter()
    for r in righe:
        t, anno = r["tipo"], r.get("anno")
        capo = f"[{r.get('ora')}] anno {anno}: " if anno else f"[{r.get('ora')}] "
        if t == "scelta_della_difficolta":
            out.append(capo + f"«Nuovo regno» chiede la difficoltà; sentito: {corto(r.get('sentito'))}")
            out += [f"      voce: {v}" for v in r.get("voci", [])]
            out.append(f"      scelta: {r.get('difficolta')}")
        elif t == "patria":
            out.append(capo + "la patria, letta per intero: " + " / ".join(corto(x, 90) for x in r.get("letta", [])[:14]) + " …")
        elif t == "campagne" and r.get("letta"):
            out.append(capo + f"la schermata delle campagne; stato col tocco magico: «{corto(r.get('stato'))}»; letta per intero:")
            out += [f"      {corto(x, 400)}" for x in r["letta"]]
        elif t == "scelta_del_fronte":
            out.append(capo + f"scelta del territorio ({r.get('perche')}): {r.get('fronte')}")
            out += [f"      voce: {corto(v, 400)}" for v in r.get("voci", [])]
        elif t == "campagna_aperta":
            out.append(capo + f"fronte aperto, {r.get('fronte')}: «{corto(pezzi(r.get('sentito'))[1] if len(pezzi(r.get('sentito'))) > 1 else r.get('sentito'), 200)}»")
        elif t == "stato_all_apertura":
            out.append(capo + f"stato all'apertura: «{corto(r.get('sentito'))}»")
        elif t == "fronte_concluso_aprendosi":
            out.append(capo + f"il fronte su {r.get('fronte')} si conclude aprendosi: «{corto(r.get('sentito'))}»")
        elif t == "giornata_chiusa":
            for p in pezzi(r.get("sentito")):
                for modello, nome in SPECIE:
                    if re.search(modello, p):
                        specie[nome] += 1
                        if nome.startswith(("il fronte", "avviso", "una formazione chiamata", "l'esercito avversario")):
                            out.append(capo + f"giorno {r.get('giorno')}: «{corto(p)}»")
                        break
        elif t == "resoconto_della_battaglia":
            testo = " ".join(r.get("pronunce", []) if isinstance(r.get("pronunce"), list) else [str(r.get("sentito", ""))])
            battaglie["vinte" if "Vittoria" in testo else "perse" if "Sconfitta" in testo else "altre"] += 1
        elif t == "fronte_bloccato":
            out.append(capo + f"FRONTE BLOCCATO, {r.get('fronte')}, giorno {r.get('giorno')}: «{corto(r.get('sentito'), 500)}»")
        elif t == "fronte_lasciato":
            out.append(capo + f"il tester lascia la mappa di {r.get('fronte')}: {r.get('esito')}, al giorno {r.get('giorno')}; fronti aperti {r.get('aperti')}")
        elif t == "dichiarazione_di_conclusione":
            out.append(capo + f"dichiarazione di conclusione, {r.get('fronte')}:")
            out += [f"      {corto(x, 400)}" for x in r.get("pronunce", [])]
        elif t == "ritorno_alle_campagne":
            fatti = [x for x in r.get("letta", []) if x.startswith(("Vinto", "Perso", "Perduto", "Concluso", "Aperto il", "Campagna contro", "Nessuno difendeva"))]
            out.append(capo + "di nuovo alle campagne: " + " / ".join(corto(x, 260) for x in fatti))
        elif t in ("entrato_nel_fronte", "uscito_dal_fronte"):
            out.append(capo + f"{'entra nel fronte' if t.startswith('entrato') else 'esce dal fronte'} {r.get('fronte')}: «{corto(r.get('sentito'))}»"
                       + (f"; stato: «{corto(r.get('stato'))}»" if r.get("stato") else "")
                       + ("; fronti: " + " / ".join(corto(x, 300) for x in r.get("fronti", [])) if r.get("fronti") else ""))
        elif t == "ritorno_in_patria":
            out.append(capo + f"in patria: «{corto(r.get('sentito'), 200)}»; data: {r.get('data')}; fronti: {' / '.join(corto(x, 200) for x in r.get('fronti', []))}")
        elif t == "fronte_aperto_dall_avversario":
            out.append(capo + "L'AVVERSARIO HA APERTO UN FRONTE; la patria: " + " / ".join(corto(x, 400) for x in r.get("righe", [])))
        elif t in ("chiamata", "nessuno_da_chiamare"):
            out.append(capo + f"chiamata sul fronte {r.get('fronte')}: {corto(r.get('voce'), 160) if r.get('voce') else 'nessuno da chiamare'}; sentito: «{corto(r.get('sentito'))}»"
                       + (f"; riga del fronte: {corto(r.get('riga_del_fronte'), 400)}" if r.get("riga_del_fronte") else ""))
        elif t == "destinazione":
            out.append(capo + f"destinazione di {r.get('nome')}: «{corto(r.get('sentito'), 160)}»; riga: {corto(r.get('riga'), 200)}")
        elif t == "inverno":
            out.append(capo + f"l'inverno: «{corto(r.get('sentito'), 900)}»")
            out.append(f"      territori in patria: {r.get('territori')}; riserve: {r.get('riserve')}")
        elif t == "difficolta_cambiata":
            out.append(capo + f"difficoltà cambiata: «{corto(r.get('sentito'))}»; riga in patria: {r.get('riga')}")
        elif t == "primavera":
            out.append(capo + f"la primavera: «{corto(r.get('sentito'), 900)}»")
        elif t == "notizie":
            specie["arrivi di notizie annunciati" if r.get("annunciate") else "arrivi di notizie NON annunciati"] += 1
        elif t in ("apertura_rifiutata", "anno_senza_fronti"):
            out.append(capo + f"{t.replace('_', ' ')}: {corto(json.dumps({k: v for k, v in r.items() if k not in ('tipo', 'ora', 'anno')}, ensure_ascii=False), 500)}")
        elif t == "partita_ferma":
            out.append(capo + f"partita ferma: {r.get('dove')}")
        elif t in ("nessun_fronte_da_aprire", "nessun_territorio_nuovo"):
            out.append(capo + f"{t.replace('_', ' ')}: {corto(json.dumps({k: v for k, v in r.items() if k not in ('tipo', 'ora', 'anno')}, ensure_ascii=False), 500)}")
        elif t == "BLOCCO":
            out.append(capo + "BLOCCO del tester — " + corto(json.dumps({k: v for k, v in r.items() if k not in ("tipo", "ora", "anno")}, ensure_ascii=False), 700))
    out.append("")
    out.append("ciò che le build da 39 a 43 fanno sentire di nuovo, cercato in ogni testo del diario:")
    out += novita(righe)
    out.append("  " + andirivieni_sentito(righe))
    chiusure = [r for r in righe if r["tipo"] == "giornata_chiusa"]
    mute = [r for r in chiusure if not re.search(r"comincia il giorno|Giornata chiusa|Fronte concluso|comincia l'inverno", str(r.get("sentito", "")))]
    out.append(f"  chiusure di giornata {len(chiusure)}, non sentite {len(mute)}"
               + "".join(f"; [{r.get('ora')}] anno {r.get('anno')} giorno {r.get('giorno')}: «{corto(str(r.get('sentito')), 160)}»" for r in mute))
    out.append("")
    out.append("battaglie combattute: " + (", ".join(f"{n} {k}" for k, n in sorted(battaglie.items())) or "nessuna"))
    out.append("ciò che le chiusure di giornata hanno fatto sentire, per specie:")
    out += [f"  {n:4d} × {k}" for k, n in specie.most_common()]
    finali = next((r for r in reversed(righe) if r["tipo"] in ("conti_finali", "conti")), {})
    conti = {k: v for k, v in finali.items() if k not in ("tipo", "ora", "anno")}
    out.append("i conti del tester: " + json.dumps(conti, ensure_ascii=False, sort_keys=True))
    return out, conti


def main():
    cartelle = [pathlib.Path(a) for a in sys.argv[1:]] or sorted(p.parent for p in QUI.glob("*/*/diario.jsonl"))
    riepilogo = ["IL RIEPILOGO DELLE PARTITE DEL TESTER CON VOICEOVER (incarico 43), da sintesi.py sui diari.", ""]
    for cartella in cartelle:
        righe, conti = sintesi(cartella)
        (cartella / "sintesi.txt").write_text("\n".join(righe) + "\n", encoding="utf-8")
        chiavi = ("anni_finiti", "fronti_aperti", "secondi_fronti_aperti", "campagne_vinte", "campagne_perdute", "campagne_senza_vincitore",
                  "territori_presi", "territori_perduti", "territori_difesi", "fronti_aperti_dall_avversario", "chiamate",
                  "blocchi_del_calendario_sentiti", "avvisi_dello_scarto_sentiti", "giornate", "blocchi", "secondi")
        riepilogo.append(righe[0])
        riepilogo += [r for r in righe[1:3]]
        riepilogo.append("  " + ", ".join(f"{k} {conti[k]}" for k in chiavi if k in conti))
        riepilogo += ["  " + r for r in righe if "BLOCCO" in r or "BLOCCATO" in r or "L'AVVERSARIO HA APERTO" in r
                      or "apertura rifiutata" in r or "anno senza fronti" in r]
        riepilogo += ["  " + r.strip() for r in righe if (" righe — " in r and "NON SENTITO" not in r) or "  chiusure di giornata " in r]
        riepilogo += ["  non sentito: " + "; ".join(r.split(" — ")[1].split(":")[0] + (":" + r.split(" — ")[1].split(":")[1] if r.split(" — ")[1].count(":") > 1 else "")
                                                    for r in righe if "NON SENTITO" in r)]
        riepilogo.append("")
    if not sys.argv[1:]:
        (QUI / "riepilogo.txt").write_text("\n".join(riepilogo) + "\n", encoding="utf-8")
    print("\n".join(riepilogo))


if __name__ == "__main__":
    main()
