"""Os bichos das áreas de caça. Frente = -Z, chão em y = 0. Uso: python3 bichos.py  (gera tudo)
Cada bicho tem grupos com uma junta; o cliente anima pelo nome: Corpo, Cabeca, Tampa, Perna*, Braco*, Asa*, Cauda*, Giro*."""
import sys,json,os,math,numpy as np
from modelos import P,eul,alinhar,un,mix
import escultor as ES
class B:
    def __init__(s,nome,**piv): s.nome=nome;s.piv=piv;s.L=[];s.K=[];s.g='Corpo';s.alvo={}
    def p(s,f,t,pos,cor,rot=None,mat='SmoothPlastic',n='Forma',tr=0.): s.L.append(P(s.g,f,t,pos,rot,cor,mat,tr,n));return s
    def e(s,t,pos,cor,rot=None,n='Forma',mat='SmoothPlastic'): return s.p('Elip',t,pos,cor,rot,mat,n)
    def b(s,t,pos,cor,rot=None,mat='SmoothPlastic',n='Forma'): return s.p('Block',t,pos,cor,rot,mat,n)
    def luz(s,t,pos,cor,rot=None): return s.p('Elip',t,pos,cor,rot,'Neon','Olho')
    def v(s,a,b,d,cor,mat='SmoothPlastic'): a=np.array(a,float);b=np.array(b,float);return s.p('Cylinder',(np.linalg.norm(b-a)+d*.2,d,d),(a+b)/2,cor,alinhar([1,0,0],b-a),mat)
    def ve(s,a,b,d,cor): a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);return s.p('Elip',(d,d,L+d*.7),(a+b)/2,cor,alinhar([0,0,1],b-a))
    def m(s,base,T,N,larg,comp,cor,ponta=None,mat='SmoothPlastic',esp=.3): s.K.append(dict(g=s.g,base=np.array(base,float),T=un(T),N=un(N),larg=larg,comp=comp,esp=esp,cor=cor,ponta=ponta,mat=mat,fios=1));return s
    def anel(s,c,r,esp,cor,R=None,n=14,mat='Metal',arco=1.):
        R=np.eye(3) if R is None else R
        for k in range(int(n*arco)): a=2*math.pi*(k+.5)/n;s.b((esp,esp,2*math.pi*r/n*1.08),np.array(c,float)+R@np.array([r*math.cos(a),0,r*math.sin(a)]),cor,R@eul(0,-math.degrees(a),0),mat,'Borda')
        return s
    def olhos(s,x,y,z,t,cor,g=0): [s.luz((t,t*.8,t*.5),(e*x,y,z),cor,eul(0,0,e*g)) for e in(-1,1)];return s
PRETO=(26,22,30)
def chochin():
    s=B('Chochin',Corpo=(0,.4,0),Tampa=(0,5.9,0));pa,br=(214,74,48),(255,176,84)
    s.e((4.6,4.9,4.6),(0,3.3,0),pa)
    for y,r in((1.6,1.86),(2.4,2.2),(3.3,2.33),(4.2,2.2),(5,1.8)): s.p('Cylinder',(.16,r*2.03,r*2.03),(0,y,0),(120,34,30),eul(0,0,90),n='Borda')
    s.p('Cylinder',(.6,2.7,2.7),(0,.95,0),PRETO,eul(0,0,90));s.b((3.3,.9,.5),(0,2.55,-2.12),(48,14,18),eul(-6,0,0),n='Boca')
    for k in range(5): s.m((-1.25+.62*k,3.02,-2.3),(0,-1,0),(0,0,-1),.5,.62,(250,236,206))
    s.b((1.3,.3,3),(.2,2.2,-3.3),(236,96,110),eul(-24,6,0),n='Lingua');s.b((1.05,.26,1.6),(.45,1.5,-5.2),(236,96,110),eul(-52,8,0),n='Lingua')
    s.e((1.9,1.9,.7),(0,4.35,-1.85),(252,244,226),eul(18,0,0),n='Olho');s.luz((.8,1,.4),(0,4.3,-2.2),br);s.b((.32,.85,.2),(0,4.3,-2.42),PRETO,n='Pupila')
    s.g='Tampa';s.p('Cylinder',(.6,2.9,2.9),(0,5.75,0),PRETO,eul(0,0,90)).p('Cylinder',(.4,1.8,1.8),(0,6.2,0),(60,48,52),eul(0,0,90));s.anel((0,7,0),.9,.22,(206,160,84),eul(90,0,0),10)
    for k in range(5): a=k*1.257;s.m((math.cos(a)*.5,6.3,math.sin(a)*.5),(math.cos(a)*.3,1,math.sin(a)*.3),(math.cos(a),0,math.sin(a)),.7,1.5+.4*(k%2),(255,132,48),(255,226,130),'Neon')
    return s
def sapo():
    s=B('SapoSino',Corpo=(0,1.6,0),Cabeca=(0,3.2,-1.6),PernaTE=(-2.4,1.8,1.6),PernaTD=(2.4,1.8,1.6),PernaFE=(-1.9,1.8,-1.5),PernaFD=(1.9,1.8,-1.5));v,v2,am=(96,124,92),(70,96,80),(206,196,140);bz=(178,128,66)
    s.e((5.4,3.5,6),(0,2.5,.6),v).e((4,2.4,4),(0,3.5,1.2),v2).e((4.4,1.8,4.6),(0,1.4,.2),am)
    for k,(x,z,t) in enumerate(((-1.2,1.6,1),(1.1,.8,.8),(.2,2.6,.9),(-1.7,.1,.7),(1.8,2.1,.7))): s.e((t,.6,t),(x,4.45-.12*abs(x)-.1*abs(z-1),z),(128,150,96),n='Marca')
    s.g='Cabeca';s.e((4.8,2.6,3.6),(0,3.7,-2.3),v).e((4.3,.6,3),(0,2.85,-2.7),(46,34,40),n='Boca').e((4.2,1.1,3),(0,2.45,-2.5),am)
    for e in(-1,1): s.e((1.8,1.7,1.8),(e*1.55,5,-2.2),v);s.luz((1.15,1.1,.5),(e*1.62,5.1,-2.98),(255,206,90));s.b((.8,.2,.18),(e*1.62,5.08,-3.24),PRETO,n='Pupila');s.b((1.9,.45,1.2),(e*1.5,5.75,-2.5),v2,eul(14,0,-e*18))
    # o sino no lugar do papo
    s.p('Cylinder',(2.2,2.6,2.6),(0,1.55,-3.6),bz,eul(0,0,90)@eul(0,0,0),'Metal');s.p('Cylinder',(.5,3.3,3.3),(0,.55,-3.6),(206,154,84),eul(0,0,90),'Metal');s.p('Ball',(2.5,)*3,(0,2.6,-3.6),bz,None,'Metal');s.p('Ball',(.8,)*3,(0,.25,-3.6),(120,82,48),None,'Metal');s.luz((.5,1.1,.2),(0,1.7,-4.92),(255,206,120))
    for e,n in((-1,'E'),(1,'D')):
        s.g='PernaT'+n;s.ve((e*2.2,1.9,1.9),(e*3.7,2.5,.6),2,v).ve((e*3.7,2.4,.6),(e*3.1,.7,2.6),1.3,v2).e((1.6,.6,2.6),(e*3.6,.35,1.4),v)
        s.g='PernaF'+n;s.ve((e*1.9,1.9,-1.6),(e*2.7,.8,-2),1.2,v).e((1.5,.5,1.9),(e*2.8,.3,-2.6),v2)
    return s
