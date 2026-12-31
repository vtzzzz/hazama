--!strict
-- Visuais dos chefes: avisos no chão e ataques de Koda, Iron e Kira.
-- Cada chefe tem a sua matéria: Koda corta com névoa, Iron é brasa e pedra,
-- Kira é gelo e luar. O aviso vermelho é igual para todos, de propósito.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Malhas = require(script.Parent:WaitForChild("Malhas"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local F = Efeitos.ferramentas
local pasta, sorte, peca, animar, luz, particulas, fumaca = F.pasta, F.sorte, F.peca, F.animar, F.luz, F.particulas, F.fumaca
local rajada, clarao, disco, onda, anel, apagar, pedras, circuloMagico = F.rajada, F.clarao, F.disco, F.onda, F.anel, F.apagar, F.pedras, F.circuloMagico
local tremer, impactoNaTela, som, rachaduras, explosao, brasas = F.tremer, F.impactoNaTela, F.som, F.rachaduras, F.explosao, F.brasas
local estilhacos, fumacaQuente, chama, ponto = F.estilhacos, F.fumacaQuente, F.chama, F.ponto

local AMARELO = Color3.fromRGB(255, 205, 90)
local LARANJA = Color3.fromRGB(255, 122, 40)
local NEVOA = Color3.fromRGB(150, 228, 222)
local PERIGO = Color3.fromRGB(255, 70, 60)
local DEITADO = Enum.ParticleOrientation.VelocityPerpendicular
local CORRENDO = Enum.ParticleOrientation.VelocityParallel

local E: { [string]: (any) -> () } = {}

-- Onda que nasce no centro e corre até o raio.
local function varrer(onde: Vector3, raio: number, altura: number, cor: Color3, tempo: number)
	local c = Vfx.cortina(onde, raio * 0.3, altura, cor, 0.8)
	Vfx.enquanto(tempo, function(t)
		local k = 1 - (1 - t / tempo) ^ 3
		c.mudar(raio * (0.3 + 0.75 * k), altura * (1 - k * 0.7))
	end, function()
		c.sumir(0.15)
	end)
end

local function desligar(pai: Instance)
	for _, o in pai:GetDescendants() do
		if o:IsA("ParticleEmitter") or o:IsA("Beam") then
			(o :: any).Enabled = false
		end
	end
end

------------------------------------------------------------ avisos
function E.AvisoLinha(d)
	local centro: Vector3 = d.origem + d.direcao * d.distancia / 2 + Vector3.new(0, 0.15, 0)
	local fundo = peca(Enum.PartType.Block, Vector3.new(d.largura, 0.12, d.distancia), CFrame.lookAlong(centro, d.direcao), PERIGO, 0.75)
	local cheio = peca(Enum.PartType.Block, Vector3.new(d.largura, 0.16, 0.5), CFrame.lookAlong(d.origem + Vector3.new(0, 0.18, 0), d.direcao), PERIGO, 0.45)
	animar(cheio, d.tempo, { Size = Vector3.new(d.largura, 0.16, d.distancia), Position = centro + Vector3.new(0, 0.03, 0) }, Enum.EasingStyle.Linear)
	-- Setas que correm mostram para onde o golpe vai.
	local rumo = CFrame.lookAlong(d.origem + Vector3.new(0, 0.3, 0), d.direcao)
	local setas: { Part } = {}
	for i = 0, 2 do
		for _, lado in { -1, 1 } do
			table.insert(setas, peca(Enum.PartType.Block, Vector3.new(d.largura * 0.42, 0.1, 0.7), rumo, Color3.fromRGB(255, 170, 150), 0.1))
		end
	end
	for _, lado in { -1, 1 } do
		table.insert(setas, peca(Enum.PartType.Block, Vector3.new(0.3, 0.14, d.distancia), CFrame.lookAlong(centro, d.direcao) * CFrame.new(lado * d.largura / 2, 0.05, 0), PERIGO, 0.05))
	end
	Vfx.enquanto(d.tempo, function(t)
		for i = 0, 2 do
			local z = (i / 3 + t / d.tempo * 1.4) % 1 * d.distancia
			for k, lado in { -1, 1 } do
				setas[i * 2 + k].CFrame = rumo * CFrame.new(lado * d.largura * 0.17, 0, -z) * CFrame.Angles(0, lado * -0.6, 0)
			end
		end
	end)
	task.delay(d.tempo, apagar, setas, 0.15)
	task.delay(d.tempo, apagar, { fundo, cheio }, 0.2)
end

function E.AvisoCirculo(d)
	local borda = anel(d.ponto, d.raio, PERIGO, 0.5)
	local cheio = disco(d.ponto, 0.5, PERIGO, 0.5)
	animar(cheio, d.tempo, { Size = Vector3.new(0.12, d.raio * 2, d.raio * 2) }, Enum.EasingStyle.Linear)
	local parede = Vfx.cortina(d.ponto, d.raio, 1.8, PERIGO, 0.55)
	task.delay(d.tempo, function()
		parede.sumir(0.2)
		apagar(borda, 0.2)
		apagar({ cheio }, 0.2)
	end)
end

-- Leque no chão que se enche do centro para a borda.
function E.AvisoLeque(d)
	local partes: { Part } = {}
	local faixas = math.clamp(math.floor(d.alcance / 3), 5, 13)
	local frente = CFrame.lookAlong(d.origem, d.direcao)
	for f = 1, faixas do
		local r = d.alcance * (f - 0.5) / faixas
		local arco = math.rad(d.angulo) * r
		local n = math.max(1, math.ceil(arco / 5))
		for i = 1, n do
			local a = math.rad(d.angulo) * ((i - 0.5) / n - 0.5)
			local p = peca(Enum.PartType.Block, Vector3.new(arco / n * 0.97, 0.12, d.alcance / faixas * 0.94), frente * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.2, -r), PERIGO, 0.82)
			table.insert(partes, p)
			task.delay(d.tempo * (f - 1) / faixas, function()
				p.Transparency = 0.5
			end)
		end
	end
	task.delay(d.tempo, apagar, partes, 0.15)
end

------------------------------------------------------------ Koda
-- Três cortes de garra: a ponta corre na frente, a cauda vem atrás.
function E.Patada(d)
	local meia = math.rad(d.angulo) * 0.62
	local plano = CFrame.lookAlong(d.origem + Vector3.new(0, 3, 0), d.direcao) * CFrame.Angles(0, 0, 0.3 * d.lado)
	for risco = 1, 3 do
		task.delay((risco - 1) * 0.025, Vfx.corte, plano * CFrame.new(0, (risco - 2) * 1.5, 0), d.alcance * (0.6 + risco * 0.13), -meia * d.lado, meia * d.lado, if d.forte then 2.6 else 1.9, Vfx.NEVOA, if d.forte then 0.44 else 0.34)
	end
	local meio: Vector3 = d.origem + d.direcao * d.alcance * 0.65
	Vfx.camada(meio + Vector3.new(0, 1.5, 0), { tex = "fumaca", cor = ColorSequence.new(Vfx.NEVOA.claro, Vfx.NEVOA.fumaca), tam = { { 0, 3 }, { 0.3, 7 }, { 1, 10 } }, vida = { 0.6, 1.1 }, alfa = { { 0, 0.35 }, { 0.5, 0.6 }, { 1, 1 } }, n = 9, vel = { 10, 24 }, freio = 5, cena = 0.4, z = -1 })
	Vfx.riscos(meio + Vector3.new(0, 1.5, 0), d.alcance * 0.32, Vfx.NEVOA.claro, 12, Vfx.NEVOA)
	rachaduras(meio, d.alcance * (if d.forte then 0.7 else 0.4), NEVOA, 5, 0.7)
	tremer(meio, if d.forte then 1.3 else 0.6)
	if d.forte then
		Vfx.golpe(meio + Vector3.new(0, 1.5, 0), 4, Vfx.NEVOA, { fumaca = true })
		varrer(meio, d.alcance * 0.6, 4, NEVOA, 0.35)
		pedras(meio, 7, 24)
		som(meio, 0.5, 1.1)
	end
end

function E.Sopro(d)
	local koda = workspace:FindFirstChild("Koda")
	local cabeca = koda and koda:FindFirstChild("Cabeca")
	local pivo = cabeca and cabeca:FindFirstChild("Pivo")
	local corpo = koda and koda:FindFirstChild("HumanoidRootPart")
	if not pivo or not pivo:IsA("BasePart") or not corpo or not corpo:IsA("BasePart") then
		return
	end
	local a = ponto(pivo.Position)
	local p = Vfx.NEVOA
	local frente, abre = Enum.NormalId.Front, Vector2.new(5, d.angulo * 0.42)
	local vel = { d.alcance * 1.4, d.alcance * 2 }
	-- Bafo em camadas: sombra, corpo de névoa, línguas claras, riscos de vento.
	local bafo = {
		Vfx.fluxo(a, { tex = "fumaca", cor = ColorSequence.new(p.medio, p.escuro), tam = { { 0, 4 }, { 1, 20 } }, vida = { 0.5, 0.75 }, alfa = { { 0, 0.3 }, { 0.6, 0.5 }, { 1, 1 } }, vel = vel, freio = 1.2, rumo = frente, abre = abre, z = -1.5, giro = { -60, 60 } }, 34),
		Vfx.fluxo(a, { tex = "fumaca", cor = ColorSequence.new(p.branco, p.claro), tam = { { 0, 3 }, { 1, 17 } }, vida = { 0.45, 0.7 }, alfa = { { 0, 0.15 }, { 0.5, 0.45 }, { 1, 1 } }, brilho = 1.3, luz = 0.35, vel = vel, freio = 1.2, rumo = frente, abre = abre, giro = { -90, 90 } }, 60),
		Vfx.fluxo(a, { tex = "chama", cor = ColorSequence.new(p.branco, p.claro), tam = { { 0, 2 }, { 1, 7 } }, vida = { 0.3, 0.5 }, alfa = { { 0, 0.1 }, { 0.6, 0.3 }, { 1, 1 } }, brilho = 1.8, luz = 0.5, vel = { vel[2], vel[2] * 1.3 }, freio = 1, rumo = frente, abre = abre, z = 0.5 }, 40),
		Vfx.fluxo(a, { tex = "risco", cor = p.branco, tam = { { 0, 5 }, { 1, 1 } }, vida = { 0.25, 0.4 }, brilho = 2.6, luz = 0.7, vel = { d.alcance * 2.4, d.alcance * 3.2 }, rumo = frente, abre = abre, espreme = { { 0, 2 }, { 1, 2.6 } }, modo = CORRENDO, rot = { 0 }, z = 1 }, 42),
		Vfx.fluxo(a, { tex = "anel", cor = p.claro, tam = { { 0, 3 }, { 1, 24 } }, vida = { 0.5 }, alfa = { { 0, 0.3 }, { 1, 1 } }, brilho = 1.8, luz = 0.6, vel = { d.alcance * 1.6 }, rumo = frente, abre = Vector2.zero, modo = DEITADO }, 5),
	}
	luz(a, NEVOA, 30, 3)
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		local frente = corpo.CFrame.LookVector
		a.WorldCFrame = CFrame.lookAlong(pivo.Position + frente * 4 - Vector3.new(0, 1.5, 0), frente - Vector3.new(0, 0.08, 0))
		tremer(a.WorldPosition, 0.22)
		if os.clock() - comeco > d.duracao then
			conexao:Disconnect()
			for _, e in bafo do
				e.Enabled = false
			end
			Debris:AddItem(a, 1.2)
		end
	end)
