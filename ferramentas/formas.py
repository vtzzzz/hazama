"""Formas 3D dos efeitos. Cada uma é uma malha simples, de uma cor por camada, para ler bem de longe."""
import numpy as np, math
from escultor import *
from modelos import eul
BRA=(255,255,255)
def I(): return np.eye(3)
def chama(semente,alt=1.,larg=.42,n=7,m=11,torce=.5,linguas=3):
    """Labareda: base larga, cintura, pontas que se separam. Altura 1, base em y=0."""
    r=np.random.default_rng(semente);M=Malha()
    for q in range(linguas):
        a0=2*math.pi*q/linguas+r.uniform(-.4,.4);fora=0 if q==0 else .3*larg/.42;h=alt*(1 if q==0 else r.uniform(.5,.78));f1,f2=r.uniform(0,6.28,2);pts=[];ra=[]
        for i in range(m):
            t=i/(m-1);b=.13*h*math.sin(t*4.2+f1)*t;pts.append((math.cos(a0)*fora*(1-t*.3)+b,h*t-.02,math.sin(a0)*fora*(1-t*.3)+.1*h*math.sin(t*3.6+f2)*t));ra.append(max(.004,larg*(1 if q==0 else .62)*(.62+.6*math.sin(min(1,t*2.4)*math.pi/2+.0)-.25*t)*(1-t)**.85*.72))
        M.add(*tubo(pts,ra,BRA,n))
    return M.fim()
def fita_hel(raio,alto,voltas,larg,esp=.12,n=46,fase=0.,incl=.5):
    """Lâmina que sobe em espiral: o corpo do redemoinho."""
    M=Malha();V=[];F=[]
    for i in range(n):
        t=i/(n-1);a=fase+2*math.pi*voltas*t;r=raio(t);d=np.array([math.cos(a),0,math.sin(a)]);c=d*r+np.array([0,alto*t,0]);w=larg*math.sin(math.pi*min(1,t*1.02+.02))**.6*(.55+.75*t);up=np.array([0,1,0])*.8+d*incl;up=un(up);e=esp*(w/larg+.05)
        V+=[c-up*w/2,c+d*e,c+up*w/2,c-d*e*.6]
    for i in range(n-1):
        a,b=4*i,4*i+4
        for j in range(4): k=(j+1)%4;F+=[(a+j,b+j,a+k),(a+k,b+j,b+k)]
    V=np.array(V);F=np.array(F);return V,F,np.array(BRA,float)
def pena(comp,larg,esp=.05,dobra=.18,n=9):
    V=[];F=[]
    for i in range(n):
        t=i/(n-1);w=larg*(math.sin(math.pi*min(1,(t*.92+.08))**.75))**.8*.5+.004;y=comp*t;z=-dobra*comp*t*t
        V+=[(-w,y,z),(0,y,z+esp*(1-t*.6)),(w,y,z),(0,y,z-esp*.5)]
    for i in range(n-1):
        a,b=4*i,4*i+4
        for j in range(4): k=(j+1)%4;F+=[(a+j,a+k,b+j),(a+k,b+k,b+j)]
    return np.array(V,float),np.array(F),np.array(BRA,float)
def poe(M,g,R=None,p=(0,0,0),cor=None):
    V,F,C=g;M.add((V if R is None else V@np.array(R).T)+np.array(p,float),F,C if cor is None else cor)
def asa(camadas):
    """Asa aberta para +X, em camadas de penas. Raiz na origem, abre no plano XY, penas para baixo/fora."""
    M=Malha()
    for q,(n,c0,c1,l,ini,fim,z) in enumerate(camadas):
        for i in range(n):
            t=i/(n-1);osso=np.array([3.1*t**.85,1.5*math.sin(t*2.2)+.3*t,-.35*t*t]);a=ini+(fim-ini)*t;R=eul(0,0,-a);R=R@eul(-6-8*t,0,0);poe(M,pena(c0+(c1-c0)*math.sin(min(1,t*1.15)*math.pi/2),l*(1-.2*t),.06,.1),R,osso+np.array([0,0,z]))
    if camadas[0][0]>9:
        pts=[(3.1*t**.85,1.5*math.sin(t*2.2)+.3*t,-.35*t*t) for t in np.linspace(0,1,12)];M.add(*tubo(pts,[.26*(1-.75*t) for t in np.linspace(0,1,12)],BRA,7))
    return M.fim()
