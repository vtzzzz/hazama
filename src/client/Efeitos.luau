--!strict
-- Desenha tudo o que é visual: fogo, impactos, avisos do Koda e tremor da câmera.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("Config"))

local Poses = require(script.Parent:WaitForChild("Poses"))
local Varinha = require(script.Parent:WaitForChild("Varinha"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))

local Efeitos = {}

local FAISCA = "rbxasset://textures/particles/sparkles_main.dds"
local BRANCO = Color3.fromRGB(255, 244, 214)
local AMARELO = Color3.fromRGB(255, 205, 90)
local LARANJA = Color3.fromRGB(255, 122, 40)
local VERMELHO = Color3.fromRGB(196, 48, 24)
local PERIGO = Color3.fromRGB(255, 70, 60)

local pasta = Instance.new("Folder")
pasta.Name = "EfeitosLocais"
pasta.Parent = workspace

local sorte = Random.new()

------------------------------------------------------------ tremor
local tremor = 0
RunService:BindToRenderStep("TremorHazama", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if tremor > 0.01 then
		local f = tremor
		workspace.CurrentCamera.CFrame *= CFrame.Angles(
			math.rad(sorte:NextNumber(-f, f)),
			math.rad(sorte:NextNumber(-f, f)),
			math.rad(sorte:NextNumber(-f, f))
		)
		tremor *= math.exp(-7 * dt)
	end
end)

local function tremer(ponto: Vector3, forca: number)
	local distancia = (workspace.CurrentCamera.CFrame.Position - ponto).Magnitude
	tremor = math.max(tremor, forca * math.clamp(1 - distancia / 130, 0, 1))
end

-- Golpes grandes clareiam a tela e abrem o campo de visão por um instante.
local cores = Instance.new("ColorCorrectionEffect")
cores.Name = "ImpactoHazama"
cores.Parent = Lighting
local campoNormal = workspace.CurrentCamera.FieldOfView

local function impactoNaTela(ponto: Vector3, forca: number)
	local distancia = (workspace.CurrentCamera.CFrame.Position - ponto).Magnitude
	local f = forca * math.clamp(1 - distancia / 120, 0, 1)
	if f < 0.1 then
		return
	end
	cores.Brightness = 0.28 * f
	cores.Contrast = 0.35 * f
	TweenService:Create(cores, TweenInfo.new(0.35), { Brightness = 0, Contrast = 0 }):Play()
	workspace.CurrentCamera.FieldOfView = campoNormal + 9 * f
	TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { FieldOfView = campoNormal }):Play()
end

-- Muda a cor do ar por alguns instantes: tarde dourada, céu de tempestade.
local vezDoTom = 0
local function tingir(onde: Vector3, cor: Color3, entra: number, fica: number, sai: number)
	if (workspace.CurrentCamera.CFrame.Position - onde).Magnitude > 150 then
		return
	end
	vezDoTom += 1
	local minha = vezDoTom
	TweenService:Create(cores, TweenInfo.new(entra), { TintColor = cor }):Play()
	task.delay(entra + fica, function()
		if vezDoTom == minha then
			TweenService:Create(cores, TweenInfo.new(sai), { TintColor = Color3.new(1, 1, 1) }):Play()
		end
	end)
end

local function som(onde: Vector3, volume: number, tom: number)
	if not Config.SomDosEfeitos then
		return
	end
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldPosition = onde
	local s = Instance.new("Sound")
	s.SoundId = "rbxasset://sounds/impact_explosion_03.mp3"
	s.Volume = volume
	s.PlaybackSpeed = tom * (0.92 + math.random() * 0.16)
	s.RollOffMaxDistance = 220
	s.RollOffMinDistance = 22
	s.Parent = a
	s:Play()
	Debris:AddItem(a, 3)
end

------------------------------------------------------------ peças básicas
local function peca(forma: Enum.PartType, tamanho: Vector3, onde: CFrame, cor: Color3, transparencia: number): Part
	local nova = Instance.new("Part")
	nova.Shape = forma
	nova.Size = tamanho
	nova.CFrame = onde
	nova.Color = cor
	nova.Material = Enum.Material.Neon
	nova.Transparency = transparencia
	nova.Anchored = true
	nova.CanCollide = false
	nova.CanQuery = false
	nova.CanTouch = false
	nova.CastShadow = false
	nova.Parent = pasta
	return nova
end

local function animar(o: Instance, tempo: number, fim: { [string]: any }, estilo: Enum.EasingStyle?, direcao: Enum.EasingDirection?)
	TweenService:Create(o, TweenInfo.new(tempo, estilo or Enum.EasingStyle.Quad, direcao or Enum.EasingDirection.Out), fim):Play()
end

local function luz(pai: Instance, cor: Color3, alcance: number, brilho: number): PointLight
	local nova = Instance.new("PointLight")
	nova.Color = cor
	nova.Range = alcance
	nova.Brightness = brilho
	nova.Parent = pai
	return nova
end

local function ponto(onde: Vector3): Attachment
	local novo = Instance.new("Attachment")
	novo.Parent = workspace.Terrain
	novo.WorldPosition = onde
	return novo
end

local function sequencia(pares: { { number } }): NumberSequence
	local chaves = {}
	for _, par in pares do
		table.insert(chaves, NumberSequenceKeypoint.new(par[1], par[2]))
	end
	return NumberSequence.new(chaves)
end

local FOGO = ColorSequence.new({
	ColorSequenceKeypoint.new(0, BRANCO),
	ColorSequenceKeypoint.new(0.25, AMARELO),
	ColorSequenceKeypoint.new(0.6, LARANJA),
	ColorSequenceKeypoint.new(1, VERMELHO),
})

