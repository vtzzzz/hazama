--!strict
-- Magia de Gelo. Cada golpe acumula Frio; o congelamento fica em Combate.esfriar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Combate = require(script.Parent.Combate)
local Fogo = require(script.Parent.Fogo)
local Efeito = ReplicatedStorage.Remotes.Efeito
local C = Config.Gelo

type Uso = { jogador: Player, personagem: Model, raiz: BasePart, origem: Vector3, alvo: Vector3, carga: number, giro: number }

local AZUL = Color3.fromRGB(168, 222, 255)
local PLANO = Vector3.new(1, 0, 1)

local pasta = Instance.new("Folder")
pasta.Name = "Muralhas"
pasta.Parent = workspace
Combate.muralhas = pasta

local proximoId = 0
local function novoId(): number
	proximoId += 1
	return proximoId
end

local function vivo(uso: Uso): boolean
	local humanoide = uso.personagem:FindFirstChildOfClass("Humanoid")
	return uso.personagem.Parent ~= nil and humanoide ~= nil and humanoide.Health > 0
end

local function centro(modelo: Model): Vector3
	return modelo:GetPivot().Position
end

local function rumoNoChao(uso: Uso): Vector3
	local rumo = (uso.alvo - uso.raiz.Position) * PLANO
	return if rumo.Magnitude > 0.5 then rumo.Unit else (uso.raiz.CFrame.LookVector * PLANO).Unit
end

-- Fere e esfria. Quem não pôde ser ferido também não esfria.
local function atingir(uso: Uso, modelo: Model, dano: number, frio: number): boolean
	if not Combate.ferir(uso.jogador, modelo, dano, AZUL) then
		return false
	end
	Combate.esfriar(uso.jogador, modelo, frio)
	return true
end

local function atingirCaixa(uso: Uso, onde: CFrame, tamanho: Vector3, dano: number, frio: number): boolean
	local feridos: { Model } = {}
	for _, parte in workspace:GetPartBoundsInBox(onde, tamanho) do
		local modelo = Combate.dono(parte)
		if modelo and not table.find(feridos, modelo) and atingir(uso, modelo, dano, frio) then
			table.insert(feridos, modelo)
		end
	end
	return #feridos > 0
end

local Gelo: { [string]: (Uso) -> () } = {}

-- Tiro reto. Para no cenário e, se não atravessa, no primeiro inimigo.
local function atirar(uso: Uso, id: string, velocidade: number, raio: number, dano: number, frio: number, atravessa: boolean)
	local numero = novoId()
	local alcance = Config.Habilidades[id].alcance
	local caminho = uso.alvo - uso.origem
	local direcao = if caminho.Magnitude > 0.1 then caminho.Unit else uso.raiz.CFrame.LookVector
	local filtro = Fogo.semJogadores()
	Efeito:FireAllClients("GeloTiro", { id = numero, tipo = id, autor = uso.jogador, origem = uso.origem, direcao = direcao, velocidade = velocidade, alcance = alcance })
	task.spawn(function()
		local onde, andou, falta = uso.origem, 0, 0
		local feridos: { Model } = {}
		-- Devolve se o tiro acabou aqui.
		local function bater(): boolean
			for _, modelo in Combate.alvosNoRaio(onde, raio) do
				if not table.find(feridos, modelo) and atingir(uso, modelo, dano, frio) then
					table.insert(feridos, modelo)
					if #feridos == 1 then
						Combate.contarAcerto(uso.jogador, id)
					end
					if not atravessa then
						return true
					end
					Efeito:FireAllClients("GeloBate", { id = numero, ponto = onde, direcao = direcao, fim = false })
				end
			end
			return false
		end
		while not bater() and andou < alcance do
			if falta <= 0 then
				falta = velocidade * RunService.Heartbeat:Wait()
			end
			-- Passos do tamanho do raio: num quadro lento o tiro não pula por cima de ninguém.
			local passo = math.min(falta, raio, alcance - andou)
			local parede = workspace:Spherecast(onde, 0.6, direcao * passo, filtro)
			if parede and not Combate.dono(parede.Instance) then
				onde = parede.Position
				break
			end
			onde += direcao * passo
			andou += passo
			falta -= passo
		end
		Efeito:FireAllClients("GeloBate", { id = numero, ponto = onde, direcao = direcao, fim = true })
	end)
end

function Gelo.LascaDeGelo(uso: Uso)
	local d = C.lasca
	atirar(uso, "LascaDeGelo", d.velocidade, d.raio, d.dano, 1, false)
