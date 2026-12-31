--!strict
-- Base comum dos chefes: mover, ferir, avisar, começar e terminar a luta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Combate = require(script.Parent.Combate)
local Maestria = require(script.Parent.Maestria)
local Remotes = ReplicatedStorage.Remotes

export type Dados = {
	titulo: string, frase: string, vida: number, vidaPorJogadorExtra: number, centro: Vector3, frente: Vector3, raioDaArena: number,
	alturaDaRaiz: number, andar: number, tamanho: number,
}

-- O que muda para um chefe que voa. Quem anda no chão não usa.
export type Voo = { convite: BasePart, chegar: () -> (), perseguir: (tempo: number) -> (), descansar: () -> (), voltar: () -> () }

local Chefe = {}

function Chefe.novo(nome: string, C: Dados)
	local modelo = workspace:WaitForChild(nome) :: Model
	local raiz = modelo:WaitForChild("HumanoidRootPart") :: Part
	local humanoide = Instance.new("Humanoid")
	local escala = 1
	local sorteio = Random.new()
	modelo:SetAttribute("ArenaCentro", C.centro)
	modelo:SetAttribute("ArenaRaio", C.raioDaArena + 8)

	local function efeito(qual: string, dados: any)
		Remotes.Efeito:FireAllClients(qual, dados)
	end

	local function acao(qual: string)
		modelo:SetAttribute("Acao", qual)
	end

	local function plano(v: Vector3): Vector3
		return Vector3.new(v.X, 0, v.Z)
	end

	local function altura(): number
		return C.centro.Y + C.alturaDaRaiz * escala
	end

	-- Mantém dentro da arena.
	local function limitar(ponto: Vector3): Vector3
		local fora = plano(ponto - C.centro)
		local limite = C.raioDaArena - C.tamanho * escala
		if fora.Magnitude > limite then
			fora = fora.Unit * limite
		end
		return Vector3.new(C.centro.X + fora.X, 0, C.centro.Z + fora.Z)
	end

	local function colocar(ponto: Vector3, direcao: Vector3, salto: number?)
		local onde = Vector3.new(ponto.X, altura() + (salto or 0), ponto.Z)
		local frente = plano(direcao)
		raiz.CFrame = CFrame.lookAlong(onde, if frente.Magnitude > 0.01 then frente.Unit else raiz.CFrame.LookVector)
	end

	local function jogadoresNaArena(): { Model }
		local lista: { Model } = {}
		for _, jogador in Players:GetPlayers() do
			local personagem = jogador.Character
			local vida = personagem and personagem:FindFirstChildOfClass("Humanoid")
			if personagem and vida and vida.Health > 0 and Combate.naArena(personagem, modelo) then
				table.insert(lista, personagem)
			end
		end
		return lista
	end

	-- Só quem está na arena deste chefe vê as falas dele.
	local function avisar(texto: string, tempo: number?)
		for _, personagem in jogadoresNaArena() do
			local jogador = Players:GetPlayerFromCharacter(personagem)
			if jogador then
				Remotes.Aviso:FireClient(jogador, texto, tempo or 3)
			end
		end
	end

	local function escolherAlvo(): Model?
		local lista = jogadoresNaArena()
		return if #lista > 0 then lista[sorteio:NextInteger(1, #lista)] else nil
	end

	local function interrompido(): boolean
		return modelo:GetAttribute("Vencido") == true or not modelo:GetAttribute("Lutando")
	end

	-- As Correntes Ardentes e o Campo Estático deixam o chefe mais lento.
	local function lentidao(): number
		local agora = os.clock()
		if ((modelo:GetAttribute("ParalisadoAte") :: number?) or 0) > agora then
			return 0
		end
		local corrente = if ((modelo:GetAttribute("AcorrentadoAte") :: number?) or 0) > agora then 1 - Config.CorrentesArdentes.lentidao else 1
		local estatico = if ((modelo:GetAttribute("EstaticoAte") :: number?) or 0) > agora then 1 - Config.Trovao.lentidao else 1
		return math.min(corrente, estatico)
	end

	-- Quem está bem alto escapa dos golpes que passam pelo chão. Em pé na Muralha Glacial não vale.
	local function noAlto(personagem: Model): boolean
		local onde = personagem:GetPivot().Position
		return onde.Y - C.centro.Y > 3 + Config.AsasDeBrasa.alturaSegura and not Combate.muralhaEntre(onde, onde - Vector3.new(0, 6, 0))
	end

	local function ferirPerto(centro: Vector3, raio: number, dano: number, jaFeridos: { Model }?)
		for _, personagem in jogadoresNaArena() do
			if not noAlto(personagem) and not (jaFeridos and table.find(jaFeridos, personagem)) and plano(personagem:GetPivot().Position - centro).Magnitude <= raio then
				if jaFeridos then
					table.insert(jaFeridos, personagem)
				end
				Combate.ferirJogador(personagem, dano, modelo)
			end
		end
	end

	-- Corre em linha reta. "bater" recebe o ponto atual e pode parar a corrida.
	local function correr(direcao: Vector3, distancia: number, dano: number, velocidade: number, largura: number, bater: ((Vector3) -> boolean)?): boolean
		acao("Investida")
		local feridos: { Model } = {}
		local andou = 0
		while andou < distancia and not interrompido() do
			local passo = velocidade * lentidao() * RunService.Heartbeat:Wait()
			andou += passo
			local antes = plano(raiz.Position)
			local depois = limitar(antes + direcao * passo)
			local noAr = Vector3.new(0, raiz.Position.Y, 0)
			local muralha = Combate.muralhaEntre(antes + noAr, depois + noAr)
			if muralha then
				Combate.ferirMuralha(muralha, dano)
				efeito("Tremor", { ponto = antes + Vector3.new(0, 0.3, 0), forca = 0.6 })
				return true
			end
			colocar(depois, direcao)
			ferirPerto(depois, largura / 2 * escala + 1.5, dano, feridos)
			if (depois - antes).Magnitude < passo * 0.3 then
				efeito("Tremor", { ponto = depois + Vector3.new(0, 0.3, 0), forca = 0.6 })
				return true
			end
			if bater and bater(depois) then
				return true
			end
		end
		return false
	end

	-- Fere quem está dentro de um leque à frente.
	local function ferirLeque(origem: Vector3, direcao: Vector3, alcance: number, angulo: number, dano: number)
		for _, personagem in jogadoresNaArena() do
			local rumo = plano(personagem:GetPivot().Position - origem)
			local perto = rumo.Magnitude < 5 * escala
			if not noAlto(personagem) and rumo.Magnitude <= alcance and (perto or math.deg(rumo.Unit:Angle(direcao)) <= angulo / 2) then
				Combate.ferirJogador(personagem, dano, modelo)
			end
		end
	end

	local function chao(ponto: Vector3): Vector3
		return Vector3.new(ponto.X, C.centro.Y, ponto.Z)
	end

	local function rumoAte(alvo: Model): Vector3
		local rumo = plano(alvo:GetPivot().Position - raiz.Position)
		return if rumo.Magnitude > 0.5 then rumo.Unit else raiz.CFrame.LookVector
	end

	local function perseguir(tempo: number)
		acao("Andando")
		local fim = os.clock() + tempo
		local alvo = escolherAlvo()
		local lado = if sorteio:NextNumber() < 0.5 then 1 else -1
		while os.clock() < fim and alvo and alvo.Parent and not interrompido() do
			local dt = RunService.Heartbeat:Wait()
			local rumo = plano(alvo:GetPivot().Position - raiz.Position)
			if rumo.Magnitude > 0.5 then
				local frente = rumo.Unit
				local girar = Vector3.new(-frente.Z, 0, frente.X) * lado
				local longe = 20 * escala
				local mover = if rumo.Magnitude > longe + 6 then frente elseif rumo.Magnitude < longe - 8 then -frente else girar
				local novo = limitar(plano(raiz.Position) + mover * C.andar * lentidao() * dt)
				colocar(novo, raiz.CFrame.LookVector:Lerp(frente, math.min(1, dt * 6)))
			end
		end
	end


	local function mudarEscala(nova: number)
		escala = nova
		modelo:ScaleTo(nova)
		modelo:SetAttribute("Escala", nova)
		colocar(plano(raiz.Position), raiz.CFrame.LookVector)
	end

	-- Liga as peças para que o corpo se mova a partir da raiz.
	local function montar()
		local corpo = modelo:WaitForChild("Corpo") :: Model
		local pivoDoCorpo = corpo:WaitForChild("Pivo") :: BasePart
		local soltar: { BasePart } = {}
		for _, grupo in modelo:GetChildren() do
			if grupo:IsA("Model") then
				local pivo = grupo:WaitForChild("Pivo") :: BasePart
				local pai: BasePart = if grupo == corpo then raiz else pivoDoCorpo
				local junta = Instance.new("Weld")
				junta.Name = "Junta"
				junta.Part0 = pai
				junta.Part1 = pivo
				junta.C0 = pai.CFrame:ToObjectSpace(pivo.CFrame)
				junta:SetAttribute("Repouso", junta.C0)
				junta.Parent = pivo
				table.insert(soltar, pivo)
				for _, parte in grupo:GetChildren() do
					if parte:IsA("BasePart") and parte ~= pivo then
						local solda = Instance.new("Weld")
						solda.Name = "Fixo"
						solda.Part0 = pivo
						solda.Part1 = parte
						solda.C0 = pivo.CFrame:ToObjectSpace(parte.CFrame)
						solda.Parent = parte
						parte.Massless = true
						table.insert(soltar, parte)
					end
				end
			end
		end
		for _, parte in soltar do
			parte.Anchored = false
		end
		modelo.PrimaryPart = raiz
	end


	local function vencido(): boolean
		return modelo:GetAttribute("Vencido") == true
	end

	-- "rodada" escolhe e executa um ataque; "aoReiniciar" devolve a arena ao normal.
	local function iniciar(segundaFase: () -> (), rodada: (fase: number, contador: number) -> (), aoReiniciar: () -> (), voo: Voo?)
		if voo then
			modelo.PrimaryPart = raiz
		else
			montar()
		end
		humanoide.RequiresNeck = false
		humanoide.BreakJointsOnDeath = false
		humanoide.EvaluateStateMachine = false
		humanoide.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoide.MaxHealth = C.vida
		humanoide.Health = C.vida
		humanoide.Parent = modelo
		modelo:SetAttribute("Chefe", true)
		modelo:SetAttribute("Titulo", C.titulo)

		local convite = Instance.new("ProximityPrompt")
		convite.ActionText = "Enfrentar"
		convite.ObjectText = nome
		convite.HoldDuration = 0.4
		convite.MaxActivationDistance = 24
		convite.RequiresLineOfSight = false
		convite.Parent = if voo then voo.convite else raiz

		local function voltarAoInicio()
			for _, atributo in { "Lutando", "Vulneravel", "Vencido", "Oculto", "Exposto" } do
				modelo:SetAttribute(atributo, false)
			end
			Combate.lutas[modelo] = nil
			modelo:SetAttribute("Fase", 1)
			modelo:SetAttribute("AcorrentadoAte", 0)
			modelo:SetAttribute("EstaticoAte", 0)
			modelo:SetAttribute("ParalisadoAte", 0)
			modelo:SetAttribute("ImuneAParalisiaAte", 0)
			modelo:SetAttribute("ExpostoAte", 0)
			modelo:SetAttribute("Frio", 0)
			humanoide.Health = humanoide.MaxHealth
			if voo then
				voo.voltar()
			else
				mudarEscala(1)
				colocar(plano(C.centro), C.frente)
				acao("Sentado")
			end
			aoReiniciar()
			convite.Enabled = true
		end

		-- Mais gente na arena, mais vida, na mesma porcentagem. Não diminui se alguém sai.
		local function acompanharGrupo(quantos: number)
			local total = C.vida * (1 + C.vidaPorJogadorExtra * (quantos - 1))
			if total > humanoide.MaxHealth then
				local parte = humanoide.Health / humanoide.MaxHealth
				humanoide.MaxHealth = total
				humanoide.Health = total * parte
			end
		end

		local function lutar()
			convite.Enabled = false
			humanoide.MaxHealth = C.vida
			humanoide.Health = C.vida
			acompanharGrupo(#jogadoresNaArena())
			modelo:SetAttribute("Lutando", true)
			avisar(C.titulo)
			if voo then
				voo.chegar()
			else
				acao("Uivo")
				efeito("Tremor", { ponto = raiz.Position, forca = 0.8 })
				task.wait(1.4)
			end
			modelo:SetAttribute("Vulneravel", true)
			local luta = Maestria.comecar(nome, jogadoresNaArena)
			Combate.lutas[modelo] = luta
			-- Um ataque dura segundos: quem entra e sai no meio dele também passou pela luta.
			task.spawn(function()
				while Combate.lutas[modelo] == luta do
					for _, personagem in jogadoresNaArena() do
						local jogador = Players:GetPlayerFromCharacter(personagem)
						if jogador then
							luta.passaram[jogador] = true
						end
					end
					task.wait(0.25)
				end
			end)

			local contador = 0
			while not interrompido() do
				if #jogadoresNaArena() == 0 then
					task.wait(2.5)
					-- A queimadura pode vencer o chefe depois que o último caiu.
					if interrompido() then
						break
					end
					if #jogadoresNaArena() == 0 then
						-- A arena está vazia: o recado vai para quem lutou e caiu ou fugiu.
						for jogador in luta.passaram do
							if jogador.Parent then
								Remotes.Aviso:FireClient(jogador, nome .. " venceu desta vez. Tente de novo.", 3)
							end
						end
						voltarAoInicio()
						return
					end
				end
				acompanharGrupo(#jogadoresNaArena())
				if modelo:GetAttribute("Fase") == 1 and humanoide.Health <= humanoide.MaxHealth / 2 then
					modelo:SetAttribute("Fase", 2)
					segundaFase()
				end
				local fase = modelo:GetAttribute("Fase") :: number
				local folga = if fase == 2 then 0.7 else 1.3
				if voo then
					voo.perseguir(folga)
				else
					perseguir(folga)
				end
				if interrompido() then
					break
				end
				contador += 1
				rodada(fase, contador)
			end

			for _, atributo in { "Vulneravel", "Oculto", "Exposto" } do
				modelo:SetAttribute(atributo, false)
			end
			if voo then
				voo.descansar()
			else
				colocar(plano(raiz.Position), raiz.CFrame.LookVector)
			end
			acao("Derrotado")
			efeito("Vitoria", { ponto = plano(raiz.Position) + Vector3.new(0, 3, 0) })
			avisar(C.frase, 6)
			task.wait(9)
			voltarAoInicio()
		end

		convite.Triggered:Connect(function()
			if not modelo:GetAttribute("Lutando") then
				lutar()
			end
		end)
		voltarAoInicio()
	end

	-- Sorteia um ataque pelo peso, sem repetir o anterior.
	local ultimo = ""
	local function sortear(pesos: { [string]: number }): string
		pesos[ultimo] = 0
		local total = 0
		for _, peso in pesos do
			total += peso
		end
		local ponto = sorteio:NextNumber(0, total)
		for qual, peso in pesos do
			ponto -= peso
			if ponto <= 0 and peso > 0 then
				ultimo = qual
				return qual
			end
		end
		return ultimo
	end

	local function distanciaDoAlvo(): number
		local alvo = escolherAlvo()
		return if alvo then plano(alvo:GetPivot().Position - raiz.Position).Magnitude else 30
	end

	return {
		modelo = modelo, raiz = raiz, sorteio = sorteio, efeito = efeito, avisar = avisar, acao = acao, plano = plano,
		limitar = limitar, colocar = colocar, jogadoresNaArena = jogadoresNaArena, escolherAlvo = escolherAlvo,
		interrompido = interrompido, ferirPerto = ferirPerto, ferirLeque = ferirLeque, correr = correr, chao = chao,
		rumoAte = rumoAte, mudarEscala = mudarEscala, vencido = vencido, iniciar = iniciar, sortear = sortear,
		distanciaDoAlvo = distanciaDoAlvo, noAlto = noAlto, lentidao = lentidao,
		escala = function(): number
			return escala
		end,
	}
end

return Chefe
