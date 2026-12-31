#!/usr/bin/env python3
"""CIÒ CHE VOICEOVER HA PRONUNCIATO, dal registro del pilota (incarichi 39 e 40). Il diario del tester tiene ciò che il
tester ha ascoltato nelle finestre in cui ascoltava; il pilota (`esiti.jsonl`, campo `ascoltate` di ogni comando)
tiene ogni frase che VoiceOver ha pronunciato durante la partita. Questo script cerca lì le frasi che le build 39 e 40
fanno sentire di nuovo, e per ciascuna specie scrive in quante voci del campo `ascoltate` compare e le prime, col
numero del comando del pilota durante il quale è stata sentita. Il numero NON è quante volte VoiceOver l'ha
detta: la stessa pronuncia compare nelle `ascoltate` di più comandi consecutivi. Dice se è stata detta, e quando.

Molte frasi compaiono troncate a 64 caratteri: è il registro del pilota che in quelle righe le accorcia, e non
dice se VoiceOver le abbia pronunciate per intero o sia stato interrotto dal comando seguente.

Il registro del pilota pesa megabyte e non si consegna: questo è il suo estratto.

Uso: python3 ascoltato-dal-pilota.py <esiti.jsonl> <file di uscita>
"""
import collections
import json
import re
import sys

SPECIE = [
    ("le scorte: il comando e l'acquisto", r"scorte e derrate|Scorte e derrate"),
    ("la formazione che si muove, senza un verso che riguardi chi ascolta", r"muove una formazione: è in riga"),
    ("il richiamo dell'avversario", r"ha richiamato il suo esercito"),
    ("la ritirata dell'avversario dalla battaglia", r"avversario si è (?:ritirato|arreso)"),
    ("l'uscita dalla portata dei rifornimenti", r"oltre la portata dei rifornimenti"),
    ("i pochi viveri", r"pochi viveri"),
    ("i viveri finiti", r"finito i viveri"),
    ("la raccolta", r"raccolto viveri"),
    ("la casella di un proprio gruppo coi giorni di viveri", r"tu[oaie]i? .*viveri per \d+ giorn"),
    ("la casella di un proprio gruppo coi viveri finiti", r"tu[oaie]i? .*viveri finiti"),
    ("la destinazione oltre i rifornimenti", r"oltre i rifornimenti, viveri per"),
    ("la destinazione di nuovo dentro i rifornimenti", r"di nuovo dentro i rifornimenti"),
    ("un proprio gruppo senza provviste", r"tu[oaie]i? .*senza provviste"),
    ("un proprio gruppo in sosta di rifornimento", r"sosta di rifornimento"),
    ("una formazione avversaria senza provviste", r"avversari.*senza provviste"),
    ("la privazione in battaglia, i propri", r"I tuoi combattono senza provviste"),
    ("la privazione in battaglia, l'avversario", r"L'avversario combatte senza provviste"),
    ("la presentazione dell'ufficiale prima della battaglia", r"^Comanda l'avversario"),
    ("mossa: esce dal suo quartier generale", r"(?:fa uscire una formazione|esce) dal suo quartier generale"),
    ("mossa: torna al suo quartier generale", r"(?:riporta una formazione|torna) al suo quartier generale"),
    ("mossa: marcia sul tuo quartier generale", r"(?:fa marciare una formazione|marcia) sul tuo quartier generale"),
    ("mossa: si allontana dal tuo quartier generale", r"(?:allontana una formazione|si allontana) dal tuo quartier generale"),
    ("mossa: non è più in vista", r"non è più in vista"),
    ("il richiamo impedito", r"non si può richiamare|adesso non si può"),
]


def main():
    esiti, uscita = sys.argv[1], sys.argv[2]
    quante = collections.Counter()
    prime = collections.defaultdict(list)
    comandi = 0
    for riga in open(esiti, encoding="utf-8", errors="replace"):
        try:
            d = json.loads(riga)
        except json.JSONDecodeError:
            continue
        comandi += 1
        for frase in d.get("ascoltate") or []:
            for nome, modello in SPECIE:
                if re.search(modello, frase):
                    quante[nome] += 1
                    if len(prime[nome]) < 3 and frase not in [f for _, f in prime[nome]]:
                        prime[nome].append((d.get("n"), frase))
    out = [f"Ciò che VoiceOver ha pronunciato, dal registro del pilota ({comandi} comandi): le frasi nuove della build 39.",
           "Prodotto da ascoltato-dal-pilota.py. I numeri sono le voci del campo «ascoltate» in cui la frase compare: la stessa",
           "pronuncia compare in più comandi consecutivi, sicché il numero dice SE è stata detta, non quante volte.", ""]
    for nome, _ in SPECIE:
        if quante[nome]:
            out.append(f"{quante[nome]:5d} × {nome}")
            out += [f"          comando {n}: «{f[:400]}»" for n, f in prime[nome]]
        else:
            out.append(f"    0 × {nome}: NON PRONUNCIATO in questa partita")
    open(uscita, "w", encoding="utf-8").write("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()
