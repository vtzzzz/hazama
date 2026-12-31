"""As seis regiões de Hazama. Cada função devolve (Regiao, céu). Norte é -z; o jogador chega pelo sul."""
from base import *
def aokiri():
    s=Regiao('Aokiri',11);R=s.ilha(sem=1);s.agua=0.;br=np.hypot(X*.9,Z+10)
    s.H=7+ruido(1,9)*4+ruido(2,4)*1.6+suave(118,205,br)*(34+ruido(3,7)*26)*suave(150,-120,Z*.9+40)+suave(130,190,np.abs(X))*22*(1+ruido(4,6)*.6)
    s.M[:]=0;s.M[ruido(5,3)>.25]=1
    rio=[(-60,-225),(-38,-150),(0,-95),(18,-40),(60,10),(100,52)];d=np.minimum(dist(rio)-9,np.hypot(X-108,Z-62)-50);k=1-suave(0,20,d);s.H=s.H*(1-k)+(-7+ruido(6,3))*k
    s.mat(s.H<1.6,'Sand');s.mat((s.incl()>.95)&(s.H>8),'Rock')
    # casa da Convergência
    s.plano(-72,-6,56,11.5,22);s.trilha([(0,205),(-6,150),(-24,100),(-60,62),(-72,40)],6,'Cobblestone');s.trilha([(-36,2),(-12,-2),(6,-18)],5,'Cobblestone');s.trilha([(34,-34),(62,-60),(78,-86)],5,'Cobblestone')
    s.M[(np.abs(X+72)<30)&(np.abs(Z-16)<20)]=MATS.index('Pavement');y=11.5;s.g='Escola'
    s.casa(-72,-30,46,24,11,0,y=y,andares=2,tel=(52,74,92),base=3.2,mad=(120,48,36));s.casa(-112,-2,22,15,8,90,y=y,tel=(52,74,92),mad=(120,48,36));s.casa(-32,-22,20,14,8,-60,y=y,tel=(52,74,92),mad=(120,48,36));s.pagode(-112,-44,17,4,8,y=y)
    for sx in(-1,1):
        for k in range(3): s.lanterna(-72+sx*13,34-k*13,y)
    s.torii(-72,48,20,19);s.b((26,.6,16),(-72,y+.2,8),(196,176,140),None,'WoodPlanks')
    for k in range(5): # bonecos de treino
        x=-98+k*6;z=22;s.viga((x,y,z),(x,y+5.4,z),.8,(150,110,72));s.viga((x-1.8,y+3.8,z),(x+1.8,y+3.8,z),.6,(150,110,72));s.el((1.8,2,1.8),(x,y+6,z),(206,176,120),None,'Fabric','Boneco')
    s.varal((-85,y+13,42),(-59,y+13,42),5);s.varal((-94,y+10,-16),(-94,y+10,24),6)
    # aldeia da chegada
    s.g='Aldeia'
    for x,z,a,t in((-40,142,60,(110,60,52)),(26,136,-60,(58,66,82)),(38,104,-90,(110,60,52)),(-66,112,40,(58,66,82))): s.casa(x,z,16,12,7,a,tel=t,andares=1)
    for x,z in((8,168),(-22,160),(-2,128),(-30,84),(-46,66)): s.lanterna(x+9,z)
    s.torii(0,184,22,22);a=(-26,s.h(-26,132)+11,132);s.varal(a,(16,s.h(16,132)+11,130),7)
    for k in range(4): x,z=(4+k*7,112-k*5);h=s.h(x,z);s.b((5,2.6,3),(x,h+1.3,z),(134,90,58),None,'WoodPlanks');s.aba((x,h+6,z),7,5,1,.6,1.6,.35,((196,70,54),(70,110,130))[k%2],'Fabric');[s.viga((x+e*2.6,h,z+f*1.6),(x+e*2.6,h+6.2,z+f*1.6),.3,(92,58,40)) for e in(-1,1) for f in(-1,1)]
    # ponte e Bosque do Sopro
    s.g='Ponte';s.ponte((4,s.h(3,-17)+.4,-17),(36,s.h(37,-36)+.4,-36),9,6)
    s.g='BosqueDoSopro';bx,bz=92,-118;s.plano(bx,bz,34,15,20,'LeafyGrass');yb=15;tr=(120,104,96)
    for k in range(9): # raízes
        a=k*.7;p0=np.array([bx,yb+9,bz]);p1=p0+[math.cos(a)*13,-6,math.sin(a)*13];p2=p0+[math.cos(a+.2)*26,-10.5,math.sin(a+.2)*26];s.viga(p0,p1,4,tr,forma='Cylinder');s.viga(p1,p2,2.6,tr,forma='Cylinder')
    pt=[(bx,yb-2,bz),(bx+3,yb+20,bz-2),(bx-2,yb+38,bz+2),(bx+2,yb+54,bz)]
    for k,(u,v) in enumerate(zip(pt,pt[1:])): s.viga(u,v,13-3*k,tr,forma='Cylinder')
    for k in range(15):
        a=k*2.4;r=(0 if k==0 else 14+9*(k%3));c=np.array([bx+math.cos(a)*r,yb+56+(k%4)*4-r*.32,bz+math.sin(a)*r]);s.viga(pt[2],c,2.2,tr,forma='Cylinder');w=s.rng.uniform(20,27);s.el((w,w*.5,w),c,((126,226,206),(168,240,220),(238,170,206))[k%3],eul(0,k*20,0),'LeafyGrass');s.el((w*.5,w*.2,w*.5),c-[0,w*.2,0],(150,255,232),None,'Neon','Luz') if k%3==0 else None
    for k in range(16): a=k*2.4;r=10+k*.9;x,z=bx+math.cos(a)*r,bz+math.sin(a)*r;h=s.rng.uniform(22,40);s.b((.18,h,.18),(x,yb+58-h/2,z),(180,255,236),None,'Neon',.35,'Luz')
    s.luz((bx,yb+20,bz+8),(130,255,226),75,1.7);s.torii(80,-88,17,17,-28);s.espalha(11,lambda x,y,z:s.arvore(x,y,z,s.rng.uniform(17,25),((126,214,196),(232,164,200))[int(s.rng.integers(2))],tr),cond=lambda x,y,z:36<math.hypot(x-bx,z-bz)<74 and y>2,sep=13)
    # mosteiro afundado
    s.g='Mosteiro';s.pagode(112,66,24,5,9,y=-13,tel=(72,86,92),mad=(96,72,60),luz=(150,232,220));s.casa(86,86,20,14,8,30,y=-6.5,tel=(72,86,92),luz=(150,232,220));s.casa(138,88,18,14,8,-40,y=-5.5,tel=(72,86,92),luz=(150,232,220));s.torii(76,50,16,13,40,y=-3)
    for k in range(16): a=s.rng.uniform(0,6.28);r=s.rng.uniform(20,46);x,z=108+r*math.cos(a),62+r*math.sin(a);s.cil(s.rng.uniform(2.5,5),.25,(x,.15,z),(96,146,84),'Grass','Folha');(k%3==0) and s.el((1.5,1.2,1.5),(x,.8,z),(244,176,204),None,'SmoothPlastic')
    # bambuzais e mata
    s.g='Bambuzal'
    for cx,cz,n in((-150,60,34),(-26,-92,30),(-140,-90,30),(150,-30,26),(56,166,22),(-110,140,24)):
        for _ in range(n):
            x,z=cx+s.rng.normal()*17,cz+s.rng.normal()*17
            if abs(x)<200 and abs(z)<200 and s.pode(x,z,1) and not s.fora[int((z+MEIO)/4),int((x+MEIO)/4)] and s.h(x,z)>1.5: s.bambu(x,s.h(x,z),z,s.rng.uniform(24,38))
    s.g='Mata';s.espalha(34,lambda x,y,z:s.arvore(x,y,z,s.rng.uniform(13,20),((196,92,64),(120,150,76),(228,150,70))[int(s.rng.integers(3))]),sep=17,folga=5);s.espalha(40,lambda x,y,z:s.rocha(x,z,s.rng.uniform(2,6)),sep=9)
    return s,dict(sol=(-.55,.5,.5),cor=(1.0,.86,.66),amb=(.5,.58,.62),zenite=(.42,.62,.72),nevoa=(.76,.85,.83),dist=(70,560),agua=(92,164,166))
