--!strict
-- Tenryū, o Dragão Primordial. Fora da luta, voa em volta do mundo. Quem toca a
-- pérola do Altar o chama. O servidor move só a cabeça; o corpo segue o rastro
-- dela, aqui (para acertar golpes) e em AnimarTenryu (para desenhar).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Combate = require(script.Parent.Combate)
local Chefe = require(script.Parent.Chefe)
local C = Config.Tenryu

local dragao = workspace:WaitForChild("Tenryu") :: Model

local function caminho(a: number): Vector3
	return Vector3.new(62 * math.cos(a), 74 + 9 * math.sin(2 * a) + 3 * math.sin(5 * a), -20 + 62 * math.sin(a))
end

local function caixa(nome: string, tamanho: Vector3, pai: Instance): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tamanho
	p.CFrame = CFrame.lookAt(caminho(0), caminho(0.01))
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = pai
	return p
end
caixa("HumanoidRootPart", Vector3.new(8, 7, 13), dragao)
-- Doze caixas invisíveis ao longo do corpo recebem os golpes.
local ENTRE = 11
local corpo: { Part } = {}
local alvos = Instance.new("Model")
alvos.Name = "Alvos"
alvos.Parent = dragao
for i = 1, 12 do
	corpo[i] = caixa("Alvo", Vector3.new(6.5, 6.5, 11), alvos)
end

local B = Chefe.novo("Tenryu", C)
local modelo, raiz, sorteio = B.modelo, B.raiz, B.sorteio
local efeito, avisar, acao, plano, chao = B.efeito, B.avisar, B.acao, B.plano, B.chao
local escolherAlvo, interrompido, ferirPerto = B.escolherAlvo, B.interrompido, B.ferirPerto

------------------------------------------------------------ voo
local rastro: { Vector3 } = {}
local passeando = false
local angulo = 0
-- Cada voo novo cancela o anterior.
local vezDoVoo = 0

local function semear()
	rastro = {}
	for i = 0, 170 do
		rastro[i + 1] = raiz.Position - raiz.CFrame.LookVector * i
	end
end

local function atualizarCorpo()
	local cabeca = raiz.Position
	if (cabeca - rastro[1]).Magnitude > 1 then
		table.insert(rastro, 1, cabeca)
		rastro[171] = nil :: any
	end
	local falta, antes = ENTRE, cabeca
	local i = 1
	for _, ponto in rastro do
		local trecho = antes - ponto
		falta -= trecho.Magnitude
		if falta <= 0 and i <= #corpo and trecho.Magnitude > 0.05 then
			corpo[i].CFrame = CFrame.lookAlong(ponto, trecho)
			i += 1
			falta = ENTRE
		end
		antes = ponto
	end
end

-- Curva suave: sai na direção em que a cabeça olha e chega na direção "saida".
local function voar(ate: Vector3, tempo: number, saida: Vector3?, sempre: boolean?, passo: ((onde: Vector3) -> ())?): boolean
	vezDoVoo += 1
	local minha = vezDoVoo
	local de = raiz.Position
	local distancia = (ate - de).Magnitude
	if distancia < 0.5 then
		return true
	end
	local chega = if saida then saida.Unit else (ate - de).Unit
	local a = de + raiz.CFrame.LookVector * distancia * 0.38
	local b = ate - chega * distancia * 0.38
	local k = 0
	while k < 1 do
		local dt = RunService.Heartbeat:Wait()
		if minha ~= vezDoVoo or (not sempre and interrompido()) then
			return false
		end
		k = math.min(1, k + dt / tempo * (if sempre then 1 else B.lentidao()))
		local u = 1 - k
		local onde = de * (u ^ 3) + a * (3 * u * u * k) + b * (3 * u * k * k) + ate * (k ^ 3)
		local rumo = (a - de) * (u * u) + (b - a) * (2 * u * k) + (ate - b) * (k * k)
		raiz.CFrame = CFrame.lookAlong(onde, if rumo.Magnitude > 0.01 then rumo.Unit else raiz.CFrame.LookVector)
		if passo then
			passo(onde)
		end
	end
	return true
end

