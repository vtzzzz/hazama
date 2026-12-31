--!strict
-- Magia de Trovão. Três golpes no mesmo alvo soltam uma Descarga extra.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Hazama.Config)
local Combate = require(script.Parent.Combate)
local Fogo = require(script.Parent.Fogo)
local Efeito = ReplicatedStorage.Remotes.Efeito
local C = Config.Trovao

type Uso = { jogador: Player, personagem: Model, raiz: BasePart, origem: Vector3, alvo: Vector3, carga: number, giro: number, triplo: boolean? }

local CIANO = Color3.fromRGB(120, 215, 255)
local VIOLETA = Color3.fromRGB(196, 150, 255)
local sorteio = Random.new()

type Marca = { n: number, quando: number }
local marcas: { [Player]: { [Model]: Marca } } = {}

-- Cada golpe carrega o alvo. No terceiro, a carga explode.
-- "automatico": dano que bate sozinho (orbes, fio, nuvem...). Conta para a Descarga, mas não gasta a Sobrecarga.
local function atingir(uso: Uso, modelo: Model, dano: number, conta: boolean, automatico: boolean?): boolean
	-- Sobrecarga: o primeiro uso que acerta vale o triplo, em todos que ele pegar.
	if conta and not automatico and (uso.triplo or uso.personagem:GetAttribute("Sobrecarregado")) and Combate.podeFerir(uso.jogador, modelo) then
		uso.triplo = true
		uso.personagem:SetAttribute("Sobrecarregado", nil)
		dano *= C.sobrecarga.vezes
		Efeito:FireAllClients("SobrecargaGolpe", { quem = modelo })
	end
	if not Combate.ferir(uso.jogador, modelo, dano, CIANO) then
		return false
	end
	if not conta then
		return true
	end
	local minhas = marcas[uso.jogador]
	if not minhas then
		minhas = {}
		marcas[uso.jogador] = minhas
	end
	local agora = os.clock()
	local antiga: Marca? = minhas[modelo]
	local marca: Marca = if antiga and agora - antiga.quando <= C.descarga.memoria then antiga else { n = 0, quando = agora }
	minhas[modelo] = marca
	marca.n += if uso.personagem:GetAttribute("FuriaAtiva") then 2 else 1
	marca.quando = agora
	if marca.n >= 3 then
		marca.n = 0
		task.delay(0.15, function()
			if modelo.Parent and Combate.ferir(uso.jogador, modelo, C.descarga.dano, VIOLETA) then
				Efeito:FireAllClients("Descarga", { quem = modelo })
			end
		end)
	else
		Efeito:FireAllClients("Estatica", { quem = modelo, n = math.min(2, marca.n) })
	end
	return true
end

local function centro(modelo: Model): Vector3
	return modelo:GetPivot().Position
end

local function maisPerto(uso: Uso, onde: Vector3, raio: number, fora: { Model }): Model?
	local melhor: Model?, menor = nil :: Model?, math.huge
	for _, modelo in Combate.alvosNoRaio(onde, raio) do
		local distancia = (centro(modelo) - onde).Magnitude
		if distancia < menor and not table.find(fora, modelo) and Combate.podeFerir(uso.jogador, modelo) then
			melhor, menor = modelo, distancia
		end
	end
	return melhor
end

local Trovao: { [string]: (Uso) -> () } = {}

-- Raio instantâneo: acerta no mesmo momento em que sai.
function Trovao.Faisca(uso: Uso)
	local d = C.faisca
	local caminho = uso.alvo - uso.origem
	local direcao = if caminho.Magnitude > 0.1 then caminho.Unit else uso.raiz.CFrame.LookVector
	local alvo = maisPerto(uso, uso.origem, 2, {})
	local ate = uso.origem + direcao * d.alcance
	if alvo then
		ate = centro(alvo)
	else
		local achado = workspace:Spherecast(uso.origem, d.raio, direcao * d.alcance, Fogo.semJogadores())
		if achado then
			ate = achado.Position
			alvo = (Combate.dono(achado.Instance))
		end
	end
	Efeito:FireAllClients("Faisca", { autor = uso.jogador, ate = ate })
	if alvo and atingir(uso, alvo, d.dano, true) then
		Combate.contarAcerto(uso.jogador, "Faisca")
	end
end