def bule():
    s=B('BuleZangado',Corpo=(0,1.5,0),Tampa=(0,5.1,.9),Cabeca=(0,3.4,-2),PernaFE=(-1.3,1.6,-1.2),PernaFD=(1.3,1.6,-1.2),PernaTE=(-1.3,1.6,1.3),PernaTD=(1.3,1.6,1.3));c,az,ou=(236,238,236),(64,104,156),(208,164,84)
    s.e((5,4.3,5),(0,3.3,0),c)
    for y,r in((2.2,2.18),(4.5,2.1)): s.p('Cylinder',(.34,r*2,r*2),(0,y,0),az,eul(0,0,90),n='Borda')
    for k in range(9): a=k*.698+.35;abs(math.sin(a)+1)>.35 and s.e((.8,1,.4),(math.cos(a)*2.42,3.3,math.sin(a)*2.42),az,eul(0,90-math.degrees(a),0),n='Marca')
    s.anel((0,3.6,2.9),1.7,.55,az,eul(0,0,90),12,'SmoothPlastic',.99)
    for k,(x,y,r) in enumerate(((-1.7,3.9,30),(-1.35,3,-28),(1.6,2.6,24),(1.95,3.5,-20))): s.b((.14,1.5,.16),(x,y,-math.sqrt(max(.1,6.2-x*x-(y-3.3)**2))-.02),(255,136,52),eul(0,x*24,r),'Neon')
    s.olhos(.95,4.1,-2.28,.95,(255,186,70),0);[s.b((1.5,.5,.6),(e*1.02,4.72,-2.2),az,eul(16,0,e*-26)) for e in(-1,1)]
    s.g='Cabeca';s.ve((0,3,-2.1),(0,3.9,-3.9),1.5,c).ve((0,3.9,-3.8),(0,5,-4.7),1,c).p('Cylinder',(.4,1.35,1.35),(0,5.3,-4.95),ou,alinhar([1,0,0],[0,1.1,-.9]),'Metal');s.luz((.7,.7,.3),(0,5.5,-5.12),(255,150,70),alinhar([0,0,1],[0,1.1,-.9]))
    s.g='Tampa';s.e((3.6,1.4,3.6),(0,5.3,0),c).p('Cylinder',(.3,3.7,3.7),(0,5.15,0),ou,eul(0,0,90),'Metal').p('Ball',(1.1,)*3,(0,6.3,0),ou,None,'Metal')
    for n,x,z in(('PernaFE',-1,-1),('PernaFD',1,-1),('PernaTE',-1,1),('PernaTD',1,1)): s.g=n;s.ve((x*1.3,1.7,z*1.3),(x*1.8,.7,z*1.7),.9,az).e((1.2,.7,1.4),(x*1.85,.35,z*1.75-.2),ou,mat='Metal')
    return s
def musgorro():
    s=B('Musgorro',Corpo=(0,.3,0),PernaFE=(-.9,.8,0),PernaFD=(.9,.8,0));v,v2=(96,148,62),(134,186,76)
    s.e((4,3.7,3.9),(0,2.2,0),v).e((2.6,1.6,2.6),(-.5,3.5,.4),v2).e((1.8,1.6,1.8),(1.3,2.9,.9),(76,124,56));r=np.random.default_rng(4)
    for k in range(34):
        a=k*2.4;y=1-2*(k+.5)/38;q=math.sqrt(1-y*y);d=np.array([math.cos(a)*q,y,math.sin(a)*q])
        if d[2]<-.62 and abs(d[1])<.55: continue
        s.m(d*[1.85,1.75,1.8]+[0,2.2,0],d+[0,.35,0],[-d[2],.2,d[0]],1,1+.5*r.uniform(),v if k%3 else (70,112,52),v2)
    s.e((2.7,1.7,.8),(0,2.2,-1.62),(40,52,34),n='Orbita');s.olhos(.72,2.45,-2.02,.72,(226,255,130),0);s.b((1,.18,.2),(0,1.72,-2),(226,255,130),None,'Neon')
    for x,z,h in((-1,.6,1.1),(.5,1,1.5),(.2,-.5,.8)): s.v((x,3.7,z),(x*1.1,3.9+h,z),.3,(236,226,206)).e((1.1,.55,1.1),(x*1.1,4+h,z),(220,104,84),n='Olho')
    for e,n in((-1,'E'),(1,'D')): s.g='PernaF'+n;s.e((1.1,.8,1.5),(e*.95,.4,-.3),(110,84,60))
    return s
