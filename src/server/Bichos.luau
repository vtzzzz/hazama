--!strict
-- Os bichos das áreas de caça. O servidor move só uma caixa invisível; cada cliente desenha o corpo.
-- Área sem ninguém por perto não tem bicho nenhum, então o mundo grande não pesa.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Bestiario = require(ReplicatedStorage.Hazama.Bestiario)
local Chao = require(ReplicatedStorage.Hazama.Chao)
local Config = require(ReplicatedStorage.Hazama.Config)
local Lugares = require(ReplicatedStorage.Hazama.Lugares)
local Combate = require(script.Parent.Combate)
local Mochila = require(script.Parent.Mochila)
local Remotes = ReplicatedStorage.Remotes

local Bichos = {}

local PLANO = Vector3.new(1, 0, 1)
local PASSO = 1 / 20 -- de quanto em quanto tempo eles pensam
local PERTO, LONGE = 190, 260 -- studs além da borda da área: nasce e some
local MAXIMO = 2 -- quantos podem golpear o mesmo jogador ao mesmo tempo
local FOLGA = 1.1 -- segundos entre um golpe e o próximo contra o mesmo jogador, venha de quem vier
local ultimoGolpe: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local sorte = Random.new()

local pasta = Instance.new("Folder")
pasta.Name = "Bichos"
pasta.Parent = workspace

type Bicho = {
	id: string, d: Bestiario.Bicho, modelo: Model, raiz: Part, vida: Humanoid, area: Area, vaga: number,
	onde: Vector3, frente: Vector3, estado: string, ate: number, destino: Vector3?, alvo: Model?,
	pronto: number, feridoPor: { [Player]: boolean }, bravoAte: number, refeito: boolean, fechou: boolean, salto: number,
	correndo: { direcao: Vector3, resta: number, vel: number, pegos: { Model } }?, pulo: { de: Vector3, ate: Vector3, t: number, dura: number }?, empurrao: { ate: Vector3, t: number }?, sumirAs: number,
}
type Area = { c: Lugares.Caca, d: Bestiario.Bicho, vivos: { [number]: Bicho }, livre: { [number]: number }, vazioDesde: number? }

local areas: { Area } = {}
local doModelo: { [Model]: Bicho } = {}
local semSorte: { [Player]: { [string]: boolean } } = {}

local function efeito(qual: string, dados: any)
	Remotes.Efeito:FireAllClients(qual, dados)
end

local function plano(v: Vector3): Vector3
	return v * PLANO
end

local function vivos(): { { personagem: Model, onde: Vector3, jogador: Player } }
	local lista = {}
	for _, jogador in Players:GetPlayers() do
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		local vida = personagem and personagem:FindFirstChildOfClass("Humanoid")
		if personagem and raiz and raiz:IsA("BasePart") and vida and vida.Health > 0 then
			table.insert(lista, { personagem = personagem, onde = raiz.Position, jogador = jogador })
		end
	end
	return lista
end

-- Quem reduz a velocidade é o Movimento, no computador do próprio jogador.
local function deixarLento(personagem: Model, tempo: number)
	local fim = os.clock() + tempo
	personagem:SetAttribute("LentoAte", fim)
	personagem:SetAttribute("Lento", true)
	task.delay(tempo, function()
		if personagem:GetAttribute("LentoAte") == fim then
			personagem:SetAttribute("Lento", nil)
		end
	end)
end

local function acao(b: Bicho, qual: string)
	b.modelo:SetAttribute("Acao", qual)
end

local function mudar(b: Bicho, estado: string, tempo: number, pose: string)
	b.estado = estado
	b.ate = os.clock() + tempo
	acao(b, pose)
end

local function altura(b: Bicho): number
	return b.d.raiz.Y / 2 + (if b.d.voa then 2.5 else 0)
end

local function colocar(b: Bicho)
	b.raiz.CFrame = CFrame.lookAlong(b.onde + Vector3.new(0, altura(b) + b.salto, 0), b.frente)
end

