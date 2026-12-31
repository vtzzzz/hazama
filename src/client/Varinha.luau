--!strict
-- A varinha é desenhada na tela de cada jogador e colocada na mão a cada quadro.
-- Não usa solda nem física: não cai, não se solta e não some se o corpo mudar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Malhas = require(script.Parent:WaitForChild("Malhas"))
local Config = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("Config"))

local Varinha = {}

type Posta = { modelo: Model, partes: { BasePart }, lugares: { CFrame }, gema: Part, brilho: PointLight, acao: number, alvo: number, ritmo: number, acesas: { BasePart }, malha: boolean }
local postas: { [Player]: Posta } = {}

local pasta = Instance.new("Folder")
pasta.Name = "Varinhas"
pasta.Parent = workspace

local function criar(jogador: Player): Posta
	-- A malha 3D quando já está pronta; antes disso, uma versão simples em peças.
	local emMalha = Malhas.pronta("Varinha")
	local modelo: Model
	local acesas: { BasePart } = {}
	if emMalha then
		modelo = Instance.new("Model")
		for nome, m in Malhas.todas("Varinha") do
			local p = m.peca:Clone()
			p.CFrame = CFrame.new(m.centro)
			p.Parent = modelo
			if nome ~= "corpo" then
				-- Os olhos da caveira e os veios da madeira têm a cor da magia.
				table.insert(acesas, p)
			end
		end
	else
		modelo = ReplicatedStorage:WaitForChild("Modelos"):WaitForChild("Varinha"):Clone() :: Model
		for _, p in modelo:GetDescendants() do
			if p:IsA("BasePart") and p.Name == "Olho" then
				table.insert(acesas, p)
			end
		end
	end
	modelo.Name = jogador.Name
	local partes: { BasePart }, lugares: { CFrame } = {}, {}
	local function por(p: BasePart)
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		table.insert(partes, p)
		table.insert(lugares, p.CFrame)
	end
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") then
			por(p)
		end
	end
	local gema = Instance.new("Part")
	gema.Name = "Gema"
	gema.Shape = Enum.PartType.Ball
	gema.Size = Vector3.one * 0.17
	gema.Material = Enum.Material.Neon
	gema.CastShadow = false
	gema.CFrame = CFrame.new(0, 0, -4.92)
	por(gema)
	gema.Parent = modelo
	local brilho = Instance.new("PointLight")
	brilho.Range = 9
	brilho.Brightness = 1.6
	brilho.Parent = gema
	modelo.Parent = pasta
	print(string.format("[Hazama] Varinha de %s criada com %d peças.", jogador.Name, #partes))
	return { modelo = modelo, partes = partes, lugares = lugares, gema = gema, brilho = brilho, acao = 0, alvo = 0, ritmo = 12, acesas = acesas, malha = emMalha }
end

-- Em ação a varinha segue a linha do braço; em descanso aponta para cima.
function Varinha.apontar(personagem: Model, emAcao: boolean, tempo: number)
	local jogador = Players:GetPlayerFromCharacter(personagem)
	local posta = jogador and postas[jogador]
	if posta then
		posta.alvo = if emAcao then 1 else 0
		posta.ritmo = if tempo <= 0 then 1000 else 4 / tempo
	end
end

function Varinha.ponta(jogador: Player?): Vector3?
	local posta = jogador and postas[jogador]
	return if posta and posta.modelo.Parent then posta.gema.Position else nil
end

local function colocar(jogador: Player, dt: number)
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local posta = postas[jogador]
	if not personagem or not raiz or not raiz:IsA("BasePart") or not humanoide or humanoide.Health <= 0 then
		if posta then
			posta.modelo.Parent = nil
		end
		return
	end
	if posta and not posta.malha and Malhas.pronta("Varinha") then
		posta.modelo:Destroy()
		posta = nil :: any
	end
	if not posta then
		posta = criar(jogador)
		postas[jogador] = posta
	end
	posta.modelo.Parent = pasta

	-- Mão do R15, braço do R6 ou, na falta dos dois, o lado do corpo.
	local mao = personagem:FindFirstChild("RightHand")
	local braco = personagem:FindFirstChild("Right Arm")
	local punho: Vector3
	local linha: Vector3
	if mao and mao:IsA("BasePart") then
		punho = mao.Position
		linha = -mao.CFrame.UpVector
	elseif braco and braco:IsA("BasePart") then
		punho = braco.CFrame * Vector3.new(0, -braco.Size.Y * 0.45, 0)
		linha = -braco.CFrame.UpVector
	else
		punho = raiz.CFrame * Vector3.new(1.5, 0, -0.8)
		linha = raiz.CFrame.LookVector
	end

	posta.acao += (posta.alvo - posta.acao) * (1 - math.exp(-posta.ritmo * dt))
	local descanso = raiz.CFrame:VectorToWorldSpace(Vector3.new(0.42, 0.72, -0.55))
	-- Correndo, a varinha fica para trás junto com o braço.
	local veloz = math.clamp((raiz.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude / 9 - 2.6, 0, 1)
	descanso = descanso:Lerp(raiz.CFrame:VectorToWorldSpace(Vector3.new(0.3, 0.25, 0.95)), veloz)
	local rumo = descanso:Lerp(linha, posta.acao)
	local cima = if math.abs(rumo.Unit.Y) > 0.97 then raiz.CFrame.LookVector else Vector3.yAxis
	local base = CFrame.lookAlong(punho, rumo, cima)
	local onde = table.create(#posta.partes) :: { CFrame }
	for i, lugar in posta.lugares do
		onde[i] = base * lugar
	end
	workspace:BulkMoveTo(posta.partes, onde, Enum.BulkMoveMode.FireCFrameChanged)

	-- Sem cor até a magia do jogador chegar do servidor.
	local magia = jogador:GetAttribute("Magia") :: string?
	local cor = if magia then Config.CorDoElemento[magia] else Color3.new(1, 1, 1)
	if posta.gema.Color ~= cor then
		posta.gema.Color = cor
		for _, p in posta.acesas do
			p.Color = cor
		end
		posta.brilho.Color = cor
	end
end

function Varinha.iniciar()
	task.spawn(function()
		Malhas.preparar("Varinha")
		Malhas.preparar("Efeitos")
		Malhas.preparar("Leao")
	end)
	RunService:BindToRenderStep("VarinhaHazama", Enum.RenderPriority.Last.Value, function(dt)
		for _, jogador in Players:GetPlayers() do
			colocar(jogador, dt)
		end
	end)
	Players.PlayerRemoving:Connect(function(jogador)
		local posta = postas[jogador]
		if posta then
			posta.modelo:Destroy()
			postas[jogador] = nil
		end
	end)
end

return Varinha
