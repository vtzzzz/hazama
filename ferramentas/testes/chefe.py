import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read()
mod=lambda n,p:f'MOD["{n}"]=function() local script={{Parent=Srv}} '+L('src/'+p+'.luau').replace('--!strict','').replace('export type','type')+'\nend\n'
srv=''.join(f'pasta("{n}",Srv) '+mod(n,'server/'+n) for n in('Registro','Maestria','Combate','Chefe','Kira'))
open(sys.argv[1],'w',encoding='utf-8').write('local MOSTRA=print\n'+L('ferramentas/simular/motor.luau')+L('ferramentas/testes/servidor.luau')+mod('Config','shared/Config')+mod('TextosDoLivro','shared/TextosDoLivro').replace('Parent=Srv','Parent=Hz')+mod('Chao','shared/Chao')+srv+'''
local Config=require(Hz.Config) local Combate=require(Srv.Combate) local Chefe=require(Srv.Chefe) local C=Config.Koda
local meio=V(C.centro.X,3,C.centro.Z) local longe=V(meio.X,3,meio.Z+C.raioDaArena+60)
-- O modelo do Koda, só com o que o Chefe.luau usa.
local m=novo("Model") m.Name="Koda" m.Parent=workspace
local r=novo("Part") r.Name="HumanoidRootPart" r.Size=V(8,8,8) r.CFrame=CFrame.new(C.centro+V(0,C.alturaDaRaiz,0)) r.Parent=m m.PrimaryPart=r
local corpo=novo("Model") corpo.Name="Corpo" corpo.Parent=m local pivo=novo("Part") pivo.Name="Pivo" pivo.CFrame=r.CFrame pivo.Parent=corpo
local a,pa,ha,ra=novoJogador("A",meio+V(0,0,20)) local b,pb,hb,rb=novoJogador("B",longe) local c,pc,hc,rc=novoJogador("C",longe+V(20,0,0))
local B=Chefe.novo("Koda",C) local rodadas,segunda=0,0
B.iniciar(function() segunda+=1 end,function() rodadas+=1 task.wait(.2) end,function() end)
local h=m:FindFirstChildOfClass("Humanoid") local convite=r:FindFirstChildOfClass("ProximityPrompt")
local base,extra=C.vida,C.vidaPorJogadorExtra
local function chamar(quem) convite.Triggered:Fire(quem) andar(3) end
local function recebeu(j) local n=0 for _,x in avisos do if x.para==j or x.para=="todos" then n+=1 end end return n end
local function falou(t,j) for _,x in avisos do if x.texto==t and (x.para==j or x.para=="todos") then return true end end return false end

table.clear(avisos) chamar(a) certo("a luta comeca",m:GetAttribute("Lutando")==true and rodadas>0)
ok("sozinho: vida base",h.MaxHealth,base) ok("comeca cheia",h.Health,base)
certo("quem esta na arena le o titulo",falou(C.titulo,a)) ok("quem esta fora nao recebe aviso",recebeu(b)+recebeu(c),0)

h.Health=base*.8 rb.CFrame=CFrame.new(meio+V(10,0,10)) andar(3) ok("entrou o segundo: vida maxima sobe",h.MaxHealth,base*(1+extra)) ok("e a porcentagem fica",h.Health/h.MaxHealth,.8)
andar(3) ok("nao sobe de novo com a mesma gente",h.MaxHealth,base*(1+extra))
rb.CFrame=CFrame.new(longe) andar(3) ok("saiu um: nao desce",h.MaxHealth,base*(1+extra)) ok("nem cura",h.Health/h.MaxHealth,.8)
rb.CFrame=CFrame.new(meio+V(10,0,10)) andar(3) ok("voltou: nao cresce duas vezes",h.MaxHealth,base*(1+extra))
rc.CFrame=CFrame.new(meio+V(-10,0,10)) andar(3) ok("terceiro: sobe mais",h.MaxHealth,base*(1+extra*2)) ok("terceiro: porcentagem fica",h.Health/h.MaxHealth,.8)
rb.CFrame=CFrame.new(longe) rc.CFrame=CFrame.new(longe+V(20,0,0))

-- Fora da arena não fere; dentro, fere. O próprio golpe passa pelo Combate de verdade.
local antes=h.Health certo("de fora nao fere",Combate.ferir(b,m,50,Color3.new())==false and h.Health==antes) certo("de dentro fere",Combate.ferir(a,m,50,Color3.new())==true) ok("dano de dentro",antes-h.Health,50)

ok("segunda fase ainda nao",segunda,0) h.Health=h.MaxHealth*.45 andar(3) ok("segunda fase com menos da metade",segunda,1)
table.clear(avisos) B.avisar("oi",1) certo("aviso so para quem esta na arena",recebeu(a)==1 and recebeu(b)==0 and recebeu(c)==0)
table.clear(avisos) Combate.ferir(a,m,1e6,Color3.new()) andar(3) certo("derrota: a frase chega a quem lutou",falou(C.frase,a) and recebeu(b)==0)
andar(12) certo("reinicia",not m:GetAttribute("Lutando") and convite.Enabled) ok("reinicia cheio",h.Health,h.MaxHealth)
chamar(a) ok("nova luta sozinho volta a vida base",h.MaxHealth,base) ok("nova luta cheia",h.Health,base)
-- Muralha Glacial: a investida para nela, e subir nela nao deixa ninguem a salvo.
do local muro=workspace:FindFirstChild("Muralhas") or pasta("Muralhas",workspace) Combate.muralhas=muro
 local w=novo("Part") w.Name="Muralha" w.Size=V(26,13,3) w.CFrame=CFrame.new(meio+V(0,6.5-meio.Y,10)) w.Anchored=true w:SetAttribute("Vida",90) w.Parent=muro
 r.CFrame=CFrame.new(C.centro+V(0,C.alturaDaRaiz,0)) ra.CFrame=CFrame.new(meio+V(0,0,16)) ha.Health=100 local parou,z=nil,0 task.spawn(function() parou=B.correr(V(0,0,1),40,20,60,6) z=r.Position.Z end) andar(1.5)
 certo("investida para na muralha",parou==true and z<w.Position.Z) ok("quem esta atras nao e ferido",ha.Health,100) ok("a muralha paga o golpe",w:GetAttribute("Vida"),70)
 ra.CFrame=CFrame.new(V(meio.X,C.centro.Y+16,meio.Z+10)) certo("em pe na muralha nao escapa",B.noAlto(pa)==false) w:Destroy() certo("no ar escapa",B.noAlto(pa)==true) ra.CFrame=CFrame.new(meio+V(0,0,20)) end
rb.CFrame=CFrame.new(meio+V(10,0,10)) andar(2) matar(a) andar(2) ok("morto conta como quem saiu: nao desce",h.MaxHealth,base*(1+extra)) certo("luta segue com o outro",m:GetAttribute("Lutando")==true)
rb.CFrame=CFrame.new(longe) andar(8) certo("arena vazia: a luta acaba",not m:GetAttribute("Lutando"))

-- Kira de verdade, até o truque dos espelhos: os reflexos também só apanham de quem está na arena.
local K=Config.Kira local mk=novo("Model") mk.Name="Kira" mk.Parent=workspace local rk=novo("Part") rk.Name="HumanoidRootPart" rk.Size=V(8,8,8) rk.CFrame=CFrame.new(K.centro+V(0,K.alturaDaRaiz,0)) rk.Parent=mk mk.PrimaryPart=rk
local ck=novo("Model") ck.Name="Corpo" ck.Parent=mk local pk=novo("Part") pk.Name="Pivo" pk.CFrame=rk.CFrame pk.Parent=ck
rb.CFrame=CFrame.new(V(K.centro.X,3,K.centro.Z+20)) hb.MaxHealth=1e6 hb.Health=1e6 table.clear(avisos) table.clear(eventos)
require(Srv.Kira).iniciar() rk:FindFirstChildOfClass("ProximityPrompt").Triggered:Fire(b)
local reflexos={} for _=1,90 do andar(1) reflexos=workspace.Reflexos:GetChildren() if #reflexos>0 then break end end ok("a Kira faz os reflexos",#reflexos,K.espelhos.copias)
certo("de fora nao quebra reflexo",Combate.ferir(c,reflexos[1],50,Color3.new())==false and reflexos[1].Parent~=nil) certo("de fora nao fere a Kira",Combate.ferir(c,mk,50,Color3.new())==false)
certo("de dentro quebra",Combate.ferir(b,reflexos[1],1,Color3.new())==true and reflexos[1].Parent==nil)
andar(12) local textos={} for _,x in avisos do if x.para~="todos" and not table.find(textos,x.texto) then table.insert(textos,x.texto) end end certo("nenhum aviso ensina a luta (so "..table.concat(textos," / ")..")",#textos==1 and textos[1]==K.titulo)
''')
