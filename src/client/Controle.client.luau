--!strict
-- Teclas, mira e tela do jogador.

local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("Config"))
local Chao = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("Chao"))
local Efeitos = require(script.Parent:WaitForChild("Efeitos"))
local Varinha = require(script.Parent:WaitForChild("Varinha"))
local Movimento = require(script.Parent:WaitForChild("Movimento"))
local Livro = require(script.Parent:WaitForChild("Livro"))
local Mapa = require(script.Parent:WaitForChild("Mapa"))
local Mochila = require(script.Parent:WaitForChild("Mochila"))
local AnimarBichos = require(script.Parent:WaitForChild("AnimarBichos"))
local Textos = require(ReplicatedStorage:WaitForChild("Hazama"):WaitForChild("TextosDoLivro"))
local EfeitosFogo = require(script.Parent:WaitForChild("EfeitosFogo"))
local Poses = require(script.Parent:WaitForChild("Poses"))
require(script.Parent:WaitForChild("EfeitosTrovao"))
require(script.Parent:WaitForChild("EfeitosRaio"))
require(script.Parent:WaitForChild("EfeitosEletricos"))
require(script.Parent:WaitForChild("EfeitosGelo"))
require(script.Parent:WaitForChild("EfeitosChefes"))
require(script.Parent:WaitForChild("EfeitosTenryu"))
require(script.Parent:WaitForChild("EfeitosBichos"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local function remoto(nome: string): RemoteEvent
	return Remotes:WaitForChild(nome) :: RemoteEvent
end
local Conjurar, Recarga, NumeroDeDano = remoto("Conjurar"), remoto("Recarga"), remoto("NumeroDeDano")
local Aviso, Efeito = remoto("Aviso"), remoto("Efeito")

local jogador = Players.LocalPlayer
local chefes: { Model } = { workspace:WaitForChild("Koda") :: Model, workspace:WaitForChild("Iron") :: Model, workspace:WaitForChild("Kira") :: Model, workspace:WaitForChild("Tenryu") :: Model }
local ESCURO = Color3.fromRGB(24, 20, 30)

------------------------------------------------------------ mira
-- No PC a mira fica no centro da tela e a câmera olha por cima do ombro.
-- Segurar Alt solta o cursor para clicar na tela.
local GRUDE = 3.2 -- graus de ajuda da mira; 0 desliga

local cursorSolto = false
local alvoNaMira: Model? = nil

local function noPC(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
end

local function minhaRaiz(): BasePart?
	local personagem = jogador.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")
	return if raiz and raiz:IsA("BasePart") then raiz else nil
end

local function vivo(): boolean
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	return humanoide ~= nil and humanoide.Health > 0
end

local function filtroDaMira(): RaycastParams
	local ignorar: { Instance } = {}
	for _, outro in Players:GetPlayers() do
		if outro.Character then
			table.insert(ignorar, outro.Character)
		end
	end
	-- Os tiros dos jogadores atravessam a Muralha Glacial.
	local muralhas = workspace:FindFirstChild("Muralhas")
	if muralhas then
		table.insert(ignorar, muralhas)
	end
	local filtro = RaycastParams.new()
	filtro.FilterType = Enum.RaycastFilterType.Exclude
	filtro.FilterDescendantsInstances = ignorar
	return filtro
end

local function raioDaMira(): (Vector3, Vector3)
	local camera = workspace.CurrentCamera
	local direcao = camera.CFrame.LookVector
	local origem = camera.CFrame.Position
	-- Começa na altura do personagem, para não mirar em algo atrás dele.
	local raiz = minhaRaiz()
	if raiz then
		origem += direcao * math.max(0, (raiz.Position - origem):Dot(direcao) + 1)
	end
	return origem, direcao
end

-- Inimigo mais perto do centro da mira, se estiver dentro da ajuda.
local ultimasPosicoes: { [Model]: { onde: Vector3, quando: number, velocidade: Vector3 } } = {}
local function inimigos(): { Model }
	local lista: { Model } = {}
	for _, chefe in chefes do
		if chefe:GetAttribute("Vulneravel") then
			table.insert(lista, chefe)
		end
	end
	for _, nome in { "CampoDeTreino", "Reflexos", "Bichos" } do
		local campo = workspace:FindFirstChild(nome)
		if not campo then
			continue
		end
		for _, filho in campo:GetChildren() do
			if filho:IsA("Model") and (nome ~= "Bichos" or filho:GetAttribute("Vulneravel")) then
				table.insert(lista, filho)
			end
		end
	end
	return lista
end

local function acharAlvo(alcance: number): Model?
	local origem, direcao = raioDaMira()
	local melhor: Model?, menor = nil :: Model?, math.huge
	for _, modelo in inimigos() do
		local caminho = modelo:GetPivot().Position - origem
		local distancia = caminho.Magnitude
		if distancia > 1 and distancia < alcance then
			local tamanho = if modelo:GetAttribute("Chefe") then 4.5 * ((modelo:GetAttribute("Escala") :: number?) or 1) elseif modelo:GetAttribute("Bicho") then 2.6 else 1.6
			local angulo = math.deg(caminho.Unit:Angle(direcao)) - math.deg(math.atan(tamanho / distancia))
			if angulo < GRUDE and angulo < menor then
				local parede = workspace:Raycast(origem, caminho, filtroDaMira())
				if not parede or parede.Instance:IsDescendantOf(modelo) then
					melhor, menor = modelo, angulo
				end
			end
		end
	end
	return melhor
end

-- Tiros que levam tempo para chegar e por isso miram à frente do alvo.
local VELOCIDADE_DO_TIRO: { [string]: number } = {
	Centelha = Config.Centelha.velocidade,
	BolaDeFogo = Config.BolaDeFogo.velocidade,
	LancasEletricas = Config.Trovao.lancas.velocidade,
	LascaDeGelo = Config.Gelo.lasca.velocidade,
	EstacaDeGelo = Config.Gelo.estaca.velocidade,
}

-- Para onde a habilidade vai. Tiros compensam o movimento do alvo.
local function mirar(id: string): Vector3
	local habilidade = Config.Habilidades[id]
	local origem, direcao = raioDaMira()
	if habilidade.modo ~= "area" then
		local alvo = acharAlvo(habilidade.alcance + 15)
		if alvo then
			local onde = alvo:GetPivot().Position
			local dados = ultimasPosicoes[alvo]
			local velocidade = VELOCIDADE_DO_TIRO[id]
			if dados and velocidade then
				onde += dados.velocidade * math.min(0.6, (onde - origem).Magnitude / velocidade)
			end
			return onde
		end
	end
	local achado = workspace:Raycast(origem, direcao * 400, filtroDaMira())
	local ponto = if achado then achado.Position else origem + direcao * 400
	if habilidade.modo == "area" then
		-- Áreas caem sempre no chão, dentro do alcance.
		local raiz = minhaRaiz()
		if raiz then
			local rumo = (ponto - raiz.Position) * Vector3.new(1, 0, 1)
			local limite = habilidade.alcance - 6
			if rumo.Magnitude > limite then
				rumo = rumo.Unit * limite
			end
			return Chao.em(raiz.Position + rumo, 14) or raiz.Position + rumo
		end
	end
	return ponto
end

local function pedir(id: string, carga: number?, giro: number?)
	-- Os avanços de Trovão vão para onde o mago anda, não para a mira.
	local virar = if id == "PassoDoTrovao" or id == "PassosRelampago" then Movimento.giro() else giro or 0
	Conjurar:FireServer(id, mirar(id), carga or 0, virar)
end

-- Vem do servidor pouco depois da entrada. Até lá, o jogador não tem kit nem tiro.
local function minhaMagia(): string?
	return jogador:GetAttribute("Magia") :: string?
end

local function kit(): { string }
	if not minhaMagia() then
		return {}
	end
	local _, lista = Config.lerKit(jogador)
	return lista
end

local function basico(): string?
	local magia = minhaMagia()
	return if magia then Config.Magias[magia].basico else nil
end

local recargas: { [string]: { fim: number, total: number } } = {}
local avisar: (string, number?) -> ()

-- Estas habilidades fazem outra coisa no segundo toque.
local SEGUNDO: { [string]: { ativo: string, dica: string } } = {
	BolaDeFogo = { ativo = "BolaNoAr", dica = "Explodir" },
	FioCondutor = { ativo = "FioAberto", dica = "Ligar o fio" },
	AsasDeBrasa = { ativo = "AsasAtivas", dica = "Mergulhar" },
	EscudoDaFenix = { ativo = "FenixAtiva", dica = "Explodir" },
	PassosRelampago = { ativo = "Passos", dica = "Avançar" },
	LancasEletricas = { ativo = "Lancas", dica = "Arremessar" },
	CoroaDeInverno = { ativo = "CoroaAtiva", dica = "Disparar" },
}
local function noSegundo(id: string): boolean
	local personagem = jogador.Character
	local segundo = SEGUNDO[id]
	if not segundo or not personagem then
		return false
	end
	local valor = personagem:GetAttribute(segundo.ativo)
	return valor ~= nil and valor ~= false
end

-- "Arremessar 3": o número é quantos usos ainda faltam.
local function dicaDoSegundo(id: string): string
	local personagem = jogador.Character
	local valor = personagem and personagem:GetAttribute(SEGUNDO[id].ativo)
	return if typeof(valor) == "number" then SEGUNDO[id].dica .. " " .. valor else SEGUNDO[id].dica
end

local function puxandoSol(): boolean
	local personagem = jogador.Character
	return personagem ~= nil and personagem:GetAttribute("PuxandoSol") == true
end

local function pronta(id: string): boolean
	if noSegundo(id) then
		return true
	end
	local recarga = recargas[id]
	local mana = (jogador:GetAttribute("Mana") :: number?) or 0
	return (not recarga or os.clock() >= recarga.fim) and mana >= Config.Habilidades[id].mana
end

-- Habilidade que está sendo segurada: mira de área ou carga.
local segurando: { id: string, desde: number, cheia: boolean, espaco: number }? = nil
-- Paredes: a prévia é um retângulo que gira com o botão direito.
local PAREDES: { [string]: Vector3 } = {
	MuroDeChamas = Config.MuroDeChamas.tamanho,
	MuralhaGlacial = Config.Gelo.muralha.tamanho,
}
local giroDoMuro = 0
local girando = false

local function cancelar()
	segurando = nil
	EfeitosFogo.segurar(jogador, nil)
	Efeitos.esconderPrevia()
end

local function apertar(i: number)
	local id = kit()[i]
	if Livro.aberto() or Mapa.aberto() or Mochila.aberto() or not id or not vivo() or puxandoSol() then
		return
	end
	if not pronta(id) then
		avisar(if recargas[id] and os.clock() < recargas[id].fim then "Ainda recarregando" else "Mana insuficiente", 0.8)
		return
	end
	if Config.Habilidades[id].modo == "direto" or noSegundo(id) then
		pedir(id)
	else
		cancelar()
		segurando = { id = id, desde = os.clock(), cheia = false, espaco = i }
	end
end

local function soltar(i: number)
	local atual = segurando
	if atual and atual.espaco == i then
		local carga = if Config.Habilidades[atual.id].modo == "carga" then math.min(1, (os.clock() - atual.desde) / Config.BolaDeFogo.tempoDeCarga) else 0
		pedir(atual.id, if carga < 0.2 then 0 else carga, giroDoMuro)
		cancelar()
	end
end

------------------------------------------------------------ tela
local tela = Instance.new("ScreenGui")
tela.Name = "Hazama"
tela.ResetOnSpawn = false
tela.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
tela.Parent = jogador:WaitForChild("PlayerGui")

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
barraEscudo.Parent = (barraVida.Parent :: any)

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
	Mapa.fechar()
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

-- A explicação só aparece com o mouse em cima da habilidade.
local balao = Instance.new("Frame")
balao.AnchorPoint = Vector2.new(0.5, 1)
balao.Size = UDim2.fromOffset(300, 0)
balao.AutomaticSize = Enum.AutomaticSize.Y
balao.BackgroundColor3 = ESCURO
balao.BackgroundTransparency = 0.08
balao.BorderSizePixel = 0
balao.Visible = false
balao.ZIndex = 20
balao.Parent = painel
arredondar(balao, 12)
local folga = Instance.new("UIPadding")
folga.PaddingTop, folga.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
folga.PaddingLeft, folga.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
folga.Parent = balao
local pilha = Instance.new("UIListLayout")
pilha.Padding = UDim.new(0, 6)
pilha.SortOrder = Enum.SortOrder.LayoutOrder
pilha.Parent = balao
local function linhaDoBalao(ordem: number, tamanho: number, cor: Color3): TextLabel
	local l = texto(balao, "", tamanho)
	l.LayoutOrder = ordem
	l.Size = UDim2.new(1, 0, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = cor
	l.TextStrokeTransparency = 1
	l.ZIndex = 21
	return l
end
local balaoNome = linhaDoBalao(1, 16, Color3.fromRGB(255, 220, 150))
local balaoTexto = linhaDoBalao(2, 14, Color3.fromRGB(240, 234, 226))
balaoTexto.Font = Enum.Font.GothamMedium
local balaoDados = linhaDoBalao(3, 13, Color3.fromRGB(150, 195, 255))

-- Comandos: aparecem no começo e somem. Depois ficam no livro.
local dicas = texto(painel, "Shift: correr   Q: esquiva   Espaço 2x: pulo duplo   Alt: solta o mouse", 13)
dicas.Font = Enum.Font.GothamMedium
dicas.Position = UDim2.new(0, 0, 0, -58)
dicas.Size = UDim2.new(1, 0, 0, 20)
task.delay(15, function()
	TweenService:Create(dicas, TweenInfo.new(1), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
end)

Livro.iniciar(tela, function(mensagem, tempo)
	avisar(mensagem, tempo)
end)
Mapa.iniciar(tela)
Mochila.iniciar(tela)
AnimarBichos.iniciar()

-- Mira: um ponto e quatro traços que abrem ao atirar.
local mira = Instance.new("Frame")
mira.AnchorPoint = Vector2.new(0.5, 0.5)
mira.Position = UDim2.fromScale(0.5, 0.5)
mira.Size = UDim2.fromOffset(4, 4)
mira.BorderSizePixel = 0
mira.BackgroundColor3 = Color3.new(1, 1, 1)
mira.Parent = tela
arredondar(mira, 2)
local tracos: { Frame } = {}
local acerto: { Frame } = {}
for i = 1, 4 do
	local traco = Instance.new("Frame")
	traco.AnchorPoint = Vector2.new(0.5, 0.5)
	traco.Size = if i % 2 == 0 then UDim2.fromOffset(9, 2) else UDim2.fromOffset(2, 9)
	traco.BorderSizePixel = 0
	traco.BackgroundColor3 = Color3.new(1, 1, 1)
	traco.Parent = mira
	tracos[i] = traco
	-- O X que aparece quando você acerta.
	local x = Instance.new("Frame")
	x.AnchorPoint = Vector2.new(0.5, 0.5)
	x.Size = UDim2.fromOffset(11, 2)
	x.Rotation = if i % 2 == 0 then 45 else -45
	x.Position = UDim2.new(0.5, if i <= 2 then 11 else -11, 0.5, if i == 2 or i == 3 then 11 else -11)
	x.BorderSizePixel = 0
	x.BackgroundColor3 = Color3.fromRGB(255, 220, 120)
	x.BackgroundTransparency = 1
	x.Parent = mira
	acerto[i] = x
end
local abertura = 0
-- Barrinha embaixo da mira: enche quando a esquiva volta.
local folego = Instance.new("Frame")
folego.AnchorPoint = Vector2.new(0.5, 0)
folego.Position = UDim2.new(0.5, 0, 0.5, 40)
folego.Size = UDim2.fromOffset(40, 3)
folego.BackgroundColor3 = Color3.fromRGB(225, 235, 245)
folego.BorderSizePixel = 0
folego.Visible = false
folego.Parent = tela
tela.IgnoreGuiInset = true

local cargaNaTela = Instance.new("Frame")
cargaNaTela.AnchorPoint = Vector2.new(0.5, 0)
cargaNaTela.Position = UDim2.new(0.5, 0, 0.5, 28)
cargaNaTela.Size = UDim2.fromOffset(90, 6)
cargaNaTela.BackgroundColor3 = ESCURO
cargaNaTela.BackgroundTransparency = 0.3
cargaNaTela.BorderSizePixel = 0
cargaNaTela.Visible = false
cargaNaTela.Parent = tela
arredondar(cargaNaTela, 3)
local cargaCheia = Instance.new("Frame")
cargaCheia.Size = UDim2.fromScale(0, 1)
cargaCheia.BackgroundColor3 = Color3.fromRGB(255, 170, 70)
cargaCheia.BorderSizePixel = 0
cargaCheia.Parent = cargaNaTela
arredondar(cargaCheia, 3)

local combo = texto(tela, "", 34)
combo.AnchorPoint = Vector2.new(1, 0.5)
combo.Position = UDim2.new(1, -24, 0.42, 0)
combo.Size = UDim2.fromOffset(260, 80)
combo.TextXAlignment = Enum.TextXAlignment.Right
combo.TextColor3 = Color3.fromRGB(255, 200, 90)

local aviso = texto(tela, "", 24)
aviso.ZIndex = 40
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Position = UDim2.new(0.5, 0, 0, 138)
aviso.Size = UDim2.new(0.8, 0, 0, 34)

local dano = Instance.new("Frame")
dano.Size = UDim2.fromScale(1, 1)
dano.BackgroundColor3 = Color3.fromRGB(190, 20, 20)
dano.BackgroundTransparency = 1
dano.BorderSizePixel = 0
dano.ZIndex = 0
dano.Parent = tela

------------------------------------------------------------ entrada
local atirando = false
UserInputService.InputBegan:Connect(function(entrada, jaUsada)
	if entrada.KeyCode == Enum.KeyCode.LeftAlt then
		cursorSolto = true
	end
	if jaUsada then
		return
	end
	if entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.KeyCode == Enum.KeyCode.ButtonR2 then
		atirando = true
	elseif entrada.UserInputType == Enum.UserInputType.MouseButton2 then
		girando = true
	elseif entrada.KeyCode == Enum.KeyCode.Q then
		-- Q cancela o que estiver preparado; sem nada preparado, esquiva.
		if segurando then
			cancelar()
		else
			Movimento.esquivar()
		end
	elseif entrada.KeyCode == Enum.KeyCode.ButtonB then
		Movimento.esquivar()
	elseif entrada.KeyCode == Enum.KeyCode.LeftShift or entrada.KeyCode == Enum.KeyCode.ButtonL3 then
		Movimento.correr(true)
	elseif entrada.KeyCode == Config.TeclaDoLivro then
		cancelar()
		atirando = false
		Mapa.fechar()
		Mochila.fechar()
		Livro.alternar()
	elseif entrada.KeyCode == Config.TeclaDoMapa and not Livro.aberto() then
		cancelar()
		atirando = false
		Mochila.fechar()
		Mapa.alternar()
	elseif entrada.KeyCode == Config.TeclaDaMochila and not Livro.aberto() then
		cancelar()
		atirando = false
		Mapa.fechar()
		Mochila.alternar()
	else
		local i = table.find(Config.Teclas, entrada.KeyCode)
		if i then
			apertar(i)
		end
	end
end)
UserInputService.InputEnded:Connect(function(entrada)
	if entrada.KeyCode == Enum.KeyCode.LeftAlt then
		cursorSolto = false
	elseif entrada.KeyCode == Enum.KeyCode.LeftShift or entrada.KeyCode == Enum.KeyCode.ButtonL3 then
		Movimento.correr(false)
	elseif entrada.UserInputType == Enum.UserInputType.MouseButton1 or entrada.KeyCode == Enum.KeyCode.ButtonR2 then
		atirando = false
	elseif entrada.UserInputType == Enum.UserInputType.MouseButton2 or entrada.UserInputType == Enum.UserInputType.Touch then
		girando = false
	else
		local i = table.find(Config.Teclas, entrada.KeyCode)
		if i then
			soltar(i)
		end
	end
end)
UserInputService.WindowFocusReleased:Connect(function()
	atirando = false
	girando = false
	cursorSolto = false
	Movimento.correr(false)
	cancelar()
end)

-- Câmera por cima do ombro e corpo virado para a mira.
RunService:BindToRenderStep("MiraHazama", Enum.RenderPriority.Camera.Value - 1, function()
	local travar = noPC() and vivo() and not cursorSolto and not Livro.aberto() and not Mapa.aberto() and not Mochila.aberto() and not GuiService.MenuIsOpen
	UserInputService.MouseBehavior = if travar then Enum.MouseBehavior.LockCenter else Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = not travar
	mira.Visible = vivo() and not Livro.aberto() and not Mapa.aberto() and not Mochila.aberto()
	painel.Visible = not Livro.aberto() and not Mapa.aberto() and not Mochila.aberto()
	estado.Visible = not Livro.aberto()
	Mapa.mostrar(not Livro.aberto())
	Mochila.mostrar(not Livro.aberto() and not Mapa.aberto())
	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	local raiz = minhaRaiz()
	if not humanoide or not raiz then
		return
	end
	humanoide.CameraOffset = humanoide.CameraOffset:Lerp(if travar then Vector3.new(2.6, 1, 0) else Vector3.zero, 0.2)
	-- No celular, o corpo só vira para a mira enquanto ataca.
	local virar = (travar or atirando or segurando ~= nil) and vivo()
	humanoide.AutoRotate = not virar
	if virar then
		local olhar = workspace.CurrentCamera.CFrame.LookVector * Vector3.new(1, 0, 1)
		if olhar.Magnitude > 0.05 then
			raiz.CFrame = CFrame.lookAlong(raiz.Position, olhar)
		end
	end
end)

-- Destaca quem está na mira e mede a velocidade dos alvos.
local destaque = Instance.new("Highlight")
destaque.FillTransparency = 1
destaque.OutlineColor = Color3.fromRGB(255, 110, 80)
destaque.DepthMode = Enum.HighlightDepthMode.Occluded
destaque.Enabled = false
destaque.Parent = tela

RunService.RenderStepped:Connect(function(dt)
	local agora = os.clock()
	for _, modelo in inimigos() do
		local onde = modelo:GetPivot().Position
		local antes = ultimasPosicoes[modelo]
		if not antes then
			ultimasPosicoes[modelo] = { onde = onde, quando = agora, velocidade = Vector3.zero }
		elseif agora - antes.quando > 0.08 then
			local v = (onde - antes.onde) / (agora - antes.quando) * Vector3.new(1, 0, 1)
			antes.velocidade = antes.velocidade:Lerp(if v.Magnitude > 160 then Vector3.zero else v, 0.5)
			antes.onde, antes.quando = onde, agora
		end
	end
	alvoNaMira = acharAlvo(Config.Habilidades.BolaDeFogo.alcance)
	-- Nos chefes, enormes, o contorno atrapalharia; basta a mira mudar de cor.
	destaque.Enabled = alvoNaMira ~= nil and not alvoNaMira:GetAttribute("Chefe")
	destaque.Adornee = if alvoNaMira then AnimarBichos.corpo(alvoNaMira) or alvoNaMira else nil
	local corDaMira = if alvoNaMira then Color3.fromRGB(255, 95, 70) else Color3.new(1, 1, 1)
	mira.BackgroundColor3 = corDaMira
	local falta = Movimento.recargaDaEsquiva()
	folego.Visible = falta > 0
	folego.Size = UDim2.fromOffset(40 * (1 - falta / Config.Movimento.esquiva.recarga), 3)
	abertura = math.max(0, abertura - dt * 60)
	local r = 10 + abertura
	for i, traco in tracos do
		traco.BackgroundColor3 = corDaMira
		traco.Position = UDim2.new(0.5, if i == 2 then r elseif i == 4 then -r else 0, 0.5, if i == 1 then -r elseif i == 3 then r else 0)
	end

	local atual = segurando
	cargaNaTela.Visible = false
	if atual then
		local habilidade = Config.Habilidades[atual.id]
		if not vivo() then
			cancelar()
		elseif habilidade.modo == "area" then
			local ponto = mirar(atual.id)
			local raiz = minhaRaiz()
			local frente = if raiz then (ponto - raiz.Position) * Vector3.new(1, 0, 1) else Vector3.zAxis
			local olhar = if frente.Magnitude > 0.5 then frente.Unit else Vector3.zAxis
			-- Segurar o botão direito gira a parede.
			local muro = PAREDES[atual.id]
			if muro and girando then
				giroDoMuro = (giroDoMuro + math.rad(Config.MuroDeChamas.giroPorSegundo) * dt) % (2 * math.pi)
			end
			Efeitos.mostrarPrevia(CFrame.lookAlong(ponto, olhar) * CFrame.Angles(0, if muro then giroDoMuro else 0, 0), habilidade.raio or 10, muro, pronta(atual.id))
		else
			local carga = math.min(1, (agora - atual.desde) / Config.BolaDeFogo.tempoDeCarga)
			cargaNaTela.Visible = carga > 0.15
			cargaCheia.Size = UDim2.fromScale(carga, 1)
			cargaCheia.BackgroundColor3 = if carga >= 1 then Color3.fromRGB(255, 240, 180) else Color3.fromRGB(255, 170, 70)
			if atual.id == "BolaDeFogo" and carga > 0.06 then
				EfeitosFogo.segurar(jogador, carga)
				if jogador.Character then
					Poses.manter(jogador.Character, "Carregar", agora - atual.desde)
				end
			end
			if carga > 0.15 and math.random() < dt * 45 then
				Efeitos.carregando(jogador, carga)
			end
			if carga >= 1 and not atual.cheia then
				atual.cheia = true
				Efeitos.cargaCheia(jogador)
			end
		end
	end
end)

-- No celular, a Centelha tem um botão próprio.
if UserInputService.TouchEnabled then
	local fogo = Instance.new("TextButton")
	fogo.AnchorPoint = Vector2.new(1, 1)
	fogo.Position = UDim2.new(1, -130, 1, -110)
	fogo.Size = UDim2.fromOffset(74, 74)
	fogo.BackgroundColor3 = Color3.fromRGB(190, 90, 40)
	fogo.BackgroundTransparency = 0.2
	fogo.Text = "Atirar"
	fogo.TextColor3 = Color3.new(1, 1, 1)
	fogo.Font = Enum.Font.GothamBold
	fogo.TextSize = 13
	fogo.Parent = tela
	arredondar(fogo, 37)
	local rolar = fogo:Clone()
	rolar.Position = UDim2.new(1, -212, 1, -70)
	rolar.Size = UDim2.fromOffset(60, 60)
	rolar.BackgroundColor3 = Color3.fromRGB(70, 90, 120)
	rolar.Text = "Esquiva"
	rolar.Parent = tela
	rolar.Activated:Connect(Movimento.esquivar)
	-- Faz o papel do botão direito: só aparece com uma parede na mão.
	local girar = rolar:Clone()
	girar.Position = UDim2.new(1, -212, 1, -140)
	girar.Text = "Girar"
	girar.Visible = false
	girar.Parent = tela
	girar.InputBegan:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.Touch then
			girando = true
		end
	end)
	RunService.RenderStepped:Connect(function()
		local atual = segurando
		girar.Visible = atual ~= nil and PAREDES[atual.id] ~= nil
	end)
	fogo.InputBegan:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.Touch then
			atirando = true
		end
	end)
	fogo.InputEnded:Connect(function(entrada)
		if entrada.UserInputType == Enum.UserInputType.Touch then
			atirando = false
		end
	end)
end

task.spawn(function()
	while true do
		local id = basico()
		if id and atirando and not Livro.aberto() and not Mapa.aberto() and not Mochila.aberto() and not segurando and vivo() and not puxandoSol() then
			pedir(id)
			abertura = math.min(12, abertura + 5)
			task.wait(Config.Habilidades[id].recarga)
		else
			RunService.Heartbeat:Wait()
		end
	end
end)

------------------------------------------------------------ eventos
Efeito.OnClientEvent:Connect(Efeitos.tocar)
Efeitos.registrar("Esquiva", Movimento.esquivaDeOutro)
Movimento.iniciar()
Varinha.iniciar()

Recarga.OnClientEvent:Connect(function(id: string, segundos: number)
	recargas[id] = { fim = os.clock() + segundos, total = segundos }
end)

local avisoAtual = 0
function avisar(mensagem: string, tempo: number?)
	avisoAtual += 1
	local meu = avisoAtual
	aviso.Text = mensagem
	task.delay(tempo or 1.5, function()
		if meu == avisoAtual then
			aviso.Text = ""
		end
	end)
end
Aviso.OnClientEvent:Connect(function(mensagem: string, tempo: number?)
	avisar(mensagem, tempo)
end)

NumeroDeDano.OnClientEvent:Connect(function(onde: Vector3, quanto: number, cor: Color3, autor: Player?)
	if autor == jogador then
		for _, x in acerto do
			x.BackgroundTransparency = 0
			TweenService:Create(x, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		end
	end
	local ponto = Instance.new("Attachment")
	ponto.Parent = workspace.Terrain
	ponto.WorldPosition = onde + Vector3.new(math.random(-20, 20) / 10, 3.5 + math.random(0, 15) / 10, math.random(-20, 20) / 10)
	local placa = Instance.new("BillboardGui")
	placa.Size = UDim2.fromOffset(140, 50)
	placa.AlwaysOnTop = true
	placa.Adornee = ponto
	placa.Parent = ponto
	local numero = texto(placa, tostring(math.max(1, math.round(quanto))), if quanto >= 60 then 48 elseif quanto >= 16 then 30 else 20)
	numero.Size = UDim2.fromScale(1, 1)
	numero.TextColor3 = cor
	numero.TextStrokeTransparency = 0.3
	TweenService:Create(placa, TweenInfo.new(0.8), { StudsOffset = Vector3.new(0, 3.5, 0) }):Play()
	TweenService:Create(numero, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(ponto, 0.9)
end)

local vidaAntes = Config.VidaMaxima
RunService.RenderStepped:Connect(function()
	local agora = os.clock()
	local mana = (jogador:GetAttribute("Mana") :: number?) or 0
	local preso = segurando
	local espacoSegurado = if preso then preso.espaco else 0
	for i, id in kit() do
		local botao, recarga = botoes[i], recargas[id]
		local falta = if recarga then recarga.fim - agora else 0
		local segundo = noSegundo(id)
		botao.borda.Transparency = if espacoSegurado == i or segundo then 0 else 0.6
		botao.borda.Thickness = if espacoSegurado == i or segundo then 3 else 1.5
		botao.nome.Text = if segundo then dicaDoSegundo(id) else Config.Habilidades[id].nome
		if id == "InversaoDePolaridade" then
			-- Mostra qual é a vez: empurrar ou puxar.
			local eu = jogador.Character
			botao.nome.Text = "Polaridade: " .. string.lower((eu and (eu:GetAttribute("Polaridade") :: string?)) or "empurrar")
		end
		if segundo then
			falta = 0
		end
		botao.sombra.Size = UDim2.fromScale(if recarga and falta > 0 then math.clamp(falta / recarga.total, 0, 1) else 0, 1)
		botao.tempo.Text = if falta > 0 then string.format(if falta < 3 then "%.1f" else "%.0f", falta) else ""
		local semMana = mana < Config.Habilidades[id].mana and not segundo
		botao.nome.TextTransparency = if semMana or falta > 0 then 0.5 else 0
		botao.tecla.TextTransparency = if semMana or falta > 0 then 0.5 else 0
		botao.custo.TextColor3 = if semMana then Color3.fromRGB(255, 110, 100) else Color3.fromRGB(140, 184, 255)
	end
	local idSobre = if sobre > 0 then kit()[sobre] else nil
	balao.Visible = idSobre ~= nil and segurando == nil
	if idSobre and balao.Visible then
		local h = Config.Habilidades[idSobre]
		balao.Position = UDim2.fromOffset((sobre - 1) * (PLACA + VAO) + PLACA / 2, -42)
		balaoNome.Text = h.nome
		balaoTexto.Text = h.descricao
		balaoDados.Text = string.format("Mana %d   Recarga %s s", h.mana, (string.gsub(tostring(h.recarga), "%.", ",")))
	end
	barraMana.Size = UDim2.fromScale(mana / Config.ManaMaxima, 1)
	perdaMana.Size = perdaMana.Size:Lerp(barraMana.Size, 0.06)
	textoMana.Text = string.format("%d / %d", math.floor(mana), Config.ManaMaxima)

	local personagem = jogador.Character
	local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
	if personagem and humanoide then
		local escudo = (personagem:GetAttribute("Escudo") :: number?) or 0
		barraVida.Size = UDim2.fromScale(math.clamp(humanoide.Health / humanoide.MaxHealth, 0, 1), 1)
		perdaVida.Size = perdaVida.Size:Lerp(barraVida.Size, 0.06)
		barraEscudo.Size = UDim2.new(math.clamp(escudo / humanoide.MaxHealth, 0, 1), 0, 0, 5)
		textoVida.Text = (if escudo > 0 then string.format("+%d   ", math.ceil(escudo)) else "") .. string.format("%d / %d", math.ceil(humanoide.Health), humanoide.MaxHealth)
		if humanoide.Health < vidaAntes - 2 then
			dano.BackgroundTransparency = 0.6
			TweenService:Create(dano, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
		end
		vidaAntes = humanoide.Health
	end

	local emLuta: Model? = nil
	for _, chefe in chefes do
		if chefe:GetAttribute("Lutando") then
			-- Com dois chefes lutando, mostra o mais perto.
			local raiz = minhaRaiz()
			if not emLuta or (raiz and (chefe:GetPivot().Position - raiz.Position).Magnitude < (emLuta:GetPivot().Position - raiz.Position).Magnitude) then
				emLuta = chefe
			end
		end
	end
	topo.Visible = emLuta ~= nil
	local vidaKoda = if emLuta then emLuta:FindFirstChildOfClass("Humanoid") else nil
	if emLuta then
		nomeDoChefe.Text = (emLuta:GetAttribute("Titulo") :: string?) or emLuta.Name
		local comArmadura = emLuta:GetAttribute("Armadura") ~= nil
		barraKoda.BackgroundColor3 = if comArmadura then Color3.fromRGB(235, 130, 60) elseif emLuta.Name == "Kira" then Color3.fromRGB(120, 176, 255) elseif emLuta.Name == "Tenryu" then Color3.fromRGB(226, 62, 40) else Color3.fromRGB(95, 200, 195)
	end
	if vidaKoda and topo.Visible then
		barraKoda.Size = UDim2.fromScale(math.clamp(vidaKoda.Health / vidaKoda.MaxHealth, 0, 1), 1)
		textoKoda.Text = string.format("%d / %d", math.ceil(vidaKoda.Health), vidaKoda.MaxHealth)
	end

	local acertos = (jogador:GetAttribute("Combo") :: number?) or 0
	local bonus = (jogador:GetAttribute("BonusDoCombo") :: number?) or 0
	combo.Text = if acertos < 2
		then ""
		elseif bonus > 0 then string.format("Combo x%d\n+%.0f%% de dano", acertos, bonus * 100)
		else string.format("Combo x%d", acertos)
end)

avisar("Koda à frente, Iron à direita, Kira à esquerda, Tenryū atrás de você. Aperte B para montar seu kit.", 8)

-- Todos os magos seguram a varinha com o braço erguido.
local function acompanhar(outro: Player)
	outro.CharacterAdded:Connect(Efeitos.empunhar)
	if outro.Character then
		task.spawn(Efeitos.empunhar, outro.Character)
	end
end
Players.PlayerAdded:Connect(acompanhar)
for _, outro in Players:GetPlayers() do
	acompanhar(outro)
end
