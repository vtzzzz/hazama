--!strict
-- A mochila: o que o jogador juntou, por região. Tecla I.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Hazama = ReplicatedStorage:WaitForChild("Hazama")
local Bestiario = require(Hazama:WaitForChild("Bestiario"))
local Regioes = require(Hazama:WaitForChild("Regioes"))
local Remoto = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Mochila") :: RemoteEvent

local NOITE, OURO, OSSO = Color3.fromRGB(17, 14, 24), Color3.fromRGB(214, 172, 92), Color3.fromRGB(240, 230, 210)
local CARTA = Color3.fromRGB(33, 28, 42)

local Mochila = {}
local fundo: Frame, painel: Frame, botao: TextButton, avisos: Frame, rodape: TextLabel
local tenho: { [string]: number } = {}
type Casa = { carta: Frame, conta: TextLabel, nome: TextLabel, pedra: Frame }
local casas: { [string]: Casa } = {}

local function canto(onde: GuiObject, raio: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, raio)
	c.Parent = onde
end
local function contorno(onde: GuiObject, cor: Color3, largura: number, transparencia: number): UIStroke
	local c = Instance.new("UIStroke")
	c.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	c.Color = cor
	c.Thickness = largura
	c.Transparency = transparencia
	c.Parent = onde
	return c
end
local function texto(pai: GuiObject, conteudo: string, tamanho: number, cor: Color3, fonte: Enum.Font): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = fonte
	t.Text = conteudo
	t.TextSize = tamanho
	t.TextColor3 = cor
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = pai.ZIndex
	t.Parent = pai
	return t
end
-- Uma gema na cor do item.
local function gema(pai: GuiObject, cor: Color3, lado: number): Frame
	local p = Instance.new("Frame")
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Size = UDim2.fromOffset(lado, lado)
	p.Rotation = 45
	p.BackgroundColor3 = cor
	p.BorderSizePixel = 0
	p.ZIndex = pai.ZIndex
	p.Parent = pai
	canto(p, 3)
	contorno(p, cor:Lerp(Color3.new(1, 1, 1), 0.5), 1.5, 0.2)
	return p
end

local function atualizar()
	for id, c in casas do
		local n = tenho[id] or 0
		c.conta.Text = tostring(n)
		local apagado = if n > 0 then 0 else 0.62
		c.nome.TextTransparency, c.conta.TextTransparency, c.pedra.BackgroundTransparency = apagado, apagado, apagado
	end
end

