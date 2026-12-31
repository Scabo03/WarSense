#!/usr/bin/env python3
"""I CANCELLI VISTI FALLIRE DI PROPOSITO (incarico 40): in un albero di lavoro a parte toglie dal codice una correzione
alla volta, lancia la prova che la sorveglia, e scrive l'uscita. L'albero si ripristina dopo ciascuna."""
import subprocess,sys,pathlib,re
W=pathlib.Path(__file__).resolve().parents[3]/'.claude/worktrees/mutanti'; C=W/'Codice'
U=pathlib.Path(__file__).resolve().parent
S='Sources/Motore/'
M=[('chi-non-combatte-non-fa-strada',S+'StrategaDiFronte.swift','guard viste.contains(gruppo.posizione) else { return nil }\n            typealias','return nil\n            typealias','QuartaEdizioneTest/test_chi_non_combatte'),
('il-presidio-non-tollera-chi-e-sazio',S+'StrategaDiFronte.swift','altre.count <= (grado.minacceSazieTollerate ?? 0)','altre.isEmpty','QuartaEdizioneTest/test_l_esito|ViveriTest/test_chi_presidia'),
('chi-ha-ripensato-ripete-il-passo',S+'StrategaDiFronte.swift','if !ripensando, let passo','if false, !ripensando, let passo','QuartaEdizioneTest/test_chi_ha_gia_ripensato'),
('l-avversario-non-richiama',S+'PresaDelQuartierGenerale.swift','guard stato.quartaEdizione, stato.attaccante == .avversario','guard false, stato.quartaEdizione, stato.attaccante == .avversario','QuartaEdizioneTest/test_il_governo'),
('l-avversario-richiama-sui-fronti-della-build-39',S+'PresaDelQuartierGenerale.swift','guard stato.quartaEdizione, stato.attaccante','guard stato.attaccante','QuartaEdizioneTest/test_il_governo'),
('il-verso-si-dice-sempre',S+'MosseOsservate.swift','return .siMuove }','return nil }','MosseOsservateTest/test_incarico_40'),
('la-composizione-dopo-l-avversario',S+'InterrogazioniCampagna.swift',None,None,'QuartaEdizioneTest/test_nella_casella_contesa'),
('le-scorte-anche-all-avversario',S+'MotoreCampagna.swift','(parte == .giocatore ? stato.scorte ?? 0 : 0)','(stato.scorte ?? 0)','ScorteTest'),
('le-scorte-sopravvivono-all-inverno',S+'MotoreRegno.swift','            nuovo.scorteComprate = nil\n','','ScorteTest|BancoRegnoTest'),
('le-scorte-valgono-sui-fronti-della-build-39',S+'MotoreCampagna.swift','guard stato.quartaEdizione, stato.conclusione == nil, stato.scorte','guard stato.conclusione == nil, stato.scorte','ScorteTest|SalvataggiBuild39Test')]
solo=sys.argv[1:]
for nome,f,a,b,prova in M:
    if solo and nome not in solo: continue
    p=C/f; s=p.read_text()
    if a is None:
        riga='            voci.append(.composizionePropria(gruppo.composizione))\n'; assert s.count(riga)==1
        n=s.replace(riga,''); q='        if let parte = quartierGeneraleSu(casella) {'; assert q in n
        n=n.replace(q,'        if let gruppo = occupanteProprio { voci.append(.composizionePropria(gruppo.composizione)) }\n'+q,1)
    else:
        assert s.count(a)>=1,(nome,a); n=s.replace(a,b,1)
    p.write_text(n)
    r=subprocess.run(['swift','test','-j','8','--filter',prova],cwd=C,capture_output=True,text=True); t=r.stdout+r.stderr
    err=[re.sub(r'\x1b\[[0-9;]*m','',l).replace(str(C)+'/','') for l in t.split('\n') if re.search(r'\.swift:\d+: error|: error: -\[',l)]
    fin=[l.strip() for l in t.split('\n') if re.search(r'Executed \d+ tests?, with',l)]
    (U/(nome+'.txt')).write_text(f"mutazione in Codice/{f}:\n  tolto: {a}\n  messo: {b}\nprove: swift test --filter '{prova}'\nuscita: {r.returncode}\n\n"+'\n'.join(dict.fromkeys(err))[:6000]+'\n\n'+(fin[-1] if fin else 'nessuna prova eseguita')+'\n')
    print(nome,'uscita',r.returncode,'errori',len(set(err)),fin[-1] if fin else t[-300:],flush=True)
    p.write_text(s)
