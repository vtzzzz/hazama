--!strict
-- Magia de Fogo. O servidor calcula acertos; os efeitos são desenhados em cada jogador.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Combate = require(script.Parent.Combate)
local Efeito = ReplicatedStorage.Remotes.Efeito

type Uso = { jogador: Player, personagem: Model, raiz: BasePart, origem: Vector3, alvo: Vector3, carga: number, giro: number }

local LARANJA = Color3.fromRGB(255, 122, 40)
local AMARELO = Color3.fromRGB(255, 205, 90)
local proximoId = 0
local muros: { { onde: CFrame, tamanho: Vector3, ate: number } } = {}
local tiros: { [Player]: number } = {}

local function chaoEm(ponto: Vector3): Vector3
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.FilterDescendantsInstances = { workspace.Chao, workspace.Arena.Piso, workspace.Fortaleza.Piso, workspace.Santuario.Piso, workspace.Altar.Piso }
	local achado = workspace:Raycast(ponto + Vector3.new(0, 20, 0), Vector3.new(0, -200, 0), filtro)
	return if achado then achado.Position else ponto
end

local function semJogadores(): RaycastParams
	local ignorar: { Instance } = {}
	if Combate.muralhas then
		table.insert(ignorar, Combate.muralhas)
	end
	for _, outro in Players:GetPlayers() do
		if outro.Character then
			table.insert(ignorar, outro.Character)
		end
	end
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = ignorar
	return filtro
end

-- Fere todos no raio. Devolve se acertou alguém.
local function ferirArea(uso: Uso, centro: Vector3, raio: number, dano: number, cor: Color3, menos: Model?): boolean
	local acertou = false
	for _, modelo in Combate.alvosNoRaio(centro, raio) do
		if modelo ~= menos and Combate.ferir(uso.jogador, modelo, dano, cor) then
			Combate.queimar(uso.jogador, modelo)
			acertou = true
		end
	end
	return acertou
end

-- Repete uma função por um tempo e conta só o primeiro acerto para o combo.
local function repetir(uso: Uso, id: string, duracao: number, intervalo: number, golpe: () -> boolean)
	task.spawn(function()
		local contou = false
		for _ = 1, math.floor(duracao / intervalo) do
			if golpe() and not contou then
				contou = true
				Combate.contarAcerto(uso.jogador, id)
			end
			task.wait(intervalo)
		end
	end)
end

-- Bola carregada que ainda está no ar: o segundo toque a explode.
local noAr: { [Player]: { id: number, explodir: () -> () } } = {}

type Projetil = { dano: number, velocidade: number, raio: number, area: number, danoEmArea: number, queima: boolean, forca: number }

-- O tiro passa por algum muro de chamas aceso?
local function atravessaMuro(de: Vector3, ate: Vector3): boolean
	for i = #muros, 1, -1 do
		local muro = muros[i]
		if os.clock() > muro.ate then
			table.remove(muros, i)
		else
			local a, b = muro.onde:PointToObjectSpace(de), muro.onde:PointToObjectSpace(ate)
			for passo = 0, 40 do
				local p = a:Lerp(b, passo / 40)
				local meio = muro.tamanho / 2
				if math.abs(p.X) < meio.X and math.abs(p.Y) < meio.Y + 1 and math.abs(p.Z) < meio.Z + 1 then
					return true
				end
			end
		end
	end
	return false
end

