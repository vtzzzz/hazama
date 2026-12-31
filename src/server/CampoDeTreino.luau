--!strict
-- Monta os bonecos: três parados, um que anda e um que atira.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local Lugares = require(ReplicatedStorage.Hazama.Lugares)
local Combate = require(script.Parent.Combate)

local CampoDeTreino = {}

local pasta = Instance.new("Folder")
pasta.Name = "CampoDeTreino"
pasta.Parent = workspace

local MADEIRA = Color3.fromRGB(150, 108, 66)

local function parte(nome: string, tamanho: Vector3, onde: CFrame, cor: Color3, pai: Instance): Part
	local nova = Instance.new("Part")
	nova.Name = nome
	nova.Size = tamanho
	nova.CFrame = onde
	nova.Color = cor
	nova.Material = Enum.Material.Wood
	nova.Anchored = true
	nova.TopSurface = Enum.SurfaceType.Smooth
	nova.Parent = pai
	return nova
end

local function boneco(nome: string, posicao: Vector3, corDaFaixa: Color3): Model
	local modelo = Instance.new("Model")
	modelo.Name = nome
	local base = CFrame.new(posicao) * CFrame.Angles(0, math.rad(90), 0)
	local tronco = parte("HumanoidRootPart", Vector3.new(2.4, 3, 1.4), base * CFrame.new(0, 3.5, 0), MADEIRA, modelo)
	parte("Head", Vector3.new(1.5, 1.5, 1.5), base * CFrame.new(0, 5.8, 0), MADEIRA, modelo)
	parte("Poste", Vector3.new(0.7, 2, 0.7), base * CFrame.new(0, 1, 0), Color3.fromRGB(96, 68, 42), modelo)
	parte("Bracos", Vector3.new(6, 0.7, 0.7), base * CFrame.new(0, 4.2, 0), MADEIRA, modelo)
	parte("Faixa", Vector3.new(2.5, 0.6, 1.5), base * CFrame.new(0, 3.2, 0), corDaFaixa, modelo)
	modelo.PrimaryPart = tronco

	local humanoide = Instance.new("Humanoid")
	humanoide.RequiresNeck = false
	humanoide.BreakJointsOnDeath = false
	humanoide.EvaluateStateMachine = false
	humanoide.MaxHealth = Config.Boneco.vida
	humanoide.Health = Config.Boneco.vida
	humanoide.DisplayName = nome
	humanoide.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	humanoide.Parent = modelo

	modelo:SetAttribute("Boneco", true)
	modelo:SetAttribute("UltimoGolpe", 0)
	modelo.Parent = pasta

	-- Recupera a vida quando para de apanhar.
	task.spawn(function()
		while modelo.Parent do
			task.wait(0.5)
			if os.clock() - (modelo:GetAttribute("UltimoGolpe") :: number) > Config.Boneco.voltarACurarDepoisDe then
				humanoide.Health = humanoide.MaxHealth
			end
		end
	end)
	return modelo
end

local function fazerAndar(modelo: Model, centro: Vector3, largura: number)
	local tempo = 0
	RunService.Heartbeat:Connect(function(dt)
		if ((modelo:GetAttribute("PresoAte") :: number?) or 0) > os.clock() then
			return
		end
		tempo += dt
		local x = math.sin(tempo * 0.8) * largura
		modelo:PivotTo(CFrame.new(centro + Vector3.new(0, 3.5, x)) * CFrame.Angles(0, math.rad(90), 0))
	end)
end

local function personagemMaisPerto(ponto: Vector3): (Model?, BasePart?)
	local melhor, melhorRaiz, menor = nil :: Model?, nil :: BasePart?, Config.Lancador.alcance
	for _, jogador in Players:GetPlayers() do
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		if raiz and raiz:IsA("BasePart") and humanoide and humanoide.Health > 0 then
			local distancia = (raiz.Position - ponto).Magnitude
			if distancia < menor then
				melhor, melhorRaiz, menor = personagem, raiz, distancia
			end
		end
	end
	return melhor, melhorRaiz
end

local function fazerAtirar(modelo: Model)
	local tronco = modelo.PrimaryPart :: BasePart
	task.spawn(function()
		while modelo.Parent do
			task.wait(Config.Lancador.intervalo)
			while ((modelo:GetAttribute("PresoAte") :: number?) or 0) > os.clock() do
				task.wait(0.1)
			end
			local personagem, raiz = personagemMaisPerto(tronco.Position)
			if personagem and raiz then
				local origem = tronco.Position
				local direcao = (raiz.Position - origem).Unit
				local bola = parte("Pedra", Vector3.one * 1.6, CFrame.new(origem), Color3.fromRGB(120, 110, 170), pasta)
				bola.Shape = Enum.PartType.Ball
				bola.Material = Enum.Material.Neon
				bola.CanCollide = false
				bola.CanQuery = false

				local filtro = RaycastParams.new()
				filtro.FilterType = Enum.RaycastFilterType.Exclude
				filtro.FilterDescendantsInstances = { pasta }
				local posicao, andou = origem, 0
				local conexao: RBXScriptConnection
				conexao = RunService.Heartbeat:Connect(function(dt)
					local passo = Config.Lancador.velocidade * dt
					local achado = workspace:Spherecast(posicao, 0.8, direcao * passo, filtro)
					andou += passo
					posicao += direcao * passo
					bola.Position = posicao
					if achado then
						local atingido = Combate.dono(achado.Instance)
						if atingido then
							Combate.ferirJogador(atingido, Config.Lancador.dano, modelo)
						elseif achado.Instance.Parent == Combate.muralhas then
							Combate.ferirMuralha(achado.Instance, Config.Lancador.dano)
						end
					end
					if achado or andou > Config.Lancador.alcance + 20 then
						conexao:Disconnect()
						bola:Destroy()
					end
				end)
			end
		end
	end)
end

function CampoDeTreino.montar()
	local vermelho = Color3.fromRGB(170, 45, 45)
	local meio = Lugares.treino
	boneco("Boneco", meio + Vector3.new(12, 0, -13), vermelho)
	boneco("Boneco", meio + Vector3.new(14, 0, 0), vermelho)
	boneco("Boneco", meio + Vector3.new(12, 0, 13), vermelho)

	local movel = boneco("Boneco que anda", meio + Vector3.new(-3, 0, 0), Color3.fromRGB(60, 110, 180))
	fazerAndar(movel, meio + Vector3.new(-3, 0, 0), 15)

	local lancador = boneco("Boneco que atira", meio + Vector3.new(-17, 0, 6), Color3.fromRGB(110, 80, 170))
	fazerAtirar(lancador)
end

return CampoDeTreino