local function machucar(b: Bicho, personagem: Model, dano: number)
	local g = b.d.golpe :: Bestiario.Golpe
	if ((personagem:GetAttribute("InvulneravelAte") :: number?) or 0) > os.clock() then
		return
	end
	Combate.ferirJogador(personagem, dano, b.modelo)
	if g.lento then
		deixarLento(personagem, g.lento)
	end
	local jogador = Players:GetPlayerFromCharacter(personagem)
	if g.mana and jogador then
		jogador:SetAttribute("Mana", math.max(0, ((jogador:GetAttribute("Mana") :: number?) or 0) - g.mana))
	end
end

-- Fere quem está dentro do círculo, num pulo normal ou não. Quem voa bem alto escapa.
local function ferirCirculo(b: Bicho, centro: Vector3, raio: number, dano: number)
	for _, v in vivos() do
		if plano(v.onde - centro).Magnitude <= raio and v.onde.Y - centro.Y < 14 and v.onde.Y - centro.Y > -8 then
			machucar(b, v.personagem, dano)
		end
	end
end

local function ferirLeque(b: Bicho, alcance: number, angulo: number, dano: number)
	for _, v in vivos() do
		local ate = plano(v.onde - b.onde)
		if ate.Magnitude <= alcance and math.abs(v.onde.Y - b.onde.Y) < 12 and (ate.Magnitude < 2 or math.deg(ate.Unit:Angle(b.frente)) <= angulo / 2 + 4) then
			machucar(b, v.personagem, dano)
		end
	end
end

local function ferirLinha(b: Bicho, distancia: number, largura: number, dano: number)
	for _, v in vivos() do
		local ate = plano(v.onde - b.onde)
		local frente = ate:Dot(b.frente)
		if frente > -2 and frente < distancia and (ate - b.frente * frente).Magnitude < largura / 2 + 1.2 and math.abs(v.onde.Y - b.onde.Y) < 12 then
			machucar(b, v.personagem, dano)
		end
	end
end

-- Anda se o chão deixar: nada de subir parede, cair em buraco ou entrar no mar.
local function passo(b: Bicho, direcao: Vector3, quanto: number): boolean
	local novo = b.onde + direcao * quanto
	local chao = Chao.em(novo, 6)
	if not chao or math.abs(chao.Y - b.onde.Y) > 2.4 + quanto * 1.2 then
		return false
	end
	b.onde = Vector3.new(novo.X, chao.Y, novo.Z)
	return true
end

local function virar(b: Bicho, para: Vector3, k: number)
	local d = plano(para)
	if d.Magnitude > 0.05 then
		local nova = b.frente:Lerp(d.Unit, k)
		b.frente = if nova.Magnitude > 0.05 then nova.Unit else d.Unit
	end
end

local function andar(b: Bicho, para: Vector3, vel: number, dt: number): boolean
	local ate = plano(para - b.onde)
	if ate.Magnitude < 1.5 then
		return true
	end
	local rumo = ate.Unit
	-- Não se empilham.
	for _, outro in b.area.vivos do
		if outro ~= b then
			local fora = plano(b.onde - outro.onde)
			local folga = (b.d.raiz.X + outro.d.raiz.X) * 0.6
			if fora.Magnitude < folga and fora.Magnitude > 0.01 then
				rumo += fora.Unit * (1 - fora.Magnitude / folga) * 1.3
			end
		end
	end
	rumo = if rumo.Magnitude > 0.05 then rumo.Unit else ate.Unit
	virar(b, rumo, 0.35)
	local anda = math.min(vel * dt, ate.Magnitude)
	if not passo(b, rumo, anda) then
		-- Barrado: tenta contornar pelos lados.
		for _, giro in { 0.8, -0.8, 1.5, -1.5 } do
			if passo(b, CFrame.Angles(0, giro, 0):VectorToWorldSpace(rumo), anda) then
				return false
			end
		end
		return true
	end
	return false
end