end

function Gelo.EstacaDeGelo(uso: Uso)
	local d = C.estaca
	atirar(uso, "EstacaDeGelo", d.velocidade, d.raio, d.dano, d.frio, true)
end

-- Sopro em leque, de perto.
function Gelo.NevascaCurta(uso: Uso)
	local d = C.nevasca
	local origem, direcao = uso.raiz.Position, rumoNoChao(uso)
	Efeito:FireAllClients("NevascaCurta", { autor = uso.jogador, quem = uso.personagem, origem = origem, direcao = direcao, alcance = d.alcance, angulo = d.angulo, duracao = d.golpes * d.intervalo })
	task.spawn(function()
		local contou = false
		for _ = 1, d.golpes do
			if not vivo(uso) then
				return
			end
			for _, modelo in Combate.alvosNoRaio(origem, d.alcance) do
				local ate = (centro(modelo) - origem) * PLANO
				-- Alvo grande conta mesmo com o centro fora do leque.
				local folga = math.deg(math.atan((if modelo:GetAttribute("Chefe") then 4.5 else 1.5) / math.max(1, ate.Magnitude)))
				if (ate.Magnitude < 5 or math.deg(ate.Unit:Angle(direcao)) < d.angulo / 2 + folga) and atingir(uso, modelo, d.dano, d.frio) and not contou then
					contou = true
					Combate.contarAcerto(uso.jogador, "NevascaCurta")
				end
			end
			task.wait(d.intervalo)
		end
	end)
end

function Gelo.ChaoCongelado(uso: Uso)
	local d = C.chao
	local chao = Fogo.chaoEm(uso.alvo)
	Efeito:FireAllClients("ChaoCongelado", { autor = uso.jogador, ponto = chao, raio = d.raio, duracao = d.duracao })
	task.spawn(function()
		local contou = false
		for _ = 1, math.floor(d.duracao / d.intervalo) do
			task.wait(d.intervalo)
			for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
				if atingir(uso, modelo, d.dano, 1) then
					modelo:SetAttribute("EstaticoAte", os.clock() + d.lento)
					if not contou then
						contou = true
						Combate.contarAcerto(uso.jogador, "ChaoCongelado")
					end
				end
			end
		end
	end)
end

-- Parede sólida. Quem tira a vida dela é Combate.ferirMuralha, que a destrói no zero.
function Gelo.MuralhaGlacial(uso: Uso)
	local d = C.muralha
	local direcao = rumoNoChao(uso)
	local onde = CFrame.lookAlong(Fogo.chaoEm(uso.alvo) + Vector3.new(0, d.tamanho.Y / 2, 0), direcao) * CFrame.Angles(0, uso.giro, 0)
	local parte = Instance.new("Part")
	parte.Name = "Muralha"
	parte.Size = d.tamanho
	parte.CFrame = onde
	parte.Anchored = true
	parte.Transparency = 1
	parte.CastShadow = false
	parte:SetAttribute("Vida", d.vida)
	parte.Parent = pasta
	Efeito:FireAllClients("Muralha", { autor = uso.jogador, onde = onde, tamanho = d.tamanho, duracao = d.duracao, parte = parte })
	if atingirCaixa(uso, onde, d.tamanho, d.dano, d.frio) then
		Combate.contarAcerto(uso.jogador, "MuralhaGlacial")
	end
	task.spawn(function()
		local fim = os.clock() + d.duracao
		while os.clock() < fim and parte.Parent do
			task.wait(0.05)
		end
		parte:Destroy()
		Efeito:FireAllClients("MuralhaQuebra", { onde = onde, tamanho = d.tamanho })
	end)
end

-- Todas as pistas acesas. Uma conta só, para uma pista não desligar quem está em outra.
local trilhas: { CFrame } = {}
local function marcarDeslize()
	local meio = C.trilha.tamanho / 2
	for _, jogador in Players:GetPlayers() do
		local personagem = jogador.Character
		if personagem then
			local dentro = false
			for _, onde in trilhas do
				local p = onde:PointToObjectSpace(centro(personagem))
				dentro = dentro or (math.abs(p.X) <= meio.X and math.abs(p.Y) <= meio.Y and math.abs(p.Z) <= meio.Z)
			end
			if (personagem:GetAttribute("Deslizando") == true) ~= dentro then
				personagem:SetAttribute("Deslizando", if dentro then true else nil)
			end
		end
	end
end

