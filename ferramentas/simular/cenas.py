"""Palco: mago em (0,0,0) olhando para -Z, boneco a 24 studs, chefe maior a 26."""
PALCO='''
local function montar(n,d,p) local o=novo(d.ClassName) o.Name=n for k,v in d.Properties or {} do if k=="Size" then o._p.Size=V(v[1],v[2],v[3]) elseif k=="CFrame" then local c=v.CFrame local q=c.orientation rawset(o,"_cf",M(V(c.position[1],c.position[2],c.position[3]),{q[1][1],q[1][2],q[1][3],q[2][1],q[2][2],q[2][3],q[3][1],q[3][2],q[3][3]})) elseif k=="Color" then o._p.Color=K(v[1],v[2],v[3]) elseif k=="Material" then o._p.Material=Enum.Material[v] elseif k=="Shape" then o._p.Shape=Enum.PartType[v] else o._p[k]=v end end o.Parent=p for _,c in d.Children or {} do montar(c.Name,c,o) end return o end
local function bloco(m,n,t,p,c) local x=novo("Part") x.Name=n x.Size=t rawset(x,"_cf",CFrame.new(p)) x.Color=c x.Material=Enum.Material.SmoothPlastic x.Parent=m return x end
local function boneco(n,p,cor) local m=novo("Model") m.Name=n local r=bloco(m,"HumanoidRootPart",V(2,2,1),p+V(0,3,0),cor) r.Transparency=1 bloco(m,"Torso",V(2,2,1),p+V(0,3,0),cor) bloco(m,"Head",V(1.2,1.2,1.2),p+V(0,4.6,0),K(.9,.78,.66)) bloco(m,"Left Arm",V(1,2,1),p+V(-1.5,3,0),cor) bloco(m,"Left Leg",V(1,2,1),p+V(-.5,1,0),K(.12,.12,.18)) bloco(m,"Right Leg",V(1,2,1),p+V(.5,1,0),K(.12,.12,.18)) local b=bloco(m,"Right Arm",V(1,2,1),p+V(1.5,3.3,-.8),cor) rawset(b,"_cf",CFrame.new(p+V(1.5,3.3,-.8))*CFrame.Angles(math.rad(75),0,0)) local h=novo("Humanoid") h._p.Health=100 h.Parent=m m.Parent=workspace return m end
-- Mago articulado: usa as mesmas poses do jogo.
local mago=novo("Model") mago.Name="Mago" mago.Parent=workspace
local TINTA=K(.17,.19,.3) local PELE=K(.9,.78,.66) local CALCA=K(.1,.1,.15)
bloco(mago,"HumanoidRootPart",V(2,2,1),V(0,3,0),PELE).Transparency=1
for _,x in {{"UpperTorso",V(1.9,1.5,1),TINTA},{"LowerTorso",V(1.8,.5,.95),CALCA},{"Head",V(1.2,1.2,1.2),PELE},{"RightUpperArm",V(.85,1.1,.85),TINTA},{"LeftUpperArm",V(.85,1.1,.85),TINTA},{"RightLowerArm",V(.75,.9,.75),TINTA},{"LeftLowerArm",V(.75,.9,.75),TINTA},{"RightHand",V(.6,.35,.6),PELE},{"LeftHand",V(.6,.35,.6),PELE},{"RightUpperLeg",V(.9,1.1,.9),CALCA},{"LeftUpperLeg",V(.9,1.1,.9),CALCA},{"RightLowerLeg",V(.8,1,.8),CALCA},{"LeftLowerLeg",V(.8,1,.8),CALCA},{"RightFoot",V(.85,.3,1.1),K(.05,.05,.07)},{"LeftFoot",V(.85,.3,1.1),K(.05,.05,.07)}} do bloco(mago,x[1],x[2],V(0,3,0),x[3]) end
do local h=novo("Humanoid") h._p.Health=100 h.Parent=mago end
local pau=bloco(workspace,"Pau",V(.2,.2,3.2),V(0,3,0),K(.42,.25,.16)) local pontaDoPau=V(0,3,-3)
local REPOUSO={rx=0,ry=0,rz=0,y=0,cx=0,cy=0,dx=.91,dy=0,dz=0,dc=.12,ex=.28,ey=0,ez=0,ec=.75,pd=-.1,pe=.15,jd=-.12,je=-.2,n=0}
local function vestir() local P=feito.Poses local v if P then v=P.atual(mago) end v=v or REPOUSO local A=CFrame.Angles local C=CFrame.new
 local R=mago:GetPivot()*C(0,v.y,0)*A(0,v.ry,0)*A(v.rx,0,v.rz) local function p(n,c) rawset(mago:FindFirstChild(n),"_cf",c) end
 p("LowerTorso",R*C(0,-.75,0)) local T=R*C(0,-.5,0)*A(v.cx,v.cy,0) p("UpperTorso",T*C(0,.75,0)) p("Head",T*C(0,1.5,0)*A(v.n,0,0)*C(0,.62,0))
 for _,l in {{"Right",1,A(v.dx,v.dy,v.dz),v.dc,v.pd,v.jd},{"Left",-1,A(v.ex,v.ey,v.ez),v.ec,v.pe,v.je}} do local n,s=l[1],l[2] local O=T*C(s*1.36,1.25,0)*l[3] p(n.."UpperArm",O*C(0,-.45,0)) local E=O*C(0,-1,0)*A(l[4],0,0) p(n.."LowerArm",E*C(0,-.4,0)) p(n.."Hand",E*C(0,-.98,0))
  local Q=R*C(s*.48,-.95,0)*A(l[5],0,0) p(n.."UpperLeg",Q*C(0,-.45,0)) local J=Q*C(0,-1,0)*A(l[6],0,0) p(n.."LowerLeg",J*C(0,-.45,0)) p(n.."Foot",J*C(0,-.95,-.1)) if s==1 then local m=(E*C(0,-1,0)) local dir=(E:VectorToWorldSpace(V(0,-1,0))+R.LookVector*.55).Unit rawset(pau,"_cf",CFrame.lookAlong(m.p+dir*1.2,dir)) pontaDoPau=m.p+dir*2.8 end end end
vestir() RunService.RenderStepped:Connect(function() if not feito.MOV then vestir() end end)
local alvo=boneco("Alvo",V(0,0,-24),K(.5,.3,.22)) local alvo2=boneco("Alvo2",V(9,0,-30),K(.5,.3,.22)) local alvo3=boneco("Alvo3",V(-9,0,-32),K(.5,.3,.22))
local chefe=novo("Model") chefe.Name="Koda" chefe._a={Chefe=true,Escala=1,Acao="Golpe"} do local r=bloco(chefe,"HumanoidRootPart",V(2,2,2),V(0,-90,0),K()) r.Transparency=1 for _,g in {"Corpo","Cabeca","Cauda","PernaFE","PernaFD","PernaTE","PernaTD"} do local s=novo("Model") s.Name=g s.Parent=chefe local q=bloco(s,"Pivo",V(.4,.4,.4),V(0,-90,0),K()) q.Transparency=1 end chefe.Parent=workspace end
local function porChefe(p) for _,x in partes(chefe) do rawset(x,"_cf",CFrame.new(p+V(0,4.6,0))) end rawset(chefe.Cabeca.Pivo,"_cf",CFrame.new(p+V(0,7,4))*CFrame.Angles(0,math.pi,0)) for _,x in {{V(5,5,8),V(0,4.6,0)},{V(3.6,3.4,3.4),V(0,7,5)}} do local b=bloco(chefe.Corpo,"Massa",x[1],p+x[2],K(.3,.28,.3)) end end
local function trazer(n,p,frente,at) local x=Mods:FindFirstChild(n):Clone() x.Name=n if n=="Tenryu" then local r=bloco(x,"HumanoidRootPart",V(2,2,2),p,K()) r.Transparency=1 end x.Parent=workspace local v=workspace:FindFirstChild("Koda") if v and v~=x and n=="Koda" then v.Name="Velho" end x._a=at or {} x._a.Chefe=true x._a.Escala=x._a.Escala or 1 if n~="Tenryu" then if x._a.Escala~=1 then x._p.PrimaryPart=x:FindFirstChild("HumanoidRootPart") x:ScaleTo(x._a.Escala) end x:PivotTo(CFrame.lookAlong(p+V(0,4.6*x._a.Escala,0),frente)) else rawset(x.HumanoidRootPart,"_cf",CFrame.lookAlong(p,frente)) end local ML=require(Cli:FindFirstChild("Malhas")) local vs=ML.vestir if ML.pronta(n) then for _,q in vs(x,n,workspace,x._a.Escala,true).partes do local g=x:FindFirstChild(string.match(q.Name,"^[^_]+")) if g then q.Parent=g end end if n=="Tenryu" then ML.vestir=function() return {partes={},escalar=function() end} end end end return x end
local function aurar(x) local u=require(Cli:FindFirstChild("AurasDosChefes")).vestir(x) RunService.RenderStepped:Connect(function(dt) u(os.clock(),dt,x._a.Acao or "Andando",x._a.Escala) end) end
local eu=novo("Player") eu.Name="Eu" eu._p.Character=mago eu._a={Magia="Fogo"} eu.Parent=Players Players._p.LocalPlayer=eu Players._p.GetPlayers=function() return {eu} end Players._p.GetPlayerFromCharacter=function(_,c) return rawequal(c,mago) and eu or nil end
MOD["Varinha"]=function() return {apontar=function() end,ponta=function() return pontaDoPau end} end
rawset(cam,"_cf",CFrame.lookAt(V(9,8,15),V(0,3,-12)))
'''
f='autor=eu,'
def tiro(tipo,forca,vel,ate='V(0,3,-23)',area=0,extra=''): return f'''T("Projetil",{{id=1,tipo="{tipo}",autor=eu,origem=V(1.2,3.6,-1.5),direcao=({ate}-V(1.2,3.6,-1.5)).Unit,velocidade={vel},alcance=130,forca={forca}}}) task.delay(({ate}-V(1.2,3.6,-1.5)).Magnitude/{vel},T,"Impacto",{{id=1,tipo="{tipo}",ponto={ate},direcao=V(0,0,-1),forca={forca},area={area},reforcado=false}})'''
CENAS={
'Centelha':dict(lua=tiro('Centelha',0,190),t=[.04,.08,.15,.25]),
'CentelhaForte':dict(lua=tiro('Centelha',1,190),t=[.04,.08,.15,.25]),
'BolaDeFogo':dict(lua=tiro('BolaDeFogo',1,135,area=13),t=[.08,.2,.27,.42,.9]),
'BolaPequena':dict(lua=tiro('BolaDeFogo',0,135,area=7),t=[.08,.19,.27,.42]),
'Correntes':dict(lua='porChefe(V(0,0,-14)) alvo:PivotTo(CFrame.new(-10,3,-8)) alvo2:PivotTo(CFrame.new(11,3,-6)) T("Correntes",{autor=eu,presos={chefe,alvo,alvo2},detonados={alvo2},raio=19,prende=2.2})',t=[.1,.2,.4,1.2,2.4],cam=((14,14,17),(0,2,-7))),
'Asas':dict(lua='mago._a.AsasAtivas=true T("Asas",{autor=eu,quem=mago,tempo=3.2}) local p0=mago:GetPivot() RunService.Heartbeat:Connect(function() local t=agora-zero mago:PivotTo(p0+V(0,math.min(14,t*40),0)) end)',t=[.08,.25,.6,1.4],cam=((9,8,20),(0,9,0))),
'Mergulho':dict(lua='mago:PivotTo(CFrame.new(0,17,0)) T("Mergulho",{autor=eu,quem=mago,ponto=V(0,0,-20),tempo=.3,raio=13}) local p0=mago:GetPivot() RunService.Heartbeat:Connect(function() local k=math.min(1,(agora-zero)/.3) mago:PivotTo(p0+V(0,-14*k,-20*k)) end) task.delay(.35,T,"Chegada",{ponto=V(0,2.6,-20),raio=13})',t=[.1,.25,.4,.55,1],cam=((16,12,14),(0,5,-14))),
'SolCaido':dict(lua='mago._a.PuxandoSol=true T("SolCaido",{autor=eu,ponto=V(0,0,-26),raio=18,espera=2.3,puxar=1.45})',t=[.5,1.4,2.15,2.36,2.6,3.2],cam=((18,13,32),(0,13,-20)),fov=75),
'Muro':dict(lua='T("Muro",{autor=eu,onde=CFrame.new(0,7.5,-18),tamanho=V(46,15,5),duracao=6})',t=[.12,.4,1.5,6.2],cam=((14,10,22),(0,6,-14)),fov=75),
'Redemoinhos':dict(lua='T("Redemoinhos",{id=9,autor=eu,origem=V(0,0,0),giro=0}) task.delay(1,T,"RedemoinhoCresce",{id=9,i=2})',t=[.15,.5,1,1.8,2.75],cam=((17,13,17),(0,5,-20)),fov=70),
'Rugido':dict(lua='porChefe(V(0,0,-26)) T("Rugido",{autor=eu,origem=V(0,3,0),direcao=V(0,0,-1),duracao=1.21})',t=[.25,.48,.7,1.3,1.75],cam=((26,14,10),(0,5,-14)),fov=75),
'RugidoFrente':dict(lua='T("Rugido",{autor=eu,origem=V(0,3,0),direcao=V(0,0,-1),duracao=1.21})',t=[.3,.48,.6,1.2],cam=((13,9,-24),(0,7,0)),fov=60),
'Fenix':dict(lua='mago._a.FenixAtiva=true T("Fenix",{autor=eu,quem=mago,duracao=4.5}) task.delay(1.6,function() mago._a.FenixAtiva=nil T("FenixEstoura",{ponto=V(0,3,0),raio=9}) end)',t=[.15,.5,1.3,1.66,1.85,2.3],cam=((9,8,19),(0,7,0))),
'Encarnacao':dict(lua='mago._a.EncarnadoDesde=0 T("Encarnacao",{autor=eu,quem=mago,duracao=12,passo=2,raio=9})',t=[.15,.32,.6,1.8,4.1,9],cam=((6,6,12),(0,4,0))),
'Faisca':dict(lua='T("Faisca",{autor=eu,ate=V(0,3,-23)})',t=[.03,.08,.16]),
'Cadeia':dict(lua='T("Cadeia",{autor=eu,ate=V(0,3,-24),pulo=0}) task.delay(.12,T,"Cadeia",{de=V(0,3,-24),ate=V(9,3,-30),pulo=1}) task.delay(.24,T,"Cadeia",{de=V(9,3,-30),ate=V(-9,3,-32),pulo=2})',t=[.04,.16,.28,.45]),
'Campo':dict(lua='T("Campo",{autor=eu,ponto=V(0,0,-24),raio=13,duracao=5.4}) task.delay(.6,T,"ChoqueNoCampo",{quem={alvo,alvo2}})',t=[.15,.64,2,5.6],cam=((14,12,10),(0,3,-22)),fov=65),
'Gaiola':dict(lua='T("Gaiola",{autor=eu,ponto=V(0,0,-24),raio=12,duracao=4.2}) task.delay(1.5,T,"ChoqueNaGrade",{quem=alvo,ponto=V(12,0,-24)})',t=[.2,1,1.54,4.35,4.5,4.65],cam=((16,13,10),(0,5,-22)),fov=68),
'Passo':dict(lua='T("Passo",{autor=eu,quem=mago,de=V(0,3,0),ate=V(0,3,-28),raio=8})',t=[.03,.09,.2,.4],cam=((22,12,6),(0,4,-14)),fov=70),
'Sentenca':dict(lua='T("Sentenca",{autor=eu,ponto=V(0,0,-26),raio=13,espera=1.5}) for i=1,4 do task.delay(1.5+.16*i,T,"Eco",{ponto=V(-9+4*i,0,-26+i)}) end',t=[.5,1.3,1.54,1.7,2.1,3],cam=((18,13,32),(0,13,-22)),fov=75),
'Descarga':dict(lua='T("Estatica",{quem=alvo,n=2}) task.delay(.5,T,"Descarga",{quem=alvo})',t=[.3,.54,.62,.8],cam=((6,6,-10),(0,3,-24)),fov=60),
}
CH='for _,p in partes(mago) do end porChefe(V(0,0,0)) mago:PivotTo(CFrame.new(0,3,60)) '
c1=((17,14,20),(0,3,-8))
CENAS.update({
'AvisoLinha':dict(lua=CH+'T("AvisoLinha",{origem=V(0,.2,-4),direcao=V(0,0,-1),distancia=40,largura=9,tempo=.85}) T("AvisoCirculo",{ponto=V(-22,.2,-20),raio=8,tempo=.85}) T("AvisoLeque",{origem=V(18,.2,-4),direcao=V(0,0,-1),alcance=15,angulo=95,tempo=.85})',t=[.2,.5,.8],cam=((14,24,24),(0,0,-16)),fov=68),
'Patada':dict(lua=CH+'T("Patada",{origem=V(0,.2,-3),direcao=V(0,0,-1),alcance=15,angulo=95,lado=1,forte=false}) task.delay(.5,T,"Patada",{origem=V(0,.2,-3),direcao=V(0,0,-1),alcance=15,angulo=95,lado=-1,forte=true})',t=[.06,.14,.24,.56,.66,.9],cam=c1),
'Sopro':dict(lua=CH+'rawset(chefe.HumanoidRootPart,"_cf",CFrame.new(0,4.6,0)) rawset(chefe.Cabeca.Pivo,"_cf",CFrame.new(0,7,-5)) T("Sopro",{duracao=1.8,alcance=40,angulo=44})',t=[.2,.6,1.4,2.1],cam=((24,13,8),(0,4,-16))),
'Garras':dict(lua=CH+'T("Garras",{origem=V(0,.2,-3),linhas={V(0,0,-1),V(-.42,0,-.9),V(.42,0,-.9)},velocidade=75,alcance=45,largura=5})',t=[.08,.25,.45,.7],cam=((15,12,-28),(0,2,-10)),fov=70),
'Poca':dict(lua='T("Poca",{ponto=V(0,.2,-12),raio=6,vida=2})',t=[.15,.8,1.8,2.3],cam=((9,10,4),(0,1,-12))),
'Pancada':dict(lua=CH+'T("Pancada",{ponto=V(0,.2,-10),raio=12}) task.delay(1.6,T,"Pancada",{ponto=V(0,.2,-10),raio=13,tema="ferro"})',t=[.05,.2,.5,1.65,1.8,2.1],cam=((20,15,22),(0,4,-10))),
'Transformar':dict(lua=CH+'T("Transformar",{ponto=V(0,4,0)}) ',t=[.3,.8,1.1,1.25,1.6],cam=((22,15,28),(0,8,0))),
'Orbes':dict(lua=CH+'T("Orbes",{origem=V(0,3,0),giro=0,quantidade=12,velocidade=30,vida=1.2})',t=[.1,.4,.8,1.25],cam=((22,18,26),(0,2,0)),fov=80),
'Exposto':dict(lua=CH+'local k=bloco(chefe.Corpo,"Coracao",V(2,2,2),V(0,4,-5),K(1,.5,.2)) T("Exposto",{chefe=chefe,tempo=4})',t=[.1,.5,2],cam=((14,9,-18),(0,4,-4))),
'OndaDeChoque':dict(lua=CH+'T("OndaDeChoque",{ponto=V(0,.2,0),velocidade=36,alcance=30})',t=[.1,.35,.65,.75],cam=((22,18,30),(0,1,0)),fov=80),
'FerroCaindo':dict(lua='T("FerroCaindo",{ponto=V(0,.2,-14),raio=7,tempo=1.1}) T("AvisoCirculo",{ponto=V(0,.2,-14),raio=7,tempo=1.1})',t=[.8,1,1.15,1.35],cam=((16,11,12),(0,8,-14))),
'Fissura':dict(lua=CH+'T("Fissura",{origem=V(0,.2,-3),linhas={V(0,0,-1),V(-.5,0,-.86),V(.5,0,-.86)},velocidade=62,alcance=50,largura=6})',t=[.15,.4,.75,1.2],cam=((18,16,16),(0,2,-20)),fov=70),
'Cabecada':dict(lua=CH+'T("Cabecada",{ponto=V(0,.2,-14),raio=8.5}) T("Brasas",{ponto=V(14,.2,-8),raio=5,vida=2})',t=[.06,.2,.45,1.5],cam=c1),
'LancaDeGelo':dict(lua='T("LancaDeGelo",{de=V(-6,16,-30),ate=V(0,.2,-8),tempo=.6,raio=4})',t=[.2,.45,.66,.85,1.2],cam=((10,7,6),(-2,5,-14))),
'Geada':dict(lua='T("Geada",{ponto=V(0,.2,-12),raio=8}) task.delay(.5,T,"Congelado",{quem=alvo,tempo=2})',t=[.08,.2,.6,1.4,1.9],cam=((12,9,6),(0,2,-14))),
'RastroLunar':dict(lua=CH+'rawset(chefe.HumanoidRootPart,"_cf",CFrame.new(0,4.6,0)) T("RastroLunar",{chefe=chefe,tempo=.5})',t=[.08,.2,.4,.7],cam=c1),
'Luar':dict(lua=CH+'T("Luar",{ponto=V(0,.2,0),raios=4,inicio=.4,giro=.62,aviso=.6,duracao=2,alcance=40,largura=2.4})',t=[.4,.7,1.4,2.75],cam=((20,18,28),(0,2,0)),fov=80),
'Vitoria':dict(lua='T("Vitoria",{ponto=V(0,3,-12)})',t=[.3,.9,1.8],cam=((14,10,24),(0,10,-12)),fov=75),
})