------------------------------------------------------------ golpes
local function atirar(b: Bicho, alvo: Vector3)
	local g = b.d.golpe :: Bestiario.Golpe
	local n = g.tiros or 1
	local de = b.onde + Vector3.new(0, altura(b) + 0.5, 0) + b.frente * 3
	for i = 1, n do
		local rumo = CFrame.Angles(0, (i - (n + 1) / 2) * 0.24, 0):VectorToWorldSpace((alvo - de).Unit)
		local vel, resta, ponto = g.velocidade :: number, g.alcance * 1.5, de
		local filtro = RaycastParams.new()
		filtro.FilterType = Enum.RaycastFilterType.Include
		filtro.RespectCanCollide = true
		filtro.FilterDescendantsInstances = { workspace.Terrain, workspace:FindFirstChild("Mundo") or workspace.Terrain }
		local bate = workspace:Raycast(de, rumo * resta, filtro)
		if bate then
			resta = math.max(1, (bate.Position - de).Magnitude)
		end
		efeito("BichoTiro", { de = de, rumo = rumo, velocidade = vel, distancia = resta, cor = b.d.cor, papel = b.id == "SentinelaDePapel" })
		task.spawn(function()
			while resta > 0 do
				local dt = RunService.Heartbeat:Wait()
				local anda = math.min(vel * dt, resta)
				ponto += rumo * anda
				resta -= anda
				for _, v in vivos() do
					if (v.onde - ponto).Magnitude < (g.raio :: number) + 2 then
						machucar(b, v.personagem, g.dano)
						efeito("BichoEstouro", { ponto = ponto, raio = 3, cor = b.d.cor })
						return
					end
				end
			end
		end)
	end
end

local function nuvem(b: Bicho, onde: Vector3, raio: number, dura: number, dano: number)
	efeito("BichoNuvem", { ponto = onde, raio = raio, tempo = dura, cor = b.d.cor })
	task.spawn(function()
		local ate = os.clock() + dura
		while os.clock() < ate do
			ferirCirculo(b, onde, raio, dano)
			task.wait(0.6)
		end
	end)
end

-- Mostra a marca e entra em "prepara". O golpe sai quando o tempo acaba.
local function preparar(b: Bicho, alvo: Vector3)
	local g = b.d.golpe :: Bestiario.Golpe
	virar(b, alvo - b.onde, 1)
	local ate = plano(alvo - b.onde)
	local perto = b.onde + (if ate.Magnitude > g.alcance then ate.Unit * g.alcance else ate)
	local chao = Chao.em(Vector3.new(perto.X, alvo.Y, perto.Z), 6) or Vector3.new(perto.X, b.onde.Y, perto.Z)
	b.destino = chao
	local rente = Vector3.new(0, 0.35, 0)
	if g.tipo == "salto" or g.tipo == "raio" or g.tipo == "nuvem" then
		efeito("AvisoCirculo", { ponto = chao + rente, raio = g.raio, tempo = g.aviso + (g.voo or 0) })
	elseif g.tipo == "onda" then
		efeito("AvisoCirculo", { ponto = b.onde + rente, raio = g.raio, tempo = g.aviso })
	elseif g.tipo == "jato" or g.tipo == "leque" then
		efeito("AvisoLeque", { origem = b.onde + rente, direcao = b.frente, alcance = g.distancia, angulo = g.angulo, tempo = g.aviso })
	elseif g.tipo == "tiro" then
		efeito("BichoCarrega", { quem = b.modelo, tempo = g.aviso, cor = b.d.cor })
	else
		efeito("AvisoLinha", { origem = b.onde + rente, direcao = b.frente, distancia = g.distancia, largura = g.largura, tempo = g.aviso })
	end
	mudar(b, "prepara", g.aviso, "Preparar")
end

local function descansar(b: Bicho, tempo: number, pose: string?)
	local g = b.d.golpe :: Bestiario.Golpe
	b.pronto = os.clock() + g.recarga * sorte:NextNumber(0.85, 1.25)
	if b.d.armadura then
		-- Depois do ferrão, a barriga fica à mostra.
		b.modelo:SetAttribute("Exposto", true)
		tempo += 1.2
		task.delay(tempo, function()
			b.modelo:SetAttribute("Exposto", nil)
		end)
	end
	mudar(b, "recupera", tempo, pose or "Golpe")
end

