--!strict
-- Dano, escudo, queimadura, frio e combo. Só o servidor decide quem se machuca.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Hazama.Config)
local NumeroDeDano = ReplicatedStorage.Remotes.NumeroDeDano
local Efeito = ReplicatedStorage.Remotes.Efeito

local Combate = {}

-- Pasta das Muralhas Glaciais, criada pelo módulo de Gelo.
Combate.muralhas = nil :: Folder?
-- Ligados pelo módulo de Bichos.
Combate.aoFerirBicho = nil :: ((autor: Player, alvo: Model) -> ())?
Combate.aoEmpurrarBicho = nil :: ((alvo: Model, ate: Vector3, tempo: number) -> boolean)?

type EstadoDoCombo = { ultimaHabilidade: string, expiraEm: number }
local combos: { [Player]: EstadoDoCombo } = {}
local queimando: { [Model]: { autor: Player, ate: number } } = {}
local esfriados: { [Model]: number } = {} -- quando cada alvo levou o último golpe frio

-- Sobe do pedaço atingido até o personagem ou boneco dono dele.
function Combate.dono(parte: Instance): (Model?, Humanoid?)
	local modelo = parte:FindFirstAncestorOfClass("Model")
	while modelo do
		local humanoide = modelo:FindFirstChildOfClass("Humanoid")
		if humanoide then
			return modelo, humanoide
		end
		modelo = modelo:FindFirstAncestorOfClass("Model")
	end
	return nil, nil
end

-- Uma conta só para os dois lados: quem está fora da arena não apanha do chefe nem bate nele.
function Combate.naArena(personagem: Model, chefe: Model): boolean
	local centro = chefe:GetAttribute("ArenaCentro") :: Vector3?
	if not centro then
		return true
	end
	local fora = (personagem:GetPivot().Position - centro) * Vector3.new(1, 0, 1)
	return fora.Magnitude < (chefe:GetAttribute("ArenaRaio") :: number)
end

function Combate.podeFerir(autor: Player, alvo: Model): boolean
	if alvo == autor.Character then
		return false
	end
	if Players:GetPlayerFromCharacter(alvo) then
		return Config.PvP
	end
	if alvo:GetAttribute("Boneco") == true then
		return true
	end
	local personagem = autor.Character
	return alvo:GetAttribute("Vulneravel") == true and personagem ~= nil and Combate.naArena(personagem, alvo)
end

function Combate.alvosNoRaio(centro: Vector3, raio: number): { Model }
	local achados: { Model } = {}
	for _, parte in workspace:GetPartBoundsInRadius(centro, raio) do
		local modelo, humanoide = Combate.dono(parte)
		if modelo and humanoide and humanoide.Health > 0 and not table.find(achados, modelo) then
			table.insert(achados, modelo)
		end
	end
	return achados
end

local function atualizarCombo(jogador: Player, acertos: number)
	jogador:SetAttribute("Combo", acertos)
	jogador:SetAttribute("BonusDoCombo", Config.bonusDoCombo(acertos))
end

-- Chamado uma vez por habilidade que acertou, não uma vez por inimigo.
function Combate.contarAcerto(jogador: Player, habilidade: string)
	local agora = os.clock()
	local estado = combos[jogador]
	if not estado or agora > estado.expiraEm then
		combos[jogador] = { ultimaHabilidade = habilidade, expiraEm = agora + Config.Combo.Duracao }
		atualizarCombo(jogador, 1)
		return
	end
	estado.expiraEm = agora + Config.Combo.Duracao
	if estado.ultimaHabilidade ~= habilidade then
		estado.ultimaHabilidade = habilidade
		atualizarCombo(jogador, ((jogador:GetAttribute("Combo") :: number?) or 0) + 1)
	end
end

-- Apoio e proteção não começam combo, mas mantêm e aumentam um que já exista.
function Combate.manterCombo(jogador: Player, habilidade: string)
	local estado = combos[jogador]
	if estado and os.clock() <= estado.expiraEm then
		Combate.contarAcerto(jogador, habilidade)
	end
end

