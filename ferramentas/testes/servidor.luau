-- Servidor de mentira para os testes de regra. Entra logo depois de simular/motor.luau:
-- jogadores, eventos gravados e consultas de espaço (raios, esferas e caixas) sobre as peças.
agora=100
local eventos:any,avisos:any={}, {}
local passos=0
local function certo(n,c) if not c then error("FALHOU "..n,0) end MOSTRA("ok "..n) end
local function ok(n,a,b) if type(a)~="number" or math.abs(a-b)>1e-4 then error(`FALHOU {n}: esperado {b}, veio {a}`,0) end MOSTRA("ok "..n) end
local function andar(t,cada) local fim=agora+t-1e-6 while agora<fim do passo(1/60) passos+=1 if cada then cada() end end end
local function quantos(n,filtro) local c=0 for _,e in eventos do if e.n==n and (not filtro or filtro(e.d)) then c+=1 end end return c end
local function ultimo(n) for i=#eventos,1,-1 do if eventos[i].n==n then return eventos[i].d end end return nil end
local Srv=pasta("Servidor",game)
local novoJogador,novoInimigo,parede,matar,sairDoJogo
RunService.Heartbeat.Wait=function() task.wait(1/60) return 1/60 end
task.cancel=function(co) for i=#agenda,1,-1 do if agenda[i].co==co then table.remove(agenda,i) end end end
do
	-- atributos e propriedades que avisam quando mudam
	local sinais=setmetatable({},{__mode="k"})
	local function sinalDe(o,k) sinais[o]=sinais[o] or {} sinais[o][k]=sinais[o][k] or sinal() return sinais[o][k] end
	function met.GetAttributeChangedSignal(o,k) return sinalDe(o,"@"..k) end
	function met.SetAttribute(o,k,v) local a=o._a[k] o._a[k]=v if a~=v and sinais[o] and sinais[o]["@"..k] then sinais[o]["@"..k]:Fire() end end
	function met.GetAttributes(o) return table.clone(o._a) end
	function met.FindFirstAncestorOfClass(o,c) local p=o.Parent while p do if p.ClassName==c then return p end p=p.Parent end return nil end
	function met.FindFirstAncestor(o,n) local p=o.Parent while p do if p._p.Name==n then return p end p=p.Parent end return nil end
	function met.TakeDamage(o,d) o.Health=math.max(0,o.Health-d) end
	local procurar=met.WaitForChild
	function met.WaitForChild(o,n) return procurar(o,n) end
	local criar=Instance.new
	Instance={new=function(c,pai) local o=criar(c) if c=="ProximityPrompt" then o._p.Triggered=sinal() elseif c=="Humanoid" then o._p.MaxHealth=100 o._p.Health=100 o._p.Died=sinal() end if pai then o.Parent=pai end return o end}
	-- eventos remotos
	for _,n in {"Aviso","NumeroDeDano","Recarga","MontarKit","UsarTitulo","Conjurar","Esquivar","Efeito"} do
		local r=met.FindFirstChild(Rem,n) or pasta(n,Rem)
		r._p.OnServerEvent=sinal()
		r._p.FireAllClients=function(_,a,b) if n=="Aviso" then table.insert(avisos,{para="todos",texto=a}) elseif n=="Efeito" then table.insert(eventos,{n=a,d=b,t=agora}) end end
		r._p.FireClient=function(_,quem,a) if n=="Aviso" then table.insert(avisos,{para=quem,texto=a}) end end
	end
	-- jogadores e inimigos
	local dentro={}
	Players._p.GetPlayers=function() return table.clone(dentro) end
	Players._p.GetPlayerFromCharacter=function(_,m) for _,j in dentro do if j.Character==m then return j end end return nil end
	local function corpo(nome,onde,tamanho)
		local m=novo("Model") m.Name=nome
		local r=novo("Part") r.Name="HumanoidRootPart" r.Size=tamanho r.CFrame=CFrame.new(onde) r.Parent=m m.PrimaryPart=r
		local h=Instance.new("Humanoid") h.Parent=m
		m.Parent=workspace
		return m,h,r
	end
	function novoJogador(nome,onde)
		local j=novo("Player") j.Name=nome j._p.UserId=1000+#dentro j._p.CharacterAdded=sinal() j._p.Kick=function() end j.Parent=Players
		local m,h,r=corpo(nome,onde,V(2,5,1)) j._p.Character=m table.insert(dentro,j)
		return j,m,h,r
	end
	function sairDoJogo(j) local i=table.find(dentro,j) if i then table.remove(dentro,i) end if j.Character then j.Character:Destroy() end Players.PlayerRemoving:Fire(j) end
	function matar(j) local h=j.Character:FindFirstChildOfClass("Humanoid") h.Health=0 h.Died:Fire() end
	-- "marcas" diz o que ele é: { Boneco = true }, { Chefe = true, Vulneravel = true }...
	function novoInimigo(onde,marcas,nome)
		local m,h=corpo(nome or "Boneco",onde,V(3,5,2)) h.MaxHealth=10000 h.Health=10000
		for k,v in marcas or {Boneco=true} do m:SetAttribute(k,v) end
		return m,h
	end
	function parede(onde,tamanho) local p=novo("Part") p.Name="Parede" p.Size=tamanho p.CFrame=CFrame.new(onde) p.Anchored=true p.CanCollide=true p.Parent=workspace return p end
	-- consultas de espaço
	local function valem(q)
		local lista,filtro={}, q and q.FilterDescendantsInstances or {}
		local incluir=q and q.FilterType and q.FilterType.Name=="Include"
		for _,x in met.GetDescendants(workspace) do
			if x:IsA("BasePart") and x._p.CanQuery~=false then
				local esta=false
				for _,f in filtro do esta=esta or x==f or x:IsDescendantOf(f) end
				if esta==(incluir==true) and not (q and q.RespectCanCollide and x._p.CanCollide==false) then table.insert(lista,x) end
			end
		end
		return lista
	end
	local function longe(p,c,meio) local l=c:PointToObjectSpace(p) return V(math.max(0,math.abs(l.X)-meio.X),math.max(0,math.abs(l.Y)-meio.Y),math.max(0,math.abs(l.Z)-meio.Z)).Magnitude end
	-- Varre uma caixa engordada pelo raio. Como no Roblox, não acha a peça em que já começa dentro.
	local function varrer(o,d,raio,q)
		local melhor,menor=nil,1
		for _,x in valem(q) do
			local meio=x.Size/2+V(raio,raio,raio) local lo,ld=x.CFrame:PointToObjectSpace(o),x.CFrame:VectorToObjectSpace(d)
			local entra,sai,face=-math.huge,math.huge,"X"
			for _,k in {"X","Y","Z"} do
				if math.abs(ld[k])<1e-9 then if math.abs(lo[k])>meio[k] then sai=-math.huge end
				else local a,b=(-meio[k]-lo[k])/ld[k],(meio[k]-lo[k])/ld[k] if a>b then a,b=b,a end if a>entra then entra,face=a,k end sai=math.min(sai,b) end
			end
			if entra>=0 and entra<=sai and entra<=menor then melhor,menor={x,face,ld[face]},entra end
		end
		if not melhor then return nil end
		local s=melhor[3]>0 and -1 or 1
		local n=melhor[1].CFrame:VectorToWorldSpace(V(melhor[2]=="X" and s or 0,melhor[2]=="Y" and s or 0,melhor[2]=="Z" and s or 0))
		return {Instance=melhor[1],Position=o+d*menor-n*raio,Normal=n,Distance=d.Magnitude*menor,Material=Enum.Material.Plastic}
	end
	workspace._p.Raycast=function(_,o,d,q) return varrer(o,d,0,q) end
	workspace._p.Spherecast=function(_,o,r,d,q) return varrer(o,d,r,q) end
	workspace._p.GetPartBoundsInRadius=function(_,c,r,q) local l={} for _,x in valem(q) do if longe(c,x.CFrame,x.Size/2)<=r then table.insert(l,x) end end return l end
	-- Aproximado: compara a caixa com pontos espalhados por dentro da peça.
	workspace._p.GetPartBoundsInBox=function(_,c,t,q) local l={} for _,x in valem(q) do local bateu=false for i=-2,2 do for j=-2,2 do for k=-2,2 do bateu=bateu or longe(x.CFrame*V(x.Size.X*i/4,x.Size.Y*j/4,x.Size.Z*k/4),c,t/2)==0 end end end if bateu then table.insert(l,x) end end return l end
	-- chão liso, com a face de cima em y = 0
	local chao=parede(V(0,-1,0),V(900,2,900)) chao.Name="Piso"
	for _,n in {"Arena","Fortaleza","Santuario","Altar"} do local a=pasta(n,workspace) if n=="Arena" then chao.Parent=a else pasta("Piso",a) end end
end
