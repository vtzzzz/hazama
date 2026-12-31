--!strict
-- Koda, o Guardião das Brumas. Aqui ficam só os ataques dele; o resto está em Chefe.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Chefe = require(script.Parent.Chefe)
local C = Config.Koda
local B = Chefe.novo("Koda", C)

local modelo, raiz, sorteio = B.modelo, B.raiz, B.sorteio
local efeito, avisar, acao, plano, chao = B.efeito, B.avisar, B.acao, B.plano, B.chao
local limitar, colocar, escolherAlvo, interrompido = B.limitar, B.colocar, B.escolherAlvo, B.interrompido
local ferirPerto, ferirLeque, correr, rumoAte = B.ferirPerto, B.ferirLeque, B.correr, B.rumoAte

local Koda = {}

local function investida()
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	local rumo = plano(alvo:GetPivot().Position - raiz.Position)
	local direcao = if rumo.Magnitude > 0.5 then rumo.Unit else raiz.CFrame.LookVector
	colocar(plano(raiz.Position), direcao)
	acao("Preparar")
	efeito("AvisoLinha", { origem = plano(raiz.Position) + Vector3.new(0, C.centro.Y, 0), direcao = direcao, distancia = C.investida.distancia, largura = C.investida.largura * B.escala(), tempo = C.investida.aviso })
	task.wait(C.investida.aviso)
	if interrompido() then
		return
	end
	correr(direcao, C.investida.distancia, C.investida.dano, C.investida.velocidade, C.investida.largura)
	acao("Cansado")
	task.wait(0.8)
end

-- Três patadas seguidas, avançando. A última é mais larga e mais forte.
local function patadas()
	local alvo = escolherAlvo()
	for i = 1, 3 do
		if not alvo or not alvo.Parent or interrompido() then
			break
		end
		local direcao = rumoAte(alvo)
		local ultima = i == 3
		local alcance = C.patada.alcance * B.escala() * (if ultima then 1.3 else 1)
		local angulo = if ultima then 140 else C.patada.angulo
		colocar(plano(raiz.Position), direcao)
		acao(if i % 2 == 1 then "PatadaE" else "PatadaD")
		efeito("AvisoLeque", { origem = chao(raiz.Position), direcao = direcao, alcance = alcance, angulo = angulo, tempo = C.patada.aviso })
		task.wait(C.patada.aviso)
		if interrompido() then
			break
		end
		acao("Golpe")
		ferirLeque(raiz.Position, direcao, alcance, angulo, if ultima then C.patada.danoFinal else C.patada.dano)
		efeito("Patada", { origem = chao(raiz.Position), direcao = direcao, alcance = alcance, angulo = angulo, lado = if i % 2 == 1 then 1 else -1, forte = ultima })
		local avancar = 0
		while avancar < 9 do
			local passo = 60 * RunService.Heartbeat:Wait()
			avancar += passo
			colocar(limitar(plano(raiz.Position) + direcao * passo), direcao)
		end
	end
	acao("Cansado")
	task.wait(0.7)
end

-- Sopro de névoa em leque, girando devagar atrás do alvo.
local function sopro()
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	local alcance = C.sopro.alcance * (1 + (B.escala() - 1) * 0.6)
	local direcao = rumoAte(alvo)
	colocar(plano(raiz.Position), direcao)
	acao("Puxar")
	efeito("AvisoLeque", { origem = chao(raiz.Position), direcao = direcao, alcance = alcance, angulo = C.sopro.angulo, tempo = C.sopro.aviso })
	task.wait(C.sopro.aviso)
	if interrompido() then
		return
	end
	acao("Sopro")
	efeito("Sopro", { duracao = C.sopro.duracao, alcance = alcance, angulo = C.sopro.angulo })
	local tempo, proximo = 0, 0
	while tempo < C.sopro.duracao and not interrompido() do
		tempo += RunService.Heartbeat:Wait()
		if alvo.Parent then
			direcao = direcao:Lerp(rumoAte(alvo), 0.018).Unit
			colocar(plano(raiz.Position), direcao)
		end
		if tempo >= proximo then
			proximo += C.sopro.intervalo
			ferirLeque(raiz.Position, direcao, alcance, C.sopro.angulo, C.sopro.dano)
		end
	end
	acao("Cansado")
	task.wait(0.8)
