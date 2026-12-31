"""Gera o Koda e a arena como arquivos .model.json do Rojo e desenha uma prévia."""
import json, math, sys
import numpy as np
from PIL import Image
rng=np.random.default_rng(7)

def eul(x,y,z):
    x,y,z=map(math.radians,(x,y,z)); c,s=math.cos,math.sin
    X=np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]]);Y=np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]]);Z=np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]])
    return Y@X@Z
def alinhar(a,b):
    a=np.array(a,float);b=np.array(b,float);a/=np.linalg.norm(a);b/=np.linalg.norm(b)
    v=np.cross(a,b);c=a@b
    if c<-.9999: return np.diag([1.,-1,-1])
    K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def eixo(a,g):
    a=np.array(a,float);a/=np.linalg.norm(a);t=math.radians(g);K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]])
    return np.eye(3)+math.sin(t)*K+(1-math.cos(t))*K@K

class P:
    def __init__(s,g,forma,tam,pos,rot=None,cor=(200,200,200),mat="SmoothPlastic",tr=0.,nome="Pelo"):
        s.g,s.forma,s.tam,s.pos,s.rot,s.cor,s.mat,s.tr,s.nome=g,forma,np.array(tam,float),np.array(pos,float),np.eye(3) if rot is None else rot,tuple(int(max(0,min(255,c))) for c in cor),mat,tr,nome

CREME=(238,226,204);BEGE=(214,197,170);CINZA=(168,160,154);CINZA2=(128,122,122);NEVOA=(150,228,222);OLHO=(120,255,240)
mix=lambda a,b,t:tuple(a[i]*(1-t)+b[i]*t for i in range(3))
def var(c,v=7):
    d=rng.uniform(-v,v); return tuple(x+d for x in c)

K=[]; PIVO={}
def tufos(g,centro,raios,n,lado,cor,fluxo=(0,-.35,.35),filtro=None,alonga=1.0,mat="SmoothPlastic",tr=0.):
    """Cubos com a ponta virada para fora: parecem mechas de pelo facetadas."""
    centro=np.array(centro,float);raios=np.array(raios,float)
    for i in range(n):
        y=1-2*(i+.5)/n;r=math.sqrt(1-y*y);t=i*2.39996
        d=np.array([math.cos(t)*r,y,math.sin(t)*r])
        if filtro and not filtro(d): continue
        nrm=d/raios;nrm/=np.linalg.norm(nrm)
        dire=nrm+np.array(fluxo);dire/=np.linalg.norm(dire)
        L=lado*rng.uniform(.85,1.2)
        R=eixo(dire,rng.uniform(0,120))@alinhar([1,1,1],dire)
        K.append(P(g,"Block",(L*alonga,L*alonga,L*alonga),centro+d*raios*.93,R,var(cor(d) if callable(cor) else cor),mat,tr(d) if callable(tr) else tr))

def un(v): v=np.array(v,float); return v/np.linalg.norm(v)
def mecha(g,base,T,N,larg,comp,esp,cor,mat="SmoothPlastic",tr=0.,nome="Pelo"):
    """Triângulo grosso feito com duas cunhas: base larga na raiz, ponta em T."""
    T=un(T);W=un(np.cross(T,N));base=np.array(base,float)
    for s in(1,-1):
        Y=T;Z=-s*W;X=np.cross(Y,Z);K.append(P(g,"Wedge",(esp,comp,larg/2),base+T*comp/2+s*W*larg/4,np.column_stack([X,Y,Z]),cor,mat,tr,nome))
def pelagem(g,c,r,linhas,larg,comp,esp,cor,fluxo,sair=.3,filtro=None,tr=0.,fim=.92,ini=-.8,eixo_y=None):
    c=np.array(c,float);r=np.array(r,float);E=np.eye(3) if eixo_y is None else alinhar([0,1,0],eixo_y)
    for k in range(linhas):
        y=ini+(fim-ini)*k/max(1,linhas-1);rr=math.sqrt(max(0,1-y*y));per=2*math.pi*rr*(r[0]+r[2])/2
        n=max(4,int(per/(larg*.74)))
        for i in range(n):
            t=2*math.pi*(i+(k%2)/2)/n;d=E@np.array([math.cos(t)*rr,y,math.sin(t)*rr])
            if filtro and not filtro(d): continue
            nm=un(d/r);f=np.array(fluxo(d) if callable(fluxo) else fluxo,float);tg=f-nm*(f@nm)
            if np.linalg.norm(tg)<.15: tg=np.cross(nm,[1,0,0])
            T=un(un(tg)+nm*sair);q=rng.uniform(.9,1.12);cc=cor(d,k/max(1,linhas-1)) if callable(cor) else cor
            mecha(g,c+d*r*.96-T*comp*.25,T,nm,larg*q,comp*q,esp,var(cc,5),tr=tr)