-- Pula de inimigo em inimigo. Sozinho, o alvo recebe os pulos que sobraram, mais fracos.
function Trovao.RaioEmCadeia(uso: Uso)
	local d = C.cadeia
	local atual = maisPerto(uso, uso.alvo, 9, {})
	Efeito:FireAllClients("Cadeia", { autor = uso.jogador, ate = if atual then centro(atual) else uso.alvo, pulo = 0 })
	if not atual then
		return
	end
	local feitos: { Model } = {}
	local dano = d.dano
	local acertou = false
	for pulo = 1, d.pulos do
		if not atual or not atual.Parent then
			break
		end
		acertou = atingir(uso, atual, dano, true) or acertou
		if not table.find(feitos, atual) then
			table.insert(feitos, atual)
		end
		task.wait(d.espera)
		local de = centro(atual)
		local proximo = maisPerto(uso, de, d.salto, feitos)
		if not proximo and #feitos > 1 then
			break
		end
		dano *= if proximo then d.queda else d.quedaSozinho
		proximo = proximo or atual
		if pulo < d.pulos and proximo and proximo.Parent and (Combate.podeFerir(uso.jogador, proximo)) then
			Efeito:FireAllClients("Cadeia", { de = de, ate = centro(proximo), pulo = pulo, volta = proximo == atual })
		else
			break
		end
		atual = proximo
	end
	if acertou then
		Combate.contarAcerto(uso.jogador, "RaioEmCadeia")
	end
end

function Trovao.CampoEstatico(uso: Uso)
	local d = C.campo
	local chao = Fogo.chaoEm(uso.alvo)
	Efeito:FireAllClients("Campo", { autor = uso.jogador, ponto = chao, raio = d.raio, duracao = d.duracao })
	task.spawn(function()
		local contou = false
		for vez = 1, math.floor(d.duracao / d.intervalo) do
			task.wait(d.intervalo)
			local pegos: { Model } = {}
			for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
				-- Um choque a cada três conta para a Descarga.
				if atingir(uso, modelo, d.dano, vez % 3 == 1, true) then
					modelo:SetAttribute("EstaticoAte", os.clock() + d.lento)
					table.insert(pegos, modelo)
				end
			end
			if #pegos > 0 then
				Efeito:FireAllClients("ChoqueNoCampo", { quem = pegos })
				if not contou then
					contou = true
					Combate.contarAcerto(uso.jogador, "CampoEstatico")
				end
			end
		end
	end)
end

-- Quem tocar na grade leva choque. No fim, a gaiola se fecha.
function Trovao.GaiolaDeRaios(uso: Uso)
	local d = C.gaiola
	local chao = Fogo.chaoEm(uso.alvo)
	Efeito:FireAllClients("Gaiola", { autor = uso.jogador, ponto = chao, raio = d.raio, duracao = d.duracao })
	task.spawn(function()
		task.wait(0.25)
		local acertou = false
		for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
			if atingir(uso, modelo, d.dano, true) then
				acertou = true
				modelo:SetAttribute("EstaticoAte", os.clock() + 1.2)
			end
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, "GaiolaDeRaios")
		end
		local livreEm: { [Model]: number } = {}
		local fim = os.clock() + d.duracao
		while os.clock() < fim do
			task.wait(0.1)
			for _, modelo in Combate.alvosNoRaio(chao, d.raio + 4) do
				local fora = (centro(modelo) - chao) * Vector3.new(1, 0, 1)
				local largura = if modelo:GetAttribute("Chefe") then 4 else 1.8
				if math.abs(fora.Magnitude - d.raio) < largura and os.clock() >= (livreEm[modelo] or 0) and atingir(uso, modelo, d.danoDaGrade, true, true) then
					livreEm[modelo] = os.clock() + d.intervaloDaGrade
					modelo:SetAttribute("EstaticoAte", os.clock() + 1.2)
					local lado = if fora.Magnitude > 0.1 then fora.Unit else Vector3.xAxis
					Efeito:FireAllClients("ChoqueNaGrade", { quem = modelo, ponto = chao + lado * d.raio })
				end
			end
		end
		for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
			atingir(uso, modelo, d.danoFinal, true, true)
		end
	end)
end

