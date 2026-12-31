--!strict
-- Base dos efeitos: cada golpe é uma pilha de camadas com tempos diferentes.
-- 0 s clarão | 0,03 s forma principal com cópia escura atrás | 0,05 s riscos,
-- anel, chamas e fumaça | depois só sobra o resíduo.

local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local Malhas = require(script.Parent:WaitForChild("Malhas"))

local Vfx = {}

------------------------------------------------------------ texturas
-- Importe as imagens da pasta "texturas" no Asset Manager: o jogo as encontra
-- pelo nome. Se preferir, cole aqui o número de cada imagem.
local IDS: { [string]: number } = {
	-- hz_chama = 0,
}

local R = "rbxasset://textures/particles/"
-- Texturas do próprio Roblox, usadas enquanto o pacote não estiver importado.
local RESERVA: { [string]: string } = {
	hz_chama = R .. "fire_main.dds", hz_fumaca = R .. "smoke_main.dds", hz_estouro = R .. "sparkles_main.dds",
	hz_anel = R .. "explosion01_shockwave_main.dds", hz_brilho = R .. "explosion01_implosion_main.dds", hz_flare = R .. "sparkles_main.dds",
	hz_risco = R .. "sparkles_main.dds", hz_faisca = R .. "sparkles_main.dds", hz_meia = R .. "explosion01_shockwave_main.dds",
	hz_raio = "", hz_circulo = "", hz_racha = "", hz_fita = "",
}
local QUADROS = { hz_chama = true, hz_fumaca = true, hz_estouro = true, hz_raio = true }

local atuais: { [string]: string } = table.clone(RESERVA)
local folhas: { [string]: boolean } = {}

function Vfx.tex(nome: string): string
	return atuais["hz_" .. nome]
end

function Vfx.tem(nome: string): boolean
	return atuais["hz_" .. nome] ~= RESERVA["hz_" .. nome]
end

function Vfx.ehFolha(textura: string): boolean
	return folhas[textura] == true
end

task.spawn(function()
	local achadas = 0
	for nome in RESERVA do
		local uri = if IDS[nome] then "rbxassetid://" .. IDS[nome] else "rbxgameasset://Images/" .. nome
		local boa = false
		pcall(function()
			ContentProvider:PreloadAsync({ uri :: any }, function(_, estado)
				boa = estado == Enum.AssetFetchStatus.Success
			end)
		end)
		if boa then
			achadas += 1
			atuais[nome] = uri
			if QUADROS[nome] then
				folhas[uri] = true
			end
		end
	end
	print(string.format("[Hazama] Texturas dos efeitos: %d de 13 encontradas.%s", achadas, if achadas < 13 then " Tudo bem: as formas principais são malhas 3D e não dependem delas." else ""))
end)

------------------------------------------------------------ paletas
export type Paleta = { branco: Color3, claro: Color3, medio: Color3, escuro: Color3, fumaca: Color3 }
local rgb = Color3.fromRGB
Vfx.FOGO = { branco = rgb(255, 244, 214), claro = rgb(255, 190, 80), medio = rgb(255, 96, 30), escuro = rgb(24, 7, 4), fumaca = rgb(74, 56, 52) } :: Paleta
Vfx.CINZA = { branco = rgb(255, 226, 190), claro = rgb(255, 140, 70), medio = rgb(200, 70, 40), escuro = rgb(16, 12, 12), fumaca = rgb(92, 86, 86) } :: Paleta
Vfx.SOL = { branco = rgb(255, 252, 232), claro = rgb(255, 224, 120), medio = rgb(255, 160, 50), escuro = rgb(50, 16, 4), fumaca = rgb(120, 84, 60) } :: Paleta
Vfx.TROVAO = { branco = rgb(240, 250, 255), claro = rgb(130, 215, 255), medio = rgb(90, 120, 255), escuro = rgb(8, 6, 28), fumaca = rgb(52, 56, 82) } :: Paleta
Vfx.VIOLETA = { branco = rgb(250, 240, 255), claro = rgb(190, 150, 255), medio = rgb(130, 80, 255), escuro = rgb(18, 4, 34), fumaca = rgb(60, 50, 84) } :: Paleta
Vfx.GELO = { branco = rgb(246, 252, 255), claro = rgb(168, 222, 255), medio = rgb(84, 160, 255), escuro = rgb(8, 18, 44), fumaca = rgb(150, 178, 204) } :: Paleta
Vfx.NEVOA = { branco = rgb(244, 255, 252), claro = rgb(150, 236, 226), medio = rgb(64, 160, 166), escuro = rgb(6, 26, 32), fumaca = rgb(156, 184, 184) } :: Paleta
Vfx.FERRO = { branco = rgb(255, 236, 200), claro = rgb(255, 150, 60), medio = rgb(226, 66, 24), escuro = rgb(20, 8, 6), fumaca = rgb(96, 84, 82) } :: Paleta
Vfx.DRAGAO = { branco = rgb(255, 240, 206), claro = rgb(255, 158, 58), medio = rgb(226, 40, 24), escuro = rgb(26, 5, 8), fumaca = rgb(66, 46, 50) } :: Paleta
Vfx.TEMPO = { branco = rgb(255, 252, 232), claro = rgb(255, 218, 112), medio = rgb(214, 142, 44), escuro = rgb(30, 14, 6), fumaca = rgb(110, 92, 72) } :: Paleta
Vfx.JUIZO = { branco = rgb(255, 255, 246), claro = rgb(255, 232, 140), medio = rgb(110, 180, 255), escuro = rgb(10, 8, 30), fumaca = rgb(60, 62, 84) } :: Paleta

