--!strict
-- Visuais do segundo kit de Trovão (30/12/2026): lanças, fio condutor, polaridade,
-- sobrecarga, orbes e a suprema Nuvem de Tempestade. Formas em malha 3D.

local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")

local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local T = require(script.Parent:WaitForChild("EfeitosTrovao"))
local F = Efeitos.ferramentas
local animar, tremer, sorte, rachaduras, circuloMagico = F.animar, F.tremer, F.sorte, F.rachaduras, F.circuloMagico
local raio, estalo, gesto = T.raio, T.estalo, T.gesto

local P = Vfx.TROVAO
local OURO = Vfx.TEMPO
local FRIO = Color3.fromRGB(236, 250, 255)
local CIANO = Color3.fromRGB(120, 215, 255)
local VIOLETA = Color3.fromRGB(176, 130, 255)

local E: { [string]: (any) -> () } = {}

local function suave(k: number): number
	return 1 - (1 - math.clamp(k, 0, 1)) ^ 3
end

local function sacode(q: number): Vector3
	return Vector3.new(sorte:NextNumber(-q, q), sorte:NextNumber(-q, q), sorte:NextNumber(-q, q))
end

local function raizDe(personagem: Model?): BasePart?
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	return if raiz and raiz:IsA("BasePart") then raiz else nil
end

-- Esfera de energia: miolo branco e duas cascas que ondulam.
type Esfera = { mudar: (onde: Vector3, tamanho: number, t: number) -> (), fim: () -> (), nucleo: BasePart }
local function esfera(p: Vfx.Paleta): Esfera
	local partes = { Vfx.forma("bola1", p.branco), Vfx.forma("bola3", p.claro, 0.4), Vfx.forma("bola2", p.medio, 0.7) }
	return {
		nucleo = partes[1],
		mudar = function(onde: Vector3, tamanho: number, t: number)
			for k, x in partes do
				x.Size = Vector3.one * math.max(0.02, tamanho * (0.32 + 0.34 * k) * (1 + 0.09 * math.sin(t * 24 + k * 2)))
				x.CFrame = CFrame.new(onde) * CFrame.Angles(t * (4 - k * 2), t * (3 + k), k)
			end
		end,
		fim = function()
			for _, x in partes do
				x:Destroy()
			end
		end,
	}
end

-- Arco curto que pula entre dois pontos.
local function faiscar(a: Vector3, b: Vector3, g: number, cor: Color3)
	raio(a, b, g, cor, false, 0.06)
end

-- Estrela de raios que saem de um ponto.
local function estrela(onde: Vector3, tamanho: number, cor: Color3, quantos: number)
	for i = 1, quantos do
		local a = 2 * math.pi * (i + math.random() * 0.5) / quantos
		raio(onde, onde + Vector3.new(math.cos(a), sorte:NextNumber(-0.1, 0.6), math.sin(a)) * tamanho * sorte:NextNumber(0.7, 1.1), 0.24, cor, false, 0.12)
	end
end

------------------------------------------------------------ lanças elétricas
type Lanca = { por: (onde: CFrame, escala: number) -> (), fim: () -> (), nucleo: BasePart, onde: CFrame }
local function lanca(): Lanca
	local nucleo = Vfx.forma("lanca", FRIO)
	local casca = Vfx.forma("lanca", P.claro, 0.45)
	local halo = Vfx.forma("lanca", P.medio, 0.75)
	local m = Vfx.medida("lanca")
	local x: Lanca
	x = {
		nucleo = nucleo, onde = CFrame.identity,
		por = function(onde: CFrame, escala: number)
			x.onde = onde
			for k, p in { nucleo, casca, halo } do
				local g = 1 + (k - 1) * 0.55
				p.Size = Vector3.new(m.X * escala * g, m.Y * escala * g, m.Z * escala * (1 + (k - 1) * 0.06))
				p.CFrame = onde
			end
		end,
		fim = function()
			nucleo:Destroy()
			casca:Destroy()
			halo:Destroy()
		end,
	}
	return x
end