def koda():
    PIVO.update(Corpo=(0,4.6,.6),Cabeca=(0,7.2,-2.2),Cauda=(0,6.6,3.6),PernaFE=(-1.6,3.7,-1.7),PernaFD=(1.6,3.7,-1.7),PernaTE=(-1.5,3.7,2.6),PernaTD=(1.5,3.7,2.6))
    CL=(250,242,226);E=lambda g,t,p,cor,rot=None,mat="SmoothPlastic",tr=0.,nome="Forma":K.append(P(g,"Elip",t,p,rot,cor,mat,tr,nome))
    # tronco
    E("Corpo",(5.0,4.8,6.6),(0,4.7,1.5),BEGE)
    pelagem("Corpo",(0,4.7,1.7),(2.5,2.4,3.2),6,1.5,2.0,.42,lambda d,t:mix(mix(CINZA,BEGE,.3),CREME,min(1,t*1.5)),(0,-.55,1),sair=.22,filtro=lambda d:d[2]>-.35)
    # juba, de baixo para cima
    E("Corpo",(6.6,6.8,5.6),(0,5.3,-1.3),CREME)
    pelagem("Corpo",(0,5.3,-1.3),(3.3,3.4,2.8),8,1.75,2.5,.5,lambda d,t:mix(BEGE,CL,min(1,.15+t*1.25)),lambda d:(d[0]*.25,-1,.35 if d[2]>0 else -.12),sair=.34,filtro=lambda d:d[2]<.8,ini=-.88,fim=.8)
    # colar
    for i in range(18):
        a=2*math.pi*i/18;c=np.array([3.0*math.cos(a),0,2.7*math.sin(a)]);R=eul(-24,0,0)
        if c[2]>1.2: continue
        K.append(P("Corpo","Block",(1.08,.95,.6),np.array([0,5.75,-2.35])+R@c,R@eul(0,-math.degrees(a)+90,0),var((112,112,122),8),"Slate",nome="Colar"))
        if i%2: K.append(P("Corpo","Block",(.3,.3,.7),np.array([0,5.75,-2.35])+R@(c*1.04),R@eul(0,-math.degrees(a)+90,45),NEVOA,"Neon",nome="Runa"))
    for i,x in enumerate((-1.7,-.85,0,.85,1.7)):
        y=3.55-(.55 if i==2 else .25 if i%2 else 0);z=-5.35+abs(x)*.3
        K.append(P("Corpo","Block",(.12,1.2,.12),(x,y+.95,z),cor=(140,52,44),mat="Fabric",nome="Corda"))
        K.append(P("Corpo","Block",(.62,1.25,.2),(x,y-.2,z),eul(-6,0,x*-3),(158,106,62),"Wood",nome="Amuleto"));K.append(P("Corpo","Block",(.2,.62,.05),(x,y-.2,z-.12),eul(-6,0,x*-3),NEVOA,"Neon",nome="Runa"))
    # cabeça
    h=np.array([0,8.2,-3.55]);E("Cabeca",(4.0,3.7,3.7),h,CL)
    pelagem("Cabeca",h+np.array([0,-.1,.25]),(2.05,1.95,1.75),6,1.15,1.55,.36,lambda d,t:mix(BEGE,CL,min(1,.35+t)),lambda d:(d[0]*1.3,-.35 if d[1]<.35 else .25,.9),sair=.3,filtro=lambda d:d[2]>-.42,ini=-.8,fim=.9)
    for s in(-1,1):
        for k in range(4): mecha("Cabeca",h+np.array([s*(1.25+.12*k),-.15-.42*k,-1.0+.2*k]),(s*.95,-.45-.18*k,.25),(s*.3,.2,-1),1.05,1.7,.4,mix(CL,BEGE,.12*k))
        mecha("Cabeca",h+np.array([s*1.12,1.25,-.25]),(s*.32,1,.02),(0,.1,-1),1.25,1.35,.5,BEGE,nome="Orelha");mecha("Cabeca",h+np.array([s*1.14,1.4,-.42]),(s*.32,1,.02),(0,.1,-1),.72,.9,.4,(214,164,152),nome="Orelha")
        E("Cabeca",(.84,.72,.5),h+np.array([s*.84,.24,-1.62]),(38,44,54),eul(0,s*-20,0),nome="Orbita");E("Cabeca",(.56,.5,.4),h+np.array([s*.84,.22,-1.76]),OLHO,eul(0,s*-20,0),"Neon",nome="Olho")
        K.append(P("Cabeca","Block",(1.2,.34,.5),h+np.array([s*.84,.62,-1.72]),eul(14,s*-20,s*15),(214,194,164),nome="Sobrancelha"))
    E("Cabeca",(1.9,1.35,1.9),h+np.array([0,-.5,-1.75]),(255,250,240),nome="Focinho");E("Cabeca",(1.25,.7,1.4),h+np.array([0,-1.05,-1.65]),(236,224,206),nome="Focinho")
    E("Cabeca",(.72,.5,.5),h+np.array([0,-.16,-2.62]),(40,36,42),nome="Nariz");K.append(P("Cabeca","Block",(.1,.36,.08),h+np.array([0,-.55,-2.66]),eul(-12,0,0),(80,62,66),nome="Boca"))
    for s in(-1,1): K.append(P("Cabeca","Block",(.55,.09,.08),h+np.array([s*.25,-.76,-2.58]),eul(0,s*-12,s*14),(80,62,66),nome="Boca"))
    for i in(-1,0,1): mecha("Cabeca",h+np.array([i*.36,.98-abs(i)*.1,-1.5]),(i*.35,1,.45),(0,.4,-1),.3,.75-.18*abs(i),.16,NEVOA,"Neon",nome="Runa")
    # pernas
    for n,(x,y,z) in {k:v for k,v in PIVO.items() if k.startswith("Perna")}.items():
        s=1 if x>0 else -1;tr=z>0
        E(n,(2.2,3.2,2.5 if tr else 2.1),(x,y-.5,z+.05),CREME)
        pelagem(n,(x,y-.6,z+.05),(1.05,1.35,1.1),3,1.0,1.5,.32,lambda d,t:mix(BEGE,CREME,t),(0,-1,.2),sair=.2,ini=-.55,fim=.35)
        E(n,(1.35,2.6,1.4),(x,1.75,z),(240,228,206),nome="Canela");E(n,(1.85,1.15,2.3),(x,.55,z-.3),(252,244,230),nome="Pata")
        for dx in(-.52,0,.52): E(n,(.55,.55,.7),(x+dx,.33,z-1.28),(244,234,216),nome="Dedo")
        for i in range(6): a=i*math.pi/3;mecha(n,(x+.75*math.cos(a),.9,z-.1+.8*math.sin(a)),(math.cos(a)*.8,.55,math.sin(a)*.8+.3),(-math.cos(a)*.5,1,-math.sin(a)*.5),.75,1.15,.25,NEVOA,"Neon",.35,"Nevoa")
    # cauda em espiral sobre as costas
    for i in range(8):
        t=i/7;a=math.radians(-35+200*t);c=np.array([0,7.7+2.3*math.sin(a),3.7+1.9*math.cos(a)]);L=1.5+1.15*math.sin(math.pi*min(1,.15+t*.8));cor=mix(CREME,NEVOA,max(0,(t-.4)/.6));tr=max(0,t-.6)*1.1
        E("Cauda",(L*1.5,L*1.25,L*1.25),c,cor,tr=tr)
        dirc=np.array([0,math.cos(a),-math.sin(a)])
        for j in range(8):
            b=2*math.pi*j/8+t*2;o=np.array([math.cos(b),math.sin(b)*math.cos(a+1.57),math.sin(b)*0])+np.array([0,math.sin(a),math.cos(a)])*math.sin(b);o=un(o)
            mecha("Cauda",c+o*L*.45,dirc*.9+o*.75,o,1.25,1.9,.36,var(cor,5),tr=tr)

