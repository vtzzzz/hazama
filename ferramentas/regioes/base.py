"""Base das regiões: terreno em mapa de altura, peças de cenário e um visualizador com sol, sombra e névoa."""
import sys,os,math,numpy as np
AQ=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,os.path.dirname(AQ))
_c=os.getcwd();_a=sys.argv;sys.argv=['x'];from modelos import P,eul,alinhar,eixo,un,mix;sys.argv=_a;os.chdir(_c)
from scipy.ndimage import gaussian_filter,map_coordinates
from numba import njit
from PIL import Image
PASSO=4;N=113;MEIO=(N-1)*PASSO/2          # 448 studs de lado
MATS=['Grass','LeafyGrass','Rock','Slate','Basalt','Sand','Snow','Ground','Mud','Limestone','Glacier','CrackedLava','Cobblestone','Sandstone','Pavement','Glacier']
xs=np.linspace(-MEIO,MEIO,N);X,Z=np.meshgrid(xs,xs)          # H[linha z][coluna x]
def ruido(sem,esc):
    r=np.random.default_rng(sem).normal(size=(N+60,N+60));g=gaussian_filter(r,esc)[30:-30,30:-30];return g/np.abs(g).max()
def suave(a,b,v): t=np.clip((v-a)/(b-a),0,1);return t*t*(3-2*t)
def dist(pts):
    """Distância de cada célula até uma linha de pontos."""
    d=np.full(X.shape,1e9)
    for (x0,z0),(x1,z1) in zip(pts,pts[1:]):
        dx,dz=x1-x0,z1-z0;t=np.clip(((X-x0)*dx+(Z-z0)*dz)/(dx*dx+dz*dz+1e-9),0,1);d=np.minimum(d,np.hypot(X-x0-t*dx,Z-z0-t*dz))
    return d
