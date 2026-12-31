--!strict
-- Visuais da magia de Gelo: cristal facetado, azul fundo com miolo quase branco.
-- O cristal é a malha "pedra" esticada: corpo azul de vidro e, saindo dele, uma
-- agulha branca que faz a ponta. Placas, cacos e muralha são cunhas e blocos.
-- Os eventos e seus dados vêm de src/server/Gelo.luau e Combate.luau.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("Config"))
local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local F = Efeitos.ferramentas
local tremer, sorte = F.tremer, F.sorte

-- O escuro daqui é azul fundo, não o quase preto da paleta comum.
local P: Vfx.Paleta = table.clone(Vfx.GELO)
P.escuro = Color3.fromRGB(28, 78, 168)

local PARA_CIMA = CFrame.Angles(math.pi / 2, 0, 0)

local E: { [string]: (any) -> () } = {}

------------------------------------------------------------ ferramentas
local function suave(k: number): number
	return 1 - (1 - math.clamp(k, 0, 1)) ^ 3
end

-- Roda a cada quadro até "passo" devolver false; aí "fim" limpa tudo.
local function seguir(passo: (t: number) -> boolean, fim: () -> ())
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		if not passo(os.clock() - comeco) then
			conexao:Disconnect()
			fim()
		end
	end)
end

local function raizDe(quem: Model?): BasePart?
	local raiz = quem and quem.Parent and quem:FindFirstChild("HumanoidRootPart")
	return if raiz and raiz:IsA("BasePart") then raiz else nil
end

-- Raiz de quem ainda está vivo e no jogo.
local function corpo(quem: Model?): BasePart?
	local humano = quem and quem:FindFirstChildOfClass("Humanoid")
	return if humano and humano.Health <= 0 then nil else raizDe(quem)
end

-- Lugar de um alvo qualquer, ou nil quando ele já não existe.
local function lugar(quem: Model?): CFrame?
	local raiz = raizDe(quem)
	return if raiz then raiz.CFrame elseif quem and quem.Parent then quem:GetPivot() else nil
end

local function medir(quem: Model): Vector3
	local t = quem:GetExtentsSize()
	return Vector3.new(math.clamp(t.X, 3, 14), math.clamp(t.Y, 4, 14), math.clamp(t.Z, 3, 14))
end

local function vidro(p: BasePart): BasePart
	p.Material = Enum.Material.Glass
	return p
end

type Cristal = { casca: BasePart, por: (centro: CFrame, larg: number, comp: number) -> (), fim: () -> () }
local function cristal(cor: Color3): Cristal
	local casca = vidro(Vfx.forma("pedra", cor, 0.25))
	local miolo = Vfx.forma("pedra", P.branco)
	miolo.Material = Enum.Material.Neon
	return {
		casca = casca,
		-- A ponta aponta para -Z.
		por = function(centro: CFrame, larg: number, comp: number)
			local l, c = math.max(0.02, larg), math.max(0.02, comp)
			casca.Size = Vector3.new(l, l, c * 0.74)
			miolo.Size = Vector3.new(l * 0.4, l * 0.4, c * 0.86)
			casca.CFrame, miolo.CFrame = centro * CFrame.new(0, 0, c * 0.13), centro * CFrame.new(0, 0, -c * 0.07)
		end,
		fim = function()
			casca:Destroy()
			miolo:Destroy()
		end,
	}
end

local function acabarTodos(lista: { Cristal })
	for _, c in lista do
		c.fim()
	end
end

-- Cristais que brotam de uma base (-Z sai do chão), ficam e se recolhem.
-- "junto": eixo que se move com o dono; nil encerra.
type Broto = { base: CFrame, larg: number, comp: number, atraso: number }
local function brotar(brotos: { Broto }, vida: number, junto: (() -> CFrame?)?)
	local lista: { Cristal } = {}
	local ultimo = 0
	for i, b in brotos do
		lista[i] = cristal(if i % 3 == 0 then P.claro elseif i % 3 == 1 then P.medio else P.escuro)
		ultimo = math.max(ultimo, b.atraso)
	end
	local parado = false
	seguir(function(t)
		if parado and t < vida - 0.3 then
			return true
		end
		local eixo = if junto then junto() else CFrame.identity
		if not eixo or t >= vida then
			return false
		end
		local fica = math.min(1, (vida - t) / 0.3)
		for i, b in brotos do
			local k = suave((t - b.atraso) / 0.2) * fica
			lista[i].por(eixo * b.base * CFrame.new(0, 0, -b.comp * 0.32 * k), b.larg * k, b.comp * k)
		end
		parado = junto == nil and t > ultimo + 0.2
		return true
	end, function()
		acabarTodos(lista)
	end)
end

