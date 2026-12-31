--!strict
-- Grava e lê no DataStore. Um pedido que falha é repetido até três vezes.

local DataStoreService = game:GetService("DataStoreService")

local Registro = {}
local pendentes = 0

-- "mudar" recebe o valor guardado e devolve o novo, ou nil para só ler. Espera a resposta.
function Registro.atualizar(loja: string, chave: string, mudar: (any) -> any): (boolean, any)
	pendentes += 1
	local certo, erro = false, nil :: any
	for tentativa = 1, 3 do
		if tentativa > 1 then
			task.wait(1)
		end
		certo, erro = pcall(function()
			DataStoreService:GetDataStore(loja):UpdateAsync(chave, mudar)
		end)
		if certo then
			break
		end
	end
	pendentes -= 1
	return certo, erro
end

-- Ao fechar o servidor: dá tempo de as gravações terminarem.
function Registro.esperar()
	local limite = os.clock() + 25
	while pendentes > 0 and os.clock() < limite do
		task.wait(0.1)
	end
end

return Registro