local flutuando: { [Model]: { [number]: Lanca } } = {}
function E.Lancas(d)
	gesto(d.autor, true)
	local personagem: Model = d.quem
	local raiz = raizDe(personagem)
	if not raiz then
		return
	end
	for _, velha in flutuando[personagem] or {} do
		velha.fim()
	end
	local minhas: { [number]: Lanca } = {}
	flutuando[personagem] = minhas
	Vfx.onda(CFrame.new(raiz.Position - Vector3.new(0, 2.7, 0)), 1, 7, 0.8, P.claro, 0.35)
	local proximo = 0
	Vfx.enquanto(d.tempo, function(t)
		if flutuando[personagem] ~= minhas then
			return
		end
		if not raiz.Parent or (t > 0.5 and not personagem:GetAttribute("Lancas")) then
			for i, x in minhas do
				x.fim()
				minhas[i] = nil
			end
			return
		end
		for i = 1, d.quantas do
			-- Nascem uma a uma, caindo do alto para o lugar.
			if not minhas[i] and t < 0.5 and t > (i - 1) * 0.08 then
				minhas[i] = lanca()
				F.luz(minhas[i].nucleo, CIANO, 9, 1.6)
			end
		end
		for i, x in minhas do
			local k = i - (d.quantas + 1) / 2
			local entra = suave((t - (i - 1) * 0.08) / 0.3)
			-- Leque atrás dos ombros, bico para a frente, respirando.
			local alvo = raiz.CFrame * CFrame.new(k * 2.1, 4 - math.abs(k) * 1.1 + math.sin(t * 2.6 + i) * 0.22 + (1 - entra) * 7, 1.7) * CFrame.Angles(0.3, -k * 0.15, 0)
			x.por(if entra < 1 then alvo else x.onde:Lerp(alvo, 0.3), 0.74 * math.max(0.05, entra))
		end
		if t > proximo then
			proximo = t + sorte:NextNumber(0.1, 0.24)
			local a, b = minhas[math.random(1, d.quantas)], minhas[math.random(1, d.quantas)]
			if a and b and a ~= b then
				faiscar(a.onde * Vector3.new(0, 0, sorte:NextNumber(-2, 1)), b.onde * Vector3.new(0, 0, sorte:NextNumber(-2, 1)), 0.12, CIANO)
			end
		end
	end, function()
		if flutuando[personagem] == minhas then
			flutuando[personagem] = nil
			for _, x in minhas do
				x.fim()
			end
		end
	end)
end

local voando: { [number]: (cravada: boolean, onde: Vector3?) -> () } = {}
function E.LancaVoa(d)
	gesto(d.autor, false)
	local minhas = flutuando[d.quem]
	local x = minhas and minhas[d.qual]
	local de: Vector3 = d.origem
	if minhas and x then
		de = x.onde.Position
		minhas[d.qual] = nil
	else
		x = lanca()
	end
	local minha = x :: Lanca
	F.luz(minha.nucleo, CIANO, 18, 3)
	-- Rastro de luz que afina.
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, 0.5, 1), Vector3.new(0, -0.5, 1)
	a.Parent, b.Parent = minha.nucleo, minha.nucleo
	local r = Instance.new("Trail")
	r.Attachment0, r.Attachment1 = a, b
	r.Color = ColorSequence.new(FRIO, P.medio)
	r.LightEmission = 1
	r.FaceCamera = true
	r.Lifetime = 0.28
	r.Transparency = F.sequencia({ { 0, 0.2 }, { 1, 1 } })
	r.WidthScale = F.sequencia({ { 0, 1 }, { 1, 0 } })
	r.Parent = minha.nucleo
	Vfx.onda(CFrame.lookAlong(de, d.direcao) * CFrame.Angles(math.pi / 2, 0, 0), 0.4, 4.5, 0.8, P.claro, 0.25)
	local viva = true
	voando[d.id] = function(cravada: boolean, onde: Vector3?)
		if not viva then
			return
		end
		viva = false
		voando[d.id] = nil
		if cravada and onde then
			-- Fica cravada, tremendo e soltando arcos, até estourar.
			local pose = CFrame.lookAlong(onde - d.direcao * 1.4, d.direcao)
			local proximo = 0
			Vfx.enquanto(1.1, function(t)
				minha.por(pose * CFrame.Angles(math.sin(t * 60) * 0.07 * math.max(0, 1 - t * 3), 0, 0), 0.8 + 0.12 * math.sin(t * 34) + math.max(0, t - 0.8) * 1.4)
				if t > proximo then
					proximo = t + 0.11
					faiscar(onde, onde + sacode(3.4), 0.16, CIANO)
				end
			end, function()
				minha.fim()
				Vfx.estouro(onde, 2.4, P, 7, false)
				estrela(onde, 5.5, CIANO, 5)
				tremer(onde, 0.4)
			end)
		else
			minha.fim()
		end
	end
	Vfx.enquanto(d.alcance / d.velocidade + 0.2, function(t)
		if viva then
			-- Sai do ombro e entra na linha da mira.
			local onde: Vector3 = d.origem + d.direcao * d.velocidade * t + (de - d.origem) * math.max(0, 1 - t * 7)
			minha.por(CFrame.lookAlong(onde, d.direcao) * CFrame.Angles(0, 0, t * 22), 0.92)
		end
	end, function()
		if viva then
			voando[d.id](false, nil)
		end
	end)
