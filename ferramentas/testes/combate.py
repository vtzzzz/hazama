import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import re
B=RAIZ+'/src/'
cfg=open(B+'shared/Config.luau').read(); com=open(B+'server/Combate.luau').read()
strip=lambda s:s.replace('--!strict','').replace('export type','type')
open(sys.argv[1],'w').write('''
local relogio=0
local os={clock=function() return relogio end}
local any:any=nil
local Color3:any={fromRGB=function(...) return {...} end}
local table=table
local Vector3:any={new=function(...) return {...} end}
local Enum:any=setmetatable({},{__index=function() return setmetatable({},{__index=function(_,k) return k end}) end})
local task:any={spawn=function(f) end,wait=function() end}
local workspace:any={GetServerTimeNow=function() return relogio end}
local jogadores={}
local Players:any={GetPlayerFromCharacter=function(_,c) return c.jog end}
local function inst(attrs) local o:any={a=attrs or {}} function o:GetAttribute(k) return self.a[k] end function o:SetAttribute(k,v) self.a[k]=v end function o:FindFirstChildOfClass() return self.hum end function o:FindFirstChild() return nil end return o end
local Config:any=(function() '''+strip(cfg)+''' end)()
local game:any={GetService=function(_,n) if n=="Players" then return Players end return {Hazama={Config="c"},Remotes={NumeroDeDano={FireAllClients=function() end}}} end}
local require:any=function() return Config end
local C:any=(function() '''+strip(com)+''' end)()
local function ok(n,a,b) assert(math.abs(a-b)<1e-6,n.." esperado "..b.." veio "..a) print("ok",n) end
local j:any=inst(); local pj:any=inst({Escudo=35,MantoAtivo=true}); pj.jog=j; j.Character=pj
pj.hum={Health=100,MaxHealth=100,TakeDamage=function(s,d) s.Health-=d end}
local b:any=inst({Boneco=true}); b.hum={Health=200,MaxHealth=200}
C.ferir(j,b,14); ok("dano simples",b.hum.Health,186)
C.contarAcerto(j,"A");C.contarAcerto(j,"A"); ok("repetir nao conta",j.a.Combo,1)
C.contarAcerto(j,"B");C.contarAcerto(j,"A"); ok("combo 3",j.a.Combo,3); ok("bonus 5%",j.a.BonusDoCombo,0.05)
b.hum.Health=200; C.ferir(j,b,20); ok("dano com combo",b.hum.Health,179)
pj.a.CoracaoAcesoAte=8; b.hum.Health=200; C.ferir(j,b,20); ok("combo + coracao",b.hum.Health,175)
relogio=10; C.manterCombo(j,"C"); ok("combo vencido nao cresce",j.a.Combo,3)
C.contarAcerto(j,"A"); ok("combo recomeca",j.a.Combo,1)
j.a.BonusDoCombo=0; b.hum.Health=200
C.ferirJogador(pj,12,b); ok("escudo absorve",pj.a.Escudo,23); ok("vida intacta",pj.hum.Health,100); ok("devolve dano",b.hum.Health,190)
C.ferirJogador(pj,30,b); ok("escudo quebra",pj.a.Escudo,0); ok("sobra passa",pj.hum.Health,93)
b.hum.Health=5; C.ferir(j,b,20); ok("boneco volta",b.hum.Health,200)
local amigo:any=inst(); amigo.jog={}; amigo.hum={Health=100}; assert(C.ferir(j,amigo,20)==false); print("ok amigo nao se fere")
local k:any=inst({Chefe=true,Vulneravel=false}); k.hum={Health=50,MaxHealth=1500}
assert(C.ferir(j,k,20)==false) print("ok koda escondido nao leva dano")
k.a.Vulneravel=true; C.ferir(j,k,20); ok("koda leva dano",k.hum.Health,30)
k.a.ExpostoAte=relogio+1; C.ferir(j,k,20); ok("exposto leva 15% a mais",k.hum.Health,7)
C.ferir(j,k,20); ok("koda nao morre",k.hum.Health,1); assert(k.a.Vencido==true and k.a.Vulneravel==false) print("ok koda se rende")
pj.a.Escudo=0; pj.hum.Health=100; pj.a.InvulneravelAte=relogio+1; C.ferirJogador(pj,30,k); ok("asas esquivam",pj.hum.Health,100)
pj.a.InvulneravelAte=0; k.a.AcorrentadoAte=relogio+1; C.ferirJogador(pj,20,k); ok("acorrentado causa 25% a menos",pj.hum.Health,85)
local f:any=inst({Chefe=true,Vulneravel=true,Armadura=0.5}); f.hum={Health=1000,MaxHealth=1700}
pj.a.CoracaoAcesoAte=0; j.a.BonusDoCombo=0
C.ferir(j,f,20); ok("armadura fechada: metade",f.hum.Health,990)
f.a.Exposto=true; C.ferir(j,f,20); ok("coracao exposto: +50%",f.hum.Health,960)
pj.a.AsasAtivas=true; f.a.Exposto=false; C.ferir(j,f,20); ok("asas: +15%",f.hum.Health,948.5)
pj.a.AsasAtivas=false; local r:any=inst({Reflexo=true,Vulneravel=true}); r.hum={Health=100,MaxHealth=100}; local quebrou=false; function r:Destroy() quebrou=true end
C.ferir(j,r,1); assert(quebrou and r.a.Vulneravel==false) print("ok reflexo quebra com um golpe")
pj.a.EncarnadoDesde=relogio-4; f.a.Exposto=false; f.a.Armadura=nil; f.hum.Health=1000; C.ferir(j,f,100); ok("encarnacao 4 s: +30%",f.hum.Health,870)
''')
