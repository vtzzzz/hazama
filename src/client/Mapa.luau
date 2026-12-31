--!strict
-- O mapa: pequeno no canto superior esquerdo e grande na tecla M.

local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Hazama = ReplicatedStorage:WaitForChild("Hazama")
local Bestiario = require(Hazama:WaitForChild("Bestiario"))
local Desenho = require(Hazama:WaitForChild("MapaDoMundo"))
local Lugares = require(Hazama:WaitForChild("Lugares"))
local Regioes = require(Hazama:WaitForChild("Regioes"))
local Viajar = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Viajar") :: RemoteEvent
local jogador = Players.LocalPlayer

local LADO = 196 -- tamanho do mapa pequeno, em pixels
local ZOOM = 1.55 -- pixels da tela por ponto do desenho, no mapa pequeno
local NOITE, OURO, OSSO = Color3.fromRGB(17, 14, 24), Color3.fromRGB(214, 172, 92), Color3.fromRGB(240, 230, 210)
local PERIGO = Color3.fromRGB(226, 84, 70)

local Mapa = {}
local pequeno: Frame, folha: Frame, fundo: Frame, grande: Frame
local balao: TextLabel
-- Marcas do mapa pequeno. O Roblox nem sempre recorta peça girada, então quem sai do quadro é escondido à mão.
local marcas: { { peca: Frame, onde: Vector3 } } = {}
local setas: { Frame } = {}

local function canto(onde: GuiObject, raio: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, raio)
	c.Parent = onde
end

local function contorno(onde: GuiObject, cor: Color3, largura: number, transparencia: number)
	local c = Instance.new("UIStroke")
	c.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	c.Color = cor
	c.Thickness = largura
	c.Transparency = transparencia
	c.Parent = onde
end

-- Do mundo para o desenho, de 0 a 1.
local function noMapa(onde: Vector3): (number, number)
	return (onde.X - Desenho.canto.X) * Desenho.escala / Desenho.largura, (onde.Z - Desenho.canto.Y) * Desenho.escala / Desenho.altura
end

-- Passa o desenho de letras para uma imagem. Precisa da mesma permissão das malhas.
local function pintar(): Content?
	local largura, altura = Desenho.largura, Desenho.altura
	local pontos = buffer.create(largura * altura * 4)
	local cores: { [number]: number } = {}
	local n = 0
	for b = 40, 126 do
		if b ~= 92 then
			local cor = Desenho.cores[n]
			if cor then
				-- vermelho, verde, azul e opaco, na ordem dos bytes
				cores[b] = bit32.bor(bit32.rshift(cor, 16), bit32.band(cor, 0xFF00), bit32.lshift(bit32.band(cor, 0xFF), 16), 0xFF000000)
			end
			n += 1
		end
	end
	for y, linha in Desenho.linhas do
		for x = 1, largura do
			local cor = cores[string.byte(linha, x)]
			if cor then
				buffer.writeu32(pontos, ((y - 1) * largura + x - 1) * 4, cor)
			end
		end
	end
	local certo, imagem = pcall(function()
		local nova = AssetService:CreateEditableImage({ Size = Vector2.new(largura, altura) })
		nova:WritePixelsBuffer(Vector2.zero, Vector2.new(largura, altura), pontos)
		return nova
	end)
	if certo and imagem then
		print("[Hazama] Mapa desenhado.")
		return Content.fromObject(imagem)
	end
	warn("[Hazama] O mapa ficou na versão simples: " .. tostring(imagem))
	return nil
end

-- Sem a imagem, cada ilha vira um círculo da cor da grama dela.
local function ilhas(pai: GuiObject)
	for _, lugar in Lugares.lugares do
		local x, y = noMapa(lugar.centro)
		local ilha = Instance.new("Frame")
		ilha.AnchorPoint = Vector2.new(0.5, 0.5)
		ilha.Position = UDim2.fromScale(x, y)
		ilha.Size = UDim2.fromScale(lugar.raio * 1.84 * Desenho.escala / Desenho.largura, lugar.raio * 1.84 * Desenho.escala / Desenho.altura)
		ilha.BackgroundColor3 = if lugar.id == "Mizukage" then Regioes.Mizukage.agua else Regioes[lugar.id].nevoa:Lerp(Regioes[lugar.id].grama, 0.6)
		ilha.BorderSizePixel = 0
		ilha.Parent = pai
		canto(ilha, 400)
	end
end