local function soltar(b: Bicho)
	local g = b.d.golpe :: Bestiario.Golpe
	local onde = b.destino or b.onde
	if g.tipo == "salto" then
		-- Cai um pouco antes do jogador, para não ficar dentro dele. O golpe continua no meio do círculo.
		local caminho = plano(onde - b.onde)
		local fim = if caminho.Magnitude > 4 then onde - caminho.Unit * 3.5 else b.onde
		b.pulo = { de = b.onde, ate = fim, t = 0, dura = g.voo or 0.45 }
		mudar(b, "pula", 9, "Pulo")
	elseif g.tipo == "onda" then
		ferirCirculo(b, b.onde, g.raio :: number, g.dano)
		efeito("BichoOnda", { ponto = b.onde, raio = g.raio, cor = b.d.cor, som = b.id == "SapoSino" })
		descansar(b, 0.6)
	elseif g.tipo == "jato" then
		efeito("BichoJato", { quem = b.modelo, origem = b.onde + Vector3.new(0, altura(b), 0), direcao = b.frente, alcance = g.distancia, angulo = g.angulo, cor = b.d.cor })
		ferirLeque(b, g.distancia :: number, g.angulo :: number, g.dano)
		descansar(b, 0.7)
	elseif g.tipo == "leque" then
		efeito("BichoCorte", { origem = b.onde, direcao = b.frente, alcance = g.distancia, angulo = g.angulo, cor = b.d.cor })
		ferirLeque(b, g.distancia :: number, g.angulo :: number, g.dano)
		descansar(b, 0.5)
	elseif g.tipo == "linha" then
		efeito("BichoEstocada", { origem = b.onde + Vector3.new(0, altura(b), 0), direcao = b.frente, distancia = g.distancia, cor = b.d.cor })
		ferirLinha(b, g.distancia :: number, g.largura :: number, g.dano)
		descansar(b, 0.5)
	elseif g.tipo == "investida" or g.tipo == "bote" then
		b.correndo = { direcao = b.frente, resta = g.distancia :: number, vel = g.velocidade :: number, pegos = {} }
		mudar(b, "corre", 9, "Investida")
	elseif g.tipo == "raio" then
		efeito(if b.id == "CorvoDeTempestade" then "BichoRaio" else "BichoEstouro", { ponto = onde, raio = g.raio, cor = b.d.cor })
		ferirCirculo(b, onde, g.raio :: number, g.dano)
		descansar(b, 0.4)
	elseif g.tipo == "nuvem" then
		nuvem(b, onde, g.raio :: number, g.duracao :: number, g.dano)
		descansar(b, 0.6)
	elseif g.tipo == "tiro" then
		local alvo = b.alvo
		atirar(b, if alvo and alvo.Parent then alvo:GetPivot().Position else onde + Vector3.new(0, 3, 0))
		descansar(b, 0.4)
	end
end

------------------------------------------------------------ nascer e cair
local function sumir(b: Bicho)
	doModelo[b.modelo] = nil
	if b.area.vivos[b.vaga] == b then
		b.area.vivos[b.vaga] = nil
	end
	b.modelo:Destroy()
end

local function pontoNaArea(a: Area, tentativas: number): Vector3?
	for _ = 1, tentativas do
		local ang, r = sorte:NextNumber(0, 2 * math.pi), a.c.raio * math.sqrt(sorte:NextNumber()) * 0.85
		local ponto = a.c.centro + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
		local chao = Chao.em(ponto + Vector3.new(0, 2, 0), 30)
		if chao and math.abs(chao.Y - a.c.centro.Y) < 9 then
			return chao
		end
	end
	return nil
end

local function nascer(a: Area, vaga: number)
	local onde = pontoNaArea(a, 6)
	if not onde then
		return
	end
	local d = a.d
	local modelo = Instance.new("Model")
	modelo.Name = a.c.bicho
	local raiz = Instance.new("Part")
	raiz.Name = "HumanoidRootPart"
	raiz.Size = d.raiz
	raiz.Transparency = 1
	raiz.Anchored = true
	raiz.CanCollide = false
	raiz.CanTouch = false
	raiz.CastShadow = false
	raiz.Parent = modelo
	modelo.PrimaryPart = raiz
	local vida = Instance.new("Humanoid")
	vida.RequiresNeck = false
	vida.BreakJointsOnDeath = false
	vida.EvaluateStateMachine = false
	vida.MaxHealth = d.vida
	vida.Health = d.vida
	vida.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	vida.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	vida.Parent = modelo
	modelo:SetAttribute("Bicho", a.c.bicho)
	modelo:SetAttribute("Vulneravel", true)
	modelo:SetAttribute("Acao", "Nascer")
	modelo:SetAttribute("Armadura", d.armadura)
	local ang = sorte:NextNumber(0, 2 * math.pi)
	local b: Bicho = {
		id = a.c.bicho, d = d, modelo = modelo, raiz = raiz, vida = vida, area = a, vaga = vaga, onde = onde, frente = Vector3.new(math.cos(ang), 0, math.sin(ang)),
		estado = "vaga", ate = os.clock() + sorte:NextNumber(0.6, 3), destino = nil, alvo = nil, pronto = 0, feridoPor = {}, bravoAte = 0, refeito = false, fechou = false,
		salto = 0, correndo = nil, pulo = nil, empurrao = nil, sumirAs = 0,
	}
	a.vivos[vaga] = b
	doModelo[modelo] = b
	colocar(b)
	modelo.Parent = pasta
