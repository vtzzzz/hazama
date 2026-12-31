import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
B=RAIZ+'/src/'
s=lambda p:open(B+p).read().replace('--!strict','').replace('export type','type')
open(sys.argv[1],'w').write('''
local relogio=0
local os={clock=function() return relogio end}
local mt:any={}
local function V(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
mt.__add=function(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__sub=function(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__mul=function(a,b) if type(b)=="number" then return V(a.X*b,a.Y*b,a.Z*b) end return V(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
mt.__div=function(a,b) return V(a.X/b,a.Y/b,a.Z/b) end
mt.__index=function(t,k) if k=="Angle" then return function(a,b) return math.acos(math.clamp((a.X*b.X+a.Z*b.Z)/(a.Magnitude*b.Magnitude),-1,1)) end end if k=="Magnitude" then return math.sqrt(t.X^2+t.Y^2+t.Z^2) elseif k=="Unit" then return t/t.Magnitude elseif k=="Lerp" then return function(a,b,n) return a+(b-a)*n end end return nil end
local Vector3:any={new=V,xAxis=V(1,0,0)}
local Color3:any={fromRGB=function(...) return {...} end}
local Random:any={new=function() return {NextNumber=function(_,a,b) return (a+b)/2 end} end}
local CFrame:any={Angles=function(_,y) return {LookVector=V(-math.sin(y),0,-math.cos(y))} end}
local RaycastParams:any={new=function() return {} end}
local Enum:any=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k) return k end}) end})
local fila:any={}
local function por(t,co,...) table.insert(fila,{t=relogio+t,co=co,a={...}}) end
local task:any={}
function task.spawn(f,...) local c=coroutine.create(f) local ok,e=coroutine.resume(c,...) assert(ok,e) end
function task.delay(t,f,...) por(t,coroutine.create(f),...) end
function task.wait(t) por(t or .03,coroutine.running()) coroutine.yield() end
local function correr() while #fila>0 do table.sort(fila,function(x,y) return x.t<y.t end) local x=table.remove(fila,1) relogio=math.max(relogio,x.t) local ok,e=coroutine.resume(x.co,table.unpack(x.a)) assert(ok,e) end end
local bat:any=nil
local workspace:any={GetServerTimeNow=function() return relogio end,Raycast=function() return nil end,Chao=1,Arena={},Fortaleza={},Santuario={},Altar={},Spherecast=function() return bat end}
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
function Combate.queimar() end function Combate.estaQueimando() return false end function Combate.manterCombo() end
local FogoM:any={chaoEm=function(p) return p end,semJogadores=function() end}
local game:any={GetService=function(_,n) if n=="Players" then return {GetPlayers=function() return {} end,PlayerRemoving={Connect=function() end}} end return {Hazama={Config="c",Chao="ch"},Remotes={Efeito={FireAllClients=function(_,n) eventos[n]=(eventos[n] or 0)+1 end}}} end}
local script:any={Parent={Combate="co",Fogo="fo"}}
local require:any=function(q) return if q=="ch" then {em=function() return nil end} elseif q=="c" then Config elseif q=="co" then Combate else FogoM end
local T:any=(function() '''+s('server/Fogo.luau')+''' end)()
local pers:any={a={},Parent=true,hum={Health=50,MaxHealth=100},GetAttribute=function(s,k) return s.a[k] end,SetAttribute=function(s,k,v) s.a[k]=v end,FindFirstChildOfClass=function(s) return s.hum end}
local function uso(x,z):any return {jogador="j",personagem=pers,raiz={Position=V(0,0,0),CFrame={LookVector=V(0,0,-1)}},origem=V(0,0,-1),alvo=V(x,0,z),carga=0,giro=0} end
local a=bicho(0,-30); local tras=bicho(0,20)
T.usar.RugidoDoLeao(uso(0,-30)); correr(); assert(1000-a.hp==54 and tras.hp==1000); print("ok rugido frente",1000-a.hp,"atras",1000-tras.hp)
a.hp=1000; T.usar.RedemoinhosDeFogo(uso(0,-30)); correr(); assert(a.hp<1000); print("ok redemoinhos",1000-a.hp,"atras",1000-tras.hp)
a.hp=1000; a.onde=V(0,0,-6); T.usar.EscudoDaFenix(uso(0,-30)); correr(); assert(1000-a.hp==47 and pers.a.FenixAtiva==nil and pers.a.Escudo==0); print("ok fenix inteira",1000-a.hp,"vida",pers.hum.Health)
a.hp=1000; pers.hum.Health=50; T.usar.EscudoDaFenix(uso(0,-30)); T.segundo.EscudoDaFenix.usar(uso(0,-30)); correr(); assert(1000-a.hp==47 and pers.hum.Health==50); print("ok fenix 2o toque",1000-a.hp,"vida",pers.hum.Health)
a.hp=1000; T.usar.Encarnacao(uso(0,-30)); correr(); assert(pers.a.EncarnadoDesde==nil); print("ok aura",1000-a.hp)
''')
