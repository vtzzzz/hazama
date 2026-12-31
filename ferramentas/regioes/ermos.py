"""Os ermos: tudo o que fica em volta do coração de cada região. Terreno, estrada em anel, áreas de caça, madeiras raras e mata.
O coração (lugares.py) não muda; aqui ele é encaixado no meio de uma ilha duas vezes maior."""
from lugares import *
from scipy.ndimage import distance_transform_edt,gaussian_filter1d
from skimage.graph import MCP_Geometric
G=225;RAIO=438
idx=MATS.index
# id, nome, bicho, ângulo (0 = leste, 90 = sul da região) e distância do centro, raio
CACAS=dict(
 Aokiri=[('EstradaApagada','Estrada Apagada','Chochin',178,306,46),('CharcoDosSinos','Charco dos Sinos','SapoSino',122,300,50),('CasaDeChaPartida','Casa de Chá Partida','BuleZangado',58,304,44)],
 Shizume=[('ClareiraDeMusgo','Clareira de Musgo','Musgorro',198,304,48),('PedreiraDasPresas','Pedreira das Presas','JavaliDePedra',270,308,54),('BosqueDosEsporos','Bosque dos Esporos','FungoAndarilho',342,304,46)],
 Mizukage=[('PraiaDosAltares','Praia dos Altares','CaranguejoAltar',198,304,52),('RecifeDasIscas','Recife das Iscas','LumeAbissal',270,308,50),('CemiterioDeAncoras','Cemitério de Âncoras','AfogadoDeConcha',342,304,50)],
 Raiko=[('EncostaDosChifres','Encosta dos Chifres','BodeTrovao',198,304,54),('JazidaDeCristal','Jazida de Cristal','GolemDeCristal',270,310,48),('NinhoDaTempestade','Ninho da Tempestade','CorvoDeTempestade',342,304,48)],
 Kurai=[('MataDeTinta','Mata de Tinta','LoboDeTinta',198,304,52),('CrateraDoSopro','Cratera do Sopro','DevoraSopro',270,310,46),('CacosDeObsidiana','Campo de Obsidiana','EscorpiaoDeObsidiana',342,304,50)],
 Hikari=[('PatioDasDobras','Pátio das Dobras','SentinelaDePapel',198,304,48),('CampoDosAstros','Campo dos Astros','LeaoAstrolabio',270,310,52),('JardimDosEspelhos','Jardim dos Espelhos','MariposaEspelho',342,304,48)])