-- Cacos que saem de dentro de uma caixa, voam e caem.
local function cacos(onde: CFrame, caixa: Vector3, quantos: number, tam: number, forca: number, rumo: Vector3?)
	local lista: { { p: BasePart, de: Vector3, v: Vector3, g: Vector3, s: Vector3 } } = {}
	for i = 1, quantos do
		local branco = i % 3 == 0
		local p = F.peca(Enum.PartType.Wedge, Vector3.one * 0.05, onde, if branco then P.branco elseif i % 3 == 1 then P.claro else P.medio, if branco then 0 else 0.15)
		p.Material = if branco then Enum.Material.Neon else Enum.Material.Glass
		local s = tam * sorte:NextNumber(0.5, 1.2)
		lista[i] = {
			p = p, s = Vector3.new(s * 0.4, s * 0.4, s),
			de = onde * (caixa * Vector3.new(sorte:NextNumber(-0.5, 0.5), sorte:NextNumber(-0.5, 0.5), sorte:NextNumber(-0.5, 0.5))),
			v = (Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(0.2, 1.1), sorte:NextNumber(-1, 1)) + (rumo or Vector3.zero)) * forca,
			g = Vector3.new(sorte:NextNumber(-9, 9), sorte:NextNumber(-9, 9), sorte:NextNumber(0, 6)),
		}
	end
	Vfx.enquanto(0.8, function(t)
		for _, x in lista do
			x.p.Size = x.s * (1 - (t / 0.8) ^ 3)
			x.p.CFrame = CFrame.new(x.de + x.v * t - Vector3.new(0, 30 * t * t, 0)) * CFrame.Angles(x.g.X * t, x.g.Y * t, x.g.Z)
		end
	end, function()
		for _, x in lista do
			x.p:Destroy()
		end
	end)
end

-- Neve fina e ar frio, sempre depois do golpe.
local function neve(onde: Vector3, raio: number, quantos: number)
	Vfx.camada(onde, { tex = "faisca", cor = ColorSequence.new(P.branco, P.claro), tam = { { 0, 0.35 }, { 1, 0 } }, vida = { 0.6, 1.4 }, n = quantos, atraso = 0.05, brilho = 2, luz = 0.6, vel = { raio, raio * 3 }, freio = 3, queda = Vector3.new(0, -6, 0) })
	Vfx.camada(onde, { tex = "fumaca", cor = P.fumaca, tam = { { 0, raio * 0.6 }, { 1, raio * 1.5 } }, vida = { 0.6, 1.1 }, alfa = { { 0, 0.6 }, { 1, 1 } }, n = math.ceil(quantos / 4), atraso = 0.08, cena = 0.6, z = -1, vel = { raio * 0.5, raio * 1.5 }, freio = 3 })
end

local function rastro(p: BasePart, larg: number, dura: number)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, larg / 2, 0), Vector3.new(0, -larg / 2, 0)
	a.Parent, b.Parent = p, p
	local r = Instance.new("Trail")
	r.Attachment0, r.Attachment1 = a, b
	r.Color = ColorSequence.new(P.branco, P.medio)
	r.LightEmission = 0.6
	r.FaceCamera = true
	r.Lifetime = dura
	r.Transparency = F.sequencia({ { 0, 0.35 }, { 1, 1 } })
	r.WidthScale = F.sequencia({ { 0, 1 }, { 1, 0 } })
	r.Parent = p
end

-- Braço erguido e um sopro de gelo na ponta da varinha.
local function gesto(autor: Player?, forte: boolean)
	local personagem = autor and autor.Character
	if not personagem then
		return
	end
	F.braco(personagem, "Right", 92, 0)
	task.delay(if forte then 0.24 else 0.12, F.braco, personagem, "Right", F.DESCANSO, 0.22, Enum.EasingStyle.Quad)
	local gema = F.pontaDaVarinha(autor)
	if gema then
		Vfx.golpe(gema, if forte then 1 else 0.45, P, {})
	end
end

-- Placa de gelo liso no chão, com rachaduras claras.
local function piso(ponto: Vector3, raio: number, duracao: number, fendas: number)
	local placa = vidro(F.disco(ponto, 1, P.medio, 0.3))
	placa.Reflectance = 0.2
	F.animar(placa, 0.35, { Size = Vector3.new(0.12, raio * 2, raio * 2) })
	F.rachaduras(ponto + Vector3.new(0, 0.1, 0), raio * 0.9, P.branco, fendas, duracao)
	task.delay(duracao, F.apagar, { placa }, 0.6)
end

------------------------------------------------------------ lasca e estaca
local voando: { [any]: { viva: boolean, estaca: boolean } } = {}
function E.GeloTiro(d)
	local estaca = d.tipo == "EstacaDeGelo"
	gesto(d.autor, estaca)
	local velho = voando[d.id]
	if velho then
		velho.viva = false
	end
	local este = { viva = true, estaca = estaca }
	voando[d.id] = este
	local larg, comp = if estaca then 1.15 else 0.5, if estaca then 9.5 else 2.8
	local lista = { cristal(P.medio) }
	if estaca then
		-- Três farpas abertas na cauda.
		for i = 2, 4 do
			lista[i] = cristal(P.claro)
		end
		Vfx.onda(CFrame.lookAlong(d.origem, d.direcao) * PARA_CIMA, 0.4, 3.6, 0.7, P.branco, 0.25)
	end
	F.luz(lista[1].casca, P.claro, if estaca then 16 else 8, 2)
	rastro(lista[1].casca, larg * 0.8, if estaca then 0.3 else 0.14)
	local de: Vector3 = F.pontaDaVarinha(d.autor) or d.origem
	seguir(function(t)
		if not este.viva or t > d.alcance / d.velocidade + 0.2 then
			return false
		end
		-- Sai da varinha e entra na linha da mira.
		local onde: Vector3 = d.origem + d.direcao * (d.velocidade * t - comp * 0.4) + (de - d.origem) * math.max(0, 1 - t * 8)
		local pose = CFrame.lookAlong(onde, d.direcao) * CFrame.Angles(0, 0, t * 9)
		lista[1].por(pose, larg, comp)
		for i = 2, #lista do
			lista[i].por(pose * CFrame.Angles(0, 0, i * 2.094) * CFrame.new(0, larg * 0.6, comp * 0.28) * CFrame.Angles(-0.24, 0, 0), larg * 0.45, comp * 0.36)
		end
		return true
	end, function()
		acabarTodos(lista)
		if voando[d.id] == este then
			voando[d.id] = nil
		end
	end)
