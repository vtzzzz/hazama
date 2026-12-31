from detalhe import *
import detalhe as D
OURO=(48,46,56);OURO2=(226,54,34);BRONZE=(34,32,40);ESC=(196,36,30);CREME=(255,112,58);JADE=(255,176,48);FOGO=(206,38,28);VENT=(232,72,38);DOUR=(240,186,84);NEG=(26,24,30)
N=64;PASSO=2.15
def raio(i):
    t=i/(N-1);return (2.55+1.0*math.sin(math.pi*min(1,t*1.7+.12)))*(1 if t<.45 else max(.17,1-((t-.45)/.55)**1.5*.86))
def segmento(i):
    g=f"Seg{i+1:02d}";r=raio(i);t=i/(N-1);f=r/3.4
    bloco(g,(PASSO+.5,r*1.84,r*1.84),(0,0,0),ESC,eul(0,90,0),forma="Cylinder",nome="Miolo")
    # ventre em placas
    for k,(w,y) in enumerate(((1.35,-.9),)):
        bloco(g,(r*w*1.12,r*.3,PASSO*1.12),(0,r*(y-.02),.1),BRONZE,eul(9,0,0),nome="Borda");bloco(g,(r*w,r*.32,PASSO*.96),(0,r*(y-.05),-.06),mix(VENT,FOGO,.45 if i%2 else .05),eul(9,0,0),nome="Ventre")
    n=12;la=2*math.pi*r/ n*1.5
    for k in range(n):
        a=2*math.pi*(k+(i%2)/2)/n;d=np.array([math.sin(a),math.cos(a),0])
        if d[1]<-.62: continue
        alto=max(0,d[1]);cor=mix(mix(BRONZE,OURO,.62),mix(OURO,OURO2,.35),alto)
        # faixa escura no dorso para dar contraste
        if d[1]>.9: cor=mix(cor,ESC,.55)
        escama(g,d*r*1.0,(0,0,1),d,la,PASSO*1.95,.34*max(.5,f),var(cor,5),mix(ESC,NEG,.25+.35*max(0,d[1])) if d[1]<=.9 else DOUR)
    # crista em chama
    h=(2.5+.7*math.sin(i*1.3))*max(.35,f)
    mecha(g,(0,r*.92,.2),(0,1,.95),(1,0,0),PASSO*1.5,h,.34*max(.6,f),NEG if i%2 else FOGO,OURO2 if i%2 else CREME)
    if i%2==0:
        for s in(-1,1): mecha(g,(s*r*.42,r*.86,.2),(s*.45,1,1.1),(1,s*-.3,0),PASSO*1.1,h*.62,.26*max(.6,f),mix(FOGO,NEG,.55),OURO2)
    if i>=N-3: # tufo da cauda
        for k in range(13):
            a=2*math.pi*k/13;d=np.array([math.sin(a),math.cos(a),0]);mecha(g,d*.3,d*.75+np.array([0,0,1.2]),np.cross(d,[0,0,1]),1.5,5.2+1.6*(k%2)-(N-1-i)*.9,.3,FOGO if k%2 else OURO,OURO2 if k%2 else CREME)