MADEIRA=dict(Aokiri=('BambuVelho','Bambu-Velho'),Shizume=('RaizMae','Raiz-Mãe'),Mizukage=('MadeiraDeNaufragio','Madeira de Naufrágio'),Raiko=('CedroPartido','Cedro Partido'),Kurai=('EbanoDaNoite','Ébano da Noite'),Hikari=('SalgueiroEstelar','Salgueiro Estelar'))
PISO=dict(Aokiri='Cobblestone',Shizume='Ground',Mizukage='Sand',Raiko='Cobblestone',Kurai='Cobblestone',Hikari='Pavement')
polar=lambda a,r:(r*math.cos(math.radians(a)),r*math.sin(math.radians(a)))
def expandir(s,portas):
    """portas: ângulos por onde saem as pontes."""
    n=s.nome;e=Regiao(n,s.sem+500,G);e.agua=s.agua;e.L=s.L;e.luzes=s.luzes;e.livre=list(s.livre);e.inicio=s.inicio
    for k in('raios',):
        if hasattr(s,k): setattr(e,k,getattr(s,k))
    e.ilha(raio=RAIO,borda=26,sem=s.sem%9+1);X,Z=e.X,e.Z;r=np.hypot(X,Z);o=(G-s.n)//2;R=lambda k,esc:ruido(s.sem*7+k,esc,G)
    Hc=np.zeros((G,G));Mc=np.zeros((G,G),int);dn=np.zeros((G,G),bool);q=slice(o,o+s.n);Hc[q,q]=s.H;Mc[q,q]=s.M;dn[q,q]=~s.fora
    d,(ii,jj)=distance_transform_edt(~dn,return_indices=True);d*=PASSO;Hn=Hc[ii,jj];Hn=np.where(dn,Hc,gaussian_filter(Hn,2.5));Mn=Mc[ii,jj]
    A=[(i,t,b,*polar(a,dist_),rr) for i,t,b,a,dist_,rr in CACAS[n]];e.cacas=A
    perto=lambda w:np.min([np.hypot(X-a[3],Z-a[4])-a[5]-w for a in A],0)
    M=np.zeros((G,G),int);alto=suave(0,60,perto(0))            # as caças ficam abertas; o relevo cresce longe delas
    if n=='Aokiri':
        H=8+R(1,10)*5+R(2,4)*1.8+alto*np.clip(R(3,8),0,1)*46;M[R(5,4)>.2]=1
    elif n=='Shizume':
        H=8+R(1,9)*8+R(2,3)*2+alto*np.clip(R(3,8),0,1)*34;M[:]=1;M[R(5,4)>.25]=0;M[R(6,5)>.45]=idx('Mud')
    elif n=='Mizukage':
        H=-15+R(1,8)*4;M[:]=idx('Sand')
        ilh=[(a[3],a[4],a[5]+8,5) for a in A]+[(*polar(a,rr),q0,h) for a,rr,q0,h in((234,330,26,9),(306,332,30,12),(170,330,24,8),(10,330,26,10),(120,330,28,8),(60,330,28,8),(90,360,30,6),(30,372,32,6),(150,372,32,6))]
        for x,z,q0,h in ilh: dd=np.hypot(X-x,Z-z)+R(int(abs(x)+abs(z))%50+10,4)*8;H=np.maximum(H,-15+(15+h)*suave(q0+18,q0*.62,dd))
    elif n=='Raiko':
        H=10+R(1,8)*7+R(2,3)*2.4+alto*np.clip(R(3,7)*1.3,0,1)**1.3*96;H=np.round(H/7)*7*.35+H*.65;M[:]=idx('Slate');M[(R(5,4)>.2)&(H<24)]=0
    elif n=='Kurai':
        H=8+R(1,8)*7+R(2,3)*2+alto*np.clip(R(3,7),0,1)*52;M[:]=idx('Basalt');M[R(5,4)>.1]=idx('Ground');M[R(6,4)>.42]=idx('Slate')
    else:
        H=11+R(1,10)*5+alto*np.clip(R(3,9),0,1)*40;H=np.where(H>16,16+np.round((H-16)/9)*9*.75+(H-16)*.25,H)+R(2,4)*1.1;M[R(5,4)>.3]=1
    k=suave(0,64,d);e.H=np.where(dn,Hc,Hn*(1-k)+H*k);troca=d>18+R(8,3)*22;e.M=np.where(dn|(~troca),Mn,M)
    fora=~dn
    # áreas de caça: chão quase plano
    base=[]
    for i,t,b,x,z,rr in A:
        y=(1.8 if n=='Mizukage' else float(np.clip(e.h(x,z),5,30)));dd=np.hypot(X-x,Z-z);kk=1-suave(rr,rr+26,dd);e.H=e.H*(1-kk)+(y+R(4,3)*1.1)*kk;base.append(y)
    e.base=base
    # estrada: anel que passa por cada caça e por cada ponte, e ramais até o coração
    H0=gaussian_filter(e.H,1.2);gz,gx=np.gradient(H0,PASSO);incl=np.hypot(gx,gz);custo=1+incl**2*9
    if e.agua is not None and n!='Mizukage': custo+=np.where(H0<e.agua+1,14,0)
    custo+=np.where(r<226,7,0)+np.where(r>392,6,0)
    custo[e.fora]=1e4;cel=lambda x,z:(int(round((z+e.meio)/4)),int(round((x+e.meio)/4)));pt=lambda c:(c[1]*4-e.meio,c[0]*4-e.meio)
    nos=sorted([(math.degrees(math.atan2(a[4],a[3]))%360,(a[3],a[4])) for a in A]+[(p%360,polar(p,322)) for p in portas]);e.saidas={}
    def rota(de,ate,extra=0):
        c=custo+extra;m=MCP_Geometric(c);m.find_costs([cel(*de)],[cel(*ate)]);return [pt(c0) for c0 in m.traceback(cel(*ate))]
    vias=[rota(nos[i][1],nos[(i+1)%len(nos)][1]) for i in range(len(nos))]
    for p in portas:
        for q0 in np.arange(RAIO,300,-2.):
            x,z=polar(p,q0);c=cel(x,z)
            if not e.fora[c]: break
        e.saidas[p]=polar(p,q0-5);vias.append(rota(polar(p,322),polar(p,q0-7)))
    # ramais: da caça ao caminho do coração mais barato de alcançar
    pisos={idx(m) for m in('Cobblestone','Pavement','Ground','Slate','Sand')};alvo=np.zeros((G,G),bool)
    for a,b,rr in s.livre:
        if rr<=12 and math.hypot(a,b)<205: alvo[cel(a,b)]=True
    if n=='Mizukage':
        for x,z in((0,185),(-128,-60),(130,-24),(92,96)): alvo[cel(x,z)]=True
    cn=custo-(np.where(r<226,7,0) if n!='Mizukage' else -np.where((np.abs(X)<92)&(Z<-70)&(r<226),60,0))
    # portas do coração: cada uma desce até a estrada
    anel=np.zeros((G,G),bool)
    for v in vias:
        for p0 in v: anel[cel(*p0)]=True
    for x,z in dict(Aokiri=[(0,196),(-192,97),(192,99),(14,-208)],Mizukage=[(0,186)]).get(n,[(0,196)]):
        m=MCP_Geometric(custo);cc,_=m.find_costs([cel(x,z)]);w=np.where(anel,cc,np.inf);f=np.unravel_index(np.argmin(w),w.shape);vias.append([pt(c0) for c0 in m.traceback(f)])
    for i,(_,t,b,x,z,rr) in enumerate(A):
        m=MCP_Geometric(cn);cc,_=m.find_costs([cel(x,z)]);w=np.where(alvo,cc,np.inf);f=np.unravel_index(np.argmin(w),w.shape);v=[pt(c0) for c0 in m.traceback(f)];vias.append([p for p in v])
    larg=6.5;e.vias=[]
    for v in vias:
        v=np.array(v,float)
        if len(v)<4: continue
        v=np.stack([gaussian_filter1d(v[:,j],3.,mode='nearest') for j in(0,1)],1);v=np.concatenate([v[:-2:4],v[-1:]]);e.vias.append(v)
    perfil=[]
    for v in e.vias:
        y=np.array([float(map_coordinates(H0,[[(b+e.meio)/4],[(a+e.meio)/4]],order=1,mode='nearest')[0]) for a,b in v]);ini,fim=y[0],y[-1]
        if e.agua is not None: y=np.maximum(y,e.agua+1.7)
        for _ in range(60):
            ds=np.maximum(np.hypot(*np.diff(v,axis=0).T),1);g=np.diff(y)/ds
            if np.abs(g).max()<.42: break
            y[1:-1]=(y[:-2]+2*y[1:-1]+y[2:])/4
        perfil.append(y)
    Hq=e.H.copy();Mq=e.M.copy()
    for v,y in zip(e.vias,perfil): e.rampa([(a,b,c) for (a,b),c in zip(v,y)],larg,PISO[n],14)
    dentro=r<200;e.H=np.where(dentro&dn&(np.abs(e.H-Hq)<.01),Hq,e.H)
    if n!='Mizukage':
        ing=e.incl();e.M[(ing>1.05)&fora&(e.M!=idx(PISO[n]))]=idx('Rock')
        if n=='Raiko': e.M[(e.H>46)&fora&(ing<1.6)]=idx('Snow')
    else: e.M[(e.H>5.2)&fora]=0
    if e.agua is not None and n in('Aokiri','Hikari','Shizume'): e.M[(e.H<e.agua+1.4)&fora]=idx('Sand' if n!='Shizume' else 'Mud')
    e.livre+=[(a[3],a[4],a[5]*.8) for a in A]
    vestir(e,s);return e