local function multiplicador(jogador: Player): number
	local total = 1 + ((jogador:GetAttribute("BonusDoCombo") :: number?) or 0)
	local personagem = jogador.Character
	local ate = personagem and (personagem:GetAttribute("CoracaoAcesoAte") :: number?)
	if ate and ate > workspace:GetServerTimeNow() then
		total += Config.CoracaoAceso.bonus
	end
	local desde = personagem and (personagem:GetAttribute("EncarnadoDesde") :: number?)
	if desde then
		-- A Encarnação fica mais forte quanto mais tempo dura.
		local d = Config.Encarnacao
		total += d.bonus + d.porPasso * math.floor((workspace:GetServerTimeNow() - desde) / d.passo)
	end
	if personagem and personagem:GetAttribute("AsasAtivas") then
		total += Config.AsasDeBrasa.bonusNoAr
	end
	if personagem and personagem:GetAttribute("FuriaAtiva") then
		total += Config.Trovao.furia.bonus
	end
	return total
end

-- Paralisa um inimigo. Chefes resistem: menos tempo e uma folga entre as vezes.
function Combate.paralisar(alvo: Model, tempo: number): number
	local agora = os.clock()
	if alvo:GetAttribute("Chefe") then
		local r = Config.Trovao.paralisiaNoChefe
		if ((alvo:GetAttribute("ImuneAParalisiaAte") :: number?) or 0) > agora then
			alvo:SetAttribute("EstaticoAte", agora + tempo)
			return 0
		end
		local vale = math.min(r.maximo, tempo * r.parte)
		alvo:SetAttribute("ParalisadoAte", agora + vale)
		alvo:SetAttribute("ImuneAParalisiaAte", agora + vale + r.imune)
		alvo:SetAttribute("EstaticoAte", agora + tempo)
		return vale
	end
	alvo:SetAttribute("PresoAte", math.max((alvo:GetAttribute("PresoAte") :: number?) or 0, agora + tempo))
	return tempo
end

-- Acumula Frio. Cheio, congela; o chefe imune fica no máximo e congela no golpe seguinte à imunidade.
function Combate.esfriar(autor: Player, alvo: Model, quanto: number): boolean
	if not Combate.podeFerir(autor, alvo) then
		return false
	end
	local d = Config.Gelo.frio
	local agora = os.clock()
	local antes = if agora - (esfriados[alvo] or -math.huge) <= d.memoria then (alvo:GetAttribute("Frio") :: number?) or 0 else 0
	local n = math.min(d.maximo, antes + quanto)
	esfriados[alvo] = agora
	local imune = alvo:GetAttribute("Chefe") and ((alvo:GetAttribute("ImuneAParalisiaAte") :: number?) or 0) > agora
	if n >= d.maximo and not imune then
		alvo:SetAttribute("Frio", 0)
		Efeito:FireAllClients("Congela", { quem = alvo, tempo = Combate.paralisar(alvo, d.congela) })
	else
		alvo:SetAttribute("Frio", n)
		Efeito:FireAllClients("Frio", { quem = alvo, n = n, maximo = d.maximo })
	end
	return true
end

-- Empurra ou puxa. Bonecos deslizam e voltam ao lugar; chefes só travam por um instante.
local voltando: { [Model]: number } = {}
function Combate.deslocar(alvo: Model, ate: Vector3, tempo: number, atordoa: number)
	Combate.paralisar(alvo, atordoa)
	if alvo:GetAttribute("Bicho") and Combate.aoEmpurrarBicho then
		Combate.aoEmpurrarBicho(alvo, ate, tempo)
		return
	end
	if alvo:GetAttribute("Chefe") or alvo:GetAttribute("Caido") or not alvo:GetAttribute("Boneco") then
		return
	end
	local casa = (alvo:GetAttribute("Casa") :: CFrame?) or alvo:GetPivot()
	alvo:SetAttribute("Casa", casa)
	local vez = (voltando[alvo] or 0) + 1
	voltando[alvo] = vez
	local de = alvo:GetPivot()
	local fim = de.Rotation + Vector3.new(ate.X, de.Position.Y, ate.Z)
	task.spawn(function()
		local function levar(a: CFrame, b: CFrame, dura: number): boolean
			local t = 0
			while t < dura do
				t += task.wait()
				if not alvo.Parent or voltando[alvo] ~= vez then
					return false
				end
				local k = math.min(1, t / dura)
				alvo:PivotTo(a:Lerp(b, 1 - (1 - k) ^ 3))
			end
			return true
		end
		alvo:SetAttribute("PresoAte", os.clock() + 4)
		if levar(de, fim, tempo) then
			task.wait(2.6)
			if voltando[alvo] == vez and alvo.Parent and levar(alvo:GetPivot(), casa, 0.6) then
				alvo:SetAttribute("Casa", nil)
				voltando[alvo] = nil
			end
		end
	end)
