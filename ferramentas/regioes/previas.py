"""Prévia das seis regiões e do Santuário: uma folha com todas e uma imagem grande de cada. Uso: python3 previas.py"""
from lugares import *
from mundo import de_json,ARENA,ONDE,SELO,portas,expandir
from PIL import ImageDraw,ImageFont
RZ=os.path.dirname(os.path.dirname(AQ));F=lambda t:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf',t)
NO=dict(aokiri='Aokiri',shizume='Shizume',mizukage='Mizukage',raiko='Raikō',kurai='Kurai',hikari='Hikari',origem='Santuário da Origem',provaKoda='A prova de Koda',provaKira='A prova de Kira',provaIron='A prova de Iron');os.makedirs(RZ+'/previas-regioes',exist_ok=True);f=Image.new('RGB',(1920,2705))
for k,n in enumerate(sys.argv[1:] or NO):
    r,c=TODAS[n]()
    if n in SELO: r=expandir(r,portas(n))
    if n in ARENA:
        for p in de_json(f'{RZ}/src/mundo/{ARENA[n]}.model.json'): p.pos=p.pos-np.array([ONDE[n][0][0],0,ONDE[n][0][1]]);r.L.append(p)
    ce=Cena(r,c);v=VISTAS.get(n) or [((40,44,96),(0,0,0)),((0,12,60),(0,8,-20)),((-60,26,30),(0,4,0))];o=Image.new('RGB',(1600,1290),(12,12,18));g=ce.ver(*v[0],W=1600,H=840);o.paste(g,(0,0));[o.paste(ce.ver(*v[i],W=798,H=446),(802*(i-1),844)) for i in(1,2)];ImageDraw.Draw(o).text((28,18),NO[n],font=F(58),fill='white',stroke_width=3,stroke_fill=(10,10,16));o.save(f'{RZ}/previas-regioes/{r.nome}.jpg',quality=90)
    q=g.resize((958,503)).crop((0,0,958,503));p=Image.new('RGB',(958,538),(12,12,18));p.paste(g.resize((1025,538)).crop((33,0,991,538)),(0,0));ImageDraw.Draw(p).text((20,12),NO[n],font=F(40),fill='white',stroke_width=2,stroke_fill=(10,10,16));f.paste(p,(k%2*962,k//2*541))
if len(sys.argv)<2: f.save(RZ+'/Regioes previa.jpg',quality=90)

# Áreas de caça, com os bichos dentro.
def bichos(s,id,x,z,ang,esc=1.):
    import bichos as BI
    f=next(q for l in BI.REG.values() for q in l if q().nome==id);b=f();R=eul(0,ang,0);y=s.h(x,z)+(2.5 if id in('LumeAbissal','CorvoDeTempestade','DevoraSopro','MariposaEspelho') else 0)
    for g,fo,t,p_,Q,c,mat in BI.simples(b): q=(np.array(p_)+np.array(b.piv[g]))*esc;s.L.append(P('Bicho',fo,np.array(t)*esc,np.array([x,y,z])+R@q,R@Q,c,mat))
def cacas():
    import bichos as BI,sys
    NB=dict(Chochin='Chochin',SapoSino='Sapo-Sino',BuleZangado='Bule Zangado',Musgorro='Musgorro',JavaliDePedra='Javali de Pedra',FungoAndarilho='Fungo Andarilho',CaranguejoAltar='Caranguejo-Altar',LumeAbissal='Lume-Abissal',AfogadoDeConcha='Afogado de Concha',BodeTrovao='Bode-Trovão',GolemDeCristal='Golem de Cristal',CorvoDeTempestade='Corvo de Tempestade',LoboDeTinta='Lobo de Tinta',DevoraSopro='Devora-Sopro',EscorpiaoDeObsidiana='Escorpião de Obsidiana',SentinelaDePapel='Sentinela de Papel',LeaoAstrolabio='Leão-Astrolábio',MariposaEspelho='Mariposa-Espelho')
    o=Image.new('RGB',(1920,2160))
    for j,n in enumerate(('aokiri','shizume','mizukage','raiko','kurai','hikari')):
        r,c=TODAS[n]();r=expandir(r,portas(n))
        for a in r.cacas:
            _,_,id,x,z,rr=a;u=un(np.array([x,0,z]));l=np.array([-u[2],0,u[0]]);an=math.degrees(math.atan2(u[0],u[2]))
            for k,(f,e) in enumerate(((-.12,.05),(.1,-.34),(.22,.36))): q=np.array([x,0,z])+u*rr*f+l*rr*e;bichos(r,id,q[0],q[2],an+(0,22,-24)[k])
        ce=Cena(r,{**c,'dist':(c['dist'][0]*1.4,c['dist'][1]*1.6)})
        for i,a in enumerate(r.cacas):
            _,t,id,x,z,rr=a;y=r.h(x,z);u=un(np.array([x,0,z]));q=np.array([x,y,z])-u*rr*.78+[0,11,0];im=Image.fromarray(np.asarray(ce.ver(q,(x,y+3.4,z),W=638,H=358)));d=ImageDraw.Draw(im);d.text((14,10),t,font=F(24),fill='white',stroke_width=2,stroke_fill=(10,10,16));d.text((14,40),NB[id],font=F(18),fill=(255,214,130),stroke_width=2,stroke_fill=(10,10,16));o.paste(im,(641*i,360*j))
    o.save(RZ+'/Cacas previa.jpg',quality=90)
if len(sys.argv)<2: cacas()
