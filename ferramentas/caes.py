from detalhe import *
import detalhe as D
NEV=(150,232,226);NEVC=(205,246,242);CL=(255,247,232);BG=(236,206,168);CZ=(214,190,166);TER=(214,172,128);CARV=(58,52,54);ROSA=(222,158,150)
def patas(PIV,cor,dedo,garra,larg,alt,comp,tufo,nev=True,mat="SmoothPlastic"):
    for n,(x,y,z) in PIV.items():
        if not n.startswith("Perna"): continue
        elip(n,(larg*1.32,alt*.95,comp*1.25),(x,alt*.5,z-.35),cor)
        for k in range(4):
            dx=(k-1.5)*larg*.29;elip(n,(larg*.36,alt*.66,larg*.62),(x+dx,alt*.36,z-.35-comp*.52+abs(k-1.5)*.1),dedo,nome="Dedo");tri(n,(x+dx,alt*.36,z-.35-comp*.52-larg*.22),(0,-.25,-1),(0,1,0),larg*.15,.42,.16,garra,"SmoothPlastic",nome="Garra")
def olhos(h,x,y,z,iris,mold,t=1.,giro=20):
    for s in(-1,1):
        p=np.array(h)+[s*x,y,z];elip("Cabeca",(1.12*t,.82*t,.5),p,(26,28,38),eul(0,-s*giro,s*13),nome="Orbita");elip("Cabeca",(.8*t,.6*t,.42),p+[s*.02,-.01,-.13],mix(iris,(10,40,60),.35),eul(0,-s*giro,s*13),"Neon",nome="Olho")
        elip("Cabeca",(.5*t,.46*t,.36),p+[s*.0,-.03,-.19],iris,eul(0,-s*giro,0),"Neon",nome="Olho");elip("Cabeca",(.2*t,.44*t,.3),p+[0,-.02,-.25],(12,20,28),eul(0,-s*giro,0),nome="Pupila");elip("Cabeca",(.15*t,.15*t,.2),p+[-.13*t,.13*t,-.33],(255,255,255),mat="Neon",nome="Brilho")
        bloco("Cabeca",(1.32*t,.24*t,.5),p+[s*.03,.42*t,-.06],mold,eul(8,-s*giro,s*17),nome="Palpebra")
def olhos_vivos(h,x,y,z,iris,pelo,t=1.,giro=20,lagrima=None,bravo=12):
    """Olho escuro e brilhante, como o do cachorro, com um aro de luz em volta da pupila."""
    for s in(-1,1):
        p=np.array(h)+[s*x,y,z];r=eul(0,-s*giro,s*8)
        elip("Cabeca",(1.0*t,.9*t,.5),p,(38,28,28),r,nome="Orbita");elip("Cabeca",(.8*t,.74*t,.46),p+[0,0,-.09],iris,r,"Neon",nome="Olho");elip("Cabeca",(.69*t,.66*t,.45),p+[0,0,-.14],(22,18,24),r,nome="Pupila")
        elip("Cabeca",(.2*t,.2*t,.2),p+[-.12*t,.15*t,-.34],(255,255,255),mat="Neon",nome="Brilho");elip("Cabeca",(.1*t,.1*t,.12),p+[.13*t,-.1*t,-.35],(235,250,255),mat="Neon",nome="Brilho")
        bloco("Cabeca",(1.16*t,.2*t,.46),p+[s*.03,.46*t,-.04],pelo,eul(8,-s*giro,s*bravo),nome="Palpebra")
        if lagrima: tri("Cabeca",p+np.array([-s*.26*t,-.3*t,-.1]),(-s*.25,-1,-.25),(0,.2,-1),.34*t,.62*t,.12,lagrima,nome="Marca")
def orelha(g,b,dir,larg,alt,esp,fora,dentro,pelo=None):
    """Orelha em pé: concha por fora, rosa por dentro e pelinho na base."""
    b=np.array(b,float);d=un(dir);n=(0,.08,-1);tri(g,b,d,n,larg,alt,esp,fora,nome="Orelha");tri(g,b+d*alt*.1+np.array([0,0,-esp*.42]),d,n,larg*.62,alt*.72,esp*.5,dentro,nome="Orelha")
    if pelo:
        for k in(-1,0,1): tri(g,b+np.array([k*larg*.2,.02,-esp*.72]),d+np.array([k*.12,0,-.1]),n,larg*.2,alt*(.36-.06*abs(k)),esp*.3,pelo)