local function lancar(uso: Uso, id: string, dados: Projetil)
	proximoId += 1
	local numero = proximoId
	local alcance = Config.Habilidades[id].alcance
	local caminho = uso.alvo - uso.origem
	local direcao = if caminho.Magnitude > 0.1 then caminho.Unit else uso.raiz.CFrame.LookVector
	local filtro = semJogadores()
	Efeito:FireAllClients("Projetil", { id = numero, tipo = id, autor = uso.jogador, origem = uso.origem, direcao = direcao, velocidade = dados.velocidade, alcance = alcance, forca = dados.forca })

	local function acertar(ponto: Vector3, modelo: Model?)
		local minha = noAr[uso.jogador]
		if minha and minha.id == numero then
			noAr[uso.jogador] = nil
			uso.personagem:SetAttribute("BolaNoAr", nil)
		end
		if id == "BolaDeFogo" and dados.forca >= 0.95 then
			local b = Config.BolaDeFogo.brasa
			local chao = chaoEm(ponto)
			if ponto.Y - chao.Y < dados.area then
				Efeito:FireAllClients("ChaoEmBrasa", { ponto = chao, raio = b.raio, duracao = b.duracao })
				repetir(uso, "BolaDeFogo", b.duracao, b.intervalo, function()
					return ferirArea(uso, chao, b.raio, b.dano, LARANJA)
				end)
			end
		end
		local reforco = if atravessaMuro(uso.origem, ponto) then 1 + Config.MuroDeChamas.reforco else 1
		Efeito:FireAllClients("Impacto", { id = numero, tipo = id, ponto = ponto, direcao = direcao, forca = dados.forca, area = dados.area, reforcado = reforco > 1 })
		local acertou = false
		if modelo and Combate.ferir(uso.jogador, modelo, dados.dano * reforco, LARANJA) then
			acertou = true
			if dados.queima then
				Combate.queimar(uso.jogador, modelo)
			end
		end
		if dados.area > 0 then
			acertou = ferirArea(uso, ponto, dados.area, dados.danoEmArea * reforco, LARANJA, modelo) or acertou
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, id)
		end
	end

	-- Alvo colado no mago: o projétil já nasce dentro dele.
	for _, modelo in Combate.alvosNoRaio(uso.origem, dados.raio) do
		if Combate.podeFerir(uso.jogador, modelo) then
			acertar(uso.origem, modelo)
			return
		end
	end

	local posicao, andou = uso.origem, 0
	local conexao: RBXScriptConnection
	if id == "BolaDeFogo" and dados.forca >= Config.BolaDeFogo.detonavel then
		noAr[uso.jogador] = { id = numero, explodir = function()
			conexao:Disconnect()
			acertar(posicao, nil)
		end }
		uso.personagem:SetAttribute("BolaNoAr", true)
	end
	conexao = RunService.Heartbeat:Connect(function(dt)
		local passo = math.min(dados.velocidade * dt, alcance - andou)
		if passo <= 0.001 then
			conexao:Disconnect()
			local minha = noAr[uso.jogador]
			if minha and minha.id == numero then
				noAr[uso.jogador] = nil
				uso.personagem:SetAttribute("BolaNoAr", nil)
			end
			return
		end
		local achado = workspace:Spherecast(posicao, dados.raio, direcao * passo, filtro)
		if achado then
			conexao:Disconnect()
			acertar(achado.Position, (Combate.dono(achado.Instance)))
			return
		end
		andou += passo
		posicao += direcao * passo
	end)
end

local Fogo: { [string]: (Uso) -> () } = {}

function Fogo.Centelha(uso: Uso)
	local d = Config.Centelha
	local n = (tiros[uso.jogador] or 0) + 1
	tiros[uso.jogador] = n
	local forte = n % d.aCada == 0
	lancar(uso, "Centelha", {
		dano = if forte then d.danoForte else d.dano,
		velocidade = d.velocidade, raio = if forte then d.raio * 1.6 else d.raio,
		area = 0, danoEmArea = 0, queima = forte or uso.personagem:GetAttribute("EncarnadoDesde") ~= nil, forca = if forte then 1 else 0,
	})
end

function Fogo.BolaDeFogo(uso: Uso)
	local d, c = Config.BolaDeFogo, uso.carga
	lancar(uso, "BolaDeFogo", {
		dano = d.dano + (d.danoCheio - d.dano) * c, velocidade = d.velocidade, raio = d.raio + c,
		area = d.area + (d.areaCheia - d.area) * c, danoEmArea = d.danoEmArea * (1 + c), queima = true, forca = c,
	})
end

function Fogo.ChuvaDeCinzas(uso: Uso)
	local d = Config.ChuvaDeCinzas
	local chao = chaoEm(uso.alvo)
	Efeito:FireAllClients("ChuvaDeCinzas", { autor = uso.jogador, ponto = chao, raio = d.raio, duracao = d.duracao })
	task.delay(0.45, function()
		repetir(uso, "ChuvaDeCinzas", d.duracao, d.intervalo, function()
			return ferirArea(uso, chao, d.raio, d.dano, LARANJA)
		end)
	end)
	task.delay(d.duracao + 0.7, function()
		ferirArea(uso, chao, d.raio, d.danoFinal, AMARELO)
	end)
end