for n,ts in dict(Arremesso=[0,.1,.45],Puxar=[.02,.12,.5],Abrir=[0,.08,.2],Mergulho=[.1,.28,.4],Erguer=[.05,.2,.45],Girar=[.05,.12,.25],Rugir=[.4,.6,1.2],Abracar=[0,.2,.6],Estourar=[0,.08,.3],Encarnar=[.2,.3,.6],Estocada=[0,.08,.3],Cravar=[0,.1,.4],Fechar=[0,.15,.4],Corte=[0,.1,.3],Invocar=[.3,1.2,1.6]).items():
    CENAS['Pose'+n]=dict(lua=f'require(Cli:FindFirstChild("Poses")).tocar(mago,"{n}")',t=ts,cam=((5,4.5,-6.5),(0,2.6,0)),fov=48)
c2=((13,10,16),(0,4,-14))
CENAS.update({
'Furia':dict(lua='mago._a.FuriaAtiva=true T("Furia",{autor=eu,quem=mago,duracao=10})',t=[.15,.3,.45,1.4,3],cam=((6,5.5,-10),(0,3.2,0)),fov=55),
'Nuvem':dict(lua='T("Nuvem",{autor=eu,ponto=V(0,0,-24),raio=14,duracao=7}) for i=0,6 do task.delay(.5+i*.65,T,"RaioDaNuvem",{ponto=V(i%2*9-0,0,-24-i%2*6)}) end',t=[.25,.55,1.2,2.52,7.6],cam=((18,12,26),(0,11,-22)),fov=75),
'Flecha':dict(lua='T("Flecha",{autor=eu,origem=V(1.2,3.6,-1.5),direcoes={V(0,0,-1)},distancias={90},velocidade=210,forca=0})',t=[.03,.08,.16,.45],cam=c2),
'FlechaCheia':dict(lua='T("Flecha",{autor=eu,origem=V(1.2,3.6,-1.5),direcoes={V(-.122,0,-.993),V(0,0,-1),V(.122,0,-.993)},distancias={60,60,60},velocidade=210,forca=1})',t=[.03,.08,.15,.32],cam=c2),
'Perseguidor':dict(lua='T("Perseguidor",{id=5,autor=eu,origem=V(1.2,3.6,-1.5),direcao=V(.8,.2,-.6).Unit,quem=alvo,velocidade=62,curva=6.5,vida=4}) task.delay(.46,T,"PerseguidorFim",{id=5,ponto=V(0,3,-24),quem=alvo,tempo=1.4})',t=[.1,.25,.4,.5,.9],cam=c2),
'Lancas':dict(lua='mago._a.Lancas=4 T("Lancas",{autor=eu,quem=mago,quantas=4,tempo=12}) task.delay(.8,T,"LancaVoa",{id=3,autor=eu,quem=mago,qual=4,origem=V(1.2,3.6,-1.5),direcao=V(0,0,-1),velocidade=175,alcance=130}) task.delay(.93,T,"LancaBate",{id=3,ponto=V(0,3,-23),direcao=V(0,0,-1),raio=4.5})',t=[.15,.5,.84,.9,.97,1.1],cam=((5,6.5,12),(0,3.8,-6))),
'Aneis':dict(lua='T("Aneis",{autor=eu,quem=alvo,duracao=2.4,preso=2.4})',t=[.08,.2,.8,2,2.46],cam=((7,6,-12),(0,3,-24)),fov=55),
'Teia':dict(lua='T("Teia",{autor=eu,ponto=V(0,0,-26),raio=12,cai=.35,duracao=2}) task.delay(.35,T,"TeiaPrende",{quem={alvo,alvo2,alvo3},ponto=V(0,0,-26),duracao=2})',t=[.12,.28,.4,1.2,2.2],cam=((14,12,6),(0,3,-24)),fov=65),
'Ruptura':dict(lua='local fs={} for i=1,7 do local a=i*.8976 local p={V(0,0,-26)} local q=p[1] for k=1,5 do a+=math.random()*.84-.42 q+=V(math.cos(a),0,math.sin(a))*5.2 p[k+1]=q end fs[i]=p end T("Ruptura",{autor=eu,ponto=V(0,0,-26),raio=11,espera=.7,fendas=fs,largura=2.2,duracao=4}) task.delay(2,T,"Tropeco",{quem=alvo2,ponto=V(9,0,-30)}) task.delay(2,function() alvo2:PivotTo(alvo2:GetPivot()*CFrame.new(0,-2.2,0)*CFrame.Angles(math.rad(86),0,0)) end)',t=[.45,.74,.9,1.4,2.08,3.4],cam=((18,18,12),(0,3,-24)),fov=72),
})
for n,ts in dict(Flechada=[0.02,.08,.3],Rede=[.04,.18,.35]).items():
    CENAS['Pose'+n]=dict(lua=f'require(Cli:FindFirstChild("Poses")).tocar(mago,"{n}")',t=ts,cam=((5,4.5,-6.5),(0,2.6,0)),fov=48)