def shizume():
    s=Regiao('Shizume',22);s.ilha(sem=2);s.agua=-1.5
    s.H=6+ruido(1,8)*8+ruido(2,3)*2.4+suave(140,205,np.hypot(X,Z))*18*(1+ruido(3,6));s.M[:]=1;s.M[ruido(5,3)>.2]=0;s.M[ruido(6,4)>.45]=MATS.index('Mud')
    rio=[(-215,-40),(-120,-30),(-70,20),(-90,90),(-150,130)];k=1-suave(7,24,dist(rio));s.H=s.H*(1-k)-7*k;s.mat(s.H<0,'Mud')
    s.trilha([(0,205),(8,140),(-10,80),(10,20),(0,-40),(0,-86)],7,'Ground');s.trilha([(6,30),(60,40),(110,30)],5,'Ground')
    ca=(92,72,58)
    def gigante(x,z,alt=105,r=9,casa=None):
        y=s.h(x,z);s.g='ArvoresGigantes';p=[np.array([x,y-3,z]),np.array([x+s.rng.uniform(-4,4),y+alt*.36,z+s.rng.uniform(-4,4)]),np.array([x+s.rng.uniform(-9,9),y+alt*.7,z+s.rng.uniform(-9,9)]),np.array([x+s.rng.uniform(-12,12),y+alt,z+s.rng.uniform(-12,12)])]
        for k in range(3):
            s.viga(p[k],p[k+1],r*2*(1-.23*k),ca,forma='Cylinder')
            for j in range(4): a=j*1.57+k;o=np.array([math.cos(a),0,math.sin(a)])*r*(1-.23*k)*.72;s.viga(p[k]+o,p[k+1]+o*.8,r*.75*(1-.2*k),(106,84,66),forma='Cylinder')
        for j in range(7): # raízes que saem do chão
            a=j*.9+s.rng.uniform(0,.3);o=np.array([math.cos(a),0,math.sin(a)]);q0=np.array([x,y+13,z])+o*r*.6;q1=np.array([x,y+6,z])+o*r*1.7;q2=np.array([x,0,z])+o*r*3;q2[1]=s.h(q2[0],q2[2])-1;s.viga(q0,q1,r*.62,ca,forma='Cylinder');s.viga(q1,q2,r*.42,ca,forma='Cylinder');j%2==0 and s.el((r*.9,r*.2,r*.9),q1+[0,r*.3,0],(110,150,64),None,'Grass')
        for j in range(12):
            a=j*2.4;rr=0 if j==0 else 16+11*(j%3);c=p[3]+[math.cos(a)*rr,s.rng.uniform(-10,6)-rr*.22,math.sin(a)*rr];w=s.rng.uniform(26,36);j and s.viga(p[2],c,r*.3,ca,forma='Cylinder');s.el((w,w*.42,w),c,((62,104,54),(80,126,60),(48,88,56))[j%3],eul(0,j*30,0),'LeafyGrass')
        for j in range(7): a=s.rng.uniform(0,6.28);rr=s.rng.uniform(12,30);h=s.rng.uniform(20,48);s.b((.35,h,.35),p[2]+[math.cos(a)*rr,14-h/2,math.sin(a)*rr],(84,122,58),None,'Grass',0,'Folha')
        s.livre.append((x,z,r*2.2));return p
    G=[(-52,64),(56,82),(66,-14),(-62,-40),(-128,36),(130,-52),(-112,-112),(118,116),(-70,150),(60,-128)]
    P_=[gigante(x,z,s.rng.uniform(92,122),s.rng.uniform(8,11)) for x,z in G]
    # casas suspensas
    s.g='CopaDoPovo';pl=[]
    for i,(alt,ang) in enumerate(((36,30),(44,-40),(32,10),(40,60))):
        x,z=G[i];q=P_[i][1];yb=s.h(x,z)+alt;d=un(np.array([-x,0,20-z]));c=np.array([q[0],yb,q[2]])+d*13;s.cil(26,1.2,c,(124,88,58),'WoodPlanks')
        for k in range(6): a=k*1.05;s.viga(c+[math.cos(a)*11,-.5,math.sin(a)*11],[q[0],yb-14,q[2]],1,ca)
        s.casa(c[0],c[2],11,9,6.5,math.degrees(math.atan2(d[0],d[2])),y=c[1]-.4,tel=(88,120,66),mad=(96,66,46),par=(196,176,136),base=1.2,luz=(196,255,150),pedra=(124,88,58));s.livre.pop();pl.append(c)
        for k in range(12): a=k*.5236;s.b((.4,3,.4),c+[math.cos(a)*12.4,1.8,math.sin(a)*12.4],(112,78,52),None,'Wood')
    for a,b in((0,1),(1,2),(2,3),(3,0)):
        u=pl[a];v=pl[b];d=un(v-u);u=u+d*12;v=v-d*12;s.ponte(u+[0,.6,0],v+[0,.6,0],4.5,-7,(108,78,52),(128,94,62),16);s.varal(u+[0,6,0],v+[0,6,0],7,(190,255,140),8)
    # templo engolido por raízes
    s.g='TemploEngolido';y=s.plano(0,-128,42,8,20,'Slate');pe=(118,126,108)
    for k in range(4): w=66-13*k;s.b((w,6,w*.8),(0,y+2+k*5.4,-134),pe,None,'Slate',0);s.b((w*1.03,1.1,w*.83),(0,y+5+k*5.4,-134),(96,106,88),None,'Slate')
    s.escada((0,y,-92),(0,y+16,-118),15,(128,134,116));yt=y+21;s.telhado(0,yt+13,-134,30,24,11,(70,88,66),(150,130,80))
    for sx in(-1,1):
        for k in range(3): s.coluna(sx*12,yt,-126-8*k,13,2.4,pe,'Slate')
        s.b((4,6.5,4),(sx*13,y+3,-90),pe,None,'Slate');s.el((5,5,5),(sx*13,y+8.6,-90),(128,134,116),None,'Slate','Pedra')
    s.b((9,11,1),(0,yt+5,-123),(24,32,24),None,'Slate');[s.p('Ball',(1.2,)*3,(e*2,yt+7,-122.2),(190,255,110),None,'Neon') for e in(-1,1)];s.luz((0,yt+6,-116),(170,255,110),42,1.5)
    for k in range(11): a=k*.6;x=36*math.cos(a);z=-134+32*math.sin(a);q=[np.array([x*1.3,y-2,-134+(z+134)*1.3]),np.array([x*.8,y+14+4*(k%3),-134+(z+134)*.75]),np.array([x*.25,yt+16+(k%4)*2,-134+(z+134)*.2])];[s.viga(u,v,4.4-1.2*j,ca,forma='Cylinder') for j,(u,v) in enumerate(zip(q,q[1:]))]
    # cogumelos, samambaias, arbustos
    s.g='Vegetacao'
    def cogu(x,y,z):
        h=s.rng.uniform(3,11);c=((120,255,200),(255,150,110),(170,140,255))[int(s.rng.integers(3))];s.cil(h*.16,h,(x,y+h/2-.5,z),(226,216,196),n='Cogumelo');s.el((h*.95,h*.42,h*.95),(x,y+h-.4,z),mix(c,(90,60,60),.35),None,'SmoothPlastic','Cogumelo');s.cil(h*.8,.2,(x,y+h-.7,z),c,'Neon','Luz');h>7.5 and s.luz((x,y+h-2,z),c,20,1)
    s.espalha(46,cogu,sep=9)
    def samam(x,y,z): [s.p('Block',(1.5,.2,s.rng.uniform(5,8)),np.array([x,y+1.6,z])+eul(0,a,0)@np.array([0,0,2.6]),(76,128,58),eul(0,a,0)@eul(24,0,0),'Grass',0.,'Folha') for a in range(0,360,60)]
    s.espalha(80,samam,sep=7);s.espalha(30,lambda x,y,z:s.rocha(x,z,s.rng.uniform(3,8),(96,108,88)),sep=14);s.espalha(24,lambda x,y,z:s.arvore(x,y,z,s.rng.uniform(16,28),(70,116,58),ca),sep=18,folga=6)
    s.torii(4,172,20,20,0,(110,84,60),(74,88,58));[s.lanterna(x,z,cor=(180,255,130)) for x,z in((14,120),(-20,60),(18,0),(-14,-60),(14,-80))]
    return s,dict(sol=(.35,.85,.35),cor=(.78,.86,.5),amb=(.4,.52,.42),zenite=(.2,.36,.27),nevoa=(.42,.56,.44),dist=(50,430),agua=(70,110,84),lanterna=1.)
