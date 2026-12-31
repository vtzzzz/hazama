--!strict
-- Visuais da luta contra Tenryū: fogo primordial, raios dos chifres e o relógio.

local Debris = game:GetService("Debris")

local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local T = require(script.Parent:WaitForChild("EfeitosTrovao"))
local F = Efeitos.ferramentas
local peca, animar, tremer, som, sorte, rachaduras, circuloMagico = F.peca, F.animar, F.tremer, F.som, F.sorte, F.rachaduras, F.circuloMagico
local raio = T.raio

local P = Vfx.DRAGAO
local OURO = Vfx.TEMPO
local RISCO = Enum.ParticleOrientation.VelocityParallel
local BOCA = Vector3.new(0, -1, -9.6)

local E: { [string]: (any) -> () } = {}

local function cabeca(): BasePart?
	local dragao = workspace:FindFirstChild("Tenryu")
	local grupo = dragao and dragao:FindFirstChild("Cabeca")
	local pivo = grupo and grupo:FindFirstChild("Pivo")
	return if pivo and pivo:IsA("BasePart") then pivo else nil
end

local function desligar(pai: Instance)
	for _, o in pai:GetDescendants() do
		if o:IsA("ParticleEmitter") or o:IsA("Beam") then
			(o :: any).Enabled = false
		end
	end
end

local function varrer(onde: Vector3, de: number, ate: number, altura: number, cor: Color3, tempo: number)
	local c = Vfx.cortina(onde, de, altura, cor, 0.85, 10)
	Vfx.enquanto(tempo, function(t)
		local k = 1 - (1 - t / tempo) ^ 3
		c.mudar(de + (ate - de) * k, altura * (1 - k * 0.6))
	end, function()
		c.sumir(0.2)
	end)
end

-- A pérola acende e um facho sobe até o céu.
function E.DragaoChamado(d)
	local pe: Vector3 = d.ponto
	Vfx.implosao(pe, 5, OURO, 0.4)
	circuloMagico(CFrame.new(pe - Vector3.new(0, 5.2, 0)), 9, OURO.claro, 3)
	F.tingir(pe, Color3.fromRGB(255, 196, 176), 0.8, 3.4, 1.4)
	task.delay(0.4, function()
		local eixo = Vfx.base(CFrame.new(pe))
		for i, x in { { P.medio, 7, 0.5, -0.6 }, { OURO.claro, 3.6, 0.2, 0 }, { OURO.branco, 1.4, 0, 0.5 } } do
			local l, alfa = x[2] :: number, x[3] :: number
			local f = Vfx.fita(eixo, CFrame.identity, CFrame.new(0, 130, 0), { cor = x[1] :: Color3, larg = { 0, 0 }, alfa = { { 0, alfa }, { 0.7, alfa }, { 1, 1 } }, brilho = 2.3, luz = 0.7, z = x[4] :: number, corre = -5 })
			animar(f.viga, 0.25, { Width0 = l, Width1 = l * 1.6 }, Enum.EasingStyle.Back)
			task.delay(2.4 + i * 0.1, function()
				animar(f.viga, 0.5, { Width0 = 0, Width1 = 0 })
			end)
		end
		Debris:AddItem(eixo, 3.4)
		Vfx.linguas(pe - Vector3.new(0, 5, 0), 4, 12, OURO, 14, 0.9, 0.4)
		varrer(pe - Vector3.new(0, 5, 0), 3, 34, 7, OURO.claro, 0.8)
		tremer(pe, 1.6)
		som(pe, 1, 0.5)
	end)
end