AZUL=(98,112,134);AZUL2=(74,86,106);PEITO=(150,160,176);FERRO=(66,66,74);FERRO2=(96,94,102);BRASA=(255,128,40);COURO=(112,54,40)
def iron():
    """American Bully ancestral com placas de ferro. Troca as listas globais e devolve as dele."""
    global K,PIVO
    antigoK,antigoP=K,PIVO;K=[];PIVO=dict(Corpo=(0,4.6,.6),Cabeca=(0,6.1,-3.0),Cauda=(0,5.3,4.6),PernaFE=(-2.5,3.9,-1.9),PernaFD=(2.5,3.9,-1.9),PernaTE=(-1.9,3.8,3.4),PernaTD=(1.9,3.8,3.4))
    E=lambda g,t,p,cor,rot=None,mat="SmoothPlastic",tr=0.,nome="Forma":K.append(P(g,"Elip",t,p,rot,cor,mat,tr,nome))
    B=lambda g,t,p,cor=FERRO,rot=None,mat="Metal",tr=0.,nome="Placa":K.append(P(g,"Block",t,p,rot,cor,mat,tr,nome))
    faceta=lambda d,t:mix(AZUL2,AZUL,min(1,.25+t))
    # tronco: peito enorme, cintura fina
    E("Corpo",(6.9,5.6,5.8),(0,5.0,-1.5),AZUL);E("Corpo",(4.9,4.2,5.6),(0,4.9,2.4),AZUL);E("Corpo",(5.2,3.7,3.6),(0,4.7,3.4),AZUL2)
    for sx in(-1,1): E("Corpo",(2.9,3.6,3.4),(sx*1.45,4.3,-2.9),mix(AZUL,PEITO,.35),eul(-8,sx*12,0))
    E("Corpo",(3.2,3.6,2.4),(0,4.1,-3.5),PEITO)
    # coração na fornalha do peito
    c=np.array([0,4.25,-4.75])
    E("Corpo",(2.7,2.7,1.0),c,(40,36,40),mat="Metal",nome="Fornalha");E("Corpo",(1.9,1.9,1.1),c+[0,0,-.14],BRASA,mat="Neon",nome="Coracao")
    for i in range(12):
        a=2*math.pi*i/12;B("Corpo",(.86,.5,.75),c+np.array([math.cos(a)*1.45,math.sin(a)*1.45,-.12]),FERRO2 if i%3 else FERRO,eul(0,0,math.degrees(a)+90),nome="Aro")
    for sx in(-1,1):
        B("Corpo",(1.12,2.3,.28),c+np.array([sx*.57,0,-.72]),FERRO,nome="Comporta");B("Corpo",(.16,1.5,.1),c+np.array([sx*.55,0,-.9]),BRASA,mat="Neon",nome="Comporta")
    # ombreiras em camadas
    for sx in(-1,1):
        for k in range(4):
            ang=22+k*24;r=np.array([3.15,2.75]);p=np.array([sx*r[0]*math.sin(math.radians(ang)),5.0+r[1]*math.cos(math.radians(ang)),-1.7])
            R=eul(0,0,-sx*ang)
            B("Corpo",(1.75,.42,3.7-k*.35),p+R@np.array([0,.28,0]),mix(FERRO2,FERRO,k/3),R)
            B("Corpo",(.24,.2,3.0-k*.35),p+R@np.array([sx*.62,.56,0]),(120,116,122),R,nome="Friso")
            for z in(-1.2,1.2): B("Corpo",(.3,.24,.3),p+R@np.array([-sx*.35,.56,z*(1-k*.09)]),(150,144,146),R,nome="Rebite")
        for k in range(2): B("Corpo",(.2,1.5-.5*k,.16),(sx*3.42,4.1-.2*k,-2.6+k*1.5),BRASA,eul(0,0,sx*14),"Neon",nome="Fenda")
    # espinha de placas
    for k in range(8):
        z=-2.8+k*.95;y=7.78-.05*k-(.16*max(0,k-3));l=2.2-.12*k
        B("Corpo",(l,.4,1.02),(0,y,z),mix(FERRO,FERRO2,k%2*.7),eul(5,0,0))
        mecha("Corpo",(0,y+.1,z-.2),(0,1,.55),(0,.5,-1),.95,1.15-.07*k,.32,mix(FERRO2,(140,136,142),.3),"Metal",nome="Crista")
        if k%2: B("Corpo",(.9,.12,.14),(0,y+.2,z-.44),BRASA,mat="Neon",nome="Fenda")
    # coleira
    for i in range(16):
        a=2*math.pi*i/16;R=eul(-34,0,0);q=np.array([0,6.0,-2.85])+R@np.array([2.62*math.cos(a),0,2.35*math.sin(a)])
        B("Corpo",(1.05,1.0,.55),q,var((114,112,120),8),R@eul(0,-math.degrees(a)+90,0),"Slate",nome="Colar")
    # músculos marcados
    for sx in(-1,1):
        E("Corpo",(2.6,3.6,3.6),(sx*2.05,5.1,-1.9),mix(AZUL,PEITO,.12),eul(0,0,sx*-14))
        E("Corpo",(1.6,2.9,3.4),(sx*1.95,4.7,1.6),mix(AZUL,AZUL2,.35),eul(-10,0,0))
        E("Corpo",(2.4,3.3,3.3),(sx*1.55,4.9,3.7),AZUL,eul(12,0,0))
    E("Corpo",(4.4,2.0,6.4),(0,6.5,.6),mix(AZUL,PEITO,.08))
    # cabeça: caixa larga, bochecha baixa e focinho curto e quadrado
    h=np.array([0,7.0,-4.5]);S="SmoothPlastic"
    B("Cabeca",(3.7,2.1,2.9),h+[0,.25,0],AZUL,None,S,nome="Cranio");E("Cabeca",(4.3,3.0,3.5),h+[0,.1,.1],AZUL);E("Cabeca",(3.9,3.4,3.4),h+[0,-.8,1.7],AZUL2)
    E("Cabeca",(1.9,1.3,2.0),h+[-.95,1.05,-.35],mix(AZUL,PEITO,.12));E("Cabeca",(1.9,1.3,2.0),h+[.95,1.05,-.35],mix(AZUL,PEITO,.12))
    for sx in(-1,1):
        E("Cabeca",(1.55,1.9,2.5),h+[sx*1.62,-.75,.1],mix(AZUL,AZUL2,.2),eul(0,sx*10,0))
        mecha("Cabeca",h+np.array([sx*1.5,1.0,.35]),(sx*.35,1,-.12),(0,.12,-1),1.15,1.35,.42,AZUL2,nome="Orelha");mecha("Cabeca",h+np.array([sx*1.5,1.12,.12]),(sx*.35,1,-.12),(0,.12,-1),.62,.88,.36,(158,118,118),nome="Orelha")
        E("Cabeca",(.86,.6,.5),h+[sx*1.08,.28,-1.42],(26,26,32),eul(0,-sx*22,sx*8),nome="Orbita");E("Cabeca",(.6,.4,.44),h+[sx*1.08,.27,-1.55],(255,156,56),eul(0,-sx*22,sx*8),"Neon",nome="Olho")
        B("Cabeca",(1.35,.4,.7),h+[sx*1.05,.68,-1.42],mix(AZUL,AZUL2,.6),eul(14,-sx*20,sx*15),S,nome="Sobrancelha")
        # beiços caídos
        B("Cabeca",(1.28,1.25,1.7),h+[sx*.68,-.92,-1.95],mix(AZUL,PEITO,.62),eul(4,-sx*7,sx*5),S,nome="Beico");E("Cabeca",(1.45,1.35,1.5),h+[sx*.78,-1.08,-2.1],mix(AZUL,PEITO,.7),nome="Beico")
        for k in range(2): B("Cabeca",(.75,.09,.12),h+[sx*.52,-.12-.2*k,-2.02-.12*k],AZUL2,eul(20,0,sx*-10),S,nome="Ruga")
        mecha("Cabeca",h+np.array([sx*.98,-1.86,-2.2]),(sx*.08,1,-.12),(0,.1,-1),.36,.66,.26,(244,238,224),nome="Presa")
    B("Cabeca",(1.9,.85,1.75),h+[0,-.42,-1.75],mix(AZUL,PEITO,.5),eul(8,0,0),S,nome="Focinho")
    B("Cabeca",(2.5,.62,2.1),h+[0,-1.92,-1.55],mix(AZUL,AZUL2,.7),eul(-4,0,0),S,nome="Mandibula");B("Cabeca",(1.7,.2,.3),h+[0,-1.62,-2.45],(52,32,36),None,S,nome="Boca")
    B("Cabeca",(.86,.5,.36),h+[0,-.28,-2.72],(28,28,34),eul(8,0,0),S,nome="Nariz");B("Cabeca",(.1,.75,.1),h+[0,-.86,-2.86],(46,36,44),None,S,nome="Risca")
    # placa da testa
    B("Cabeca",(1.35,.3,2.1),h+[0,1.52,-.35],FERRO,eul(-10,0,0));B("Cabeca",(.95,.28,1.15),h+[0,1.08,-1.5],FERRO2,eul(-52,0,0));B("Cabeca",(.2,.34,.9),h+[0,1.1,-1.56],BRASA,eul(-52,0,0),"Neon",nome="Fenda")
    for x in(-.45,.45): B("Cabeca",(.24,.24,.24),h+[x,1.6,-.95],(160,152,150),eul(-10,0,0),nome="Rebite")
    # pernas curtas e grossas
    for n,(x,y,z) in {k:v for k,v in PIVO.items() if k.startswith("Perna")}.items():
        s=1 if x>0 else -1;tr=z>0
        E(n,(2.5,3.6,2.9 if tr else 2.6),(x,y-.6,z),AZUL)
        E(n,(1.75,2.6,1.8),(x,1.75,z),AZUL2,nome="Canela")
        for k in range(2): B(n,(2.0-.12*k,.7,2.05-.12*k),(x,2.15-k*.75,z),mix(FERRO,FERRO2,k*.6),nome="Caneleira")
        B(n,(.18,.9,.1),(x,1.8,z-1.05),BRASA,mat="Neon",nome="Fenda")
        E(n,(2.4,1.3,2.8),(x,.6,z-.35),mix(AZUL,PEITO,.25),nome="Pata")
        for dx in(-.7,0,.7):
            E(n,(.78,.72,.9),(x+dx,.4,z-1.5),mix(AZUL,PEITO,.4),nome="Dedo");mecha(n,(x+dx,.42,z-1.8),(0,-.25,-1),(0,1,0),.36,.55,.24,FERRO,"Metal",nome="Garra")
        for i in range(5): a=i*2*math.pi/5;mecha(n,(x+1.0*math.cos(a),.75,z-.2+1.05*math.sin(a)),(math.cos(a)*.6,.9,math.sin(a)*.6),(-math.cos(a),.6,-math.sin(a)),.6,.95,.2,(255,150,60),"Neon",.35,"Brasa")
    for k in range(5): E("Cauda",(1.0-.15*k,1.0-.15*k,1.3),(0,5.4+.28*k,4.9+.75*k),mix(AZUL,AZUL2,k/4),eul(-20,0,0))
    B("Cauda",(1.1,1.0,.5),(0,5.5,5.1),FERRO,eul(-20,0,0))
    r=(K,PIVO);K,PIVO=antigoK,antigoP;return r