end

-- Joga o inimigo no chão. Chefes só cambaleiam.
function Combate.derrubar(alvo: Model, tempo: number)
	Combate.paralisar(alvo, tempo)
	if alvo:GetAttribute("Chefe") or alvo:GetAttribute("Caido") or not alvo:GetAttribute("Boneco") then
		return
	end
	alvo:SetAttribute("Caido", true)
	local antes = alvo:GetPivot()
	alvo:PivotTo(antes * CFrame.new(0, -2.2, 0) * CFrame.Angles(math.rad(86), 0, 0))
	task.delay(tempo, function()
		if alvo.Parent then
			alvo:PivotTo(antes)
			alvo:SetAttribute("Caido", nil)
		end
	end)
end

local function aplicar(alvo: Model, humanoide: Humanoid, dano: number, cor: Color3, autor: Player?)
	local raiz = alvo:FindFirstChild("HumanoidRootPart")
	if raiz and raiz:IsA("BasePart") then
		NumeroDeDano:FireAllClients(raiz.Position, dano, cor, autor)
	end
	if alvo:GetAttribute("Reflexo") then
		-- Reflexos da Kira se quebram com qualquer golpe.
		alvo:SetAttribute("Vulneravel", false)
		alvo:Destroy()
		return
	end
	if alvo:GetAttribute("Boneco") then
		alvo:SetAttribute("UltimoGolpe", os.clock())
		-- O boneco nunca morre: ao zerar, volta com a vida cheia.
		local resto = humanoide.Health - dano
		humanoide.Health = if resto <= 0 then humanoide.MaxHealth else resto
	elseif alvo:GetAttribute("Chefe") then
		-- O chefe não morre: ao zerar, a luta acaba e ele se rende.
		humanoide.Health = math.max(1, humanoide.Health - dano)
		if humanoide.Health <= 1 then
			alvo:SetAttribute("Vulneravel", false)
			alvo:SetAttribute("Vencido", true)
		end
	elseif alvo:GetAttribute("Bicho") then
		humanoide.Health = math.max(0, humanoide.Health - dano)
	else
		humanoide:TakeDamage(dano)
	end
end

function Combate.ferir(autor: Player, alvo: Model, danoBase: number, cor: Color3): boolean
	local humanoide = alvo:FindFirstChildOfClass("Humanoid")
	if not humanoide or humanoide.Health <= 0 or not Combate.podeFerir(autor, alvo) then
		return false
	end
	local dano = danoBase * multiplicador(autor)
	if ((alvo:GetAttribute("ExpostoAte") :: number?) or 0) > os.clock() then
		dano *= 1 + Config.CorrentesArdentes.exposto
	end
	-- Chefes de armadura: metade do dano fechados, mais dano com o coração à mostra.
	local armadura = alvo:GetAttribute("Armadura") :: number?
	if armadura then
		dano *= if alvo:GetAttribute("Exposto") then Config.Iron.danoExposto else armadura
	end
	aplicar(alvo, humanoide, dano, cor, autor)
	if alvo:GetAttribute("Bicho") and Combate.aoFerirBicho then
		Combate.aoFerirBicho(autor, alvo)
	end
	return true
end

