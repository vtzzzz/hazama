--!strict
-- Visuais da magia de Trovão. Nada aqui usa fogo ou fumaça quente: a marca do
-- elemento é o corte seco, o clarão branco e o que fica depois no ar e no chão.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local F = Efeitos.ferramentas
local peca, animar, clarao, onda, disco = F.peca, F.animar, F.clarao, F.onda, F.disco
local apagar, tremer, som, rachaduras, circuloMagico, sorte = F.apagar, F.tremer, F.som, F.rachaduras, F.circuloMagico, F.sorte

local FRIO = Color3.fromRGB(236, 250, 255)
local CIANO = Color3.fromRGB(120, 215, 255)
local AZUL = Color3.fromRGB(70, 130, 255)
local VIOLETA = Color3.fromRGB(176, 130, 255)
local OURO = Color3.fromRGB(255, 236, 140)

------------------------------------------------------------ peças do elemento
-- Raio em zigue-zague: miolo branco, casca colorida e galhos.
local function riscar(de: Vector3, ate: Vector3, grossura: number, cor: Color3, galhos: boolean): { Part }
	local partes: { Part } = {}
	local caminho = ate - de
	local distancia = caminho.Magnitude
	if distancia < 0.3 then
		return partes
	end
	local n = math.clamp(math.floor(distancia / 3), 4, 18)
	local solto = math.min(2.8, distancia * 0.08)
	local antes = de
	for i = 1, n do
		local agora = de + caminho * i / n
		if i < n then
			agora += Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(-1, 1), sorte:NextNumber(-1, 1)) * solto
		end
		local trecho = agora - antes
		if trecho.Magnitude > 0.05 then
			local onde = CFrame.lookAlong((antes + agora) / 2, trecho)
			local g = grossura * (0.75 + math.random() * 0.5)
			table.insert(partes, peca(Enum.PartType.Block, Vector3.new(g * 0.45, g * 0.45, trecho.Magnitude + g * 0.3), onde, FRIO, 0))
			-- O brilho em volta é luz de verdade, não uma caixa transparente.
			if i % 2 == 1 or n < 7 then
				Vfx.camada((antes + agora) / 2, { tex = "brilho", cor = cor, tam = { { 0, g * 4 + trecho.Magnitude * 0.45 }, { 1, g * 3 } }, vida = { 0.16 }, alfa = { { 0, 0.55 }, { 1, 1 } }, brilho = 1.6, luz = 1, z = -0.3 })
			end
			if galhos and i < n and math.random() < 0.4 then
				local lado = Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(-0.6, 0.6), sorte:NextNumber(-1, 1))
				local p1 = agora + (trecho.Unit + lado).Unit * distancia * 0.1
				local p2 = p1 + (trecho.Unit + lado * 1.6).Unit * distancia * 0.08
				local function galho(a: Vector3, b: Vector3)
					local v = b - a
					if v.Magnitude > 0.05 then
						table.insert(partes, peca(Enum.PartType.Block, Vector3.new(g * 0.35, g * 0.35, v.Magnitude), CFrame.lookAlong((a + b) / 2, v), cor, 0.1))
					end
				end
				galho(agora, p1)
				galho(p1, p2)
			end
		end
		antes = agora
	end
	return partes
end

-- O raio pisca: some e volta por outro caminho antes de apagar.
local function raio(de: Vector3, ate: Vector3, grossura: number, cor: Color3, galhos: boolean, vida: number)
	local primeiro = riscar(de, ate, grossura, cor, galhos)
	task.delay(0.05, function()
		for _, p in primeiro do
			p:Destroy()
		end
		apagar(riscar(de, ate, grossura * 0.8, cor, galhos), vida)
	end)
end

-- Estouro seco: estrela de luz com raios soltos.
local function estalo(onde: Vector3, tamanho: number, cor: Color3)
	local paleta = if cor == VIOLETA then Vfx.VIOLETA elseif cor == OURO then Vfx.JUIZO else Vfx.TROVAO
	Vfx.golpe(onde, tamanho * 0.75, paleta, { raios = true, fumaca = tamanho > 6 })
	clarao(onde, cor, tamanho * 6, 0.12)