end

function E.GeloBate(d)
	local tiro = voando[d.id]
	local estaca = tiro ~= nil and tiro.estaca
	if tiro and d.fim then
		tiro.viva = false
	end
	local r = if estaca then 1.6 else 0.8
	Vfx.golpe(d.ponto, r, P, {})
	-- Atravessou: os cacos seguem em frente. Acabou: voltam.
	cacos(CFrame.new(d.ponto), Vector3.one * r, if estaca then 9 else 4, r, 7 + r * 5, d.direcao * (if d.fim then -0.5 else 1.4))
	if estaca then
		Vfx.onda(CFrame.lookAlong(d.ponto, d.direcao) * PARA_CIMA, 0.5, 5, 0.8, P.claro, 0.28)
		neve(d.ponto, 2.4, 10)
		tremer(d.ponto, 0.4)
	end
end

------------------------------------------------------------ frio acumulado
-- Uma coroa pequena por alvo, um cristal por ponto de Frio. Avisos seguidos só
-- atualizam a conta.
local marcas: { [Model]: { n: number, visto: number } } = {}
function E.Frio(d)
	local quem: Model? = d.quem
	if not quem or not quem.Parent then
		return
	end
	local velha = marcas[quem]
	if velha then
		velha.n, velha.visto = d.n, os.clock()
		return
	end
	local esta = { n = d.n, visto = os.clock() }
	marcas[quem] = esta
	local tam = medir(quem)
	local raio, escala = math.max(tam.X, tam.Z) / 2 + 0.3, math.clamp(tam.Y / 6, 0.8, 2)
	local lista: { Cristal }, cheio: { number } = {}, {}
	for i = 1, d.maximo do
		lista[i], cheio[i] = cristal(P.claro), 0
	end
	seguir(function(t)
		local onde = lugar(quem)
		local quieto = os.clock() - esta.visto
		if not onde or quieto > Config.Gelo.frio.memoria or (quieto > 0.4 and (quem:GetAttribute("Frio") or 0) <= 0) then
			return false
		end
		for i, c in lista do
			cheio[i] += ((if i <= esta.n then 1 else 0) - cheio[i]) * 0.2
			local volta = CFrame.new(onde.Position) * CFrame.Angles(0, t * 0.7 + 2 * math.pi * i / d.maximo, 0)
			c.por(volta * CFrame.new(0, -tam.Y * 0.22, -raio) * CFrame.Angles(1.3, 0, 0), 0.3 * escala * cheio[i], 1.1 * escala * cheio[i])
		end
		return true
	end, function()
		acabarTodos(lista)
		if marcas[quem] == esta then
			marcas[quem] = nil
		end
	end)
end

local presos: { [Model]: {} } = {}
function E.Congela(d)
	local quem: Model? = d.quem
	local onde = lugar(quem)
	if not quem or not onde then
		return
	end
	local marca = marcas[quem]
	if marca then
		marca.visto = -math.huge
	end
	local vez = {}
	presos[quem] = vez
	local tam = medir(quem) * 1.12
	local bloco = vidro(F.peca(Enum.PartType.Block, tam, onde, P.claro, 0.45))
	local function eixo(): CFrame?
		return if presos[quem] == vez then lugar(quem) else nil
	end
	local brotos: { Broto } = {}
	for i = 1, 8 do
		local a = 2 * math.pi * (i + sorte:NextNumber(-0.25, 0.25)) / 8
		brotos[i] = { base = CFrame.new(0, -tam.Y / 2, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -math.max(tam.X, tam.Z) * 0.5) * CFrame.Angles(sorte:NextNumber(0.9, 1.25), 0, 0), larg = tam.Y * 0.2, comp = tam.Y * sorte:NextNumber(0.5, 0.85), atraso = i * 0.012 }
	end
	-- Mais longo que o gelo de propósito: os cristais quebram junto com ele, sem se recolher.
	brotar(brotos, d.tempo + 0.3, eixo)
	Vfx.golpe(onde.Position, math.clamp(tam.Y * 0.25, 1, 3), P, {})
	Vfx.onda(onde * CFrame.new(0, -tam.Y / 2, 0), 1, tam.Y, 0.8, P.branco, 0.3)
	local ultimo: CFrame = onde
	seguir(function(t)
		local agora = eixo()
		if not agora or t >= d.tempo then
			return false
		end
		-- Treme de leve antes de quebrar.
		local tremor = math.max(0, 1 - (d.tempo - t) / 0.35) * 0.09
		ultimo = agora
		bloco.Size = tam * (0.6 + 0.4 * suave(t / 0.12))
		bloco.CFrame = agora * CFrame.new(sorte:NextNumber(-tremor, tremor), 0, sorte:NextNumber(-tremor, tremor))
		return true
	end, function()
		bloco:Destroy()
		if presos[quem] == vez then
			presos[quem] = nil
			cacos(ultimo, tam, 14, tam.Y * 0.2, 11)
			neve(ultimo.Position, tam.Y * 0.5, 14)
			F.clarao(ultimo.Position, P.claro, tam.Y * 3, 0.25)
			tremer(ultimo.Position, 0.3)
		end
	end)
end