------------------------------------------------------------ camadas
local function curva(pares: { { number } }): NumberSequence
	local chaves = {}
	for _, par in pares do
		table.insert(chaves, NumberSequenceKeypoint.new(par[1], par[2]))
	end
	return NumberSequence.new(chaves)
end

local SOME = { { 0, 0 }, { 0.35, 0 }, { 1, 1 } }

export type Camada = {
	tex: string, cor: Color3 | ColorSequence, tam: { { number } }, vida: { number }, n: number?, atraso: number?,
	alfa: { { number } }?, brilho: number?, luz: number?, cena: number?, z: number?, vel: { number }?, freio: number?, queda: Vector3?,
	abre: Vector2?, rumo: Enum.NormalId?, rot: { number }?, giro: { number }?, espreme: { { number } }?, modo: Enum.ParticleOrientation?, ritmo: number?, preso: boolean?,
}

local function emissor(pai: Instance, c: Camada): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	local textura = Vfx.tex(c.tex)
	e.Texture = textura
	if folhas[textura] then
		e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	e.Color = if typeof(c.cor) == "Color3" then ColorSequence.new(c.cor) else c.cor
	e.Size = curva(c.tam)
	e.Transparency = curva(c.alfa or SOME)
	e.Lifetime = NumberRange.new(c.vida[1], c.vida[2] or c.vida[1])
	-- Velocidade zero esconde partículas deitadas no chão.
	local vel = c.vel or { 0.01 }
	e.Speed = NumberRange.new(vel[1], vel[2] or vel[1])
	e.Brightness = c.brilho or 1
	e.LightEmission = c.luz or 0
	e.LightInfluence = c.cena or 0
	e.ZOffset = c.z or 0
	e.Drag = c.freio or 0
	e.Acceleration = c.queda or Vector3.zero
	e.SpreadAngle = c.abre or Vector2.new(180, 180)
	e.EmissionDirection = c.rumo or Enum.NormalId.Top
	local rot = c.rot or { 0, 360 }
	e.Rotation = NumberRange.new(rot[1], rot[2] or rot[1])
	local giro = c.giro or { 0 }
	e.RotSpeed = NumberRange.new(giro[1], giro[2] or giro[1])
	if c.espreme then
		e.Squash = curva(c.espreme)
	end
	e.Orientation = c.modo or Enum.ParticleOrientation.FacingCamera
	e.TimeScale = c.ritmo or 1
	e.LockedToPart = c.preso == true
	e.Rate = 0
	e.Parent = pai
	return e
end

-- Sem rastro preto: as cópias escuras só valem quando existe textura para elas.
local function preta(cor: Color3 | ColorSequence): boolean
	return typeof(cor) == "Color3" and cor.R + cor.G + cor.B < 0.42
end

-- Solta uma camada uma vez. "onde" é um ponto do mundo ou uma peça.
function Vfx.camada(onde: Vector3 | Instance, c: Camada)
	if Vfx.tex(c.tex) == "" or (preta(c.cor) and not Vfx.tem(c.tex)) then
		return
	end
	task.delay(c.atraso or 0, function()
		local pai: Instance
		if typeof(onde) == "Vector3" then
			local a = Instance.new("Attachment")
			a.Parent = workspace.Terrain
			a.WorldPosition = onde
			pai = a
		else
			pai = onde
			if not pai.Parent then
				return
			end
		end
		local e = emissor(pai, c)
		e:Emit(c.n or 1)
		local tempo = (c.vida[2] or c.vida[1]) / (c.ritmo or 1) + 0.2
		Debris:AddItem(if typeof(onde) == "Vector3" then pai else e, tempo)
	end)
end

-- Camada contínua; quem chama desliga com "Enabled = false".
function Vfx.fluxo(pai: Instance, c: Camada, porSegundo: number): ParticleEmitter
	local e = emissor(pai, c)
	e.Rate = if Vfx.tex(c.tex) == "" then 0 else porSegundo
	return e
end

local PLANO = Enum.ParticleOrientation.VelocityPerpendicular
local RUMO = Enum.ParticleOrientation.VelocityParallel

-- Anel deitado que corre pelo chão.
function Vfx.anelNoChao(onde: Vector3, raio: number, cor: Color3, tempo: number)
	Vfx.camada(onde + Vector3.new(0, 0.35, 0), { tex = "anel", cor = cor, tam = { { 0, raio * 0.3 }, { 0.35, raio * 1.7 }, { 1, raio * 2.4 } }, vida = { tempo }, brilho = 2.5, luz = 0.8, abre = Vector2.zero, modo = PLANO })
	Vfx.camada(onde + Vector3.new(0, 0.3, 0), { tex = "anel", cor = Color3.new(0, 0, 0), tam = { { 0, raio * 0.25 }, { 0.4, raio * 1.6 }, { 1, raio * 2.2 } }, vida = { tempo * 1.1 }, alfa = { { 0, 0.55 }, { 1, 1 } }, abre = Vector2.zero, modo = PLANO })
end

