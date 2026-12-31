--!strict
-- O que sai do corpo de cada chefe: aura constante, forma da segunda fase e um
-- efeito para cada ação (uivar, preparar, investir, cansar...).
-- Koda é névoa, Iron é brasa, Kira é luar e fogo-fátuo, Tenryū é chama e tempo.

local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Vfx = require(script.Parent:WaitForChild("Vfx"))
local F = Efeitos.ferramentas
local sorte = F.sorte

local RISCO = Enum.ParticleOrientation.VelocityParallel

local Auras = {}

export type Aura = (t: number, dt: number, acao: string, escala: number) -> ()
type Preso = { a: Attachment, base: Vector3 }

local PALETA: { [string]: Vfx.Paleta } = { Koda = Vfx.NEVOA, Iron = Vfx.FERRO, Kira = Vfx.GELO, Tenryu = Vfx.DRAGAO }
-- Boca, altura da raiz até o chão e tamanho do corpo, em studs do modelo original.
local MEDIDAS: { [string]: { boca: Vector3, chao: number, raio: number } } = {
	Koda = { boca = Vector3.new(0, 0.4, -3.6), chao = 4.6, raio = 5 },
	Iron = { boca = Vector3.new(0, -0.8, -5), chao = 4.6, raio = 6 },
	Kira = { boca = Vector3.new(0, -0.2, -6), chao = 4.6, raio = 5 },
	Tenryu = { boca = Vector3.new(0, -1, -9.4), chao = 5, raio = 8 },
}