class Regiao:
    def __init__(s,nome,semente):
        s.nome=nome;s.rng=np.random.default_rng(semente);s.L=[];s.agua=None;s.H=np.zeros((N,N));s.M=np.zeros((N,N),int);s.luzes=[];s.g='Cenario';s.livre=[];s.inicio=(0,190)
    # --- terreno
    def ilha(s,raio=212,fundo=-46,borda=16,sem=1):
        """Corta o terreno num contorno irregular; fora dele não há chão."""
        a=np.arctan2(Z,X);r=np.hypot(X,Z);R=raio+borda*(np.sin(a*3+sem)*.5+np.sin(a*7+sem*2)*.3)+ruido(sem+90,5)*borda*.5-borda
        s.fora=r>R;return R-r
    def h(s,x,z): return float(map_coordinates(s.H,[[(z+MEIO)/PASSO],[(x+MEIO)/PASSO]],order=1,mode='nearest')[0])
    def plano(s,x,z,r,alt=None,rampa=16,mat=None):
        alt=s.h(x,z) if alt is None else alt;d=np.hypot(X-x,Z-z);k=1-suave(r,r+rampa,d);s.H=s.H*(1-k)+alt*k
        if mat is not None: s.M[d<r]=MATS.index(mat)
        s.livre.append((x,z,r+3));return alt
    def trilha(s,pts,larg=5,mat='Ground',nivela=True):
        d=dist(pts)
        if nivela: k=1-suave(larg,larg+12,d);s.H=s.H*(1-k)+gaussian_filter(s.H,3.2)*k
        s.M[d<larg]=MATS.index(mat);s.livre+= [(x0+(x1-x0)*t,z0+(z1-z0)*t,larg+3) for (x0,z0),(x1,z1) in zip(pts,pts[1:]) for t in np.linspace(0,1,max(2,int(math.hypot(x1-x0,z1-z0)/7)))]
    def rampa(s,pts,larg=5,mat='Slate',borda=12):
        """Caminho que sobe a encosta: pontos (x,z,altura) ligados sem degrau."""
        melhor=np.full(X.shape,1e9);alt=np.zeros(X.shape)
        for (x0,z0,a0),(x1,z1,a1) in zip(pts,pts[1:]):
            dx,dz=x1-x0,z1-z0;t=np.clip(((X-x0)*dx+(Z-z0)*dz)/(dx*dx+dz*dz),0,1);d=np.hypot(X-x0-t*dx,Z-z0-t*dz);k=d<melhor;melhor=np.where(k,d,melhor);alt=np.where(k,a0+(a1-a0)*t,alt)
        k=1-suave(larg,larg+borda,melhor);s.H=s.H*(1-k)+alt*k;s.M[melhor<larg]=MATS.index(mat);s.livre+=[(x0+(x1-x0)*t,z0+(z1-z0)*t,larg+4) for (x0,z0,_),(x1,z1,_) in zip(pts,pts[1:]) for t in np.linspace(0,1,9)]
    def mat(s,onde,nome): s.M[onde]=MATS.index(nome)
    def incl(s): gz,gx=np.gradient(s.H,PASSO);return np.hypot(gx,gz)
    def pode(s,x,z,folga=0): return all((x-a)**2+(z-b)**2>(r+folga)**2 for a,b,r in s.livre)
    def espalha(s,n,f,raio=195,folga=0,sep=0,cond=None,tent=60,dentro=0):
        """Espalha n coisas sem cair em caminho, prédio ou água."""
        ps=[]
        for _ in range(n*tent):
            if len(ps)>=n: break
            a=s.rng.uniform(0,2*math.pi);r=dentro+(raio-dentro)*math.sqrt(s.rng.uniform());x,z=r*math.cos(a),r*math.sin(a)
            i,j=int((z+MEIO)/PASSO),int((x+MEIO)/PASSO)
            if s.fora[i,j] or s.fora[min(N-1,i+2),j] or s.fora[max(0,i-2),j] or s.fora[i,min(N-1,j+2)] or s.fora[i,max(0,j-2)] or not s.pode(x,z,folga): continue
            y=s.h(x,z)
            if s.agua is not None and y<s.agua+.6 and cond is None: continue
            if cond and not cond(x,y,z): continue
            if sep and any((x-a)**2+(z-b)**2<sep*sep for a,b in ps): continue
            ps.append((x,z));f(x,y,z)
        return ps
    # --- peças
    def p(s,f,t,pos,cor,rot=None,mat='SmoothPlastic',tr=0.,n='Forma',var=5):
        d=s.rng.uniform(-var,var) if mat!='Neon' else 0;s.L.append(P(s.g,f,t,pos,rot,tuple(c+d for c in cor),mat,tr,n));return s.L[-1]
    def b(s,t,pos,cor,rot=None,mat='SmoothPlastic',tr=0.,n='Forma'): return s.p('Block',t,pos,cor,rot,mat,tr,n)
    def cil(s,d,alt,pos,cor,mat='SmoothPlastic',n='Forma',rot=None,tr=0.): return s.p('Cylinder',(alt,d,d),pos,cor,(np.eye(3) if rot is None else rot)@eul(0,0,90),mat,tr,n)
    def el(s,t,pos,cor,rot=None,mat='Grass',n='Folha',tr=0.): return s.p('Elip',t,pos,cor,rot,mat,tr,n)
    def viga(s,a,b,esp,cor,mat='Wood',n='Forma',forma='Block',tr=0.):
        a=np.array(a,float);b=np.array(b,float);d=b-a;c=np.linalg.norm(d);R=alinhar([0,0,1],d)
        if forma=='Cylinder': return s.p('Cylinder',(c+.2,esp,esp),(a+b)/2,cor,alinhar([1,0,0],d),mat,tr,n)
        return s.p('Block',(esp,esp,c+.2),(a+b)/2,cor,R,mat,tr,n)
    def luz(s,pos,cor,alcance=22,forca=1.2): s.luzes.append((s.g,tuple(pos),cor,alcance,forca))
    def aba(s,c,W0,D0,W1,D1,H,esp,cor,mat='Slate',n='Telhado',R=None):
        """Anel de telhado: quatro trapézios, do retângulo W0 x D0 embaixo ao W1 x D1 em cima."""
        c=np.array(c,float);R=np.eye(3) if R is None else R
        for k in range(4):
            q=R@eul(0,90*k,0);(w0,w1,d0,d1)=(W0,W1,D0,D1) if k%2==0 else (D0,D1,W0,W1)
            u=np.array([1.,0,0]);v=np.array([0,H,-(d0-d1)/2]);L=np.linalg.norm(v);v/=L;nn=np.cross(u,v)
            m=np.array([0,H/2,(d0+d1)/4]);w1>.45 and s.b((w1,L,esp),c+q@m,cor,q@np.column_stack([u,v,nn]),mat,0,n)
            t=(w0-w1)/2
            if t>.1:
                for e in(-1,1):
                    Zz=-e*u;Xx=np.cross(v,Zz);s.p('Wedge',(esp,L,t),c+q@(m+e*u*(w1/2+t/2)),cor,q@np.column_stack([Xx,v,Zz]),mat,0.,n)
    def telhado(s,x,y,z,W,D,alt,cor,cr,ang=0,esp=.7,pico=True,beiral=1.18):
        """Telhado oriental de duas águas curvas, com cumeeira e pontas levantadas."""
        R=eul(0,ang,0);c=np.array([x,y,z],float);k=.62
        a0=(W*beiral,D*beiral);a1=(W*k,D*k);a2=(max(W-D*.95,1.2),.6) if W>=D else (.6,max(D-W*.95,1.2))
        s.aba(c,*a0,*a1,alt*.34,esp,cor,R=R);s.aba(c+[0,alt*.34,0],*a1,*a2,alt*.66,esp,cor,R=R)
        for sx in(-1,1):
            for sz in(-1,1):
                q=lambda a,yy:c+R@np.array([sx*a[0]/2,yy,sz*a[1]/2]);s.viga(q(a0,.15),q(a1,alt*.34+.3),.8,cr,'Metal','Telhado');s.viga(q(a1,alt*.34+.3),q(a2,alt+.3),.7,cr,'Metal','Telhado')
                s.viga(q(a0,.1),q((a0[0]*1.09,a0[1]*1.09),1.5),.75,cr,'Metal','Telhado')
        if pico: s.b((a2[0]+1.6,1.1,1.1) if W>=D else (1.1,1.1,a2[1]+1.6),c+[0,alt+.5,0],cr,R,'Metal',0,'Telhado')
    def casa(s,x,z,W=18,D=14,alt=8,ang=0,par=(226,214,190),mad=(92,58,40),tel=(58,66,82),cr=(176,140,74),y=None,luz=(255,196,110),andares=1,base=1.6,pedra=(120,118,122)):
        """Casa de madeira e papel, com varanda, porta e janelas acesas."""
        y=s.h(x,z) if y is None else y;R=eul(0,ang,0);c=np.array([x,y,z],float);q=lambda a,b,d:c+R@np.array([a,b,d],float)
        s.b((W+6,base+4,D+6),q(0,base/2-2,0),pedra,R,'Slate');s.b((8,base*.5+1,3),q(0,base*.25-.5,D/2+4),pedra,R,'Slate')
        yy=base
        for k in range(andares):
            w,d,a=W*(1-.24*k),D*(1-.24*k),alt*(1-.12*k)
            s.b((w,a,d),q(0,yy+a/2,0),par,R,'SmoothPlastic')
            for sx in(-1,1):
                for sz in(-1,1): s.b((.9,a+.2,.9),q(sx*w/2,yy+a/2,sz*d/2),mad,R,'Wood')
            for sz in(-1,1):
                s.b((w+.6,.7,.7),q(0,yy+a*.94,sz*d/2),mad,R,'Wood');s.b((w+.6,.7,.7),q(0,yy+.35,sz*d/2),mad,R,'Wood')
                for i in range(max(2,int(w/6))):
                    px=(i-(max(2,int(w/6))-1)/2)*w/max(2,int(w/6))
                    if k==0 and sz==1 and abs(px)<2.6 : continue
                    s.b((2.9,a*.42,.3),q(px,yy+a*.54,sz*(d/2+.08)),luz,R,'Neon');s.b((.25,a*.44,.4),q(px,yy+a*.54,sz*(d/2+.12)),mad,R,'Wood');s.b((3.1,.25,.4),q(px,yy+a*.54,sz*(d/2+.12)),mad,R,'Wood')
            if k==0: s.b((4.4,a*.72,.4),q(0,yy+a*.36,d/2+.1),mad,R,'Wood')
            else: s.b((w*1.24,.4,d*1.24),q(0,yy+.1,0),mad,R,'Wood')
            yy+=a;ult=k==andares-1;s.telhado(*q(0,yy-.2,0),w*1.12,d*1.12,(d*.52 if ult else a*.36),tel,cr,ang) if ult else s.aba(q(0,yy-.2,0),w*1.42,d*1.42,w*.8,d*.8,a*.32,.7,tel,R=R)
        s.livre.append((x,z,max(W,D)*.75));s.luz(q(0,base+alt*.6,D/2+3),luz,26,1)
    def pagode(s,x,z,L=22,n=5,alt=9,par=(222,210,186),mad=(150,44,34),tel=(48,58,72),cr=(212,166,76),y=None,luz=(255,190,104)):
        y=s.h(x,z) if y is None else y;s.b((L*1.6,6,L*1.6),(x,y-1.4,z),(118,116,122),None,'Slate');s.b((L*1.35,1.4,L*1.35),(x,y+2.2,z),(136,132,134),None,'Slate');yy=y+2.8
        for k in range(n):
            w=L*(1-.13*k);a=alt*(1-.07*k);s.b((w*.86,a,w*.86),(x,yy+a/2,z),par)
            for sx in(-1,1):
                for sz in(-1,1): s.cil(1.1,a+.3,(x+sx*w*.45,yy+a/2,z+sz*w*.45),mad,'Wood')
            for r in range(4):
                R=eul(0,90*r,0);s.b((w*.3,a*.55,.4),np.array([x,yy+a*.45,z])+R@np.array([0,0,w*.435]),luz,R,'Neon');s.b((w*.94,.6,.6),np.array([x,yy+a*.95,z])+R@np.array([0,0,w*.45]),mad,R,'Wood');s.b((w*1.02,.25,.35),np.array([x,yy+1.9,z])+R@np.array([0,0,w*.51]),mad,R,'Wood')
            yy+=a
            if k<n-1: s.aba((x,yy-.4,z),w*1.52,w*1.52,w*.82,w*.82,a*.36,.7,tel);[s.viga((x+sx*w*.76,yy-.3,z+sz*w*.76),(x+sx*w*.85,yy+1.1,z+sz*w*.85),.7,cr,'Metal') for sx in(-1,1) for sz in(-1,1)]
            else: s.telhado(x,yy-.4,z,w*1.3,w*1.3,a*.9,tel,cr,0);s.cil(.8,12,(x,yy+a*.9+4,z),cr,'Metal');[s.cil(2.4-.24*j,.35,(x,yy+a*.9+2+1.3*j,z),cr,'Metal') for j in range(6)];s.p('Ball',(1.8,)*3,(x,yy+a*.9+10.4,z),luz,None,'Neon')
        s.livre.append((x,z,L));s.luz((x,y+12,z+L),luz,40,1.2)
    def torii(s,x,z,W=14,alt=15,ang=0,cor=(188,52,38),pr=(38,34,40),y=None):
        y=min(s.h(x+math.cos(math.radians(ang))*e*W/2,z-math.sin(math.radians(ang))*e*W/2) for e in(-1,1)) if y is None else y;R=eul(0,ang,0);q=lambda a,b,d=0:np.array([x,y,z],float)+R@np.array([a,b,d],float);e=W/12
        for k in(-1,1): s.viga(q(k*W*.54,-2),q(k*W*.47,alt),1.5*e,cor,'Wood',forma='Cylinder');s.cil(2.4*e,2.4,q(k*W*.535,.6),pr,'Slate')
        s.b((W*1.2,1.1*e,1.2*e),q(0,alt*.76),cor,R,'Wood');s.b((W*1.32,1.3*e,1.6*e),q(0,alt),cor,R,'Wood');s.b((W*.9,.8*e,2.3*e),q(0,alt+1.15*e),pr,R,'Wood')
        for k in(-1,1): s.b((W*.36,.8*e,2.3*e),q(k*W*.6,alt+1.15*e+W*.025),pr,R@eul(0,0,k*9),'Wood')
        s.b((1.4*e,alt*.2,.9*e),q(0,alt*.88),(226,176,84),R,'Metal')
    def lanterna(s,x,z,y=None,cor=(255,190,100),esc=1.,pedra=(132,130,134),luz=True):
        y=s.h(x,z) if y is None else y;e=esc
        for w,a,yy in((2.6,.9,.2),(1,3.2,2.2),(2.4,.6,4)): s.b((w*e,a*e,w*e),(x,y+yy*e,z),pedra,None,'Slate')
        s.b((1.5*e,1.5*e,1.5*e),(x,y+5*e,z),cor,None,'Neon');s.aba((x,y+5.7*e,z),3.4*e,3.4*e,.5*e,.5*e,1.2*e,.35*e,pedra)
        if luz: s.luz((x,y+5*e,z),cor,18*e,1)
    def lamp(s,x,y,z,cor=(255,120,70),t=1.6,luz=False):
        """Lanterna de papel pendurada."""
        s.el((t,t*1.2,t),(x,y,z),cor,None,'Neon','Luz');[s.cil(t*.55,.25,(x,y+k*t*.6,z),(40,30,30),'Wood','Luz') for k in(-1,1)]
        if luz: s.luz((x,y,z),cor,16,1)
    def varal(s,a,b,n=6,cor=(255,120,70),queda=2.5,luz=True):
        a=np.array(a,float);b=np.array(b,float);pt=[a*(1-t)+b*t-[0,queda*math.sin(math.pi*t),0] for t in np.linspace(0,1,n+2)]
        for k,(u,v) in enumerate(zip(pt,pt[1:])): s.viga(u,v,.14,(40,34,36),'Fabric','Folha')
        for k,u in enumerate(pt[1:-1]): s.lamp(u[0],u[1]-1.1,u[2],cor if not isinstance(cor[0],tuple) else cor[k%len(cor)],luz=luz and k==n//2)
    def rocha(s,x,z,t,cor=(120,118,122),mat='Slate',y=None,n=3):
        y=s.h(x,z) if y is None else y
        for k in range(n):
            q=t*s.rng.uniform(.5,1);s.b((q,q*s.rng.uniform(.6,1),q*s.rng.uniform(.7,1.1)),(x+s.rng.uniform(-.4,.4)*t,y+q*.12,z+s.rng.uniform(-.4,.4)*t),cor,eul(*s.rng.uniform(-28,28,3)*np.array([1,3,1])),mat,0,'Pedra')
    def bambu(s,x,y,z,alt=30,verde=(112,158,70)):
        d=s.rng.uniform(-1,1,2)*.11;tp=np.array([x+d[0]*alt,y+alt,z+d[1]*alt]);s.viga((x,y-1,z),tp,s.rng.uniform(.7,1.05),verde,'Wood',forma='Cylinder')
        for k in range(6): q=np.array([x,y,z])*(1-(.5+.1*k))+tp*(.5+.1*k);a=s.rng.uniform(0,360);s.b((s.rng.uniform(5,8.5),.22,2.8),q+eul(0,a,0)@np.array([2,.2,0]),mix(verde,(150,190,90),s.rng.uniform()),eul(0,a,s.rng.uniform(-28,10)),'Grass',0,'Folha')
    def arvore(s,x,y,z,alt=18,copa=(206,92,60),tronco=(86,62,50),larg=None,mat='LeafyGrass',n=6,torta=.18,tr=0.):
        larg=larg or alt*.8;p=np.array([x,y-1,z],float);a=s.rng.uniform(0,6.28);pts=[p]
        for k in range(3): a+=s.rng.uniform(-1.3,1.3);p=p+np.array([math.cos(a)*alt*torta,alt*.27,math.sin(a)*alt*torta]);pts.append(p)
        for k,(u,v) in enumerate(zip(pts,pts[1:])): s.viga(u,v,alt*(.1-.022*k),tronco,'Wood',forma='Cylinder')
        t=pts[-1]
        for k in range(n):
            an=k*2.4;r=larg*.36*(k>0)*s.rng.uniform(.8,1.15);w=larg*s.rng.uniform(.48,.68);c=t+[math.cos(an)*r,s.rng.uniform(-.06,.14)*larg+(larg*.12 if k==0 else 0),math.sin(an)*r]
            if 0<k<4: s.viga(pts[2],c,alt*.03,tronco,'Wood')
            s.el((w,w*.56,w*s.rng.uniform(.85,1.1)),c,mix(copa,(255,255,255),.05+.12*(k%3==0)) if k%2 else copa,eul(0,s.rng.uniform(0,90),0),mat,tr=tr)
    def pinheiro(s,x,y,z,alt=20,cor=(58,92,70),neve=None):
        s.cil(alt*.06,alt*.5,(x,y+alt*.2,z),(78,58,48),'Wood')
        for k in range(3):
            w=alt*(.46-.12*k);yy=y+alt*(.24+.25*k);s.aba((x,yy,z),w,w,.3,.3,alt*.33,.5,cor,'Grass','Folha',R=eul(0,k*31,0))
            if neve and k>0: s.aba((x,yy+alt*.14,z),w*.6,w*.6,.2,.2,alt*.21,.45,neve,'Snow','Folha',R=eul(0,k*31,0))
    def ponte(s,a,b,larg=8,arco=5,cor=(176,48,36),piso=(128,84,56),n=14):
        a=np.array(a,float);b=np.array(b,float);d=un((b-a)*[1,0,1]);l=np.array([-d[2],0,d[0]]);q=[a*(1-t)+b*t+[0,arco*math.sin(math.pi*t),0] for t in np.linspace(0,1,n+1)]
        for k,(u,v) in enumerate(zip(q,q[1:])):
            f=un(v-u);nn=np.cross(l,f)*-1;nn=nn if nn[1]>0 else -nn;R=np.column_stack([np.cross(nn,f),nn,f]);c=(u+v)/2;s.b((larg,.7,np.linalg.norm(v-u)+.15),c,piso,R,'WoodPlanks')
            for e in(-1,1):
                s.viga(u+l*e*larg/2+[0,3,0],v+l*e*larg/2+[0,3,0],.5,cor)
                if k%2==0: s.b((.7,3.6,.7),u+l*e*larg/2+[0,1.6,0],cor,None,'Wood')
    def coluna(s,x,y,z,alt=20,d=3,cor=(214,208,196),mat='Limestone',quebra=False,rot=None):
        R=np.eye(3) if rot is None else rot;q=lambda b:np.array([x,y,z],float)+R@np.array([0,b,0.]);s.b((d*1.7,d*.5,d*1.7),q(d*.2),cor,R,mat);s.cil(d,alt,q(alt/2),cor,mat,rot=R)
        if not quebra: s.b((d*1.4,d*.35,d*1.4),q(alt),cor,R,mat);s.b((d*1.75,d*.4,d*1.75),q(alt+d*.35),cor,R,mat)
        else: s.p('Wedge',(d*.8,d*.8,d*.8),q(alt+d*.3),cor,R@eul(0,s.rng.uniform(0,360),0),mat)
    def cristal(s,x,y,z,alt=10,cor=(130,210,255),n=5,tr=.15,mat='Neon'):
        for k in range(n):
            q=alt*(1 if k==0 else s.rng.uniform(.35,.7));R=eul(0,s.rng.uniform(0,360),0)@eul(0 if k==0 else s.rng.uniform(18,42),0,0);w=q*.2
            for j in(0,1): s.b((w,q*.7,w),np.array([x,y,z])+R@np.array([0,q*.33,0]),cor if k%2 else mix(cor,(255,255,255),.35),R@eul(0,45*j,0),mat if k%2==0 else 'Glass',tr if k%2==0 else .25,'Cristal')
            for e in(0,180): s.p('Wedge',(w*.96,w*1.5,w*.48),np.array([x,y,z])+R@(np.array([0,q*.68+w*.75,0])+eul(0,e,0)@np.array([0,0,-w*.24])),mix(cor,(255,255,255),.3),R@eul(0,e,0),mat,0.,'Cristal')
    def anel(s,c,r,esp,cor,R=None,n=28,mat='Metal',arco=1.,nome='Forma'):
        R=np.eye(3) if R is None else R;c=np.array(c,float)
        for k in range(int(n*arco)):
            a=2*math.pi*(k+.5)/n;s.b((esp,esp,2*math.pi*r/n*1.06),c+R@np.array([r*math.cos(a),0,r*math.sin(a)]),cor,R@eul(0,-math.degrees(a),0),mat,0,nome)
    def escada(s,a,b,larg,cor=(136,134,138),mat='Slate',passo=1.1):
        a=np.array(a,float);b=np.array(b,float);n=max(2,int(abs(b[1]-a[1])/passo));d=(b-a)*[1,0,1];L=np.linalg.norm(d);R=alinhar([0,0,1],d)
        for k in range(n): t=(k+.5)/n;q=a*(1-t)+b*t;s.b((larg,passo*3,L/n*1.15),q-[0,passo,0],cor,R,mat)
# ---------------------------------------------------------------- visualizador
from simular_formas import FO
CORES={'Grass':(104,142,72),'LeafyGrass':(86,124,58),'Rock':(112,108,108),'Slate':(96,100,108),'Basalt':(48,44,54),'Sand':(222,204,160),'Snow':(236,242,250),'Ground':(122,96,70),'Mud':(74,62,58),'Limestone':(208,202,186),'Glacier':(170,214,236),'CrackedLava':(150,50,30),'Cobblestone':(130,126,122),'Sandstone':(196,170,126),'Pavement':(150,148,146)}
@njit(cache=True)
def _prof(zb,P):
    H,W=zb.shape
    for n in range(P.shape[0]):
        a=P[n,0];b=P[n,1];c=P[n,2];d=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(d)<1e-6: continue
        for y in range(max(0,int(min(a[1],b[1],c[1]))),min(H-1,int(max(a[1],b[1],c[1]))+1)+1):
            for x in range(max(0,int(min(a[0],b[0],c[0]))),min(W-1,int(max(a[0],b[0],c[0]))+1)+1):
                px=x+.5;py=y+.5;w1=((px-a[0])*(c[1]-a[1])-(c[0]-a[0])*(py-a[1]))/d;w2=((b[0]-a[0])*(py-a[1])-(px-a[0])*(b[1]-a[1]))/d;w0=1-w1-w2
                if w0<-.02 or w1<-.02 or w2<-.02: continue
                z=w0*a[2]+w1*b[2]+w2*c[2]
                if z<zb[y,x]: zb[y,x]=z
@njit(cache=True)
def _tinta(img,zb,P,Pw,C,A,op,nev,nd0,nd1,SM,SB,so,ss,sr,sombra,emi,olho):
    H,W=zb.shape
    for n in range(P.shape[0]):
        a=P[n,0];b=P[n,1];c=P[n,2];d=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(d)<1e-7: continue
        for y in range(max(0,int(min(a[1],b[1],c[1]))),min(H-1,int(max(a[1],b[1],c[1]))+1)+1):
            for x in range(max(0,int(min(a[0],b[0],c[0]))),min(W-1,int(max(a[0],b[0],c[0]))+1)+1):
                px=x+.5;py=y+.5;w1=((px-a[0])*(c[1]-a[1])-(c[0]-a[0])*(py-a[1]))/d;w2=((b[0]-a[0])*(py-a[1])-(px-a[0])*(b[1]-a[1]))/d;w0=1-w1-w2
                if w0<-1e-5 or w1<-1e-5 or w2<-1e-5: continue
                iz=w0*a[2]+w1*b[2]+w2*c[2]
                if iz<=0: continue
                z=1/iz
                if z>=zb[y,x]: continue
                q=(Pw[n,0]*w0*a[2]+Pw[n,1]*w1*b[2]+Pw[n,2]*w2*c[2])*z;k=1.
                if emi[n]==0:
                    u=(q[0]-so[0])*sr[0,0]+(q[1]-so[1])*sr[0,1]+(q[2]-so[2])*sr[0,2];v=(q[0]-so[0])*sr[1,0]+(q[1]-so[1])*sr[1,1]+(q[2]-so[2])*sr[1,2];w=(q[0]-so[0])*sr[2,0]+(q[1]-so[1])*sr[2,1]+(q[2]-so[2])*sr[2,2]
                    i=int(v*ss+SM.shape[0]/2);j=int(u*ss+SM.shape[1]/2);m=0
                    for di in(-1,0,1):
                        for dj in(-1,0,1):
                            if 0<=i+di<SM.shape[0] and 0<=j+dj<SM.shape[1] and SM[i+di,j+dj]<w-1.1: m+=1
                    k=1-m/9*sombra
                f=min(1.,max(0.,(z-nd0)/(nd1-nd0)))**.8
                if emi[n]==1: f*=.55
                for r in range(3):
                    cc=(C[n,r]*(k if emi[n]==0 else 1))*(1-f)+nev[r]*f
                    img[y,x,r]=img[y,x,r]*(1-A[n])+cc*A[n]
                if op[n]: zb[y,x]=z
def _tri_terra(s):
    V=np.stack([X,s.H,Z],-1);F=[];M=[]
    v=~s.fora;q=v[:-1,:-1]&v[1:,:-1]&v[:-1,1:]&v[1:,1:];i,j=np.nonzero(q);a,b,c,d=V[i,j],V[i,j+1],V[i+1,j+1],V[i+1,j]
    T=np.concatenate([np.stack([a,d,c],1),np.stack([a,c,b],1)]);m=np.concatenate([s.M[i,j]]*2);C=np.array([CORES[MATS[k]] for k in m],float)
    C*=(1+np.random.default_rng(3).uniform(-.05,.05,len(C)))[:,None]
    lados=[]
    for (di,dj,p0,p1) in((-1,0,(0,0),(0,1)),(1,0,(1,1),(1,0)),(0,-1,(1,0),(0,0)),(0,1,(0,1),(1,1))):
        qq=np.pad(q,1);viz=qq[1+di:qq.shape[0]-1+di,1+dj:qq.shape[1]-1+dj];ii,jj=np.nonzero(q&~viz);e=V[ii+p0[0],jj+p0[1]];g=V[ii+p1[0],jj+p1[1]];r=np.hypot(e[:,0],e[:,2])
        e2=e*[.93,1,.93]-[0,36,0];g2=g*[.93,1,.93]-[0,36,0];lados+=[np.stack([e,e2,g2],1),np.stack([e,g2,g],1)]
    L=np.concatenate(lados);return np.concatenate([T,L]),np.concatenate([C,np.tile([92.,84,84],(len(L),1))])
class Cena:
    def __init__(s,reg,ceu):
        s.r=reg;s.ceu=ceu;T,C=_tri_terra(reg);n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9;n*=np.where(n[:,1]<0,-1,1)[:,None]
        Ts,Cs,Ns,As,Es=[T],[C],[n],[np.ones(len(T))],[np.zeros(len(T),int)]
        for p in reg.L:
            t=p.tam.copy();t=np.full(3,t.min()) if p.forma=='Ball' else t;q=(FO[p.forma]*t)@p.rot.T+p.pos;n=np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9;n*=np.where(((q.mean(1)-p.pos)*n).sum(1)<0,-1,1)[:,None]
            Ts.append(q);Ns.append(n);Cs.append(np.tile(np.array(p.cor,float),(len(q),1)));As.append(np.full(len(q),1-p.tr));Es.append(np.full(len(q),int(p.mat=='Neon')))
        if reg.agua is not None:
            i,j=np.nonzero((reg.H[:-1,:-1]<reg.agua+2)&~reg.fora[:-1,:-1]);a=np.stack([X[i,j],np.full(len(i),reg.agua),Z[i,j]],-1);e=PASSO;T=np.concatenate([np.stack([a,a+[0,0,e],a+[e,0,e]],1),np.stack([a,a+[e,0,e],a+[e,0,0]],1)])
            Ts.append(T);Ns.append(np.tile([0.,1,0],(len(T),1)));Cs.append(np.tile(np.array(ceu.get('agua',(60,120,150)),float),(len(T),1)));As.append(np.full(len(T),.72));Es.append(np.zeros(len(T),int))
        s.T,s.C,s.N,s.A,s.E=[np.concatenate(v) for v in(Ts,Cs,Ns,As,Es)]
        d=un(ceu['sol']);u=un(np.cross(d,[0,0,1.]));v=np.cross(d,u);s.sr=np.stack([u,v,-d]);s.ss=1800/620;q=s.T@s.sr.T;q=np.stack([q[...,0]*s.ss+900,q[...,1]*s.ss+900,q[...,2]],-1);s.SM=np.full((1800,1800),1e9);_prof(s.SM,q[(s.A>.9)&(s.E==0)])
        c=s.C/255;base=np.array(ceu['amb'])*(.72+.28*s.N[:,1:2]);sol=np.array(ceu['cor'])*np.maximum(0,s.N@d)[:,None];s.pc=np.where(s.E[:,None]==1,c*1.25,c*(base+sol))
        # luz das lanternas, por triângulo
        m=s.T.mean(1);ex=np.zeros_like(c)
        for g,p,cor,al,fo in reg.luzes:
            dd=np.linalg.norm(m-np.array(p),axis=1);k=dd<al*1.4;ex[k]+=(np.clip(1-dd[k]/(al*1.4),0,1)**2*fo)[:,None]*np.array(cor)/255
        s.pc+=np.where(s.E[:,None]==1,0,c*ex*ceu.get('lanterna',.6))
    def ver(s,olho,alvo,W=960,H=540,fov=60,nevoa=None):
        olho=np.array(olho,float);f=un(np.array(alvo,float)-olho);r=un(np.cross(f,[0,1,0]));u=np.cross(r,f);k=H/2/math.tan(math.radians(fov/2));cz=np.array(s.ceu['zenite']);ch=np.array(s.ceu['nevoa'])
        yy,xx=np.mgrid[0:H,0:W];dr=f+((xx+.5-W/2)/k)[...,None]*r+((H/2-yy-.5)/k)[...,None]*u;dr/=np.linalg.norm(dr,axis=-1,keepdims=True);t=np.clip(dr[...,1]*2.2,0,1)[...,None]**.7;img=ch*(1-t)+cz*t
        so=un(s.ceu['sol']);ds=np.clip(dr@so,0,1);img=img+(np.array(s.ceu['cor'])*.35*ds[...,None]**24);zb=np.full((H,W),1e9)
        d=s.T-olho;z=d@f;ok=z.min(1)>.6;T=s.T[ok];d=d[ok];z=z[ok];q=np.stack([W/2+(d@r)*k/z,H/2-(d@u)*k/z,1/z],-1);A=s.A[ok];C=s.pc[ok];E=s.E[ok];o=A>.97;n0,n1=nevoa or s.ceu['dist']
        a=(ch.astype(float),float(n0),float(n1),s.SM,0.,np.zeros(3),s.ss,s.sr,.62,);
        for m,ordem in((o,None),(~o,1)):
            i=np.nonzero(m)[0]
            if ordem: i=i[np.argsort(-z[i].mean(1))]
            _tinta(img,zb,q[i],T[i],C[i],A[i],np.full(len(i),ordem is None),*a,E[i],olho)
        b=np.clip(img-1.0,0,3);img=img+.55*np.stack([gaussian_filter(b[...,i],W/70)+.5*gaussian_filter(b[...,i],W/200) for i in range(3)],-1);img=img/(1+np.maximum(0,img-.8)*.35);return Image.fromarray((np.clip(img,0,1)**.92*255).astype('uint8'))