def focinho(h,w,cor,nariz,z=-1.7,y=-.5,k=1.):
    h=np.array(h)
    elip("Cabeca",(w*1.05,1.15*k,2.2*k),h+[0,y+.12,z],cor);
    for s in(-1,1): elip("Cabeca",(w*.62,.95*k,1.25*k),h+[s*w*.25,y-.22*k,z-.55*k],mix(cor,(255,255,255),.4),nome="Focinho");[elip("Cabeca",(.09,.09,.09),h+[s*(w*.32+.14*i),y-.2*k-.16*(i%2),z-1.12*k+.05*i],(90,80,84),nome="Ponto") for i in range(3)]
    elip("Cabeca",(w*.62,.5*k,1.3*k),h+[0,y-.66*k,z-.3*k],mix(cor,(190,150,140),.25),nome="Queixo");elip("Cabeca",(w*.4,.42*k,.5*k),h+[0,y+.28*k,z-1.05*k],nariz,nome="Nariz");elip("Cabeca",(w*.14,.1,.1),h+[-w*.07,y+.4*k,z-1.25*k],(150,150,160),nome="Brilho")
    bloco("Cabeca",(.09,.42*k,.1),h+[0,y-.1*k,z-1.17*k],(70,52,58),eul(-8,0,0),nome="Boca")
    for s in(-1,1): bloco("Cabeca",(w*.34,.08,.09),h+[s*w*.17,y-.42*k,z-1.12*k],(70,52,58),eul(0,-s*14,s*16),nome="Boca")