local function virar(para: Vector3, tempo: number)
	local de = raiz.CFrame
	local rumo = para - de.Position
	if rumo.Magnitude < 1 then
		return
	end
	local ate = CFrame.lookAlong(de.Position, rumo.Unit)
	local t = 0
	while t < tempo and not interrompido() do
		t += RunService.Heartbeat:Wait() * B.lentidao()
		raiz.CFrame = de:Lerp(ate, math.min(1, t / tempo) ^ 0.7)
	end
end

local function naBorda(a: number, r: number, y: number): Vector3
	return C.centro + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
end

-- Voa em círculo em volta da arena enquanto outra coisa acontece embaixo.
local function rondar(r: number, y: number)
	task.spawn(function()
		local fora = plano(raiz.Position - C.centro)
		local a = math.atan2(fora.Z, fora.X) + 0.5
		if not voar(naBorda(a, r, y), 0.9, Vector3.new(-math.sin(a), 0, math.cos(a))) then
			return
		end
		vezDoVoo += 1
		local minha = vezDoVoo
		while minha == vezDoVoo and not interrompido() do
			a += RunService.Heartbeat:Wait() * 46 / r * B.lentidao()
			raiz.CFrame = CFrame.lookAlong(naBorda(a, r, y + math.sin(a * 3) * 2), Vector3.new(-math.sin(a), math.cos(a * 3) * 0.12, math.cos(a)))
		end
	end)
end

local function pairar(tempo: number)
	acao("Voando")
	local fora = plano(raiz.Position - C.centro)
	local a = (if fora.Magnitude > 4 then math.atan2(fora.Z, fora.X) else 0) + sorteio:NextNumber(1.2, 2.4) * (if sorteio:NextNumber() < 0.5 then 1 else -1)
	local ate = naBorda(a, 38, C.altura)
	voar(ate, 1.1 + tempo * 0.4, (C.centro + Vector3.new(0, C.altura * 0.5, 0) - ate))
	local alvo = escolherAlvo()
	if alvo then
		virar(alvo:GetPivot().Position, 0.35)
	end
end

------------------------------------------------------------ ataques
-- Desce a cabeça até o chão: a hora de bater.
local function descansar(tempo: number)
	local frente = plano(C.centro - raiz.Position)
	local rumo = if frente.Magnitude > 1 then frente.Unit else Vector3.zAxis
	acao("Descendo")
	local onde = C.centro - rumo * 15 + Vector3.new(0, 5, 0)
	voar(onde, 1, rumo - Vector3.new(0, 0.12, 0))
	if interrompido() then
		return
	end
	acao("Cansado")
	efeito("DragaoPousa", { ponto = chao(onde) })
	avisar("Tenryū baixou a cabeça. Ataque!", 1.8)
	modelo:SetAttribute("ExpostoAte", os.clock() + tempo)
	local t = 0
	while t < tempo and not interrompido() do
		t += task.wait(0.1)
	end
	if not interrompido() then
		efeito("DragaoSobe", { ponto = chao(raiz.Position) })
	end
end

-- Jato de fogo que varre a arena de um lado ao outro.
local function sopro()
	local s = C.sopro
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	local direcao = plano(alvo:GetPivot().Position - raiz.Position)
	direcao = if direcao.Magnitude > 1 then direcao.Unit else Vector3.zAxis
	local lado = if sorteio:NextNumber() < 0.5 then 1 else -1
	local meia = math.rad(s.angulo) / 2
	acao("Inspirar")
	efeito("AvisoLeque", { origem = chao(raiz.Position), direcao = direcao, alcance = s.alcance, angulo = s.angulo, tempo = s.aviso })
	efeito("DragaoInspira", { tempo = s.aviso })
	local function mira(k: number): Vector3
		local giro = CFrame.Angles(0, meia * lado * (1 - 2 * k), 0)
		return chao(raiz.Position) + giro * direcao * 42
	end
	virar(mira(0), s.aviso)
	if interrompido() then
		return
	end
	acao("Sopro")
	efeito("DragaoSopro", { duracao = s.duracao, alcance = s.alcance })
	local t = 0
	local livreEm: { [Model]: number } = {}
	while t < s.duracao and not interrompido() do
		t += RunService.Heartbeat:Wait() * B.lentidao()
		local rumo = mira(math.min(1, t / s.duracao)) - raiz.Position
		raiz.CFrame = CFrame.lookAlong(raiz.Position, rumo.Unit)
		local reto = plano(rumo).Unit
		for _, personagem in B.jogadoresNaArena() do
			local onde = plano(personagem:GetPivot().Position - raiz.Position)
			local frente = onde:Dot(reto)
			if frente > 4 and frente < s.alcance and not B.noAlto(personagem) and (onde - reto * frente).Magnitude < s.largura and t >= (livreEm[personagem] or 0) then
				livreEm[personagem] = t + s.intervalo
				Combate.ferirJogador(personagem, s.dano, modelo)
			end
		end
	end
	task.wait(0.4)
