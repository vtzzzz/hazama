--!strict
-- Acha o chão embaixo de um ponto. Serve para o servidor e para a mira do cliente.

local Chao = {}

local PISOS = { "Arena", "Fortaleza", "Santuario", "Altar" }
local BAIXO = 200

-- "acima" é quanto subir antes de procurar o terreno. Pontes, pisos e degraus só contam bem perto do ponto,
-- para a magia não cair em cima de um telhado.
function Chao.em(ponto: Vector3, acima: number): Vector3?
	local base: { Instance } = {}
	for _, nome in PISOS do
		local lugar = workspace:FindFirstChild(nome)
		local piso = lugar and lugar:FindFirstChild("Piso")
		if piso then
			table.insert(base, piso)
		end
	end
	table.insert(base, workspace.Terrain)
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Include
	filtro.IgnoreWater = true
	filtro.FilterDescendantsInstances = base
	local firme = workspace:Raycast(ponto + Vector3.new(0, acima, 0), Vector3.new(0, -acima - BAIXO, 0), filtro)

	local mundo = workspace:FindFirstChild("Mundo")
	if mundo then
		local perto = RaycastParams.new()
		perto.FilterType = Enum.RaycastFilterType.Include
		perto.RespectCanCollide = true
		perto.FilterDescendantsInstances = { mundo }
		local peca = workspace:Raycast(ponto + Vector3.new(0, 3, 0), Vector3.new(0, -14, 0), perto)
		if peca and (not firme or peca.Position.Y > firme.Position.Y) then
			return peca.Position
		end
	end
	return if firme then firme.Position else nil
end

return Chao