-- Riscos rápidos que saem do centro e freiam.
function Vfx.riscos(onde: Vector3, raio: number, cor: Color3, quantos: number, p: Paleta?)
	Vfx.camada(onde, { tex = "risco", cor = cor, tam = { { 0, raio * 0.9 }, { 1, 0 } }, vida = { 0.14, 0.34 }, n = quantos, atraso = 0.04, brilho = 3, luz = 0.7, z = 0.6, vel = { raio * 6, raio * 15 }, freio = 9, espreme = { { 0, 1.6 }, { 1, 2.4 } }, modo = RUMO, rot = { 0 } })
	if p then
		Vfx.camada(onde, { tex = "risco", cor = p.escuro, tam = { { 0, raio * 1.1 }, { 1, 0 } }, vida = { 0.18, 0.36 }, n = math.ceil(quantos / 3), atraso = 0.05, z = 0.2, vel = { raio * 6, raio * 13 }, freio = 9, espreme = { { 0, 1.2 }, { 1, 2 } }, modo = RUMO, rot = { 0 } })
	end
end

function Vfx.clarao(onde: Vector3, raio: number, p: Paleta)
	Vfx.camada(onde, { tex = "brilho", cor = p.branco, tam = { { 0, raio * 4.5 }, { 1, raio * 2 } }, vida = { 0.11 }, alfa = { { 0, 0 }, { 1, 1 } }, brilho = 3, luz = 1, z = 1.5 })
	Vfx.camada(onde, { tex = "brilho", cor = p.medio, tam = { { 0, raio * 6 }, { 1, raio * 4 } }, vida = { 0.3 }, alfa = { { 0, 0.45 }, { 1, 1 } }, brilho = 1.2, luz = 1, z = -1 })
	Vfx.camada(onde, { tex = "flare", cor = p.branco, tam = { { 0, raio * 6 }, { 1, 0 } }, vida = { 0.13 }, alfa = { { 0, 0 }, { 1, 0 } }, brilho = 3, luz = 1, z = 2, rot = { -12, 12 } })
end

function Vfx.fumaca(onde: Vector3, raio: number, p: Paleta, quantas: number)
	-- A de dentro leva a cor do golpe e escurece; a de fora é cinza, iluminada pela cena.
	Vfx.camada(onde, { tex = "fumaca", cor = ColorSequence.new({ ColorSequenceKeypoint.new(0, p.claro), ColorSequenceKeypoint.new(0.18, p.medio), ColorSequenceKeypoint.new(0.5, p.escuro:Lerp(p.fumaca, 0.4)), ColorSequenceKeypoint.new(1, p.escuro) }), tam = { { 0, raio * 0.8 }, { 0.2, raio * 1.3 }, { 1, raio * 1.6 } }, vida = { 0.7, 1.2 }, alfa = { { 0, 0.05 }, { 0.5, 0.2 }, { 1, 1 } }, n = math.ceil(quantas / 2), atraso = 0.05, z = -0.6, vel = { raio * 3, raio * 7 }, freio = 7, queda = Vector3.new(0, 5, 0), giro = { -30, 30 }, ritmo = 0.85 })
	Vfx.camada(onde, { tex = "fumaca", cor = p.fumaca, tam = { { 0, raio }, { 0.2, raio * 1.5 }, { 1, raio * 2 } }, vida = { 1.1, 1.8 }, alfa = { { 0, 0.15 }, { 0.5, 0.35 }, { 1, 1 } }, n = math.floor(quantas / 2), atraso = 0.08, cena = 0.7, z = -1.4, vel = { raio * 4, raio * 8 }, freio = 7, queda = Vector3.new(0, 4, 0), giro = { -20, 20 }, ritmo = 0.8 })
end