local function particulas(pai: Instance, opcoes: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.LightInfluence = 0
	for nome, valor in opcoes do
		(e :: any)[nome] = valor
	end
	if Vfx.ehFolha(e.Texture) then
		e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	e.Parent = pai
	return e
end

local function brasas(tamanho: number, velocidade: number): { [string]: any }
	return {
		Texture = Vfx.tex("faisca"), Color = FOGO, LightEmission = 1, Brightness = 3,
		Size = sequencia({ { 0, tamanho }, { 1, 0 } }), Transparency = sequencia({ { 0, 0 }, { 0.7, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.4, 1.1), Speed = NumberRange.new(velocidade * 0.4, velocidade),
		SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -26, 0), Drag = 2, Rotation = NumberRange.new(0, 360),
	}
end

local function labaredas(tamanho: number, velocidade: number): { [string]: any }
	return {
		Texture = Vfx.tex("chama"), Color = FOGO, LightEmission = 0.9, Brightness = 2.5,
		Size = sequencia({ { 0, tamanho * 0.7 }, { 0.3, tamanho * 1.5 }, { 1, tamanho } }), Transparency = sequencia({ { 0, 0.1 }, { 0.7, 0.25 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.3, 0.65), Speed = NumberRange.new(velocidade * 0.3, velocidade),
		SpreadAngle = Vector2.new(180, 180), Drag = 3, Rotation = NumberRange.new(-25, 25), Acceleration = Vector3.new(0, 6, 0),
	}
end

local function fumaca(tamanho: number, cor: Color3, velocidade: number): { [string]: any }
	return {
		Texture = Vfx.tex("fumaca"), Color = ColorSequence.new(cor), LightEmission = 0, LightInfluence = 0.6,
		Size = sequencia({ { 0, tamanho * 0.5 }, { 1, tamanho * 1.6 } }), Transparency = sequencia({ { 0, 0.55 }, { 0.4, 0.65 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.8, 1.7), Speed = NumberRange.new(velocidade * 0.3, velocidade), SpreadAngle = Vector2.new(180, 180),
		Drag = 2.5, Acceleration = Vector3.new(0, 4, 0), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40),
	}
end

local function rajada(onde: Vector3, opcoes: { [string]: any }, quantas: number)
	local a = ponto(onde)
	particulas(a, opcoes):Emit(quantas)
	Debris:AddItem(a, 2.5)
end

local function clarao(onde: Vector3, cor: Color3, alcance: number, tempo: number)
	local a = ponto(onde)
	local l = luz(a, cor, alcance, 6)
	animar(l, tempo, { Brightness = 0 })
	Debris:AddItem(a, tempo + 0.1)
end

-- Labareda alta, em três tons empilhados: escuro atrás, laranja e miolo claro.
local function chamaViva(pai: Instance, tamanho: number, taxa: number): { ParticleEmitter }
	local p = Vfx.FOGO
	local lista: { ParticleEmitter } = {}
	for i, cor in { p.escuro, p.medio, p.claro } do
		local t = tamanho * (1.25 - i * 0.2)
		lista[i] = Vfx.fluxo(pai, {
			tex = "chama", cor = if i == 1 then cor else ColorSequence.new(cor, VERMELHO), tam = { { 0, t * 0.6 }, { 0.25, t }, { 1, t * 0.8 } }, vida = { 0.45, 0.8 },
			alfa = if i == 1 then { { 0, 0.35 }, { 1, 1 } } else { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } }, brilho = if i == 1 then 1 else 2.2, luz = if i == 1 then 0 else 0.4,
			z = (i - 2) * 0.4, vel = { tamanho * 0.5, tamanho }, abre = Vector2.new(9, 9), rot = { -12, 12 }, queda = Vector3.new(0, tamanho * 0.6, 0),
		}, if i == 1 then taxa * 0.5 else taxa)
	end
	return lista
end

local function chama(onde: Vector3, tamanho: number, duracao: number)
	local a = ponto(onde + Vector3.new(0, tamanho * 0.25, 0))
	local lista = chamaViva(a, tamanho * 0.7, 9)
	task.delay(duracao, function()
		for _, e in lista do
			e.Enabled = false
		end
	end)
	Debris:AddItem(a, duracao + 1)
end

local function disco(onde: Vector3, raio: number, cor: Color3, transparencia: number): Part
	return peca(Enum.PartType.Cylinder, Vector3.new(0.12, raio * 2, raio * 2), CFrame.new(onde + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90)), cor, transparencia)
end

local function onda(onde: Vector3, raio: number, cor: Color3, tempo: number)
	Vfx.anelNoChao(onde, raio, cor, tempo)
end

local function anel(onde: Vector3, raio: number, cor: Color3, grossura: number): { Part }
	local partes = {}
	local n = math.clamp(math.floor(raio * 2.4), 16, 44)
	for i = 1, n do
		local a = 2 * math.pi * i / n
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		table.insert(partes, peca(Enum.PartType.Block, Vector3.new(2 * math.pi * raio / n * 0.8, 0.15, grossura), CFrame.lookAlong(onde + dir * raio + Vector3.new(0, 0.2, 0), dir), cor, 0.1))
	end
	return partes
end

local function apagar(partes: { Part }, tempo: number)
	for _, p in partes do
		animar(p, tempo, { Transparency = 1 })
		Debris:AddItem(p, tempo + 0.1)
	end
end

local function pedras(onde: Vector3, quantas: number, forca: number)
	for _ = 1, quantas do
		local t = sorte:NextNumber(0.5, 1.6)
		local p = peca(Enum.PartType.Block, Vector3.new(t, t * 0.8, t), CFrame.new(onde + Vector3.new(sorte:NextNumber(-3, 3), 1, sorte:NextNumber(-3, 3))) * CFrame.Angles(sorte:NextNumber(0, 6), sorte:NextNumber(0, 6), 0), Color3.fromRGB(92, 88, 90), 0)
		p.Material = Enum.Material.Slate
		p.Anchored = false
		p.AssemblyLinearVelocity = Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(1.1, 2), sorte:NextNumber(-1, 1)) * forca
		p.AssemblyAngularVelocity = Vector3.new(sorte:NextNumber(-12, 12), sorte:NextNumber(-12, 12), 0)
		Debris:AddItem(p, 1.6)
	end
end

local function queimado(onde: Vector3, raio: number)
	local d = disco(onde, raio, Color3.fromRGB(26, 20, 18), 0.35)
	d.Material = Enum.Material.Slate
	task.delay(2, function()
		animar(d, 2, { Transparency = 1 })
	end)
	Debris:AddItem(d, 4.2)
end

-- Lâminas de luz que saem do centro, como um clarão de anime.
local function estilhacos(onde: Vector3, raio: number, cor: Color3, quantos: number)
	Vfx.riscos(onde, raio * 0.8, cor, quantos)
end

-- Pedaços incandescentes que voam com rastro e caem.
local function brasasVoando(onde: Vector3, quantas: number, forca: number)
	for _ = 1, quantas do
		local t = sorte:NextNumber(0.3, 0.7)
		local p = peca(Enum.PartType.Block, Vector3.one * t, CFrame.new(onde), LARANJA, 0)
		p.Anchored = false
		p.AssemblyLinearVelocity = Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(0.7, 1.7), sorte:NextNumber(-1, 1)) * forca
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, t / 2, 0), Vector3.new(0, -t / 2, 0)
		a.Parent, b.Parent = p, p
		local r = Instance.new("Trail")
		r.Attachment0, r.Attachment1 = a, b
		r.Color = FOGO
		r.LightEmission = 1
		r.FaceCamera = true
		r.Lifetime = 0.35
		r.Transparency = sequencia({ { 0, 0.1 }, { 1, 1 } })
		r.WidthScale = sequencia({ { 0, 1 }, { 1, 0 } })
		r.Parent = p
		animar(p, 1.1, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Debris:AddItem(p, 1.3)
	end
end

-- Fumaça quente: nasce laranja por dentro e escurece, no estilo da névoa do Koda.
local function fumacaQuente(tamanho: number, velocidade: number): { [string]: any }
	local f = fumaca(tamanho, BRANCO, velocidade)
	f.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, AMARELO),
		ColorSequenceKeypoint.new(0.16, LARANJA),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(96, 50, 40)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 34, 36)),
	})
	f.LightEmission = 0.25
	f.LightInfluence = 0.2
	f.Transparency = sequencia({ { 0, 0.15 }, { 0.35, 0.4 }, { 1, 1 } })
	f.Lifetime = NumberRange.new(0.9, 2)
	return f
end