def javali():
    s=B('JavaliDePedra',Corpo=(0,3,0),Cabeca=(0,3.7,-2.7),PernaFE=(-1.6,2.6,-1.8),PernaFD=(1.6,2.6,-1.8),PernaTE=(-1.5,2.6,2.2),PernaTD=(1.5,2.6,2.2),Cauda=(0,3.9,3.6));p,p2,mu=(122,114,104),(92,86,82),(98,138,64)
    s.e((4.4,4.1,7),(0,3.7,.4),p).e((4.8,4.4,3.8),(0,4.1,-1.4),p2)
    for k in range(6): z=-2.4+k*1.05;[s.b((2.1,.7,1.5),(e*1.1,5.7-.13*(k-1.5)**2*.5,z),p2 if k%2 else (140,132,120),eul(8,e*10,-e*28),'Slate') for e in(-1,1)]
    for k in range(5): s.b((.5,1.3-.1*k,1),(0,6.5-.16*k,-2.1+k*1.1),(150,142,128),eul(-24,0,0),'Slate')
    s.e((2,.6,1.8),(-1.5,5.3,1.6),mu).e((1.5,.5,1.3),(1.6,5.4,-.2),mu)
    s.g='Cabeca';s.e((3.3,3.1,3.6),(0,3.7,-3.7),p).e((2.2,2,2.6),(0,3,-5.3),p2).p('Cylinder',(.6,1.7,1.7),(0,3,-6.6),(74,66,66),eul(0,90,0));[s.b((.4,.4,.2),(e*.38,3,-6.95),PRETO,n='Nariz') for e in(-1,1)]
    s.olhos(1.1,4.35,-5.05,.62,(255,160,60),14)
    for e in(-1,1): s.b((1.5,.6,1),(e*1.1,4.95,-4.7),p2,eul(16,0,-e*24),'Slate');s.m((e*1.3,5,-3.3),(e*.6,1,.2),(0,0,-1),1.2,1.5,p2,(140,120,108));q=[(e*.95,2.3,-5.9),(e*1.7,2.2,-6.8),(e*2,3.1,-7.4),(e*1.7,4.2,-7.5)];[s.ve(q[i],q[i+1],.75-.18*i,(236,226,204)) for i in range(3)]
    for n,x,z in(('PernaFE',-1,-1.8),('PernaFD',1,-1.8),('PernaTE',-1,2.2),('PernaTD',1,2.2)): s.g=n;s.ve((x*1.5,3,z),(x*1.6,1,z),1.5,p).b((1.3,.8,1.5),(x*1.6,.4,z-.1),(62,56,58),None,'Slate')
    s.g='Cauda';s.ve((0,4,3.7),(0,3.4,4.8),.45,p2).m((0,3.4,4.7),(0,-1,.5),(0,0,1),.8,1,(70,60,58))
    return s
def fungo():
    s=B('FungoAndarilho',Corpo=(0,1.4,0),Cabeca=(0,4.3,0),BracoE=(-1.3,3,0),BracoD=(1.3,3,0),PernaFE=(-.7,1.4,0),PernaFD=(.7,1.4,0));ta,ch=(228,216,196),(138,84,178)
    s.e((2.8,4,2.7),(0,2.7,0),ta).e((3,1.2,2.9),(0,1.5,0),(206,190,166));s.p('Cylinder',(.3,3.5,3.5),(0,3.7,0),(196,150,206),eul(0,0,90),n='Borda')
    s.olhos(.6,3.05,-1.32,.62,(150,255,190),0);s.e((.8,.5,.3),(0,2.35,-1.3),(60,40,60),n='Boca')
    s.g='Cabeca';s.e((7.4,3.4,7.4),(0,5.3,0),ch).e((6.6,.9,6.6),(0,4.35,0),(236,204,226),n='Forma').e((3.4,2,3.4),(.5,6.5,.3),mix(ch,(255,255,255),.12))
    for x,z,t in((-1.8,-2,1.4),(1.6,-1.5,1),(.2,1.8,1.5),(2.4,.9,.9),(-2.4,.8,1.1),(-.3,-2.9,.8)): s.luz((t,.7,t),(x,max(5.3+1.7*math.sqrt(max(0,1-(x*x+z*z)/13.7)),6.5+math.sqrt(max(0,1-((x-.5)**2+(z-.3)**2)/2.9)) if (x-.5)**2+(z-.3)**2<2.9 else 0)+.02,z),(190,255,210))
    for k in range(10): a=k*.628;s.m((math.cos(a)*3,4.3,math.sin(a)*3),(0,-1,0),(math.cos(a),0,math.sin(a)),.6,1.1+.4*(k%3),(206,170,220))
    for e,n in((-1,'E'),(1,'D')): s.g='Braco'+n;s.ve((e*1.3,3.1,0),(e*2.3,2,-.6),.7,ta).e((.9,.8,.9),(e*2.4,1.8,-.7),ta);s.g='PernaF'+n;s.ve((e*.7,1.5,0),(e*.9,.5,0),1,(206,190,166)).e((1.3,.6,1.7),(e*.95,.3,-.3),(150,120,100))
    return s
def caranguejo():
    s=B('CaranguejoAltar',Corpo=(0,2,0),BracoE=(-2.8,2.3,-1.6),BracoD=(2.8,2.3,-1.6),**{f'Perna{l}{i}{n}':(e*2.4,2,z) for i,(l,z) in enumerate((('F',-.4),('T',.8),('F',2))) for e,n in((-1,'E'),(1,'D'))});c,c2,pe,ve=(206,84,62),(236,140,96),(150,158,156),(190,58,46)
    s.e((6.4,2.8,5.2),(0,2.3,.3),c).e((5.4,1.3,4.4),(0,1.6,.2),c2)
    for k in range(7): s.e((.8,.5,.8),(-2.4+.8*k,3.3-.1*(k-3)**2*.3,-1.7),c2,n='Marca')
    for e in(-1,1): s.v((e*.9,2.9,-2.2),(e*1.1,4.1,-2.6),.35,c);s.luz((.8,.8,.7),(e*1.12,4.35,-2.7),(140,250,255));s.b((.2,.5,.2),(e*1.12,4.35,-3.05),PRETO,n='Pupila')
    s.b((4.4,1,3.6),(0,3.7,.8),pe,None,'Slate').b((3.5,.7,2.8),(0,4.5,.8),(174,182,178),None,'Slate')
    for x in(-1.2,1.2): s.b((.4,2.4,.4),(x,6,.8),ve,None,'Wood')
    s.b((3.6,.4,.5),(0,6.5,.8),ve,None,'Wood');s.b((4.6,.5,1.8),(0,7.35,.8),(60,72,84),None,'Slate');[s.b((2.6,.45,2.3),(e*1.25,7.8,.8),(74,88,102),eul(0,0,-e*24),'Slate') for e in(-1,1)];s.p('Ball',(1,)*3,(0,5.5,.8),(130,245,255),None,'Neon');s.e((1.4,.5,1.2),(-1.7,4.4,-.4),(110,160,100)).e((1,.9,1),(1.8,4.5,1.9),(255,170,150))
    for e,n in((-1,'E'),(1,'D')):
        s.g='Braco'+n;s.ve((e*2.6,2.3,-1.4),(e*4.1,2.7,-2.6),1.1,c).e((2,1.9,2.9),(e*4.1,2.9,-4),c).m((e*4.6,3.3,-5),(-e*.3,.1,-1),(0,1,0),1.3,2.3,c,c2,esp=.7).m((e*3.6,2.7,-5),(e*.25,-.1,-1),(0,1,0),1,1.9,c2,(255,214,180),esp=.6)
        for i,(l,z) in enumerate((('F',-.4),('T',.8),('F',2))): s.g=f'Perna{l}{i}{n}';s.ve((e*2.5,2.1,z),(e*4.4,2.9,z+.3*(i-1)),.7,c).ve((e*4.4,2.9,z+.3*(i-1)),(e*5.2,.3,z+.7*(i-1)),.5,c2)
    return s