end

local function ponta(autor: Player?): Vector3?
	return F.pontaDaVarinha(autor)
end

-- Gesto curto: a varinha estala para a frente e volta.
local function gesto(autor: Player?, forte: boolean): Vector3?
	local personagem = autor and autor.Character
	if personagem and not personagem:GetAttribute("PuxandoSol") then
		F.braco(personagem, "Right", 92, 0)
		task.delay(if forte then 0.24 else 0.12, F.braco, personagem, "Right", F.DESCANSO, 0.22, Enum.EasingStyle.Quad)
	end
	local gema = ponta(autor)
	if gema then
		estalo(gema, if forte then 1.6 else 0.8, CIANO)
	end
	return gema
end

local function meio(modelo: Model?): Vector3?
	return if modelo and modelo.Parent then modelo:GetPivot().Position else nil
end

local function tamanhoDe(modelo: Model): number
	return if modelo:GetAttribute("Chefe") then 5 * ((modelo:GetAttribute("Escala") :: number?) or 1) else 2.2
end

local function enquanto(duracao: number, passo: (t: number, dt: number) -> (), fim: (() -> ())?)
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

-- Feixe reto que afina e some: dá corpo ao raio sem virar mancha.
local function risca(de: Vector3, ate: Vector3, largura: number, p: Vfx.Paleta, tempo: number)
	local base = Vfx.base(CFrame.identity)
	for i, cor in { p.medio, p.branco } do
		local l = largura * (if i == 1 then 1.6 else 0.4)
		local f = Vfx.fita(base, CFrame.new(de), CFrame.new(ate), { cor = cor, larg = { l * 0.4, l }, alfa = { { 0, 0.9 }, { 0.6, 0.35 }, { 1, 0.1 } }, brilho = 2.4, luz = 0.8, z = i * 0.2, corre = 5 })
		animar(f.viga, tempo, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	Debris:AddItem(base, tempo + 0.05)
end

-- Raio que rasteja pela casca de uma cúpula.
local function meridiano(centro: Vector3, raioDaCupula: number, giro: number, cor: Color3)
	local antes: Vector3? = nil
	local solto = 0
	for i = 0, 7 do
		local sobe = i / 7 * math.pi * 0.5
		solto += sorte:NextNumber(-0.14, 0.14)
		local r = raioDaCupula * math.cos(sobe)
		local agora = centro + Vector3.new(math.cos(giro + solto) * r, math.sin(sobe) * raioDaCupula, math.sin(giro + solto) * r)
		if antes then
			local v = agora - antes
			local p = peca(Enum.PartType.Block, Vector3.new(0.14, 0.14, v.Magnitude * 1.05), CFrame.lookAlong((antes + agora) / 2, v), if i % 2 == 0 then FRIO else cor, 0)
			animar(p, 0.22 + i * 0.02, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Debris:AddItem(p, 0.45)
		end
		antes = agora
	end
end

local E: { [string]: (any) -> () } = {}

------------------------------------------------------------ habilidades
function E.Faisca(d)
	local de = gesto(d.autor, false)
	if de then
		raio(de, d.ate, 0.2, CIANO, true, 0.12)
		risca(de, d.ate, 0.7, Vfx.TROVAO, 0.14)
		estalo(d.ate, 1.3, CIANO)
	end
end

-- A cada pulo o raio fica mais violeta e uma argola abre no alvo.
function E.Cadeia(d)
	local de: Vector3? = d.de or gesto(d.autor, true)
	if not de then
		return
	end
	local cor = CIANO:Lerp(VIOLETA, math.min(1, d.pulo / 4))
	if d.volta then
		-- Alvo sozinho: o raio sobe em arco e cai nele de novo.
		local alto = de + Vector3.new(sorte:NextNumber(-7, 7), 11, sorte:NextNumber(-7, 7))
		raio(de, alto, 0.45, cor, false, 0.18)
		raio(alto, d.ate, 0.45, cor, true, 0.18)
	else
		raio(de, d.ate, 0.5 - d.pulo * 0.04, cor, true, 0.24)
		raio(de, d.ate, 0.16, FRIO, false, 0.3)
		risca(de, d.ate, 1.5, if d.pulo > 1 then Vfx.VIOLETA else Vfx.TROVAO, 0.2)
	end
	estalo(d.ate, 2.6, cor)
	Vfx.arcos(d.ate, 4.5, cor, 3, 0.3)
	tremer(d.ate, 0.3)
	som(d.ate, 0.3, 2.6)
end

-- O campo levanta pedrinhas do chão, e arcos baixos correm pela borda.
function E.Campo(d)
	gesto(d.autor, true)
	local cupula = peca(Enum.PartType.Ball, Vector3.one * 2, CFrame.new(d.ponto), AZUL, 0.6)
	cupula.Material = Enum.Material.ForceField
	animar(cupula, 0.4, { Size = Vector3.one * d.raio * 2 }, Enum.EasingStyle.Quint)
	local fundo = disco(d.ponto, 1, AZUL, 0.9)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), d.raio * 0.96, CIANO, d.duracao)
	local parede = Vfx.cortina(d.ponto, 1, 2.6, CIANO, 0.6)
	Vfx.implosao(d.ponto + Vector3.new(0, 2, 0), 4, Vfx.TROVAO, 0.12)
	task.delay(0.1, function()
		estalo(d.ponto + Vector3.new(0, 1.5, 0), 5, CIANO)
		rachaduras(d.ponto, d.raio * 0.8, CIANO, 6, 0.7)
		onda(d.ponto, d.raio, CIANO, 0.4)
	end)
	animar(fundo, 0.4, { Size = Vector3.new(0.12, d.raio * 2, d.raio * 2) }, Enum.EasingStyle.Quint)
	local borda = F.anel(d.ponto, d.raio, CIANO, 0.3)
	local pedrinhas: { { p: Part, base: Vector3, fase: number, alto: number } } = {}
	for i = 1, 22 do
		local a, r = sorte:NextNumber(0, 2 * math.pi), math.sqrt(sorte:NextNumber()) * d.raio * 0.92
		local t = sorte:NextNumber(0.25, 0.8)
		local p = peca(Enum.PartType.Block, Vector3.new(t, t * 0.7, t), CFrame.new(d.ponto), Color3.fromRGB(96, 100, 116), 0)
		p.Material = Enum.Material.Slate
		pedrinhas[i] = { p = p, base = d.ponto + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r), fase = i * 1.7, alto = sorte:NextNumber(1, 4.5) }
	end
	local proximo = 0
	enquanto(d.duracao, function(t)
		local sobe = math.min(1, t / 0.9)
		for _, x in pedrinhas do
			x.p.CFrame = CFrame.new(x.base + Vector3.new(0, (x.alto + math.sin(t * 2 + x.fase) * 0.5) * sobe, 0)) * CFrame.Angles(t + x.fase, t * 0.7, x.fase)
		end
		parede.mudar(d.raio * (1 - (1 - math.min(1, t / 0.4)) ^ 4), 2.6 + math.sin(t * 6) * 0.4)
		if t > proximo then
			proximo = t + 0.11
			meridiano(d.ponto, d.raio, sorte:NextNumber(0, 6.28), CIANO)
			local a = sorte:NextNumber(0, 2 * math.pi)
			local b = a + sorte:NextNumber(0.4, 0.9)
			local r1, r2 = d.raio * sorte:NextNumber(0.4, 1), d.raio * sorte:NextNumber(0.4, 1)
			Vfx.camada(d.ponto + Vector3.new(math.cos(b) * r2, sorte:NextNumber(1, 5), math.sin(b) * r2), { tex = "raio", cor = CIANO, tam = { { 0, 5 }, { 1, 6 } }, vida = { 0.18 }, brilho = 2.4, luz = 0.8 })
			raio(d.ponto + Vector3.new(math.cos(a) * r1, 0.4, math.sin(a) * r1), d.ponto + Vector3.new(math.cos(b) * r2, 0.4, math.sin(b) * r2), 0.16, CIANO, false, 0.12)
		end
	end, function()
		apagar({ cupula, fundo }, 0.35)
		parede.sumir(0.35)
		apagar(borda, 0.35)
		for _, x in pedrinhas do
			-- A força acaba e tudo cai de uma vez.
			animar(x.p, 0.25, { Position = x.base }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Debris:AddItem(x.p, 0.6)
		end
	end)
	som(d.ponto, 0.25, 0.7)
end

function E.ChoqueNoCampo(d)
	for _, modelo: Model in d.quem do
		local onde = meio(modelo)
		if onde then
			local r = tamanhoDe(modelo)
			for _ = 1, 2 do
				local a = sorte:NextNumber(0, 2 * math.pi)
				raio(onde + Vector3.new(math.cos(a) * r * 1.4, -2.4, math.sin(a) * r * 1.4), onde + Vector3.new(0, sorte:NextNumber(-1, 2), 0), 0.18, CIANO, false, 0.12)
			end
		end
	end
end

-- Barras de raio nascem do chão, com três argolas girando. No fim, tudo se fecha.
function E.Gaiola(d)
	gesto(d.autor, true)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), d.raio, VIOLETA, d.duracao)
	local ALTURA = 15
	local BARRAS = 12
	local estacas: { Part } = {}
	for i = 1, BARRAS do
		local e = peca(Enum.PartType.Block, Vector3.new(0.9, 3.4, 0.9), CFrame.new(d.ponto), Color3.fromRGB(58, 54, 84), 0)
		e.Material = Enum.Material.Metal
		estacas[i] = e
	end
	local argolas: { { p: Part, i: number, nivel: number } } = {}
	for nivel = 1, 3 do
		for i = 1, 20 do
			table.insert(argolas, { p = peca(Enum.PartType.Block, Vector3.new(2 * math.pi * d.raio / 20 * 0.62, 0.22, 0.22), CFrame.new(d.ponto), if nivel == 2 then FRIO else VIOLETA, 0.1), i = i, nivel = nivel })
		end
	end
	local proximo = 0
	local barra = 0
	local veu = Vfx.cortina(d.ponto, d.raio, 5, VIOLETA, 0.55, 12)
	local total = d.duracao + 0.25
	task.delay(total - 0.22, Vfx.implosao, d.ponto + Vector3.new(0, 4, 0), d.raio * 0.6, Vfx.VIOLETA, 0.22)
	enquanto(total, function(t)
		local sobe = math.min(1, t / 0.25)
		local fecha = math.clamp((t - total + 0.3) / 0.3, 0, 1)
		local r = d.raio * (1 - fecha * fecha * 0.95)
		veu.mudar(r, 5 * sobe)
		for i, e in estacas do
			local a = 2 * math.pi * i / BARRAS
			e.CFrame = CFrame.new(d.ponto + Vector3.new(math.cos(a) * r, -3.4 + 4.6 * sobe, math.sin(a) * r)) * CFrame.Angles(0, -a + 0.785, 0)
		end
		for _, x in argolas do
			local a = 2 * math.pi * x.i / 20 + t * (if x.nivel == 2 then -1.6 else 1.1)
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			x.p.CFrame = CFrame.lookAlong(d.ponto + dir * r + Vector3.new(0, ALTURA * x.nivel / 3 * sobe, 0), dir)
		end
		if t > proximo then
			-- Uma barra por vez se redesenha; o olho completa a grade.
			proximo = t + 0.028
			barra = barra % BARRAS + 1
			local a = 2 * math.pi * barra / BARRAS
			local pe = d.ponto + Vector3.new(math.cos(a) * r, 2.6, math.sin(a) * r)
			apagar(riscar(pe, pe + Vector3.new(0, (ALTURA - 2.6) * sobe, 0), 0.3, VIOLETA, false), 0.36)
		end
	end, function()
		veu.sumir(0.1)
		for _, e in estacas do
			e:Destroy()
		end
		for _, x in argolas do
			x.p:Destroy()
		end
		local centro = d.ponto + Vector3.new(0, 3, 0)
		estalo(centro, 7, VIOLETA)
		for i = 1, 6 do
			local a = 2 * math.pi * i / 6
			raio(centro, centro + Vector3.new(math.cos(a) * d.raio * 0.8, sorte:NextNumber(-2, 6), math.sin(a) * d.raio * 0.8), 0.4, VIOLETA, true, 0.2)
		end
		onda(d.ponto, d.raio, VIOLETA, 0.3)
		tremer(d.ponto, 0.9)
		som(d.ponto, 0.5, 1.9)
	end)