-- "+1 Bronze antigo", embaixo do mapa. O mesmo item soma na linha que ainda está na tela.
local linhas: { [string]: { t: TextLabel, n: number, vez: number } } = {}
local ordem = 0
local function ganhou(id: string, quantos: number)
	local item = Bestiario.itens[id]
	local l = linhas[id]
	if not l then
		ordem += 1
		local t = texto(avisos, "", 20, item.cor:Lerp(Color3.new(1, 1, 1), 0.35), Enum.Font.Garamond)
		t.Size = UDim2.new(1, 0, 0, 24)
		t.LayoutOrder = ordem
		t.TextStrokeColor3 = NOITE
		t.TextStrokeTransparency = 0.1
		l = { t = t, n = 0, vez = 0 }
		linhas[id] = l
	end
	l.n += quantos
	l.vez += 1
	l.t.Text = string.format("+%d  %s", l.n, item.nome)
	local minha = l.vez
	task.delay(3, function()
		if linhas[id] == l and l.vez == minha then
			linhas[id] = nil
			TweenService:Create(l.t, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			task.delay(0.5, function()
				l.t:Destroy()
			end)
		end
	end)
end

-- O item sai do bicho e voa até o jogador.
local function voar(id: string, de: Vector3)
	local cor = Bestiario.itens[id].cor
	local p = Instance.new("Part")
	p.Size = Vector3.one * 1.1
	p.Material = Enum.Material.Neon
	p.Color = cor
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	local brilho = Instance.new("PointLight")
	brilho.Color, brilho.Range, brilho.Brightness = cor, 12, 2
	brilho.Parent = p
	p.CFrame = CFrame.new(de)
	p.Parent = workspace
	local inicio = os.clock()
	local passo: RBXScriptConnection
	passo = RunService.RenderStepped:Connect(function()
		local t = os.clock() - inicio
		local corpo = Players.LocalPlayer.Character
		local ate = if corpo then corpo:GetPivot().Position else de
		-- Sobe, para um instante e vai.
		local k = math.clamp((t - 0.55) / 0.45, 0, 1)
		local alto = de + Vector3.new(0, 3.5 * math.min(1, t / 0.35), 0)
		p.CFrame = CFrame.new(alto:Lerp(ate, k * k)) * CFrame.Angles(t * 5, t * 7, 0)
		p.Size = Vector3.one * (1.1 - 0.7 * k)
		if k >= 1 then
			passo:Disconnect()
			p:Destroy()
		end
	end)
end

function Mochila.aberto(): boolean
	return fundo ~= nil and fundo.Visible
end
function Mochila.fechar()
	fundo.Visible = false
end
function Mochila.alternar()
	fundo.Visible = not fundo.Visible
	if fundo.Visible then
		painel.Position = UDim2.new(0.5, 0, 0.5, 20)
		TweenService:Create(painel, TweenInfo.new(0.2, Enum.EasingStyle.Quart), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	end
end
function Mochila.mostrar(sim: boolean)
	botao.Visible = sim
	avisos.Visible = sim
end

function Mochila.iniciar(tela: ScreenGui)
	botao = Instance.new("TextButton")
	botao.Name = "BotaoDaMochila"
	botao.Size = UDim2.fromOffset(196, 28)
	botao.BackgroundColor3 = NOITE
	botao.BackgroundTransparency = 0.2
	botao.BorderSizePixel = 0
	botao.Font = Enum.Font.Garamond
	botao.TextSize = 18
	botao.TextColor3 = OSSO
	botao.Text = "Mochila  (I)"
	botao.Parent = tela
	contorno(botao, OURO, 1.5, 0.45)
	botao.Activated:Connect(function()
		Mochila.alternar()
	end)
	avisos = Instance.new("Frame")
	avisos.Name = "ItensGanhos"
	avisos.Size = UDim2.fromOffset(260, 150)
	avisos.BackgroundTransparency = 1
	avisos.Parent = tela
	local fila = Instance.new("UIListLayout")
	fila.SortOrder = Enum.SortOrder.LayoutOrder
	fila.Parent = avisos

	fundo = Instance.new("Frame")
	fundo.Name = "Mochila"
	fundo.Size = UDim2.fromScale(1, 1)
	fundo.BackgroundColor3 = Color3.new()
	fundo.BackgroundTransparency = 0.4
	fundo.BorderSizePixel = 0
	fundo.Active = true
	fundo.Visible = false
	fundo.ZIndex = 20
	fundo.Parent = tela
	painel = Instance.new("Frame")
	painel.AnchorPoint = Vector2.new(0.5, 0.5)
	painel.Position = UDim2.fromScale(0.5, 0.5)
	painel.Size = UDim2.fromOffset(900, 560)
	painel.BackgroundColor3 = NOITE
	painel.BorderSizePixel = 0
	painel.ZIndex = 21
	painel.Parent = fundo
	canto(painel, 14)
	contorno(painel, OURO, 2, 0.25)
	local titulo = texto(painel, "Mochila", 34, OSSO, Enum.Font.Garamond)
	titulo.Position = UDim2.fromOffset(28, 16)
	titulo.Size = UDim2.fromOffset(300, 40)
	for r, grupo in Bestiario.ordem do
		local y = 66 + (r - 1) * 70
		local nome = texto(painel, Regioes[grupo.regiao].nome, 23, OURO, Enum.Font.Garamond)
		nome.Position = UDim2.fromOffset(28, y)
		nome.Size = UDim2.fromOffset(110, 60)
		for i, id in grupo.itens do
			local item = Bestiario.itens[id]
			local carta = Instance.new("Frame")
			carta.Position = UDim2.fromOffset(142 + (i - 1) * 184, y)
			carta.Size = UDim2.fromOffset(176, 60)
			carta.BackgroundColor3 = CARTA
			carta.BorderSizePixel = 0
			carta.ZIndex = 21
			carta.Parent = painel
			canto(carta, 8)
			local borda = contorno(carta, item.cor, 1.5, 0.8)
			local pedra = gema(carta, item.cor, 19)
			pedra.Position = UDim2.new(0, 25, 0.5, 0)
			local t = texto(carta, item.nome, 14, OSSO, Enum.Font.GothamMedium)
			t.Position = UDim2.fromOffset(48, 0)
			t.Size = UDim2.new(1, -92, 1, 0)
			t.TextWrapped = true
			local conta = texto(carta, "0", 21, OSSO, Enum.Font.GothamBold)
			conta.TextXAlignment = Enum.TextXAlignment.Right
			conta.Position = UDim2.new(1, -52, 0, 0)
			conta.Size = UDim2.new(0, 40, 1, 0)
			casas[id] = { carta = carta, conta = conta, nome = t, pedra = pedra }
			carta.MouseEnter:Connect(function()
				borda.Transparency = 0
				rodape.Text = string.format("%s de %s. Vem de: %s. %s", item.tipo, Regioes[grupo.regiao].nome, item.de, item.uso)
			end)
			carta.MouseLeave:Connect(function()
				borda.Transparency = 0.8
				rodape.Text = ""
			end)
		end
	end
	rodape = texto(painel, "", 16, Color3.fromRGB(206, 196, 180), Enum.Font.Gotham)
	rodape.Position = UDim2.new(0, 28, 1, -62)
	rodape.Size = UDim2.new(1, -56, 0, 46)
	rodape.TextWrapped = true
	local fechar = Instance.new("TextButton")
	fechar.AnchorPoint = Vector2.new(1, 0)
	fechar.Position = UDim2.new(1, -14, 0, 14)
	fechar.Size = UDim2.fromOffset(34, 34)
	fechar.BackgroundColor3 = CARTA
	fechar.Font = Enum.Font.GothamBold
	fechar.Text = "X"
	fechar.TextSize = 15
	fechar.TextColor3 = OSSO
	fechar.ZIndex = 22
	fechar.Parent = painel
	canto(fechar, 7)
	fechar.Activated:Connect(function()
		Mochila.fechar()
	end)

	-- Tela pequena: o painel encolhe, e o botão acompanha o mapa de cima.
	local escala = Instance.new("UIScale")
	escala.Parent = painel
	local menor = Instance.new("UIScale")
	menor.Parent = botao
	local function ajustar()
		local t = workspace.CurrentCamera.ViewportSize
		escala.Scale = math.clamp(math.min(t.X / 960, t.Y / 610), 0.4, 1)
		local k = math.clamp(t.X / 1200, 0.55, 1)
		menor.Scale = k
		botao.Position = UDim2.fromOffset(22, 62 + 196 * k + 8)
		avisos.Position = UDim2.fromOffset(24, 62 + 196 * k + 8 + 28 * k + 8)
	end
	ajustar()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
	atualizar()

	Remoto.OnClientEvent:Connect(function(itens: { [string]: number }, novo: { id: string, quantos: number, onde: Vector3? }?)
		tenho = itens
		atualizar()
		if novo then
			if novo.onde then
				voar(novo.id, novo.onde)
			end
			task.delay(if novo.onde then 1 else 0, ganhou, novo.id, novo.quantos)
		end
	end)
end

return Mochila
