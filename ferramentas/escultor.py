"""Transforma os modelos de peças em malhas 3D de verdade.
Elipses viram um corpo só (fusão suave), mechas viram pelo curvo e blocos ganham quina.
O resultado vai para src/malhas/*.luau e o jogo monta as malhas sozinho, sem importar nada."""
import numpy as np, math, base64, os, struct
from skimage import measure
import fast_simplification as FS
un=lambda v:np.asarray(v,float)/(np.linalg.norm(v)+1e-12)
class Malha:
    def __init__(s): s.V=[];s.F=[];s.C=[];s.n=0
    def add(s,V,F,C):
        V=np.asarray(V,float);C=np.asarray(C,float)
        if C.ndim==1: C=np.repeat(C[None],len(V),0)
        s.V.append(V);s.F.append(np.asarray(F,int)+s.n);s.C.append(C);s.n+=len(V)
    def fim(s):
        if not s.V: return np.zeros((0,3)),np.zeros((0,3),int),np.zeros((0,3))
        return np.concatenate(s.V),np.concatenate(s.F),np.clip(np.concatenate(s.C),0,255)
def normais(V,F):
    n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);N=np.zeros_like(V)
    for k in range(3): np.add.at(N,F[:,k],n)
    return N/(np.linalg.norm(N,axis=1,keepdims=True)+1e-9)
# ---------------------------------------------------------------- corpo fundido
def campo(X,es,k):
    """Distância aproximada até a união suave das elipses e a cor misturada."""
    d=np.full(len(X),1e3);cor=np.zeros((len(X),3));ps=np.zeros(len(X))
    for p,t,R,c in es:
        q=(X-p)@R;r=np.maximum(t/2,.04);a=np.linalg.norm(q/r,axis=1);b=np.linalg.norm(q/(r*r),axis=1)+1e-6;e=a*(a-1)/b
        h=np.clip(.5+.5*(d-e)/k,0,1);d=d*(1-h)+e*h-k*h*(1-h);w=np.exp(-np.clip(e,-.4,3)/(k*.38));cor+=w[:,None]*np.array(c);ps+=w
    return d,cor/(ps[:,None]+1e-9)
def fundir(es,k=.3,passo=.16,alvo=6000,ao=.8,cava=(),fundo=(30,26,34),ruido=0.):
    es=[(np.array(p,float),np.array(t,float),np.array(R,float),c) for p,t,R,c in es]
    lo=np.min([p-t.max()/2 for p,t,_,_ in es],0)-.5;hi=np.max([p+t.max()/2 for p,t,_,_ in es],0)+.5
    n=np.ceil((hi-lo)/passo).astype(int)+1;g=np.stack(np.meshgrid(*[lo[i]+np.arange(n[i])*passo for i in range(3)],indexing='ij'),-1).reshape(-1,3)
    cava=[(np.array(p,float),np.array(t,float),np.array(R,float),c) for p,t,R,c in cava]
    def corta(X,d):
        if ruido: d=d+ruido*(np.sin(X[:,0]*9+X[:,1]*5)*np.sin(X[:,1]*8+X[:,2]*7)*np.sin(X[:,2]*10+3))
        if cava: q,_=campo(X,cava,.05);b=np.clip(.5-.5*(d+q)/.06,0,1);d=d*(1-b)-q*b+.06*b*(1-b)
        return d
    d=corta(g,campo(g,es,k)[0]);V,F,_,_=measure.marching_cubes(d.reshape(n),0,spacing=(passo,)*3);V=V+lo
    if len(F)>alvo: V,F=FS.simplify(V.astype(np.float32),F.astype(np.int32),target_count=alvo);V=V.astype(float)
    N=normais(V,F);d2=corta(V+N*.05,campo(V+N*.05,es,k)[0])
    if d2.mean()<0: F=F[:,::-1];N=-N
    _,C=campo(V,es,k)
    if cava: q,_=campo(V,cava,.05);b=np.clip(1-(q+.02)/(passo*1.2),0,1)[:,None];C=C*(1-b)+np.array(fundo)*b
    if ao:
        o=np.ones(len(V))
        for h in(passo*2.2,passo*5.6): q=corta(V+N*h,campo(V+N*h,es,k)[0]);o-=(1-np.clip(q/h,0,1))*.3*ao
        C=C*o[:,None]
    return V,F,C