def mizukage():
    s=Regiao('Mizukage',33);s.ilha(raio=216,sem=3);s.agua=0.
    s.H=-15+ruido(1,8)*5+ruido(2,3)*1.5;isl=[(0,170,44,9),(-86,72,48,13),(92,84,36,9),(-128,-60,40,19),(16,10,30,6),(130,-24,26,8)]
    for x,z,r,a in isl: d=np.hypot(X-x,Z-z)+ruido(int(r),4)*9;s.H=np.maximum(s.H,-15+(15+a)*suave(r+16,r*.45,d))
    s.M[:]=MATS.index('Sand');s.mat(s.H>4.6,'Grass');s.mat(s.incl()>1.1,'Rock')
    ma=(132,104,82);te=(46,104,120);s.g='AldeiaDaMare'
    for x,z,a in((-86,72,20),(-108,58,70),(-66,92,-20),(92,84,-40),(4,166,0)): s.casa(x,z,17,13,7.5,a,tel=te,mad=ma,par=(232,226,208),andares=2 if x==-86 else 1,luz=(255,206,130))
    def pal(a,b,l=7):
        a=np.array(a,float);b=np.array(b,float);n=max(2,int(np.linalg.norm(b-a)/9));s.viga([a[0],2.4,a[1]],[b[0],2.4,b[1]],.4,ma);d=un(b-a);R=eul(0,math.degrees(math.atan2(d[0],d[1])),0);L=np.linalg.norm(b-a);m=(a+b)/2;s.b((l,.7,L),(m[0],3,m[1]),(156,124,92),R,'WoodPlanks')
        for k in range(n+1):
            q=a+(b-a)*k/n;[s.cil(1.1,19,np.array([q[0],-4,q[1]])+R@np.array([e*l/2,0,0]),ma,'Wood') for e in(-1,1)];k%3==1 and s.lamp(q[0]+l/2,7.4,q[1],(255,200,120),1.5,True)
    pal((0,146),(8,34));pal((-4,118),(-60,90));pal((6,112),(66,92));pal((-104,42),(-122,-26));pal((38,12),(112,-20))
    for x,z,a in((-40,116,20),(44,120,-30),(-26,72,60),(40,66,-10),(-70,24,30)): # palafitas e barcos
        s.b((15,.8,13),(x,3.4,z),(156,124,92),eul(0,a,0),'WoodPlanks');s.casa(x,z,11,9,6,a,y=3.2,tel=te,mad=ma,base=.6,luz=(255,206,130),pedra=ma);[s.cil(1.2,20,np.array([x,-5,z])+eul(0,a,0)@np.array([e*6,0,f*5]),ma,'Wood') for e in(-1,1) for f in(-1,1)]
    def barco(x,z,a,l=16,vela=(230,110,80)):
        R=eul(0,a,0);q=lambda i,j,k:np.array([x,0,z],float)+R@np.array([i,j,k],float);s.b((l*.3,1.6,l*.7),q(0,.5,0),(120,74,50),R,'WoodPlanks')
        for e in(-1,1): s.b((.5,1.8,l*.72),q(e*l*.16,1.6,0),(142,88,58),R@eul(0,0,-e*14),'Wood');s.b((l*.24,1.3,l*.26),q(0,1.6,e*l*.43),(142,88,58),R@eul(-e*26,0,0),'Wood')
        s.viga(q(0,1,0),q(0,l*.95,0),.6,ma);[s.b((l*.56,l*.17,.25),q(0,l*(.34+.18*k),.6),vela,R@eul(6,0,0),'Fabric') for k in range(3)]
    for v in((-20,150,30),(26,96,-50),(66,48,15),(-54,46,80),(150,60,100)): barco(*v,l=s.rng.uniform(13,20),vela=((230,110,80),(236,226,200),(80,150,170))[int(s.rng.integers(3))])
    # torii gigante no mar, porta das ruínas
    s.g='PortalDoMar';s.torii(0,-46,58,56,0,(196,58,46),y=-10)
    # ruínas submersas
    s.g='RuinasSubmersas';rc=(176,190,180)
    for k in range(4): w=92-19*k;s.b((w,5,w*.72),(0,-12+k*5,-128),rc,None,'Limestone')
    s.escada((0,-10,-78),(0,5.5,-106),22,rc,'Limestone')
    for k in range(18):
        a=2*math.pi*k/18;x,z=26*math.cos(a),-128+19*math.sin(a)
        if abs(x)<6 and z>-128: continue
        s.coluna(x,5,z,s.rng.uniform(9,20),2.8,rc,quebra=k%3==0)
    s.aba((0,25,-128),36,28,8,6,9,1.2,(120,150,150),'Limestone');[s.coluna(e*12,5,-128+f*9,20,3.2,rc) for e in(-1,1) for f in(-1,1)];s.p('Ball',(8,)*3,(0,16,-128),(120,240,255),None,'Neon');s.anel((0,16,-128),7.4,.8,(212,176,96),eul(24,0,18));s.anel((0,16,-128),9,.7,(212,176,96),eul(-40,30,0));s.luz((0,16,-124),(110,235,255),60,1.8)
    for k in range(26):
        x,z=s.rng.uniform(-110,110),s.rng.uniform(-195,-70)
        if math.hypot(x,z)>186 or abs(x)<52 and -170<z<-88: continue
        R=eul(s.rng.uniform(-16,16),s.rng.uniform(0,90),s.rng.uniform(-16,16));s.coluna(x,-15,z,s.rng.uniform(12,30),3.4,rc,quebra=True,rot=R) if k%4 else s.coluna(x,-9,z,20,3,rc,rot=eul(0,k*40,82))
    # âncora de Kaishin
    s.g='AncoraDeKaishin';c=np.array([74,0,-122.]);R=eul(12,30,16);q=lambda *v:c+R@np.array(v,float);fe=(66,96,104);s.viga(q(0,-14,0),q(0,46,0),5,fe,'Metal',forma='Cylinder');s.viga(q(-13,38,0),q(13,38,0),3.4,fe,'Metal',forma='Cylinder');s.anel(q(0,51,0),5.4,2,fe,R@eul(90,0,0),14)
    for e in(-1,1):
        pt=[q(e*r*1.,h,0) for r,h in((0,-12),(9,-10),(17,-3),(21,7))];[s.viga(u,v,4.4-.6*k,fe,'Metal',forma='Cylinder') for k,(u,v) in enumerate(zip(pt,pt[1:]))];s.aba(q(e*21,6,0),9,4,.2,.2,8,1.4,fe,'Metal',R=R)
    for k in range(17): t=k/16;s.b((3,3,6.2),q(0,51,0)*(1-t)+np.array([168,-16,-170])*t-[0,16*math.sin(math.pi*t),0],(84,112,118),alinhar([0,0,1],np.array([168,-16,-170])-q(0,51,0))@eul(0,0,90*(k%2)),'Metal')
    for k in range(9): s.b((1.1,2.6,.5),q(0,2+4*k,2.6),(110,240,255),R,'Neon',0,'Luz')
    # frota afundada
    s.g='FrotaAfundada'
    def navio(x,y,z,R,l):
        q=lambda *v:np.array([x,y,z],float)+R@(np.array(v,float)*l);md=(96,72,58)
        for k in range(9):
            t=(k-4)/4.5;w=.3*math.sqrt(max(.03,1-abs(t)**2.4));s.b((w*l,.05*l,.12*l),q(0,0,t),md,R,'WoodPlanks')
            for e in(-1,1): s.b((.04*l,.2*l,.12*l),q(e*w*.55,.08,t),(112,82,62),R@eul(0,0,-e*14),'WoodPlanks') if (k+e)%5 else None
        for zz,h in((-.35,.55),(.15,.8)): s.viga(q(0,0,zz),q(0,h,zz),.035*l,md,forma='Cylinder');s.viga(q(-.26,h*.75,zz),q(.26,h*.75,zz),.025*l,md);s.b((.4*l,.3*l,.01*l),q(0,h*.5,zz+.03),(190,184,166),R@eul(8,0,4),'Fabric',.1)
        s.b((.24*l,.18*l,.22*l),q(0,.13,.72),(112,82,62),R,'WoodPlanks')
    navio(-78,-4,-134,eul(-20,35,18),46);navio(-138,-9,-120,eul(10,-60,-34),40);navio(150,-6,-78,eul(-28,80,10),38)
    # corais e pedras
    s.g='Coral';co=((255,120,120),(255,170,90),(190,130,255),(110,230,200))
    def coral(x,y,z): c=co[int(s.rng.integers(4))];[s.viga((x,y-.5,z),(x+s.rng.uniform(-4,4),y+s.rng.uniform(4,10),z+s.rng.uniform(-4,4)),s.rng.uniform(.8,1.6),c,'SmoothPlastic','Coral','Cylinder') for _ in range(5)]
    s.espalha(48,coral,cond=lambda x,y,z:y<-6,sep=9);s.espalha(26,lambda x,y,z:s.rocha(x,z,s.rng.uniform(5,13),(104,116,122)),cond=lambda x,y,z:y<2,sep=16);s.espalha(20,lambda x,y,z:s.arvore(x,y,z,s.rng.uniform(12,17),(88,152,92),(120,92,70),torta=.26),sep=9,folga=3)
    s.torii(0,190,18,18,0)
    return s,dict(sol=(-.4,.42,-.55),cor=(1.0,.8,.6),amb=(.52,.62,.7),zenite=(.3,.55,.72),nevoa=(.86,.82,.76),dist=(120,700),agua=(36,146,168))
