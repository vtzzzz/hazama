--!strict
-- Visuais da magia de Fogo. As formas são malhas 3D (Vfx.forma): chama em camadas,
-- da brasa vermelha ao miolo claro. Nada de rastro preto, pedra ou fita chapada.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("Config"))
local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Malhas = require(script.Parent:WaitForChild("Malhas"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local F = Efeitos.ferramentas
local animar, tremer, sorte = F.animar, F.tremer, F.sorte

local P = Vfx.FOGO
local BRASA = Color3.fromRGB(196, 34, 16)
local CREME = Color3.fromRGB(255, 238, 190)
local FENIX: Vfx.Paleta = { branco = Color3.fromRGB(255, 250, 226), claro = Color3.fromRGB(255, 214, 96), medio = Color3.fromRGB(255, 120, 34), escuro = Color3.fromRGB(150, 24, 10), fumaca = P.fumaca }

local E: { [string]: (any) -> () } = {}

local function desligar(pai: Instance)
	for _, o in pai:GetDescendants() do
		if o:IsA("ParticleEmitter") or o:IsA("Trail") then
			(o :: any).Enabled = false
		end
	end
end

local function raizDe(personagem: Model?): BasePart?
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	return if raiz and raiz:IsA("BasePart") then raiz else nil
end

local function brasinhas(pai: Instance, tamanho: number, vel: number, taxa: number): ParticleEmitter
	return Vfx.fluxo(pai, { tex = "faisca", cor = ColorSequence.new(P.branco, P.medio), tam = { { 0, tamanho }, { 1, 0 } }, vida = { 0.5, 1.1 }, brilho = 3.5, luz = 1, vel = { vel * 0.4, vel }, freio = 1.5, queda = Vector3.new(0, 5, 0) }, taxa)
end

local function suave(k: number): number
	return 1 - (1 - math.clamp(k, 0, 1)) ^ 3
end

------------------------------------------------------------ bola de fogo
type Bola = { mudar: (onde: CFrame, tamanho: number, t: number, cauda: number) -> (), fim: () -> (), nucleo: BasePart }
-- Miolo claro, duas cascas que ondulam ao contrário e duas caudas de labaredas.
local function novaBola(): Bola
	local nucleo = Vfx.forma("bola1", P.branco)
	local meio = Vfx.forma("bola2", P.claro, 0.25)
	local casca = Vfx.forma("bola3", P.medio, 0.4)
	local cauda1 = Vfx.forma("cauda", P.medio, 0.15)
	local cauda2 = Vfx.forma("cauda", P.claro)
	local cauda3 = Vfx.forma("cauda", BRASA, 0.35)
	local m = Vfx.medida("cauda")
	return {
		nucleo = nucleo,
		mudar = function(onde: CFrame, tamanho: number, t: number, cauda: number)
			local pulso = 1 + 0.06 * math.sin(t * 26)
			nucleo.Size = Vector3.one * tamanho * 0.74 * pulso
			nucleo.CFrame = onde * CFrame.Angles(t * 5, t * 3, 0)
			meio.Size = Vector3.one * tamanho * 0.98
			meio.CFrame = onde * CFrame.Angles(-t * 4, t * 6, 1)
			casca.Size = Vector3.one * tamanho * 1.22 * (2 - pulso)
			casca.CFrame = onde * CFrame.Angles(t * 3, -t * 5, 2)
			for i, c in { cauda1, cauda2, cauda3 } do
				local l = tamanho * (if i == 1 then 1.28 elseif i == 2 then 0.9 else 1.5)
				local comprido = tamanho * cauda * (if i == 1 then 1 elseif i == 2 then 0.72 else 1.2) * (1 + 0.1 * math.sin(t * 30 + i * 2))
				c.Size = Vector3.new(l, math.max(0.02, comprido), l)
				-- +Y da malha aponta para trás.
				c.CFrame = onde * CFrame.Angles(math.pi / 2, 0, 0) * CFrame.Angles(0, t * (if i == 2 then -14 else 11) + i, 0) * CFrame.new(0, comprido * (0.5 - 0.2 / m.Y), 0)
			end
		end,
		fim = function()
			for _, x in { nucleo, meio, casca, cauda1, cauda2, cauda3 } do
				x:Destroy()
			end
		end,
	}
end

-- A bola cresce na ponta da varinha enquanto a tecla está apertada.
local naMao: Bola? = nil
local function segurar(jogador: Player, carga: number?)
	local ponta = if carga then F.pontaDaVarinha(jogador) else nil
	if not carga or not ponta then
		if naMao then
			naMao.fim()
			naMao = nil
		end
		return
	end
	local bola = naMao or novaBola()
	if not naMao then
		naMao = bola
		F.luz(bola.nucleo, P.claro, 14, 3)
	end
	local t = os.clock()
	local tam = 0.5 + carga * 2.3 + (if carga >= 1 then 0.18 * math.sin(t * 22) else 0)
	bola.mudar(CFrame.new(ponta + Vector3.new(0, tam * 0.35, 0)) * CFrame.Angles(-math.pi / 2, 0, 0), tam, t, 1.1)
end

local voando: { [number]: () -> () } = {}
function E.BolaVoa(d)
	local forca: number = d.forca or 0
	F.conjurar(d.autor, forca > 0.6)
	local de: Vector3 = F.pontaDaVarinha(d.autor) or d.origem
	local bola = novaBola()
	local tam = 1.9 + forca * 2.6
	F.luz(bola.nucleo, P.claro, 20 + forca * 16, 4)
	brasinhas(bola.nucleo, 0.35 + forca * 0.35, 9, 34 + forca * 40)
	Vfx.fluxo(bola.nucleo, { tex = "fumaca", cor = ColorSequence.new(P.medio, P.fumaca), tam = { { 0, tam * 0.7 }, { 1, tam * 1.5 } }, vida = { 0.4, 0.7 }, alfa = { { 0, 0.55 }, { 1, 1 } }, cena = 0.4, vel = { 1, 3 }, z = -1 }, 20 + forca * 18)
	local vivo = true
	local function acabar()
		if vivo then
			vivo = false
			voando[d.id] = nil
			bola.fim()
		end
	end
	voando[d.id] = acabar
	Vfx.onda(CFrame.lookAlong(de, d.direcao) * CFrame.Angles(math.pi / 2, 0, 0), 0.5, 2.5 + forca * 4, 0.8, P.claro, 0.25)
	local desvio = de - d.origem
	Vfx.enquanto(d.alcance / d.velocidade, function(t)
		if vivo then
			local onde: Vector3 = d.origem + d.direcao * d.velocidade * t + desvio * math.max(0, 1 - t * 6)
			bola.mudar(CFrame.lookAlong(onde, d.direcao), tam * math.min(1, 0.5 + t * 7), t, 2.1 + forca * 0.7)
		end
	end, acabar)
end

function E.BolaBate(d)
	local acabar = voando[d.id]
	if acabar then
		acabar()
	end
	local forca: number = d.forca or 0
	local onde: Vector3 = d.ponto - d.direcao * 0.6
	local r: number = d.area
	Vfx.estouro(onde, r * 0.72, P, 8 + math.floor(forca * 7), true)
	Vfx.golpe(onde, r * 0.5, P, { semClarao = false })
	F.clarao(onde, P.claro, r * 5, 0.4)
	tremer(onde, 0.5 + forca * 1.3)
	if forca > 0.6 then
		Vfx.onda(CFrame.new(onde) * CFrame.Angles(0.12, 0, -0.1), r * 0.3, r * 1.4, 1.2, P.claro, 0.35)
		F.impactoNaTela(onde, 0.5)
		task.delay(0.1, Vfx.estouro, onde + Vector3.new(0, r * 0.35, 0), r * 0.5, P, 7, false)
	end
	if d.reforcado then
		Vfx.onda(CFrame.new(onde), r * 0.4, r * 2.1, 2, CREME, 0.5)
	end
end

-- Chão em chamas: um punhado de labaredas baixas.
function E.ChaoEmBrasa(d)
	F.queimado(d.ponto, d.raio)
	type Foco = { f: Vfx.Fogo, onde: Vector3, alto: number, k: number }
	local focos: { Foco } = {}
	for i = 1, 8 do
		local a, r = i * 2.4, d.raio * math.sqrt(i / 8) * 0.85
		focos[i] = { f = Vfx.fogo(P, i, 3), onde = d.ponto + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), alto = sorte:NextNumber(2.2, 4.2), k = i }
	end
	local base = Vfx.base(CFrame.new(d.ponto + Vector3.new(0, 1, 0)))
	F.luz(base, P.medio, d.raio * 3, 2.4)
	Vfx.enquanto(d.duracao, function(t)
		local vida = suave(t / 0.25) * math.clamp((d.duracao - t) / 0.7, 0, 1)
		for _, x in focos do
			x.f.mudar(CFrame.new(x.onde), x.alto * vida, x.alto * 0.62 * vida, t + x.k)
		end
	end, function()
		base:Destroy()
		for _, x in focos do
			x.f.fim()
		end
	end)
end

------------------------------------------------------------ redemoinhos
-- A mesma conta do servidor (Fogo.lugarDoRedemoinho).
local function lugar(origem: Vector3, giro: number, i: number, t: number): Vector3
	local d = Config.Redemoinhos
	local a = giro + math.rad(d.abertura) * (i - (d.quantos + 1) / 2)
	local frente = Vector3.new(-math.sin(a), 0, -math.cos(a))
	local lado = Vector3.new(math.cos(a), 0, -math.sin(a))
	return origem + frente * (3 + d.velocidade * t) + lado * math.sin(t * 3.2 + i * 2.1) * 2.6
end

local tamanhos: { [string]: number } = {}
function E.RedemoinhoCresce(d)
	tamanhos[d.id .. "/" .. d.i] = 1 + Config.Redemoinhos.reforcoDoMuro
end

local function redemoinho(d: any, i: number)
	local c = Config.Redemoinhos
	local chave = d.id .. "/" .. i
	tamanhos[chave] = 1
	-- Três funis, um dentro do outro, girando em velocidades diferentes.
	local laminas: { { p: BasePart, r: number, h: number, giro: number } } = {}
	for k, x in { { BRASA, 1.12, 1.0, 9, 0.3 }, { P.medio, 1, 1.04, 13, 0.05 }, { P.claro, 0.8, 0.94, 17, 0 }, { P.branco, 0.52, 0.8, 22, 0 } } do
		table.insert(laminas, { p = Vfx.forma("funil" .. (k - 1) % 3 + 1, x[1] :: Color3, x[5] :: number), r = x[2] :: number, h = x[3] :: number, giro = x[4] :: number })
	end
	local pe = Vfx.fogo(P, i, 3)
	local centro = Vfx.base(CFrame.new(d.origem))
	F.luz(centro, P.medio, 30, 4)
	brasinhas(centro, 0.7, 26, 60)
	-- Rastro: chamas que ficam no chão por onde ele passou.
	type Rastro = { f: Vfx.Fogo, onde: Vector3, desde: number, alto: number }
	local rastro: { Rastro } = {}
	local proximo, escala = 0, 1
	local total: number = c.duracao
	Vfx.enquanto(total + 1.1, function(t, dt)
		local andando = math.min(t, total)
		local vida = suave(t / 0.35) * math.clamp((total + 0.3 - t) / 0.3, 0, 1)
		escala += ((tamanhos[chave] or 1) - escala) * (1 - math.exp(-6 * dt))
		local onde = lugar(d.origem, d.giro, i, andando)
		local inclina = CFrame.Angles(math.sin(t * 4 + i) * 0.1, 0, math.cos(t * 3.4 + i) * 0.1)
		for k, x in laminas do
			local r = c.raio * 0.92 * x.r * escala * math.max(0.02, vida) * (1 + 0.06 * math.sin(t * 15 + k))
			local h = 14 * x.h * escala * math.max(0.02, vida)
			x.p.Size = Vector3.new(r * 2, h, r * 2)
			x.p.CFrame = CFrame.new(onde) * inclina * CFrame.Angles(0, -t * x.giro + k * 1.6, 0) * CFrame.new(0, h / 2, 0)
		end
		pe.mudar(CFrame.new(onde), 5.5 * escala * vida, 5 * escala * vida, t * 1.6)
		centro.CFrame = CFrame.new(onde + Vector3.new(0, 4, 0))
		if t > proximo and t < total then
			proximo = t + 0.13
			table.insert(rastro, { f = Vfx.fogo(P, #rastro + i, 3), onde = onde + Vector3.new(sorte:NextNumber(-1, 1), 0, sorte:NextNumber(-1, 1)), desde = t, alto = sorte:NextNumber(2.4, 3.8) * escala })
		end
		for _, x in rastro do
			local k = (t - x.desde) / 0.95
			local v = if k >= 1 then 0 else suave(k * 6) * (1 - k) ^ 0.7
			x.f.mudar(CFrame.new(x.onde), x.alto * v, x.alto * 0.7 * v, t + x.desde)
		end
	end, function()
		tamanhos[chave] = nil
		for _, x in laminas do
			x.p:Destroy()
		end
		pe.fim()
		for _, x in rastro do
			x.f.fim()
		end
		desligar(centro)
		Debris:AddItem(centro, 1)
	end)
end

function E.Redemoinhos(d)
	F.conjurar(d.autor, true)
	Vfx.coroa(d.origem, 4.5, 6, P, 0.6)
	tremer(d.origem, 0.8)
	for i = 1, Config.Redemoinhos.quantos do
		redemoinho(d, i)
	end
end

------------------------------------------------------------ rugido do leão
function E.Rugido(d)
	F.conjurar(d.autor, true)
	local c = Config.RugidoDoLeao
	type Peca = { p: BasePart, centro: Vector3, tam: Vector3, juba: number, boca: boolean }
	local pecas: { Peca } = {}
	local n = 0
	for nome, m in Malhas.todas("Leao") do
		local p = m.peca:Clone()
		p.CastShadow = false
		p.Parent = F.pasta
		local juba = string.sub(nome, 1, 4) == "Juba"
		n += if juba then 1 else 0
		table.insert(pecas, { p = p, centro = m.centro, tam = m.tamanho, juba = if juba then n else 0, boca = string.sub(nome, 1, 9) == "Mandibula" })
	end
	local ESCALA = 1.45
	local base = CFrame.lookAlong(d.origem - d.direcao * 3.4 + Vector3.new(0, 7.2, 0), d.direcao)
	local boca = Vfx.base(base * CFrame.new(0, -2.2, -6.4))
	local garganta = Vfx.forma("bola1", P.claro)
	F.luz(boca, P.claro, 44, 5)
	brasinhas(boca, 0.8, 24, 50)
	F.circuloMagico(base * CFrame.new(0, 0, 4.5) * CFrame.Angles(math.rad(90), 0, 0), 9, P.claro, c.preparo + d.duracao)
	Vfx.implosao(base.Position, 5, P, c.preparo * 0.8)
	Vfx.coroa(d.origem - Vector3.new(0, 2.8, 0), 4, 7, P, 0.7)
	local total: number = c.preparo + d.duracao
	-- Labaredas do sopro: cada uma sai da boca, estica e se desfaz.
	type Jato = { fora: BasePart, dentro: BasePart, rumo: Vector3, desde: number, tam: number, giro: number, dura: number }
	local jatos: { Jato } = {}
	local proximo = c.preparo
	local DOBRA = CFrame.new(0, -1.8, 1.05)
	local aneis = 0
	Vfx.enquanto(total + 0.6, function(t)
		local k = math.min(1, t / (c.preparo * 0.75))
		local cresce = 1 + 2.7 * (k - 1) ^ 3 + 1.7 * (k - 1) ^ 2
		local some = math.clamp((t - total) / 0.35, 0, 1)
		local rugindo = t > c.preparo and t < total
		-- Recua ao inspirar, avança ao rugir e treme enquanto cospe fogo.
		local recuo = if t < c.preparo then math.sin(t / c.preparo * math.pi / 2) * 2.4 else math.max(-1.8, 2.4 - (t - c.preparo) * 30)
		local treme = if rugindo then CFrame.new(sorte:NextNumber(-0.16, 0.16), sorte:NextNumber(-0.16, 0.16), 0) else CFrame.identity
		local abre = math.rad(if t < c.preparo then 6 else math.min(32, 6 + (t - c.preparo) * 320))
		local centro = base * CFrame.new(0, 0, recuo) * CFrame.Angles(if t < c.preparo then 0.2 else -0.03, 0, 0) * treme
		local mandibula = DOBRA * CFrame.Angles(-abre, 0, 0) * DOBRA:Inverse()
		local escala = ESCALA * math.max(0.02, cresce * (1 - some))
		for _, x in pecas do
			local q = CFrame.new(x.centro * escala)
			local tam = x.tam * escala
			if x.boca then
				local g = mandibula.Rotation + mandibula.Position * escala
				q = g * q
			elseif x.juba > 0 then
				-- A juba respira: cada coroa abre e gira um pouco fora do tempo das outras.
				local sopro = 1 + (if rugindo then 0.13 else 0.03) + 0.06 * math.sin(t * 17 + x.juba * 1.7)
				q = CFrame.Angles(0, 0, math.sin(t * 6 + x.juba * 2) * 0.07) * CFrame.new(x.centro * Vector3.new(1, 1, sopro) * escala)
				tam = Vector3.new(tam.X * sopro, tam.Y * sopro, tam.Z * sopro)
			end
			x.p.Size = tam
			x.p.CFrame = centro * q
		end
		boca.CFrame = centro * CFrame.new(0, -2 * ESCALA, -4.4 * ESCALA)
		-- Antes do rugido, uma bola de fogo se junta na garganta.
		garganta.Size = Vector3.one * math.max(0.02, (if t < c.preparo then k * 3.6 else 4.4 + math.sin(t * 40) * 0.5) * (1 - some))
		garganta.CFrame = boca.CFrame * CFrame.Angles(t * 7, t * 9, 0)
		while rugindo and t > proximo do
			proximo += 0.022
			local a = math.rad(sorte:NextNumber(-c.angulo / 2, c.angulo / 2))
			local rumo = (CFrame.lookAlong(Vector3.zero, d.direcao) * CFrame.Angles(sorte:NextNumber(-0.13, 0.05), a, 0)).LookVector
			local q = #jatos % 3
			table.insert(jatos, {
				fora = Vfx.forma("chama" .. #jatos % 4 + 1, if q == 0 then BRASA else P.medio, 0.4), dentro = Vfx.forma("chama" .. (#jatos + 1) % 4 + 1, if q == 1 then P.branco else P.claro),
				rumo = rumo, desde = t, tam = sorte:NextNumber(0.8, 1.2), giro = sorte:NextNumber(0, 6), dura = sorte:NextNumber(0.42, 0.56),
			})
		end
		for _, x in jatos do
			local q = (t - x.desde) / x.dura
			if q >= 1 then
				if x.fora.Parent then
					x.fora:Destroy()
					x.dentro:Destroy()
				end
			else
				local longe = c.alcance * 0.92 * (1 - (1 - q) ^ 1.7)
				local comp = (3 + 13 * math.sin(math.min(1, q * 1.5) * math.pi / 2)) * x.tam * (1 - math.max(0, (q - 0.55) / 0.45) ^ 2)
				local onde = boca.Position + x.rumo * longe
				-- A ponta da labareda corre na frente e a base fica para trás.
				local pose = CFrame.lookAlong(onde, x.rumo) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, x.giro + t * 6, 0)
				local l = comp * 0.52
				x.fora.Size = Vector3.new(l, math.max(0.02, comp), l)
				x.fora.CFrame = pose
				x.dentro.Size = Vector3.new(l * 0.56, math.max(0.02, comp * 0.74), l * 0.56)
				x.dentro.CFrame = pose * CFrame.new(0, -comp * 0.08, 0)
			end
		end
		-- Ondas do rugido, em pé, correndo para a frente.
		if rugindo and t > c.preparo + aneis * 0.2 then
			aneis += 1
			local anel = Vfx.forma("onda", if aneis % 2 == 0 then P.claro else CREME, 0.25)
			local de = boca.CFrame
			Vfx.enquanto(0.42, function(u)
				local q = u / 0.42
				local r = 3 + 15 * q
				anel.Size = Vector3.new(r * 2, 1.4 * (1 - q) + 0.05, r * 2)
				anel.CFrame = de * CFrame.new(0, 0, -c.alcance * 0.75 * q) * CFrame.Angles(math.pi / 2, 0, 0)
				anel.Transparency = 0.25 + 0.75 * q
			end, function()
				anel:Destroy()
			end)
		end
	end, function()
		for _, x in pecas do
			x.p:Destroy()
		end
		for _, x in jatos do
			x.fora:Destroy()
			x.dentro:Destroy()
		end
		garganta:Destroy()
		desligar(boca)
		Debris:AddItem(boca, 1.2)
	end)
	task.delay(c.preparo, function()
		F.tingir(d.origem, Color3.fromRGB(255, 220, 190), 0.1, d.duracao, 0.5)
		F.impactoNaTela(d.origem, 0.7)
		tremer(d.origem, 1.8)
		Vfx.estouro(boca.Position, 3.4, P, 6, false)
		task.delay(d.duracao - 0.12, function()
			local meio: Vector3 = d.origem + d.direcao * c.alcance * 0.55 - Vector3.new(0, 2.6, 0)
			Vfx.estouro(meio + Vector3.new(0, 3, 0), 8, P, 12, true)
			Vfx.coroa(meio, 7, 12, P, 0.8)
			Vfx.onda(CFrame.new(meio), 3, 20, 3, P.claro, 0.5)
			F.clarao(meio + Vector3.new(0, 4, 0), P.claro, 50, 0.5)
			tremer(meio, 1.8)
		end)
	end)
end

------------------------------------------------------------ fênix
type Ave = { mudar: (onde: CFrame, escala: number, fecha: number, t: number) -> (), sumir: (alfa: number) -> (), fim: () -> () }
-- Duas asas em três camadas de penas, cabeça com crista e cauda de fogo.
local function ave(): Ave
	type Asa = { p: BasePart, lado: number, centro: Vector3, tam: Vector3, k: number }
	local asas: { Asa } = {}
	for k, cor in { FENIX.medio, FENIX.claro, FENIX.branco } do
		local m: Malhas.Molde? = nil
		for lado = 0, 1 do
			local qual = (if lado == 0 then "asa" else "asaE") .. k
			m = Malhas.molde("Efeitos", qual)
			table.insert(asas, { p = Vfx.forma(qual, cor), lado = lado, centro = if m then m.centro else Vector3.new(3, 1, 0), tam = if m then m.tamanho else Vector3.new(6, 5, 0.6), k = k })
		end
	end
	local cabeca = Vfx.forma("fenix", FENIX.claro)
	local mc = Malhas.molde("Efeitos", "fenix")
	local cauda = Vfx.fogo(FENIX, 2, 3)
	return {
		mudar = function(onde: CFrame, escala: number, fecha: number, t: number)
			local bate = math.sin(t * 7) * 0.1 * (1 - fecha * 0.6)
			for _, x in asas do
				local g = CFrame.new(0, 1.1 * escala, 0) * CFrame.new((if x.lado == 0 then 0.35 else -0.35) * escala, 0, 0)
				-- Fechada, a asa vem para a frente e abraça o mago.
				local vira = (if x.lado == 0 then 1 else -1) * (fecha * 1.32 + bate + x.k * 0.03 * fecha)
				g *= CFrame.Angles(0, vira, (0.16 * (1 - fecha) + bate * 0.8) * (if x.lado == 0 then 1 else -1))
				x.p.Size = x.tam * escala
				x.p.CFrame = onde * g * CFrame.new(x.centro * escala)
			end
			local h = escala * 0.95
			cabeca.Size = (if mc then mc.tamanho else Vector3.one * 2) * h
			cabeca.CFrame = onde * CFrame.new(0, 3.1 * escala + math.sin(t * 4) * 0.12, -0.5 * escala) * CFrame.Angles(math.sin(t * 3) * 0.07 - 0.1, math.sin(t * 2.2) * 0.14, 0) * CFrame.new((if mc then mc.centro else Vector3.zero) * h)
			cauda.mudar(onde * CFrame.new(0, 1.4 * escala, 0.5 * escala) * CFrame.Angles(math.pi + 0.35, 0, 0), 4.4 * escala, 1.7 * escala, t)
		end,
		sumir = function(alfa: number)
			for _, x in asas do
				x.p.Transparency = alfa
			end
			cabeca.Transparency = alfa
		end,
		fim = function()
			for _, x in asas do
				x.p:Destroy()
			end
			cabeca:Destroy()
			cauda.fim()
		end,
	}
end

function E.Fenix(d)
	F.conjurar(d.autor, true)
	local raiz = raizDe(d.quem)
	if not raiz then
		return
	end
	local pe = raiz.Position - Vector3.new(0, 2.8, 0)
	Vfx.coroa(pe, 3.4, 7, FENIX, 0.7)
	F.circuloMagico(CFrame.new(pe + Vector3.new(0, 0.2, 0)), 6, FENIX.claro, 0.9)
	local minha = ave()
	-- Bolha de força: o escudo em si.
	local bolha = F.peca(Enum.PartType.Ball, Vector3.one, raiz.CFrame, FENIX.claro, 0.2)
	bolha.Material = Enum.Material.ForceField
	local calor = Vfx.base(raiz.CFrame)
	F.luz(calor, FENIX.claro, 22, 3)
	brasinhas(calor, 0.45, 7, 26)
	local viva = true
	Vfx.enquanto(d.duracao + 0.1, function(t)
		if not viva then
			return
		end
		if not raiz.Parent or (t > 0.3 and not d.quem:GetAttribute("FenixAtiva")) then
			viva = false
			minha.fim()
			bolha:Destroy()
			desligar(calor)
			Debris:AddItem(calor, 1)
			return
		end
		local entra = suave(t / 0.35)
		-- Abre as asas inteiras e só depois fecha em volta do mago.
		local fecha = suave((t - 0.4) / 0.35)
		minha.mudar(raiz.CFrame * CFrame.new(0, 0.2, 1.7 - fecha * 0.5), math.max(0.02, 1.02 * entra * (1 + 0.02 * math.sin(t * 5))), fecha, t)
		bolha.Size = Vector3.one * math.max(0.05, 9.4 * fecha * (1 + 0.02 * math.sin(t * 9)))
		bolha.CFrame = raiz.CFrame * CFrame.Angles(0, t, 0)
		calor.CFrame = raiz.CFrame
	end, function()
		if viva then
			minha.fim()
			bolha:Destroy()
			calor:Destroy()
		end
	end)
end

function E.FenixEstoura(d)
	local onde: Vector3 = d.ponto
	local pe = onde - Vector3.new(0, 2.8, 0)
	Vfx.estouro(onde, d.raio * 0.62, FENIX, 13, true)
	Vfx.coroa(pe, d.raio * 0.75, 11, FENIX, 0.8)
	Vfx.onda(CFrame.new(pe), 2, d.raio * 1.8, 2.6, FENIX.claro, 0.5)
	F.clarao(onde, FENIX.claro, 50, 0.5)
	F.impactoNaTela(onde, 0.6)
	tremer(onde, 1.7)
	-- Pétalas de fogo que se abrem.
	local flor = Vfx.forma("flor", FENIX.medio, 0.1)
	-- A fênix se solta e sobe.
	local minha = ave()
	Vfx.enquanto(1.25, function(t)
		local k = t / 1.25
		local r = d.raio * 2.4 * suave(k * 2)
		flor.Size = Vector3.new(r, math.max(0.05, 5 * (1 - k)), r)
		flor.CFrame = CFrame.new(pe + Vector3.new(0, 2.5 * (1 - k), 0)) * CFrame.Angles(0, t * 1.4, 0)
		flor.Transparency = 0.1 + 0.9 * math.min(1, k * 1.8)
		minha.mudar(CFrame.new(onde + Vector3.new(0, 1 + 17 * k ^ 1.4, 0)) * CFrame.Angles(0.25, t * 1.1, 0), 1.2 + 1.3 * suave(k * 1.6), math.max(0, 0.5 - k * 4), t * 2.4)
		minha.sumir(math.max(0, (k - 0.6) / 0.4))
	end, function()
		flor:Destroy()
		minha.fim()
	end)
end

------------------------------------------------------------ encarnação da chama
function E.Encarnacao(d)
	F.conjurar(d.autor, true)
	local personagem: Model = d.quem
	local raiz = raizDe(personagem)
	if not raiz then
		return
	end
	local pe = raiz.Position - Vector3.new(0, 2.8, 0)
	Vfx.implosao(raiz.Position, 5, P, 0.22)
	task.delay(0.22, function()
		Vfx.estouro(raiz.Position, 4.6, P, 9, false)
		Vfx.coroa(pe, 4.6, 8, P, 0.75)
		Vfx.onda(CFrame.new(pe), 1.5, 13, 2, P.claro, 0.45)
		tremer(pe, 1)
	end)
	local pele = Instance.new("Highlight")
	pele.FillColor = P.medio
	pele.FillTransparency = 0.5
	pele.OutlineColor = CREME
	pele.DepthMode = Enum.HighlightDepthMode.Occluded
	pele.Parent = personagem
	-- Uma labareda grande e transparente em volta, e outras presas ao corpo.
	type Foco = { f: Vfx.Fogo, parte: BasePart, alto: number, larg: number, sobe: number }
	local focos: { Foco } = {}
	local function acender(nomes: { string }, alto: number, larg: number, sobe: number, semente: number)
		for _, nome in nomes do
			local parte = personagem:FindFirstChild(nome)
			if parte and parte:IsA("BasePart") then
				table.insert(focos, { f = Vfx.fogo(P, semente, 4, 0.1), parte = parte, alto = alto, larg = larg, sobe = sobe })
				return
			end
		end
	end
	acender({ "Head" }, 3.0, 1.5, 0.35, 1)
	acender({ "LeftHand", "Left Arm" }, 2.3, 1.3, -0.5, 2)
	acender({ "RightHand", "Right Arm" }, 2.3, 1.3, -0.5, 3)
	acender({ "LeftUpperArm" }, 2.8, 1.3, 0, 4)
	acender({ "RightUpperArm" }, 2.8, 1.3, 0, 5)
	acender({ "LeftFoot", "Left Leg" }, 2.4, 1.5, -0.3, 6)
	acender({ "RightFoot", "Right Leg" }, 2.4, 1.5, -0.3, 7)
	local manto = Vfx.fogo(P, 3, 2, 0.8)
	local calor = Vfx.base(raiz.CFrame)
	F.luz(calor, P.claro, 24, 3.4)
	local fagulhas = brasinhas(calor, 0.5, 11, 40)
	local aceso = true
	local nivel = 0
	local function apagar()
		if aceso then
			aceso = false
			for _, x in focos do
				x.f.fim()
			end
			manto.fim()
			pele:Destroy()
			desligar(calor)
			Debris:AddItem(calor, 1)
			if raiz.Parent then
				Vfx.fumaca(raiz.Position, 2.2, P, 6)
			end
		end
	end
	Vfx.enquanto(d.duracao, function(t)
		if not aceso then
			return
		end
		if not personagem.Parent or (personagem:GetAttribute("EncarnadoDesde") == nil and t > 0.5) then
			apagar()
			return
		end
		pele.FillTransparency = 0.55 - nivel * 0.04 + math.sin(t * 14) * 0.05
		local entra = suave((t - 0.22) / 0.3) * math.min(1, (d.duracao - t) / 0.4)
		local vulto = (1 + nivel * 0.04) * entra
		-- O fogo é jogado para trás quando o mago se move.
		local v = raiz.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		local deita = math.min(0.75, v.Magnitude * 0.022)
		local eixo = Vector3.yAxis:Cross(v)
		local inclina = if eixo.Magnitude > 0.5 then CFrame.fromAxisAngle(eixo.Unit, -deita) else CFrame.identity
		for _, x in focos do
			x.f.mudar(CFrame.new(x.parte.Position + Vector3.new(0, x.sobe, 0)) * inclina, x.alto * vulto, x.larg * vulto, t)
		end
		manto.mudar(CFrame.new(raiz.Position - Vector3.new(0, 2.9, 0)) * inclina, 7.8 * vulto, 4.8 * vulto, t)
		calor.CFrame = raiz.CFrame
		local agora = math.floor(t / d.passo)
		if agora > nivel then
			nivel = agora
			fagulhas.Rate = 40 + nivel * 14
			local chao = raiz.Position - Vector3.new(0, 2.8, 0)
			Vfx.coroa(chao, 2.4, 4 + nivel * 0.5, P, 0.5)
			Vfx.onda(CFrame.new(chao), 1, d.raio, 1, P.claro, 0.4)
		end
	end, apagar)
end

------------------------------------------------------------ correntes ardentes
-- Corrente de elos: cada elo é uma argola, virada de lado em relação à anterior.
local FERRO_FRIO, FERRO_QUENTE = Color3.fromRGB(112, 26, 14), Color3.fromRGB(255, 158, 54)
type Corrente = { por: (ponto: (k: number) -> Vector3, t: number, some: number) -> (), fim: () -> () }
local function corrente(quantos: number, grossura: number): Corrente
	local elos: { BasePart } = {}
	for i = 1, quantos do
		local p = Vfx.forma("elo", FERRO_FRIO)
		p.Material = Enum.Material.Neon
		elos[i] = p
	end
	return {
		por = function(ponto: (k: number) -> Vector3, t: number, some: number)
			local antes = ponto(0)
			for i, p in elos do
				local agora = ponto(i / quantos)
				local v = agora - antes
				if v.Magnitude > 0.02 then
					local comp = v.Magnitude * 1.42
					local g = grossura * (1 - some)
					p.Size = Vector3.new(g, math.max(0.02, comp * (1 - some)), g * 0.3)
					p.CFrame = CFrame.lookAlong((antes + agora) / 2, v) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(0, (i % 2) * math.pi / 2, 0)
					-- O calor corre pelos elos, do mago até o preso.
					p.Color = FERRO_FRIO:Lerp(FERRO_QUENTE, math.max(0, math.sin(t * 9 - i * 0.75)) ^ 2)
				end
				antes = agora
			end
		end,
		fim = function()
			for _, p in elos do
				p:Destroy()
			end
		end,
	}
end

function E.Correntes(d)
	local personagem = d.autor and d.autor.Character
	local raiz = raizDe(personagem)
	if not personagem or not raiz then
		return
	end
	local pe: Vector3 = raiz.Position - Vector3.new(0, 2.8, 0)
	F.circuloMagico(CFrame.new(pe + Vector3.new(0, 0.15, 0)), d.raio * 0.5, P.claro, 0.8)
	Vfx.coroa(pe, 3, 5, P, 0.55)
	Vfx.onda(CFrame.new(pe), 2, d.raio, 1.6, P.medio, 0.4)
	tremer(pe, 0.9)
	if #d.presos == 0 then
		-- Sem ninguém por perto: as correntes varrem o ar e voltam.
		for i = 1, 6 do
			local a = i * math.pi / 3
			local c = corrente(10, 0.8)
			Vfx.enquanto(0.55, function(t)
				local k = math.sin(math.min(1, t / 0.55) * math.pi)
				local fora = Vector3.new(math.cos(a + t * 2), 0, math.sin(a + t * 2))
				c.por(function(q)
					return pe + fora * (1 + d.raio * 0.8 * k * q) + Vector3.new(0, 1.5 + math.sin(q * 7 - t * 20) * 0.7, 0)
				end, t, 0)
			end, c.fim)
		end
		return
	end
	local cravos = if #d.presos > 3 then 2 else 4
	for _, preso: Model in d.presos do
		local grande = preso:GetAttribute("Chefe") == true
		local base = if grande then 5.4 * ((preso:GetAttribute("Escala") :: number?) or 1) else 1.9
		local g = if grande then 1.25 else 0.72
		local mao = corrente(15, g)
		local volta = corrente(if grande then 34 else 26, g)
		local presas: { { c: Corrente, chao: Vector3, k: number } } = {}
		local meio0 = preso:GetPivot().Position
		for i = 1, cravos do
			local a = 2 * math.pi * (i + 0.5) / cravos
			local chao = Vector3.new(meio0.X + math.cos(a) * base * 2.6, pe.Y, meio0.Z + math.sin(a) * base * 2.6)
			presas[i] = { c = corrente(8, g), chao = chao, k = i }
			task.delay(0.12 + i * 0.03, function()
				Vfx.coroa(chao, 0.9, 3, P, 0.45)
				F.rachaduras(chao, 2.6, P.medio, 3, d.prende)
			end)
		end
		local fogo = Vfx.fogo(P, 5, 3, 0.35)
		local calor = Vfx.base(CFrame.new(meio0))
		F.luz(calor, P.medio, base * 7, 3)
		brasinhas(calor, 0.5, 9, 24)
		Vfx.enquanto(d.prende + 0.3, function(t)
			if not preso.Parent then
				return
			end
			local centro = preso:GetPivot().Position
			local some = math.clamp((t - d.prende) / 0.3, 0, 1)
			local avanco = suave(t / 0.16)
			local solta = math.max(0, 1 - t / 0.4)
			local de = F.pontaDaVarinha(d.autor) or raiz.Position
			mao.por(function(k)
				local q = k * avanco
				return de:Lerp(centro, q) + Vector3.new(0, math.sin(q * 9 - t * 26) * 1.5 * solta * math.sin(q * math.pi) - math.sin(q * math.pi) * 0.8 * (1 - solta), 0)
			end, t, some)
			-- Espiral que aperta: começa larga e fecha no corpo.
			local aperto = 1 + 0.9 * math.max(0, 1 - t / 0.32) ^ 2 + 0.03 * math.sin(t * 24)
			volta.por(function(k)
				local a = k * math.pi * 6 + t * 1.2
				return centro + Vector3.new(math.cos(a) * base * aperto, (k - 0.5) * base * (if grande then 1.1 else 2), math.sin(a) * base * aperto)
			end, t, some)
			for _, x in presas do
				x.c.por(function(k)
					local alvo = centro + (x.chao - centro) * Vector3.new(1, 0, 1) * 0.34 + Vector3.new(0, base * (if x.k % 2 == 0 then 0.35 else -0.1), 0)
					return x.chao:Lerp(alvo, k * avanco) + Vector3.new(0, math.sin(k * math.pi) * 0.14 * math.sin(t * 40 + x.k), 0)
				end, t + x.k, some)
			end
			fogo.mudar(CFrame.new(centro - Vector3.new(0, if grande then base * 0.85 else 2.9, 0)), base * 2.6 * avanco * (1 - some), base * 2.3 * avanco * (1 - some), t)
			calor.CFrame = CFrame.new(centro)
		end, function()
			mao.fim()
			volta.fim()
			fogo.fim()
			for _, x in presas do
				x.c.fim()
			end
			if preso.Parent then
				-- Os elos se partem.
				local centro = preso:GetPivot().Position
				Vfx.riscos(centro, base * 0.9, P.claro, 12)
				Vfx.onda(CFrame.new(centro), base * 0.5, base * 2, 0.8, P.claro, 0.3)
			end
			desligar(calor)
			Debris:AddItem(calor, 1)
		end)
		task.delay(0.18, function()
			local onde = preso:GetPivot().Position
			if table.find(d.detonados, preso) then
				Vfx.implosao(onde, 5, P, 0.12)
				task.delay(0.12, function()
					Vfx.estouro(onde, 5.4, P, 11, true)
					Vfx.onda(CFrame.new(onde), 2, 11, 1.8, P.claro, 0.4)
					F.clarao(onde, P.claro, 34, 0.4)
					tremer(onde, 1.3)
				end)
			else
				Vfx.golpe(onde, 2, P, { chamas = true })
			end
			local marca = Instance.new("Highlight")
			marca.FillColor = P.medio
			marca.FillTransparency = 0.7
			marca.OutlineColor = P.claro
			marca.DepthMode = Enum.HighlightDepthMode.Occluded
			marca.Adornee = preso
			marca.Parent = F.pasta
			local resto = Config.CorrentesArdentes.duracao
			animar(marca, resto, { FillTransparency = 1, OutlineTransparency = 1 }, Enum.EasingStyle.Linear)
			Debris:AddItem(marca, resto)
		end)
	end
end

------------------------------------------------------------ muro de chamas
-- Duas fileiras de labaredas altas que nascem do meio para as pontas.
function E.Muro(d)
	F.conjurar(d.autor, true)
	local tam: Vector3 = d.tamanho
	local chao: CFrame = d.onde * CFrame.new(0, -tam.Y / 2, 0)
	type Foco = { f: Vfx.Fogo, x: number, z: number, alto: number, larg: number, atraso: number, k: number }
	local focos: { Foco } = {}
	local function fileira(quantas: number, z: number, alto: number, camadas: number, desvio: number)
		for i = 1, quantas do
			local x = ((i - 0.5) / quantas - 0.5) * tam.X + desvio
			local h = alto * (0.82 + 0.26 * math.sin(i * 2.7 + z) + sorte:NextNumber(-0.05, 0.08))
			table.insert(focos, { f = Vfx.fogo(P, #focos + 1, camadas), x = x, z = z, alto = h, larg = tam.X / quantas * 1.95, atraso = math.abs(x) / tam.X * 0.42, k = i * 1.3 })
		end
	end
	fileira(11, 0.5, tam.Y * 1.02, 4, 0)
	fileira(10, -0.9, tam.Y * 0.55, 3, 1.2)
	-- Clarão no chão, ao longo do muro.
	local base = Vfx.base(chao * CFrame.new(0, 0.2, 0))
	base.Size = Vector3.new(tam.X, 0.2, 2)
	brasinhas(base, 0.75, 22, 90)
	for i = -1, 1 do
		local luz = Vfx.base(chao * CFrame.new(i * tam.X * 0.34, 5, 0))
		F.luz(luz, P.medio, 34, 3.6)
		Debris:AddItem(luz, d.duracao)
	end
	Vfx.onda(chao * CFrame.new(0, 0.1, 0), 2, tam.X * 0.55, 2, P.claro, 0.5)
	tremer(d.onde.Position, 1.2)
	Vfx.enquanto(d.duracao + 0.4, function(t)
		for _, x in focos do
			-- Ao nascer passa do ponto e volta, como fogo soprado.
			local k = math.clamp((t - x.atraso) / 0.45, 0, 1)
			local nasce = 1 + 2.2 * (k - 1) ^ 3 + 1.2 * (k - 1) ^ 2
			local morre = math.clamp((d.duracao + 0.4 - t - x.atraso) / 0.5, 0, 1)
			local onda = 1 + 0.12 * math.sin(t * 3.4 + x.k)
			x.f.mudar(chao * CFrame.new(x.x, 0, x.z), x.alto * onda * nasce * morre, x.larg * math.max(0.02, morre) * math.min(1, k * 3), t + x.k)
		end
	end, function()
		for _, x in focos do
			x.f.fim()
		end
		desligar(base)
		Debris:AddItem(base, 1.2)
	end)
end

------------------------------------------------------------ sol caído
-- O mago agarra o ar lá em cima e puxa em três trancos. O sol desce junto com o
-- corpo dele (pose "PuxarSol"); não há corrente nem fio ligando os dois.
local TRANCOS = { { 0.42, 0.74, 96, 74 }, { 0.92, 1.26, 74, 54 } }
function E.SolCaido(d)
	local raiz = raizDe(d.autor and d.autor.Character)
	local S = Vfx.SOL
	local alvo: Vector3 = d.ponto
	F.circuloMagico(CFrame.new(alvo + Vector3.new(0, 0.3, 0)), d.raio * 0.95, S.claro, d.espera - 0.1)
	F.tingir(alvo, Color3.fromRGB(255, 206, 146), 0.6, d.espera - 0.4, 1)
	local nucleo = Vfx.forma("bola1", S.branco)
	local cascas = { Vfx.forma("bola2", S.claro, 0.3), Vfx.forma("bola3", S.medio, 0.45), Vfx.forma("bola2", P.medio, 0.7) }
	local linguas: { { p: BasePart, giro: CFrame, k: number } } = {}
	for i = 1, 26 do
		local cor = if i % 3 == 0 then S.claro elseif i % 3 == 1 then S.medio else P.medio
		linguas[i] = { p = Vfx.forma(if i % 2 == 0 then "lingua" else "chama3", cor, 0.05), giro = CFrame.Angles(math.acos(1 - 2 * (i - 0.5) / 26), i * 2.4, 0), k = i }
	end
	F.luz(nucleo, S.claro, 60, 6)
	Vfx.fluxo(nucleo, { tex = "brilho", cor = S.medio, tam = { { 0, 60 }, { 1, 52 } }, vida = { 0.3 }, alfa = { { 0, 0.55 }, { 1, 0.75 } }, brilho = 1.4, luz = 1, z = -6, preso = true }, 10)
	brasinhas(nucleo, 1.2, 30, 60)
	-- Riscos de calor descem pelo caminho do sol.
	local anel = Vfx.forma("onda", S.claro, 0.35)
	if raiz then
		local frente = raiz.CFrame.LookVector
		Vfx.coroa(raiz.Position - Vector3.new(0, 2.8, 0), 2.6, 4, S, 0.6)
		for _, x in TRANCOS do
			task.delay(x[1], function()
				tremer(raiz.Position, 0.9)
				Vfx.onda(CFrame.new(raiz.Position + frente * 0.5 - Vector3.new(0, 2.7, 0)), 1, 7, 0.8, S.claro, 0.35)
			end)
		end
	end
	local fim: number = d.espera
	Vfx.enquanto(fim, function(t)
		local alto = 96
		for _, x in TRANCOS do
			if t >= x[1] then
				alto = x[3] + (x[4] - x[3]) * suave((t - x[1]) / (x[2] - x[1]))
			end
		end
		-- O último puxão: ele se solta do céu e despenca.
		if t > 1.42 then
			alto = 54 + 3 * math.min(1, (t - 1.42) / 0.16) - 52 * math.max(0, (t - 1.56) / (fim - 1.56)) ^ 2.2
		end
		local surge = suave(t / 0.5)
		local r = (13 + 5 * math.min(1, t / fim)) * surge * (1 + 0.02 * math.sin(t * 18))
		local onde = CFrame.new(alvo + Vector3.new(0, alto + r * 0.3, 0))
		nucleo.Size = Vector3.one * r
		nucleo.CFrame = onde * CFrame.Angles(t * 0.8, t * 1.1, 0)
		for k, c in cascas do
			c.Size = Vector3.one * r * (1.06 + k * 0.1)
			c.CFrame = onde * CFrame.Angles(t * (k - 2) * 1.3, -t * (0.7 + k * 0.4), k)
		end
		for _, x in linguas do
			local comp = r * (0.55 + 0.22 * math.sin(t * 7 + x.k * 2.3)) * (if t > 1.56 then 1.5 else 1)
			local giro = CFrame.Angles(t * 0.35, t * 0.6, 0) * x.giro
			if t > 1.56 then
				-- Caindo, as línguas são varridas para cima.
				local cima = giro.UpVector:Lerp(Vector3.yAxis, math.min(0.8, (t - 1.56) * 2.4))
				giro = CFrame.lookAlong(Vector3.zero, cima.Unit, Vector3.xAxis) * CFrame.Angles(-math.pi / 2, 0, 0)
			end
			local l = comp * 0.5
			x.p.Size = Vector3.new(l, comp, l)
			x.p.CFrame = onde * giro * CFrame.new(0, r * 0.44 + comp * 0.42, 0)
		end
		local cerca = 1 - (t / fim)
		anel.Size = Vector3.new((d.raio + 26 * cerca) * 2, 0.8, (d.raio + 26 * cerca) * 2)
		anel.CFrame = CFrame.new(alvo + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, t, 0)
	end, function()
		nucleo:Destroy()
		anel:Destroy()
		for _, c in cascas do
			c:Destroy()
		end
		for _, x in linguas do
			x.p:Destroy()
		end
		local meio = alvo + Vector3.new(0, 4, 0)
		Vfx.golpe(meio, d.raio * 0.55, S, {})
		Vfx.estouro(meio, d.raio * 0.72, S, 17, true)
		task.delay(0.08, Vfx.estouro, meio + Vector3.new(0, 8, 0), d.raio * 0.5, P, 10, true)
		Vfx.coroa(alvo, d.raio * 0.5, 30, S, 1)
		Vfx.coroa(alvo, d.raio * 0.95, 15, P, 1.1)
		Vfx.onda(CFrame.new(alvo), 4, d.raio * 2.2, 5, S.branco, 0.6)
		task.delay(0.12, Vfx.onda, CFrame.new(alvo), 4, d.raio * 1.7, 3, S.medio, 0.7)
		F.rachaduras(alvo, d.raio * 1.1, S.medio, 12, 2.6)
		F.queimado(alvo, d.raio * 0.9)
		F.clarao(meio, S.claro, 60, 0.9)
		F.impactoNaTela(alvo, 1)
		tremer(alvo, 3)
	end)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

return { segurar = segurar }