end

function E.LancaBate(d)
	local acabar = voando[d.id]
	if acabar then
		acabar(true, d.ponto)
	end
	Vfx.golpe(d.ponto, d.raio * 0.5, P, { raios = true })
	Vfx.estouro(d.ponto, d.raio * 0.42, P, 5, false)
	estrela(d.ponto, d.raio * 1.2, CIANO, 5)
	Vfx.onda(CFrame.lookAlong(d.ponto, d.direcao) * CFrame.Angles(math.pi / 2, 0, 0), 0.6, d.raio * 1.2, 1, FRIO, 0.3)
	tremer(d.ponto, 0.7)
end

------------------------------------------------------------ fio condutor
-- Estaca: uma lança cravada de ponta para baixo, com uma esfera em cima.
local function estaca(ponto: Vector3, dura: () -> boolean)
	local haste = lanca()
	local bola = esfera(P)
	F.luz(bola.nucleo, CIANO, 14, 2.4)
	rachaduras(ponto, 3, CIANO, 4, 1.2)
	Vfx.onda(CFrame.new(ponto), 0.5, 5, 0.8, P.claro, 0.35)
	estrela(ponto + Vector3.new(0, 0.5, 0), 4, CIANO, 4)
	tremer(ponto, 0.4)
	local fim = false
	Vfx.enquanto(30, function(t)
		if fim then
			return
		end
		if not dura() then
			fim = true
			haste.fim()
			bola.fim()
			return
		end
		local cai = 1 - suave(t / 0.14)
		haste.por(CFrame.new(ponto + Vector3.new(0, 1.7 + cai * 9, 0)) * CFrame.Angles(-math.pi / 2, 0, 0), 0.5)
		bola.mudar(ponto + Vector3.new(0, 3.7 + cai * 9 + math.sin(t * 3) * 0.1, 0), 1.15, t)
	end)
end

local abertos: { [Player]: number } = {}
function E.FioPonta(d)
	gesto(d.autor, true)
	local vez = (abertos[d.autor] or 0) + 1
	abertos[d.autor] = vez
	local desde = os.clock()
	local raiz = raizDe(d.quem)
	-- Até o segundo toque, um arco fraco liga a estaca à varinha.
	estaca(d.ponto, function()
		return abertos[d.autor] == vez and os.clock() - desde < d.tempo + 0.3
	end)
	local proximo = 0
	Vfx.enquanto(d.tempo, function(t)
		if abertos[d.autor] == vez and raiz and raiz.Parent and t > proximo and t > 0.15 then
			proximo = t + 0.16
			faiscar(d.ponto + Vector3.new(0, 3.7, 0), F.pontaDaVarinha(d.autor) or raiz.Position, 0.09, CIANO)
		end
	end)
end