def raiko():
    s=Regiao('Raiko',44);s.ilha(sem=4);r=np.hypot(X,Z+40);s.agua=None
    pic=lambda x,z,h,l:h*np.exp(-(np.hypot(X-x,Z-z)/l)**1.35)
    s.H=8+ruido(1,7)*5+pic(0,-120,112,58)+pic(-128,-40,82,42)+pic(130,-66,90,42)+pic(-90,-160,70,36)+pic(96,-168,64,34)+pic(-160,70,46,34)+pic(164,60,50,34);cr=np.abs(ruido(7,4));s.H+=suave(24,70,s.H)*(1-cr*2.2)*15+ruido(8,2)*2.6
    s.H=np.round(s.H/7)*7*.35+s.H*.65
    s.plano(0,-118,30,101,18,'Slate');s.plano(-58,34,28,14,18,'Slate');s.plano(64,30,34,13,18,'Ground')
    s.trilha([(0,205),(0,140),(0,80),(0,30)],7,'Slate');s.trilha([(0,60),(-30,44),(-52,38)],5,'Slate');s.trilha([(0,56),(34,42),(56,34)],5,'Ground')
    sob=[(0,34,14),(-26,10,28),(-46,-22,45),(-52,-60,66),(-36,-88,84),(-10,-94,101)];s.M[s.M==0]=MATS.index('Slate');k=s.incl();s.mat((k>.8),'Rock');s.mat((s.H>58)&(k<1.7),'Snow');s.mat((s.H<20)&(ruido(9,4)>.12)&(k<.5)&(s.M==MATS.index('Slate')),'Grass');s.rampa(sob,5.5,'Pavement');cb=(204,118,66);lz=(140,214,255)
    # santuário de Hatagami no pico
    s.g='SantuarioDoTrovao';y=101;s.pagode(0,-124,21,3,9,y=y,tel=(54,62,92),mad=(70,78,120),cr=(226,190,90),luz=lz,par=(206,210,220));s.torii(0,-92,18,18,0,(70,86,150),y=y)
    for k in range(8): # anel de hastes de cobre
        a=2*math.pi*k/8+.39;x,z=27*math.cos(a),-118+27*math.sin(a);s.viga((x,y-3,z),(x,y+26,z),1.3,cb,'Metal',forma='Cylinder');s.p('Ball',(3,)*3,(x,y+27,z),lz,None,'Neon');s.anel((x,y+17,z),2.2,.5,cb,n=8);s.anel((x,y+21,z),1.7,.5,cb,n=8)
    s.luz((0,y+16,-100),lz,60,1.8);[s.lanterna(x+7*e,z+4,cor=lz) for (x,z,_),e in zip(sob[1:5],(1,1,1,1))]
    # cabana de Hatagami, forjas dos Talha-Raios
    s.g='Forjas'
    for x,z,a in((-58,24,0),(-78,44,70),(-40,50,-40)): s.casa(x,z,16,13,7.5,a,y=14,tel=(66,70,84),mad=(84,62,52),par=(150,140,136),luz=(255,150,70),pedra=(88,90,98));q=np.array([x,14,z])+eul(0,a,0)@np.array([5,0,-5]);s.cil(3.4,19,q+[0,10,0],(96,92,96),'Slate');s.cil(4,1.2,q+[0,19.5,0],(66,62,66),'Slate');s.p('Ball',(2.4,)*3,q+[0,19.6,0],(255,140,60),None,'Neon')
    s.b((7,3,4),(-58,15.5,42),(70,72,80),None,'Metal');s.b((4,1.4,2.4),(-58,17.6,42),(255,140,60),None,'Neon');s.luz((-58,20,44),(255,150,80),26,1.4)
    # minas eletrificadas
    s.g='MinasEletrificadas';my=13;mz=-4;s.b((34,26,18),(74,my+10,mz-10),(92,90,98),eul(0,8,0),'Slate',0,'Pedra');s.rocha(60,mz-8,16,(92,90,98),y=my);s.rocha(92,mz-6,18,(92,90,98),y=my);s.b((14,14,4),(74,my+7,mz+1),(16,18,28),eul(0,8,0),'Slate')
    for k in range(3): z=mz+3+k*7;[s.viga((74+e*8,my,z),(74+e*7,my+15,z),1.4,(104,74,54)) for e in(-1,1)];s.viga((64,my+15,z),(84,my+15,z),1.6,(104,74,54));s.lamp(74,my+12,z,lz,1.6,k==1)
    for e in(-1,1): s.viga((74+e*2.2,my+.5,mz),(66+e*2.2,my+.5,58),.45,(150,120,100),'Metal')
    for k in range(12): t=k/11;s.b((7,.4,1.3),(74-8*t,my+.2,mz+2+54*t),(98,70,52),eul(0,-8,0),'Wood')
    for z in(20,38): x=74-8*(z-mz)/62;s.b((5,3.4,7),(x,my+3,z),(120,90,72),None,'Metal');s.cristal(x,my+4.4,z,5,(120,220,255),5)
    # hastes que colhem raios
    s.g='Hastes'
    def haste(x,y,z):
        h=s.rng.uniform(24,40);s.viga((x,y-2,z),(x+s.rng.uniform(-2,2),y+h,z),1.1,cb,'Metal',forma='Cylinder');s.p('Ball',(2.2,)*3,(x,y+h+.8,z),lz,None,'Neon');[s.anel((x,y+h*f,z),2.6*(1.15-f),.45,cb,n=8) for f in(.5,.66,.82)];s.b((5,1.6,5),(x,y+.4,z),(96,98,108),None,'Slate')
    ps=s.espalha(15,haste,sep=36,folga=3,cond=lambda x,y,z:y<70)
    s.g='Cristais';s.espalha(34,lambda x,y,z:(s.cristal(x,y-.6,z,s.rng.uniform(5,15),((120,216,255),(170,150,255))[int(s.rng.integers(2))]),s.rng.uniform()<.35 and s.luz((x,y+5,z),lz,24,1.1)),sep=17,folga=2)
    # ilhas de pedra que flutuam e a serpente de nuvem
    s.g='PedrasFlutuantes'
    for k in range(15):
        a=k*2.4;r=60+k*9;x,z=r*math.cos(a),-70+r*math.sin(a)*.8;y=s.rng.uniform(70,130);t=s.rng.uniform(9,18)
        if abs(x)<42 and z>-120 or math.hypot(x,z)>205: continue
        s.b((t,.9,t*.9),(x,y+.4,z),(232,240,250),eul(0,k*37,0),'Snow',0,'Pedra');s.b((t*.8,.9,t*1.05),(x,y+.3,z),(232,240,250),eul(0,k*37+38,0),'Snow',0,'Pedra')
        for j in range(5): w=t*(1.02-.2*j);s.b((w,t*.24,w*.9),(x+s.rng.uniform(-.06,.06)*t,y-t*(.1+.2*j),z+s.rng.uniform(-.06,.06)*t),(108,106,118),eul(s.rng.uniform(-7,7),k*37+j*33,s.rng.uniform(-7,7)),'Rock',0,'Pedra')
        k%3==0 and s.cristal(x,y+.6,z,7,lz,3)
    s.g='Mata';s.espalha(46,lambda x,y,z:s.pinheiro(x,y-1,z,s.rng.uniform(15,28),(58,88,84),(228,238,248) if y>34 else None),sep=11,folga=3,cond=lambda x,y,z:y<76);s.espalha(40,lambda x,y,z:s.rocha(x,z,s.rng.uniform(4,10),(104,104,114),'Rock'),sep=11)
    s.torii(0,176,22,22,0,(70,86,150));[s.lanterna(e*11,z,cor=lz) for z in(150,120,90) for e in(-1,1)]
    s.raios=[(0,130,-118),(-128,96,-40),(130,102,-66)]
    return s,dict(sol=(.5,.62,.4),cor=(.62,.72,.95),amb=(.42,.48,.62),zenite=(.13,.16,.27),nevoa=(.36,.42,.56),dist=(100,620),lanterna=.9)
