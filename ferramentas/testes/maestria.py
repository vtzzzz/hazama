"""Maestria: quem ganha cada conquista numa luta de verdade contra o Koda, e o que fica guardado."""
import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read()
mod=lambda n,p,pai='Srv':f'MOD["{n}"]=function() local script={{Parent={pai}}} '+L('src/'+p+'.luau').replace('--!strict','').replace('export type','type')+'\nend\n'
srv=''.join(f'pasta("{n}",Srv) '+mod(n,'server/'+n) for n in('Registro','Maestria','Combate','Chefe'))
open(sys.argv[1],'w',encoding='utf-8').write('local MOSTRA=print\n'+L('ferramentas/simular/motor.luau')+L('ferramentas/testes/servidor.luau')+"""
local guardado,gravou,falha={}, 0, false
local loja={UpdateAsync=function(_,k,f) if falha then error("502") end local v=f(guardado[k]) if v~=nil then gravou+=1 guardado[k]=v end return v end}
local servicos=game._p.GetService game._p.GetService=function(s,n) if n=="DataStoreService" then return {GetDataStore=function() return loja end} end return servicos(s,n) end
local warn=function() end local UDim2={fromOffset=function(...) return {...} end,fromScale=function(...) return {...} end}
"""+mod('Config','shared/Config')+mod('TextosDoLivro','shared/TextosDoLivro','Hz')+srv+"""
local Config=require(Hz.Config) local Textos=require(Hz.TextosDoLivro) local Maestria=require(Srv.Maestria) local Combate=require(Srv.Combate) local Chefe=require(Srv.Chefe)
local C,M=Config.Koda,Config.Maestria local meio=V(C.centro.X,3,C.centro.Z) local longe=V(meio.X,3,meio.Z+C.raioDaArena+60)
-- Todo chefe da lista tem luta, tempo e os cinco titulos.
for _,c in M.chefes do assert(Config[c] and M.rapida[c],c) for _,q in M.conquistas do assert(Textos.titulo(c.."."..q),c..q) assert(Textos.Conquistas[q],q) end assert(Textos.titulo(c..".Completa"),c) end certo("todo chefe tem tempo e titulos",true)
certo("titulo que nao existe devolve nada",Textos.titulo("Koda.X")==nil and Textos.titulo("")==nil and Textos.titulo("X.Vitoria")==nil)

local m=novo("Model") m.Name="Koda" m.Parent=workspace
local r=novo("Part") r.Name="HumanoidRootPart" r.Size=V(8,8,8) r.CFrame=CFrame.new(C.centro+V(0,C.alturaDaRaiz,0)) r.Parent=m m.PrimaryPart=r
local corpo=novo("Model") corpo.Name="Corpo" corpo.Parent=m local pivo=novo("Part") pivo.Name="Pivo" pivo.CFrame=r.CFrame pivo.Parent=corpo
local B=Chefe.novo("Koda",C) B.iniciar(function() end,function() task.wait(.2) end,function() end)
local h=m:FindFirstChildOfClass("Humanoid") local convite=r:FindFirstChildOfClass("ProximityPrompt") local COR=Color3.new()

local n=0
local function mago(onde) n+=1 local j,p,v,ra=novoJogador("J"..n,onde or meio+V(n%5*3,0,15)) j._p.UserId=5000+n local cab=novo("Part") cab.Name="Head" cab.Parent=p Maestria.carregar(j) return j,p,v,ra end
local function tem(j) local a=j:GetAttribute("Maestria") or "" return string.gsub(a,"Koda%.","") end
local function espera(nome,j,quais) local v=tem(j) if v~=quais then error("FALHOU "..nome..": esperado '"..quais.."', veio '"..v.."'",0) end MOSTRA("ok "..nome) end
local function chamar(j) convite.Triggered:Fire(j) andar(3) assert(m:GetAttribute("Vulneravel")==true,"a luta nao comecou") end
local function vencer(j) assert(Combate.ferir(j,m,1e6,COR),"o golpe final nao entrou") andar(14) assert(not m:GetAttribute("Lutando"),"nao reiniciou") end
local function renascer(j,onde) matar(j) j.Character:Destroy() local p=novo("Model") local ra=novo("Part") ra.Name="HumanoidRootPart" ra.CFrame=CFrame.new(onde) ra.Parent=p p.PrimaryPart=ra local v=Instance.new("Humanoid") v.Parent=p p.Parent=workspace j._p.Character=p return p end
local function limpar() for _,j in Players:GetPlayers() do sairDoJogo(j) end andar(.2) end
local function guardada(j) return guardado["Maestria_"..j.UserId] end

-- Sozinho, rapido e sem cair: tudo de uma vez, e a Completa junto.
local a=mago() espera("comeca sem nada",a,"") table.clear(avisos) chamar(a) vencer(a)
espera("sozinho, rapido e sem cair",a,"Completa,Rapida,SemCair,Sozinho,Vitoria")
certo("guarda as cinco",#guardada(a).conquistas==5) local g=gravou
local viu=false for _,x in avisos do viu=viu or (x.para==a and x.texto=="5 títulos novos. Veja no Livro de Magias") end certo("avisa so quem ganhou",viu)
chamar(a) vencer(a) ok("vencer de novo nao grava outra vez",gravou,g)

-- Usar e tirar o titulo.
local cab=a.Character:FindFirstChild("Head")
Maestria.usarTitulo(a,"Koda.SemCair") certo("titulo no jogador e na cabeca",a:GetAttribute("Titulo")=="Koda.SemCair" and cab:FindFirstChild("Titulo"):FindFirstChildOfClass("TextLabel").Text==Textos.titulo("Koda.SemCair"))
for _,x in {"Iron.Vitoria","Koda.Nada","xx",7,{}} do Maestria.usarTitulo(a,x) end certo("titulo que nao e dele e recusado",a:GetAttribute("Titulo")=="Koda.SemCair")
andar(7) g=gravou Maestria.usarTitulo(a,"Koda.Vitoria") Maestria.usarTitulo(a,"Koda.Rapida") certo("rajada: so a primeira troca vale",a:GetAttribute("Titulo")=="Koda.Vitoria") local gui=cab:FindFirstChild("Titulo") andar(.4) Maestria.usarTitulo(a,"Koda.Vitoria") certo("pedir o mesmo nao refaz a placa",cab:FindFirstChild("Titulo")==gui)
for i=1,10 do andar(.35) Maestria.usarTitulo(a,i%2==0 and "Koda.Rapida" or "Koda.Vitoria") end andar(7) ok("trocar varias vezes grava uma",gravou,g+1) certo("guarda o ultimo",guardada(a).titulo=="Koda.Rapida")
Maestria.usarTitulo(a,"") certo("tirar o titulo",a:GetAttribute("Titulo")==nil and cab:FindFirstChild("Titulo")==nil) Maestria.esquecer(a) andar(.1) certo("sair grava o que faltava",guardada(a).titulo==nil)
Maestria.carregar(a) espera("volta com tudo",a,"Completa,Rapida,SemCair,Sozinho,Vitoria") limpar()

-- Devagar: sem a Rapida, e sem a Completa.
local b=mago() b.Character.Humanoid.MaxHealth=1e9 b.Character.Humanoid.Health=1e9 chamar(b) andar(M.rapida.Koda) vencer(b) espera("devagar",b,"SemCair,Sozinho,Vitoria") limpar()

-- Dois juntos; um terceiro que so olhou; um quarto que chegou no fim.
local c,d,e=mago(),mago(),mago() chamar(c) Combate.ferir(d,m,10,COR) local f=mago() andar(1) Combate.ferir(f,m,10,COR) vencer(c)
espera("em grupo: quem deu o golpe final",c,"Rapida,SemCair,Vitoria") espera("em grupo: quem ajudou",d,"Rapida,SemCair,Vitoria") espera("quem so olhou nao ganha",e,"") espera("quem chegou depois so vence",f,"Vitoria") limpar()

-- Cair e voltar tira so a de nao cair; cair e nao voltar ainda vence; largar a arena, nao.
local i,j,k=mago(),mago(),mago() chamar(i) for _,x in {i,j,k} do Combate.ferir(x,m,10,COR) end
renascer(i,meio+V(0,0,12)) andar(1) Combate.ferir(i,m,10,COR) renascer(j,longe) k.Character:FindFirstChild("HumanoidRootPart").CFrame=CFrame.new(longe) andar(1) vencer(i)
espera("caiu e voltou",i,"Rapida,Vitoria") espera("caiu e nao voltou",j,"Vitoria") espera("largou a arena",k,"") limpar()

-- Quem ajudou e saiu do jogo ainda conta: nao foi sozinho.
local l,o=mago(),mago() chamar(l) Combate.ferir(o,m,10,COR) sairDoJogo(o) andar(1) vencer(l) espera("ajudante que saiu tira o sozinho",l,"Rapida,SemCair,Vitoria") limpar()

-- Visita rapida no meio de um ataque, sem ferir: tambem nao foi sozinho.
local w,z,_,rz=mago(),mago(longe) chamar(w) do local dentro=z.Character:FindFirstChild("HumanoidRootPart") dentro.CFrame=CFrame.new(meio) andar(.4) dentro.CFrame=CFrame.new(longe) end andar(1) vencer(w) espera("visita rapida tira o sozinho",w,"Rapida,SemCair,Vitoria") espera("quem visitou nao ganha",z,"") limpar()

-- O ultimo cai e a queimadura vence o chefe: e vitoria, sem recado de derrota.
local y=mago() chamar(y) h.Health=3 Combate.queimar(y,m) matar(y) table.clear(avisos) m:SetAttribute("Vulneravel",true)
do local ate=agora+20 while m:GetAttribute("Lutando") and agora<ate do andar(.1) if h.Health>1 and agora>ate-17.6 and not m:GetAttribute("Vencido") then Combate.ferir(y,m,100,COR) end end end
local perdeu=false for _,x in avisos do perdeu=perdeu or string.find(x.texto,"venceu desta vez")~=nil end espera("caiu e o fogo venceu",y,"Vitoria") certo("sem recado de derrota",not perdeu) limpar()

-- Conquistas de lutas diferentes se somam. Luta perdida nao da nada.
local q=mago() chamar(q) Combate.ferir(q,m,10,COR) matar(q) andar(8) assert(not m:GetAttribute("Lutando")) espera("perder nao da nada",q,"") renascer(q,meio+V(0,0,12)) chamar(q) vencer(q) espera("nova luta comeca do zero",q,"Completa,Rapida,SemCair,Sozinho,Vitoria") limpar()

-- Fora do ar: a leitura que falhou nao apaga o que estava guardado, e o que ganhou e somado depois.
n+=1 local s=novoJogador("S",meio+V(0,0,15)) s._p.UserId=5000+n guardado["Maestria_"..s.UserId]={conquistas={"Iron.Vitoria","Antigo.Titulo"},titulo="Iron.Vitoria"}
falha=true task.spawn(Maestria.carregar,s) andar(4) falha=false chamar(s) vencer(s) local lista=guardada(s).conquistas
certo("soma com o que estava guardado",table.find(lista,"Iron.Vitoria") and table.find(lista,"Antigo.Titulo") and table.find(lista,"Koda.Vitoria") and #lista==7) certo("e nao perde o titulo",guardada(s).titulo=="Iron.Vitoria") limpar()
n+=1 local u=novoJogador("U",meio+V(0,0,15)) u._p.UserId=5000+n guardado["Maestria_"..u.UserId]={conquistas={"Koda.Vitoria","Koda.SemCair","Koda.Sozinho","Koda.Rapida"}} Maestria.carregar(u) andar(.1) espera("as quatro guardadas dao a completa na entrada",u,"Completa,Rapida,SemCair,Sozinho,Vitoria") certo("e guarda",#guardada(u).conquistas==5) limpar()
local t=mago() chamar(t) falha=true vencer(t) certo("gravacao falhou: ainda nao guardou",guardada(t)==nil) falha=false sairDoJogo(t) Maestria.esquecer(t) andar(.1) certo("tenta de novo ao sair",#guardada(t).conquistas==5)
""")