-- estilo: chamas, raios, fumaca, semClarao (tudo opcional).
-- O golpe completo. "raio" é o tamanho do miolo em studs.
function Vfx.golpe(onde: Vector3, raio: number, p: Paleta, estilo: any)
	if not estilo.semClarao then
		Vfx.clarao(onde, raio, p)
	end
	-- Fundo escuro: sem ele, as cores claras viram uma mancha só.
	Vfx.camada(onde, { tex = "brilho", cor = p.escuro, tam = { { 0, raio * 3 }, { 1, raio * 4.2 } }, vida = { 0.32 }, alfa = { { 0, 0.25 }, { 1, 1 } }, atraso = 0.03, z = -2 })
	local estrela = { { 0, raio * 1.6 }, { 0.3, raio * 2.9 }, { 1, raio * 3.3 } }
	Vfx.camada(onde, { tex = "estouro", cor = p.escuro, tam = { { 0, raio * 2 }, { 0.3, raio * 3.3 }, { 1, raio * 3.7 } }, vida = { 0.24 }, atraso = 0.03, z = 0.3, n = 2 })
	Vfx.camada(onde, { tex = "estouro", cor = p.claro, tam = estrela, vida = { 0.2, 0.24 }, atraso = 0.03, z = 0.6, n = 2, brilho = 3, luz = 0.35 })
	Vfx.camada(onde, { tex = "estouro", cor = p.branco, tam = { { 0, raio }, { 1, raio * 2 } }, vida = { 0.13 }, atraso = 0.03, z = 1.2, brilho = 3, luz = 0.5 })
	Vfx.riscos(onde, raio, p.claro, math.floor(6 + raio * 1.4), p)
	Vfx.camada(onde, { tex = "faisca", cor = ColorSequence.new(p.branco, p.medio), tam = { { 0, 0 }, { 0.1, 0.25 + raio * 0.05 }, { 1, 0 } }, vida = { 0.5, 1.3 }, alfa = { { 0, 0 }, { 0.8, 0 }, { 1, 1 } }, n = math.floor(6 + raio * 2), atraso = 0.05, brilho = 4, luz = 1, vel = { raio * 3, raio * 11 }, freio = 4, queda = Vector3.new(0, -20, 0) })
	if estilo.chamas then
		for i, cor in { p.medio, p.claro } do
			Vfx.camada(onde, { tex = "chama", cor = ColorSequence.new({ ColorSequenceKeypoint.new(0, cor), ColorSequenceKeypoint.new(0.6, p.medio), ColorSequenceKeypoint.new(1, p.escuro) }), tam = { { 0, raio * 0.8 }, { 0.25, raio * 1.6 }, { 1, raio * 1.2 } }, vida = { 0.35, 0.65 }, alfa = { { 0, 0 }, { 1, 0 } }, n = math.floor(3 + raio * 0.5), atraso = 0.03, brilho = 2.4, luz = 0.35, z = i * 0.2, vel = { raio * 1.5, raio * 4 }, freio = 5, rumo = Enum.NormalId.Top, abre = Vector2.new(75, 75), rot = { -35, 35 }, queda = Vector3.new(0, 8, 0) })
		end
	end
	if estilo.raios then
		for i, cor in { p.claro, p.branco } do
			Vfx.camada(onde, { tex = "raio", cor = cor, tam = { { 0, raio * (2.6 - i * 0.6) }, { 1, raio * (3.4 - i * 0.6) } }, vida = { 0.16, 0.42 }, alfa = { { 0, 0 }, { 0.75, 0 }, { 1, 1 } }, n = if i == 1 then 5 else 2, atraso = 0.02, brilho = 3, luz = 0.8, z = 0.8 })
		end
	end
	if estilo.chamas and raio > 1.8 then
		Vfx.estouro(onde, raio, p, math.clamp(math.floor(4 + raio * 0.7), 5, 11), estilo.fumaca)
	end
	if estilo.fumaca then
		Vfx.fumaca(onde, raio, p, math.floor(6 + raio * 0.8))
	end
end

-- Antes do golpe: a luz é sugada para o centro.
function Vfx.implosao(onde: Vector3, raio: number, p: Paleta, tempo: number)
	Vfx.camada(onde, { tex = "anel", cor = p.claro, tam = { { 0, raio * 4 }, { 1, 0 } }, vida = { tempo }, alfa = { { 0, 1 }, { 0.3, 0.1 }, { 1, 0 } }, brilho = 2.5, luz = 0.8, z = 0.5 })
	Vfx.camada(onde, { tex = "anel", cor = p.escuro, tam = { { 0, raio * 5 }, { 1, raio } }, vida = { tempo * 1.05 }, alfa = { { 0, 1 }, { 0.5, 0.3 }, { 1, 0.1 } }, z = -0.5 })
	Vfx.camada(onde, { tex = "flare", cor = p.branco, tam = { { 0, 0 }, { 1, raio * 2.4 } }, vida = { tempo }, alfa = { { 0, 0.6 }, { 1, 0 } }, brilho = 3, luz = 1, z = 1, giro = { 320 } })
end

-- Arcos de lua que giram em volta do ponto.
function Vfx.arcos(onde: Vector3, raio: number, cor: Color3, quantos: number, tempo: number)
	Vfx.camada(onde, { tex = "meia", cor = cor, tam = { { 0, raio * 0.6 }, { 0.4, raio * 2 }, { 1, raio * 2.4 } }, vida = { tempo * 0.7, tempo }, n = quantos, brilho = 2.4, luz = 0.6, modo = PLANO, abre = Vector2.new(70, 70), giro = { 380, 620 } })
end

------------------------------------------------------------ desenhos no chão
-- Peça invisível com um decalque: círculo mágico, rachadura.
function Vfx.decalque(nome: string, onde: CFrame, tamanho: number, cor: Color3, forca: number): (Part?, Decal?)
	local textura = Vfx.tex(nome)
	if textura == "" then
		return nil, nil
	end
	local p = Instance.new("Part")
	p.Size = Vector3.new(tamanho, 0.05, tamanho)
	p.CFrame = onde
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	local d = Instance.new("Decal")
	d.Face = Enum.NormalId.Top
	d.Texture = textura
	-- Cor acima de 1 faz o desenho brilhar.
	d.Color3 = Color3.new(cor.R * forca, cor.G * forca, cor.B * forca)
	d.Parent = p
	p.Parent = workspace:FindFirstChild("EfeitosLocais") or workspace
	return p, d
end

------------------------------------------------------------ fitas
-- Fita de luz entre dois pontos: afina na ponta e muda de cor no caminho.
-- É a peça principal de penas, juba, funis e cortes. Substitui os blocos.
export type Fita = {
	cor: Color3 | ColorSequence, larg: { number }, alfa: { { number } }?, curva: { number }?, brilho: number?, luz: number?, z: number?,
	corre: number?, lisa: boolean?, partes: number?,
}
export type Viga = { viga: Beam, a: Attachment, b: Attachment }

