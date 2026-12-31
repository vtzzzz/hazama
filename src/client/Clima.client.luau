--!strict
-- Clima de cada lugar, partículas, raios de Raikō, anéis que giram e o que some de longe.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Hazama = ReplicatedStorage:WaitForChild("Hazama")
local Lugares = require(Hazama:WaitForChild("Lugares"))
local Regioes = require(Hazama:WaitForChild("Regioes"))
local jogador = Players.LocalPlayer
local Terreno = workspace.Terrain
local atmosfera = Lighting:WaitForChild("Atmosfera") :: Atmosphere
local nuvens = Terreno:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
nuvens.Density = 0.7
nuvens.Parent = Terreno

local PAPEL, OURO, TINTA = Color3.fromRGB(242, 232, 210), Color3.fromRGB(214, 172, 92), Color3.fromRGB(16, 14, 22)
local PLANO = Vector3.new(1, 0, 1)
local atual: string? = nil

------------------------------------------------------------ mar de névoa, embaixo das ilhas
local mar: { Part } = {}
for andar = 1, 2 do
	for i = 0, 3 do
		local p = Instance.new("Part")
		p.Name = "MarDeNevoa"
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Size = Vector3.new(2048, 1, 2048)
		p.Position = Vector3.new(if i % 2 == 0 then -1022 else 1026, -52 - andar * 14, if i < 2 then -938 else 1110)
		p.Material = Enum.Material.SmoothPlastic
		p.Transparency = if andar == 1 then 0.45 else 0
		p.Parent = workspace
		table.insert(mar, p)
	end
end

------------------------------------------------------------ partículas em volta da câmera
local ar = Instance.new("Part")
ar.Name = "Ar"
ar.Anchored, ar.CanCollide, ar.CanTouch, ar.CanQuery = true, false, false, false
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

