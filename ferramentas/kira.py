"""Kira, quarta versão: loba-kitsune branca e peluda, cabeça baixa, marcas ciano e
nove caudas cheias. Segue a imagem de referência do Vitor (30/12) e a coleira da cachorra."""
from detalhe import *
import detalhe as D, escultor as ES
BR=(250,249,255);SO=(160,188,240);LI=(208,222,250);RO=(255,240,248);CI=(70,214,255);CIC=(176,242,255);PRE=(26,24,34);ESC=(74,72,96)
PR=dict(Corpo=(0,4.9,.4),Cabeca=(0,7.3,-3.3),PernaFE=(-1.35,4.6,-1.9),PernaFD=(1.35,4.6,-1.9),PernaTE=(-1.3,4.7,3.0),PernaTD=(1.3,4.7,3.0))
ANG=[-104,-80,-54,-27,0,27,54,80,104]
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
def marca(g,es,pts,larg,cor=CI,sobe=.09):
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
    # crânio largo e baixo, focinho em cunha: de frente lê como lobo, não como bola
    H((3.3,2.2,2.7),(0,.12,.35));H((2.5,1.0,2.2),(0,.72,-.25),BR,eul(-10,0,0));H((2.9,2.5,2.8),(0,-.1,1.5))
    for s in(-1,1): H((1.35,1.15,1.9),(s*.98,-.32,-.1),BR,eul(0,s*16,0));H((1.0,.42,1.25),(s*.62,.52,-1.0),BR,eul(-20,-s*20,s*24))
    H((1.7,1.15,1.7),(0,-.2,-1.05));H((1.12,.78,1.7),(0,-.26,-1.75));H((.78,.62,.9),(0,-.24,-2.35));H((.7,.42,1.9),(0,.08,-1.45),BR,eul(-13,0,0));H((.86,.34,1.7),(0,-.86,-1.4),SO,eul(9,0,0))
    cab=elipses(g)
    H((.42,.3,.32),(0,-.1,-2.74),PRE,n="Nariz");H((.12,.06,.06),(-.07,-.01,-2.88),(170,172,190),n="Brilho")
    H((.6,.13,1.35),(0,-.7,-1.65),(96,40,62),eul(4,0,0),n="Lingua")
    for s in(-1,1):
        # canto da boca puxado para trás, rosnando
        for k in range(5): H((.1,.1,.34),(s*(.36+.085*k),-.62+.015*k*k,-2.1+.27*k),PRE,eul(0,s*16,0),n="Boca")
        for k,(z,c) in enumerate(((-2.3,.3),(-2.02,.14),(-1.8,.14),(-1.58,.12))): tri(g,h+Rh@np.array([s*(.27+.05*k),-.56,z]),Rh@np.array([0,-1,0]),(0,0,-1),.13,c,.1,(252,250,244),nome="Dente")
        # olho em fenda, inclinado e aceso, enterrado debaixo da sobrancelha
        r=eul(-4,-s*38,s*30);H((.86,.3,.3),(s*.78,.2,-1.36),(30,38,74),r,n="Orbita");H((.62,.15,.3),(s*.79,.2,-1.45),(150,246,255),r,"Neon","Olho")
        for k in range(3): D.mecha(g,h+Rh@np.array([s*(.34+.26*k),.4+.13*k,-1.62+.16*k]),Rh@np.array([s*.8,.5+.1*k,.75]),Rh@np.array([s*.2,.8,-1]),.42,1.15,.2,BR,(255,255,255))
        # luz que escapa do olho para trás, como na referência
        for k in range(4): D.mecha(g,h+Rh@np.array([s*(1.1+.2*k),.4+.2*k,-1.12+.2*k]),Rh@np.array([s*.6,.75,.8]),Rh@np.array([s*.7,.2,-1]),.17-.03*k,.75,.08,CIC if k<2 else CI,None,"Neon")
        # orelha em concha: costas escuras na ponta, forro sombrio e tufo por dentro
        d=un(Rh@np.array([s*.42,1,.22]));b=h+Rh@np.array([s*1.0,.75,.4]);n=un(Rh@np.array([s*.45,.05,-1]));w=un(np.cross(d,n))
        D.mecha(g,b,d,n,1.75,2.35,.8,BR,(40,40,62));tri(g,b+d*.25+n*.36,d,n,1.0,1.45,.16,(112,104,142),nome="Orelha")
        for k in range(7): u=(k-3)/3;D.mecha(g,b+w*u*.62+n*.34-d*.1,d*1.0+w*u*.1+n*.22,n,.3,1.25-.35*abs(u),.1,(255,255,255),BR)
        for k in range(6): u=(k-2.5)/2.5;D.mecha(g,b+w*u*.75-n*.1-d*.1,d*.7+w*u*.8-n*.5,-n,.5,1.0,.16,BR,LI)
    def r_cab(p,n):
        q=Rh.T@(p-h);x,y,z=q;nl=Rh.T@n
        if z<-1.25 or (-.1<y<.55 and .38<abs(x)<1.2 and z<-.95): return None     # focinho e olhos limpos
        frente=z<-.35;fl=Rh@np.array([np.sign(x)*(.75 if abs(x)>.55 else .12),-.55 if y<.3 else .22,1.0])
        if frente: return fl,.95,.5,.4,mix(BR,SO,.55*max(0,-nl[1])+.03),(255,255,255)
        return fl,1.6 if abs(x)>.8 else 1.15,.74,.32,mix(BR,SO,.6*max(0,-nl[1])+.05),(255,255,255)
    pelo(g,270,r_cab,.4)
    # colarinho da face: três voltas de mechas que abrem para os lados e escondem o pescoço
    for s in(-1,1):
        for v in range(3):
            for i in range(8): D.mecha(g,h+Rh@np.array([s*(1.5+.14*v-.02*abs(i-3)),.75-.3*i,-.5+.5*v+.05*i]),Rh@np.array([s*(1.05-.1*v),.12-.19*i,.45+.22*v]),Rh@np.array([s*.4,.35,-1]),.8,1.5+.5*v-.06*i,.22,mix(BR,SO,.07*i),(255,255,255) if i<5 else LI)
    for i in range(7): D.mecha(g,h+Rh@np.array([(i-3)*.28,-.95,-.75+.09*abs(i-3)]),Rh@np.array([(i-3)*.1,-1,.35]),Rh@np.array([0,-.2,-1]),.5,1.25,.18,LI,BR)
    # marcas da testa e das bochechas
    fr=lambda L:[(h+Rh@np.array([x,y,-5.]),Rh@np.array([0,0,1.])) for x,y in L]
    ci=lambda L:[(h+Rh@np.array([x,5.,z]),Rh@np.array([0,-1.,0])) for x,z in L]
    seg=lambda a,b,n=6:[(a[0]+(b[0]-a[0])*i/(n-1),a[1]+(b[1]-a[1])*i/(n-1)) for i in range(n)]
    for s in(-1,1):
        marca(g,cab,ci(seg((0,-1.5),(s*.4,-.95))),.13);marca(g,cab,ci(seg((s*.4,-.95),(0,-.3))),.13);marca(g,cab,ci(seg((s*.62,-1.0),(s*.3,-.05))),.1,CIC)
        marca(g,cab,fr(seg((s*.72,-.22),(s*1.3,-.55),6)),.14,CIC);marca(g,cab,fr(seg((s*.6,-.4),(s*1.05,-.85),5)),.12)
    marca(g,cab,ci(seg((0,-1.25),(0,-.8),4)),.17,CIC)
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
            t=i/(N-1);v=un(np.array([math.sin(an)*(.7+1.35*t),1.25*math.cos(an)*(1-t*.35)+.22+.3*math.sin(t*5.2),(.95-.35*t)*(.8+.25*(k%2))])+lad*.6);pts.append(pts[-1]+v*L/N)
        rr=lambda t:(.26+.6*math.sin(math.pi*min(1,t/.62)*.5)**1.2)*(1 if t<.55 else max(.12,1-((t-.55)/.45)**1.7*.9))
        for i in range(N):
            t=(i+.5)/N;v=un(pts[i+1]-pts[i]);x=un(np.cross([0,1,0],v)) if abs(v[1])<.95 else np.array([1.,0,0]);R=np.column_stack([x,np.cross(v,x),v]);cor=mix(LI,BR,min(1,t*2.2));elip(c,(rr(t)*1.75,rr(t)*1.75,L/N*2.1),(pts[i]+pts[i+1])/2,cor,R)
            m=4+int(3.2*rr(t))
            for j in range(m):
                a=2*math.pi*(j+.5*(i%2)+R0.uniform(-.2,.2))/m;d=R[:,0]*math.cos(a)+R[:,1]*math.sin(a);pt=mix((255,255,255),(64,176,255),min(1,max(0,(t-.5)/.42))) if t>.5 else ((255,255,255) if d[1]>-.3 else SO)
                D.mecha(c,pts[i]+d*rr(t)*.68,v+d*(.42-.18*t),d,.95*(.55+rr(t)*.5),2.5*(.7+.3*rr(t)),.2,mix(cor,SO,.55*max(0,-d[1])),pt)
        bloco(c,(.2,.2,.2),pts[-1],CIC,tr=1,nome="PontaDaCauda")
    return fim()