def esc(r,det=3):
    import trimesh;m=trimesh.creation.icosphere(det,r);return np.array(m.vertices),np.array(m.faces)
def ruido(V,f,s):
    r=np.random.default_rng(s);o=np.zeros(len(V))
    for k in range(4): d=r.normal(size=3);d/=np.linalg.norm(d);o+=np.sin(V@d*f*(1+k*.45)+r.uniform(0,6.28))/(1+k*.4)
    return o/2.6
def bola_viva(semente,forca=.16,det=3,f=5.):
    V,F=esc(.5,det);o=ruido(V,f,semente);V=V*(1+forca*o)[:,None];return V,F,np.array(BRA,float)
def nuvem():
    r=np.random.default_rng(8);E=[];
    for i in range(34):
        a=r.uniform(0,6.28);d=math.sqrt(r.uniform(0,1))*4.1;t=2.9-.32*d+r.uniform(-.3,.5);E.append(((math.cos(a)*d,r.uniform(-.2,.5)+(4.1-d)*.22,math.sin(a)*d),(t*1.35,t*.85,t*1.35),I(),(255,255,255)))
    V,F,C=fundir(E,.25,.24,4200,1.1);y=(V[:,1]-V[:,1].min())/np.ptp(V[:,1]);C=C*(.42+.58*y)[:,None];return V,F,C
def lanca():
    """Lança elétrica: ponta em -Z, 1 de comprimento por eixo; proporção final no código."""
    M=Malha();N=6;prof=[(3.6,.0),(2.2,.34),(1.55,.42),(1.2,.16),(.9,.12),(-1.4,.1),(-3.2,.06),(-3.6,0.004)]
    M.add(*tubo([(0,0,-z) for z,_ in prof],[max(.004,r) for _,r in prof],BRA,4,achata=.45));
    for s in(-1,1): M.add(*tubo([(s*.12,0,-1.0),(s*.75,0,-1.35),(s*.95,0,-2.1)],[.11,.13,.01],BRA,4));M.add(*tubo([(s*.1,0,.9),(s*.45,0,1.35),(s*.4,0,2.2)],[.07,.08,.01],BRA,4))
    return M.fim()
def coroa(n,alt,raio,sem,larg=.5,fora=.35):
    """Anel de labaredas."""
    r=np.random.default_rng(sem);M=Malha()
    for i in range(n):
        a=2*math.pi*(i+r.uniform(-.3,.3))/n;h=alt*(r.uniform(.75,1.1) if i%2 else r.uniform(.35,.65));d=np.array([math.cos(a),0,math.sin(a)]);tg=np.array([-math.sin(a),0,math.cos(a)]);b=r.uniform(-.5,.5);M.add(*tubo([d*raio+tg*b*h*.35*(t**2)+d*fora*h*t+np.array([0,h*t-.04,0]) for t in np.linspace(0,1,7)],[larg*(1-t)**1.15*(.55+.75*math.sin(min(1,t*3.2)*1.57))*.5+.003 for t in np.linspace(0,1,7)],BRA,5))
    return M.fim()
def onda():
    """Anel com seção em gota, para golpes no chão."""
    V=[];F=[];n=48;pr=[(.945,0),(.97,.07),(1.,.16),(.99,.02)]
    for i in range(n):
        a=2*math.pi*i/n
        for r,y in pr: V.append((math.cos(a)*r,y,math.sin(a)*r))
    for i in range(n):
        for j in range(4): a=i*4+j;b=i*4+(j+1)%4;c=((i+1)%n)*4+j;d=((i+1)%n)*4+(j+1)%4;F+=[(a,b,c),(b,d,c)]
    return np.array(V),np.array(F),np.array(BRA,float)
def pedra(s):
    V,F=esc(.5,1);V=V*(1+.22*ruido(V,4,s))[:,None]*np.array([1.,.8,.9]);return facetar(V,F,np.array(BRA,float))