# ---------------------------------------------------------------- mecha de pelo
def mecha(base,T,N,larg,comp,esp,cor,ponta=None,curva=.22,seg=3,torce=0.):
    """Mecha que afina e se curva. A raiz escurece um pouco: dá volume ao pelo."""
    base=np.asarray(base,float);T=un(T);W=un(np.cross(T,N));N=un(np.cross(W,T));cor=np.array(cor,float);p2=np.array(ponta if ponta is not None else cor,float)
    V=[];C=[];per=[.8,1.0,.66,.36][:seg] if seg==4 else [.86,1.0,.55][:seg]
    for i in range(seg):
        t=i/seg;c=base+T*comp*t+N*(curva*comp*(math.sin(t*math.pi)*.55-t*t*.45));w=larg*.5*per[i];e=min(max(esp,larg*.12),larg*.2)*(1-t*.6)
        V+=[c-W*w,c+N*e,c+W*w];q=t**1.6;k=(.8+.2*min(1,t*2.2));cc=(cor*(1-q)+p2*q);C+=[cc*k*.93,cc*k*1.03,cc*k*.93]
    V.append(base+T*comp-N*curva*comp*.45+W*torce*comp);C.append(p2);F=[]
    for i in range(seg-1):
        a,b=3*i,3*i+3
        for j in(0,1): F+=[(a+j,a+j+1,b+j),(a+j+1,b+j+1,b+j)]
        F+=[(a+2,a,b+2),(a,b,b+2)]
    a=3*(seg-1);t=len(V)-1;F+=[(a,a+1,t),(a+1,a+2,t),(a+2,a,t)];V=np.array(V);F=np.array(F)
    if np.cross(V[F[0][1]]-V[F[0][0]],V[F[0][2]]-V[F[0][0]])@N<0: F=F[:,::-1]
    return V,F,np.array(C)
def caixa(t,p,R,cor,quina=.18):
    """Bloco com quina chanfrada; sem quina, um cubo simples."""
    if not quina:
        V=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)])*np.array(t);F=np.array([q for f in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)) for q in((f[0],f[1],f[2]),(f[0],f[2],f[3]))])
        for i,f in enumerate(F):
            if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@V[f].mean(0)<0: F[i]=f[::-1]
        return facetar(V@np.array(R).T+np.array(p),F,cor)
    h=np.array(t,float)/2;c=min(h)*2*quina;V=[];
    for s in np.array(np.meshgrid((-1,1),(-1,1),(-1,1),indexing='ij')).reshape(3,-1).T:
        for k in range(3): q=h-c;q=q.copy();q[k]=h[k];V.append(s*q)
    V=np.array(V);from scipy.spatial import ConvexHull;H=ConvexHull(V+np.random.default_rng(1).uniform(-1e-7,1e-7,V.shape));F=H.simplices.copy()
    for i,f in enumerate(F):
        if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@V[f].mean(0)<0: F[i]=f[::-1]
    # face separada por normal: aresta fica nítida
    return facetar(V@np.array(R).T+np.array(p),F,cor)
def facetar(V,F,cor):
    n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12;m={};VV=[];FF=[];CC=[]
    for f,nn in zip(F,n):
        l=[]
        for i in f:
            k=(i,*np.round(nn,1))
            if k not in m: m[k]=len(VV);VV.append(V[i]);CC.append(cor if np.ndim(cor)==1 else cor[i])
            l.append(m[k])
        FF.append(l)
    return np.array(VV),np.array(FF),np.array(CC,float)
def esfera(t,p,R,cor,n=12,m=8):
    V=[(0,.5,0)];F=[]
    for j in range(1,m):
        for i in range(n): a=2*math.pi*i/n;b=math.pi*j/m;V.append((.5*math.sin(b)*math.cos(a),.5*math.cos(b),.5*math.sin(b)*math.sin(a)))
    V.append((0,-.5,0));u=len(V)-1
    for i in range(n):
        F.append((0,1+(i+1)%n,1+i));F.append((u,1+(m-2)*n+i,1+(m-2)*n+(i+1)%n))
        for j in range(m-2): a=1+j*n;F+=[(a+i,a+(i+1)%n,a+n+i),(a+(i+1)%n,a+n+(i+1)%n,a+n+i)]
    return np.array(V)*np.array(t)@np.array(R).T+np.array(p),np.array(F),np.array(cor,float)