function E.FioLiga(d)
	abertos[d.autor] = (abertos[d.autor] or 0) + 1
	gesto(d.autor, true)
	local desde = os.clock()
	local function vivo(): boolean
		return os.clock() - desde < d.duracao
	end
	estaca(d.a, vivo)
	estaca(d.b, vivo)
	local cima = Vector3.new(0, 3.7, 0)
	local a: Vector3, b: Vector3 = d.a + cima, d.b + cima
	-- Dois cabos de luz, em alturas diferentes, com arcos correndo entre eles.
	local cabos: { BasePart } = {}
	local v = b - a
	if v.Magnitude < 0.5 then
		return
	end
	for i = 1, 2 do
		cabos[i] = F.peca(Enum.PartType.Block, Vector3.new(0.16, 0.16, 1), CFrame.identity, if i == 1 then FRIO else P.claro, 0)
	end
	local proximo = 0
	Vfx.enquanto(d.duracao, function(t)
		local k = suave(t / 0.2)
		local some = math.clamp((d.duracao - t) / 0.3, 0, 1)
		for i, c in cabos do
			local y = if i == 1 then 0 else -2.2
			local fim = a:Lerp(b, k) + Vector3.new(0, y, 0)
			local ini = a + Vector3.new(0, y, 0)
			local g = (0.15 + 0.07 * math.sin(t * 40 + i * 2)) * some
			c.Size = Vector3.new(g, g, math.max(0.05, (fim - ini).Magnitude))
			c.CFrame = CFrame.lookAlong((ini + fim) / 2, v)
		end
		if t > proximo and k > 0.9 then
			proximo = t + 0.085
			local y = -2.2 * math.random()
			raio(a + Vector3.new(0, y, 0), b + Vector3.new(0, -2.2 - y, 0), 0.26, if math.random() < 0.3 then VIOLETA else CIANO, true, 0.07)
		end
	end, function()
		for _, c in cabos do
			c:Destroy()
		end
	end)
	estrela(b, 5, CIANO, 5)
	tremer(b, 0.7)
end

function E.FioChoque(d)
	if not d.quem.Parent then
		return
	end
	local onde: Vector3 = d.quem:GetPivot().Position
	raio(d.a + Vector3.new(0, 3.7, 0), onde, 0.34, CIANO, true, 0.14)
	raio(d.b + Vector3.new(0, 3.7, 0), onde, 0.34, VIOLETA, true, 0.14)
	Vfx.estouro(onde, 1.7, P, 5, false)
	estalo(onde, 2.4, CIANO)
	tremer(onde, 0.4)
end

------------------------------------------------------------ inversão de polaridade
function E.Polaridade(d)
	gesto(d.autor, true)
	local meio: Vector3 = d.ponto
	local pe = meio - Vector3.new(0, 2.7, 0)
	local p: Vfx.Paleta = if d.puxa then P else Vfx.VIOLETA
	local r: number = d.raio
	-- Bolha de campo: cresce ao empurrar, encolhe ao puxar.
	local campo = F.peca(Enum.PartType.Ball, Vector3.one, CFrame.new(meio), p.claro, 0)
	campo.Material = Enum.Material.ForceField
	-- Setas em volta mostram o sentido da força.
	local setas: { { p: BasePart, a: number, y: number, k: number } } = {}
	for i = 1, 22 do
		setas[i] = { p = Vfx.forma("lingua", if i % 3 == 0 then p.branco elseif i % 3 == 1 then p.claro else p.medio, 0.1), a = i * 2.39996, y = sorte:NextNumber(-0.12, 0.35), k = sorte:NextNumber(0, 0.25) }
	end
	local dura = 0.55
	Vfx.enquanto(dura, function(t)
		local k = t / dura
		local vai = if d.puxa then 1 - suave(k) else suave(k)
		campo.Size = Vector3.one * math.max(0.1, r * 2 * vai)
		campo.Transparency = k * 0.9
		for _, x in setas do
			local q = math.clamp((k - x.k * 0.5) / 0.75, 0, 1)
			local longe = r * (if d.puxa then 1 - suave(q) * 0.85 else 0.12 + suave(q) * 0.9)
			local fora = Vector3.new(math.cos(x.a), x.y, math.sin(x.a)).Unit
			local comp = 5.5 * math.sin(q * math.pi)
			local rumo = if d.puxa then -fora else fora
			x.p.Size = Vector3.new(0.9, math.max(0.02, comp), 0.9)
			x.p.CFrame = CFrame.lookAlong(meio + fora * longe, rumo) * CFrame.Angles(-math.pi / 2, 0, 0)
		end
	end, function()
		campo:Destroy()
		for _, x in setas do
			x.p:Destroy()
		end
	end)
	for i = 0, 2 do
		task.delay(i * 0.09, function()
			if d.puxa then
				Vfx.onda(CFrame.new(pe + Vector3.new(0, i * 1.6, 0)), r, 1.5, 1.2, p.claro, 0.4)
			else
				Vfx.onda(CFrame.new(pe + Vector3.new(0, i * 1.6, 0)), 1.5, r, 1.6, p.claro, 0.4)
			end
		end)
	end
	if d.puxa then
		task.delay(0.36, function()
			Vfx.estouro(meio, 2.6, p, 6, false)
			estrela(meio, 7, CIANO, 7)
		end)
	else
		Vfx.estouro(meio, 3, p, 7, false)
		estrela(meio, r * 0.8, VIOLETA, 8)
	end
	circuloMagico(CFrame.new(pe + Vector3.new(0, 0.2, 0)), r * 0.45, p.claro, 0.5)
	tremer(meio, 1.1)
