import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import re
B=RAIZ+'/src/'
cfg=open(B+'shared/Config.luau').read(); com=open(B+'server/Combate.luau').read()
strip=lambda s:s.replace('--!strict','').replace('export type','type')
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read()
mod=lambda n,p:f'MOD["{n}"]=function() local script={{Parent=Srv}} '+L('src/'+p+'.luau').replace('--!strict','').replace('export type','type')+'\nend\n'
srv=''.join(f'pasta("{n}",Srv) '+mod(n,'server/'+n) for n in('Combate','Fogo','Gelo'))
open(sys.argv[1],'w',encoding='utf-8').write('local MOSTRA=print;\n(function()'+'''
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
local game:any={GetService=function(_,n) if n=="Players" then return Players end return {Hazama={Config="c",Chao="ch"},Remotes={NumeroDeDano={FireAllClients=function() end}}} end}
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
end)()
'''+L('ferramentas/simular/motor.luau')+L('ferramentas/testes/servidor.luau')+mod('Config','shared/Config')+mod('Chao','shared/Chao')+srv+'''
-- Arena, Frio, armadura e muralha, com posições de verdade.
local Config=require(Hz.Config) local Combate=require(Srv.Combate) local Gelo=require(Srv.Gelo) local F,M=Config.Gelo.frio,Config.Gelo.muralha local BRANCO=Color3.new() Combate.iniciar()
local j,p,vida,raiz=novoJogador("Mago",V(0,3,0)) local function perdeu(m) return 10000-m:FindFirstChildOfClass("Humanoid").Health end
local function ir(x,z) raiz.CFrame=CFrame.new(x,3,z) end
-- As marcas de arena são as que Chefe.novo e os reflexos da Kira recebem (conferido em chefe.py).
local function daArena(nome,marca,x) local K=Config[nome] local m=novoInimigo(V(K.centro.X+(x or 0),3,K.centro.Z),{Vulneravel=true,ArenaCentro=K.centro,ArenaRaio=K.raioDaArena+8},nome) m:SetAttribute(marca,true) return m,K.centro,K.raioDaArena end

for _,nome in {"Koda","Iron","Kira","Tenryu"} do
	local m,c,raio=daArena(nome,"Chefe")
	ir(c.X,c.Z+raio+20) certo(nome..": de fora nao fere",Combate.ferir(j,m,50,BRANCO)==false and perdeu(m)==0) certo(nome..": de fora nem conta como alvo",not Combate.podeFerir(j,m))
	Combate.queimar(j,m) certo(nome..": de fora nao queima",not Combate.estaQueimando(m))
	ir(c.X,c.Z+raio-6) certo(nome..": de dentro fere",Combate.ferir(j,m,50,BRANCO)==true) ok(nome..": dano de dentro",perdeu(m),50) m:Destroy()
end
local r,k,raio=daArena("Kira","Reflexo",10)
ir(k.X,k.Z+raio+20) certo("reflexo: de fora nao quebra",Combate.ferir(j,r,50,BRANCO)==false and r.Parent~=nil)
ir(k.X,k.Z+20) certo("reflexo: de dentro quebra",Combate.ferir(j,r,1,BRANCO)==true and r.Parent==nil)
local b=novoInimigo(V(0,3,-10)) ir(0,400) certo("boneco nao depende de arena",Combate.ferir(j,b,50,BRANCO)==true and perdeu(b)==50) ir(0,0)

-- Frio
local function frio(m) return m:GetAttribute("Frio") or 0 end
Combate.esfriar(j,b,1) Combate.esfriar(j,b,2) ok("frio acumula",frio(b),3) andar(F.memoria-1) ok("frio dura a memoria",frio(b),3) Combate.esfriar(j,b,1) andar(F.memoria-1) ok("golpe novo renova a memoria",frio(b),4) andar(1.5) ok("frio some",frio(b),0) Combate.esfriar(j,b,1) ok("e recomeca do zero",frio(b),1) andar(F.memoria+1)
Combate.esfriar(j,b,F.maximo-1) certo("quase cheio nao congela",quantos("Congela")==0 and (b:GetAttribute("PresoAte") or 0)<=agora) Combate.esfriar(j,b,1) ok("cheio congela",quantos("Congela",function(d) return d.quem==b and d.tempo==F.congela end),1) ok("e zera",frio(b),0) ok("preso pelo tempo certo",b:GetAttribute("PresoAte")-agora,F.congela)
Combate.esfriar(j,b,F.maximo*3) ok("frio demais congela uma vez",quantos("Congela"),2) ok("e zera tambem",frio(b),0)
table.clear(eventos) local ch,c=daArena("Koda","Chefe") ir(c.X,c.Z+20) local PC=Config.Trovao.paralisiaNoChefe
Combate.esfriar(j,ch,F.maximo) ok("chefe congela",quantos("Congela"),1) ok("chefe fica menos tempo",ch:GetAttribute("ParalisadoAte")-agora,math.min(PC.maximo,F.congela*PC.parte)) ok("frio do chefe zera",frio(ch),0)
andar(.5) Combate.esfriar(j,ch,F.maximo) Combate.esfriar(j,ch,1) ok("chefe imune nao congela",quantos("Congela"),1) ok("e fica no maximo",frio(ch),F.maximo)
local livre=ch:GetAttribute("ImuneAParalisiaAte") while agora<livre-.1 do andar(.5) if agora<livre then Combate.esfriar(j,ch,1) end end ok("imune ate o fim",quantos("Congela"),1) andar(math.max(0,livre-agora)+.1)
ok("fim da imunidade sozinho nao congela",quantos("Congela"),1) Combate.esfriar(j,ch,1) ok("congela no golpe seguinte",quantos("Congela"),2) ok("e zera de novo",frio(ch),0)
ir(c.X,c.Z+200) table.clear(eventos) Combate.esfriar(j,ch,2) certo("de fora da arena nao esfria",frio(ch)==0 and #eventos==0) ch:Destroy()
r=daArena("Kira","Reflexo") ir(k.X,k.Z+20) Combate.ferir(j,r,1,BRANCO) Combate.esfriar(j,r,1) ok("reflexo quebrado nao esfria",quantos("Frio"),0) ir(0,0)

-- Armadura de Geada
local A=Config.Gelo.armadura andar(8) table.clear(eventos) vida.Health=100
local function uso(z) return {jogador=j,personagem=p,raiz=raiz,origem=raiz.Position,alvo=V(0,0,z),carga=0,giro=0} end
Gelo.usar.ArmaduraDeGeada(uso(-30)) ok("armadura dura o tempo do Config",p:GetAttribute("GeadaAte")-agora,A.duracao)
Combate.ferirJogador(p,20,b) ok("armadura reduz",vida.Health,100-20*(1-A.reducao)) ok("e esfria quem bateu",frio(b),A.frio) ok("avisa",quantos("GeadaDevolve",function(d) return d.quem==b end),1)
vida.Health=100 Combate.ferirJogador(p,20) ok("sem agressor tambem reduz",vida.Health,100-20*(1-A.reducao)) andar(A.duracao+.1) vida.Health=100 Combate.ferirJogador(p,20,b) ok("armadura acaba",vida.Health,80)

-- Muralha Glacial entre o mago (z = 0) e o agressor (z = -30)
b:Destroy() local longe,atras=novoInimigo(V(0,3,-30)),novoInimigo(V(0,3,20)) vida.Health=100 table.clear(eventos)
local function erguer() Gelo.usar.MuralhaGlacial(uso(-20)) andar(.2) local l=workspace.Muralhas:GetChildren() return l[#l] end
local w=erguer() Combate.ferirJogador(p,30,longe) ok("muralha segura o golpe",vida.Health,100) ok("e perde a vida no lugar",w:GetAttribute("Vida"),M.vida-30)
Combate.ferirJogador(p,10,atras) ok("golpe do outro lado passa",vida.Health,90) ok("sem gastar a muralha",w:GetAttribute("Vida"),M.vida-30) Combate.ferirJogador(p,10) ok("dano sem agressor passa",vida.Health,80)
p:SetAttribute("InvulneravelAte",agora+1) Combate.ferirJogador(p,10,longe) ok("esquiva nao gasta a muralha",w:GetAttribute("Vida"),M.vida-30) p:SetAttribute("InvulneravelAte",0)
Combate.ferirJogador(p,M.vida-30,longe) ok("o golpe que quebra ainda e segurado",vida.Health,80) andar(.1) certo("muralha quebrada some",w.Parent==nil) ok("avisa que quebrou",quantos("MuralhaQuebra"),1)
Combate.ferirJogador(p,10,longe) ok("sem muralha o golpe volta a passar",vida.Health,70) andar(M.duracao+1) ok("quebrada nao avisa de novo no fim",quantos("MuralhaQuebra"),1)
''')