function E.DragaoRuge(d)
	local c = cabeca()
	if not c then
		return
	end
	local boca = c.CFrame * BOCA
	Vfx.implosao(boca, 6, P, 0.25)
	for i = 0, if d.forte then 7 else 4 do
		task.delay(0.25 + i * 0.14, function()
			local onde = c.CFrame * BOCA
			Vfx.camada(onde, { tex = "anel", cor = if i % 2 == 0 then P.claro else P.branco, tam = { { 0, 5 }, { 1, 58 } }, vida = { 0.6 }, alfa = { { 0, 0.35 }, { 0.5, 0.7 }, { 1, 1 } }, brilho = 1.6, luz = 0.7 })
			Vfx.camada(onde, { tex = "chama", cor = ColorSequence.new(P.claro, P.medio), tam = { { 0, 3 }, { 0.4, 8 }, { 1, 5 } }, vida = { 0.35, 0.6 }, n = 5, brilho = 2.2, luz = 0.4, vel = { 14, 34 }, freio = 3 })
			tremer(onde, 1.2)
		end)
	end
	task.delay(0.25, function()
		F.impactoNaTela(boca, if d.forte then 1 else 0.6)
		som(boca, 1, 0.42)
	end)
end

function E.DragaoPousa(d)
	varrer(d.ponto, 4, 22, 4, P.claro, 0.5)
	Vfx.camada(d.ponto + Vector3.new(0, 1, 0), { tex = "fumaca", cor = P.fumaca, tam = { { 0, 4 }, { 1, 13 } }, vida = { 0.9, 1.6 }, alfa = { { 0, 0.35 }, { 1, 1 } }, n = 16, cena = 0.7, vel = { 18, 40 }, freio = 4, abre = Vector2.new(88, 88), z = -1 })
	rachaduras(d.ponto, 11, P.medio, 8, 2.4)
	F.pedras(d.ponto, 8, 24)
	tremer(d.ponto, 1.6)
	som(d.ponto, 0.8, 0.7)
end

function E.DragaoSobe(d)
	Vfx.linguas(d.ponto, 6, 13, P, 16, 0.8, 0.4)
	varrer(d.ponto, 5, 26, 6, P.claro, 0.45)
	tremer(d.ponto, 1)
end

-- O ar corre para dentro da boca antes do sopro.
function E.DragaoInspira(d)
	local c = cabeca()
	if not c then
		return
	end
	local a = Instance.new("Attachment")
	a.Position = BOCA + Vector3.new(0, 0, -10)
	a.Parent = c
	Vfx.fluxo(a, { tex = "risco", cor = P.claro, tam = { { 0, 1 }, { 1, 6 } }, vida = { 0.25, 0.4 }, brilho = 2.4, luz = 0.7, vel = { 24, 40 }, rumo = Enum.NormalId.Back, abre = Vector2.new(35, 35), espreme = { { 0, 2 }, { 1, 2.4 } }, modo = RISCO, rot = { 0 } }, 46)
	local b = Instance.new("Attachment")
	b.Position = BOCA + Vector3.new(0, 0.4, 1.4)
	b.Parent = c
	local bola = Vfx.fluxo(b, { tex = "brilho", cor = P.claro, tam = { { 0, 5 }, { 1, 9 } }, vida = { 0.2 }, alfa = { { 0, 0.1 }, { 1, 0.6 } }, brilho = 2.4, luz = 1, z = 1, preso = true }, 16)
	Vfx.fluxo(b, { tex = "estouro", cor = P.branco, tam = { { 0, 2 }, { 1, 5 } }, vida = { 0.18 }, brilho = 2.6, luz = 0.5, z = 1.4, preso = true }, 16)
	local brilho = F.luz(b, P.claro, 40, 0)
	animar(brilho, d.tempo, { Brightness = 6 })
	Vfx.enquanto(d.tempo, function(t)
		bola.TimeScale = 1 + t / d.tempo
	end, function()
		desligar(a)
		desligar(b)
		brilho:Destroy()
		Debris:AddItem(a, 0.6)
		Debris:AddItem(b, 0.6)
	end)
end

