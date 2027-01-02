#!/usr/bin/env python3
"""I CANCELLI VISTI FALLIRE DI PROPOSITO (incarico 44): in un albero di lavoro a parte mette nel codice un guasto alla
volta, lancia le prove che lo devono rifiutare, e scrive l'uscita. L'albero si ripristina dopo ciascuno.
Uso: mutanti.py <albero di lavoro> [nome…]   (l'albero: `git worktree add <cartella> HEAD`)"""
import subprocess, sys, pathlib, re
C = pathlib.Path(sys.argv[1]).resolve() / 'Codice'
U = pathlib.Path(__file__).resolve().parent
S, G = 'Sources/Motore/', 'Sources/Segnali/'
M = [
 ('chi-vince-si-arrende', S+'TatticoBattaglia.swift', ' >= sogliaDiResa && staPerdendo(stato: stato)', ' >= sogliaDiResa', 'TaraturaDellaBattagliaTest'),
 ('chi-si-e-arreso-manda-avanti-il-mazzo', S+'TatticoBattaglia.swift', 'if stato.resaDichiarataDa == parte {\n            return ordinaria(tiroDiCopertura', 'if false {\n            return ordinaria(tiroDiCopertura', 'TaraturaDellaBattagliaTest'),
 ('chi-difende-va-incontro', S+'TatticoBattaglia.swift', 'parte == stato.primoOccupante, stato.contatti.isEmpty,', 'false, stato.contatti.isEmpty,', 'TaraturaDellaBattagliaTest'),
 ('la-pazienza-non-finisce', S+'TatticoBattaglia.swift', '(Scalato.uno - ufficiale.propensioneAttacco).applicato(a: Int64(base))', 'Int64.max', 'TaraturaDellaBattagliaTest'),
 ('ognuno-corre-da-solo', S+'TatticoBattaglia.swift', '< $0 + Self.righeFraPrimoEUltimo }', '< $0 + 99 }', 'TaraturaDellaBattagliaTest'),
 ('davanti-a-un-ostacolo-si-resta-fermi', S+'TatticoBattaglia.swift', 'guard motore.valori.combattimento.turniDiAttesa != nil, !stato.ostacoli.isEmpty,', 'guard false, !stato.ostacoli.isEmpty,', 'StalloDellaBattagliaTest|test_05_12_6_ogni_configurazione'),
 ('una-protezione-per-tutti', S+'PonteCampagnaBattaglia.swift', '(stato.ottavaEdizione ? modello.protezioni[reparto.archetipo] : nil) ?? modello.protezione', 'modello.protezione', 'TaraturaDellaBattagliaTest'),
 ('i-fronti-di-prima-cambiano-protezione', S+'PonteCampagnaBattaglia.swift', '(stato.ottavaEdizione ? modello.protezioni[reparto.archetipo] : nil) ?? modello.protezione', 'modello.protezioni[reparto.archetipo] ?? modello.protezione', 'TaraturaDellaBattagliaTest'),
 ('chi-e-poco-efficace-si-dice-al-contrario', S+'MotoreBattaglia.swift', 'protezione: protezione) == .pocoEfficace', 'protezione: protezione) == .efficace', 'TaraturaDellaBattagliaTest'),
 ('chi-tende-l-agguato-e-allo-scoperto', S+'MotoreCampagna.swift', "return stato.ottavaEdizione && gruppo.parte == imboscante && suo != .mura ? .agguato : suo", 'return suo', 'TaraturaDellaBattagliaTest'),
 ('chi-sta-fermo-aspetta-venticinque-giorni', S+'PresaDelQuartierGenerale.swift', 'guard stato.ottavaEdizione, let fermo = impedito ?', 'guard false, let fermo = impedito ?', 'EsercitoCheNonOsaTest'),
 ('i-fronti-di-prima-si-richiamano-presto', S+'PresaDelQuartierGenerale.swift', 'guard stato.ottavaEdizione, let fermo = impedito ?', 'guard let fermo = impedito ?', 'EsercitoCheNonOsaTest'),
 ('il-fronte-indifeso-si-abbandona', S+'PresaDelQuartierGenerale.swift', '!impedito, qualcunoDifende { return true }', '!impedito { return true }', 'EsercitoCheNonOsaTest|MondoNelBancoTest'),
 ('i-pochi-restano-soli', S+'MotoreRegno.swift', 'if accorpando, let assetti', 'if false, let assetti', 'MondoDelRegnoTest'),
 ('due-gruppi-in-catena-perdono-gli-uomini', S+'ForzeDelRegno.swift', '!con(nuove).haDiCheCombattere(nome, assetti: assetti)', '!haDiCheCombattere(nome, assetti: assetti)', 'MondoDelRegnoTest'),
 ('resta-di-presidio-tutto-l-esercito', S+'MotoreRegno.swift', 'if stato.riunisceIPochi, restano.count > 1 {', 'if false, restano.count > 1 {', 'MondoDelRegnoTest'),
 ('si-riprende-l-ultimo-e-non-l-interno', S+'MotoreRegno.swift', 'if stato.riunisceIPochi, let interno', 'if false, let interno', 'MondoDelRegnoTest'),
 ('si-riapre-coi-valori-di-oggi', 'Sources/Dati/ValoriDiPrima.swift', 'return FileManager.default.fileExists(atPath: url.path) ? url : nil', 'return nil', 'SalvataggiBuild44Test|SalvataggiBuild43Test'),
 ('una-quota-fuori-misura-si-carica', 'Sources/Dati/CaricatoreValori.swift', 'guard quota > .zero, quota <= .uno else {', 'guard true else {', 'CaricamentoTest'),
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
