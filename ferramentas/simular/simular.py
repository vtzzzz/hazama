"""Roda os efeitos de verdade (src/client) num Roblox de mentira e desenha quadros.
Uso: python3 simular.py saida.png Nome [Nome...]   (nomes em cenas.py)"""
import tempfile;TMP=tempfile.gettempdir()
import subprocess,sys,os,json,math,re,numpy as np
from numba import njit
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter
AQ=os.path.dirname(os.path.abspath(__file__));RZ=os.path.join(AQ,'..','..');S=lambda p:open(os.path.join(RZ,'src',p),encoding='utf-8').read().replace('--!strict','').replace('export type','type')
LU=os.path.join(RZ,'ferramentas','bin','luau');NT=['hz_chama','hz_fumaca','hz_estouro','hz_anel','hz_brilho','hz_flare','hz_risco','hz_faisca','hz_meia','hz_raio','hz_circulo','hz_racha','liso']+[f[:-4] for f in sorted(os.listdir(RZ+'/texturas')) if f.endswith('.png')]
NT=list(dict.fromkeys(NT));TX=np.zeros((len(NT),512,512,2),np.float32);FOLHA={'hz_chama','hz_fumaca','hz_estouro','hz_raio'}
for i,n in enumerate(NT):
    f=f'{RZ}/texturas/{n}.png'
    if os.path.exists(f): a=np.asarray(Image.open(f).convert('RGBA').resize((512,512),Image.LANCZOS)).astype(np.float32)/255;TX[i,...,0]=a[...,0];TX[i,...,1]=a[...,3]
    else: TX[i]=1
def _reserva():
    '''Aproximação das texturas que vêm com o Roblox: é o que aparece sem importar nada.'''
    y,x=np.mgrid[0:512,0:512]/255.5-1;r=np.hypot(x,y);a=np.arctan2(y,x);rn=np.random.default_rng(2)
    n=gaussian_filter(rn.normal(size=(512,512)),22);n/=np.abs(n).max();n2=gaussian_filter(rn.normal(size=(512,512)),9);n2/=np.abs(n2).max()
    f={'fire_main':np.clip(1.05-r*1.25+n*.6+n2*.25,0,1)**1.3*.8,'smoke_main':np.clip(1.0-r*1.15+n*.5+n2*.3,0,1)*.6,'sparkles_main':np.clip(np.exp(-r*r*26)+np.exp(-np.abs(x)*22-np.abs(y)*3.2)+np.exp(-np.abs(y)*22-np.abs(x)*3.2),0,1)*(r<1),
       'explosion01_shockwave_main':np.exp(-((r-.8)/.07)**2)*(.75+.25*n),'explosion01_implosion_main':np.clip(np.exp(-r*r*5)*.7+.3*np.clip(np.cos(a*22+n*8),0,1)*np.exp(-r*2.4),0,1)*(r<1)}
    return f
for _n,_a in _reserva().items(): NT.append(_n);_t=np.ones((1,512,512,2),np.float32);_t[0,...,1]=_a;TX=np.concatenate([TX,_t])
@njit(cache=True)
def pintar(img,zb,P,UV,tex,cor,al,le,opaco,bias,TX):
    H,W=zb.shape
    for n in range(P.shape[0]):
        a,b,c=P[n]
        x0=max(0,int(min(a[0],b[0],c[0])));x1=min(W-1,int(max(a[0],b[0],c[0]))+1);y0=max(0,int(min(a[1],b[1],c[1])));y1=min(H-1,int(max(a[1],b[1],c[1]))+1)
        d=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(d)<1e-6 or x1-x0>4000: continue
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):
                px=x+.5;py=y+.5
                w1=((px-a[0])*(c[1]-a[1])-(c[0]-a[0])*(py-a[1]))/d;w2=((b[0]-a[0])*(py-a[1])-(px-a[0])*(b[1]-a[1]))/d;w0=1-w1-w2
                if w0<-1e-5 or w1<-1e-5 or w2<-1e-5: continue
                iz=w0*a[2]+w1*b[2]+w2*c[2]
                if iz<=0: continue
                z=1/iz
                if z-bias[n]>zb[y,x]: continue
                if opaco[n]:
                    zb[y,x]=z
                    for k in range(3): img[y,x,k]=cor[n,k]
                else:
                    u=(w0*UV[n,0,0]*a[2]+w1*UV[n,1,0]*b[2]+w2*UV[n,2,0]*c[2])*z;v=(w0*UV[n,0,1]*a[2]+w1*UV[n,1,1]*b[2]+w2*UV[n,2,1]*c[2])*z
                    if tex[n]>=0:
                        i=min(511,max(0,int(u*512)));j=min(511,max(0,int(v*512)));vv=TX[tex[n],j,i,0];A=TX[tex[n],j,i,1]*al[n]
                    else: vv=1.;A=al[n]
                    if A<=0.002: continue
                    q=1-A*(1-le[n])
                    if le[n]<0:q=1-A
                    for k in range(3): img[y,x,k]=img[y,x,k]*q+cor[n,k]*vv*A
