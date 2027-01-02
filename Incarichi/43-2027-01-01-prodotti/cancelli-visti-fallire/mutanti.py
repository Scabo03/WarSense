#!/usr/bin/env python3
"""I CANCELLI VISTI FALLIRE DI PROPOSITO (incarico 43): in un albero di lavoro a parte mette nel codice un guasto alla
volta, lancia le prove che lo devono rifiutare, e scrive l'uscita. L'albero si ripristina dopo ciascuno.
Uso: mutanti.py <albero di lavoro> [nome…]   (l'albero: `git worktree add <cartella> HEAD`)"""
import subprocess, sys, pathlib, re
C = pathlib.Path(sys.argv[1]).resolve() / 'Codice'
U = pathlib.Path(__file__).resolve().parent
S, G = 'Sources/Motore/', 'Sources/Segnali/'
M = [
 ('l-istruzione-eseguita-resta-in-coda', G+'CodaAnnunci.swift', 'inAttesa.removeAll(where: \\.istruzione)', '', 'CodaAnnunciTest'),
 ('l-istruzione-in-corso-non-cede-il-posto', G+'CodaAnnunci.swift', 'guard eIstruzione else { return nil }', 'guard false else { return nil }', 'CodaAnnunciTest'),
 ('chi-lascia-la-battaglia-se-la-porta-dietro', G+'CodaAnnunci.swift', '    mutating func lasciaIndietro() {\n        inAttesa.removeAll()', '    mutating func lasciaIndietro() {', 'CodaAnnunciTest'),
 ('di-chi-esce-sopra-un-altro-non-si-stima-la-fine', G+'CodaAnnunci.swift', 'guard sovrapposto, let ritmo = ritmi.max()', 'guard false, let ritmo = ritmi.max()', 'CodaAnnunciTest'),
 ('il-ritmo-si-impara-anche-da-chi-e-uscito-sopra', G+'CodaAnnunci.swift', 'if riuscito, !caduto, !sovrapposto,', 'if riuscito, !caduto,', 'CodaAnnunciTest'),
 ('nessuno-marcia-sulla-patria', S+'MotoreRegno.swift', 'let vaInPatria = stato.haIlRegnoLontano &&', 'let vaInPatria = false &&', 'PatriaAttaccataTest|RegnoLontanoNellaSondaTest'),
 ('la-patria-caduta-non-costa-nulla', S+'MotoreRegno.swift', 'if stato.frontiDellAnno.contains(where: \\.laPatriaECaduta),', 'if false,', 'PatriaAttaccataTest|RegnoLontanoNellaSondaTest'),
 ('la-patria-si-presidia', S+'MotoreRegno.swift', 'if esito.decide(per: .avversario), esito.fronte != FronteDellaPatria.identificatore {', 'if esito.decide(per: .avversario) {', 'PatriaAttaccataTest|RegnoLontanoNellaSondaTest'),
 ('dalla-patria-ci-si-richiama', S+'PresaDelQuartierGenerale.swift', 'if parte == .giocatore, stato.regole?.inPatria == true { return .inPatria }', '', 'PatriaAttaccataTest'),
 ('chi-difende-la-patria-viaggia-cinque-giorni', 'Sources/Dati/ValoriDegliAltriRegni.swift', 'fronte == FronteDellaPatria.identificatore ? patria?.giornateDiViaggio : giornateDiViaggio(con: acquisite)', 'giornateDiViaggio(con: acquisite)', 'PatriaAttaccataTest'),
 ('un-esercito-solo-lascia-il-campo-vuoto', S+'PonteRegnoCampagna.swift', '} else if fronte == FronteDellaPatria.identificatore, nomiLiberi >= 2,', '} else if false, nomiLiberi >= 2,', 'PatriaAttaccataTest'),
 ('la-specializzazione-cambia-ogni-anno', S+'MotoreRegno.swift', 'if nuovo.haIlRegnoLontano, nuovo.specializzazione == nil, let lontano', 'if nuovo.haIlRegnoLontano, let lontano', 'RegnoLontanoTest|RegnoLontanoNellaSondaTest'),
 ('a-parita-sempre-la-stessa', 'Sources/Dati/ValoriDegliAltriRegni.swift', '?? -1) + 1', '?? -1) * 0', 'CaricamentoRegnoTest|RegnoLontanoNellaSondaTest'),
 ('il-lontano-supera-la-sua-epoca', S+'MotoreRegno.swift', '<= stato.fase }\n        let riserva', '<= .antica }\n        let riserva', 'RegnoLontanoTest'),
 ('il-lontano-confina-in-un-inverno-gia-giocato', S+'MotoreRegno.swift', 'guard prossimo.specializzazione == nil || stato.haIlRegnoLontano else { return ([], []) }', '', 'SalvataggiBuild42Test|RegnoLontanoTest'),
 ('la-partita-si-compie-ogni-inverno', S+'MotoreRegno.swift', 'valori.regnoLontano != nil, prima.regnoAvversario?.eVinto != true,', 'valori.regnoLontano != nil,', 'RegnoLontanoTest'),
 ('la-sonda-non-guarda-la-specializzazione', 'Sources/Verifica/BancoRegno.swift', 'if let fissata = prima.specializzazione, dopo.specializzazione != fissata { v.append(.lontanoFuoriRegola) }', '', 'RegnoLontanoNellaSondaTest'),
 # I guasti delle macchine (RDA-266).
 ('le-macchine-non-si-logorano', S+'Macchine.swift', 'ora.logorio += v.logorioPerGiornoDiMarcia', 'ora.logorio += 0', 'GuastiDelleMacchineTest'),
 ('logore-o-no-si-guastano-uguale', S+'Macchine.swift', 'prima == .logore ? v.guastoDaLogora : v.guastoDaEfficiente', 'v.guastoDaEfficiente', 'GuastiDelleMacchineTest'),
 ('le-guaste-scendono-in-battaglia', S+'PonteCampagnaBattaglia.swift', '.filter { !fermi.contains($0.archetipo) }', '', 'GuastiDelleMacchineTest'),
 ('le-guaste-si-riparano-ovunque', S+'MotoreCampagna.swift', 'guard macchine != .guaste || siRiparaQui(gruppo, stato: stato) else { return .nonValido(.siRiparaACasa) }', '', 'GuastiDelleMacchineTest'),
 ('i-guasti-spostano-il-meteo', S+'Macchine.swift', 'GeneratoreDelCaso(seme: seme ^ 0x6775_6173_7469_0043)', 'GeneratoreDelCaso(seme: seme)', 'GuastiDelleMacchineTest'),
 ('i-fronti-di-prima-si-logorano', S+'Macchine.swift', 'stato.settimaEdizione ? valoriCampagna.macchine : nil', 'valoriCampagna.macchine', 'GuastiDelleMacchineTest|SalvataggiBuild43Test'),
 ('il-guasto-si-dice-ogni-giorno', S+'Macchine.swift', 'let ora = statoDelleMacchine(di: gruppo, stato: stato), ora != prima else', 'let ora = statoDelleMacchine(di: gruppo, stato: stato) else', 'GuastiDelleMacchineTest'),
 ('la-sonda-non-guarda-le-macchine', 'Sources/Verifica/InvariantiCampagna.swift', 'guard let macchine = gruppo.macchine else { continue }', 'guard false, let macchine = gruppo.macchine else { continue }', 'InvariantiCampagnaTest'),
]
solo = sys.argv[2:]
for nome, f, a, b, prova in M:
    if solo and nome not in solo: continue
    p = C/f; s = p.read_text(); assert s.count(a) == 1, (nome, s.count(a), a)
    p.write_text(s.replace(a, b))
    try:
        r = subprocess.run(['swift', 'test', '-j', '3', '--filter', prova], cwd=C, capture_output=True, text=True); t = r.stdout + r.stderr
    finally:
        p.write_text(s)
    err = [re.sub(r'\x1b\[[0-9;]*m', '', l).replace(str(C)+'/', '') for l in t.split('\n') if re.search(r'\.swift:\d+: error|: error: -\[|error:', l)]
    fin = [l.strip() for l in t.split('\n') if re.search(r'Executed \d+ tests?, with', l)]
    # Ogni modulo di prova stampa la sua riga: conta quella con dei fallimenti, e fra quelle la più grande.
    fin.sort(key=lambda l: (' with 0 failures' not in l, int(re.search(r'Executed (\d+)', l).group(1))))
    (U/(nome+'.txt')).write_text(f"mutazione in Codice/{f}:\n  tolto: {a}\n  messo: {b or '(nulla)'}\nprove: swift test --filter '{prova}'\nuscita: {r.returncode}\n\n" + '\n'.join(dict.fromkeys(err))[:4000] + '\n\n' + (fin[-1] if fin else 'nessuna prova eseguita') + '\n')
    print(nome, 'uscita', r.returncode, 'errori', len(set(err)), fin[-1] if fin else t[-300:], flush=True)
