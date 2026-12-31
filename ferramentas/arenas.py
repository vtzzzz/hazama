"""Santuário da Lua Velada e gravação de todos os modelos do jogo."""
from detalhe import *
import detalhe as D, caes, kira, altar, tenryu, copy, os
A=M.A
def santuario(cx,cz,raio):
    PB=(196,204,218);PD=(120,132,156);GE=(170,216,246);CR=(140,206,255)
    q=lambda g,f,t,p,cor,rot=None,mat="Slate",tr=0.,nome="Pedra":A.append(P(g,f,t,p,rot,cor,mat,tr,nome))
    q("Piso","Cylinder",(.4,raio*2,raio*2),(cx,0,cz),(150,162,184),eul(0,0,90),nome="Piso")
    q("Desenho","Cylinder",(.12,raio*1.1,raio*1.1),(cx,.17,cz),(176,222,248),eul(0,0,90),"Ice",0.,"Traco")
    for k,(rr,n) in enumerate(((raio*.58,44),(raio*.92,64))):
        for i in range(n): a=2*math.pi*i/n;q("Desenho","Block",(2*math.pi*rr/n*.8,.14,.8),(cx+rr*math.cos(a),.24,cz+rr*math.sin(a)),CR if i%4==0 else PB,eul(0,-math.degrees(a)+90,0),"Neon" if i%4==0 else "Marble",nome="Traco")
    for k in range(24): # crescente gravada no gelo
        t=(k+.5)/24;a=math.radians(50+280*t);w=5.5*math.sin(math.pi*t)**.8+.2;r=raio*.33;q("Desenho","Block",(w,.12,2*math.pi*r*.78/24*1.3),(cx+(r-w/2)*math.cos(a),.25,cz+(r-w/2)*math.sin(a)),(236,248,255),eul(0,-math.degrees(a),0),"Neon",.25,"Traco")
    for i in range(8): # lanternas azuis
        a=2*math.pi*(i+.5)/8;x,z=cx+(raio-2.6)*math.cos(a),cz+(raio-2.6)*math.sin(a);R=eul(0,-math.degrees(a),0);g=f"Lanterna{i+1}"
        for t,y in(((2.8,.8,2.8),.5),((1,3.6,1),2.6),((2.5,.5,2.5),4.6),((3.7,.55,3.7),7.0),((2.3,.5,2.3),7.5),((.7,.9,.7),8.1)): q(g,"Block",t,(x,y,z),var(PB,6),R,"Marble")
        q(g,"Block",(1.5,1.7,1.5),(x,5.75,z),CR,R,"Neon",nome="Luz")
        for sx in(-1,1):
            for sz in(-1,1): q(g,"Block",(.32,2,.32),np.array([x,5.8,z])+R@np.array([sx,0,sz]),PD,R,"Marble")
    for i in range(46): # cristais de gelo em volta
        a=rng.uniform(0,2*math.pi)
        if abs(((a-math.pi/2)+math.pi)%(2*math.pi)-math.pi)<.3: continue
        r=raio+rng.uniform(3,20);x,z=cx+r*math.cos(a),cz+r*math.sin(a)
        for k in range(3):
            h=rng.uniform(5,17)/(1+k*.6);t=h*.2;rot=eul(rng.uniform(-24,24),rng.uniform(0,90),rng.uniform(-24,24));q("Cristais","Block",(t,h,t),np.array([x+k*1.3,0,z])+rot@np.array([0,h*.42,0]),var(GE,8),rot,"Glass",.12,"Cristal");rp=rot@eul(45,0,35);q("Cristais","Block",(t*.72,t*.72,t*.72),np.array([x+k*1.3,0,z])+rot@np.array([0,h*.92,0]),(226,246,255),rp,"Glass",.05,"Cristal")
    for i in range(26): # cerejeiras brancas
        a=rng.uniform(0,2*math.pi)
        if abs(((a-math.pi/2)+math.pi)%(2*math.pi)-math.pi)<.36: continue
        r=raio+rng.uniform(9,26);x,z=cx+r*math.cos(a),cz+r*math.sin(a);h=rng.uniform(11,18);rot=eul(rng.uniform(-9,9),0,rng.uniform(-9,9));q("Arvores","Cylinder",(h,1.5,1.5),np.array([x,0,z])+rot@np.array([0,h/2,0]),(92,80,92),rot@eul(0,0,90),"Wood",nome="Tronco")
        for k in range(6): t=rng.uniform(4.5,8);q("Arvores","Block",(t,t*.66,t),np.array([x,0,z])+rot@np.array([rng.uniform(-4,4),h+rng.uniform(-2,3.5),rng.uniform(-4,4)]),var(mix((226,234,250),(186,206,246),rng.uniform(0,1)),6),eul(*rng.uniform(-40,40,3)),"SmoothPlastic",nome="Folha")
    # templo ao fundo
    z=cz-raio-13;q("Templo","Block",(38,3,18),(cx,1.3,z),PB,None,"Marble")
    for k in range(3): q("Templo","Block",(14,1,2),(cx,.4+k*.9,z+13-k*2),PB,None,"Marble")
    for x in(-15,-7.5,7.5,15):
        for d in(-6,6): q("Templo","Cylinder",(13,1.8,1.8),(cx+x,9,z+d),(76,92,138),eul(0,0,90),"Wood",nome="Coluna")
    q("Templo","Block",(32,12,.6),(cx,8.8,z-5.4),(226,232,244),None,"Fabric",nome="Parede")
    for y,w,dz in((16,46,24),(17.4,38,18),(22.5,30,15),(23.8,22,10)): q("Templo","Block",(w,1.2,dz),(cx,y,z),(62,76,118),None,"Slate",nome="Telhado")
    q("Templo","Block",(24,4,11),(cx,20,z),(226,232,244),None,"Fabric",nome="Parede");q("Templo","Block",(16,1.4,1.4),(cx,25.2,z),(206,216,236),None,"Metal",nome="Cumeeira")
    for s in(-1,1):
        for y,w in((16.8,46),(23.2,30)): q("Templo","Block",(6,1.1,3),(cx+s*w/2,y+.6,z),(206,216,236),eul(0,0,s*26),"Metal",nome="Ponta")
    for k in range(30):
        t=(k+.5)/30;a=math.radians(60+290*t);w=1.9*math.sin(math.pi*t)**.8+.1;q("Templo","Block",(w,1.0,.4),(cx+(4.2-w/2)*math.cos(a),9.4+(4.2-w/2)*math.sin(a),z-4.9),(236,248,255),eul(0,0,math.degrees(a)),"Neon",nome="Lua")
    z=cz+raio+3;v=(214,222,240)
    for x in(-9,9): q("Portal","Cylinder",(18,1.8,1.8),(cx+x,9,z),v,eul(0,0,90),"Wood",nome="Coluna");q("Portal","Block",(3,1.4,3),(cx+x,.7,z),PD)
    q("Portal","Block",(27,1.6,2.2),(cx,18.3,z),v,None,"Wood",nome="Viga");q("Portal","Block",(30,.7,3),(cx,19.4,z),(62,76,118),None,"Wood",nome="Telhado");q("Portal","Block",(20,1.1,1.3),(cx,14.6,z),v,None,"Wood",nome="Viga")
    for x in range(-7,8,2): q("Portal","Block",(.9,2.2,.1),(cx+x,12.7+.3*(x%4==1),z),(240,246,255),eul(0,0,rng.uniform(-8,8)),"Fabric",nome="Papel")