local function ponto(pai: GuiObject, onde: Vector3, tamanho: number, cor: Color3, losango: boolean): Frame
	local x, y = noMapa(onde)
	local p = Instance.new("Frame")
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Position = UDim2.fromScale(x, y)
	p.Size = UDim2.fromOffset(tamanho, tamanho)
	p.Rotation = if losango then 45 else 0
	p.BackgroundColor3 = cor
	p.BorderSizePixel = 0
	p.ZIndex = pai.ZIndex + 2
	p.Parent = pai
	contorno(p, NOITE, 1.5, 0)
	if not losango then
		canto(p, tamanho)
	end
	return p
end

-- Seta do jogador: dois traços em V, que giram com ele.
local function seta(pai: GuiObject, tamanho: number): Frame
	local eixo = Instance.new("Frame")
	eixo.AnchorPoint = Vector2.new(0.5, 0.5)
	eixo.Size = UDim2.fromOffset(tamanho, tamanho)
	eixo.BackgroundTransparency = 1
	eixo.ZIndex = pai.ZIndex + 4
	eixo.Parent = pai
	for camada = 1, 2 do
		for lado = -1, 1, 2 do
			local traco = Instance.new("Frame")
			traco.AnchorPoint = Vector2.new(0.5, 0.5)
			traco.Position = UDim2.fromScale(0.5 + lado * 0.2, 0.5)
			traco.Size = UDim2.fromOffset(if camada == 1 then tamanho * 0.42 else tamanho * 0.24, if camada == 1 then tamanho * 1.12 else tamanho * 0.94)
			traco.Rotation = -lado * 27
			traco.BackgroundColor3 = if camada == 1 then NOITE else Color3.fromRGB(255, 224, 130)
			traco.BorderSizePixel = 0
			traco.ZIndex = eixo.ZIndex + camada
			traco.Parent = eixo
			canto(traco, 3)
		end
	end
	return eixo
end