end

function E.ChoqueNaGrade(d)
	local onde = meio(d.quem)
	if onde then
		for i = 1, 3 do
			raio(d.ponto + Vector3.new(0, i * 4, 0), onde, 0.35, VIOLETA, false, 0.18)
		end
		estalo(onde, 3.4, VIOLETA)
		tremer(onde, 0.5)
		som(onde, 0.3, 2.4)
	end
end

-- O corpo vira um rastro de silhuetas de luz e reaparece adiante.
function E.Passo(d)
	local personagem: Model = d.quem
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if not raiz or not raiz:IsA("BasePart") then
		return
	end
	local salto: Vector3 = d.ate - d.de
	for k = 0, 3 do
		for _, parte in personagem:GetChildren() do
			if parte:IsA("BasePart") and parte ~= raiz and parte.Name ~= "Gema" then
				local s = peca(Enum.PartType.Block, parte.Size * 1.02, parte.CFrame + salto * k / 4, if k == 0 then FRIO elseif k % 2 == 0 then CIANO else AZUL, 0.3 + k * 0.08)
				animar(s, 0.3 + k * 0.09, { Transparency = 1, Size = parte.Size * 0.7 })
				Debris:AddItem(s, 0.7)
			end
		end
	end
	if d.autor == Players.LocalPlayer then
		raiz.CFrame += salto
		raiz.AssemblyLinearVelocity = Vector3.zero
	end
	raio(d.de, d.ate, 0.7, CIANO, true, 0.25)
	risca(d.de, d.ate, 3.4, Vfx.TROVAO, 0.3)
	if salto.Magnitude > 1 then
		Vfx.corte(CFrame.lookAlong(d.ate, salto) * CFrame.Angles(0, 0, 0.35), 5, 1.9, -1.9, 1.7, Vfx.TROVAO, 0.36)
	end
	raio(d.de - Vector3.new(0, 2, 0), d.ate - Vector3.new(0, 2, 0), 0.35, FRIO, false, 0.3)
	for _, onde: Vector3 in { d.de, d.ate } do
		local pe = onde - Vector3.new(0, 2.8, 0)
		-- Trovão: coluna fina para o céu e aro em pé, na direção do salto.
		raio(pe + Vector3.new(sorte:NextNumber(-6, 6), 45, sorte:NextNumber(-6, 6)), pe, 0.7, CIANO, true, 0.2)
		rachaduras(pe, 6, CIANO, 6, 0.6)
		onda(pe, d.raio, CIANO, 0.3)
		estalo(onde, 4, CIANO)
		if salto.Magnitude > 1 then
			Vfx.arcos(onde, 5, FRIO, 4, 0.35)
		end
	end
	tremer(d.ate, 0.8)
	som(d.ate, 0.6, 1.5)
