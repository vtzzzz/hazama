--!strict
-- O que cada jogador juntou. Fica guardado entre partidas.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bestiario = require(ReplicatedStorage.Hazama.Bestiario)
local Remotes = ReplicatedStorage.Remotes

local Mochila = {}

type Itens = { [string]: number }
-- "ganhos" é o que entrou desde a última gravação. Só ele é somado ao que está guardado: assim uma leitura que falhou nunca apaga nada.
type Bolsa = { itens: Itens, ganhos: Itens, lida: boolean, gravando: boolean }
local bolsas: { [Player]: Bolsa } = {}

local function limpar(cru: any): Itens
	local certos: Itens = {}
	if typeof(cru) == "table" then
		for id, n in cru do
			if typeof(id) == "string" and Bestiario.itens[id] and typeof(n) == "number" and n == n and n > 0 then
				certos[id] = math.min(math.floor(n), Bestiario.limite)
			end
		end
	end
	return certos
end

local function somar(a: Itens, b: Itens): Itens
	local total = table.clone(a)
	for id, n in b do
		total[id] = math.min((total[id] or 0) + n, Bestiario.limite)
	end
	return total
end

local function guardar(jogador: Player, bolsa: Bolsa): boolean
	if bolsa.gravando or not next(bolsa.ganhos) then
		return true
	end
	bolsa.gravando = true
	local indo = bolsa.ganhos
	bolsa.ganhos = {}
	local certo, erro = pcall(function()
		DataStoreService:GetDataStore("Mochila"):UpdateAsync("Itens_" .. jogador.UserId, function(atual)
			return somar(limpar(atual), indo)
		end)
	end)
	if not certo then
		bolsa.ganhos = somar(indo, bolsa.ganhos)
		warn("Mochila: não deu para guardar os itens de " .. jogador.Name .. ". " .. tostring(erro))
	end
	bolsa.gravando = false
	return certo
end

function Mochila.quantos(jogador: Player, id: string): number
	local bolsa = bolsas[jogador]
	return bolsa and bolsa.itens[id] or 0
end

-- "onde" é de onde o item sai voando, só para o efeito.
function Mochila.dar(jogador: Player, id: string, quantos: number, onde: Vector3?)
	local bolsa = bolsas[jogador]
	if not bolsa or not Bestiario.itens[id] then
		return
	end
	local antes = bolsa.itens[id] or 0
	local entra = math.min(quantos, Bestiario.limite - antes)
	if entra <= 0 then
		Remotes.Aviso:FireClient(jogador, "A mochila está cheia de " .. Bestiario.itens[id].nome, 2)
		return
	end
	bolsa.itens[id] = antes + entra
	bolsa.ganhos[id] = (bolsa.ganhos[id] or 0) + entra
	Remotes.Mochila:FireClient(jogador, bolsa.itens, { id = id, quantos = entra, onde = onde })
end

local function entrar(jogador: Player)
	local bolsa: Bolsa = { itens = {}, ganhos = {}, lida = false, gravando = false }
	bolsas[jogador] = bolsa
	for tentativa = 1, 3 do
		if tentativa > 1 then
			task.wait(1)
		end
		local certo, achado = pcall(function()
			return DataStoreService:GetDataStore("Mochila"):GetAsync("Itens_" .. jogador.UserId)
		end)
		if certo then
			-- O que ele juntou enquanto a leitura não vinha continua valendo.
			bolsa.itens = somar(limpar(achado), bolsa.itens)
			bolsa.lida = true
			break
		elseif not jogador.Parent then
			return
		elseif tentativa == 3 then
			warn("Mochila: os itens de " .. jogador.Name .. " não foram lidos; os novos ainda serão somados aos guardados. " .. tostring(achado))
		end
	end
	Remotes.Mochila:FireClient(jogador, bolsa.itens, nil)
end

function Mochila.iniciar()
	Players.PlayerAdded:Connect(entrar)
	for _, jogador in Players:GetPlayers() do
		task.spawn(entrar, jogador)
	end
	Players.PlayerRemoving:Connect(function(jogador)
		local bolsa = bolsas[jogador]
		bolsas[jogador] = nil
		if bolsa then
			while bolsa.gravando do
				task.wait(0.1)
			end
			guardar(jogador, bolsa)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(90)
			for jogador, bolsa in table.clone(bolsas) do
				guardar(jogador, bolsa)
				task.wait(0.5)
			end
		end
	end)
	-- Servidor fechando: espera as gravações.
	game:BindToClose(function()
		local faltam = 0
		for jogador, bolsa in table.clone(bolsas) do
			faltam += 1
			task.spawn(function()
				guardar(jogador, bolsa)
				faltam -= 1
			end)
		end
		local ate = os.clock() + 20
		while faltam > 0 and os.clock() < ate do
			task.wait(0.1)
		end
	end)
end

return Mochila