-- Rachaduras de luz que correm pelo chão a partir do centro.
local function rachaduras(onde: Vector3, raio: number, cor: Color3, quantas: number, duracao: number)
	-- Com o pacote de texturas, um desenho só: nasce branco e esfria até o preto.
	local base, desenho = Vfx.decalque("racha", CFrame.new(onde + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, sorte:NextNumber(0, 6), 0), raio * 0.9, cor, 9)
	if base and desenho then
		animar(base, 0.14, { Size = Vector3.new(raio * 2.3, 0.05, raio * 2.3) })
		task.delay(0.15, animar, desenho, duracao, { Color3 = cor }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(duracao, animar, desenho, 0.9, { Color3 = Color3.new(0, 0, 0), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		Debris:AddItem(base, duracao + 1)
		return
	end
	local partes: { Part } = {}
	local function correr(de: Vector3, angulo: number, comprimento: number, largura: number, atraso: number, galho: boolean)
		local passos = if galho then 3 else 6
		local a = angulo
		for i = 1, passos do
			a += sorte:NextNumber(-0.5, 0.5)
			local ate = de + Vector3.new(math.cos(a), 0, math.sin(a)) * comprimento / passos
			local g = largura * (1 - (i - 1) / passos * 0.75)
			local p = peca(Enum.PartType.Block, Vector3.new(g, 0.14, (ate - de).Magnitude + g * 0.6), CFrame.lookAt((de + ate) / 2, ate), cor, 1)
			table.insert(partes, p)
			task.delay(atraso + i * 0.025, animar, p, 0.05, { Transparency = 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if not galho and i > 1 and math.random() < 0.55 then
				correr(ate, a + (if math.random() < 0.5 then 0.8 else -0.8), comprimento * 0.35, g * 0.6, atraso + i * 0.025, true)
			end
			de = ate
		end
	end
	for i = 1, quantas do
		correr(onde + Vector3.new(0, 0.18, 0), 2 * math.pi * i / quantas + sorte:NextNumber(-0.25, 0.25), raio * sorte:NextNumber(0.75, 1.1), math.clamp(raio * 0.05, 0.2, 0.7), 0, false)
	end
	task.delay(duracao, function()
		for _, p in partes do
			animar(p, 0.9, { Transparency = 1, Color = cor:Lerp(Color3.new(0, 0, 0), 0.7) })
			Debris:AddItem(p, 1)
		end
	end)
end

local function explosao(onde: Vector3, raio: number, forca: number, paleta: Vfx.Paleta?)
	Vfx.golpe(onde, raio * 0.62, paleta or Vfx.FOGO, { chamas = true, fumaca = raio > 4 })
	brasasVoando(onde, math.floor(3 + raio * 0.45), 22 + raio * 1.6)
	clarao(onde, LARANJA, raio * 5, 0.45)
	tremer(onde, forca)
	impactoNaTela(onde, math.min(1, forca / 2.4))
	som(onde, math.clamp(raio / 14, 0.25, 1), math.clamp(1.9 - raio * 0.07, 0.7, 1.7))
end

-- Círculo de invocação: dois anéis e duas estrelas girando em sentidos opostos.
-- "onde" aponta o eixo do círculo para cima (UpVector).
local function circuloMagico(onde: CFrame, raio: number, cor: Color3, duracao: number)
	local grande, desenhoGrande = Vfx.decalque("circulo", onde, raio * 2.1, cor, 2.6)
	if grande and desenhoGrande then
		local miolo, desenhoMiolo = Vfx.decalque("circulo", onde, raio, cor:Lerp(BRANCO, 0.5), 3)
		local nasceu = os.clock()
		local girar: RBXScriptConnection
		girar = RunService.RenderStepped:Connect(function()
			local t = os.clock() - nasceu
			if t > duracao + 0.3 then
				girar:Disconnect()
				grande:Destroy()
				if miolo then
					miolo:Destroy()
				end
				return
			end
			-- Abre passando um pouco do tamanho e assenta.
			local k = math.min(1, t / 0.28)
			local cresce = 1 + 2.7 * (k - 1) ^ 3 + 1.7 * (k - 1) ^ 2
			local some = math.max(1 - k, math.clamp((t - duracao) / 0.3, 0, 1))
			grande.Size = Vector3.new(raio * 2.1 * cresce, 0.05, raio * 2.1 * cresce)
			grande.CFrame = onde * CFrame.Angles(0, t * 0.9, 0)
			desenhoGrande.Transparency = some
			if miolo and desenhoMiolo then
				miolo.Size = Vector3.new(raio * cresce, 0.05, raio * cresce)
				miolo.CFrame = onde * CFrame.new(0, 0.06, 0) * CFrame.Angles(0, -t * 1.7, 0)
				desenhoMiolo.Transparency = some
			end
		end)
		return
	end
	local pecas: { { p: Part, base: CFrame, sentido: number } } = {}
	local function linha(a: Vector3, b: Vector3, largura: number, sentido: number, c: Color3)
		local meio = (a + b) / 2
		local base = CFrame.lookAlong(meio, b - a)
		table.insert(pecas, { p = peca(Enum.PartType.Block, Vector3.new(largura, 0.08, (b - a).Magnitude), onde * base, c, 1), base = base, sentido = sentido })
	end
	local function poligono(lados: number, r: number, pulo: number, sentido: number, largura: number, c: Color3)
		for i = 1, lados do
			local a, b = 2 * math.pi * i / lados, 2 * math.pi * (i + pulo) / lados
			linha(Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), Vector3.new(math.cos(b) * r, 0, math.sin(b) * r), largura, sentido, c)
		end
	end
	local g = math.max(0.1, raio * 0.028)
	poligono(24, raio, 1, 1, g * 1.5, cor)
	poligono(24, raio * 0.74, 1, -1, g, cor)
	poligono(6, raio * 0.74, 2, 1, g, BRANCO)
	poligono(8, raio * 0.4, 3, -1, g * 0.8, cor)
	for i = 1, 8 do
		local a = 2 * math.pi * i / 8
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		linha(dir * raio * 0.8, dir * raio * 0.94, g * 2.6, 1, BRANCO)
	end
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		local t = os.clock() - comeco
		if t > duracao + 0.35 then
			conexao:Disconnect()
			for _, x in pecas do
				x.p:Destroy()
			end
			return
		end
		local entrada = math.min(1, t / 0.22)
		local tamanho = 0.6 + 0.4 * (1 - (1 - entrada) ^ 3)
		local transparencia = math.max(1 - entrada, math.clamp((t - duracao) / 0.35, 0, 1), 0.05)
		for _, x in pecas do
			x.p.CFrame = onde * CFrame.Angles(0, t * 1.5 * x.sentido, 0) * (x.base.Rotation + x.base.Position * tamanho)
			x.p.Transparency = transparencia
		end
	end)
end

------------------------------------------------------------ mago
local function pontaDaVarinha(jogador: Player?): Vector3?
	return Varinha.ponta(jogador)
end

-- Gira um braço para a frente e para cima. Funciona em R6, em R15 e nas
-- juntas novas do Roblox (AnimationConstraint).
local repouso: { [Instance]: CFrame } = {}
-- Posição de descanso: braço erguido, segurando a varinha.
local DESCANSO = 52

local function braco(personagem: Model, lado: string, graus: number, tempo: number, estilo: Enum.EasingStyle?)
	if lado == "Right" then
		Varinha.apontar(personagem, graus ~= DESCANSO, tempo)
	end
	-- Com pose de corpo inteiro, quem mexe o ombro é o Movimento.
	if graus ~= DESCANSO and graus ~= 0 and Poses.atual(personagem) then
		return
	end
	local r15 = personagem:FindFirstChild(lado .. "Shoulder", true)
	local r6 = personagem:FindFirstChild(lado .. " Shoulder", true)
	local junta = r15 or r6
	if not junta then
		return
	end
	local alvo: Instance, campo = junta, "C0"
	if junta:IsA("AnimationConstraint") then
		if not junta.Attachment0 then
			return
		end
		alvo, campo = junta.Attachment0, "CFrame"
	elseif not junta:IsA("Motor6D") then
		return
	end
	local base = repouso[alvo] or (alvo :: any)[campo]
	repouso[alvo] = base
	local giro = if r15 then CFrame.Angles(math.rad(graus), 0, 0) else CFrame.Angles(0, 0, math.rad(if lado == "Right" then graus else -graus))
	if tempo <= 0 then
		(alvo :: any)[campo] = base * giro
	else
		animar(alvo, tempo, { [campo] = base * giro }, estilo or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end
end

local function conjurar(jogador: Player?, forte: boolean)
	local personagem = jogador and jogador.Character
	if not personagem then
		return
	end
	if not personagem:GetAttribute("PuxandoSol") then
		braco(personagem, "Right", 88, 0)
		task.delay(0.16, braco, personagem, "Right", DESCANSO, if forte then 0.6 else 0.3, Enum.EasingStyle.Quad)
	end
	local gema = pontaDaVarinha(jogador)
	if gema then
		Vfx.golpe(gema, if forte then 1.3 else 0.6, Vfx.FOGO, { chamas = forte })
		clarao(gema, AMARELO, if forte then 18 else 9, 0.2)
		if forte then
			local frente = personagem:GetPivot().LookVector
			circuloMagico(CFrame.lookAlong(gema + frente * 0.8, frente) * CFrame.Angles(math.rad(-90), 0, 0), 2, AMARELO, 0.35)
		end
	end
end

-- Asas de fogo: um osso curvo e dois andares de penas que afinam na ponta.
export type Asas = { mover: (abre: number, bate: number) -> (), sumir: (tempo: number) -> () }
local function asas(pai: Instance, escala: number, p: Vfx.Paleta): Asas
	type Pena = { f: Vfx.Viga, lado: number, raiz: Vector3, ang: number, tam: number, fase: number }
	local penas: { Pena } = {}
	local PULSO = Vector3.new(2.7, 2.5, 0)
	for _, lado in { -1, 1 } do
		local function por(raiz: Vector3, graus: number, tam: number, larg: number, fase: number)
			for camada = 1, 2 do
				local atras = camada == 1
				table.insert(penas, {
					lado = lado, raiz = raiz, ang = math.rad(graus), tam = tam * (if atras then 1.16 else 1), fase = fase,
					f = Vfx.fita(pai, CFrame.identity, CFrame.identity, {
						cor = if atras then ColorSequence.new(p.medio:Lerp(p.escuro, 0.35), p.escuro) else Vfx.esfria(p), larg = { larg * escala * (if atras then 1.5 else 0.95), larg * escala * 0.08 },
						alfa = if atras then { { 0, 0.35 }, { 0.7, 0.45 }, { 1, 1 } } else { { 0, 0.05 }, { 0.75, 0.1 }, { 1, 0.7 } }, brilho = if atras then 1 else 2.1, luz = if atras then 0.1 else 0.45, z = if atras then -0.2 else 0.1 + fase * 0.02, corre = 2,
					}),
				})
			end
		end
		-- Primárias: abrem em leque a partir do pulso.
		for i = 0, 5 do
			por(PULSO, 66 - i * 21, 5.6 - math.abs(i - 1.2) * 0.42, 1.15, i)
		end
		-- Secundárias: penduradas no osso.
		for i = 0, 4 do
			local k = 0.15 + i * 0.19
			por(PULSO * k + Vector3.new(0, 0.25, 0), -78 + i * 9, 2.5 + i * 0.42, 1.25, 6 + i)
		end
		-- O osso.
		por(Vector3.zero, 43, 3.9, 0.85, 12)
	end
	return {
		mover = function(abre: number, bate: number)
			local agora = os.clock()
			for _, x in penas do
				-- Fechada, as penas se juntam para baixo; aberta, vira leque.
				local ang = -1.2 + (x.ang + 1.2) * abre
				local tam = x.tam * (0.35 + 0.65 * abre) * escala
				local raiz = x.raiz * escala * (0.3 + 0.7 * abre)
				local onda2 = math.sin(agora * 7 + x.fase * 0.8) * 0.06
				local dobra = CFrame.new(x.lado * 0.45 * escala, 0.9 * escala, 0.7) * CFrame.Angles(0, x.lado * -(0.3 + bate * 0.5), x.lado * bate * 0.45)
				local d1, d2 = ang + 0.3, ang - 0.4 + onda2
				local ponta = raiz + Vector3.new(math.cos(ang + onda2), math.sin(ang + onda2), 0) * tam
				local function vira(v: Vector3): Vector3
					return Vector3.new(v.X * x.lado, v.Y, v.Z)
				end
				x.f.a.CFrame = dobra * Vfx.rumo(vira(raiz), vira(Vector3.new(math.cos(d1), math.sin(d1), 0.02)))
				x.f.b.CFrame = dobra * Vfx.rumo(vira(ponta), vira(Vector3.new(math.cos(d2), math.sin(d2), 0.02)))
				x.f.viga.CurveSize0, x.f.viga.CurveSize1 = tam * 0.33, tam * 0.33
			end
		end,
		sumir = function(tempo: number)
			for _, x in penas do
				animar(x.f.viga, tempo, { Width0 = 0, Width1 = 0 })
				Debris:AddItem(x.f.viga, tempo + 0.05)
				Debris:AddItem(x.f.a, tempo + 0.05)
				Debris:AddItem(x.f.b, tempo + 0.05)
			end
		end,
	}
end

------------------------------------------------------------ projéteis
local voando: { [number]: { parte: Part, conexao: RBXScriptConnection } } = {}

local function encerrar(id: number)
	local p = voando[id]
	if p then
		voando[id] = nil
		p.conexao:Disconnect()
		p.parte.Transparency = 1
		for _, filho in p.parte:GetDescendants() do
			if filho:IsA("ParticleEmitter") or filho:IsA("Trail") or filho:IsA("Light") then
				filho.Enabled = false
			elseif filho:IsA("BasePart") then
				filho.Transparency = 1
			end
		end
		Debris:AddItem(p.parte, 0.8)
	end
end

local E: { [string]: (any) -> () } = {}

function E.Projetil(d)
	if d.tipo == "BolaDeFogo" and E.BolaVoa then
		E.BolaVoa(d)
		return
	end
	local grande = d.tipo == "BolaDeFogo"
	local forca: number = d.forca or 0
	conjurar(d.autor, grande and forca > 0.6)
	local inicio: Vector3 = pontaDaVarinha(d.autor) or d.origem
	local destino: Vector3 = d.origem + d.direcao * d.alcance
	local rumo = (destino - inicio).Unit
	local tamanho = if grande then Vector3.one * (2 + forca * 2.4) else Vector3.new(0.35, 0.35, 1.8) * (1 + forca * 0.9)
	local parte = peca(if grande then Enum.PartType.Ball else Enum.PartType.Block, tamanho, CFrame.lookAlong(inicio, rumo), if grande or forca > 0 then BRANCO else AMARELO, 0)
	luz(parte, LARANJA, if grande then 18 + forca * 12 else 8, 3)

	local function rastro(pai: Instance, meia: number, vida: number)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, meia, 0), Vector3.new(0, -meia, 0)
		a.Parent, b.Parent = pai, pai
		local r = Instance.new("Trail")
		r.Attachment0, r.Attachment1 = a, b
		r.Color = FOGO
		r.LightEmission = 1
		r.FaceCamera = true
		r.Lifetime = vida
		r.Transparency = sequencia({ { 0, 0.1 }, { 1, 1 } })
		r.WidthScale = sequencia({ { 0, 1 }, { 1, 0 } })
		r.Parent = pai
	end
	rastro(parte, if grande then 1 + forca * 1.3 else 0.25 + forca * 0.3, if grande then 0.35 else 0.16)

	-- Casca de fogo e três brasas girando em volta da bola.
	local espiral: { Part } = {}
	local casca: Part? = nil
	if grande then
		parte.Size = tamanho * 0.62
		local fora = peca(Enum.PartType.Ball, tamanho * 1.45, CFrame.new(inicio), LARANJA, 1)
		fora.Parent = parte
		casca = fora
		local r = tamanho.X
		Vfx.fluxo(parte, { tex = "brilho", cor = Vfx.FOGO.medio, tam = { { 0, r * 3.4 }, { 1, r * 2.8 } }, vida = { 0.15 }, alfa = { { 0, 0.35 }, { 1, 0.6 } }, brilho = 1.6, luz = 1, z = -0.5, preso = true }, 22)
		Vfx.fluxo(parte, { tex = "estouro", cor = AMARELO, tam = { { 0, r * 1.3 }, { 1, r * 2.2 } }, vida = { 0.16 }, brilho = 2.4, luz = 0.5, z = 0.6, preso = true }, 18)
		for i = 1, 3 do
			espiral[i] = peca(Enum.PartType.Ball, Vector3.one * (0.5 + forca * 0.3), CFrame.new(inicio), AMARELO, 0)
			rastro(espiral[i], 0.25 + forca * 0.15, 0.28)
			espiral[i].Parent = parte
		end
		local f = fumacaQuente(3 + forca * 2.6, 2)
		f.Rate = 75
		f.Lifetime = NumberRange.new(0.4, 0.9)
		particulas(parte, f)
		local l = labaredas(3.4 + forca * 2.6, 4)
		l.Rate = 90
		particulas(parte, l)
	end

	local andou, total = 0, (destino - inicio).Magnitude
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function(dt)
		andou += d.velocidade * dt
		parte.CFrame = CFrame.lookAlong(inicio + rumo * andou, rumo) * CFrame.Angles(0, 0, andou * 0.25)
		if casca then
			casca.CFrame = parte.CFrame
			casca.Size = tamanho * (1.45 + math.sin(andou * 0.9) * 0.12)
		end
		for i, bola in espiral do
			local a = andou * 0.22 + i * math.pi * 2 / 3
			local r = 1.9 + forca * 2
			bola.CFrame = CFrame.lookAlong(inicio + rumo * andou, rumo) * CFrame.new(math.cos(a) * r, math.sin(a) * r, 0.4)
		end
		if andou >= total then
			encerrar(d.id)
		end
	end)
	voando[d.id] = { parte = parte, conexao = conexao }
end

function E.Impacto(d)
	if d.tipo == "BolaDeFogo" and E.BolaBate then
		E.BolaBate(d)
		return
	end
	encerrar(d.id)
	local forca: number = d.forca or 0
	local onde: Vector3 = d.ponto - d.direcao * 0.6
	if d.tipo == "BolaDeFogo" then
		explosao(onde, d.area, 0.5 + forca * 1.1)
		if forca > 0.6 then
			onda(onde - Vector3.new(0, 1, 0), d.area * 1.5, AMARELO, 0.4)
			Vfx.arcos(onde, d.area * 0.8, LARANJA, 5, 0.45)
			task.delay(0.16, Vfx.golpe, onde + Vector3.new(0, d.area * 0.3, 0), d.area * 0.45, Vfx.FOGO, { chamas = true, semClarao = true })
			circuloMagico(CFrame.lookAlong(onde, d.direcao) * CFrame.Angles(math.rad(-90), 0, 0), d.area * 0.6, LARANJA, 0.18)
		end
	else
		Vfx.golpe(onde, 1.1 + forca * 1.4, Vfx.FOGO, { chamas = forca > 0 })
		clarao(onde, LARANJA, 8 + forca * 8, 0.15)
		if forca > 0 then
			tremer(onde, 0.2)
			som(onde, 0.22, 1.9)
		end
	end
	if d.reforcado then
		estilhacos(onde, d.area + 5, Color3.fromRGB(255, 80, 40), 12)
	end
end

------------------------------------------------------------ habilidades
function E.ChuvaDeCinzas(d)
	conjurar(d.autor, true)
	local fundo = disco(d.ponto, d.raio, VERMELHO, 0.82)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), d.raio, LARANJA, d.duracao + 0.5)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 40, 0)), d.raio * 0.8, AMARELO, d.duracao + 0.5)
	local ate = os.clock() + d.duracao + 0.3
	-- Nuvem de carvão no alto e flocos de cinza caindo devagar.
	tingir(d.ponto, Color3.fromRGB(255, 226, 206), 0.4, d.duracao - 0.2, 0.8)
	local nuvem = peca(Enum.PartType.Block, Vector3.new(d.raio * 2, 1, d.raio * 2), CFrame.new(d.ponto + Vector3.new(0, 41, 0)), LARANJA, 1)
	local fuligem = fumaca(11, Color3.fromRGB(44, 38, 40), 3)
	fuligem.Rate = 45
	fuligem.LightInfluence = 1
	fuligem.Acceleration = Vector3.zero
	local cinza = {
		Texture = FAISCA, Color = ColorSequence.new(Color3.fromRGB(190, 180, 176), Color3.fromRGB(96, 88, 88)), LightEmission = 0, LightInfluence = 0.7,
		Size = sequencia({ { 0, 0.3 }, { 1, 0.15 } }), Transparency = sequencia({ { 0, 0.1 }, { 0.8, 0.3 }, { 1, 1 } }),
		Lifetime = NumberRange.new(3, 4), Speed = NumberRange.new(8, 13), EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(16, 16), RotSpeed = NumberRange.new(-120, 120), Rate = 95,
	}
	local emissores = { particulas(nuvem, fuligem), particulas(nuvem, cinza) }
	task.delay(d.duracao, function()
		for _, e in emissores do
			e.Enabled = false
		end
		Debris:AddItem(nuvem, 4)
	end)
	task.spawn(function()
		while os.clock() < ate do
			local ang, dist = sorte:NextNumber(0, 2 * math.pi), math.sqrt(sorte:NextNumber()) * d.raio
			local alvo: Vector3 = d.ponto + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
			local alto = alvo + Vector3.new(sorte:NextNumber(-6, 6), 38, sorte:NextNumber(-6, 6))
			local t = sorte:NextNumber(0.8, 1.7)
			local pedra = peca(Enum.PartType.Ball, Vector3.one * t, CFrame.new(alto), AMARELO, 0)
			local f = labaredas(t * 1.6, 2)
			f.Rate = 45
			local rastro = particulas(pedra, f)
			animar(pedra, 0.42, { Position = alvo }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(0.42, function()
				pedra.Transparency = 1
				rastro.Enabled = false
				Vfx.golpe(alvo + Vector3.new(0, 0.6, 0), t * 1.1, Vfx.CINZA, { fumaca = true, semClarao = true })
				rachaduras(alvo, t * 2.4, LARANJA, 3, 0.8)
				rajada(alvo + Vector3.new(0, 0.5, 0), brasas(0.4, 22), 7)
				tremer(alvo, 0.14)
				Debris:AddItem(pedra, 0.7)
			end)
			task.wait(0.07)
		end
		-- O último meteoro.
		local alto: Vector3 = d.ponto + Vector3.new(0, 44, 0)
		local ultimo = peca(Enum.PartType.Ball, Vector3.one * 5, CFrame.new(alto), BRANCO, 0)
		local f = fumacaQuente(6, 4)
		f.Rate = 90
		local rastroFinal = particulas(ultimo, f)
		animar(ultimo, 0.38, { Position = d.ponto }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.wait(0.38)
		ultimo.Transparency = 1
		rastroFinal.Enabled = false
		Debris:AddItem(ultimo, 1.5)
		explosao(d.ponto + Vector3.new(0, 1, 0), d.raio * 0.85, 1.4, Vfx.CINZA)
		for i = 1, 4 do
			task.delay(0.08 * i, Vfx.fumaca, d.ponto + Vector3.new(0, i * 5, 0), 4 + i, Vfx.CINZA, 6)
		end
		onda(d.ponto, d.raio * 1.2, LARANJA, 0.45)
		pedras(d.ponto, 8, 26)
		rachaduras(d.ponto, d.raio, LARANJA, 8, 2.2)
		apagar({ fundo }, 0.3)
		queimado(d.ponto, d.raio * 0.8)
	end)
end

-- Correntes saem do peito do mago em todas as direções e prendem quem está perto.
function E.Asas(d)
	local personagem: Model = d.quem
	local raiz = personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return
	end
	local c = Config.AsasDeBrasa
	local pe: Vector3 = raiz.Position - Vector3.new(0, 2.8, 0)
	explosao(pe, 5, 0.7)
	onda(pe, 9, AMARELO, 0.4)
	Vfx.arcos(pe + Vector3.new(0, 1.5, 0), 6, AMARELO, 5, 0.5)
	-- Coluna de riscos que sobe junto com o mago.
	Vfx.camada(pe, { tex = "risco", cor = AMARELO, tam = { { 0, 5 }, { 1, 0 } }, vida = { 0.25, 0.5 }, n = 16, brilho = 3, luz = 0.7, vel = { 60, 120 }, freio = 4, abre = Vector2.new(10, 10), espreme = { { 0, 2 }, { 1, 2.4 } }, modo = Enum.ParticleOrientation.VelocityParallel, rot = { 0 } })
	circuloMagico(CFrame.new(pe), 5, AMARELO, 0.6)

	if d.autor == Players.LocalPlayer then
		local a = Instance.new("Attachment")
		a.Parent = raiz
		local sustento = Instance.new("LinearVelocity")
		sustento.Name = "SustentoDasAsas"
		sustento.Attachment0 = a
		sustento.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
		sustento.LineDirection = Vector3.yAxis
		sustento.LineVelocity = c.subida
		sustento.MaxForce = 1e6
		sustento.Parent = raiz
		task.delay(c.tempoDaSubida, function()
			sustento.LineVelocity = c.descida
		end)
		task.spawn(function()
			local fim = os.clock() + d.tempo
			task.wait(0.3)
			while os.clock() < fim and personagem:GetAttribute("AsasAtivas") do
				task.wait()
			end
			sustento:Destroy()
			a:Destroy()
		end)
	end

	local par = asas(raiz, 1, Vfx.FOGO)
	-- Chamas soltas nas pontas, para as asas não parecerem recortadas.
	local pontas: { Attachment } = {}
	for _, lado in { -1, 1 } do
		for k = 1, 2 do
			local a = Instance.new("Attachment")
			a.Position = Vector3.new(lado * (1.6 + k * 1.7), 1.2 + k * 1.5, 1.2)
			a.Parent = raiz
			table.insert(pontas, a)
			Vfx.fluxo(a, { tex = "chama", cor = ColorSequence.new(Vfx.FOGO.claro, Vfx.FOGO.medio), tam = { { 0, 1 }, { 0.3, 2.4 }, { 1, 1.2 } }, vida = { 0.3, 0.55 }, brilho = 2.1, luz = 0.5, vel = { 1, 4 }, rot = { -20, 20 }, z = -0.4 }, 12)
		end
	end
	-- Brasas em forma de pena caem de vez em quando.
	task.spawn(function()
		task.wait(0.35)
		while raiz.Parent and personagem:GetAttribute("AsasAtivas") do
			local lado = if math.random() < 0.5 then 1 else -1
			Vfx.camada((raiz.CFrame * CFrame.new(lado * sorte:NextNumber(2, 6), sorte:NextNumber(0, 4), 1.5)).Position, { tex = "risco", cor = ColorSequence.new(AMARELO, VERMELHO), tam = { { 0, 1.5 }, { 1, 0.6 } }, vida = { 1, 1.5 }, brilho = 2.4, luz = 0.6, vel = { 1, 3 }, queda = Vector3.new(0, -7, 0), giro = { -160, 160 }, n = 1 })
			task.wait(0.09)
		end
	end)
	local calor = particulas(raiz, brasas(0.45, 8))
	calor.Rate = 40
	local brilho = luz(raiz, LARANJA, 24, 3)
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		local t = os.clock() - comeco
		if t > d.tempo or not raiz.Parent or (t > 0.4 and not personagem:GetAttribute("AsasAtivas")) then
			conexao:Disconnect()
			calor.Enabled = false
			brilho:Destroy()
			Debris:AddItem(calor, 1.2)
			for _, x in pontas do
				for _, filho in x:GetChildren() do
					if filho:IsA("ParticleEmitter") then
						filho.Enabled = false
					end
				end
				Debris:AddItem(x, 0.8)
			end
			par.sumir(0.35)
			return
		end
		local k = math.min(1, t / 0.24)
		local abrir = 1 + 2.7 * (k - 1) ^ 3 + 1.7 * (k - 1) ^ 2
		par.mover(abrir, math.sin(t * (if t < 0.45 then 16 else 6.5)) * (if t < 0.45 then 0.9 else 0.5))
	end)
end

function E.Mergulho(d)
	local personagem: Model = d.quem
	local raiz = personagem:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not raiz then
		return
	end
	if d.autor == Players.LocalPlayer then
		local sustento = raiz:FindFirstChild("SustentoDasAsas")
		if sustento then
			sustento:Destroy()
		end
		local rumo: Vector3 = d.ponto + Vector3.new(0, 3, 0) - raiz.Position
		local a = Instance.new("Attachment")
		a.Parent = raiz
		local queda = Instance.new("LinearVelocity")
		queda.Attachment0 = a
		queda.MaxForce = 1e6
		queda.VectorVelocity = if rumo.Magnitude > 0.5 then rumo.Unit * rumo.Magnitude / d.tempo else Vector3.new(0, -40, 0)
		queda.Parent = raiz
		task.delay(d.tempo, function()
			queda:Destroy()
			a:Destroy()
			raiz.AssemblyLinearVelocity = Vector3.zero
		end)
	end
	local alvo = anel(d.ponto, d.raio, AMARELO, 0.5)
	task.delay(d.tempo, apagar, alvo, 0.15)
	local cometa = Vfx.base(raiz.CFrame)
	local rumoDaQueda: Vector3 = d.ponto + Vector3.new(0, 3, 0) - raiz.Position
	rumoDaQueda = if rumoDaQueda.Magnitude > 0.5 then rumoDaQueda.Unit else -Vector3.yAxis
	-- Bico de fogo na frente e línguas compridas escorrendo para trás.
	for i = 1, 8 do
		local a = i * math.pi / 4
		local fora = Vector3.new(math.cos(a), math.sin(a), 0)
		for camada = 1, 2 do
			Vfx.fita(cometa, Vfx.rumo(Vector3.new(0, 0, -4.2), fora + Vector3.new(0, 0, -0.2)), Vfx.rumo(fora * 1.6 + Vector3.new(0, 0, 8 + (i % 3) * 2), Vector3.zAxis - fora * 0.2), { cor = if camada == 1 then Vfx.FOGO.escuro else Vfx.esfria(Vfx.FOGO), larg = { if camada == 1 then 2.6 else 1.7, 0.1 }, alfa = if camada == 1 then { { 0, 0.4 }, { 1, 1 } } else nil, curva = { 4, 5 }, brilho = if camada == 1 then 1 else 2.2, z = camada * 0.3, corre = 4 })
		end
	end
	local f = fumacaQuente(5, 3)
	f.Rate = 60
	f.Lifetime = NumberRange.new(0.4, 0.8)
	local rastro = particulas(cometa, f)
	local l = labaredas(4, 5)
	l.Rate = 70
	local fogo = particulas(cometa, l)
	Vfx.fluxo(cometa, { tex = "risco", cor = AMARELO, tam = { { 0, 6 }, { 1, 1 } }, vida = { 0.12, 0.22 }, brilho = 3, luz = 0.8, vel = { 40, 70 }, rumo = Enum.NormalId.Back, abre = Vector2.new(25, 25), espreme = { { 0, 2 }, { 1, 2.4 } }, modo = Enum.ParticleOrientation.VelocityParallel, rot = { 0 } }, 60)
	luz(cometa, LARANJA, 34, 4)
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		cometa.CFrame = CFrame.lookAlong(raiz.Position, rumoDaQueda)
		if os.clock() - comeco > d.tempo + 0.05 then
			conexao:Disconnect()
			rastro.Enabled = false
			fogo.Enabled = false
			for _, o in cometa:GetChildren() do
				if o:IsA("Beam") or o:IsA("ParticleEmitter") then
					o.Enabled = false
				end
			end
			Debris:AddItem(cometa, 1.4)
		end
	end)