def perna(g,s,r,frente):
    """Pata presa ao lado do segmento."""
    o=np.array([s*r*.8,-r*.25,0]);j=o+[s*1.7,-2.3,1.5 if frente else -1.0];p=j+[s*.7,-2.7,-2.0 if frente else 1.2]
    def osso(a,b,ra,rb,n):
        a,b=np.array(a),np.array(b);v=b-a;Lk=np.linalg.norm(v);T=v/Lk
        bloco(g,(Lk+.4,ra*1.7,ra*1.7),(a+b)/2,ESC,alinhar([1,0,0],T),forma="Cylinder",nome="Miolo")
        u=un(np.cross(T,[.3,.1,1]));w=np.cross(T,u)
        for k in range(n):
            q=k/(n-1);rr=ra*(1-q)+rb*q
            for m in range(7):
                an=2*math.pi*(m+(k%2)/2)/7;d=u*math.cos(an)+w*math.sin(an);escama(g,a+v*q+d*rr*.9,T,d,rr*1.25,Lk/n*1.9,.2,var(mix(BRONZE,OURO,.5+.4*q),8),ESC)
    elip(g,(3.0,3.4,3.4),o+[s*.3,-.3,0],BRONZE);osso(o+[s*.5,-.6,0],j,1.25,.85,4);osso(j,p,.88,.55,4)
    for k in range(6): mecha(g,j+np.array([0,.2*k-.5,.2]),(s*.35+.1*k,.35-.12*k,1.1),(1,0,0),.8,2.6-.25*k,.24,FOGO,OURO2)
    elip(g,(1.7,1.2,1.9),p,OURO)
    for k in range(4):
        a=math.radians(-50+k*33) if k<3 else math.radians(180);d=np.array([math.sin(a),0,-math.cos(a)])
        a1=p+d*.7;a2=a1+d*1.15+np.array([0,.25,0]);a3=a2+d*.75+np.array([0,-.75,0])
        for x,y,ra in((a1-d*.4,a2,.36),(a2,a3,.3)): v=y-x;bloco(g,(np.linalg.norm(v)+.3,ra*2,ra*2),(x+y)/2,var(OURO,8),alinhar([1,0,0],v),forma="Cylinder",nome="Dedo")
        bloco(g,(.7,.28,.7),a2+np.array([0,.3,0]),OURO2,eul(0,45,0));tri(g,a3+np.array([0,.15,0])-d*.1,d*.75+np.array([0,-1,0]),np.cross(d,[0,1,0]),.62,1.5,.32,(40,30,34),"Metal",nome="Garra")
