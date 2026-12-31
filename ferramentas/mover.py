"""Leva um .model.json do lugar em que foi desenhado para o lugar dele no mundo, girando em volta do centro."""
import json,math,numpy as np
from modelos import eul
def pecas(o):
    if 'CFrame' in o.get('Properties',{}): yield o
    for f in o.get('Children',[]): yield from pecas(f)
def mover(arq,de,para,ang,tirar=(),filtro=None):
    d=json.load(open(arq));R=eul(0,ang,0);de=np.array([de[0],0,de[1]],float);para=np.array([para[0],0,para[1]],float)
    d['Children']=[g for g in d['Children'] if g['Name'] not in tirar]
    for p in pecas(d):
        c=p['Properties']['CFrame']['CFrame'];c['position']=[round(float(v),3) for v in R@(np.array(c['position'])-de)+para];c['orientation']=[[round(float(v),5) for v in l] for l in R@np.array(c['orientation'])]
    if filtro:
        for g in d['Children']:
            if 'CFrame' not in g.get('Properties',{}): g['Children']=[p for p in g['Children'] if 'CFrame' not in p.get('Properties',{}) or filtro(g['Name'],p,np.array(p['Properties']['CFrame']['CFrame']['position']))]
        d['Children']=[g for g in d['Children'] if g.get('Children') or 'Properties' in g]
    json.dump(d,open(arq,'w'),ensure_ascii=False)
# centro da arena no desenho, centro no mundo e giro. O mundo todo está em regioes/mundo.py.
LUGAR=dict(Koda=((0,-78),(2,1454),180),Iron=((135,-70),(482,1166),-90),Kira=((-135,-70),(-478,1166),90),Tenryu=((0,165),(2,2),0))
def tudo(pasta):
    for chefe,arena in(('Koda','Arena'),('Iron','Fortaleza'),('Kira','Santuario')):
        de,para,g=LUGAR[chefe];mover(f'{pasta}/{chefe}.model.json',de,para,g);mover(f'{pasta}/{arena}.model.json',de,para,g,('Caminho',))
    de,para,g=LUGAR['Tenryu']
    def livre(grupo,p,q):
        if grupo!='Rochas': return True
        a=math.degrees(math.atan2(q[2]-2,q[0]-2));return min(abs((a-k+180)%360-180) for k in range(30,390,60))>9     # as seis pontes passam aqui
    mover(f'{pasta}/Altar.model.json',de,para,g,('Caminho',),livre);mover(f'{pasta}/Tenryu.model.json',(0,-20),para,g)
if __name__=='__main__': tudo('../src/mundo')