def fortaleza(cx,cz,raio):
    """Arena do Iron: pátio de fortaleza com pilares, muralha e forjas."""
    A.append(P("Piso","Cylinder",(.4,raio*2,raio*2),(cx,0,cz),eul(0,0,90),(92,88,90),"Slate",nome="Piso"))
    for k in range(3):
        rr=raio*(.3+.3*k);n=int(20+12*k)
        for i in range(n):
            a=2*math.pi*i/n;A.append(P("Desenho","Block",(2*math.pi*rr/n*.82,.12,1.1),(cx+rr*math.cos(a),.22,cz+rr*math.sin(a)),eul(0,-math.degrees(a)+90,0),(62,58,62) if i%5 else (70,62,60),"Metal" if i%5==0 else "Slate",nome="Traco"))
    for i in range(6): # pilares que o Iron quebra
        a=2*math.pi*(i+.5)/6;x,z=cx+raio*.6*math.cos(a),cz+raio*.6*math.sin(a);g=f"Pilar{i+1}"
        for t,y,cor,m in(((6,1.4,6),.7,(104,100,102),"Slate"),((4.2,6,4.2),4.4,(122,116,116),"Slate"),((4.6,.7,4.6),7.6,(70,68,74),"Metal"),((4.0,6,4.0),10.9,(118,112,112),"Slate"),((6,1.4,6),14.6,(104,100,102),"Slate")): A.append(P(g,"Block",t,(x,y,z),eul(0,-math.degrees(a),0),var(cor,5),m,nome="Pedra"))
    n=34
    for i in range(n): # muralha com ameias, aberta na frente
        a=2*math.pi*i/n
        if abs(((a-math.pi/2)+math.pi)%(2*math.pi)-math.pi)<.3: continue
        r=raio+4.5;L=2*math.pi*r/n*1.04;R=eul(0,-math.degrees(a)+90,0);x,z=cx+r*math.cos(a),cz+r*math.sin(a);h=17+3*(i%2)
        A.append(P("Muralha","Block",(L,h,3.4),(x,h/2-.5,z),R,var((98,94,98),7),"Slate",nome="Muro"));A.append(P("Muralha","Block",(L*.5,3,3.6),(x,h+1,z),R,var((86,82,88),6),"Slate",nome="Ameia"))
        if i%4==0: A.append(P("Muralha","Block",(3.4,8.5,.3),np.array([x,9.5,z])+R@np.array([0,0,2.0 if False else -2.0 if (R@np.array([0,0,1]))@np.array([math.cos(a),0,math.sin(a)])>0 else 2.0]),R,(136,44,36),"Fabric",nome="Estandarte"))
    for i in range(6): # braseiros
        a=2*math.pi*i/6+.52*0;x,z=cx+(raio-2.4)*math.cos(a+.26),cz+(raio-2.4)*math.sin(a+.26);g=f"Braseiro{i+1}"
        A.append(P(g,"Cylinder",(2.6,1.2,1.2),(x,1.4,z),eul(0,0,90),FERRO,"Metal",nome="Pe"));A.append(P(g,"Cylinder",(1.1,3.6,3.6),(x,3.1,z),eul(0,0,90),FERRO2,"Metal",nome="Bacia"));A.append(P(g,"Cylinder",(.5,3.0,3.0),(x,3.6,z),eul(0,0,90),BRASA,"Neon",nome="Luz"))
    z=cz+raio+4.5
    for sx in(-1,1):
        A.append(P("Portao","Block",(6.5,26,6.5),(cx+sx*13.5,12.5,z),cor=(92,88,92),mat="Slate",nome="Torre"));A.append(P("Portao","Block",(8,2,8),(cx+sx*13.5,26,z),cor=(74,70,76),mat="Slate",nome="Topo"))
        for k in range(3): A.append(P("Portao","Block",(6.8,.8,6.8),(cx+sx*13.5,5+k*7,z),cor=FERRO,mat="Metal",nome="Cinta"))
    A.append(P("Portao","Block",(22,4,4.5),(cx,22,z),cor=(86,82,88),mat="Slate",nome="Arco"));A.append(P("Portao","Block",(20.5,1,4.9),(cx,19.8,z),cor=FERRO,mat="Metal",nome="Cinta"))
    for x in range(-8,9,2): A.append(P("Portao","Block",(.45,3.4,.45),(cx+x,17.8,z),cor=FERRO2,mat="Metal",nome="Grade"))