-- Cor que esfria: branco na raiz, escuro na ponta.
function Vfx.esfria(p: Paleta): ColorSequence
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, p.branco), ColorSequenceKeypoint.new(0.22, p.claro), ColorSequenceKeypoint.new(0.62, p.medio), ColorSequenceKeypoint.new(1, p.medio:Lerp(p.escuro, 0.55)) })
end

-- O eixo X do encaixe aponta para onde a curva sai.
function Vfx.rumo(onde: Vector3, direcao: Vector3): CFrame
	return CFrame.lookAlong(onde, direcao) * CFrame.Angles(0, math.pi / 2, 0)
end

function Vfx.fita(pai: Instance, de: CFrame, ate: CFrame, f: Fita): Viga
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.CFrame, b.CFrame = de, ate
	a.Parent, b.Parent = pai, pai
	local v = Instance.new("Beam")
	v.Attachment0, v.Attachment1 = a, b
	v.Color = if typeof(f.cor) == "Color3" then ColorSequence.new(f.cor) else f.cor
	v.Transparency = curva(f.alfa or { { 0, 0 }, { 0.6, 0.1 }, { 1, 1 } })
	v.Width0, v.Width1 = f.larg[1], f.larg[2]
	local c = f.curva or { 0, 0 }
	v.CurveSize0, v.CurveSize1 = c[1], c[2] or c[1]
	v.Segments = f.partes or 10
	v.FaceCamera = true
	v.Brightness = f.brilho or 1.6
	v.LightEmission = f.luz or 0.4
	v.LightInfluence = 0
	v.ZOffset = f.z or 0
	v.Texture = if f.lisa then "" else Vfx.tex("fita")
	v.TextureMode = Enum.TextureMode.Stretch
	v.TextureLength = 1
	v.TextureSpeed = f.corre or 1.4
	if preta(f.cor) then
		v.Enabled = false
	end
	v.Parent = pai
	return { viga = v, a = a, b = b }
end

-- Peça invisível que segura encaixes no mundo.
function Vfx.base(onde: CFrame): Part
	local p = Instance.new("Part")
	p.Size = Vector3.one * 0.2
	p.CFrame = onde
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = workspace:FindFirstChild("EfeitosLocais") or workspace
	return p
end

function Vfx.enquanto(duracao: number, passo: (t: number, dt: number) -> (), fim: (() -> ())?)
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - comeco
		if t >= duracao then
			conexao:Disconnect()
			if fim then
				fim()
			end
			return
		end
		passo(t, dt)
	end)
end

-- Arco de corte: a ponta corre na frente e a cauda vem atrás, como espadada.
-- "plano": o corte acontece no chão desse CFrame, com -Z para a frente.
function Vfx.corte(plano: CFrame, raio: number, de: number, ate: number, largura: number, p: Paleta, tempo: number)
	local base = Vfx.base(plano)
	local camadas = {}
	for i, x in { { p.escuro, 1.5, 0.35, 0, -0.5 }, { p.claro, 1, 0, 0.6, 0 }, { p.branco, 0.36, 0, 0.8, 0.4 } } do
		local cor, l, alfa = x[1] :: Color3, largura * (x[2] :: number), x[3] :: number
		local o = { luz = x[4] :: number, z = x[5] :: number, brilho = if i == 1 then 1 else 2.6 }
		camadas[i] = {
			l = l,
			atras = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = cor, larg = { 0, l }, alfa = { { 0, 1 }, { 0.5, alfa }, { 1, alfa } }, brilho = o.brilho, luz = o.luz, z = o.z }),
			frente = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = cor, larg = { l, 0 }, alfa = { { 0, alfa }, { 1, alfa } }, brilho = o.brilho, luz = o.luz, z = o.z }),
		}
	end
	local VIRA = CFrame.Angles(0, 0, if ate > de then math.pi else 0)
	local function lugar(a: number, r: number): CFrame
		return CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * VIRA
	end
	Vfx.enquanto(tempo, function(t)
		local k = t / tempo
		local ponta = de + (ate - de) * (1 - (1 - math.min(1, k * 2.4)) ^ 2)
		local cauda = de + (ate - de) * math.max(0, k * 1.5 - 0.5) ^ 1.3
		local meio = cauda + (ponta - cauda) * 0.66
		local fino = math.min(1, (1 - k) * 1.8)
		for _, c in camadas do
			for _, par in { { c.atras, cauda, meio }, { c.frente, meio, ponta } } do
				local v = par[1] :: Viga
				local x, y = par[2] :: number, par[3] :: number
				v.a.CFrame, v.b.CFrame = lugar(x, raio), lugar(y, raio)
				local puxa = 4 / 3 * math.tan(math.abs(y - x) / 4) * raio
				v.viga.CurveSize0, v.viga.CurveSize1 = puxa, puxa
			end
			c.atras.viga.Width1, c.frente.viga.Width0 = c.l * fino, c.l * fino
		end
	end, function()
		base:Destroy()
	end)
end