CUBO=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)]);FC=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
TC=np.array([CUBO[list(t)] for f in FC for t in((f[0],f[1],f[2]),(f[0],f[2],f[3]))])
WV=np.array([[-.5,-.5,-.5],[.5,-.5,-.5],[-.5,-.5,.5],[.5,-.5,.5],[-.5,.5,.5],[.5,.5,.5]]);TW=np.array([WV[list(t)] for t in((0,1,3),(0,3,2),(2,3,5),(2,5,4),(0,4,5),(0,5,1),(0,2,4),(1,5,3))])
def esfera(n=26,m=16):
    p=lambda i,j:(.5*math.sin(math.pi*j/m)*math.cos(2*math.pi*i/n),.5*math.cos(math.pi*j/m),.5*math.sin(math.pi*j/m)*math.sin(2*math.pi*i/n));return np.array([t for i in range(n) for j in range(m) for t in((p(i,j),p(i+1,j),p(i+1,j+1)),(p(i,j),p(i+1,j+1),p(i,j+1)))])
def cilindro(n=20):
    p=lambda i,x:(x,.5*math.cos(2*math.pi*i/n),.5*math.sin(2*math.pi*i/n));return np.array([t for i in range(n) for t in((p(i,-.5),p(i+1,-.5),p(i+1,.5)),(p(i,-.5),p(i+1,.5),p(i,.5)),((-.5,0,0),p(i,-.5),p(i+1,-.5)),((.5,0,0),p(i,.5),p(i+1,.5)))])
FO={'Block':TC,'Wedge':TW,'Ball':esfera(),'Elip':esfera(),'Cylinder':cilindro()}
fl=lambda s:np.array([float(x) for x in s.split(',')])
_mm={}
def pega(nome):
    '''Triângulos (caixa unitária), normais e cores de uma malha de src/malhas: "arquivo/nome".'''
    if nome in _mm: return _mm[nome]
    import re,base64,struct
    a,b=nome.split('/');t=open(f'{RZ}/src/malhas/{a}.luau').read();i=t.index(f'["{b}"] = ');j=t.index('dados = {',i);k=t.index('\n\t\t}',j);raw=base64.b64decode(''.join(re.findall(r'"([^"]*)"',t[j:k])))
    nv,nf=struct.unpack('<II',raw[:8]);V=np.frombuffer(raw,'<u2',nv*3,8).reshape(-1,3)/65535-.5;c=np.frombuffer(raw,'<u2',nv,8+nv*6).astype(int);F=np.frombuffer(raw,'<u2',nf*3,8+nv*8).reshape(-1,3).astype(int)
    C=np.stack([(c>>11)/31,((c>>5)&63)/63,(c&31)/31],1);ta=np.array([float(x) for x in re.search(r'tamanho = \{ ([^}]*) \}',t[i:j])[1].split(',')]);W=V*ta;n=np.cross(W[F[:,1]]-W[F[:,0]],W[F[:,2]]-W[F[:,0]]);N=np.zeros_like(W)
    for q in range(3): np.add.at(N,F[:,q],n)
    N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9;nn=N[F].mean(1)*ta;_mm[nome]=(V[F],nn,C[F].mean(1));return _mm[nome]