def caminho(a,b):
    a,b=np.array(a,float),np.array(b,float);n=int(np.linalg.norm(b-a)/6.4);ang=math.degrees(math.atan2(b[0]-a[0],b[1]-a[1]))
    for i in range(n+1):
        p=a+(b-a)*i/n;A.append(P("Caminho","Block",(6.6+rng.uniform(-1,1),.3,4.3),(p[0]+rng.uniform(-.7,.7),.05,p[1]),eul(0,ang+rng.uniform(-7,7),0),var((118,116,120),8),"Slate",nome="Laje"))

W=[]
def varinha():
    """Varinha de Mestre, desenho próprio. Ponta em -Z, mão na origem."""
    M=(84,52,40);M2=(120,76,52)
    c=lambda t,p,cor,mat="Wood",nome="Madeira",rot=None:W.append(P("V","Cylinder",(t[1],t[0],t[0]),p,(eul(0,90,0) if rot is None else rot@eul(0,90,0)),cor,mat,nome=nome))
    # cabo com cordão trançado
    c((.34,1.15),(0,0,0),M)
    for i in range(6): W.append(P("V","Cylinder",(.1,.42,.42),(0,0,.46-i*.18),eul(14 if i%2 else -14,90,0),(122,34,36),"Fabric",nome="Cordao"))
    c((.46,.14),(0,0,-.64),(190,164,104),"Metal","Anel");c((.4,.1),(0,0,-.8),(150,128,84),"Metal","Anel");c((.44,.16),(0,0,.64),(190,164,104),"Metal","Anel")
    # pomo: garra de dragão segurando uma brasa
    W.append(P("V","Ball",(.36,.36,.36),(0,0,.96),cor=(255,140,50),mat="Neon",nome="Pomo"))
    for i in range(4):
        a=math.pi/2*i+.4;o=np.array([math.cos(a),math.sin(a),0]);W.append(P("V","Block",(.09,.09,.5),o*.2+[0,0,.92],alinhar([0,0,1],o*-.25+np.array([0,0,1])),(190,164,104),"Metal",nome="Garra"))
    # haste afinando, com leve curva e veio torcido
    n=9;z=-.85
    for i in range(n):
        L=.36;d=.3-.021*i;y=.05*math.sin(i/n*math.pi)*1.6;c((d,L+.06),(0,y,z-L/2),mix(M,M2,i/n));z-=L
        a=i*1.15;W.append(P("V","Block",(.07,.07,L*1.15),(math.cos(a)*d*.5,y+math.sin(a)*d*.5,z+L/2),eul(0,0,0)@eul(14*math.cos(a),14*math.sin(a),0),mix(M2,(150,90,60),.4),"Wood",nome="Veio"))
    for i in range(3): # três marcas de escama
        zz=-1.15-i*.42;W.append(P("V","Block",(.2-.02*i,.05,.24),(0,.19-.012*i,zz),eul(0,45,0),(255,206,96),"Neon",nome="Marca"))
    for p in W: p.pos=p.pos*1.18;p.tam=p.tam*1.18
    return z*1.18