end

function E.Garras(d)
	for _, linha: Vector3 in d.linhas do
		-- Meia-lua em pé, com a sombra atrás e três fios de vento.
		local onda2 = Vfx.base(CFrame.lookAlong(d.origem, linha))
		local alto = 6.4
		for i, x in { { Vfx.NEVOA.escuro, 2.6, 0.3, -0.5, 0.9 }, { Vfx.NEVOA.claro, 1.7, 0, 0, 0 }, { Vfx.NEVOA.branco, 0.6, 0, 0.5, -0.35 } } do
			for _, lado in { -1, 1 } do
				local l, alfa, atras = x[2] :: number, x[3] :: number, x[5] :: number
				Vfx.fita(onda2, Vfx.rumo(Vector3.new(0, 2.6, -1.6 + atras), Vector3.new(0, lado, 0)), Vfx.rumo(Vector3.new(0, 2.6 + lado * alto * 0.55, 1.8 + atras), Vector3.new(0, lado * 0.25, 1)), { cor = x[1] :: Color3, larg = { l, 0 }, alfa = { { 0, alfa }, { 0.8, alfa }, { 1, 1 } }, curva = { 2.2, 1.4 }, brilho = if i == 1 then 1 else 2.4, luz = if i == 1 then 0 else 0.6, z = x[4] :: number })
			end
		end
		for i = -1, 1 do
			Vfx.fita(onda2, Vfx.rumo(Vector3.new(i * d.largura * 0.3, 0.4, 0), Vector3.zAxis), Vfx.rumo(Vector3.new(i * d.largura * 0.5, 0.4, 11), Vector3.zAxis), { cor = Vfx.NEVOA.claro, larg = { 1.1, 0 }, alfa = { { 0, 0.2 }, { 1, 1 } }, brilho = 1.8, luz = 0.5, corre = 4 })
		end
		Vfx.fluxo(onda2, { tex = "fumaca", cor = ColorSequence.new(Vfx.NEVOA.claro, Vfx.NEVOA.fumaca), tam = { { 0, 2 }, { 1, 6 } }, vida = { 0.5, 0.9 }, alfa = { { 0, 0.4 }, { 1, 1 } }, cena = 0.4, vel = { 2, 7 }, freio = 3, z = -1 }, 34)
		Vfx.fluxo(onda2, { tex = "risco", cor = Vfx.NEVOA.branco, tam = { { 0, 3 }, { 1, 0 } }, vida = { 0.2, 0.35 }, brilho = 2.6, luz = 0.7, vel = { 14, 30 }, rumo = Enum.NormalId.Back, abre = Vector2.new(50, 50), espreme = { { 0, 2 }, { 1, 2.4 } }, modo = CORRENDO, rot = { 0 } }, 34)
		luz(onda2, NEVOA, 14, 3)
		local andou, marca = 0, 0
		local conexao: RBXScriptConnection
		conexao = RunService.RenderStepped:Connect(function(dt)
			andou += d.velocidade * dt
			onda2.CFrame = CFrame.lookAlong(d.origem + linha * andou, linha)
			if andou > marca then
				marca += 9
				rachaduras(onda2.Position, 3, NEVOA, 3, 0.5)
			end
			if andou >= d.alcance then
				conexao:Disconnect()
				desligar(onda2)
				Vfx.golpe(onda2.Position + Vector3.new(0, 2, 0), 2.2, Vfx.NEVOA, { fumaca = true, semClarao = true })
				Debris:AddItem(onda2, 1.2)
			end
		end)
	end
	Vfx.golpe(d.origem + Vector3.new(0, 2, 0), 3, Vfx.NEVOA, {})
	tremer(d.origem, 1)
	som(d.origem, 0.45, 1.3)
