#!/usr/bin/env python3
"""Le mutazioni della condotta ingenua e della misura di chi cerca la battaglia (incarico 35): per ciascuna si
cambia UNA riga del sorgente, si eseguono le prove di CondottaIngenuaTest, si annota quali falliscono, e si
ripristina il file. Uso: mutazioni.py <radice del repo> <file di uscita>"""
import subprocess, sys, pathlib, re
radice = pathlib.Path(sys.argv[1]); uscita = pathlib.Path(sys.argv[2])
INGENUA = radice / "Codice/Sources/Verifica/CondottaIngenua.swift"
MISURA = radice / "Codice/Sources/Verifica/MisuraFrequenzaBattaglie.swift"
MUTAZIONI = [
    ("M1 entra anche dove vede una formazione armata che non è sul quartier generale", INGENUA,
     "guard casella == meta || !vedeUnArmata(casella),", "guard true,"),
    ("M2 senza provviste ma senza sosta dovuta continua a marciare", INGENUA,
     "if gruppo.deveRifornirsi || gruppo.turniSenzaProvviste > 0 {", "if gruppo.deveRifornirsi {"),
    ("M3 non entra nel quartier generale avversario quando lo vede difeso", INGENUA,
     "guard casella == meta || !vedeUnArmata(casella),", "guard !vedeUnArmata(casella),"),
    ("M4 marcia verso la casella che la allontana", INGENUA,
     "guard distanza < adesso else { continue }", "guard distanza > adesso else { continue }"),
    ("M5 la ricognizione non esplora", INGENUA,
     "candidati.append(.esplorazione(gruppo: gruppo.id))", "candidati.append(.presidio(gruppo: gruppo.id))"),
    ("M6 chi ha cercato: il primo occupante letto al contrario", MISURA,
     "if battaglia.primoOccupante == .avversario { return .dalGiocatore }",
     "if battaglia.primoOccupante == .giocatore { return .dalGiocatore }"),
    ("M7 chi ha cercato: l'arrivo del giocatore nella stessa chiusura non si guarda", MISURA,
     "if nellaGiornata, arrivo == battaglia.casella { return .daEntrambi }",
     "if nellaGiornata, arrivo == battaglia.casella { return .dallAvversario }"),
    ("M8 chi ha cercato: le battaglie cercate dal giocatore non si contano", MISURA,
     "case .dalGiocatore: cercateDalGiocatore += 1", "case .dalGiocatore: cercateDalGiocatore += 0"),
]
righe = ["# Le mutazioni della condotta ingenua e della misura di chi cerca la battaglia (incarico 35).",
         "# Strumento: questo script; prove: `swift test --filter CondottaIngenuaTest` (8 prove).",
         "# Per ogni mutazione: la riga cambiata e le prove che la rifiutano. «SOPRAVVISSUTA» vuol dire che nessuna prova la rifiuta.", ""]
uccise = 0
for nome, file, vecchio, nuovo in MUTAZIONI:
    originale = file.read_text(encoding="utf-8")
    assert originale.count(vecchio) == 1, (nome, originale.count(vecchio))
    file.write_text(originale.replace(vecchio, nuovo), encoding="utf-8")
    try:
        esito = subprocess.run(["swift", "test", "--filter", "CondottaIngenuaTest"], cwd=radice / "Codice",
                               capture_output=True, text=True)
    finally:
        file.write_text(originale, encoding="utf-8")
    testo = esito.stdout + esito.stderr
    fallite = sorted(set(re.findall(r"Test Case '-\[VerificaTest\.CondottaIngenuaTest (\w+)\]' failed", testo)))
    errori = [l for l in testo.splitlines() if "error:" in l][:6]
    righe.append(f"== {nome}")
    righe.append(f"   file: {file.relative_to(radice)}")
    righe.append(f"   da:   {vecchio}")
    righe.append(f"   a:    {nuovo}")
    if fallite:
        uccise += 1
        righe.append(f"   UCCISA da {len(fallite)} prove: " + ", ".join(fallite))
        for l in errori[:3]:
            righe.append("     " + l.split("CondottaIngenuaTest.swift:")[-1][:300])
    elif "error:" in testo:
        righe.append("   NON COMPILA: " + (errori[0] if errori else ""))
    else:
        righe.append("   SOPRAVVISSUTA")
    righe.append("")
righe.append(f"mutazioni {len(MUTAZIONI)}, uccise {uccise}, sopravvissute {len(MUTAZIONI) - uccise}")
uscita.write_text("\n".join(righe) + "\n", encoding="utf-8")
print("\n".join(righe))
