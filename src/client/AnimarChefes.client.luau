--!strict
-- Anima os chefes na tela de cada jogador: andar, atacar, uivar, sentar e sumir.

local RunService = game:GetService("RunService")

local Auras = require(script.Parent:WaitForChild("AurasDosChefes"))
local Malhas = require(script.Parent:WaitForChild("Malhas"))

type Pose = { y: number, corpo: number, cabeca: number, frente: number, tras: number, cauda: number }

-- y é a altura do corpo; o resto são ângulos em radianos.
local POSES: { [string]: Pose } = {
	Andando = { y = 0, corpo = 0, cabeca = 0, frente = 0, tras = 0, cauda = 0 },
	Sentado = { y = -1.1, corpo = 0.3, cabeca = -0.2, frente = -0.25, tras = 1.05, cauda = -0.2 },
	Preparar = { y = -1.1, corpo = -0.14, cabeca = 0.05, frente = 0.6, tras = -0.35, cauda = 0.35 },
	Investida = { y = -0.4, corpo = -0.05, cabeca = 0.1, frente = 0, tras = 0, cauda = -0.5 },
	Pulo = { y = 0.2, corpo = 0.22, cabeca = 0.1, frente = 0.9, tras = -0.9, cauda = -0.4 },
	Uivo = { y = -0.2, corpo = 0.16, cabeca = 0.75, frente = -0.1, tras = 0.15, cauda = 0.3 },
	PatadaE = { y = -0.3, corpo = 0.2, cabeca = 0.1, frente = 0.1, tras = 0.3, cauda = 0.2 },
	PatadaD = { y = -0.3, corpo = 0.2, cabeca = 0.1, frente = 0.1, tras = 0.3, cauda = 0.2 },
	Golpe = { y = -0.7, corpo = -0.16, cabeca = -0.1, frente = 0.35, tras = -0.3, cauda = -0.3 },
	Puxar = { y = 0.1, corpo = 0.2, cabeca = 0.5, frente = -0.1, tras = 0.2, cauda = 0.4 },
	Sopro = { y = -0.7, corpo = -0.1, cabeca = -0.12, frente = 0.35, tras = -0.2, cauda = -0.2 },
	Empinar = { y = 0.9, corpo = 0.65, cabeca = -0.25, frente = 0.9, tras = -0.6, cauda = -0.3 },
	Tonto = { y = -0.9, corpo = -0.1, cabeca = -0.4, frente = 0.3, tras = 0.15, cauda = -0.4 },
	Cansado = { y = -0.6, corpo = -0.06, cabeca = -0.35, frente = 0.2, tras = 0.1, cauda = -0.35 },
	Derrotado = { y = -2.3, corpo = 0, cabeca = -0.25, frente = 1.35, tras = 1.3, cauda = -0.45 },
}