def lume():
    s=B('LumeAbissal',Corpo=(0,3.2,0),Cabeca=(0,2.6,-1),Cauda=(0,3.3,2.6),AsaE=(-1.9,3,0),AsaD=(1.9,3,0));a,a2,l=(38,56,86),(58,92,122),(130,250,255)
    s.e((4.2,4.2,5.4),(0,3.4,0),a).e((3.4,2,4),(0,4.6,.3),a2)
    for k in range(5): s.m((0,5.2-.1*k,-1+k*.8),(0,1,.6),(1,0,0),.9,1.7-.18*k,a2,(110,190,200))
    s.e((3.6,1.7,1.8),(0,2.5,-2),(26,20,34),n='Orbita');s.olhos(1.35,4.3,-2,.9,(255,236,150),0)
    for k in range(6): s.m((-1.5+.6*k,3.3,-2.6),(0,-1,-.1),(0,0,-1),.42,1.1 if k in(0,5) else .8,(236,246,240))
    for k in range(4): [s.luz((.28,.28,.28),(e*(1.9-.05*k*k),3.2,-.6+k*.9),l) for e in(-1,1)]
    q=[(0,5.4,-1.2),(0,7.2,-2),(0,7.5,-3.6),(0,6.4,-4.7)];[s.v(q[i],q[i+1],.24,a2) for i in range(3)];s.p('Ball',(1.3,)*3,(0,6,-4.8),l,None,'Neon')
    s.g='Cabeca';s.e((3.9,1.4,3.6),(0,1.7,-1.4),a);[s.m((-1.4+.7*k,2.1,-2.9),(0,1,-.15),(0,0,-1),.42,.9,(236,246,240)) for k in range(5)]
    s.g='Cauda';s.e((1.6,2.2,2.4),(0,3.3,3),a);[s.m((0,3.4,3.8),(0,y,1),(1,0,0),1.5,2.6,a2,l,esp=.2) for y in(.8,-.7,.05)]
    for e,n in((-1,'E'),(1,'D')): s.g='Asa'+n;[s.m((e*1.8,3,-.2+.5*k),(e,-.1-.25*k,.6),(0,1,0),1.2,2.3-.3*k,a2,l,esp=.18) for k in range(3)]
    return s
def afogado():
    s=B('AfogadoDeConcha',Corpo=(0,3.2,0),Cabeca=(0,5.9,0),BracoE=(-1.7,5.1,0),BracoD=(1.7,5.1,0),PernaFE=(-.7,2.6,0),PernaFD=(.7,2.6,0));f,f2,co,l=(74,102,104),(112,136,124),(236,206,190),(110,240,255)
    s.e((3.2,3,2.1),(0,4.5,0),f).b((2.9,1.1,2),(0,3.1,0),(60,80,88),None,'Metal');[s.b((1.1,1.6,.4),(x,2.3,z),f2,eul(z*8,0,-x*6),'Metal') for x in(-1,0,1) for z in(-.95,.95)];s.b((1.7,2,.3),(0,4.6,-1.02),f2,eul(6,0,0),'Metal');s.luz((.7,.9,.3),(0,4.6,-1.2),l)
    for x,y,z,t in((-.9,5.4,-.9,.7),(1,3.9,-.95,.6),(-1.2,3.8,.8,.7),(.6,5.7,.8,.8)): s.e((t,t*.7,t),(x,y,z),co,n='Forma')
    s.g='Cabeca';s.e((2.1,2.3,2.2),(0,7,0),f).b((1.7,.45,.5),(0,6.95,-1),PRETO);s.olhos(.42,6.95,-1.24,.42,l,0);s.p('Cylinder',(.3,2.9,2.9),(0,7.3,.1),f2,eul(0,0,90)@eul(0,0,0),'Metal')
    for k in range(5): a=(k-2)*.5;s.m((math.sin(a)*.8,8,.2),(math.sin(a)*1.3,1,.2),(0,0,-1),.7,1.7-.25*abs(k-2),(240,130,120),(255,200,170))
    for e,n in((-1,'E'),(1,'D')):
        s.g='Braco'+n;s.e((2,1.7,2),(e*2.1,5.6,0),co);[s.b((.18,.3,1.7),(e*2.1+(k-1)*.5,6.35-.1*abs(k-1),0),(206,160,150),eul(0,0,-(k-1)*20),n='Borda') for k in range(3)];s.ve((e*2,5.1,0),(e*2.3,3.7,-.3),.95,(60,80,88)).ve((e*2.3,3.7,-.3),(e*2.3,2.9,-1.5),.8,f2)
        s.g='PernaF'+n;s.ve((e*.75,2.6,0),(e*.85,1.2,-.1),1.15,f).b((1.1,.7,1.7),(e*.85,.4,-.3),(60,80,88),None,'Metal')
    s.g='BracoD';s.v((2.3,3,-.4),(2.3,2.8,-6.4),.4,(120,86,62),'Wood').v((1.2,2.8,-6),(3.4,2.8,-6),.4,f2,'Metal');[s.m((2.3+e*1.1,2.8,-6),(e*.5,0,-1),(0,1,0),.9,1.4,f2,(190,220,214),esp=.4) for e in(-1,0,1)]
    return s