end

-- Ondas de garra que correm pelo chão em linhas.
local function garras(quantas: number)
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	local g = C.garras
	local direcao = rumoAte(alvo)
	local origem = chao(raiz.Position)
	local linhas: { Vector3 } = {}
	for i = 1, quantas do
		local giro = CFrame.Angles(0, math.rad((i - (quantas + 1) / 2) * 24), 0)
		local linha: Vector3 = giro:VectorToWorldSpace(direcao)
		table.insert(linhas, linha)
	end
	colocar(plano(raiz.Position), direcao)
	acao("Empinar")
	for _, linha in linhas do
		efeito("AvisoLinha", { origem = origem, direcao = linha, distancia = g.alcance, largura = g.largura, tempo = g.aviso })
	end
	task.wait(g.aviso)
	if interrompido() then
		return
	end
	acao("Golpe")
	efeito("Garras", { origem = origem, linhas = linhas, velocidade = g.velocidade, alcance = g.alcance, largura = g.largura })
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
	task.wait(1)
end

-- Corre em volta da arena deixando poças de névoa e termina numa investida.
local function ronda()
	local r = C.ronda
	local fora = plano(raiz.Position - C.centro)
	local angulo = if fora.Magnitude > 1 then math.atan2(fora.Z, fora.X) else 0
	local lado = if sorteio:NextNumber() < 0.5 then 1 else -1
	local raioDaVolta = C.raioDaArena * 0.62
	acao("Investida")
	local tempo, proxima = 0, 0.15
	while tempo < r.duracao and not interrompido() do
		local dt = RunService.Heartbeat:Wait()
		tempo += dt
		angulo += lado * r.velocidade / raioDaVolta * dt
		local destino = plano(C.centro) + Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * raioDaVolta
		local caminho = destino - plano(raiz.Position)
		local passo = math.min(caminho.Magnitude, r.velocidade * 1.15 * dt)
		if caminho.Magnitude > 0.05 then
			colocar(plano(raiz.Position) + caminho.Unit * passo, caminho)
		end
		if tempo >= proxima then
			proxima += 0.26
			local onde = chao(raiz.Position)
			efeito("Poca", { ponto = onde, raio = r.raioDaPoca, vida = r.vidaDaPoca })
			task.spawn(function()
				task.wait(0.5)
				for _ = 1, math.floor(r.vidaDaPoca / 0.6) do
					if interrompido() then
						return
					end
					ferirPerto(onde, r.raioDaPoca, r.dano)
					task.wait(0.6)
				end
			end)
		end
	end
	if not interrompido() then
		investida()
	end
end

local function pulo()
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	local inicio = plano(raiz.Position)
	local destino = limitar(alvo:GetPivot().Position)
	local raio = C.pulo.raio * B.escala()
	local direcao = destino - inicio
	efeito("AvisoCirculo", { ponto = destino + Vector3.new(0, C.centro.Y, 0), raio = raio, tempo = C.pulo.aviso })
	acao("Preparar")
	colocar(inicio, direcao)
	task.wait(0.35)
	acao("Pulo")
	local tempo, total = 0, C.pulo.aviso - 0.35
	while tempo < total and not interrompido() do
		tempo += RunService.Heartbeat:Wait()
		local a = math.min(1, tempo / total)
		colocar(inicio:Lerp(destino, a), direcao, math.sin(a * math.pi) * 18)
	end
	colocar(destino, direcao)
	efeito("Pancada", { ponto = destino + Vector3.new(0, C.centro.Y, 0), raio = raio })
	if not interrompido() then
		ferirPerto(destino, raio, C.pulo.dano)
	end
	acao("Cansado")
	task.wait(0.7)
end

