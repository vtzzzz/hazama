--!strict
-- Kira, a Kitsune da Lua Branca. Luta de atenção: só a verdadeira tem sombra.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Combate = require(script.Parent.Combate)
local Chefe = require(script.Parent.Chefe)
local C = Config.Kira
local B = Chefe.novo("Kira", C)

local modelo, raiz, sorteio = B.modelo, B.raiz, B.sorteio
local efeito, avisar, acao, plano, chao = B.efeito, B.avisar, B.acao, B.plano, B.chao
local limitar, colocar, escolherAlvo, interrompido = B.limitar, B.colocar, B.escolherAlvo, B.interrompido
local ferirPerto, rumoAte = B.ferirPerto, B.rumoAte

local Kira = {}

local pasta = Instance.new("Folder")
pasta.Name = "Reflexos"
pasta.Parent = workspace

-- Cada cauda atira uma lança de gelo no lugar onde o alvo está.
local function lancas(quantas: number)
	local l = C.lancas
	acao("Uivo")
	task.wait(0.45)
	for i = 1, quantas do
		if interrompido() then
			break
		end
		local alvo = escolherAlvo()
		if alvo then
			local direcao = rumoAte(alvo)
			colocar(plano(raiz.Position), direcao)
			local ate = chao(limitar(alvo:GetPivot().Position))
			local lado = ((i - 1) % 9 - 4) / 4
			local de = raiz.Position + raiz.CFrame.RightVector * lado * 7 + Vector3.new(0, 7 - math.abs(lado) * 4, 0) * B.escala()
			efeito("LancaDeGelo", { de = de, ate = ate, tempo = l.voo, raio = l.raio })
			task.delay(l.voo, function()
				if not interrompido() then
					ferirPerto(ate, l.raio, l.dano)
				end
			end)
		end
		task.wait(l.intervalo)
	end
	acao("Cansado")
	task.wait(0.9)
end

-- Quem for pego pela geada fica lento por um tempo.
local function deixarLento(personagem: Model, tempo: number)
	local fim = os.clock() + tempo
	personagem:SetAttribute("LentoAte", fim)
	-- Quem reduz a velocidade é o Movimento, no computador do próprio jogador.
	personagem:SetAttribute("Lento", true)
	efeito("Congelado", { quem = personagem, tempo = tempo })
	task.delay(tempo, function()
		if personagem:GetAttribute("LentoAte") == fim then
			personagem:SetAttribute("Lento", nil)
		end
	end)
end

local function geada(quantas: number)
	local g = C.geada
	acao("Empinar")
	local pontos: { Vector3 } = {}
	for _, personagem in B.jogadoresNaArena() do
		table.insert(pontos, chao(limitar(personagem:GetPivot().Position)))
	end
	while #pontos < quantas do
		local a, r = sorteio:NextNumber(0, 2 * math.pi), sorteio:NextNumber(6, C.raioDaArena - 8)
		table.insert(pontos, chao(C.centro + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)))
	end
	for _, ponto in pontos do
		efeito("AvisoCirculo", { ponto = ponto, raio = g.raio, tempo = g.aviso })
	end
	task.wait(g.aviso)
	if interrompido() then
		return
	end
	acao("Golpe")
	for _, ponto in pontos do
		efeito("Geada", { ponto = ponto, raio = g.raio })
		for _, personagem in B.jogadoresNaArena() do
			if not B.noAlto(personagem) and plano(personagem:GetPivot().Position - ponto).Magnitude <= g.raio then
				Combate.ferirJogador(personagem, g.dano, modelo)
				deixarLento(personagem, g.lento)
			end
		end
	end
	task.wait(1)
end