def cabeca():
    g="Cabeca";S="SmoothPlastic"
    # crânio e focinho em planos
    elip(g,(5.4,4.6,5.6),(0,.5,-1.2),BRONZE);bloco(g,(3.7,1.5,4.2),(0,1.6,-3.0),OURO,eul(-9,0,0));bloco(g,(2.9,1.7,5.4),(0,.75,-6.2),mix(OURO,BRONZE,.15),eul(-5,0,0));bloco(g,(3.3,1.0,2.4),(0,1.15,-8.0),OURO,eul(-3,0,0))
    elip(g,(3.5,1.9,2.4),(0,.85,-8.6),mix(OURO,OURO2,.3))
    for s in(-1,1):
        elip(g,(1.35,.8,1.9),(s*.98,1.38,-8.75),mix(OURO,OURO2,.3),eul(12,s*-16,0));elip(g,(.62,.24,.7),(s*1.2,1.55,-9.28),ESC,eul(35,s*-30,s*-18));mecha(g,(s*1.15,1.55,-8.7),(s*.5,.5,1),(0,1,-.3),.7,1.7,.26,OURO2,FOGO)
        bloco(g,(.7,1.35,5.6),(s*1.55,.35,-6.1),mix(OURO,OURO2,.35),eul(-5,s*-5,s*8));elip(g,(2.4,2.6,3.4),(s*1.7,-.1,-1.9),OURO)
        # olho com moldura
        elip(g,(.8,.95,1.9),(s*1.95,1.62,-3.7),(24,18,22),eul(10,s*16,0));elip(g,(.5,.5,1.3),(s*2.2,1.58,-3.85),JADE,eul(10,s*16,0),"Neon",nome="Olho");elip(g,(.26,.5,.2),(s*2.44,1.58,-4.05),(14,22,22),eul(10,s*16,0),nome="Pupila");bloco(g,(1.15,.42,3.1),(s*2.0,2.12,-3.95),mix(OURO,BRONZE,.35),eul(13,s*14,s*-16));bloco(g,(.8,.3,1.7),(s*2.1,1.12,-3.6),OURO2,eul(6,s*14,s*20))
        for k in range(5): mecha(g,(s*(1.55+.12*k),2.25+.06*k,-4.9+.62*k),(s*.5,.55+.12*k,1),(0,1,-.4),.95,2.0+.35*k,.34,FOGO if k%2 else OURO,OURO2)
        # chifres galhados
        def galho(a,b,r1,r2,cor):
            a,b=np.array(a,float),np.array(b,float);n=max(2,int(np.linalg.norm(b-a)/1.0))
            for k in range(n):
                p0,p1=a+(b-a)*k/n,a+(b-a)*(k+1)/n;r=r1+(r2-r1)*(k+.5)/n;v=p1-p0;bloco(g,(np.linalg.norm(v)+.18,r*2,r*2),(p0+p1)/2,mix(cor,CREME,k/n*.6),alinhar([1,0,0],v),forma="Cylinder",nome="Chifre")
            tri(g,b-(b-a)/np.linalg.norm(b-a)*.1,b-a,[s,0,.3],r2*2,r2*4,r2*1.5,CREME,nome="Chifre")
        c=(40,34,40);p=[np.array(q,float)*[s,1,1] for q in((1.25,2.6,-1.6),(2.0,5.0,.4),(2.9,7.0,2.6),(3.3,9.3,3.6))]
        galho(p[0],p[1],.5,.42,c);galho(p[1],p[2],.42,.33,c);galho(p[2],p[3],.33,.2,c);galho(p[1],p[1]+[s*1.6,1.9,-1.2],.3,.17,c);galho(p[2],p[2]+[s*1.9,1.2,.3],.27,.15,c);galho(p[2],p[2]+[s*-.6,2.0,-1.3],.24,.13,c)
        for k in range(3): bloco(g,(.32,1.15,1.15),p[0]+(p[1]-p[0])*(.12+.2*k),DOUR,alinhar([1,0,0],p[1]-p[0]),"Metal",forma="Cylinder",nome="Anel")
        # bigodes longos
        a=np.array([s*1.5,1.0,-9.0]);dirc=np.array([s*1.0,.15,-.55])
        for k in range(15):
            b=a+un(dirc)*.95;v=b-a;r=.24*(1-k/17);bloco(g,(1.1,r*2,r*2),(a+b)/2,mix(OURO2,FOGO,k/15),alinhar([1,0,0],v),forma="Cylinder",nome="Bigode");a=b;dirc=dirc+np.array([s*-.02,-.13+.028*k,.17])
        # orelha
        mecha(g,(s*2.5,1.2,-.6),(s*1,.35,.7),(0,1,-.2),1.7,3.4,.4,OURO,FOGO)
        # dentes
        for k in range(7): tri(g,(s*(1.62-.03*k),-.25,-8.7+.78*k),(0,-1,0),(s,0,0),.5,1.35 if k==1 else .72,.3,(250,244,226),nome="Dente")
        for k in range(6): tri(g,(s*1.22,-2.15+.13*k,-7.8+.75*k),(0,1,-.1),(s,0,0),.42,1.0 if k==0 else .58,.26,(250,244,226),nome="Dente")
        # escamas do rosto
        for k in range(5):
            for m in range(4):
                th=math.radians(-38+28*k);ph=math.radians(52-32*m);d=np.array([s*math.cos(ph)*math.cos(th),math.sin(ph),math.cos(ph)*math.sin(th)])
                escama(g,np.array([s*1.7,-.1,-1.9])+d*[1.25,1.35,1.75],(0,-.3,1),d,1.1,1.45,.24,var(mix(OURO,BRONZE,.16*m),8),ESC)
    # mandíbula aberta, boca e língua
    bloco(g,(2.7,.8,6.0),(0,-2.1,-5.2),mix(BRONZE,OURO,.55),eul(-10,0,0));elip(g,(2.9,1.1,2.4),(0,-2.62,-7.6),mix(OURO,BRONZE,.3));bloco(g,(2.3,.3,5.6),(0,-1.68,-5.2),(150,40,44),eul(-10,0,0),nome="Boca");bloco(g,(2.5,.3,5.6),(0,-.18,-6.0),(120,32,38),eul(-5,0,0),nome="Boca");bloco(g,(1.0,.25,4.4),(0,-1.4,-5.5),(214,78,74),eul(-6,0,0),nome="Lingua")
    for k in range(4): tri(g,((k-1.5)*.55,-.12,-9.35),(0,-1,0),(0,0,-1),.42,.62,.28,(250,244,226),nome="Dente")
    # escamas do focinho e testa
    for k in range(6): escama(g,(0,2.0-.09*k,-3.2-.82*k),(0,0,1),(0,1,-.1),1.9-.12*k,1.7,.3,var(OURO2,6),BRONZE)
    elip(g,(.9,.5,1.3),(0,2.55,-3.6),JADE,eul(-9,0,0),"Neon",nome="Joia");bloco(g,(1.4,.3,1.4),(0,2.38,-3.6),ESC,eul(-9,45,0),"Metal",nome="Joia")
    # barba
    for k in range(9): mecha(g,((k-4)*.36,-2.9,-7.3+abs(k-4)*.32),((k-4)*.1,-1,.75),(0,.4,-1),.75,3.4-abs(k-4)*.35,.26,OURO if k%2 else FOGO,CREME)
    # juba em três camadas
    for camada,(ra,z,comp,cor,pt) in enumerate(((2.5,-.9,5.2,(120,22,24),OURO),(2.65,.1,6.0,OURO,CREME),(2.6,1.2,6.6,FOGO,OURO2))):
        n=20
        for k in range(n):
            a=2*math.pi*(k+camada/2)/n;d=np.array([math.sin(a),math.cos(a),0])
            if d[1]<-.75: continue
            mecha(g,d*ra+np.array([0,.35,z]),d*(.95-.18*camada)+np.array([0,.12,1.0]),d-np.array([0,0,.6]),1.55,comp*rng.uniform(.82,1.12),.38,var(cor,9),pt)