-- Teleporte curto na direção em que o mago anda. Troveja na saída e na chegada.
function Trovao.PassoDoTrovao(uso: Uso)
	local d = C.passo
	local de = uso.raiz.Position
	local direcao = CFrame.Angles(0, uso.giro, 0).LookVector
	local parede = workspace:Spherecast(de, 1.4, direcao * d.distancia, Fogo.semJogadores())
	local anda = if parede then math.max(0, parede.Distance - 1.5) else d.distancia
	local ate = de + direcao * anda
	uso.personagem:SetAttribute("InvulneravelAte", math.max((uso.personagem:GetAttribute("InvulneravelAte") :: number?) or 0, os.clock() + d.protecao))
	Efeito:FireAllClients("Passo", { autor = uso.jogador, quem = uso.personagem, de = de, ate = ate, raio = d.raio })
	local acertou = false
	local feridos: { Model } = {}
	-- Fere também quem estava no meio do caminho.
	for passo = 0, 6 do
		for _, modelo in Combate.alvosNoRaio(de:Lerp(ate, passo / 6), if passo == 0 or passo == 6 then d.raio else 4) do
			if not table.find(feridos, modelo) and atingir(uso, modelo, d.dano, true) then
				table.insert(feridos, modelo)
				acertou = true
			end
		end
	end
	if acertou then
		Combate.contarAcerto(uso.jogador, "PassoDoTrovao")
	end
end

function Trovao.SentencaDoTrovao(uso: Uso)
	local d = C.sentenca
	local chao = Fogo.chaoEm(uso.alvo)
	Efeito:FireAllClients("Sentenca", { autor = uso.jogador, ponto = chao, raio = d.raio, espera = d.espera })
	task.delay(d.espera, function()
		local acertou = false
		for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
			local lento = ((modelo:GetAttribute("EstaticoAte") :: number?) or 0) > os.clock()
			if atingir(uso, modelo, d.dano * (if lento then 1 + d.bonusEstatico else 1), true) then
				acertou = true
			end
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, "SentencaDoTrovao")
		end
		-- Raios menores que ainda caem por perto.
		for _ = 1, d.ecos do
			task.wait(0.16)
			local a, r = sorteio:NextNumber(0, 2 * math.pi), sorteio:NextNumber(0, d.raio)
			local onde = chao + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			Efeito:FireAllClients("Eco", { ponto = onde })
			for _, modelo in Combate.alvosNoRaio(onde, d.raioDoEco) do
				atingir(uso, modelo, d.danoDoEco, false)
			end
		end
	end)
end

------------------------------------------------------------ kit de 30/12/2026
local proximoId = 0
local function novoId(): number
	proximoId += 1
	return proximoId
end

local function rumoDe(uso: Uso): Vector3
	local caminho = uso.alvo - uso.origem
	return if caminho.Magnitude > 0.1 then caminho.Unit else uso.raiz.CFrame.LookVector
end

-- Até onde um tiro vai antes de bater no cenário. Inimigos não contam.
local function livreAte(de: Vector3, direcao: Vector3, alcance: number): number
	local achado = workspace:Spherecast(de, 0.6, direcao * alcance, Fogo.semJogadores())
	if achado and not Combate.dono(achado.Instance) then
		return achado.Distance
	end
	return alcance
end

-- Garras e botas de raio.
function Trovao.FeraDoTrovao(uso: Uso)
	local d = C.furia
	local vez = novoId()
	uso.personagem:SetAttribute("FuriaAtiva", true)
	uso.personagem:SetAttribute("FuriaVez", vez)
	Efeito:FireAllClients("Furia", { autor = uso.jogador, quem = uso.personagem, duracao = d.duracao })
	Combate.manterCombo(uso.jogador, "FeraDoTrovao")
	task.delay(d.duracao, function()
		if uso.personagem:GetAttribute("FuriaVez") == vez then
			uso.personagem:SetAttribute("FuriaAtiva", nil)
		end
	end)
end

