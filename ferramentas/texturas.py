"""Texturas dos efeitos: formas brancas em fundo transparente; o jogo dá a cor."""
import tempfile;TMP=tempfile.gettempdir()
import numpy as np, math
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates, zoom
OUT="../texturas/";R=np.random.default_rng(11)
def grade(s): y,x=np.mgrid[0:s,0:s];return (x+.5)/s*2-1,(y+.5)/s*2-1
def ruido(s,cel,sem,oit=4):
    r=np.random.default_rng(sem);o=np.zeros((s,s));amp=1.;tot=0
    for k in range(oit):
        n=cel*2**k;g=r.random((n,n));q=np.arange(s)*n/s;o+=amp*map_coordinates(g,np.meshgrid(q,q,indexing='ij'),order=3,mode='grid-wrap');tot+=amp;amp*=.5
    o/=tot;return (o-o.min())/(o.max()-o.min())
def am(f,x,y,s): return map_coordinates(f,[(y+1)/2*s%s,(x+1)/2*s%s],order=1,mode='grid-wrap')
def suave(a,b,v): t=np.clip((v-a)/(b-a),0,1);return t*t*(3-2*t)
def gravar(n,alfa,val=None):
    s=alfa.shape[0];val=np.ones_like(alfa) if val is None else val;v=(np.clip(val,0,1)*255).astype('uint8');a=(np.clip(alfa,0,1)*255).astype('uint8');Image.fromarray(np.dstack([v,v,v,a]),'RGBA').save(OUT+n+'.png')
def folha(n,f,cel=256,m=8):
    A=np.zeros((cel*4,cel*4));V=np.ones_like(A)
    for i in range(16):
        a,v=f(i/15,cel);j=np.zeros((cel,cel));j[m:-m,m:-m]=1;j=gaussian_filter(j,3)*(j>0);l,c=divmod(i,4);A[l*cel:(l+1)*cel,c*cel:(c+1)*cel]=a*np.clip(j*1.2,0,1);V[l*cel:(l+1)*cel,c*cel:(c+1)*cel]=v
    gravar(n,A,V)
N1=ruido(512,4,1);N2=ruido(512,7,2);N3=ruido(512,5,3);N4=ruido(512,10,4)
def chama(t,s):
    x,y=grade(s);y=-y;sobe=t*1.;F=np.full((s,s),-1.);V=np.zeros((s,s))
    for j,(cx,l,h,f0) in enumerate(((-.27,.27,1.2,.3),(.29,.25,1.05,.7),(0,.42,1.72,0.))):
        k=(y+.86)/h;kk=np.clip(k,0,1);dx=((am(N1,x*.4+f0,-y*.35+sobe+f0,512)-.5)*.95+(am(N2,x*.7,-y*.6+sobe*1.5+f0,512)-.5)*.45)*kk**1.1
        larg=l*np.power(np.clip(1-kk,0,1),.8)*np.power(np.clip(k*3.2,0,1),.5)*(1-.4*t)+1e-3;f=1-np.abs(x-cx*(1-.35*kk)+dx)/larg
        f=np.where((k<0)|(k>1),-1,f)-am(N3,x*.55+f0,-y*.5+sobe*1.4,512)*(.35+1.15*t)*(.2+kk);v=.38+.62*suave(.02,.6,f);m=f>F;V=np.where(m,v,V);F=np.maximum(F,f)
    return suave(0,.12,F)*(1-suave(.8,1,t)),V
def fumaca(t,s):
    x,y=grade(s);r=np.random.default_rng(5);d=np.full((s,s),-1.);v=np.zeros((s,s));cr=.8+.45*t
    for i in range(15):
        a=r.uniform(0,2*np.pi);q=r.uniform(.05,.55)*cr;rr=r.uniform(.3,.48)*(.85+.3*t);cx,cy=q*np.cos(a),q*np.sin(a)-.05*t;e=rr-np.hypot(x-cx,y-cy);b=.45+.55*np.clip(((-(y-cy)*.75-(x-cx)*.5)/rr+1)/2,0,1);m=e>d;v=np.where(m,b,v);d=np.maximum(d,e)
    n=am(N1,x*.7+t*.12,y*.7-t*.18,512)*.6+am(N4,x*.8,y*.8-t*.1,512)*.4;f=d+.16-n*(.26+.55*t);a=suave(0,.09+.1*t,f)*(1-suave(.7,1,t))
    return a,gaussian_filter(v,2.5)*(.7+.45*n)