end

function E.Poca(d)
	local fundo = disco(d.ponto, 1, Vfx.NEVOA.medio, 0.72)
	animar(fundo, 0.45, { Size = Vector3.new(0.12, d.raio * 2, d.raio * 2) })
	local parede = Vfx.cortina(d.ponto, d.raio, 1.6, PERIGO, 0.45)
	local a = ponto(d.ponto + Vector3.new(0, 0.6, 0))
	-- Névoa que gira rente ao chão e bolhas que estouram.
	Vfx.fluxo(a, { tex = "meia", cor = Vfx.NEVOA.claro, tam = { { 0, d.raio * 1.3 }, { 1, d.raio * 1.8 } }, vida = { 0.9, 1.2 }, alfa = { { 0, 1 }, { 0.3, 0.45 }, { 1, 1 } }, brilho = 1.4, luz = 0.5, abre = Vector2.new(4, 4), modo = DEITADO, giro = { 120, 220 } }, 5)
	Vfx.fluxo(a, { tex = "fumaca", cor = ColorSequence.new(Vfx.NEVOA.claro, Vfx.NEVOA.fumaca), tam = { { 0, 2 }, { 1, d.raio } }, vida = { 0.9, 1.5 }, alfa = { { 0, 1 }, { 0.3, 0.55 }, { 1, 1 } }, cena = 0.4, vel = { 2, 5 }, abre = Vector2.new(80, 80), freio = 1 }, 11)
	Vfx.fluxo(a, { tex = "faisca", cor = Vfx.NEVOA.branco, tam = { { 0, 0 }, { 0.7, 0.6 }, { 1, 0 } }, vida = { 0.6, 1 }, brilho = 2.4, luz = 0.8, vel = { 3, 7 }, abre = Vector2.new(60, 60), queda = Vector3.new(0, 3, 0) }, 14)
	Vfx.linguas(d.ponto, d.raio * 0.4, 4.5, Vfx.NEVOA, 10, 0.55, 0.8)
	task.delay(d.vida, function()
		desligar(a)
		apagar({ fundo }, 0.4)
		parede.sumir(0.4)
	end)
	Debris:AddItem(a, d.vida + 2.2)
end

function E.Pancada(d)
	local ferro = d.tema == "ferro"
	local p = if ferro then Vfx.FERRO else Vfx.NEVOA
	Vfx.golpe(d.ponto + Vector3.new(0, 2, 0), d.raio * 0.5, p, { chamas = ferro, fumaca = true })
	Vfx.linguas(d.ponto, d.raio * 0.4, d.raio * 0.7, p, 16, 0.6, 0.9)
	varrer(d.ponto, d.raio * 1.1, 5, p.claro, 0.4)
	onda(d.ponto, d.raio * 1.2, p.claro, 0.45)
	rachaduras(d.ponto, d.raio, p.claro, 9, 1.6)
	impactoNaTela(d.ponto, 0.6)
	som(d.ponto, 0.8, 0.8)
	pedras(d.ponto, 9, 28)
	clarao(d.ponto + Vector3.new(0, 3, 0), p.claro, 34, 0.4)
	tremer(d.ponto, 1.8)
end

function E.Tremor(d)
	tremer(d.ponto, d.forca)
	varrer(d.ponto, 26 * d.forca, 2.4, Vfx.FERRO.claro, 0.45)
	rachaduras(d.ponto, 13 * d.forca, Vfx.FERRO.medio, 8, 1.6)
	pedras(d.ponto, 6, 20)
	Vfx.camada(d.ponto, { tex = "fumaca", cor = Vfx.CINZA.fumaca, tam = { { 0, 3 }, { 1, 9 } }, vida = { 0.6, 1.1 }, alfa = { { 0, 0.5 }, { 1, 1 } }, n = 12, cena = 0.8, vel = { 14, 30 }, freio = 4, abre = Vector2.new(88, 88), z = -1 })
end

function E.Transformar(d)
	local p = if d.tema == "ferro" then Vfx.FERRO else Vfx.NEVOA
	local pe: Vector3 = d.ponto - Vector3.new(0, 4, 0)
	circuloMagico(CFrame.new(pe + Vector3.new(0, 0.3, 0)), 13, p.claro, 1.3)
	Vfx.implosao(d.ponto, 9, p, 0.7)
	-- Energia sobe enrolada e cada pulso é mais forte que o anterior.
	for i = 0, 4 do
		task.delay(i * 0.2, function()
			Vfx.linguas(pe, 7 - i, 9 + i * 3, p, 12, 0.6, 0.1)
			Vfx.arcos(d.ponto, 7 + i, p.claro, 3, 0.4)
			varrer(pe, 9 + i * 2, 4 + i, p.claro, 0.35)
			tremer(d.ponto, 0.5 + i * 0.25)
		end)
	end
	task.delay(1.05, function()
		Vfx.golpe(d.ponto, 9, p, { chamas = d.tema == "ferro", fumaca = true, raios = d.tema ~= "ferro" })
		Vfx.linguas(pe, 3, 30, p, 12, 0.9, 0.2)
		varrer(pe, 26, 9, p.claro, 0.5)
		rachaduras(pe, 20, p.claro, 11, 2)
		impactoNaTela(d.ponto, 1)
		som(d.ponto, 1, 0.6)
	end)
	clarao(d.ponto, p.claro, 60, 1.6)
end

