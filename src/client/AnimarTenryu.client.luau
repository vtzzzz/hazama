--!strict
-- O corpo de Tenryū segue o rastro da cabeça, segmento por segmento, como uma
-- cobra. O servidor manda só a posição da cabeça.

local RunService = game:GetService("RunService")

local Auras = require(script.Parent:WaitForChild("AurasDosChefes"))
local Malhas = require(script.Parent:WaitForChild("Malhas"))

local modelo = workspace:WaitForChild("Tenryu") :: Model
local raiz = modelo:WaitForChild("HumanoidRootPart") :: BasePart
local PASSO = 2.15
local GRAO = 0.7 -- distância entre dois pontos do rastro

local pivos: { BasePart } = {}
pivos[1] = modelo:WaitForChild("Cabeca"):WaitForChild("Pivo") :: BasePart
for i = 1, 64 do
	pivos[i + 1] = modelo:WaitForChild(string.format("Seg%02d", i)):WaitForChild("Pivo") :: BasePart
end
local TOTAL = math.ceil((1.2 + 64 * PASSO) / GRAO) + 8

local aura = Auras.vestir(modelo)
task.spawn(function()
	Malhas.preparar("Efeitos")
	if Malhas.preparar("Tenryu") then
		Malhas.vestir(modelo, "Tenryu", Malhas.guardar("Tenryu"), 1)
	end
end)
local suave = raiz.CFrame
local rastro: { Vector3 } = {}
local function semear()
	rastro = {}
	for i = 0, TOTAL do
		rastro[i + 1] = suave.Position - suave.LookVector * GRAO * i
	end
end
semear()

RunService.RenderStepped:Connect(function(dt)
	if (raiz.Position - suave.Position).Magnitude > 60 then
		suave = raiz.CFrame
		semear()
	else
		suave = suave:Lerp(raiz.CFrame, 1 - math.exp(-14 * dt))
	end
	local acao = modelo:GetAttribute("Acao")
	local t = os.clock()
	-- Rugindo, a cabeça sobe e treme; cansada, arfa.
	local cabeca = suave
	if acao == "Rugir" then
		cabeca *= CFrame.Angles(0.24 + math.sin(t * 34) * 0.02, math.sin(t * 27) * 0.03, 0)
	elseif acao == "Inspirar" then
		cabeca *= CFrame.new(0, 0.6, 1.6) * CFrame.Angles(0.16, 0, 0)
	elseif acao == "Cansado" or acao == "Derrotado" then
		cabeca *= CFrame.new(0, math.sin(t * 2.6) * 0.35, 0) * CFrame.Angles(math.sin(t * 2.6) * 0.03, 0, 0.05)
	end

	while (suave.Position - rastro[1]).Magnitude > GRAO do
		table.insert(rastro, 1, rastro[1] + (suave.Position - rastro[1]).Unit * GRAO)
		rastro[TOTAL + 2] = nil :: any
	end

	pivos[1].CFrame = cabeca
	aura(t, dt, (acao :: string?) or "Voando", 1)
	local antes = cabeca.Position
	local i, restante = 2, 1.2
	local ultimo = suave.Position
	for _, ponto in rastro do
		local trecho = (ponto - ultimo).Magnitude
		while i <= #pivos and trecho > 0 and restante <= trecho do
			local onde = ultimo:Lerp(ponto, restante / trecho)
			-- Ondulação própria, que cresce para a cauda e nunca encosta no chão.
			local forca = math.min(1, (i - 1) / 14)
			local fase = i * 0.24 - t * 2.1
			onde += Vector3.new(math.sin(fase * 0.7) * 0.9, math.sin(fase) * 1.1, math.cos(fase * 0.6) * 0.9) * forca
			onde = Vector3.new(onde.X, math.max(onde.Y, 3), onde.Z)
			local rumo = antes - onde
			if rumo.Magnitude > 0.05 then
				pivos[i].CFrame = CFrame.lookAlong(onde, rumo)
			end
			antes = onde
			i += 1
			restante += PASSO
		end
		restante -= trecho
		ultimo = ponto
	end
end)