end

-- O céu escurece, argolas descem empilhadas e o raio cai de uma vez.
function E.Sentenca(d)
	gesto(d.autor, true)
	F.tingir(d.ponto, Color3.fromRGB(150, 160, 205), 0.4, d.espera - 0.3, 0.9)
	local alto: Vector3 = d.ponto + Vector3.new(0, 74, 0)
	local nuvem = peca(Enum.PartType.Block, Vector3.new(d.raio * 2.6, 1, d.raio * 2.6), CFrame.new(alto), AZUL, 1)
	local f = F.fumaca(15, Color3.fromRGB(46, 50, 72), 5)
	f.Rate = 70
	f.Acceleration = Vector3.zero
	f.LightInfluence = 1
	local negra = F.particulas(nuvem, f)
	local borda = F.anel(d.ponto, d.raio, OURO, 0.6)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), d.raio, OURO, d.espera)
	for i = 1, 4 do
		task.delay(d.espera * 0.16 * i, circuloMagico, CFrame.new(d.ponto + Vector3.new(0, 62 - i * 13, 0)), d.raio * (1.05 - i * 0.17), if i % 2 == 0 then OURO else CIANO, d.espera * (1 - 0.16 * i))
	end
	-- Fios finos procuram o chão antes do golpe.
	local proximo = 0
	task.delay(d.espera - 0.28, Vfx.implosao, d.ponto + Vector3.new(0, 4, 0), d.raio * 0.9, Vfx.JUIZO, 0.28)
	enquanto(d.espera, function(t)
		if t > proximo then
			local k = t / d.espera
			proximo = t + 0.16 - k * 0.1
			local a, r = sorte:NextNumber(0, 2 * math.pi), d.raio * (1 - k * 0.8)
			local de = alto + Vector3.new(math.cos(a) * d.raio, 0, math.sin(a) * d.raio)
			raio(de, d.ponto + Vector3.new(math.cos(a) * r, 62 * (1 - k), math.sin(a) * r), 0.22, CIANO, true, 0.1)
		end
	end, function()
		negra.Enabled = false
		Debris:AddItem(nuvem, 2)
		apagar(borda, 0.15)
		-- O golpe: coluna branca, três raios grossos em volta e a marca no chão.
		local eixo = Vfx.base(CFrame.new(d.ponto))
		for i, x in { { Vfx.JUIZO.medio, 1.9, 0.45, -1 }, { OURO, 1.1, 0.25, 0 }, { FRIO, 0.55, 0, 0.6 } } do
			local l = d.raio * (x[2] :: number)
			local alfa = x[3] :: number
			local f = Vfx.fita(eixo, CFrame.new(0, -0.5, 0), CFrame.new(0, 74, 0), { cor = x[1] :: Color3, larg = { l, l * 0.8 }, alfa = { { 0, alfa }, { 0.8, alfa }, { 1, 1 } }, brilho = 2.4, luz = 0.7, z = x[4] :: number, corre = -9 })
			animar(f.viga, 0.4 + i * 0.05, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
		Debris:AddItem(eixo, 0.6)
		Vfx.linguas(d.ponto, d.raio * 0.45, 17, Vfx.JUIZO, 14, 0.6, 0.75)
		local cortina = Vfx.cortina(d.ponto, d.raio * 0.4, 10, CIANO, 0.8)
		enquanto(0.4, function(t)
			local k = 1 - (1 - t / 0.4) ^ 3
			cortina.mudar(d.raio * (0.4 + 1.2 * k), 10 * (1 - k * 0.7))
		end, function()
			cortina.sumir(0.15)
		end)
		for i = 1, 3 do
			task.delay((i - 1) * 0.07, function()
				local a = 2 * math.pi * i / 3
				raio(alto + Vector3.new(math.cos(a) * 9, 0, math.sin(a) * 9), d.ponto, 1.7, if i == 2 then OURO else CIANO, true, 0.4)
			end)
		end
		F.impactoNaTela(d.ponto, 1)
		Vfx.arcos(d.ponto + Vector3.new(0, 3, 0), d.raio, OURO, 7, 0.6)
		task.delay(0.2, Vfx.golpe, d.ponto + Vector3.new(0, 7, 0), d.raio * 0.8, Vfx.JUIZO, { raios = true, fumaca = true, semClarao = true })
		estalo(d.ponto + Vector3.new(0, 2, 0), 12, OURO)
		rachaduras(d.ponto, d.raio * 1.25, FRIO, 11, 2.6)
		rachaduras(d.ponto, d.raio * 0.8, OURO, 7, 1.8)
		onda(d.ponto, d.raio * 1.7, CIANO, 0.35)
		task.delay(0.1, onda, d.ponto, d.raio * 1.3, OURO, 0.5)
		F.pedras(d.ponto, 14, 34)
		clarao(d.ponto + Vector3.new(0, 8, 0), FRIO, 60, 0.5)
		tremer(d.ponto, 2.4)
		som(d.ponto, 1, 1.25)
		task.delay(0.22, som, d.ponto, 0.8, 0.55)
	end)
end

function E.Eco(d)
	raio(d.ponto + Vector3.new(sorte:NextNumber(-9, 9), 55, sorte:NextNumber(-9, 9)), d.ponto, 0.5, CIANO, true, 0.16)
	estalo(d.ponto + Vector3.new(0, 0.6, 0), 2.4, CIANO)
	rachaduras(d.ponto, 3.4, CIANO, 4, 0.7)
	tremer(d.ponto, 0.3)
	som(d.ponto, 0.25, 2.1)
end

------------------------------------------------------------ carga no alvo
-- Losangos que giram no alvo: um ou dois, conforme os golpes acumulados.
local presos: { [Model]: number } = {}
function E.Estatica(d)
	local modelo: Model = d.quem
	if not meio(modelo) then
		return
	end
	local vez = (presos[modelo] or 0) + 1
	presos[modelo] = vez
	local r = tamanhoDe(modelo)
	local pecas: { Part } = {}
	for i = 1, d.n do
		pecas[i] = peca(Enum.PartType.Ball, Vector3.one * 0.34, CFrame.new(meio(modelo) :: Vector3), FRIO, 0)
		local cor = if i == 1 then CIANO else VIOLETA
		Vfx.fluxo(pecas[i], { tex = "brilho", cor = cor, tam = { { 0, 1.7 }, { 1, 1.3 } }, vida = { 0.15 }, alfa = { { 0, 0.2 }, { 1, 0.6 } }, brilho = 2, luz = 1, preso = true }, 14)
		Vfx.fluxo(pecas[i], { tex = "raio", cor = cor, tam = { { 0, 1.8 }, { 1, 2.4 } }, vida = { 0.12, 0.2 }, brilho = 2.6, luz = 0.8, z = 0.3, preso = true }, 16)
	end
	local comeco = os.clock()
	local conexao: RBXScriptConnection
	conexao = RunService.RenderStepped:Connect(function()
		local t = os.clock() - comeco
		local onde = meio(modelo)
		if not onde or presos[modelo] ~= vez or t > 6 then
			conexao:Disconnect()
			if presos[modelo] == vez then
				presos[modelo] = nil
			end
			for _, p in pecas do
				p:Destroy()
			end
			return
		end
		for i, p in pecas do
			local a = t * 4 + i * math.pi
			p.CFrame = CFrame.new(onde + Vector3.new(math.cos(a) * r, r * 0.9, math.sin(a) * r)) * CFrame.Angles(math.rad(45), a, math.rad(35))
		end
	end)
end

function E.Descarga(d)
	local modelo: Model = d.quem
	presos[modelo] = (presos[modelo] or 0) + 1
	local onde = meio(modelo)
	if not onde then
		return
	end
	local r = tamanhoDe(modelo)
	for i = 1, 5 do
		local dir = Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(-0.3, 1), sorte:NextNumber(-1, 1)).Unit
		raio(onde, onde + dir * r * 2.6, 0.35, if i % 2 == 0 then VIOLETA else CIANO, false, 0.16)
	end
	estalo(onde, r * 1.5, VIOLETA)
	tremer(onde, 0.35)
	som(onde, 0.3, 2.9)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

-- Usado por EfeitosRaio.
return { raio = raio, estalo = estalo, gesto = gesto, risca = risca, ponta = ponta, meio = meio, tamanhoDe = tamanhoDe }