L2='{Lutando=true,Fase=2,Acao="Andando"%s}'
L1='{Lutando=true,Fase=1,Acao="Andando"%s}'
SAI='alvo:Destroy() alvo2:Destroy() alvo3:Destroy() mago:PivotTo(CFrame.new(0,3,60)) '
for n,q,a in(('Koda',4.6,1.55),('Iron',4.6,1.2),('Kira',4.6,1.3)):
    CENAS['Aura'+n]=dict(m=(n,),lua=SAI+f'local x=trazer("{n}",V(0,0,0),V(-.35,0,-1).Unit,{L1%""}) aurar(x) task.delay(1,function() x._a.Acao="Uivo" end)',t=[.9,1.45],cam=((-15,9,-24),(0,6.5,0)),fov=48)
    CENAS['Fase2'+n]=dict(m=(n,),lua=SAI+f'local x=trazer("{n}",V(0,0,0),V(-.35,0,-1).Unit,{L2%f",Escala={a}"}) aurar(x) task.delay(2,function() x._a.Acao="Investida" local p0=x:GetPivot() RunService.Heartbeat:Connect(function(dt) x:PivotTo(x:GetPivot()+x:GetPivot().LookVector*46*dt) end) end)',t=[1.9,2.3],cam=((-26,11,-24),(0,7,-7)),fov=58)
