"""I ritorni sui propri passi sentiti da chi gioca, dalle tracce (incarico 40): per ogni fronte e gruppo avversario, quante
volte una marcia riporta il gruppo nella casella che ha appena lasciato, e in quanti fronti accade due o piu' volte in
dodici giornate senza una battaglia in mezzo. Uso: ritorni.py <cartella di tracce>"""
import sys,glob,collections
mass=[0]; fr=0; marce=0; rit=0; due=0; tre=0; es=[]
for f in sorted(glob.glob(sys.argv[1]+'/*.txt')):
    st={}; giorni={}
    def chiudi():
        global due,tre
        m=max([max([sum(1 for y in g if x<=y<=x+12) for x in g] or [0]) for g in giorni.values()] or [0])
        m=max(m,mass[0]); mass[0]=0
    due+=m>=2; tre+=m>=3
        if m>=2 and len(es)<400: es.append((m,f.split('/')[-1],nome,[g for g in giorni.values() if g]))
    nome=None
    for r in open(f):
        p=r.strip().split('|')
        if p[0]=='apertura':
            if nome: chiudi()
            nome=p[1]; fr+=1; st={}; giorni={}; continue
        if len(p)>1 and p[1]=='battaglia':
            st={}
            if nome: chiusi=giorni; giorni={}; m2=max([max([sum(1 for y in g if x<=y<=x+12) for x in g] or [0]) for g in chiusi.values()] or [0]); mass[0]=max(mass[0],m2)
            continue
        if len(p)<2 or not p[1].startswith('marcia:a'): continue
        x=p[1].split(':'); g=x[1].split('/'); da,a=g[2],x[2]; marce+=1
        if st.get(g[0])==(a,da): rit+=1; giorni.setdefault(g[0],[]).append(int(p[0]))
        st[g[0]]=(da,a)
    if nome: chiudi()
print(sys.argv[1].split('/')[-1],f'fronti {fr}, marce {marce}, ritorni {rit} ({100*rit/max(marce,1):.1f}%), fronti con due o piu\' ritorni dello stesso gruppo in dodici giornate {due} ({100*due/fr:.1f}%), con tre o piu\' {tre} ({100*tre/fr:.1f}%)')
for e in sorted(es,reverse=True)[:int(sys.argv[2]) if len(sys.argv)>2 else 0]: print('   ',e)