end

local function premiar(b: Bicho)
	local onde = b.onde + Vector3.new(0, 3, 0)
	for jogador in b.feridoPor do
		if jogador.Parent and jogador.Character and (jogador.Character:GetPivot().Position - b.onde).Magnitude < 200 then
			local devidos = semSorte[jogador] or {}
			semSorte[jogador] = devidos
			if devidos[b.d.item] or sorte:NextNumber() < Bestiario.chance then
				devidos[b.d.item] = false
				Mochila.dar(jogador, b.d.item, if sorte:NextNumber() < Bestiario.chanceDeDois then 2 else 1, onde)
			else
				devidos[b.d.item] = true
			end
		end
	end
end

local function cair(b: Bicho)
	b.modelo:SetAttribute("Vulneravel", false)
	if b.d.refaz and not b.refeito then
		-- O golem se refaz uma vez.
		b.refeito = true
		mudar(b, "refaz", 2.4, "Refazer")
		return
	end
	mudar(b, "morto", 1.1, "Morto")
	efeito("BichoCai", { ponto = b.onde + Vector3.new(0, altura(b), 0), cor = b.d.cor, tamanho = b.d.raiz.Y })
	b.area.livre[b.vaga] = os.clock() + sorte:NextNumber(Bestiario.renascer[1], Bestiario.renascer[2])
	premiar(b)
	if b.d.explode then
		local onde = b.onde
		efeito("AvisoCirculo", { ponto = onde + Vector3.new(0, 0.35, 0), raio = 7, tempo = 0.7 })
		task.delay(0.7, function()
			efeito("BichoEstouro", { ponto = onde, raio = 7, cor = b.d.cor })
			ferirCirculo(b, onde, 7, 9)
		end)
	end
end

-- Combate avisa quando alguém acerta um bicho.
local function ferido(autor: Player, alvo: Model)
	local b = doModelo[alvo]
	if not b or b.estado == "morto" then
		return
	end
	b.feridoPor[autor] = true
	b.bravoAte = os.clock() + 9
	local personagem = autor.Character
	if personagem then
		b.alvo = personagem
		if b.d.bando then
			for _, outro in b.area.vivos do
				if outro.bravoAte < os.clock() and plano(outro.onde - b.onde).Magnitude < 60 then
					outro.bravoAte = os.clock() + 9
					outro.alvo = personagem
				end
			end
		end
	end
	if b.vida.Health <= 0 then
		cair(b)
	elseif b.d.fecha and not b.fechou and b.vida.Health < b.vida.MaxHealth * 0.5 then
		-- O caranguejo se fecha no altar uma vez por luta.
		b.fechou = true
		b.correndo, b.pulo = nil, nil
		b.modelo:SetAttribute("Armadura", 0.2)
		mudar(b, "fechado", 3, "Fechado")
	end
end

local function empurrado(alvo: Model, ate: Vector3, tempo: number): boolean
	local b = doModelo[alvo]
	if not b then
		return false
	end
	if b.estado ~= "morto" and b.estado ~= "refaz" then
		b.empurrao = { ate = ate, t = math.max(0.1, tempo) }
	end
	return true
end