end

------------------------------------------------------------ sobrecarga
function E.Sobrecarga(d)
	gesto(d.autor, true)
	local raiz = raizDe(d.quem)
	if not raiz then
		return
	end
	local pe = raiz.Position - Vector3.new(0, 2.8, 0)
	raio(raiz.Position + Vector3.new(0, 46, 0), raiz.Position, 0.9, OURO.claro, true, 0.2)
	Vfx.estouro(raiz.Position, 3.2, OURO, 7, false)
	Vfx.onda(CFrame.new(pe), 1, 10, 1.6, OURO.claro, 0.4)
	estrela(raiz.Position, 9, OURO.claro, 8)
	tremer(raiz.Position, 1.3)
	F.impactoNaTela(raiz.Position, 0.4)
	local pele = Instance.new("Highlight")
	pele.FillColor = OURO.claro
	pele.OutlineColor = FRIO
	pele.DepthMode = Enum.HighlightDepthMode.Occluded
	pele.Parent = d.quem
	local mao = esfera(OURO)
	F.luz(mao.nucleo, OURO.claro, 24, 4)
	local viva = true
	local proximo = 0
	Vfx.enquanto(d.duracao, function(t)
		if not viva then
			return
		end
		if not raiz.Parent or (t > 0.3 and not d.quem:GetAttribute("Sobrecarregado") and t > d.dor) then
			viva = false
			pele:Destroy()
			mao.fim()
			return
		end
		local carregado = d.quem:GetAttribute("Sobrecarregado") == true or t < 0.3
		-- Enquanto dói, o corpo pisca em vermelho a cada pulso.
		local dor = if t < d.dor then math.max(0, 1 - (t % 0.5) * 5) else 0
		pele.FillColor = OURO.claro:Lerp(Color3.fromRGB(255, 50, 40), dor)
		pele.FillTransparency = if carregado then 0.45 + 0.15 * math.sin(t * 22) else 0.8 - dor * 0.4
		mao.mudar(F.pontaDaVarinha(d.autor) or raiz.Position, if carregado then 1.9 + 0.3 * math.sin(t * 30) else 0.02, t)
		if t > proximo then
			proximo = t + (if carregado then 0.06 else 0.14)
			local a = raiz.Position + sacode(1.6) + Vector3.new(0, 0.4, 0)
			faiscar(a, a + sacode(3.6), if carregado then 0.18 else 0.1, if dor > 0.3 then Color3.fromRGB(255, 90, 70) else OURO.claro)
		end
	end, function()
		if viva then
			pele:Destroy()
			mao.fim()
		end
	end)
end