# ---------------------------------------------------------------- peças leves: a mata dos ermos usa poucas
def arv(s,x,y,z,alt,copa,tronco=(86,62,50),n=3,mat='LeafyGrass',achata=.7):
    a=s.rng.uniform(0,6.28);t=np.array([x+math.cos(a)*alt*.14,y+alt*.66,z+math.sin(a)*alt*.14]);s.viga((x,y-1.5,z),t,alt*.075,tronco,'Wood',forma='Cylinder');w=alt*.62
    for k in range(n):
        b=a+k*2.2;f=(0 if k==0 else .3);q=w*(1 if k==0 else s.rng.uniform(.6,.8));s.el((q,q*achata,q),t+[math.cos(b)*w*f*1.3,(.14 if k==0 else -.04-.05*k)*alt,math.sin(b)*w*f*1.3],copa if k==0 else mix(copa,(20,30,50) if k%2 else (255,250,220),.16),eul(s.rng.uniform(-8,8),s.rng.uniform(0,90),0),mat)
def pinho(s,x,y,z,alt,cor=(58,92,70),neve=(236,242,250)):
    s.cil(alt*.06,alt*.5,(x,y+alt*.2,z),(78,58,48),'Wood')
    for k in range(5): w=alt*(.5-.095*k);s.p('Elip',(w,alt*.15,w),(x,y+alt*(.3+.155*k),z),mix(cor,neve,.6 if k%2 else .1*k),eul(6*(k%2)-3,k*40,0),'Grass',0.,'Folha')
def seca(s,x,y,z,alt,cor=(52,42,48),n=4):
    t=np.array([x,y+alt,z]);b=np.array([x,y-1,z]);s.viga(b,t,alt*.07,cor,'Wood',forma='Cylinder')
    for k in range(n): a=k*2.3+x;p=b+(t-b)*(.45+.13*k);s.viga(p,p+[math.cos(a)*alt*.34,alt*.24,math.sin(a)*alt*.34],alt*.03,cor,'Wood')
def poste(s,x,z,cor,mad=(92,62,44),torto=0.,acesa=True):
    y=s.h(x,z);R=eul(torto*s.rng.uniform(-22,22),s.rng.uniform(0,360),torto*s.rng.uniform(-22,22));q=lambda *v:np.array([x,y,z],float)+R@np.array(v,float);s.viga(q(0,-1,0),q(0,8,0),.7,mad);s.viga(q(0,7.4,0),q(2.4,7.6,0),.5,mad);s.el((1.6,2,1.6),q(2.2,6.1,0),cor if acesa else (70,62,66),None,'Neon' if acesa else 'Fabric','Luz')
    if acesa: s.luz(q(2.2,6,0),cor,20,1)
def roda(s,a,f,n,r0,r1,sep=6,seco=True):
    """Espalha n coisas em volta de uma caça, entre r0 e r1 (frações do raio), fora da estrada."""
    _,_,_,x0,z0,rr=a;ps=[]
    for _ in range(n*50):
        if len(ps)>=n: break
        t=s.rng.uniform(0,6.28);r=rr*s.rng.uniform(r0,r1);x,z=x0+math.cos(t)*r,z0+math.sin(t)*r
        if any(np.min(np.hypot(v[:,0]-x,v[:,1]-z))<9.5 for v in s.vias) or any((x-a_)**2+(z-b_)**2<sep*sep for a_,b_ in ps): continue
        y=s.h(x,z)
        if seco and s.agua is not None and y<s.agua+.5: continue
        ps.append((x,z));f(x,y,z)
    return ps