def bode():
    s=B('BodeTrovao',Corpo=(0,3.4,0),Cabeca=(0,5.2,-2.4),PernaFE=(-1.1,3.2,-1.5),PernaFD=(1.1,3.2,-1.5),PernaTE=(-1.1,3.2,1.9),PernaTD=(1.1,3.2,1.9),Cauda=(0,4.8,2.9));b,b2,cb,l=(222,224,232),(170,178,196),(196,112,62),(140,216,255);r=np.random.default_rng(2)
    s.e((3.1,3.2,5.6),(0,4.2,.2),b).e((3.3,3.3,2.6),(0,4.5,-1.3),b).ve((0,4.8,-1.8),(0,6,-2.9),1.9,b)
    for k in range(30): a=r.uniform(-1,1);z=r.uniform(-2.2,2.6);s.m((math.sin(a*1.4)*1.5,4.2-.2+math.cos(a*1.4)*1.1*(1 if k%2 else -.4),z),(a*.6,-1,.5),(math.sin(a*1.4),.4,0),1,1.5,b2 if k%3==0 else b,b2)
    s.g='Cabeca';s.e((1.8,2,2.6),(0,6.6,-3.5),b).e((1.2,1.2,1.6),(0,6.1,-4.6),b2).b((.7,.3,.3),(0,6.35,-5.35),(60,56,66),n='Nariz');s.olhos(.78,6.95,-4.25,.45,l,10)
    s.m((0,5.6,-4.4),(0,-1,.1),(0,0,-1),.9,2,b,b2)
    for e in(-1,1):
        s.m((e*.9,6.9,-3),(e,.1,.2),(0,1,0),.7,1.4,b2);pt=[np.array([e*(.6+1.15*math.sin(t)*.9+.32*t),7.4+1.5*math.sin(t*.95),-3.3+1.7*(1-math.cos(t))]) for t in np.linspace(0,3.9,8)]
        for i in range(7): s.ve(pt[i],pt[i+1],.95-.09*i,cb if i%2 else mix(cb,(40,20,20),.2));i%2 and s.luz((.5,.5,.5),pt[i]+[e*.3,.15,0],l)
    for n,x,z in(('PernaFE',-1,-1.5),('PernaFD',1,-1.5),('PernaTE',-1,1.9),('PernaTD',1,1.9)): s.g=n;s.ve((x*1.1,3.6,z),(x*1.15,1.9,z+.2),1.1,b).ve((x*1.15,1.9,z+.2),(x*1.15,.6,z),.62,b2).b((.75,.6,.95),(x*1.15,.3,z-.1),(52,48,58),None,'Slate')
    s.g='Cauda';s.m((0,4.8,2.8),(0,.6,1),(0,1,0),1,1.4,b,b2)
    return s
def golem():
    s=B('GolemDeCristal',Corpo=(0,3.6,0),Cabeca=(0,7.3,-.6),BracoE=(-2.8,6.7,0),BracoD=(2.8,6.7,0),PernaFE=(-1.2,2.8,0),PernaFD=(1.2,2.8,0));p,p2,c,c2=(104,108,128),(78,82,104),(140,220,255),(196,160,255);r=np.random.default_rng(8)
    s.b((4.6,3.6,3),(0,6,0),p,eul(6,0,0),'Slate').b((3.2,2.2,2.4),(0,3.8,0),p2,None,'Slate').b((5.2,1.2,3.2),(0,7.5,.2),p2,eul(8,0,0),'Slate');s.luz((1.9,2.2,1),(0,5.9,-1.5),(255,255,255));s.anel((0,5.9,-1.55),1.35,.35,(190,170,230),eul(90,0,0),10,'Slate')
    def cr(p0,d,h,cor): d=un(d);R=alinhar([0,1,0],d);p0=np.array(p0,float);s.b((h*.24,h*.8,h*.24),p0+d*h*.36,cor,R@eul(0,45,0),'Neon' if cor==c else 'SmoothPlastic');s.b((h*.15,h*.3,h*.15),p0+d*h*.86,(236,248,255),R@eul(0,45,0))
    for k in range(7): a=(k-3)*.42;cr((math.sin(a)*2.2,7.9,.9),(math.sin(a)*1.1,1,.5),r.uniform(1.8,3.4),c if k%2 else c2)
    s.g='Cabeca';s.b((2,1.7,1.9),(0,8.1,-1.1),p,eul(8,0,0),'Slate').b((2.2,.5,1.2),(0,8.7,-1.7),p2,eul(14,0,0),'Slate');s.olhos(.5,8.1,-2.12,.55,c,-12)
    for e,n in((-1,'E'),(1,'D')):
        s.g='Braco'+n;s.b((2.1,2.1,2.1),(e*3.2,7,0),p2,eul(0,0,e*14),'Slate').b((1.5,2.6,1.5),(e*3.7,5.1,-.1),p,eul(0,0,e*8),'Slate').b((2.5,3,2.5),(e*4,2.7,-.4),p2,eul(8,0,e*4),'Slate');cr((e*4,8,0),(e*.6,1,.2),2.2,c);cr((e*5.1,3.4,-.2),(e*1,.5,-.2),1.8,c2);cr((e*4,1.6,-1.6),(0,-.2,-1),1.4,c)
        s.g='PernaF'+n;s.b((1.7,2.2,1.9),(e*1.2,2,0),p,None,'Slate').b((2.2,1.1,2.6),(e*1.3,.55,-.3),p2,None,'Slate')
    return s
def corvo():
    s=B('CorvoDeTempestade',Corpo=(0,3.4,0),Cabeca=(0,4.6,-1.7),AsaE=(-1,4,-.2),AsaD=(1,4,-.2),Cauda=(0,3.4,1.9));p,p2,l=(34,38,56),(56,66,96),(150,222,255)
    s.e((2.5,2.7,4.4),(0,3.6,0),p).e((2.1,2,2),(0,3.5,-1),p2);[s.m((math.sin(k*1.3)*1,3-.05*k,-1.6+.35*k),(0,-1,.7),(0,0,-1),.9,1.1,p2,p) for k in range(8)]
    s.g='Cabeca';s.e((1.9,1.8,2.1),(0,5.2,-2.4),p);s.olhos(.72,5.4,-3.1,.5,l,10);s.m((0,5.2,-3.2),(0,-.12,-1),(0,1,0),1,1.9,(70,70,84),(40,40,52),esp=.6);s.m((0,4.9,-3.1),(0,-.25,-1),(0,-1,0),.8,1.2,(54,54,66),esp=.4);[s.m((x,5.9,-2),(x*.5,1,.8),(1,0,0),.6,1.5,p2,l) for x in(-.3,0,.3)]
    for e,n in((-1,'E'),(1,'D')):
        s.g='Asa'+n;s.ve((e*1,4.2,-.4),(e*3.6,5.1,-.7),.9,p).ve((e*3.6,5.1,-.7),(e*6,4.8,0),.65,p)
        for k in range(8): t=k/7;x=e*(1.6+4.8*t);s.m((x,4.4+.7*math.sin(t*2.6),-.2+.3*t),(e*(.1+.75*t),-.22,1),(0,1,0),1.15,2.3+.9*math.sin(t*2.8),p if k%2 else p2,l if k>4 else p2,esp=.16)
        s.luz((.4,.3,1.3),(e*4.6,5.2,-.8),l,eul(0,e*20,0))
    s.g='Cauda';[s.m((x*.4,3.4,1.8),(x*.35,-.05,1),(0,1,0),1,2.4-.3*abs(x),p,p2,esp=.18) for x in(-2,-1,0,1,2)]
    return s