local function animar(nomeDoChefe: string)
	local modelo = workspace:WaitForChild(nomeDoChefe) :: Model
	local raiz = modelo:WaitForChild("HumanoidRootPart") :: BasePart
	local juntas: { [string]: Weld } = {}
	local caudas: { string } = {}
	for _, grupo in modelo:GetChildren() do
		if grupo:IsA("Model") then
			juntas[grupo.Name] = grupo:WaitForChild("Pivo"):WaitForChild("Junta") :: Weld
			if string.sub(grupo.Name, 1, 5) == "Cauda" then
				table.insert(caudas, grupo.Name)
			end
		end
	end
	table.sort(caudas)

	local partes: { BasePart } = {}
	local comportas: { BasePart } = {}
	local coracao: BasePart? = nil
	for _, parte in modelo:GetDescendants() do
		if parte:IsA("BasePart") and parte.Name == "Comporta" then
			table.insert(comportas, parte)
		elseif parte:IsA("BasePart") and parte.Transparency < 1 then
			if parte.Name == "Coracao" then
				coracao = parte
			end
			table.insert(partes, parte)
		end
	end

	local aura = Auras.vestir(modelo)
	-- Quando a malha 3D fica pronta, ela toma o lugar das peças.
	local roupa: Malhas.Roupa? = nil
	local escalaVestida = 1
	local ultimaTransparencia = -1
	task.spawn(function()
		Malhas.preparar("Efeitos")
		if Malhas.preparar(nomeDoChefe) then
			escalaVestida = (modelo:GetAttribute("Escala") :: number?) or 1
			local nova = Malhas.vestir(modelo, nomeDoChefe, Malhas.guardar(nomeDoChefe), escalaVestida)
			partes = nova.partes
			roupa = nova
			ultimaTransparencia = -1
		end
	end)

	-- O coração do Iron brilha mais quando as placas abrem.
	local brilho: PointLight? = nil
	if coracao then
		local nova = Instance.new("PointLight")
		nova.Color = Color3.fromRGB(255, 130, 50)
		nova.Range = 12
		nova.Brightness = 1.5
		nova.Parent = coracao
		brilho = nova
	end
	local aberto = false

	local atual: Pose = table.clone(POSES.Sentado)
	local suave = raiz.CFrame
	local passada, velocidade, sumido = 0, 0, 0
	local erguerE, erguerD = 0, 0
	local aberturaDoLeque = 1
	local parada: number? = nil

	RunService.RenderStepped:Connect(function(dt)
		-- Longe da câmera e fora de luta, não gasta processamento.
		if not modelo:GetAttribute("Lutando") and (workspace.CurrentCamera.CFrame.Position - raiz.Position).Magnitude > 190 then
			return
		end
		local acao = (modelo:GetAttribute("Acao") :: string?) or "Sentado"
		local escala = (modelo:GetAttribute("Escala") :: number?) or 1
		local pose = POSES[acao] or POSES.Andando
		-- No truque dos espelhos a Kira fica imóvel como os reflexos.
		local t = os.clock()
		if nomeDoChefe == "Kira" then
			local reflexos = workspace:FindFirstChild("Reflexos")
			if reflexos and #reflexos:GetChildren() > 0 then
				parada = parada or t
				t = parada :: number
			else
				parada = nil
			end
		end

		-- Suaviza os saltos de rede; se foi longe demais, é teleporte.
		local antes = suave.Position
		local alvo = raiz.CFrame
		if (alvo.Position - antes).Magnitude > 25 then
			suave = alvo
		else
			suave = suave:Lerp(alvo, 1 - math.exp(-20 * dt))
			local andou = (suave.Position - antes) * Vector3.new(1, 0, 1)
			velocidade += (andou.Magnitude / math.max(dt, 0.001) / escala - velocidade) * math.min(1, dt * 10)
		end

		local a = 1 - math.exp(-(if acao == "Golpe" then 26 elseif acao == "Pulo" or acao == "Investida" then 16 else 9) * dt)
		atual.y += (pose.y - atual.y) * a
		atual.corpo += (pose.corpo - atual.corpo) * a
		atual.cabeca += (pose.cabeca - atual.cabeca) * a
		atual.frente += (pose.frente - atual.frente) * a
		atual.tras += (pose.tras - atual.tras) * a
		atual.cauda += (pose.cauda - atual.cauda) * a

		passada += dt * math.clamp(velocidade * 0.5, 0, 22)
		local balanco = if acao == "Andando" or acao == "Investida" then math.min(0.85, velocidade * 0.028) else 0
		local galope = acao == "Investida"
		local respirar = math.sin(t * 2.2) * 0.06
		local pulinho = math.abs(math.sin(passada)) * balanco * 0.7

		local function girar(nome: string, offset: Vector3, x: number, y: number, z: number)
			local junta = juntas[nome]
			local repouso = (junta:GetAttribute("Repouso") :: CFrame?) or CFrame.identity
			local base = repouso.Rotation + repouso.Position * escala
			local nova = CFrame.new(offset * escala) * base * CFrame.Angles(x, y, z)
			if nome == "Corpo" then
				nova = raiz.CFrame:ToObjectSpace(suave) * nova
			end
			junta.C0 = nova
		end

		local arfada = if galope then math.sin(passada) * 0.14 else 0
		girar("Corpo", Vector3.new(0, atual.y + respirar + pulinho, 0), atual.corpo + arfada, 0, if galope then 0 else math.sin(passada) * balanco * 0.08)
		girar("Cabeca", Vector3.zero, atual.cabeca - arfada * 0.7 + math.sin(t * 1.7) * 0.03, if acao == "Sentado" then math.sin(t * 0.6) * 0.25 else 0, if acao == "Sentado" then math.sin(t * 0.37) * 0.08 else 0)
		local leque = if #caudas > 1 then (if acao == "Uivo" or acao == "Empinar" then 1.12 elseif acao == "Investida" then 0.35 elseif acao == "Derrotado" or acao == "Cansado" then 0.7 else 1) else 1
		aberturaDoLeque += (leque - aberturaDoLeque) * (1 - math.exp(-7 * dt))
		for i, nome in caudas do
			local lado = i - (#caudas + 1) / 2
			local fase = lado * 0.7
			-- Várias caudas ondulam uma depois da outra e fecham o leque ao correr.
			local fechar = lado * math.rad(20) * (1 - aberturaDoLeque)
			girar(nome, Vector3.zero, atual.cauda + math.sin(t * 2.2 + fase) * 0.06, math.sin(t * (if acao == "Sentado" and #caudas == 1 then 5 else 2.1) + fase) * (if #caudas > 1 then 0.09 else 0.16), fechar)
		end
		local s = math.sin(passada)
		local fe, fd, te, td = s, -s, -s, s
		if galope then
			fe, fd, te, td = s, math.sin(passada + 0.4), -s, -math.sin(passada + 0.4)
		end
		-- Uma pata sobe antes de cada patada.
		erguerE += ((if acao == "PatadaE" then 1.5 else 0) - erguerE) * a
		erguerD += ((if acao == "PatadaD" then 1.5 else 0) - erguerD) * a
		fe, fd = fe * balanco + erguerE, fd * balanco + erguerD
		girar("PernaFE", Vector3.zero, atual.frente + fe, 0, 0)
		girar("PernaFD", Vector3.zero, atual.frente + fd, 0, 0)
		girar("PernaTE", Vector3.zero, atual.tras + te * balanco, 0, 0)
		girar("PernaTD", Vector3.zero, atual.tras + td * balanco, 0, 0)

		aura(t, dt, acao, escala)
		if roupa and escala ~= escalaVestida then
			escalaVestida = escala
			roupa.escalar(escala)
		end
		local tonto = acao == "Tonto"
		if tonto then
			juntas.Cabeca.C0 *= CFrame.Angles(0, math.sin(t * 3.2) * 0.35, math.sin(t * 2.4) * 0.22)
		end
		local exposto = modelo:GetAttribute("Exposto") == true
		if exposto ~= aberto then
			aberto = exposto
			for _, placa in comportas do
				placa.LocalTransparencyModifier = if exposto then 1 else 0
			end
		end
		if brilho then
			brilho.Brightness = if exposto then 5 + math.sin(t * 12) * 2 else 1.5
			brilho.Range = if exposto then 26 else 12
		end

		sumido += ((if modelo:GetAttribute("Oculto") then 1 else 0) - sumido) * (1 - math.exp(-11 * dt))
		local transparencia = if sumido > 0.98 then 1 elseif sumido < 0.02 then 0 else math.round(sumido * 20) / 20
		if transparencia ~= ultimaTransparencia then
			ultimaTransparencia = transparencia
			for _, parte in partes do
				parte.LocalTransparencyModifier = transparencia
			end
		end
	end)
end

task.spawn(animar, "Koda")
task.spawn(animar, "Iron")
task.spawn(animar, "Kira")