def raras(s,f,n=3):
    """Árvores raras, que dão a madeira da região: uma perto de cada caça."""
    s.madeiras=[]
    for a in s.cacas:
        ang=math.atan2(a[4],a[3])
        for t in np.linspace(0,1,40):
            b=ang+(.18+(.5 if s.nome!='Mizukage' else 1.6)*t)*(1 if len(s.madeiras)%2 else -1);r=336+18*math.sin(t*9);x,z=r*math.cos(b),r*math.sin(b);y=s.h(x,z)
            if s.agua is not None and y<s.agua+1 and s.nome!='Mizukage' or any(np.min(np.hypot(v[:,0]-x,v[:,1]-z))<15 for v in s.vias): continue
            if s.nome=='Mizukage' and (y<s.agua+1 or any(math.hypot(x-m[0],z-m[2])<150 for m in s.madeiras) and t<1): continue
            break
        s.plano(x,z,5,None,8);y=s.h(x,z);s.g='Madeira%d'%(len(s.madeiras)+1);f(x,y,z);s.madeiras.append((x,y,z));s.livre.append((x,z,12))
def vestir(s,c):
    n=s.nome;U=s.rng.uniform;A=s.cacas;anel_=dict(raio=416,dentro=218)
    P0=PISO[n];luzes=dict(Aokiri=(255,170,90),Shizume=(180,255,130),Mizukage=(255,206,130),Raiko=(140,214,255),Kurai=(255,96,60),Hikari=(255,232,170))[n]
    # estrada: um poste de luz a cada tanto, e lajes soltas
    s.g='Estrada';ult=[]
    for v in s.vias:
        for i in range(2,len(v)-1):
            x,z=v[i]
            if math.hypot(x,z)<212 or any(math.dist((x,z),q)<74 for q in ult): continue
            d=un(np.array([v[i+1][0]-x,0,v[i+1][1]-z]));px,pz=x+d[2]*8.5,z-d[0]*8.5
            if s.fora[int((pz+s.meio)/4),int((px+s.meio)/4)]: continue
            ult.append((x,z));poste(s,px,pz,luzes)
    if n=='Aokiri':
        a=A[0];s.g='EstradaApagada'  # postes tortos, lanternas rasgadas no chão
        roda(s,a,lambda x,y,z:poste(s,x,z,luzes,torto=1.,acesa=False),12,.25,1.,13);roda(s,a,lambda x,y,z:(s.el((2.6,2.2,2.6),(x,y+.7,z),(168,58,44),eul(U(-50,50),0,U(-50,50)),'Fabric','Pedra'),s.b((1.6,.2,1.6),(x+1,y+.2,z+.6),(40,30,30),eul(0,U(0,90),0),'Wood',0,'Traco')),14,.2,1,6);s.torii(a[3]+a[5]*.96,a[4],16,14,90,(110,56,48),(40,36,42))
        a=A[1];s.g='CharcoDosSinos';y=s.h(a[3],a[4])
        for x,z in((-16,8),(14,-14),(20,18)): s.cil(U(16,24),.5,(a[3]+x,s.h(a[3]+x,a[4]+z)+.35,a[4]+z),(86,140,130),'Glass','Traco',tr=.25)
        roda(s,a,lambda x,y,z:[s.b((.4,U(4,7),.4),(x+k*.7-1,y+2,z+(k%2)),(118,140,76),eul(U(-9,9),0,U(-9,9)),'Grass',0,'Folha') for k in range(4)],22,.15,1,5)
        def sino(x,y,z): R=eul(U(-30,30),U(0,360),U(20,60));p=np.array([x,y+1.6,z]);s.cil(4,3.6,p,(150,112,62),'Metal',rot=R);s.cil(4.8,.7,p-R@np.array([0,1.8,0]),(176,134,74),'Metal',rot=R);s.el((3.6,2,3.6),p+R@np.array([0,1.9,0]),(150,112,62),R,'Metal','Pedra')
        roda(s,a,sino,6,.4,.95,16)
        a=A[2];s.g='CasaDeChaPartida';x0,z0=a[3]+12,a[4]+a[5]*.62;y=s.h(x0,z0);s.b((26,1.4,18),(x0,y+.3,z0),(132,126,124),None,'Slate')
        for i,(x,z,h) in enumerate(((-11,-7,9),(11,-7,5),(-11,7,3),(11,7,8.5),(0,-7,7))): s.b((1,h,1),(x0+x,y+1+h/2,z0+z),(92,58,40),eul(0,0,(i%3-1)*5),'Wood')
        s.b((20,8,.6),(x0-1,y+5,z0-7.4),(214,200,172),eul(-5,0,0));s.aba((x0-6,y+9,z0-2),18,16,8,2,6,.7,(88,64,58),'Slate','Telhado',R=eul(9,8,13))
        def caco(x,y,z): w=U(1.2,3.4);s.el((w,w*.9,w),(x,y+w*.3,z),((226,232,236),(120,160,190),(238,226,204))[int(s.rng.integers(3))],eul(U(-40,40),0,U(-40,40)),'SmoothPlastic','Pedra')
        roda(s,a,caco,22,.15,1,5);roda(s,a,lambda x,y,z:(s.b((5,.5,5),(x,y+2.2,z),(110,72,50),eul(U(-6,6),U(0,90),0),'Wood'),s.cil(1.2,2.2,(x,y+1,z),(92,58,40),'Wood')),6,.2,.8,12)
        cs=((196,92,64),(120,150,76),(228,150,70),(232,164,190));s.g='Ermos';s.espalha(170,lambda x,y,z:arv(s,x,y,z,U(14,25),cs[int(s.rng.integers(4))]),sep=15,folga=4,**anel_)
        def bam(x,y,z):
            for k in range(3): a_=U(0,6.28);h=U(22,34);p=(x+math.cos(a_)*k*2,y-1,z+math.sin(a_)*k*2);t=np.array(p)+[U(-3,3),h,U(-3,3)];s.viga(p,t,.9,(112,158,70),'Wood',forma='Cylinder');s.b((7,.25,3),t-[0,h*.12,0],(140,180,86),eul(0,U(0,360),-16),'Grass',0,'Folha');s.b((6,.25,2.6),t-[0,h*.3,0],(124,168,78),eul(0,U(0,360),-16),'Grass',0,'Folha')
        s.espalha(46,bam,sep=10,folga=3,cond=lambda x,y,z:y>1.5 and x<0,**anel_);s.espalha(90,lambda x,y,z:s.moita(x,y,z,(96,138,70),U(3,6),((250,250,240),None)[int(s.rng.integers(2))]),sep=10,**anel_);s.espalha(50,lambda x,y,z:s.rocha(x,z,U(3,9),n=2),sep=14,**anel_)
        raras(s,lambda x,y,z:[(s.viga((x+k*1.5-3,y-1,z+(k%2)*1.8),(x+k*1.9-3.8,y+30+k%3*5,z+(k%2)*2.4),1.9,(170,176,92),'Wood',forma='Cylinder'),s.b((11,.4,4),(x+k*1.9-3.8,y+26+k%3*4,z),(206,214,110),eul(0,k*72,-14),'Grass',0,'Folha')) for k in range(5)])
    elif n=='Shizume':
        a=A[0];s.g='ClareiraDeMusgo';roda(s,a,lambda x,y,z:(s.el((U(6,12),U(4,8),U(6,11)),(x,y+1,z),(104,150,62),eul(0,U(0,90),0),'Grass','Pedra')),14,.35,1,11);roda(s,a,lambda x,y,z:s.el((U(5,9),1.2,U(5,9)),(x,y+.2,z),(126,176,72),None,'Grass'),20,.1,1,7)
        a=A[1];s.g='PedreiraDasPresas';roda(s,a,lambda x,y,z:s.rocha(x,z,U(6,13),(118,116,104),'Rock',n=2),13,.62,1.05,13);roda(s,a,lambda x,y,z:(s.cil(3.4,3,(x,y+1.2,z),(92,70,54),'Wood'),s.viga((x+2,y+.8,z+1),(x+16,y+1.6,z+U(-5,5)),2.6,(104,80,60),forma='Cylinder')),6,.5,.95,17)
        for k in range(7): b=k*.9;s.b((.9,.25,U(12,22)),(a[3]+math.cos(b)*18,s.h(a[3]+math.cos(b)*18,a[4]+math.sin(b)*18)+.15,a[4]+math.sin(b)*18),(58,50,44),eul(0,90-math.degrees(b)+U(-20,20),0),'Slate',0,'Traco')
        a=A[2];s.g='BosqueDosEsporos'
        def cog(x,y,z): h=U(8,24);cc=((150,110,210),(220,120,90),(96,190,170))[int(s.rng.integers(3))];s.cil(h*.17,h,(x,y+h/2-1,z),(224,214,196));s.el((h*.9,h*.36,h*.9),(x,y+h-1,z),cc,eul(U(-6,6),0,U(-6,6)),'SmoothPlastic');s.cil(h*.74,.3,(x,y+h-1.4,z),mix(cc,(255,255,255),.5),'Neon','Luz');h>17 and s.luz((x,y+h-3,z),cc,26,1)
        roda(s,a,cog,20,.45,1.15,9);s.g='Ermos'
        s.espalha(60,lambda x,y,z:arv(s,x,y,z,U(46,74),((62,104,54),(80,126,60),(48,88,56))[int(s.rng.integers(3))],(92,72,58),5,achata=.5),sep=26,folga=8,**anel_);s.espalha(80,lambda x,y,z:arv(s,x,y,z,U(16,30),(70,116,58),(92,72,58),2),sep=14,folga=4,**anel_)
        s.espalha(100,lambda x,y,z:[s.p('Block',(1.7,.25,U(6,9)),np.array([x,y+1.8,z])+eul(0,g,0)@np.array([0,0,2.8]),(76,128,58),eul(0,g,0)@eul(24,0,0),'Grass',0.,'Folha') for g in range(0,360,90)],sep=8,**anel_);s.espalha(50,cog,sep=18,cond=lambda x,y,z:y>0 and s.rng.uniform()<.5,**anel_);s.espalha(40,lambda x,y,z:s.rocha(x,z,U(4,10),(96,108,88),n=2),sep=15,**anel_)
        def raiz(x,y,z):
            for k in range(6): g=k*1.05;p=[np.array([x+math.cos(g+d)*q,y+h,z+math.sin(g+d)*q]) for d,q,h in((0,11,-1),(.2,8,7),(.5,4,13),(1.2,1,21))];[s.viga(u,v,3-.55*j,(150,112,78),forma='Cylinder') for j,(u,v) in enumerate(zip(p,p[1:]))]
            s.el((13,7,13),(x,y+23,z),(170,214,96),None,'LeafyGrass');s.luz((x,y+10,z),(200,255,140),30,1)
        raras(s,raiz)
    elif n=='Mizukage':
        co=((255,120,120),(255,170,90),(190,130,255),(110,230,200))
        def coral(x,y,z): cc=co[int(s.rng.integers(4))];[s.viga((x,y-.5,z),(x+U(-4,4),y+U(4,9),z+U(-4,4)),U(.8,1.6),cc,'SmoothPlastic','Coral','Cylinder') for _ in range(3)]
        a=A[0];s.g='PraiaDosAltares'
        def altar(x,y,z): R=eul(U(-8,8),U(0,360),U(-8,8));q=lambda *v:np.array([x,y,z],float)+R@np.array(v,float);s.b((6,1.6,5),q(0,.6,0),(150,160,158),R,'Limestone');[s.b((.7,4,.7),q(e*2,3.2,0),(188,62,48),R,'Wood') for e in(-1,1)];s.b((6,.7,1.4),q(0,5.4,0),(188,62,48),R,'Wood')
        roda(s,a,altar,7,.35,.95,18);roda(s,a,coral,14,.5,1.1,8);roda(s,a,lambda x,y,z:s.el((U(2,4),1.4,U(2,4)),(x,y+.3,z),(244,214,196),eul(0,U(0,90),U(-20,20)),'SmoothPlastic','Pedra'),14,.15,1,6)
        a=A[1];s.g='RecifeDasIscas'
        def isca(x,y,z): cc=((120,240,255),(255,214,120),(180,150,255))[int(s.rng.integers(3))];h=U(5,12);s.viga((x,y-1,z),(x+U(-2,2),y+h,z+U(-2,2)),.7,(60,96,110),'SmoothPlastic','Forma','Cylinder');s.p('Ball',(1.7,)*3,(x,y+h+.6,z),cc,None,'Neon',0.,'Luz');s.rng.uniform()<.4 and s.luz((x,y+h,z),cc,20,1)
        roda(s,a,isca,24,.2,1.05,8);roda(s,a,coral,20,.4,1.15,7);roda(s,a,lambda x,y,z:s.rocha(x,z,U(4,8),(84,104,116),n=2),9,.5,1.1,13)
        a=A[2];s.g='CemiterioDeAncoras';fe=(74,98,104)
        def anc(x,y,z): R=eul(U(-24,24),U(0,360),U(-24,24));q=lambda *v:np.array([x,y,z],float)+R@np.array(v,float);s.viga(q(0,-2,0),q(0,12,0),1.4,fe,'Metal',forma='Cylinder');s.viga(q(-3.6,9.4,0),q(3.6,9.4,0),1,fe,'Metal',forma='Cylinder');[s.viga(q(0,-1,0),q(e*4.6,2.6,0),1.3,fe,'Metal',forma='Cylinder') for e in(-1,1)]
        roda(s,a,anc,11,.3,1,13)
        for k in range(8): t=(k-3.5)*4.6;xx,zz=a[3]+t,a[4]-a[5]*.55;yy=s.h(xx,zz);[s.viga((xx,yy-1,zz),(xx,yy+9-abs(k-3.5),zz+e*8),.9,(96,72,58)) for e in(-1,1)]
        s.g='Ermos';s.espalha(50,lambda x,y,z:arv(s,x,y,z,U(11,18),(88,152,92),(120,92,70),2),sep=9,folga=2,cond=lambda x,y,z:y>3,**anel_);s.espalha(110,coral,cond=lambda x,y,z:y<-5,sep=13,**anel_);s.espalha(50,lambda x,y,z:s.rocha(x,z,U(6,18),(104,116,122),n=2),cond=lambda x,y,z:y<1,sep=22,**anel_);s.espalha(34,lambda x,y,z:s.moita(x,y,z,(96,156,92),U(3,5),(255,190,150)),sep=8,cond=lambda x,y,z:y>3.4,**anel_)
        s.espalha(14,lambda x,y,z:(s.coluna(x,y-3,z,U(20,34),3.4,(176,190,180),quebra=True,rot=eul(U(-16,16),U(0,90),U(-16,16)))),cond=lambda x,y,z:y<-9,sep=40,**anel_)
        def casco(x,y,z):
            for k in range(7): t=(k-3)*3;w=5*math.sqrt(max(.15,1-(k-3)**2/13));[s.viga((x+t,y,z),(x+t,y+7,z+e*w),1,(150,104,72)) for e in(-1,1)]
            s.viga((x-11,y+.4,z),(x+11,y+.4,z),1.5,(122,82,58));s.viga((x,y,z),(x+2,y+20,z),1.3,(166,120,84),forma='Cylinder');s.b((9,6,.3),(x+1.4,y+14,z),(210,204,184),eul(6,0,5),'Fabric',0,'Folha')
        raras(s,casco)
    elif n=='Raiko':
        cb=(204,118,66);lz=(140,214,255);a=A[0];s.g='EncostaDosChifres';roda(s,a,lambda x,y,z:s.rocha(x,z,U(4,11),(104,110,128),n=2),14,.55,1.05,13);roda(s,a,lambda x,y,z:[s.b((.5,U(2,4),.5),(x+k-1,y+1,z+(k%2)),(150,164,110),eul(U(-14,14),0,U(-14,14)),'Grass',0,'Folha') for k in range(3)],24,.1,1,6)
        a=A[1];s.g='JazidaDeCristal';roda(s,a,lambda x,y,z:s.cristal(x,y-.5,z,U(8,20),((130,210,255),(190,150,255))[int(s.rng.integers(2))],3),13,.5,1.1,12);roda(s,a,lambda x,y,z:s.cristal(x,y-.5,z,U(3,6),lz,2),12,.15,.9,8);[s.luz((a[3]+math.cos(b)*30,s.h(a[3],a[4])+8,a[4]+math.sin(b)*30),lz,38,1.2) for b in(0,2.1,4.2)]
        a=A[2];s.g='NinhoDaTempestade';roda(s,a,lambda x,y,z:seca(s,x,y,z,U(16,28),(70,66,82)),13,.4,1.1,13)
        def haste(x,y,z): h=U(20,32);s.viga((x,y-1,z),(x,y+h,z),1.1,cb,'Metal',forma='Cylinder');s.p('Ball',(2.4,)*3,(x,y+h+1,z),lz,None,'Neon');s.cil(3.4,.6,(x,y+h*.7,z),cb,'Metal')
        roda(s,a,haste,5,.4,.95,20);yy=s.h(a[3],a[4])
        for k in range(16): b=k*.393;s.viga((a[3]+math.cos(b)*7,yy+.8+k%3*.6,a[4]+math.sin(b)*7),(a[3]+math.cos(b+1.1)*8.4,yy+1.8+k%2,a[4]+math.sin(b+1.1)*8.4),.7,(84,74,80))
        s.g='Ermos';s.espalha(130,lambda x,y,z:pinho(s,x,y,z,U(16,30),(48,86,84)),sep=13,folga=3,cond=lambda x,y,z:y<60,**anel_);s.espalha(70,lambda x,y,z:s.rocha(x,z,U(4,14),(96,102,122),n=2),sep=14,**anel_);s.espalha(26,lambda x,y,z:s.cristal(x,y-.5,z,U(5,11),((130,210,255),(190,150,255))[int(s.rng.integers(2))],2),sep=24,**anel_);s.espalha(16,haste,sep=60,**anel_)
        def cedro(x,y,z):
            s.viga((x,y-1,z),(x,y+13,z),4.6,(150,98,72),'Wood',forma='Cylinder')
            for e in(-1,1): s.viga((x,y+12,z),(x+e*6,y+27,z+e),3,(150,98,72),'Wood',forma='Cylinder');s.viga((x+e*.6,y+10,z),(x+e*4.4,y+22,z+e*.6),.8,lz,'Neon','Luz');s.el((11,8,11),(x+e*7,y+29,z+e),(66,122,120),None,'LeafyGrass')
            s.luz((x,y+14,z),lz,30,1.3)
        raras(s,cedro)
    elif n=='Kurai':
        a=A[0];s.g='MataDeTinta';roda(s,a,lambda x,y,z:seca(s,x,y,z,U(18,30),(26,22,32),5),22,.35,1.15,9);roda(s,a,lambda x,y,z:s.cil(U(6,13),.3,(x,y+.25,z),(14,12,22),'Glass','Traco'),9,.1,.9,12)
        a=A[1];s.g='CrateraDoSopro';roda(s,a,lambda x,y,z:s.fragmento((x,y,z),U(1.6,4)),8,.4,1,16);yy=s.h(a[3],a[4])
        for k in range(12): b=k*.524;L=U(16,30);x,z=a[3]+math.cos(b)*(L/2+5),a[4]+math.sin(b)*(L/2+5);s.b((.9,.3,L),(x,s.h(x,z)+.15,z),ROXO if k%2 else (60,26,84),eul(0,90-b*57.3+U(-9,9),0),'Neon' if k%2 else 'Basalt',0,'Traco')
        roda(s,a,lambda x,y,z:s.rocha(x,z,U(4,9),(44,36,50),'Basalt',n=2),12,.7,1.1,11)
        a=A[2];s.g='CampoDeObsidiana'
        def obs(x,y,z):
            for k in range(3): h=U(5,15)*(1 if k==0 else .55);R=eul(U(-26,26),U(0,360),U(-26,26));s.b((h*.2,h,h*.13),np.array([x+k*1.4-1,y,z+(k%2)*1.6])+R@np.array([0,h*.36,0]),(30,26,40),R,'Glass',0,'Pedra')
        roda(s,a,obs,26,.3,1.1,8);s.g='Ermos'
        s.espalha(110,lambda x,y,z:arv(s,x,y,z,U(14,26),((150,30,34),(190,46,40),(120,24,40))[int(s.rng.integers(3))],(40,30,36)),sep=15,folga=4,**anel_);s.espalha(46,lambda x,y,z:seca(s,x,y,z,U(12,22),(38,30,38),3),sep=18,**anel_);s.espalha(60,lambda x,y,z:s.rocha(x,z,U(4,13),(52,46,58),'Basalt',n=2),sep=14,**anel_);s.espalha(34,obs,sep=22,**anel_)
        s.espalha(40,lambda x,y,z:[s.p('Ball',(.8,)*3,(x+k*1.2,y+1.5+k%2,z),(255,90,70),None,'Neon',0.,'Luz') or s.b((.2,2,.2),(x+k*1.2,y+.6,z),(60,90,60),None,'Grass',0,'Folha') for k in range(2)],sep=12,**anel_)
        def ebano(x,y,z):
            p=[np.array([x,y-1,z]),np.array([x+3,y+10,z]),np.array([x-1,y+20,z+2]),np.array([x+2,y+29,z])];[s.viga(u,v,4.2-j,(22,18,28),'Wood',forma='Cylinder') for j,(u,v) in enumerate(zip(p,p[1:]))]
            for k in range(5): g=k*1.26;q=p[3]+[math.cos(g)*8,U(-3,3),math.sin(g)*8];s.viga(p[2],q,.9,(22,18,28));s.el((8,4.4,8),q,(70,44,104),None,'LeafyGrass')
            s.luz((x,y+18,z),(150,90,220),32,1.2)
        raras(s,ebano)
    else:
        ou=(214,172,92);br=(236,232,220);a=A[0];s.g='PatioDasDobras';x0,z0=a[3],a[4];yy=s.h(x0,z0);s.cil(a[5]*1.3,.6,(x0,yy+.1,z0),(222,216,202),'Limestone','Traco')
        def flam(x,y,z): s.viga((x,y-1,z),(x,y+13,z),.7,ou,'Metal',forma='Cylinder');s.b((3.6,8,.2),(x+2,y+8.4,z),(250,246,234),eul(0,U(-20,20),0),'Fabric',0,'Folha');s.b((1.8,1.8,.3),(x+2,y+9.6,z),(200,70,60),eul(0,0,45),'SmoothPlastic',0,'Folha')
        roda(s,a,flam,10,.6,1,16);roda(s,a,lambda x,y,z:s.b((1.6,.15,1.6),(x,y+.6,z),(252,250,242),eul(U(-30,30),U(0,90),U(-30,30)),'SmoothPlastic',0,'Traco'),26,.1,1,4)
        a=A[1];s.g='CampoDosAstros';x0,z0=a[3],a[4];yy=s.h(x0,z0)
        for k in range(6): b=k*1.047+.3;x,z=x0+math.cos(b)*a[5]*.74,z0+math.sin(b)*a[5]*.74;y=s.h(x,z);s.anel((x,y+4,z),U(6,9),.9,ou,eul(U(50,90),b*57,U(-30,30)),16,arco=U(.55,.9));s.rng.uniform()<.6 and s.p('Ball',(3.4,)*3,(x,y+1.4,z),(120,170,230),None,'Glass',0.,'Pedra')
        roda(s,a,lambda x,y,z:s.coluna(x,y-1,z,U(5,13),2.6,br,quebra=True),8,.55,1.05,15)
        a=A[2];s.g='JardimDosEspelhos'
        def esp(x,y,z): g=U(0,180);R=eul(0,g,0);h=U(8,13);s.b((5,h,.5),(x,y+h/2,z),(196,224,240),R,'Glass',0);s.b((5.8,h+.8,.3),np.array([x,y+h/2,z])+R@np.array([0,0,-.3]),ou,R,'Metal')
        roda(s,a,esp,10,.4,1,15);roda(s,a,lambda x,y,z:s.moita(x,y,z,(140,190,110),U(2.6,4),((255,220,240),(255,240,170),(210,220,255))[int(s.rng.integers(3))]),24,.15,1,6)
        s.g='Ermos';cs=((240,226,190),(250,246,232),(226,196,120),(170,206,130));s.espalha(120,lambda x,y,z:arv(s,x,y,z,U(14,24),cs[int(s.rng.integers(4))],(206,196,180)),sep=15,folga=4,**anel_);s.espalha(80,lambda x,y,z:s.moita(x,y,z,(150,196,110),U(3,5),((255,255,255),(255,226,150))[int(s.rng.integers(2))]),sep=11,**anel_);s.espalha(40,lambda x,y,z:s.rocha(x,z,U(3,9),(206,200,188),'Limestone',n=2),sep=16,**anel_);s.espalha(16,lambda x,y,z:s.coluna(x,y-1,z,U(8,18),3,br,quebra=True),sep=46,**anel_)
        def ilh(x,y,z): t=U(12,22);yy=y+U(34,64);s.cil(t,3,(x,yy,z),(140,186,96),'Grass');s.cil(t*.72,4,(x,yy-3,z),(196,184,166),'Limestone');s.cil(t*.4,5,(x,yy-7,z),(180,168,152),'Limestone');arv(s,x,yy+1,z,t*.7,(250,246,232),(206,196,180),2)
        s.espalha(12,ilh,sep=70,**anel_)
        def salg(x,y,z):
            s.viga((x,y-1,z),(x+2,y+17,z),3,(212,204,220),'Wood',forma='Cylinder');s.el((16,8,16),(x+2,y+20,z),(190,206,250),None,'LeafyGrass')
            for k in range(14): g=k*.45;q=7+k%3;s.b((.7,U(9,15),.3),(x+2+math.cos(g)*q,y+13,z+math.sin(g)*q),(206,218,255),eul(0,-g*57,0),'Neon' if k%4==0 else 'Grass',0,'Folha')
            s.luz((x,y+12,z),(200,214,255),36,1.3)
        raras(s,salg)
