--!strict
-- Iron, o Colosso de Ferro. A armadura segura metade do dano. Quando ele bate
-- num pilar, fica tonto, as placas abrem e o coração de ferro aparece.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Combate = require(script.Parent.Combate)
local Chefe = require(script.Parent.Chefe)
local C = Config.Iron
local B = Chefe.novo("Iron", C)

local modelo, raiz, sorteio = B.modelo, B.raiz, B.sorteio
local efeito, avisar, acao, plano, chao = B.efeito, B.avisar, B.acao, B.plano, B.chao
local limitar, colocar, escolherAlvo, interrompido = B.limitar, B.colocar, B.escolherAlvo, B.interrompido
local ferirPerto, ferirLeque, rumoAte = B.ferirPerto, B.ferirLeque, B.rumoAte

local Iron = {}

local fortaleza = workspace:WaitForChild("Fortaleza")
type Pilar = { modelo: Model, onde: Vector3, inteiro: boolean }
local pilares: { Pilar } = {}
for i = 1, 6 do
	local pilar = fortaleza:WaitForChild("Pilar" .. i) :: Model
	table.insert(pilares, { modelo = pilar, onde = plano(pilar:GetBoundingBox().Position), inteiro = true })
end

local function mostrarPilar(pilar: Pilar, inteiro: boolean)
	pilar.inteiro = inteiro
	for _, parte in pilar.modelo:GetChildren() do
		if parte:IsA("BasePart") then
			parte.Transparency = if inteiro then 0 else 1
			parte.CanCollide = inteiro
			parte.CanQuery = inteiro
		end
	end
end

local function erguerPilares()
	for _, pilar in pilares do
		mostrarPilar(pilar, true)
	end
end

local function atordoar()
	modelo:SetAttribute("Exposto", true)
	acao("Tonto")
	efeito("Exposto", { chefe = modelo, tempo = C.tonto })
	avisar("O coração de ferro está exposto! Ataque agora!", 2.5)
	local fim = os.clock() + C.tonto
	while os.clock() < fim and not interrompido() do
		task.wait(0.05)
	end
	modelo:SetAttribute("Exposto", false)
	acao("Andando")
end

local function chamasNoChao(onde: Vector3)
	efeito("Brasas", { ponto = onde, raio = C.rastro.raio, vida = C.rastro.vida })
	task.spawn(function()
		task.wait(0.4)
		for _ = 1, math.floor(C.rastro.vida / 0.6) do
			if interrompido() then
				return
			end
			ferirPerto(onde, C.rastro.raio, C.rastro.dano)
			task.wait(0.6)
		end
	end)
end

-- Investida longa. Só um pilar inteiro consegue parar o Iron.
local function investida(fase: number): boolean
	local alvo = escolherAlvo()
	if not alvo then
		return false
	end
	local v = C.investida
	local aviso = if fase == 2 then v.aviso * 0.8 else v.aviso
	local direcao = rumoAte(alvo)
	colocar(plano(raiz.Position), direcao)
	acao("Preparar")
	efeito("AvisoLinha", { origem = chao(raiz.Position), direcao = direcao, distancia = v.distancia, largura = v.largura * B.escala(), tempo = aviso })
	efeito("Raspar", { chefe = modelo, tempo = aviso })
	task.wait(aviso)
	if interrompido() then
		return false
	end
	local batido: Pilar? = nil
	local ultimaChama = plano(raiz.Position)
	B.correr(direcao, v.distancia, v.dano, v.velocidade, v.largura, function(ponto)
		if fase == 2 and (ponto - ultimaChama).Magnitude > 7 then
			ultimaChama = ponto
			chamasNoChao(chao(ponto))
		end
		for _, pilar in pilares do
			if pilar.inteiro and (pilar.onde - (ponto + direcao * 4)).Magnitude < 6.5 then
				batido = pilar
				return true
			end
		end
		return false
	end)
	local pilar = batido
	if pilar and not interrompido() then
		mostrarPilar(pilar, false)
		efeito("PilarQuebrado", { ponto = pilar.onde + Vector3.new(0, 4, 0), direcao = direcao })
		atordoar()
		return true
	end
	acao("Cansado")
	task.wait(0.6)
	return false
