
local jogador:any=jog; local task:any={spawn=function(f) end}; local ESCURO=Color3.fromRGB(24,20,30)
local apertar:any,soltar:any,cancelar:any=function() end,function() end,function() end; local Livro:any={}
local function kit() local _,k=Config.lerKit(jogador) return k end
local function minhaMagia() return jogador:GetAttribute("Magia") end
local tela=novo("ScreenGui")
local function arredondar(onde: GuiObject, raio: number)
	local canto = Instance.new("UICorner")
	canto.CornerRadius = UDim.new(0, raio)
	canto.Parent = onde
end

local function texto(pai: Instance, conteudo: string, tamanho: number): TextLabel
	local novo = Instance.new("TextLabel")
	novo.BackgroundTransparency = 1
	novo.Text = conteudo
	novo.TextSize = tamanho
	novo.Font = Enum.Font.GothamBold
	novo.TextColor3 = Color3.new(1, 1, 1)
	novo.TextStrokeTransparency = 0.6
	novo.Parent = pai
	return novo
end

local function barra(pai: Instance, y: number, altura: number, cor: Color3): (Frame, TextLabel)
	local fundo = Instance.new("Frame")
	fundo.Position = UDim2.fromOffset(0, y)
	fundo.Size = UDim2.new(1, 0, 0, altura)
	fundo.BackgroundColor3 = ESCURO
	fundo.BackgroundTransparency = 0.25
	fundo.BorderSizePixel = 0
	fundo.Parent = pai
	arredondar(fundo, altura // 2)
	local cheio = Instance.new("Frame")
	cheio.Size = UDim2.fromScale(1, 1)
	cheio.BackgroundColor3 = cor
	cheio.BorderSizePixel = 0
	cheio.Parent = fundo
	arredondar(cheio, altura // 2)
	local rotulo = texto(fundo, "", 12)
	rotulo.Size = UDim2.fromScale(1, 1)
	return cheio, rotulo
end

-- Vida e mana: canto superior direito.
local estado = Instance.new("Frame")
estado.AnchorPoint = Vector2.new(1, 0)
estado.Position = UDim2.new(1, -22, 0, 22)
estado.Size = UDim2.fromOffset(330, 78)
estado.BackgroundTransparency = 1
estado.Parent = tela
local function medidor(y: number, largura: number, altura: number, rotulo: string, corA: Color3, corB: Color3): (Frame, TextLabel, Frame)
	local fundo = Instance.new("Frame")
	fundo.AnchorPoint = Vector2.new(1, 0)
	fundo.Position = UDim2.new(1, 0, 0, y)
	fundo.Size = UDim2.fromOffset(largura, altura)
	fundo.BackgroundColor3 = Color3.fromRGB(14, 12, 18)
	fundo.BackgroundTransparency = 0.2
	fundo.BorderSizePixel = 0
	fundo.ClipsDescendants = true
	fundo.Parent = estado
	arredondar(fundo, 5)
	local risco = Instance.new("UIStroke")
	risco.Color = Color3.fromRGB(226, 208, 170)
	risco.Transparency = 0.55
	risco.Thickness = 1.5
	risco.Parent = fundo
	-- Marca clara que fica para trás e mostra quanto você acabou de perder.
	local atraso = Instance.new("Frame")
	atraso.AnchorPoint = Vector2.new(1, 0)
	atraso.Position = UDim2.fromScale(1, 0)
	atraso.Size = UDim2.fromScale(1, 1)
	atraso.BackgroundColor3 = Color3.fromRGB(255, 236, 214)
	atraso.BackgroundTransparency = 0.25
	atraso.BorderSizePixel = 0
	atraso.Parent = fundo
	local cheio = Instance.new("Frame")
	cheio.AnchorPoint = Vector2.new(1, 0)
	cheio.Position = UDim2.fromScale(1, 0)
	cheio.Size = UDim2.fromScale(1, 1)
	cheio.BackgroundColor3 = Color3.new(1, 1, 1)
	cheio.BorderSizePixel = 0
	cheio.Parent = fundo
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(corA, corB)
	g.Rotation = 90
	g.Parent = cheio
	local nome = texto(fundo, rotulo, altura - 9)
	nome.Size = UDim2.new(1, -20, 1, 0)
	nome.Position = UDim2.fromOffset(10, 0)
	nome.TextXAlignment = Enum.TextXAlignment.Left
	nome.ZIndex = 3
	local valor = texto(fundo, "", altura - 9)
	valor.Size = UDim2.new(1, -20, 1, 0)
	valor.Position = UDim2.fromOffset(10, 0)
	valor.TextXAlignment = Enum.TextXAlignment.Right
	valor.ZIndex = 3
	return cheio, valor, atraso
end
local barraVida, textoVida, perdaVida = medidor(0, 330, 28, "VIDA", Color3.fromRGB(226, 74, 70), Color3.fromRGB(150, 26, 40))
local barraMana, textoMana, perdaMana = medidor(34, 264, 21, "MANA", Color3.fromRGB(92, 160, 255), Color3.fromRGB(38, 78, 190))
-- Faixa clara por cima da vida: o escudo.
local barraEscudo = Instance.new("Frame")
barraEscudo.AnchorPoint = Vector2.new(1, 1)
barraEscudo.Position = UDim2.fromScale(1, 1)
barraEscudo.Size = UDim2.new(0, 0, 0, 5)
barraEscudo.BackgroundColor3 = Color3.fromRGB(255, 226, 140)
barraEscudo.BorderSizePixel = 0
barraEscudo.ZIndex = 2
barraEscudo.Parent = rawget(barraVida,'_pai')

-- Habilidades: cinco placas embaixo, nas teclas 1 a 5. Sem imagem, só o nome.
local PLACA, VAO = 134, 8
local painel = Instance.new("Frame")
painel.AnchorPoint = Vector2.new(0.5, 1)
painel.Position = UDim2.new(0.5, 0, 1, -20)
painel.Size = UDim2.fromOffset(PLACA * 5 + VAO * 4, 58)
painel.BackgroundTransparency = 1
painel.Parent = tela
-- Encolhe em telas pequenas.
local escalas: { UIScale } = {}
for _, onde in { painel, estado } do
	local e = Instance.new("UIScale")
	e.Parent = onde
	table.insert(escalas, e)
end
local function ajustar()
	local largura = workspace.CurrentCamera.ViewportSize.X
	escalas[1].Scale = math.clamp((largura - 40) / 960, 0.42, 1)
	escalas[2].Scale = math.clamp(largura / 1100, 0.5, 1)
end
ajustar()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)

-- As teclas 1 a 5 são nossas: a mochila do Roblox sai da tela, e a vida padrão também.
task.spawn(function()
	for _, tipo in { Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health, Enum.CoreGuiType.PlayerList } do
		pcall(function()
			game:GetService("StarterGui"):SetCoreGuiEnabled(tipo, false)
		end)
	end
end)

-- Vida do Koda, no topo.
local topo = Instance.new("Frame")
topo.AnchorPoint = Vector2.new(0.5, 0)
topo.Position = UDim2.new(0.5, 0, 0, 58)
topo.Size = UDim2.new(0.36, 0, 0, 44)
topo.BackgroundTransparency = 1
topo.Visible = false
topo.Parent = tela
local nomeDoChefe = texto(topo, "Koda, o Guardião das Brumas", 18)
nomeDoChefe.Size = UDim2.new(1, 0, 0, 22)
local barraKoda, textoKoda = barra(topo, 24, 18, Color3.fromRGB(95, 200, 195))

type Botao = { sombra: Frame, tempo: TextLabel, nome: TextLabel, custo: TextLabel, fundo: TextButton, borda: UIStroke, faixa: Frame, tecla: TextLabel }
local botoes: { Botao } = {}
-- Espaço que está debaixo do mouse; 0 é nenhum.
local sobre = 0
local CLARO, DOURADO = Color3.fromRGB(240, 230, 210), Color3.fromRGB(240, 196, 104)

for i in Config.Teclas do
	local botao = Instance.new("TextButton")
	botao.Position = UDim2.fromOffset((i - 1) * (PLACA + VAO), 0)
	botao.Size = UDim2.fromOffset(PLACA, 58)
	botao.BackgroundColor3 = Color3.fromRGB(18, 15, 22)
	botao.BackgroundTransparency = 0.15
	botao.BorderSizePixel = 0
	botao.Text = ""
	botao.AutoButtonColor = false
	botao.ClipsDescendants = true
	botao.Parent = painel
	arredondar(botao, 7)
	local borda = Instance.new("UIStroke")
	borda.Color = if i == 5 then DOURADO else CLARO
	borda.Thickness = 1.5
	borda.Transparency = 0.6
	borda.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	borda.Parent = botao
	local faixa = Instance.new("Frame")
	faixa.AnchorPoint = Vector2.new(0, 1)
	faixa.Position = UDim2.fromScale(0, 1)
	faixa.Size = UDim2.new(1, 0, 0, 4)
	faixa.BorderSizePixel = 0
	faixa.ZIndex = 6
	faixa.Parent = botao
	local tecla = texto(botao, tostring(i), 27)
	tecla.Font = Enum.Font.GothamBlack
	tecla.TextColor3 = if i == 5 then DOURADO else CLARO
	tecla.TextStrokeTransparency = 1
	tecla.Position = UDim2.fromOffset(6, 2)
	tecla.Size = UDim2.fromOffset(26, 50)
	local nome = texto(botao, "", 14)
	nome.TextStrokeTransparency = 1
	nome.TextColor3 = CLARO
	nome.TextXAlignment = Enum.TextXAlignment.Left
	nome.Position = UDim2.fromOffset(36, 5)
	nome.Size = UDim2.new(1, -42, 0, 32)
	nome.TextWrapped = true
	nome.TextScaled = true
	local limiteDoNome = Instance.new("UITextSizeConstraint")
	limiteDoNome.MaxTextSize = 14
	limiteDoNome.Parent = nome
	local custo = texto(botao, "", 11)
	custo.TextStrokeTransparency = 1
	custo.TextXAlignment = Enum.TextXAlignment.Left
	custo.Position = UDim2.fromOffset(36, 37)
	custo.Size = UDim2.new(1, -42, 0, 14)
	custo.TextColor3 = Color3.fromRGB(140, 184, 255)
	local sombra = Instance.new("Frame")
	sombra.AnchorPoint = Vector2.new(1, 0)
	sombra.Position = UDim2.fromScale(1, 0)
	sombra.Size = UDim2.fromScale(0, 1)
	sombra.BackgroundColor3 = Color3.new(0, 0, 0)
	sombra.BackgroundTransparency = 0.28
	sombra.BorderSizePixel = 0
	sombra.ZIndex = 5
	sombra.Parent = botao
	local tempo = texto(botao, "", 28)
	tempo.Size = UDim2.fromScale(1, 1)
	tempo.ZIndex = 7
	botoes[i] = { sombra = sombra, tempo = tempo, nome = nome, custo = custo, fundo = botao, borda = borda, faixa = faixa, tecla = tecla }
	botao.MouseEnter:Connect(function()
		sobre = i
	end)
	botao.MouseLeave:Connect(function()
		if sobre == i then
			sobre = 0
		end
	end)
	botao.InputBegan:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.Touch or entrada.UserInputType == Enum.UserInputType.MouseButton1 then
			apertar(i)
		end
	end)
	botao.InputEnded:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.Touch or entrada.UserInputType == Enum.UserInputType.MouseButton1 then
			soltar(i)
		end
	end)