-- Suprema: o céu fecha, e só então os raios começam. Termina com um golpe em toda a área.
function Trovao.NuvemDeTempestade(uso: Uso)
	local d = C.nuvem
	local chao = Fogo.chaoEm(uso.alvo)
	Efeito:FireAllClients("Nuvem", { autor = uso.jogador, ponto = chao, raio = d.raio, duracao = d.duracao, fecha = d.fecha })
	task.spawn(function()
		task.wait(d.fecha)
		local contou = false
		local function cair(onde: Vector3, raio: number, dano: number)
			for _, modelo in Combate.alvosNoRaio(onde, raio) do
				if atingir(uso, modelo, dano, true, true) then
					modelo:SetAttribute("EstaticoAte", os.clock() + 0.8)
					if not contou then
						contou = true
						Combate.contarAcerto(uso.jogador, "NuvemDeTempestade")
					end
				end
			end
		end
		for vez = 1, math.floor(d.duracao / d.intervalo) do
			local presas: { Model } = {}
			for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
				if Combate.podeFerir(uso.jogador, modelo) then
					table.insert(presas, modelo)
				end
			end
			for k = 1, d.porVez do
				-- O primeiro raio procura alguém, uma vez sim, outra não. O resto cai ao acaso.
				local onde: Vector3
				if k == 1 and #presas > 0 and vez % 2 == 1 then
					onde = Fogo.chaoEm(centro(presas[(vez // 2) % #presas + 1]))
				else
					local a, r = sorteio:NextNumber(0, 2 * math.pi), math.sqrt(sorteio:NextNumber()) * d.raio * 0.95
					onde = chao + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
				end
				Efeito:FireAllClients("RaioDaNuvem", { ponto = onde, raio = d.raioDoGolpe })
				cair(onde, d.raioDoGolpe, d.dano)
			end
			task.wait(d.intervalo)
		end
		Efeito:FireAllClients("NuvemFim", { ponto = chao, raio = d.raio })
		task.wait(0.35)
		cair(chao, d.raio * 0.6, d.danoFinal)
	end)
end

-- A flecha atravessa os inimigos e só para no cenário.
function Trovao.ArcoEletrico(uso: Uso)
	local d, c = C.arco, uso.carga
	local alcance = Config.Habilidades.ArcoEletrico.alcance
	local reto = rumoDe(uso)
	local quantas = if c >= 0.98 then 3 else 1
	local direcoes: { Vector3 } = {}
	for i = 1, quantas do
		local giro = math.rad(d.abertura) * (i - (quantas + 1) / 2)
		local s, k = math.sin(giro), math.cos(giro)
		direcoes[i] = Vector3.new(reto.X * k - reto.Z * s, reto.Y, reto.X * s + reto.Z * k)
	end
	local distancias: { number } = {}
	for i, direcao in direcoes do
		distancias[i] = livreAte(uso.origem, direcao, alcance)
	end
	Efeito:FireAllClients("Flecha", { autor = uso.jogador, origem = uso.origem, direcoes = direcoes, distancias = distancias, velocidade = d.velocidade, forca = c })
	local dano = d.dano + (d.danoCheio - d.dano) * c
	local contou = false
	-- Um inimigo só leva uma das três flechas.
	local feridos: { Model } = {}
	for i, direcao in direcoes do
		task.spawn(function()
			local andou = 0
			while andou < distancias[i] do
				for _, modelo in Combate.alvosNoRaio(uso.origem + direcao * andou, d.raio + c) do
					if not table.find(feridos, modelo) and atingir(uso, modelo, dano, true) then
						table.insert(feridos, modelo)
						if not contou then
							contou = true
							Combate.contarAcerto(uso.jogador, "ArcoEletrico")
						end
					end
				end
				local passo = 0.02
				andou += d.velocidade * passo
				task.wait(passo)
			end
		end)
	end
end

function Trovao.RaioPerseguidor(uso: Uso)
	local d = C.perseguidor
	local id = novoId()
	local alvo = maisPerto(uso, uso.alvo, 12, {}) or maisPerto(uso, uso.raiz.Position, 45, {})
	local onde, direcao = uso.origem, rumoDe(uso)
	Efeito:FireAllClients("Perseguidor", { id = id, autor = uso.jogador, origem = onde, direcao = direcao, quem = alvo, velocidade = d.velocidade, curva = d.curva, vida = d.vida })
	task.spawn(function()
		local fim = os.clock() + d.vida
		while os.clock() < fim do
			local dt = task.wait(0.03)
			local presa: Model? = alvo
			if presa and presa.Parent then
				local falta = centro(presa) - onde
				if falta.Magnitude > 0.1 then
					direcao = direcao:Lerp(falta.Unit, math.min(1, d.curva * dt)).Unit
				end
			end
			onde += direcao * d.velocidade * dt
			for _, modelo in Combate.alvosNoRaio(onde, 2.4) do
				if atingir(uso, modelo, d.dano, true) then
					local tempo = Combate.paralisar(modelo, d.paralisa)
					Efeito:FireAllClients("PerseguidorFim", { id = id, ponto = onde, quem = modelo, tempo = tempo })
					Combate.contarAcerto(uso.jogador, "RaioPerseguidor")
					return
				end
			end
		end
		Efeito:FireAllClients("PerseguidorFim", { id = id, ponto = onde, tempo = 0 })
	end)
end

local function avancar(uso: Uso)
	local d = C.passos
	local de = uso.raiz.Position
	local direcao = CFrame.Angles(0, uso.giro, 0).LookVector
	local parede = workspace:Spherecast(de, 1.4, direcao * d.distancia, Fogo.semJogadores())
	-- Inimigos não seguram o avanço: a graça é passar por dentro.
	local anda = if parede and not Combate.dono(parede.Instance) then math.max(0, parede.Distance - 1.5) else d.distancia
	local ate = de + direcao * anda
	uso.personagem:SetAttribute("InvulneravelAte", math.max((uso.personagem:GetAttribute("InvulneravelAte") :: number?) or 0, os.clock() + d.protecao))
	Efeito:FireAllClients("Passo", { autor = uso.jogador, quem = uso.personagem, de = de, ate = ate, raio = d.raio })
	local feridos: { Model } = {}
	for passo = 0, 6 do
		for _, modelo in Combate.alvosNoRaio(de:Lerp(ate, passo / 6), if passo == 6 then d.raio else 3.5) do
			if not table.find(feridos, modelo) and atingir(uso, modelo, d.dano, true) then
				table.insert(feridos, modelo)
			end
		end
	end
	if #feridos > 0 then
		Combate.contarAcerto(uso.jogador, "PassosRelampago")
	end
end

-- Guarda quantos usos faltam num atributo; ao acabar, ou no fim do tempo, some.
local function abrirJanela(uso: Uso, nome: string, quantos: number, tempo: number)
	local vez = novoId()
	uso.personagem:SetAttribute(nome, quantos)
	uso.personagem:SetAttribute(nome .. "Vez", vez)
	uso.personagem:SetAttribute(nome .. "Livre", os.clock() + 0.15)
	task.delay(tempo, function()
		if uso.personagem:GetAttribute(nome .. "Vez") == vez then
			uso.personagem:SetAttribute(nome, nil)
		end
	end)
end

local function gastar(uso: Uso, nome: string, espera: number): number?
	local resta = uso.personagem:GetAttribute(nome) :: number?
	if not resta or os.clock() < ((uso.personagem:GetAttribute(nome .. "Livre") :: number?) or 0) then
		return nil
	end
	uso.personagem:SetAttribute(nome .. "Livre", os.clock() + espera)
	uso.personagem:SetAttribute(nome, if resta > 1 then resta - 1 else nil)
	return resta
end

function Trovao.PassosRelampago(uso: Uso)
	abrirJanela(uso, "Passos", C.passos.quantos - 1, C.passos.janela)
	avancar(uso)
end

local function outroPasso(uso: Uso)
	if gastar(uso, "Passos", 0.18) then
		avancar(uso)
	end
end

function Trovao.LancasEletricas(uso: Uso)
	abrirJanela(uso, "Lancas", C.lancas.quantas, C.lancas.janela)
	Efeito:FireAllClients("Lancas", { autor = uso.jogador, quem = uso.personagem, quantas = C.lancas.quantas, tempo = C.lancas.janela })
	Combate.manterCombo(uso.jogador, "LancasEletricas")
end

local function arremessar(uso: Uso)
	local d = C.lancas
	local qual = gastar(uso, "Lancas", 0.16)
	if not qual then
		return
	end
	local direcao = rumoDe(uso)
	local id = novoId()
	local alcance = Config.Habilidades.LancasEletricas.alcance
	Efeito:FireAllClients("LancaVoa", { id = id, autor = uso.jogador, quem = uso.personagem, qual = qual, origem = uso.origem, direcao = direcao, velocidade = d.velocidade, alcance = alcance })
	task.spawn(function()
		local onde, andou = uso.origem, 0
		local limite = livreAte(onde, direcao, alcance)
		local bateu = false
		while andou < limite and not bateu do
			for _, modelo in Combate.alvosNoRaio(onde, 1.8) do
				bateu = bateu or Combate.podeFerir(uso.jogador, modelo)
			end
			if not bateu then
				local passo = math.min(d.velocidade * 0.02, limite - andou)
				andou += passo
				onde += direcao * passo
				task.wait(0.02)
			end
		end
		Efeito:FireAllClients("LancaBate", { id = id, ponto = onde, direcao = direcao, raio = d.area })
		local acertou = false
		for _, modelo in Combate.alvosNoRaio(onde, d.area) do
			acertou = atingir(uso, modelo, d.dano, true) or acertou
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, "LancasEletricas")
		end
		-- A lança fica cravada e estoura um instante depois.
		task.wait(d.cravada)
		for _, modelo in Combate.alvosNoRaio(onde, d.area) do
			atingir(uso, modelo, d.danoCravada, false)
		end
	end)
end

function Trovao.AneisDeRaio(uso: Uso)
	local d = C.aneis
	local alvo = maisPerto(uso, uso.alvo, d.busca, {})
	if not alvo then
		Efeito:FireAllClients("AneisVazios", { autor = uso.jogador, ponto = uso.alvo })
		return
	end
	local tempo = Combate.paralisar(alvo, d.paralisa)
	Efeito:FireAllClients("Aneis", { autor = uso.jogador, quem = alvo, duracao = d.paralisa, preso = tempo })
	if atingir(uso, alvo, d.dano, true) then
		Combate.contarAcerto(uso.jogador, "AneisDeRaio")
	end
	task.spawn(function()
		for _ = 1, d.pulsos do
			task.wait(d.paralisa / (d.pulsos + 1))
			if not alvo.Parent then
				return
			end
			atingir(uso, alvo, d.danoPorPulso, false)
		end
		task.wait(d.paralisa / (d.pulsos + 1))
		if alvo.Parent then
			atingir(uso, alvo, d.danoFinal, true, true)
		end
	end)
end

function Trovao.TeiaEletrica(uso: Uso)
	local d = C.teia
	local chao = Fogo.chaoEm(uso.alvo)
	Efeito:FireAllClients("Teia", { autor = uso.jogador, ponto = chao, raio = d.raio, cai = d.cai, duracao = d.paralisa })
	task.delay(d.cai, function()
		local presos: { Model } = {}
		for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
			if atingir(uso, modelo, d.dano, true) then
				Combate.paralisar(modelo, d.paralisa)
				table.insert(presos, modelo)
			end
		end
		if #presos == 0 then
			return
		end
		Combate.contarAcerto(uso.jogador, "TeiaEletrica")
		Efeito:FireAllClients("TeiaPrende", { quem = presos, ponto = chao, duracao = d.paralisa })
		for _ = 1, d.pulsos do
			task.wait(d.paralisa / d.pulsos)
			for _, modelo in presos do
				if modelo.Parent then
					atingir(uso, modelo, d.danoPorPulso, false)
				end
			end
		end
	end)
end

-- Distância, no chão, de um ponto até um trecho de fenda.
local function ateOTrecho(p: Vector3, a: Vector3, b: Vector3): number
	local plano = Vector3.new(1, 0, 1)
	local v, w = (b - a) * plano, (p - a) * plano
	local k = math.clamp((v.X * w.X + v.Z * w.Z) / math.max(0.01, v.X * v.X + v.Z * v.Z), 0, 1)
	return (w - v * k).Magnitude
end

function Trovao.RupturaDoTrovao(uso: Uso)
	local d = C.ruptura
	local chao = Fogo.chaoEm(uso.alvo)
	-- O servidor sorteia as fendas, então todos veem o mesmo desenho.
	local fendas: { { Vector3 } } = {}
	local giro = sorteio:NextNumber(0, 2 * math.pi)
	for i = 1, d.fendas do
		local a = giro + 2 * math.pi * i / d.fendas
		local pontos = { chao }
		local onde = chao
		for _ = 1, 5 do
			a += sorteio:NextNumber(-0.42, 0.42)
			onde += Vector3.new(math.cos(a), 0, math.sin(a)) * d.comprimento / 5
			table.insert(pontos, onde)
		end
		fendas[i] = pontos
	end
	Efeito:FireAllClients("Ruptura", { autor = uso.jogador, ponto = chao, raio = d.raio, espera = d.espera, fendas = fendas, largura = d.largura, duracao = d.duracao })
	task.delay(d.espera, function()
		local acertou = false
		local livreEm: { [Model]: number } = {}
		for _, modelo in Combate.alvosNoRaio(chao, d.raio) do
			if atingir(uso, modelo, d.dano, true) then
				acertou = true
				livreEm[modelo] = os.clock() + d.intervalo
				Combate.derrubar(modelo, d.derruba)
			end
		end
		if acertou then
			Combate.contarAcerto(uso.jogador, "RupturaDoTrovao")
		end
		local fim = os.clock() + d.duracao
		while os.clock() < fim do
			task.wait(0.12)
			for _, modelo in Combate.alvosNoRaio(chao, d.comprimento + 3) do
				local agora = os.clock()
				if agora >= (livreEm[modelo] or 0) then
					local p = centro(modelo)
					local largo = d.largura + (if modelo:GetAttribute("Chefe") then 3 else 0.8)
					-- Quem está voando passa por cima.
					local pisou = p.Y - chao.Y < 9
					local perto = false
					if pisou then
						for _, pontos in fendas do
							for i = 1, #pontos - 1 do
								perto = perto or ateOTrecho(p, pontos[i], pontos[i + 1]) < largo
							end
						end
					end
					if perto and atingir(uso, modelo, d.danoDaFenda, true, true) then
						livreEm[modelo] = agora + d.intervalo
						Combate.derrubar(modelo, d.derruba)
						Efeito:FireAllClients("Tropeco", { quem = modelo, ponto = Vector3.new(p.X, chao.Y, p.Z) })
						if not acertou then
							acertou = true
							Combate.contarAcerto(uso.jogador, "RupturaDoTrovao")
						end
					end
				end
			end
		end
	end)
end

------------------------------------------------------------ segundo kit de 30/12/2026
local function noChaoAte(ponto: Vector3, a: Vector3, b: Vector3): number
	local v = (b - a) * Vector3.new(1, 0, 1)
	local w = (ponto - a) * Vector3.new(1, 0, 1)
	local k = if v.Magnitude < 0.1 then 0 else math.clamp(w:Dot(v) / v:Dot(v), 0, 1)
	return (w - v * k).Magnitude
end

-- O fio: o primeiro toque crava um ponto, o segundo crava o outro e liga a corrente.
local pontas: { [Model]: Vector3 } = {}
local function esticar(uso: Uso, ate: Vector3)
	local d = C.fio
	local a = pontas[uso.personagem]
	if not a then
		return
	end
	pontas[uso.personagem] = nil
	uso.personagem:SetAttribute("FioAberto", nil)
	local v = ate - a
	local b = if v.Magnitude > d.alcance then a + v.Unit * d.alcance else ate
	Efeito:FireAllClients("FioLiga", { autor = uso.jogador, a = a, b = b, duracao = d.duracao })
	task.spawn(function()
		local livreEm: { [Model]: number } = {}
		local contou = false
		local fim = os.clock() + d.duracao
		while os.clock() < fim do
			for _, modelo in Combate.alvosNoRaio((a + b) / 2, (b - a).Magnitude / 2 + 8) do
				local folga = if modelo:GetAttribute("Chefe") then 4 else 1
				if os.clock() >= (livreEm[modelo] or 0) and noChaoAte(centro(modelo), a, b) < d.largura + folga and atingir(uso, modelo, d.dano, true, true) then
					livreEm[modelo] = os.clock() + d.intervalo
					Combate.paralisar(modelo, d.paralisa)
					Efeito:FireAllClients("FioChoque", { a = a, b = b, quem = modelo })
					if not contou then
						contou = true
						Combate.contarAcerto(uso.jogador, "FioCondutor")
					end
				end
			end
			task.wait(0.08)
		end
	end)
end

function Trovao.FioCondutor(uso: Uso)
	local d = C.fio
	local a = Fogo.chaoEm(uso.alvo)
	pontas[uso.personagem] = a
	uso.personagem:SetAttribute("FioAberto", true)
	Efeito:FireAllClients("FioPonta", { autor = uso.jogador, quem = uso.personagem, ponto = a, tempo = d.janela })
	task.delay(d.janela, function()
		-- Sem o segundo ponto, o fio se prende aos pés do mago.
		if pontas[uso.personagem] == a and uso.raiz.Parent then
			esticar(uso, Fogo.chaoEm(uso.raiz.Position))
		end
	end)
end

function Trovao.InversaoDePolaridade(uso: Uso)
	local d = C.polaridade
	local puxa = uso.personagem:GetAttribute("Polaridade") == "Puxar"
	uso.personagem:SetAttribute("Polaridade", if puxa then "Empurrar" else "Puxar")
	local meio = uso.raiz.Position
	Efeito:FireAllClients("Polaridade", { autor = uso.jogador, quem = uso.personagem, ponto = meio, raio = d.raio, puxa = puxa })
	local acertou = false
	for _, modelo in Combate.alvosNoRaio(meio, d.raio) do
		if atingir(uso, modelo, d.dano, true) then
			acertou = true
			local fora = (centro(modelo) - meio) * Vector3.new(1, 0, 1)
			local rumo = if fora.Magnitude > 0.5 then fora.Unit else uso.raiz.CFrame.LookVector
			Combate.deslocar(modelo, meio + rumo * (if puxa then d.perto else fora.Magnitude + d.forca), d.tempo, d.atordoa)
		end
	end
	if acertou then
		Combate.contarAcerto(uso.jogador, "InversaoDePolaridade")
	end
end

function Trovao.Sobrecarga(uso: Uso)
	local d = C.sobrecarga
	local vez = novoId()
	uso.personagem:SetAttribute("Sobrecarregado", true)
	uso.personagem:SetAttribute("SobrecargaVez", vez)
	Efeito:FireAllClients("Sobrecarga", { autor = uso.jogador, quem = uso.personagem, duracao = d.janela, dor = d.tempoDoDano })
	Combate.manterCombo(uso.jogador, "Sobrecarga")
	task.delay(d.janela, function()
		if uso.personagem:GetAttribute("SobrecargaVez") == vez then
			uso.personagem:SetAttribute("Sobrecarregado", nil)
		end
	end)
	task.spawn(function()
		for _ = 1, math.floor(d.tempoDoDano / d.intervalo) do
			task.wait(d.intervalo)
			local humanoide = uso.personagem:FindFirstChildOfClass("Humanoid")
			if not humanoide or humanoide.Health <= 0 then
				return
			end
			-- O preço dói, mas não mata.
			humanoide.Health = math.max(math.min(humanoide.Health, 1), humanoide.Health - d.danoProprio)
		end
	end)
end

function Trovao.OrbesEletricas(uso: Uso)
	local d = C.orbes
	local vez = novoId()
	uso.personagem:SetAttribute("OrbesVez", vez)
	Efeito:FireAllClients("OrbesEletricas", { autor = uso.jogador, quem = uso.personagem, vez = vez, duracao = d.duracao, quantos = d.quantos, raio = d.raio, giro = d.giro })
	Combate.manterCombo(uso.jogador, "OrbesEletricas")
	task.spawn(function()
		local livreEm: { [Model]: number } = {}
		local contou = false
		local fim = os.clock() + d.duracao
		while os.clock() < fim and uso.raiz.Parent and uso.personagem:GetAttribute("OrbesVez") == vez do
			for _, modelo in Combate.alvosNoRaio(uso.raiz.Position, d.raio + d.alcance) do
				if os.clock() >= (livreEm[modelo] or 0) and atingir(uso, modelo, d.dano, true, true) then
					livreEm[modelo] = os.clock() + d.intervalo
					Efeito:FireAllClients("OrbeChoque", { quem = uso.personagem, alvo = modelo })
					if not contou then
						contou = true
						Combate.contarAcerto(uso.jogador, "OrbesEletricas")
					end
				end
			end
			task.wait(0.1)
		end
	end)
end

local Segundo: { [string]: { ativo: string, usar: (Uso) -> () } } = {
	PassosRelampago = { ativo = "Passos", usar = outroPasso },
	LancasEletricas = { ativo = "Lancas", usar = arremessar },
	FioCondutor = { ativo = "FioAberto", usar = function(uso: Uso)
		esticar(uso, Fogo.chaoEm(uso.alvo))
	end },
}

Players.PlayerRemoving:Connect(function(jogador)
	marcas[jogador] = nil
end)

return { usar = Trovao, segundo = Segundo }