end

-- Cabeçadas curtas para quem fica na frente dele.
local function cabecadas()
	local alvo = escolherAlvo()
	for i = 1, 2 do
		if not alvo or not alvo.Parent or interrompido() then
			break
		end
		local c = C.cabecada
		local direcao = rumoAte(alvo)
		local alcance = c.alcance * (if i == 2 then 1.35 else 1)
		colocar(plano(raiz.Position), direcao)
		acao("Preparar")
		efeito("AvisoLeque", { origem = chao(raiz.Position), direcao = direcao, alcance = alcance, angulo = c.angulo, tempo = c.aviso })
		task.wait(c.aviso)
		if interrompido() then
			break
		end
		acao("Golpe")
		ferirLeque(raiz.Position, direcao, alcance, c.angulo, if i == 2 then c.danoFinal else c.dano)
		efeito("Cabecada", { ponto = chao(raiz.Position) + direcao * alcance * 0.6, raio = alcance * 0.5 })
		local andou = 0
		while andou < 8 do
			local passo = 70 * RunService.Heartbeat:Wait()
			andou += passo
			colocar(limitar(plano(raiz.Position) + direcao * passo), direcao)
		end
	end
	acao("Cansado")
	task.wait(0.6)
end

-- Pisão: anéis de choque correm pelo chão. Pule por cima.
local function pisao(aneis: number)
	local p = C.pisao
	acao("Empinar")
	efeito("AvisoCirculo", { ponto = chao(raiz.Position), raio = p.raio, tempo = p.aviso })
	avisar("Pule as ondas!", 1.4)
	task.wait(p.aviso)
	if interrompido() then
		return
	end
	acao("Golpe")
	local centro = chao(raiz.Position)
	efeito("Pancada", { ponto = centro, raio = p.raio, tema = "ferro" })
	ferirPerto(centro, p.raio, p.dano)
	for i = 1, aneis do
		if interrompido() then
			break
		end
		if i > 1 then
			acao("Empinar")
			task.wait(0.45)
			acao("Golpe")
			efeito("Tremor", { ponto = centro, forca = 0.9 })
		end
		efeito("OndaDeChoque", { ponto = centro, velocidade = p.velocidade, alcance = p.alcance })
		task.spawn(function()
			local r = p.raio * 0.5
			local feridos: { Model } = {}
			while r < p.alcance and not interrompido() do
				local antes = r
				r += p.velocidade * RunService.Heartbeat:Wait()
				for _, personagem in B.jogadoresNaArena() do
					local onde = personagem:GetPivot().Position
					local distancia = plano(onde - centro).Magnitude
					if distancia > antes - 1 and distancia < r + 1 and onde.Y - C.centro.Y < p.altura and not table.find(feridos, personagem) then
						table.insert(feridos, personagem)
						Combate.ferirJogador(personagem, p.danoDaOnda, modelo)
					end
				end
			end
		end)
		task.wait(0.35)
	end
	task.wait(1)
end

-- Rugido: pedaços de ferro em brasa caem sobre os jogadores.
local function chuvaDeFerro(quantos: number)
	local f = C.chuva
	acao("Uivo")
	efeito("Tremor", { ponto = raiz.Position, forca = 1 })
	task.wait(0.6)
	for i = 1, quantos do
		if interrompido() then
			break
		end
		local alvo = escolherAlvo()
		local perto = if alvo and i % 2 == 1 then plano(alvo:GetPivot().Position) else plano(C.centro) + Vector3.new(sorteio:NextNumber(-30, 30), 0, sorteio:NextNumber(-30, 30))
		local onde = chao(limitar(perto + Vector3.new(sorteio:NextNumber(-3, 3), 0, sorteio:NextNumber(-3, 3))))
		efeito("AvisoCirculo", { ponto = onde, raio = f.raio, tempo = f.aviso })
		efeito("FerroCaindo", { ponto = onde, raio = f.raio, tempo = f.aviso })
		task.delay(f.aviso, function()
			if not interrompido() then
				ferirPerto(onde, f.raio, f.dano)
			end
		end)
		task.wait(0.22)
	end
	task.wait(0.9)