function Gelo.TrilhaDeGelo(uso: Uso)
	local d = C.trilha
	local direcao = rumoNoChao(uso)
	local noChao = CFrame.lookAlong(Fogo.chaoEm(uso.raiz.Position) + direcao * d.tamanho.Z / 2, direcao)
	local caixa = noChao * CFrame.new(0, d.tamanho.Y / 2, 0)
	Efeito:FireAllClients("Trilha", { autor = uso.jogador, onde = noChao, tamanho = d.tamanho, duracao = d.duracao })
	Combate.manterCombo(uso.jogador, "TrilhaDeGelo")
	table.insert(trilhas, caixa)
	task.spawn(function()
		local fim, golpeEm, contou = os.clock() + d.duracao, 0, false
		while os.clock() < fim do
			marcarDeslize()
			if os.clock() >= golpeEm then
				golpeEm = os.clock() + d.intervalo
				if atingirCaixa(uso, caixa, d.tamanho, d.dano, 1) and not contou then
					contou = true
					Combate.contarAcerto(uso.jogador, "TrilhaDeGelo")
				end
			end
			task.wait(0.1)
		end
		table.remove(trilhas, table.find(trilhas, caixa))
		marcarDeslize()
	end)
end

-- A redução e o frio de volta ficam em Combate.ferirJogador.
function Gelo.ArmaduraDeGeada(uso: Uso)
	local d = C.armadura
	uso.personagem:SetAttribute("GeadaAte", os.clock() + d.duracao)
	Efeito:FireAllClients("ArmaduraDeGeada", { autor = uso.jogador, quem = uso.personagem, duracao = d.duracao })
	Combate.manterCombo(uso.jogador, "ArmaduraDeGeada")
end

-- Todas as lanças voam juntas, um pouco abertas em volta do ponto.
local function dispararCoroa(uso: Uso)
	local d = C.coroa
	if not uso.personagem:GetAttribute("CoroaAtiva") then
		return
	end
	uso.personagem:SetAttribute("CoroaAtiva", nil)
	local alvos: { Vector3 } = {}
	for i = 1, d.lancas do
		local a = 2 * math.pi * i / d.lancas
		alvos[i] = uso.alvo + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5
	end
	Efeito:FireAllClients("CoroaDispara", { autor = uso.jogador, quem = uso.personagem, alvos = alvos, tempo = d.voo })
	task.delay(d.voo, function()
		local acertou = false
		for _, ponto in alvos do
			for _, modelo in Combate.alvosNoRaio(ponto, d.raio) do
				acertou = atingir(uso, modelo, d.dano, d.frio) or acertou
			end
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, "CoroaDeInverno")
		end
	end)
end

function Gelo.CoroaDeInverno(uso: Uso)
	local d = C.coroa
	local vez = novoId()
	uso.personagem:SetAttribute("CoroaAtiva", true)
	uso.personagem:SetAttribute("CoroaVez", vez)
	Efeito:FireAllClients("Coroa", { autor = uso.jogador, quem = uso.personagem, quantas = d.lancas, duracao = d.duracao })
	Combate.manterCombo(uso.jogador, "CoroaDeInverno")
	task.delay(d.duracao, function()
		if vivo(uso) and uso.personagem:GetAttribute("CoroaVez") == vez then
			-- Sem segundo toque, vão para a frente até bater em algo.
			local de, reto = uso.raiz.Position, uso.raiz.CFrame.LookVector * Config.Habilidades.CoroaDeInverno.alcance
			local achado = workspace:Spherecast(de, 1, reto, Fogo.semJogadores())
			uso.alvo = if achado then achado.Position else de + reto
			dispararCoroa(uso)
		end
	end)
end

function Gelo.ZeroAbsoluto(uso: Uso)
	local d = C.zero
	Efeito:FireAllClients("ZeroAbsoluto", { autor = uso.jogador, quem = uso.personagem, raio = d.raio, espera = d.espera })
	task.delay(d.espera, function()
		if not vivo(uso) then
			return
		end
		local onde = uso.raiz.Position
		Efeito:FireAllClients("ZeroEstoura", { ponto = Fogo.chaoEm(onde), raio = d.raio })
		local acertou = false
		for _, modelo in Combate.alvosNoRaio(onde, d.raio) do
			acertou = atingir(uso, modelo, d.dano, C.frio.maximo) or acertou
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, "ZeroAbsoluto")
		end
	end)
end

local Segundo: { [string]: { ativo: string, usar: (Uso) -> () } } = {
	CoroaDeInverno = { ativo = "CoroaAtiva", usar = dispararCoroa },
}

return { usar = Gelo, segundo = Segundo }