function E.Nevoa(d)
	local atmosfera = game:GetService("Lighting"):FindFirstChildOfClass("Atmosphere")
	local p = Vfx.NEVOA
	varrer(d.ponto, d.raio, 3, p.claro, 0.6)
	local base = Vfx.base(CFrame.new(d.ponto + Vector3.new(0, 1.5, 0)))
	for i = 1, 14 do
		local a, r = 2 * math.pi * i / 14, d.raio * sorte:NextNumber(0.2, 0.9)
		local ponta = Instance.new("Attachment")
		ponta.Position = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		ponta.Parent = base
		-- Banco baixo e denso, e por cima fiapos que passam correndo.
		Vfx.fluxo(ponta, { tex = "fumaca", cor = ColorSequence.new(p.branco, p.fumaca), tam = { { 0, 8 }, { 1, 20 } }, vida = { 2, 3.4 }, alfa = { { 0, 1 }, { 0.25, 0.6 }, { 0.7, 0.7 }, { 1, 1 } }, cena = 0.5, vel = { 2, 6 }, abre = Vector2.new(88, 88), giro = { -14, 14 } }, 4)
		if i % 2 == 0 then
			Vfx.fluxo(ponta, { tex = "espirito", cor = p.claro, tam = { { 0, 1.5 }, { 0.4, 4 }, { 1, 1 } }, vida = { 1.2, 2 }, alfa = { { 0, 1 }, { 0.3, 0.45 }, { 1, 1 } }, brilho = 1.6, luz = 0.5, vel = { 4, 9 }, abre = Vector2.new(50, 50), giro = { -30, 30 } }, 1.4)
		end
	end
	-- Correntes de vento em espiral, fechando o cerco.
	local ventos: { Vfx.Viga } = {}
	for i = 1, 6 do
		ventos[i] = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = ColorSequence.new(p.branco, p.claro), larg = { 0, 3.4 }, alfa = { { 0, 1 }, { 0.5, 0.6 }, { 1, 1 } }, brilho = 1.4, luz = 0.3, corre = 1.2, partes = 14 })
	end
	Vfx.enquanto(d.tempo, function(t)
		for i, x in ventos do
			local a = i * math.pi / 3 + t * 0.9
			local r = d.raio * (0.35 + 0.1 * (i % 3) * 2)
			local alto = 1 + (i % 3) * 2.4
			local function noArco(ang: number): CFrame
				return Vfx.rumo(Vector3.new(math.cos(ang) * r, alto, math.sin(ang) * r), Vector3.new(-math.sin(ang), 0, math.cos(ang)))
			end
			x.a.CFrame, x.b.CFrame = noArco(a), noArco(a + 1.2)
			x.viga.CurveSize0, x.viga.CurveSize1 = r * 0.41, r * 0.41
		end
	end, function()
		desligar(base)
		Debris:AddItem(base, 4)
	end)
	if atmosfera then
		animar(atmosfera, 0.6, { Density = 0.52, Haze = 3.2 })
		task.delay(d.tempo, function()
			-- Volta ao clima de onde a câmera está agora.
			animar(atmosfera, 1.5, { Density = (atmosfera:GetAttribute("Densidade") :: number?) or 0.33, Haze = (atmosfera:GetAttribute("Bruma") :: number?) or 1.6 })
		end)
	end
end

function E.Lanterna(d)
	local arena = workspace:FindFirstChild("Arena")
	local lanterna = arena and arena:FindFirstChild("Lanterna" .. d.numero)
	local fogo = lanterna and lanterna:FindFirstChild("Luz")
	if not fogo or not fogo:IsA("BasePart") then
		return
	end
	local antes = Color3.fromRGB(255, 190, 110)
	fogo.Color = Color3.fromRGB(70, 255, 235)
	local l = luz(fogo, Color3.fromRGB(70, 255, 235), 40, 6)
	-- Fogo de espírito e um facho fino: dá para ver qual lanterna acendeu de longe.
	local p = Vfx.NEVOA
	Vfx.implosao(fogo.Position, 3, p, 0.2)
	Vfx.linguas(fogo.Position, 0.6, 7, p, 8, d.tempo, 0.3)
	Vfx.camada(fogo.Position, { tex = "flare", cor = p.branco, tam = { { 0, 0 }, { 0.3, 14 }, { 1, 0 } }, vida = { 0.5 }, alfa = { { 0, 0 }, { 1, 0.2 } }, brilho = 2.6, luz = 1, z = 2 })
	local base = Vfx.base(CFrame.new(fogo.Position))
	Vfx.fluxo(base, { tex = "chama", cor = ColorSequence.new(p.branco, p.medio), tam = { { 0, 1.6 }, { 0.3, 3.6 }, { 1, 1.4 } }, vida = { 0.35, 0.6 }, alfa = { { 0, 0.1 }, { 0.6, 0.25 }, { 1, 1 } }, brilho = 2, luz = 0.5, vel = { 5, 11 }, abre = Vector2.new(16, 16), rot = { -14, 14 } }, 26)
	Vfx.fluxo(base, { tex = "espirito", cor = p.claro, tam = { { 0, 0.8 }, { 0.5, 2.4 }, { 1, 0.6 } }, vida = { 0.7, 1.2 }, alfa = { { 0, 0.4 }, { 1, 1 } }, brilho = 2, luz = 0.6, vel = { 3, 9 }, abre = Vector2.new(60, 60), giro = { -60, 60 } }, 8)
	local facho = Vfx.fita(base, CFrame.identity, CFrame.new(0, 40, 0), { cor = p.claro, larg = { 1.6, 0.2 }, alfa = { { 0, 0.3 }, { 1, 1 } }, brilho = 2, luz = 0.7, corre = 3 })
	animar(facho.viga, d.tempo, { Width0 = 0.3 })
	task.delay(d.tempo + 0.2, function()
		fogo.Color = antes
		l:Destroy()
		desligar(base)
		Debris:AddItem(base, 1.5)
	end)
end

function E.Orbes(d)
	local bolas: { Part } = {}
	for i = 1, d.quantidade do
		local bola = peca(Enum.PartType.Ball, Vector3.one * 1.5, CFrame.new(d.origem), Vfx.NEVOA.branco, 0)
		bolas[i] = bola
		-- Miolo claro, halo, aro que gira e cauda.
		Vfx.fluxo(bola, { tex = "brilho", cor = Vfx.NEVOA.medio, tam = { { 0, 6.5 }, { 1, 5 } }, vida = { 0.2 }, alfa = { { 0, 0.25 }, { 1, 0.6 } }, brilho = 1.8, luz = 0.9, z = -0.4, preso = true }, 12)
		Vfx.fluxo(bola, { tex = "meia", cor = Vfx.NEVOA.claro, tam = { { 0, 3.6 }, { 1, 4.4 } }, vida = { 0.25 }, brilho = 2.4, luz = 0.6, giro = { 700, 1000 }, z = 0.4, preso = true }, 9)
		Vfx.fluxo(bola, { tex = "chama", cor = ColorSequence.new(Vfx.NEVOA.claro, Vfx.NEVOA.escuro), tam = { { 0, 2.4 }, { 1, 0.8 } }, vida = { 0.3, 0.5 }, alfa = { { 0, 0.2 }, { 1, 1 } }, brilho = 1.8, luz = 0.4, vel = { 1, 2 }, z = -0.6 }, 18)
		if i % 3 == 0 then
			luz(bola, NEVOA, 12, 2)
		end
	end
	Vfx.golpe(d.origem, 3.4, Vfx.NEVOA, { fumaca = true })
	Vfx.arcos(d.origem, 6, NEVOA, 5, 0.4)
	local t = 0
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function(dt)
		t += dt
		for i, bola in bolas do
			local a = d.giro + 2 * math.pi * i / d.quantidade
			bola.Position = d.origem + Vector3.new(math.cos(a), math.sin(t * 5 + i) * 0.12 / math.max(t, 0.3), math.sin(a)) * d.velocidade * t
		end
		if t >= d.vida then
			conexao:Disconnect()
			for _, bola in bolas do
				desligar(bola)
				Vfx.camada(bola.Position, { tex = "estouro", cor = NEVOA, tam = { { 0, 2 }, { 1, 5 } }, vida = { 0.22 }, brilho = 2, luz = 0.5 })
			end
			apagar(bolas, 0.15)
		end
	end)
	tremer(d.origem, 0.6)
end

