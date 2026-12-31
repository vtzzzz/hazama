"""Kira, quarta versão: loba-kitsune branca e peluda, cabeça baixa, marcas ciano e
nove caudas cheias. Segue a imagem de referência do Vitor (30/12) e a coleira da cachorra."""
from detalhe import *
import detalhe as D, escultor as ES
BR=(250,249,255);SO=(196,206,238);LI=(222,226,248);RO=(255,240,248);CI=(70,214,255);CIC=(176,242,255);PRE=(26,24,34);ESC=(74,72,96)
PR=dict(Corpo=(0,4.9,.4),Cabeca=(0,7.3,-3.3),PernaFE=(-1.35,4.6,-1.9),PernaFD=(1.35,4.6,-1.9),PernaTE=(-1.3,4.7,3.0),PernaTD=(1.3,4.7,3.0))
ANG=[-100,-76,-51,-26,0,26,51,76,100]
for k,a in enumerate(ANG): PR[f"Cauda{k+1}"]=(math.sin(math.radians(a))*.55,6.35,4.35)
R0=np.random.default_rng(11)
def elipses(g): return [(p.pos,p.tam,p.rot,p.cor) for p in D.L if p.g==g and p.forma=="Elip" and p.nome=="Forma"]
def tocar(es,o,d,ate=14):
    """Caminha até a pele: devolve o ponto e a normal."""
    o=np.array(o,float);d=un(d);t=0
    for _ in range(90):
        q=ES.campo((o+d*t)[None],es,.3)[0][0]
        if q<.02: break
        t+=max(.015,q*.7)
        if t>ate: return None,None
    p=o+d*t;e=.06;n=un([ES.campo((p+np.eye(3)[i]*e)[None],es,.3)[0][0]-ES.campo((p-np.eye(3)[i]*e)[None],es,.3)[0][0] for i in range(3)]);return p,n
def pelo(g,n,regra,folga=.42):
    """Espalha mechas pela pele. regra(p,n) -> None ou (fluxo, comprimento, largura, sair, cor, ponta)."""
    es=elipses(g);V,F,_=ES.fundir(es,.3,.2,9000,0);N=ES.normais(V,F);ordem=R0.permutation(len(V));acei=[];feitos=0
    from scipy.spatial import cKDTree
    for i in ordem:
        if feitos>=n: break
        p,nn=V[i],N[i];r=regra(p,nn)
        if r is None: continue
        fl,comp,larg,sair,cor,pt=r;f=folga*larg
        if acei and min(np.linalg.norm(np.array(acei[-1200:])-p,axis=1))<f: continue
        acei.append(p);feitos+=1;fl=np.array(fl,float);t=fl-nn*(fl@nn);t=un(t) if np.linalg.norm(t)>.12 else un(np.cross(nn,[1,0,.1]))
        T=un(t+nn*sair+R0.normal(0,.09,3));q=R0.uniform(.8,1.2);D.mecha(g,p-T*comp*.12-nn*.05,T,nn,larg*q,comp*q,larg*.26,var(cor,3),pt)
def marca(g,es,pts,larg,cor=CI,sobe=.07):
    """Risco de luz colado na pele, mais largo no meio."""
    pp=[]
    for o,d in pts:
        p,n=tocar(es,o,d)
        if p is not None: pp.append((p+n*sobe,n))
    for i in range(len(pp)-1):
        (a,n1),(b,n2)=pp[i],pp[i+1];t=(i+.5)/(len(pp)-1);w=larg*(.22+.78*math.sin(math.pi*t));c=np.linalg.norm(b-a)
        if c>1.4 or c<1e-3: continue
        z=un(b-a);y=un((n1+n2)/2-z*(((n1+n2)/2)@z));elip(g,(w,.13,c*1.6),(a+b)/2,cor,np.column_stack([np.cross(y,z),y,z]),"Neon",nome="Marca")