def lobo():
    s=B('LoboDeTinta',Corpo=(0,3,0),Cabeca=(0,4.3,-2.4),PernaFE=(-.9,2.9,-1.6),PernaFD=(.9,2.9,-1.6),PernaTE=(-.9,2.9,1.9),PernaTD=(.9,2.9,1.9),Cauda=(0,3.9,2.8));t,t2,w,l=(20,20,30),(46,46,64),(226,224,232),(255,70,70)
    s.e((2.1,2.5,5.4),(0,3.6,.1),t).e((2.5,2.9,2.4),(0,3.8,-1.5),t).ve((0,4,-1.9),(0,4.9,-3),1.6,t)
    for k in range(14): z=-2.4+k*.4;s.m((0,4.8-.02*k,z),(.25*(-1)**k,.7,1),(1,0,0),1,1.6,t2,t)
    for k in range(9): s.m((math.sin(k*2.1)*.9,2.5,-1.8+.5*k),(0,-1,.15),(0,0,-1),.6,1+.5*(k%3),t,t2)
    for e in(-1,1): s.b((.12,.35,2.6),(e*1.06,3.9,.3),w,eul(0,e*4,18*e),n='Borda').b((.12,.3,1.6),(e*1.12,3.2,.6),w,eul(0,e*4,-14*e),n='Borda')
    s.g='Cabeca';s.e((1.9,1.8,2.2),(0,5,-3.3),t).e((1.1,1,2),(0,4.6,-4.7),t2).b((.5,.35,.3),(0,4.85,-5.7),PRETO,n='Nariz').e((.9,.4,1.7),(0,4.05,-4.4),t);s.olhos(.55,5.3,-4.15,.5,l,18);[s.m((e*.36,4.4,-5.2),(0,-1,0),(0,0,-1),.24,.55,w) for e in(-1,1)]
    for e in(-1,1): s.m((e*.6,5.7,-3),(e*.35,1,.25),(0,0,-1),.9,1.6,t,t2,esp=.3);s.b((.1,.25,1.2),(e*.9,4.9,-3.4),w,eul(0,0,20*e),n='Borda')
    for n,x,z in(('PernaFE',-1,-1.6),('PernaFD',1,-1.6),('PernaTE',-1,1.9),('PernaTD',1,1.9)): s.g=n;d=.5 if z>0 else 0;s.ve((x*.85,3.4,z),(x*.95,1.8,z+d),1.05,t).ve((x*.95,1.8,z+d),(x*.95,.5,z-.1),.6,t).e((.8,.5,1.2),(x*.95,.25,z-.35),t2)
    s.g='Cauda';s.ve((0,4,2.7),(0,4.4,4),.9,t);[s.m((0,4.4,3.7+.2*k),(.25*(k-1.5),.35,1),(0,1,0),1.1,2.2,t,t2) for k in range(4)]
    return s
def devora():
    s=B('DevoraSopro',Corpo=(0,3.6,0),Cabeca=(0,2.6,-.6),**{f'Cauda{i}':(math.sin(i*1.257)*1.2,2,math.cos(i*1.257)*1.1+.3) for i in range(5)});c,c2,rx,l=(44,28,62),(84,50,112),ROXO_,(226,150,255)
    s.e((4.8,4.3,4.6),(0,4,.2),c).e((3.4,2,3.2),(0,5.5,.5),c2);s.e((3.7,2.4,1.8),(0,3.3,-1.7),(18,10,24),n='Orbita');s.luz((2.4,1.5,.8),(0,3.1,-1.9),rx)
    for k in range(7): a=(k-3)*.42;s.m((math.sin(a)*1.75,4.25+.12*math.cos(a),-2.1),(0,-1,-.1),(0,0,-1),.55,1.1+.3*(k%2),(236,220,246))
    for x,y,t in((-1.2,5.3,.7),(0,5.75,.95),(1.2,5.3,.7),(-.6,6.4,.4),(.7,6.4,.4)): s.luz((t,t,.45),(x,y,-1.62+.5*(y-5.3)),l);s.b((.14,t*.75,.16),(x,y,-1.88+.5*(y-5.3)),PRETO,n='Pupila')
    for k in range(6): a=k*1.05;d=un([math.cos(a),.75,math.sin(a)+.4]);s.b((.55,2.1,.55),np.array([0,4.4,.3])+d*2.6,rx if k%2 else (36,18,48),alinhar([0,1,0],d)@eul(0,45,0),'Neon' if k%2 else 'SmoothPlastic')
    s.g='Cabeca';s.e((3.4,1.1,2.6),(0,2.1,-1),c);[s.m((-1.3+.52*k,2.4,-2.1),(0,1,-.12),(0,0,-1),.5,1,(236,220,246)) for k in range(6)]
    for i in range(5): s.g=f'Cauda{i}';a=i*1.257;x,z=math.sin(a)*1.2,math.cos(a)*1.1+.3;s.ve((x,2.4,z),(x*1.4,1.1,z*1.4),.7,c2).ve((x*1.4,1.1,z*1.4),(x*1.1,-.2,z*1.8),.42,c).e((.5,.6,.5),(x*1.1,-.4,z*1.85),rx,n='Marca')
    return s
ROXO_=(176,72,255)
def escorpiao():
    s=B('EscorpiaoDeObsidiana',Corpo=(0,1.8,0),BracoE=(-1.6,1.9,-2),BracoD=(1.6,1.9,-2),Cauda=(0,2.3,2.6),**{f'Perna{l}{i}{n}':(e*1.5,1.8,z) for i,(l,z) in enumerate((('F',-1),('T',.1),('F',1.2),('T',2.2))) for e,n in((-1,'E'),(1,'D'))});o,o2,l=(30,26,40),(66,58,86),(255,122,48)
    s.e((3.4,1.2,5.4),(0,1.6,.2),l,mat='SmoothPlastic')
    for k in range(5): z=-2+k*1.1;w=3.9-.28*abs(k-1.4);s.b((w,1.1,1.25),(0,2.5+.1*(2-abs(k-2)),z),o if k%2 else o2,eul(7,0,0)).b((w*.5,.4,1),(0,3.15+.1*(2-abs(k-2)),z),o2 if k%2 else o,eul(7,0,0)).b((w*.96,.12,.14),(0,2.05,z+.58),l,None,'Neon')
    s.b((2.8,1.1,1.6),(0,2.3,-3),o,eul(-8,0,0));s.olhos(.55,2.75,-3.75,.5,l,0);[s.m((e*.45,1.9,-3.7),(e*.15,-.5,-1),(0,1,0),.5,.9,o2,l) for e in(-1,1)]
    for e,n in((-1,'E'),(1,'D')):
        s.g='Braco'+n;s.ve((e*1.4,2,-2.2),(e*3,2.1,-3),.85,o).ve((e*3,2.1,-3),(e*2.9,2.2,-4.6),.95,o2).b((1.7,1.3,2.2),(e*2.9,2.2,-5.4),o,eul(0,e*8,0));s.m((e*3.5,2.3,-6.2),(-e*.35,0,-1),(0,1,0),1.1,2.3,o2,l,esp=.6).m((e*2.3,2.2,-6.2),(e*.3,0,-1),(0,1,0),.9,1.9,o,l,esp=.5)
        for i,(l_,z) in enumerate((('F',-1),('T',.1),('F',1.2),('T',2.2))): s.g=f'Perna{l_}{i}{n}';k=z+.45*(i-1.5);s.ve((e*1.6,1.9,z),(e*3.1,2.9,k),.5,o2).ve((e*3.1,2.9,k),(e*4.2,.2,k+.2*(i-1.5)),.38,o)
    s.g='Cauda';q=[(0,2.5,2.7),(0,3.6,4.2),(0,5.4,4.9),(0,7.2,4.3),(0,8.2,2.8),(0,8,1.4)]
    for i in range(5): a,b=np.array(q[i]),np.array(q[i+1]);R=alinhar([0,0,1],b-a);d=np.linalg.norm(b-a);s.b((1.35-.13*i,1.25-.12*i,d*.92),(a+b)/2,o if i%2 else o2,R).b((.5,.14,.5),(a+b)/2+R@np.array([0,.66-.06*i,0]),l,R,'Neon')
    s.e((1.3,1.3,1.6),(0,7.9,1),o);s.m((0,7.8,.5),(0,-1,-.75),(0,.6,-1),.9,2.2,l,(255,226,150),'Neon',.6)
    return s