------------------------------------------------------------ Iron
function E.Raspar(d)
	local pata = d.chefe:FindFirstChild("PernaFD")
	local pivo = pata and pata:FindFirstChild("Pivo")
	if not pivo then
		return
	end
	for i = 1, 4 do
		task.delay(i * d.tempo / 5, function()
			local onde: Vector3 = pivo.Position - Vector3.new(0, 3.4, 0)
			-- Cada raspada risca o chão e joga faísca e poeira para trás.
			local tras = -(d.chefe.HumanoidRootPart :: BasePart).CFrame.LookVector
			for g = -1, 1 do
				local lado = Vector3.new(-tras.Z, 0, tras.X) * g * 0.9
				rachaduras(onde + lado + tras * i * 0.6, 2.6, Vfx.FERRO.claro, 2, 0.9)
			end
			Vfx.riscos(onde + Vector3.new(0, 0.6, 0) + tras, 3.4, Vfx.FERRO.claro, 7, Vfx.FERRO)
			Vfx.linguas(onde + tras * 1.5, 0.7, 3 + i * 0.8, Vfx.FERRO, 5, 0.4, 0.8)
			Vfx.camada(CFrame.lookAlong(onde + Vector3.new(0, 1, 0), tras + Vector3.new(0, 0.35, 0)).Position, { tex = "fumaca", cor = Vfx.FERRO.fumaca, tam = { { 0, 1.5 }, { 1, 5.5 } }, vida = { 0.5, 0.9 }, alfa = { { 0, 0.4 }, { 1, 1 } }, n = 6, cena = 0.7, vel = { 6, 16 }, freio = 3, abre = Vector2.new(70, 70), z = -0.5 })
			tremer(onde, 0.3)
		end)
	end
end

-- As placas abrem: vapor, clarão e o coração pulsando.
function E.Exposto(d)
	local corpo = d.chefe:FindFirstChild("Corpo")
	local coracao = corpo and corpo:FindFirstChild("Coracao")
	if not coracao then
		return
	end
	Vfx.golpe(coracao.Position, 4, Vfx.FERRO, { fumaca = true })
	-- Raios de luz escapam do peito enquanto o coração está à mostra.
	local fachos: { Vfx.Viga } = {}
	for i = 1, 9 do
		fachos[i] = Vfx.fita(coracao, CFrame.identity, CFrame.identity, { cor = ColorSequence.new(Vfx.FERRO.branco, Vfx.FERRO.claro), larg = { 0.3, 1.3 }, alfa = { { 0, 0.15 }, { 1, 1 } }, brilho = 1.8, luz = 0.7, z = 0.4, corre = 3 })
	end
	Vfx.enquanto(d.tempo, function(t)
		for i, x in fachos do
			local a = i * 0.7 + t * (if i % 2 == 0 then 0.8 else -0.6)
			local dir = CFrame.Angles(math.sin(i * 2.1) * 0.9, a, 0).LookVector
			x.b.WorldPosition = coracao.Position + dir * (6 + math.sin(t * 9 + i) * 1.6)
		end
	end, function()
		for _, x in fachos do
			x.viga:Destroy()
			x.a:Destroy()
			x.b:Destroy()
		end
	end)
	clarao(coracao.Position, LARANJA, 34, 0.6)
	local vapor = fumacaQuente(3.6, 9)
	vapor.Rate = 26
	local e = particulas(coracao, vapor)
	local marca = Instance.new("Highlight")
	marca.FillColor = LARANJA
	marca.FillTransparency = 0.8
	marca.OutlineColor = AMARELO
	marca.DepthMode = Enum.HighlightDepthMode.Occluded
	marca.Adornee = d.chefe
	marca.Parent = pasta
	Debris:AddItem(marca, d.tempo)
	task.delay(d.tempo, function()
		e.Enabled = false
		Debris:AddItem(e, 2)
	end)
end

function E.PilarQuebrado(d)
	pedras(d.ponto, 26, 34)
	for i = 0, 3 do
		rajada(d.ponto + Vector3.new(0, i * 3.4 - 3, 0), fumaca(8, Color3.fromRGB(140, 132, 128), 26), 11)
	end
	Vfx.golpe(d.ponto, 5, Vfx.CINZA, { fumaca = true })
	varrer(d.ponto - Vector3.new(0, 4, 0), 16, 4, Color3.fromRGB(230, 220, 210), 0.4)
	tremer(d.ponto, 2.6)
	impactoNaTela(d.ponto, 0.8)
	som(d.ponto, 1, 0.65)
end

function E.Cabecada(d)
	Vfx.golpe(d.ponto + Vector3.new(0, 2, 0), d.raio * 0.42, Vfx.FERRO, { chamas = true, fumaca = true })
	Vfx.linguas(d.ponto, d.raio * 0.4, 7, Vfx.FERRO, 12, 0.5, 0.9)
	varrer(d.ponto, d.raio * 1.3, 4, LARANJA, 0.35)
	rachaduras(d.ponto, d.raio, LARANJA, 7, 1.2)
	pedras(d.ponto, 7, 25)
	tremer(d.ponto, 1.1)
	som(d.ponto, 0.6, 1)
end

-- Parede de brasa que corre pelo chão; dá para pular.
function E.OndaDeChoque(d)
	local r = 5
	local parede = Vfx.cortina(d.ponto, r, 4.6, LARANJA, 0.95, 10)
	-- Crista: línguas curtas dobradas para fora, na altura que precisa pular.
	local n = 30
	local crista: { Vfx.Viga } = {}
	for i = 1, n do
		crista[i] = Vfx.fita(parede.base, CFrame.identity, CFrame.identity, { cor = Vfx.esfria(Vfx.FERRO), larg = { 2, 0 }, alfa = { { 0, 0.05 }, { 0.6, 0.1 }, { 1, 1 } }, brilho = 2, luz = 0.4, z = 0.4, partes = 6, corre = 3 })
	end
	local calor: { Attachment } = {}
	for i = 1, 12 do
		local a = Instance.new("Attachment")
		a.Parent = parede.base
		calor[i] = a
		Vfx.fluxo(a, { tex = "fumaca", cor = ColorSequence.new(Vfx.FERRO.medio, Vfx.FERRO.fumaca), tam = { { 0, 2 }, { 1, 6 } }, vida = { 0.5, 0.9 }, alfa = { { 0, 0.4 }, { 1, 1 } }, cena = 0.5, vel = { 2, 6 }, z = -1 }, 11)
		Vfx.fluxo(a, { tex = "faisca", cor = ColorSequence.new(AMARELO, Vfx.FERRO.medio), tam = { { 0, 0.5 }, { 1, 0 } }, vida = { 0.4, 0.8 }, brilho = 3.5, luz = 1, vel = { 8, 18 }, abre = Vector2.new(50, 50), queda = Vector3.new(0, -20, 0) }, 14)
	end
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function(dt)
		r += d.velocidade * dt
		parede.mudar(r, 4.4)
		for i, x in crista do
			local a = 2 * math.pi * i / n
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local alto = 3.6 + math.sin(r * 0.9 + i * 1.9) * 0.9
			x.a.CFrame = Vfx.rumo(dir * r, Vector3.yAxis)
			x.b.CFrame = Vfx.rumo(dir * (r + 1.8) + Vector3.new(0, alto, 0), dir + Vector3.new(0, 0.4, 0))
			x.viga.CurveSize0, x.viga.CurveSize1 = alto * 0.6, 1
			x.viga.Width0 = math.min(3.4, 2 * math.pi * r / n * 0.8) * math.clamp((d.alcance - r) / 8 + 0.3, 0, 1)
		end
		for i, a in calor do
			local ang = 2 * math.pi * i / #calor
			a.Position = Vector3.new(math.cos(ang) * r, 0.8, math.sin(ang) * r)
		end
		if r >= d.alcance then
			conexao:Disconnect()
			for _, x in crista do
				x.viga.Enabled = false
			end
			for _, a in calor do
				desligar(a)
			end
			parede.sumir(0.7)
		end
	end)
	tremer(d.ponto, 1)
	som(d.ponto, 0.5, 0.9)
