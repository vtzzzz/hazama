"""Kira, terceira versão: lisa, como a cachorra da foto. Pelo curto, orelhas grandes
(uma tombada), olhos pretos, coleira azul-acinzentada. A magia fica nas nove caudas."""
from detalhe import *
import detalhe as D
from caes import orelha
BR=(250,250,252);SO=(226,232,244);CR=(255,246,238);GEL=(120,196,255);GELC=(206,238,255);AZ=(70,140,240);ROS=(232,160,168);PRE=(20,20,26);PR=dict(Corpo=(0,4.9,.4),Cabeca=(0,7.9,-2.7),PernaFE=(-1.05,4.7,-1.7),PernaFD=(1.05,4.7,-1.7),PernaTE=(-1.05,4.7,2.7),PernaTD=(1.05,4.7,2.7))
CAUDAS=[-76+19*k for k in range(9)]
for k in range(9): PR[f"Cauda{k+1}"]=(math.sin(math.radians(CAUDAS[k]))*.6,6.3,3.6)
def olha(dir,N=(0,1,0)):
    z=un(dir);x=np.cross(N,z);x=un(x) if np.linalg.norm(x)>1e-3 else np.array([1.,0,0]);return np.column_stack([x,np.cross(z,x),z])
def tufo(g,b,dir,N,larg,comp,esp,cor,ponta=None):
    """Mecha macia: duas gotas, a segunda mais fina."""
    b=np.array(b,float);d=un(dir);R=olha(d,N);elip(g,(larg,esp,comp),b+d*comp*.32,cor,R);elip(g,(larg*.52,esp*.62,comp*.8),b+d*comp*.62,ponta or cor,R)
def traco(g,pts,larg,cor=GEL,mat="Neon"):
    """Risco pintado que afina nas pontas, feito de gotas sobrepostas."""
    n=len(pts)
    for i in range(n-1):
        a,b=np.array(pts[i],float),np.array(pts[i+1],float);t=(i+.5)/(n-1);w=larg*(.25+.75*math.sin(math.pi*t));elip(g,(w,w*.55,np.linalg.norm(b-a)*1.5),(a+b)/2,cor,olha(b-a,(a+b)/2-np.array([0,(a+b)[1]/2,(a+b)[2]/2])),mat,nome="Marca")