# ------------------------------------------------------------------ KODA
PK=dict(Corpo=(0,4.6,.6),Cabeca=(0,7.0,-2.2),Cauda=(0,6.6,3.6),PernaFE=(-1.6,3.7,-1.7),PernaFD=(1.6,3.7,-1.7),PernaTE=(-1.5,3.7,2.6),PernaTD=(1.5,3.7,2.6))
def koda():
    D.L.clear()
    elip("Corpo",(5.0,4.8,6.6),(0,4.7,1.5),BG);elip("Corpo",(6.4,6.6,5.4),(0,5.2,-1.2),mix(CL,BG,.4))
    cobrir("Corpo",(0,4.7,1.7),(2.55,2.45,3.3),7,1.35,1.95,.32,lambda d,t:mix(CL,mix(BG,TER,.35),min(1,t*1.2)),(0,-.5,1),.24,lambda d:d[2]>-.3,ponta=lambda d,t:mix(BG,CL,.6))
    # juba em duas camadas: por baixo mais quente, por cima quase branca
    cobrir("Corpo",(0,5.1,-1.2),(3.15,3.3,2.75),6,1.7,2.7,.34,lambda d,t:mix(TER,BG,t),lambda d:(d[0]*.3,-1,.3 if d[2]>0 else -.1),.42,lambda d:d[2]<.8,ponta=lambda d,t:NEV if d[1]<-.35 else CL)
    cobrir("Corpo",(0,5.35,-1.3),(3.35,3.4,2.85),8,1.45,2.3,.34,lambda d,t:mix((255,250,242),mix(BG,TER,.12),min(1,max(0,.15+abs(d[0])*.9+max(0,d[2])*.8))),lambda d:(d[0]*.3,-1,.3 if d[2]>0 else -.12),.3,lambda d:d[2]<.75,ponta=lambda d,t:mix((255,252,246),BG,.35*abs(d[0])),ini=-.8,fim=.82)
    # colar entalhado
    R=eul(-22,0,0)
    for i in range(22):
        a=2*math.pi*i/22;c=np.array([3.2*math.cos(a),0,2.95*math.sin(a)])
        if c[2]>1.4: continue
        q=np.array([0,5.5,-2.45])+R@c;r=R@eul(0,-math.degrees(a)+90,0);bloco("Corpo",(.98,1.05,.5),q,var((92,92,106),7),r,"Slate",nome="Colar");bloco("Corpo",(1.0,.16,.62),q+r@np.array([0,.5,0]),(150,148,160),r,"Slate",nome="Colar");bloco("Corpo",(1.0,.16,.62),q+r@np.array([0,-.5,0]),(150,148,160),r,"Slate",nome="Colar")
        for k in range(2): bloco("Corpo",(.34-.16*k,.34-.16*k,.66+.06*k),q,NEV if k==0 else (240,255,255),r@eul(0,0,45),"Neon",nome="Runa")
    for i,x in enumerate((-2.1,-1.25,-.42,.42,1.25,2.1)):
        y=3.35-(.5 if i in(2,3) else .2 if i in(1,4) else -.1);z=-5.62+abs(x)*.34;r=eul(-6,-x*8,x*-3)
        for k in range(3): elip("Corpo",(.26,.26,.26),(x,y+1.35-.3*k,z+.05),((178,52,44),(236,190,96),(178,52,44))[k],nome="Conta")
        bloco("Corpo",(.62,1.2,.18),(x,y-.1,z),(150,96,54),r,"Wood",nome="Amuleto");bloco("Corpo",(.72,.14,.24),(x,y+.5,z),(96,58,34),r,"Wood",nome="Amuleto");bloco("Corpo",(.3,.3,.06),(x,y+.05,z-.11),NEV,r@eul(0,0,45),"Neon",nome="Runa");bloco("Corpo",(.08,.5,.06),(x,y-.32,z-.1),NEV,r,"Neon",nome="Runa");tri("Corpo",(x,y-.68,z),(0,-1,0),(0,0,-1),.42,.75,.1,(196,60,50),"Fabric",nome="Franja")
    h=np.array([0,8.0,-3.6]);elip("Cabeca",(4.1,3.7,3.7),h,mix(CL,BG,.6))
    cobrir("Cabeca",h+[0,-.1,.25],(2.1,1.95,1.8),8,.92,1.45,.26,lambda d,t:mix((255,250,242),mix(BG,TER,.18),min(1,max(0,.35+t*.7))),lambda d:(d[0]*1.3,-.4 if d[1]<.35 else .25,.9),.3,lambda d:d[2]>-.45,ponta=lambda d,t:mix(CL,BG,.45*t),varia=4)
    for s in(-1,1):
        for k in range(7): mecha("Cabeca",h+np.array([s*(1.2+.1*k),.25-.27*k,-1.2+.14*k]),(s*.95,-.3-.17*k,.3),(s*.3,.25,-1),.85,1.5+.12*k,.28,mix((255,250,240),BG,.05*k),NEVC)
        orelha("Cabeca",h+np.array([s*1.2,1.1,-.5]),(s*.42,1,.06),1.75,2.0,.4,mix(CL,BG,.35),ROSA,CL)
        for k in range(4): mecha("Cabeca",h+np.array([s*(1.75-.36*k),1.15+.12*k,-.28]),(s*(.75-.2*k),.75,.25),(0,.2,-1),.6,1.1,.24,mix(CL,BG,.5),CL)
    olhos_vivos(h,.84,.3,-1.58,OLH,mix(BG,TER,.3),.86,18,(168,104,82));focinho(h,1.35,(255,251,244),(30,28,34),z=-1.75,y=-.42,k=.86)
    for i in(-2,-1,0,1,2): tri("Cabeca",h+np.array([i*.27,.95-abs(i)*.09,-1.6+abs(i)*.05]),(i*.3,1,.45),(0,.4,-1),.24,.85-.17*abs(i),.14,NEV,"Neon",nome="Runa")
    patas(PK,(255,248,236),(250,238,220),(70,64,70),1.4,1.2,1.9,None)
    for n,(x,y,z) in PK.items():
        if not n.startswith("Perna"): continue
        elip(n,(2.2,3.3,2.5 if z>0 else 2.2),(x,y-.5,z+.05),CL);cobrir(n,(x,y-.7,z+.05),(1.05,1.5,1.15),4,.95,1.5,.26,lambda d,t:mix(BG,CL,t),(0,-1,.2),.22,ponta=NEVC,ini=-.6,fim=.4);elip(n,(1.3,2.4,1.4),(x,1.7,z),mix(CL,BG,.3))
        for i in range(9): a=i*2*math.pi/9;mecha(n,(x+.72*math.cos(a),.8,z+.05+.78*math.sin(a)),(math.cos(a)*.7,.7,math.sin(a)*.7+.35),(-math.cos(a)*.6,.7,-math.sin(a)*.6),.62,1.35+.4*(i%2),.2,NEV,(235,255,255),"Neon",.15)
    for i in range(10):
        t=i/9;a=math.radians(-38+215*t);c=np.array([0,7.6+2.5*math.sin(a),3.8+2.0*math.cos(a)]);lk=1.35+1.25*math.sin(math.pi*min(1,.12+t*.82));cor=mix((255,250,242),CARV,min(1,max(0,(t-.42)/.38)));tr=0.
        elip("Cauda",(lk*1.5,lk*1.2,lk*1.2),c,cor,tr=tr);v=np.array([0,math.cos(a),-math.sin(a)]);u=np.array([0,math.sin(a),math.cos(a)])
        for j in range(10): b=2*math.pi*(j+(i%2)/2)/10;o=un(np.array([math.cos(b),0,0])+u*math.sin(b));mecha("Cauda",c+o*lk*.45,v*.95+o*.7,o,1.1,2.1,.3,var(cor,5),NEV if t>.8 and j%2 else mix(cor,(255,255,255),.25) if t<.5 else (34,30,34),"SmoothPlastic",tr)
    return fim()
