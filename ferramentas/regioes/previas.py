"""Prévia das seis regiões e do Santuário: uma folha com todas e uma imagem grande de cada. Uso: python3 previas.py"""
from lugares import *
from mundo import de_json,ARENA,ONDE
from PIL import ImageDraw,ImageFont
RZ=os.path.dirname(os.path.dirname(AQ));F=lambda t:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf',t)
NO=dict(aokiri='Aokiri',shizume='Shizume',mizukage='Mizukage',raiko='Raikō',kurai='Kurai',hikari='Hikari',origem='Santuário da Origem',provaKoda='A prova de Koda',provaKira='A prova de Kira',provaIron='A prova de Iron');os.makedirs(RZ+'/previas-regioes',exist_ok=True);f=Image.new('RGB',(1920,2705))
for k,n in enumerate(sys.argv[1:] or NO):
    r,c=TODAS[n]()
    if n in ARENA:
        for p in de_json(f'{RZ}/src/mundo/{ARENA[n]}.model.json'): p.pos=p.pos-np.array([ONDE[n][0][0],0,ONDE[n][0][1]]);r.L.append(p)
    ce=Cena(r,c);v=VISTAS.get(n) or [((40,44,96),(0,0,0)),((0,12,60),(0,8,-20)),((-60,26,30),(0,4,0))];o=Image.new('RGB',(1600,1290),(12,12,18));g=ce.ver(*v[0],W=1600,H=840);o.paste(g,(0,0));[o.paste(ce.ver(*v[i],W=798,H=446),(802*(i-1),844)) for i in(1,2)];ImageDraw.Draw(o).text((28,18),NO[n],font=F(58),fill='white',stroke_width=3,stroke_fill=(10,10,16));o.save(f'{RZ}/previas-regioes/{r.nome}.jpg',quality=90)
    q=g.resize((958,503)).crop((0,0,958,503));p=Image.new('RGB',(958,538),(12,12,18));p.paste(g.resize((1025,538)).crop((33,0,991,538)),(0,0));ImageDraw.Draw(p).text((20,12),NO[n],font=F(40),fill='white',stroke_width=2,stroke_fill=(10,10,16));f.paste(p,(k%2*962,k//2*541))
if len(sys.argv)<2: f.save(RZ+'/Regioes previa.jpg',quality=90)
