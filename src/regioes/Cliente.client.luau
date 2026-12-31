--!strict
-- Clima, partículas, raios e viagem entre as regiões.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local pasta = ReplicatedStorage:WaitForChild("Regioes")
local Regioes = require(pasta:WaitForChild("Regioes"))
local Viajar = pasta:WaitForChild("Viajar") :: RemoteEvent
local Pronto = pasta:WaitForChild("Pronto") :: RemoteEvent
local Terreno = workspace.Terrain

local atmosfera = Lighting:WaitForChild("Atmosfera") :: Atmosphere
local nuvens = Terreno:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
nuvens.Parent = Terreno

local TINTA, OURO, PAPEL = Color3.fromRGB(16, 14, 22), Color3.fromRGB(214, 172, 92), Color3.fromRGB(242, 232, 210)

-- Partículas seguem a câmera. Texturas que já vêm com o Roblox.
local ar = Instance.new("Part")
ar.Name = "Ar"
ar.Anchored = true
ar.CanCollide = false
ar.CanQuery = false
ar.CanTouch = false
ar.Transparency = 1
ar.Size = Vector3.new(110, 50, 110)
ar.Parent = workspace

local FUMACA, FAISCA = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
type Tipo = { textura: string, cor: Color3, cor2: Color3?, tamanho: number, taxa: number, vida: number, vel: Vector3, giro: number?, luz: number, alfa: number }
local TIPOS: { [string]: Tipo } = {
	folhas = { textura = FUMACA, cor = Color3.fromRGB(255, 190, 200), cor2 = Color3.fromRGB(255, 226, 170), tamanho = 0.5, taxa = 34, vida = 8, vel = Vector3.new(4, -3, 2), giro = 120, luz = 0.1, alfa = 0.1 },
	vagalumes = { textura = FAISCA, cor = Color3.fromRGB(200, 255, 130), tamanho = 0.7, taxa = 40, vida = 6, vel = Vector3.new(0.6, 0.5, 0.6), luz = 1, alfa = 0.1 },
	maresia = { textura = FAISCA, cor = Color3.fromRGB(210, 244, 255), tamanho = 0.45, taxa = 26, vida = 6, vel = Vector3.new(5, 0.4, 1), luz = 0.8, alfa = 0.35 },
	chuva = { textura = FAISCA, cor = Color3.fromRGB(180, 210, 255), tamanho = 1.1, taxa = 420, vida = 0.9, vel = Vector3.new(-8, -86, 0), luz = 0.3, alfa = 0.45 },
	brasas = { textura = FAISCA, cor = Color3.fromRGB(255, 110, 60), cor2 = Color3.fromRGB(255, 190, 90), tamanho = 0.55, taxa = 46, vida = 6, vel = Vector3.new(1.4, 3.4, 0.8), luz = 1, alfa = 0.1 },
	luzes = { textura = FAISCA, cor = Color3.fromRGB(255, 240, 190), tamanho = 0.6, taxa = 30, vida = 7, vel = Vector3.new(0.6, 1.2, 0.4), luz = 0.9, alfa = 0.2 },
}
local emissor: ParticleEmitter? = nil
local bruma = Instance.new("ParticleEmitter")
bruma.Texture = FUMACA
bruma.Size = NumberSequence.new(22, 34)
bruma.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.93), NumberSequenceKeypoint.new(1, 1) })
bruma.Lifetime = NumberRange.new(8, 11)
bruma.Rate = 5
bruma.Speed = NumberRange.new(1, 3)
bruma.RotSpeed = NumberRange.new(-6, 6)
bruma.LightInfluence = 1
bruma.Parent = ar

local function soltar(nome: string)
	if emissor then
		local velho = emissor
		velho.Enabled = false
		task.delay(8, function()
			velho:Destroy()
		end)
	end
	local t = TIPOS[nome]
	local e = Instance.new("ParticleEmitter")
	e.Texture = t.textura
	e.Color = ColorSequence.new(t.cor, t.cor2 or t.cor)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, t.tamanho * 0.3), NumberSequenceKeypoint.new(0.2, t.tamanho), NumberSequenceKeypoint.new(1, t.tamanho * 0.4) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, t.alfa), NumberSequenceKeypoint.new(0.8, t.alfa), NumberSequenceKeypoint.new(1, 1) })
	e.Rate = t.taxa
	e.Lifetime = NumberRange.new(t.vida * 0.7, t.vida)
	e.Speed = NumberRange.new(0)
	e.LightEmission = t.luz
	e.LightInfluence = 1 - t.luz
	if nome == "chuva" then
		e.Orientation = Enum.ParticleOrientation.VelocityParallel
		e.Squash = NumberSequence.new(2.6)
		e.EmissionDirection = Enum.NormalId.Bottom
		e.Speed = NumberRange.new(84, 96)
		e.SpreadAngle = Vector2.new(3, 3)
	else
		e.Acceleration = t.vel * 0.35
		e.Speed = NumberRange.new(t.vel.Magnitude * 0.5, t.vel.Magnitude)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Drag = 0.6
		if t.giro then
			e.Rotation = NumberRange.new(0, 360)
			e.RotSpeed = NumberRange.new(-t.giro, t.giro)
			e.Squash = NumberSequence.new(0.7)
		end
	end
	e.Parent = ar
	emissor = e