end

function E.FerroCaindo(d)
	local alto: Vector3 = d.ponto + Vector3.new(sorte:NextNumber(-8, 8), 70, sorte:NextNumber(-8, 8))
	task.delay(d.tempo * 0.45, function()
		local bloco = peca(Enum.PartType.Block, Vector3.new(4, 3.4, 4.4), CFrame.new(alto) * CFrame.Angles(1, 2, 0), Color3.fromRGB(80, 66, 66), 0)
		bloco.Material = Enum.Material.CrackedLava
		local f = fumacaQuente(4, 3)
		f.Rate = 45
		local rastro = particulas(bloco, f)
		-- Cauda de meteoro, sempre para cima, e um halo de calor.
		local cauda = Vfx.base(bloco.CFrame)
		for i = 1, 5 do
			local fora = Vector3.new(math.cos(i * 1.257), 0, math.sin(i * 1.257))
			Vfx.fita(cauda, Vfx.rumo(fora * 1.4 - Vector3.new(0, 1.6, 0), fora), Vfx.rumo(fora * 0.6 + Vector3.new(0, 15 + (i % 2) * 5, 0), Vector3.yAxis - fora * 0.1), { cor = Vfx.esfria(Vfx.FERRO), larg = { 2.6, 0 }, curva = { 2.5, 6 }, brilho = 2.1, corre = 5 })
		end
		Vfx.fluxo(cauda, { tex = "brilho", cor = LARANJA, tam = { { 0, 10 }, { 1, 8 } }, vida = { 0.15 }, alfa = { { 0, 0.35 }, { 1, 0.6 } }, brilho = 1.8, luz = 1, z = -1, preso = true }, 14)
		luz(cauda, LARANJA, 26, 3)
		Vfx.enquanto(d.tempo * 0.55, function()
			cauda.CFrame = CFrame.new(bloco.Position)
		end, function()
			cauda:Destroy()
		end)
		animar(bloco, d.tempo * 0.55, { CFrame = CFrame.new(d.ponto + Vector3.new(0, 1, 0)) * CFrame.Angles(3, 4, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.wait(d.tempo * 0.55)
		explosao(d.ponto + Vector3.new(0, 1, 0), d.raio * 0.75, 0.8, Vfx.FERRO)
		varrer(d.ponto, d.raio * 1.1, 3.5, LARANJA, 0.35)
		rachaduras(d.ponto, d.raio, LARANJA, 6, 1.4)
		pedras(d.ponto, 5, 22)
		rastro.Enabled = false
		task.delay(1.2, apagar, { bloco }, 0.5)
	end)
end

-- Rachaduras: blocos de pedra saltam e o fogo sai pela fenda.
function E.Fissura(d)
	for _, linha: Vector3 in d.linhas do
		task.spawn(function()
			local passos = math.floor(d.alcance / 4)
			for i = 1, passos do
				local onde: Vector3 = d.origem + linha * (i * 4)
				local fenda = peca(Enum.PartType.Block, Vector3.new(1.3, 0.14, 4.6), CFrame.lookAlong(onde + Vector3.new(0, 0.2, 0), linha) * CFrame.Angles(0, sorte:NextNumber(-0.35, 0.35), 0), AMARELO, 0)
				task.delay(1.3, apagar, { fenda }, 0.6)
				for lado = -1, 1, 2 do
					local altura = sorte:NextNumber(2, 4)
					local pedra = peca(Enum.PartType.Block, Vector3.new(1.8, altura, 2.6), CFrame.lookAlong(onde - Vector3.new(0, 2.5, 0), linha) * CFrame.new(lado * d.largura * 0.36, 0, 0) * CFrame.Angles(0, 0, math.rad(lado * -24)), Color3.fromRGB(84, 78, 80), 0)
					pedra.Material = Enum.Material.Slate
					animar(pedra, 0.14, { CFrame = pedra.CFrame + Vector3.new(0, 3, 0) }, Enum.EasingStyle.Back)
					task.delay(1.1, function()
						animar(pedra, 0.5, { CFrame = pedra.CFrame - Vector3.new(0, 3, 0) })
					end)
					Debris:AddItem(pedra, 1.7)
				end
				Vfx.linguas(onde, 0.6, sorte:NextNumber(8, 12), Vfx.FERRO, 3, 0.7, 0.12)
				if i % 2 == 0 then
					rajada(onde + Vector3.new(0, 0.6, 0), fumacaQuente(3.2, 13), 4)
				end
				if i % 3 == 0 then
					tremer(onde, 0.35)
				end
				task.wait(4 / d.velocidade)
			end
		end)
	end
	tremer(d.origem, 1.5)
	som(d.origem, 0.8, 0.75)
end

function E.Brasas(d)
	rachaduras(d.ponto, d.raio, Vfx.FERRO.claro, 5, d.vida)
	local parede = Vfx.cortina(d.ponto, d.raio, 1.4, PERIGO, 0.4)
	for i = 1, 4 do
		local a = 2 * math.pi * i / 4 + sorte:NextNumber(0, 1)
		chama(d.ponto + Vector3.new(math.cos(a), 0, math.sin(a)) * d.raio * 0.55, 7, d.vida)
	end
	task.delay(d.vida, parede.sumir, 0.4)
end

------------------------------------------------------------ Kira
local GELO = Color3.fromRGB(120, 198, 255)
local GELO_CLARO = Color3.fromRGB(214, 240, 255)

local function neve(tamanho: number, velocidade: number): { [string]: any }
	local b = brasas(tamanho, velocidade)
	b.Color = ColorSequence.new(Color3.new(1, 1, 1), GELO)
	b.Acceleration = Vector3.new(0, -7, 0)
	b.Lifetime = NumberRange.new(0.6, 1.5)
	return b
end

local function quebrarGelo(onde: Vector3, raio: number)
	estilhacos(onde, raio, GELO, 14)
	rajada(onde, neve(0.6, raio * 4), 22)
	rajada(onde, fumaca(raio * 0.6, GELO_CLARO, raio * 2), 9)
	clarao(onde, GELO, raio * 4, 0.35)
end

-- Cristais que rasgam o chão: corpo claro e ponta mais fina, em dois andares.
local function cristais(centro: Vector3, raio: number, quantos: number, altura: number, vida: number)
	for i = 1, quantos do
		local a, r = 2 * math.pi * i / quantos + sorte:NextNumber(-0.2, 0.2), raio * sorte:NextNumber(0.15, 0.95)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local alto = altura * sorte:NextNumber(0.6, 1.25) * (1.25 - r / raio * 0.5)
		local giro = CFrame.lookAlong(centro + dir * r, dir) * CFrame.Angles(math.rad(90 - sorte:NextNumber(8, 34)), 0, sorte:NextNumber(0, 1.5))
		local g = alto * 0.22
		local corpo = peca(Enum.PartType.Block, Vector3.new(g, g, 0.2), giro, if i % 3 == 0 then Vfx.GELO.branco else Vfx.GELO.claro, 0.12)
		corpo.Material = Enum.Material.Glass
		local ponta = peca(Enum.PartType.Block, Vector3.new(g * 0.62, g * 0.62, 0.2), giro, Color3.new(1, 1, 1), 0)
		task.delay(r / raio * 0.12, function()
			animar(corpo, 0.16, { Size = Vector3.new(g, g, alto * 0.75), CFrame = giro * CFrame.new(0, 0, -alto * 0.375) }, Enum.EasingStyle.Back)
			animar(ponta, 0.2, { Size = Vector3.new(g * 0.62, g * 0.62, alto * 0.55), CFrame = giro * CFrame.new(0, 0, -alto * 0.85) * CFrame.Angles(0, 0, 0.785) }, Enum.EasingStyle.Back)
		end)
		task.delay(vida + i * 0.03, apagar, { corpo, ponta }, 0.4)
	end
end

function E.LancaDeGelo(d)
	local alvo = Vfx.cortina(d.ate, d.raio, 1.4, GELO, 0.6)
	task.delay(d.tempo, alvo.sumir, 0.15)
	local rumo: Vector3 = d.ate - d.de
	-- Cristal comprido em duas peças cruzadas, com espiral e cauda.
	local lanca = peca(Enum.PartType.Block, Vector3.new(0.75, 0.75, 4.6), CFrame.lookAlong(d.de, rumo), GELO_CLARO, 0.1)
	local bico = peca(Enum.PartType.Block, Vector3.new(0.42, 0.42, 3), lanca.CFrame, Color3.new(1, 1, 1), 0)
	local nucleo = Vfx.base(lanca.CFrame)
	for i = 1, 3 do
		local fora = Vector3.new(math.cos(i * 2.094), math.sin(i * 2.094), 0)
		Vfx.fita(nucleo, Vfx.rumo(Vector3.new(0, 0, -4), fora), Vfx.rumo(fora * 0.9 + Vector3.new(0, 0, 7), Vector3.zAxis), { cor = ColorSequence.new(Vfx.GELO.branco, Vfx.GELO.medio), larg = { 0.5, 0 }, curva = { 1.6, 4 }, brilho = 2.2, luz = 0.5, corre = 4 })
	end
	Vfx.fluxo(nucleo, { tex = "brilho", cor = GELO, tam = { { 0, 5 }, { 1, 4 } }, vida = { 0.15 }, alfa = { { 0, 0.4 }, { 1, 0.7 } }, brilho = 1.6, luz = 1, z = -0.5, preso = true }, 12)
	Vfx.fluxo(nucleo, { tex = "faisca", cor = ColorSequence.new(Color3.new(1, 1, 1), GELO), tam = { { 0, 0.45 }, { 1, 0 } }, vida = { 0.4, 0.9 }, brilho = 2.6, luz = 0.8, vel = { 1, 5 }, queda = Vector3.new(0, -6, 0) }, 34)
	Vfx.fluxo(nucleo, { tex = "fumaca", cor = Vfx.GELO.claro, tam = { { 0, 1 }, { 1, 3 } }, vida = { 0.3, 0.6 }, alfa = { { 0, 0.55 }, { 1, 1 } }, cena = 0.3, vel = { 0.5, 2 }, z = -1 }, 22)
	luz(nucleo, GELO, 12, 3)
	Vfx.golpe(d.de, 1.5, Vfx.GELO, {})
	local de, ate = d.de, d.ate + Vector3.new(0, 1.4, 0)
	Vfx.enquanto(d.tempo, function(t)
		local k = (t / d.tempo) ^ 2
		local onde = CFrame.lookAlong(de:Lerp(ate, k), rumo)
		nucleo.CFrame = onde * CFrame.Angles(0, 0, t * 16)
		lanca.CFrame = onde * CFrame.Angles(0, 0, t * 16)
		bico.CFrame = lanca.CFrame * CFrame.new(0, 0, -3) * CFrame.Angles(0, 0, 0.785)
	end, function()
		desligar(nucleo)
		Debris:AddItem(nucleo, 1)
		quebrarGelo(ate, d.raio * 0.9)
		cristais(d.ate, d.raio * 0.6, 7, 2.6, 0.7)
		tremer(d.ate, 0.25)
		apagar({ bico }, 0.1)
		task.delay(0.5, apagar, { lanca }, 0.3)
	end)
end

function E.Geada(d)
	local gelo = disco(d.ponto, 1, GELO_CLARO, 0.45)
	gelo.Material = Enum.Material.Ice
	animar(gelo, 0.25, { Size = Vector3.new(0.12, d.raio * 2, d.raio * 2) })
	task.delay(1.6, apagar, { gelo }, 0.8)
	cristais(d.ponto, d.raio, 18, 5, 1.1)
	Vfx.golpe(d.ponto + Vector3.new(0, 1.5, 0), d.raio * 0.45, Vfx.GELO, { fumaca = true })
	Vfx.linguas(d.ponto, d.raio * 0.5, 7, Vfx.GELO, 12, 0.5, 0.7)
	varrer(d.ponto, d.raio * 1.15, 4, GELO, 0.35)
	rachaduras(d.ponto, d.raio, GELO, 7, 1.2)
	rajada(d.ponto + Vector3.new(0, 1, 0), neve(0.6, d.raio * 3), 24)
	onda(d.ponto, d.raio * 1.15, GELO, 0.35)
	tremer(d.ponto, 0.7)
	som(d.ponto, 0.35, 1.8)
end

function E.Congelado(d)
	local marca = Instance.new("Highlight")
	marca.FillColor = GELO
	marca.FillTransparency = 0.45
	marca.OutlineColor = GELO_CLARO
	marca.DepthMode = Enum.HighlightDepthMode.Occluded
	marca.Adornee = d.quem
	marca.Parent = pasta
	Debris:AddItem(marca, d.tempo)
	local onde: Vector3 = d.quem:GetPivot().Position
	cristais(onde - Vector3.new(0, 2.9, 0), 2, 8, 3.2, d.tempo - 0.3)
	Vfx.golpe(onde, 2, Vfx.GELO, {})
	task.delay(d.tempo, quebrarGelo, onde, 3)
end

function E.RastroLunar(d)
	local corpo = d.chefe:FindFirstChild("HumanoidRootPart")
	if not corpo then
		return
	end
	local n = neve(1, 9)
	n.Rate = 150
	local e = particulas(corpo, n)
	local f = fumaca(6, GELO_CLARO, 5)
	f.Rate = 60
	local g = particulas(corpo, f)
	task.spawn(function()
		for _ = 1, 5 do
			-- Cada passo da dança deixa um corte em meia-lua.
			local lado = if math.random() < 0.5 then 1 else -1
			Vfx.corte(corpo.CFrame * CFrame.Angles(0, 0, lado * 0.45), 7, 1.7 * lado, -1.7 * lado, 2.2, Vfx.GELO, 0.38)
			cristais(corpo.Position - Vector3.new(0, 4.4, 0), 3, 5, 2.4, 0.5)
			task.wait(d.tempo / 5)
		end
		e.Enabled = false
		g.Enabled = false
		Debris:AddItem(e, 1.6)
		Debris:AddItem(g, 1.8)
	end)
end

function E.Luar(d)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), 9, GELO, d.aviso + d.duracao)
	local raios: { { luz: Part, nucleo: Part, fitas: { { l: number, f: Vfx.Viga } } } } = {}
	for i = 1, d.raios do
		raios[i] = {
			luz = peca(Enum.PartType.Block, Vector3.new(d.largura * 2, 0.2, d.alcance), CFrame.new(d.ponto), PERIGO, 0.7),
			nucleo = Vfx.base(CFrame.new(d.ponto)),
			fitas = {},
		}
		-- O feixe: halo azul, corpo claro e um fio branco que pulsa.
		for k, x in { { Vfx.GELO.medio, 3.2, 0.45, -0.6 }, { Vfx.GELO.claro, 1.7, 0.2, 0 }, { Vfx.GELO.branco, 0.6, 0, 0.5 } } do
			local l = d.largura * (x[2] :: number)
			raios[i].fitas[k] = { l = l, f = Vfx.fita(raios[i].nucleo, CFrame.new(0, 0, d.alcance / 2), CFrame.new(0, 0, -d.alcance / 2), { cor = x[1] :: Color3, larg = { 0, 0 }, alfa = { { 0, x[3] :: number }, { 0.9, x[3] :: number }, { 1, 1 } }, brilho = 2.2, luz = 0.7, z = x[4] :: number, corre = 5 }) }
		end
		local n = neve(0.8, 7)
		n.Rate = 0
		n.Acceleration = Vector3.new(0, 9, 0)
		particulas(raios[i].luz, n)
	end
	local comeco = os.clock()
	local aceso = false
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		local t = os.clock() - comeco - d.aviso
		if t >= 0 and not aceso then
			aceso = true
			tremer(d.ponto, 1.1)
			clarao(d.ponto + Vector3.new(0, 4, 0), GELO, 60, 0.6)
			Vfx.golpe(d.ponto + Vector3.new(0, 4, 0), 5, Vfx.GELO, { raios = true })
			Vfx.linguas(d.ponto, 3, 24, Vfx.GELO, 9, 0.8, 0.1)
			for _, r in raios do
				r.luz.Color = GELO
				r.luz.Transparency = 0.7
				local e = r.luz:FindFirstChildOfClass("ParticleEmitter")
				if e then
					e.Rate = 70
				end
			end
		end
		for i, r in raios do
			local a = d.inicio + d.giro * math.max(0, t) + 2 * math.pi * i / d.raios
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local onde = CFrame.lookAlong(d.ponto + dir * d.alcance / 2, dir)
			r.luz.CFrame = onde + Vector3.new(0, 0.3, 0)
			r.nucleo.CFrame = onde + Vector3.new(0, 1.8, 0)
			for k, x in r.fitas do
				local g = if aceso then x.l * math.min(1, t / 0.15) * (1 + math.sin(os.clock() * 18 + i + k) * 0.12) else 0
				x.f.viga.Width0, x.f.viga.Width1 = g * 0.6, g
			end
		end
		if t > d.duracao then
			conexao:Disconnect()
			for _, r in raios do
				local e = r.luz:FindFirstChildOfClass("ParticleEmitter")
				if e then
					e.Enabled = false
				end
				for _, x in r.fitas do
					animar(x.f.viga, 0.3, { Width0 = 0, Width1 = 0 })
				end
				Debris:AddItem(r.nucleo, 0.4)
				r.luz.Transparency = 1
				Debris:AddItem(r.luz, 1.6)
			end
		end
	end)