OLH=(120,255,240)
# ------------------------------------------------------------------ KIRA
GEL=(120,198,255);GELC=(206,238,255);BR=(250,252,255);SOMB=(188,204,230);PRATA=(150,168,205)
PR=dict(Corpo=(0,4.9,.4),Cabeca=(0,7.6,-2.5),PernaFE=(-1.15,4.3,-1.7),PernaFD=(1.15,4.3,-1.7),PernaTE=(-1.15,4.3,2.7),PernaTD=(1.15,4.3,2.7))
CAUDAS=[(-80+20*k) for k in range(9)]
for k in range(9): PR[f"Cauda{k+1}"]=(math.sin(math.radians(CAUDAS[k]))*.7,5.6,3.7)
def lua(g,c,r,gros,prof,n):
    """Crescente de luz, com a abertura para cima e para o lado."""
    c=np.array(c,float)
    for k in range(n):
        t=(k+.5)/n;a=math.radians(75+300*t*.93);w=gros*math.sin(math.pi*t)**.75+.05
        bloco(g,(w,2*math.pi*r*.78/n*1.25,prof),c+np.array([(r-w/2)*math.cos(a),(r-w/2)*math.sin(a),0]),GELC if k%5 else (255,255,255),eul(0,0,math.degrees(a)),"Neon",nome="Lua")