-- Correntes saem do mago e prendem todos em volta.
function Fogo.CorrentesArdentes(uso: Uso)
	local d = Config.CorrentesArdentes
	local presos: { Model } = {}
	local detonados: { Model } = {}
	for _, modelo in Combate.alvosNoRaio(uso.raiz.Position, d.raio) do
		if Combate.podeFerir(uso.jogador, modelo) then
			table.insert(presos, modelo)
			if Combate.estaQueimando(modelo) then
				table.insert(detonados, modelo)
			end
		end
	end
	Efeito:FireAllClients("Correntes", { autor = uso.jogador, presos = presos, detonados = detonados, raio = d.raio, prende = d.prende })
	task.wait(0.18)
	local acertou = false
	for _, modelo in presos do
		if modelo.Parent and Combate.ferir(uso.jogador, modelo, d.dano, AMARELO) then
			acertou = true
			local agora = os.clock()
			modelo:SetAttribute("PresoAte", agora + d.prende)
			modelo:SetAttribute("AcorrentadoAte", agora + d.duracao)
			modelo:SetAttribute("ExpostoAte", agora + d.duracao)
			if table.find(detonados, modelo) then
				Combate.apagarFogo(modelo)
				Combate.ferir(uso.jogador, modelo, d.detonar, Color3.fromRGB(255, 90, 50))
			else
				Combate.queimar(uso.jogador, modelo)
			end
		end
	end
	if acertou then
		Combate.contarAcerto(uso.jogador, "CorrentesArdentes")
	end
end

local voos: { [Model]: number } = {}

local function fecharAsas(personagem: Model)
	voos[personagem] = nil
	personagem:SetAttribute("AsasAtivas", nil)
end

function Fogo.AsasDeBrasa(uso: Uso)
	local d = Config.AsasDeBrasa
	local fim = os.clock() + d.voo
	voos[uso.personagem] = fim
	uso.personagem:SetAttribute("AsasAtivas", true)
	uso.personagem:SetAttribute("InvulneravelAte", os.clock() + 0.35)
	Efeito:FireAllClients("Asas", { autor = uso.jogador, quem = uso.personagem, tempo = d.voo })
	-- A subida empurra e queima quem estava colado.
	if ferirArea(uso, uso.raiz.Position, 8, d.impulso, LARANJA) then
		Combate.contarAcerto(uso.jogador, "AsasDeBrasa")
	end
	task.delay(d.voo, function()
		if voos[uso.personagem] == fim then
			fecharAsas(uso.personagem)
		end
	end)
end

-- Segundo toque: mergulha no ponto mirado.
local function mergulhar(uso: Uso)
	local d = Config.AsasDeBrasa
	fecharAsas(uso.personagem)
	local chao = chaoEm(uso.alvo)
	local tempo = math.clamp((chao - uso.raiz.Position).Magnitude / d.mergulho, 0.12, 0.8)
	uso.personagem:SetAttribute("InvulneravelAte", os.clock() + tempo + 0.35)
	Efeito:FireAllClients("Mergulho", { autor = uso.jogador, quem = uso.personagem, ponto = chao, tempo = tempo, raio = d.raio })
	task.wait(tempo + 0.05)
	-- Só explode onde o mago realmente chegou.
	local longe = (uso.raiz.Position - chao) * Vector3.new(1, 0, 1)
	local onde = if longe.Magnitude < 14 then chao else chaoEm(uso.raiz.Position)
	Efeito:FireAllClients("Chegada", { ponto = onde + Vector3.new(0, 2.6, 0), raio = d.raio })
	if ferirArea(uso, onde, d.raio, d.dano, AMARELO) then
		Combate.contarAcerto(uso.jogador, "Mergulho")
	end
end

function Fogo.SolCaido(uso: Uso)
	local d = Config.SolCaido
	local chao = chaoEm(uso.alvo)
	-- O mago fica parado puxando o sol.
	uso.personagem:SetAttribute("PuxandoSol", true)
	task.delay(d.espera + 0.15, function()
		uso.personagem:SetAttribute("PuxandoSol", nil)
	end)
	Efeito:FireAllClients("SolCaido", { autor = uso.jogador, ponto = chao, raio = d.raio, espera = d.espera, puxar = d.puxar })
	task.delay(d.espera, function()
		local acertou = false
		for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
			local bonus = if Combate.estaQueimando(modelo) then 1 + d.bonusQueimando else 1
			if Combate.ferir(uso.jogador, modelo, d.dano * bonus, AMARELO) then
				Combate.queimar(uso.jogador, modelo)
				acertou = true
			end
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, "SolCaido")
		end
	end)
end

