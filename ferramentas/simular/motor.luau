-- Imitação mínima do Roblox: o bastante para rodar os efeitos e fotografar.
local _type=type
local function typeof(x) local t=_type(x) if t=="table" then return rawget(x,"_t") or "table" end return t end
local agora=0
local os={clock=function() return agora end}
local VM,V2M,CM,KM={},{},{},{}
local function V(x,y,z) return setmetatable({_t="Vector3",X=x or 0,Y=y or 0,Z=z or 0},VM) end
local vmet={Lerp=function(a,b,n) return a+(b-a)*n end,Dot=function(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end,Cross=function(a,b) return V(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end}
vmet.Angle=function(a,b) return math.acos(math.clamp(a:Dot(b)/(a.Magnitude*b.Magnitude),-1,1)) end
VM.__index=function(t,k) if k=="Magnitude" then return math.sqrt(t.X^2+t.Y^2+t.Z^2) elseif k=="Unit" then local m=math.sqrt(t.X^2+t.Y^2+t.Z^2) return V(t.X/m,t.Y/m,t.Z/m) end return vmet[k] end
VM.__add=function(a,b) return V(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end VM.__sub=function(a,b) return V(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end VM.__unm=function(a) return V(-a.X,-a.Y,-a.Z) end
VM.__mul=function(a,b) if _type(b)=="number" then return V(a.X*b,a.Y*b,a.Z*b) elseif _type(a)=="number" then return V(a*b.X,a*b.Y,a*b.Z) end return V(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
VM.__div=function(a,b) if _type(b)=="number" then return V(a.X/b,a.Y/b,a.Z/b) end return V(a.X/b.X,a.Y/b.Y,a.Z/b.Z) end VM.__eq=function(a,b) return a.X==b.X and a.Y==b.Y and a.Z==b.Z end
local Vector3={new=V,zero=V(),one=V(1,1,1),xAxis=V(1),yAxis=V(0,1),zAxis=V(0,0,1)}
local function V2(x,y) return setmetatable({_t="Vector2",X=x or 0,Y=y or 0},V2M) end
V2M.__mul=function(a,b) return V2(a.X*b,a.Y*b) end V2M.__add=function(a,b) return V2(a.X+b.X,a.Y+b.Y) end
local Vector2={new=V2,zero=V2(),one=V2(1,1)}
local function K(r,g,b) return setmetatable({_t="Color3",R=r or 0,G=g or 0,B=b or 0},KM) end
KM.__index={Lerp=function(a,b,n) return K(a.R+(b.R-a.R)*n,a.G+(b.G-a.G)*n,a.B+(b.B-a.B)*n) end} KM.__eq=function(a,b) return a.R==b.R and a.G==b.G and a.B==b.B end
local Color3={new=K,fromRGB=function(r,g,b) return K(r/255,g/255,b/255) end}
local CF
local function M(p,r) return setmetatable({_t="CFrame",p=p,r=r},CM) end
local ID={1,0,0,0,1,0,0,0,1}
local function rv(r,v) return V(r[1]*v.X+r[2]*v.Y+r[3]*v.Z,r[4]*v.X+r[5]*v.Y+r[6]*v.Z,r[7]*v.X+r[8]*v.Y+r[9]*v.Z) end
local function mm(a,b) local o={} for i=0,2 do for j=1,3 do o[i*3+j]=a[i*3+1]*b[j]+a[i*3+2]*b[3+j]+a[i*3+3]*b[6+j] end end return o end
local function tr(r) return {r[1],r[4],r[7],r[2],r[5],r[8],r[3],r[6],r[9]} end
local function eixos(x,y,z) return {x.X,y.X,z.X,x.Y,y.Y,z.Y,x.Z,y.Z,z.Z} end
local function olhar(p,d,cima) d=d.Unit local z=-d local x=(cima or V(0,1,0)):Cross(z) if x.Magnitude<1e-4 then x=V(1,0,0):Cross(z).Magnitude>1e-3 and V(0,0,1):Cross(z) or V(1,0,0) if x.Magnitude<1e-4 then x=V(1,0,0) end end x=x.Unit return M(p,eixos(x,z:Cross(x),z)) end
local cmet={Inverse=function(a) local t=tr(a.r) return M(-rv(t,a.p),t) end,VectorToWorldSpace=function(a,v) return rv(a.r,v) end,VectorToObjectSpace=function(a,v) return rv(tr(a.r),v) end,PointToObjectSpace=function(a,v) return rv(tr(a.r),v-a.p) end,PointToWorldSpace=function(a,v) return rv(a.r,v)+a.p end}
cmet.ToObjectSpace=function(a,b) return a:Inverse()*b end
cmet.Lerp=function(a,b,n) if n>=1 then return b end local x=V(a.r[1]+(b.r[1]-a.r[1])*n,a.r[4]+(b.r[4]-a.r[4])*n,a.r[7]+(b.r[7]-a.r[7])*n) local y=V(a.r[2]+(b.r[2]-a.r[2])*n,a.r[5]+(b.r[5]-a.r[5])*n,a.r[8]+(b.r[8]-a.r[8])*n) if x.Magnitude<1e-3 or y.Magnitude<1e-3 then return M(a.p:Lerp(b.p,n),b.r) end x=x.Unit local z=x:Cross(y) if z.Magnitude<1e-3 then return M(a.p:Lerp(b.p,n),b.r) end z=z.Unit return M(a.p:Lerp(b.p,n),eixos(x,z:Cross(x),z)) end
CM.__index=function(t,k) local r=rawget(t,"r") if k=="Position" then return t.p elseif k=="Rotation" then return M(V(),r) elseif k=="LookVector" then return V(-r[3],-r[6],-r[9]) elseif k=="RightVector" then return V(r[1],r[4],r[7]) elseif k=="UpVector" then return V(r[2],r[5],r[8]) elseif k=="X" or k=="Y" or k=="Z" then return t.p[k] end return cmet[k] end
CM.__mul=function(a,b) if b._t=="Vector3" then return rv(a.r,b)+a.p end return M(rv(a.r,b.p)+a.p,mm(a.r,b.r)) end CM.__add=function(a,b) return M(a.p+b,a.r) end CM.__sub=function(a,b) return M(a.p-b,a.r) end
local function ang(x,y,z) local a,b=math.cos(x),math.sin(x) local c,d=math.cos(y),math.sin(y) local e,f=math.cos(z),math.sin(z) return M(V(),mm(mm({1,0,0,0,a,-b,0,b,a},{c,0,d,0,1,0,-d,0,c}),{e,-f,0,f,e,0,0,0,1})) end
local CFrame={new=function(x,y,z,...) local n=select("#",...) if n==9 then return M(V(x,y,z),{...}) end if _type(x)=="table" then if y then return olhar(x,y-x) end return M(x,ID) end return M(V(x,y,z),ID) end,Angles=ang,identity=M(V(),ID),lookAlong=olhar,lookAt=function(a,b,c) return olhar(a,b-a,c) end,
 fromAxisAngle=function(u,a) u=u.Unit local c,s,t=math.cos(a),math.sin(a),1-math.cos(a) local x,y,z=u.X,u.Y,u.Z return M(V(),{t*x*x+c,t*x*y-s*z,t*x*z+s*y,t*x*y+s*z,t*y*y+c,t*y*z-s*x,t*x*z-s*y,t*y*z+s*x,t*z*z+c}) end}
local NumberRange={new=function(a,b) return {_t="NumberRange",Min=a,Max=b or a} end}
local NumberSequenceKeypoint={new=function(t,v) return {Time=t,Value=v} end} local ColorSequenceKeypoint={new=function(t,v) return {Time=t,Value=v} end}
local function seq(tipo) return function(a,b) if _type(a)=="table" and a[1] then return {_t=tipo,Keypoints=a} end return {_t=tipo,Keypoints={{Time=0,Value=a},{Time=1,Value=b or a}}} end end
local NumberSequence={new=seq("NumberSequence")} local ColorSequence={new=seq("ColorSequence")}
local function aval(s,t) local k=s.Keypoints for i=1,#k-1 do if t<=k[i+1].Time then local d=k[i+1].Time-k[i].Time local n=d>0 and (t-k[i].Time)/d or 1 local a,b=k[i].Value,k[i+1].Value if _type(a)=="number" then return a+(b-a)*n end return a:Lerp(b,n) end end return k[#k].Value end
local ES={} local Enum=setmetatable({},{__index=function(t,k) local g=setmetatable({},{__index=function(g,n) local v={_t="EnumItem",Name=n,Value=200} rawset(g,n,v) return v end}) rawset(t,k,g) return g end})
local semente=math.random math.randomseed(7)
local Random={new=function() return {NextNumber=function(_,a,b) a=a or 0 b=b or 1 return a+(b-a)*math.random() end,NextInteger=function(_,a,b) return math.random(a,b) end} end}
------------------------------------------------------------ agenda
local agenda={}
local function rodar(co,...) local ok,e=coroutine.resume(co,...) if not ok then error(tostring(e).."\n"..debug.traceback(co),0) end end
local function em(t,co,...) table.insert(agenda,{t=t,co=co,a={...},n=select("#",...)}) end
local task={spawn=function(f,...) local co=_type(f)=="thread" and f or coroutine.create(f) rodar(co,...) return co end,delay=function(t,f,...) em(agora+(t or 0),coroutine.create(f),...) end,defer=function(f,...) em(agora,coroutine.create(f),...) end,wait=function(t) em(agora+math.max(t or 0,1/60),coroutine.running(),t or 0) return coroutine.yield() end}
local function sinal() local s={l={}} function s:Connect(f) local c={Connected=true} function c:Disconnect() c.Connected=false s.l[c]=nil end s.l[c]=f return c end function s:Once(f) return s:Connect(f) end function s:Wait() return task.wait(0) end function s:Fire(...) local x={} for c,f in s.l do table.insert(x,f) end for _,f in x do local co=coroutine.create(f) rodar(co,...) end end return s end
------------------------------------------------------------ objetos
local PAI={Part="BasePart",MeshPart="BasePart",WedgePart="BasePart",PointLight="Light",Motor6D="JointInstance"}
local PADRAO={Part={Size=V(4,1,2),Transparency=0,Material=Enum.Material.Plastic,Shape=Enum.PartType.Block,Color=K(.6,.6,.6)},ParticleEmitter={Rate=20,Enabled=true,Lifetime=NumberRange.new(5,10),Speed=NumberRange.new(5),Size=NumberSequence.new(1),Transparency=NumberSequence.new(0),Color=ColorSequence.new(K(1,1,1)),Brightness=1,LightEmission=0,LightInfluence=1,ZOffset=0,Drag=0,Acceleration=V(),SpreadAngle=V2(),EmissionDirection=Enum.NormalId.Top,Rotation=NumberRange.new(0),RotSpeed=NumberRange.new(0),TimeScale=1,LockedToPart=false,Texture="",Orientation=Enum.ParticleOrientation.FacingCamera},Trail={Enabled=true,Lifetime=2,Color=ColorSequence.new(K(1,1,1)),Transparency=NumberSequence.new(.5),WidthScale=NumberSequence.new(1),LightEmission=0},PointLight={Enabled=true,Brightness=1,Range=8,Color=K(1,1,1)},Decal={Transparency=0,Color3=K(1,1,1),Texture=""},Highlight={Enabled=true,FillTransparency=.5,OutlineTransparency=0,FillColor=K(1,0,0),OutlineColor=K(1,1,1)},ColorCorrectionEffect={TintColor=K(1,1,1),Brightness=0,Contrast=0,Saturation=0}}
PADRAO.WedgePart=PADRAO.Part PADRAO.Beam={Enabled=true,Width0=1,Width1=1,CurveSize0=0,CurveSize1=0,Segments=10,Brightness=1,LightEmission=0,ZOffset=0,Texture="",TextureSpeed=1,TextureLength=1,FaceCamera=false,Transparency=NumberSequence.new(.5),Color=ColorSequence.new(K(1,1,1))}
PADRAO.Atmosphere={Density=.3,Haze=1}
local IM={} local met={} local emissores,trilhas,todos={}, {}, {}
local function novo(c) local o={_t="Instance",_c=c,_f={},_p={Name=c},_a={},_cf=false,_morto=false,_acum=0} if PADRAO[c]==PADRAO.Part or c=="Attachment" or c=="Terrain" then o._cf=CFrame.identity end if c=="ParticleEmitter" then o._acum=0 end setmetatable(o,IM) return o end
local function vivo(o) while o do if o._c=="DataModel" then return true end o=rawget(o,"_pai") end return false end
local function mundo(o) if o._c=="Attachment" then local p=rawget(o,"_pai") return p and p._cf and mundo(p)*o._cf or o._cf end return o._cf or CFrame.identity end
IM.__index=function(t,k) if met[k] then return met[k] end if k=="Parent" then return rawget(t,"_pai") elseif k=="ClassName" then return t._c end
 if t._cf then if k=="CFrame" then return t._cf elseif k=="Position" then return t._cf.p elseif k=="WorldPosition" then return mundo(t).p elseif k=="WorldCFrame" then return mundo(t) elseif k=="AssemblyLinearVelocity" then return t._p[k] or V() end end
 local v=t._p[k] if v~=nil then return v end local d=PADRAO[t._c] if d and d[k]~=nil then return d[k] end
 for _,x in t._f do if x._p.Name==k then return x end end if k=="PrimaryPart" then return nil end return nil end
IM.__newindex=function(t,k,v) if k=="Parent" then local a=rawget(t,"_pai") if a then local i=table.find(a._f,t) if i then table.remove(a._f,i) end end rawset(t,"_pai",v) if v then table.insert(v._f,t) end if t._c=="ParticleEmitter" then emissores[t]=true elseif t._c=="Trail" then trilhas[t]={} end
 elseif t._cf and k=="CFrame" then rawset(t,"_cf",v) elseif t._cf and k=="Position" then rawset(t,"_cf",M(v,t._cf.r)) elseif t._cf and k=="WorldCFrame" then local p=rawget(t,"_pai") rawset(t,"_cf",p and p._cf and mundo(p):Inverse()*v or v) elseif t._cf and k=="WorldPosition" then rawset(t,"_cf",M(mundo(rawget(t,"_pai")):PointToObjectSpace(v),t._cf.r)) else t._p[k]=v end end
IM.__eq=rawequal
function met.FindFirstChild(o,n,rec) for _,x in o._f do if x._p.Name==n then return x end end if rec then for _,x in o._f do local r=met.FindFirstChild(x,n,true) if r then return r end end end return nil end
function met.WaitForChild(o,n) local r=met.FindFirstChild(o,n) if not r then error("falta "..n.." em "..o._p.Name) end return r end
function met.IsA(o,c) return o._c==c or PAI[o._c]==c or c=="Instance" end
function met.FindFirstChildOfClass(o,c) for _,x in o._f do if x._c==c then return x end end return nil end
function met.FindFirstChildWhichIsA(o,c) for _,x in o._f do if x:IsA(c) then return x end end return nil end
function met.GetChildren(o) return table.clone(o._f) end
function met.GetDescendants(o) local r={} local function f(p) for _,x in p._f do table.insert(r,x) f(x) end end f(o) return r end
function met.IsDescendantOf(o,p) local x=rawget(o,"_pai") while x do if rawequal(x,p) then return true end x=rawget(x,"_pai") end return false end
function met.Destroy(o) for _,x in table.clone(o._f) do met.Destroy(x) end emissores[o]=nil o.Parent=nil rawset(o,"_morto",true) end
function met.ClearAllChildren(o) for _,x in table.clone(o._f) do met.Destroy(x) end end
function met.GetAttribute(o,k) return o._a[k] end function met.SetAttribute(o,k,v) o._a[k]=v end
function met.GetAttributeChangedSignal() return sinal() end function met.GetPropertyChangedSignal() return sinal() end
function met.Play() end function met.Stop() end
function met.Clone(o) local n=novo(o._c) for k,v in o._p do n._p[k]=v end for k,v in o._a do n._a[k]=v end if o._cf then rawset(n,"_cf",o._cf) end for _,x in o._f do met.Clone(x).Parent=n end return n end
local function partes(o) local r={} for _,x in met.GetDescendants(o) do if x:IsA("BasePart") then table.insert(r,x) end end return r end
function met.GetPivot(o) local p=o._p.PrimaryPart or met.FindFirstChild(o,"HumanoidRootPart") or (o._cf and o) or partes(o)[1] return p._cf end
function met.PivotTo(o,c) local d=c*met.GetPivot(o):Inverse() for _,x in partes(o) do rawset(x,"_cf",d*x._cf) end end
function met.ScaleTo(o,s) local a=o._p._esc or 1 local k=s/a o._p._esc=s local pv=met.GetPivot(o) for _,x in partes(o) do local l=pv:Inverse()*x._cf rawset(x,"_cf",pv*M(l.p*k,l.r)) x._p.Size=x.Size*k end end
local Instance={new=novo}
local particulas={}
local DIR={Top={0,1,0},Bottom={0,-1,0},Front={0,0,-1},Back={0,0,1},Right={1,0,0},Left={-1,0,0}}
local function entre(r) return r.Min+(r.Max-r.Min)*math.random() end
local function nascer(e) if #particulas>6000 then return end local pai=rawget(e,"_pai") if not pai then return end local c=mundo(pai) local d=DIR[e.EmissionDirection.Name] local s=e.SpreadAngle local base=d[2]~=0 and CFrame.identity or CFrame.identity
 local dl=V(d[1],d[2],d[3]) local ax,ay=math.rad(s.X)*(math.random()*2-1),math.rad(s.Y)*(math.random()*2-1) local r if d[2]~=0 then r=ang(ax,0,ay) elseif d[3]~=0 then r=ang(ax,ay,0) else r=ang(0,ax,ay) end
 local dir=r*dl local pos=V() if pai.Size and pai._c~="Attachment" and pai._c~="Terrain" then local z=pai.Size pos=V((math.random()-.5)*z.X,(math.random()-.5)*z.Y,(math.random()-.5)*z.Z) end
 local v=entre(e.Speed) local vida=entre(e.Lifetime) if vida<=0 then return end
 table.insert(particulas,{e=e,pai=pai,preso=e.LockedToPart,id=0,vida=vida,p=e.LockedToPart and pos or c*pos,v=e.LockedToPart and dir*v or c:VectorToWorldSpace(dir)*v,rot=entre(e.Rotation),gs=entre(e.RotSpeed),q=math.random(),sm=1}) end
local limpar={} function met.Clear(e) limpar[e]=true for i=#particulas,1,-1 do if particulas[i].e==e then table.remove(particulas,i) end end end
function met.Emit(e,n) for i=1,n or 16 do nascer(e) end end
------------------------------------------------------------ serviços
local tweens={}
local FAC={Linear=function(x) return x end,Quad=function(x) return x*x end,Quint=function(x) return x^5 end,Cubic=function(x) return x^3 end,Sine=function(x) return 1-math.cos(x*math.pi/2) end,Back=function(x) return x*x*(2.70158*x-1.70158) end,Exponential=function(x) return x==0 and 0 or 2^(10*(x-1)) end,Elastic=function(x) return x end,Bounce=function(x) return x end,Circular=function(x) return 1-math.sqrt(1-x*x) end}
local TweenInfo={new=function(t,s,d) return {t=t or 1,s=s and s.Name or "Quad",d=d and d.Name or "Out"} end}
local TweenService={Create=function(_,o,i,f) return {Play=function() if o._c=="TextLabel" or o._c=="BillboardGui" then return end local de={} for k in f do de[k]=o[k] if de[k]==nil then error("tween em "..o._c.."."..k) end if not tweens[o] then tweens[o]={} end tweens[o][k]={t0=agora,i=i,de=de[k],ate=f[k]} end end,Cancel=function() end,Completed=sinal()} end}
local RunService={RenderStepped=sinal(),Heartbeat=sinal(),PreSimulation=sinal(),Stepped=sinal(),BindToRenderStep=function(s,_,_,f) s.RenderStepped:Connect(f) end}
local Debris={AddItem=function(_,o,t) if _type(o)~="table" then error("Debris sem objeto") end em(agora+(t or 10),coroutine.create(function() if not rawget(o,"_morto") then met.Destroy(o) end end)) end}
local game=novo("DataModel") local workspace=novo("Workspace") workspace.Name="Workspace" workspace.Parent=game workspace._p.Terrain=novo("Terrain") workspace._p.Terrain.Parent=workspace
local cam=novo("Part") cam._p.Transparency=1 cam._p.FieldOfView=70 cam._p.ViewportSize=V2(1280,720) cam._c="Camera" workspace._p.CurrentCamera=cam
local wm={Raycast=function(_,o,d) if d.Y<0 and o.Y>0 and o.Y+d.Y<0 then local k=o.Y/-d.Y return {Position=o+d*k,Instance=workspace,Normal=V(0,1,0),Distance=d.Magnitude*k} end return nil end,BulkMoveTo=function(_,p,c) for i,x in p do rawset(x,"_cf",c[i]) end end,GetServerTimeNow=function() return agora end}
for k,f in wm do workspace._p[k]=f end
local RaycastParams={new=function() return {} end}
local Lighting=novo("Lighting") Lighting.Parent=game
local Players=novo("Players") Players.Parent=game Players._p.PlayerRemoving=sinal() Players._p.PlayerAdded=sinal()
local RS=novo("ReplicatedStorage") RS.Parent=game
local ContentProvider={PreloadAsync=function(_,l,f) f(l[1],TEXTURAS_IMPORTADAS and Enum.AssetFetchStatus.Success or Enum.AssetFetchStatus.Failure) end}
local SP=novo("StarterPlayer") SP._p.CharacterWalkSpeed=16
local UserInputService={PreferredInput=1,JumpRequest=sinal(),InputBegan=sinal(),InputEnded=sinal()}
game._p.GetService=function(_,n) return ({UserInputService=UserInputService,StarterPlayer=SP,TweenService=TweenService,RunService=RunService,Debris=Debris,Lighting=Lighting,Players=Players,ReplicatedStorage=RS,ContentProvider=ContentProvider})[n] end
local function pasta(n,p) local f=novo("Folder") f.Name=n f.Parent=p return f end
local Hz,Rem,Mods=pasta("Hazama",RS),pasta("Remotes",RS),pasta("Modelos",RS)
pasta("Config",Hz) pasta("Chao",Hz) pasta("TextosDoLivro",Hz)
for _,n in {"Conjurar","Esquivar","Efeito"} do pasta(n,Rem) end
local Cli=pasta("Cliente",game) for _,n in {"Efeitos","EfeitosFogo","EfeitosTrovao","EfeitosRaio","Malhas","EfeitosEletricos","EfeitosTenryu","AurasDosChefes","AnimarTenryu","Vfx","Varinha","Movimento","Poses","EfeitosChefes","EfeitosBichos","AnimarBichos"} do pasta(n,Cli) end
local script=pasta("Script",Cli)
UDim2={fromOffset=function(x,y) return {0,x,0,y} end,fromScale=function(x,y) return {x,0,y,0} end,new=function(...) return {...} end}
local MOD,feito={}, {} local function require(m) local n=m._p.Name if feito[n]==nil then feito[n]=MOD[n]() end return feito[n] end
local function print() end
------------------------------------------------------------ passo e foto
local function passo(dt)
 agora+=dt
 for k=1,60 do table.sort(agenda,function(a,b) return a.t<b.t end) local lote={} while agenda[1] and agenda[1].t<=agora do table.insert(lote,table.remove(agenda,1)) end if #lote==0 then break end for _,x in lote do rodar(x.co,table.unpack(x.a,1,x.n)) end end
 for o,l in tweens do for k,w in l do local x=math.clamp((agora-w.t0)/math.max(w.i.t,1e-4),0,1) local f=FAC[w.i.s] or FAC.Quad local n=w.i.d=="In" and f(x) or w.i.d=="Out" and 1-f(1-x) or (x<.5 and f(2*x)/2 or 1-f(2-2*x)/2) local v if _type(w.de)=="number" then v=w.de+(w.ate-w.de)*n elseif w.de._t=="CFrame" then v=x>=1 and w.ate or w.de:Lerp(w.ate,n) else v=w.de:Lerp(w.ate,n) end o[k]=v if x>=1 then l[k]=nil end end if next(l)==nil then tweens[o]=nil end end
 RunService.PreSimulation:Fire(dt) RunService.Heartbeat:Fire(dt) RunService.RenderStepped:Fire(dt)
 for e in emissores do if e.Enabled and e.Rate>0 and vivo(e) then e._acum+=e.Rate*dt while e._acum>=1 do e._acum-=1 nascer(e) end end end
 local j=1 for _,q in particulas do local e=q.e local d=dt*e.TimeScale q.id+=d if q.id<q.vida and not (rawget(e,"_morto")) and (not q.preso or not rawget(q.pai,"_morto")) then q.v=q.v*(0.5^(d*e.Drag))+e.Acceleration*d q.p=q.p+q.v*d q.rot+=q.gs*d particulas[j]=q j+=1 end end for i=#particulas,j,-1 do particulas[i]=nil end
 for t,h in trilhas do if rawget(t,"_morto") then trilhas[t]=nil else local a,b=t.Attachment0,t.Attachment1 if a and b and t.Enabled and vivo(t) then table.insert(h,1,{agora,mundo(a).p,mundo(b).p}) end while h[#h] and agora-h[#h][1]>t.Lifetime do table.remove(h) end end end
end
local f3=function(v) return string.format("%.3f,%.3f,%.3f",v.X,v.Y,v.Z) end local k3=function(v) return string.format("%.3f,%.3f,%.3f",v.R,v.G,v.B) end
local saida={}
local function foto()
 local o=saida local pintados={} for _,x in met.GetDescendants(workspace) do if x._c=="Highlight" and x.Enabled then local a=x._p.Adornee or rawget(x,"_pai") for _,q in partes(a) do pintados[q]=x end end end local tint=K(1,1,1) for _,x in Lighting._f do if x._c=="ColorCorrectionEffect" then tint=x.TintColor o[#o+1]="C|"..k3(tint).."|"..x.Brightness end end
 for _,x in met.GetDescendants(workspace) do if x:IsA("BasePart") then local w=x._cf local corr=x.Color if pintados[x] then corr=corr:Lerp(pintados[x].FillColor,1-pintados[x].FillTransparency) end local esc=x._f[1] and x:FindFirstChildOfClass("SpecialMesh") and "Elip" or x._c=="WedgePart" and "Wedge" or x.Shape.Name
   if x.Transparency<.98 then o[#o+1]=string.format("P|%s|%s|%s|%s|%s|%.3f|%s",esc,f3(x.Size),f3(w.p),table.concat(w.r,","),k3(corr),x.Transparency,x.Material.Name) end
   for _,dc in x._f do if dc._c=="Decal" and dc.Transparency<.98 then o[#o+1]=string.format("D|%s|%s|%s|%s|%.3f|%s",f3(x.Size),f3(w.p),table.concat(w.r,","),k3(dc.Color3),dc.Transparency,dc.Texture) end end
  elseif x._c=="PointLight" and x.Enabled and x.Brightness>.05 then o[#o+1]=string.format("L|%s|%s|%.2f|%.2f",f3(mundo(rawget(x,"_pai")).p),k3(x.Color),x.Range,x.Brightness)
  elseif x._c=="Beam" and x.Enabled and x.Attachment0 and x.Attachment1 then local A,B=mundo(x.Attachment0),mundo(x.Attachment1) local p0,p3=A.p,B.p local p1,p2=p0+A.RightVector*x.CurveSize0,p3-B.RightVector*x.CurveSize1 local n=x.Segments local ant,antl local cp=cam._cf.p
   if x.Width0+x.Width1>.02 and (p3-p0).Magnitude>.01 then for i=0,n do local t=i/n local u=1-t local q=p0*(u^3)+p1*(3*u*u*t)+p2*(3*u*t*t)+p3*(t^3) local tg=(p1-p0)*(u*u)+(p2-p1)*(2*u*t)+(p3-p2)*(t*t) if tg.Magnitude<1e-4 then tg=p3-p0 end local lado=tg:Cross(q-cp) lado=lado.Magnitude>1e-4 and lado.Unit or V(1) local w=(x.Width0+(x.Width1-x.Width0)*t)/2
    if ant then local tm=t-.5/n local a=aval(x.Transparency,tm) if a<.985 then o[#o+1]=string.format("B|%s|%s|%s|%s|%s|%.3f|%.2f|%.2f|%s|%.3f|%.3f|%.2f",f3(ant-antl),f3(ant+antl),f3(q-lado*w),f3(q+lado*w),k3(aval(x.Color,tm)),a,x.LightEmission,x.Brightness,x.Texture,(i-1)/n-agora*x.TextureSpeed,1/n,x.ZOffset) end end ant,antl=q,lado*w end end end end
 for _,q in particulas do local e=q.e local t=q.id/q.vida local a=aval(e.Transparency,t) if a<.98 then local c=q.preso and mundo(q.pai) or CFrame.identity local sq=e.Squash and aval(e.Squash,t) or 0
   o[#o+1]=string.format("Q|%s|%s|%.3f|%.3f|%s|%.2f|%.2f|%.2f|%.2f|%.1f|%s|%.2f|%s|%.3f",f3(c*q.p),f3(c:VectorToWorldSpace(q.v)),aval(e.Size,t),a,k3(aval(e.Color,t)),e.Brightness,e.LightEmission,e.LightInfluence,e.ZOffset,q.rot,e.Orientation.Name,sq,e.Texture,e.FlipbookLayout and t or -1) end end
 for t,h in trilhas do for i=1,#h-1 do local n=(agora-h[i][1])/t.Lifetime local a=aval(t.Transparency,n) if a<.98 then local w=aval(t.WidthScale,n) o[#o+1]=string.format("T|%s|%s|%s|%s|%s|%.3f|%.2f|%.2f",f3(h[i][2]),f3(h[i][3]),f3(h[i+1][2]),f3(h[i+1][3]),k3(aval(t.Color,n)),a,t.LightEmission,w) end end end
 o[#o+1]="F|"..string.format("%.2f",agora)
end