function E.DragaoSopro(d)
	local c = cabeca()
	if not c then
		return
	end
	local a = Instance.new("Attachment")
	a.Position = BOCA
	a.Parent = c
	local v = { d.alcance * 1.5, d.alcance * 2.1 }
	local frente, abre = Enum.NormalId.Front, Vector2.new(5, 5)
	Vfx.fluxo(a, { tex = "chama", cor = ColorSequence.new(P.medio, P.escuro), tam = { { 0, 4 }, { 1, 17 } }, vida = { 0.34, 0.5 }, alfa = { { 0, 0.15 }, { 1, 1 } }, vel = v, freio = 0.6, rumo = frente, abre = abre, z = -1.5 }, 40)
	Vfx.fluxo(a, { tex = "chama", cor = ColorSequence.new(P.claro, P.medio), tam = { { 0, 3 }, { 1, 13 } }, vida = { 0.3, 0.46 }, alfa = { { 0, 0 }, { 0.7, 0.15 }, { 1, 1 } }, brilho = 2.3, luz = 0.35, vel = v, freio = 0.6, rumo = frente, abre = abre }, 70)
	Vfx.fluxo(a, { tex = "risco", cor = P.branco, tam = { { 0, 9 }, { 1, 3 } }, vida = { 0.22, 0.34 }, brilho = 2.8, luz = 0.8, vel = { d.alcance * 2.4, d.alcance * 3 }, rumo = frente, abre = abre, espreme = { { 0, 2 }, { 1, 2.6 } }, modo = RISCO, rot = { 0 }, z = 1 }, 34)
	-- Miolo em fita: liga a boca ao ponto do chão que está queimando.
	local jato = Vfx.base(CFrame.identity)
	local fios: { Vfx.Viga } = {}
	for i, x in { { P.escuro, 5, 13, 0.35, -1 }, { P.medio, 3.4, 9.5, 0.15, -0.3 }, { P.claro, 2.2, 6, 0.05, 0.3 }, { P.branco, 1, 2.6, 0, 0.8 } } do
		local alfa = x[4] :: number
		fios[i] = Vfx.fita(jato, CFrame.identity, CFrame.identity, { cor = x[1] :: Color3, larg = { x[2] :: number, x[3] :: number }, alfa = { { 0, alfa }, { 0.85, alfa }, { 1, 0.7 } }, brilho = if i == 1 then 1 else 2.2, luz = if i == 1 then 0 else 0.5, z = x[5] :: number, corre = 6 })
	end
	local calor = F.luz(a, P.claro, 60, 6)
	local proximo = 0
	F.tingir(c.Position, Color3.fromRGB(255, 214, 196), 0.15, d.duracao, 0.6)
	Vfx.enquanto(d.duracao, function(t)
		local boca = c.CFrame * BOCA
		local rumo = c.CFrame.LookVector
		local queda = math.max(0.12, -rumo.Y)
		local fim = boca + rumo * math.min(d.alcance, (boca.Y - 0.3) / queda)
		for i, f in fios do
			f.a.Position = boca
			f.b.Position = fim + Vector3.new(math.sin(t * 31 + i) * 0.5, 0, math.cos(t * 27 + i) * 0.5)
		end
		tremer(fim, 0.5)
		if t > proximo then
			proximo = t + 0.09
			local chao = Vector3.new(fim.X, 0.3, fim.Z)
			Vfx.linguas(chao, 2.4, 11, P, 7, 0.55, 0.6)
			Vfx.camada(chao + Vector3.new(0, 1, 0), { tex = "estouro", cor = P.claro, tam = { { 0, 5 }, { 1, 13 } }, vida = { 0.2 }, brilho = 2.4, luz = 0.4 })
			Vfx.camada(chao, { tex = "faisca", cor = ColorSequence.new(P.branco, P.medio), tam = { { 0, 0.8 }, { 1, 0 } }, vida = { 0.5, 1 }, n = 8, brilho = 4, luz = 1, vel = { 16, 44 }, freio = 2, queda = Vector3.new(0, -34, 0), abre = Vector2.new(70, 70) })
			F.queimado(chao, 5)
		end
	end, function()
		desligar(a)
		calor:Destroy()
		for _, f in fios do
			animar(f.viga, 0.2, { Width0 = 0, Width1 = 0 })
		end
		Debris:AddItem(a, 0.8)
		Debris:AddItem(jato, 0.25)
	end)
	som(c.Position, 1, 0.55)
end