------------------------------------------------------------ nome do lugar ao chegar
local tela = Instance.new("ScreenGui")
tela.Name = "NomeDoLugar"
tela.ResetOnSpawn = false
tela.IgnoreGuiInset = true
tela.Parent = jogador:WaitForChild("PlayerGui")
local function letreiro(y: number, tamanho: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.new(0.5, 0, 0.2, y)
	t.Size = UDim2.new(0.9, 0, 0, tamanho + 6)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.Garamond
	t.TextSize = tamanho
	t.TextColor3 = cor
	t.TextStrokeColor3 = TINTA
	t.TextTransparency = 1
	t.Parent = tela
	return t
end
local titulo, frase = letreiro(0, 64, PAPEL), letreiro(68, 24, OURO)

local vez = 0
local function chegar(nome: string)
	local primeira = atual == nil
	atual = nome
	local c = Regioes[nome]
	local tempo = TweenInfo.new(if primeira then 0 else 2.2)
	TweenService:Create(Lighting, tempo, { ClockTime = c.hora, Brightness = c.brilho, OutdoorAmbient = c.ambiente, Ambient = c.ambiente:Lerp(Color3.new(), 0.35) }):Play()
	atmosfera:SetAttribute("Densidade", c.densidade)
	atmosfera:SetAttribute("Bruma", c.bruma)
	TweenService:Create(atmosfera, tempo, { Color = c.nevoa, Decay = c.fundo, Density = c.densidade, Haze = c.bruma }):Play()
	TweenService:Create(nuvens, tempo, { Color = c.nuvem, Cover = c.cobertura }):Play()
	for _, p in mar do
		TweenService:Create(p, tempo, { Color = c.nevoa }):Play()
	end
	Terreno.WaterColor = c.agua
	Terreno.WaterTransparency = 0.45
	Terreno.WaterReflectance = 0.25
	Terreno.WaterWaveSize = if nome == "Mizukage" then 0.35 else 0.08
	Terreno:SetMaterialColor(Enum.Material.Grass, c.grama)
	Terreno:SetMaterialColor(Enum.Material.LeafyGrass, c.grama2)
	bruma.Color = ColorSequence.new(c.nevoa)
	soltar(c.particula)
	vez += 1
	local minha = vez
	titulo.Text, frase.Text = c.nome, c.frase
	for _, t in { titulo, frase } do
		TweenService:Create(t, TweenInfo.new(0.7), { TextTransparency = 0, TextStrokeTransparency = 0.6 }):Play()
	end
	task.delay(3.2, function()
		if minha == vez then
			for _, t in { titulo, frase } do
				TweenService:Create(t, TweenInfo.new(1.2), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end
	end)
end

------------------------------------------------------------ raios de Raikō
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
	local clima = Regioes.Raiko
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
task.spawn(function()
	while true do
		task.wait(2.5 + math.random() * 5)
		if atual == "Raiko" then
			raio(Lugares.raios[math.random(#Lugares.raios)])
		end
	end
end)

------------------------------------------------------------ anéis que giram
type Giro = { p: BasePart, rel: CFrame, centro: Vector3, vel: number }
local aneis: { [string]: { Giro } } = {}
local mundo = workspace:WaitForChild("Mundo")
for _, a in Lugares.aneis do
	local lista = aneis[a.regiao] or {}
	aneis[a.regiao] = lista
	local grupo = mundo:WaitForChild(a.regiao):WaitForChild("Grande"):WaitForChild(a.grupo, 10)
	for _, p in if grupo then grupo:GetChildren() else {} do
		if p.Name == "Anel" and p:IsA("BasePart") then
			table.insert(lista, { p = p, rel = CFrame.new(a.centro):ToObjectSpace(p.CFrame), centro = a.centro, vel = a.giro })
		end
	end
end

------------------------------------------------------------ de longe, só o que é grande
-- Some só na tela deste jogador; no servidor tudo continua no lugar.
local PERTO, LONGE = 150, 190 -- studs além da borda da região
type Detalhe = { pasta: Instance, pai: Instance, lugar: Lugares.Lugar }
local detalhes: { Detalhe } = {}
for _, lugar in Lugares.lugares do
	local pai = mundo:WaitForChild(lugar.id)
	table.insert(detalhes, { pasta = pai:WaitForChild("Detalhe"), pai = pai, lugar = lugar })
end

local function fora(ponto: Vector3, lugar: Lugares.Lugar): number
	return ((ponto - lugar.centro) * PLANO).Magnitude - lugar.raio
end

task.spawn(function()
	while true do
		local onde = workspace.CurrentCamera.CFrame.Position
		for _, d in detalhes do
			local longe = fora(onde, d.lugar)
			if longe < PERTO and d.pasta.Parent == nil then
				d.pasta.Parent = d.pai
				task.wait()
			elseif longe > LONGE and d.pasta.Parent ~= nil then
				d.pasta.Parent = nil
				task.wait()
			end
		end
		-- O lugar só muda quando se pisa nele. Nas pontes, continua o último.
		local melhor, menor = nil :: string?, 0
		for _, d in detalhes do
			local dentro = fora(onde, d.lugar)
			if dentro < menor then
				melhor, menor = d.lugar.id, dentro
			end
		end
		if melhor and melhor ~= atual then
			chegar(melhor)
		elseif not atual then
			chegar("Aokiri")
		end
		task.wait(0.3)
	end
end)

RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera.CFrame
	ar.CFrame = CFrame.new(cam.Position + cam.LookVector * 34 + Vector3.new(0, if atual == "Raiko" then 30 else 6, 0))
	local lista = if atual then aneis[atual] else nil
	if lista then
		local t = os.clock()
		local partes: { BasePart }, onde: { CFrame } = {}, {}
		for i, a in lista do
			partes[i] = a.p
			onde[i] = CFrame.new(a.centro) * CFrame.Angles(0, t * a.vel, 0) * a.rel
		end
		workspace:BulkMoveTo(partes, onde, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)