function Combate.queimar(autor: Player, alvo: Model)
	if Combate.podeFerir(autor, alvo) then
		queimando[alvo] = { autor = autor, ate = os.clock() + Config.Queimadura.duracao }
	end
end

function Combate.estaQueimando(alvo: Model): boolean
	local fogo = queimando[alvo]
	return fogo ~= nil and os.clock() < fogo.ate
end

function Combate.apagarFogo(alvo: Model)
	queimando[alvo] = nil
end

-- A Muralha Glacial que está no caminho entre dois pontos.
function Combate.muralhaEntre(de: Vector3, ate: Vector3): Instance?
	local muralhas = Combate.muralhas
	if not muralhas then
		return nil
	end
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.FilterDescendantsInstances = { muralhas }
	local achado = workspace:Raycast(de, ate - de, filtro)
	return if achado then achado.Instance else nil
end

function Combate.ferirMuralha(parte: Instance, dano: number)
	local vida = ((parte:GetAttribute("Vida") :: number?) or 0) - dano
	parte:SetAttribute("Vida", vida)
	if vida <= 0 then
		parte:Destroy()
	end
end

-- Dano que um inimigo causa a um jogador. O escudo absorve primeiro.
function Combate.ferirJogador(personagem: Model, dano: number, agressor: Model?)
	local humanoide = personagem:FindFirstChildOfClass("Humanoid")
	local jogador = Players:GetPlayerFromCharacter(personagem)
	if not humanoide or not jogador or humanoide.Health <= 0 then
		return
	end
	if ((personagem:GetAttribute("InvulneravelAte") :: number?) or 0) > os.clock() then
		return
	end
	if agressor and ((agressor:GetAttribute("AcorrentadoAte") :: number?) or 0) > os.clock() then
		dano *= 1 - Config.CorrentesArdentes.fraqueza
	end
	local muralha = if agressor and Combate.muralhas then Combate.muralhaEntre(agressor:GetPivot().Position, personagem:GetPivot().Position) else nil
	if muralha then
		Combate.ferirMuralha(muralha, dano)
		return
	end
	if ((personagem:GetAttribute("GeadaAte") :: number?) or 0) > os.clock() then
		dano *= 1 - Config.Gelo.armadura.reducao
		if agressor and Combate.esfriar(jogador, agressor, Config.Gelo.armadura.frio) then
			Efeito:FireAllClients("GeadaDevolve", { quem = agressor })
		end
	end
	local escudo = (personagem:GetAttribute("Escudo") :: number?) or 0
	if escudo > 0 then
		local absorvido = math.min(escudo, dano)
		personagem:SetAttribute("Escudo", escudo - absorvido)
		dano -= absorvido
		if agressor and personagem:GetAttribute("MantoAtivo") then
			Combate.ferir(jogador, agressor, Config.MantoDeBrasas.danoDeVolta, Color3.fromRGB(255, 150, 80))
			Combate.queimar(jogador, agressor)
		end
	end
	if dano > 0 then
		aplicar(personagem, humanoide, dano, Color3.fromRGB(255, 80, 80))
	end
end

function Combate.esquecer(jogador: Player)
	combos[jogador] = nil
	for alvo, fogo in queimando do
		if fogo.autor == jogador then
			queimando[alvo] = nil
		end
	end
end

function Combate.iniciar()
	task.spawn(function()
		while true do
			task.wait(0.25)
			local agora = os.clock()
			for jogador, estado in combos do
				if agora > estado.expiraEm then
					combos[jogador] = nil
					atualizarCombo(jogador, 0)
				end
			end
			for alvo, quando in esfriados do
				if agora - quando > Config.Gelo.frio.memoria or not alvo.Parent then
					esfriados[alvo] = nil
					alvo:SetAttribute("Frio", nil)
				end
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			for alvo, fogo in queimando do
				if os.clock() > fogo.ate + 0.1 or not alvo.Parent then
					queimando[alvo] = nil
				else
					Combate.ferir(fogo.autor, alvo, Config.Queimadura.danoPorSegundo, Color3.fromRGB(255, 160, 60))
				end
			end
		end
	end)
end

return Combate