-- Avanços em ziguezague, muito rápidos.
local function danca(passos: number)
	local d = C.danca
	for _ = 1, passos do
		local alvo = escolherAlvo()
		if not alvo or interrompido() then
			break
		end
		local direcao = rumoAte(alvo)
		colocar(plano(raiz.Position), direcao)
		acao("Preparar")
		efeito("AvisoLinha", { origem = chao(raiz.Position), direcao = direcao, distancia = d.distancia, largura = d.largura * B.escala(), tempo = d.aviso })
		task.wait(d.aviso)
		if interrompido() then
			break
		end
		efeito("RastroLunar", { chefe = modelo, tempo = d.distancia / d.velocidade })
		B.correr(direcao, d.distancia, d.dano, d.velocidade, d.largura)
	end
	acao("Cansado")
	task.wait(0.9)
end

-- Raios de luar giram devagar a partir dela. É preciso andar junto.
local function luar(raios: number)
	local l = C.luar
	acao("Uivo")
	colocar(plano(C.centro), raiz.CFrame.LookVector)
	local centro = chao(C.centro)
	local inicio = sorteio:NextNumber(0, 2 * math.pi)
	local giro = l.giro * (if sorteio:NextNumber() < 0.5 then 1 else -1)
	efeito("Luar", { ponto = centro, raios = raios, inicio = inicio, giro = giro, aviso = l.aviso, duracao = l.duracao, alcance = l.alcance, largura = l.largura })
	task.wait(l.aviso)
	local tempo = 0
	local livreEm: { [Model]: number } = {}
	while tempo < l.duracao and not interrompido() do
		tempo += RunService.Heartbeat:Wait()
		for _, personagem in B.jogadoresNaArena() do
			local onde = plano(personagem:GetPivot().Position - centro)
			if onde.Magnitude > 3 and not B.noAlto(personagem) and tempo >= (livreEm[personagem] or 0) then
				for i = 1, raios do
					local a = inicio + giro * tempo + 2 * math.pi * i / raios
					local dir = Vector3.new(math.cos(a), 0, math.sin(a))
					local frente = onde:Dot(dir)
					if frente > 0 and (onde - dir * frente).Magnitude < l.largura then
						livreEm[personagem] = tempo + 0.7
						Combate.ferirJogador(personagem, l.dano, modelo)
						break
					end
				end
			end
		end
	end
	acao("Cansado")
	task.wait(1.1)
end

local function criarReflexo(onde: CFrame): Model
	local copia = Instance.new("Model")
	copia.Name = "Reflexo"
	local corpo = Instance.new("Part")
	corpo.Name = "HumanoidRootPart"
	corpo.Size = Vector3.new(5, 9, 9) * B.escala()
	corpo.CFrame = onde
	corpo.Anchored = true
	corpo.CanCollide = false
	corpo.CanTouch = false
	corpo.Transparency = 1
	corpo.Parent = copia
	copia.PrimaryPart = corpo
	local vida = Instance.new("Humanoid")
	vida.RequiresNeck = false
	vida.EvaluateStateMachine = false
	vida.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	vida.Parent = copia
	copia:SetAttribute("Reflexo", true)
	copia:SetAttribute("Vulneravel", true)
	copia:SetAttribute("ArenaCentro", modelo:GetAttribute("ArenaCentro"))
	copia:SetAttribute("ArenaRaio", modelo:GetAttribute("ArenaRaio"))
	copia.Parent = pasta
	return copia
end

