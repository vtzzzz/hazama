--!strict
-- Desenha e anima os bichos. O servidor só manda uma caixa invisível; o corpo é montado aqui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Hazama = ReplicatedStorage:WaitForChild("Hazama")
local Bestiario = require(Hazama:WaitForChild("Bestiario"))
local Moldes = require(Hazama:WaitForChild("MoldesDosBichos"))
local Malhas = require(script.Parent:WaitForChild("Malhas"))

local AnimarBichos = {}

local VISTA = 240 -- além disso o corpo não é desenhado
local G = CFrame.Angles
local NOITE = Color3.fromRGB(17, 14, 24)

type Peca = { grupo: string, molde: BasePart, rel: CFrame }
type Corpo = {
	id: string, modelo: Model, raiz: BasePart, pasta: Model, partes: { BasePart }, grupos: { string }, rel: { CFrame }, base: { number },
	suave: CFrame, vel: number, fase: number, acao: string, desde: number, giro: number, sumido: number, placa: BillboardGui, barra: Frame, golpe: number, jeito: { [string]: CFrame },
}
local corpos: { [Model]: Corpo } = {}
local pecas: { [string]: { Peca } } = {}

local guardados = Instance.new("Folder")
guardados.Name = "CorposDosBichos"
guardados.Parent = workspace

-- As partes de um bicho: malhas 3D quando o Roblox deixa, peças comuns quando não.
local function preparar(id: string): { Peca }
	if pecas[id] then
		return pecas[id]
	end
	local molde = Moldes[id]
	local lista: { Peca } = {}
	if Malhas.preparar(molde.arquivo) then
		for nome, m in Malhas.todas(molde.arquivo) do
			local dono, resto = string.match(nome, "^(%w+)%-(.+)$")
			if dono == id and resto then
				table.insert(lista, { grupo = string.match(resto, "^[^_]+") :: string, molde = m.peca, rel = CFrame.new(m.centro) })
			end
		end
	else
		for _, d in molde.pecas :: any do
			local p: BasePart
			local tamanho = Vector3.new(d[4][1], d[4][2], d[4][3])
			if d[2] == "Wedge" then
				p = Instance.new("WedgePart")
			else
				local q = Instance.new("Part")
				if d[2] == "Cylinder" then
					q.Shape = Enum.PartType.Cylinder
				elseif d[2] == "Ball" then
					q.Shape = Enum.PartType.Ball
				elseif d[2] == "Elip" then
					local esfera = Instance.new("SpecialMesh")
					esfera.MeshType = Enum.MeshType.Sphere
					esfera.Parent = q
				end
				p = q
			end
			p.Size = tamanho
			p.Color = Color3.fromRGB(d[7][1], d[7][2], d[7][3])
			p.Material = (Enum.Material :: any)[d[3]]
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			local r = d[6]
			table.insert(lista, { grupo = d[1], molde = p, rel = CFrame.new(d[5][1], d[5][2], d[5][3], r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]) })
		end
	end
	pecas[id] = lista
	return lista
end

local function placa(modelo: Model, raiz: BasePart, dados: Bestiario.Bicho): (BillboardGui, Frame)
	local p = Instance.new("BillboardGui")
	p.Size = UDim2.fromOffset(130, 34)
	p.StudsOffsetWorldSpace = Vector3.new(0, dados.raiz.Y / 2 + 1.8, 0)
	p.MaxDistance = 90
	p.Adornee = raiz
	p.Enabled = false
	local nome = Instance.new("TextLabel")
	nome.Size = UDim2.new(1, 0, 0, 20)
	nome.BackgroundTransparency = 1
	nome.Font = Enum.Font.Garamond
	nome.TextSize = 18
	nome.Text = dados.nome
	nome.TextColor3 = Color3.fromRGB(240, 230, 210)
	nome.TextStrokeColor3 = NOITE
	nome.TextStrokeTransparency = 0.2
	nome.Parent = p
	local fundo = Instance.new("Frame")
	fundo.AnchorPoint = Vector2.new(0.5, 0)
	fundo.Position = UDim2.new(0.5, 0, 0, 22)
	fundo.Size = UDim2.fromOffset(90, 6)
	fundo.BackgroundColor3 = NOITE
	fundo.BorderSizePixel = 0
	fundo.Parent = p
	local barra = Instance.new("Frame")
	barra.Size = UDim2.fromScale(1, 1)
	barra.BackgroundColor3 = Color3.fromRGB(214, 74, 60)
	barra.BorderSizePixel = 0
	barra.Parent = fundo
	p.Parent = raiz
	return p, barra
