import tempfile;TMP=tempfile.gettempdir()
import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import subprocess,json,sys
from PIL import Image,ImageDraw,ImageFont
B=RAIZ+'/src/';s=lambda p:open(B+p).read().replace('--!strict','').replace('export type','type')
import re;liv=re.sub(r'Textos\.Futura\b','any',s('client/Livro.luau'))
def rodar(magia,hab,kitmagia='Fogo'):
    open(TMP+'/l.luau','w').write('''
local mtv:any={__index=function(t,k) if k=="Lerp" then return function(a,b,n) return setmetatable({a[1]+(b[1]-a[1])*n,a[2]+(b[2]-a[2])*n,a[3]+(b[3]-a[3])*n},getmetatable(a)) end end return nil end}
local Color3:any={fromRGB=function(r,g,b) return setmetatable({r,g,b},mtv) end,new=function(r,g,b) return setmetatable({(r or 0)*255,(g or 0)*255,(b or 0)*255},mtv) end}
local UDim2:any={fromOffset=function(x,y) return {0,x,0,y} end,fromScale=function(x,y) return {x,0,y,0} end,new=function(a,b,c,d) return {a,b,c,d} end}
local UDim:any={new=function(a,b) return {a,b} end}
local Vector2:any={new=function(x,y) return {X=x,Y=y} end}; local Vector3:any={new=function(...) return {...} end}
local ColorSequence:any={new=function(...) return 1 end}; local ColorSequenceKeypoint:any=ColorSequence; local TweenInfo:any=ColorSequence
local Enum:any=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k) return k end}) end})
local ev:any={Connect=function(s,f) return f end}
local function novo(c):any local o:any={_c=c,_f={},_p={}}
 return setmetatable(o,{__index=function(t,k) local r=rawget(t,"_p")[k]; if r~=nil then return r end
  if k=="MouseEnter" or k=="MouseLeave" or k=="InputBegan" or k=="InputEnded" then return {Connect=function() end} end if k=="Activated" then return {Connect=function(_,f) t._p._clique=f end} end
  if k=="ClearAllChildren" then return function(s) rawset(s,"_f",{}) end end
  if k=="FindFirstChild" then return function(s,n) for _,x in rawget(s,"_f") do if x._p.Name==n then return x end end return nil end end
  if k=="Destroy" then return function(s) local p=rawget(s,"_pai"); if p then local i=table.find(rawget(p,"_f"),s); if i then table.remove(rawget(p,"_f"),i) end end end end
  return nil end,__newindex=function(t,k,v) if k=="Parent" then rawset(t,"_pai",v); table.insert(rawget(v,"_f"),t) else rawget(t,"_p")[k]=v end end}) end
local Instance:any={new=novo}
local jog:any={GetAttributeChangedSignal=function() return ev end,GetAttribute=function(s,k) if k=="Magia" then return "'''+kitmagia+'''" elseif k=="Maestria" then return "Koda.Vitoria,Koda.SemCair,Koda.Sozinho,Koda.Rapida,Koda.Completa,Kira.Vitoria,Kira.SemCair,Iron.Vitoria,Iron.Rapida,Tenryu.Sozinho" elseif k=="Titulo" then return "Kira.SemCair" end return nil end}
local workspace:any={CurrentCamera={ViewportSize={X=1180,Y=700},GetPropertyChangedSignal=function() return ev end}}
local Config:any=(function() '''+s('shared/Config.luau')+''' end)()
local Textos:any=(function() local script:any={Parent={Config=1}}; local require:any=function() return Config end '''+s('shared/TextosDoLivro.luau')+''' end)()
local pedidos={}
local W:any={}; W.WaitForChild=function(s,n) if n=="UsarTitulo" then return {FireServer=function(_,id) print("TITULO "..id) end} elseif n=="MontarKit" then return {FireServer=function(_,m,k) print("PEDIDO "..m.." "..table.concat(k,",").." "..tostring(Config.kitValido(m,k))) end} elseif n=="Config" or n=="TextosDoLivro" then return n end return W end
local game:any={GetService=function(_,n) if n=="Players" then return {LocalPlayer=jog} elseif n=="TweenService" then return {Create=function(_,o,_,f) return {Play=function() for k,v in f do o[k]=v end end} end} end return W end}
local require:any=function(n) return if n=="Config" then Config else Textos end
local L:any=(function() '''+liv.replace('return Livro\n','Livro.t=function(m,h) magiaAberta=m; escolhida=h; desenhar() end; return Livro\n')+''' end)()
local tela=novo("ScreenGui"); L.iniciar(tela,function(m) print("AVISO "..m) end); L.alternar()
local function botoes(o,l) if o._p._clique then table.insert(l,o._p._clique) end for _,x in rawget(o,"_f") do botoes(x,l) end return l end
-- Aperta todos os botoes da pagina, em cada habilidade da magia.
local dados=Config.Magias["'''+magia+'''"]
if dados then for _,h in {dados.basico,unpack(dados.habilidades)} do
 local i=1 while true do L.t("'''+magia+'''",h) local b=botoes(tela,{})[i] if not b then break end b() i+=1 end
end end
if "'''+magia+'''"=="Maestria" then local i=1 while true do L.t("Maestria",nil) local b=botoes(tela,{})[i] if not b then break end b() i+=1 end end
if not L.aberto() then L.alternar() end
L.t("'''+magia+'''",'''+(f'"{hab}"' if hab else 'nil')+''')
local function esc(x) return '"'..string.gsub(string.gsub(x,"\\\\","\\\\\\\\"),'"','\\\\"')..'"' end
local function js(v):string local t=typeof(v); if t=="table" then if v._c then return "0" end local o={} if #v>0 then for _,x in v do table.insert(o,js(x)) end return "["..table.concat(o,",").."]" end for k,x in v do table.insert(o,esc(k)..":"..js(x)) end return "{"..table.concat(o,",").."}" elseif t=="string" then return esc(v) elseif t=="function" then return "1" else return tostring(v) end end
local function arv(o):string local f={} for _,x in rawget(o,"_f") do table.insert(f,arv(x)) end return '{"c":"'..o._c..'","p":'..js(rawget(o,"_p"))..',"f":['..table.concat(f,",").."]}" end
print("ARVORE"..arv(tela))
''')
    o=subprocess.run([RAIZ+'/ferramentas/bin/luau',TMP+'/l.luau'],capture_output=True,text=True);out=o.stdout
    if 'ARVORE' not in out: print(out[-1500:],o.stderr[-1500:]);sys.exit()
    a,b=out.split('ARVORE');pedidos=[l for l in a.splitlines() if l.startswith('PEDIDO')]
    # Na Maestria, so sai pedido de titulo que o jogador tem (o que esta em uso manda "", para tirar).
    titulos=[l[7:] for l in a.splitlines() if l.startswith('TITULO ')];assert len(titulos)==(10 if magia=='Maestria' else 0) and titulos.count('')==(magia=='Maestria'),titulos
    # So a pagina da propria magia manda pedido, e todo pedido e um kit valido dela.
    assert bool(pedidos)==(magia==kitmagia) and all(l.startswith('PEDIDO '+magia+' ') and l.endswith(' true') for l in pedidos),(magia,kitmagia,pedidos)
    print(magia,'vista por',kitmagia,'-',len(pedidos),'pedidos');return json.loads(b.strip())