def elo():
    """Elo de corrente em pé, 1 de altura."""
    n=18;pts=[];
    for i in range(n+1): a=2*math.pi*i/n;x,y=math.cos(a)*.27,math.sin(a)*.27;pts.append((x,y+(.2 if y>0 else -.2)*min(1,abs(y)/.1),0))
    return tubo(pts,[.085]*(n+1),BRA,6)
def caveira():
    E=[];o=(214,212,196);e=lambda t,p,c=o,r=None:E.append((p,t,I() if r is None else r,c))
    e((.86,.82,.96),(0,.1,.12));e((.74,.42,.42),(0,-.02,-.22));e((.5,.42,.4),(0,-.3,-.24));e((.44,.26,.42),(0,-.52,-.16));
    for s in(-1,1): e((.26,.2,.36),(s*.29,-.14,-.2));e((.3,.13,.16),(s*.19,.1,-.38),o,eul(0,0,-s*14));e((.1,.42,.26),(s*.2,-.38,-.04))
    cv=[((s*.18,-.06,-.42),(.25,.24,.34),eul(0,0,s*10),BRA) for s in(-1,1)]+[((0,-.24,-.46),(.1,.17,.2),I(),BRA),((0,-.415,-.36),(.4,.035,.3),I(),BRA)]+[((x,-.4,-.44),(.022,.13,.12),I(),BRA) for x in(-.13,-.065,0,.065,.13)]+[((s*.36,-.0,.02),(.05,.2,.26),I(),BRA) for s in(-1,1)]
    return fundir(E,.07,.028,3400,1.,cv,(26,24,30),.006)