end

local function vestir(modelo: Model)
	local id = modelo:GetAttribute("Bicho") :: string?
	local raiz = modelo:WaitForChild("HumanoidRootPart", 5)
	if not id or not Moldes[id] or not raiz or not raiz:IsA("BasePart") then
		return
	end
	local lista = preparar(id)
	if not modelo.Parent then
		return
	end
	local pasta = Instance.new("Model")
	pasta.Name = id
	local c: Corpo = {
		id = id, modelo = modelo, raiz = raiz, pasta = pasta, partes = {}, grupos = {}, rel = {}, base = {}, suave = raiz.CFrame, vel = 0, fase = math.random() * 6,
		acao = "Nascer", desde = os.clock(), giro = 0, sumido = 0, placa = nil :: any, barra = nil :: any, golpe = 0, jeito = {},
	}
	c.placa, c.barra = placa(modelo, raiz, Bestiario.bichos[id])
	for i, p in lista do
		local nova = p.molde:Clone()
		nova.CFrame = raiz.CFrame
		nova.Parent = pasta
		c.partes[i], c.grupos[i], c.rel[i], c.base[i] = nova, p.grupo, p.rel, nova.Transparency
	end
	pasta.Parent = guardados
	corpos[modelo] = c
end

-- Usado pela mira, para contornar o corpo e não a caixa.
function AnimarBichos.corpo(modelo: Model): Model?
	local c = corpos[modelo]
	return if c then c.pasta else nil
end

local PULA = { Chochin = true, Musgorro = true }
local BAIXOS = { CaranguejoAltar = true, EscorpiaoDeObsidiana = true }

-- Postura do corpo inteiro. "k" vai de 0 a 1 desde que a ação começou.
local function postura(c: Corpo, t: number, dados: Bestiario.Bicho): CFrame
	local ha = t - c.desde
	local a = c.acao
	local anda = math.clamp(c.vel / 9, 0, 1)
	local y = math.sin(t * 2 + c.fase) * 0.08
	if dados.voa then
		y += math.sin(t * 1.7 + c.fase) * 0.5
	elseif PULA[c.id] then
		y += math.abs(math.sin(c.fase)) * 1.3 * anda
	else
		y += math.abs(math.sin(c.fase)) * 0.16 * anda
	end
	if a == "Nascer" then
		local k = 1 - math.clamp(ha / 0.6, 0, 1)
		return CFrame.new(0, y - k * k * dados.raiz.Y * 1.1, 0) * G(0, k * 3, 0)
	elseif a == "Preparar" then
		local k = math.clamp(ha / 0.3, 0, 1)
		return CFrame.new(math.sin(t * 46) * 0.05 * k, y - 0.35 * k, 0.5 * k) * G(0.13 * k, 0, 0)
	elseif a == "Golpe" then
		local k = 1 - math.clamp(ha / 0.35, 0, 1)
		return CFrame.new(0, y, -1.5 * k) * G(-0.24 * k, 0, 0)
	elseif a == "Investida" then
		return CFrame.new(0, y - 0.2, 0) * G(-0.12, 0, 0)
	elseif a == "Pulo" then
		return CFrame.new(0, y, 0) * G(math.sin(math.min(ha, 0.5) * 6.28) * -0.3, 0, 0)
	elseif a == "Tonto" then
		return CFrame.new(0, y - 0.3, 0) * G(-0.08, math.sin(t * 5) * 0.12, math.sin(t * 4) * 0.14)
	elseif a == "Preso" then
		return CFrame.new(math.sin(t * 40) * 0.04, y - 0.2, 0)
	elseif a == "Fechado" then
		return CFrame.new(0, -1.3 * math.clamp(ha / 0.2, 0, 1), 0)
	elseif a == "Refazer" then
		local k = math.sin(math.clamp(ha / 2.4, 0, 1) * math.pi) ^ 0.5
		return CFrame.new(math.sin(t * 34) * 0.12 * k, -k * dados.raiz.Y * 0.62, 0) * G(0, 0, 0.16 * k)
	elseif a == "Morto" then
		local k = math.clamp(ha / 0.6, 0, 1)
		return CFrame.new(0, y - k * k * 1.2, 0) * G(0, 0, k * k * 1.35)
	end
	return CFrame.new(0, y, 0) * G(-0.1 * math.clamp((c.vel - 9) / 10, 0, 1), 0, 0)