function Fogo.MuroDeChamas(uso: Uso)
	local d = Config.MuroDeChamas
	local chao = chaoEm(uso.alvo)
	local frente = (chao - uso.raiz.Position) * Vector3.new(1, 0, 1)
	local direcao = if frente.Magnitude > 0.5 then frente.Unit else uso.raiz.CFrame.LookVector
	local onde = CFrame.lookAlong(chao + Vector3.new(0, d.tamanho.Y / 2, 0), direcao) * CFrame.Angles(0, uso.giro, 0)
	Efeito:FireAllClients("Muro", { autor = uso.jogador, onde = onde, tamanho = d.tamanho, duracao = d.duracao })
	table.insert(muros, { onde = onde, tamanho = d.tamanho, ate = os.clock() + d.duracao })
	repetir(uso, "MuroDeChamas", d.duracao, d.intervalo, function()
		local feridos: { Model } = {}
		for _, parte in workspace:GetPartBoundsInBox(onde, d.tamanho) do
			local modelo = Combate.dono(parte)
			if modelo and not table.find(feridos, modelo) and Combate.ferir(uso.jogador, modelo, d.dano, LARANJA) then
				table.insert(feridos, modelo)
				Combate.queimar(uso.jogador, modelo)
			end
		end
		return #feridos > 0
	end)
end

function Fogo.AnelDoIncendio(uso: Uso)
	local d = Config.AnelDoIncendio
	local chao = chaoEm(uso.alvo)
	Efeito:FireAllClients("Anel", { autor = uso.jogador, ponto = chao, raio = d.raio, duracao = d.duracao })
	repetir(uso, "AnelDoIncendio", d.duracao, d.intervalo, function()
		return ferirArea(uso, chao, d.raio, d.dano, LARANJA)
	end)
	task.delay(d.duracao, function()
		ferirArea(uso, chao, d.raio, d.danoFinal, AMARELO)
	end)
end

function Fogo.CoracaoAceso(uso: Uso)
	local d = Config.CoracaoAceso
	local quem: { Model } = {}
	for _, jogador in Players:GetPlayers() do
		local personagem = jogador.Character
		if personagem and (personagem:GetPivot().Position - uso.raiz.Position).Magnitude <= d.raio then
			personagem:SetAttribute("CoracaoAcesoAte", workspace:GetServerTimeNow() + d.duracao)
			table.insert(quem, personagem)
		end
	end
	Efeito:FireAllClients("Coracao", { autor = uso.jogador, quem = quem, raio = d.raio, duracao = d.duracao })
	Combate.manterCombo(uso.jogador, "CoracaoAceso")
end

function Fogo.MantoDeBrasas(uso: Uso)
	local d = Config.MantoDeBrasas
	local fim = os.clock() + d.duracao
	uso.personagem:SetAttribute("Escudo", d.escudo)
	uso.personagem:SetAttribute("MantoAte", fim)
	uso.personagem:SetAttribute("MantoAtivo", true)
	Efeito:FireAllClients("Manto", { autor = uso.jogador, quem = uso.personagem, duracao = d.duracao })
	task.spawn(function()
		while os.clock() < fim and ((uso.personagem:GetAttribute("Escudo") :: number?) or 0) > 0 do
			task.wait(0.05)
		end
		-- Se foi renovado, quem explode é o manto novo.
		if uso.personagem.Parent and uso.personagem:GetAttribute("MantoAte") == fim then
			uso.personagem:SetAttribute("Escudo", 0)
			uso.personagem:SetAttribute("MantoAte", nil)
			uso.personagem:SetAttribute("MantoAtivo", nil)
			local onde = uso.raiz.Position
			Efeito:FireAllClients("Chegada", { ponto = onde, raio = d.raioDoEstouro })
			ferirArea(uso, onde, d.raioDoEstouro, d.estouro, AMARELO)
		end
	end)
	Combate.manterCombo(uso.jogador, "MantoDeBrasas")
end

-- Segundo toque no Manto: os cacos que sobraram voam no alvo.
local function dispararCacos(uso: Uso)
	local d = Config.MantoDeBrasas
	local escudo = (uso.personagem:GetAttribute("Escudo") :: number?) or 0
	local quantos = math.max(1, math.ceil(escudo / d.escudo * d.cacos))
	uso.personagem:SetAttribute("MantoAte", nil)
	uso.personagem:SetAttribute("MantoAtivo", nil)
	uso.personagem:SetAttribute("Escudo", 0)
	local alvo: Model?, menor = nil :: Model?, math.huge
	for _, modelo in Combate.alvosNoRaio(uso.alvo, 14) do
		local distancia = (modelo:GetPivot().Position - uso.alvo).Magnitude
		if Combate.podeFerir(uso.jogador, modelo) and distancia < menor then
			alvo, menor = modelo, distancia
		end
	end
	local preso = alvo
	Efeito:FireAllClients("Cacos", { autor = uso.jogador, quantos = quantos, alvo = preso, ponto = uso.alvo })
	if not preso then
		return
	end
	for i = 1, quantos do
		task.delay(0.35 + i * 0.06, function()
			if preso.Parent and Combate.ferir(uso.jogador, preso, d.danoDoCaco, LARANJA) and i == 1 then
				Combate.queimar(uso.jogador, preso)
				Combate.contarAcerto(uso.jogador, "Cacos")
			end
		end)
	end
