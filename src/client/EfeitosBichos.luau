--!strict
-- Golpes dos bichos. As marcas no chão são as mesmas dos chefes, para o jogador aprender uma linguagem só.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Trovao = require(script.Parent:WaitForChild("EfeitosTrovao")) :: any
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local F = Efeitos.ferramentas
local peca, animar, luz, apagar, tremer = F.peca, F.animar, F.luz, F.apagar, F.tremer

local E: { [string]: (any) -> () } = {}
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.fromRGB(14, 10, 20)

-- Todos os tons de um golpe saem da cor do bicho.
local function paleta(cor: Color3): Vfx.Paleta
	return { branco = cor:Lerp(BRANCO, 0.75), claro = cor:Lerp(BRANCO, 0.2), medio = cor, escuro = cor:Lerp(PRETO, 0.8), fumaca = cor:Lerp(Color3.fromRGB(110, 104, 112), 0.6) }
end

local function raizDe(modelo: Instance?): BasePart?
	local r = modelo and modelo:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

function E.BichoTiro(d)
	local p = paleta(d.cor)
	local rumo = CFrame.lookAlong(d.de, d.rumo)
	local tempo = d.distancia / d.velocidade
	local corpo: { Part }
	if d.papel then
		-- Estrela de papel dobrado, que gira.
		corpo = { peca(Enum.PartType.Block, Vector3.new(1.7, 0.12, 1.7), rumo, Color3.fromRGB(252, 250, 242), 0), peca(Enum.PartType.Block, Vector3.new(1.7, 0.14, 1.7), rumo * CFrame.Angles(0, math.pi / 4, 0), Color3.fromRGB(210, 66, 56), 0) }
		corpo[1].Material, corpo[2].Material = Enum.Material.SmoothPlastic, Enum.Material.SmoothPlastic
	else
		corpo = { peca(Enum.PartType.Ball, Vector3.one * 1.7, rumo, p.branco, 0), peca(Enum.PartType.Ball, Vector3.one * 2.7, rumo, p.medio, 0.6) }
	end
	luz(corpo[1], p.claro, 14, 2, tempo)
	Vfx.fluxo(corpo[1], { tex = "faisca", cor = ColorSequence.new(p.claro, p.medio), tam = { { 0, 0.7 }, { 1, 0 } }, vida = { 0.25, 0.5 }, luz = 1 }, 30)
	Vfx.enquanto(tempo, function(t)
		local onde = rumo * CFrame.new(0, 0, -d.velocidade * t)
		for i, x in corpo do
			x.CFrame = if d.papel then onde * CFrame.Angles(0, t * 16 + (i - 1) * math.pi / 4, 0) else onde
		end
	end, function()
		apagar(corpo, 0.12)
	end)
end

function E.BichoEstouro(d)
	local p = paleta(d.cor)
	local onde = d.ponto + Vector3.new(0, 0.6, 0)
	Vfx.golpe(onde, d.raio * 0.55, p, { fumaca = true })
	Vfx.onda(CFrame.new(d.ponto + Vector3.new(0, 0.4, 0)), d.raio * 0.3, d.raio, 1.4, p.claro, 0.35)
	tremer(d.ponto, 0.5)
end

function E.BichoOnda(d)
	local p = paleta(d.cor)
	local chao = d.ponto + Vector3.new(0, 0.4, 0)
	Vfx.golpe(chao + Vector3.new(0, 1.4, 0), d.raio * 0.35, p, { fumaca = true })
	-- O sino ecoa três vezes; os outros batem uma.
	for i = 0, if d.som then 2 else 0 do
		task.delay(i * 0.13, Vfx.onda, CFrame.new(chao + Vector3.new(0, i * 1.1, 0)), 2, d.raio, 2.4 - i * 0.5, p.claro, 0.45)
	end
	F.rachaduras(d.ponto, d.raio * 0.7, p.medio, 6, 1.1)
	tremer(d.ponto, 1)
end

function E.BichoNuvem(d)
	local p = paleta(d.cor)
	local base = Vfx.base(CFrame.new(d.ponto + Vector3.new(0, 1.2, 0)))
	base.Size = Vector3.new(d.raio * 1.5, 1.4, d.raio * 1.5)
	local fumo = Vfx.fluxo(base, { tex = "fumaca", cor = ColorSequence.new(p.claro, p.fumaca), tam = { { 0, 4 }, { 0.4, 8 }, { 1, 11 } }, vida = { 1, 1.8 }, alfa = { { 0, 1 }, { 0.2, 0.25 }, { 0.7, 0.45 }, { 1, 1 } }, vel = { 0.4, 1.6 }, cena = 0.35 }, 34)
	local esporos = Vfx.fluxo(base, { tex = "faisca", cor = ColorSequence.new(p.branco, p.medio), tam = { { 0, 0.5 }, { 1, 0 } }, vida = { 0.8, 1.6 }, luz = 1, vel = { 1, 4 } }, 16)
	luz(base, p.medio, d.raio * 2, 1.2, d.tempo)
	task.delay(d.tempo - 0.4, function()
		fumo.Enabled, esporos.Enabled = false, false
	end)
	Debris:AddItem(base, d.tempo + 2)
end