end

-- Tela: nome da região ao chegar e seis botões embaixo.
local tela = Instance.new("ScreenGui")
tela.Name = "Regioes"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
tela.Parent = jogador:WaitForChild("PlayerGui")

local titulo = Instance.new("TextLabel")
titulo.AnchorPoint = Vector2.new(0.5, 0)
titulo.Position = UDim2.fromScale(0.5, 0.14)
titulo.Size = UDim2.new(1, 0, 0, 76)
titulo.BackgroundTransparency = 1
titulo.Font = Enum.Font.Garamond
titulo.TextSize = 72
titulo.TextColor3 = PAPEL
titulo.TextStrokeColor3 = TINTA
titulo.TextTransparency = 1
titulo.Parent = tela
local frase = titulo:Clone()
frase.Position = UDim2.new(0.5, 0, 0.14, 74)
frase.Size = UDim2.new(1, 0, 0, 30)
frase.TextSize = 26
frase.TextColor3 = OURO
frase.Parent = tela

local barra = Instance.new("Frame")
barra.AnchorPoint = Vector2.new(0.5, 1)
barra.Position = UDim2.new(0.5, 0, 1, -18)
barra.Size = UDim2.new(1, -24, 0, 46)
barra.BackgroundTransparency = 1
barra.Parent = tela
local lista = Instance.new("UIListLayout")
lista.FillDirection = Enum.FillDirection.Horizontal
lista.HorizontalAlignment = Enum.HorizontalAlignment.Center
lista.Padding = UDim.new(0, 8)
lista.SortOrder = Enum.SortOrder.LayoutOrder
lista.Parent = barra

local botoes: { [string]: TextButton } = {}
local bordas: { [string]: UIStroke } = {}
local atual: string? = nil

local function pronta(nome: string): boolean
	return pasta:GetAttribute("Pronta_" .. nome) == true
end
local function pintar()
	for nome, b in botoes do
		b.TextTransparency = if pronta(nome) then 0 else 0.6
		bordas[nome].Color = if nome == atual then OURO else Color3.fromRGB(70, 62, 78)
		b.BackgroundTransparency = if nome == atual then 0.05 else 0.25
	end
end
local function viajar(nome: string)
	if pronta(nome) then
		Viajar:FireServer(nome)
	end
end
for i, nome in Regioes.ordem do
	local b = Instance.new("TextButton")
	b.LayoutOrder = i
	b.Size = UDim2.new(1 / 6, -8, 1, 0)
	b.BackgroundColor3 = TINTA
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 16
	b.TextColor3 = PAPEL
	b.Text = i .. "  " .. Regioes.clima[nome].nome
	b.AutoButtonColor = true
	local limite = Instance.new("UISizeConstraint")
	limite.MaxSize = Vector2.new(150, 46)
	limite.Parent = b
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, 6)
	canto.Parent = b
	local borda = Instance.new("UIStroke")
	borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borda.Thickness = 1.5
	borda.Parent = b
	b.Parent = barra
	b.Activated:Connect(function()
		viajar(nome)
	end)
	botoes[nome], bordas[nome] = b, borda
end