end

local abrirLivro = Instance.new("TextButton")
abrirLivro.Position = UDim2.new(0, 0, 0, -34)
abrirLivro.Size = UDim2.fromOffset(158, 26)
abrirLivro.BackgroundColor3 = Color3.fromRGB(18, 15, 22)
abrirLivro.BackgroundTransparency = 0.3
abrirLivro.BorderSizePixel = 0
abrirLivro.Font = Enum.Font.GothamBold
abrirLivro.TextColor3 = CLARO
abrirLivro.TextSize = 13
abrirLivro.Text = "B   Livro de Magias"
abrirLivro.Parent = painel
arredondar(abrirLivro, 6)
abrirLivro.Activated:Connect(function()
	Livro.alternar()
end)
-- A magia do jogador: só informa, não é botão. Fica vazia até o Despertar.
local nomeDaMagia = texto(painel, "", 13)
nomeDaMagia.Position = UDim2.new(0, 170, 0, -34)
nomeDaMagia.Size = UDim2.fromOffset(200, 26)
nomeDaMagia.TextXAlignment = Enum.TextXAlignment.Left

local function mostrarKit()
	cancelar()
	local magia = minhaMagia()
	if magia then
		nomeDaMagia.Text = "Magia: " .. Textos.Paginas[magia].nome
		nomeDaMagia.TextColor3 = Config.CorDoElemento[magia]
	end
	for i, id in kit() do
		local habilidade = Config.Habilidades[id]
		local botao = botoes[i]
		if habilidade and botao then
			botao.nome.Text = habilidade.nome
			botao.custo.Text = "Mana " .. habilidade.mana
			botao.faixa.BackgroundColor3 = habilidade.cor
		end
	end
end
jogador:GetAttributeChangedSignal("Kit"):Connect(mostrarKit)
jogador:GetAttributeChangedSignal("Magia"):Connect(mostrarKit)
mostrarKit()


barraVida.Size=UDim2.fromScale(.72,1) textoVida.Text="+20   72 / 100" barraMana.Size=UDim2.fromScale(.55,1) textoMana.Text="55 / 100" perdaVida.Size=UDim2.fromScale(.8,1) barraEscudo.Size=UDim2.new(.3,0,0,5)
botoes[2].sombra.Size=UDim2.fromScale(.6,1) botoes[2].tempo.Text="4" botoes[1].borda.Transparency=0