function E.BichoJato(d)
	local p = paleta(d.cor)
	local rumo = CFrame.lookAlong(d.origem + d.direcao * 3, d.direcao)
	local boca = Vfx.base(rumo)
	Vfx.camada(boca, { tex = "fumaca", cor = ColorSequence.new(BRANCO, p.fumaca), tam = { { 0, 1.2 }, { 0.5, 5 }, { 1, 8 } }, vida = { 0.35, 0.6 }, alfa = { { 0, 0.25 }, { 0.5, 0.55 }, { 1, 1 } }, n = 34, vel = { d.alcance * 1.8, d.alcance * 2.8 }, freio = 2.4, abre = Vector2.new(6, d.angulo * 0.45), rumo = Enum.NormalId.Front, cena = 0.5, preso = true })
	Vfx.camada(boca, { tex = "faisca", cor = p.claro, tam = { { 0, 0.8 }, { 1, 0 } }, vida = { 0.3, 0.5 }, luz = 1, n = 22, vel = { d.alcance * 2, d.alcance * 3 }, freio = 2, abre = Vector2.new(6, d.angulo * 0.45), rumo = Enum.NormalId.Front, preso = true })
	luz(boca, p.claro, 18, 2.4, 0.5)
	Debris:AddItem(boca, 2)
end

function E.BichoCorte(d)
	local p = paleta(d.cor)
	local meia = math.rad(d.angulo) * 0.55
	local plano = CFrame.lookAlong(d.origem + Vector3.new(0, 2.6, 0), d.direcao)
	Vfx.corte(plano * CFrame.Angles(0, 0, 0.22), d.alcance * 0.85, -meia, meia, 2.2, p, 0.34)
	task.delay(0.07, Vfx.corte, plano * CFrame.Angles(0, 0, -0.22), d.alcance * 0.75, meia, -meia, 1.8, p, 0.3)
	tremer(d.origem, 0.5)
end

function E.BichoEstocada(d)
	local p = paleta(d.cor)
	local fim = d.origem + d.direcao * d.distancia
	Vfx.riscos(d.origem + d.direcao * d.distancia * 0.6, d.distancia * 0.3, p.claro, 9, p)
	local haste = peca(Enum.PartType.Cylinder, Vector3.new(d.distancia, 0.9, 0.9), CFrame.lookAlong(d.origem + d.direcao * d.distancia / 2, d.direcao) * CFrame.Angles(0, math.pi / 2, 0), p.claro, 0.25)
	animar(haste, 0.25, { Size = Vector3.new(d.distancia, 0.1, 0.1), Transparency = 1 })
	Debris:AddItem(haste, 0.4)
	Vfx.golpe(fim, 2, p, {})
end

function E.BichoRaio(d)
	local p = Vfx.TROVAO
	Trovao.raio(d.ponto + Vector3.new(math.random(-6, 6), 44, math.random(-6, 6)), d.ponto, 1, p.claro, true, 0.3)
	Vfx.golpe(d.ponto + Vector3.new(0, 1, 0), d.raio * 0.5, p, { raios = true })
	Vfx.onda(CFrame.new(d.ponto + Vector3.new(0, 0.4, 0)), 1, d.raio, 1.2, p.claro, 0.3)
	tremer(d.ponto, 0.8)
end

-- Luz que junta na frente do bicho antes do tiro: é o aviso de quem ataca de longe.
function E.BichoCarrega(d)
	local r = raizDe(d.quem)
	if not r then
		return
	end
	local p = paleta(d.cor)
	local bola = peca(Enum.PartType.Ball, Vector3.one * 0.3, r.CFrame, Color3.fromRGB(255, 90, 76), 0.1)
	luz(bola, p.claro, 16, 2, d.tempo)
	Vfx.enquanto(d.tempo, function(t)
		local k = t / d.tempo
		bola.Size = Vector3.one * (0.4 + 1.8 * k)
		bola.CFrame = r.CFrame * CFrame.new(0, 0.5, -r.Size.Z / 2 - 1.4)
		bola.Color = Color3.fromRGB(255, 90, 76):Lerp(p.branco, k * 0.5)
	end, function()
		apagar({ bola }, 0.08)
	end)
end

-- Um "!" quando ele percebe o jogador.
function E.BichoViu(d)
	local r = raizDe(d.quem)
	if not r then
		return
	end
	local placa = Instance.new("BillboardGui")
	placa.Size = UDim2.fromOffset(40, 50)
	placa.StudsOffsetWorldSpace = Vector3.new(0, r.Size.Y / 2 + 3, 0)
	placa.Adornee = r
	placa.AlwaysOnTop = true
	placa.MaxDistance = 110
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBlack
	t.TextSize = 34
	t.Text = "!"
	t.TextColor3 = Color3.fromRGB(255, 196, 80)
	t.TextStrokeTransparency = 0.2
	t.Parent = placa
	placa.Parent = r
	TweenService:Create(placa, TweenInfo.new(0.5, Enum.EasingStyle.Back), { StudsOffsetWorldSpace = Vector3.new(0, r.Size.Y / 2 + 4.6, 0) }):Play()
	TweenService:Create(t, TweenInfo.new(0.3, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0.6), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(placa, 1)
end

function E.BichoCai(d)
	local p = paleta(d.cor)
	task.delay(0.35, function()
		Vfx.fumaca(d.ponto, d.tamanho * 0.6, p, 8)
		Vfx.riscos(d.ponto, d.tamanho * 0.5, p.claro, 8, p)
		Vfx.camada(d.ponto, { tex = "faisca", cor = ColorSequence.new(p.branco, p.medio), tam = { { 0, 0.9 }, { 1, 0 } }, vida = { 0.7, 1.4 }, luz = 1, n = 18, vel = { 4, 12 }, freio = 1.5, queda = Vector3.new(0, 7, 0) })
	end)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

return {}