def sentinela():
    s=B('SentinelaDePapel',Corpo=(0,3.2,0),Cabeca=(0,6.4,0),BracoE=(-1.6,5.7,0),BracoD=(1.6,5.7,0),PernaFE=(-.7,2.7,0),PernaFD=(.7,2.7,0),Giro=(0,6.2,1.4));w,w2,v,ou=(250,248,240),(214,216,222),(204,62,52),(214,172,92);W=lambda t,p,c,R=None:s.p('Wedge',t,p,c,R)
    s.b((2.6,2.4,1.2),(0,5,0),w,eul(0,0,45)@eul(0,0,-45));s.b((2.3,2.3,.5),(0,5,-.75),w2,eul(0,0,45));W((2.2,1.6,1),(0,3.4,-.2),w,eul(180,0,0));s.b((1.15,1.15,.16),(0,5,-1.04),v,eul(0,0,45)).b((.5,.5,.2),(0,5,-1.1),(250,240,220),eul(0,0,45))
    for e in(-1,1): W((1.4,2.4,1.5),(e*.85,2.6,0),w if e>0 else w2,eul(0,0,180)@eul(0,e*90,0));s.b((.12,2.4,.9),(e*1.36,5,0),ou)
    s.g='Cabeca';s.b((1.5,1.6,1.3),(0,7.2,0),w,eul(0,45,0));W((1.8,1.1,1.8),(0,8.4,0),w2,eul(0,180,0));W((1.2,1.4,1),(0,8.4,.6),w);s.olhos(.4,7.2,-.98,.4,(255,206,110),14);[s.m((e*.7,8.1,.1),(e*1,1,.1),(0,0,-1),.8,1.9,w,v,esp=.12) for e in(-1,1)]
    for e,n in((-1,'E'),(1,'D')): s.g='Braco'+n;W((1.7,1.3,1.9),(e*2,6,0),w,eul(0,e*90,0));s.b((.8,2,.8),(e*2.1,4.6,-.1),w2,eul(0,45,e*6)).b((.7,.7,1.6),(e*2.2,3.6,-.8),w,eul(0,0,45));s.g='PernaF'+n;s.b((.95,1.6,.95),(e*.7,1.9,0),w,eul(0,45,0));W((1.2,1.2,2),(e*.75,.6,-.3),w2)
    s.g='BracoD';s.v((2.2,1.2,-1.6),(2.2,8.6,-1.6),.26,ou,'Metal');s.b((.12,2.2,1.3),(2.2,8.6,-2.1),w,eul(12,0,0)).b((.14,.9,.9),(2.2,8.5,-2.1),v,eul(45,0,0))
    s.g='Giro';[s.b((1.1,.08,1.1),(math.cos(a)*2.9,6.4,1.4+math.sin(a)*2.9),w if k%2 else v,eul(20,-math.degrees(a)+45,20)) for k,a in enumerate(np.arange(0,6.28,1.257))]
    return s
def leao():
    s=B('LeaoAstrolabio',Corpo=(0,3.4,0),Cabeca=(0,5,-2.4),PernaFE=(-1.3,3.2,-1.7),PernaFD=(1.3,3.2,-1.7),PernaTE=(-1.3,3.2,2.2),PernaTD=(1.3,3.2,2.2),Cauda=(0,4.4,3.3),Giro=(0,4.4,0),Giro2=(0,4.4,0));m,m2,ou,az=(240,234,220),(206,198,186),(222,178,92),(110,170,255)
    s.e((3.2,3.2,6),(0,4,.3),m).e((3.7,3.6,2.8),(0,4.4,-1.5),m)
    for k in range(4): s.b((1.8-.2*k,.35,1),(0,5.75-.06*k*k,-1+k*1.15),ou,eul(4*k,0,0),'Metal')
    s.p('Ball',(1.5,)*3,(0,5.8,.2),az,None,'Neon')
    s.g='Cabeca';s.e((2.5,2.4,2.4),(0,5.7,-3.4),m).e((1.6,1.2,1.7),(0,5.2,-4.6),m2).b((.8,.4,.4),(0,5.65,-5.3),(120,84,60),n='Nariz').e((1.3,.5,1.3),(0,4.6,-4.4),m);s.olhos(.68,6.05,-4.42,.5,az,14)
    for k in range(14): a=k*.4488;d=np.array([math.cos(a),math.sin(a),0]);s.m(np.array([0,5.6,-2.7])+d*1.2,d+[0,0,.35],(0,0,-1),1.15,2.5+.6*(k%2),ou,(255,236,170),'Metal',.3)
    s.anel((0,5.6,-2.95),1.75,.3,(176,130,66),eul(90,0,0),14)
    for n,x,z in(('PernaFE',-1,-1.7),('PernaFD',1,-1.7),('PernaTE',-1,2.2),('PernaTD',1,2.2)): s.g=n;s.ve((x*1.3,3.7,z),(x*1.35,1.7,z+.15),1.4,m).ve((x*1.35,1.7,z+.15),(x*1.35,.7,z),1,m2).e((1.4,.8,1.9),(x*1.35,.4,z-.35),m).p('Cylinder',(.35,1.3,1.3),(x*1.35,1.4,z+.1),ou,eul(0,0,90),'Metal')
    s.g='Cauda';s.ve((0,4.5,3.2),(0,5,4.9),.5,m2).ve((0,5,4.9),(0,6.4,5.6),.42,m2);s.anel((0,6.9,5.7),.6,.24,ou,eul(90,0,0),8);s.p('Ball',(.8,)*3,(0,6.9,5.7),az,None,'Neon')
    s.g='Giro';s.anel((0,4.4,0),4.5,.36,ou,eul(16,0,10),26);[s.p('Ball',(.8,)*3,np.array([0,4.4,0])+eul(16,0,10)@np.array([4.5*math.cos(a),0,4.5*math.sin(a)]),az,None,'Neon') for a in(0,2.1,4.2)]
    s.g='Giro2';s.anel((0,4.4,0),5.3,.26,(240,206,130),eul(-20,0,-14),28)
    return s