import glob
F=lambda n:[x for x in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True) if n in x]
reg=(F('Montserrat-Medium')+F('LiberationSans-Regular')+F('DejaVuSans.ttf'))[0];bold=(F('Montserrat-Bold')+F('LiberationSans-Bold')+F('DejaVuSans-Bold'))[0];ser=(F('EBGaramond')+F('LiberationSerif-Bold')+F('DejaVuSerif'))[0]
emo=ImageFont.truetype(F('ColorEmoji')[0],109) if F('ColorEmoji') else None
avisos=[]
def desenha(d,im,n,x,y,w,h,tr):
    p=n['p'];
    if n['c'] in('UICorner','UIStroke','UIScale','UIGradient','UIPadding'): return
    if p.get('Visible') is False: return
    s=p.get('Size',[0,0,0,0]);q=p.get('Position',[0,0,0,0]);W=s[0]*w+s[1];H=s[2]*h+s[3];X=x+q[0]*w+q[1];Y=y+q[2]*h+q[3];a=p.get('AnchorPoint')
    if a: X-=a['X']*W;Y-=a['Y']*H
    if n['c']=='ScreenGui': W,H,X,Y=w,h,0,0
    r=next((c['p']['CornerRadius'][1] for c in n['f'] if c['c']=='UICorner'),0);st=next((c['p'] for c in n['f'] if c['c']=='UIStroke'),None)
    if p.get('BackgroundColor3') and p.get('BackgroundTransparency',0)<.9:
        c=tuple(int(v) for v in p['BackgroundColor3'])
        if p.get('Name')=='Livro': c=(40,60,50)
        d.rounded_rectangle([X,Y,X+W,Y+H],min(r,W/2,H/2),fill=c,outline=tuple(int(v) for v in st['Color']) if st else None,width=int(st['Thickness']) if st else 1)
    t=p.get('Text','')
    if t:
        ts=p.get('TextSize',14);f={'GrenzeGotisch':ser,'GothamBold':bold,'GothamBlack':bold}.get(p.get('Font'),reg);ft=ImageFont.truetype(f,int(ts*.86));em=[ch for ch in t if ord(ch)>0x2300 and ord(ch) not in(0x2022,0xfe0f)];cor=tuple(int(v) for v in p.get('TextColor3',[0,0,0]));tx=''.join(ch for ch in t if ch not in em and ord(ch)!=0xfe0f)
        ox=0
        if em and emo:
            e=Image.new('RGBA',(136,128));ImageDraw.Draw(e).text((0,0),em[0],font=emo,embedded_color=True);e=e.resize((int(ts*1.1),int(ts*1.03)));cx=X+(W-e.width)/2 if not tx.strip() else X;im.paste(e,(int(cx),int(Y+(H-e.height)/2 if not tx.strip() else Y+4)),e);ox=e.width if tx.strip() else 0
        ls=[];l=''
        for pa in tx.strip().split(' '):
            if d.textlength((l+' '+pa).strip(),font=ft)>W-ox and l: ls.append(l);l=pa
            else: l=(l+' '+pa).strip()
        ls.append(l);lh=ts*1.02;tot=lh*len(ls)
        if tx.strip() and tot>H+3: avisos.append((tx,round(tot),H))
        cen=p.get('TextXAlignment','Center')=='Center';yy=Y+(H-tot)/2 if p.get('TextYAlignment','Center')=='Center' else Y
        for l in ls:
            lw=d.textlength(l,font=ft);d.text((X+(W-lw)/2 if cen else X+W-lw if p.get('TextXAlignment')=='Right' else X+ox,yy),l,font=ft,fill=cor);yy+=lh
    for c in sorted(n['f'],key=lambda c:c['p'].get('ZIndex',1)): desenha(d,im,c,X,Y,W,H,0)
ims=[]
for m,h,dono in(('Fogo','BolaDeFogo','Fogo'),('Gelo','MuralhaGlacial','Gelo'),('Trovao','InversaoDePolaridade','Fogo'),('Vento',None,'Fogo'),('Maestria',None,'Fogo')):
    im=Image.new('RGB',(1180,700));desenha(ImageDraw.Draw(im),im,rodar(m,h,dono),0,0,1180,700,0);ims.append(im)
o=Image.new('RGB',(1180,700*len(ims)));[o.paste(i,(0,700*k)) for k,i in enumerate(ims)];o.save(RAIZ+'/Livro de Magias previa.png');print('CORTADOS',avisos)