def cilindro(t,p,R,cor,n=12):
    V=[];F=[]
    for x in(-.5,.5):
        for i in range(n): a=2*math.pi*i/n;V.append((x,.5*math.cos(a),.5*math.sin(a)))
    V+=[(-.5,0,0),(.5,0,0)]
    for i in range(n): j=(i+1)%n;F+=[(i,n+i,j),(j,n+i,n+j),(2*n,i,j),(2*n+1,n+j,n+i)]
    V=np.array(V,float)*np.array(t);F=np.array(F)
    for i,f in enumerate(F):
        if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@(V[f].mean(0))<0: F[i]=f[::-1]
    return facetar(V@np.array(R).T+np.array(p),F,np.array(cor,float))
def tubo(pts,raios,cor,n=6,cima=(0,1,0),achata=1.):
    """Tubo que segue uma linha; o raio muda ponto a ponto."""
    pts=np.array(pts,float);V=[];F=[];C=[];cor=np.array(cor,float);m=len(pts);u=np.array(cima,float)
    for i in range(m):
        d=un(pts[min(m-1,i+1)]-pts[max(0,i-1)]);x=np.cross(u,d);x=un(x) if np.linalg.norm(x)>1e-3 else un(np.cross([1,0,.1],d));y=np.cross(d,x);u=y
        for j in range(n): a=2*math.pi*j/n;V.append(pts[i]+(x*math.cos(a)+y*math.sin(a)*achata)*raios[i]);C.append(cor if cor.ndim==1 else cor[i])
    for i in range(m-1):
        for j in range(n): a,b=i*n+j,i*n+(j+1)%n;F+=[(a,b,a+n),(b,b+n,a+n)]
    k=len(V);V+=[pts[0],pts[-1]];C+=[C[0],C[-2]]
    for j in range(n): F+=[(k,(j+1)%n,j),(k+1,(m-1)*n+j,(m-1)*n+(j+1)%n)]
    return np.array(V),np.array(F),np.array(C)
def separar(r,maximo=4):
    """Neon usa a cor da peça, não a do vértice: cada cor vira uma malha própria."""
    from scipy.cluster.vq import kmeans2
    o={}
    for n,m in r.items():
        V,F,C,mat=m[:4]
        if mat!='Neon' or np.ptp(C,0).max()<12: o[n]=(V,F,np.full_like(C,255.),mat,C.mean(0)) if mat=='Neon' else (V,F,C,mat,None);continue
        c=C[F].mean(1);u=np.unique(np.round(c/24),axis=0);k=min(maximo,len(u));ce,l=kmeans2(c,k,minit='++',seed=2)
        for i in range(k):
            f=F[l==i]
            if len(f)==0: continue
            ids,inv=np.unique(f,return_inverse=True);o[f'{n}{i+1}']=(V[ids],inv.reshape(-1,3),np.full((len(ids),3),255.),mat,ce[i])
    return o
# ---------------------------------------------------------------- gravar
RAIZ=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','src','malhas')
def b64(V,F,C):
    lo,hi=V.min(0),V.max(0);c=(lo+hi)/2;t=np.maximum(hi-lo,1e-3);q=np.round((V-lo)/t*65535).astype('<u2')
    c16=C.astype(int);c16=((c16[:,0]>>3)<<11|(c16[:,1]>>2)<<5|(c16[:,2]>>3)).astype('<u2')
    return c,t,base64.b64encode(struct.pack('<II',len(V),len(F))+q.tobytes()+c16.tobytes()+F.astype('<u2').tobytes()).decode()
def gravar(arquivo,malhas):
    """malhas: {nome: (V,F,C,material,extra)}. O centro de cada uma fica anotado em relação à origem do grupo."""
    os.makedirs(RAIZ,exist_ok=True);o=['--!nocheck','-- Gerado por ferramentas/escultor.py. Não editar à mão.','return {'];tot=0
    for n,(V,F,C,mat,cor) in separar(malhas).items():
        if len(F)==0: continue
        assert len(F)<=19990 and len(V)<=59000,(n,len(F));c,t,s=b64(V,F,C);tot+=len(F)
        ps=',\n'.join('\t\t\t"'+s[i:i+60000]+'"' for i in range(0,len(s),60000))
        o.append(f'\t["{n}"] = {{ material = "{mat}", cor = {{ {', '.join(str(int(x)) for x in (cor if cor is not None else (255,255,255)))} }}, centro = {{ {c[0]:.4f}, {c[1]:.4f}, {c[2]:.4f} }}, tamanho = {{ {t[0]:.4f}, {t[1]:.4f}, {t[2]:.4f} }}, dados = {{\n{ps},\n\t\t}} }},')
    o.append('}');open(f'{RAIZ}/{arquivo}.luau','w').write('\n'.join(o)+'\n');return tot