local function rotulo(pai: GuiObject, conteudo: string, tamanho: number, cor: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.Garamond
	t.Text = conteudo
	t.TextSize = tamanho
	t.TextColor3 = cor
	t.TextStrokeColor3 = NOITE
	t.TextStrokeTransparency = 0.15
	t.ZIndex = pai.ZIndex + 5
	t.Parent = pai
	return t
end

function Mapa.aberto(): boolean
	return fundo ~= nil and fundo.Visible
end

function Mapa.fechar()
	fundo.Visible = false
	balao.Visible = false
end

function Mapa.alternar()
	if fundo.Visible then
		Mapa.fechar()
		return
	end
	fundo.Visible = true
	grande.Position = UDim2.new(0.5, 0, 0.5, 22)
	TweenService:Create(grande, TweenInfo.new(0.22, Enum.EasingStyle.Quart), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
end

function Mapa.mostrar(sim: boolean)
	pequeno.Visible = sim and not fundo.Visible
end

local function imagem(pai: GuiObject, conteudo: Content?): GuiObject
	local onde: GuiObject
	if conteudo then
		local i = Instance.new("ImageLabel")
		i.ImageContent = conteudo
		onde = i
	else
		onde = Instance.new("Frame")
		ilhas(onde)
	end
	onde.BackgroundTransparency = 1
	onde.BorderSizePixel = 0
	onde.Size = UDim2.fromScale(1, 1)
	onde.ZIndex = pai.ZIndex
	onde.Parent = pai
	return onde
end

-- Botão invisível com o nome de um lugar; o nome só aparece com o mouse em cima.
local function area(pai: GuiObject, onde: Vector3, tamanho: number, nome: string)
	local x, y = noMapa(onde)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(x, y)
	b.Size = UDim2.fromOffset(tamanho, tamanho)
	b.BackgroundTransparency = 1
	b.Text = ""
	b.ZIndex = pai.ZIndex + 6
	b.Parent = pai
	b.MouseEnter:Connect(function()
		balao.Text = nome
		balao.Position = UDim2.new(x, 0, y, -tamanho / 2 - 4)
		balao.Visible = true
	end)
	b.MouseLeave:Connect(function()
		if balao.Text == nome then
			balao.Visible = false
		end
	end)
end

function Mapa.iniciar(tela: ScreenGui)
	-- pequeno
	pequeno = Instance.new("Frame")
	pequeno.Name = "MapaPequeno"
	pequeno.Position = UDim2.fromOffset(22, 62) -- abaixo dos botões do Roblox
	pequeno.Size = UDim2.fromOffset(LADO, LADO)
	pequeno.BackgroundColor3 = NOITE
	pequeno.BackgroundTransparency = 0.15
	pequeno.BorderSizePixel = 0
	pequeno.ClipsDescendants = true
	pequeno.Parent = tela
	contorno(pequeno, OURO, 2, 0.2)
	folha = Instance.new("Frame")
	folha.Size = UDim2.fromOffset(Desenho.largura * ZOOM, Desenho.altura * ZOOM)
	folha.BackgroundTransparency = 1
	folha.Parent = pequeno
	local nome = rotulo(pequeno, "", 19, OSSO)
	nome.AnchorPoint = Vector2.new(0.5, 1)
	nome.Position = UDim2.fromScale(0.5, 1)
	nome.Size = UDim2.new(1, 0, 0, 26)
	nome.BackgroundColor3 = NOITE
	nome.BackgroundTransparency = 0.25
	nome.BorderSizePixel = 0
	nome.TextTruncate = Enum.TextTruncate.AtEnd
	nome.ZIndex = 9
	local tecla = rotulo(pequeno, "M", 16, OURO)
	tecla.Position = UDim2.new(1, -24, 0, 4)
	tecla.Size = UDim2.fromOffset(20, 18)
	tecla.ZIndex = 9
	local abrir = Instance.new("TextButton")
	abrir.Size = UDim2.fromScale(1, 1)
	abrir.BackgroundTransparency = 1
	abrir.Text = ""
	abrir.ZIndex = 10
	abrir.Parent = pequeno
	abrir.Activated:Connect(function()
		Mapa.alternar()
	end)

	-- grande
	fundo = Instance.new("Frame")
	fundo.Name = "MapaGrande"
	fundo.Size = UDim2.fromScale(1, 1)
	fundo.BackgroundColor3 = Color3.new()
	fundo.BackgroundTransparency = 0.35
	fundo.BorderSizePixel = 0
	fundo.Active = true
	fundo.Visible = false
	fundo.ZIndex = 20
	fundo.Parent = tela
	grande = Instance.new("Frame")
	grande.AnchorPoint = Vector2.new(0.5, 0.5)
	grande.Position = UDim2.fromScale(0.5, 0.5)
	grande.Size = UDim2.fromScale(0.94, 0.94)
	grande.BackgroundColor3 = NOITE
	grande.BorderSizePixel = 0
	grande.ZIndex = 20
	grande.Parent = fundo
	local proporcao = Instance.new("UIAspectRatioConstraint")
	proporcao.AspectRatio = Desenho.largura / Desenho.altura
	proporcao.Parent = grande
	canto(grande, 14)
	contorno(grande, OURO, 2, 0.25)
	balao = Instance.new("TextLabel")
	balao.AnchorPoint = Vector2.new(0.5, 1)
	balao.AutomaticSize = Enum.AutomaticSize.X
	balao.Size = UDim2.fromOffset(0, 26)
	balao.BackgroundColor3 = NOITE
	balao.BackgroundTransparency = 0.08
	balao.Font = Enum.Font.GothamMedium
	balao.TextSize = 14
	balao.TextColor3 = OSSO
	balao.ZIndex = 34
	balao.Visible = false
	balao.Parent = grande
	local borda = Instance.new("UIPadding")
	borda.PaddingLeft, borda.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	borda.Parent = balao
	canto(balao, 6)
	contorno(balao, OURO, 1, 0.4)

	-- Áreas de caça, na cor do bicho, e madeiras raras.
	for _, c in Lugares.cacas do
		local bicho = Bestiario.bichos[c.bicho]
		ponto(grande, c.centro, 13, bicho.cor, false)
		area(grande, c.centro, 28, c.nome .. ": " .. bicho.nome)
		table.insert(marcas, { peca = ponto(folha, c.centro, 11, bicho.cor, false), onde = c.centro })
	end
	for _, m in Lugares.madeiras do
		local item = Bestiario.itens[m.item]
		ponto(grande, m.onde, 6, item.cor, true)
		area(grande, m.onde, 18, "Madeira rara: " .. item.nome)
		table.insert(marcas, { peca = ponto(folha, m.onde, 6, item.cor, true), onde = m.onde })
	end
	for _, p in Lugares.pontos do
		ponto(grande, p.onde, 9, OSSO, false)
		area(grande, p.onde, 24, p.nome)
	end
	for _, c in Lugares.chefes do
		ponto(grande, c.onde, 12, PERIGO, true)
		area(grande, c.onde, 30, c.nome)
		table.insert(marcas, { peca = ponto(folha, c.onde, 9, PERIGO, true), onde = c.onde })
	end
	for _, p in Lugares.pontos do
		table.insert(marcas, { peca = ponto(folha, p.onde, 5, OSSO, false), onde = p.onde })
	end
	-- Nome de cada região: clicar viaja.
	for _, lugar in Lugares.lugares do
		local prova = string.sub(lugar.id, 1, 5) == "Prova"
		local x, y = noMapa(lugar.centro + Vector3.new(0, 0, if prova then lugar.raio * 0.9 else lugar.raio * 0.84))
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(x, math.min(y, 0.972))
		b.Size = UDim2.fromScale(if prova then 0.2 else 0.25, if prova then 0.03 else 0.045)
		b.BackgroundTransparency = 1
		b.Font = Enum.Font.Garamond
		b.Text = Regioes[lugar.id].nome
		b.TextScaled = true
		b.TextColor3 = OSSO
		b.TextStrokeColor3 = NOITE
		b.TextStrokeTransparency = 0
		b.ZIndex = 31
		b.Parent = grande
		b.MouseEnter:Connect(function()
			b.TextColor3 = OURO
		end)
		b.MouseLeave:Connect(function()
			b.TextColor3 = OSSO
		end)
		b.Activated:Connect(function()
			if workspace:GetAttribute("Pronto_" .. lugar.id) then
				Viajar:FireServer(lugar.id)
				Mapa.fechar()
			end
		end)
	end
	local fechar = Instance.new("TextButton")
	fechar.AnchorPoint = Vector2.new(1, 0)
	fechar.Position = UDim2.new(1, -12, 0, 12)
	fechar.Size = UDim2.fromOffset(34, 34)
	fechar.BackgroundColor3 = Color3.fromRGB(36, 30, 46)
	fechar.Font = Enum.Font.GothamBold
	fechar.Text = "X"
	fechar.TextSize = 15
	fechar.TextColor3 = OSSO
	fechar.ZIndex = 33
	fechar.Parent = grande
	canto(fechar, 7)
	fechar.Activated:Connect(function()
		Mapa.fechar()
	end)

	setas = { seta(pequeno, 15), seta(grande, 18) }
	setas[1].Position = UDim2.fromScale(0.5, 0.5)

	local escala = Instance.new("UIScale")
	escala.Parent = pequeno
	local function ajustar()
		escala.Scale = math.clamp(workspace.CurrentCamera.ViewportSize.X / 1200, 0.55, 1)
	end
	ajustar()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)

	-- Montar a imagem leva um instante; o jogo não espera por ela.
	task.spawn(function()
		local conteudo = pintar()
		imagem(folha, conteudo)
		canto(imagem(grande, conteudo), 14)
	end)

	-- Amigos aparecem como pontos azuis.
	local amigos: { [Player]: { Frame } } = {}
	RunService.RenderStepped:Connect(function()
		local personagem = jogador.Character
		local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
		if not raiz or not raiz:IsA("BasePart") then
			return
		end
		local x, y = noMapa(raiz.Position)
		folha.Position = UDim2.new(0.5, -x * folha.Size.X.Offset, 0.5, -y * folha.Size.Y.Offset)
		local alcance = (LADO / 2 - 9) / (ZOOM * Desenho.escala)
		local function dentroDoQuadro(onde: Vector3): boolean
			return math.abs(onde.X - raiz.Position.X) < alcance and math.abs(onde.Z - raiz.Position.Z) < alcance
		end
		for _, m in marcas do
			m.peca.Visible = dentroDoQuadro(m.onde)
		end
		local olhar = raiz.CFrame.LookVector
		local giro = math.deg(math.atan2(olhar.X, -olhar.Z))
		setas[1].Rotation, setas[2].Rotation = giro, giro
		setas[2].Position = UDim2.fromScale(x, y)
		local lugar = "Caminho suspenso"
		local menor = 0
		for _, l in Lugares.lugares do
			local dentro = ((raiz.Position - l.centro) * Vector3.new(1, 0, 1)).Magnitude - l.raio
			if dentro < menor then
				lugar, menor = Regioes[l.id].nome, dentro
			end
		end
		nome.Text = lugar
		for _, outro in Players:GetPlayers() do
			local corpo = outro ~= jogador and outro.Character
			local onde = corpo and corpo:FindFirstChild("HumanoidRootPart")
			local pontos = amigos[outro]
			if onde and onde:IsA("BasePart") then
				if not pontos then
					local azul = Color3.fromRGB(110, 190, 255)
					pontos = { ponto(folha, onde.Position, 8, azul, false), ponto(grande, onde.Position, 11, azul, false) }
					amigos[outro] = pontos
				end
				local ax, ay = noMapa(onde.Position)
				for _, p in pontos do
					p.Position = UDim2.fromScale(ax, ay)
				end
				pontos[1].Visible = dentroDoQuadro(onde.Position)
			elseif pontos then
				for _, p in pontos do
					p:Destroy()
				end
				amigos[outro] = nil
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(outro)
		for _, p in amigos[outro] or {} do
			p:Destroy()
		end
		amigos[outro] = nil
	end)
end

return Mapa
