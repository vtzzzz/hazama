"""Folha com os 18 bichos. Uso: python3 ver_bichos.py [saida.png] [nome...]"""
import sys,os;AQ=os.path.dirname(os.path.abspath(__file__));sys.path[:0]=[AQ,AQ+'/simular'];_a=sys.argv;sys.argv=['x']
from simular import *;import bichos as BI,numpy as np
from PIL import Image,ImageDraw,ImageFont
sys.argv=_a;FT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',22)
NOMES=dict(Chochin='Chochin',SapoSino='Sapo-Sino',BuleZangado='Bule Zangado',Musgorro='Musgorro',JavaliDePedra='Javali de Pedra',FungoAndarilho='Fungo Andarilho',CaranguejoAltar='Caranguejo-Altar',LumeAbissal='Lume-Abissal',AfogadoDeConcha='Afogado de Concha',BodeTrovao='Bode-Trovão',GolemDeCristal='Golem de Cristal',CorvoDeTempestade='Corvo de Tempestade',LoboDeTinta='Lobo de Tinta',DevoraSopro='Devora-Sopro',EscorpiaoDeObsidiana='Escorpião de Obsidiana',SentinelaDePapel='Sentinela de Papel',LeaoAstrolabio='Leão-Astrolábio',MariposaEspelho='Mariposa-Espelho')
def linhas(s,m):
    o=[]
    for n,x in BI.ES.separar(m).items():
        V,F,C,mat,cor=x;g=next(k for k in sorted(s.piv,key=len,reverse=True) if n.split('_')[0]==k);o.append((V+np.array(s.piv[g]),F,(np.tile(cor,(len(V),1)) if cor is not None else C),mat))
    return o
def retrato(fn,W=460,H=400,lado=-1):
    s=fn();m=BI.esculpir(s);L=linhas(s,m);A=np.concatenate([v for v,_,_,_ in L]);c=(A.min(0)+A.max(0))/2;r=np.linalg.norm(A.max(0)-A.min(0))/2;d=np.array([lado*.62,.34,-1]);d/=np.linalg.norm(d);return s.nome,Image.fromarray(quadro([],tuple(c+d*r*2.55),tuple(c),W=W,H=H,fov=46,dia=True,malhas=L))
if __name__=='__main__':
    q=sys.argv[2:];fs=[f for r in BI.REG.values() for f in r if not q or f.__name__ in q];co=3;W,H=460,400;o=Image.new('RGB',(W*co,H*((len(fs)+co-1)//co)))
    for i,f in enumerate(fs): n,im=retrato(f,W,H);d=ImageDraw.Draw(im);d.text((12,8),NOMES[n],font=FT,fill='white',stroke_width=2,stroke_fill='black');o.paste(im,(W*(i%co),H*(i//co)))
    o.save(sys.argv[1] if len(sys.argv)>1 else AQ+'/../Bichos previa.png')