------------------------------------------------------------ nevasca curta
-- Sopro em leque, baixo e largo: agulhas rentes ao chão, frentes de vento e ar frio.
function E.NevascaCurta(d)
	gesto(d.autor, true)
	-- A origem é o meio do corpo do mago; o sopro corre rente ao chão e não o segue.
	local pe: Vector3 = d.origem - Vector3.new(0, 2.8, 0)
	local leque = CFrame.lookAlong(pe, d.direcao)
	local meio = math.rad(d.angulo) / 2
	local base = Vfx.base(leque)
	local sopros: { ParticleEmitter } = {}
	for i = -2, 2 do
		local bico = Instance.new("Attachment")
		bico.CFrame = CFrame.new(0, 1.2, 0) * CFrame.Angles(0, meio * i / 2.4, 0)
		bico.Parent = base
		table.insert(sopros, Vfx.fluxo(bico, { tex = "fumaca", cor = ColorSequence.new(P.branco, P.fumaca), tam = { { 0, 0.8 }, { 1, 6 } }, vida = { 0.45, 0.6 }, alfa = { { 0, 0.5 }, { 0.6, 0.7 }, { 1, 1 } }, cena = 0.4, z = -1, vel = { d.alcance * 1.4, d.alcance * 1.8 }, rumo = Enum.NormalId.Front, abre = Vector2.new(6, 6), giro = { -60, 60 } }, 12))
		table.insert(sopros, Vfx.fluxo(bico, { tex = "faisca", cor = P.branco, tam = { { 0, 0.5 }, { 1, 0.1 } }, vida = { 0.4, 0.6 }, brilho = 2, luz = 0.6, vel = { d.alcance * 1.4, d.alcance * 2 }, rumo = Enum.NormalId.Front, abre = Vector2.new(8, 8) }, 26))
	end
	local agulhas: { { p: BasePart, a: number, y: number, fase: number, ritmo: number, comp: number } } = {}
	for i = 1, 34 do
		local branca = i % 2 == 0
		local p = Vfx.forma("pedra", if branca then P.branco else P.claro, if branca then 0 else 0.2)
		p.Material = if branca then Enum.Material.Neon else Enum.Material.Glass
		agulhas[i] = { p = p, a = meio * (i / 17.5 - 1), y = sorte:NextNumber(0.3, 2.2), fase = sorte:NextNumber(0, 1), ritmo = sorte:NextNumber(2, 2.9), comp = sorte:NextNumber(2.4, 5) }
	end
	local frentes: { Vfx.Viga } = {}
	for i = 1, 3 do
		frentes[i] = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = if i == 2 then P.branco else P.claro, larg = { 0, 0 }, alfa = { { 0, 1 }, { 0.3, 0.55 }, { 0.7, 0.55 }, { 1, 1 } }, luz = 0.5, partes = 14 })
	end
	local total: number = d.duracao + 0.45
	seguir(function(t)
		if t >= total then
			return false
		end
		if t >= d.duracao then
			for _, e in sopros do
				e.Enabled = false
			end
		end
		for _, x in agulhas do
			local q = t * x.ritmo - x.fase
			-- Cada volta é uma agulha nova; depois do sopro não nasce mais nenhuma.
			local nasce = (math.floor(q) + x.fase) / x.ritmo
			local k = if q >= 0 and nasce < d.duracao then q % 1 else 0
			local some = math.sin(k * math.pi)
			x.p.Size = Vector3.new(math.max(0.02, 0.4 * some), math.max(0.02, 0.4 * some), math.max(0.02, x.comp * some))
			x.p.CFrame = leque * CFrame.Angles(0, x.a, 0) * CFrame.new(0, x.y * (0.6 + 0.5 * k), -d.alcance * k)
		end
		for i, f in frentes do
			local q = t * 1.9 - (i - 1) / 3
			local k = if q >= 0 and math.floor(q) + (i - 1) / 3 < d.duracao * 1.9 then q % 1 else 0
			local r = 1 + (d.alcance - 1) * k
			local lado, fundo = math.sin(meio) * r, -math.cos(meio) * r
			f.a.CFrame = Vfx.rumo(Vector3.new(-lado, 0.6, fundo), Vector3.new(math.cos(meio), 0, -math.sin(meio)))
			f.b.CFrame = Vfx.rumo(Vector3.new(lado, 0.6, fundo), Vector3.new(math.cos(meio), 0, math.sin(meio)))
			local puxa = 4 / 3 * math.tan(meio / 2) * r
			f.viga.CurveSize0, f.viga.CurveSize1 = puxa, puxa
			f.viga.Width0 = 1.2 * math.sin(k * math.pi)
			f.viga.Width1 = f.viga.Width0
		end
		return true
	end, function()
		for _, x in agulhas do
			x.p:Destroy()
		end
		Debris:AddItem(base, 0.4)
	end)
	tremer(pe, 0.4)
end

