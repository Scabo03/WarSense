"""Il bivio della difficolta' con piu' semi, metodico: quota facile come argomento. diff400.py <quota> <semi>"""
import json,pathlib,shutil,subprocess,importlib.util,sys,math
R=pathlib.Path('/Users/lucascabini/Developer/WarSense'); S=pathlib.Path('/private/tmp/claude-501/s/718849256940/scratchpad'); q,n=float(sys.argv[1]),int(sys.argv[2])
spec=importlib.util.spec_from_file_location("bil",R/"scripts/bilanciamento.py"); bil=importlib.util.module_from_spec(spec); spec.loader.exec_module(bil)
b=[x for x in json.load(open(R/'Bilanciamento/piano.json'))['bivi'] if x['identificatore']=='difficolta'][0]
b=dict(b,profili=['metodico'],semi=n,rami=[r for r in b['rami'] if r['identificatore']!='difficile'])
c=S/f'prove/vd-{q}'; shutil.rmtree(c,ignore_errors=True); shutil.copytree(R/'Codice/Sources/Contenuti/Valori',c)
d=json.loads((c/'regno.json').read_text()); [x for x in d['difficolta'] if x['identificatore']=='facile'][0]['quota_entrata']=q; (c/'regno.json').write_text(json.dumps(d))
p=S/f'prove/pd-{q}.json'; p.write_text(json.dumps({"anni":10,"semi":1,"profili":["metodico"],"bivi":[b],"varianti":[]})); u=S/f'prove/ud-{q}'; shutil.rmtree(u,ignore_errors=True)
e=subprocess.run([str(S/'bin/v8/StrumentoVerifica'),'--corse','--valori',str(c),'--profili',str(R/'Bilanciamento/profili.json'),'--piano',str(p),'--uscita',str(u)]+sys.argv[3:],capture_output=True,text=True)
print(e.stdout.strip().split('\n')[0],e.stderr[:200])
i,anni=bil.leggi(u); r=bil.metriche(i,anni)['bivi']['difficolta']['metodico']
v={k:(x['campagne_vinte_pct'],x['campagne_perse_pct'],x['campagne'],x['regni_vinti_pct']) for k,x in r.items()}
es=math.sqrt(sum(a[0]/100*(1-a[0]/100)/a[2] for a in v.values()))*100
print(q,n,v,'scarto %.1f, errore tipo %.1f'%(v['facile'][0]-v['media'][0],es))
