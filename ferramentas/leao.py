"""Leão da Fornalha: só a cabeça, de carvão rachado com fogo por dentro. Frente = -Z, origem no meio do crânio."""
import tempfile;TMP=tempfile.gettempdir()
from detalhe import *
import detalhe as D
CAR=(46,34,36);CAR2=(74,50,46);BR=(255,108,34);AM=(255,190,78);CL=(255,238,190);VE=(206,40,24)
def leao():
    D.L.clear();e=lambda g,t,p,c,r=None,n="Forma",m="SmoothPlastic":elip(g,t,p,c,r,m,nome=n)
    # crânio e focinho
    e("Cima",(6.2,5.4,6.0),(0,.4,.6),CAR);e("Cima",(4.4,2.6,3.6),(0,1.5,-1.4),CAR2);e("Cima",(2.6,2.2,4.4),(0,.35,-3.1),CAR2)
    for s in(-1,1):
        e("Cima",(2.5,2.3,3.4),(s*1.0,-.55,-3.7),CAR2,eul(4,-s*6,s*8));e("Cima",(2.3,2.8,3.2),(s*2.1,-.2,-.6),CAR)
        # olho: fenda clara sob sobrancelha pesada
        e("Cima",(1.5,.95,.8),(s*1.42,1.02,-2.75),(20,12,14),eul(0,-s*24,s*16));e("Cima",(1.15,.6,.7),(s*1.42,1.02,-2.95),CL,eul(0,-s*24,s*18),"Olho","Neon")
        for k in range(3): bloco("Cima",(1.9-.35*k,.5,1.3-.2*k),(s*(1.45+.12*k),1.62+.38*k,-2.75+.4*k),mix(CAR,CAR2,.4*k),eul(16,-s*20,s*(24-3*k)))
        # orelhas
        tri("Cima",(s*2.5,2.6,-.1),(s*.5,1,.15),(0,.1,-1),1.9,1.9,.6,CAR2);tri("Cima",(s*2.55,2.75,-.42),(s*.5,1,.15),(0,.1,-1),1.1,1.2,.3,BR,"Neon")
        # rachaduras de fogo no focinho e na bochecha
        for k in range(4): bloco("Cima",(.14,.16,1.5-.2*k),(s*(.95+.5*k),.42-.36*k,-3.9+.75*k),AM if k%2 else BR,eul(-18+k*8,-s*(10+16*k),0),"Neon")
        for k in range(3): bloco("Cima",(1.3,.13,.16),(s*(1.15),-.35-.42*k,-5.0+.35*k),BR,eul(0,-s*42,s*(8-10*k)),"Neon")
        # presas de cima e dentes
        for k,(x,h,w) in enumerate(((1.25,1.9,.62),(.42,.7,.36),(.8,.6,.34))): tri("Cima",(s*x,-1.35,-4.95+.12*k),(s*.05,-1,-.05),(0,0,-1),w,h,w*.8,CL)
        for k in range(4): tri("Cima",(s*1.75,-1.35,-4.1+.75*k),(0,-1,0),(s,0,0),.45,.62-.06*k,.3,CL)
        tri("Mandibula",(s*1.05,-2.15,-4.5),(s*.08,1,-.08),(0,0,-1),.55,1.5,.45,CL)
        for k in range(3): tri("Mandibula",(s*(.2+.3*k),-2.15,-4.65+.08*k),(0,1,0),(0,0,-1),.3,.5,.26,CL)
        for k in range(4): tri("Mandibula",(s*1.5,-2.2,-3.7+.75*k),(0,1,0),(s,0,0),.42,.5,.28,CL)
    e("Cima",(1.7,1.0,.9),(0,.25,-5.25),(24,16,18));bloco("Cima",(.4,2.6,.3),(0,1.75,-3.05),AM,eul(-38,0,0),"Neon");bloco("Cima",(.16,1.0,.2),(0,-.6,-5.45),BR,None,"Neon")
    # garganta em brasa e mandíbula
    e("Cima",(3.0,2.0,4.6),(0,-1.25,-1.9),BR,None,"Garganta","Neon");e("Mandibula",(3.4,1.4,5.4),(0,-2.75,-2.3),CAR);e("Mandibula",(2.5,.7,4.4),(0,-2.2,-2.5),VE,None,"Garganta","Neon");e("Mandibula",(1.6,.5,3.4),(0,-2.0,-2.9),AM,eul(8,0,0),"Lingua","Neon")
    # juba: quatro coroas de labaredas, do amarelo ao vermelho
    for k,(r,n,comp,larg,z) in enumerate(((3.0,20,3.2,1.5,-.2),(3.3,22,4.4,1.7,.7),(3.4,22,5.4,1.8,1.7),(3.0,18,6.2,1.9,2.8))):
        for i in range(n):
            a=2*math.pi*(i+.5*(k%2))/n;d=np.array([math.cos(a),math.sin(a)*1.0,0]);T=un(d+[0,.35,.55+.28*k]);q=rng.uniform(.8,1.25)
            c1=[AM,BR,(240,72,28),VE][k];c2=[CL,AM,AM,BR][k];mecha("Juba",(d[0]*r,d[1]*r*.95+.3,z),T,un(np.array([0,.1,-1.])+d*.4),larg*q,comp*q,.32,c1,c2,"Neon")
    for i in range(9): x=(i-4)*.36;mecha("Mandibula",(x,-3.2,-3.6+abs(x)*.6),(x*.25,-1,.25),(0,0,-1),.7,1.9-.25*abs(x),.25,BR,AM,"Neon")
    return fim()
if __name__=="__main__":
    ps=leao();print(len(ps));inv={"CanCollide":False,"CanTouch":False,"CanQuery":False,"CastShadow":False}
    json.dump({"ClassName":"Model","Children":[{"Name":g,"ClassName":"Model","Children":[M.item(p,inv) for p in ps if p.g==g]} for g in("Cima","Mandibula")]},open("../src/mundo/Leao.model.json","w"),ensure_ascii=False)
    import copy;v=copy.deepcopy(ps);R=eul(-30,0,0);o=np.array([0,-1.4,.8])
    for p in v:
        if p.g=="Mandibula": p.pos=R@(p.pos-o)+o;p.rot=R@p.rot
        p.pos=p.pos+[0,8,0]
    M.render(v,(-9,10,-19),(0,8,-1),W=800,H=700,fov=48,arq=TMP+"/l1.png");M.render(v,(0,8,-22),(0,8,0),W=800,H=700,fov=46,arq=TMP+"/l2.png")
    a=Image.new("RGB",(1600,700));a.paste(Image.open(TMP+"/l1.png"),(0,0));a.paste(Image.open(TMP+"/l2.png"),(800,0));a.save(TMP+"/leao.png")