------------------------------------------------------------ chão congelado
function E.ChaoCongelado(d)
	gesto(d.autor, true)
	local ponto: Vector3, raio: number = d.ponto, d.raio
	piso(ponto, raio, d.duracao, 6)
	Vfx.golpe(ponto + Vector3.new(0, 1, 0), 2.4, P, {})
	Vfx.onda(CFrame.new(ponto), 1, raio, 1, P.branco, 0.38)
	-- Só a borda tem cristais, baixos: o meio fica liso.
	local borda: { Broto } = {}
	for i = 1, 18 do
		local a = 2 * math.pi * (i + sorte:NextNumber(-0.3, 0.3)) / 18
		borda[i] = { base = CFrame.new(ponto) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -raio) * CFrame.Angles(sorte:NextNumber(0.5, 1), 0, 0), larg = sorte:NextNumber(0.6, 1), comp = sorte:NextNumber(1.8, 3.6), atraso = 0.25 + sorte:NextNumber(0, 0.12) }
	end
	brotar(borda, d.duracao + 0.3)
	local ar = Vfx.base(CFrame.new(ponto + Vector3.new(0, 0.6, 0)))
	ar.Size = Vector3.new(raio * 1.5, 0.2, raio * 1.5)
	local nevoa = Vfx.fluxo(ar, { tex = "fumaca", cor = P.fumaca, tam = { { 0, 2 }, { 1, 5 } }, vida = { 1, 1.6 }, alfa = { { 0, 1 }, { 0.3, 0.75 }, { 1, 1 } }, cena = 0.6, vel = { 0.4, 1.2 }, abre = Vector2.new(80, 80) }, 9)
	local brilho = Vfx.fluxo(ar, { tex = "faisca", cor = P.branco, tam = { { 0, 0 }, { 0.5, 0.45 }, { 1, 0 } }, vida = { 0.5, 0.9 }, brilho = 2, luz = 0.7, vel = { 0.5, 2 } }, 12)
	task.delay(d.duracao, function()
		nevoa.Enabled, brilho.Enabled = false, false
	end)
	Debris:AddItem(ar, d.duracao + 1.6)
	tremer(ponto, 0.5)
end