------------------------------------------------------------ pensar
local function escolher(b: Bicho, gente: { { personagem: Model, onde: Vector3, jogador: Player } }): (Model?, Vector3?)
	local agora = os.clock()
	local limite = b.area.c.raio + (if b.bravoAte > agora then 70 else 30)
	local melhor, onde, menor = nil :: Model?, nil :: Vector3?, math.huge
	for _, v in gente do
		local d = plano(v.onde - b.onde).Magnitude
		local vista = if b.bravoAte > agora and v.personagem == b.alvo then 110 else b.d.vista
		if d < vista and math.abs(v.onde.Y - b.onde.Y) < 34 and plano(v.onde - b.area.c.centro).Magnitude < limite and d - (if v.personagem == b.alvo then 8 else 0) < menor then
			melhor, onde, menor = v.personagem, v.onde, d
		end
	end
	return melhor, onde
end

local function podeGolpear(b: Bicho): boolean
	if b.alvo and os.clock() - (ultimoGolpe[b.alvo] or -9) < FOLGA then
		return false
	end
	local n = 0
	for _, outro in b.area.vivos do
		if outro ~= b and outro.alvo == b.alvo and (outro.estado == "prepara" or outro.estado == "pula" or outro.estado == "corre") then
			n += 1
		end
	end
	return n < MAXIMO
end

