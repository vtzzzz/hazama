--!strict
-- Visuais do kit de Trovão montado pelo Vitor em 30/12/2026: Fera do Trovão,
-- Nuvem de Tempestade, Arco Elétrico, Raio Perseguidor, Passos Relâmpago (usa o
-- efeito "Passo"), Lanças Elétricas, Anéis de Raio, Teia Elétrica e Ruptura.

local Debris = game:GetService("Debris")

local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local T = require(script.Parent:WaitForChild("EfeitosTrovao"))
local F = Efeitos.ferramentas
local peca, animar, tremer, som, sorte, rachaduras, circuloMagico = F.peca, F.animar, F.tremer, F.som, F.sorte, F.rachaduras, F.circuloMagico
local raio, estalo, gesto, meio, tamanhoDe = T.raio, T.estalo, T.gesto, T.meio, T.tamanhoDe

local P = Vfx.TROVAO
local FRIO = Color3.fromRGB(236, 250, 255)
local CIANO = Color3.fromRGB(120, 215, 255)
local VIOLETA = Color3.fromRGB(176, 130, 255)
local OURO = Color3.fromRGB(255, 236, 140)
local CORRENDO = Enum.ParticleOrientation.VelocityParallel

local E: { [string]: (any) -> () } = {}

local function desligar(pai: Instance)
	for _, o in pai:GetDescendants() do
		if o:IsA("ParticleEmitter") or o:IsA("Beam") then
			(o :: any).Enabled = false
		end
	end
end

local function sacode(q: number): Vector3
	return Vector3.new(sorte:NextNumber(-q, q), sorte:NextNumber(-q, q), sorte:NextNumber(-q, q))
end

-- Faíscas grudadas em alguma coisa: halo, raios soltos e pontos claros.
local function eletrizar(pai: Instance, tamanho: number, cor: Color3, taxa: number)
	Vfx.fluxo(pai, { tex = "raio", cor = cor, tam = { { 0, tamanho }, { 1, tamanho * 1.3 } }, vida = { 0.1, 0.18 }, brilho = 2.6, luz = 0.8, z = 0.4, preso = true }, taxa)
	Vfx.fluxo(pai, { tex = "brilho", cor = cor, tam = { { 0, tamanho * 1.3 }, { 1, tamanho } }, vida = { 0.16 }, alfa = { { 0, 0.5 }, { 1, 0.8 } }, brilho = 1.5, luz = 1, z = -0.4, preso = true }, 12)
	Vfx.fluxo(pai, { tex = "faisca", cor = ColorSequence.new(FRIO, cor), tam = { { 0, 0.25 }, { 1, 0 } }, vida = { 0.2, 0.5 }, brilho = 3, luz = 1, vel = { 3, 10 }, freio = 2, queda = Vector3.new(0, -14, 0) }, taxa * 0.8)
end

-- Corpo de lança: fino nas duas pontas, com o bico em -Z.
local function lanca(comprimento: number, largura: number, cor: Color3): Part
	local base = Vfx.base(CFrame.identity)
	local corpo = Vector3.new(0, 0, -comprimento * 0.22)
	for k, x in { { P.escuro, 2.2, 0.25, -0.2 }, { cor, 1.35, 0.05, 0.1 }, { FRIO, 0.5, 0, 0.4 } } do
		local l = largura * (x[2] :: number)
		local alfa = { { 0, x[3] :: number }, { 1, x[3] :: number } }
		Vfx.fita(base, CFrame.new(corpo), CFrame.new(0, 0, -comprimento * 0.5), { cor = x[1] :: Color3, larg = { l, 0 }, alfa = alfa, brilho = if k == 1 then 1 else 1.7, luz = if k == 1 then 0 else 0.25, z = x[4] :: number, lisa = k == 3, partes = 4 })
		Vfx.fita(base, CFrame.new(corpo), CFrame.new(0, 0, comprimento * 0.5), { cor = x[1] :: Color3, larg = { l * 0.55, 0 }, alfa = alfa, brilho = if k == 1 then 1 else 1.7, luz = if k == 1 then 0 else 0.25, z = x[4] :: number, corre = 4, partes = 4 })
	end
	-- Farpas atrás do bico.
	for _, lado in { -1, 1 } do
		Vfx.fita(base, CFrame.new(corpo), CFrame.new(lado * largura * 1.3, 0, 0), { cor = FRIO, larg = { largura * 0.5, 0 }, alfa = { { 0, 0 }, { 1, 0.2 } }, brilho = 2.4, luz = 0.6, lisa = true, partes = 2 })
	end
	eletrizar(base, largura * 2, cor, 7)
	return base
end