end

-- Atravessa a arena rente ao chão. O corpo inteiro passa atrás da cabeça.
local function rasante(vezes: number, comBrasas: boolean)
	local r = C.rasante
	for _ = 1, vezes do
		local alvo = escolherAlvo()
		if not alvo or interrompido() then
			break
		end
		local fora = plano(raiz.Position - C.centro)
		local a = if fora.Magnitude > 4 then math.atan2(fora.Z, fora.X) else sorteio:NextNumber(0, 6)
		acao("Voando")
		voar(naBorda(a, 66, 15), 0.9, plano(C.centro - naBorda(a, 66, 0)) - Vector3.new(0, 12, 0))
		local de = naBorda(a, 50, 0)
		local direcao = plano(alvo:GetPivot().Position - de)
		direcao = if direcao.Magnitude > 1 then direcao.Unit else Vector3.zAxis
		acao("Preparar")
		efeito("AvisoLinha", { origem = de, direcao = direcao, distancia = 100, largura = r.largura, tempo = r.aviso })
		virar(de + direcao * 30, r.aviso)
		if interrompido() then
			break
		end
		acao("Rasante")
		efeito("DragaoRasante", { tempo = 150 / r.velocidade })
		local feridos: { Model } = {}
		local marca = 0
		local function bater(onde: Vector3)
			if onde.Y < 13 then
				ferirPerto(onde, r.largura / 2, r.dano, feridos)
			end
			for _, parte in corpo do
				if parte.Position.Y < 9 then
					ferirPerto(parte.Position, 5, r.dano, feridos)
				end
			end
			if comBrasas and onde.Y < 11 and os.clock() > marca then
				marca = os.clock() + 0.16
				local ponto = chao(onde)
				if plano(ponto - C.centro).Magnitude < C.raioDaArena then
					efeito("Brasas", { ponto = ponto, raio = 4, vida = r.vidaDaBrasa })
					task.spawn(function()
						local fim = os.clock() + r.vidaDaBrasa
						while os.clock() < fim and not interrompido() do
							task.wait(0.5)
							ferirPerto(ponto, 4, r.brasa)
						end
					end)
				end
			end
		end
		voar(de + direcao * 8 + Vector3.new(0, 5, 0), 22 / r.velocidade, direcao, false, bater)
		voar(de + direcao * 92 + Vector3.new(0, 5, 0), 84 / r.velocidade, direcao, false, bater)
		voar(de + direcao * 118 + Vector3.new(0, 24, 0), 0.55, direcao + Vector3.new(0, 0.9, 0), false, bater)
	end
	acao("Voando")
end

local function meteoros(ondas: number)
	local m = C.meteoros
	acao("Rugir")
	efeito("DragaoRuge", {})
	task.wait(0.5)
	rondar(42, 27)
	for _ = 1, ondas do
		if interrompido() then
			return
		end
		local pontos: { Vector3 } = {}
		for _, personagem in B.jogadoresNaArena() do
			table.insert(pontos, chao(personagem:GetPivot().Position))
		end
		for _ = 1, m.porOnda do
			local a, r = sorteio:NextNumber(0, 2 * math.pi), math.sqrt(sorteio:NextNumber()) * (C.raioDaArena - 7)
			table.insert(pontos, chao(naBorda(a, r, 0)))
		end
		for _, ponto in pontos do
			efeito("AvisoCirculo", { ponto = ponto, raio = m.raio, tempo = m.aviso })
			efeito("DragaoMeteoro", { ponto = ponto, raio = m.raio, tempo = m.aviso })
			task.delay(m.aviso, function()
				if not interrompido() then
					ferirPerto(ponto, m.raio, m.dano)
				end
			end)
		end
		task.wait(0.85)
	end
	task.wait(m.aviso)