def esculpir(ps,mechas,pivos,alvo=None,k=.3,passo=.16,giro=None,fios=2,semfusao=('Olho','Pupila','Iris','Nariz','Brilho','Lingua','Orbita','Boca','Ponto','Conta','Dente'),fora=(),lisos=('Borda','Rebite','Runa','Brasa')):
    """Peças + mechas -> por grupo, uma malha fosca, uma que brilha e, se houver, uma metálica."""
    r={}
    for g,pv in pivos.items():
        pv=np.array(pv,float);op,ne,me=Malha(),Malha(),Malha();es=[]
        for p in ps:
            if p.g!=g or p.tr>.9 or p.nome in fora or getattr(p,'mecha',False): continue
            alvo_=ne if p.mat=='Neon' else me if p.mat in('Metal','DiamondPlate','CorrodedMetal') else op;c=np.array(p.cor,float)
            if p.forma=='Elip':
                if alvo_ is op and max(p.tam)>.55 and p.nome not in semfusao: es.append((p.pos-pv,p.tam,p.rot,p.cor))
                else: alvo_.add(*esfera(p.tam,p.pos-pv,p.rot,c,*((6,4) if p.nome=='Marca' else (9,6) if max(p.tam)<.5 else (14,9))))
            elif p.forma=='Ball': alvo_.add(*esfera(p.tam,p.pos-pv,p.rot,c))
            elif p.forma=='Cylinder': alvo_.add(*cilindro(p.tam,p.pos-pv,p.rot,c))
            elif p.forma=='Wedge':
                h=p.tam/2;V=np.array([[-1,-1,-1],[1,-1,-1],[-1,-1,1],[1,-1,1],[-1,1,1],[1,1,1]])*h;F=np.array([(0,1,3),(0,3,2),(2,3,5),(2,5,4),(0,4,5),(0,5,1),(0,2,4),(1,5,3)])
                m=V.mean(0)
                for i,f in enumerate(F):
                    if np.cross(V[f[1]]-V[f[0]],V[f[2]]-V[f[0]])@(V[f].mean(0)-m)<0: F[i]=f[::-1]
                alvo_.add(*facetar(V@p.rot.T+p.pos-pv,F,c))
            else: alvo_.add(*caixa(p.tam,p.pos-pv,p.rot,c,0 if p.nome in lisos else .18))
        if es: op.add(*fundir(es,k,passo,(alvo or {}).get(g,650 if g.startswith('Cauda') and len(pivos)>8 else 1500 if g.startswith('Perna') else 3600 if g=='Corpo' else 5200)))
        pe=[Malha()];meus=[m for m in mechas if m['g']==g];rn=np.random.default_rng(3)
        for m in meus:
            if m.get('mat')=='Neon': ne.add(*mecha(np.array(m['base'])-pv,m['T'],m['N'],m['larg'],m['comp'],m['esp'],m['cor'],m.get('ponta'),.2));continue
            # cada mecha vira um feixe de fios mais finos
            W=un(np.cross(m['T'],m['N']));q=m.get('fios') or fios
            for i in range(q):
                u=(i-(q-1)/2)/max(1,q);V,F,C=mecha(np.array(m['base'])-pv+W*m['larg']*u*.8,un(un(m['T'])+W*u*.55),m['N'],m['larg']*(.62 if q>1 else 1),m['comp']*rn.uniform(.82,1.12),m['esp'],m['cor'],m.get('ponta'),rn.uniform(.12,.3))
                if pe[-1].n and sum(len(f) for f in pe[-1].F)>17000: pe.append(Malha())
                pe[-1].add(V,F,C*rn.uniform(.96,1.03))
        for nome,M,mat in((g,op,'SmoothPlastic'),*[(g+f'_pelo{i+1}',x,'SmoothPlastic') for i,x in enumerate(pe)],(g+'_luz',ne,'Neon'),(g+'_metal',me,'Metal')):
            V,F,C=M.fim()
            if len(F):
                if giro is not None: V=V@giro.T
                r[nome]=(V,F,C,mat)
    return r
