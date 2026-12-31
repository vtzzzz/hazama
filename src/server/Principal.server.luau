--!strict
-- Entrada do servidor: prepara jogadores, mana e recebe os feitiços.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)
local CampoDeTreino = require(script.Parent.CampoDeTreino)
local Combate = require(script.Parent.Combate)
local Fogo = require(script.Parent.Fogo)
local Iron = require(script.Parent.Iron)
local Kira = require(script.Parent.Kira)
local Koda = require(script.Parent.Koda)
local Tenryu = require(script.Parent.Tenryu)
local Trovao = require(script.Parent.Trovao)

local Remotes = ReplicatedStorage.Remotes
local recargas: { [Player]: { [string]: number } } = {}

local esquivas: { [Player]: number } = {}

local function aoNascer(personagem: Model)
	local humanoide = personagem:WaitForChild("Humanoid", 10)
	if not humanoide or not humanoide:IsA("Humanoid") then
		return
	end
	humanoide.MaxHealth = Config.VidaMaxima
	humanoide.Health = Config.VidaMaxima
	personagem:SetAttribute("Escudo", 0)
	personagem:WaitForChild("HumanoidRootPart", 10)
end

-- Kit de cada magia, enquanto o jogador estiver no servidor.
local montados: { [Player]: { [string]: { string } } } = {}

local function usarMagia(jogador: Player, magia: string)
	local meus = montados[jogador] or {}
	montados[jogador] = meus
	jogador:SetAttribute("Magia", magia)
	jogador:SetAttribute("Kit", table.concat(meus[magia] or Config.Magias[magia].inicial, ","))
end

local function emCombate(jogador: Player): boolean
	if ((jogador:GetAttribute("Combo") :: number?) or 0) > 0 then
		Remotes.Aviso:FireClient(jogador, "Termine o combate para mexer no kit", 1.5)
		return true
	end
	return false
end

local function aoEntrar(jogador: Player)
	recargas[jogador] = {}
	jogador:SetAttribute("Mana", Config.ManaMaxima)
	jogador:SetAttribute("Combo", 0)
	usarMagia(jogador, "Fogo")
	jogador:SetAttribute("BonusDoCombo", 0)
	jogador.CharacterAdded:Connect(function(personagem)
		jogador:SetAttribute("Mana", Config.ManaMaxima)
		aoNascer(personagem)
	end)
	if jogador.Character then
		task.spawn(aoNascer, jogador.Character)
	end
end

local function numeroValido(n: number): boolean
	return n == n and math.abs(n) < 1e5
end

-- O cliente só manda "quero usar X mirando em Y". O servidor confere o resto.
Remotes.Conjurar.OnServerEvent:Connect(function(jogador: Player, id: unknown, mira: unknown, cargaPedida: unknown, giroPedido: unknown)
	if typeof(id) ~= "string" or typeof(mira) ~= "Vector3" then
		return
	end
	if not (numeroValido(mira.X) and numeroValido(mira.Y) and numeroValido(mira.Z)) then
		return
	end
	if not Config.kitTem(jogador, id) then
		return
	end
	local habilidade = Config.Habilidades[id]
	local usar = Fogo.usar[id] or Trovao.usar[id]
	local minhas = recargas[jogador]
	local personagem = jogador.Character
	if not habilidade or not usar or not minhas or not personagem then
		return
	end
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	local humanoide = personagem:FindFirstChildOfClass("Humanoid")
	if not raiz or not raiz:IsA("BasePart") or not humanoide or humanoide.Health <= 0 then
		return
	end

	if personagem:GetAttribute("PuxandoSol") then
		return
	end

	local agora = os.clock()
	local giro = if typeof(giroPedido) == "number" and numeroValido(giroPedido) then giroPedido else 0
	local limite = Config.Habilidades[id].alcance
	local segundo = Fogo.segundo[id] or Trovao.segundo[id]
	if segundo and personagem:GetAttribute(segundo.ativo) then
		-- Segundo toque: não gasta mana nem espera recarga.
		local ate = mira - raiz.Position
		local ponto = if limite > 0 and ate.Magnitude > limite then raiz.Position + ate.Unit * limite else mira
		segundo.usar({ jogador = jogador, personagem = personagem, raiz = raiz, origem = raiz.Position, alvo = ponto, carga = 0, giro = giro })
		return
	end
	if agora < (minhas[id] or 0) - 0.05 then
		return
	end
	-- A carga só vale se deu tempo de carregar desde o último uso.
	local carga = 0
	if habilidade.modo == "carga" and typeof(cargaPedida) == "number" and cargaPedida == cargaPedida then
		local livre = agora - (minhas[id] or 0)
		carga = math.clamp(math.min(cargaPedida, (livre + 0.15) / Config.BolaDeFogo.tempoDeCarga), 0, 1)
	end
	local mana = (jogador:GetAttribute("Mana") :: number?) or 0
	if mana < habilidade.mana then
		Remotes.Aviso:FireClient(jogador, "Mana insuficiente", 1.2)
		return
	end

	local origem = raiz.Position + raiz.CFrame.RightVector * 1.2 + raiz.CFrame.LookVector * 1.5 + Vector3.new(0, 0.6, 0)
	local caminho = mira - raiz.Position
	local alvo = if caminho.Magnitude > habilidade.alcance and habilidade.alcance > 0
		then raiz.Position + caminho.Unit * habilidade.alcance
		else mira

	minhas[id] = agora + habilidade.recarga
	jogador:SetAttribute("Mana", mana - habilidade.mana)
	if habilidade.mana > 0 then
		Remotes.Recarga:FireClient(jogador, id, habilidade.recarga)
	end
	usar({ jogador = jogador, personagem = personagem, raiz = raiz, origem = origem, alvo = alvo, carga = carga, giro = giro })
end)