A=[]
def arena(cx,cz,raio):
    A.append(P("Piso","Cylinder",(.4,raio*2,raio*2),(cx,0,cz),eul(0,0,90),(112,116,118),"Slate",nome="Piso"))
    for k in range(3):
        rr=raio*(.32+.3*k);n=int(24+14*k)
        for i in range(n):
            if i%4==3: continue
            a=2*math.pi*i/n;A.append(P("Desenho","Block",(2*math.pi*rr/n*.9,.12,.7),(cx+rr*math.cos(a),.22,cz+rr*math.sin(a)),eul(0,-math.degrees(a)+90,0),(84,92,96),"Slate",nome="Traco"))
    for i in range(8): # lanternas de pedra
        a=2*math.pi*(i+.5)/8;x,z=cx+(raio-3)*math.cos(a),cz+(raio-3)*math.sin(a);g=f"Lanterna{i+1}";pd=(126,124,130)
        R=eul(0,-math.degrees(a),0)
        for t,y,w in(((3,.8,3),.5,0),((1.1,3.4,1.1),2.5,0),((2.6,.5,2.6),4.4,0),((3.8,.6,3.8),6.9,0),((2.4,.6,2.4),7.45,0),((.8,.8,.8),8.1,0)): A.append(P(g,"Block",t,(x,y,z),R,var(pd,6),"Slate",nome="Pedra"))
        for sx in(-1,1):
            for sz in(-1,1): A.append(P(g,"Block",(.35,2,.35),np.array([x,5.6,z])+R@np.array([sx*1.05,0,sz*1.05]),R,pd,"Slate",nome="Pedra"))
        A.append(P(g,"Block",(1.5,1.6,1.5),(x,5.55,z),R,(255,190,110),"Neon",nome="Luz"))
    for i in range(70): # bambus
        a=rng.uniform(0,2*math.pi)
        if abs(((a-math.pi/2)+math.pi)%(2*math.pi)-math.pi)<.3: continue
        r=raio+rng.uniform(5,26);x,z=cx+r*math.cos(a),cz+r*math.sin(a);h=rng.uniform(20,34);inc=eul(rng.uniform(-5,5),0,rng.uniform(-5,5))
        verde=var((104,142,78),16)
        A.append(P("Bambus","Cylinder",(h,1,1),np.array([x,0,z])+inc@np.array([0,h/2-.5,0]),inc@eul(0,0,90),verde,"SmoothPlastic",nome="Bambu"))
        for j in range(4):
            p=np.array([x,0,z])+inc@np.array([0,h*rng.uniform(.6,1),0]);A.append(P("Bambus","Block",(rng.uniform(4,7),.15,1.3),p,eul(rng.uniform(-25,25),rng.uniform(0,360),rng.uniform(-25,25)),var((120,164,84),18),"SmoothPlastic",nome="Folha"))
    for i in range(16):
        a=rng.uniform(0,2*math.pi)
        if abs(((a-math.pi/2)+math.pi)%(2*math.pi)-math.pi)<.3: continue
        r=raio+rng.uniform(1,12);t=rng.uniform(2.5,6.5);A.append(P("Pedras","Block",(t,t*.7,t*.9),(cx+r*math.cos(a),t*.2,cz+r*math.sin(a)),eul(*rng.uniform(-40,40,3)),var((104,108,112),10),"Slate",nome="Rocha"))
    # portal na entrada
    z=cz+raio+3;v=(150,58,48)
    for x in(-9,9): A.append(P("Portal","Cylinder",(18,1.8,1.8),(cx+x,9,z),eul(0,0,90),v,"Wood",nome="Coluna")); A.append(P("Portal","Block",(3,1.4,3),(cx+x,.7,z),cor=(110,108,114),mat="Slate",nome="Base"))
    A.append(P("Portal","Block",(27,1.6,2.2),(cx,18.3,z),cor=v,mat="Wood",nome="Viga"));A.append(P("Portal","Block",(30,.7,3),(cx,19.4,z),cor=(60,52,56),mat="Wood",nome="Telhado"));A.append(P("Portal","Block",(20,1.1,1.3),(cx,14.6,z),cor=v,mat="Wood",nome="Viga"))
    for i in range(9): A.append(P("Caminho","Block",(7+rng.uniform(-1,1),.3,4.2),(cx+rng.uniform(-.8,.8),.05,z+5+i*6.2),eul(0,rng.uniform(-7,7),0),var((122,122,126),8),"Slate",nome="Laje"))