end

local function junta(c: Corpo, g: string, t: number): CFrame
	local a, ha = c.acao, t - c.desde
	local prep = if a == "Preparar" then math.clamp(ha / 0.3, 0, 1) else 0
	local bate = if a == "Golpe" then 1 - math.clamp(ha / 0.4, 0, 1) else 0
	local tipo = string.sub(g, 1, 4)
	local lado = if string.sub(g, -1) == "E" then -1 else 1
	if tipo == "Pern" then
		local passo = math.clamp(c.vel / 9, 0, 1)
		if a == "Preso" or a == "Tonto" then
			passo = 0
		end
		local n = tonumber(string.sub(g, 7, 7))
		if n then
			-- Muitas pernas: andam em onda, cada par num tempo.
			local f = c.fase * 1.6 + n * 1.9 + (if lado < 0 then math.pi else 0)
			return G(0, math.sin(f) * 0.32 * passo, math.max(0, math.cos(f)) * 0.3 * passo * lado)
		end
		local tras = string.sub(g, 6, 6) == "T"
		local f = c.fase + (if (lado < 0) ~= tras then 0 else math.pi)
		return G(math.sin(f) * 0.62 * passo + (if tras then -0.2 else 0.3) * prep, 0, 0)
	elseif tipo == "Brac" then
		if BAIXOS[c.id] then
			local fecha = if a == "Fechado" then 1 else 0
			return G(prep * 0.55 - bate * 0.25 + math.sin(t * 2.2 + lado) * 0.05, lado * (0.35 * prep - 0.45 * bate + 0.75 * fecha), 0)
		end
		local balanco = math.sin(c.fase + (if lado < 0 then 0 else math.pi)) * 0.4 * math.clamp(c.vel / 9, 0, 1)
		return G(balanco + prep * 2.3 + bate * 0.9, 0, lado * (0.06 + 0.1 * math.sin(t * 1.6)))
	elseif tipo == "Asa" .. string.sub(g, 4, 4) then
		if c.id == "LumeAbissal" then
			return G(0, lado * math.sin(t * 4 + c.fase) * 0.35, lado * math.sin(t * 4) * 0.2)
		end
		local ritmo = if c.id == "MariposaEspelho" then 7 else 9
		local forca = if a == "Preparar" then 0.95 elseif c.acao == "Correndo" then 0.8 else 0.55
		return G(0, 0, lado * (math.sin(t * ritmo + c.fase) * forca + 0.12))
	elseif tipo == "Caud" then
		if c.id == "EscorpiaoDeObsidiana" then
			return G(prep * 0.3 - bate * 0.95 + math.sin(t * 1.8) * 0.05, math.sin(t * 1.3) * 0.08, 0)
		elseif c.id == "DevoraSopro" then
			local n = tonumber(string.sub(g, 6, 6)) or 0
			return G(math.sin(t * 2.4 + n * 1.3) * 0.32, 0, math.cos(t * 2 + n) * 0.28)
		end
		return G(math.sin(t * 2.6) * 0.1, math.sin(t * (if c.vel > 9 then 9 else 3.4) + c.fase) * 0.4, 0)
	elseif tipo == "Giro" then
		return G(0, if g == "Giro2" then -c.giro * 0.7 else c.giro, 0)
	elseif tipo == "Tamp" then
		local salta = math.abs(math.sin(t * 22)) * 0.55 * prep + bate * 0.5 + math.abs(math.sin(c.fase * 2)) * 0.14 * math.clamp(c.vel / 9, 0, 1)
		return CFrame.new(0, salta, 0) * G(math.sin(t * 19) * 0.12 * prep, 0, bate * 0.3)
	elseif tipo == "Cabe" then
		if c.id == "DevoraSopro" or c.id == "LumeAbissal" then
			return G(-0.5 * prep - 0.1 * math.abs(math.sin(t * 2)) + 0.12 * bate, 0, 0)
		end
		return G(0.32 * prep - 0.4 * bate - (if a == "Investida" then 0.42 elseif a == "Tonto" then 0.3 else 0) + math.sin(c.fase * 2) * 0.05, math.sin(t * 0.9 + c.fase) * (if a == "Parado" then 0.35 else 0.08), 0)
	end
	return CFrame.identity