end

-- Cacos do Manto voando até o alvo em curva.
function E.Cacos(d)
	local inicio = d.autor and d.autor.Character and d.autor.Character:GetPivot().Position
	if not inicio then
		return
	end
	conjurar(d.autor, true)
	for i = 1, d.quantos do
		local a = 2 * math.pi * i / d.quantos
		local de = inicio + Vector3.new(math.cos(a) * 4, 1, math.sin(a) * 4)
		local curva = de + Vector3.new(math.cos(a) * 9, sorte:NextNumber(4, 11), math.sin(a) * 9)
		local caco = peca(Enum.PartType.Block, Vector3.new(0.9, 0.25, 2.3), CFrame.new(de), if i % 2 == 0 then AMARELO else LARANJA, 0)
		local f = labaredas(1.6, 2)
		f.Rate = 55
		local rastro = particulas(caco, f)
		local total = 0.35 + i * 0.06
		local comeco = os.clock()
		local conexao: RBXScriptConnection
		conexao = RunService.RenderStepped:Connect(function()
			local k = math.min(1, (os.clock() - comeco) / total)
			local fim: Vector3 = if d.alvo and d.alvo.Parent then d.alvo:GetPivot().Position else d.ponto
			local e = k * k
			local agora = de:Lerp(curva, e):Lerp(curva:Lerp(fim, e), e)
			local passo = agora - caco.Position
			caco.CFrame = if passo.Magnitude > 0.01 then CFrame.lookAlong(agora, passo) else CFrame.new(agora)
			if k >= 1 then
				conexao:Disconnect()
				rastro.Enabled = false
				caco.Transparency = 1
				Debris:AddItem(caco, 0.8)
				Vfx.golpe(fim, 1.8, Vfx.FOGO, { chamas = true, semClarao = true })
				tremer(fim, 0.18)
			end
		end)
	end
