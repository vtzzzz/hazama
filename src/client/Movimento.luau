--!strict
-- Movimento próprio: arranque, corrida, pulo duplo, esquiva e todas as poses do
-- corpo. As poses são calculadas aqui para cada mago, sem animações do Roblox.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("Config"))
local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Poses = require(script.Parent:WaitForChild("Poses"))
local Esquivar = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Esquivar") :: RemoteEvent
local C = Config.Movimento
local eu = Players.LocalPlayer

local Movimento = {}

type Junta = { peca: Instance, base: () -> CFrame, atual: CFrame }
type Corpo = {
	juntas: { [string]: Junta }, lidoEm: number, fase: number, ar: number, quedaAntes: number,
	amassar: number, passo: number, direcao: number, esquivaEm: number, esquivaDir: Vector3,
	olharAntes: number, curva: number, abrePernas: number,
}
-- Quanto dura o gesto da esquiva, em segundos.
local DURA_ESQUIVA = 0.46
local corpos: { [Model]: Corpo } = {}

------------------------------------------------------------ juntas
local avisado = false
-- Funciona em R6, em R15 e nas juntas novas (AnimationConstraint).
local function lerJuntas(personagem: Model, corpo: Corpo)
	local novas: { [string]: Junta } = {}
	for _, o in personagem:GetDescendants() do
		local base: (() -> CFrame)? = nil
		if o:IsA("Motor6D") then
			base = function()
				return o.C0
			end
		elseif o:IsA("AnimationConstraint") then
			base = function()
				return if o.Attachment0 then o.Attachment0.CFrame else CFrame.identity
			end
		end
		if base then
			local nome = string.gsub(o.Name, " ", "")
			if nome == "RootJoint" then
				nome = "Root"
			end
			local antiga = corpo.juntas[nome]
			novas[nome] = { peca = o, base = base, atual = if antiga then antiga.atual else CFrame.identity }
		end
	end
	corpo.juntas = novas
	corpo.lidoEm = os.clock()
	-- Se alguma animação do Roblox ainda estiver tocando, ela para aqui.
	local humanoide = personagem:FindFirstChildOfClass("Humanoid")
	local animador = humanoide and humanoide:FindFirstChildOfClass("Animator")
	if animador then
		for _, faixa in animador:GetPlayingAnimationTracks() do
			faixa:Stop(0)
		end
	end
	local padrao = personagem:FindFirstChild("Animate")
	if padrao and padrao:IsA("LocalScript") and padrao:FindFirstChild("idle") then
		padrao.Enabled = false
	end
	if not avisado then
		avisado = true
		local n = 0
		for _ in novas do
			n += 1
		end
		print(string.format("[Hazama] Movimento próprio ligado: %d juntas do corpo.", n))
	end
end

-- "alvo" é a rotação nos eixos do tronco: +X leva o membro para a frente.
local function posar(corpo: Corpo, nome: string, alvo: CFrame, a: number)
	local junta = corpo.juntas[nome]
	if not junta then
		return
	end
	junta.atual = junta.atual:Lerp(alvo, a)
	local r = junta.base().Rotation
	local alvoDaPeca = junta.peca :: any
	alvoDaPeca.Transform = r:Inverse() * junta.atual * r
end

local function corpoDe(personagem: Model): Corpo
	local corpo = corpos[personagem]
	if not corpo then
		corpo = {
			juntas = {}, lidoEm = 0, fase = 0, ar = 0, quedaAntes = 0, amassar = 0, passo = 0, direcao = 0, esquivaEm = -9, esquivaDir = Vector3.zAxis, olharAntes = 0, curva = 0, abrePernas = 0,
		}
		corpos[personagem] = corpo
	end
	return corpo
end

------------------------------------------------------------ poses
local G = CFrame.Angles