def quadro(ls,olho,alvo,W=640,H=400,fov=70,dia=False,malhas=()):
    olho=np.array(olho,float);f=np.array(alvo,float)-olho;f/=np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f);k=H/2/math.tan(math.radians(fov/2))
    def proj(p):
        d=p-olho;z=np.maximum(d@f,.15);return np.stack([W/2+(d@r)*k/z,H/2-(d@u)*k/z,1/z],-1)
    yy,xx=np.mgrid[0:H,0:W];dr=(f+((xx+.5-W/2)/k)[...,None]*r+((H/2-yy-.5)/k)[...,None]*u);base=np.array([.13,.16,.2]) if not dia else np.array([.45,.55,.65]);t=np.clip(dr[...,1]/np.linalg.norm(dr,axis=-1)*2,0,1)[...,None]
    img=(base*1.25*(1-t)+base*.45*t);zz=np.where(dr[...,1]<-1e-4,-olho[1]/np.minimum(dr[...,1],-1e-4),1e9);pt=olho+dr*np.minimum(zz,1e6)[...,None];grade=((np.floor(pt[...,0]/4)+np.floor(pt[...,2]/4))%2)[...,None];ch=np.array([.19,.21,.22])*(1+.12*grade)*(1.8 if dia else 1);g=(zz<400)
    luz=np.zeros((H,W,3));tint=np.ones(3);br=0;hi=None
    for l in ls:
        c=l.split('|')
        if c[0]=='L': q=fl(c[1]);R=float(c[3]);d=np.linalg.norm(pt-q,axis=-1);luz+=(np.clip(1-d/R,0,1)**2*min(4,float(c[4])))[...,None]*fl(c[2])*.55
        elif c[0]=='C': tint=fl(c[1]);br=float(c[2])
    img=np.where(g[...,None],ch*(1+luz*2.2)+luz*.12,img).astype(np.float32);zb=np.where(g,zz,1e9).astype(np.float32)
    op=[];tra=[]
    sol=np.array([.4,.8,.45]);sol/=np.linalg.norm(sol)
    def malha(T,N,C,cor,tr,mat,p):
        esp=np.maximum(0,((N@sol)*2*(N*((olho-T.mean(1))/np.linalg.norm(olho-T.mean(1),axis=1,keepdims=True))).sum(1)))**6 if mat=='Metal' else 0
        cc=C*cor*1.2 if mat=='Neon' else C*cor*(.58+.36*np.maximum(0,N@sol)+.16*(N[:,1]*.5+.5)+.12*np.maximum(0,N@np.array([-.5,.2,-.84]))+(0 if mat!='Metal' else .25*esp))[:,None]
        if tr<.03: op.append((T,cc))
        else: tra.append((np.linalg.norm(p-olho),T,np.zeros((len(T),3,2)),np.full(len(T),-1),cc,np.full(len(T),1-tr),np.zeros(len(T)),0.))
    for V,F,C,mat in malhas:
        n=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);N=np.zeros_like(V)
        for k_ in range(3): np.add.at(N,F[:,k_],n)
        N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9;nn=N[F].mean(1);nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9;malha(V[F],nn,C[F].mean(1)/255,1.,0,mat,V.mean(0))
    for l in ls:
        c=l.split('|')
        if c[0]=='P' and c[1].startswith('MESH:'):
            s,p,R,cor,tr,mat=fl(c[2]),fl(c[3]),fl(c[4]).reshape(3,3),fl(c[5]),float(c[6]),c[7];T,N,C=pega(c[1][5:]);n=(N/s)@R.T;n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9;malha((T*s)@R.T+p,n,C,cor,tr,mat,p);continue
        if c[0]=='P':
            s,p,R,cor,tr,mat=fl(c[2]),fl(c[3]),fl(c[4]).reshape(3,3),fl(c[5]),float(c[6]),c[7]
            if c[1]=='Ball': s=np.full(3,s.min())
            T=(FO[c[1]]*s)@R.T+p;n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9
            if mat in('Neon','ForceField'): cc=np.repeat(cor[None]*(1.25 if mat=='Neon' else 1.1),len(T),0)
            else:
                n=n*np.where(((T.mean(1)-p)*n).sum(1)<0,-1,1)[:,None];cc=cor*(.6+.32*np.maximum(0,n@sol)+.14*(n[:,1]*.5+.5)+.12*np.maximum(0,n@np.array([-.5,.2,-.84])))[:,None]*np.array([1-.04*0,1,1.03])
            if mat=='SmoothPlastic' and hi is not None and mat!='Neon' and p[1]<9 and s.max()<2.3: cc=cc*hi[2]+hi[0]*(1-hi[2])*1.1
            a=np.full(len(T),1-tr)
            if mat=='ForceField': v=T.mean(1)-olho;v/=np.linalg.norm(v,axis=1,keepdims=True);a=np.clip(1-np.abs((n*v).sum(1)),0,1)**2*(1-tr)*.8
            if tr<.03 and mat!='ForceField': op.append((T,cc))
            else: tra.append((np.linalg.norm(p-olho),T,np.zeros((len(T),3,2)),np.full(len(T),-1),cc,a,np.zeros(len(T)),0.))
        elif c[0] in'QDTB':
            if c[0]=='Q':
                p,v,tam,al,cor,b,le,li,z,rot,ori,sq,tx,qf=fl(c[1]),fl(c[2]),float(c[3]),1-float(c[4]),fl(c[5]),float(c[6]),float(c[7]),float(c[8]),float(c[9]),math.radians(float(c[10])),c[11],float(c[12]),c[13].split('/')[-1].replace('.dds',''),float(c[14])
                if tx not in NT: continue
                ax,ay=r,u
                if ori=='VelocityPerpendicular' or ori=='VelocityParallel':
                    vn=v/(np.linalg.norm(v)+1e-9)
                    if ori=='VelocityPerpendicular': ax=np.cross(vn,[0,0,1.]) if abs(vn[2])<.9 else np.cross(vn,[1.,0,0]);ax/=np.linalg.norm(ax);ay=np.cross(vn,ax)
                    else: ay=vn;w=p-olho;ax=np.cross(w,ay);ax/=np.linalg.norm(ax)+1e-9
                ax,ay=ax*math.cos(rot)+ay*math.sin(rot),ay*math.cos(rot)-ax*math.sin(rot);ex,ey=(tam/2/(1+max(0,sq)),tam/2*(1+max(0,sq))) if sq>=0 else (tam/2*(1-sq),tam/2/(1-sq))
                q=np.array([p-ax*ex+ay*ey,p+ax*ex+ay*ey,p+ax*ex-ay*ey,p-ax*ex-ay*ey]);uv=np.array([[0,0],[1,0],[1,1],[0,1.]])
                if qf>=0 and tx in FOLHA: i=min(15,int(qf*16));uv=uv/4+[(i%4)/4,(i//4)/4]
                cor=cor*b*(1-.55*min(1,li));d=np.linalg.norm(p-olho)-z;ti=NT.index(tx);bi=.35+max(0,z)
            elif c[0]=='D':
                s,p,R,cor,al,tx=fl(c[1]),fl(c[2]),fl(c[3]).reshape(3,3),fl(c[4]),1-float(c[5]),c[6].split('/')[-1];le=0;X,Z=R[:,0]*s[0]/2,R[:,2]*s[2]/2;p=p+R[:,1]*.05;q=np.array([p-X-Z,p+X-Z,p+X+Z,p-X+Z]);uv=np.array([[0,0],[1,0],[1,1],[0,1.]]);d=np.linalg.norm(p-olho)+3;ti=NT.index(tx) if tx in NT else -1;bi=.3
            elif c[0]=='B':
                a0,b0,a1,b1=[fl(x) for x in c[1:5]];bri=float(c[8]);cor=fl(c[5])*bri;al=1-float(c[6]);le=float(c[7]);tx=c[9].split('/')[-1];ti=NT.index(tx) if tx in NT else -1;v0=float(c[10])%1;dv=float(c[11]);q=np.array([a0,b0,b1,a1]);v1=min(.999,v0+dv);uv=np.array([[0,v0],[1,v0],[1,v1],[0,v1]]);d=np.linalg.norm((a0+a1+b0+b1)/4-olho)-float(c[12]);bi=.2+max(0,float(c[12]))
            else:
                a0,b0,a1,b1=[fl(x) for x in c[1:5]];cor=fl(c[5])*1.2;al=1-float(c[6]);le=float(c[7]);w=float(c[8]);m0,m1=(a0+b0)/2,(a1+b1)/2;q=np.array([m0+(a0-m0)*w,m1+(a1-m1)*w,m1+(b1-m1)*w,m0+(b0-m0)*w]);uv=np.zeros((4,2));d=np.linalg.norm(m0-olho);ti=-1;bi=0
            if ((q-olho)@f).min()<.3: continue
            tra.append((d,np.array([q[[0,1,2]],q[[0,2,3]]]),np.array([uv[[0,1,2]],uv[[0,2,3]]]),np.full(2,ti),np.repeat(cor[None],2,0),np.full(2,al),np.full(2,le),bi))
    def manda(T,uv,ti,cc,al,le,o,bi):
        ok=((T.reshape(-1,3)-olho)@f).reshape(-1,3).min(1)>.2;T,uv,ti,cc,al,le,o,bi=[x[ok] for x in(T,uv,ti,cc,al,le,o,bi)];pintar(img,zb,proj(T).astype(np.float64),uv.astype(np.float64),ti.astype(np.int64),cc.astype(np.float64),al.astype(np.float64),le.astype(np.float64),o,bi.astype(np.float64),TX)
    if op: T=np.concatenate([a for a,_ in op]);n=len(T);manda(T,np.zeros((n,3,2)),np.full(n,-1),np.concatenate([b for _,b in op]),np.ones(n),np.zeros(n),np.ones(n,bool),np.zeros(n))
    if tra:
        tra.sort(key=lambda x:-x[0]);cat=lambda i:np.concatenate([x[i] for x in tra]);T=cat(1);n=len(T);manda(T,cat(2),cat(3),cat(4),cat(5),cat(6),np.zeros(n,bool),np.concatenate([np.full(len(x[1]),x[7]) for x in tra]))
    img=img*tint*(1+br);q=np.clip(img-1.1,0,4);img=img+.7*np.stack([gaussian_filter(q[...,i],W/90)+.4*gaussian_filter(q[...,i],W/30) for i in range(3)],-1);return (np.clip(img,0,1)**.9*255).astype('uint8')
def lit(v):
    if isinstance(v,dict): return '{'+','.join(f'[{json.dumps(k)}]={lit(x)}' for k,x in v.items())+'}'
    if isinstance(v,list): return '{'+','.join(lit(x) for x in v)+'}'
    if isinstance(v,bool): return str(v).lower()
    return json.dumps(v,ensure_ascii=False)
def malhas_falsas(arqs):
    '''Módulo Malhas de verdade, mas cada malha vira uma peça "MESH:arquivo/nome" que o quadro() desenha.'''
    o=[]
    for a in arqs:
        t=open(f'{RZ}/src/malhas/{a}.luau').read();o.append(f'["{a}"]={{'+','.join(f'["{m[1]}"]={{material="{m[2]}",cor={{{m[3]}}},centro={{{m[4]}}},tamanho={{{m[5]}}},dados={{}}}}' for m in re.finditer(r'\["([^"]+)"\] = \{ material = "(\w+)", cor = \{ ([^}]*) \}, centro = \{ ([^}]*) \}, tamanho = \{ ([^}]*) \}',t))+'}')
    m=S('client/Malhas.luau');i=m.index('local function construir');j=m.index('-- Monta um arquivo inteiro')
    m=m[:i]+'local function construir(nome,d) local p=Instance.new("Part") p.Shape={Name="MESH:"..nome} return p end\n'+m[j:]
    m=m.replace('local modulo = ReplicatedStorage:WaitForChild("Malhas"):WaitForChild(arquivo) :: ModuleScript','').replace('(require :: any)(modulo)','DADOS_MALHAS[arquivo]').replace('print(string.format("[Hazama] Malhas','(function() end)(string.format("[Hazama] Malhas')
    return 'local DADOS_MALHAS={'+','.join(o)+'}\nMOD["Malhas"]=function() '+m+'\nend\n'
def rodar(corpo,tempos,modelos=('Leao',),bichos=()):
    """bichos: arquivos de malha das caças ("BichosAokiri"...), para as cenas com bicho."""
    from cenas import PALCO
    mods=''.join(f'MOD["{n.split(chr(46))[0]}"]=function() {S("client/"+n+".luau")}\nend\n' for n in('Efeitos','EfeitosFogo','EfeitosTrovao','EfeitosRaio','EfeitosEletricos','Vfx','EfeitosChefes','EfeitosTenryu','AurasDosChefes','AnimarTenryu.client','Poses','Movimento','EfeitosBichos','AnimarBichos') if os.path.exists(f'{RZ}/src/client/{n}.luau'))
    ms=''
    modelos=[m for m in modelos if m!='Leao'];ve=['Efeitos','Leao']+[m for m in('Koda','Iron','Kira','Tenryu','Varinha') if m in modelos or m=='Kira' and 'KiraReflexo' in modelos]
    if 'Varinha' in modelos: modelos.remove('Varinha')
    for m in modelos: ms+=f'do local d={lit(json.load(open(f"{RZ}/src/mundo/{m}.model.json")))} montar("{m}",d,Mods) end\n'
    src=open(AQ+'/motor.luau',encoding='utf-8').read()+f'MOD["Config"]=function() {S("shared/Config.luau")}\nend\nMOD["TextosDoLivro"]=function() local script={{Parent=Hz}} {S("shared/TextosDoLivro.luau")}\nend\n'+mods+malhas_falsas(ve+list(bichos))+(''.join(f'pasta("{n}",Hz) MOD["{n}"]=function() {S("shared/"+n+".luau")}\nend\n' for n in('Bestiario','MoldesDosBichos')) if bichos else '')+PALCO+ms+'for _,n in {'+','.join(f'"{v}"' for v in ve)+'} do require(Cli:FindFirstChild("Malhas")).preparar(n) end\n'+'local E=require(Cli:FindFirstChild("Efeitos")) for _,n in {"EfeitosFogo","EfeitosTrovao","EfeitosRaio","EfeitosEletricos","EfeitosChefes","EfeitosTenryu"'+(',"EfeitosBichos"' if bichos else '')+'} do if MOD[n] then require(Cli:FindFirstChild(n)) end end\nlocal C=require(Hz:FindFirstChild("Config")) for i=1,12 do passo(1/30) end\nlocal zero=agora\nlocal function T(n,d) E.tocar(n,d) end\n'+corpo+'\nlocal ts={'+','.join(map(str,tempos))+'}\nfor _,t in ts do while agora-zero<t-1e-4 do passo(1/60) end foto() end\nMOSTRA(table.concat(saida,"\\n"))\n'
    src='local MOSTRA=print\n'+src;open(TMP+f'/sim_{os.getpid()}.luau','w',encoding='utf-8').write(src);o=subprocess.run([LU,TMP+f'/sim_{os.getpid()}.luau'],capture_output=True,text=True)
    if o.returncode or not o.stdout.strip():
        e=(o.stdout[-1500:]+o.stderr[-1500:]);raise RuntimeError(e)
    fs=[];a=[]
    for l in o.stdout.split('\n'):
        if l.startswith('F|'): fs.append(a);a=[]
        elif l: a.append(l)
    return fs
def faixa(nome,W=440,H=290):
    from cenas import CENAS
    c=CENAS[nome];o=Image.new('RGB',(W*len(c['t']),H+16),(12,12,16));d=ImageDraw.Draw(o)
    try: fs=rodar(c['lua'],c['t'],c.get('m',('Leao',)))
    except RuntimeError as e: print('ERRO',nome,str(e)[-900:]);d.text((4,2),nome+' ERRO',fill=(255,80,80));return o
    for i,f in enumerate(fs):
        cam=c.get('cam',((9,8,15),(0,3,-12)));o.paste(Image.fromarray(quadro(f,*cam,W=W,H=H,fov=c.get('fov',62))),(W*i,16));d.text((W*i+4,2),f"{nome}  {c['t'][i]} s  ({sum(x[0] in 'QPT' for x in f)})",fill=(220,220,230))
    return o
if __name__=='__main__':
    sys.path.insert(0,AQ);from cenas import CENAS
    ns=sys.argv[2:] or list(CENAS);fx=[faixa(n) for n in ns];w=max(f.width for f in fx);o=Image.new('RGB',(w,sum(f.height for f in fx)));y=0
    for f in fx:o.paste(f,(0,y));y+=f.height
    o.save(sys.argv[1]);print(o.size)