end

-- Explosão em volta do mago: fim do Mergulho e do Manto.
function E.Chegada(d)
	local pe: Vector3 = d.ponto - Vector3.new(0, 2.6, 0)
	explosao(d.ponto, d.raio * 0.8, 1)
	Vfx.arcos(d.ponto, d.raio * 0.7, LARANJA, 7, 0.5)
	rachaduras(pe, d.raio * 0.8, LARANJA, 7, 1.4)
	onda(pe, d.raio * 1.1, AMARELO, 0.35)
	for i = 1, 8 do
		local a = 2 * math.pi * i / 8
		task.delay(0.03, chama, pe + Vector3.new(math.cos(a), 0, math.sin(a)) * d.raio * 0.7, 7, 0.4)
	end
end

function E.Anel(d)
	conjurar(d.autor, true)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), d.raio, LARANJA, d.duracao)
	local fundo = disco(d.ponto, d.raio, VERMELHO, 0.78)
	onda(d.ponto, d.raio * 1.3, AMARELO, 0.4)
	tremer(d.ponto, 0.8)
	task.delay(d.duracao - 0.28, Vfx.implosao, d.ponto + Vector3.new(0, 4, 0), d.raio * 0.8, Vfx.FOGO, 0.28)
	-- Três fitas de fogo sobem em espiral e viram um tornado.
	for i = 1, 3 do
		local fita = peca(Enum.PartType.Ball, Vector3.one * 1.1, CFrame.new(d.ponto), AMARELO, 0)
		local cima, baixo = Instance.new("Attachment"), Instance.new("Attachment")
		cima.Position, baixo.Position = Vector3.new(0, 1.5, 0), Vector3.new(0, -1.5, 0)
		cima.Parent, baixo.Parent = fita, fita
		local r = Instance.new("Trail")
		r.Attachment0, r.Attachment1 = cima, baixo
		r.Color = FOGO
		r.LightEmission = 1
		r.Lifetime = 0.55
		r.Transparency = sequencia({ { 0, 0.15 }, { 1, 1 } })
		r.Parent = fita
		local nasceu = os.clock()
		local girar: RBXScriptConnection
		girar = RunService.RenderStepped:Connect(function()
			local k = (os.clock() - nasceu) / d.duracao
			if k >= 1 then
				girar:Disconnect()
				fita.Transparency = 1
				Debris:AddItem(fita, 0.7)
				return
			end
			local volta = (os.clock() - nasceu) * (6 + k * 7) + i * 2 * math.pi / 3
			local alto = ((os.clock() - nasceu) * 0.9 + i / 3) % 1
			local r2 = d.raio * (0.25 + alto * 0.7) * (1 - math.max(0, k - 0.55) * 1.6)
			fita.CFrame = CFrame.new(d.ponto + Vector3.new(math.cos(volta) * r2, 1 + alto * (8 + k * 14), math.sin(volta) * r2))
		end)
	end
	-- As chamas giram e se fecham até o centro.
	local pontos: { Attachment } = {}
	for i = 1, 16 do
		local a = ponto(d.ponto)
		chamaViva(a, 5.5, 12)
		pontos[i] = a
	end
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		local t = (os.clock() - comeco) / d.duracao
		local r = d.raio * (1 - math.max(0, t - 0.55) / 0.45 * 0.92)
		for i, a in pontos do
			local ang = 2 * math.pi * i / #pontos + t * 7
			a.WorldPosition = d.ponto + Vector3.new(math.cos(ang) * r, 0.2, math.sin(ang) * r)
		end
		if t >= 1 then
			conexao:Disconnect()
			for _, a in pontos do
				a:Destroy()
			end
			explosao(d.ponto + Vector3.new(0, 2, 0), d.raio * 1.2, 2)
			Vfx.arcos(d.ponto + Vector3.new(0, 2, 0), d.raio, LARANJA, 7, 0.6)
			onda(d.ponto, d.raio * 1.6, AMARELO, 0.5)
			pedras(d.ponto, 10, 32)
			queimado(d.ponto, d.raio * 0.8)
			rachaduras(d.ponto, d.raio * 1.2, LARANJA, 9, 2.4)
			apagar({ fundo }, 0.2)
		end
	end)
	task.spawn(function()
		while conexao.Connected do
			local a, r = sorte:NextNumber(0, 2 * math.pi), sorte:NextNumber(0, d.raio * 0.85)
			rajada(d.ponto + Vector3.new(math.cos(a) * r, 0.5, math.sin(a) * r), fumacaQuente(3.4, 9), 5)
			task.wait(0.12)
		end
	end)
