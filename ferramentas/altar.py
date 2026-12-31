"""Altar do Dragão Primordial: pátio de basalto com um relógio de ouro, monólitos com correntes e a pérola que chama Tenryū."""
from detalhe import *
import modelos as M
A=M.A;rng=np.random.default_rng(21)
def altar(cx,cz,raio):
    BA=(58,54,62);BC=(78,72,82);OU=(226,176,84);VE=(196,44,30);BR=(255,120,50);q=lambda g,f,t,p,c,r=None,m="Slate",tr=0.,n="Pedra":A.append(P(g,f,t,p,r,c,m,tr,n));v=lambda c,k:tuple(x+rng.uniform(-k,k) for x in c)
    q("Piso","Cylinder",(.4,raio*2,raio*2),(cx,0,cz),(66,62,72),eul(0,0,90),n="Piso");q("Desenho","Cylinder",(.1,raio*1.5,raio*1.5),(cx,.18,cz),(50,46,56),eul(0,0,90),"Basalt",n="Traco");q("Desenho","Cylinder",(.1,raio*.62,raio*.62),(cx,.23,cz),(74,64,72),eul(0,0,90),n="Traco")
    for rr,n,w,c,m in((raio*.96,72,.9,OU,"Metal"),(raio*.75,60,.5,VE,"Neon"),(raio*.31,32,.6,OU,"Metal")):
        for i in range(n): a=2*math.pi*i/n;q("Desenho","Block",(2*math.pi*rr/n*1.02,.12,w),(cx+rr*math.cos(a),.26,cz+rr*math.sin(a)),c,eul(0,-math.degrees(a)+90,0),m,n="Traco")
    for i in range(60): # marcas de minutos e horas
        a=2*math.pi*i/60;h=i%5==0;L=5.5 if h else 1.8;r=raio*.94-L/2-.8;q("Desenho","Block",(1.3 if h else .4,.12,L),(cx+r*math.cos(a),.27,cz+r*math.sin(a)),OU,eul(0,-math.degrees(a)+90,0),"Metal",n="Traco")
    for k in range(46): # dragão em espiral, gravado no centro
        t=k/45;a=t*4.6*math.pi;r=2+raio*.24*t;q("Desenho","Block",(1.5*(1-t*.55),.12,2*math.pi*r*.052+.6),(cx+r*math.cos(a),.3,cz+r*math.sin(a)),VE if k%3 else BR,eul(0,-math.degrees(a),0),"Neon" if k%3==0 else "Slate",n="Traco")
    for i in range(12): # monólitos nas horas
        a=2*math.pi*(i+.5)/12
        x,z=cx+(raio+5)*math.cos(a),cz+(raio+5)*math.sin(a);h=rng.uniform(16,30);R=eul(rng.uniform(-5,5),-math.degrees(a)+90,rng.uniform(-5,5));g=f"Monolito{i+1}";p=np.array([x,0,z]);b=lambda t,y,c,m="Slate",n="Pedra",o=0.:q(g,"Block",t,p+R@np.array([0,y,o]),c,R,m,0.,n)
        b((7,h,4.6),h/2-.6,v(BA,5));b((5.6,h*.7,5.2),h*.35,v(BC,5));b((8.4,1.8,6),.6,v(BC,5));b((7.5,.9,5.1),h*.8,OU,"Metal");b((7.5,.6,5.1),h*.32,OU,"Metal")
        for k in range(4): # runas em brasa viradas para dentro
            for s in(-1,1): q(g,"Block",(.55,1.9,.3),p+R@np.array([(k%2-.5)*1.7,h*.4+k*2.1,s*2.62]),BR,R@eul(0,0,45 if k%2 else 0),"Neon",n="Luz" if k==0 else "Runa")
        q(g,"Wedge",(4.6,4,7),p+R@np.array([0,h+1.2,0]),v(BA,5),R@eul(0,90,0))
        a2=2*math.pi*(i+1.5)/12
        if abs(((2*math.pi*(i+1)/12+math.pi/2)+math.pi)%(2*math.pi)-math.pi)>.2: # correntes entre eles
            e=np.array([cx+(raio+5)*math.cos(a2),0,cz+(raio+5)*math.sin(a2)]);n=13
            for k in range(n):
                t=(k+.5)/n;c=p*(1-t)+e*t+[0,12-5*math.sin(math.pi*t),0];d=e-p+np.array([0,-5*math.pi*math.cos(math.pi*t),0]);q("Correntes","Block",(.55,1.25,np.linalg.norm(e-p)/n*1.25),c,(46,42,48),alinhar([0,0,1],d)@eul(0,0,90*(k%2)),"Metal",n="Elo")
    for i in range(70): # lascas de rocha em volta
        a=rng.uniform(0,2*math.pi)
        if abs(((a+math.pi/2)+math.pi)%(2*math.pi)-math.pi)<.24: continue
        r=raio+rng.uniform(12,34);h=rng.uniform(7,26);R=eul(rng.uniform(-20,20),rng.uniform(0,90),rng.uniform(-20,20));p=np.array([cx+r*math.cos(a),0,cz+r*math.sin(a)]);q("Rochas","Block",(h*.34,h,h*.3),p+R@np.array([0,h*.35,0]),v(BA,7),R,"Basalt");q("Rochas","Wedge",(h*.3,h*.4,h*.34),p+R@np.array([0,h*1.04,0]),v(BA,7),R@eul(0,90,0),"Basalt")
        if i%4==0: q("Rochas","Block",(.35,h*.7,h*.31),p+R@np.array([h*.1,h*.4,0]),BR,R,"Neon",n="Brasa")
    for i in range(16): # pedras que flutuam
        a=2*math.pi*i/16;r=raio+rng.uniform(4,16);t=rng.uniform(1.6,4.6);q("Flutuantes","Block",(t,t*.7,t*1.1),(cx+r*math.cos(a),rng.uniform(24,44),cz+r*math.sin(a)),v(BC,8),eul(*rng.uniform(-60,60,3)),"Basalt",n="Folha")
    z=cz-raio-7 # portal quebrado, do lado de quem chega
    for s,h in((-1,26),(1,19)): q("Portal","Cylinder",(h,3,3),(cx+s*12,h/2,z),(132,34,28),eul(0,0,90),"Wood",n="Coluna");q("Portal","Cylinder",(2.4,4.2,4.2),(cx+s*12,1,z),(40,36,42),eul(0,0,90),n="Coluna");[q("Portal","Cylinder",(.7,3.4,3.4),(cx+s*12,5+k*4,z),OU,eul(0,0,90),"Metal",n="Anel") for k in range(3)]
    q("Portal","Block",(20,2,3.2),(cx-6,25.5,z),(120,30,26),eul(0,0,-7),"Wood",n="Viga");q("Portal","Block",(24,1.2,4.4),(cx-6,27.4,z),(38,34,40),eul(0,0,-7),"Wood",n="Telhado");q("Portal","Block",(12,1.5,2),(cx-6.5,20,z),(120,30,26),eul(0,0,-3),"Wood",n="Viga");q("Portal","Block",(13,2,3),(cx+15,1.2,z+7),(120,30,26),eul(6,35,8),"Wood",n="Viga")
    # pedestal da pérola: garras de bronze segurando a luz
    c=np.array([cx,0,cz-raio*.74]);g="Pedestal"
    for t,y,k in(((5,.8,5),.5,BC),((3.4,2.6,3.4),2,BA),((4.4,.6,4.4),3.4,OU)): q(g,"Block",t,c+[0,y,0],k,eul(0,45,0),"Metal" if k==OU else "Slate",n="Traco")
    for i in range(5):
        a=2*math.pi*i/5;d=np.array([math.cos(a),0,math.sin(a)]);p0=c+[0,3.6,0]+d*1.5
        for k,(o,u) in enumerate((((.5,1.1),(.9,1.3)),((.2,2.3),(-.35,1.2)))): q(g,"Block",(.4-.08*k,1.5,.4-.08*k),p0+d*o[0]+[0,o[1],0],OU,alinhar([0,1,0],d*u[0]+np.array([0,1,0])),"Metal",n="Traco")
    q(g,"Ball",(2.7,2.7,2.7),c+[0,5.5,0],(255,196,92),None,"Neon",n="Perola")
if __name__=="__main__":
    M.rng=np.random.default_rng(9);altar(0,165,54);M.caminho((0,54),(0,109));print(len(A))
    import kira
    if "ver" in __import__("sys").argv: kira.ver(A[:],"altar_previa.png",(((60,70,60),(0,4,170)),((8,9,92),(0,14,150))),W=1000,H=620,fov=62)
    M.salvar_arena("Altar")
