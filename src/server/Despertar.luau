--!strict
-- O Despertar: cada jogador recebe uma magia, uma vez só, guardada para sempre.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Hazama.Config)

local Despertar = {}

-- "ponto" vai de 0 a 1 e cai na fatia de uma das magias, do tamanho do peso dela.
function Despertar.sortear(ponto: number): string
	local total = 0
	for _, peso in Config.PesoDaMagia do
		total += peso
	end
	local falta = ponto * total
	local ultima = Config.OrdemDasMagias[1]
	for _, magia in Config.OrdemDasMagias do
		local peso = Config.PesoDaMagia[magia] or 0
		if peso > 0 then
			ultima = magia
			falta -= peso
			if falta < 0 then
				break
			end
		end
	end
	return ultima
end

-- Espera o DataStore. Sempre devolve uma magia que existe em Config.Magias.
function Despertar.carregar(jogador: Player): string
	local teste = Config.MagiaDeTeste
	if teste and Config.Magias[teste] and RunService:IsStudio() then
		return teste
	end
	local sorteada = Despertar.sortear(Random.new():NextNumber())
	local guardada: any = nil
	-- UpdateAsync lê e grava de uma vez: só escreve quando a leitura deu certo e não havia registro.
	local certo, erro = false, nil :: any
	for tentativa = 1, 3 do
		if tentativa > 1 then
			task.wait(1)
		end
		certo, erro = pcall(function()
			DataStoreService:GetDataStore("Despertar"):UpdateAsync("Magia_" .. jogador.UserId, function(atual)
				guardada = atual
				return if atual == nil then sorteada else nil
			end)
		end)
		if certo or not jogador.Parent then
			break
		end
	end
	if not certo then
		warn("Despertar: a magia de " .. jogador.Name .. " não foi lida nem guardada; vale só nesta sessão. " .. tostring(erro))
	end
	if typeof(guardada) == "string" and Config.Magias[guardada] then
		return guardada
	end
	if guardada ~= nil then
		warn("Despertar: " .. jogador.Name .. " tem guardada uma magia que não existe mais: " .. tostring(guardada))
	end
	return sorteada
end

return Despertar