-- Cortina de luz em volta de um círculo: três faixas empilhadas, cada vez mais
-- fracas. "n" é o número de arcos por faixa.
export type Cortina = { base: Part, mudar: (raio: number, altura: number) -> (), sumir: (tempo: number) -> () }
function Vfx.cortina(onde: Vector3, raio: number, altura: number, cor: Color3, forca: number, n: number?): Cortina
	local base = Vfx.base(CFrame.new(onde))
	local quantos = n or 8
	local vigas: { { v: Viga, i: number, faixa: number, alfa: number } } = {}
	for faixa = 0, 2 do
		local alfa = 1 - forca * (1 - faixa * 0.36)
		for i = 1, quantos do
			table.insert(vigas, { i = i, faixa = faixa, alfa = alfa, v = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = cor:Lerp(Color3.new(1, 1, 1), if faixa == 0 then 0.35 else 0), larg = { 1, 1 }, alfa = { { 0, alfa }, { 1, alfa } }, brilho = 1.8, luz = 0.7, partes = 6, corre = 0.8 }) })
		end
	end
	local passo = 2 * math.pi / quantos
	local function mudar(r: number, h: number)
		local puxa = 4 / 3 * math.tan(passo / 4) * r
		for _, x in vigas do
			local a0, a1 = passo * x.i, passo * (x.i + 1)
			local alto = h * (0.12 + x.faixa * 0.3)
			x.v.a.CFrame = Vfx.rumo(Vector3.new(math.cos(a0) * r, alto, math.sin(a0) * r), Vector3.new(-math.sin(a0), 0, math.cos(a0)))
			x.v.b.CFrame = Vfx.rumo(Vector3.new(math.cos(a1) * r, alto, math.sin(a1) * r), Vector3.new(-math.sin(a1), 0, math.cos(a1)))
			x.v.viga.CurveSize0, x.v.viga.CurveSize1 = puxa, puxa
			local g = h * (0.34 + x.faixa * 0.2)
			x.v.viga.Width0, x.v.viga.Width1 = g, g
		end
	end
	mudar(raio, altura)
	return {
		base = base, mudar = mudar,
		sumir = function(tempo: number)
			Vfx.enquanto(tempo, function(t)
				for _, x in vigas do
					x.v.viga.Transparency = NumberSequence.new(x.alfa + (1 - x.alfa) * t / tempo)
				end
			end, function()
				base:Destroy()
			end)
		end,
	}
end

-- Aro de luz feito de arcos. Muda de tamanho a cada quadro.
export type Aro = { base: Part, mudar: (raio: number, largura: number) -> () }
function Vfx.aro(cor: Color3, claro: Color3, arcos: number?): Aro
	local base = Vfx.base(CFrame.identity)
	local N = arcos or 6
	local lista: { { i: number, k: number, v: Viga } } = {}
	for k, x in { { cor, 0.3, 0.1 }, { claro, 0, 0.4 } } do
		for i = 1, N do
			local alfa = x[2] :: number
			table.insert(lista, { i = i, k = k, v = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = x[1] :: Color3, larg = { 1, 1 }, alfa = { { 0, alfa }, { 1, alfa } }, brilho = 2.2, luz = 0.6, z = x[3] :: number, corre = 2, partes = 8 }) })
		end
	end
	local passo = 2 * math.pi / N
	return {
		base = base,
		mudar = function(r: number, largura: number)
			local puxa = 4 / 3 * math.tan(passo / 4) * r
			for _, x in lista do
				local a, b = passo * x.i, passo * (x.i + 1)
				x.v.a.CFrame = Vfx.rumo(Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), Vector3.new(-math.sin(a), 0, math.cos(a)))
				x.v.b.CFrame = Vfx.rumo(Vector3.new(math.cos(b) * r, 0, math.sin(b) * r), Vector3.new(-math.sin(b), 0, math.cos(b)))
				x.v.viga.CurveSize0, x.v.viga.CurveSize1 = puxa, puxa
				local l = if x.k == 1 then largura else largura * 0.3
				x.v.viga.Width0, x.v.viga.Width1 = l, l
			end
		end,
	}
end

-- Chamas pontudas que saltam do chão e somem: gêiser, muralha nascendo, coroa.
function Vfx.linguas(onde: Vector3, raio: number, altura: number, p: Paleta, quantas: number, tempo: number, abre: number?)
	local base = Vfx.base(CFrame.new(onde))
	local lista: { { topo: Vector3, pe: Vector3, alto: number, l: number, atraso: number, f: Viga } } = {}
	for i = 1, quantas do
		local a = 2 * math.pi * (i + math.random() * 0.6) / quantas
		local fora = Vector3.new(math.cos(a), 0, math.sin(a))
		local alto = altura * (0.65 + math.random() * 0.5)
		local pe = fora * raio
		local topo = fora * (raio + alto * (abre or 0.35)) + Vector3.new(0, alto, 0)
		for camada = 1, 2 do
			local l = math.min(alto * 0.2, 1.1 + alto * 0.07) * (if camada == 1 then 1.6 else 1)
			table.insert(lista, {
				topo = topo * (if camada == 1 then 1.06 else 0.94), pe = pe, alto = alto, l = l, atraso = math.random() * 0.12,
				f = Vfx.fita(base, Vfx.rumo(pe, Vector3.yAxis), Vfx.rumo(pe, Vector3.yAxis), { cor = if camada == 1 then p.escuro else Vfx.esfria(p), larg = { l, 0 }, alfa = if camada == 1 then { { 0, 1 }, { 0.16, 0.35 }, { 1, 1 } } else { { 0, 1 }, { 0.12, 0.25 }, { 0.3, 0 }, { 0.7, 0.1 }, { 1, 1 } }, curva = { alto * 0.4, alto * 0.25 }, brilho = if camada == 1 then 1 else 2.2, luz = if camada == 1 then 0 else 0.45, z = camada * 0.3 }),
			})
		end
	end
	Vfx.enquanto(tempo, function(t)
		for _, x in lista do
			local k = math.clamp((t - x.atraso) / (tempo - 0.12), 0, 1)
			local sobe = 1 - (1 - math.min(1, k * 2.6)) ^ 3
			x.f.b.CFrame = Vfx.rumo(x.pe:Lerp(x.topo, math.max(0.02, sobe)), (x.topo - x.pe) + Vector3.new(0, x.alto * 0.4, 0))
			x.f.viga.Width0 = x.l * (1 - k) ^ 0.7
			-- A base solta do chão no fim, como fogo que se desprende.
			x.f.a.Position = x.pe:Lerp(x.topo, math.max(0, k * 1.6 - 0.9))
		end
	end, function()
		base:Destroy()
	end)