def lado(s,yz,x=5.): return [((s*x,y,z),(-s,0,0)) for y,z in yz]
def espiral(y0,z0,r,ini,volta,n=16,fecha=.72): return [(y0+r*(1-fecha*i/(n-1))*math.sin(math.radians(ini+volta*i/(n-1))),z0+r*(1-fecha*i/(n-1))*math.cos(math.radians(ini+volta*i/(n-1)))) for i in range(n)]
def linha(a,b,n=8,arco=0.): return [(a[0]+(b[0]-a[0])*i/(n-1)+arco*math.sin(math.pi*i/(n-1)),a[1]+(b[1]-a[1])*i/(n-1)) for i in range(n)]
def contar():
    import sys;G=sys.modules.get('malhas') or sys.modules.get('__main__');return len(getattr(G,'MECHAS',[]))
def kira():
    D.L.clear();C="Corpo";E=lambda t,p,c=BR,r=None,g=C:elip(g,t,p,c,r)
    # tronco de lobo: peito fundo, cernelha alta, cintura fina
    E((3.9,4.7,4.6),(0,5.45,-1.35));E((3.3,3.7,4.6),(0,5.6,1.1),LI);E((3.5,3.7,3.5),(0,5.55,2.9));E((3.7,3.4,4.2),(0,6.75,-1.7),BR,eul(20,0,0));E((3.1,3.0,3.8),(0,6.9,-2.9),BR,eul(12,0,0))
    E((2.6,2.6,4.6),(0,4.5,.6),SO)
    for s in(-1,1): E((1.7,3.7,2.7),(s*1.35,5.2,-1.75),BR,eul(12,0,s*5));E((1.75,3.6,3.2),(s*1.25,5.2,2.85),BR,eul(-14,0,s*5))
    corpo=elipses(C)
    def r_corpo(p,n):
        x,y,z=p;juba=z<-1.0 or (y>6.6 and z<.4)
        if juba:
            # juba: cheia no pescoço e no peito, caindo para trás e para baixo
            if abs(n[0])>.45 and -2.9<z<.1 and y<6.5: return None      # ombro limpo para as marcas
            fl=(n[0]*.35,-.85 if n[1]<.6 else -.1,.9 if z>-3.2 else .25);baixo=max(0,-n[1]);c=2.3 if n[1]>-.2 else 1.8
            return fl,c*1.25,1.15,.34,mix(BR,SO,.75*baixo+.12),(255,255,255) if n[1]>-.3 else LI
        if abs(n[0])>.62 and 1.5<z<4.3 and 3.6<y<6.9: return None   # coxa limpa
        if n[1]<-.55: return (0,-.6,.7),1.35,.85,.24,SO,LI
        return (n[0]*.2,-.35,1),2.0,1.0,.2,mix(BR,SO,.35*max(0,-n[1])+.06),RO if n[1]>.3 else BR
    pelo(C,430,r_corpo,.5)
    # marcas do ombro e da coxa
    for s in(-1,1):
        for q,w in((espiral(5.6,-1.6,1.15,60,330),.26),(linha((6.6,-.5),(4.3,-.6),9,0),.2),(linha((4.2,-2.6),(3.5,-1.2),7,-.25),.2),(linha((5.0,-3.0),(4.4,-2.2),5),.17),
                    (espiral(5.7,3.0,1.25,120,-340),.28),(linha((6.7,2.0),(4.2,2.1),9),.2),(linha((4.6,4.1),(3.7,2.7),7,-.2),.2),(linha((6.5,4.1),(5.6,4.35),5),.17)): marca(C,corpo,lado(s,q),w)
        for z in(-.2,.55,1.3): marca(C,corpo,lado(s,linha((6.5,z),(5.6,z+.5),5,.1)),.17,CIC,.55)
    # gargantilha da cachorra, azul-acinzentada, com a lua e fios de contas
    Rk=eul(-38,0,0)
    for i in range(30):
        a=2*math.pi*i/30;bloco(C,(.5,.5,.24),np.array([0,6.75,-3.45])+Rk@np.array([2.1*math.cos(a),0,2.0*math.sin(a)]),(88,104,142),Rk@eul(0,-math.degrees(a)+90,0),"Fabric",nome="Coleira")
    m=np.array([0,5.0,-5.05])
    for k in range(13): t=(k+.5)/13;a=math.radians(60+270*t);w=.36*math.sin(math.pi*t)**.8+.06;bloco(C,(w,.3,.16),m+np.array([(.62-w/2)*math.cos(a),(.62-w/2)*math.sin(a),0]),CIC,eul(0,0,math.degrees(a)),"Neon",nome="Lua")
    bloco(C,(.16,.5,.2),m+[0,.8,.1],(206,214,236),None,"Metal",nome="Fivela")
    for s,n in((-1,7),(1,8)):
        for f in(0,1):
            for i in range(n-2*f):
                p=np.array([s*(1.15+.62*f+.05*i),5.85-.42*i-.1*f,-4.55+.45*f+.05*math.sin(i*1.4)])
                if i%3==2: elip(C,(.34,.34,.34),p,(206,214,236),None,"Metal",nome="Conta")
                else: elip(C,(.24,.4,.24),p,CI if i%2 else (40,130,214),None,"Neon" if i%2 else "SmoothPlastic",nome="Conta")
            i=n-2*f;tri(C,(s*(1.15+.62*f+.05*i),5.95-.42*i-.1*f,-4.55+.45*f),(0,-1,0),(0,0,-1),.3,.85,.12,CI,"Neon",nome="Fita")
    # ---------------------------------------------------------------- cabeça baixa, encarando
    ini=len(D.L);im=contar();g="Cabeca";h=np.array([0,7.5,-5.45]);Rh=eul(-14,0,0);Z=1.27;H=lambda t,p,c=BR,r=None,m="SmoothPlastic",n="Forma":elip(g,t,h+Rh@np.array(p,float),c,Rh if r is None else Rh@r,m,nome=n)
    H((3.5,2.8,2.9),(0,.15,.25));H((2.6,1.5,2.0),(0,.75,-.45));H((2.7,2.5,2.8),(0,-.1,1.4))
    for s in(-1,1): H((1.3,1.35,1.9),(s*.88,-.35,-.35),BR);H((1.15,.5,1.1),(s*.66,.55,-1.0),BR,eul(-16,-s*18,s*20))
    H((1.75,1.35,1.9),(0,-.3,-1.2));H((1.15,.95,2.2),(0,-.32,-1.85));H((.8,.55,2.0),(0,.02,-1.7),BR,eul(-9,0,0));H((.92,.42,1.9),(0,-.92,-1.6),SO,eul(7,0,0))
    cab=elipses(g)
    H((.58,.46,.46),(0,-.08,-3.06),PRE,n="Nariz");H((.18,.1,.1),(-.1,.08,-3.24),(170,172,190),n="Brilho")
    H((.62,.12,1.6),(0,-.72,-1.95),(120,52,74),eul(3,0,0),n="Lingua")
    for s in(-1,1):
        for k,(z,c) in enumerate(((-2.7,.36),(-2.35,.18),(-2.05,.18),(-1.75,.16))): tri(g,h+Rh@np.array([s*(.3+.05*k),-.6,z]),Rh@np.array([0,-1,0]),(0,0,-1),.17,c,.12,(252,250,244),nome="Dente")
        # olho estreito e aceso, com a sombra do pelo em cima
        r=eul(-6,-s*30,s*24);H((.86,.5,.34),(s*.8,.18,-1.44),(40,44,72),r,n="Orbita");H((.66,.3,.32),(s*.81,.16,-1.52),CI,r,"Neon","Olho");H((.2,.26,.2),(s*.75,.15,-1.63),(240,254,255),r,"Neon","Brilho");
        tri(g,h+Rh@np.array([s*.35,.33,-1.68]),Rh@np.array([s*1,.52,.35]),Rh@np.array([0,.6,-1]),.4,1.25,.2,BR,nome="Pelo")
        # orelhas em pé, ponta escura
        d=Rh@np.array([s*.34,1,.12]);b=h+Rh@np.array([s*.95,.95,.35]);n=Rh@np.array([s*.25,.05,-1])
        D.mecha(g,b,d,n,1.5,2.3,.34,BR,(34,32,50));tri(g,b+d*.1+n*.24,d,n,.82,1.5,.14,(226,190,212),nome="Orelha")
        for k in range(5): D.mecha(g,b+np.array([(k-2)*.22,-.05,-.18]),d+np.array([(k-2)*.12,0,-.28]),n,.32,1.05,.12,LI,BR)
    def r_cab(p,n):
        q=Rh.T@(p-h);x,y,z=q
        if z<-.75 or (n@(Rh@np.array([0,0,-1.]))>.62): return None
        fl=Rh@np.array([np.sign(x)*(.5 if abs(x)>.5 else .1),-.5 if y<.6 else .1,1.0]);c=1.7 if abs(x)>.8 else 1.35
        return fl,c,.86,.3,mix(BR,SO,.6*max(0,-n[1])+.05),(255,255,255)
    pelo(g,150,r_cab)
    # colarinho da face: mechas grandes que abrem para os lados
    for s in(-1,1):
        for i in range(7): D.mecha(g,h+Rh@np.array([s*(1.4+.03*i),.55-.3*i,-.05+.08*i]),Rh@np.array([s*.95,-.12-.17*i,.55]),Rh@np.array([s*.4,.35,-1]),.95,2.5-.1*i,.24,BR,(255,255,255) if i<5 else LI)
    # marcas da testa e das bochechas
    fr=lambda L:[(h+Rh@np.array([x,y,-5.]),Rh@np.array([0,0,1.])) for x,y in L]
    ci=lambda L:[(h+Rh@np.array([x,5.,z]),Rh@np.array([0,-1.,0])) for x,z in L]
    seg=lambda a,b,n=6:[(a[0]+(b[0]-a[0])*i/(n-1),a[1]+(b[1]-a[1])*i/(n-1)) for i in range(n)]
    for s in(-1,1):
        marca(g,cab,ci(seg((0,-1.45),(s*.42,-.85))),.17);marca(g,cab,ci(seg((s*.42,-.85),(0,-.1))),.17);marca(g,cab,ci(seg((s*.62,-1.0),(s*.3,.1))),.14,CIC)
        marca(g,cab,fr(seg((s*1.0,.02),(s*1.42,.75),7)),.17);marca(g,cab,fr(seg((s*.72,-.22),(s*1.3,-.55),6)),.14,CIC);marca(g,cab,fr(seg((s*.6,-.4),(s*1.05,-.85),5)),.12)
    marca(g,cab,ci(seg((0,-1.25),(0,-.75),4)),.24,CIC)
    for p in D.L[ini:]: p.pos=h+(p.pos-h)*Z;p.tam=p.tam*Z
    import malhas as G
    for m in G.MECHAS[im:]: m['base']=h+(m['base']-h)*Z;m['larg']*=Z;m['comp']*=Z
    # ---------------------------------------------------------------- pernas
    for n,(x,y,z) in PR.items():
        if not n.startswith("Perna"): continue
        F=lambda t,p,c=BR,r=None,m="SmoothPlastic",nm="Forma":elip(n,t,np.array([x,0,z])+np.array(p,float),c,r,m,nome=nm)
        if z<0: F((1.7,3.0,1.9),(0,4.1,0));F((1.2,2.9,1.3),(0,2.5,-.02));F((1.05,1.7,1.1),(0,1.2,-.1),LI)
        else: F((1.8,3.1,2.6),(0,4.3,.05),BR,eul(-16,0,0));F((1.25,2.5,1.5),(0,2.75,.5),BR,eul(28,0,0));F((1.0,2.1,1.05),(0,1.35,.6),LI,eul(-10,0,0))
        zp=-.35 if z<0 else .2;F((1.5,.95,1.95),(0,.46,zp),BR)
        for k in range(4): u=k-1.5;F((.46,.6,.8),(u*.35,.34,zp-.82+abs(u)*.12),BR,nm="Dedo");tri(n,np.array([x+u*.35,.3,z+zp-1.16+abs(u)*.12]),(0,-.32,-1),(0,1,0),.18,.42,.16,(58,62,92),nome="Garra")
        es=elipses(n);s=np.sign(x)
        def r_p(p,nn):
            if p[1]<.8 or p[1]>4.9 or nn[0]*s>.5 and p[1]>1.6: return None
            return (0,-1,.5),1.05 if p[1]<2.4 else 1.3,.68,.16,mix(BR,SO,.15),BR
        pelo(n,58,r_p)
        for i in range(9): a=2*math.pi*i/9;d=np.array([math.cos(a),0,math.sin(a)]);D.mecha(n,np.array([x,1.15,z+(.5 if z>0 else -.1)])+d*.42,d*.55+np.array([0,-1,.1]),d,.46,.95,.14,BR,(255,255,255))
        base=z+(.3 if z>0 else 0)
        for k,(a,b) in enumerate(((4.0,3.4),(3.4,2.8),(2.8,2.25),(2.2,1.75))): marca(n,es,lado(s,linha((a,base-.75+.1*k),(b,base+.45),6,-.1)),.2-.02*k,CI if k%2==0 else CIC)
    # ---------------------------------------------------------------- nove caudas cheias
    for k in range(9):
        c=f"Cauda{k+1}";an=math.radians(ANG[k]);cent=1-abs(k-4)/4;q=np.array(PR[c],float);N=13;L=8.6+1.6*cent
        lad=np.array([math.sin(an),0,0]);pts=[q]
        for i in range(N):
            t=i/(N-1);v=un(np.array([math.sin(an)*(.35+1.15*t),1.0*math.cos(an)*(1-t*.9)+.3+.25*math.sin(t*5.2),(1.0-.12*t)*(.75+.35*(k%2))])+lad*.55);pts.append(pts[-1]+v*L/N)
        rr=lambda t:(.3+.8*math.sin(math.pi*min(1,t/.62)*.5)**1.2)*(1 if t<.55 else max(.12,1-((t-.55)/.45)**1.7*.9))
        for i in range(N):
            t=(i+.5)/N;v=un(pts[i+1]-pts[i]);x=un(np.cross([0,1,0],v)) if abs(v[1])<.95 else np.array([1.,0,0]);R=np.column_stack([x,np.cross(v,x),v]);cor=mix(LI,BR,min(1,t*2.2));elip(c,(rr(t)*1.75,rr(t)*1.75,L/N*2.1),(pts[i]+pts[i+1])/2,cor,R)
            m=4+int(3.2*rr(t))
            for j in range(m):
                a=2*math.pi*(j+.5*(i%2)+R0.uniform(-.2,.2))/m;d=R[:,0]*math.cos(a)+R[:,1]*math.sin(a);pt=mix((255,255,255),(96,196,255),max(0,(t-.5)/.5)) if t>.5 else ((255,255,255) if d[1]>-.3 else SO)
                D.mecha(c,pts[i]+d*rr(t)*.68,v+d*(.42-.18*t),d,.95*(.55+rr(t)*.5),2.5*(.7+.3*rr(t)),.2,mix(cor,SO,.55*max(0,-d[1])),pt)
        bloco(c,(.2,.2,.2),pts[-1],CIC,tr=1,nome="PontaDaCauda")
    return fim()