local function noChao(personagem: Model, raiz: BasePart, humanoide: Humanoid): boolean
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = { personagem }
	local altura = humanoide.HipHeight + raiz.Size.Y / 2 + (if humanoide.RigType == Enum.HumanoidRigType.R6 then 2 else 0)
	return workspace:Raycast(raiz.Position, Vector3.new(0, -altura - 0.9, 0), filtro) ~= nil
end

local function animar(personagem: Model, dt: number)
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	local humanoide = personagem:FindFirstChildOfClass("Humanoid")
	if not raiz or not raiz:IsA("BasePart") or not humanoide or humanoide.Health <= 0 then
		return
	end
	-- Mago muito longe da câmera fica sem animação.
	if (workspace.CurrentCamera.CFrame.Position - raiz.Position).Magnitude > 260 then
		return
	end
	local corpo = corpoDe(personagem)
	if os.clock() - corpo.lidoEm > 1 then
		lerJuntas(personagem, corpo)
	end

	local v = raiz.AssemblyLinearVelocity
	local plano = Vector3.new(v.X, 0, v.Z)
	local rapidez = plano.Magnitude
	local voando = personagem:GetAttribute("AsasAtivas") == true
	local t = os.clock()
	local chao = noChao(personagem, raiz, humanoide) and v.Y < 12
	corpo.ar = if chao then 0 else corpo.ar + dt

	-- Ao cair, o corpo amassa e volta.
	if chao and corpo.quedaAntes < -28 then
		corpo.amassar = math.clamp(-corpo.quedaAntes / 75, 0.35, 1.1)
		Efeitos.poeira(raiz.Position - Vector3.new(0, 2.8, 0), corpo.amassar * 3)
	end
	corpo.quedaAntes = if chao then 0 else v.Y
	corpo.amassar *= math.exp(-9 * dt)

	-- As pernas seguem a direção do movimento, mesmo de lado ou de costas.
	local re = 1
	if rapidez > 1.5 then
		local l = raiz.CFrame:VectorToObjectSpace(plano)
		local angulo = math.atan2(-l.X, -l.Z)
		if math.abs(angulo) > math.rad(105) then
			angulo -= math.sign(angulo) * math.pi
			re = -1
		end
		corpo.direcao += (angulo - corpo.direcao) * (1 - math.exp(-12 * dt))
	else
		corpo.direcao *= math.exp(-10 * dt)
	end

	-- Quanto o corpo está virando: nas curvas, ele se deita para dentro.
	local olhar = math.atan2(-raiz.CFrame.LookVector.X, -raiz.CFrame.LookVector.Z)
	local virou = (olhar - corpo.olharAntes + math.pi) % (2 * math.pi) - math.pi
	corpo.olharAntes = olhar
	corpo.curva += (math.clamp(virou / math.max(dt, 0.004), -5, 5) - corpo.curva) * (1 - math.exp(-7 * dt))

	local raizX, raizY, raizZ, sobe = 0, corpo.direcao * 0.75, 0, -0.06 - corpo.amassar * 0.8
	local cintura = G(0, -corpo.direcao * 0.6, 0)
	local pd, pe, jd, je, bd, be, ce = 0, 0, 0, 0, 0, 0, 0
	local abreE, abreD, dobraD = 0, 0, 0.12
	local a = 1 - math.exp(-14 * dt)
	local giro = CFrame.identity
	local balanca = 0 -- cabeça

	local esquiva = (t - corpo.esquivaEm) / DURA_ESQUIVA
	if esquiva < 1 then
		-- Três esquivas, conforme a direção: deslize, estrela e mortal para trás.
		local l = raiz.CFrame:VectorToObjectSpace(corpo.esquivaDir)
		local k = 1 - (1 - esquiva) ^ 2
		local meio = math.sin(math.min(1, esquiva) * math.pi)
		raizY, a = 0, 1 - math.exp(-34 * dt)
		if math.abs(l.X) > 0.75 then
			-- Estrela: gira de lado com o corpo todo aberto.
			local s = math.sign(l.X)
			giro = CFrame.Angles(0, 0, -s * k * 2 * math.pi)
			sobe = -0.2 + meio * 0.5
			pd, pe, jd, je = 0.15, -0.15, -0.15, -0.15
			bd, be, abreD, abreE, ce, dobraD = 1.4, 1.4, 1.5, -1.5, 0.05, 0.05
			corpo.abrePernas = 0.75 * meio
		elseif l.Z > 0.35 then
			-- Mortal para trás, encolhido.
			giro = CFrame.Angles(k * 2 * math.pi, 0, 0)
			sobe = 0.35 + meio * 1.5
			pd, pe, jd, je = 1.9 * meio, 1.7 * meio, -2.2 * meio, -2.0 * meio
			bd, be, ce, dobraD = 1.1, 1.1, 1.5, 1.4
			cintura = G(-0.6 * meio, 0, 0)
		else
			-- Deslize rente ao chão: uma perna na frente, a outra dobrada, corpo para trás.
			giro = CFrame.Angles(0.62 * meio, 0.35 * meio, 0)
			sobe = -1.55 * meio
			pd, pe, jd, je = 0.35, 1.5, -2.1 * meio, -0.08
			bd, be, abreD, abreE, ce, dobraD = -1.1, 0.7, 0.55, -1.0, 0.2, 0.1
			cintura = G(-0.35 * meio, -0.35 * meio, 0)
			balanca = -0.35 * meio
		end
	elseif voando then
		local o = math.sin(t * 3) * 0.08
		raizX, pd, pe, jd, je = -0.35, -0.25 + o, -0.45 - o, -0.35, -0.6
		be, abreE, ce = -0.4, -0.7, 0.25
	elseif not chao and corpo.ar > 0.06 then
		if v.Y > 4 then
			-- Salto: um joelho sobe, a outra perna estica, braço livre rasga o ar.
			raizX, pd, pe, jd, je = -0.18, 1.45, -0.5, -1.9, -0.2
			bd, be, abreE, ce = -0.5, 1.7, -0.5, 0.35
		else
			-- Queda: braços abertos para trás, pernas prontas para pousar.
			local o = math.sin(t * 11) * 0.1
			raizX, pd, pe, jd, je = 0.06, 0.65 + o, 0.15 - o, -0.95, -0.6
			bd, be, abreD, abreE, ce = -0.6 + o, -0.6 - o, 0.7, -1.2, 0.15
		end
	elseif rapidez > 1.5 then
		local forca = math.clamp(rapidez / C.andar, 0.25, 1)
		local corrida = math.clamp((rapidez - C.andar - 1) / (C.correr - C.andar - 1), 0, 1)
		corrida = corrida * corrida * (3 - 2 * corrida)
		corpo.fase += rapidez * (0.62 - 0.17 * corrida) * dt * re
		local s, c = math.sin(corpo.fase), math.cos(corpo.fase)
		local function m2(x: number, y: number): number
			return x + (y - x) * corrida
		end
		-- ANDAR: passo de duelista. Tronco ereto, ombros que giram, braço livre atrás
		-- das costas e a varinha baixa, cruzando à frente do corpo.
		-- CORRER: tronco deitado para a frente, os dois braços soltos para trás e
		-- passadas longas, com um instante de voo entre elas.
		local passada = m2(0.62, 1.18) * forca
		pd = s * passada + m2(0.06, 0.34) * forca
		pe = -s * passada + m2(0.06, 0.34) * forca
		jd = -(m2(0.1, 0.3) + m2(0.8, 1.75) * math.max(0, c) ^ 1.3) * forca
		je = -(m2(0.1, 0.3) + m2(0.8, 1.75) * math.max(0, -c) ^ 1.3) * forca
		bd = m2(-0.34 + s * 0.1, -1.62 + s * 0.14) * forca
		be = m2(-0.52 - s * 0.05, -1.0 - s * 0.14) * forca
		abreD = m2(-0.28, 0.34) * forca
		abreE = m2(0.42, -0.42) * forca
		ce = m2(1.35, 0.18) * forca
		dobraD = m2(0.5, 0.12) * forca
		raizX = -m2(-0.03, 0.62) * forca * re
		raizZ = -s * m2(0.05, 0.03) + math.clamp(corpo.curva * m2(0.03, 0.09), -0.38, 0.38)
		-- Correndo, sobe no ar entre um pé e outro; andando, só balança.
		sobe += m2(math.abs(c) * 0.13 - 0.08, math.abs(s) ^ 0.8 * 0.55 - 0.62) * forca
		cintura = G(m2(0.05, 0.12), -corpo.direcao * 0.6 + s * m2(0.24, 0.16) * forca, m2(s * 0.04, 0))
		balanca = m2(0.05, 0.42) * forca
		a = 1 - math.exp(-24 * dt)
		-- Um pouco de poeira a cada pisada da corrida.
		local passo = math.floor(corpo.fase / math.pi)
		if passo ~= corpo.passo then
			corpo.passo = passo
			if corrida > 0.4 then
				Efeitos.poeira(raiz.Position - Vector3.new(0, 2.8, 0), 0.9)
			end
		end
	else
		-- Parado em guarda de lado: varinha erguida, mão livre atrás, respirando.
		local r = math.sin(t * 1.9)
		raizY += 0.32
		pd, pe, jd, je = -0.3, 0.3, -0.2, -0.32
		be, abreE, ce, bd = -0.5 + r * 0.03, 0.4, 1.3, r * 0.03
		sobe += r * 0.035 - 0.12
		cintura = G(-0.02 + r * 0.025, -0.2, 0)
		balanca = 0.02
	end
	local dobra = corpo.amassar
	pd += dobra * 0.7
	pe += dobra * 0.7
	jd -= dobra * 1.3
	je -= dobra * 1.3

	-- Pose da habilidade por cima do andar. Correndo, as pernas seguem andando.
	local pose: Poses.Valores? = nil
	local peso = 0
	if esquiva >= 1 then
		corpo.abrePernas = 0
		pose, peso = Poses.atual(personagem)
	end
	local ombroD, cotoveloD = G(bd, 0, abreD), dobraD
	local ombroE, cotoveloE = G(be, 0, abreE), ce
	local pescoco: number = math.clamp(balanca, -0.5, 0.5)
	if pose then
		local w = peso
		local valores: Poses.Valores = pose
		local function v0(campo: string): number
			return valores[campo] or 0
		end
		local pernas = w * math.clamp(1 - (rapidez - 2) / 8, 0, 1)
		local function m(x: number, y: number, k: number): number
			return x + (y - x) * k
		end
		raizX, raizZ, sobe = m(raizX, v0("rx"), w), m(raizZ, v0("rz"), w), (m(sobe, v0("y"), pernas))
		raizY = raizY + v0("ry")
		cintura = cintura:Lerp(G(v0("cx"), v0("cy"), 0), w)
		-- O ombro direito já descansa erguido; a pose desconta esse ângulo.
		ombroD = ombroD:Lerp(G(v0("dx"), v0("dy"), v0("dz")) * G(-math.rad(Efeitos.ferramentas.DESCANSO), 0, 0), w)
		ombroE = ombroE:Lerp(G(v0("ex"), v0("ey"), v0("ez")), w)
		cotoveloD, cotoveloE = m(cotoveloD, v0("dc"), w), (m(cotoveloE, v0("ec"), w))
		pd, pe, jd, je = m(pd, v0("pd"), pernas), m(pe, v0("pe"), pernas), m(jd, v0("jd"), pernas), (m(je, v0("je"), pernas))
		pescoco = m(pescoco, v0("n"), w)
		a = 1 - math.exp(-34 * dt)
	end

	if esquiva < 1 then
		local raizJunta = corpo.juntas.Root
		if raizJunta then
			-- O giro não passa pela suavização, senão ele tomaria o caminho curto.
			raizJunta.atual = CFrame.new(0, sobe, 0) * giro
			posar(corpo, "Root", raizJunta.atual, 1)
		end
	else
		posar(corpo, "Root", CFrame.new(0, sobe, 0) * G(0, raizY, 0) * G(raizX, 0, raizZ), a)
	end
	posar(corpo, "Waist", cintura, a)
	posar(corpo, "Neck", G(pescoco, -corpo.direcao * 0.1, 0), a)
	posar(corpo, "RightHip", G(pd, 0, 0.04 + corpo.abrePernas), a)
	posar(corpo, "LeftHip", G(pe, 0, -0.04 - corpo.abrePernas), a)
	posar(corpo, "RightKnee", G(jd, 0, 0), a)
	posar(corpo, "LeftKnee", G(je, 0, 0), a)
	posar(corpo, "RightAnkle", G(math.clamp(-pd - jd, -0.5, 0.5) * 0.6, 0, 0), a)
	posar(corpo, "LeftAnkle", G(math.clamp(-pe - je, -0.5, 0.5) * 0.6, 0, 0), a)
	posar(corpo, "RightShoulder", ombroD, a)
	posar(corpo, "RightElbow", G(cotoveloD, 0, 0), a)
	posar(corpo, "LeftShoulder", ombroE, a)
	posar(corpo, "LeftElbow", G(cotoveloE, 0, 0), a)
