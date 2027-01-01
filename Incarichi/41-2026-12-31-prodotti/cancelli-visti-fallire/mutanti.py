#!/usr/bin/env python3
"""I CANCELLI VISTI FALLIRE DI PROPOSITO (incarico 41): in un albero di lavoro a parte mette nel codice un guasto alla
volta, lancia le prove che lo devono rifiutare, e scrive l'uscita. L'albero si ripristina dopo ciascuno.
Uso: mutanti.py <albero di lavoro> [nome…]   (l'albero: `git worktree add <cartella> HEAD`)"""
import subprocess, sys, pathlib, re
C = pathlib.Path(sys.argv[1]).resolve() / 'Codice'
U = pathlib.Path(__file__).resolve().parent
S, G = 'Sources/Motore/', 'Sources/Segnali/'
M = [
 ('l-annuncio-caduto-non-si-ridice', G+'CodaAnnunci.swift', 'if caduto, inCorso != nil, cadute < Self.ripetizioni', 'if false, caduto, inCorso != nil, cadute < Self.ripetizioni', 'CodaAnnunciTest'),
 ('dopo-un-annuncio-caduto-non-si-respira', G+'CodaAnnunci.swift', 'let respiro = riuscito && !caduto ? 0 : Self.respiro', 'let respiro: TimeInterval = 0', 'CodaAnnunciTest'),
 ('la-coda-aspetta-per-sempre', G+'CodaAnnunci.swift', 'guard turno == atteso, let testo = inCorso, !aspettaDiUscire else { return nil }', 'guard false, turno == atteso, let testo = inCorso, !aspettaDiUscire else { return nil }', 'CodaAnnunciTest'),
 ('la-frase-dice-lo-stesso-tempo-per-tutti', S+'MotoreRegno.swift', 'diChiSiChiama: valori.giornateDiViaggio(con: stato.acquisizioni) ?? 0', 'diChiSiChiama: valori.giornateDiViaggio ?? 0', 'MondoDelRegnoTest'),
 ('due-leve-uguali-dette-come-due', G+'SignificatiRegno.swift', 'let chiave = [voce.reparto.archetipo, voce.reparto.miglioramento ?? "", voce.stato]', 'let chiave = [voce.reparto.archetipo, voce.reparto.miglioramento ?? "", voce.stato, String(posto)]', 'CioCheSiSenteDallaBuild41Test/test_S38g'),
 ('nascosto-dal-giorno-stesso', S+'MotoreCampagna.swift', 'g.nascostoDal.map { $0 < stato.giorno } ?? false', 'g.nascostoDal != nil', 'QuintaEdizioneTest'),
 ('l-agguato-non-si-perde', S+'MotoreCampagna.swift', 'if !g.ordineImboscata { stato.gruppi[id]!.nascostoDal = nil }', '', 'QuintaEdizioneTest|InvariantiCampagnaTest'),
 ('chi-e-in-agguato-si-rialza-appena-perde-di-vista', S+'StrategaDiFronte.swift', '|| (gruppo.nascostoDal != nil && s.ricordate', '|| (false && s.ricordate', 'QuintaEdizioneTest'),
 ('piove-senza-previsione', S+'Meteo.swift', 'case nil: piove = false', 'case nil: piove = tratto < 100', 'MeteoTest'),
 ('la-pioggia-non-rallenta', S+'MotoreCampagna.swift', 'if stato.meteo?.piove == true { return valoriCampagna.marciaSottoLaPioggia }', '', 'MeteoTest'),
 ('i-feriti-sui-fronti-della-build-40', S+'MotoreCampagna.swift', 'guard stato.quintaEdizione, let quota = valoriCampagna.feriti?.quotaDeiPerduti', 'guard let quota = valoriCampagna.feriti?.quotaDeiPerduti', 'FeritiTest|SalvataggiBuild40Test'),
 ('la-marcia-forzata-non-stanca', S+'MotoreCampagna.swift', 'nuovo.gruppi[idGruppo]!.turniMarciaForzata += 1', 'nuovo.gruppi[idGruppo]!.turniMarciaForzata += 0', 'MarciaForzataTest'),
 ('si-forza-senza-limite', S+'MotoreCampagna.swift', 'guard stato.gruppi[idGruppo]!.turniMarciaForzata < tetto else { return .nonValido(.troppoStanco) }', '_ = tetto', 'MarciaForzataTest'),
 ('l-acquisizione-non-arriva', S+'MotoreRegno.swift', 'if !stato.ha(quale) { acquisite.append(quale) }', '_ = quale', 'AcquisizioniTest'),
]
solo = sys.argv[2:]
for nome, f, a, b, prova in M:
    if solo and nome not in solo: continue
    p = C/f; s = p.read_text(); assert s.count(a) == 1, (nome, s.count(a), a)
    p.write_text(s.replace(a, b))
    try:
        r = subprocess.run(['swift', 'test', '-j', '5', '--filter', prova], cwd=C, capture_output=True, text=True); t = r.stdout + r.stderr
    finally:
        p.write_text(s)
    err = [re.sub(r'\x1b\[[0-9;]*m', '', l).replace(str(C)+'/', '') for l in t.split('\n') if re.search(r'\.swift:\d+: error|: error: -\[|error:', l)]
    fin = [l.strip() for l in t.split('\n') if re.search(r'Executed \d+ tests?, with', l)]
    # Ogni modulo di prova stampa la sua riga: conta quella con dei fallimenti, e fra quelle la più grande.
    fin.sort(key=lambda l: (' with 0 failures' not in l, int(re.search(r'Executed (\d+)', l).group(1))))
    (U/(nome+'.txt')).write_text(f"mutazione in Codice/{f}:\n  tolto: {a}\n  messo: {b or '(nulla)'}\nprove: swift test --filter '{prova}'\nuscita: {r.returncode}\n\n" + '\n'.join(dict.fromkeys(err))[:4000] + '\n\n' + (fin[-1] if fin else 'nessuna prova eseguita') + '\n')
    print(nome, 'uscita', r.returncode, 'errori', len(set(err)), fin[-1] if fin else t[-300:], flush=True)
