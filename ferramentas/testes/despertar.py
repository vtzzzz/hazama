import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read()
mod=lambda n,p:f'MOD["{n}"]=function() local script={{Parent=Srv}} '+L('src/'+p+'.luau').replace('--!strict','').replace('export type','type')+'\nend\n'
srv=''.join(f'pasta("{n}",Srv) '+mod(n,'server/'+n) for n in('Registro','Maestria','Combate','Despertar','Fogo','Trovao','Gelo'))+''.join(f'pasta("{n}",Srv) MOD["{n}"]=function() return {{iniciar=function() end,montar=function() end}} end\n' for n in('CampoDeTreino','Koda','Iron','Kira','Tenryu'))
open(sys.argv[1],'w',encoding='utf-8').write('local MOSTRA=print\n'+L('ferramentas/simular/motor.luau')+L('ferramentas/testes/servidor.luau')+'''
-- DataStore de mentira: "falha" derruba o pedido antes da leitura, "demora" segura a resposta.
local guardado,gravou,falha,demora,meio={}, 0, false, 0, nil
local loja={GetAsync=function(_,k) if demora>0 then task.wait(demora) end if falha then error("502: fora do ar") end return guardado[k] end,
 SetAsync=function(_,k,v) if falha then error("502: fora do ar") end gravou+=1 guardado[k]=v end}
function loja.UpdateAsync(_,k,f) if demora>0 then task.wait(demora) end if falha then error("502: fora do ar") end
 local novo=f(guardado[k]) if meio then guardado[k]=meio meio=nil novo=f(guardado[k]) end -- outro servidor gravou no meio: o Roblox chama de novo
 if novo~=nil then gravou+=1 guardado[k]=novo end return novo end
local servicos=game._p.GetService game._p.GetService=function(s,n) if n=="DataStoreService" then return {GetDataStore=function(_,qual) return if qual=="Despertar" then loja else {UpdateAsync=function(_,_,f) return f(nil) end} end} end return servicos(s,n) end
local aoFechar game._p.BindToClose=function(_,f) aoFechar=f end
local estudio=false RunService.IsStudio=function() return estudio end
local warn=function() end
'''+mod('Config','shared/Config')+mod('TextosDoLivro','shared/TextosDoLivro').replace('Parent=Srv','Parent=Hz')+mod('Chao','shared/Chao')+srv+mod('Principal','server/Principal.server')+'''
local Config=require(Hz.Config) local Despertar=require(Srv.Despertar)
-- Sorteio: cada fronteira cai na fatia certa.
local total=0 for _,m in Config.OrdemDasMagias do total+=Config.PesoDaMagia[m] or 0 end for m in Config.PesoDaMagia do assert(Config.Magias[m] and table.find(Config.OrdemDasMagias,m),m) end
local de=0 for i,m in Config.OrdemDasMagias do local ate=de+Config.PesoDaMagia[m] certo("fatia de "..m,Despertar.sortear(de/total)==m and Despertar.sortear((de+ate)/2/total)==m and Despertar.sortear(ate/total-1e-9)==m) de=ate end
certo("ponto 1 ainda e uma magia",Config.Magias[Despertar.sortear(1)]~=nil)
local conta={} for i=0,total*100-1 do local m=Despertar.sortear((i+.5)/(total*100)) conta[m]=(conta[m] or 0)+1 end for m,p in Config.PesoDaMagia do ok("proporcao de "..m,conta[m],p*100) end
local peso=Config.PesoDaMagia.Fogo Config.PesoDaMagia.Fogo=0 for i=0,99 do assert(Despertar.sortear(i/100)~="Fogo") end Config.PesoDaMagia.Fogo=peso certo("peso zero nunca sai",true)

-- Entrada no jogo, pelo Principal de verdade.
MOD.Principal()
local n=0 local function entrar(antes) n+=1 local j=novoJogador("J"..n,V(n*30,3,0)) if antes then for k in guardado do guardado[k]=nil end end Players.PlayerAdded:Fire(j) andar(.1) return j end
local function valida(j) local m=j:GetAttribute("Magia") return m~=nil and Config.kitValido(m,string.split(j:GetAttribute("Kit"),",")) end
local function chave(j) for k,v in guardado do if string.find(k,tostring(j.UserId),1,true) then return k,v end end return nil end
local a=entrar() certo("primeira entrada: magia e kit validos",valida(a)) ok("grava uma vez",gravou,1) local kA,vA=chave(a) certo("guarda a magia que o jogador recebeu",vA==a:GetAttribute("Magia"))

-- Registro existente: as três magias, muitas entradas, nenhuma gravação nova.
for _,m in Config.OrdemDasMagias do for _=1,6 do local id=string.gsub(kA,tostring(a.UserId),"%%d") guardado[string.format(id,1000+#Players:GetPlayers())]=m local g=gravou local j=entrar() assert(j:GetAttribute("Magia")==m,"registro ignorado: "..m) assert(valida(j) and gravou==g,"regravou") end certo("registro respeitado: "..m,true) end
local id=string.gsub(kA,tostring(a.UserId),"%%d") local function proxima() return string.format(id,1000+#Players:GetPlayers()) end
for _=1,6 do meio="Gelo" assert(entrar():GetAttribute("Magia")=="Gelo") end certo("dois servidores ao mesmo tempo: vale o que ficou guardado",true)

-- Leitura que falha.
falha=true local g=gravou local b=entrar() andar(3) certo("sem DataStore: entra com magia valida",valida(b)) falha=false andar(5) ok("leitura que falha nao grava",gravou,g) certo("nem deixa registro",chave(b)==nil)
-- Falha passageira: tenta de novo e respeita o que estava guardado.
do local k=proxima() guardado[k]="Gelo" falha=true local j=entrar() certo("durante a falha ainda sem magia",j:GetAttribute("Magia")==nil) falha=false andar(3) certo("falha passageira nao troca a magia",j:GetAttribute("Magia")=="Gelo") end
-- Magia fora do Config, e registro estragado.
for _,v in {"Sombra","",7,{x=1}} do local k=proxima() guardado[k]=v g=gravou local j=entrar() certo("registro estranho nao quebra a entrada",valida(j)) certo("e nao e apagado",gravou==g and guardado[k]==v) end

-- DataStore lento: enquanto não chega, nada funciona; se o jogador sai antes, nada quebra.
demora=2 local c=entrar() certo("esperando: ainda sem magia",c:GetAttribute("Magia")==nil) table.clear(eventos) for _,m in Config.Magias do Rem.Conjurar.OnServerEvent:Fire(c,m.basico,V(0,3,-30),0,0) end Rem.MontarKit.OnServerEvent:Fire(c,"Fogo",Config.Magias.Fogo.inicial) andar(.2) certo("esperando: nao conjura nem monta kit",#eventos==0 and c:GetAttribute("Kit")==nil) andar(2) certo("chegou: tudo certo",valida(c))
local d=entrar() sairDoJogo(d) andar(3) certo("saiu durante a espera: servidor segue",true) demora=0

-- A magia é uma só: o kit de outra é recusado, o da própria é aceito.
local k=proxima() guardado[k]="Gelo" local e=entrar() local inicial=e:GetAttribute("Kit")
Rem.MontarKit.OnServerEvent:Fire(e,"Fogo",Config.Magias.Fogo.inicial) certo("kit de outra magia e recusado",e:GetAttribute("Magia")=="Gelo" and e:GetAttribute("Kit")==inicial)
local novo={"ArmaduraDeGeada","EstacaDeGelo","TrilhaDeGelo","NevascaCurta","ZeroAbsoluto"} e:SetAttribute("Combo",2) Rem.MontarKit.OnServerEvent:Fire(e,"Gelo",novo) certo("em combate nao mexe no kit",e:GetAttribute("Kit")==inicial) e:SetAttribute("Combo",0) Rem.MontarKit.OnServerEvent:Fire(e,"Gelo",novo) certo("kit da propria magia e aceito",e:GetAttribute("Kit")==table.concat(novo,","))
table.clear(eventos) Rem.Conjurar.OnServerEvent:Fire(e,"BolaDeFogo",V(0,3,-30),0,0) Rem.Conjurar.OnServerEvent:Fire(e,"MuralhaGlacial",V(0,3,-30),0,0) certo("nao conjura o que nao esta no kit",#eventos==0)
e:SetAttribute("Mana",100) Rem.Conjurar.OnServerEvent:Fire(e,"EstacaDeGelo",V(0,3,-30),0,0) ok("conjura e gasta a mana",e:GetAttribute("Mana"),100-Config.Habilidades.EstacaDeGelo.mana) ok("um tiro",quantos("GeloTiro"),1) Rem.Conjurar.OnServerEvent:Fire(e,"EstacaDeGelo",V(0,3,-30),0,0) ok("recarga segura o segundo",quantos("GeloTiro"),1)
Rem.MontarKit.OnServerEvent:Fire(e,"Gelo",Config.Magias.Gelo.inicial) e:SetAttribute("Mana",100) Rem.Conjurar.OnServerEvent:Fire(e,"CoroaDeInverno",V(0,3,-30),0,0) local sobra=e:GetAttribute("Mana") andar(.5) sobra=e:GetAttribute("Mana") Rem.Conjurar.OnServerEvent:Fire(e,"CoroaDeInverno",V(0,3,-30),0,0) certo("segundo toque da coroa nao gasta mana",e:GetAttribute("Mana")>=sobra and quantos("CoroaDispara")==1)

-- A magia de teste só vale no Studio, e não grava.
Config.MagiaDeTeste="Trovao" k=proxima() guardado[k]="Gelo" certo("jogo publicado ignora a magia de teste",entrar():GetAttribute("Magia")=="Gelo") estudio=true k=proxima() guardado[k]="Gelo" g=gravou certo("Studio usa a magia de teste",entrar():GetAttribute("Magia")=="Trovao") certo("sem gravar",gravou==g and guardado[k]=="Gelo")
''')