function Auras.vestir(modelo: Model): Aura
	local nome = modelo.Name
	local p = PALETA[nome]
	local m = MEDIDAS[nome]
	local raiz = modelo:WaitForChild("HumanoidRootPart") :: BasePart
	local cabeca = (modelo:WaitForChild("Cabeca") :: Instance):WaitForChild("Pivo") :: BasePart
	local dragao = nome == "Tenryu"
	-- Quem entra no meio da luta já encontra o chefe crescido.
	local jaCresceu = (modelo:GetAttribute("Escala") :: number?) or 1
	local presos: { Preso } = {}
	local sempre: { { e: ParticleEmitter, taxa: number } } = {} -- vale em qualquer hora; dobra na luta
	local naFase2: { ParticleEmitter } = {}
	local rastros: { Trail } = {}

	local function prender(pivo: BasePart, onde: Vector3): Attachment
		local a = Instance.new("Attachment")
		a.Position = onde
		a.Parent = pivo
		table.insert(presos, { a = a, base = onde })
		return a
	end
	local function soltar(a: Instance, c: Vfx.Camada, taxa: number)
		table.insert(sempre, { e = Vfx.fluxo(a, c, taxa), taxa = taxa })
	end
	local function acordar(a: Instance, c: Vfx.Camada, taxa: number)
		local e = Vfx.fluxo(a, c, taxa)
		e.Enabled = false
		table.insert(naFase2, e)
	end
	local function rastro(a: Attachment, b: Attachment, cor: ColorSequence, vida: number)
		local r = Instance.new("Trail")
		r.Attachment0, r.Attachment1 = a, b
		r.Color = cor
		r.LightEmission = 0.8
		r.LightInfluence = 0
		r.FaceCamera = true
		r.Lifetime = vida
		r.Transparency = F.sequencia({ { 0, 0.15 }, { 1, 1 } })
		r.WidthScale = F.sequencia({ { 0, 1 }, { 1, 0 } })
		r.Enabled = false
		r.Parent = a.Parent
		table.insert(rastros, r)
	end
	local function chama(cor: ColorSequence, tamanho: number, sobe: number): Vfx.Camada
		return { tex = "chama", cor = cor, tam = { { 0, tamanho * 0.5 }, { 0.3, tamanho }, { 1, tamanho * 0.4 } }, vida = { 0.4, 0.75 }, alfa = { { 0, 0.2 }, { 0.6, 0.3 }, { 1, 1 } }, brilho = if nome == "Kira" then 1.3 else 1.9, luz = if nome == "Kira" then 0.25 else 0.5, vel = { sobe * 0.5, sobe }, abre = Vector2.new(14, 14), rot = { -14, 14 }, queda = Vector3.new(0, sobe, 0) }
	end

	-- Olhos que deixam risco de luz quando a cabeça corre.
	local ladosDosOlhos: { [number]: boolean } = {}
	for _, o in (modelo:FindFirstChild("Cabeca") :: Instance):GetChildren() do
		if o:IsA("BasePart") and o.Name == "Olho" then
			local onde = cabeca.CFrame:PointToObjectSpace(o.Position) / jaCresceu
			local lado = if onde.X > 0 then 1 else -1
			if not ladosDosOlhos[lado] then
				ladosDosOlhos[lado] = true
				local a = prender(cabeca, onde + Vector3.new(lado * 0.2, 0.16, -0.2))
				rastro(a, prender(cabeca, onde + Vector3.new(lado * 0.2, -0.16, -0.2)), ColorSequence.new(p.branco, p.medio), 0.4)
				soltar(a, { tex = "brilho", cor = p.claro, tam = { { 0, if dragao then 2.6 elseif nome == "Kira" then 0.7 else 1.5 }, { 1, if dragao then 2 elseif nome == "Kira" then 0.5 else 1.1 } }, vida = { 0.3 }, alfa = { { 0, 0.7 }, { 1, 0.85 } }, brilho = 1.6, luz = 1, z = 0.4, preso = true }, 5)
			end
		end
	end

	type Mover = (t: number, forca: number, escala: number) -> ()
	local fitas: { Mover } = {}
	-- Labaredas presas ao corpo, que só aparecem na segunda fase.
	local function coroa(pivo: BasePart, centro: Vector3, raio: number, quantas: number, tamanho: number, para: Vector3, emPe: boolean)
		local lista: { { v: Vfx.Viga, ang: number, fase: number, k: number } } = {}
		for i = 1, quantas do
			for k = 1, 2 do
				table.insert(lista, { ang = 2 * math.pi * i / quantas, fase = i * 1.7, k = k, v = Vfx.fita(pivo, CFrame.identity, CFrame.identity, { cor = if k == 1 then p.escuro else ColorSequence.new({ ColorSequenceKeypoint.new(0, p.claro), ColorSequenceKeypoint.new(0.45, p.medio), ColorSequenceKeypoint.new(1, p.medio) }), larg = { 0, 0 }, alfa = if k == 1 then { { 0, 0.4 }, { 1, 1 } } else { { 0, 0.15 }, { 0.7, 0.2 }, { 1, 1 } }, brilho = if k == 1 then 1 else 2, luz = if k == 1 then 0 else 0.5, z = k * 0.3 - 0.6, lisa = true, partes = 7 }) })
			end
		end
		table.insert(fitas, function(t: number, forca: number, escala: number)
			for _, x in lista do
				local fora = if emPe then Vector3.new(math.cos(x.ang), math.sin(x.ang), 0) else Vector3.new(math.cos(x.ang), 0, math.sin(x.ang))
				local c = tamanho * (0.72 + 0.28 * math.sin(x.fase * 3.1) + 0.2 * math.sin(t * 7 + x.fase * 2)) * (if x.k == 1 then 1.15 else 1) * math.max(0.05, forca)
				local pe = centro + fora * raio
				local ponta = pe + fora * c * 0.55 + para * c + Vector3.new(math.sin(t * 5 + x.fase), math.cos(t * 6 + x.fase), 0) * 0.3
				x.v.a.CFrame = Vfx.rumo(pe * escala, fora + para * 0.4)
				x.v.b.CFrame = Vfx.rumo(ponta * escala, para + fora * 0.2)
				x.v.viga.CurveSize0, x.v.viga.CurveSize1 = c * 0.4 * escala, c * 0.4 * escala
				x.v.viga.Width0 = (if x.k == 1 then 1.8 else 1.25) * forca * escala * tamanho / 4
			end
		end)
	end

	------------------------------------------------------------ cada um
	local lua: Vfx.Aro? = nil
	local crescente: { Vfx.Viga } = {}
	local corpo = if dragao then cabeca else (modelo:WaitForChild("Corpo") :: Instance):WaitForChild("Pivo") :: BasePart
	if nome == "Koda" then
		for _, g in { "PernaFE", "PernaFD", "PernaTE", "PernaTD" } do
			local a = prender((modelo:FindFirstChild(g) :: any).Pivo, Vector3.new(0, -3.1, 0))
			soltar(a, { tex = "fumaca", cor = ColorSequence.new(p.claro, p.fumaca), tam = { { 0, 1 }, { 1, 4.6 } }, vida = { 0.9, 1.6 }, alfa = { { 0, 1 }, { 0.2, 0.6 }, { 1, 1 } }, cena = 0.3, luz = 0.1, vel = { 1, 3 }, abre = Vector2.new(85, 85), freio = 1, giro = { -40, 40 } }, 7)
			acordar(a, chama(ColorSequence.new(p.branco, p.medio), 2, 3), 14)
		end
		local juba = prender(corpo, Vector3.new(0, 1, -2.4))
		soltar(juba, { tex = "faisca", cor = ColorSequence.new(p.branco, p.claro), tam = { { 0, 0 }, { 0.3, 0.45 }, { 1, 0 } }, vida = { 1, 2 }, brilho = 2.4, luz = 0.9, vel = { 2, 5 }, queda = Vector3.new(0, 2, 0), freio = 1 }, 9)
		local cauda = prender((modelo:FindFirstChild("Cauda") :: any).Pivo, Vector3.new(0, 3.2, 0.6))
		acordar(cauda, chama(ColorSequence.new(p.branco, p.medio), 4, 5), 18)
		-- Forma ancestral: juba de espírito em volta do pescoço.
		coroa(cabeca, Vector3.new(0, 0.6, 0.8), 2.7, 22, 4, Vector3.new(0, 0.55, 0.85).Unit, true)
	elseif nome == "Iron" then
		for i = 0, 3 do
			local a = prender(corpo, Vector3.new(0, 3.5 - i * 0.2, -2.6 + i * 1.9))
			soltar(a, { tex = "fumaca", cor = ColorSequence.new(p.medio, p.fumaca), tam = { { 0, 0.7 }, { 1, 3.4 } }, vida = { 0.8, 1.5 }, alfa = { { 0, 0.55 }, { 1, 1 } }, cena = 0.6, vel = { 3, 6 }, abre = Vector2.new(18, 18), queda = Vector3.new(0, 3, 0), z = -0.5 }, 5)
			soltar(a, { tex = "faisca", cor = ColorSequence.new(p.branco, p.medio), tam = { { 0, 0.32 }, { 1, 0 } }, vida = { 0.6, 1.2 }, brilho = 3.4, luz = 1, vel = { 4, 9 }, abre = Vector2.new(40, 40), queda = Vector3.new(0, -8, 0) }, 6)
			acordar(a, chama(ColorSequence.new(p.branco, p.medio), 3.6 - i * 0.4, 8), 16)
		end
		for _, g in { "PernaFE", "PernaFD", "PernaTE", "PernaTD" } do
			soltar(prender((modelo:FindFirstChild(g) :: any).Pivo, Vector3.new(0, -3.1, 0)), chama(ColorSequence.new(p.claro, p.medio), 1.7, 3), 7)
		end
		coroa(corpo, Vector3.new(0, 1.2, -2.6), 3.6, 24, 4, Vector3.new(0, 0.75, 0.65).Unit, true)
	elseif nome == "Kira" then
		for i = 1, 9 do
			local grupo = modelo:FindFirstChild("Cauda" .. i) :: Instance
			local pivo = grupo:FindFirstChild("Pivo") :: BasePart
			local ponta = grupo:FindFirstChild("PontaDaCauda") :: BasePart
			local onde = pivo.CFrame:PointToObjectSpace(ponta.Position) / jaCresceu
			local a = prender(pivo, onde)
			-- Fogo-fátuo na ponta de cada cauda e o rastro de luar.
			soltar(a, chama(ColorSequence.new(p.claro, p.medio), 1.7, 2.4), 9)
			soltar(a, { tex = "brilho", cor = p.medio, tam = { { 0, 2.6 }, { 1, 2 } }, vida = { 0.3 }, alfa = { { 0, 0.7 }, { 1, 0.85 } }, brilho = 1.6, luz = 1, z = -0.3, preso = true }, 5)
			acordar(a, chama(ColorSequence.new(p.claro, p.medio), 3, 4), 8)
			rastro(a, prender(pivo, onde * 0.86), ColorSequence.new(p.branco, p.medio), 0.45)
		end
		local pelo = prender(corpo, Vector3.new(0, 0.5, 0))
		soltar(pelo, { tex = "faisca", cor = ColorSequence.new(p.branco, p.claro), tam = { { 0, 0 }, { 0.3, 0.4 }, { 1, 0 } }, vida = { 1.4, 2.6 }, brilho = 2.6, luz = 0.9, vel = { 3, 7 }, freio = 1.4, queda = Vector3.new(0, -1.6, 0) }, 14)
		for _, g in { "PernaFE", "PernaFD", "PernaTE", "PernaTD" } do
			soltar(prender((modelo:FindFirstChild(g) :: any).Pivo, Vector3.new(0, -4.1, 0)), { tex = "fumaca", cor = ColorSequence.new(p.claro, p.fumaca), tam = { { 0, 0.8 }, { 1, 3.4 } }, vida = { 0.7, 1.3 }, alfa = { { 0, 1 }, { 0.2, 0.62 }, { 1, 1 } }, cena = 0.2, luz = 0.1, vel = { 1, 2.5 }, abre = Vector2.new(88, 88), freio = 1 }, 5)
		end
		-- A lua atrás das caudas: um aro fino e a crescente por dentro.
		local aro = Vfx.aro(p.medio, p.branco, 8)
		lua = aro
		for k = 1, 2 do
			for _, lado in { -1, 1 } do
				table.insert(crescente, Vfx.fita(aro.base, CFrame.identity, CFrame.identity, { cor = if k == 1 then p.medio else p.branco, larg = { 1, 0 }, alfa = { { 0, if k == 1 then 0.4 else 0.05 }, { 0.8, 0.2 }, { 1, 0.7 } }, brilho = 2.2, luz = 0.6, z = -1 + k * 0.2, corre = 0.5, partes = 12 }))
			end
		end
	else
		local boca = prender(cabeca, m.boca + Vector3.new(0, 0, 1.6))
		soltar(boca, { tex = "faisca", cor = ColorSequence.new(p.branco, p.medio), tam = { { 0, 0.6 }, { 1, 0 } }, vida = { 0.6, 1.2 }, brilho = 3.4, luz = 1, vel = { 2, 8 }, queda = Vector3.new(0, 4, 0) }, 10)
		soltar(boca, { tex = "brilho", cor = p.medio, tam = { { 0, 6 }, { 1, 5 } }, vida = { 0.3 }, alfa = { { 0, 0.6 }, { 1, 0.8 } }, brilho = 1.8, luz = 1, z = -1, preso = true }, 6)
		for i = 3, 63, 6 do
			local pivo = (modelo:FindFirstChild(string.format("Seg%02d", i)) :: any).Pivo
			local a = prender(pivo, Vector3.new(0, if i > 50 then 1 else 2.8, 0))
			soltar(a, { tex = "faisca", cor = ColorSequence.new(p.claro, p.medio), tam = { { 0, 0.55 }, { 1, 0 } }, vida = { 1, 2 }, brilho = 3, luz = 1, vel = { 1, 4 }, queda = Vector3.new(0, 1.5, 0) }, 4)
			acordar(a, chama(ColorSequence.new(Vfx.TEMPO.branco, p.medio), 5, 6), 10)
			rastro(prender(pivo, Vector3.new(0, 3.6, 0)), prender(pivo, Vector3.new(0, 1.6, 0)), ColorSequence.new(p.claro, p.medio), 0.35)
		end
		coroa(cabeca, Vector3.new(0, 0.4, 1.2), 3.4, 26, 8, Vector3.new(0, 0.12, 1).Unit, true)
	end

	------------------------------------------------------------ casco da investida
	-- Vento rasgado em volta do focinho, só enquanto ele corre.
	local proa = Vfx.base(CFrame.identity)
	local casco: { Beam } = {}
	for i = 1, 8 do
		local a = i * math.pi / 4
		local fora = Vector3.new(math.cos(a), math.sin(a), 0)
		for k = 1, 2 do
			table.insert(casco, Vfx.fita(proa, Vfx.rumo(Vector3.new(0, 0, -m.raio * 1.25), fora), Vfx.rumo(fora * m.raio * 0.95 + Vector3.new(0, 0, m.raio * (1.5 + (i % 3) * 0.4)), Vector3.zAxis), { cor = if k == 1 then p.escuro else ColorSequence.new(p.claro, p.medio), larg = { m.raio * (if k == 1 then 0.5 else 0.3), 0 }, alfa = if k == 1 then { { 0, 0.5 }, { 1, 1 } } else { { 0, 0.55 }, { 0.3, 0.2 }, { 1, 1 } }, curva = { m.raio * 0.8, m.raio * 0.9 }, brilho = if k == 1 then 1 else 2, z = k * 0.3, corre = 5 }).viga)
		end
	end
	local ventos = {
		Vfx.fluxo(proa, { tex = "risco", cor = p.branco, tam = { { 0, 7 }, { 1, 1 } }, vida = { 0.14, 0.26 }, brilho = 2.6, luz = 0.7, vel = { 50, 90 }, rumo = Enum.NormalId.Back, abre = Vector2.new(30, 30), espreme = { { 0, 2.2 }, { 1, 2.6 } }, modo = RISCO, rot = { 0 } }, 60),
		Vfx.fluxo(proa, { tex = "fumaca", cor = ColorSequence.new(p.claro, p.fumaca), tam = { { 0, 3 }, { 1, 9 } }, vida = { 0.5, 0.9 }, alfa = { { 0, 0.45 }, { 1, 1 } }, cena = 0.4, vel = { 4, 12 }, freio = 2, z = -1.5 }, 34),
	}
	local correndo = true
	local function correr(sim: boolean)
		if sim ~= correndo then
			correndo = sim
			for _, v in casco do
				v.Enabled = sim
			end
			for _, e in ventos do
				e.Enabled = sim
			end
		end
	end
	correr(false)

	------------------------------------------------------------ o que cada ação solta
	local function boca(): Vector3
		return cabeca.CFrame * (m.boca * (if dragao then 1 else (modelo:GetAttribute("Escala") :: number?) or 1))
	end
	local function pes(escala: number): Vector3
		return raiz.Position - Vector3.new(0, m.chao * escala - 0.2, 0)
	end
	local function aoMudar(acao: string, escala: number)
		local r = m.raio * escala
		if acao == "Uivo" then
			Vfx.implosao(boca(), r * 0.5, p, 0.3)
			Vfx.linguas(pes(escala), r * 0.9, r * 1.1, p, 12, 0.7, 0.3)
			for i = 0, 4 do
				task.delay(0.3 + i * 0.16, function()
					Vfx.camada(boca(), { tex = "anel", cor = if i % 2 == 0 then p.claro else p.branco, tam = { { 0, 2 }, { 1, r * 5 } }, vida = { 0.55 }, alfa = { { 0, 0.2 }, { 1, 1 } }, brilho = 2, luz = 0.7 })
				end)
			end
		elseif acao == "Preparar" then
			for lado in ladosDosOlhos do
				Vfx.camada(cabeca.CFrame * (Vector3.new(lado * 0.9, 1, -2.6) * escala), { tex = "flare", cor = p.branco, tam = { { 0, 0 }, { 0.3, r * 1.3 }, { 1, 0 } }, vida = { 0.4 }, alfa = { { 0, 0 }, { 1, 0.2 } }, brilho = 3, luz = 1, z = 2, giro = { 140 } })
			end
			Vfx.implosao(raiz.Position, r * 0.7, p, 0.45)
			Vfx.camada(pes(escala), { tex = "fumaca", cor = p.fumaca, tam = { { 0, 2 }, { 1, r } }, vida = { 0.6, 1 }, alfa = { { 0, 0.4 }, { 1, 1 } }, n = 8, cena = 0.6, vel = { r, r * 2.4 }, freio = 4, abre = Vector2.new(88, 88) })
		elseif acao == "Golpe" or acao == "Pulo" then
			local onde = pes(escala) + raiz.CFrame.LookVector * r * 0.8
			Vfx.anelNoChao(onde, r * 1.3, p.claro, 0.35)
			Vfx.riscos(onde + Vector3.new(0, 1.5, 0), r * 0.7, p.claro, 10, p)
			Vfx.linguas(onde, r * 0.5, r * 0.8, p, 9, 0.45, 0.8)
		elseif acao == "Empinar" then
			Vfx.arcos(raiz.Position, r * 1.2, p.claro, 5, 0.7)
			Vfx.linguas(pes(escala), r, r * 1.6, p, 14, 0.9, 0.12)
		elseif acao == "Tonto" then
			for i = 0, 9 do
				task.delay(i * 0.28, function()
					if modelo:GetAttribute("Acao") == "Tonto" then
						local a = i * 1.9
						Vfx.camada(cabeca.CFrame * (Vector3.new(math.cos(a) * 2.6, 4, math.sin(a) * 2.6) * escala), { tex = "flare", cor = Color3.fromRGB(255, 226, 120), tam = { { 0, 0 }, { 0.3, 2.4 }, { 1, 0 } }, vida = { 0.8 }, alfa = { { 0, 0 }, { 1, 0 } }, brilho = 2.6, luz = 0.8, vel = { 1, 2 }, giro = { 160 }, z = 1 })
					end
				end)
			end
		elseif acao == "Derrotado" then
			for i = 0, 11 do
				task.delay(i * 0.3, function()
					Vfx.camada(raiz.Position + Vector3.new(sorte:NextNumber(-1, 1), 0, sorte:NextNumber(-1, 1)) * r * 0.7, { tex = "faisca", cor = ColorSequence.new(p.branco, p.claro), tam = { { 0, 0 }, { 0.2, 0.7 }, { 1, 0 } }, vida = { 1.4, 2.4 }, n = 7, brilho = 3, luz = 1, vel = { 2, 6 }, queda = Vector3.new(0, 4, 0), freio = 1 })
				end)
			end
		end
	end

	local ligada, lutava, fase2 = true, false, 0
	local acaoAntes = ""
	local escalaAntes = 1
	local bafo = 0
	local reflexos = workspace:FindFirstChild("Reflexos")

	return function(t: number, dt: number, acao: string, escala: number)
		if not reflexos then
			reflexos = workspace:FindFirstChild("Reflexos")
		end
		-- No truque dos espelhos, a aura some: só a sombra pode denunciar a Kira.
		local escondida = modelo:GetAttribute("Oculto") == true or (nome == "Kira" and reflexos ~= nil and #reflexos:GetChildren() > 0)
		local lutando = modelo:GetAttribute("Lutando") == true
		local segunda = modelo:GetAttribute("Fase") == 2 and lutando
		if (not escondida) ~= ligada or lutando ~= lutava then
			ligada, lutava = not escondida, lutando
			for _, x in sempre do
				x.e.Enabled = ligada
				x.e.Rate = x.taxa * (if lutando then 1.6 else 0.7)
				if escondida then
					x.e:Clear()
				end
			end
			for _, r in rastros do
				r.Enabled = ligada and lutando
				if escondida then
					r:Clear()
				end
			end
		end
		for _, e in naFase2 do
			e.Enabled = segunda and ligada
			if escondida then
				e:Clear()
			end
		end
		if escala ~= escalaAntes then
			escalaAntes = escala
			for _, x in presos do
				x.a.Position = x.base * escala
			end
		end

		local quer = if segunda and ligada then 1 else 0
		fase2 = if escondida then 0 else fase2 + (quer - fase2) * (1 - math.exp(-3 * dt))
		for _, mover in fitas do
			mover(t, if fase2 < 0.02 then 0 else fase2, escala)
		end

		correr(ligada and (acao == "Investida" or acao == "Rasante"))
		if correndo then
			proa.CFrame = CFrame.lookAlong((if dragao then cabeca else raiz).Position, raiz.CFrame.LookVector)
		end

		if lua then
			-- Surge na luta; inteira só na segunda fase.
			local tam = (if escondida or not lutando then 0 else 6.4 + fase2 * 3) * escala
			local base = lua.base
			base.CFrame = corpo.CFrame * CFrame.new(0, 7.4 * escala, 7.6 * escala) * CFrame.Angles(math.rad(90), 0, 0) * CFrame.Angles(0, t * 0.15, 0)
			lua.mudar(math.max(0.1, tam), if tam > 0 then 0.75 * escala else 0)
			for i, x in crescente do
				local lado = if i % 2 == 0 then 1 else -1
				local r = tam * 0.8
				x.a.CFrame = Vfx.rumo(Vector3.new(0, 0.1, r), Vector3.new(lado, 0, 0))
				x.b.CFrame = Vfx.rumo(Vector3.new(lado * r * 0.9, 0.1, -r * 0.55), Vector3.new(-lado * 0.5, 0, -1))
				x.viga.CurveSize0, x.viga.CurveSize1 = r * 0.75, r * 0.6
				x.viga.Width0 = r * (if i <= 2 then 0.66 else 0.42)
			end
		end

		if acao ~= acaoAntes then
			acaoAntes = acao
			if lutando and not escondida then
				aoMudar(acao, escala)
			end
		end
		-- Patas que brilham antes da patada; bafo de quem cansou.
		if ligada and lutando and t > bafo then
			if acao == "PatadaE" or acao == "PatadaD" then
				bafo = t + 0.05
				local perna = modelo:FindFirstChild(if acao == "PatadaE" then "PernaFE" else "PernaFD") :: any
				Vfx.camada(perna.Pivo.CFrame * (Vector3.new(0, -3, -0.6) * escala), chama(ColorSequence.new(p.branco, p.medio), 3.4 * escala, 5))
			elseif acao == "Cansado" then
				bafo = t + 0.75
				Vfx.camada(boca(), { tex = "fumaca", cor = ColorSequence.new(p.branco, p.fumaca), tam = { { 0, 0.8 }, { 1, 4 * escala } }, vida = { 0.8, 1.2 }, alfa = { { 0, 0.45 }, { 1, 1 } }, n = 5, cena = 0.4, vel = { 3, 8 }, freio = 2, z = 0.5 })
			end
		end
	end
end

return Auras