end

-- Onde o redemoinho está depois de t segundos. O cliente usa a mesma conta.
local function lugarDoRedemoinho(origem: Vector3, giro: number, i: number, t: number): Vector3
	local d = Config.Redemoinhos
	local a = giro + math.rad(d.abertura) * (i - (d.quantos + 1) / 2)
	local frente = Vector3.new(-math.sin(a), 0, -math.cos(a))
	local lado = Vector3.new(math.cos(a), 0, -math.sin(a))
	return origem + frente * (3 + d.velocidade * t) + lado * math.sin(t * 3.2 + i * 2.1) * 2.6
end

function Fogo.RedemoinhosDeFogo(uso: Uso)
	local d = Config.Redemoinhos
	local rumo = (uso.alvo - uso.raiz.Position) * Vector3.new(1, 0, 1)
	if rumo.Magnitude < 0.5 then
		rumo = uso.raiz.CFrame.LookVector * Vector3.new(1, 0, 1)
	end
	local giro = math.atan2(-rumo.X, -rumo.Z)
	local origem = chaoEm(uso.raiz.Position)
	proximoId += 1
	local numero = proximoId
	Efeito:FireAllClients("Redemoinhos", { id = numero, autor = uso.jogador, origem = origem, giro = giro })
	task.spawn(function()
		local fortes: { [number]: boolean } = {}
		local antes: { [number]: Vector3 } = {}
		local contou = false
		for passo = 1, math.floor(d.duracao / d.intervalo) do
			task.wait(d.intervalo)
			local feridos: { Model } = {}
			for i = 1, d.quantos do
				local onde = lugarDoRedemoinho(origem, giro, i, passo * d.intervalo) + Vector3.new(0, 3, 0)
				if not fortes[i] and atravessaMuro(antes[i] or origem + Vector3.new(0, 3, 0), onde) then
					fortes[i] = true
					Efeito:FireAllClients("RedemoinhoCresce", { id = numero, i = i })
				end
				antes[i] = onde
				local escala = if fortes[i] then 1 + d.reforcoDoMuro else 1
				for _, modelo in Combate.alvosNoRaio(onde, d.raio * escala) do
					-- Dois redemoinhos juntos não somam no mesmo instante.
					if not table.find(feridos, modelo) and Combate.ferir(uso.jogador, modelo, d.dano * escala, LARANJA) then
						table.insert(feridos, modelo)
						Combate.queimar(uso.jogador, modelo)
					end
				end
			end
			if #feridos > 0 and not contou then
				contou = true
				Combate.contarAcerto(uso.jogador, "RedemoinhosDeFogo")
			end
		end
	end)
end

function Fogo.RugidoDoLeao(uso: Uso)
	local d = Config.RugidoDoLeao
	local rumo = (uso.alvo - uso.raiz.Position) * Vector3.new(1, 0, 1)
	local direcao = if rumo.Magnitude > 0.5 then rumo.Unit else uso.raiz.CFrame.LookVector
	local origem = uso.raiz.Position
	Efeito:FireAllClients("Rugido", { autor = uso.jogador, origem = origem, direcao = direcao, duracao = d.golpes * d.intervalo + 0.25 })
	local function sopro(dano: number, cor: Color3): boolean
		local acertou = false
		for _, modelo in Combate.alvosNoRaio(origem, d.alcance) do
			local ate = (modelo:GetPivot().Position - origem) * Vector3.new(1, 0, 1)
			-- Alvo grande conta mesmo com o centro fora do leque.
			local folga = math.deg(math.atan((if modelo:GetAttribute("Chefe") then 4.5 else 1.5) / math.max(1, ate.Magnitude)))
			if ate.Magnitude < 5 or math.deg(ate.Unit:Angle(direcao)) < d.angulo / 2 + folga then
				if Combate.ferir(uso.jogador, modelo, dano, cor) then
					Combate.queimar(uso.jogador, modelo)
					acertou = true
				end
			end
		end
		return acertou
	end
	task.delay(d.preparo, function()
		repetir(uso, "RugidoDoLeao", d.golpes * d.intervalo + 0.01, d.intervalo, function()
			return sopro(d.dano, LARANJA)
		end)
		task.delay(d.golpes * d.intervalo + 0.1, sopro, d.danoFinal, AMARELO)
	end)
