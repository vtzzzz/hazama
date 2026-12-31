import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
B=RAIZ+'/src/'
s=lambda p:open(B+p).read().replace('--!strict','').replace('export type','type')
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read()
mod=lambda n,p:f'MOD["{n}"]=function() local script={{Parent=Srv}} '+L('src/'+p+'.luau').replace('--!strict','').replace('export type','type')+'\nend\n'
srv=''.join(f'pasta("{n}",Srv) '+mod(n,'server/'+n) for n in('Combate','Fogo','Trovao'))
open(sys.argv[1],'w',encoding='utf-8').write('local MOSTRA=print;\n(function()'+'''
local relogio=0
local os={clock=function() return relogio end}
local mt:any={}
local function V(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
mt.__add=function(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__sub=function(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__mul=function(a,b) if type(b)=="number" then return V(a.X*b,a.Y*b,a.Z*b) end return V(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
mt.__div=function(a,b) return V(a.X/b,a.Y/b,a.Z/b) end
mt.__index=function(t,k) if k=="Magnitude" then return math.sqrt(t.X^2+t.Y^2+t.Z^2) elseif k=="Unit" then return t/t.Magnitude elseif k=="Lerp" then return function(a,b,n) return a+(b-a)*n end end return nil end
local Vector3:any={new=V,xAxis=V(1,0,0)}
local Color3:any={fromRGB=function(...) return {...} end}
local Random:any={new=function() return {NextNumber=function(_,a,b) a=a or 0 b=b or 1 return (a+b)/2 end} end}
local CFrame:any={Angles=function(_,y) return {LookVector=V(-math.sin(y),0,-math.cos(y))} end}
local Enum:any=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k) return k end}) end})
local fila={}
local task:any={spawn=function(f,...) f(...) end,wait=function(t) relogio+=(t or .03) return t or .03 end,delay=function(t,f,...) table.insert(fila,{f,...}) end}
local function correr() while #fila>0 do local x=table.remove(fila,1); x[1](select(2,table.unpack(x))) end end
local bat:any=nil
local workspace:any={Spherecast=function() return bat end}
local Config:any=(function() '''+s('shared/Config.luau')+''' end)()
local mundo:any={}; local eventos:any={}
local function bicho(x,z) local m:any={a={},onde=V(x,0,z),hp=1000,Parent=true}
 function m:GetPivot() return {Position=self.onde} end function m:GetAttribute(k) return self.a[k] end function m:SetAttribute(k,v) self.a[k]=v end table.insert(mundo,m) return m end
local Combate:any={}
function Combate.alvosNoRaio(c,r) local o={} for _,m in mundo do if (m.onde-c).Magnitude<=r then table.insert(o,m) end end return o end
function Combate.podeFerir() return true end
function Combate.ferir(_,m,d) m.hp-=d return true end
function Combate.dono(i) return i end
Combate.contarAcerto=function(_,n) eventos["combo"..n]=(eventos["combo"..n] or 0)+1 end
local FogoM:any={chaoEm=function(p) return p end,semJogadores=function() end}
local game:any={GetService=function(_,n) if n=="Players" then return {PlayerRemoving={Connect=function() end}} end return {Hazama={Config="c",Chao="ch"},Remotes={Efeito={FireAllClients=function(_,n) eventos[n]=(eventos[n] or 0)+1 end}}} end}
local script:any={Parent={Combate="co",Fogo="fo"}}
local require:any=function(q) return if q=="ch" then {em=function() return nil end} elseif q=="c" then Config elseif q=="co" then Combate else FogoM end
local T:any=(function() '''+s('server/Trovao.luau')+''' end)()
local function ok(n,a,b) assert(math.abs(a-b)<1e-6,n.." esperado "..b.." veio "..a) print("ok",n) end
local pers:any={a={},GetAttribute=function(s,k) return s.a[k] end,SetAttribute=function(s,k,v) s.a[k]=v end}
local function uso(x,z,giro) return {jogador="j",personagem=pers,raiz={Parent=true,Position=V(0,0,0),CFrame={LookVector=V(0,0,-1)}},origem=V(0,0,-1),alvo=V(x,0,z),carga=0,giro=giro or 0} end
local a=bicho(0,-30)
bat={Position=V(0,0,-30),Instance=a}
for _=1,3 do T.usar.Faisca(uso(0,-30)) end correr()
ok("3 faiscas + descarga",a.hp,1000-24-16); ok("descarga uma vez",eventos.Descarga,1)
a.hp=1000; relogio+=20; local b,c=bicho(12,-30),bicho(24,-30)
T.usar.RaioEmCadeia(uso(0,-30)); correr()
print("cadeia",a.hp,b.hp,c.hp); assert(a.hp<1000 and b.hp<1000 and c.hp<1000) 
b.onde,c.onde=V(500,0,0),V(600,0,0); a.hp=1000; relogio+=20
T.usar.RaioEmCadeia(uso(0,-30)); correr(); print("cadeia sozinho",1000-a.hp)
a.hp=1000; relogio+=20; T.usar.CampoEstatico(uso(0,-30)); correr(); print("campo",1000-a.hp); assert(a.a.EstaticoAte)
a.hp=1000; relogio+=20; a.a.EstaticoAte=0; a.onde=V(12,0,-30); T.usar.GaiolaDeRaios(uso(0,-30)); correr(); print("gaiola na grade",1000-a.hp)
a.onde=V(0,0,-30); a.hp=1000; relogio+=20; T.usar.GaiolaDeRaios(uso(0,-30)); correr(); print("gaiola no centro",1000-a.hp)
bat=nil; a.onde=V(0,0,-15); a.hp=1000; relogio+=20; T.usar.PassoDoTrovao(uso(0,0,0)); correr(); ok("passo fere no caminho",a.hp,982); assert(pers.a.InvulneravelAte>relogio-1)
a.onde=V(0,0,-30); a.hp=1000; relogio+=20; T.usar.SentencaDoTrovao(uso(0,-30)); correr(); print("sentenca",1000-a.hp)
-- kit novo
function Combate.paralisar(m,t) m.par=(m.par or 0)+1 return t end
function Combate.derrubar(m) m.cai=(m.cai or 0)+1 end
function Combate.manterCombo() end
CFrame.lookAlong=function() end
local U=T.usar
local function zera() a.hp,b.hp,c.hp=1000,1000,1000 a.par,b.par,c.par=0,0,0 a.cai=0 relogio+=20 pers.a={} end
b.onde,c.onde=V(500,0,0),V(600,0,0) bat=nil
zera() local u=uso(0,-30) u.carga=0 U.ArcoEletrico(u) correr() ok("flecha rapida",1000-a.hp,16)
b.onde,c.onde=V(0,0,-50),V(0,0,-70) zera() u=uso(0,-30) u.carga=1 U.ArcoEletrico(u) correr() ok("flecha cheia 1",1000-a.hp,34) ok("flecha cheia atravessa",1000-c.hp,34)
b.onde,c.onde=V(500,0,0),V(600,0,0) zera() a.onde=V(14,0,-26) u=uso(8,-30) U.RaioPerseguidor(u) correr() ok("perseguidor",1000-a.hp,22) ok("perseguidor paralisa",a.par,1) a.onde=V(0,0,-30)
zera() U.NuvemDeTempestade(uso(0,-30)) correr() print("nuvem",1000-a.hp) assert(1000-a.hp>220)
zera() a.onde=V(0,0,-15) U.PassosRelampago(uso(0,0,0)) ok("passos sobram",pers.a.Passos,2) relogio+=.3 T.segundo.PassosRelampago.usar(uso(0,0,0)) ok("sobra 1",pers.a.Passos,1) T.segundo.PassosRelampago.usar(uso(0,0,0)) ok("nao gasta rapido demais",pers.a.Passos,1) relogio+=.3 T.segundo.PassosRelampago.usar(uso(0,0,0)) assert(pers.a.Passos==nil) correr() ok("3 passos + descarga",1000-a.hp,36+16)
a.onde=V(0,0,-30) zera() U.LancasEletricas(uso(0,-30)) for i=1,6 do relogio+=.3 T.segundo.LancasEletricas.usar(uso(0,-30)) end correr() ok("4 lancas, estouros e descarga",1000-a.hp,17*4+6*4+16)
zera() U.AneisDeRaio(uso(0,-30)) ok("aneis",1000-a.hp,10+20+14) ok("aneis paralisa",a.par,1)
b.onde,c.onde=V(5,0,-30),V(-5,0,-30) zera() U.TeiaEletrica(uso(0,-30)) correr() for _,m in {a,b,c} do ok("teia",1000-m.hp,24) ok("teia prende",m.par,1) end
b.onde,c.onde=V(500,0,0),V(600,0,0) zera() U.RupturaDoTrovao(uso(0,-30)) correr() print("ruptura no centro",1000-a.hp,a.cai) assert(a.cai>=4)
zera() pers.a.FuriaAtiva=true for _=1,2 do U.Faisca((function() bat={Position=V(0,0,-30),Instance=a} return uso(0,-30) end)()) end correr() ok("furia: descarga em 2",1000-a.hp,32)
-- segundo kit
function Combate.deslocar(m,ate) m.foi=ate end
mt.__index=(function(v) return function(t,k) if k=="Dot" then return function(p,q) return p.X*q.X+p.Y*q.Y+p.Z*q.Z end end return v(t,k) end end)(mt.__index)
task.defer=function(f,...) table.insert(fila,{f,...}) end
local hum={Health=100} pers.FindFirstChildOfClass=function() return hum end
zera() bat=nil a.onde=V(0,0,-20) U.FioCondutor(uso(-15,-20)) ok("fio aberto",pers.a.FioAberto and 1 or 0,1) T.segundo.FioCondutor.usar(uso(15,-20)) assert(pers.a.FioAberto==nil) correr() print("fio",1000-a.hp) assert(1000-a.hp>=13*10 and a.par>5)
zera() a.onde=V(0,0,-10) U.InversaoDePolaridade(uso(0,-30)) ok("empurra",a.foi.Z,-26) U.InversaoDePolaridade(uso(0,-30)) ok("puxa",a.foi.Z,-5) U.InversaoDePolaridade(uso(0,-30)) ok("empurra de novo",a.foi.Z,-26) correr()
zera() a.onde=V(0,0,-30) hum.Health=100 bat={Position=V(0,0,-30),Instance=a} U.Sobrecarga(uso(0,0)) ok("preco da sobrecarga",100-hum.Health,24) T.usar.Faisca(uso(0,-30)) ok("golpe triplo",1000-a.hp,24) correr() T.usar.Faisca(uso(0,-30)) ok("so um golpe",1000-a.hp,32) correr()
hum.Health=3 pers.a={} U.Sobrecarga(uso(0,0)) ok("sobrecarga nao mata",hum.Health,1) correr()
zera() a.onde=V(0,0,-6) U.OrbesEletricas(uso(0,0)) correr() print("orbes",1000-a.hp) assert(1000-a.hp>120)
zera() a.onde=V(0,0,-30) local m2={a} for i=1,4 do local b2=bicho(i*20,-30) table.insert(m2,b2) end b.onde,c.onde=V(900,0,0),V(950,0,0) U.RaioEmCadeia(uso(0,-30)) for i,m in m2 do ok("cadeia "..i,1000-m.hp,24*.85^(i-1)) end correr()
for m,k in Config.Magias do for _,id in k.habilidades do assert(Config.Habilidades[id],id); assert(Config.Habilidades[id].papel,id) end assert(Config.kitValido(m,k.inicial),m) end
assert(not Config.kitValido("Fogo",{"BolaDeFogo","BolaDeFogo","RugidoDoLeao","EscudoDaFenix","SolCaido"})); assert(not Config.kitValido("Fogo",{"BolaDeFogo","RugidoDoLeao","EscudoDaFenix","SolCaido","Encarnacao"})) assert(Config.kitValido("Fogo",{"Encarnacao","RugidoDoLeao","EscudoDaFenix","BolaDeFogo","SolCaido"})); assert(not Config.kitValido("Fogo",{"BolaDeFogo","ArcoEletrico","RugidoDoLeao","EscudoDaFenix","SolCaido"})) print("ok kits")
end)()
'''+L('ferramentas/simular/motor.luau')+L('ferramentas/testes/servidor.luau')+mod('Config','shared/Config')+mod('Chao','shared/Chao')+srv+'''
-- Sobrecarga com o tempo correndo de verdade: várias habilidades ligadas ao mesmo tempo.
local Config=require(Hz.Config) local C=Config.Trovao local Combate=require(Srv.Combate) local T=require(Srv.Trovao) local U=T.usar
local j,p,vida,raiz=novoJogador("Mago",V(0,3,0)) vida.MaxHealth=1e4 vida.Health=1e4
local function uso(x,z) return {jogador=j,personagem=p,raiz=raiz,origem=raiz.Position+V(0,.6,-1.5),alvo=V(x,3,z),carga=0,giro=0} end
local bichos={} local function bicho(x,z) local m=novoInimigo(V(x,3,z)) table.insert(bichos,m) return m end
local function perdeu(m) return 10000-m:FindFirstChildOfClass("Humanoid").Health end
-- Sem bônus de combo, para as contas ficarem exatas.
Combate.contarAcerto=function() end Combate.manterCombo=function() end
local function cena() andar(12) for _,m in bichos do m:Destroy() end bichos={} table.clear(eventos) p:SetAttribute("Sobrecarregado",nil) end
local triplo=C.sobrecarga.vezes
local function so(de,quem) return quantos(de,function(d) return d.quem==quem end) end

cena() local perto,mira=bicho(0,6),bicho(0,-40) U.OrbesEletricas(uso(0,0)) U.Sobrecarga(uso(0,0)) andar(2.5)
certo("orbes batem enquanto a sobrecarga espera",perdeu(perto)>0) ok("orbe nao sai tripla",so("SobrecargaGolpe",perto),0) certo("orbes nao gastam a sobrecarga",p:GetAttribute("Sobrecarregado")==true)
ok("orbes e Descarga como antes",perdeu(perto),quantos("OrbeChoque")*C.orbes.dano+so("Descarga",perto)*C.descarga.dano) ok("tres orbes soltam uma Descarga",so("Descarga",perto),quantos("OrbeChoque")//3)
U.Faisca(uso(0,-40)) ok("proximo golpe direto sai triplo",perdeu(mira),C.faisca.dano*triplo) andar(.1) U.Faisca(uso(0,-40)) ok("e so ele",perdeu(mira),C.faisca.dano*(triplo+1))

-- Os outros danos automáticos também não gastam. "x" e "z" é onde fica quem apanha.
for _,q in {{id="FioCondutor",x=0,z=-20},{id="NuvemDeTempestade",x=0,z=-20},{id="CampoEstatico",x=0,z=-20},{id="GaiolaDeRaios",x=C.gaiola.raio,z=-20},{id="RupturaDoTrovao",x=0,z=-20}} do
	cena() local alvo,outro=bicho(q.x,q.z),bicho(60,0)
	if q.id=="FioCondutor" then U.FioCondutor(uso(-15,-20)) andar(.1) T.segundo.FioCondutor.usar(uso(15,-20)) else U[q.id](uso(0,-20)) end
	andar(1.2) local antes=perdeu(alvo) table.clear(eventos) U.Sobrecarga(uso(0,0)) andar(2.8)
	certo(q.id.." continua batendo",perdeu(alvo)>antes) ok(q.id.." nao sai triplo",quantos("SobrecargaGolpe"),0) certo(q.id.." nao gasta",p:GetAttribute("Sobrecarregado")==true)
	U.Faisca(uso(60,0)) ok(q.id..": golpe direto triplo depois",perdeu(outro),C.faisca.dano*triplo)
end

-- Raio em Cadeia: todos os saltos daquele uso, e nada além dele.
cena() local fila={} for i=1,5 do fila[i]=bicho((i-1)*20,-40) end perto=bicho(0,6) local fora=bicho(-70,0)
U.OrbesEletricas(uso(0,0)) U.Sobrecarga(uso(0,0)) task.spawn(U.RaioEmCadeia,uso(0,-40)) andar(.2) U.Faisca(uso(-70,0)) andar(1.5)
for i,m in fila do ok("cadeia tripla, salto "..i,perdeu(m),C.cadeia.dano*triplo*C.cadeia.queda^(i-1)) end ok("golpe no meio da cadeia sai normal",perdeu(fora),C.faisca.dano) ok("orbe no meio da cadeia sai normal",so("SobrecargaGolpe",perto),0)
andar(7) local a=perdeu(fila[1]) task.spawn(U.RaioEmCadeia,uso(0,-40)) andar(.05) ok("cadeia seguinte sai normal",perdeu(fila[1])-a,C.cadeia.dano)
-- Um golpe em área é um golpe só: triplo em todos que ele pega.
cena() local e,d=bicho(-8,0),bicho(8,0) U.Sobrecarga(uso(0,0)) U.InversaoDePolaridade(uso(0,-30)) ok("area tripla 1",perdeu(e),C.polaridade.dano*triplo) ok("area tripla 2",perdeu(d),C.polaridade.dano*triplo)
cena() mira=bicho(0,-40) U.Sobrecarga(uso(0,0)) andar(C.sobrecarga.janela+.1) U.Faisca(uso(0,-40)) ok("sobrecarga vence no tempo",perdeu(mira),C.faisca.dano)
''')