def varinha():
    """Caveira no cabo, vértebras na empunhadura e madeira negra torcida. Aponta para -Z."""
    M=Malha();L=Malha();O=Malha();r=np.random.default_rng(5);osso=np.array((206,204,188.));esc_=np.array((92,98,88.))
    V,F,C=caveira();R=eul(64,0,0);z0=1.12;V=V@R.T*.74+np.array([0,.06,z0]);M.add(V,F,C)
    for s in(-1,1): O.add(*esfera((.1,.1,.1),R@np.array([s*.18,-.06,-.36])*.74+np.array([0,.06,z0]),I(),BRA))
    for i in range(7):
        z=.62-.2*i;q=1-.055*i;R2=eul(0,0,8*math.sin(i*1.7));E=[((0,0,0),(.3*q,.3*q,.24),I(),osso),((0,.17*q,.02),(.1,.2*q,.12),I(),osso)]+[((s*.16*q,.02,.01),(.2*q,.11,.12),I(),osso) for s in(-1,1)]
        V,F,C=fundir(E,.05,.022,260,1.);C=C*(.86+.14*r.random());M.add(V@R2.T+np.array([.018*math.sin(i*1.3),0,z]),F,C)
    M.add(*tubo([(0,0,.75),(0,0,-.75)],[.1,.12],esc_*.5,8))
    n=64;V=[];Cc=[];F=[];m=10
    for i in range(n):
        t=i/(n-1);z=-.66-4.2*t;c=np.array([.05*math.sin(t*9)+.03*math.sin(t*21),.045*math.cos(t*7.5),z]);ra=(.145*(1-t)**.75+.035)*(.55+.45*min(1,t*14))*(1+.13*math.sin(t*26)+.08*math.sin(t*47+1))+(.05*math.exp(-(t/.035)**2))
        for j in range(m): a=2*math.pi*j/m+t*8.5;k=1+.16*math.cos(3*(a-t*8.5)+t*17);V.append(c+np.array([math.cos(a),math.sin(a),0])*ra*k);Cc.append(np.array((36,33,38.))*(.65+.75*(k-.84)/.32)+np.array((8,11,20.))*(math.sin(a)>.5))
    for i in range(n-1):
        for j in range(m): a,b=i*m+j,i*m+(j+1)%m;F+=[(a,a+m,b),(b,a+m,b+m)]
    V=np.array(V);F=np.array(F);N=normais(V,F);F=F if (N*(V-np.array([0,0,1])*V[:,2:]))[:,:2].sum()>0 else F[:,::-1];M.add(V,F,np.array(Cc));M.add(*esfera((.07,.07,.12),V[-m:].mean(0),I(),(40,38,50)))
    for q in range(3): L.add(*tubo([V[int((.05+.1*q+i*.045)*(n-1))*m+(q*3+i//2)%m]*np.array([1.01,1.01,1]) for i in range(7)],[.004,.012,.016,.018,.016,.01,.003],BRA,4))
    for i in range(16): a=2*math.pi*i/16;M.add(*esfera((.07,.07,.09),(math.cos(a)*.15,math.sin(a)*.15,-.64),I(),(120,100,64)))
    return dict(corpo=(*M.fim(),'SmoothPlastic'),veios=(*L.fim(),'Neon'),olhos=(*O.fim(),'Neon'))
def tudo():
    N='Neon';d={}
    for i in range(4): d[f'chama{i+1}']=(*chama(20+i,linguas=3 if i<2 else 2),N)
    d['lingua']=(*chama(3,linguas=1,larg=.3),N)
    fu=lambda t:.22+.78*t**1.25
    for i in range(3):
        M=Malha()
        for k in range(2): M.add(*fita_hel(lambda t:fu(t)*(1-.16*i),1.,1.35+.25*i,.3-.05*i,.05,44,math.pi*k+i*1.1))
        d[f'funil{i+1}']=(*M.fim(),N)
    for i in range(3): d[f'bola{i+1}']=(*bola_viva(i+2,.12+.05*i),N)
    M=Malha();r=np.random.default_rng(6)
    for i in range(11):
        a=2*math.pi*i/11;q=np.array([math.cos(a),math.sin(a),0]);h=r.uniform(.9,1.7) if i%2 else r.uniform(1.6,2.4);f=r.uniform(0,6);M.add(*tubo([q*(.42*(1-t)**.7+.04)+np.array([.1*math.sin(t*6+f)*t,.1*math.cos(t*5+f)*t,h*t-.2]) for t in np.linspace(0,1,8)],[.2*(1-t)**.8*(.6+.6*math.sin(min(1,t*3)*1.57))+.004 for t in np.linspace(0,1,8)],BRA,5))
    d['cauda']=(*M.fim(),N)
    d['asa1']=(*asa([(12,2.0,4.3,.95,150,38,.0)]),N);d['asa2']=(*asa([(9,1.5,2.9,.85,140,44,.12)]),N);d['asa3']=(*asa([(8,.9,1.5,.7,130,50,.22)]),N)
    for q in(1,2,3): V,F,C,m=d[f'asa{q}'];d[f'asaE{q}']=(V*np.array([-1,1,1]),F[:,::-1],C,m)
    d['nuvem']=(*nuvem(),'SmoothPlastic');d['lanca']=(*lanca(),N);d['coroa1']=(*coroa(26,1.,1.,1,.34,.3),N);d['coroa2']=(*coroa(22,.8,.96,2,.27,.24),N);d['onda']=(*onda(),N);d['pedra']=(*pedra(3),'Slate');d['elo']=(*elo(),'SmoothPlastic')
    M=Malha()
    for i in range(9): R=eul(0,40*i,0);poe(M,pena(1.,.42,.05,.3),R@eul(62,0,0),R@np.array([0,0,.12]))
    d['flor']=(*M.fim(),N)
    # cabeça da fênix: bico, crista
    E=[((0,0,0),(.78,.72,.98),I(),BRA),((0,-.05,-.45),(.42,.36,.8),I(),BRA),((0,-.75,.38),(.52,1.7,.6),eul(-26,0,0),BRA),((0,-1.7,.75),(1.15,1.5,1.1),eul(-16,0,0),BRA)];M=Malha();M.add(*fundir([(a,b,c,BRA) for a,b,c,_ in E],.2,.07,900,0));M.add(*tubo([(0,-.02,-.75),(0,-.08,-1.2),(0,-.32,-1.45)],[.2,.13,.01],BRA,6))
    for k in range(5):
        for lado in(-1,0,1): M.add(*mecha((lado*.12,.28-.1*k,.05+.14*k),(lado*(.35+.06*k),1.15-.24*k,.8),(lado*.4+.01,.1,-1.),.36,2.0-.14*k-abs(lado)*.35,.1,BRA,None,.12,3))
    d['fenix']=(*M.fim(),N)
    return {k:(V,F,np.full((len(V),3),255.) if np.ndim(C)==1 or m==N else C,m) for k,(V,F,C,m) in d.items()}