end

------------------------------------------------------------ o próprio jogador
local correndo = false
local puloUsado = false
local pulouEm = 0
local esquivaLivreEm = 0
local fimDaEsquiva = 0
local direcaoDaEsquiva = Vector3.zAxis
local velocidade = 0
-- No gelo, o corpo demora a acelerar, a parar e a virar. Maior = escorrega menos.
local ADERENCIA = 3
local deslize = Vector3.zero

local function meuCorpo(): (Model?, Humanoid?, BasePart?)
	local personagem = eu.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	if personagem and humanoide and humanoide.Health > 0 and raiz and raiz:IsA("BasePart") then
		return personagem, humanoide, raiz
	end
	return nil, nil, nil
end

-- Direção em que o jogador está andando; parado, para onde o corpo olha.
function Movimento.direcao(): Vector3
	local _, humanoide, raiz = meuCorpo()
	if humanoide and humanoide.MoveDirection.Magnitude > 0.1 then
		return humanoide.MoveDirection.Unit
	end
	local olhar = if raiz then raiz.CFrame.LookVector * Vector3.new(1, 0, 1) else Vector3.zAxis
	return if olhar.Magnitude > 0.05 then olhar.Unit else Vector3.zAxis
end

function Movimento.giro(): number
	local d = Movimento.direcao()
	return math.atan2(-d.X, -d.Z)
