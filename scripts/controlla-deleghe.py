#!/usr/bin/env python3
"""IL CANCELLO DELLE DELEGHE (incarico 36; CLAUDE.md, sezione «Chi decide»).

Il titolare ha fissato ciò che vuole dal gioco; tutto il resto lo decide la sessione, che scrive la decisione
nei documenti col suo motivo. Un documento che PRESCRIVE non lascia dunque una scelta al titolare: questo
controllo rifiuta, nei documenti che prescrivono, le formule che lo fanno.

Che cosa guarda: `CLAUDE.md`, `forma-dei-resoconti.md`, `memoria-infrastruttura.md`, i documenti di progetto
`Fondamenta/00…05`, `Fondamenta/modalita-a-campioni.md` e `Fondamenta/progetto-d-insieme.md`, `valori-provvisori.md`, `matrice-di-copertura.md` e
tutto ciò che sta in `Bilanciamento/` (il rapporto di bilanciamento non contiene domande).

Che cosa NON guarda: i registri (`Fondamenta/registro-decisioni-architetturali.md`, `registro-scostamenti.md`),
`Incarichi/` e `Proposte/`, che sono storia — vi resta scritto ciò che allora era aperto, e chi chiude un punto
vi aggiunge la chiusura senza riscrivere la voce.

Uso:
  python3 scripts/controlla-deleghe.py            esce con 1 e l'elenco se trova una formula
  python3 scripts/controlla-deleghe.py <file…>    controlla i file indicati (per vederlo rifiutare)
"""
import pathlib
import re
import sys

RADICE = pathlib.Path(__file__).resolve().parent.parent

# Le formule che lasciano una scelta al titolare. Elenco chiuso: chi ne conia una nuova la aggiunge qui.
FORMULE = [
    r"da decidere (dal|col|con il) titolare",
    r"decisione (che )?(appartiene|spetta) al titolare",
    r"spetta(no)? al titolare",
    r"non va(nno)? decis[oaie] di (propria )?iniziativa",
    r"nessun modello deve colmare",
    r"(li|lo|la|le) decider[àa] il titolare",
    r"decisione attesa dal titolare",
    r"in attesa (di una decisione |della decisione )?del titolare",
    r"attend(e|ono) (una|la) decisione del titolare",
    r"domand[ae] (aperte )?(per il|al) titolare",
    r"si (chiede|domanda|propone) al titolare",
    r"(rimess[oaie]|lasciat[oaie]) al titolare",
    r"il titolare ha lasciato la questione aperta",
]
ESPRESSIONE = re.compile("|".join(f"(?:{f})" for f in FORMULE), re.IGNORECASE)


def documenti():
    fissi = ["CLAUDE.md", "forma-dei-resoconti.md", "memoria-infrastruttura.md", "valori-provvisori.md",
             "matrice-di-copertura.md", "Fondamenta/modalita-a-campioni.md", "Fondamenta/progetto-d-insieme.md"]
    trovati = [RADICE / f for f in fissi if (RADICE / f).exists()]
    trovati += sorted((RADICE / "Fondamenta").glob("0[0-5]-*.md"))
    trovati += sorted(p for p in (RADICE / "Bilanciamento").rglob("*.md")) if (RADICE / "Bilanciamento").exists() else []
    return trovati


def main():
    da_guardare = [pathlib.Path(a) for a in sys.argv[1:]] or documenti()
    rifiuti = []
    for documento in da_guardare:
        for numero, riga in enumerate(documento.read_text(encoding="utf-8").splitlines(), start=1):
            for trovata in ESPRESSIONE.finditer(riga):
                inizio = max(0, trovata.start() - 60)
                try:
                    nome = documento.resolve().relative_to(RADICE)
                except ValueError:
                    nome = documento
                rifiuti.append(f"{nome}:{numero}: «{trovata.group(0)}» — …{riga[inizio:trovata.end() + 60]}…")
    if rifiuti:
        print("RIFIUTATO: un documento che prescrive lascia una scelta al titolare (CLAUDE.md, «Chi decide»).")
        print("Decidi il punto, scrivi la decisione col suo motivo, e togli la formula.")
        for r in rifiuti:
            print("  " + r)
        return 1
    print(f"deleghe: nessuna scelta lasciata al titolare in {len(da_guardare)} documenti")
    return 0


if __name__ == "__main__":
    sys.exit(main())