local function pensar(b: Bicho, gente: { { personagem: Model, onde: Vector3, jogador: Player } }, dt: number)
	local agora = os.clock()
	local d = b.d
	if b.estado == "morto" then
		if agora > b.ate then
			sumir(b)
		end
		return
	elseif b.estado == "refaz" then
		if agora > b.ate then
			b.vida.Health = b.vida.MaxHealth * 0.4
			b.modelo:SetAttribute("Vulneravel", true)
			mudar(b, "vaga", 0.3, "Andando")
		end
		return
	end
	-- Empurrado por magia.
	local e = b.empurrao
	if e then
		local k = math.min(1, dt / e.t)
		local ate = plano(e.ate - b.onde)
		e.t -= dt
		if ate.Magnitude < 0.3 or not passo(b, ate.Unit, ate.Magnitude * k) or e.t <= 0 then
			b.empurrao = nil
		end
		colocar(b)
	end
	-- Preso: o golpe em preparo se perde.
	if ((b.modelo:GetAttribute("PresoAte") :: number?) or 0) > agora then
		b.salto = 0
		if b.estado == "prepara" or b.estado == "corre" or b.estado == "pula" then
			b.correndo, b.pulo = nil, nil
			b.pronto = agora + 1.5
			mudar(b, "persegue", 0, "Preso")
		elseif b.modelo:GetAttribute("Acao") ~= "Preso" and b.estado ~= "fechado" then
			acao(b, "Preso")
		end
		colocar(b)
		return
	end
	local vel = if ((b.modelo:GetAttribute("AcorrentadoAte") :: number?) or 0) > agora then 1 - Config.CorrentesArdentes.lentidao else 1

	if b.estado == "prepara" then
		if agora > b.ate then
			soltar(b)
		end
	elseif b.estado == "pula" and b.pulo then
		local p = b.pulo
		p.t += dt
		local k = math.min(1, p.t / p.dura)
		b.onde = p.de:Lerp(p.ate, k)
		b.salto = math.sin(k * math.pi) * 7
		if k >= 1 then
			b.pulo, b.salto = nil, 0
			local g = d.golpe :: Bestiario.Golpe
			local centro = b.destino or b.onde
			ferirCirculo(b, centro, g.raio :: number, g.dano)
			efeito("BichoEstouro", { ponto = centro, raio = g.raio, cor = d.cor })
			descansar(b, 0.7)
		end
	elseif b.estado == "corre" and b.correndo then
		local r = b.correndo
		local g = d.golpe :: Bestiario.Golpe
		local anda = math.min(r.vel * dt, r.resta)
		r.resta -= anda
		local filtro = RaycastParams.new()
		filtro.FilterType = Enum.RaycastFilterType.Include
		filtro.RespectCanCollide = true
		filtro.FilterDescendantsInstances = { workspace:FindFirstChild("Mundo") or workspace.Terrain }
		local parede = workspace:Raycast(b.onde + Vector3.new(0, 3, 0), r.direcao * (anda + d.raiz.Z / 2), filtro)
		local bateu = parede ~= nil
		local livre = not bateu and passo(b, r.direcao, anda)
		for _, v in gente do
			if not table.find(r.pegos, v.personagem) and plano(v.onde - b.onde).Magnitude < (g.largura :: number) / 2 + 3 and v.onde.Y - b.onde.Y < 9 then
				table.insert(r.pegos, v.personagem)
				machucar(b, v.personagem, g.dano)
				efeito(if b.id == "BodeTrovao" then "BichoRaio" else "BichoEstouro", { ponto = v.onde - Vector3.new(0, 3, 0), raio = 5, cor = d.cor })
			end
		end
		if bateu then
			-- Bateu em árvore ou pedra: fica tonto e recebe mais dano.
			b.correndo = nil
			efeito("BichoEstouro", { ponto = b.onde + r.direcao * 3, raio = 5, cor = d.cor })
			b.modelo:SetAttribute("ExpostoAte", agora + 2.4)
			descansar(b, 2.4, "Tonto")
		elseif not livre or r.resta <= 0 then
			b.correndo = nil
			descansar(b, 0.7)
		end
	elseif b.estado == "recupera" or b.estado == "fechado" then
		if agora > b.ate then
			if b.estado == "fechado" then
				b.modelo:SetAttribute("Armadura", d.armadura)
			end
			mudar(b, "persegue", 0, "Andando")
		end
	elseif b.estado == "volta" then
		-- Fugiram: volta para a área e recupera a vida.
		b.vida.Health = math.min(b.vida.MaxHealth, b.vida.Health + b.vida.MaxHealth * 0.25 * dt)
		if andar(b, b.destino or b.area.c.centro, d.correr, dt) or agora > b.ate then
			if plano(b.onde - b.area.c.centro).Magnitude > b.area.c.raio * 1.3 then
				b.onde = pontoNaArea(b.area, 4) or b.onde
			end
			b.fechou, b.refeito, b.feridoPor = false, false, {}
			b.modelo:SetAttribute("Sumido", nil)
			mudar(b, "vaga", 1, "Parado")
		end
	else
		local alvo, onde = escolher(b, gente)
		if alvo and onde and d.golpe then
			if b.estado == "vaga" then
				mudar(b, "persegue", 0, "Andando")
				efeito("BichoViu", { quem = b.modelo })
			end
			b.alvo = alvo
			local ate = plano(onde - b.onde)
			if ate.Magnitude < 0.5 then
				ate = b.frente * 0.5
			end
			local g = d.golpe :: Bestiario.Golpe
			-- O lobo some na sombra enquanto dá a volta.
			if d.some and agora > b.sumirAs and ate.Magnitude > 9 then
				b.sumirAs = agora + 6
				b.modelo:SetAttribute("Sumido", true)
				task.delay(1.3, function()
					b.modelo:SetAttribute("Sumido", nil)
				end)
			end
			if ate.Magnitude < g.alcance and agora > b.pronto and podeGolpear(b) then
				b.modelo:SetAttribute("Sumido", nil)
				ultimoGolpe[alvo] = agora
				preparar(b, onde)
			elseif g.tipo == "tiro" and ate.Magnitude < 14 then
				acao(b, "Andando")
				andar(b, b.onde - ate.Unit * 8, d.correr * vel, dt)
				virar(b, ate, 0.6)
			elseif ate.Magnitude > math.min(g.alcance * 0.7, 20) then
				acao(b, "Correndo")
				andar(b, onde, d.correr * vel, dt)
			else
				-- Perto e esperando a recarga: ronda o alvo.
				acao(b, "Andando")
				local lado = Vector3.new(-ate.Z, 0, ate.X).Unit * (if b.vaga % 2 == 0 then 1 else -1)
				andar(b, b.onde + lado * 6 - ate.Unit * 1.5, d.andar * vel, dt)
				virar(b, ate, 0.5)
			end
		elseif alvo and onde == nil then
			b.alvo = nil
		elseif not d.golpe and b.bravoAte > agora and b.alvo and b.alvo.Parent then
			-- Pacífico: foge de quem atacou.
			local longe = plano(b.onde - b.alvo:GetPivot().Position)
			local para = b.onde + (if longe.Magnitude > 0.1 then longe.Unit else b.frente) * 14
			if plano(para - b.area.c.centro).Magnitude > b.area.c.raio + 14 then
				para = b.area.c.centro + CFrame.Angles(0, 1.2, 0):VectorToWorldSpace(plano(b.onde - b.area.c.centro))
			end
			b.estado = "vaga"
			acao(b, "Correndo")
			andar(b, para, d.correr * vel, dt)
		elseif b.estado == "persegue" then
			b.alvo = nil
			b.destino = pontoNaArea(b.area, 3) or b.area.c.centro
			mudar(b, "volta", 12, "Correndo")
		else
			-- Passeia pela área, com paradas.
			if b.destino then
				acao(b, "Andando")
				if andar(b, b.destino, d.andar, dt) or agora > b.ate then
					b.destino = nil
					mudar(b, "vaga", sorte:NextNumber(1.5, 5), "Parado")
				end
			elseif agora > b.ate then
				b.destino = pontoNaArea(b.area, 2)
				b.ate = agora + 9
			end
			if b.vida.Health < b.vida.MaxHealth and b.bravoAte < agora then
				b.vida.Health = math.min(b.vida.MaxHealth, b.vida.Health + b.vida.MaxHealth * 0.1 * dt)
			end
		end
	end
	colocar(b)