TD=SAI+'alvo=boneco("Heroi",V(4,0,%s),K(.2,.3,.6)) local dr=trazer("Tenryu",V(%s),V(%s).Unit,%s) local sold={} for _,g in dr:GetChildren() do local pv=g:FindFirstChild("Pivo") if pv then local i=pv.CFrame:Inverse() for _,q in g:GetChildren() do if q~=pv and q:IsA("BasePart") then table.insert(sold,{q,pv,i*q.CFrame}) end end end end feito.AT=MOD.AnimarTenryu() RunService.RenderStepped:Connect(function() for _,x in sold do rawset(x[1],"_cf",x[2].CFrame*x[3]) end end) local R=dr.HumanoidRootPart local function ir(c) rawset(R,"_cf",c) end '
def ten(corpo,t,cam,fov=70,pos='0,17,-30',fr='0,-.25,1',fase=L1%'',h='2'): return dict(m=('Tenryu',),lua=TD%(h,pos,fr,fase)+corpo,t=t,cam=cam,fov=fov)
cT=((-34,24,44),(0,11,-14))
CENAS.update({
'TenryuVoo':ten('local a=0 RunService.Heartbeat:Connect(function(dt) a+=dt*1.1 ir(CFrame.lookAlong(V(math.cos(a)*26,17+math.sin(a*2)*5,math.sin(a)*26-14),V(-math.sin(a),math.cos(a*2)*.35,math.cos(a)))) end)',[2,4.5],((-44,30,46),(0,14,-14)),fase=L2%''),
'TenryuRuge':ten('dr._a.Acao="Rugir" T("DragaoRuge",{forte=true})',[.35,.7,1.1],((-13,12,14),(0,15,-22))),
'TenryuChamado':ten('T("DragaoChamado",{ponto=V(0,5.5,0)})',[.3,.7,1.6,3.1],((-20,12,36),(0,16,0)),pos='0,70,-90'),
'TenryuSopro':ten('T("AvisoLeque",{origem=V(0,.2,-30),direcao=V(0,0,1),alcance=78,angulo=86,tempo=1.1}) T("DragaoInspira",{tempo=1.1}) dr._a.Acao="Inspirar" task.delay(1.1,function() dr._a.Acao="Sopro" T("DragaoSopro",{duracao=2.6,alcance=78}) end) RunService.Heartbeat:Connect(function() local t=math.clamp((agora-zero-1.1)/2.6,0,1) local a=.75*(1-2*t) local alv=V(math.sin(a)*42,0,-30+math.cos(a)*42) ir(CFrame.lookAt(V(0,17,-30),alv)) end)',[.8,1.4,2.2,3.2],cT),
'TenryuRasante':ten('T("AvisoLinha",{origem=V(0,.2,-50),direcao=V(0,0,1),distancia=100,largura=14,tempo=1}) task.delay(1,function() dr._a.Acao="Rasante" T("DragaoRasante",{tempo=1.6}) end) RunService.Heartbeat:Connect(function() local t=agora-zero-1 if t>0 then local z=-66+t*92 local y=t<.35 and 15-t/.35*10 or t<1.1 and 5 or 5+(t-1.1)*30 ir(CFrame.lookAlong(V(0,y,z),V(0,t<.35 and -.5 or t<1.1 and 0 or .5,1).Unit)) end end)',[.8,1.55,1.9,2.2],((-32,17,34),(0,6,-4)),pos='0,15,-66',fr='0,-.2,1'),
'TenryuMeteoro':ten('for i=1,5 do local q=V(-24+i*8,.2,-14+(i%2)*14) task.delay(i*.12,function() T("AvisoCirculo",{ponto=q,raio=7,tempo=1.15}) T("DragaoMeteoro",{ponto=q,raio=7,tempo=1.15}) end) end',[1,1.35,1.6,2],((-30,26,46),(0,8,-8)),pos='20,30,-50',fr='-1,0,0'),
'TenryuCerco':ten('T("DragaoCerco",{ponto=V(0,.2,-8),de=48,ate=16,tempo=3.6}) task.delay(3.6,T,"AvisoCirculo",{ponto=V(0,.2,-8),raio=18,tempo=1}) task.delay(4.6,T,"DragaoExplode",{ponto=V(0,.2,-8),raio=18})',[1.2,3.2,4.4,4.75,5],((-32,36,50),(0,4,-8)),pos='-30,17,-50',fr='1,0,.2'),
'TenryuChifres':ten('dr._a.Acao="Rugir" T("DragaoChifres",{tempo=3}) for i=0,5 do local q=V(-10+i*5,.2,4-(i%2)*6) task.delay(.4+i*.34,T,"AvisoCirculo",{ponto=q,raio=5,tempo=.62}) task.delay(1.02+i*.34,T,"DragaoRaio",{ponto=q,raio=5}) end',[.5,1.08,1.76],cT),
'TenryuRelogio':ten('T("DragaoRelogio",{ponto=V(0,.2,-8),inicio=.6,ponteiros={{giro=.95,tamanho=49},{giro=-.42,tamanho=33}},aviso=1.3,duracao=5,largura=2.8})',[.9,1.8,4],((-34,46,48),(0,0,-8)),pos='-30,24,-50',fr='1,0,.2',fase=L2%''),
'TenryuDesperta':ten('dr._a.Acao="Rugir" T("DragaoDesperta",{ponto=V(0,.2,-20)})',[.7,1.15,1.5,2.4],((-36,18,46),(0,20,-22)),pos='0,27,-20',fr='0,.25,1',fase=L2%''),
'TenryuCansado':ten('dr._a.Acao="Cansado" T("DragaoPousa",{ponto=V(0,.2,-20)})',[.2,1.6],((-16,10,14),(0,5,-18)),pos='0,5,-20',fr='0,-.05,1'),
})