end

local function rolar(personagem: Model, direcao: Vector3)
	local corpo = corpoDe(personagem)
	corpo.esquivaEm = os.clock()
	corpo.esquivaDir = direcao
	Efeitos.vento(personagem, direcao)
	Efeitos.vultos(personagem)
end

function Movimento.esquivar()
	local personagem = meuCorpo()
	if not personagem or os.clock() < esquivaLivreEm or personagem:GetAttribute("PuxandoSol") then
		return
	end
	local giro = Movimento.giro()
	esquivaLivreEm = os.clock() + C.esquiva.recarga
	fimDaEsquiva = os.clock() + C.esquiva.duracao
	direcaoDaEsquiva = CFrame.Angles(0, giro, 0).LookVector
	Esquivar:FireServer(giro)
	rolar(personagem, direcaoDaEsquiva)
end

-- Esquiva de outro mago, avisada pelo servidor.
function Movimento.esquivaDeOutro(dados: any)
	if dados.autor ~= eu and dados.quem then
		rolar(dados.quem, CFrame.Angles(0, dados.giro, 0).LookVector)
	end
end

function Movimento.recargaDaEsquiva(): number
	return math.max(0, esquivaLivreEm - os.clock())
end

function Movimento.correr(sim: boolean)
	correndo = sim