def kurai():
    s=Regiao('Kurai',55);s.ilha(sem=5);s.agua=-2.
    s.H=6+ruido(1,8)*6+ruido(2,3)*2+suave(120,205,np.hypot(X,Z))*24*(1+ruido(3,5));s.M[:]=MATS.index('Basalt');s.M[ruido(5,4)>.12]=MATS.index('Ground');s.M[ruido(6,3)>.4]=MATS.index('Slate')
    fos=[(-215,-10),(-120,-14),(-60,-24),(0,-28),(60,-24),(120,-14),(215,-10)];k=1-suave(13,24,dist(fos));s.H=s.H*(1-k)-13*k
    k=1-suave(26,46,np.hypot(X-118,Z-96));s.H=s.H*(1-k)-9*k;s.mat(s.H<-2,'Basalt')
    s.plano(0,-118,74,22,14,'Cobblestone');s.plano(-94,86,44,8,18);s.trilha([(0,205),(0,130),(0,60),(0,2)],8,'Cobblestone');s.trilha([(0,110),(-40,96),(-64,90)],6,'Cobblestone');s.trilha([(6,70),(60,60),(84,58)],5,'Ground')
    pt=(44,36,46);ver=(176,34,40);tel=(30,28,38);ou=(206,150,66);lz=(255,92,60);y=22
    # Fortaleza dos Clãs
    s.g='FortalezaDosClas'
    for k in range(3): w=104-24*k;s.b((w,13,w*.8),(0,y+5+k*12,-134),pt,None,'Slate');s.b((w*1.03,1.4,w*.83),(0,y+11.6+k*12,-134),(66,52,62),None,'Slate')
    yy=y+36
    for k in range(4):
        w,d,a=54-10*k,38-7*k,12;s.b((w*.86,a,d*.86),(0,yy+a/2,-134),(70,54,62),None,'SmoothPlastic')
        for i in range(5-k): x=(i-(4-k)/2)*w*.17;s.b((3,a*.5,.5),(x,yy+a*.52,-134+d*.44),lz,None,'Neon');s.b((.4,a*.55,.7),(x,yy+a*.52,-134+d*.445),(40,26,30),None,'Wood')
        for e in(-1,1): s.cil(1.8,a+.4,(e*w*.43,yy+a/2,-134+d*.43),ver,'Wood')
        yy+=a
        if k<3: s.aba((0,yy-.6,-134),w*1.42,d*1.5,w*.76,d*.76,5.4,.9,tel);[s.viga((e*w*.71,yy-.4,-134+f*d*.75),(e*w*.84,yy+4,-134+f*d*.9),1.1,ou,'Metal') for e in(-1,1) for f in(-1,1)]
        else: s.telhado(0,yy-.6,-134,w*1.3,d*1.4,12,tel,ou);[s.viga((e*6,yy+11,-134),(e*13,yy+25,-134),1.8,ou,'Metal') for e in(-1,1)];[s.viga((e*13,yy+25,-134),(e*9,yy+34,-134),1.1,ou,'Metal') for e in(-1,1)]
    s.luz((0,y+48,-104),lz,70,1.6);s.luz((0,y+70,-108),lz,60,1.4)
    # muralha, torres e portão com rosto de oni
    for e in(-1,1):
        s.b((42,20,6),(e*43,y+6,-54),pt,None,'Slate');[s.b((4,3.4,7),(e*(26+8*k),y+17.4,-54),(66,52,62),None,'Slate') for k in range(5)];s.pagode(e*66,-60,15,3,8,y=y+4,par=(70,54,62),mad=ver,tel=tel,cr=ou,luz=lz);s.b((6,20,70),(e*68,y+6,-98),pt,None,'Slate')
    s.b((13,30,10),(-17,y+9,-54),pt,None,'Slate');s.b((13,30,10),(17,y+9,-54),pt,None,'Slate');s.b((24,12,9),(0,y+22,-54),(150,30,36),None,'Wood')
    f=-49.2;s.b((21,11,1.6),(0,y+22,f),(168,36,40),None,'SmoothPlastic')
    for e in(-1,1):
        s.p('Wedge',(1.4,3.4,7),(e*5,y+24,f+1),(255,210,90),eul(0,-e*90,0)@eul(0,0,0),'Neon');s.b((8.6,1.8,1.6),(e*5,y+26.6,f+1),(70,18,24),eul(0,0,e*20));s.viga((e*7,y+27,f),(e*13,y+38,f+2),2.6,(230,214,180),'SmoothPlastic',forma='Cylinder');s.viga((e*13,y+38,f+2),(e*10,y+46,f+3),1.5,(230,214,180),'SmoothPlastic',forma='Cylinder');s.aba((e*5.4,y+16.6,f+1),2.4,1.8,.1,.1,5,.6,(240,230,206),'SmoothPlastic')
    s.el((5,4.4,4),(0,y+21.4,f+1),(150,28,34),None,'SmoothPlastic');s.b((13,1.6,1.4),(0,y+17.4,f+1),(36,12,16));s.luz((0,y+22,f+8),(255,140,70),36,1.6)
    s.g='PonteDaFortaleza';s.ponte((0,s.h(0,2)+.6,2),(0,y+.6,-50),14,3,ver,(74,54,56),18)
    # aldeia em festa dos Clãs Livres
    s.g='ClasLivres';cs=[(-94,60,0),(-126,84,90),(-116,116,130),(-70,118,200),(-60,72,-60)]
    for x,z,a in cs: s.casa(x,z,17,13,7.5,a,y=8,tel=((120,36,40),tel)[int(s.rng.integers(2))],mad=(92,40,36),par=(196,168,140),cr=ou,luz=(255,150,70),pedra=(70,62,72))
    s.viga((-94,8,88),(-94,34,88),1.8,ver,forma='Cylinder');[s.varal((-94,33,88),(x,18,z),7,((255,90,60),(255,170,70),(255,120,160)),3) for x,z,a in cs]
    s.cil(15,2.4,(-94,9,88),(110,70,54),'WoodPlanks');s.cil(7,5,(-94,13.2,88),(150,40,38),'Wood');s.cil(6.4,.4,(-94,15.8,88),(236,216,176),'SmoothPlastic');s.luz((-94,20,92),(255,150,80),50,1.6)
    for k in range(4): a=k*1.57+.8;x,z=-94+20*math.cos(a),88+20*math.sin(a);s.cil(4,1,(x,8.4,z),(70,62,72),'Slate');[s.aba((x,8.8,z),2.6-j*.7,2.6-j*.7,.1,.1,4+j*1.6,.2,((255,90,40),(255,190,80))[j],'Neon','Luz') for j in(0,1)];s.luz((x,12,z),(255,130,60),22,1.2)
    # trono abandonado
    s.g='TronoVazio';ty=s.plano(120,-20,24,10,14,'Basalt');s.b((26,3,26),(120,ty+.4,-20),pt,None,'Slate');s.b((18,3,18),(120,ty+3,-22),(60,48,58),None,'Slate');s.b((11,5,9),(120,ty+7,-24),(40,30,40),None,'Basalt');s.b((12,26,2.4),(120,ty+17,-28),(40,30,40),None,'Basalt')
    for e in(-1,1): s.b((2.2,8,9),(120+e*5.6,ty+9,-24),(52,40,50),None,'Basalt');s.viga((120+e*5,ty+28,-28),(120+e*12,ty+40,-28),2,ou,'Metal',forma='Cylinder');s.viga((120+e*12,ty+40,-28),(120+e*8,ty+48,-28),1.2,ou,'Metal',forma='Cylinder')
    s.b((1,16,.6),(120,ty+18,-26.6),(190,70,255),eul(0,0,8),'Neon');s.b((.7,8,.6),(117.6,ty+15,-26.6),(190,70,255),eul(0,0,-24),'Neon');s.luz((120,ty+14,-16),(180,80,255),40,1.6)
    # catacumbas
    s.g='Catacumbas';cy=s.h(100,150);s.rocha(108,152,22,pt,y=cy,n=5);s.b((12,14,5),(100,cy+6,142),(14,10,16),None,'Slate');[s.b((3,18,5),(100+e*8,cy+7,141),(66,52,62),None,'Slate') for e in(-1,1)];s.b((22,4,6),(100,cy+17,141),(66,52,62),None,'Slate');s.p('Ball',(3,)*3,(100,cy+17,137.6),(190,70,255),None,'Neon');s.luz((100,cy+8,134),(180,80,255),30,1.5)
    # mata de bordo vermelho
    s.g='Mata';s.espalha(46,lambda x,y,z:s.arvore(x,y,z,s.rng.uniform(15,26),((176,30,40),(140,24,42),(206,56,44))[int(s.rng.integers(3))],(44,36,40),torta=.24),sep=14,folga=5);s.espalha(16,lambda x,y,z:s.arvore(x,y,z,s.rng.uniform(16,24),(40,32,38),(38,32,38),n=0,torta=.26),sep=15,folga=3);s.espalha(50,lambda x,y,z:s.rocha(x,z,s.rng.uniform(3,9),(58,50,60),'Basalt'),sep=9)
    s.g='Caminho';[s.torii(0,z,20,20,0,ver,(30,24,30)) for z in(182,162,142,122)];[s.lanterna(e*11,z,cor=lz,pedra=(70,62,72)) for z in(100,76,52,28) for e in(-1,1)]
    def lirio(x,y,z): [(s.b((.25,3,.25),(x+i,y+1.4,z+j),(80,110,60),None,'Grass',0,'Folha'),s.el((1.7,1,1.7),(x+i,y+3,z+j),(255,60,60),None,'Neon' if i>0 else 'SmoothPlastic')) for i,j in((0,0),(1.8,.9),(-1.2,1.6))]
    s.espalha(44,lirio,sep=8);return s,dict(sol=(-.45,.4,-.5),cor=(1.05,.56,.5),amb=(.54,.42,.56),zenite=(.12,.05,.13),nevoa=(.44,.18,.23),dist=(110,680),agua=(86,30,92),lanterna=1.)