end

-- Rachaduras em brasa que se abrem em leque.
local function fissuras(quantas: number)
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	local g = C.fissura
	local direcao = rumoAte(alvo)
	local origem = chao(raiz.Position)
	colocar(plano(raiz.Position), direcao)
	acao("Empinar")
	local linhas: { Vector3 } = {}
	for i = 1, quantas do
		local linha: Vector3 = CFrame.Angles(0, math.rad((i - (quantas + 1) / 2) * 26), 0):VectorToWorldSpace(direcao)
		table.insert(linhas, linha)
		efeito("AvisoLinha", { origem = origem, direcao = linha, distancia = g.alcance, largura = g.largura, tempo = g.aviso })
	end
	task.wait(g.aviso)
	if interrompido() then
		return
	end
	acao("Golpe")
	efeito("Fissura", { origem = origem, linhas = linhas, velocidade = g.velocidade, alcance = g.alcance, largura = g.largura })
	task.spawn(function()
		local andou = 0
		local feridos: { Model } = {}
		while andou < g.alcance and not interrompido() do
			andou += g.velocidade * RunService.Heartbeat:Wait()
			for _, linha in linhas do
				ferirPerto(origem + linha * andou, g.largura / 2 + 1.2, g.dano, feridos)
			end
		end
	end)
	task.wait(1.1)
end

local function segundaFase()
	modelo:SetAttribute("Vulneravel", false)
	acao("Uivo")
	avisar("O coração de Iron entra em brasa!")
	efeito("Transformar", { ponto = plano(raiz.Position) + Vector3.new(0, 4, 0), tema = "ferro" })
	task.wait(1.2)
	B.mudarEscala(C.escalaDaFase2)
	erguerPilares()
	efeito("Pancada", { ponto = chao(raiz.Position), raio = 18, tema = "ferro" })
	task.wait(1)
	if not interrompido() then
		modelo:SetAttribute("Vulneravel", true)
	end
end

local semPilar = 0
local function rodada(fase: number, _contador: number)
	-- Se todos os pilares caíram, eles voltam para a luta não travar.
	local inteiros = 0
	for _, pilar in pilares do
		if pilar.inteiro then
			inteiros += 1
		end
	end
	if inteiros == 0 then
		erguerPilares()
		efeito("Tremor", { ponto = C.centro, forca = 1 })
	end
	local perto = B.distanciaDoAlvo() < 20 * B.escala()
	local qual = B.sortear({
		investida = 4 + semPilar,
		cabecadas = if perto then 4 else 0.5,
		pisao = 3,
		chuva = 2.5,
		fissuras = 3,
	})
	if qual == "investida" then
		local bateu = investida(fase)
		if fase == 2 and not bateu and not interrompido() then
			bateu = investida(fase)
		end
		semPilar = if bateu then 0 else semPilar + 1
	elseif qual == "cabecadas" then
		cabecadas()
	elseif qual == "pisao" then
		pisao(if fase == 2 then 3 else 1)
	elseif qual == "chuva" then
		chuvaDeFerro(if fase == 2 then 14 else 8)
	else
		fissuras(if fase == 2 then 5 else 3)
	end
end

function Iron.iniciar()
	modelo:SetAttribute("Armadura", C.armadura)
	B.iniciar(segundaFase, rodada, erguerPilares)
end

return Iron