# ---------- prévia
def malha(p):
    x,y,z=p.tam/2
    if p.forma=="Block":
        v=[(sx*x,sy*y,sz*z) for sx in(-1,1) for sy in(-1,1) for sz in(-1,1)];f=[(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]
    elif p.forma=="Wedge": # rampa do Roblox: alta em +Z
        v=[(-x,-y,-z),(x,-y,-z),(-x,-y,z),(x,-y,z),(-x,y,z),(x,y,z)];f=[(0,1,3),(0,3,2),(2,3,5),(2,5,4),(0,4,5),(0,5,1),(0,2,4),(1,5,3)]
    elif p.forma=="Cylinder":
        n=16;v=[];f=[]
        for s in(-1,1):
            for i in range(n):a=2*math.pi*i/n;v.append((s*x,y*math.cos(a),z*math.sin(a)))
        for i in range(n):j=(i+1)%n;f+=[(i,j,n+j),(i,n+j,n+i)]+([(0,i,j),(n,n+j,n+i)] if i else [])
    else:
        n,m=12,8;v=[(x*math.sin(math.pi*j/m)*math.cos(2*math.pi*i/n),y*math.cos(math.pi*j/m),z*math.sin(math.pi*j/m)*math.sin(2*math.pi*i/n)) for j in range(m+1) for i in range(n)];f=[]
        for j in range(m):
            for i in range(n):a,b=j*n+i,j*n+(i+1)%n;f+=[(a,b,b+n),(a,b+n,a+n)]
    return np.array(v)@p.rot.T+p.pos,f
def render(ps,olho,alvo,W=640,H=640,fov=35,arq="p.png"):
    olho,alvo=np.array(olho,float),np.array(alvo,float);fz=alvo-olho;fz/=np.linalg.norm(fz);rx=np.cross(fz,[0,1,0]);rx/=np.linalg.norm(rx);uy=np.cross(rx,fz)
    img=np.tile(np.array([46,50,60.]),(H,W,1));zb=np.full((H,W),1e9);F=H/2/math.tan(math.radians(fov/2));luz=np.array([-.45,.8,-.5]);luz/=np.linalg.norm(luz)
    for p in sorted(ps,key=lambda q:(q.tr>0,-np.linalg.norm(q.pos-olho))):
        v,f=malha(p);q=v-olho;X,Y,Z=q@rx,q@uy,q@fz
        if Z.min()<.5: continue
        sx,sy=W/2+F*X/Z,H/2-F*Y/Z
        for t in f:
            a,b,c=[v[i] for i in t];n=np.cross(b-a,c-a);L=np.linalg.norm(n)
            if L<1e-9: continue
            n/=L
            if n@(olho-a)<0:n=-n
            i=1 if p.mat=="Neon" else .52+.5*max(0,n@luz)+.08*n[1]
            xs,ys,zs=sx[list(t)],sy[list(t)],Z[list(t)]
            x0,x1,y0,y1=int(max(0,xs.min())),int(min(W-1,xs.max()+1)),int(max(0,ys.min())),int(min(H-1,ys.max()+1))
            if x0>x1 or y0>y1: continue
            gx,gy=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));D=(ys[1]-ys[2])*(xs[0]-xs[2])+(xs[2]-xs[1])*(ys[0]-ys[2])
            if abs(D)<1e-6: continue
            w0=((ys[1]-ys[2])*(gx-xs[2])+(xs[2]-xs[1])*(gy-ys[2]))/D;w1=((ys[2]-ys[0])*(gx-xs[2])+(xs[0]-xs[2])*(gy-ys[2]))/D;w2=1-w0-w1
            z=w0*zs[0]+w1*zs[1]+w2*zs[2];s=zb[y0:y1+1,x0:x1+1];m=(w0>=0)&(w1>=0)&(w2>=0)&(z<s)
            r=img[y0:y1+1,x0:x1+1];r[m]=r[m]*p.tr+np.array(p.cor)*min(i,1.12)*(1-p.tr)
            if p.tr<.05:s[m]=z[m]
    Image.fromarray(np.clip(img,0,255).astype("uint8")).save(arq)