CENAS.update({
'Raspar':dict(m=('Iron',),lua=SAI+f'local x=trazer("Iron",V(0,0,0),V(-1,0,-.3).Unit,{L1%""}) aurar(x) x._a.Acao="Preparar" T("Raspar",{{chefe=x,tempo=1.1}})',t=[.3,.75,1],cam=((-8,8,-20),(0,4,0)),fov=56),
'Tremor':dict(m=('Iron',),lua=SAI+f'local x=trazer("Iron",V(0,0,0),V(-.4,0,-1).Unit,{L1%""}) aurar(x) T("Tremor",{{ponto=V(0,.2,0),forca=1}})',t=[.12,.35],cam=((-18,12,-26),(0,4,0)),fov=56),
'Nevoa':dict(m=('Koda',),lua=SAI+f'local x=trazer("Koda",V(0,0,0),V(-.4,0,-1).Unit,{L1%""}) aurar(x) T("Nevoa",{{ponto=V(0,.2,0),raio=30,tempo=4}})',t=[.3,2.2],cam=((-22,10,-34),(0,5,0)),fov=60),
'Lanterna':dict(lua=SAI+'local ar=Instance.new("Model") ar.Name="Arena" ar.Parent=workspace local l=Instance.new("Model") l.Name="Lanterna1" l.Parent=ar bloco(l,"Poste",V(1.2,8,1.2),V(0,4,0),K(.3,.3,.33)) bloco(l,"Luz",V(1.6,1.6,1.6),V(0,8.6,0),K(1,.7,.4)) T("Lanterna",{numero=1,tempo=1.2})',t=[.15,.6,1],cam=((-10,8,-18),(0,9,0)),fov=58),
'Espelhos':dict(m=('Kira','KiraReflexo'),lua=SAI+f'local x=trazer("Kira",V(0,0,8),V(0,0,-1),{L1%""}) aurar(x) local rs={{}} local pr=Instance.new("Folder") pr.Name="Reflexos" pr.Parent=workspace for i=1,2 do local r=Instance.new("Model") r.Parent=pr local b=bloco(r,"C",V(1,1,1),V(i==1 and -19 or 19,4.6,4),K()) b.Transparency=1 rs[i]=r end T("Espelhos",{{reflexos=rs,chefe=x,tempo=5,escala=1}})',t=[.15,.45,1.8],cam=((0,12,-34),(0,6,6)),fov=62),
})