function E.DragaoRasante(d)
	local c = cabeca()
	if not c then
		return
	end
	local proximo = 0
	Vfx.enquanto(d.tempo, function(t)
		local onde = c.Position
		if onde.Y < 12 and t > proximo then
			proximo = t + 0.07
			local chao = Vector3.new(onde.X, 0.3, onde.Z)
			local lado = c.CFrame.RightVector
			-- Duas muralhas de fogo se abrem dos lados, como água atrás de um barco.
			for s = -1, 1, 2 do
				Vfx.linguas(chao + lado * s * 5, 1, 9, P, 4, 0.7, 0.5)
				Vfx.camada(chao + lado * s * 4, { tex = "fumaca", cor = P.fumaca, tam = { { 0, 3 }, { 1, 9 } }, vida = { 0.7, 1.2 }, alfa = { { 0, 0.4 }, { 1, 1 } }, n = 2, cena = 0.7, vel = { 8, 20 }, freio = 3, z = -1 })
			end
			tremer(onde, 1.2)
		end
	end)
	som(c.Position, 1, 0.8)
end

function E.DragaoMeteoro(d)
	local alto: Vector3 = d.ponto + Vector3.new(sorte:NextNumber(-16, 16), 78, sorte:NextNumber(-16, 16))
	local cai = d.tempo * 0.6
	task.delay(d.tempo - cai, function()
		local nucleo = Vfx.base(CFrame.new(alto))
		local rocha = peca(Enum.PartType.Ball, Vector3.one * 3.4, CFrame.new(alto), P.branco, 0)
		local rumo = (d.ponto - alto).Unit
		for i = 1, 7 do
			local a = i * math.pi * 2 / 7
			local fora = Vector3.new(math.cos(a), math.sin(a), 0)
			for k = 1, 2 do
				Vfx.fita(nucleo, Vfx.rumo(Vector3.new(0, 0, -2.6), fora), Vfx.rumo(fora * 0.8 + Vector3.new(0, 0, 13 + (i % 3) * 4), Vector3.zAxis), { cor = if k == 1 then P.escuro else Vfx.esfria(P), larg = { if k == 1 then 3.2 else 2.1, 0 }, alfa = if k == 1 then { { 0, 0.35 }, { 1, 1 } } else nil, curva = { 2.6, 7 }, brilho = if k == 1 then 1 else 2.1, z = k * 0.3, corre = 5 })
			end
		end
		Vfx.fluxo(nucleo, { tex = "fumaca", cor = ColorSequence.new(P.medio, P.fumaca), tam = { { 0, 3 }, { 1, 7 } }, vida = { 0.5, 0.9 }, alfa = { { 0, 0.35 }, { 1, 1 } }, cena = 0.4, vel = { 1, 4 }, z = -1 }, 34)
		F.luz(nucleo, P.claro, 34, 4)
		Vfx.enquanto(cai, function(t)
			local onde = alto:Lerp(d.ponto + Vector3.new(0, 1.4, 0), (t / cai) ^ 1.7)
			nucleo.CFrame = CFrame.lookAlong(onde, rumo)
			rocha.CFrame = CFrame.new(onde)
		end, function()
			rocha:Destroy()
			desligar(nucleo)
			Debris:AddItem(nucleo, 1)
			F.explosao(d.ponto + Vector3.new(0, 1.4, 0), d.raio, 1.1, P)
			Vfx.linguas(d.ponto, d.raio * 0.45, 11, P, 12, 0.7, 0.7)
			varrer(d.ponto, 2, d.raio * 1.15, 3.6, P.claro, 0.35)
			rachaduras(d.ponto, d.raio, P.medio, 6, 1.6)
		end)
	end)
end