end

function E.Coracao(d)
	conjurar(d.autor, true)
	for _, personagem in d.quem do
		local raiz = personagem:FindFirstChild("HumanoidRootPart")
		if raiz then
			onda(raiz.Position - Vector3.new(0, 2.8, 0), 9, AMARELO, 0.5)
			circuloMagico(CFrame.new(raiz.Position - Vector3.new(0, 2.8, 0)), 5, AMARELO, 0.8)
			estilhacos(raiz.Position, 5, AMARELO, 8)
			-- Um coração de brasas bate acima da cabeça; cada batida solta um pulso.
			local pontos: { Part } = {}
			for i = 1, 20 do
				pontos[i] = peca(Enum.PartType.Ball, Vector3.one * 0.24, raiz.CFrame, if i % 2 == 0 then AMARELO else Color3.fromRGB(255, 96, 70), 0)
			end
			local comeco = os.clock()
			local ultima = 0
			local bater: RBXScriptConnection
			bater = RunService.RenderStepped:Connect(function()
				local t = os.clock() - comeco
				if t > d.duracao or not raiz.Parent then
					bater:Disconnect()
					apagar(pontos, 0.3)
					return
				end
				local fase = t % 0.85
				local tamanho = 0.062 * (1 + math.exp(-fase * 9) * 0.45 + math.exp(-math.abs(fase - 0.22) * 16) * 0.25)
				local camera = workspace.CurrentCamera.CFrame
				local olhar = CFrame.lookAlong(raiz.Position + Vector3.new(0, 4.6, 0), camera.LookVector)
				for i, p in pontos do
					local a = 2 * math.pi * i / #pontos
					local x = 16 * math.sin(a) ^ 3
					local y = 13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)
					p.CFrame = olhar * CFrame.new(x * tamanho, y * tamanho, 0)
				end
				local batida = math.floor(t / 0.85)
				if batida ~= ultima then
					ultima = batida
					onda(raiz.Position - Vector3.new(0, 2.8, 0), 6, LARANJA, 0.5)
				end
			end)
			local s = brasas(0.4, 7)
			s.Rate = 26
			s.Acceleration = Vector3.new(0, 9, 0)
			local aura = particulas(raiz, s)
			local ar = Vfx.fluxo(raiz, { tex = "meia", cor = LARANJA, tam = { { 0, 3 }, { 0.6, 8 }, { 1, 9 } }, vida = { 0.8 }, alfa = { { 0, 1 }, { 0.3, 0.35 }, { 1, 1 } }, brilho = 1.8, luz = 0.8, abre = Vector2.new(14, 14), modo = Enum.ParticleOrientation.VelocityPerpendicular, giro = { 300, 420 }, vel = { 2, 4 }, preso = true }, 5)
			task.delay(d.duracao, function()
				ar.Enabled = false
			end)
			Debris:AddItem(ar, d.duracao + 1)
			local l = luz(raiz, AMARELO, 12, 2)
			local contorno = Instance.new("Highlight")
			contorno.FillTransparency = 1
			contorno.OutlineColor = AMARELO
			contorno.DepthMode = Enum.HighlightDepthMode.Occluded
			contorno.Parent = personagem
			task.delay(d.duracao, function()
				aura.Enabled = false
			end)
			Debris:AddItem(l, d.duracao)
			Debris:AddItem(contorno, d.duracao)
			Debris:AddItem(aura, d.duracao + 1.2)
		end
	end