def mariposa():
    s=B('MariposaEspelho',Corpo=(0,3.6,0),AsaE=(-.4,4,0),AsaD=(.4,4,0));f,f2,e_,ou=(246,242,238),(214,206,222),(178,214,244),(222,186,110)
    s.e((1.5,1.5,1.8),(0,4,-.9),f).e((1.3,1.2,1.2),(0,4.2,-2),f).e((1.2,1.2,2.8),(0,3.7,.9),f2)
    for k in range(18): a=k*2.4;s.m((math.cos(a)*.6,4+math.sin(a)*.6,-1.4+.06*k),(math.cos(a),math.sin(a),.4),(0,0,-1),.6,.8,f,f2)
    for k in range(4): s.p('Cylinder',(.16,1.25-.12*k,1.25-.12*k),(0,3.7,.3+.5*k),ou,eul(0,90,0),n='Borda')
    s.olhos(.5,4.3,-2.4,.6,(120,190,255),0)
    for e in(-1,1): [s.m((e*.3+e*.18*k,4.7+.28*k,-2.3-.2*k),(e*.7,.6,-.5),(0,1,0),.35,1.1,ou,f,esp=.12) for k in range(3)]
    def asa(e,pts,h):
        """Painel de espelho: triângulos finos em volta do meio, com moldura dourada."""
        c=np.mean(pts,0)
        for a,b in zip(pts,pts[1:]+pts[:1]):
            a=np.array(a,float);b=np.array(b,float);m=(a+b)/2;d=c-m;q=(b-a);R=np.column_stack([un(q),un(np.cross(d,q)),un(np.cross(q,np.cross(d,q)))]);t=np.linalg.norm(q);L=abs(np.dot(d,R[:,2]));s.b((t*.62,.12,L*.98),m+R[:,2]*np.sign(np.dot(d,R[:,2]))*L*.5,mix(e_,(255,255,255),h),R,'SmoothPlastic','Borda');s.v(a,b,.22,ou,'Metal')
        s.e((1.1,.3,1.1),c+[0,.05,0],(120,170,236),n='Olho')
    for e,n in((-1,'E'),(1,'D')): s.g='Asa'+n;asa(e,[(e*.5,4.1,-1),(e*3,5,-3.6),(e*5.8,5.6,-3.2),(e*5.6,5.4,-.8),(e*2.8,4.7,.4)],.25);asa(e,[(e*.5,4,.1),(e*3.2,4.7,.6),(e*4.4,4.9,2.6),(e*3.2,4.6,4),(e*1.3,4.2,2.4)],.5)
    return s
REG=dict(Aokiri=(chochin,sapo,bule),Shizume=(musgorro,javali,fungo),Mizukage=(caranguejo,lume,afogado),Raiko=(bode,golem,corvo),Kurai=(lobo,devora,escorpiao),Hikari=(sentinela,leao,mariposa))
def esculpir(s):
    al={g:(620 if g=='Corpo' else 420 if g=='Cabeca' else 150) for g in s.piv};al.update(s.alvo);return ES.esculpir(s.L,s.K,s.piv,alvo=al,k=.28,passo=.22,fios=1)
def simples(s):
    """As mesmas formas como peças comuns, para quando o Roblox não liberar as malhas. Mechas viram cunhas."""
    o=[]
    for p in s.L:
        if max(p.tam)<.35: continue
        o.append((p.g,p.forma,p.tam,p.pos-np.array(s.piv[p.g]),p.rot,p.cor,p.mat))
    for m in s.K[::2] if len(s.K)>14 else s.K:
        W=un(np.cross(m['T'],m['N']));N=un(np.cross(W,m['T']));o.append((m['g'],'Wedge',np.array([m['larg']*.7,m['comp'],max(.25,m['esp'])]),m['base']+m['T']*m['comp']/2-np.array(s.piv[m['g']]),np.column_stack([np.cross(m['T'],N),m['T'],N]),m['cor'],m['mat']))
    return o
def gravar():
    f=lambda v,n=2:', '.join('%g'%round(float(x),n) for x in v);out=['--!strict','-- Gerado por ferramentas/bichos.py. Não editar à mão.','-- Juntas de cada bicho e a versão de peças, usada quando as malhas não carregam.','export type Peca = { string | { number } }','export type Molde = { arquivo: string, juntas: { [string]: { number } }, pecas: { Peca } }','local M: { [string]: Molde } = {}'];r={}
    for reg,fs in REG.items():
        tudo={}
        for fn in fs:
            s=fn();m=esculpir(s);r[s.nome]=(s,m)
            for n,x in m.items(): tudo[f'{s.nome}-{n}']=x
            out.append('M.%s = {\n\tarquivo = "Bichos%s",\n\tjuntas = { %s },\n\tpecas = {'%(s.nome,reg,', '.join(f'{g} = {{ {f(v)} }}' for g,v in s.piv.items())))
            for g,fo,t,p,R,c,mat in simples(s): out.append('\t\t{ "%s", "%s", "%s", { %s, %s, %s, %s } },'%(g,fo,mat,f(t),f(p),f(R.flatten(),3),f([int(v) for v in c],0)))
            out.append('\t},\n}')
        print(reg,'triângulos',ES.gravar('Bichos'+reg,tudo),{fn().nome:sum(len(v[1]) for v in r[fn().nome][1].values()) for fn in fs},os.path.getsize(f'../src/malhas/Bichos{reg}.luau'))
    out.append('return M');open('../src/shared/MoldesDosBichos.luau','w').write('\n'.join(out)+'\n');return r
if __name__=='__main__': gravar()
