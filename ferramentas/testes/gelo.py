import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read()
mod=lambda n,p:f'MOD["{n}"]=function() local script={{Parent=Srv}} '+L('src/'+p+'.luau').replace('--!strict','').replace('export type','type')+'\nend\n'
srv=''.join(f'pasta("{n}",Srv) '+mod(n,'server/'+n) for n in('Combate','Fogo','Gelo'))
open(sys.argv[1],'w',encoding='utf-8').write('local MOSTRA=print\n'+L('ferramentas/simular/motor.luau')+L('ferramentas/testes/servidor.luau')+mod('Config','shared/Config')+mod('Chao','shared/Chao')+srv+'''
local Config=require(Hz.Config) local G=Config.Gelo local Combate=require(Srv.Combate) local Gelo=require(Srv.Gelo)
local U,S2=Gelo.usar,Gelo.segundo
for _,id in Config.Magias.Gelo.habilidades do assert(U[id],"falta "..id) end assert(U[Config.Magias.Gelo.basico]) MOSTRA("ok todas as habilidades existem")
for id,s in S2 do assert(U[id] and s.ativo and s.usar,id) end
local j,p,vida,raiz=novoJogador("Mago",V(0,3,0))
local amigo,pa,vidaDoAmigo,raizDoAmigo=novoJogador("Amigo",V(200,3,0))
local function uso(x,z,y) return {jogador=j,personagem=p,raiz=raiz,origem=raiz.Position+V(0,.6,-1.5),alvo=V(x,y or 3,z),carga=0,giro=0} end
local bichos={}
local function bicho(x,z,marcas) local m,h=novoInimigo(V(x,3,z),marcas) table.insert(bichos,m) return m,h end
local function perdeu(m) return 10000-m:FindFirstChildOfClass("Humanoid").Health end
local function frio(m) return m:GetAttribute("Frio") or 0 end
-- Cada cena começa limpa: sem combo, sem inimigos, sem eventos e com o mago no centro.
local function cena() andar(1) Combate.esquecer(j) j:SetAttribute("BonusDoCombo",0) for _,m in bichos do m:Destroy() end bichos={} table.clear(eventos) vida.Health=100 raiz.CFrame=CFrame.new(0,3,0) raizDoAmigo.CFrame=CFrame.new(200,3,0) end
local function terminou(n) ok(n..": todo tiro termina uma vez",quantos("GeloBate",function(d) return d.fim==true end),quantos("GeloTiro")) end

-- Lasca
cena() local a,b=bicho(0,-20),bicho(0,-32) U.LascaDeGelo(uso(0,-60)) andar(2)
ok("lasca fere o primeiro",perdeu(a),G.lasca.dano) ok("lasca para nele",perdeu(b),0) ok("lasca soma 1 de Frio",frio(a),1) terminou("lasca") ok("lasca avisa o Frio",quantos("Frio",function(d) return d.quem==a and d.n==1 and d.maximo==G.frio.maximo end),1)
cena() raizDoAmigo.CFrame=CFrame.new(0,3,-10) a=bicho(0,-30) U.LascaDeGelo(uso(0,-60)) andar(2) ok("lasca ignora aliado",perdeu(a),G.lasca.dano) ok("aliado inteiro",vidaDoAmigo.Health,100)
cena() a=bicho(0,-2.5) U.LascaDeGelo(uso(0,-60)) andar(1) ok("lasca pega quem esta colado",perdeu(a),G.lasca.dano) terminou("lasca colada")

-- Estaca
cena() local x,y,z=bicho(0,-15),bicho(0,-35),bicho(0,-60) local fora=bicho(20,-35) U.EstacaDeGelo(uso(0,-90)) andar(2)
for i,m in {x,y,z} do ok("estaca atravessa "..i,perdeu(m),G.estaca.dano) ok("estaca esfria "..i,frio(m),G.estaca.frio) end
ok("estaca nao pega quem esta de lado",perdeu(fora),0) ok("estaca avisa cada atravessado",quantos("GeloBate",function(d) return d.fim==false end),3) terminou("estaca")
cena() a,b=bicho(0,-20),bicho(0,-50) local muro=parede(V(0,10,-35),V(40,20,2)) U.EstacaDeGelo(uso(0,-90)) andar(2) ok("estaca fere antes do cenario",perdeu(a),G.estaca.dano) ok("estaca para no cenario",perdeu(b),0) terminou("estaca no cenario") muro:Destroy()

-- Nevasca
cena() a,b=bicho(0,-15),bicho(0,15) local longe,lado=bicho(0,-60),bicho(18,-2) U.NevascaCurta(uso(0,-30)) andar(2)
ok("nevasca fere a frente",perdeu(a),G.nevasca.dano*G.nevasca.golpes) ok("nevasca esfria",frio(a),G.nevasca.golpes*G.nevasca.frio) ok("nevasca nao fere atras",perdeu(b),0) ok("nevasca nao fere longe",perdeu(longe),0) ok("nevasca nao fere de lado",perdeu(lado),0)

-- Chão Congelado
cena() a,b=bicho(0,-40),bicho(0,-80) local ch=bicho(6,-40,{Chefe=true,Vulneravel=true}) U.ChaoCongelado(uso(0,-40,0)) andar(1.5) local lento=(ch:GetAttribute("EstaticoAte") or 0)>agora andar(8)
local n=math.floor(G.chao.duracao/G.chao.intervalo+.001) certo("chao fere por intervalo ("..perdeu(a)..")",perdeu(a)>=G.chao.dano*(n-1) and perdeu(a)<=G.chao.dano*(n+1)) ok("chao nao fere fora",perdeu(b),0) certo("chao deixa o chefe lento",lento) ok("chao congela com o Frio cheio",quantos("Congela",function(d) return d.quem==a end),1)

-- Muralha
cena() a,b=bicho(0,-20),bicho(0,-45) U.MuralhaGlacial(uso(0,-20,0)) andar(.3) local mur=workspace:FindFirstChild("Muralhas") local pecaM=mur and mur:GetChildren()[1]
certo("muralha nasce solida e parada",pecaM and pecaM.Anchored==true and pecaM.CanCollide~=false and pecaM.Transparency==1) ok("muralha nasce com a vida do Config",pecaM:GetAttribute("Vida"),G.muralha.vida)
ok("muralha fere quem esta em cima",perdeu(a),G.muralha.dano) ok("muralha esfria quem esta em cima",frio(a),G.muralha.frio) ok("muralha nao fere longe",perdeu(b),0)
table.clear(eventos) U.EstacaDeGelo(uso(0,-90)) andar(1) ok("tiro do jogador passa pela muralha",perdeu(b),G.estaca.dano)
andar(G.muralha.duracao) ok("muralha some no fim",#mur:GetChildren(),0) ok("muralha avisa o fim uma vez",quantos("MuralhaQuebra"),1)

-- Trilha
cena() raizDoAmigo.CFrame=CFrame.new(3,3,-20) a,b=bicho(0,-35),bicho(30,-20) U.TrilhaDeGelo(uso(0,-60)) andar(.5)
certo("desliza quem esta na pista",p:GetAttribute("Deslizando")==true and pa:GetAttribute("Deslizando")==true)
raizDoAmigo.CFrame=CFrame.new(60,3,0) andar(.5) certo("saiu da pista, para de deslizar",not pa:GetAttribute("Deslizando")) certo("quem ficou continua",p:GetAttribute("Deslizando")==true)
raizDoAmigo.CFrame=CFrame.new(0,3,-30) andar(.5) certo("voltou, desliza de novo",pa:GetAttribute("Deslizando")==true)
andar(G.trilha.duracao) certo("fim da pista desliga todos",not p:GetAttribute("Deslizando") and not pa:GetAttribute("Deslizando"))
n=math.floor(G.trilha.duracao/G.trilha.intervalo+.001) certo("trilha fere inimigo na pista ("..perdeu(a)..")",perdeu(a)>=G.trilha.dano*(n-1) and perdeu(a)<=G.trilha.dano*(n+1)) ok("trilha nao fere fora",perdeu(b),0) certo("trilha esfria",quantos("Frio",function(d) return d.quem==a end)>0) ok("aliado na pista nao se fere",vidaDoAmigo.Health,100)
-- Duas pistas seguidas: o fim da primeira não desliga quem está na segunda.
cena() U.TrilhaDeGelo(uso(0,-60)) andar(G.trilha.duracao-1) U.TrilhaDeGelo(uso(0,-60)) andar(2) certo("segunda pista segue valendo",p:GetAttribute("Deslizando")==true) andar(G.trilha.duracao) certo("e desliga no fim dela",not p:GetAttribute("Deslizando"))

-- Coroa
local perto=G.coroa.voo+.6
cena() a=bicho(0,-40) b=bicho(0,40) U.CoroaDeInverno(uso(0,-60)) andar(1) certo("coroa espera",p:GetAttribute(S2.CoroaDeInverno.ativo)~=nil and S2.CoroaDeInverno.ativo=="CoroaAtiva" and perdeu(a)==0)
S2.CoroaDeInverno.usar(uso(0,-40)) S2.CoroaDeInverno.usar(uso(0,-40)) andar(perto) local tirou=perdeu(a)
certo("coroa fere a mira ("..tirou..")",tirou>=G.coroa.dano and tirou<=G.coroa.dano*G.coroa.lancas) ok("coroa nao fere atras",perdeu(b),0) certo("segundo toque apaga a coroa",not p:GetAttribute("CoroaAtiva")) ok("dispara todas as lancas",#ultimo("CoroaDispara").alvos,G.coroa.lancas)
andar(G.coroa.duracao+1) ok("coroa dispara uma vez so",quantos("CoroaDispara"),1) ok("fim do tempo nao fere de novo",perdeu(a),tirou)
cena() a,b=bicho(0,-25),bicho(0,25) U.CoroaDeInverno(uso(0,-60)) andar(G.coroa.duracao+perto) ok("sem toque, dispara no fim",quantos("CoroaDispara"),1) ok("todas para a frente",#ultimo("CoroaDispara").alvos,G.coroa.lancas) ok("nada para tras",perdeu(b),0) certo("coroa apagada no fim",not p:GetAttribute("CoroaAtiva"))
for _,q in ultimo("CoroaDispara").alvos do assert(q.Z<-5,"alvo da coroa fora da frente") end
S2.CoroaDeInverno.usar(uso(0,-40)) andar(1) ok("toque depois do fim nao dispara",quantos("CoroaDispara"),1)

-- Zero Absoluto
cena() a,b=bicho(0,-15),bicho(0,-60) ch=bicho(12,0,{Chefe=true,Vulneravel=true}) U.ZeroAbsoluto(uso(0,0)) andar(G.zero.espera-.2) ok("zero carrega antes",perdeu(a),0) andar(.4) ok("zero fere em volta",perdeu(a),G.zero.dano) ok("zero nao fere longe",perdeu(b),0) ok("zero congela",quantos("Congela",function(d) return d.quem==a end),1) ok("zero congela o chefe",quantos("Congela",function(d) return d.quem==ch end),1) ok("zero estoura",quantos("ZeroEstoura"),1)
cena() a,b=bicho(0,-15),bicho(0,-85) U.ZeroAbsoluto(uso(0,0)) andar(.3) raiz.CFrame=CFrame.new(0,3,-70) andar(G.zero.espera) ok("zero acontece onde o mago esta",perdeu(b),G.zero.dano) ok("e nao onde comecou",perdeu(a),0)
cena() a=bicho(0,-15) U.ZeroAbsoluto(uso(0,0)) andar(.3) matar(j) andar(3) ok("mago morto: zero nao fere",perdeu(a),0) ok("mago morto: zero nao estoura",quantos("ZeroEstoura"),0) ok("mago morto: nao esfria",frio(a),0)
''')