------------------------------------------------------------ muralha glacial
local muralhas: { { onde: Vector3, viva: boolean } } = {}
function E.Muralha(d)
	gesto(d.autor, true)
	local tam: Vector3 = d.tamanho
	local esta = { onde = d.onde.Position, viva = true }
	table.insert(muralhas, esta)
	local n = math.max(3, math.round(tam.X / 2.9))
	local passo = tam.X / n
	local colunas: { { bloco: BasePart, esq: BasePart, dir: BasePart, miolo: BasePart, base: CFrame, alto: number, bico: number, cume: number, atraso: number } } = {}
	for i = 1, n do
		local x = (i - 0.5) * passo - tam.X / 2
		local meio = 1 - math.abs(x) / (tam.X / 2)
		local cor = if i % 3 == 0 then P.claro elseif i % 3 == 1 then P.medio else P.escuro
		local miolo = Vfx.forma("pedra", P.branco)
		miolo.Material = Enum.Material.Neon
		colunas[i] = {
			-- Cada bloco termina em duas cunhas, com o cume fora do centro.
			bloco = vidro(F.peca(Enum.PartType.Block, Vector3.one * 0.05, d.onde, cor, 0.2)),
			esq = vidro(F.peca(Enum.PartType.Wedge, Vector3.one * 0.05, d.onde, cor, 0.2)),
			dir = vidro(F.peca(Enum.PartType.Wedge, Vector3.one * 0.05, d.onde, cor, 0.2)),
			miolo = miolo, bico = tam.Y * sorte:NextNumber(0.2, 0.36), cume = sorte:NextNumber(0.25, 0.75),
			base = d.onde * CFrame.new(x, -tam.Y / 2, sorte:NextNumber(-0.25, 0.25)) * CFrame.Angles(0, sorte:NextNumber(-0.22, 0.22), sorte:NextNumber(-0.05, 0.05)),
			alto = tam.Y * (0.5 + 0.2 * meio + sorte:NextNumber(-0.06, 0.06)),
			-- Nasce das duas pontas para o meio.
			atraso = meio * 0.3,
		}
		task.delay(meio * 0.3, neve, (d.onde * CFrame.new(x, 1 - tam.Y / 2, 0)).Position, 1.6, 4)
	end
	F.luz(colunas[(n + 1) // 2].bloco, P.claro, 22, 1.5)
	tremer(esta.onde, 0.9)
	local parte: BasePart? = d.parte
	local vida = parte and parte:GetAttribute("Vida")
	local sumiu: number? = nil
	local abalo = 0
	seguir(function(t)
		if not esta.viva or t > d.duracao + 0.5 then
			return false
		end
		if parte then
			if not parte.Parent and not sumiu then
				sumiu = t
			end
			-- Cada golpe segurado solta lascas e balança a parede.
			local agora = parte:GetAttribute("Vida")
			if typeof(agora) == "number" and typeof(vida) == "number" and agora < vida and not sumiu then
				abalo = 0.22
				cacos(d.onde, tam * 0.8, 5, 1, 9)
			end
			vida = agora
		end
		local fica = if sumiu then 1 - (t - sumiu) / 0.25 else 1
		if fica <= 0 then
			return false
		end
		if t > 0.7 and fica == 1 and abalo == 0 then
			return true
		end
		abalo = if abalo > 0.02 then abalo * 0.86 else 0
		for _, c in colunas do
			local sobe = suave((t - c.atraso) / 0.22) * fica
			local alto = math.max(0.05, c.alto * sobe)
			local base = c.base * CFrame.new(sorte:NextNumber(-abalo, abalo), 0, sorte:NextNumber(-abalo, abalo))
			c.bloco.Size = Vector3.new(passo * 1.02, alto, tam.Z)
			c.bloco.CFrame = base * CFrame.new(0, alto / 2, 0)
			local bico, e, f = math.max(0.05, c.bico * sobe), passo * 1.02 * c.cume, passo * 1.02 * (1 - c.cume)
			c.esq.Size, c.dir.Size = Vector3.new(tam.Z, bico, e), Vector3.new(tam.Z, bico, f)
			c.esq.CFrame = base * CFrame.new(-f / 2, alto + bico / 2, 0) * CFrame.Angles(0, math.pi / 2, 0)
			c.dir.CFrame = base * CFrame.new(e / 2, alto + bico / 2, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			c.miolo.Size = Vector3.new(passo * 0.3, alto * 1.05, tam.Z * 0.4)
			c.miolo.CFrame = base * CFrame.new(0, alto * 0.55, 0)
		end
		return true
	end, function()
		for _, c in colunas do
			for _, p in { c.bloco, c.esq, c.dir, c.miolo } do
				p:Destroy()
			end
		end
		local i = table.find(muralhas, esta)
		if i then
			table.remove(muralhas, i)
		end
	end)
end

function E.MuralhaQuebra(d)
	local onde: CFrame, tam: Vector3 = d.onde, d.tamanho
	for _, m in muralhas do
		if (m.onde - onde.Position).Magnitude < 1 then
			m.viva = false
		end
	end
	cacos(onde, tam, 28, 2.4, 12)
	for i = -1, 1 do
		neve((onde * CFrame.new(i * tam.X * 0.32, -tam.Y * 0.2, 0)).Position, 4, 12)
	end
	Vfx.onda(onde * CFrame.new(0, -tam.Y / 2, 0), 2, tam.X * 0.6, 1.2, P.branco, 0.4)
	F.clarao(onde.Position, P.claro, tam.X * 1.4, 0.3)
	tremer(onde.Position, 0.9)
end

------------------------------------------------------------ trilha de gelo
-- Pista que se estende para a frente, com cristais deitados no sentido dela.
function E.Trilha(d)
	gesto(d.autor, true)
	local onde: CFrame, tam: Vector3 = d.onde, d.tamanho
	local larg, comp = tam.X, tam.Z
	local pista = vidro(F.peca(Enum.PartType.Block, Vector3.one * 0.05, onde, P.medio, 0.3))
	pista.Reflectance = 0.2
	local centro = vidro(F.peca(Enum.PartType.Block, Vector3.one * 0.05, onde, P.claro, 0.5))
	local beira: { Broto } = {}
	for i = 1, 11 do
		for lado = -1, 1, 2 do
			local k = (i - 0.5) / 11
			table.insert(beira, { base = onde * CFrame.new(lado * larg / 2, 0, comp * (0.5 - k)) * CFrame.Angles(0, -lado * 0.45, 0) * CFrame.Angles(sorte:NextNumber(0.35, 0.6), 0, 0), larg = sorte:NextNumber(0.7, 1.1), comp = sorte:NextNumber(3, 5), atraso = k * 0.4 })
		end
	end
	brotar(beira, d.duracao)
	-- Riscos de vento que correm pela pista e mostram o sentido.
	local base = Vfx.base(onde)
	local riscos: { { f: Vfx.Viga, x: number, fase: number } } = {}
	for i = 1, 5 do
		riscos[i] = { f = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = if i % 2 == 0 then P.branco else P.claro, larg = { 0.5, 0.1 }, alfa = { { 0, 1 }, { 0.7, 0.35 }, { 1, 0.1 } }, luz = 0.5, partes = 2 }), x = (i - 3) * larg * 0.17, fase = i * 0.37 % 1 }
	end
	seguir(function(t)
		if t >= d.duracao then
			return false
		end
		-- Cresce de trás para a frente e some no mesmo sentido.
		local de = comp * (1 - math.min(1, (d.duracao - t) / 0.35))
		local ate = comp * suave(t / 0.45)
		local meio = CFrame.new(0, 0.1, comp / 2 - (de + ate) / 2)
		local c = math.max(0.05, ate - de)
		pista.Size, centro.Size = Vector3.new(larg, 0.14, c), Vector3.new(larg * 0.34, 0.14, c)
		pista.CFrame, centro.CFrame = onde * meio, onde * meio * CFrame.new(0, 0.04, 0)
		for _, r in riscos do
			local z = ((t * 1.3 + r.fase) % 1) * (comp + 8)
			local a, b = math.clamp(z - 8, de, ate), math.clamp(z, de, ate)
			r.f.a.Position = Vector3.new(r.x, 0.5, comp / 2 - a)
			r.f.b.Position = Vector3.new(r.x, 0.5, comp / 2 - b)
			r.f.viga.Enabled = b - a > 0.1
		end
		return true
	end, function()
		pista:Destroy()
		centro:Destroy()
		base:Destroy()
	end)
	Vfx.onda(onde * CFrame.new(0, 0, comp / 2), 1, larg * 0.7, 0.7, P.branco, 0.3)
	tremer(onde.Position, 0.3)
end

------------------------------------------------------------ armadura de geada
local armaduras: { [Model]: {} } = {}
function E.ArmaduraDeGeada(d)
	gesto(d.autor, true)
	local quem: Model? = d.quem
	local raiz = corpo(quem)
	if not quem or not raiz then
		return
	end
	local vez = {}
	armaduras[quem] = vez
	local placas: { { p: BasePart, a: number, y: number, tam: Vector3, atraso: number } } = {}
	for i = 1, 12 do
		-- Três voltas de quatro placas: ombros, peito e cintura.
		local volta = (i - 1) // 4
		local p = vidro(F.peca(Enum.PartType.Block, Vector3.one * 0.05, raiz.CFrame, if i % 3 == 0 then P.branco elseif i % 3 == 1 then P.claro else P.medio, 0.15))
		placas[i] = { p = p, a = math.pi / 2 * i + volta * 0.8, y = 1.35 - volta * 1.15, tam = Vector3.new(1.05, 1.05, 0.2) * (1 - volta * 0.12), atraso = i * 0.02 }
	end
	Vfx.onda(raiz.CFrame * CFrame.new(0, -2.8, 0), 1, 5, 0.8, P.claro, 0.35)
	task.delay(0.3, function()
		if corpo(quem) then
			Vfx.golpe(raiz.Position, 1.5, P, {})
		end
	end)
	seguir(function(t)
		if armaduras[quem] ~= vez or not corpo(quem) or t >= d.duracao then
			return false
		end
		for _, x in placas do
			-- Vêm de fora e encaixam em volta do corpo.
			local k = suave((t - x.atraso) / 0.3)
			x.p.Size = x.tam * math.max(0.02, k)
			x.p.CFrame = raiz.CFrame * CFrame.Angles(0, x.a + t * 0.5, 0) * CFrame.new(0, x.y + math.sin(t * 2 + x.a) * 0.06, -1.75 - (1 - k) * 4) * CFrame.Angles(-0.18, 0, 0) * CFrame.Angles(0, 0, math.pi / 4)
		end
		return true
	end, function()
		for _, x in placas do
			x.p:Destroy()
		end
		if armaduras[quem] == vez then
			armaduras[quem] = nil
			cacos(raiz.CFrame, Vector3.new(3, 4, 3), 9, 0.9, 8)
			neve(raiz.Position, 2, 8)
		end
	end)
end

-- O golpe volta como geada em quem bateu.
function E.GeadaDevolve(d)
	local onde = lugar(d.quem)
	if onde then
		cacos(onde, Vector3.new(2, 2, 2), 5, 0.8, 9)
		neve(onde.Position, 2, 8)
		F.clarao(onde.Position, P.claro, 10, 0.2)
	end
end

------------------------------------------------------------ coroa de inverno
type Coroa = { lancas: { Cristal }, poses: { CFrame }, solta: boolean }
local LANCA_LARG, LANCA_COMP = 0.8, 6.4
local function lancaDaCoroa(): Cristal
	local c = cristal(P.medio)
	rastro(c.casca, 0.6, 0.22)
	return c
end

local coroas: { [Model]: Coroa } = {}
function E.Coroa(d)
	gesto(d.autor, true)
	local quem: Model? = d.quem
	local raiz = corpo(quem)
	if not quem or not raiz then
		return
	end
	local esta: Coroa = { lancas = {}, poses = {}, solta = false }
	coroas[quem] = esta
	for i = 1, d.quantas do
		esta.lancas[i], esta.poses[i] = lancaDaCoroa(), raiz.CFrame
	end
	F.luz(esta.lancas[1].casca, P.claro, 18, 1.6)
	F.circuloMagico(raiz.CFrame * CFrame.new(0, -2.7, 0), 4.5, P.claro, 0.6)
	Vfx.golpe(raiz.Position + Vector3.new(0, 3, 0), 1.8, P, {})
	local apagada: number? = nil
	seguir(function(t)
		if esta.solta or coroas[quem] ~= esta or not corpo(quem) or t > d.duracao + 0.6 then
			return false
		end
		-- O atributo pode cair um pouco antes do aviso do disparo: espera por ele.
		if t > 0.5 and not quem:GetAttribute("CoroaAtiva") then
			apagada = apagada or t
			if t - (apagada :: number) > 0.4 then
				return false
			end
		else
			apagada = nil
		end
		for i, c in esta.lancas do
			local k = suave((t - (i - 1) * 0.06) / 0.3)
			-- Em pé e abertas para fora, como as pontas de uma coroa.
			esta.poses[i] = CFrame.new(raiz.Position) * CFrame.Angles(0, t * 1.5 + 2 * math.pi * i / d.quantas, 0) * CFrame.new(0, 2.6 + math.sin(t * 2.4 + i) * 0.2 - (1 - k) * 4, -3.6) * CFrame.Angles(1.2, 0, 0)
			c.por(esta.poses[i], LANCA_LARG * k, LANCA_COMP * k)
		end
		return true
	end, function()
		if coroas[quem] == esta then
			coroas[quem] = nil
		end
		-- No disparo, quem cuida das lanças é CoroaDispara.
		if not esta.solta then
			for i, c in esta.lancas do
				cacos(esta.poses[i], Vector3.one, 2, 1, 6)
				c.fim()
			end
		end
	end)
end

function E.CoroaDispara(d)
	gesto(d.autor, true)
	local quem: Model? = d.quem
	local coroa = quem and coroas[quem]
	local onde = lugar(quem)
	local alvos: { Vector3 } = d.alvos
	if not coroa then
		-- Entrou no jogo depois da coroa: monta as lanças na hora.
		if not onde then
			return
		end
		local nova: Coroa = { lancas = {}, poses = {}, solta = true }
		for i = 1, #alvos do
			nova.lancas[i] = lancaDaCoroa()
			nova.poses[i] = onde * CFrame.Angles(0, 2 * math.pi * i / #alvos, 0) * CFrame.new(0, 2.6, -3.6) * CFrame.Angles(1.2, 0, 0)
		end
		coroa = nova
	end
	local esta = coroa :: Coroa
	esta.solta = true
	local tempo: number = math.max(0.1, d.tempo)
	seguir(function(t)
		if #alvos == 0 or t >= tempo then
			return false
		end
		-- Primeiro todas viram para a mira; depois partem juntas.
		local vira, voa = suave(t / (tempo * 0.45)), math.clamp((t / tempo - 0.45) / 0.55, 0, 1) ^ 1.6
		for i, c in esta.lancas do
			local de, alvo = esta.poses[i], alvos[(i - 1) % #alvos + 1]
			local rumo = alvo - de.Position
			if rumo.Magnitude > 0.1 then
				local mira = CFrame.lookAlong(de.Position, rumo)
				c.por(de:Lerp(mira, vira) + rumo * voa, LANCA_LARG, LANCA_COMP)
			end
		end
		return true
	end, function()
		acabarTodos(esta.lancas)
		local anterior: Vector3? = nil
		for _, alvo in alvos do
			-- Várias no mesmo ponto: um clarão só, com cacos de todas.
			if not anterior or (alvo - anterior).Magnitude > 4 then
				Vfx.golpe(alvo, 1.9, P, {})
				Vfx.onda(CFrame.new(alvo), 0.8, 6, 1, P.branco, 0.3)
				neve(alvo, 3, 10)
				anterior = alvo
			end
			cacos(CFrame.new(alvo), Vector3.one * 1.5, 4, 1.5, 12)
		end
		if alvos[1] then
			tremer(alvos[1], 1)
			F.impactoNaTela(alvos[1], 0.4)
		end
	end)
end

------------------------------------------------------------ zero absoluto
-- A luz é sugada, tudo para por um instante e então estoura.
local SILENCIO = 0.2
function E.ZeroAbsoluto(d)
	gesto(d.autor, true)
	local quem: Model? = d.quem
	local raiz = corpo(quem)
	if not raiz then
		return
	end
	local raio: number, espera: number = d.raio, d.espera
	local suga = math.max(0.1, espera - SILENCIO)
	F.tingir(raiz.Position, Color3.fromRGB(104, 132, 184), suga, SILENCIO, 0.6)
	Vfx.implosao(raiz.Position, raio * 0.35, P, suga)
	local aro = Vfx.aro(P.medio, P.branco, 8)
	local gema = cristal(P.medio)
	F.luz(gema.casca, P.claro, 20, 2)
	local agulhas: { { p: BasePart, a: number, y: number, atraso: number } } = {}
	for i = 1, 30 do
		local branca = i % 2 == 0
		local p = Vfx.forma("pedra", if branca then P.branco else P.claro, if branca then 0 else 0.2)
		p.Material = if branca then Enum.Material.Neon else Enum.Material.Glass
		agulhas[i] = { p = p, a = i * 2.39996, y = sorte:NextNumber(-1.8, 5), atraso = sorte:NextNumber(0, 0.45) * suga }
	end
	seguir(function(t)
		if not corpo(quem) or t >= espera then
			return false
		end
		local centro = raiz.Position
		-- O aro mostra o alcance e fecha junto com a luz.
		local fecha = math.clamp((t / suga - 0.55) / 0.45, 0, 1) ^ 2
		aro.base.CFrame = CFrame.new(centro - Vector3.new(0, 2.5, 0))
		aro.mudar(math.max(0.05, raio * (1 - fecha)), 0.9 * suave(t / 0.2) * (1 - fecha))
		for _, x in agulhas do
			local q = math.clamp((t - x.atraso) / (suga * 0.55), 0, 1)
			local some = math.sin(q * math.pi)
			local fora = CFrame.Angles(0, x.a, 0) * CFrame.new(0, x.y * (1 - q), -raio * (1 - q * q)) * CFrame.Angles(0, math.pi, 0)
			x.p.Size = Vector3.new(math.max(0.02, 0.35 * some), math.max(0.02, 0.35 * some), math.max(0.02, 4 * some))
			x.p.CFrame = CFrame.new(centro) * fora
		end
		-- No silêncio, só resta um ponto branco sobre a cabeça.
		local k = if t < suga then suave(t / suga) else 0.12
		gema.por(CFrame.new(centro + Vector3.new(0, 5, 0)) * CFrame.Angles(0, t * 3, 0) * PARA_CIMA, 1.5 * k, 4.4 * k)
		return true
	end, function()
		aro.base:Destroy()
		gema.fim()
		for _, x in agulhas do
			x.p:Destroy()
		end
	end)
end

function E.ZeroEstoura(d)
	local ponto: Vector3, raio: number = d.ponto, d.raio
	local alto = ponto + Vector3.new(0, 3, 0)
	Vfx.golpe(alto, raio * 0.2, P, { fumaca = true })
	Vfx.onda(CFrame.new(ponto), 2, raio, 5, P.branco, 0.45)
	Vfx.onda(CFrame.new(alto), 2, raio * 0.8, 1.6, P.claro, 0.35)
	piso(ponto, raio, 1.5, 8)
	-- Uma flor de estacas que corre do centro para a borda.
	local flor: { Broto } = {}
	for anel, quantas in { 6, 10, 14 } do
		local r = raio * (anel * 0.3 - 0.08)
		for i = 1, quantas do
			local a = 2 * math.pi * (i + anel * 0.5 + sorte:NextNumber(-0.2, 0.2)) / quantas
			table.insert(flor, { base = CFrame.new(ponto) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(1.25 - anel * 0.17, 0, 0), larg = 1.3 + anel * 0.25, comp = (5 + anel * 1.6) * sorte:NextNumber(0.75, 1.2), atraso = (anel - 1) * 0.06 + sorte:NextNumber(0, 0.03) })
		end
	end
	brotar(flor, 1.5)
	task.delay(1.25, cacos, CFrame.new(ponto + Vector3.new(0, 2.5, 0)), Vector3.new(raio * 1.4, 4, raio * 1.4), 24, 1.8, 7)
	neve(alto, raio * 0.4, 40)
	F.clarao(alto, P.claro, raio * 2.4, 0.5)
	F.impactoNaTela(ponto, 1)
	tremer(ponto, 2.4)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

return {}