def kira():
    D.L.clear();C="Corpo";E=lambda t,p,c=BR,r=None,g=C,m="SmoothPlastic",n="Forma":elip(g,t,p,c,r,m,nome=n)
    # tronco atlético: uma linha só do peito à anca, cintura fina
    E((3.05,3.5,7.4),(0,5.75,.45));E((3.15,4.0,3.9),(0,5.55,-1.15));E((2.85,3.1,3.4),(0,5.8,2.35))
    E((2.7,3.6,2.9),(0,7.1,-2.0),BR,eul(30,0,0));E((2.5,2.7,2.0),(0,5.5,-2.35),CR,eul(-8,0,0))
    for s in(-1,1): E((1.2,3.6,2.4),(s*.98,5.3,-1.45),BR,eul(10,0,s*4));E((1.2,3.3,2.7),(s*.95,5.2,2.5),BR,eul(-12,0,s*4))
    # pescoço inteiro: um tronco inclinado que entra na nuca, sem degrau
    nk=olha((0,1.9,-1.25),(0,0,-1))
    E((2.45,2.5,5.0),(0,7.75,-2.15),BR,nk);E((2.15,2.0,4.0),(0,8.05,-1.75),BR,nk);E((2.3,2.2,3.4),(0,8.55,-2.75),BR,nk,"Cabeca")
    for i in range(5): tufo(C,(0,9.0-.42*i,-1.5+.3*i),(0,-.75,1),(0,.6,1),1.25,1.35,.34,BR)
    # gola: mechas longas que descem do pescoço em volta toda
    for fila,(y,rx,rz,n,c,l) in enumerate(((7.55,1.2,1.2,13,1.9,.8),(6.75,1.42,1.45,15,2.1,.85))):
        for i in range(n):
            a=2*math.pi*(i+fila*.5)/n;d=np.array([math.sin(a),0,-math.cos(a)]);cz=-2.25+.25*fila;f=max(0,-d[2]);tufo(C,(d[0]*rx,y-.35*f,cz+d[2]*rz),d*(.34 if f>.3 else .5)+np.array([0,-1,.75*max(0,d[2])]),d+np.array([0,.25,0]),l,c*(.8+.35*f),.42,BR if fila else mix(BR,SO,.15))
    for i in range(7): u=i-3;tufo(C,(u*.36,5.55-abs(u)*.05,-3.2+abs(u)**1.6*.12),(u*.12,-1,-.05),(0,.2,-1),.66,1.9-.14*abs(u),.36,CR,GELC)
    # linha das costas
    for i in range(6): tufo(C,(0,7.35-.06*i,-.9+.75*i),(0,.12,1),(0,1,0),1.0-.05*i,1.5,.3,BR)
    # coleira e medalha da lua
    R=eul(-32,0,0)
    for i in range(26):
        a=2*math.pi*i/26;bloco(C,(.46,.42,.2),np.array([0,7.0,-2.42])+R@np.array([1.62*math.cos(a),0,1.66*math.sin(a)]),(88,104,142),R@eul(0,-math.degrees(a)+90,0),"Fabric",nome="Coleira")
    m=np.array([0,5.7,-4.5])
    for k in range(13):
        t=(k+.5)/13;a=math.radians(60+270*t);w=.3*math.sin(math.pi*t)**.8+.05;bloco(C,(w,.24,.12),m+np.array([(.5-w/2)*math.cos(a),(.5-w/2)*math.sin(a),0]),GELC,eul(0,0,math.degrees(a)),"Neon",nome="Lua")
    bloco(C,(.14,.34,.5),m+[0,.62,.25],(214,222,238),None,"Metal",nome="Fivela")
    # marcas de luz: onda no ombro e na anca
    for s in(-1,1):
        for (z0,y0,r,x) in((-1.35,4.85,.7,1.62),(2.65,5.5,.8,1.73)):
            pts=[];
            for i in range(13): a=math.radians(200-34*i);q=r*(1-.062*i);pts.append((s*(x+.03-.12*abs(q*math.sin(a))),y0+q*math.sin(a),z0+q*math.cos(a)))
            traco(C,pts,.2)
    # ---------------- cabeça
    g="Cabeca";h=np.array([0,9.25,-3.55]);H=lambda t,p,c=BR,r=None,m="SmoothPlastic",n="Forma":elip(g,t,h+np.array(p,float),c,r,m,nome=n)
    H((3.5,2.95,3.1),(0,.1,.1));H((3.0,1.5,2.3),(0,.75,-.35))
    for s in(-1,1): H((1.55,1.7,2.1),(s*.84,-.4,-.35),BR,eul(0,-s*16,0));H((1.05,.5,1.1),(s*.66,.6,-1.02),BR,eul(-14,-s*16,s*12))
    H((1.3,1.1,2.0),(0,-.42,-1.4),BR,eul(3,0,0));H((.92,.8,2.3),(0,-.4,-1.85),BR,eul(3,0,0));H((.8,.6,1.7),(0,.0,-1.5),BR,eul(-15,0,0))
    for s in(-1,1): H((.66,.62,1.2),(s*.25,-.64,-2.2),BR,eul(0,-s*6,0),n="Focinho")
    H((.78,.42,1.5),(0,-1.0,-1.8),SO,n="Queixo");H((.34,.16,.5),(0,-.94,-2.5),ROS,n="Lingua")
    H((.6,.46,.46),(0,-.3,-2.92),PRE,n="Nariz");H((.2,.1,.1),(-.09,-.16,-3.1),(170,172,186),n="Brilho")
    bloco(g,(.06,.3,.08),h+[0,-.64,-2.84],(70,54,60),nome="Boca")
    for s in(-1,1): traco(g,[h+np.array([s*(.03+.14*i),-.84-.03*math.sin(i*.9)+.035*i,-2.72+.16*i]) for i in range(5)],.09,(70,54,60),"SmoothPlastic")
    for s in(-1,1):
        # olhos pretos amendoados, com aro de gelo
        r=eul(-4,-s*24,s*15);p=(s*.8,.2,-1.36);q=np.array(p);H((.86,.68,.4),q+[0,0,.02],GEL,r,"Neon","Olho");H((.76,.58,.42),q+[-s*.01,0,-.05],PRE,r,n="Pupila");H((.19,.2,.14),q+[-.1,.13,-.25],(255,255,255),None,"Neon","Brilho");H((.1,.1,.1),q+[.15,-.1,-.24],GELC,None,"Neon","Brilho")
        traco(g,[h+np.array([s*(1.08+.13*i),.24+.13*i,-1.18+.2*i]) for i in range(6)],.17)
        traco(g,[h+np.array([s*(1.12+.1*i),-.3-.03*i,-1.3+.22*i]) for i in range(5)],.13,GELC)
        # bochecha
        for i in range(4): tufo(g,h+np.array([s*(1.25+.04*i),-.2-.34*i,-.15+.1*i]),(s*.75,-.45-.22*i,.55),(s*.5,.3,-1),.72,1.15-.06*i,.34,BR,GELC if i==3 else None)
        # orelhas: a direita tomba um pouco, como na foto
        d=np.array([s*(.2 if s<0 else .46),1,.04]);b=h+np.array([s*.98,.95,.05]);orelha(g,b,d,1.65,2.5,.28,BR,ROS);elip(g,(1.45,.95,1.1),b+[0,.02,.1],BR);dd=un(d);elip(g,(1.35,.62,2.5),b+dd*.62+[0,0,.2],BR,olha(dd,(0,0,-1)));elip(g,(.8,.46,2.0),b+dd*1.25+[0,0,.14],BR,olha(dd,(0,0,-1)))
        for k in(-1,1): tufo(g,b+np.array([k*.3,.05,-.26]),d+np.array([k*.1,0,-.12]),(0,.1,-1),.32,1.0,.18,CR)
    # testa: crescente fina e três gotas
    for k in range(11):
        t=(k+.5)/11;a=math.radians(200+140*t);w=.2*math.sin(math.pi*t)+.04;H((.2,w,.12),(.42*math.cos(a),1.22+.42*math.sin(a),-1.36+.3*math.sin(a)),GELC,eul(-34,0,math.degrees(a)+90),"Neon","Marca")
    for k in(-1,0,1): H((.15,.42-.1*abs(k),.12),(k*.26,1.4-.06*abs(k),-1.12),GEL,eul(-48,0,-k*16),"Neon","Marca")
    # ---------------- pernas
    for n,(x,y,z) in PR.items():
        if not n.startswith("Perna"): continue
        F=lambda t,p,c=BR,r=None,m="SmoothPlastic",nm="Forma":elip(n,t,np.array([x,0,z])+np.array(p,float),c,r,m,nome=nm)
        if z<0: F((1.3,3.0,1.55),(0,4.3,0));F((.98,3.0,1.05),(0,2.4,-.05));F((.86,1.6,.9),(0,1.2,-.1))
        else: F((1.45,2.9,2.3),(0,4.4,.05),BR,eul(-16,0,0));F((1.05,2.3,1.25),(0,2.75,.45),BR,eul(26,0,0));F((.84,2.0,.88),(0,1.4,.55),BR,eul(-10,0,0))
        zp=-.28 if z<0 else .2;F((1.16,.8,1.5),(0,.42,zp))
        for k in range(4): u=k-1.5;F((.36,.5,.62),(u*.28,.3,zp-.62+abs(u)*.09),CR,nm="Dedo");tri(n,np.array([x+u*.28,.24,z+zp-.88+abs(u)*.09]),(0,-.3,-1),(0,1,0),.13,.26,.12,(110,140,190),nome="Garra")
        # meias de luz: dois aros e pontinhas subindo
        for i in range(12): a=i*math.pi/6;d=np.array([math.cos(a),0,math.sin(a)]);bloco(n,(.24,.1,.08),np.array([x,1.72,z-.08+(.62 if z>0 else 0)])+d*np.array([.46,0,.5]),GEL,eul(0,-math.degrees(a)+90,0),"Neon",nome="Marca")
        for i in range(6): a=i*math.pi/3+.3;d=np.array([math.cos(a),0,math.sin(a)]);tufo(n,np.array([x,.72,z-.05+(.45 if z>0 else 0)])+d*.42,d*.55+np.array([0,1,0]),d,.3,.85+.25*(i%2),.16,GELC,GEL)
    # ---------------- nove caudas: gotas longas e lisas que se curvam como chama
    for k in range(9):
        c=f"Cauda{k+1}";an=math.radians(CAUDAS[k]);lado=np.array([math.sin(an),math.cos(an),0]);q=np.array(PR[c],float);n=13;fora=np.sign(CAUDAS[k]) if k!=4 else 0
        n=17;comp=12.4-abs(k-4)*.4;passo=comp/n;vira=np.array([math.cos(an),-math.sin(an),0])*(fora or 1)
        for i in range(n):
            t=i/(n-1);S=math.sin(t*math.pi*1.7)
            v=un(np.array([0,.15,1.25])*(1-t)**1.6+lado*(.3+1.15*t)+vira*(S*.55 if k!=4 else S*.25)+np.array([0,0,-.7*max(0,t-.5)]))
            r=(.4+1.2*math.sin(math.pi*min(1,t/.62)*.5)**1.3)*(1 if t<.5 else max(.1,1-((t-.5)/.5)**1.25*.93));p=q+v*passo
            cor=BR if t<.4 else mix(BR,GELC,(t-.4)/.22) if t<.62 else mix(GELC,GEL,(t-.62)/.2) if t<.82 else mix(GEL,AZ,(t-.82)/.18)
            elip(c,(r*1.2,r*.95,passo*3.1),(q+p)/2,cor,olha(v,lado))
            if 3<=i<n-3:
                w=un(np.cross(v,lado+np.array([0,0,.3])));e=np.cross(v,w)
                for s,d in(((-1,w),(1,w)) if i%2 else ((1,e),(-1,e))): tufo(c,q+d*s*r*.34,v+d*s*.3,np.cross(v,d),r*.72,passo*4.4*(.75+.4*(1-t)),r*.42,cor,mix(cor,GEL,.35) if t>.25 else None)
            q=p
        bloco(c,(.2,.2,.2),q+v*.4,GELC,tr=1,nome="PontaDaCauda")
        traco(c,[q-v*passo*(3.2-.8*i)+np.array([0,0,-.12]) for i in range(5)],.26,(236,249,255))
    return fim()
def ver(ps,arq,cams,W=700,H=700,fov=34):
    """Usa o desenhista dos efeitos, que tem luz melhor."""
    import sys,os;sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),"simular"));import simular as S
    f3=lambda v:",".join(f"{float(x):.4f}" for x in v);ls=[f"P|{p.forma}|{f3(p.tam)}|{f3(p.pos)}|{f3(np.array(p.rot).ravel())}|{f3([c/255 for c in p.cor])}|{p.tr}|{p.mat}" for p in ps]
    o=Image.new("RGB",(W*len(cams),H))
    for i,(e,a) in enumerate(cams): o.paste(Image.fromarray(S.quadro(ls,e,a,W=W,H=H,fov=fov)),(W*i,0))
    o.save(arq)
if __name__=="__main__":
    k=kira();print("kira",len(k));ver(k,"kira3.png",(((-15,11,-27),(0,8,1)),((34,10,-4),(0,8,2)),((0,9.5,-30),(0,8.6,0))));ver([p for p in k if p.g in("Cabeca","Corpo") or p.g[:5]=="Perna"],"kira3b.png",(((-6,10,-15),(0,7.2,-1.5)),((0,9.6,-13),(0,8.6,-2))),W=900,H=900,fov=36)