end

function E.Manto(d)
	conjurar(d.autor, true)
	local personagem: Model = d.quem
	local cupula = peca(Enum.PartType.Ball, Vector3.one, CFrame.new(personagem:GetPivot().Position), LARANJA, 0.35)
	cupula.Material = Enum.Material.ForceField
	animar(cupula, 0.3, { Size = Vector3.one * 9 }, Enum.EasingStyle.Back)
	Vfx.implosao(personagem:GetPivot().Position, 3.2, Vfx.FOGO, 0.22)
	local cacos: { Part } = {}
	for i = 1, 10 do
		cacos[i] = peca(Enum.PartType.Block, Vector3.new(1.5, 2.3, 0.18), CFrame.new(personagem:GetPivot().Position), if i % 2 == 0 then AMARELO else LARANJA, 0.25)
	end
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		local t = os.clock() - comeco
		local escudo = (personagem:GetAttribute("Escudo") :: number?) or 0
		if t > d.duracao or not personagem.Parent or (t > 0.5 and escudo <= 0) then
			conexao:Disconnect()
			if personagem.Parent and escudo <= 0 and t < d.duracao - 0.1 then
				rajada(personagem:GetPivot().Position, brasas(0.6, 26), 30)
			end
			apagar(cacos, 0.25)
			apagar({ cupula }, 0.25)
			return
		end
		local centro = personagem:GetPivot().Position
		local raio = 4 * math.min(1, t * 5)
		cupula.CFrame = CFrame.new(centro)
		for i, caco in cacos do
			local a = 2 * math.pi * i / #cacos + t * 2.6
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			caco.CFrame = CFrame.lookAlong(centro + dir * raio + Vector3.new(0, math.sin(t * 3 + i * 1.7) * 0.9, 0), dir)
		end
	end)