-- Reflexos idênticos cercam o alvo. Só a Kira de verdade tem sombra no chão.
local function espelhos(copias: number)
	local e = C.espelhos
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	acao("Uivo")
	efeito("Nevoa", { ponto = C.centro, raio = 30, tempo = 0.6 })
	modelo:SetAttribute("Oculto", true)
	modelo:SetAttribute("Frio", 0) -- os cristais entregariam a verdadeira
	modelo:SetAttribute("Vulneravel", false)
	task.wait(0.6)
	if interrompido() then
		return
	end
	local fora = plano(alvo:GetPivot().Position - C.centro)
	local meio = plano(C.centro) + (if fora.Magnitude > 17 then fora.Unit * 17 else fora)
	local total = copias + 1
	local verdadeira = sorteio:NextInteger(1, total)
	local giro = sorteio:NextNumber(0, 2 * math.pi)
	local reflexos: { Model } = {}
	for i = 1, total do
		local a = giro + 2 * math.pi * i / total
		local onde = limitar(meio + Vector3.new(math.cos(a), 0, math.sin(a)) * 23)
		if i == verdadeira then
			colocar(onde, meio - onde)
		else
			local ponto = Vector3.new(onde.X, raiz.Position.Y, onde.Z)
			table.insert(reflexos, criarReflexo(CFrame.lookAlong(ponto, plano(meio - onde).Unit)))
		end
	end
	acao("Andando")
	modelo:SetAttribute("Oculto", false)
	modelo:SetAttribute("Vulneravel", true)
	efeito("Espelhos", { reflexos = reflexos, chefe = modelo, tempo = e.tempo, escala = B.escala() })

	local vida = modelo:FindFirstChildOfClass("Humanoid") :: Humanoid
	-- Espera a queimadura antiga passar da conta: só vale golpe forte.
	local antes = vida.Health
	local fim = os.clock() + e.tempo
	local descoberta = false
	while os.clock() < fim and not interrompido() do
		task.wait(0.05)
		if antes - vida.Health >= 5 then
			descoberta = true
			break
		end
		antes = math.max(vida.Health, antes - 0.4)
	end
	local inteiros = 0
	for _, reflexo in reflexos do
		if reflexo.Parent then
			inteiros += 1
			reflexo:Destroy()
		end
	end
	if interrompido() then
		return
	end
	if descoberta then
		modelo:SetAttribute("ExpostoAte", os.clock() + e.tonta)
		acao("Tonto")
		task.wait(e.tonta)
		return
	end
	-- Quanto mais reflexos sobraram, mais forte é o bote.
	acao("Pulo")
	for _, personagem in B.jogadoresNaArena() do
		local ponto = chao(limitar(personagem:GetPivot().Position))
		efeito("AvisoCirculo", { ponto = ponto, raio = e.raio, tempo = 0.75 })
		task.delay(0.75, function()
			if not interrompido() then
				efeito("Geada", { ponto = ponto, raio = e.raio })
				ferirPerto(ponto, e.raio, e.danoBase + e.danoPorCopia * inteiros)
			end
		end)
	end
	task.wait(1.4)
end

local function segundaFase()
	modelo:SetAttribute("Vulneravel", false)
	acao("Uivo")
	avisar("As nove caudas se abrem!")
	efeito("Transformar", { ponto = plano(raiz.Position) + Vector3.new(0, 5, 0) })
	task.wait(1.2)
	B.mudarEscala(C.escalaDaFase2)
	efeito("Geada", { ponto = chao(raiz.Position), raio = 16 })
	task.wait(1)
	if not interrompido() then
		modelo:SetAttribute("Vulneravel", true)
	end
end

local function rodada(fase: number, contador: number)
	if contador % 5 == 0 then
		espelhos(if fase == 2 then C.espelhos.copias + 1 else C.espelhos.copias)
		return
	end
	local perto = B.distanciaDoAlvo() < 20 * B.escala()
	local qual = B.sortear({
		lancas = 3.5,
		geada = 3,
		danca = if perto then 4 else 3,
		luar = if fase == 2 then 3 else 1.5,
	})
	if qual == "lancas" then
		lancas(if fase == 2 then 18 else 9)
	elseif qual == "geada" then
		geada(if fase == 2 then 8 else 5)
	elseif qual == "luar" then
		luar(if fase == 2 then 4 else 3)
	else
		danca(if fase == 2 then 5 else 3)
	end
end

function Kira.iniciar()
	B.iniciar(segundaFase, rodada, function()
		pasta:ClearAllChildren()
		for _, jogador in Players:GetPlayers() do
			if jogador.Character then
				jogador.Character:SetAttribute("Lento", nil)
			end
		end
	end)
end

return Kira