-- Koda some na névoa; a lanterna que muda de cor mostra de onde ele vem.
local function nevoa(vezes: number)
	acao("Uivo")
	task.wait(0.7)
	efeito("Nevoa", { ponto = C.centro, raio = C.raioDaArena, tempo = 0.8 + vezes * (C.nevoa.aviso + 0.8) })
	for _ = 1, vezes do
		modelo:SetAttribute("Oculto", true)
		modelo:SetAttribute("Frio", 0) -- os cristais mostrariam onde ele está
		modelo:SetAttribute("Vulneravel", false)
		task.wait(0.4)
		if interrompido() then
			break
		end
		local numero = sorteio:NextInteger(1, 8)
		local angulo = 2 * math.pi * (numero - 0.5) / 8
		-- O modelo da arena usa (cos, sen) para as lanternas.
		local ponto = limitar(C.centro + Vector3.new(math.cos(angulo), 0, math.sin(angulo)) * 38)
		efeito("Lanterna", { numero = numero, tempo = C.nevoa.aviso })
		colocar(ponto, C.centro - ponto)
		task.wait(C.nevoa.aviso)
		if interrompido() then
			break
		end
		local alvo = escolherAlvo()
		local rumo = if alvo then plano(alvo:GetPivot().Position - ponto) else plano(C.centro - ponto)
		modelo:SetAttribute("Oculto", false)
		modelo:SetAttribute("Vulneravel", true)
		if rumo.Magnitude > 0.5 then
			correr(rumo.Unit, C.investida.distancia + 12, C.nevoa.dano, C.investida.velocidade, C.investida.largura)
		end
	end
	modelo:SetAttribute("Oculto", false)
	if not interrompido() then
		modelo:SetAttribute("Vulneravel", true)
		acao("Cansado")
		task.wait(1.4)
	end
end

local function orbes()
	local o = C.orbes
	acao("Uivo")
	task.wait(0.6)
	if interrompido() then
		return
	end
	local origem = plano(raiz.Position) + Vector3.new(0, 3, 0)
	local giro = sorteio:NextNumber() * math.pi
	efeito("Orbes", { origem = origem, giro = giro, quantidade = o.quantidade, velocidade = o.velocidade, vida = o.vida })
	task.spawn(function()
		local tempo = 0
		local feridos: { Model } = {}
		while tempo < o.vida and not interrompido() do
			tempo += RunService.Heartbeat:Wait()
			for i = 1, o.quantidade do
				local a = giro + 2 * math.pi * i / o.quantidade
				ferirPerto(origem + Vector3.new(math.cos(a), 0, math.sin(a)) * o.velocidade * tempo, 2.6, o.dano, feridos)
			end
		end
	end)
	task.wait(0.8)
end

local function segundaFase()
	modelo:SetAttribute("Vulneravel", false)
	acao("Uivo")
	avisar("Koda assume a forma ancestral!")
	efeito("Transformar", { ponto = plano(raiz.Position) + Vector3.new(0, 4, 0) })
	task.wait(1.2)
	B.mudarEscala(C.escalaDaFase2)
	efeito("Pancada", { ponto = chao(raiz.Position), raio = 18 })
	task.wait(1)
	if not interrompido() then
		modelo:SetAttribute("Vulneravel", true)
	end
end

local function rodada(fase: number, contador: number)
	if contador % 6 == 0 then
		nevoa(if fase == 2 then 3 else 1)
		return
	end
	local distancia = B.distanciaDoAlvo()
	local perto = distancia < 24 * B.escala()
	local qual = B.sortear({
		patadas = if perto then 5 else 1,
		sopro = if distancia < 42 then 3 else 1,
		garras = 3,
		investida = if perto then 1.5 else 4,
		ronda = 2,
		pulo = 0.8,
		orbes = if fase == 2 then 3 else 0,
	})
	if qual == "patadas" then
		patadas()
	elseif qual == "sopro" then
		sopro()
	elseif qual == "garras" then
		garras(if fase == 2 then 5 else 3)
	elseif qual == "ronda" then
		ronda()
	elseif qual == "orbes" then
		orbes()
	elseif qual == "pulo" then
		pulo()
	else
		investida()
		if fase == 2 and not interrompido() then
			investida()
		end
	end
end

function Koda.iniciar()
	B.iniciar(segundaFase, rodada, function() end)
end

return Koda