function E.SobrecargaGolpe(d)
	if not d.quem.Parent then
		return
	end
	local onde: Vector3 = d.quem:GetPivot().Position
	raio(onde + Vector3.new(sorte:NextNumber(-6, 6), 60, sorte:NextNumber(-6, 6)), onde, 1.3, OURO.claro, true, 0.25)
	Vfx.golpe(onde, 4.5, OURO, { raios = true })
	Vfx.estouro(onde, 4.6, OURO, 11, false)
	Vfx.onda(CFrame.new(onde - Vector3.new(0, 2.5, 0)), 2, 15, 2.4, OURO.claro, 0.45)
	estrela(onde, 12, OURO.claro, 9)
	F.impactoNaTela(onde, 0.7)
	tremer(onde, 2)
end

------------------------------------------------------------ orbes elétricas
local posicoes: { [Model]: { Vector3 } } = {}
function E.OrbesEletricas(d)
	gesto(d.autor, true)
	local raiz = raizDe(d.quem)
	if not raiz then
		return
	end
	local orbes: { Esfera } = {}
	for i = 1, d.quantos do
		local o = esfera(if i % 2 == 0 then Vfx.VIOLETA else P)
		F.luz(o.nucleo, CIANO, 12, 2)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, 0.55, 0), Vector3.new(0, -0.55, 0)
		a.Parent, b.Parent = o.nucleo, o.nucleo
		local r = Instance.new("Trail")
		r.Attachment0, r.Attachment1 = a, b
		r.Color = ColorSequence.new(FRIO, if i % 2 == 0 then VIOLETA else P.medio)
		r.LightEmission = 1
		r.FaceCamera = true
		r.Lifetime = 0.42
		r.Transparency = F.sequencia({ { 0, 0.25 }, { 1, 1 } })
		r.WidthScale = F.sequencia({ { 0, 1 }, { 1, 0 } })
		r.Parent = o.nucleo
		orbes[i] = o
	end
	local lugares: { Vector3 } = {}
	posicoes[d.quem] = lugares
	estrela(raiz.Position, d.raio, CIANO, 6)
	Vfx.onda(CFrame.new(raiz.Position - Vector3.new(0, 2.7, 0)), 1, d.raio * 1.3, 1, P.claro, 0.4)
	local viva = true
	local proximo = 0
	local function acabar()
		if viva then
			viva = false
			if posicoes[d.quem] == lugares then
				posicoes[d.quem] = nil
			end
			for i, o in orbes do
				o.fim()
				if lugares[i] then
					estalo(lugares[i], 1, CIANO)
				end
			end
		end
	end
	Vfx.enquanto(d.duracao, function(t)
		if not viva then
			return
		end
		if not raiz.Parent or (t > 0.3 and d.quem:GetAttribute("OrbesVez") ~= d.vez) then
			acabar()
			return
		end
		local k = suave(t / 0.45) * math.min(1, (d.duracao - t) / 0.25)
		for i, o in orbes do
			local a = t * d.giro + 2 * math.pi * i / d.quantos
			local onde = raiz.Position + Vector3.new(math.cos(a) * d.raio * k, math.sin(t * 2.6 + i * 1.6) * 0.9 + 0.3, math.sin(a) * d.raio * k)
			lugares[i] = onde
			o.mudar(onde, 2 * k, t + i)
		end
		if t > proximo then
			proximo = t + 0.13
			local i = math.random(1, d.quantos)
			local de, ate = lugares[i], lugares[i % d.quantos + 1]
			if de and ate then
				faiscar(de, ate, 0.13, if i % 2 == 0 then VIOLETA else CIANO)
			end
		end
	end, acabar)
end

function E.OrbeChoque(d)
	if not d.alvo.Parent then
		return
	end
	local onde: Vector3 = d.alvo:GetPivot().Position
	local de: Vector3?, menor = nil :: Vector3?, math.huge
	for _, p in posicoes[d.quem] or {} do
		if (p - onde).Magnitude < menor then
			de, menor = p, (p - onde).Magnitude
		end
	end
	if de then
		raio(de, onde, 0.36, CIANO, true, 0.12)
	end
	estalo(onde, 2, CIANO)
	Vfx.estouro(onde, 1.4, P, 4, false)
end