end

------------------------------------------------------------ formas 3D
local function pastaDosEfeitos(): Instance
	return workspace:FindFirstChild("EfeitosLocais") or workspace
end

-- Uma forma de src/malhas/Efeitos, já no mundo. Sem malhas, vira uma gota lisa.
function Vfx.forma(nome: string, cor: Color3, transparencia: number?, arquivo: string?): BasePart
	local p = Malhas.nova(arquivo or "Efeitos", nome)
	if not p then
		local gota = Instance.new("Part")
		local malha = Instance.new("SpecialMesh")
		malha.MeshType = Enum.MeshType.Sphere
		malha.Parent = gota
		gota.Material = Enum.Material.Neon
		gota.Anchored = true
		gota.CanCollide = false
		gota.CanQuery = false
		gota.CanTouch = false
		p = gota
	end
	local x = p :: BasePart
	x.Color = cor
	x.Transparency = transparencia or 0
	x.CastShadow = false
	x.Parent = pastaDosEfeitos()
	return x
end

-- Tamanho original da forma, para manter a proporção.
function Vfx.medida(nome: string): Vector3
	local m = Malhas.molde("Efeitos", nome)
	return if m then m.tamanho else Vector3.one
end

-- Labareda de quatro camadas, da brasa vermelha ao miolo claro. A base fica em "onde".
export type Fogo = { mudar: (onde: CFrame, altura: number, largura: number, t: number) -> (), cor: (p: Paleta) -> (), fim: () -> () }
local CAMADAS = { { alto = 1, larg = 1, alfa = 0.62 }, { alto = 0.86, larg = 0.8, alfa = 0.42 }, { alto = 0.66, larg = 0.58, alfa = 0.1 }, { alto = 0.4, larg = 0.36, alfa = 0 } }
function Vfx.fogo(p: Paleta, semente: number, camadas: number?, alfa: number?): Fogo
	local partes: { { p: BasePart, c: typeof(CAMADAS[1]), k: number } } = {}
	local function tons(q: Paleta): { Color3 }
		return { q.medio:Lerp(Color3.fromRGB(190, 24, 12), if q == Vfx.FOGO or q == Vfx.DRAGAO then 0.55 else 0), q.medio, q.claro, q.branco }
	end
	local cores = tons(p)
	for k = 1, camadas or 4 do
		partes[k] = { p = Vfx.forma("chama" .. (semente + k) % 4 + 1, cores[k], math.max(CAMADAS[k].alfa, alfa or 0)), c = CAMADAS[k], k = k }
	end
	return {
		mudar = function(onde: CFrame, altura: number, largura: number, t: number)
			for _, x in partes do
				local f = semente * 1.7 + x.k * 2.1
				local alto = math.max(0.02, altura * x.c.alto * (1 + 0.13 * math.sin(t * (9 + x.k * 1.7) + f) + 0.06 * math.sin(t * 21 + f)))
				local l = math.max(0.02, largura * x.c.larg * (1 + 0.07 * math.sin(t * 13 + f)))
				x.p.Size = Vector3.new(l, alto, l)
				x.p.CFrame = onde * CFrame.Angles(math.sin(t * 5 + f) * 0.05, t * (1.6 + x.k * 0.5) * (if x.k % 2 == 0 then -1 else 1) + f, math.cos(t * 4.3 + f) * 0.05) * CFrame.new(0, alto * 0.48, 0)
			end
		end,
		cor = function(q: Paleta)
			local novas = tons(q)
			for _, x in partes do
				x.p.Color = novas[x.k]
			end
		end,
		fim = function()
			for _, x in partes do
				x.p:Destroy()
			end
		end,
	}
end