CENAS['Brasa']=dict(lua='T("ChaoEmBrasa",{ponto=V(0,0,-8),raio=7,duracao=2.5})',t=[.5,1.6],cam=((9,8,10),(0,1,-8)),fov=50)

CENAS['Nuvem']=dict(lua='T("Nuvem",{autor=eu,ponto=V(0,0,-34),raio=30,duracao=5,fecha=1.1}) for i=0,13 do task.delay(1.1+i*.34,T,"RaioDaNuvem",{ponto=V(math.cos(i*2.4)*(6+i*1.6),0,-34+math.sin(i*2.4)*(6+i*1.6)),raio=6}) end task.delay(6.1,T,"NuvemFim",{ponto=V(0,0,-34),raio=30})',t=[.35,1.0,1.85,3.2,6.5,6.7],cam=((22,14,34),(0,16,-30)),fov=80)
CENAS['Lancas']=dict(lua='mago._a.Lancas=4 T("Lancas",{autor=eu,quem=mago,quantas=4,tempo=12}) for k=1,2 do task.delay(.6+k*.25,T,"LancaVoa",{id=k,autor=eu,quem=mago,qual=5-k,origem=V(1.2,3.6,-1.5),direcao=V(0,0,-1),velocidade=190,alcance=130}) task.delay(.72+k*.25,T,"LancaBate",{id=k,ponto=V(k*1.4-2,3,-23),direcao=V(0,0,-1),raio=5}) end',t=[.2,.55,.92,1.0,1.5,2.12],cam=((7,7.5,13),(0,3.8,-7)),fov=62)
CENAS['Fio']=dict(lua='T("FioPonta",{autor=eu,quem=mago,ponto=V(-14,0,-20),tempo=6}) task.delay(.8,T,"FioLiga",{autor=eu,a=V(-14,0,-20),b=V(16,0,-20),duracao=8}) task.delay(1.6,T,"FioChoque",{a=V(-14,0,-20),b=V(16,0,-20),quem=alvo})',t=[.1,.5,.9,1.4,1.65],cam=((10,9,12),(0,2.5,-16)),fov=66)
CENAS['Polo']=dict(lua='T("Polaridade",{autor=eu,quem=mago,ponto=V(0,3,0),raio=17,puxa=false}) task.delay(1.2,T,"Polaridade",{autor=eu,quem=mago,ponto=V(0,3,0),raio=17,puxa=true})',t=[.12,.3,1.32,1.5,1.62],cam=((22,18,24),(0,2,-2)),fov=60)
CENAS['Sobre']=dict(lua='mago._a.Sobrecarregado=true T("Sobrecarga",{autor=eu,quem=mago,duracao=6,dor=3}) task.delay(1.2,function() mago._a.Sobrecarregado=nil T("SobrecargaGolpe",{quem=alvo}) end)',t=[.08,.4,1.0,1.28,1.5],cam=((8,7,12),(0,3.5,-7)),fov=62)
CENAS['Orbes']=dict(lua='mago._a.OrbesVez=1 T("OrbesEletricas",{autor=eu,quem=mago,vez=1,duracao=10,quantos=4,raio=6,giro=3.4}) task.delay(1,T,"OrbeChoque",{quem=mago,alvo=alvo})',t=[.15,.6,1.06,1.7],cam=((10,10,14),(0,2.6,0)),fov=56)

