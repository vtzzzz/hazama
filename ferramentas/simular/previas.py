"""Folhas de prévia: closes dos chefes em malha, varinha e habilidades. Uso: python3 previas.py"""
import sys,os
AQ=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,AQ)
from simular import *;from cenas import CENAS
from PIL import ImageFont
FT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',22)
RZH=os.path.dirname(os.path.dirname(AQ))
def corpo(n): return CENAS['Fase2'+n]['lua'].split('aurar(x)')[0]
def tira(d,t):
    d.text((14,10),t,font=FT,fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0))
def close(n,cams,W=900,H=700,fov=40):
    f=rodar(corpo(n),[.6],(n,))[0];o=[]
    for c in cams:
        im=Image.fromarray(quadro(f,*c,W=W,H=H,fov=fov));o.append(im)
    return o
def folha(ims,cols,arq,tits=None):
    W,H=ims[0].size;L=(len(ims)+cols-1)//cols;o=Image.new('RGB',(W*cols,H*L))
    for i,im in enumerate(ims):
        if tits and tits[i]: tira(ImageDraw.Draw(im),tits[i])
        o.paste(im,(W*(i%cols),H*(i//cols)))
    o.save(arq);print(arq,o.size)
def cena(n,t,W=760,H=440):
    c=CENAS[n];f=rodar(c['lua'],[t],c.get('m',('Leao',)))[0];return Image.fromarray(quadro(f,*c.get('cam',((9,8,15),(0,3,-12))),W=W,H=H,fov=c.get('fov',62)))
if __name__=='__main__':
    q=sys.argv[1:] or ['chefes','hab']
    if 'chefes' in q:
        k=close('Kira',[((-24,9,-19),(0,7.5,2)),((-11,8,-25),(0,7.6,-1))]);r=close('Koda',[((-22,10,-19),(0,8,0))])+close('Iron',[((-22,9,-19),(0,6.5,0))])
        folha(k,2,RZH+'/Kira previa.png',['Kira nova','']);folha(r,2,RZH+'/Koda e Iron previa.png',['Koda','Iron'])
    if 'hab' in q:
        L=[('BolaDeFogo',.42,'Bola de Fogo'),('Rugido',1.3,'Rugido do Leão'),('Redemoinhos',1.4,'Redemoinhos'),('Correntes',1.0,'Correntes Ardentes'),('Muro',1.5,'Muro de Chamas'),('Fenix',.5,'Escudo da Fênix'),('Encarnacao',1.8,'Encarnação das Chamas'),('SolCaido',2.1,'Sol Caído (suprema)'),('Lancas',.55,'Lanças Elétricas'),('Cadeia',.18,'Raio em Cadeia'),('Fio',1.4,'Fio Condutor'),('Polo',.22,'Inversão de Polaridade'),('Sobre',1.3,'Sobrecarga'),('Orbes',1.06,'Orbes Elétricas'),('Nuvem',3.2,'Nuvem de Tempestade (suprema)')]
        folha([cena(n,t) for n,t,_ in L],3,RZH+'/Habilidades previa.png',[x[2] for x in L])
    if 'varinha' in q:
        c='local ML=require(Cli:FindFirstChild("Malhas")) feito.MOV=true mago:PivotTo(CFrame.new(0,0,400)) for _,x in workspace:GetDescendants() do if x:IsA("BasePart") and x.Size.Z>1.5 and x.Size.X<.3 then x.Transparency=1 end end for n,m in ML.todas("Varinha") do local p=ML.nova("Varinha",n) p.Anchored=true p.Size=m.tamanho*3 p.CFrame=CFrame.new(V(0,8,0))*CFrame.Angles(0,math.rad(90),0)*CFrame.new(m.centro*3) if n~="corpo" then p.Color=n=="olhos" and Color3.fromRGB(255,190,90) or Color3.fromRGB(255,110,30) end p.Parent=workspace end'
        f=rodar(c,[.3],('Varinha',))[0]
        folha([Image.fromarray(quadro(f,*c,W=1100,H=520,fov=v)) for c,v in((((-1.6,9.2,-9.5),(-1.6,8,0)),62),(((1.6,10.6,-3.6),(2.1,8,0)),50),(((-1.5,10.4,-2.4),(2.2,8.1,0)),46))],1,RZH+'/Varinha previa.png',['Varinha da Caveira','',''])
