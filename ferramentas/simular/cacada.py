"""Um bicho de cada caça contra o mago, com o código real do servidor e do cliente juntos.
   python3 cacada.py saida.png [Bicho...]"""
from simular import *
import re
def arquivo(id): return re.search(r'M\.%s = \{\s*arquivo = "(\w+)"'%id,open(RZ+'/src/shared/MoldesDosBichos.luau').read())[1]
def cena(id,tempos):
    srv=re.sub(r'Bestiario\.(Golpe|Bicho)\b|Lugares\.Caca\b','any',S('server/Bichos.luau'))
    lua='''
mago:PivotTo(CFrame.new(0,3,0)) alvo:Destroy() alvo2:Destroy() alvo3:Destroy() local v=workspace:FindFirstChild("Koda") if v then v:Destroy() end
local Srv=pasta("Servidor",game) pasta("Combate",Srv) pasta("Mochila",Srv) pasta("Bichos",Srv) pasta("Lugares",Hz) pasta("Aviso",Rem) pasta("Terrain",workspace)
Enum.HumanoidDisplayDistanceType={None={}} Enum.HumanoidHealthDisplayType={AlwaysOff={}}
MOD["Combate"]=function() return {ferirJogador=function() end} end MOD["Mochila"]=function() return {dar=function() end} end
MOD["Lugares"]=function() return {cacas={{regiao="Aokiri",nome="x",bicho="'''+id+'''",centro=V(0,0,-22),raio=1}},madeiras={}} end
workspace:SetAttribute("Pronto_Aokiri",true)
if not MOD["Chao"] then MOD["Chao"]=function() return {em=function(p) return V(p.X,0,p.Z) end} end end
require(Hz:FindFirstChild("Bestiario")).bichos["'''+id+'''"].quantos=1
local os={clock=function() return agora end}
RunService.Heartbeat.Wait=function() task.wait(1/60) return 1/60 end
Rem.Efeito._p.FireAllClients=function(_,n,x) E.tocar(n,x) end
MOD["Bichos"]=function() local script={Parent=Srv} '''+srv+'''
end
require(Srv:FindFirstChild("Bichos")).iniciar()
do local f=workspace:FindFirstChild("Bichos") f._p.ChildAdded=sinal() local vistos={} RunService.Heartbeat:Connect(function() for _,x in f:GetChildren() do if not vistos[x] then vistos[x]=true f._p.ChildAdded:Fire(x) end end end) end
require(Cli:FindFirstChild("AnimarBichos")).iniciar()
'''
    return rodar(lua,tempos,bichos=(arquivo(id),))
if __name__=='__main__':
    ids=sys.argv[2:] or re.findall(r'^M\.(\w+) =',open(RZ+'/src/shared/MoldesDosBichos.luau').read(),re.M);W,H=400,270;ts=[.5,1.4,1.9,2.3,2.7,3.2];o=Image.new('RGB',(W*len(ts),H*len(ids)))
    for j,id in enumerate(ids):
        try: fs=cena(id,ts)
        except RuntimeError as e: print('ERRO',id,str(e)[-600:]);continue
        for i,f in enumerate(fs): im=Image.fromarray(quadro(f,(13,9,7),(0,3,-9),W=W,H=H,fov=66));ImageDraw.Draw(im).text((6,4),f'{id} {ts[i]} s',fill=(230,230,230));o.paste(im,(W*i,H*j))
        print('ok',id)
    o.save(sys.argv[1])