def desbastar(ps):
    """Kira em peças, só para quando as malhas não puderem ser montadas: uma mecha em cada três, mais larga."""
    r=[]
    for i,p in enumerate(ps):
        v=getattr(p,"vez",None)
        if v is not None:
            if v%3: continue
            p.tam=p.tam*np.array([1.1,1.15,1.7])
        elif p.nome=="Marca" and i%2: continue
        r.append(p)
    return r
def leve(ps):
    """Só as peças grandes, para os reflexos da Kira."""
    return [p for p in ps if p.tr<1 and max(p.tam)>=.34 or p.nome in ("Olho","Nariz")]
def sombra(ps):
    for p in ps: p.semsombra=not(p.forma in("Elip","Cylinder") or max(p.tam)>2.2)
if __name__=="__main__":
    velho=M.item
    def item(p,extra=None):
        i=velho(p,extra)
        if getattr(p,"semsombra",False): i["Properties"]["CastShadow"]=False
        return i
    M.item=item
    M.varinha()
    M.W.clear();o=(206,204,188)
    def w(f,t,p,c,mat="SmoothPlastic",n="Forma",rot=None): M.W.append(P("",f,t,p,rot,c,mat,0,n))
    w("Elip",(.62,.6,.72),(0,.06,1.15),o);w("Elip",(.44,.34,.42),(0,.02,.82),o)
    for s_ in(-1,1): w("Elip",(.14,.12,.14),(s_*.13,.3,1.0),(255,170,80),"Neon","Olho")
    for i_ in range(7): w("Elip",(.36-.02*i_,.32-.02*i_,.2),(0,0,.62-.2*i_),o)
    for i_ in range(8): d_=.32-.034*i_;w("Cylinder",(.6,d_,d_),(.03*math.sin(i_*1.3),.03*math.cos(i_),-.9-.53*i_),(38,34,42),"Wood","Madeira",eul(0,90,0)@eul(0,4*math.sin(i_*2.),0))
    import malhas
    k=caes.koda();malhas.ligar(kira);r=desbastar(kira.kira());malhas.D.tri=malhas._tri;malhas.D.mecha=malhas._mecha;i,PI=caes.iron()
    for x in(k,r,i): sombra(x)
    M.salvar("Koda",copy.deepcopy(k),caes.PK,(0,.2,-78),{"Corpo":[((6.6,6.6,8.4),(0,5,.3))],"Cabeca":[((4.6,4.6,5),(0,8,-3.8))]})
    M.salvar("Iron",copy.deepcopy(i),PI,(135,.2,-70),{"Corpo":[((7.4,6.2,10),(0,4.8,.4))],"Cabeca":[((4.9,4.4,5),(0,6.8,-4.7))]})
    M.salvar("Kira",copy.deepcopy(r),kira.PR,(-135,.2,-70),{"Corpo":[((5.6,6.2,9.4),(0,5.4,.6))],"Cabeca":[((4.6,4.2,6.2),(0,7.5,-6))]})
    rl=copy.deepcopy(leve(r))
    for p in rl: p.semsombra=True
    M.salvar("KiraReflexo",rl,{g:v for g,v in kira.PR.items()},(0,0,0),{})
    A.clear();M.rng=np.random.default_rng(7);M.arena(0,-78,48);M.salvar_arena("Arena")
    M.fortaleza(135,-70,46);M.caminho((14,40),(118,4));M.caminho((122,0),(135,-15));M.salvar_arena("Fortaleza")
    santuario(-135,-70,46);M.caminho((-14,34),(-118,0));M.caminho((-122,-2),(-135,-15));na=len(A);M.salvar_arena("Santuario")
    altar.altar(0,165,54);M.caminho((0,54),(0,109));M.salvar_arena("Altar")
    # Tenryū: cada segmento é um grupo com origem própria
    t=tenryu.construir();sombra(t);inv={"CanCollide":False,"CanTouch":False,"CanQuery":False};gs={}
    def P0(a): return np.array([62*math.cos(a),74+9*math.sin(2*a)+3*math.sin(5*a),-20+62*math.sin(a)])
    a=0.;quad=[];d=0.;prox=[0.]+[1.2+tenryu.PASSO*n for n in range(tenryu.N)]
    for alvo in prox:
        while d<alvo: h=min(.2,alvo-d);v=np.linalg.norm(P0(a+.001)-P0(a))/.001;a-=h/v;d+=h+1e-9
        f=un(P0(a+.004)-P0(a-.004));lado=un(np.cross(f,[0,1,0]));quad.append((P0(a),np.column_stack([lado,np.cross(lado,f),-f])))
    for n,(c,R) in enumerate(quad):
        g="Cabeca" if n==0 else f"Seg{n:02d}";gs[g]=[item(P(g,"Block",(.4,.4,.4),c,R,tr=1,nome="Pivo"),inv)]
        for p in t:
            if p.g==g: p.pos=R@p.pos+c;p.rot=R@p.rot;gs[g].append(item(p,inv))
    json.dump({"ClassName":"Model","Children":[{"Name":g,"ClassName":"Model","Children":f} for g,f in gs.items()]},open("../src/mundo/Tenryu.model.json","w"),ensure_ascii=False)
    json.dump({"ClassName":"Model","Children":[item(p,{**inv,"Massless":True}) for p in M.W]},open("../src/mundo/Varinha.model.json","w"),ensure_ascii=False)
    print("koda",len(k),"kira",len(r),"reflexo",len(leve(r)),"iron",len(i),"tenryu",len(t),"santuario",na)
    # Do desenho para o lugar de cada um no mundo.
    import mover;mover.tudo('../src/mundo')
