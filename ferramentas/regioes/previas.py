"""Prévia das seis regiões: uma folha com todas e uma imagem grande de cada. Uso: python3 previas.py"""
from lugares import *
from PIL import ImageDraw,ImageFont
RZ=os.path.dirname(os.path.dirname(AQ));F=lambda t:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf',t)
NO=dict(aokiri='Aokiri',shizume='Shizume',mizukage='Mizukage',raiko='Raikō',kurai='Kurai',hikari='Hikari');os.makedirs(RZ+'/previas-regioes',exist_ok=True);f=Image.new('RGB',(1920,1620))
for k,n in enumerate(sys.argv[1:] or TODAS):
    r,c=TODAS[n]();ce=Cena(r,c);v=VISTAS[n];o=Image.new('RGB',(1600,1290),(12,12,18));g=ce.ver(*v[0],W=1600,H=840);o.paste(g,(0,0));[o.paste(ce.ver(*v[i],W=798,H=446),(802*(i-1),844)) for i in(1,2)];ImageDraw.Draw(o).text((28,18),NO[n],font=F(58),fill='white',stroke_width=3,stroke_fill=(10,10,16));o.save(f'{RZ}/previas-regioes/{r.nome}.jpg',quality=90)
    q=g.resize((958,503)).crop((0,0,958,503));p=Image.new('RGB',(958,538),(12,12,18));p.paste(g.resize((1025,538)).crop((33,0,991,538)),(0,0));ImageDraw.Draw(p).text((20,12),NO[n],font=F(40),fill='white',stroke_width=2,stroke_fill=(10,10,16));f.paste(p,(k%2*962,k//2*541))
if len(sys.argv)<2: f.save(RZ+'/Regioes previa.jpg',quality=90)