def estouro(t,s):
    x,y=grade(s);ang=np.arctan2(y,x);r=np.hypot(x,y);q=np.random.default_rng(3);m=np.zeros((s,s));gr=.7+.28*(1-(1-t)**3)
    for i in range(19):
        a=2*np.pi*i/19+q.uniform(-.13,.13);L=q.uniform(.55,1.)*gr;w=q.uniform(.07,.16);da=np.angle(np.exp(1j*(ang-a)));f=1-r/L-np.abs(da)/w*(.25+.75*np.clip(r/L,0,1));m=np.maximum(m,f)
    fura=r-(t*1.0-.3);f=np.minimum(m,fura*1.6)-(am(N2,x*.6,y*.6,512))*.32*t;return suave(0,.05,f)*(1-suave(.8,1,t)),.6+.4*suave(0,.3,f)
def raio(t,s):
    q=np.random.default_rng(int(t*15)*7+20);img=np.zeros((s,s));x,y=grade(s)
    def seg(a,b,w):
        nonlocal img
        d=b-a;L=max(d@d,1e-9);u=np.clip(((x-a[0])*d[0]+(y-a[1])*d[1])/L,0,1);e=np.hypot(x-a[0]-u*d[0],y-a[1]-u*d[1]);img=np.maximum(img,np.maximum(suave(w,w*.35,e),.42*np.exp(-(e/(w*3.2))**2)))
    for k in range(int(q.integers(2,4))):
        a=q.uniform(0,2*np.pi);p=np.array([np.cos(a),np.sin(a)])*.08;d=np.array([np.cos(a),np.sin(a)])
        for i in range(6):
            n=p+d*.13+np.array([-d[1],d[0]])*q.uniform(-.13,.13);seg(p,n,.035*(1-i*.12))
            if q.random()<.4: c=d+np.array([-d[1],d[0]])*q.choice([-1,1])*.9;seg(n,n+c*.13,.018)
            p=n
    return np.clip(img,0,1)*(1 if t<.8 else .6),np.ones((s,s))
folha('hz_chama',chama);folha('hz_fumaca',fumaca);folha('hz_estouro',estouro);folha('hz_raio',raio)
S=512;x,y=grade(S);r=np.hypot(x,y);ang=np.arctan2(y,x)
gravar('hz_brilho',np.clip(np.exp(-(r/.36)**2)-.0005,0,1)*suave(1,.85,r))
gravar('hz_faisca',suave(.42,.2,r)+.45*np.exp(-(r/.4)**2)*suave(1,.8,r))
fl=np.maximum(np.exp(-np.abs(x)/.022-np.abs(y)/.36),np.exp(-np.abs(y)/.022-np.abs(x)/.36))+.55*np.exp(-(r/.13)**2)+.35*np.exp(-np.abs(np.abs(x)-np.abs(y))/.02-r/.14);gravar('hz_flare',fl*suave(1,.8,r))
n=am(N1,np.cos(ang)*.5,np.sin(ang)*.5,512);bd=.8-.05*(n-.5);an=np.where(r<bd,suave(bd-.34,bd,r)**2.4,suave(bd+.045,bd,r));fio=.75+.25*am(N4,ang/np.pi*1.,r*.15,512);gravar('hz_anel',an*fio)
w=.11*np.power(np.clip(1-np.abs(y+.15)/.85,0,1),.6)*np.where(y<-.15,suave(-1,-.15,y)**.5,1)+1e-4;gravar('hz_risco',suave(1,.25,np.abs(x)/w)*suave(.0005,.02,w))
c1=np.hypot(x,y+.05);c2=np.hypot(x,y-.32);f=np.minimum(.9-c1,c2-.86);fi=am(N4,ang/np.pi,r*.25,512);gravar('hz_meia',suave(0,.1,f-.1*fi*suave(.2,0,f)),.55+.45*suave(0,.2,f))
# círculo mágico próprio: dois aros, seis pétalas de escama e runas inventadas
SS=2048;img=np.zeros((SS,SS));from PIL import ImageDraw
im=Image.new('L',(SS,SS));d=ImageDraw.Draw(im);C=SS/2;U=SS/2*.95
arc=lambda q,w:d.ellipse([C-U*q,C-U*q,C+U*q,C+U*q],outline=255,width=w)
arc(1,16);arc(.955,6);arc(.75,12);arc(.71,5);arc(.3,10);arc(.25,4)
pt=lambda q,a:(C+U*q*math.cos(a),C+U*q*math.sin(a))
for k in range(6):
    a=k*math.pi/3
    for s in(-1,1): d.line([pt(.3+(.71-.3)*i/24,a+s*.34*math.sin(math.pi*i/24)) for i in range(25)],fill=255,width=9,joint='curve')
    d.line([pt(.34,a),pt(.66,a)],fill=255,width=5);q=.505;e=.05;d.polygon([pt(q-e,a),pt(q,a+.07),pt(q+e,a),pt(q,a-.07)],fill=255)
    b=a+math.pi/6;d.ellipse([pt(.6,b)[0]-22,pt(.6,b)[1]-22,pt(.6,b)[0]+22,pt(.6,b)[1]+22],outline=255,width=8)