------------------------------------------------------------ nuvem de tempestade
-- O céu fecha: a tela perde a cor e escurece, e as nuvens correm para o centro.
local ALTURA = 36
local ceu = Instance.new("ColorCorrectionEffect")
ceu.Name = "TempestadeHazama"
ceu.Parent = Lighting
local tempestades = 0
local function escurecer(sim: boolean, tempo: number)
	animar(ceu, tempo, {
		Brightness = if sim then -0.13 else 0, Contrast = if sim then 0.16 else 0, Saturation = if sim then -0.72 else 0,
		TintColor = if sim then Color3.fromRGB(158, 166, 186) else Color3.new(1, 1, 1),
	})
end
local function lampejar(onde: Vector3, forca: number)
	local perto = math.clamp(1 - (workspace.CurrentCamera.CFrame.Position - onde).Magnitude / 220, 0, 1)
	if tempestades > 0 and perto > 0 then
		ceu.Brightness = -0.13 + forca * perto
		animar(ceu, 0.22, { Brightness = -0.13 })
	end
end

function E.Nuvem(d)
	gesto(d.autor, true)
	local centro: Vector3 = d.ponto + Vector3.new(0, ALTURA, 0)
	local perto = (workspace.CurrentCamera.CFrame.Position - d.ponto).Magnitude < 260
	if perto then
		tempestades += 1
		escurecer(true, d.fecha * 0.9)
	end
	type Gomo = { p: BasePart, a: number, r: number, y: number, tam: number, k: number }
	local gomos: { Gomo } = {}
	local n = 26
	for i = 1, n do
		local baixo = i <= 17
		local cor = if baixo then Color3.fromRGB(58, 62, 78) else Color3.fromRGB(96, 102, 122)
		local p = Vfx.forma("nuvem", cor)
		p.Material = Enum.Material.SmoothPlastic
		local r = d.raio * 1.08 * math.sqrt((i - 0.5) / n)
		if not baixo then
			r = d.raio * 0.8 * math.sqrt((i - 17) / 9)
		end
		gomos[i] = { p = p, a = i * 2.39996, r = r, y = if baixo then sorte:NextNumber(-1, 1.5) else sorte:NextNumber(4, 7), tam = sorte:NextNumber(17, 25), k = i }
	end
	local m = Vfx.medida("nuvem")
	local prop = Vector3.new(1, m.Y / m.X, m.Z / m.X)
	-- Chuva: riscos finos que caem na área inteira.
	local gotas: { { p: BasePart, a: number, r: number, f: number } } = {}
	for i = 1, 60 do
		gotas[i] = { p = F.peca(Enum.PartType.Block, Vector3.new(0.07, 3.4, 0.07), CFrame.new(centro), Color3.fromRGB(150, 176, 214), 0.45), a = sorte:NextNumber(0, 6.28), r = d.raio * math.sqrt(sorte:NextNumber(0, 1)), f = sorte:NextNumber(0, 1) }
	end
	local borda = Vfx.cortina(d.ponto, d.raio, 2, CIANO, 0.4)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), d.raio * 0.97, P.claro, d.fecha + d.duracao)
	local claro = Vfx.base(CFrame.new(centro))
	local lampejo = F.luz(claro, CIANO, 60, 0)
	local proximo = 0.3
	local total: number = d.fecha + d.duracao + 0.5
	Vfx.enquanto(total, function(t)
		local fecha = suave(t / d.fecha)
		local some = math.clamp((total - t) / 0.7, 0, 1)
		for _, x in gomos do
			-- Vêm de longe em espiral e param sobre a arena, girando devagar.
			local r = x.r + (1 - fecha) * 95
			local a = x.a + t * 0.16 + (1 - fecha) * 1.6
			local tam = x.tam * (0.55 + 0.45 * fecha) * math.max(0.02, some) * (1 + 0.03 * math.sin(t * 1.7 + x.k))
			x.p.Size = Vector3.new(tam, tam * prop.Y * 1.15, tam)
			x.p.CFrame = CFrame.new(centro + Vector3.new(math.cos(a) * r, x.y + (1 - fecha) * 14, math.sin(a) * r)) * CFrame.Angles(0, x.a * 3 + t * 0.1, 0)
		end
		for _, g in gotas do
			local q = (t * 2.3 + g.f) % 1
			g.p.CFrame = CFrame.new(d.ponto + Vector3.new(math.cos(g.a) * g.r, (1 - q) * (ALTURA - 3), math.sin(g.a) * g.r))
			g.p.Transparency = if fecha > 0.8 and some > 0.5 then 0.45 else 1
		end
		lampejo.Brightness *= 0.84
		if t > proximo and some > 0.5 then
			-- Relâmpagos por dentro acendem um gomo de cada vez.
			proximo = t + sorte:NextNumber(0.07, 0.2)
			local x = gomos[math.random(1, n)]
			local base = x.p.Color
			x.p.Color = Color3.fromRGB(196, 214, 255)
			task.delay(0.07, function()
				x.p.Color = base:Lerp(Color3.fromRGB(58, 62, 78), 0.6)
			end)
			lampejo.Brightness = 5
			claro.CFrame = CFrame.new(x.p.Position - Vector3.new(0, 4, 0))
			local de = x.p.Position - Vector3.new(0, 3, 0)
			faiscar(de, de + sacode(16) * Vector3.new(1, 0.15, 1), 0.3, if math.random() < 0.3 then VIOLETA else CIANO)
		end
	end, function()
		for _, x in gomos do
			x.p:Destroy()
		end
		for _, g in gotas do
			g.p:Destroy()
		end
		borda.sumir(0.4)
		claro:Destroy()
		if perto then
			tempestades -= 1
			if tempestades == 0 then
				escurecer(false, 1.2)
			end
		end
	end)