def kira():
    D.L.clear()
    elip("Corpo",(3.9,4.1,3.9),(0,5.3,-1.3),BR);elip("Corpo",(3.2,3.2,5.2),(0,5.2,1.3),BR);elip("Corpo",(3.4,3.5,3.0),(0,5.1,2.7),BR);elip("Corpo",(2.5,3.6,2.5),(0,6.8,-2.1),BR,eul(28,0,0))
    cobrir("Corpo",(0,5.25,1.6),(1.72,1.72,2.95),8,.92,1.35,.16,lambda d,t:mix((226,222,216),BR,min(1,.3+t*1.2)),(0,-.35,1),.16,lambda d:d[2]>-.5,varia=3)
    cobrir("Corpo",(0,5.75,-1.75),(2.05,2.75,1.95),9,1.0,1.55,.18,lambda d,t:mix((228,224,218),BR,min(1,.35+t*1.1)),lambda d:(d[0]*.25,-1,.45 if d[2]>0 else -.12),.14,lambda d:d[2]<.85,varia=3)
    for k in range(9): mecha("Corpo",((k-4)*.33,5.4-abs(k-4)*.05,-3.55+abs(k-4)*.12),((k-4)*.12,-1,-.22),(0,.2,-1),.8,2.7-abs(k-4)*.24,.24,BR,GEL)
    # coleira azul-acinzentada com a medalha da lua
    for i in range(20):
        a=2*math.pi*i/20;q=np.array([0,6.9,-2.35])+eul(-34,0,0)@np.array([1.72*math.cos(a),0,1.72*math.sin(a)]);r=eul(-34,0,0)@eul(0,-math.degrees(a)+90,0);bloco("Corpo",(.62,.5,.26),q,(92,106,138),r,"Fabric",nome="Coleira");bloco("Corpo",(.62,.1,.3),q+r@np.array([0,.2,0]),(136,152,186),r,"Fabric",nome="Coleira")
    bloco("Corpo",(.5,.4,.34),(0,5.98,-3.72),(206,214,230),eul(-34,0,0),"Metal",nome="Fivela")
    lua("Corpo",(0,5.15,-3.98),.72,.44,.18,15)
    # marcas prateadas no ombro e na anca
    for s in(-1,1):
        for (z,y,rx) in((-1.2,5.9,2.02),(2.4,5.8,1.74)):
            for k in range(4): bloco("Corpo",(.12,.26,1.25-.24*k),(s*(rx+.12),y-.45*k,z+.1*k),PRATA if k%2 else GEL,eul(-28,0,s*8),"Neon" if k%2==0 else "Metal",nome="Marca")
    h=np.array([0,8.9,-3.4]);elip("Cabeca",(3.0,2.7,3.0),h,BR)
    cobrir("Cabeca",h+[0,0,.2],(1.62,1.45,1.5),8,.72,.95,.13,lambda d,t:mix((230,226,220),BR,min(1,.45+t)),lambda d:(d[0]*1.1,-.35 if d[1]<.3 else .2,1),.12,lambda d:d[2]>-.42,varia=3)
    for s in(-1,1):
        for k in range(5): mecha("Cabeca",h+np.array([s*(1.05+.08*k),-.05-.22*k,-.8+.16*k]),(s*.7,-.5-.2*k,.6),(s*.4,.2,-1),.6,1.1+.08*k,.18,mix(BR,SOMB,.05*k),GELC if k>2 else None)
        orelha("Cabeca",h+np.array([s*.95,.95,-.25]),(s*(.3 if s<0 else .22),1,.05),1.35,2.5,.34,BR,(226,160,164),(250,246,244))
        # máscara de husky e risco nos olhos
        tri("Cabeca",h+np.array([s*1.15,.12,-1.2]),(s*1,.32,.55),(s*.3,0,-1),.24,1.15,.14,GEL,"Neon",nome="Marca")
    olhos_vivos(h,.66,.16,-1.34,(110,200,255),(238,236,234),.72,22);focinho(h,1.12,BR,(26,26,30),z=-1.62,y=-.42,k=.82)
    bloco("Cabeca",(.32,.32,.12),h+[0,.92,-1.5],GELC,eul(-28,0,45),"Neon",nome="Joia");
    for i in(-1,1): tri("Cabeca",h+np.array([i*.2,1.1,-1.38]),(i*.5,1,.5),(0,.4,-1),.18,.7,.1,GEL,"Neon",nome="Marca")
    # lua crescente flutuando
    lua("Cabeca",h+[0,4.1,.4],1.75,1.0,.26,26)
    patas(PR,BR,(250,246,242),(120,150,196),.98,.95,1.45,None)
    for n,(x,y,z) in PR.items():
        if not n.startswith("Perna"): continue
        tr=z>0;elip(n,(1.55,2.9,2.1 if tr else 1.6),(x,y-.5,z),BR);cobrir(n,(x,y-.6,z),(.78,1.3,.95 if tr else .8),5,.68,1.05,.13,lambda d,t:mix((230,226,220),BR,t),(0,-1,.25),.1,ponta=None,ini=-.6,fim=.5,varia=3);elip(n,(.95,3.0,1.0),(x,1.95,z),BR)
        for k in range(2): bloco(n,(1.06,.16,1.1),(x,2.1-.42*k,z),PRATA if k else GEL,eul(0,0,8),"Neon" if k==0 else "Metal",nome="Marca")
        for i in range(6): a=i*math.pi/3;c=np.array([math.cos(a),0,math.sin(a)]);bloco(n,(.28,1.05+.35*(i%2),.28),np.array([x,.62,z-.1])+c*.72,GELC,alinhar([0,1,0],c*.7+np.array([0,1,0])),"Neon",.2,"Gelo")
    # nove caudas em leque
    for k in range(9):
        g=f"Cauda{k+1}";ang=math.radians(CAUDAS[k]);b=np.array(PR[g]);q=b.copy();lado=np.array([math.sin(ang),math.cos(ang),0]);n=9;d0=lado*.35+np.array([0,.1,1.0])
        for i in range(n):
            t=i/(n-1);v=un(d0*(1-t)+(lado*1.25+np.array([0,.12,.32]))*t+np.array([0,0,-.55])*max(0,t-.6)*1.6);lk=.62+1.02*math.sin(math.pi*min(1,.1+t*.86));p=q+v*1.2
            u=un(np.cross(v,[.2,.1,1.]));w=np.cross(v,u);cor=mix(BR,GEL,max(0,(t-.62)/.38)*.75);elip(g,(lk*1.35,lk*1.35,2.2),(q+p)/2,cor,alinhar([0,0,1],v))
            m=6
            for j in range(m): an=2*math.pi*(j+(i%2)/2)/m;o=u*math.cos(an)+w*math.sin(an);mecha(g,q+o*lk*.5,v+o*.38,o,1.1,2.35,.24,var(cor,3),GEL if t>.45 else GELC if t>.2 else None)
            q=p
        for j in range(6): an=j*math.pi/3;o=u*math.cos(an)+w*math.sin(an);bloco(g,(.42,2.0-.2*(j%2),.42),q+v*.8+o*.28,GELC if j%2 else GEL,alinhar([0,1,0],v+o*.35),"Neon",.12,"Gelo")
        # ponta de cristal: lâminas cruzadas que terminam em bico
        for o in(u,w): tri(g,q+v*.3,v,o,1.0,3.4,.5,(236,250,255),"Neon",.05)
    return fim()