# ---------- Rojo
def item(p,extra=None):
    f=p.forma;pr={"Size":[round(float(t),3) for t in p.tam],"CFrame":{"CFrame":{"position":[round(float(t),4) for t in p.pos],"orientation":[[round(float(t),5) for t in l] for l in p.rot]}},
        "Color":[round(c/255,4) for c in p.cor],"Material":p.mat,"Transparency":round(p.tr,3),"Anchored":True,"CastShadow":p.tr<.05}
    if f in("Block","Ball","Cylinder"):pr["Shape"]=f
    pr.update(extra or {});return {"Name":p.nome,"ClassName":"WedgePart" if f=="Wedge" else "Part","Properties":pr,"Children":[{"Name":"Malha","ClassName":"SpecialMesh","Properties":{"MeshType":"Sphere"}}] if f=="Elip" else []}
def girar(p,pos):
    R=np.diag([-1.,1,-1]);p.rot=R@p.rot;p.pos=R@p.pos+np.array(pos,float);return p
koda()
def salvar(nome,pecas,pivos,onde,alvos,giro=True):
    inv={"CanCollide":False,"CanTouch":False,"CanQuery":False};grupos=[]
    for g,pv in pivos.items():
        filhos=[item(girar(P(g,"Block",(.4,.4,.4),pv,tr=1,nome="Pivo"),onde),inv)]+[item(girar(p,onde),inv) for p in pecas if p.g==g]
        filhos+=[item(girar(P(g,"Block",t,c,tr=1,nome="Alvo"),onde),{"CanCollide":False,"CanTouch":False,"CanQuery":True}) for t,c in alvos.get(g,[])]
        grupos.append({"Name":g,"ClassName":"Model","Children":filhos})
    raiz=item(girar(P("","Block",(2,2,2),(0,4.6,.6),tr=1,nome="HumanoidRootPart"),onde),inv)
    json.dump({"ClassName":"Model","Children":[raiz]+grupos},open(f"../src/mundo/{nome}.model.json","w"),ensure_ascii=False)
def salvar_arena(nome):
    gs={}
    for p in A: gs.setdefault(p.g,[]).append(item(p,{"CanCollide":p.nome not in("Folha","Traco","Laje")}))
    json.dump({"ClassName":"Folder","Children":[{"Name":g,"ClassName":"Model","Children":f} for g,f in gs.items()]},open(f"../src/mundo/{nome}.model.json","w"),ensure_ascii=False);A.clear()
def tres(ps,arq,alvo=(0,5,0)):
    ims=[]
    for i,o in enumerate(((-13,9,-19),(20,8,-3),(0,7,-23))): render(ps,o,alvo,arq=f"k{i}.png");ims.append(Image.open(f"k{i}.png"))
    o=Image.new("RGB",(1920,640));[o.paste(im,(640*i,0)) for i,im in enumerate(ims)];o.save(arq)
if __name__=="__main__":
    KI,PI=iron();varinha()
    if "previa" in sys.argv:
        tres(KI,"iron_previa.png",(0,4.6,-.5));render(W,(-3.4,2.0,-1.9),(0,0,-1.3),W=1100,H=420,fov=34,arq="varinha_previa.png")
        A.clear();fortaleza(0,0,46);render(A+KI,(26,40,72),(0,2,-4),W=1100,H=640,fov=55,arq="fortaleza_previa.png");print(len(K),len(KI),len(W),len(A));sys.exit()
    salvar("Koda",K,PIVO,(0,.2,-78),{"Corpo":[((6.6,6.6,8.4),(0,5,.3))],"Cabeca":[((4.6,4.6,5),(0,8.2,-3.8))]})
    salvar("Iron",KI,PI,(135,.2,-70),{"Corpo":[((7.4,6.2,10),(0,4.8,.4))],"Cabeca":[((4.9,4.4,5),(0,6.8,-4.7))]})
    arena(0,-78,48);salvar_arena("Arena")
    fortaleza(135,-70,46);caminho((14,40),(118,4));caminho((122,0),(135,-15));salvar_arena("Fortaleza")
    json.dump({"ClassName":"Model","Children":[item(p,{"CanCollide":False,"CanTouch":False,"CanQuery":False,"Massless":True}) for p in W]},open("../src/mundo/Varinha.model.json","w"),ensure_ascii=False)
    print(len(K),len(KI),len(W))