end

local function mover(dt: number)
	local personagem, humanoide, raiz = meuCorpo()
	if not personagem or not humanoide or not raiz then
		return
	end
	local agora = os.clock()
	local voando = personagem:GetAttribute("AsasAtivas") == true
	local alvo = if correndo or UserInputService.PreferredInput == Enum.PreferredInput.Touch then C.correr else C.andar
	-- De costas ninguém corre.
	if humanoide.MoveDirection:Dot(raiz.CFrame.LookVector) < -0.35 then
		alvo = math.min(alvo, C.andar)
	end
	if personagem:GetAttribute("FuriaAtiva") then
		alvo *= Config.Trovao.furia.velocidade
	end
	local desliza = personagem:GetAttribute("Deslizando") == true
	if desliza then
		alvo *= Config.Gelo.trilha.velocidade
	end
	if personagem:GetAttribute("Lento") then
		desliza = false
		alvo = C.lento
	end
	if personagem:GetAttribute("PuxandoSol") then
		desliza = false
		alvo = 0
	end
	-- Arranca do zero e chega na velocidade aos poucos.
	if humanoide.MoveDirection.Magnitude < 0.05 then
		velocidade *= math.exp(-8 * dt)
	else
		velocidade += (alvo - velocidade) * (1 - math.exp(-C.arranque * dt))
	end
	humanoide.WalkSpeed = if alvo == 0 then 0 else math.max(velocidade, alvo * 0.35)
	humanoide.UseJumpPower = false
	humanoide.JumpHeight = C.pulo

	local v = raiz.AssemblyLinearVelocity
	if agora < fimDaEsquiva then
		local k = (fimDaEsquiva - agora) / C.esquiva.duracao
		local h = direcaoDaEsquiva * C.esquiva.velocidade * (0.35 + 0.65 * k)
		raiz.AssemblyLinearVelocity = Vector3.new(h.X, math.min(v.Y, 0), h.Z)
		deslize = h
		return
	end
	local noAr = humanoide.FloorMaterial == Enum.Material.Air
	if desliza and not noAr and not raiz:FindFirstChildOfClass("LinearVelocity") then
		deslize = deslize:Lerp(humanoide.MoveDirection * humanoide.WalkSpeed, 1 - math.exp(-ADERENCIA * dt))
		raiz.AssemblyLinearVelocity = Vector3.new(deslize.X, v.Y, deslize.Z)
	else
		deslize = Vector3.new(v.X, 0, v.Z)
	end
	if not noAr then
		puloUsado = false
	elseif v.Y < 0 and not voando and not raiz:FindFirstChildOfClass("LinearVelocity") then
		-- Cai mais rápido do que sobe: pulo com peso.
		raiz.AssemblyLinearVelocity = v - Vector3.new(0, C.quedaExtra * dt, 0)
	end
end

function Movimento.iniciar()
	UserInputService.JumpRequest:Connect(function()
		local personagem, humanoide, raiz = meuCorpo()
		if not personagem or not humanoide or not raiz or os.clock() - pulouEm < 0.22 then
			return
		end
		pulouEm = os.clock()
		if humanoide.FloorMaterial == Enum.Material.Air and not puloUsado and not personagem:GetAttribute("AsasAtivas") then
			puloUsado = true
			local v = raiz.AssemblyLinearVelocity
			raiz.AssemblyLinearVelocity = Vector3.new(v.X, C.segundoPulo, v.Z)
			Efeitos.saltoNoAr(raiz.Position - Vector3.new(0, 2.8, 0))
		end
	end)
	RunService.PreSimulation:Connect(function(dt)
		mover(dt)
		for _, jogador in Players:GetPlayers() do
			if jogador.Character then
				animar(jogador.Character, dt)
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(5)
			for personagem in corpos do
				if not personagem.Parent then
					corpos[personagem] = nil
				end
			end
		end
	end)
end

return Movimento