end

-- Madeiras raras: cada jogador colhe a sua, com uma espera por árvore.
local function madeiras()
	for i, m in Lugares.madeiras do
		local tronco = Instance.new("Part")
		tronco.Name = "Madeira"
		tronco.Size = Vector3.new(7, 8, 7)
		tronco.Position = m.onde + Vector3.new(0, 4, 0)
		tronco.Transparency = 1
		tronco.Anchored = true
		tronco.CanCollide = false
		tronco.CanQuery = false
		tronco.CanTouch = false
		local convite = Instance.new("ProximityPrompt")
		convite.ActionText = "Colher"
		convite.ObjectText = Bestiario.itens[m.item].nome
		convite.HoldDuration = Bestiario.madeira.segurar
		convite.MaxActivationDistance = 14
		convite.RequiresLineOfSight = false
		convite.Parent = tronco
		tronco.Parent = pasta
		local esperas: { [Player]: number } = {}
		convite.Triggered:Connect(function(jogador: Player)
			local falta = (esperas[jogador] or 0) - os.clock()
			if falta > 0 then
				Remotes.Aviso:FireClient(jogador, string.format("Esta árvore precisa de mais %d s", math.ceil(falta)), 1.6)
				return
			end
			esperas[jogador] = os.clock() + Bestiario.madeira.espera
			Mochila.dar(jogador, m.item, 1, m.onde + Vector3.new(0, 6, 0))
		end)
		Players.PlayerRemoving:Connect(function(jogador)
			esperas[jogador] = nil
		end)
		if i % 6 == 0 then
			task.wait()
		end
	end
end

function Bichos.iniciar()
	Combate.aoFerirBicho = ferido
	Combate.aoEmpurrarBicho = empurrado
	for _, c in Lugares.cacas do
		table.insert(areas, { c = c, d = Bestiario.bichos[c.bicho], vivos = {}, livre = {}, vazioDesde = nil })
	end
	task.spawn(madeiras)
	Players.PlayerRemoving:Connect(function(jogador)
		semSorte[jogador] = nil
		for _, b in doModelo do
			b.feridoPor[jogador] = nil
		end
	end)
	local junta = 0
	RunService.Heartbeat:Connect(function(dt)
		junta += dt
		if junta < PASSO then
			return
		end
		local tempo = math.min(junta, 0.2)
		junta = 0
		local gente = vivos()
		local agora = os.clock()
		for _, a in areas do
			local perto = math.huge
			for _, v in gente do
				perto = math.min(perto, plano(v.onde - a.c.centro).Magnitude - a.c.raio)
			end
			if perto < PERTO and workspace:GetAttribute("Pronto_" .. a.c.regiao) then
				a.vazioDesde = nil
				for vaga = 1, a.d.quantos do
					if not a.vivos[vaga] and agora > (a.livre[vaga] or 0) then
						a.livre[vaga] = agora + 1
						nascer(a, vaga)
						break -- um por vez
					end
				end
			elseif perto > LONGE and next(a.vivos) then
				a.vazioDesde = a.vazioDesde or agora
				if agora - (a.vazioDesde :: number) > 12 then
					for _, b in table.clone(a.vivos) do
						sumir(b)
					end
				end
			end
			for _, b in table.clone(a.vivos) do
				pensar(b, gente, tempo)
			end
		end
	end)
end

return Bichos