end

local function desenhar(dt: number)
	local t = os.clock()
	local olho = workspace.CurrentCamera.CFrame.Position
	local partes: { BasePart }, onde: { CFrame } = {}, {}
	for modelo, c in corpos do
		if not modelo:IsDescendantOf(workspace) then
			c.pasta:Destroy()
			corpos[modelo] = nil
			continue
		end
		local alvo = c.raiz.CFrame
		local longe = (alvo.Position - olho).Magnitude
		if longe > VISTA then
			c.pasta.Parent = nil
			c.suave = alvo
			continue
		elseif c.pasta.Parent == nil then
			c.pasta.Parent = guardados
		end
		local acao = (modelo:GetAttribute("Acao") :: string?) or "Parado"
		if acao ~= c.acao then
			c.acao, c.desde = acao, t
		end
		local antes = c.suave.Position
		c.suave = if (alvo.Position - antes).Magnitude > 40 then alvo else c.suave:Lerp(alvo, 1 - math.exp(-14 * dt))
		local v = ((c.suave.Position - antes) * Vector3.new(1, 0, 1)).Magnitude / math.max(dt, 1e-3)
		c.vel += (v - c.vel) * math.min(1, dt * 8)
		c.fase += c.vel * dt * 0.55
		c.giro += dt * (if acao == "Preparar" then 9 elseif acao == "Golpe" then 6 else 1.2)
		local dados = Bestiario.bichos[c.id]
		local pe = c.suave * CFrame.new(0, -dados.raiz.Y / 2, 0) * postura(c, t, dados)
		-- Uma conta por grupo; as partes do grupo só aproveitam.
		local jeito = c.jeito
		table.clear(jeito)
		for nome, j in Moldes[c.id].juntas do
			jeito[nome] = pe * CFrame.new(j[1], j[2], j[3]) * junta(c, nome, t)
		end
		for i, p in c.partes do
			table.insert(partes, p)
			table.insert(onde, jeito[c.grupos[i]] * c.rel[i])
		end
		local some = if modelo:GetAttribute("Sumido") then 0.86 elseif acao == "Morto" then math.clamp((t - c.desde - 0.35) / 0.6, 0, 1) else 0
		some = c.sumido + (some - c.sumido) * math.min(1, dt * 12)
		if math.abs(some - c.sumido) > 0.004 or (some < 0.01 and c.sumido ~= 0) then
			c.sumido = if some < 0.01 then 0 else some
			for i, p in c.partes do
				p.Transparency = c.base[i] + (1 - c.base[i]) * c.sumido
			end
		end
		local vida = modelo:FindFirstChildOfClass("Humanoid")
		if vida then
			local k = vida.Health / math.max(1, vida.MaxHealth)
			c.placa.Enabled = acao ~= "Morto" and c.sumido < 0.4 and (k < 1 or longe < 60)
			c.barra.Size = UDim2.fromScale(k, 1)
		end
	end
	if #partes > 0 then
		workspace:BulkMoveTo(partes, onde, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function AnimarBichos.iniciar()
	task.spawn(function()
		local pasta = workspace:WaitForChild("Bichos")
		pasta.ChildAdded:Connect(function(filho)
			if filho:IsA("Model") then
				vestir(filho)
			end
		end)
		for _, filho in pasta:GetChildren() do
			if filho:IsA("Model") then
				task.spawn(vestir, filho)
			end
		end
	end)
	RunService.RenderStepped:Connect(desenhar)
end

return AnimarBichos
