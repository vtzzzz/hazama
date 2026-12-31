--!strict
-- O mundo: ergue o terreno ao abrir, leva o jogador pelo mapa e devolve quem cai das ilhas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Lugares = require(ReplicatedStorage.Hazama.Lugares)
local Remotes = ReplicatedStorage.Remotes
local Terreno = workspace.Terrain

type Dados = { centro: Vector3, lado: number, agua: number?, linhas: { string } }

local M = Enum.Material
-- Mesma ordem de MATS em ferramentas/regioes/base.py.
local MATERIAIS: { Enum.Material } = { M.Grass, M.LeafyGrass, M.Rock, M.Slate, M.Basalt, M.Sand, M.Snow, M.Ground, M.Mud, M.Limestone, M.Glacier, M.CrackedLava, M.Cobblestone, M.Sandstone, M.Pavement, M.Glacier }
local PEDRA = { [M.Grass] = M.Ground, [M.LeafyGrass] = M.Ground, [M.Snow] = M.Rock, [M.Pavement] = M.Rock, [M.Cobblestone] = M.Rock }
local FATIA = 16

local valor: { [any]: number } = {}
do
	local n = 0
	for b = 40, 126 do
		if b ~= 92 then
			valor[b] = n
			n += 1
		end
	end
end

local function numero(linha: string, i: number): number
	local a, b = string.byte(linha, i, i + 1)
	return ((valor[a] :: number) * 86 + (valor[b] :: number)) / 20 - 80
end

-- "juntar" é para ilhas que encostam no quadrado de outra: o que já existe ali fica.
local function erguer(d: Dados, juntar: boolean)
	local LADO = d.lado
	local MEIO = (LADO - 1) * 2
	for z0 = 1, LADO, FATIA do
		local z1 = math.min(LADO, z0 + FATIA - 1)
		local topo: { { number } }, base: { { number } }, qual: { { Enum.Material } } = {}, {}, {}
		local alto: number, baixo: number = -math.huge, math.huge
		for x = 1, LADO do
			topo[x], base[x], qual[x] = {}, {}, {}
			for z = z0, z1 do
				local linha = d.linhas[z]
				local i = (x - 1) * 5 + 1
				if linha ~= "" and string.byte(linha, i) ~= 46 then
					local h, f = numero(linha, i), numero(linha, i + 3)
					topo[x][z], base[x][z], qual[x][z] = h, f, MATERIAIS[valor[string.byte(linha, i + 2)] + 1]
					alto, baixo = math.max(alto, h), math.min(baixo, f)
				end
			end
		end
		if alto > -math.huge then
			if d.agua then
				alto = math.max(alto, d.agua)
			end
			local y0, y1 = math.floor((baixo :: number) / 4) * 4, math.ceil((alto :: number) / 4) * 4 + 4
			local ny = (y1 - y0) / 4
			-- Só a faixa de colunas que tem chão.
			local x0, x1 = LADO, 1
			for x = 1, LADO do
				if next(topo[x]) then
					x0, x1 = math.min(x0, x), math.max(x1, x)
				end
			end
			local canto = d.centro + Vector3.new(-MEIO - 2, 0, -MEIO - 2)
			local de = Vector3.new(canto.X + (x0 - 1) * 4, y0, canto.Z + (z0 - 1) * 4)
			local ate = Vector3.new(canto.X + x1 * 4, y1, canto.Z + z1 * 4)
			local onde = Region3.new(de, ate)
			local antesM, antesO = nil :: any, nil :: any
			if juntar then
				antesM, antesO = Terreno:ReadVoxels(onde, 4)
			end
			local mats, ocup = table.create(x1 - x0 + 1), table.create(x1 - x0 + 1)
			for x = x0, x1 do
				local mx, ox = table.create(ny), table.create(ny)
				for iy = 1, ny do
					local my, oy = table.create(z1 - z0 + 1, M.Air), table.create(z1 - z0 + 1, 0)
					local y = y0 + (iy - 1) * 4
					for z = z0, z1 do
						local h = topo[x][z]
						if not h and juntar then
							my[z - z0 + 1] = antesM[x - x0 + 1][iy][z - z0 + 1]
							oy[z - z0 + 1] = antesO[x - x0 + 1][iy][z - z0 + 1]
						elseif h then
							local f, k = base[x][z], z - z0 + 1
							local cheio = math.clamp((h - y) / 4, 0, 1) - math.clamp((f - y) / 4, 0, 1)
							if cheio > 0.02 then
								local mat = qual[x][z]
								my[k] = if h - y > 9 then PEDRA[mat] or mat else mat
								oy[k] = cheio
							elseif d.agua and y >= h - 4 and y < d.agua then
								my[k] = M.Water
								oy[k] = math.clamp((d.agua - y) / 4, 0, 1)
							end
						end
					end
					mx[iy], ox[iy] = my, oy
				end
				mats[x - x0 + 1], ocup[x - x0 + 1] = mx, ox
			end
			Terreno:WriteVoxels(onde, 4, mats :: any, ocup :: any)
		end
		task.wait()
	end
end

local function levar(personagem: Model, lugar: Lugares.Lugar)
	local raiz = personagem:FindFirstChild("HumanoidRootPart")
	if raiz and raiz:IsA("BasePart") then
		personagem:PivotTo(CFrame.lookAlong(lugar.chegada, lugar.olha))
		raiz.AssemblyLinearVelocity = Vector3.zero
	end
end

local prontos: { [string]: boolean } = {}
local ultima: { [Player]: number } = {}

-- Pedido do mapa. Quem está lutando não foge por ele.
Remotes.Viajar.OnServerEvent:Connect(function(jogador: Player, id: unknown)
	local personagem = jogador.Character
	local vida = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if typeof(id) ~= "string" or not prontos[id] or not personagem or not vida or vida.Health <= 0 or personagem:GetAttribute("PuxandoSol") then
		return
	end
	if ((jogador:GetAttribute("Combo") :: number?) or 0) > 0 then
		Remotes.Aviso:FireClient(jogador, "Termine o combate para viajar", 1.5)
		return
	end
	local agora = os.clock()
	if agora - (ultima[jogador] or 0) < 2 then
		return
	end
	ultima[jogador] = agora
	for _, lugar in Lugares.lugares do
		if lugar.id == id then
			levar(personagem, lugar)
		end
	end
end)
Players.PlayerRemoving:Connect(function(jogador)
	ultima[jogador] = nil
end)

-- Quem cai no mar de névoa volta para a chegada mais próxima.
task.spawn(function()
	while true do
		task.wait(0.4)
		for _, jogador in Players:GetPlayers() do
			local personagem = jogador.Character
			local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
			if personagem and raiz and raiz:IsA("BasePart") and raiz.Position.Y < -75 then
				local perto, menor = Lugares.lugares[1], math.huge
				for _, lugar in Lugares.lugares do
					local d = ((raiz.Position - lugar.centro) * Vector3.new(1, 0, 1)).Magnitude - lugar.raio
					if d < menor and prontos[lugar.id] then
						perto, menor = lugar, d
					end
				end
				levar(personagem, perto)
			end
		end
	end
end)

local inicio = os.clock()
for _, lugar in Lugares.lugares do
	local modulo = ServerStorage:WaitForChild("Terreno"):WaitForChild(lugar.id) :: ModuleScript
	erguer((require :: any)(modulo), string.sub(lugar.id, 1, 5) == "Prova")
	prontos[lugar.id] = true
	workspace:SetAttribute("Pronto_" .. lugar.id, true)
end
print(string.format("[Hazama] Mundo pronto: %d lugares em %.1f s.", #Lugares.lugares, os.clock() - inicio))