# Movimento de verdade: cria juntas falsas e deixa o módulo Movimento mexer nelas.
MOV='feito.MOV=true alvo:Destroy() alvo2:Destroy() alvo3:Destroy() local J={} for _,n in {"Root","Waist","Neck","RightHip","LeftHip","RightKnee","LeftKnee","RightAnkle","LeftAnkle","RightShoulder","RightElbow","LeftShoulder","LeftElbow"} do local j=novo("Motor6D") j._p.C0=CFrame.identity j._p.Transform=CFrame.identity j.Name=n j.Parent=mago J[n]=j end mago:FindFirstChildOfClass("Humanoid")._p.HipHeight=2 local HU=mago:FindFirstChildOfClass("Humanoid") HU._p.MoveDirection=V() HU._p.FloorMaterial=Enum.Material.Grass mago:FindFirstChildOfClass("Humanoid")._p.RigType=Enum.HumanoidRigType.R15 local M=require(Cli:FindFirstChild("Movimento")) M.iniciar() eu._p.Character=mago Players._p.GetPlayers=function() return {eu} end Players._p.GetPlayerFromCharacter=function() return eu end cam._cf=CFrame.new(0,5,10) local RZ=mago.HumanoidRootPart local andado=V() local function veste() local C,A=CFrame.new,CFrame.Angles local R=RZ.CFrame*C(0,-1,0)*J.Root.Transform*C(0,1,0) local function p(n,c) rawset(mago:FindFirstChild(n),"_cf",c) end p("LowerTorso",R*C(0,-.75,0)) local T=R*C(0,-.5,0)*J.Waist.Transform p("UpperTorso",T*C(0,.75,0)) p("Head",T*C(0,1.5,0)*J.Neck.Transform*C(0,.62,0)) for _,l in {{"Right",1},{"Left",-1}} do local n,s=l[1],l[2] local O=T*C(s*1.36,1.25,0)*(s==1 and A(math.rad(52),0,0) or C())*J[n.."Shoulder"].Transform p(n.."UpperArm",O*C(0,-.45,0)) local E=O*C(0,-1,0)*J[n.."Elbow"].Transform p(n.."LowerArm",E*C(0,-.4,0)) p(n.."Hand",E*C(0,-.98,0)) local Q=R*C(s*.48,-.95,0)*J[n.."Hip"].Transform p(n.."UpperLeg",Q*C(0,-.45,0)) local K2=Q*C(0,-1,0)*J[n.."Knee"].Transform p(n.."LowerLeg",K2*C(0,-.45,0)) p(n.."Foot",K2*C(0,-.95,-.1)) if s==1 then local m=E*C(0,-1,0) local dir=(R.LookVector*.55+V(0,.6,0)).Unit rawset(pau,"_cf",CFrame.lookAlong(m.p+dir*1.2,dir)) end end end RunService.RenderStepped:Connect(veste) local function anda(v) RZ._p.AssemblyLinearVelocity=v end '
def mv(corpo,t,cam=((7,3.4,-3.2),(0,2.7,0)),fov=44): return dict(lua=MOV+corpo,t=t,cam=cam,fov=fov)
CENAS.update({
'MovParado':mv('anda(V())',[1.]),
'MovAndar':mv('anda(V(0,0,-19))',[1.0,1.1,1.2,1.3,1.4,1.5]),
'MovCorrer':mv('anda(V(0,0,-32))',[1.0,1.07,1.14,1.21,1.28,1.35]),
'MovPulo':mv('anda(V(0,20,-20)) task.delay(.4,function() anda(V(0,-20,-20)) end) rawset(RZ,"_cf",CFrame.new(0,9,0))',[.35,.8],((7,9.4,-3.2),(0,8.7,0))),
})
for n,d in(('Frente','V(0,0,-1)'),('Lado','V(1,0,0)'),('Tras','V(0,0,1)')):
    CENAS['Esq'+n]=mv(f'anda({d}*40) task.delay(.5,function() M.esquivaDeOutro({{autor=1,quem=mago,giro=math.atan2(-({d}).X,-({d}).Z)}}) end)',[.56,.63,.70,.78,.86,.95])
CENAS['PosePuxarSol']=dict(lua='require(Cli:FindFirstChild("Poses")).tocar(mago,"PuxarSol")',t=[.1,.36,.72,.95,1.26,1.46,1.85,2.25],cam=((6,4.5,-6.5),(0,3.2,0)),fov=56)