end

local function estourarFenix(uso: Uso)
	local d = Config.EscudoDaFenix
	local resto = (uso.personagem:GetAttribute("Escudo") :: number?) or 0
	uso.personagem:SetAttribute("FenixAtiva", nil)
	uso.personagem:SetAttribute("FenixAte", nil)
	uso.personagem:SetAttribute("Escudo", 0)
	local onde = uso.raiz.Position
	Efeito:FireAllClients("FenixEstoura", { ponto = onde, raio = d.raio })
	if ferirArea(uso, onde, d.raio, d.dano + resto * d.danoPorEscudo, AMARELO) then
		Combate.contarAcerto(uso.jogador, "FenixEstoura")
	end
end

-- Cura enquanto durar. Estoura no fim, no segundo toque ou quando quebra.
function Fogo.EscudoDaFenix(uso: Uso)
	local d = Config.EscudoDaFenix
	local fim = os.clock() + d.duracao
	uso.personagem:SetAttribute("Escudo", d.escudo)
	uso.personagem:SetAttribute("FenixAte", fim)
	uso.personagem:SetAttribute("FenixAtiva", true)
	Efeito:FireAllClients("Fenix", { autor = uso.jogador, quem = uso.personagem, duracao = d.duracao })
	Combate.manterCombo(uso.jogador, "EscudoDaFenix")
	task.spawn(function()
		local curaEm = os.clock() + d.intervalo
		while os.clock() < fim and ((uso.personagem:GetAttribute("Escudo") :: number?) or 0) > 0 do
			task.wait(0.05)
			if uso.personagem:GetAttribute("FenixAte") ~= fim then
				return
			end
			if os.clock() >= curaEm then
				curaEm += d.intervalo
				local humanoide = uso.personagem:FindFirstChildOfClass("Humanoid")
				if humanoide and humanoide.Health > 0 then
					humanoide.Health = math.min(humanoide.MaxHealth, humanoide.Health + d.cura)
				end
			end
		end
		if uso.personagem.Parent and uso.personagem:GetAttribute("FenixAte") == fim then
			estourarFenix(uso)
		end
	end)
end

function Fogo.Encarnacao(uso: Uso)
	local d = Config.Encarnacao
	local desde = workspace:GetServerTimeNow()
	uso.personagem:SetAttribute("EncarnadoDesde", desde)
	Efeito:FireAllClients("Encarnacao", { autor = uso.jogador, quem = uso.personagem, duracao = d.duracao, passo = d.passo, raio = d.raio })
	repetir(uso, "Encarnacao", d.duracao, 1, function()
		local humanoide = uso.personagem:FindFirstChildOfClass("Humanoid")
		if not uso.personagem.Parent or not humanoide or humanoide.Health <= 0 then
			return false
		end
		return ferirArea(uso, uso.raiz.Position, d.raio, d.danoDaAura, LARANJA)
	end)
	task.delay(d.duracao, function()
		if uso.personagem:GetAttribute("EncarnadoDesde") == desde then
			uso.personagem:SetAttribute("EncarnadoDesde", nil)
		end
	end)
end

-- Habilidades que fazem outra coisa quando você aperta de novo.
local Segundo: { [string]: { ativo: string, usar: (Uso) -> () } } = {
	BolaDeFogo = { ativo = "BolaNoAr", usar = function(uso: Uso)
		local minha = noAr[uso.jogador]
		if minha then
			minha.explodir()
		else
			uso.personagem:SetAttribute("BolaNoAr", nil)
		end
	end },
	AsasDeBrasa = { ativo = "AsasAtivas", usar = mergulhar },
	MantoDeBrasas = { ativo = "MantoAtivo", usar = dispararCacos },
	EscudoDaFenix = { ativo = "FenixAtiva", usar = estourarFenix },
}

Players.PlayerRemoving:Connect(function(jogador)
	tiros[jogador] = nil
	noAr[jogador] = nil
end)

return { usar = Fogo, segundo = Segundo, chaoEm = chaoEm, semJogadores = semJogadores }