-- Anel de fogo que aperta da borda até perto do meio.
function E.DragaoCerco(d)
	local muro = Vfx.cortina(d.ponto, d.de, 7, P.claro, 0.9, 14)
	local n = 46
	local chamas: { { v: Vfx.Viga, i: number, k: number } } = {}
	for i = 1, n do
		for k = 1, 2 do
			table.insert(chamas, { i = i, k = k, v = Vfx.fita(muro.base, CFrame.identity, CFrame.identity, { cor = if k == 1 then P.escuro else Vfx.esfria(P), larg = { 3, 0 }, alfa = if k == 1 then { { 0, 0.3 }, { 1, 1 } } else { { 0, 0.05 }, { 0.6, 0.15 }, { 1, 1 } }, brilho = if k == 1 then 1 else 2, luz = if k == 1 then 0 else 0.4, z = k * 0.3, corre = 2.6, partes = 6 }) })
		end
	end
	local brasas: { Attachment } = {}
	for i = 1, 14 do
		local a = Instance.new("Attachment")
		a.Parent = muro.base
		brasas[i] = a
		Vfx.fluxo(a, { tex = "chama", cor = ColorSequence.new(P.claro, P.medio), tam = { { 0, 4 }, { 0.3, 8 }, { 1, 5 } }, vida = { 0.4, 0.7 }, alfa = { { 0, 0.1 }, { 0.6, 0.25 }, { 1, 1 } }, brilho = 2, luz = 0.4, vel = { 5, 10 }, abre = Vector2.new(20, 20), rot = { -14, 14 } }, 12)
		Vfx.fluxo(a, { tex = "faisca", cor = ColorSequence.new(P.branco, P.medio), tam = { { 0, 0.6 }, { 1, 0 } }, vida = { 0.8, 1.4 }, brilho = 3.4, luz = 1, vel = { 8, 22 }, abre = Vector2.new(30, 30) }, 9)
	end
	Vfx.enquanto(d.tempo, function(t)
		local r = d.de + (d.ate - d.de) * t / d.tempo
		local entra = math.min(1, t / 0.5)
		muro.mudar(r, 6 * entra)
		for _, x in chamas do
			local a = 2 * math.pi * x.i / n + t * 0.12
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local alto = (8 + math.sin(t * 9 + x.i * 2.3) * 2.6) * entra * (if x.k == 1 then 1.15 else 1)
			x.v.a.CFrame = Vfx.rumo(dir * r, Vector3.yAxis)
			-- As línguas se dobram para dentro, para onde o anel anda.
			x.v.b.CFrame = Vfx.rumo(dir * (r - 2.4) + Vector3.new(0, alto, 0), Vector3.new(0, 1, 0) - dir * 0.8)
			x.v.viga.CurveSize0, x.v.viga.CurveSize1 = alto * 0.5, alto * 0.3
			x.v.viga.Width0 = 2 * math.pi * r / n * (if x.k == 1 then 1.25 else 0.8)
		end
		for i, a in brasas do
			local ang = 2 * math.pi * i / #brasas
			a.Position = Vector3.new(math.cos(ang) * r, 1.5, math.sin(ang) * r)
		end
	end, function()
		for _, x in chamas do
			animar(x.v.viga, 0.4, { Width0 = 0 })
		end
		for _, a in brasas do
			desligar(a)
		end
		muro.sumir(0.8)
	end)
	som(d.ponto, 0.8, 0.6)
end

function E.DragaoExplode(d)
	local r: number = d.raio
	Vfx.golpe(d.ponto + Vector3.new(0, 4, 0), r * 0.6, P, { chamas = true, fumaca = true })
	Vfx.linguas(d.ponto, r * 0.3, 34, P, 11, 1, 0.12)
	Vfx.linguas(d.ponto, r * 0.8, 14, P, 18, 0.8, 0.6)
	varrer(d.ponto, 4, r * 1.9, 9, P.claro, 0.5)
	F.onda(d.ponto, r * 1.4, P.branco, 0.4)
	rachaduras(d.ponto, r * 1.2, P.claro, 11, 2.4)
	F.pedras(d.ponto, 16, 38)
	F.clarao(d.ponto + Vector3.new(0, 8, 0), P.claro, 60, 0.6)
	F.impactoNaTela(d.ponto, 1)
	tremer(d.ponto, 2.6)
	som(d.ponto, 1, 0.6)
end

-- Energia corre pelos galhos dos chifres enquanto os raios caem.
function E.DragaoChifres(d)
	local c = cabeca()
	if not c then
		return
	end
	local proximo = 0
	Vfx.enquanto(d.tempo, function(t)
		if t > proximo then
			proximo = t + 0.08
			local s = if sorte:NextNumber() < 0.5 then 1 else -1
			local a = c.CFrame * Vector3.new(s * 1.6, 3.4, -1)
			local b = c.CFrame * Vector3.new(s * sorte:NextNumber(2.4, 4.6), 8.6, sorte:NextNumber(0, 4))
			raio(a, b, 0.24, OURO.claro, false, 0.1)
			raio(b, b + Vector3.new(sorte:NextNumber(-7, 7), sorte:NextNumber(4, 12), sorte:NextNumber(-7, 7)), 0.2, P.medio, true, 0.12)
			Vfx.camada(b, { tex = "flare", cor = OURO.branco, tam = { { 0, 5 }, { 1, 0 } }, vida = { 0.18 }, alfa = { { 0, 0 }, { 1, 0 } }, brilho = 2.6, luz = 1, z = 1 })
		end
	end)