PATAS={9:("PataFE","PataFD",True),33:("PataTE","PataTD",False)}
def construir():
    D.L.clear();cabeca()
    for i in range(N):
        segmento(i)
        if i in PATAS:
            for s,k in((-1,0),(1,1)): perna(f"Seg{i+1:02d}",s,raio(i),PATAS[i][2])
    return fim()
def curva(s):
    a=s/21.0;r=21-5*min(1,s/130);return np.array([r*math.cos(a),52-s*.33+3.5*math.sin(a*1.6),r*math.sin(a)])
def quadro(s):
    p=curva(s);f=un(curva(s-.6)-curva(s+.6));lado=un(np.cross(f,[0,1,0]));u=np.cross(lado,f);return p,np.column_stack([lado,u,-f])
def montar(ps,q=quadro):
    import copy;o=[]
    for p in ps:
        s=0 if p.g=="Cabeca" else 1.2+(int(p.g[3:5])-1)*PASSO
        c,R=q(s);n=copy.copy(p);n.rot=R@p.rot;n.pos=R@p.pos+c;o.append(n)
    return o
if __name__=="__main__":
    ps=construir();print(len(ps));m=montar(ps)
    M.render(m,(30,46,-82),(0,33,0),W=900,H=900,fov=44,arq="t1.png")
    cab=[p for p in ps if p.g=="Cabeca"];M.render(cab,(-16,4,-19),(0,1.0,-3),W=900,H=900,fov=44,arq="t2.png")
    o=Image.new("RGB",(1800,900));o.paste(Image.open("t1.png"),(0,0));o.paste(Image.open("t2.png"),(900,0));o.save("tenryu_previa.png")