# ------------------------------------------------------------------ IRON
AZ=(176,160,150);AZ2=(140,124,117);PEI=(236,228,218);CAN=(206,150,98);NAR=(150,100,104);BEI=(196,170,160);FE=(54,54,64);FE2=(88,88,100);BZ=(214,164,92);BRA=(255,132,44);BRC=(255,214,130)
def iron():
    M.AZUL,M.AZUL2,M.PEITO=AZ,AZ2,mix(AZ,PEI,.55);velho,PI=M.iron();D.L.clear()
    for p in velho:
        if p.nome=="Nariz": p.cor=NAR
        elif p.nome=="Olho": p.cor=(150,196,226)
        elif p.nome=="Orbita": p.cor=(70,48,50)
        elif p.nome=="Focinho": p.cor=BEI
        elif p.nome=="Beico": p.cor=mix(BEI,(204,160,156),.35)
        elif p.nome=="Mandibula": p.cor=mix(BEI,(196,138,134),.45)
        elif p.nome=="Canela": p.cor=CAN
        elif p.nome in("Pata","Dedo"): p.cor=PEI
        elif p.nome=="Orelha" and p.cor==(158,118,118): p.cor=(222,160,156)
    # reaproveita músculos, rosto e patas; refaz a armadura
    fora={"Placa","Friso","Rebite","Crista","Caneleira"}
    base=[p for p in velho if not(p.nome in fora and p.g in("Corpo","PernaFE","PernaFD","PernaTE","PernaTD"))]
    def placa(g,p,R,w,h,c,cor=FE,brilho=True):
        """Placa com moldura de bronze, chanfro e rebites."""
        p=np.array(p,float);bloco(g,(w*1.08,h,c*1.08),p-R@np.array([0,h*.3,0]),BZ,R,"Metal",nome="Moldura");bloco(g,(w,h,c),p,cor,R,"Metal",nome="Placa");bloco(g,(w*.74,h,c*.74),p+R@np.array([0,h*.32,0]),mix(cor,FE2,.6),R,"Metal",nome="Placa")
        for a in(-1,1):
            for b in(-1,1): bloco(g,(.2,.18,.2),p+R@np.array([a*w*.43,h*.6,b*c*.43]),BRC,R,"Metal",nome="Rebite")
        if brilho: bloco(g,(.3,.1,c*.42),p+R@np.array([0,h*.86,0]),BRA,R,"Neon",nome="Fenda");bloco(g,(.34,.12,.34),p+R@np.array([0,h*.88,0]),BRC,R@eul(0,45,0),"Neon",nome="Runa")
    # pelagem curta: facetas com brilho de borda
    for (c,r,f,n) in(((0,4.95,2.6),(2.62,2.2,3.15),lambda d:d[2]>-.3 and d[1]>-.6,8),((0,5.1,-1.4),(3.5,2.85,2.95),lambda d:d[2]>-.5 and -.5<d[1]<.75,7)):
        cobrir("Corpo",c,r,n,1.05,1.45,.16,lambda d,t:mix(AZ2,mix(AZ,PEI,.18),min(1,.15+t)),(0,-.35,1),.07,f,ponta=lambda d,t:mix(AZ,PEI,.22),varia=5)
    for sx in(-1,1): cobrir("Corpo",(sx*1.45,4.25,-2.95),(1.5,1.85,1.75),6,.8,1.15,.14,lambda d,t:mix(PEI,(255,252,246),t),(0,-1,.1),.06,lambda d,sx=sx:d[2]<.2 and d[0]*sx>-.35,ponta=mix(PEI,AZ,.12),varia=4)
    # ombreiras: cinco lâminas sobrepostas, com espigão
    for s in(-1,1):
        for k in range(5):
            an=12+k*21;R=eul(0,0,-s*an);p=np.array([s*3.35*math.sin(math.radians(an)),4.95+3.05*math.cos(math.radians(an)),-1.7]);placa("Corpo",p+R@np.array([0,.3+.05*(4-k),0]),R,1.62,.34,4.3-.42*k,mix(FE,FE2,.18*k),k in(1,2,3))
        for k in range(3): R=eul(0,0,-s*(24+20*k));p=np.array([s*3.35*math.sin(math.radians(24+20*k)),4.95+3.05*math.cos(math.radians(24+20*k)),-1.7]);d=R@np.array([0,1,0]);tri("Corpo",p+d*.5,d+np.array([s*.3,0,.35]),(0,0,-1),.85,1.7-.25*k,.55,FE2,"Metal",nome="Espigao");tri("Corpo",p+d*1.25,d+np.array([s*.3,0,.35]),(0,0,-1),.4,.95-.1*k,.6,BZ,"Metal",nome="Espigao")
    # dorso: telhas largas e crista dupla
    for k in range(9):
        z=-2.7+k*.88;y=8.05-.1*k-(.12*max(0,k-3));w=2.7-.15*k;placa("Corpo",(0,y,z),eul(9,0,0),w,.3,1.15,mix(FE,FE2,.5*(k%2)),k%2==0)
        for s in(-1,1): placa("Corpo",(s*(w*.5+.62-.03*k),y-.55,z+.08),eul(9,0,-s*42),1.35-.06*k,.28,1.1,mix(FE,FE2,.3+.3*(k%2)),False);tri("Corpo",(s*w*.3,y+.2,z),(s*.35,1,.75),(1,0,0),.72,1.25-.07*k,.24,BZ,"Metal",nome="Crista")
    # flancos com cota de escamas de ferro
    for s in(-1,1):
        for r in range(4):
            for c in range(6): z=.55+c*.72+(r%2)*.36;y=5.7-.62*r;x=2.62-.05*(c-1)**2*.6-.12*max(0,r-1);escama("Corpo",(s*(x+.05),y,z),(0,-1,.12),(s,.18,0),.98,1.15,.16,var(mix(FE,FE2,.2+.18*r),5),BZ,"Metal")
    for n,(x,y,z) in PI.items():
        if not n.startswith("Perna"): continue
        s=1 if x>0 else -1
        placa(n,(x+s*1.22,y-.4,z-.05),eul(0,0,-s*80),2.0,.28,1.9,FE);placa(n,(x,1.95,z-1.02),eul(-90,0,0),1.7,.28,1.7,FE)
        for k in range(3): bloco(n,(2.05,.3,2.1),(x,2.55-.62*k,z),FE2 if k%2 else FE,None,"Metal",nome="Caneleira");bloco(n,(2.12,.1,2.17),(x,2.38-.62*k,z),BZ,None,"Metal",nome="Moldura")
        elip(n,(1.2,2.2,1.3),(x-s*.75,y-.5,z-.35),CAN,nome="Pinta")
        for i in range(8): a=i*math.pi/4;mecha(n,(x+1.02*math.cos(a),.8,z-.15+1.1*math.sin(a)),(math.cos(a)*.55,1,math.sin(a)*.55),(-math.cos(a),.5,-math.sin(a)),.58,1.15+.5*(i%2),.18,BRA,BRC,"Neon",.15)
    # coleira com placas penduradas e corrente
    for i in range(11):
        a=math.radians(180+i*18);q=np.array([0,5.9,-3.0])+eul(-34,0,0)@np.array([2.85*math.cos(a),0,2.6*math.sin(a)]);r=eul(-34,0,0)@eul(0,-math.degrees(a)+90,0);bloco("Corpo",(.7,.7,.3),q,BZ,r@eul(0,0,45),"Metal",nome="Cravo");bloco("Corpo",(.4,.4,.42),q,BRA,r@eul(0,0,45),"Neon",nome="Runa")
    # rosto: bordas da testeira
    h=np.array([0,7.0,-4.5])
    for s in(-1,1): bloco("Cabeca",(.14,.42,2.2),h+[s*.74,1.56,-.35],BZ,eul(-10,0,0),"Metal",nome="Moldura");bloco("Cabeca",(.12,.4,1.25),h+[s*.52,1.1,-1.52],BZ,eul(-52,0,0),"Metal",nome="Moldura");tri("Cabeca",h+np.array([s*.42,1.7,-.2]),(s*.3,1,.6),(0,.3,-1),.5,1.0,.24,BZ,"Metal",nome="Crista")
    for s in(-1,1): cobrir("Cabeca",h+[s*1.62,-.7,.15],(.82,1.0,1.3),5,.55,.8,.1,lambda d,t:mix(CAN,AZ,min(1,t*1.3)),(0,-.3,1),.06,lambda d,s=s:d[0]*s>.1,ponta=lambda d,t:mix(CAN,AZ,.2+.6*t),varia=4)
    # rosto inteiro refeito a partir das fotos: cabeça larga e redonda, focinho curto e dentes de baixo para fora
    base=[p for p in base if p.g!="Cabeca" or p.nome in("Placa","Fenda","Rebite")]
    T=lambda t,p,c,r=None,n="Forma",m="SmoothPlastic":elip("Cabeca",t,h+p,c,r,m,nome=n)
    ROSC=(206,146,142);MAR=(250,242,222);BEIC=mix(AZ,BEI,.75)
    T((4.7,3.6,3.9),[0,.3,.25],AZ);T((4.1,3.5,3.4),[0,-.8,1.7],AZ2);T((3.2,1.6,2.4),[0,.75,-.75],mix(AZ,PEI,.1))
    for s in(-1,1):
        T((2.3,1.7,2.3),[s*1.0,.95,-.35],mix(AZ,PEI,.08));T((2.3,2.7,3.0),[s*1.55,-.6,-.15],mix(AZ,CAN,.35),eul(0,-s*14,s*10),"Bochecha");T((1.2,1.5,1.7),[s*1.78,-1.05,-.75],mix(AZ,CAN,.75),eul(0,-s*20,s*14),"Bochecha")
        T((1.8,1.55,2.0),[s*.74,-.78,-1.95],BEIC,eul(6,-s*10,s*14),"Beico");T((1.25,1.0,1.4),[s*.7,-1.0,-2.3],mix(BEIC,ROSC,.35),eul(6,-s*8,s*10),"Beico")
        for k in range(3): elip("Cabeca",(.09,.09,.09),h+[s*(.55+.24*k),-.72-.12*(k%2),-2.98+.1*k],(120,92,90),nome="Ponto")
        # dobras do rosto, do canto do olho até o beiço
        for k in range(3): T((.24,1.5-.2*k,.5),[s*(1.12+.36*k),-.42-.2*k,-1.72+.24*k],mix(AZ2,CAN,.25+.2*k),eul(12,-s*24,s*(26+7*k)),"Ruga")
        T((.26,1.0,.4),[s*.3,.62,-1.72],mix(AZ,AZ2,.5),eul(-14,0,-s*12),"Ruga")
        # olho azul-acinzentado
        r=eul(0,-s*20,s*10);p=np.array([s*1.08,.2,-1.78]);T((.96,.7,.5),p,(72,48,50),r,"Orbita");T((.74,.56,.46),p+[0,0,-.09],(150,196,226),r,"Olho","Neon");T((.38,.42,.42),p+[0,0,-.15],(24,28,38),r,"Pupila");T((.15,.15,.16),p+[-.1,.12,-.35],(255,255,255),None,"Brilho","Neon")
        bloco("Cabeca",(1.25,.3,.62),h+p+[s*.05,.4,-.02],mix(AZ,AZ2,.55),eul(12,-s*20,s*17),nome="Sobrancelha");T((.78,.42,.34),[s*1.12,.92,-1.52],CAN,eul(28,-s*22,s*14),"Pinta")
        orelha("Cabeca",h+np.array([s*1.65,1.05,.25]),(s*.6,1,.08),1.15,1.75,.36,mix(AZ,AZ2,.35),(226,160,158))
    T((2.0,1.2,1.9),[0,-.3,-1.85],BEIC,eul(8,0,0),"Focinho");T((.42,1.3,.5),[0,.3,-1.78],(248,242,234),eul(-12,0,0),"Risca")
    T((1.1,.66,.62),[0,-.18,-2.78],NAR,None,"Nariz")
    for s in(-1,1): T((.28,.26,.2),[s*.27,-.2,-3.02],(70,38,44),eul(0,0,s*24),"Narina")
    bloco("Cabeca",(.09,.7,.12),h+[0,-.8,-3.0],(96,58,62),eul(4,0,0),nome="Risca")
    # queixo avançado, gengiva em arco, dentes miúdos e duas presas curvas
    T((3.3,1.25,2.9),[0,-2.0,-1.9],mix(BEIC,ROSC,.45),None,"BeicoDeBaixo");T((2.7,.5,2.4),[0,-1.5,-2.05],(150,74,80),None,"Gengiva")
    for k in range(6): x=(k-2.5)*.27;tri("Cabeca",h+np.array([x,-1.46,-3.16+.09*(k-2.5)**2*.4]),(x*.1,1,-.05),(0,.1,-1),.25,.34+.06*(k%2),.2,MAR,nome="Dente")
    for s in(-1,1):
        q=h+np.array([s*1.0,-1.52,-2.86]);elip("Cabeca",(.46,.4,.44),q,(186,112,112),nome="Gengiva")
        for a1,a2,w1 in(((0,0,0),(.2,.42,-.12),.36),((.2,.42,-.12),(.42,.74,-.14),.29)):
            a1=q+np.array(a1)*[s,1,1];a2=q+np.array(a2)*[s,1,1];v=a2-a1;bloco("Cabeca",(np.linalg.norm(v)+.1,w1,w1),(a1+a2)/2,MAR,alinhar([1,0,0],v),forma="Cylinder",nome="Presa")
        tri("Cabeca",q+np.array([s*.4,.7,-.14]),(s*.5,1,.05),(0,.1,-1),.25,.5,.22,(255,250,236),nome="Presa")
    novo=fim();todos=base+novo
    for p in todos:
        if p.g=="Cabeca" and p.nome in("Placa","Fenda","Rebite","Moldura","Crista"): p.pos=p.pos+np.array([0,.3,-.3])
    return todos,PI
if __name__=="__main__":
    def tres(ps,arq,al,dist=1.):
        ims=[]
        for i,o in enumerate(((-13*dist,al[1]+4,-19*dist),(21*dist,al[1]+3,-6*dist),(0,al[1]+2,-23*dist))): M.render(ps,o,al,W=760,H=760,arq=f"c{i}.png");ims.append(Image.open(f"c{i}.png"))
        o=Image.new("RGB",(2280,760));[o.paste(im,(760*i,0)) for i,im in enumerate(ims)];o.save(arq)
    k=koda();print("koda",len(k));tres(k,"koda2.png",(0,5.4,0));r=kira();print("kira",len(r));tres(r,"kira2.png",(0,8.6,1),1.55);i,_=iron();print("iron",len(i));tres(i,"iron2.png",(0,4.9,-.3),.98)