end

function E.RaioDaNuvem(d)
	local r: number = d.raio or 5
	local topo: Vector3 = d.ponto + Vector3.new(sorte:NextNumber(-6, 6), ALTURA - 3, sorte:NextNumber(-6, 6))
	raio(topo, d.ponto, 1.15, CIANO, true, 0.16)
	raio(topo, d.ponto, 0.45, FRIO, false, 0.22)
	Vfx.estouro(d.ponto + Vector3.new(0, 0.8, 0), r * 0.42, P, 5, false)
	Vfx.coroa(d.ponto, r * 0.36, r * 0.9, P, 0.35)
	Vfx.onda(CFrame.new(d.ponto), 1, r * 1.25, 1.1, P.claro, 0.3)
	rachaduras(d.ponto, r * 0.8, CIANO, 4, 0.8)
	F.clarao(d.ponto + Vector3.new(0, 3, 0), CIANO, 34, 0.18)
	lampejar(d.ponto, 0.2)
	tremer(d.ponto, 0.7)
end

-- O último raio: um tronco enorme no centro, com ramos até a borda.
function E.NuvemFim(d)
	local topo: Vector3 = d.ponto + Vector3.new(0, ALTURA - 2, 0)
	for i = 1, 10 do
		task.delay(i * 0.03, function()
			local a = i * 0.63
			raio(topo + Vector3.new(math.cos(a), 0, math.sin(a)) * d.raio * 0.9, topo, 0.5, VIOLETA, false, 0.1)
		end)
	end
	task.delay(0.33, function()
		for k = 1, 3 do
			raio(topo, d.ponto, 2.6 - k * 0.6, if k == 3 then FRIO else CIANO, true, 0.32)
		end
		local tronco = F.peca(Enum.PartType.Cylinder, Vector3.new(ALTURA, 5, 5), CFrame.new((topo + d.ponto) / 2) * CFrame.Angles(0, 0, math.pi / 2), FRIO, 0.15)
		animar(tronco, 0.4, { Size = Vector3.new(ALTURA, 0.1, 0.1) })
		Debris:AddItem(tronco, 0.42)
		Vfx.estouro(d.ponto + Vector3.new(0, 4, 0), d.raio * 0.36, P, 15, false)
		Vfx.coroa(d.ponto, d.raio * 0.3, 15, P, 0.7)
		Vfx.onda(CFrame.new(d.ponto), 3, d.raio * 1.2, 4, P.branco, 0.6)
		estrela(d.ponto + Vector3.new(0, 1, 0), d.raio * 0.8, CIANO, 12)
		rachaduras(d.ponto, d.raio * 0.65, CIANO, 12, 2.2)
		F.impactoNaTela(d.ponto, 1)
		lampejar(d.ponto, 0.6)
		tremer(d.ponto, 3)
	end)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

return {}
