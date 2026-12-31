"""O servidor ergue o terreno inteiro num Terrain de mentira. Confere medidas, chão embaixo de cada chegada, pontes e pontos do mapa."""
import os,sys,re;RAIZ=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L=lambda p:open(RAIZ+'/'+p,encoding='utf-8').read().replace('--!strict','').replace('export type','type')
s=L('src/server/Mundo.server.luau');miolo=s[s.index('type Dados'):s.index('local function levar')]
def modulo(d):
    t=L(d+'/init.luau')
    for p in sorted(os.listdir(RAIZ+'/'+d)):
        if p[0]=='p': t=t.replace(f'require(script.{p[:-5]})',f'(function() {L(d+"/"+p)} end)()')
    return t
dados='\n'.join(f'D["{f}"]=(function() {modulo("src/terreno/"+f)} end)()' for f in sorted(os.listdir(RAIZ+'/src/terreno')))
open(sys.argv[1],'w',encoding='utf-8').write('''
local mt={} local function V(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end mt.__add=function(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
local Vector3={new=V} local Vector2={new=function(x,y) return {X=x,Y=y} end} local Region3={new=function(a,b) return {a=a,b=b} end}
local Enum={Material=setmetatable({},{__index=function(_,k) return k end})} local task={wait=function() end}
local M0:any={} local celulas=0
local function chave(x,y,z) return (x+1000)*4000000+(y+100)*2000+z+900 end
local Terreno:any={}
local function medidas(r) assert(r.a.X%4==0 and r.a.Y%4==0 and r.a.Z%4==0,"fora da grade") return (r.b.X-r.a.X)/4,(r.b.Y-r.a.Y)/4,(r.b.Z-r.a.Z)/4 end
function Terreno:WriteVoxels(r,_,m,o) local nx,ny,nz=medidas(r) assert(#m==nx and #m[1]==ny and #m[1][1]==nz,"medida errada")
 for x=1,nx do for y=1,ny do for z=1,nz do local k,q=m[x][y][z],o[x][y][z] assert(k and q and q>=0 and q<=1) M0[chave(r.a.X/4+x,r.a.Y/4+y,r.a.Z/4+z)]=if k=="Air" then nil else {k,q} celulas+=1 end end end end
function Terreno:ReadVoxels(r) local nx,ny,nz=medidas(r) local m,o={}, {} for x=1,nx do m[x],o[x]={}, {} for y=1,ny do m[x][y],o[x][y]={}, {} for z=1,nz do local c=M0[chave(r.a.X/4+x,r.a.Y/4+y,r.a.Z/4+z)] m[x][y][z]=c and c[1] or "Air" o[x][y][z]=c and c[2] or 0 end end end return m,o end
local function chao(p) for y=40,-20,-1 do local c=M0[chave(math.floor(p.X/4)+1,y+1,math.floor(p.Z/4)+1)] if c and c[1]~="Water" then return y*4+c[2]*4 end end return nil end
local D:any={}
'''+dados+'\nlocal Lugares=(function() '+L('src/shared/Lugares.luau')+' end)()\nlocal Config=nil\n'+miolo+'''
for _,l in Lugares.lugares do erguer(D[l.id],string.sub(l.id,1,5)=="Prova") end
for _,l in Lugares.lugares do local h=chao(l.chegada) assert(h and math.abs(l.chegada.Y-h-3.5)<2.2,"chegada sem chao: "..l.id.." "..tostring(h)) print("ok","chegada",l.id,math.round(h)) end
for _,p in Lugares.pontos do assert(chao(p.onde),"ponto fora da ilha: "..p.nome) end print("ok",#Lugares.pontos.." pontos do mapa com chao")
for _,c in Lugares.chefes do local h=chao(c.onde) assert(h and math.abs(h)<1,"arena torta: "..c.nome) end print("ok","arenas planas no nivel zero")
for _,c in Lugares.cacas do local n,m=0,0 for a=0,350,10 do for r=.1,1,.15 do local h=chao(c.centro+V(math.cos(math.rad(a))*c.raio*r,0,math.sin(math.rad(a))*c.raio*r)) n+=1 if h and math.abs(h-c.centro.Y)<6 then m+=1 end end end assert(m/n>.9,c.nome.." torta "..m/n) end print("ok",#Lugares.cacas.." areas de caca com chao quase plano")
for _,c in Lugares.madeiras do local h=chao(c.onde) assert(h and math.abs(h-c.onde.Y)<3,"madeira no ar") end print("ok",#Lugares.madeiras.." madeiras raras no chao")
local h=chao(Lugares.treino) assert(h and math.abs(h-Lugares.treino.Y)<.6) print("ok","campo de treino no chao, celulas "..celulas)
''')