def hikari():
    s=Regiao('Hikari',66);s.ilha(raio=226,sem=6);s.agua=2.
    s.H=9+ruido(1,10)*3.4+suave(-20,-150,Z)*26*suave(200,90,np.abs(X));s.H=np.where(s.H>14,14+np.round((s.H-14)/9)*9*.75+(s.H-14)*.25,s.H);s.H+=ruido(2,4)*1.1
    s.M[:]=0;s.M[ruido(5,3)>.2]=1;s.mat(s.incl()>.9,'Limestone')
    for x,z,r in((-96,96,28),(100,100,30),(-124,-10,20)): k=1-suave(r-10,r+8,np.hypot(X-x,Z-z)+ruido(3,4)*5);s.H=s.H*(1-k)-4*k
    s.mat(s.H<3.4,'Sand');mb=(238,232,218);ou=(232,190,96);az=(84,120,190);lz=(255,226,150)
    s.plano(0,-130,48,37,14,'Pavement');s.plano(0,36,34,10,16,'Pavement');s.plano(-112,-92,30,28,14,'Pavement');s.plano(114,-84,34,24,14,'Pavement');s.trilha([(0,205),(0,120),(0,70)],8,'Pavement');s.trilha([(28,20),(70,-14),(98,-50)],6,'Pavement');s.trilha([(-28,20),(-70,-20),(-100,-62)],6,'Pavement');s.trilha([(0,4),(0,-40),(0,-84)],8,'Pavement')
    # grande observatório
    s.g='GrandeObservatorio';y=37;s.escada((0,s.h(0,-62),-62),(0,y,-92),26,mb,'Limestone');s.cil(74,4,(0,y+1,-134),mb,'Limestone');s.cil(66,3,(0,y+4,-134),(224,216,200),'Limestone');s.cil(44,26,(0,y+17,-134),mb,'Limestone');s.cil(48,2.4,(0,y+30,-134),ou,'Metal')
    for k in range(16): a=2*math.pi*(k+.5)/16;s.coluna(29*math.cos(a),y+5,-134+29*math.sin(a),21,2.7,mb);a2=2*math.pi*k/16;s.b((3.2,13,1),(22.2*math.cos(a2),y+16,-134+22.2*math.sin(a2)),(255,232,160),eul(0,90-math.degrees(a2),0),'Neon')
    s.cil(66,2.6,(0,y+28.4,-134),(224,216,200),'Limestone')
    s.p('Ball',(44,)*3,(0,y+32,-134),az,None,'SmoothPlastic',0.,'Cupula');[s.anel((0,y+32,-134),22.4,1.1,ou,eul(0,30*k,0)@eul(90,0,0),30) for k in range(6)]
    q=np.array([0,y+46,-124.]);d=un(np.array([.25,.62,.75]));s.viga(q-d*4,q+d*26,7,ou,'Metal',forma='Cylinder');s.viga(q+d*20,q+d*38,5,(240,214,140),'Metal',forma='Cylinder');s.viga(q+d*37,q+d*39,5.6,(170,220,255),'Neon',forma='Cylinder')
    for k,(r,e,rt) in enumerate(((52,1.8,(18,0,12)),(60,1.4,(-28,20,0)),(68,1.1,(40,70,20)))): s.anel((0,y+40,-134),r,e,ou,eul(*rt),44,nome='Anel')
    s.luz((0,y+18,-98),lz,60,1.3)
    # praça do astrolábio e chama eterna
    s.g='PracaDoAstrolabio';y=10
    for r,c,m in((32,ou,'Metal'),(24,az,'SmoothPlastic'),(14,ou,'Metal')): s.anel((0,y+.1,36),r,.7,c,n=48,mat=m,nome='Traco')
    for k in range(12): a=2*math.pi*k/12;s.b((.8,.4,7),(28*math.cos(a),y+.2,36+28*math.sin(a)),ou,eul(0,90-math.degrees(a),0),'Metal',0,'Traco')
    s.cil(13,2.4,(0,y+1,36),mb,'Limestone');s.cil(9,2,(0,y+3,36),mb,'Limestone');s.p('Ball',(6.5,)*3,(0,y+13,36),az,None,'SmoothPlastic');[s.anel((0,y+13,36),6+1.6*k,.55,ou,eul(*r),24,nome='Anel') for k,r in enumerate(((70,0,0),(20,40,30),(-40,10,60)))];s.viga((0,y+3,36),(0,y+9.6,36),1,ou,'Metal')
    for k in range(6): # chamas que nunca se apagaram
        a=2*math.pi*k/6;x,z=38*math.cos(a),36+38*math.sin(a);h=s.h(x,z);s.coluna(x,h,z,8,2,mb);[s.aba((x,h+9.4,z),2.4-j*.7,2.4-j*.7,.1,.1,4+j*1.4,.2,((255,196,90),(255,246,200))[j],'Neon','Luz') for j in(0,1)];s.luz((x,h+12,z),lz,24,1.1)
    # arquivos: biblioteca comprida
    s.g='Arquivos';y=24;x0,z0=114,-84;s.b((50,4,34),(x0,y,z0),mb,None,'Limestone');s.b((40,18,22),(x0,y+11,z0),(230,224,210),None,'Limestone');[s.coluna(x0-21+7*k,y+2,z0+14,17,2.3,mb) for k in range(7)];s.b((50,2.6,34),(x0,y+21.6,z0),mb,None,'Limestone');s.telhado(x0,y+22.8,z0,46,30,12,az,ou);[s.b((3.4,11,.6),(x0-14+7*k,y+10,z0+11.2),(255,232,160),None,'Neon') for k in range(5) if k!=2];s.b((5,13,.8),(x0,y+8.5,z0+11.2),(150,110,60),None,'Wood');s.luz((x0,y+10,z0+20),lz,40,1.3)
    # santuário do Primeiro Brilho
    s.g='PrimeiroBrilho';y=28;x0,z0=-112,-92;s.cil(46,3,(x0,y+.6,z0),mb,'Limestone');s.cil(36,2,(x0,y+3,z0),(224,216,200),'Limestone')
    for k in range(10): a=2*math.pi*k/10;s.coluna(x0+15.5*math.cos(a),y+4,z0+15.5*math.sin(a),17,2.2,mb)
    s.anel((x0,y+22.6,z0),15.6,2.6,mb,n=20,mat='Limestone');s.p('Ball',(9,)*3,(x0,y+15,z0),(255,244,196),None,'Neon');[s.anel((x0,y+15,z0),7+1.5*k,.5,ou,eul(30+50*k,20*k,10),22,nome='Anel') for k in range(3)];s.luz((x0,y+15,z0),(255,236,170),56,.9)
    # ilhas de estudo flutuantes
    s.g='IlhasFlutuantes'
    for x,yy,z,t in((-64,64,-30,24),(72,78,-24,28),(-150,58,40,20),(152,66,20,20),(-44,92,-96,18),(60,104,-104,18)):
        s.cil(t*1.5,3,(x,yy,z),(124,164,86),'Grass');[s.cil(t*(1.25-.32*k),5,(x,yy-4-4.6*k,z),(206,198,180),'Limestone') for k in range(4)];s.pinta=0;s.arvore(x+t*.35,yy+1.5,z+t*.2,13,(246,222,150),(214,204,190));s.coluna(x-t*.3,yy+1.4,z-t*.1,8,1.6,mb,quebra=True);s.p('Ball',(2.6,)*3,(x-t*.05,yy+7,z+t*.35),(255,240,180),None,'Neon')
    # lagos de estrelas
    s.g='LagosDeEstrelas'
    for cx,cz,r in((-96,96,22),(100,100,24),(-124,-10,14)):
        pts=[(cx+r*.7*math.cos(k*2.4)*(.3+.7*(k%3)/2),cz+r*.7*math.sin(k*2.4)*(.3+.7*(k%3)/2)) for k in range(9)];[s.p('Ball',(1.1,)*3,(x,2.3,z),(255,250,220),None,'Neon',0.,'Luz') for x,z in pts];[s.viga((a[0],2.2,a[1]),(b[0],2.2,b[1]),.18,(190,220,255),'Neon','Luz',tr=.3) for a,b in zip(pts,pts[1:])];s.luz((cx,5,cz),(190,220,255),30,1)
    s.g='Mata';s.espalha(62,lambda x,y,z:s.arvore(x,y,z,s.rng.uniform(13,22),((246,224,160),(255,244,214),(238,200,120))[int(s.rng.integers(3))],(222,214,204)),sep=15,folga=5)
    def flor(x,y,z): [s.el((1.1,.7,1.1),(x+s.rng.uniform(-3,3),y+.7,z+s.rng.uniform(-3,3)),((255,250,240),(255,220,120),(160,190,255))[k%3],None,'SmoothPlastic') for k in range(5)]
    s.espalha(90,flor,sep=5);s.espalha(26,lambda x,y,z:[s.b((.5,s.rng.uniform(2,4.5),.5),(x+s.rng.uniform(-3,3),y+1.4,z+s.rng.uniform(-3,3)),(236,214,140),eul(s.rng.uniform(-14,14),0,s.rng.uniform(-14,14)),'Grass',0,'Folha') for _ in range(7)],sep=10);s.espalha(16,lambda x,y,z:s.coluna(x,y-1,z,s.rng.uniform(4,13),2.2,mb,quebra=True,rot=eul(s.rng.uniform(-9,9),s.rng.uniform(0,90),s.rng.uniform(-9,9))),sep=30,folga=4);s.espalha(20,lambda x,y,z:s.rocha(x,z,s.rng.uniform(3,7),(214,208,194),'Limestone'),sep=14)
    s.torii(0,182,22,22,0,mb,ou);[(s.coluna(e*12,s.h(e*12,z),z,9,1.8,mb),s.p('Ball',(2.2,)*3,(e*12,s.h(e*12,z)+12,z),lz,None,'Neon'),s.luz((e*12,s.h(e*12,z)+11,z),lz,20,.8)) for z in(156,128,100) for e in(-1,1)]
    return s,dict(sol=(.5,.62,.5),cor=(1.0,.92,.74),amb=(.62,.66,.74),zenite=(.36,.58,.86),nevoa=(.9,.91,.88),dist=(130,760),agua=(90,150,220))
