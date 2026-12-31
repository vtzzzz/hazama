"""Cada bicho caça um jogador parado, apanha, cai, solta item e renasce. Confere também mochila guardada, área vazia e madeira."""
import os,sys;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read()
mod=lambda n,p:f'MOD["{n}"]=function() local script={{Parent=Srv}} '+L('src/'+p+'.luau').replace('--!strict','').replace('export type','type').replace('Bestiario.Golpe','any').replace('Bestiario.Bicho','any').replace('Lugares.Caca','any')+'\nend\n'
srv=''.join(f'pasta("{n}",Srv) '+mod(n,'server/'+n) for n in('Combate','Mochila','Bichos'))
open(sys.argv[1],'w',encoding='utf-8').write('local MOSTRA=print\n'+L('ferramentas/simular/motor.luau')+L('ferramentas/testes/servidor.luau')+'''
do local p=workspace:FindFirstChild("Arena"):FindFirstChild("Piso") p.Size=V(40000,2,900) end pasta("Terrain",workspace) pasta("Mundo",workspace)
local ganho=pasta("Mochila",Rem) local recebidos={} ganho._p.FireClient=function(_,j,i,n) table.insert(recebidos,{j=j,itens=table.clone(i),n=n}) end
local warn=function() end local guardado,falha={}, false
local servicos=game._p.GetService game._p.GetService=function(s,n) if n=="DataStoreService" then return {GetDataStore=function() return {
 GetAsync=function(_,k) if falha then error("fora do ar") end return guardado[k] and table.clone(guardado[k]) end,
 UpdateAsync=function(_,k,f) if falha then error("fora do ar") end guardado[k]=f(guardado[k] and table.clone(guardado[k])) return guardado[k] end} end} end return servicos(s,n) end
game._p.BindToClose=function() end
Enum.HumanoidDisplayDistanceType={None={}} Enum.HumanoidHealthDisplayType={AlwaysOff={}}
'''+mod('Config','shared/Config')+mod('Chao','shared/Chao')+'pasta("Bestiario",Hz) pasta("Lugares",Hz) '+mod('Bestiario','shared/Bestiario')+srv+'''
local Be=require(Hz.Bestiario) local ids={} for id in Be.bichos do table.insert(ids,id) end table.sort(ids) assert(#ids==18)
local cacas={} for i,id in ids do cacas[i]={regiao="Aokiri",nome="x",bicho=id,centro=V(-9000+i*900,0,0),raio=40} end
MOD["Lugares"]=function() return {cacas=cacas,madeiras={{regiao="Aokiri",item="BambuVelho",onde=V(0,0,300)}}} end
workspace:SetAttribute("Pronto_Aokiri",true)
local usados=0 for _,o in Be.ordem do for _,i in o.itens do assert(Be.itens[i],i) assert(Be.itens[i].regiao==o.regiao) usados+=1 end end local n=0 for _ in Be.itens do n+=1 end assert(n==usados) for id,d in Be.bichos do assert(Be.itens[d.item],id) assert(Be.itens[d.item].de==d.nome,id) end MOSTRA("ok todo bicho tem item e todo item está na mochila")
guardado["Itens_1000"]={BronzeAntigo=3,Lixo=9,PoDeEspelho=-4}
local J,m,h,r=novoJogador("Vitor",V(-9000+900,3,0)) J._p.UserId=1000
local Combate=require(Srv.Combate) Combate.iniciar() local Mo=require(Srv.Mochila) Mo.iniciar() require(Srv.Bichos).iniciar() andar(1)
assert(Mo.quantos(J,"BronzeAntigo")==3 and Mo.quantos(J,"PoDeEspelho")==0) MOSTRA("ok mochila lida e limpa")
local campo=workspace:FindFirstChild("Bichos") local function deles(id) local l={} for _,x in campo:GetChildren() do if x.Name==id and x:GetAttribute("Acao")~="Morto" then table.insert(l,x) end end return l end
local function por(p) r.CFrame=CFrame.new(p) end
for i,id in ids do
 local d=Be.bichos[id] local c=cacas[i].centro eventos={} por(c+V(0,3,0)) h.Health=100 J:SetAttribute("Mana",100) m:SetAttribute("InvulneravelAte",0)
 local perdeu,lento,golpes=0,false,0 andar(14,function() if h.Health<100 then perdeu+=100-h.Health h.Health=100 golpes+=1 end if m:GetAttribute("Lento") then lento=true end end)
 local l=deles(id) assert(#l==d.quantos,id.." quantos "..#l) for _,x in l do local p=x:GetPivot().Position assert(((p-c)*V(1,0,1)).Magnitude<75,id.." longe") assert(p.Y>1 and p.Y<20,id.." altura "..p.Y) end
 if d.golpe then assert(golpes>0,id.." nunca acertou") if d.golpe.lento then assert(lento,id.." lento") end if d.golpe.mana then assert(J:GetAttribute("Mana")<100) end else assert(golpes==0) end
 -- fora do alcance ninguem apanha: sai andando para longe
 local antes=Mo.quantos(J,d.item) m:SetAttribute("InvulneravelAte",agora+1e5) local mortos=0
 for _,x in l do local hu=x:FindFirstChildOfClass("Humanoid") for _=1,80 do if x:GetAttribute("Acao")=="Morto" or not x.Parent then break end Combate.ferir(J,x,40,Color3.new()) andar(.06) if x:GetAttribute("Acao")=="Refazer" then andar(2.6) end end assert(x:GetAttribute("Acao")=="Morto" or not x.Parent,id.." nao caiu") mortos+=1 end
 andar(1.5) local agoraTem=Mo.quantos(J,d.item)-antes assert(agoraTem>=math.floor(mortos/2),id.." soltou "..agoraTem) andar(36) assert(#deles(id)==d.quantos,id.." nao renasceu "..#deles(id))
 MOSTRA(string.format("ok %-22s %2d golpes em 14 s, %3d de dano, %d itens de %d",d.nome,golpes,perdeu,agoraTem,mortos))
end
-- paralisado nao golpeia
por(cacas[1].centro+V(0,3,0)) m:SetAttribute("InvulneravelAte",0) andar(3) for _=1,12 do for _,x in campo:GetChildren() do if x:IsA("Model") then Combate.paralisar(x,1) end end andar(.3) end h.Health=100 for _=1,16 do for _,x in campo:GetChildren() do if x:IsA("Model") then Combate.paralisar(x,1) end end andar(.3) end assert(h.Health==100) MOSTRA("ok preso nao golpeia")
local x=deles(ids[1])[1] local p0=x:GetPivot().Position Combate.deslocar(x,p0+V(12,0,0),.3,.5) andar(.5) assert(x:GetPivot().Position.X-p0.X>6) MOSTRA("ok empurrao desloca")
por(V(0,3,440)) m:SetAttribute("InvulneravelAte",agora+1e5) andar(40) local r0=0 for _,x in campo:GetChildren() do if x:IsA("Model") then r0+=1 end end assert(r0==0,"sobraram "..r0) MOSTRA("ok area vazia nao tem bicho")
local conv=campo:FindFirstChild("Madeira"):FindFirstChildOfClass("ProximityPrompt") conv.Triggered:Fire(J) conv.Triggered:Fire(J) assert(Mo.quantos(J,"BambuVelho")==1) andar(80) conv.Triggered:Fire(J) assert(Mo.quantos(J,"BambuVelho")==2) MOSTRA("ok madeira espera entre colheitas")
falha=true andar(100) falha=false local tem=Mo.quantos(J,"BronzeAntigo") sairDoJogo(J) andar(1) assert(guardado["Itens_1000"].BronzeAntigo==tem and guardado["Itens_1000"].BambuVelho==2 and not guardado["Itens_1000"].Lixo) MOSTRA("ok falha ao gravar nao perde nem repete item")
''')
