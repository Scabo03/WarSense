#!/usr/bin/env python3
"""UNA PROVA DI VALORI IN POCHI SECONDI (incarico 40): prova.py <nome> <binario> [--profili a,b] [--semi n] [--bivi] [file.json:chiave=valore ...] — corsa ridotta e fasce."""
import importlib.util, json, os, pathlib, shutil, subprocess, sys, time
R=pathlib.Path(__file__).resolve().parents[3]; L=pathlib.Path(os.environ.get('PROVE','/tmp/prove-warsense')); L.mkdir(parents=True,exist_ok=True)
spec=importlib.util.spec_from_file_location("bil",R/"scripts/bilanciamento.py"); bil=importlib.util.module_from_spec(spec); spec.loader.exec_module(bil)
a=sys.argv[1:]; nome=a.pop(0); binario=a.pop(0)
prof="attendista,metodico,manovriero,diretto,principiante".split(','); semi=60; bivi=[]; varianti=[]
val=[]
while a:
    x=a.pop(0)
    if x=='--profili': prof=a.pop(0).split(',')
    elif x=='--semi': semi=int(a.pop(0))
    elif x=='--bivi': bivi=a.pop(0).split(',')
    elif x=='--varianti': varianti=a.pop(0).split(',')
    else: val.append(x)
c=L/('v-'+nome); shutil.rmtree(c,ignore_errors=True); shutil.copytree(pathlib.Path(os.environ.get('VALORI',R/'Codice/Sources/Contenuti/Valori')),c)
for s in val:
    p,v=s.split('=',1); f,k=p.split(':',1); d=json.loads((c/f).read_text()); x=d; ks=k.split('.')
    for q in ks[:-1]: x=x[int(q)] if isinstance(x,list) else x[q]
    x[ks[-1]]=json.loads(v); (c/f).write_text(json.dumps(d))
pb=json.load(open(R/'Bilanciamento/piano.json'))
bv=[dict(b,semi=min(semi,b.get('semi') or semi)) for b in pb['bivi'] if b['identificatore'] in bivi]
(L/('p-%s.json'%nome)).write_text(json.dumps({"anni":10,"semi":semi,"profili":prof,"bivi":bv,"varianti":varianti}))
u=L/('c-'+nome); shutil.rmtree(u,ignore_errors=True)
t=time.time()
e=subprocess.run([binario,'--corse','--valori',str(c),'--profili',os.environ.get('PROFILI',str(R/'Bilanciamento/profili.json')),'--piano',str(L/('p-%s.json'%nome)),'--uscita',str(u)],capture_output=True,text=True,env=dict(os.environ,WARSENSE_PROCESSORI=os.environ.get('WARSENSE_PROCESSORI','5')))
print('==',nome,' '.join(val),'|',e.stdout.strip().split('\n')[0],e.stderr.strip()[:300],'%.0fs'%(time.time()-t))
i,anni=bil.leggi(u); m=bil.metriche(i,anni)
K=[("vinte","campagne_vinte_pct"),("perse","campagne_perse_pct"),("inverno","campagne_interrotte_dall_inverno_pct"),("att.senza","attese_senza_battaglia_pct"),("senzaBat","anni_senza_battaglie_pct"),("2fr","anni_con_due_fronti_pct"),("guerra","giornate_di_guerra_mediana"),("decise","giornate_mediana_delle_decise"),("occResp","occupazioni_respinte_pct"),("contrResp","contrattacchi_respinti_pct"),("regni","regni_vinti_pct"),("pSB","prese_senza_battaglia"),("viol","anni_con_violazioni")]
g=lambda x:("%.1f"%x) if isinstance(x,float) else str(x)
print('  %-13s'%'profilo'+' '.join(n.rjust(9) for n,_ in K))
for n,v in m['profili'].items(): print('  %-13s'%n[:13]+' '.join(g(v.get(k)).rjust(9) for _,k in K))
for b,pp in m['bivi'].items():
    for p,rr in pp.items(): print('  ',b,p,' '.join('%s:%s/%s r%s'%(r,g(v['campagne_vinte_pct']),g(v['campagne_perse_pct']),g(v['regni_vinti_pct'])) for r,v in rr.items()))
for n,v in m['profili'].items():
    print('   ',n.ljust(13),' '.join('%s:%s'%(k,g(x)) for k,x in sorted(v['sortita_per_motivo_pct'].items(),key=lambda y:-y[1]) if x>=0.5),'| disf',v['passi_disfatti_avversari_pct'],'andir',v['andirivieni_avversari_pct'],'| difese',v['difese_con_una_battaglia_vinta'],'aperte',v['difese_vinte_e_aperte_fino_all_inverno_pct'],'vuote',v['giornate_dopo_l_ultima_battaglia_in_difesa'],'rich.avv',v['vinte_per_ritirata_avversaria_pct'])
shutil.rmtree(c,ignore_errors=True)