end

------------------------------------------------------------ mira das áreas
-- Mostra no chão onde a habilidade vai cair enquanto a tecla está apertada.
local previa: Model? = nil
function Efeitos.mostrarPrevia(onde: CFrame, raio: number, muro: Vector3?, pronto: boolean)
	local modelo = previa
	if not modelo then
		local novo = Instance.new("Model")
		local centro = peca(Enum.PartType.Block, Vector3.one * 0.2, CFrame.identity, AMARELO, 1)
		if muro then
			peca(Enum.PartType.Block, Vector3.new(muro.X, 0.15, muro.Z), CFrame.new(0, 0.25, 0), AMARELO, 0.45).Parent = novo
		else
			for _, p in anel(Vector3.zero, raio, AMARELO, 0.5) do
				p.Parent = novo
			end
			disco(Vector3.zero, raio, AMARELO, 0.86).Parent = novo
			disco(Vector3.zero, 0.7, BRANCO, 0.2).Parent = novo
		end
		centro.Parent = novo
		novo.PrimaryPart = centro
		novo.Parent = pasta
		previa = novo
		modelo = novo
	end
	if modelo then
		modelo:PivotTo(onde)
		for _, p in modelo:GetChildren() do
			if p:IsA("BasePart") then
				p.Color = if pronto then AMARELO else PERIGO
			end
		end
	end
end

function Efeitos.esconderPrevia()
	if previa then
		previa:Destroy()
		previa = nil
	end
end

-- Brasas se juntando na varinha enquanto a Lança carrega.
function Efeitos.carregando(jogador: Player, carga: number)
	local gema = pontaDaVarinha(jogador)
	if gema then
		local dir = Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(-1, 1), sorte:NextNumber(-1, 1)).Unit
		local p = peca(Enum.PartType.Ball, Vector3.one * (0.2 + carga * 0.25), CFrame.new(gema + dir * (2 + carga * 1.5)), if carga >= 1 then BRANCO else AMARELO, 0.1)
		animar(p, 0.18, { Position = gema, Size = Vector3.one * 0.05 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Debris:AddItem(p, 0.2)
	end
end

function Efeitos.cargaCheia(jogador: Player)
	local gema = pontaDaVarinha(jogador)
	if gema then
		estilhacos(gema, 2.6, AMARELO, 8)
		clarao(gema, AMARELO, 16, 0.25)
	end
end

-- Chamado quando um personagem nasce: levanta o braço da varinha.
function Efeitos.empunhar(personagem: Model)
	for _ = 1, 8 do
		if not personagem.Parent then
			return
		end
		if not personagem:GetAttribute("PuxandoSol") then
			braco(personagem, "Right", DESCANSO, 0.2)
		end
		task.wait(0.8)
	end
end

------------------------------------------------------------ movimento
function Efeitos.poeira(onde: Vector3, tamanho: number)
	rajada(onde, fumaca(tamanho, Color3.fromRGB(168, 158, 144), 3 + tamanho * 2), math.floor(3 + tamanho * 2))
end

function Efeitos.saltoNoAr(onde: Vector3)
	circuloMagico(CFrame.new(onde), 2, BRANCO, 0.12)
	onda(onde, 3.5, BRANCO, 0.25)
	rajada(onde, fumaca(1.4, Color3.fromRGB(230, 230, 236), 8), 6)
end

-- Riscos de vento e rastro na esquiva.
function Efeitos.vento(personagem: Model, direcao: Vector3)
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	if not raiz or not raiz:IsA("BasePart") then
		return
	end
	Efeitos.poeira(raiz.Position - Vector3.new(0, 2.8, 0), 1.8)
	task.spawn(function()
		for _ = 1, 9 do
			local lado = Vector3.new(sorte:NextNumber(-1.6, 1.6), sorte:NextNumber(-2, 2.2), sorte:NextNumber(-1.6, 1.6))
			local risco = peca(Enum.PartType.Block, Vector3.new(0.07, 0.07, sorte:NextNumber(2, 4.5)), CFrame.lookAlong(raiz.Position + lado - direcao * 2, direcao), Color3.fromRGB(236, 240, 246), 0.35)
			animar(risco, 0.25, { Transparency = 1, Size = Vector3.new(0.02, 0.02, 5) })
			Debris:AddItem(risco, 0.3)
			task.wait(0.025)
		end
	end)
end

-- Vultos da esquiva: cópias do corpo, na cor da magia, que ficam para trás e somem.
function Efeitos.vultos(personagem: Model)
	local jogador = game:GetService("Players"):GetPlayerFromCharacter(personagem)
	local magia = (jogador and (jogador:GetAttribute("Magia") :: string?)) or "Fogo"
	local cor = Config.CorDoElemento[magia] or AMARELO
	task.spawn(function()
		for vez = 1, 5 do
			if not personagem.Parent then
				return
			end
			for _, o in personagem:GetChildren() do
				if o:IsA("BasePart") and o.Transparency < 1 and o.Name ~= "HumanoidRootPart" then
					local c = o:Clone()
					for _, filho in c:GetChildren() do
						if not filho:IsA("SpecialMesh") then
							filho:Destroy()
						end
					end
					c.Anchored = true
					c.CanCollide = false
					c.CanQuery = false
					c.CanTouch = false
					c.CastShadow = false
					c.Material = Enum.Material.Neon
					c.Color = cor
					c.Transparency = 0.6 + vez * 0.04
					if c:IsA("MeshPart") then
						c.TextureID = ""
					end
					c.Parent = pasta
					animar(c, 0.32, { Transparency = 1 })
					Debris:AddItem(c, 0.34)
				end
			end
			task.wait(0.055)
		end
	end)
end

-- Usado por EfeitosTrovao e pelos próximos elementos.
Efeitos.ferramentas = {
	pasta = pasta, sorte = sorte, peca = peca, animar = animar, luz = luz, sequencia = sequencia, particulas = particulas, fumaca = fumaca,
	rajada = rajada, clarao = clarao, disco = disco, onda = onda, anel = anel, apagar = apagar, pedras = pedras,
	circuloMagico = circuloMagico, pontaDaVarinha = pontaDaVarinha, braco = braco, tremer = tremer, impactoNaTela = impactoNaTela,
	som = som, rachaduras = rachaduras, tingir = tingir, FAISCA = FAISCA, DESCANSO = DESCANSO,
	estilhacos = estilhacos, fumacaQuente = fumacaQuente, chama = chama, ponto = ponto, asas = asas,
	conjurar = conjurar, chamaViva = chamaViva, explosao = explosao, brasas = brasas, labaredas = labaredas, queimado = queimado,
}

function Efeitos.registrar(nome: string, desenhar: (any) -> ())
	E[nome] = desenhar
end

function Efeitos.tocar(nome: string, dados: any)
	local f = E[nome]
	if f then
		Poses.doEfeito(nome, dados)
		f(dados)
	end
end

return Efeitos
