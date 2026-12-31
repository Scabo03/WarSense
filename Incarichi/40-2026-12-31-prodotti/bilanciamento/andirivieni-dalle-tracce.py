"""L'andirivieni per coppia di compiti, dalle tracce di `StrumentoVerifica --traccia` (incarico 40)."""
import sys,collections
c=collections.Counter(); es={}
for f in sys.argv[1:]:
    st={}; fronte=''; n=0
    for i,r in enumerate(open(f)):
        r=r.strip(); p=r.split('|')
        if r.startswith('apertura'): st={}; fronte=p[1]; continue
        if len(p)>1 and p[1]=='battaglia': st={}; continue
        if len(p)<3 or not p[1].startswith('marcia:a'): continue
        x=p[1].split(':'); g=x[1].split('/'); chi=g[0]; da=g[2]; a=x[2]; t=p[2]
        h=st.setdefault(chi,[]); 
        if len(h)>=2 and h[-1][:2]==(a,da) and h[-2][:2]==(da,a):
            k=(h[-1][2] or g[1],t or g[1],fronte); c[k]+=1; es.setdefault(k,(f.split('/')[-1],i+1,r))
        h.append((da,a,t))
for k,v in c.most_common(12): print(v,k,es[k])