------------------------------------------------------------ fera do trovão
-- Garras nas mãos, asas nos calcanhares e arcos que pulam pelo corpo.
function E.Furia(d)
	gesto(d.autor, true)
	local personagem: Model = d.quem
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	if not raiz or not raiz:IsA("BasePart") then
		return
	end
	local pe: Vector3 = raiz.Position - Vector3.new(0, 2.8, 0)
	Vfx.implosao(raiz.Position, 4, P, 0.24)
	task.delay(0.26, function()
		raio(pe + Vector3.new(4, 48, -3), pe, 0.6, CIANO, true, 0.25)
		raio(pe + Vector3.new(-6, 44, 4), pe, 0.35, VIOLETA, true, 0.3)
		estalo(raiz.Position, 4.2, CIANO)
		Vfx.linguas(pe, 3.5, 7, P, 16, 0.5, 0.35)
		Vfx.arcos(raiz.Position, 6, FRIO, 5, 0.4)
		rachaduras(pe, 10, CIANO, 7, 1.4)
		F.onda(pe, 11, CIANO, 0.4)
		F.impactoNaTela(raiz.Position, 0.5)
		tremer(raiz.Position, 1.2)
		som(raiz.Position, 0.7, 1.4)
	end)
	local pele = Instance.new("Highlight")
	pele.FillColor = CIANO
	pele.FillTransparency = 0.8
	pele.OutlineColor = FRIO
	pele.OutlineTransparency = 0.1
	pele.DepthMode = Enum.HighlightDepthMode.Occluded
	pele.Parent = personagem

	local presas: { Attachment } = {}
	local membros: { BasePart } = {}
	local function vestir(nomes: { string }, desenhar: (a: Attachment) -> ())
		for _, nome in nomes do
			local parte = personagem:FindFirstChild(nome)
			if parte and parte:IsA("BasePart") then
				local a = Instance.new("Attachment")
				a.Position = Vector3.new(0, -parte.Size.Y * 0.4, 0)
				a.Parent = parte
				table.insert(presas, a)
				table.insert(membros, parte)
				desenhar(a)
				return
			end
		end
	end
	local pedacos: { Vfx.Viga } = {}
	for _, lado in { "Left", "Right" } do
		vestir({ lado .. "Hand", lado .. " Arm" }, function(a)
			eletrizar(a, 2.4, CIANO, 18)
			-- Três garras curvas saem do punho.
			local p, y = a.Parent :: BasePart, a.Position.Y
			for i = -1, 1 do
				for camada = 1, 2 do
					table.insert(pedacos, Vfx.fita(p, Vfx.rumo(Vector3.new(i * 0.34, y + 0.2, -0.25), Vector3.new(i * 0.4, -0.7, -0.8)), Vfx.rumo(Vector3.new(i * 0.6, y - 2.1, 0.1), Vector3.new(0, -0.5, 0.9)), { cor = if camada == 1 then P.medio else ColorSequence.new(FRIO, CIANO), larg = { if camada == 1 then 0.75 else 0.4, 0 }, alfa = if camada == 1 then { { 0, 0.4 }, { 1, 0.7 } } else { { 0, 0 }, { 1, 0.1 } }, curva = { 0.9, 0.7 }, brilho = 2.4, luz = 0.7, z = camada * 0.2, partes = 6 }))
				end
			end
		end)
		vestir({ lado .. "Foot", lado .. " Leg" }, function(a)
			eletrizar(a, 2.2, CIANO, 14)
			-- Duas asinhas de raio no calcanhar.
			local p, y = a.Parent :: BasePart, a.Position.Y
			local fora = if lado == "Left" then -1 else 1
			for i = 0, 2 do
				table.insert(pedacos, Vfx.fita(p, Vfx.rumo(Vector3.new(fora * 0.35, y + 0.2, 0.3), Vector3.new(fora * 0.4, 0.2, 1)), Vfx.rumo(Vector3.new(fora * (0.9 + i * 0.1), y + 0.4 + i * 0.75, 2.3 - i * 0.35), Vector3.new(0, 1, 0.5)), { cor = ColorSequence.new(FRIO, P.medio), larg = { 0.6, 0 }, alfa = { { 0, 0 }, { 1, 0.4 } }, curva = { 0.8, 0.6 }, brilho = 2.4, luz = 0.7, partes = 6 }))
			end
		end)
	end
	local cabeca = personagem:FindFirstChild("Head")
	if cabeca and cabeca:IsA("BasePart") then
		-- Orelhas e juba de raio: a "fera".
		for i = -2, 2 do
			table.insert(pedacos, Vfx.fita(cabeca, Vfx.rumo(Vector3.new(i * 0.25, 0.45, 0.1), Vector3.new(i * 0.3, 1, 0.2)), Vfx.rumo(Vector3.new(i * 0.62, 1.7 + (if math.abs(i) == 1 then 0.5 else 0), 1), Vector3.new(i * 0.2, 0.5, 1)), { cor = ColorSequence.new(FRIO, CIANO), larg = { 0.5, 0 }, alfa = { { 0, 0 }, { 1, 0.3 } }, curva = { 0.8, 0.5 }, brilho = 2.4, luz = 0.7, partes = 6 }))
		end
	end
	local brilho = F.luz(raiz, CIANO, 18, 2)
	local proximo = 0
	local aceso = true
	local function largar()
		if not aceso then
			return
		end
		aceso = false
		pele:Destroy()
		brilho:Destroy()
		for _, x in pedacos do
			x.viga:Destroy()
			x.a:Destroy()
			x.b:Destroy()
		end
		for _, a in presas do
			desligar(a)
			Debris:AddItem(a, 0.6)
		end
		if raiz.Parent then
			estalo(raiz.Position, 2.4, CIANO)
		end
	end
	Vfx.enquanto(d.duracao, function(t)
		if not personagem.Parent or (t > 0.5 and not personagem:GetAttribute("FuriaAtiva")) then
			largar()
			return
		end
		pele.FillTransparency = 0.8 + math.sin(t * 24) * 0.08
		if t > proximo and #membros > 1 then
			proximo = t + 0.14
			local i = sorte:NextInteger(1, #membros)
			raio(membros[i].Position, membros[i % #membros + 1].Position, 0.13, if i % 2 == 0 then FRIO else CIANO, false, 0.08)
			if math.random() < 0.3 then
				raio(raiz.Position, raiz.Position + Vector3.new(sorte:NextNumber(-4, 4), -2.8, sorte:NextNumber(-4, 4)), 0.12, CIANO, true, 0.1)
			end
		end
	end, largar)
end

------------------------------------------------------------ nuvem de tempestade
------------------------------------------------------------ arco elétrico
function E.Flecha(d)
	local forca: number = d.forca
	local de: Vector3 = gesto(d.autor, forca > 0.5) or d.origem
	local grande = 1 + forca * 0.8
	local rumo: Vector3 = d.direcoes[math.ceil(#d.direcoes / 2)]
	-- O arco: duas curvas com a corda que volta tremendo depois do tiro.
	local arco = Vfx.base(CFrame.lookAlong(d.origem + rumo * 1.4, rumo))
	local altura = 3.4 * grande
	local corda: { Vfx.Viga } = {}
	for _, lado in { -1, 1 } do
		for k, x in { { P.medio, 1.3, 0.35 }, { FRIO, 0.5, 0 } } do
			Vfx.fita(arco, Vfx.rumo(Vector3.new(0, 0, -0.7), Vector3.new(0, lado, 0.05)), Vfx.rumo(Vector3.new(0, lado * altura, 1.5), Vector3.new(0, lado * 0.5, -0.85)), { cor = x[1] :: Color3, larg = { (x[2] :: number) * grande * 0.7, 0.1 }, alfa = { { 0, x[3] :: number }, { 1, x[3] :: number } }, curva = { altura * 0.5, altura * 0.45 }, brilho = 1.8, luz = 0.3, z = k * 0.2, corre = 3 })
		end
		table.insert(corda, Vfx.fita(arco, CFrame.new(0, lado * altura, 1.5), CFrame.new(0, 0, 3), { cor = CIANO, larg = { 0.14, 0.14 }, alfa = { { 0, 0 }, { 1, 0 } }, brilho = 2.6, luz = 0.8, lisa = true, partes = 2 }))
	end
	eletrizar(arco, 2 * grande, CIANO, 10)
	Vfx.enquanto(0.36, function(t)
		local volta = 1.5 + 1.5 * math.exp(-t * 22) * math.cos(t * 60)
		for _, x in corda do
			x.b.Position = Vector3.new(0, 0, volta)
		end
	end, function()
		desligar(arco)
		Debris:AddItem(arco, 0.4)
	end)
	Vfx.riscos(d.origem + rumo * 3, 2.4 * grande, CIANO, 10, P)
	Vfx.camada(d.origem + rumo * 2, { tex = "anel", cor = CIANO, tam = { { 0, 2 }, { 1, 9 * grande } }, vida = { 0.26 }, alfa = { { 0, 0 }, { 1, 1 } }, brilho = 2.4, luz = 0.7 })

	for i, direcao: Vector3 in d.direcoes do
		local flecha = lanca(11 * grande, 1 * grande, if i % 2 == 0 then CIANO else P.medio)
		-- Hélice que gira em volta da flecha.
		for k = 1, 2 do
			local s = if k == 1 then 1 else -1
			Vfx.fita(flecha, Vfx.rumo(Vector3.new(0, s * 0.3, -3 * grande), Vector3.new(s, 0, 0.6)), Vfx.rumo(Vector3.new(0, -s * 1.2, 5 * grande), Vector3.new(-s * 0.5, 0, 1)), { cor = VIOLETA, larg = { 0.5, 0 }, alfa = { { 0, 0.2 }, { 1, 1 } }, curva = { 3 * grande, 3 * grande }, brilho = 2.2, luz = 0.7 })
		end
		Vfx.fluxo(flecha, { tex = "risco", cor = P.claro, tam = { { 0, 5 }, { 1, 0 } }, vida = { 0.14, 0.26 }, brilho = 2.8, luz = 0.8, vel = { 10, 30 }, rumo = Enum.NormalId.Back, abre = Vector2.new(16, 16), espreme = { { 0, 2 }, { 1, 2.5 } }, modo = CORRENDO, rot = { 0 } }, 60)
		F.luz(flecha, CIANO, 20, 3)
		local total: number = d.distancias[i]
		local marca = 8
		Vfx.enquanto(total / d.velocidade, function(t)
			local andou = d.velocidade * t
			local onde = (if i == math.ceil(#d.direcoes / 2) then de:Lerp(d.origem, math.min(1, t * 8)) else d.origem) + direcao * andou
			flecha.CFrame = CFrame.lookAlong(onde, direcao) * CFrame.Angles(0, 0, t * 22)
			if andou > marca then
				marca += 14
				-- Argolas de ar rompido ao longo do caminho.
				Vfx.camada(onde, { tex = "anel", cor = CIANO, tam = { { 0, 1.5 }, { 1, 6 * grande } }, vida = { 0.24 }, alfa = { { 0, 0.2 }, { 1, 1 } }, brilho = 2, luz = 0.7 })
			end
		end, function()
			desligar(flecha)
			Debris:AddItem(flecha, 0.5)
			local fim: Vector3 = d.origem + direcao * total
			estalo(fim, 2.4 * grande, CIANO)
			tremer(fim, 0.4 + forca * 0.5)
		end)
	end
	tremer(d.origem, 0.3 + forca * 0.6)
	som(d.origem, 0.35 + forca * 0.3, 2.2 - forca * 0.7)
end

------------------------------------------------------------ raio perseguidor
local perseguindo: { [number]: () -> () } = {}
function E.Perseguidor(d)
	local onde: Vector3 = gesto(d.autor, true) or d.origem
	local direcao: Vector3 = d.direcao
	local bola = peca(Enum.PartType.Ball, Vector3.one * 1.1, CFrame.new(onde), FRIO, 0)
	eletrizar(bola, 4.6, P.medio, 26)
	Vfx.fluxo(bola, { tex = "meia", cor = CIANO, tam = { { 0, 3 }, { 1, 3.8 } }, vida = { 0.2 }, brilho = 2.4, luz = 0.6, giro = { 800, 1200 }, z = 0.5, preso = true }, 12)
	Vfx.fluxo(bola, { tex = "chama", cor = ColorSequence.new(CIANO, P.escuro), tam = { { 0, 2.6 }, { 1, 0.6 } }, vida = { 0.3, 0.5 }, alfa = { { 0, 0.15 }, { 1, 1 } }, brilho = 2, luz = 0.5, vel = { 0.5, 2 }, z = -0.6 }, 34)
	F.luz(bola, CIANO, 20, 3)
	-- Cauda em fita: guarda por onde passou.
	local cauda = Vfx.base(CFrame.identity)
	local rastro: { Vector3 } = {}
	local pedacos: { Vfx.Viga } = {}
	for i = 1, 7 do
		pedacos[i] = Vfx.fita(cauda, CFrame.new(onde), CFrame.new(onde), { cor = CIANO:Lerp(VIOLETA, i / 7), larg = { 1.3 * (1 - (i - 1) / 7), 1.3 * (1 - i / 7) }, alfa = { { 0, (i - 1) / 9 }, { 1, i / 9 } }, brilho = 2.4, luz = 0.7, partes = 2, corre = 3 })
	end
	local vivo = true
	local function acabar()
		if vivo then
			vivo = false
			perseguindo[d.id] = nil
			bola.Transparency = 1
			desligar(bola)
			Debris:AddItem(bola, 0.6)
			cauda:Destroy()
		end
	end
	perseguindo[d.id] = acabar
	local proximo = 0
	Vfx.enquanto(d.vida + 0.3, function(t, dt)
		if not vivo then
			return
		end
		local alvo = meio(d.quem)
		if alvo and (alvo - onde).Magnitude > 0.1 then
			direcao = direcao:Lerp((alvo - onde).Unit, math.min(1, d.curva * dt)).Unit
		end
		onde += direcao * d.velocidade * dt
		bola.CFrame = CFrame.new(onde)
		table.insert(rastro, 1, onde)
		rastro[40] = nil :: any
		for i, x in pedacos do
			local a, b = rastro[math.min(#rastro, (i - 1) * 2 + 1)], rastro[math.min(#rastro, i * 2 + 1)]
			x.a.Position, x.b.Position = a + sacode(0.18 * (i - 1) / 2), b + sacode(0.18 * i / 2)
		end
		if t > proximo then
			proximo = t + 0.1
			raio(onde, onde + sacode(3.4), 0.13, FRIO, false, 0.08)
		end
	end, acabar)
	som(onde, 0.3, 2)
end

-- Gaiolinha de arcos em volta de quem ficou paralisado.
local function paralisado(modelo: Model, tempo: number, cor: Color3)
	local r = tamanhoDe(modelo)
	local proximo = 0
	Vfx.enquanto(tempo, function(t)
		local onde = meio(modelo)
		if onde and t > proximo then
			proximo = t + 0.09
			local a, b = sorte:NextNumber(0, 6.28), sorte:NextNumber(0, 6.28)
			raio(onde + Vector3.new(math.cos(a) * r, sorte:NextNumber(-r, r), math.sin(a) * r), onde + Vector3.new(math.cos(b) * r, sorte:NextNumber(-r, r), math.sin(b) * r), 0.14, cor, false, 0.1)
			Vfx.camada(onde + sacode(r * 0.6), { tex = "raio", cor = cor, tam = { { 0, r * 1.3 }, { 1, r * 1.6 } }, vida = { 0.16 }, brilho = 2.4, luz = 0.8, z = 0.6 })
		end
	end)
end

function E.PerseguidorFim(d)
	local acabar = perseguindo[d.id]
	if acabar then
		acabar()
	end
	estalo(d.ponto, 5, if d.quem then VIOLETA else CIANO)
	if d.quem then
		Vfx.arcos(d.ponto, 4.5, CIANO, 4, 0.35)
		paralisado(d.quem, math.max(0.5, d.tempo), VIOLETA)
		tremer(d.ponto, 0.6)
		som(d.ponto, 0.4, 1.6)
	end
end

------------------------------------------------------------ lanças elétricas
------------------------------------------------------------ anéis de raio
function E.Aneis(d)
	gesto(d.autor, true)
	local modelo: Model = d.quem
	local onde = meio(modelo)
	if not onde then
		return
	end
	local r = tamanhoDe(modelo)
	local aros = { Vfx.aro(VIOLETA, FRIO), Vfx.aro(CIANO, FRIO), Vfx.aro(VIOLETA, FRIO) }
	for _, x in aros do
		eletrizar(x.base, r * 1.6, VIOLETA, 8)
	end
	circuloMagico(CFrame.new(onde - Vector3.new(0, if modelo:GetAttribute("Chefe") then 4.4 else 2.8, 0)), r * 1.8, VIOLETA, d.duracao)
	Vfx.implosao(onde, r * 1.4, Vfx.VIOLETA, 0.22)
	local proximo = 0
	Vfx.enquanto(d.duracao, function(t)
		local agora = meio(modelo)
		if not agora then
			return
		end
		onde = agora
		-- Chegam largos, apertam de uma vez e vão espremendo até o fim.
		local entra = 1 - (1 - math.min(1, t / 0.24)) ^ 3
		local aperto = r * (4.2 - 3 * entra) * (1 - 0.28 * t / d.duracao)
		for i, x in aros do
			local y = (i - 2) * r * 0.72
			local tomba = math.sin(t * 4 + i * 2) * 0.16 + (1 - entra) * (i - 2) * 0.9
			x.base.CFrame = CFrame.new(agora + Vector3.new(0, y + (1 - entra) * 5, 0)) * CFrame.Angles(tomba, t * (if i == 2 then -7 else 6), tomba * 0.7)
			x.mudar(aperto * (if i == 2 then 1.12 else 0.96), r * 0.32)
		end
		if t > proximo and t > 0.2 then
			proximo = t + 0.1
			-- Raios ligam um anel ao outro por cima do corpo.
			local a = sorte:NextNumber(0, 6.28)
			local lado = Vector3.new(math.cos(a), 0, math.sin(a)) * aperto
			raio(agora + lado + Vector3.new(0, r * 0.72, 0), agora + lado - Vector3.new(0, r * 0.72, 0), 0.16, if math.random() < 0.5 then VIOLETA else FRIO, false, 0.1)
		end
	end, function()
		for _, x in aros do
			desligar(x.base)
			Debris:AddItem(x.base, 0.3)
		end
		estalo(onde, r * 2, VIOLETA)
		for i = 1, 5 do
			local a = i * 1.257
			raio(onde, onde + Vector3.new(math.cos(a), sorte:NextNumber(-0.2, 0.6), math.sin(a)) * r * 2.6, 0.26, VIOLETA, true, 0.16)
		end
		Vfx.arcos(onde, r * 2, VIOLETA, 5, 0.35)
		tremer(onde, 0.6)
		som(onde, 0.4, 1.8)
	end)
	tremer(onde, 0.4)
	som(onde, 0.4, 2.2)
end

function E.AneisVazios(d)
	gesto(d.autor, true)
	local x = Vfx.aro(VIOLETA, FRIO)
	x.base.CFrame = CFrame.new(d.ponto)
	Vfx.enquanto(0.3, function(t)
		x.mudar(4 * (1 - t / 0.3) + 0.1, 0.6)
	end, function()
		x.base:Destroy()
		estalo(d.ponto, 1.6, VIOLETA)
	end)
end

------------------------------------------------------------ teia elétrica
function E.Teia(d)
	gesto(d.autor, true)
	local RAIOS, VOLTAS = 12, 4
	local base = Vfx.base(CFrame.new(d.ponto))
	type Fio = { v: Vfx.Viga, i: number, k: number, volta: boolean }
	local fios: { Fio } = {}
	local function fio(i: number, k: number, volta: boolean)
		local grosso = if volta then 0.34 else 0.5
		table.insert(fios, { i = i, k = k, volta = volta, v = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = if volta then VIOLETA else CIANO, larg = { grosso * 2, grosso * 2 }, alfa = { { 0, 0.45 }, { 1, 0.45 } }, brilho = 1.5, luz = 0.3, partes = 2, corre = 5 }) })
		table.insert(fios, { i = i, k = k, volta = volta, v = Vfx.fita(base, CFrame.identity, CFrame.identity, { cor = FRIO, larg = { grosso * 0.4, grosso * 0.4 }, alfa = { { 0, 0 }, { 1, 0 } }, brilho = 2.6, luz = 0.7, z = 0.2, lisa = true, partes = 2 }) })
	end
	for i = 1, RAIOS do
		for k = 1, VOLTAS do
			fio(i, k, false)
			fio(i, k, true)
		end
	end
	local borda = F.anel(d.ponto, d.raio, VIOLETA, 0.3)
	local alto = 17
	local total = d.cai + d.duracao
	local treme: { [number]: Vector3 } = {}
	local proximo = 0
	local caiu = false
	Vfx.enquanto(total, function(t)
		if t > proximo then
			proximo = t + 0.05
			for i = 0, RAIOS * (VOLTAS + 1) do
				treme[i] = sacode(0.24)
			end
		end
		local k = math.min(1, t / d.cai)
		local abre = 0.18 + 0.82 * (1 - (1 - k) ^ 2)
		local desce = alto * (1 - k * k)
		-- Um nó da teia. O centro fica erguido, como rede jogada em cima de alguém.
		local function no(i: number, volta: number): Vector3
			local a = 2 * math.pi * (i % RAIOS) / RAIOS
			local r = d.raio * volta / VOLTAS * abre
			local solta = (1 - k) * math.sin(t * 20 + volta) * 1.2
			return Vector3.new(math.cos(a) * r, 0.35 + desce + (1 - volta / VOLTAS) * 1.5 - (1 - k) * volta * 1.1 + solta, math.sin(a) * r) + (treme[(i % RAIOS) * (VOLTAS + 1) + volta] or Vector3.zero)
		end
		local some = math.clamp((total - t) / 0.25, 0, 1)
		for n, x in fios do
			local a: Vector3, b: Vector3
			if x.volta then
				a, b = no(x.i, x.k), (no(x.i + 1, x.k))
			else
				a, b = no(x.i, x.k - 1), (no(x.i, x.k))
			end
			x.v.a.Position, x.v.b.Position = a, b
			if some < 1 then
				local l = (if n % 2 == 1 then 0.8 else 0.16) * some
				x.v.viga.Width0, x.v.viga.Width1 = l, l
			end
		end
		if k >= 1 and not caiu then
			caiu = true
			Vfx.anelNoChao(d.ponto, d.raio, VIOLETA, 0.4)
			estalo(d.ponto + Vector3.new(0, 1.5, 0), 3.4, VIOLETA)
			Vfx.linguas(d.ponto, d.raio * 0.85, 4, Vfx.VIOLETA, 16, 0.45, 0.5)
			rachaduras(d.ponto, d.raio * 0.9, VIOLETA, 7, 1.2)
			tremer(d.ponto, 0.9)
			som(d.ponto, 0.5, 1.5)
		end
	end, function()
		base:Destroy()
		F.apagar(borda, 0.25)
	end)
end

function E.TeiaPrende(d)
	for i, modelo: Model in d.quem do
		paralisado(modelo, d.duracao, if i % 2 == 0 then VIOLETA else CIANO)
		local onde = meio(modelo)
		if onde then
			raio(d.ponto + Vector3.new(0, 1.5, 0), onde, 0.35, CIANO, true, 0.25)
		end
	end
end

------------------------------------------------------------ ruptura do trovão
function E.Ruptura(d)
	gesto(d.autor, true)
	F.tingir(d.ponto, Color3.fromRGB(160, 168, 210), 0.3, d.espera, 0.9)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.3, 0)), d.raio, OURO, d.espera)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 40, 0)), d.raio * 1.2, CIANO, d.espera)
	-- As fendas se anunciam como fios finos antes do golpe.
	for _, pontos: { Vector3 } in d.fendas do
		for i = 1, #pontos - 1 do
			local meioDoFio = (pontos[i] + pontos[i + 1]) / 2 + Vector3.new(0, 0.18, 0)
			local v = pontos[i + 1] - pontos[i]
			local p = peca(Enum.PartType.Block, Vector3.new(0.16, 0.08, v.Magnitude), CFrame.lookAlong(meioDoFio, v), OURO, 1)
			task.delay(d.espera * 0.5 * i / #pontos, animar, p, 0.15, { Transparency = 0.3 })
			Debris:AddItem(p, d.espera)
		end
	end
	task.delay(d.espera - 0.24, Vfx.implosao, d.ponto + Vector3.new(0, 3, 0), d.raio * 0.7, Vfx.JUIZO, 0.24)
	task.delay(d.espera, function()
		-- O golpe.
		local alto: Vector3 = d.ponto + Vector3.new(0, 62, 0)
		local eixo = Vfx.base(CFrame.new(d.ponto))
		for i, x in { { P.medio, 1.3, 0.45, -1 }, { OURO, 0.7, 0.2, 0 }, { FRIO, 0.35, 0, 0.6 } } do
			local l, alfa = d.raio * (x[2] :: number), x[3] :: number
			local f = Vfx.fita(eixo, CFrame.new(0, -0.5, 0), CFrame.new(0, 62, 0), { cor = x[1] :: Color3, larg = { l, l * 1.2 }, alfa = { { 0, alfa }, { 0.8, alfa }, { 1, 1 } }, brilho = 2.4, luz = 0.7, z = x[4] :: number, corre = -9 })
			animar(f.viga, 0.3 + i * 0.05, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
		Debris:AddItem(eixo, 0.5)
		for i = 1, 3 do
			raio(alto + sacode(9), d.ponto, 1.3, if i == 2 then OURO else CIANO, true, 0.35)
		end
		Vfx.golpe(d.ponto + Vector3.new(0, 3, 0), d.raio * 0.6, Vfx.JUIZO, { raios = true, fumaca = true })
		Vfx.linguas(d.ponto, d.raio * 0.5, 14, Vfx.JUIZO, 14, 0.6, 0.8)
		F.onda(d.ponto, d.raio * 1.8, OURO, 0.45)
		F.pedras(d.ponto, 16, 36)
		F.impactoNaTela(d.ponto, 1)
		tremer(d.ponto, 2.4)
		som(d.ponto, 1, 0.8)

		-- O chão abre do centro para fora.
		for n, pontos: { Vector3 } in d.fendas do
			for i = 1, #pontos - 1 do
				task.delay(0.045 * (i - 1), function()
					local a, b = pontos[i], pontos[i + 1]
					local v = b - a
					local largo = d.largura * (1.15 - i * 0.14)
					local onde = CFrame.lookAlong((a + b) / 2 + Vector3.new(0, 0.1, 0), v)
					-- Buraco preto, beira acesa e o raio correndo lá dentro.
					local fundo = peca(Enum.PartType.Block, Vector3.new(largo * 1.5, 0.1, v.Magnitude * 1.06), onde, Color3.fromRGB(8, 8, 18), 0)
					fundo.Material = Enum.Material.Slate
					local luzDaFenda = Vfx.base(CFrame.identity)
					local sobe = Vector3.new(0, 0.32, 0)
					for k, x in { { P.medio, 2.1, 0.45 }, { CIANO, 1, 0.1 }, { FRIO, 0.35, 0 } } do
						local l = largo * (x[2] :: number)
						Vfx.fita(luzDaFenda, CFrame.new(a + sobe * k), CFrame.new(b + sobe * k), { cor = x[1] :: Color3, larg = { l, if i == #pontos - 1 then 0 else l }, alfa = { { 0, x[3] :: number }, { 1, x[3] :: number } }, brilho = 2.3, luz = 0.6, partes = 3, corre = 3 })
					end
					local meioDaFenda = Instance.new("Attachment")
					meioDaFenda.Position = (a + b) / 2 + Vector3.new(0, 0.4, 0)
					meioDaFenda.Parent = luzDaFenda
					Vfx.fluxo(meioDaFenda, { tex = "faisca", cor = ColorSequence.new(FRIO, CIANO), tam = { { 0, 0.4 }, { 1, 0 } }, vida = { 0.4, 0.8 }, brilho = 3.4, luz = 1, vel = { 6, 14 }, abre = Vector2.new(25, 25), queda = Vector3.new(0, -9, 0) }, 7)
					Vfx.fluxo(meioDaFenda, { tex = "raio", cor = if n % 2 == 0 then CIANO else OURO, tam = { { 0, 3 }, { 1, 4 } }, vida = { 0.14, 0.22 }, brilho = 2.4, luz = 0.8, z = 0.5 }, 4)
					Vfx.linguas((a + b) / 2, 0.5, 7 - i * 0.7, P, 3, 0.5, 0.2)
					-- Placas do chão que levantam dos dois lados.
					local placas: { Part } = {}
					for lado = -1, 1, 2 do
						local alturaDaPlaca = sorte:NextNumber(1.2, 2.8)
						local fim = onde * CFrame.new(lado * largo * 1.05, alturaDaPlaca * 0.2, sorte:NextNumber(-1, 1)) * CFrame.Angles(sorte:NextNumber(-0.2, 0.2), sorte:NextNumber(-0.3, 0.3), lado * -sorte:NextNumber(0.3, 0.6))
						local placa = peca(Enum.PartType.Block, Vector3.new(sorte:NextNumber(1, 1.7), alturaDaPlaca, v.Magnitude * sorte:NextNumber(0.4, 0.62)), fim - Vector3.new(0, 3, 0), Color3.fromRGB(78, 80, 92), 0)
						placa.Material = Enum.Material.Slate
						animar(placa, 0.16, { CFrame = fim }, Enum.EasingStyle.Back)
						table.insert(placas, placa)
					end
					task.delay(d.duracao, function()
						desligar(luzDaFenda)
						Debris:AddItem(luzDaFenda, 0.9)
						F.apagar({ fundo }, 0.7)
						for _, placa in placas do
							animar(placa, 0.5, { CFrame = placa.CFrame - Vector3.new(0, 3, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
							Debris:AddItem(placa, 0.55)
						end
					end)
				end)
			end
		end
		-- De vez em quando um raio sobe por uma das fendas.
		local proximo = 0.4
		Vfx.enquanto(d.duracao, function(t)
			if t > proximo then
				proximo = t + sorte:NextNumber(0.2, 0.45)
				local pontos = d.fendas[sorte:NextInteger(1, #d.fendas)]
				local i = sorte:NextInteger(2, #pontos - 1)
				raio(pontos[i], pontos[i + 1] + Vector3.new(0, sorte:NextNumber(1, 5), 0), 0.24, CIANO, true, 0.12)
			end
		end)
	end)
end

function E.Tropeco(d)
	estalo(d.ponto + Vector3.new(0, 1, 0), 3, CIANO)
	Vfx.linguas(d.ponto, 1.4, 6.5, P, 9, 0.45, 0.35)
	for i = 1, 3 do
		raio(d.ponto, d.ponto + Vector3.new(math.cos(i * 2.1) * 3, 6, math.sin(i * 2.1) * 3), 0.22, CIANO, false, 0.14)
	end
	Vfx.camada(d.ponto, { tex = "fumaca", cor = P.fumaca, tam = { { 0, 2 }, { 1, 5 } }, vida = { 0.5, 0.9 }, alfa = { { 0, 0.4 }, { 1, 1 } }, n = 6, cena = 0.6, vel = { 6, 14 }, freio = 4 })
	paralisado(d.quem, 1, CIANO)
	tremer(d.ponto, 0.6)
	som(d.ponto, 0.4, 1.3)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

return {}