local vez = 0
local function chegar(nome: string)
	if nome == atual then
		return
	end
	atual = nome
	local c = Regioes.clima[nome]
	Lighting.ClockTime = c.hora
	Lighting.Brightness = c.brilho
	Lighting.OutdoorAmbient = c.ambiente
	Lighting.Ambient = c.ambiente:Lerp(Color3.new(), 0.35)
	atmosfera.Color = c.nevoa
	atmosfera.Decay = c.fundo
	atmosfera.Density = c.densidade
	atmosfera.Haze = c.bruma
	nuvens.Color = c.nuvem
	nuvens.Cover = c.cobertura
	nuvens.Density = 0.7
	Terreno.WaterColor = c.agua
	Terreno.WaterTransparency = 0.45
	Terreno.WaterReflectance = 0.25
	Terreno.WaterWaveSize = if nome == "Mizukage" then 0.35 else 0.08
	Terreno:SetMaterialColor(Enum.Material.Grass, c.grama)
	Terreno:SetMaterialColor(Enum.Material.LeafyGrass, c.grama2)
	bruma.Color = ColorSequence.new(c.nevoa)
	soltar(c.particula)
	pintar()
	vez += 1
	local minha = vez
	titulo.Text, frase.Text = c.nome, c.frase
	for _, t in { titulo, frase } do
		TweenService:Create(t, TweenInfo.new(0.7), { TextTransparency = 0, TextStrokeTransparency = 0.6 }):Play()
	end
	task.delay(3.5, function()
		if minha == vez then
			for _, t in { titulo, frase } do
				TweenService:Create(t, TweenInfo.new(1.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end
	end)
end

local TECLAS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six }
local function andar(vel: number)
	local corpo = jogador.Character
	local h = corpo and corpo:FindFirstChildOfClass("Humanoid")
	if h then
		h.WalkSpeed = vel
	end
end
UserInputService.InputBegan:Connect(function(e, usado)
	if usado then
		return
	end
	local i = table.find(TECLAS, e.KeyCode)
	if i then
		viajar(Regioes.ordem[i])
	elseif e.KeyCode == Enum.KeyCode.LeftShift then
		andar(62)
	end
end)
UserInputService.InputEnded:Connect(function(e)
	if e.KeyCode == Enum.KeyCode.LeftShift then
		andar(26)
	end
end)

-- Raio em zigue-zague que cai nas hastes do santuário de Raikō.
local RAIOS = { Vector3.new(0, 128, -118), Vector3.new(-128, 92, -40), Vector3.new(130, 98, -66), Vector3.new(27, 127, -118), Vector3.new(-90, 80, -160) }
local function raio(base: Vector3)
	local p = base + Vector3.new(math.random(-20, 20), 190, math.random(-20, 20))
	local partes: { Part } = {}
	for i = 1, 11 do
		local q = p:Lerp(base, i / 11) + (if i < 11 then Vector3.new(math.random(-13, 13), 0, math.random(-13, 13)) else Vector3.zero)
		local s = Instance.new("Part")
		s.Anchored = true
		s.CanCollide = false
		s.CanQuery = false
		s.CanTouch = false
		s.CastShadow = false
		s.Material = Enum.Material.Neon
		s.Color = Color3.fromRGB(200, 226, 255)
		s.Size = Vector3.new(1.5, 1.5, (q - p).Magnitude + 1)
		s.CFrame = CFrame.lookAt(p, q) * CFrame.new(0, 0, -(q - p).Magnitude / 2)
		s.Parent = workspace
		table.insert(partes, s)
		p = q
	end
	local clima = Regioes.clima.Raiko
	Lighting.Brightness = clima.brilho + 3.5
	Lighting.OutdoorAmbient = Color3.fromRGB(190, 204, 240)
	task.wait(0.07)
	for _, s in partes do
		s.Transparency = 0.6
	end
	task.wait(0.05)
	for _, s in partes do
		s.Transparency = 0
	end
	task.wait(0.06)
	for _, s in partes do
		TweenService:Create(s, TweenInfo.new(0.25), { Transparency = 1 }):Play()
	end
	if atual == "Raiko" then
		TweenService:Create(Lighting, TweenInfo.new(0.4), { Brightness = clima.brilho, OutdoorAmbient = clima.ambiente }):Play()
	end
	task.wait(0.3)
	for _, s in partes do
		s:Destroy()
	end
end
local CENTRO_RAIKO = Vector3.new(2, 0, 1202)
task.spawn(function()
	while true do
		task.wait(2.5 + math.random() * 5)
		if atual == "Raiko" then
			raio(CENTRO_RAIKO + RAIOS[math.random(#RAIOS)])
		end
	end
end)

-- Anéis dos observatórios giram devagar.
type Giro = { p: BasePart, rel: CFrame, centro: Vector3, vel: number }
local aneis: { Giro } = {}
task.spawn(function()
	local hikari = workspace:WaitForChild("Hikari")
	local centros: { [string]: Vector3 } = { GrandeObservatorio = Vector3.new(2402, 77, 1068), PracaDoAstrolabio = Vector3.new(2402, 23, 1238), PrimeiroBrilho = Vector3.new(2290, 43, 1110) }
	for grupo, centro in centros do
		for _, p in (hikari:WaitForChild(grupo) :: Instance):GetChildren() do
			if p.Name == "Anel" and p:IsA("BasePart") then
				table.insert(aneis, { p = p, rel = CFrame.new(centro):ToObjectSpace(p.CFrame), centro = centro, vel = if grupo == "GrandeObservatorio" then 0.05 else 0.35 })
			end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if cam then
		ar.CFrame = CFrame.new(cam.CFrame.Position + cam.CFrame.LookVector * 34 + Vector3.new(0, if atual == "Raiko" then 30 else 6, 0))
	end
	if atual == "Hikari" then
		local t = os.clock()
		local partes: { BasePart }, onde: { CFrame } = {}, {}
		for i, a in aneis do
			partes[i] = a.p
			onde[i] = CFrame.new(a.centro) * CFrame.Angles(0, t * a.vel, 0) * a.rel
		end
		workspace:BulkMoveTo(partes, onde, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

local function daqui()
	chegar((jogador:GetAttribute("Regiao") or "Aokiri") :: string)
end
jogador:GetAttributeChangedSignal("Regiao"):Connect(daqui)
Pronto.OnClientEvent:Connect(pintar)
for _, nome in Regioes.ordem do
	pasta:GetAttributeChangedSignal("Pronta_" .. nome):Connect(pintar)
end
daqui()
pintar()