end

-- Desenha os reflexos e a sombra que denuncia a Kira verdadeira.
local function surgirDaLua(onde: Vector3)
	local pe = onde - Vector3.new(0, 4.4, 0)
	quebrarGelo(onde, 5)
	local eixo = Vfx.base(CFrame.new(pe))
	for k = 1, 2 do
		local f = Vfx.fita(eixo, CFrame.identity, CFrame.new(0, 44, 0), { cor = if k == 1 then Vfx.GELO.medio else Vfx.GELO.branco, larg = { if k == 1 then 9 else 3.4, if k == 1 then 5 else 1 }, alfa = { { 0, if k == 1 then 0.55 else 0.2 }, { 1, 1 } }, brilho = 1.8, luz = 0.7, z = k * 0.3, corre = -2 })
		animar(f.viga, 0.7, { Width0 = 0, Width1 = 0 })
	end
	Debris:AddItem(eixo, 0.75)
	circuloMagico(CFrame.new(pe), 7, Vfx.GELO.claro, 1.2)
	Vfx.linguas(pe, 4.4, 8, Vfx.GELO, 14, 0.6, 0.15)
end
function E.Espelhos(d)
	local molde = ReplicatedStorage:WaitForChild("Modelos"):FindFirstChild("KiraReflexo")
	if not molde then
		return
	end
	for _, reflexo: Model in d.reflexos do
		local corpo = reflexo.PrimaryPart or reflexo:FindFirstChildOfClass("Part")
		if corpo then
			local copia = molde:Clone() :: Model
			copia.PrimaryPart = copia:FindFirstChild("HumanoidRootPart") :: BasePart
			copia:ScaleTo(d.escala)
			copia:PivotTo(corpo.CFrame)
			copia.Parent = pasta
			if Malhas.pronta("Kira") then
				Malhas.vestir(copia, "Kira", copia, d.escala, true)
			end
			local onde = corpo.Position
			-- Todas nascem do mesmo jeito; nada aqui entrega quem é a verdadeira.
			surgirDaLua(onde)
			local comeco = os.clock()
			local conexao: RBXScriptConnection
			conexao = RunService.Heartbeat:Connect(function()
				if not reflexo.Parent or os.clock() - comeco > d.tempo + 1 then
					conexao:Disconnect()
					copia:Destroy()
					quebrarGelo(onde, 9)
					som(onde, 0.3, 2)
				end
			end)
		end
	end
	local raiz = d.chefe:FindFirstChild("HumanoidRootPart")
	if raiz then
		surgirDaLua(raiz.Position)
		local sombra = disco(raiz.Position - Vector3.new(0, 4.6 * d.escala, 0), 6 * d.escala, Color3.fromRGB(10, 12, 26), 0.3)
		sombra.Material = Enum.Material.SmoothPlastic
		local comeco = os.clock()
		local conexao: RBXScriptConnection
		conexao = RunService.Heartbeat:Connect(function()
			if os.clock() - comeco > d.tempo or d.chefe:GetAttribute("Acao") ~= "Andando" then
				conexao:Disconnect()
				apagar({ sombra }, 0.3)
			end
		end)
	end
end

function E.Vitoria(d)
	local pe: Vector3 = d.ponto - Vector3.new(0, 3, 0)
	circuloMagico(CFrame.new(pe + Vector3.new(0, 0.3, 0)), 12, AMARELO, 2.4)
	Vfx.linguas(pe, 5, 22, Vfx.SOL, 14, 1.4, 0.1)
	for i = 0, 7 do
		task.delay(i * 0.25, function()
			local a = i * 2.4
			local onde: Vector3 = d.ponto + Vector3.new(math.cos(a) * 12, 13 + (i % 3) * 4, math.sin(a) * 12)
			Vfx.golpe(onde, 3.6, if i % 2 == 0 then Vfx.NEVOA else Vfx.SOL, { semClarao = i % 2 == 1 })
			local s = brasas(1, 26)
			s.Color = ColorSequence.new(Color3.new(1, 1, 1), if i % 2 == 0 then NEVOA else AMARELO)
			s.Acceleration = Vector3.new(0, -5, 0)
			s.Lifetime = NumberRange.new(1.2, 2.4)
			rajada(onde, s, 30)
			som(onde, 0.3, 1.8)
		end)
	end
	clarao(d.ponto, AMARELO, 60, 2.5)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

return {}