end

function E.DragaoRaio(d)
	local topo: Vector3 = d.ponto + Vector3.new(sorte:NextNumber(-10, 10), 58, sorte:NextNumber(-10, 10))
	raio(topo, d.ponto, 0.9, P.medio, true, 0.24)
	raio(topo, d.ponto, 0.4, OURO.branco, false, 0.3)
	Vfx.golpe(d.ponto + Vector3.new(0, 1.4, 0), d.raio * 0.5, P, { raios = true })
	Vfx.linguas(d.ponto, d.raio * 0.4, 8, P, 10, 0.5, 0.7)
	varrer(d.ponto, 1.5, d.raio * 1.1, 3, OURO.claro, 0.3)
	rachaduras(d.ponto, d.raio, OURO.claro, 5, 1)
	tremer(d.ponto, 0.7)
	som(d.ponto, 0.45, 1.5)
end

-- Relógio de luz no chão: marcas, areia e dois ponteiros com rastro.
function E.DragaoRelogio(d)
	local onde: Vector3 = d.ponto + Vector3.new(0, 0.35, 0)
	local total = d.aviso + d.duracao
	circuloMagico(CFrame.new(onde), 15, OURO.claro, total)
	F.tingir(d.ponto, Color3.fromRGB(255, 232, 190), 0.5, total - 0.6, 1)
	local aro = Vfx.aro(OURO.medio, OURO.branco, 12)
	aro.base.CFrame = CFrame.new(onde)
	aro.mudar(50, 1.4)
	local miolo = Vfx.base(CFrame.new(onde))
	for i = 1, 12 do
		local a = i * math.pi / 6
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		Vfx.fita(miolo, CFrame.new(dir * 41), CFrame.new(dir * 48), { cor = OURO.branco, larg = { 0.4, if i % 3 == 0 then 2.4 else 1.2 }, alfa = { { 0, 0.3 }, { 1, 0 } }, brilho = 2.2, luz = 0.6, lisa = true, partes = 2 })
	end
	local areia = Instance.new("Attachment")
	areia.Position = Vector3.new(0, 1, 0)
	areia.Parent = miolo
	Vfx.fluxo(areia, { tex = "faisca", cor = ColorSequence.new(OURO.branco, OURO.medio), tam = { { 0, 0.6 }, { 1, 0 } }, vida = { 1.2, 2.4 }, brilho = 3, luz = 1, vel = { 12, 40 }, abre = Vector2.new(84, 84), freio = 0.6, queda = Vector3.new(0, 3, 0) }, 60)
	type Ponteiro = { giro: number, tamanho: number, i: number, fio: { Vfx.Viga }, cauda: { Vfx.Viga }, base: Part }
	local ponteiros: { Ponteiro } = {}
	for i, x in d.ponteiros do
		local base = Vfx.base(CFrame.new(onde + Vector3.new(0, 1.2, 0)))
		local fio, cauda = {}, {}
		for k, y in { { OURO.escuro, 3.2, 0.3, -0.5 }, { if i == 1 then P.medio else OURO.medio, 2.4, 0.1, 0 }, { OURO.branco, 0.8, 0, 0.5 } } do
			local alfa = y[3] :: number
			fio[k] = Vfx.fita(base, CFrame.new(0, 0, 3), CFrame.new(0, 0, -x.tamanho), { cor = y[1] :: Color3, larg = { d.largura * (y[2] :: number) * 0.5, d.largura * (y[2] :: number) }, alfa = { { 0, alfa }, { 0.94, alfa }, { 1, 1 } }, brilho = if k == 1 then 1 else 2.3, luz = if k == 1 then 0 else 0.6, z = y[4] :: number, corre = 4 })
		end
		for k = 1, 5 do
			cauda[k] = Vfx.fita(base, CFrame.new(0, 0, -4), CFrame.identity, { cor = if i == 1 then P.claro else OURO.claro, larg = { 0.4, d.largura * 1.4 }, alfa = { { 0, 1 }, { 0.5, 0.55 + k * 0.08 }, { 1, 0.7 + k * 0.05 } }, brilho = 1.6, luz = 0.7, z = -0.4, partes = 4 })
		end
		ponteiros[i] = { giro = x.giro, tamanho = x.tamanho, i = i, fio = fio, cauda = cauda, base = base }
	end
	local proximo = 0
	Vfx.enquanto(total, function(t)
		local corre = math.max(0, t - d.aviso)
		local aceso = if t < d.aviso then 0.25 + 0.12 * math.sin(t * 16) else math.min(1, 0.4 + corre * 5) * math.min(1, (total - t) / 0.3)
		for _, x in ponteiros do
			local a = d.inicio + x.i * 2.4 + x.giro * corre
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			x.base.CFrame = CFrame.lookAlong(onde + Vector3.new(0, 1.2, 0), dir)
			for k, f in x.fio do
				local l = d.largura * ({ 3.2, 2.4, 0.8 })[k] * aceso
				f.viga.Width0, f.viga.Width1 = l * 0.5, l
			end
			for k, f in x.cauda do
				-- O tempo que ficou para trás.
				local atraso = x.giro * k * 0.09 * (if corre > 0 then 1 else 0)
				f.b.Position = CFrame.Angles(0, atraso, 0) * Vector3.new(0, 0, -x.tamanho * 0.96)
				f.viga.Enabled = corre > 0
			end
			if corre > 0 and t > proximo then
				Vfx.linguas(onde + dir * sorte:NextNumber(8, x.tamanho), 0.8, 6, if x.i == 1 then P else OURO, 3, 0.45, 0.4)
			end
		end
		if t > proximo then
			proximo = t + 0.1
		end
	end, function()
		aro.base:Destroy()
		desligar(miolo)
		Debris:AddItem(miolo, 2)
		for _, x in ponteiros do
			x.base:Destroy()
		end
		varrer(d.ponto, 6, 50, 5, OURO.claro, 0.7)
	end)
	som(d.ponto, 0.8, 0.9)
