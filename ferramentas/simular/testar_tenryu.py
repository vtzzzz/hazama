"""Luta inteira de Tenryū, com o código do servidor e o do cliente juntos.
   python3 testar_tenryu.py"""
import tempfile;TMP=tempfile.gettempdir()
import os,sys,json,subprocess
from simular import S,RZ,AQ,LU,lit,malhas_falsas
from cenas import PALCO
def base(cli=True):
    mods=''.join(f'MOD["{n.split(".")[0]}"]=function() {S("client/"+n+".luau")}\nend\n' for n in('Efeitos','EfeitosFogo','EfeitosTrovao','EfeitosRaio','EfeitosEletricos','Vfx','EfeitosChefes','EfeitosTenryu','AurasDosChefes','AnimarTenryu.client','Poses'))
    srv=''.join(f'MOD["{n}"]=function() local script={{Parent=Srv}} {S("server/"+n+".luau")}\nend\n' for n in('Chefe','Tenryu'))
    return open(AQ+'/motor.luau',encoding='utf-8').read()+f'MOD["Config"]=function() {S("shared/Config.luau")}\nend\nMOD["TextosDoLivro"]=function() local script={{Parent=Hz}} {S("shared/TextosDoLivro.luau")}\nend\n'+mods+malhas_falsas(['Efeitos','Tenryu'])+f'''
local Srv=pasta("Servidor",game) for _,n in {{"Combate","Maestria","Chefe","Tenryu"}} do pasta(n,Srv) end
RunService.Heartbeat.Wait=function() task.wait(1/60) return 1/60 end
local os={{clock=function() return agora end}}
'''+srv
CORPO='''
MOD["Varinha"]=function() return {apontar=function() end,ponta=function() return nil end} end
local d=DADOS montar("Tenryu",d,workspace)
local altar=novo("Model") altar.Name="Altar" altar.Parent=workspace local ped=novo("Model") ped.Name="Pedestal" ped.Parent=altar local per=novo("Part") per.Name="Perola" per.Parent=ped
local convite
local velho=Instance.new
Instance={new=function(c,p) local o=velho(c,p) if c=="ProximityPrompt" then o._p.Triggered=sinal() convite=o end return o end}
local eu=novo("Player") eu.Parent=Players Players._p.LocalPlayer=eu local per2=novo("Model") per2.Parent=workspace local hum=novo("Humanoid") hum._p.Health=100 hum.Parent=per2 eu._p.Character=per2
local onde=V(2,3,22) met.GetPivot=(function(v) return function(o) if o==per2 then return CFrame.new(onde) end return v(o) end end)(met.GetPivot)
Players._p.GetPlayers=function() return {eu} end
local danos,porAtaque,conta,avisos={}, {}, {}, {}
local ataque="?"
MOD["Maestria"]=function() return {comecar=function() return {feriram={},passaram={}} end} end
MOD["Combate"]=function() return {lutas={},muralhaEntre=function() end,ferirJogador=function(_,n) porAtaque[ataque]=(porAtaque[ataque] or 0)+n end,naArena=function(p,c) return ((p:GetPivot().Position-c:GetAttribute("ArenaCentro"))*V(1,0,1)).Magnitude<c:GetAttribute("ArenaRaio") end} end
local E=require(Cli:FindFirstChild("Efeitos")) for _,n in {"EfeitosFogo","EfeitosTrovao","EfeitosRaio","EfeitosChefes","EfeitosTenryu"} do require(Cli:FindFirstChild(n)) end
local NOME={DragaoSopro="sopro",DragaoRasante="rasante",DragaoMeteoro="meteoros",DragaoCerco="cerco",DragaoChifres="chifres",DragaoRelogio="relogio"}
Rem.Efeito._p.FireAllClients=function(_,n,x) conta[n]=(conta[n] or 0)+1 if NOME[n] then ataque=NOME[n] end E.tocar(n,x) end
pasta("Aviso",Rem) Players._p.GetPlayerFromCharacter=function(_,p) return if p==per2 then eu else nil end Rem.Aviso._p.FireClient=function(_,_,t) table.insert(avisos,string.format("%.1f %s",agora,t)) end
local C=require(Hz:FindFirstChild("Config")).Tenryu
local dr=workspace:FindFirstChild("Tenryu")
require(Srv:FindFirstChild("Tenryu")).iniciar() 
for _=1,30 do passo(1/60) end
require(Cli:FindFirstChild("AnimarTenryu"))
local R=dr.HumanoidRootPart local fala={} local function diz(...) local t={} for _,x in {...} do table.insert(t,tostring(x)) end table.insert(fala,table.concat(t," ")) end
local maxPulo,minY,cabeca,maxPecas=0,99,R.Position,0
local function anda(t,quando) local fim=agora+t while agora<fim do passo(1/60) if ANDA then onde=C.centro+V(math.cos(agora*.55)*20,3,math.sin(agora*.55)*20) end local p=R.Position maxPulo=math.max(maxPulo,(p-cabeca).Magnitude) minY=math.min(minY,p.Y) cabeca=p if quando and quando() then return true end end return false end
anda(3) diz("passeio: altura",math.floor(R.Position.Y)) assert(not dr:GetAttribute("Lutando"))
local h=dr:FindFirstChildOfClass("Humanoid")
convite.Triggered:Fire() anda(8) assert(dr:GetAttribute("Lutando")) assert(dr:GetAttribute("Vulneravel"),"vulneravel") diz("luta comecou; aviso:",avisos[1])
maxPulo=0 minY=99 local exp=0 anda(70,function() if (dr:GetAttribute("ExpostoAte") or 0)>agora then exp+=1/60 end return false end)
diz("fase 1: maior passo por quadro",string.format("%.2f",maxPulo),"altura minima",string.format("%.1f",minY),"cabeca no chao",math.floor(exp),"s de 70")
h.Health=C.vida*.4 assert(anda(40,function() return dr:GetAttribute("Fase")==2 end),"fase 2") anda(75)
diz("relogios",conta.DragaoRelogio or 0,"despertar",conta.DragaoDesperta)
for k,v in porAtaque do diz(" dano de",k,v) end for k,v in conta do diz("  efeito",k,v) end
dr:SetAttribute("Vencido",true) dr:SetAttribute("Lutando",true) assert(anda(25,function() return dr:GetAttribute("Acao")=="Derrotado" end),"derrota") diz("derrotado, altura",string.format("%.1f",R.Position.Y))
assert(anda(12,function() return convite.Enabled and not dr:GetAttribute("Lutando") end),"reinicio") assert(h.Health==h.MaxHealth) anda(7) diz("voltou a voar, altura",math.floor(R.Position.Y))
convite.Triggered:Fire() anda(9) ANDA=false onde=V(0,3,185) assert(anda(40,function() return not dr:GetAttribute("Lutando") end),"fugiu") diz("jogador saiu: luta reinicia") anda(2) onde=V(2,3,22) convite.Triggered:Fire() anda(9) assert(dr:GetAttribute("Lutando") and R.Position.Y<40,"chamar durante a volta "..R.Position.Y) diz("chamar de novo no meio da volta funciona")
local n=0 for _,x in met.GetDescendants(workspace) do n+=1 end diz("instancias vivas",n,"particulas",#particulas)
MOSTRA(table.concat(fala,"\\n"))
'''
if __name__=='__main__':
    dados=lit(json.load(open(f'{RZ}/src/mundo/Tenryu.model.json')))
    for anda in('false','true'):
        src='local MOSTRA=print\nlocal ANDA='+anda+'\n'+base()+PALCO.split('\n')[1 if PALCO.startswith('\n') else 0]+CORPO.replace('DADOS',dados)
        open(TMP+'/tenryu.luau','w').write(src);o=subprocess.run([LU,TMP+'/tenryu.luau'],capture_output=True,text=True)
        print('--- jogador','andando' if anda=='true' else 'parado');print(o.stdout[-3500:],o.stderr[-1800:])