TODAS=dict(aokiri=aokiri,shizume=shizume,mizukage=mizukage,raiko=raiko,kurai=kurai,hikari=hikari)
VISTAS=dict(aokiri=[((40,95,215),(-10,10,-20)),((-72,24,66),(-72,24,-30)),((52,30,-52),(92,46,-118))],shizume=[((24,70,190),(0,34,0)),((6,14,150),(-6,36,20)),((10,24,-50),(0,24,-134))],
 mizukage=[((60,75,212),(0,0,-40)),((14,12,92),(0,22,-60)),((-34,26,-70),(40,14,-130))],raiko=[((60,90,215),(0,46,-60)),((-22,24,84),(0,60,-118)),((30,120,-64),(0,116,-122))],
 kurai=[((60,85,212),(0,30,-70)),((-8,24,34),(0,54,-120)),((-88,34,146),(-94,12,82))],hikari=[((70,95,215),(0,30,-60)),((0,16,86),(0,40,-110)),((-60,52,-52),(-112,42,-92))])
if __name__=='__main__':
    for n in sys.argv[1:] or TODAS:
        r,c=TODAS[n]();ce=Cena(r,c);print(n,'peças',len(r.L),'luzes',len(r.luzes));v=VISTAS[n];g=ce.ver(*v[0],W=1280,H=640);o=Image.new('RGB',(1280,1000));o.paste(g,(0,0));o.paste(ce.ver(*v[1],W=640,H=360),(0,640));o.paste(ce.ver(*v[2],W=640,H=360),(640,640));o.save(f'/tmp/r_{n}.png')
