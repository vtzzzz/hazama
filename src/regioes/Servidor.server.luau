--!strict
-- Monta o terreno das seis regiões ao abrir e leva o jogador de uma para outra.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Terreno = workspace.Terrain
local pasta = ReplicatedStorage:WaitForChild("Regioes")
local Regioes = require(pasta:WaitForChild("Regioes"))
local Viajar = pasta:WaitForChild("Viajar") :: RemoteEvent
local Pronto = pasta:WaitForChild("Pronto") :: RemoteEvent

type Dados = { centro: Vector3, chegada: Vector3, agua: number?, linhas: { string } }

local M = Enum.Material
-- Mesma ordem de MATS em ferramentas/regioes/base.py.
local MATERIAIS: { Enum.Material } = { M.Grass, M.LeafyGrass, M.Rock, M.Slate, M.Basalt, M.Sand, M.Snow, M.Ground, M.Mud, M.Limestone, M.Glacier, M.CrackedLava, M.Cobblestone, M.Sandstone, M.Pavement, M.Glacier }
local PEDRA = { [M.Grass] = M.Ground, [M.LeafyGrass] = M.Ground, [M.Snow] = M.Rock, [M.Pavement] = M.Rock, [M.Cobblestone] = M.Rock }
local LADO = 113
local MEIO = (LADO - 1) * 2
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

local dados: { [string]: Dados } = {}
for _, nome in Regioes.ordem do
	dados[nome] = (require :: any)(pasta:WaitForChild("Dados"):WaitForChild(nome))
end

local function numero(linha: string, i: number): number
	local a, b = string.byte(linha, i, i + 1)
	return ((valor[a] :: number) * 86 + (valor[b] :: number)) / 20 - 80
end

local function erguer(d: Dados)
	for z0 = 1, LADO, FATIA do
		local z1 = math.min(LADO, z0 + FATIA - 1)
		local topo: { { number } }, base: { { number } }, qual: { { Enum.Material } } = {}, {}, {}
		local alto: number, baixo: number = -math.huge, math.huge
		for x = 1, LADO do
			topo[x], base[x], qual[x] = {}, {}, {}
			for z = z0, z1 do
				local linha = d.linhas[z]
				local i = (x - 1) * 5 + 1
				if string.byte(linha, i) ~= 46 then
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
			local mats, ocup = table.create(LADO), table.create(LADO)
			for x = 1, LADO do
				local mx, ox = table.create(ny), table.create(ny)
				for iy = 1, ny do
					local my, oy = table.create(z1 - z0 + 1, M.Air), table.create(z1 - z0 + 1, 0)
					local y = y0 + (iy - 1) * 4
					for z = z0, z1 do
						local h = topo[x][z]
						if h then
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
				mats[x], ocup[x] = mx, ox
			end
			local canto = d.centro + Vector3.new(-MEIO - 2, 0, -MEIO - 2)
			local de = Vector3.new(canto.X, y0, canto.Z + (z0 - 1) * 4)
			local ate = Vector3.new(canto.X + LADO * 4, y1, canto.Z + z1 * 4)
			Terreno:WriteVoxels(Region3.new(de, ate), 4, mats :: any, ocup :: any)
		end
		task.wait()
	end
end

local function levar(jogador: Player, nome: string)
	local d = dados[nome]
	local corpo = jogador.Character
	if d and corpo and corpo.Parent then
		jogador:SetAttribute("Regiao", nome)
		corpo:PivotTo(CFrame.new(d.chegada + Vector3.new(0, 3, 0)))
		local raiz = corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
		if raiz then
			raiz.AssemblyLinearVelocity = Vector3.zero
		end
	end
end

local prontas: { [string]: boolean } = {}
local function nascer(jogador: Player)
	if not jogador:GetAttribute("Regiao") then
		jogador:SetAttribute("Regiao", "Aokiri")
	end
	jogador.CharacterAdded:Connect(function(corpo)
		local h = corpo:WaitForChild("Humanoid") :: Humanoid
		h.Died:Once(function()
			task.wait(2)
			jogador:LoadCharacterAsync()
		end)
		task.wait()
		levar(jogador, (jogador:GetAttribute("Regiao") or "Aokiri") :: string)
	end)
	jogador:LoadCharacterAsync()
end

Viajar.OnServerEvent:Connect(function(jogador: Player, nome: unknown)
	if typeof(nome) == "string" and prontas[nome] then
		levar(jogador, nome)
	end
end)

local inicio = os.clock()
erguer(dados.Aokiri)
prontas.Aokiri = true
Players.PlayerAdded:Connect(nascer)
for _, j in Players:GetPlayers() do
	task.spawn(nascer, j)
end
for _, nome in Regioes.ordem do
	if not prontas[nome] then
		erguer(dados[nome])
		prontas[nome] = true
	end
	pasta:SetAttribute("Pronta_" .. nome, true)
	Pronto:FireAllClients(nome)
end
print(string.format("[Hazama] Seis regiões prontas em %.1f s.", os.clock() - inicio))

-- Quem cai da ilha volta para a chegada da região.
while true do
	task.wait(0.5)
	for _, j in Players:GetPlayers() do
		local raiz = j.Character and j.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if raiz and raiz.Position.Y < -90 then
			levar(j, (j:GetAttribute("Regiao") or "Aokiri") :: string)
		end
	end
end