-- T passa para a próxima magia, com o kit que o jogador montou nela.
Remotes.TrocarKit.OnServerEvent:Connect(function(jogador: Player)
	if not emCombate(jogador) then
		local atual = table.find(Config.OrdemDasMagias, (jogador:GetAttribute("Magia") :: string?) or "Fogo") or 1
		usarMagia(jogador, Config.OrdemDasMagias[atual % #Config.OrdemDasMagias + 1])
	end
end)

-- Pedido do Livro de Magias. O servidor confere cada habilidade.
Remotes.MontarKit.OnServerEvent:Connect(function(jogador: Player, magia: unknown, pedido: unknown)
	if typeof(magia) ~= "string" or typeof(pedido) ~= "table" or emCombate(jogador) then
		return
	end
	local kit: { string } = {}
	for i = 1, 5 do
		local id = (pedido :: any)[i]
		if typeof(id) ~= "string" then
			return
		end
		kit[i] = id
	end
	if Config.kitValido(magia, kit) then
		local meus = montados[jogador] or {}
		montados[jogador] = meus
		meus[magia] = kit
		usarMagia(jogador, magia)
	end
end)

-- A esquiva protege por um instante. O servidor confere a recarga.
Remotes.Esquivar.OnServerEvent:Connect(function(jogador: Player, giro: unknown)
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if typeof(giro) ~= "number" or not numeroValido(giro) or not personagem or not humanoide or humanoide.Health <= 0 or personagem:GetAttribute("PuxandoSol") then
		return
	end
	local agora = os.clock()
	local d = Config.Movimento.esquiva
	if agora < (esquivas[jogador] or 0) - 0.05 then
		return
	end
	esquivas[jogador] = agora + d.recarga
	personagem:SetAttribute("InvulneravelAte", math.max((personagem:GetAttribute("InvulneravelAte") :: number?) or 0, agora + d.protecao))
	Remotes.Efeito:FireAllClients("Esquiva", { quem = personagem, autor = jogador, giro = giro })
end)

RunService.Heartbeat:Connect(function(dt)
	for _, jogador in Players:GetPlayers() do
		local mana = (jogador:GetAttribute("Mana") :: number?) or Config.ManaMaxima
		if mana < Config.ManaMaxima then
			jogador:SetAttribute("Mana", math.min(Config.ManaMaxima, mana + Config.ManaPorSegundo * dt))
		end
	end
end)

Players.PlayerAdded:Connect(aoEntrar)
Players.PlayerRemoving:Connect(function(jogador)
	recargas[jogador] = nil
	esquivas[jogador] = nil
	montados[jogador] = nil
	Combate.esquecer(jogador)
end)
for _, jogador in Players:GetPlayers() do
	task.spawn(aoEntrar, jogador)
end

Combate.iniciar()
CampoDeTreino.montar()
Koda.iniciar()
Iron.iniciar()
Kira.iniciar()
Tenryu.iniciar()