end

-- O fogo fecha a arena; depois o meio explode. Entre, e saia a tempo.
local function cerco()
	local c = C.cerco
	acao("Rugir")
	efeito("DragaoRuge", {})
	efeito("DragaoCerco", { ponto = C.centro, de = C.raioDaArena, ate = c.ate, tempo = c.tempo })
	avisar("Fique dentro do anel!", 1.6)
	rondar(47, 13)
	local t = 0
	local livreEm: { [Model]: number } = {}
	while t < c.tempo and not interrompido() do
		t += RunService.Heartbeat:Wait()
		local r = C.raioDaArena + (c.ate - C.raioDaArena) * math.min(1, t / c.tempo)
		for _, personagem in B.jogadoresNaArena() do
			if plano(personagem:GetPivot().Position - C.centro).Magnitude > r and not B.noAlto(personagem) and t >= math.max(0.5, livreEm[personagem] or 0) then
				livreEm[personagem] = t + c.intervalo
				Combate.ferirJogador(personagem, c.dano, modelo)
			end
		end
	end
	if interrompido() then
		return
	end
	avisar("Saia do meio!", 1.2)
	efeito("AvisoCirculo", { ponto = C.centro, raio = c.ate + 2, tempo = c.aviso })
	task.wait(c.aviso)
	if not interrompido() then
		efeito("DragaoExplode", { ponto = C.centro, raio = c.ate + 2 })
		ferirPerto(C.centro, c.ate + 2, c.danoFinal)
	end
	task.wait(0.8)
end

-- Raios saem dos chifres e caem onde cada um está.
local function chifres(golpes: number)
	local h = C.chifres
	acao("Rugir")
	efeito("DragaoChifres", { tempo = golpes * h.espera + h.aviso })
	task.wait(0.4)
	for _ = 1, golpes do
		if interrompido() then
			return
		end
		for _, personagem in B.jogadoresNaArena() do
			local ponto = chao(personagem:GetPivot().Position)
			efeito("AvisoCirculo", { ponto = ponto, raio = h.raio, tempo = h.aviso })
			task.delay(h.aviso, function()
				if not interrompido() then
					efeito("DragaoRaio", { ponto = ponto, raio = h.raio })
					ferirPerto(ponto, h.raio, h.dano)
				end
			end)
		end
		task.wait(h.espera)
	end
	task.wait(h.aviso + 0.3)
end

-- Fase 2: o chão vira um relógio e os dois ponteiros giram em sentidos opostos.
local function relogio()
	local g = C.relogio
	acao("Rugir")
	local inicio = sorteio:NextNumber(0, 2 * math.pi)
	efeito("DragaoRelogio", { ponto = C.centro, inicio = inicio, ponteiros = g.ponteiros, aviso = g.aviso, duracao = g.duracao, largura = g.largura })
	avisar("Fuja dos ponteiros e do centro!", 1.8)
	rondar(46, 22)
	task.wait(g.aviso)
	local t = 0
	local livreEm: { [Model]: number } = {}
	while t < g.duracao and not interrompido() do
		t += RunService.Heartbeat:Wait()
		for _, personagem in B.jogadoresNaArena() do
			local onde = plano(personagem:GetPivot().Position - C.centro)
			if not B.noAlto(personagem) and t >= (livreEm[personagem] or 0) then
				for i, p in g.ponteiros do
					local a = inicio + i * 2.4 + p.giro * t
					local dir = Vector3.new(math.cos(a), 0, math.sin(a))
					local frente = onde:Dot(dir)
					-- O eixo também fere: ficar parado no centro não é abrigo.
					if onde.Magnitude < 4 or (frente > 0 and frente < p.tamanho and (onde - dir * frente).Magnitude < g.largura) then
						livreEm[personagem] = t + 0.8
						Combate.ferirJogador(personagem, g.dano, modelo)
						break
					end
				end
			end
		end
	end
	task.wait(0.5)