end

-- Segunda fase: o céu vira relógio e a juba pega fogo.
function E.DragaoDesperta(d)
	local c = cabeca()
	if not c then
		return
	end
	F.tingir(d.ponto, Color3.fromRGB(255, 206, 150), 0.6, 2.4, 1.6)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 48, 0)), 34, OURO.claro, 2.6)
	circuloMagico(CFrame.new(d.ponto + Vector3.new(0, 0.4, 0)), 40, P.medio, 2.6)
	Vfx.implosao(c.Position, 16, OURO, 1)
	for i = 0, 5 do
		task.delay(i * 0.18, Vfx.linguas, d.ponto, 38 - i * 5, 12 + i * 5, if i % 2 == 0 then P else OURO, 20, 0.9, -0.1)
	end
	task.delay(1.1, function()
		Vfx.golpe(c.Position, 15, OURO, { chamas = true, raios = true, fumaca = true })
		Vfx.arcos(c.Position, 18, OURO.claro, 8, 0.8)
		varrer(d.ponto, 6, 60, 13, OURO.claro, 0.8)
		rachaduras(d.ponto, 34, OURO.claro, 12, 2.6)
		for _ = 1, 6 do
			local a = sorte:NextNumber(0, 6.28)
			raio(c.Position, d.ponto + Vector3.new(math.cos(a), 0, math.sin(a)) * sorte:NextNumber(12, 44), 0.8, OURO.claro, true, 0.35)
		end
		F.clarao(c.Position, OURO.claro, 60, 1)
		F.impactoNaTela(c.Position, 1)
		tremer(c.Position, 2.6)
		som(c.Position, 1, 0.4)
	end)
end

for nome, desenhar in E do
	Efeitos.registrar(nome, desenhar)
end

return {}