-- Estouro de labaredas: línguas pontudas que rasgam para fora, um clarão curto e transparente
-- no meio (para nunca esconder quem está dentro) e brasas. Nada de bolha redonda.
function Vfx.estouro(onde: Vector3, raio: number, p: Paleta, quantas: number?, comFumaca: boolean?)
	type Lingua = { p: BasePart, rumo: Vector3, comp: number, larg: number, dura: number, atraso: number, giro: number }
	local lista: { Lingua } = {}
	local n = (quantas or 8) + 9
	if comFumaca then
		-- Fumaça de partícula, macia. Em malha ela parecia pedra.
		Vfx.camada(onde, { tex = "fumaca", cor = ColorSequence.new(p.medio, p.fumaca), tam = { { 0, raio * 0.8 }, { 0.3, raio * 1.8 }, { 1, raio * 2.4 } }, vida = { 0.7, 1.2 }, alfa = { { 0, 0.5 }, { 0.4, 0.55 }, { 1, 1 } }, n = 7, atraso = 0.1, cena = 0.5, z = -1, vel = { raio * 1.5, raio * 3 }, freio = 3, queda = Vector3.new(0, 7, 0), giro = { -30, 30 } })
	end
	for i = 1, n do
		-- Espiral de Fibonacci: cobre a esfera por igual, sem buraco nem amontoado.
		local alto = 1 - (i - 0.5) / n * 1.45
		local plano = math.sqrt(math.max(0, 1 - alto * alto))
		local volta = i * 2.39996 + math.random() * 0.5
		local fina = i % 3 == 0
		local cor = if fina then p.branco elseif i % 3 == 1 then p.claro else p.medio
		table.insert(lista, {
			p = Vfx.forma("chama" .. math.random(1, 4), cor, if fina then 0 else 0.12),
			rumo = Vector3.new(math.cos(volta) * plano, alto + 0.12, math.sin(volta) * plano).Unit,
			comp = raio * (if fina then 1.05 else 1.35) * (0.75 + math.random() * 0.5),
			larg = raio * (if fina then 0.18 else 0.33),
			dura = 0.34 + math.random() * 0.2,
			atraso = math.random() * 0.04,
			giro = math.random() * 6,
		})
	end
	local clarao = Vfx.forma("bola1", p.claro, 0.45)
	clarao.CFrame = CFrame.new(onde)
	Vfx.camada(onde, { tex = "brasa", cor = ColorSequence.new(p.branco, p.medio), tam = { { 0, raio * 0.09 }, { 1, 0 } }, vida = { 0.4, 0.8 }, n = math.floor(n * 1.6), cena = 1, z = 1, vel = { raio * 3, raio * 7 }, freio = 3, queda = Vector3.new(0, -14, 0) })
	Vfx.enquanto(0.62, function(t)
		local c = math.min(1, t / 0.16)
		clarao.Size = Vector3.one * raio * (0.5 + 1.3 * c)
		clarao.Transparency = 0.45 + 0.55 * c
		for _, x in lista do
			local k = math.clamp((t - x.atraso) / x.dura, 0, 1)
			local abre = 1 - (1 - math.min(1, k * 2.6)) ^ 3
			local some = 1 - math.max(0, (k - 0.25) / 0.75) ^ 1.4
			local comp = math.max(0.02, x.comp * abre * (0.45 + 0.55 * some))
			local larg = math.max(0.02, x.larg * abre * some)
			x.p.Size = Vector3.new(larg, comp, larg)
			local centro = onde + x.rumo * (raio * (0.12 + 0.75 * k) + comp * 0.5)
			x.p.CFrame = CFrame.lookAlong(centro, x.rumo) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, x.giro, 0)
		end
	end, function()
		clarao:Destroy()
		for _, x in lista do
			x.p:Destroy()
		end
	end)
end

-- Coroa de labaredas que salta do chão em volta de um ponto e se apaga.
function Vfx.coroa(onde: Vector3, raio: number, altura: number, p: Paleta, tempo: number)
	local partes: { { p: BasePart, k: number } } = {}
	for k, cor in { p.medio, p.claro, p.branco } do
		partes[k] = { p = Vfx.forma(if k == 2 then "coroa2" else "coroa1", cor, if k == 1 then 0.2 else 0), k = k }
	end
	Vfx.enquanto(tempo, function(t)
		local k = t / tempo
		local sobe = (1 - (1 - math.min(1, k * 3.4)) ^ 3) * (1 - math.max(0, (k - 0.35) / 0.65) ^ 1.5)
		for _, x in partes do
			local q = 1 - (x.k - 1) * 0.24
			local alto = math.max(0.02, altura * q * sobe)
			local r = raio * (0.75 + 0.35 * k) * (1.05 - x.k * 0.05)
			x.p.Size = Vector3.new(r * 2.7, alto, r * 2.7)
			x.p.CFrame = CFrame.new(onde + Vector3.new(0, alto * 0.48, 0)) * CFrame.Angles(0, x.k * 1.1 + t * (if x.k == 2 then -2 else 1.6), 0)
		end
	end, function()
		for _, x in partes do
			x.p:Destroy()
		end
	end)
end

-- Anel sólido que corre: pelo chão ou em qualquer plano ("onde" aponta o eixo para cima).
function Vfx.onda(onde: CFrame, de: number, ate: number, altura: number, cor: Color3, tempo: number)
	local p = Vfx.forma("onda", cor, 0.35)
	Vfx.enquanto(tempo, function(t)
		local k = 1 - (1 - t / tempo) ^ 3
		local r = de + (ate - de) * k
		local a = math.max(0.03, altura * (1 - t / tempo))
		p.Size = Vector3.new(r * 2, a, r * 2)
		p.CFrame = onde * CFrame.new(0, a / 2, 0)
		p.Transparency = 0.35 + 0.65 * (t / tempo) ^ 1.5
	end, function()
		p:Destroy()
	end)
end

return Vfx