q=np.random.default_rng(8)
for k in range(24):
    a=2*math.pi*k/24;P=[pt(.8+.11*u,a+v*.075) for u,v in((0,-1),(1,-1),(0,1),(1,1),(.5,0),(0,0),(1,0))]
    for i,j in zip(*[q.permutation(7)[:4] for _ in range(2)]):
        if i!=j: d.line([P[i],P[j]],fill=255,width=9)
for k in range(48): a=2*math.pi*k/48;d.line([pt(.955,a),pt(1,a)],fill=255,width=5)
z=np.asarray(im.resize((1024,1024),Image.LANCZOS))/255.;z=np.clip(z+.55*gaussian_filter(z,7)+.3*gaussian_filter(z,20),0,1);Image.fromarray(np.dstack([np.full((1024,1024,3),255,'uint8'),(z*255).astype('uint8')]),'RGBA').resize((512,512),Image.LANCZOS).save(OUT+'hz_circulo.png')
# rachadura
im=Image.new('L',(SS,SS));d=ImageDraw.Draw(im);q=np.random.default_rng(4)
def corre(p,a,L,w,g):
    rumo=a
    n=11 if g else 6
    for i in range(n):
        a+=q.uniform(-.38,.38)+.35*math.sin(rumo-a);b=(p[0]+math.cos(a)*L/n,p[1]+math.sin(a)*L/n);d.line([p,b],fill=255,width=max(3,int(w*(1-i/n*.85))));d.ellipse([b[0]-w*(1-i/n)*.45,b[1]-w*(1-i/n)*.45,b[0]+w*(1-i/n)*.45,b[1]+w*(1-i/n)*.45],fill=255)
        if g and i>1 and q.random()<.6: corre(b,a+q.choice([-1,1])*q.uniform(.5,1.1),L*.35*(1-i/n*.4),w*.5*(1-i/n),g-1)
        p=b
for k in range(11): corre((C,C),2*math.pi*k/11+q.uniform(-.2,.2),SS*.43*q.uniform(.7,1),34,2)
z=np.asarray(im.resize((512,512),Image.LANCZOS))/255.;gravar('hz_racha',np.clip(z+.35*gaussian_filter(z,5),0,1)*suave(1,.86,r))
# prova: folha de contato
import glob;fs=sorted(glob.glob(OUT+'hz_*.png'));o=Image.new('RGB',(4*330,3*330),(26,28,40))
for i,f in enumerate(fs): a=Image.open(f).resize((320,320),Image.LANCZOS);o.paste(a,(5+330*(i%4),5+330*(i//4)),a)
o.save(TMP+'/tex.png');print(fs)
# fita: fibras de fogo que correm no comprimento; bordas macias. Emenda em cima e embaixo.
yy=(y+1)/2;fib=np.zeros_like(x)
for k,(c,p) in enumerate(((3,.5),(7,.3),(13,.2))):
    q=np.random.default_rng(40+k).random((4,c+3));fib+=p*map_coordinates(q,[yy*4,(x+1)/2*c+1+.35*np.sin(2*np.pi*yy+k*2)],order=3,mode='grid-wrap')
fib=(fib-fib.min())/(fib.max()-fib.min());borda=np.clip(1-np.abs(x)**1.5,0,1);gravar('hz_fita',suave(.02,.5,borda-.42*(1-fib)*suave(0,.7,np.abs(x))),.5+.5*suave(.2,.75,fib*.6+borda*.45))
