"""Desenha o mapa pequeno, o grande e a mochila com o código real de Mapa.luau e Mochila.luau. Uso: python3 mapa.py [x z] -> /tmp/mapa_pequeno.png e /tmp/mapa_grande.png"""
import os,sys,re,json,subprocess,tempfile,glob
from PIL import Image,ImageDraw,ImageFont
RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))));TMP=tempfile.gettempdir()
def modulo(d):
    x=s(d+'/init.luau')
    for p in sorted(os.listdir(RAIZ+'/src/'+d)):
        if p[0]=='p': x=x.replace(f'require(script.{p[:-5]})',f'(function() {s(d+"/"+p)} end)()')
    return x
s=lambda p:open(RAIZ+'/src/'+p).read().replace('--!strict','').replace('export type','type')
t=open(RAIZ+'/ferramentas/testes/tela.py').read();cab=t[t.index("local mtv:any"):t.index("local jog:any")];rod=t[t.index("local function esc(x)"):t.index("print(\"ARVORE\"")].encode().decode('unicode_escape')
px,pz=(float(a) for a in (sys.argv[1:3] or (2,640)))
def rodar(qual):
    grande=qual=='grande'
    open(TMP+'/mapa.luau','w').write(re.sub(r'local UDim2:any=.*','local function U2(a,b,c,d) return {a,b,c,d,X={Scale=a,Offset=b},Y={Scale=c,Offset=d}} end local UDim2:any={fromOffset=function(x,y) return U2(0,x,0,y) end,fromScale=function(x,y) return U2(x,0,y,0) end,new=U2}',cab).replace('if k=="ClearAllChildren"','if k=="ZIndex" then return 1 end if k=="ClearAllChildren"').replace('local Vector3:any={new=function(...) return {...} end}','''local vm:any={} local function V(x,y,z) return setmetatable({X=x,Y=y,Z=z},vm) end
vm.__add=function(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end vm.__sub=function(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end vm.__mul=function(a,b) return V(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
vm.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X^2+a.Y^2+a.Z^2) end return nil end local Vector3:any={new=V}''').replace('Vector2:any={new=function(x,y) return {X=x,Y=y} end}','Vector2:any={zero={X=0,Y=0},new=function(x,y) return {X=x,Y=y} end}')+f'''
local pontos,quadro local corpo:any={{FindFirstChild=function(s) return s.r end,r={{Position=V({px},5,{pz}),CFrame={{LookVector=V(.6,0,-.8)}},IsA=function() return true end}}}}
local eu:any={{Character=corpo}} local amigo:any={{Character={{FindFirstChild=function() return {{Position=V({px+40},5,{pz-60}),IsA=function() return true end}} end}}}}
local servicos:any={{Players={{LocalPlayer=eu,GetPlayers=function() return {{eu,amigo}} end,PlayerRemoving=ev}},RunService={{RenderStepped={{Connect=function(_,f) quadro=f end}}}},TweenService={{Create=function(_,o,_,f) return {{Play=function() for k,v in f do o[k]=v end end}} end}},
 AssetService={{CreateEditableImage=function() return {{WritePixelsBuffer=function(_,_,t,b) pontos=b assert(buffer.len(b)==t.X*t.Y*4) end}} end}}}}
local Content:any={{fromObject=function() return "MAPA" end}} local task:any={{spawn=function(f) f() end}} local warn=print
local workspace:any={{CurrentCamera={{ViewportSize={{X=1280,Y=720}},GetPropertyChangedSignal=function() return ev end}},GetAttribute=function() return true end}}
local W:any={{WaitForChild=function(s,n) return if n=="Hazama" or n=="Remotes" then s else n end}}
local game:any={{GetService=function(_,n) return servicos[n] or W end}}
local M:any={{}} local function require(n) return M[n] end
M.MapaDoMundo=(function() {modulo('shared/MapaDoMundo')} end)() M.Lugares=(function() {s('shared/Lugares.luau')} end)() M.Regioes=(function() {s('shared/Regioes.luau')} end)()
M.Bestiario=(function() {s('shared/Bestiario.luau')} end)()
local recebe local Mapa=(function() {s('client/Mapa.luau')} end)()
local Mochila=(function() local ReplicatedStorage={{WaitForChild=function(s,n) if n=="Mochila" then return {{OnClientEvent={{Connect=function(_,f) recebe=f end}}}} end return if n=="Hazama" or n=="Remotes" then s else n end}} {s('client/Mochila.luau').replace('local ReplicatedStorage = game:GetService("ReplicatedStorage")','')} end)()
local tela=novo("ScreenGui") Mapa.iniciar(tela) task.delay=function(t,f,...) if t<1.5 then f(...) end end Mochila.iniciar(tela) recebe({{BronzeAntigo=12,PapelEncantado=7,BambuVelho=3,MusgoVivo=21,TintaDensa=4}},{{id="BronzeAntigo",quantos=1}}) recebe({{BronzeAntigo=12,PapelEncantado=7,BambuVelho=3,MusgoVivo=21,TintaDensa=4}},{{id="PapelEncantado",quantos=2}}) {'Mochila.alternar()' if qual=='mochila' else ''} Mochila.mostrar({'false' if grande else 'true'}) quadro() assert(not Mapa.aberto()) {'Mapa.alternar() Mapa.mostrar(true) assert(Mapa.aberto())' if grande else 'Mapa.mostrar(true)'} quadro()
'''+rod+'''
local D=M.MapaDoMundo local o={} for y=0,D.altura-1 do local l={} for x=0,D.largura-1 do table.insert(l,string.format("%08x",buffer.readu32(pontos,(y*D.largura+x)*4))) end table.insert(o,table.concat(l)) end
print("ARVORE"..arv(tela)) print("PIX"..D.largura.." "..table.concat(o))
''')
    o=subprocess.run([RAIZ+'/ferramentas/bin/luau',TMP+'/mapa.luau'],capture_output=True,text=True)
    if 'PIX' not in o.stdout: sys.exit(o.stdout[-1500:]+o.stderr[-1500:])
    a,b=o.stdout.split('ARVORE')[1].split('\nPIX');w,h=b.split(' ');w=int(w);raw=b''.join(int(h[i:i+8],16).to_bytes(4,'little') for i in range(0,len(h.strip()),8))
    return json.loads(a),Image.frombytes('RGBA',(w,len(raw)//4//w),raw)
def f(p): return (glob.glob('/usr/share/fonts/**/'+p,recursive=True) or glob.glob('/usr/share/fonts/**/DejaVuSerif.ttf',recursive=True))[0]
SER,SAN=f('*Garamond*edium*.ttf') if glob.glob('/usr/share/fonts/**/*Garamond*edium*.ttf',recursive=True) else f('LiberationSerif-Regular.ttf'),f('LiberationSans-Regular.ttf')
cor=lambda c,a=0:(*[int(v) for v in c],int(255*(1-a)))
def pinta(im,n,x,y,w,h,mapa,esc=1):
    p=n['p'];c=n['c']
    if c[:2]=='UI' or p.get('Visible') is False: return
    q=p.get('Position',[0]*4);z=p.get('Size',[0]*4);W,H=z[0]*w+z[1]*esc,z[2]*h+z[3]*esc
    k=next((g['p']['Scale'] for g in n['f'] if g['c']=='UIScale'),1);W*=k;H*=k;e2=esc*k
    ra=next((g['p']['AspectRatio'] for g in n['f'] if g['c']=='UIAspectRatioConstraint'),0)
    if ra: W,H=min(W,H*ra),min(H,W/ra)
    if c=='ScreenGui': W,H=w,h
    tam=p.get('TextSize',12)*e2;fonte=SER if p.get('Font')=='Garamond' else SAN
    if p.get('TextScaled'): tam=H*.86
    ft=ImageFont.truetype(fonte,max(4,int(tam)))
    if p.get('TextScaled') and p.get('Text'):
        while ft.getlength(p['Text'])>W and tam>5: tam-=1;ft=ImageFont.truetype(fonte,int(tam))
    if p.get('AutomaticSize'): W=ft.getlength(p.get('Text',''))+20
    a=p.get('AnchorPoint',{'X':0,'Y':0});X=x+q[0]*w+q[1]*esc-a['X']*W;Y=y+q[2]*h+q[3]*esc-a['Y']*H
    camada=Image.new('RGBA',im.size);d=ImageDraw.Draw(camada);r=min(next((g['p']['CornerRadius'][1] for g in n['f'] if g['c']=='UICorner'),0),W/2,H/2);st=next((g['p'] for g in n['f'] if g['c']=='UIStroke'),None)
    if p.get('ImageContent') and W>1: camada.alpha_composite(mapa.resize((round(W),round(H)),1).crop((max(0,-round(X)),max(0,-round(Y)),round(W),round(H))),(max(0,round(X)),max(0,round(Y))))
    if p.get('BackgroundTransparency',0)<1 and p.get('BackgroundColor3'):
        if st: g=st['Thickness'];d.rounded_rectangle([X-g,Y-g,X+W+g,Y+H+g],r+g,fill=cor(st['Color'],st.get('Transparency',0)))
        d.rounded_rectangle([X,Y,X+W,Y+H],r,fill=cor(p['BackgroundColor3'],p.get('BackgroundTransparency',0)))
    if p.get('Text'):
        ls=[''];al=p.get('TextXAlignment','Center')
        for w_ in p['Text'].split(' '):
            if p.get('TextWrapped') and ls[-1] and ft.getlength(ls[-1]+' '+w_)>W: ls.append(w_)
            else: ls[-1]=(ls[-1]+' '+w_).strip()
        if not p.get('TextScaled') and not p.get('AutomaticSize') and (max(ft.getlength(l) for l in ls)>W+2 or len(ls)*tam>H+4): print('CORTADO',p['Text'],round(W),round(H))
        for i_,l in enumerate(ls):
            yl=Y+H/2+(i_-(len(ls)-1)/2)*tam*1.05;xl,an=(X,'lm') if al=='Left' else (X+W,'rm') if al=='Right' else (X+W/2,'mm')
            d.text((xl,yl),l,font=ft,anchor=an,fill=cor(p['TextColor3'],p.get('TextTransparency',0)),stroke_width=1 if 'TextStrokeColor3' in p else 0,stroke_fill=cor(p.get('TextStrokeColor3',[0,0,0])))
    if any(g['c']=='UIListLayout' for g in n['f']):
        yy=0
        for g in n['f']:
            if g['c'][:2]!='UI': g['p']['Position']=[0,0,0,yy];yy+=g['p']['Size'][3]
    for g in sorted(n['f'],key=lambda g:g['p'].get('ZIndex',1)): pinta(camada,g,X,Y,W,H,mapa,e2)
    if p.get('Rotation'): camada=camada.rotate(-p['Rotation'],center=(X+W/2,Y+H/2),resample=Image.BICUBIC)
    if p.get('ClipsDescendants'): m=Image.new('L',im.size);ImageDraw.Draw(m).rectangle([X-2,Y-2,X+W+2,Y+H+2],fill=255);camada=Image.composite(camada,Image.new('RGBA',im.size),m)
    im.alpha_composite(camada)
if __name__=='__main__':
    for nome in('pequeno','grande','mochila'):
        arv,mapa=rodar(nome);im=Image.new('RGBA',(1280,720),(104,134,120,255));pinta(im,arv,0,0,1280,720,mapa);im.convert('RGB').save(f'{TMP}/mapa_{nome}.png')
    print('ok mapa pequeno, grande e mochila')