end

local function segundaFase()
	modelo:SetAttribute("Vulneravel", false)
	acao("Voando")
	voar(C.centro + Vector3.new(0, 27, 0), 1.3, Vector3.new(0, 0.35, -1))
	acao("Rugir")
	avisar("Tenryū desperta o poder do tempo!")
	efeito("DragaoDesperta", { ponto = C.centro })
	task.wait(2.4)
	if not interrompido() then
		modelo:SetAttribute("Vulneravel", true)
	end
end

local function rodada(fase: number, contador: number)
	local qual = B.sortear({
		sopro = 3.5, rasante = 3, meteoros = 2.5, cerco = 2, chifres = 2.5,
		relogio = if fase == 2 then 3.5 else 0,
	})
	if qual == "sopro" then
		sopro()
		if fase == 2 and not interrompido() then
			sopro()
		end
	elseif qual == "rasante" then
		rasante(if fase == 2 then 2 else 1, fase == 2)
	elseif qual == "meteoros" then
		meteoros(if fase == 2 then 6 else 4)
	elseif qual == "cerco" then
		cerco()
	elseif qual == "chifres" then
		chifres(if fase == 2 then C.chifres.golpes + 5 else C.chifres.golpes)
	else
		relogio()
	end
	-- A cada dois ataques ele precisa pousar a cabeça.
	if contador % 2 == 0 and not interrompido() then
		descansar(C.descanso)
	end
end

local Tenryu = {}

function Tenryu.iniciar()
	for _, segmento in modelo:GetChildren() do
		local pivo = segmento:FindFirstChild("Pivo")
		if pivo and pivo:IsA("BasePart") then
			for _, parte in segmento:GetChildren() do
				if parte:IsA("BasePart") and parte ~= pivo then
					local solda = Instance.new("Weld")
					solda.Part0 = pivo
					solda.Part1 = parte
					solda.C0 = pivo.CFrame:ToObjectSpace(parte.CFrame)
					solda.Parent = parte
					parte.Massless = true
					parte.Anchored = false
				end
			end
		end
	end
	semear()
	RunService.Heartbeat:Connect(function(dt)
		if passeando then
			local rapidez = (caminho(angulo + 0.001) - caminho(angulo)).Magnitude / 0.001
			angulo = (angulo + 15 * dt / rapidez) % (2 * math.pi)
			raiz.CFrame = CFrame.lookAt(caminho(angulo), caminho(angulo + 0.01))
		end
		atualizarCorpo()
	end)

	local perola = workspace:WaitForChild("Altar"):WaitForChild("Pedestal"):WaitForChild("Perola") :: BasePart
	local primeira = true
	B.iniciar(segundaFase, rodada, function() end, {
		convite = perola,
		chegar = function()
			passeando = false
			acao("Voando")
			efeito("DragaoChamado", { ponto = perola.Position })
			-- Mergulha do céu, passa por cima da arena e para de frente para quem o chamou.
			voar(C.centro + Vector3.new(-30, 40, 10), 3, Vector3.new(0.3, -0.3, 1))
			voar(C.centro + Vector3.new(0, C.altura, 30), 1.6, Vector3.new(0, 0, -1))
			acao("Rugir")
			efeito("DragaoRuge", { forte = true })
			task.wait(1.6)
		end,
		perseguir = pairar,
		descansar = function()
			local rumo = Vector3.new(0, 0, -1)
			voar(C.centro + Vector3.new(0, 5, 10), 1.6, rumo, true)
		end,
		voltar = function()
			acao("Voando")
			if primeira then
				primeira = false
				passeando = true
				return
			end
			task.spawn(function()
				angulo = math.pi / 2
				if voar(caminho(angulo), 5, caminho(angulo + 0.01) - caminho(angulo), true) then
					passeando = not modelo:GetAttribute("Lutando")
				end
			end)
		end,
	})
end

return Tenryu
