--!strict
-- Malhas 3D de verdade, montadas pelo próprio jogo a partir de src/malhas.
-- Não é preciso importar nada. Se o Roblox recusar (em jogo publicado, é preciso
-- ligar "Allow Mesh / Image APIs" em Experience Settings > Security), tudo
-- continua funcionando com os modelos de peças.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Malhas = {}

type Dado = { material: string, cor: { number }, centro: { number }, tamanho: { number }, dados: { string } }
export type Molde = { peca: BasePart, centro: Vector3, tamanho: Vector3 }

local moldes: { [string]: { [string]: Molde } } = {}
local estado: { [string]: string } = {}
local editaveis: { any } = {} -- segura as malhas vivas enquanto o jogo roda

local VALOR = table.create(256, 0)
for i = 1, 64 do
	VALOR[string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", i)] = i - 1
end

local function decodificar(partes: { string }): buffer
	local total = 0
	for _, s in partes do
		total += #s
	end
	local b = buffer.create(total // 4 * 3)
	local n = 0
	for _, s in partes do
		for i = 1, #s, 4 do
			local a1, a2, a3, a4 = string.byte(s, i, i + 3)
			local v = VALOR[a1] * 262144 + VALOR[a2] * 4096 + VALOR[a3] * 64 + VALOR[a4]
			buffer.writeu8(b, n, v // 65536)
			buffer.writeu8(b, n + 1, v // 256 % 256)
			buffer.writeu8(b, n + 2, v % 256)
			n += 3
		end
	end
	return b
end

-- Formato: nº de vértices e de triângulos (u32), posições (3 u16), cores (u16, 5-6-5), triângulos (3 u16).
local contados = 0
local function construir(_nome: string, d: Dado): BasePart
	local b = decodificar(d.dados)
	local nv, nf = buffer.readu32(b, 0), buffer.readu32(b, 4)
	local tam = Vector3.new(d.tamanho[1], d.tamanho[2], d.tamanho[3])
	local malha = (AssetService :: any):CreateEditableMesh()
	local vertices = table.create(nv, 0)
	local cores = table.create(nv, 0)
	local idDaCor: { [number]: number } = {}
	local pintada = false
	for i = 0, nv - 1 do
		local o = 8 + i * 6
		vertices[i + 1] = malha:AddVertex(Vector3.new(
			(buffer.readu16(b, o) / 65535 - 0.5) * tam.X,
			(buffer.readu16(b, o + 2) / 65535 - 0.5) * tam.Y,
			(buffer.readu16(b, o + 4) / 65535 - 0.5) * tam.Z
		))
		local c = buffer.readu16(b, 8 + nv * 6 + i * 2)
		if not idDaCor[c] then
			idDaCor[c] = malha:AddColor(Color3.new((c // 2048) / 31, (c // 32 % 64) / 63, (c % 32) / 31), 1)
		end
		cores[i + 1] = idDaCor[c]
		pintada = pintada or c ~= 65535
	end
	local inicio = 8 + nv * 8
	for i = 0, nf - 1 do
		local o = inicio + i * 6
		local x, y, z = buffer.readu16(b, o) + 1, buffer.readu16(b, o + 2) + 1, buffer.readu16(b, o + 4) + 1
		local face = malha:AddTriangle(vertices[x], vertices[y], vertices[z])
		if pintada then
			malha:SetFaceColors(face, { cores[x], cores[y], cores[z] })
		end
	end
	-- A versão de tamanho fixo gasta menos memória.
	pcall(function()
		local fixa = (AssetService :: any):CreateEditableMeshAsync((Content :: any).fromObject(malha), { FixedSize = true })
		if fixa then
			malha:Destroy()
			malha = fixa
		end
	end)
	table.insert(editaveis, malha)
	local conteudo = (Content :: any).fromObject(malha)
	local ok, peca = pcall(function()
		return (AssetService :: any):CreateMeshPartAsync(conteudo, { CollisionFidelity = Enum.CollisionFidelity.Box })
	end)
	if not ok then
		peca = (AssetService :: any):CreateMeshPartAsync(conteudo)
	end
	contados += nf
	if contados > 5000 then
		contados = 0
		task.wait()
	end
	return peca
end

local ocupado = false

-- Monta um arquivo inteiro. Demora alguns quadros; devolve se deu certo.
function Malhas.preparar(arquivo: string): boolean
	while estado[arquivo] == "montando" do
		task.wait(0.1)
	end
	if estado[arquivo] then
		return estado[arquivo] == "pronta"
	end
	estado[arquivo] = "montando"
	-- Um arquivo por vez, para não travar a entrada no jogo.
	while ocupado do
		task.wait()
	end
	ocupado = true
	local ok, erro = pcall(function()
		local modulo = ReplicatedStorage:WaitForChild("Malhas"):WaitForChild(arquivo) :: ModuleScript
		local dados = (require :: any)(modulo) :: { [string]: Dado }
		local novos: { [string]: Molde } = {}
		for nome, d in dados do
			local p = construir(arquivo .. "/" .. nome, d)
			p.Name = nome
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Material = (Enum.Material :: any)[d.material]
			p.Color = Color3.fromRGB(d.cor[1], d.cor[2], d.cor[3])
			p.CastShadow = d.material ~= "Neon"
			local tamanho = Vector3.new(d.tamanho[1], d.tamanho[2], d.tamanho[3])
			p.Size = tamanho
			novos[nome] = { peca = p, centro = Vector3.new(d.centro[1], d.centro[2], d.centro[3]), tamanho = tamanho }
		end
		moldes[arquivo] = novos
	end)
	ocupado = false
	estado[arquivo] = if ok then "pronta" else "falhou"
	if ok then
		print(string.format("[Hazama] Malhas 3D de %s prontas.", arquivo))
	else
		warn(string.format("[Hazama] Malhas 3D de %s não puderam ser montadas; usando as peças. Motivo: %s", arquivo, tostring(erro)))
	end
	return ok
end

function Malhas.pronta(arquivo: string): boolean
	return estado[arquivo] == "pronta"
end

function Malhas.molde(arquivo: string, nome: string): Molde?
	local lista = moldes[arquivo]
	return lista and lista[nome]
end

function Malhas.todas(arquivo: string): { [string]: Molde }
	return moldes[arquivo] or {}
end

function Malhas.nova(arquivo: string, nome: string): BasePart?
	local m = Malhas.molde(arquivo, nome)
	return if m then m.peca:Clone() else nil
end

-- O que continua sendo peça: juntas, alvos de tiro e o que o código acende ou esconde.
local FICA = { Pivo = true, Alvo = true, Olho = true, PontaDaCauda = true, Coracao = true, Comporta = true }

export type Roupa = { partes: { BasePart }, escalar: (escala: number) -> () }

-- Troca as peças de um modelo pelas malhas. Cada malha acompanha a junta do seu grupo.
function Malhas.vestir(modelo: Model, arquivo: string, pai: Instance, escala: number, parada: boolean?): Roupa
	local partes: { BasePart } = {}
	local postas: { { p: BasePart, w: Weld?, m: Molde } } = {}
	for nome, m in Malhas.todas(arquivo) do
		local grupo = modelo:FindFirstChild((string.match(nome, "^[^_]+") :: string))
		local pivo = grupo and grupo:FindFirstChild("Pivo")
		if pivo and pivo:IsA("BasePart") then
			local p = m.peca:Clone()
			p.Size = m.tamanho * escala
			p.CFrame = pivo.CFrame * CFrame.new(m.centro * escala)
			local w: Weld? = nil
			if not parada then
				local solda = Instance.new("Weld")
				solda.Part0 = pivo
				solda.Part1 = p
				solda.C0 = CFrame.new(m.centro * escala)
				solda.Parent = p
				p.Massless = true
				p.Anchored = false
				w = solda
			end
			p.Parent = pai
			table.insert(partes, p)
			table.insert(postas, { p = p, w = w, m = m })
		end
	end
	for _, grupo in modelo:GetChildren() do
		for _, o in grupo:GetChildren() do
			if o:IsA("BasePart") then
				if not FICA[o.Name] then
					o:Destroy()
				elseif o.Name == "Olho" then
					o.Transparency = 1
				elseif o.Name == "Coracao" then
					table.insert(partes, o)
				end
			end
		end
	end
	return {
		partes = partes,
		escalar = function(nova: number)
			for _, x in postas do
				x.p.Size = x.m.tamanho * nova
				if x.w then
					x.w.C0 = CFrame.new(x.m.centro * nova)
				end
			end
		end,
	}
end

-- Pasta local onde ficam as malhas de cada chefe.
function Malhas.guardar(nome: string): Folder
	local pasta = Instance.new("Folder")
	pasta.Name = "Malhas de " .. nome
	pasta.Parent = workspace
	return pasta
end

return Malhas
