#!/usr/bin/env python3
"""I CANCELLI VISTI FALLIRE DI PROPOSITO (incarico 42): in un albero di lavoro a parte mette nel codice un guasto alla
volta, lancia le prove che lo devono rifiutare, e scrive l'uscita. L'albero si ripristina dopo ciascuno.
Uso: mutanti.py <albero di lavoro> [nome…]   (l'albero: `git worktree add <cartella> HEAD`)"""
import subprocess, sys, pathlib, re
C = pathlib.Path(sys.argv[1]).resolve() / 'Codice'
U = pathlib.Path(__file__).resolve().parent
S, G = 'Sources/Motore/', 'Sources/Segnali/'
M = [
 ('la-postazione-ripara-il-giorno-stesso', S+'MotoreCampagna.swift', 'gruppo.rinforzatoDal.map { $0 < stato.giorno } == true ? .campo : nil', 'gruppo.rinforzatoDal != nil ? .campo : nil', 'PostazioneRinforzataTest'),
 ('le-mura-riparano-anche-dalle-macchine', S+'MotoreBattaglia.swift', '!(riparo == .mura && a.batteLeMura == true)', 'true', 'PostazioneRinforzataTest'),
 ('il-blocco-non-stanca', S+'Fortezza.swift', 'return (fortezza.blocco ?? 0) >= soglia', 'return false && (fortezza.blocco ?? 0) >= soglia', 'FortezzaTest'),
 ('la-sortita-senza-preavviso', S+'Fortezza.swift', 'if giornate == soglia - 1 {', 'if giornate == soglia + 90 {', 'FortezzaTest'),
 ('la-guarnigione-del-giocatore-esce-da-se', S+'Fortezza.swift', 'guard fortezza.parte == .avversario, stato.haLaGuarnigione(fortezza)', 'guard stato.haLaGuarnigione(fortezza)', 'FortezzaTest'),
 ('il-campo-e-sempre-aperto', S+'PonteCampagnaBattaglia.swift', 'return modello.daiTerreni[stato.mappa.terreno(di: casella)] ?? modello.caratteristica', 'return modello.caratteristica', 'PostazioneRinforzataTest'),
 ('moldar-attacca-dove-c-e-la-fortezza', S+'MotoreRegno.swift', 'return confinano.first { !stato.ce(.fortezza, su: $0) } ?? confinano.first', 'return confinano.first', 'SecondoRegnoTest'),
 ('il-regno-vinto-con-la-build-41-confina-nel-passato', S+'MotoreRegno.swift', 'guard haIlMondo, stato.haIRegniInFila, stato.regnoAvversario?.eVinto == true', 'guard haIlMondo, stato.regnoAvversario?.eVinto == true', 'SecondoRegnoTest|SalvataggiBuild41Test'),
 ('la-fase-cambia-in-un-regno-nato-prima', S+'MotoreRegno.swift', 'if nuovo.haIRegniInFila, let fase = valori.faseCheSiApre(da: nuovo.fase', 'if let fase = valori.faseCheSiApre(da: nuovo.fase', 'FaseAnticaTest'),
 ('la-soglia-conta-solo-quante', 'Sources/Dati/ValoriAcquisizioni.swift', '&& Set(sue.map(\\.ambito)).count >= soglia.ambiti', '', 'FaseAnticaTest'),
 ('la-leva-nuova-senza-l-acquisizione', S+'MotoreRegno.swift', 'if let chiesta = valori.acquisizioneChiesta(da: voce.identificatore), !stato.ha(chiesta) { return .nonValido(.voceIgnota) }', '', 'FaseAnticaTest'),
 ('i-troppo-pochi-vanno-al-fronte', S+'MotoreRegno.swift', 'return !stato.forze.haDiCheCombattere(unita, assetti: assetti)', 'return false && !stato.forze.haDiCheCombattere(unita, assetti: assetti)', 'GruppiTroppoPiccoliTest'),
 ('un-solo-ferito-rifa-il-gruppo', S+'ForzeDelRegno.swift', 'insieme.reduce(0, { $0 + $1.atomi }) >= perRifareUnGruppo ?? 1', 'true', 'FeritiTest'),
 ('la-sonda-non-riconta-la-fase', 'Sources/Verifica/BancoRegno.swift', 'if dopo.fase != fase { v.append(.faseFuoriRegola) }', '', 'FaseAnticaTest'),
]
solo = sys.argv[2:]
for nome, f, a, b, prova in M:
    if solo and nome not in solo: continue
    p = C/f; s = p.read_text(); assert s.count(a) == 1, (nome, s.count(a), a)
    p.write_text(s.replace(a, b))
    try:
        r = subprocess.run(['swift', 'test', '-j', '4', '--filter', prova], cwd=C, capture_output=True, text=True); t = r.stdout + r.stderr
    finally:
        p.write_text(s)
    err = [re.sub(r'\x1b\[[0-9;]*m', '', l).replace(str(C)+'/', '') for l in t.split('\n') if re.search(r'\.swift:\d+: error|: error: -\[|error:', l)]
    fin = [l.strip() for l in t.split('\n') if re.search(r'Executed \d+ tests?, with', l)]
    # Ogni modulo di prova stampa la sua riga: conta quella con dei fallimenti, e fra quelle la più grande.
    fin.sort(key=lambda l: (' with 0 failures' not in l, int(re.search(r'Executed (\d+)', l).group(1))))
    (U/(nome+'.txt')).write_text(f"mutazione in Codice/{f}:\n  tolto: {a}\n  messo: {b or '(nulla)'}\nprove: swift test --filter '{prova}'\nuscita: {r.returncode}\n\n" + '\n'.join(dict.fromkeys(err))[:4000] + '\n\n' + (fin[-1] if fin else 'nessuna prova eseguita') + '\n')
    print(nome, 'uscita', r.returncode, 'errori', len(set(err)), fin[-1] if fin else t[-300:], flush=True)
