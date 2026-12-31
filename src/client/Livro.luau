--!strict
-- Livro de Magias: explica cada habilidade, monta o kit da magia do jogador e guarda os títulos da Maestria. Sem imagens: quem conduz
-- a leitura é o tamanho do texto e a cor de cada magia.
-- Três colunas: as magias, a lista de habilidades e a ficha da escolhida.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Hazama = ReplicatedStorage:WaitForChild("Hazama")
local Config = require(Hazama:WaitForChild("Config"))
local Textos = require(Hazama:WaitForChild("TextosDoLivro"))
local MontarKit = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("MontarKit") :: RemoteEvent
local UsarTitulo = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("UsarTitulo") :: RemoteEvent
local jogador = Players.LocalPlayer

local Livro = {}

local rgb = Color3.fromRGB
local NOITE = rgb(16, 13, 20)
local NOITE2 = rgb(26, 21, 32)
local NOITE3 = rgb(40, 33, 48)
local OSSO = rgb(238, 228, 208)
local OSSO2 = rgb(168, 156, 142)
local OURO = rgb(236, 190, 98)
local TITULO = Enum.Font.GrenzeGotisch
local CORPO = Enum.Font.GothamMedium
local FORTE = Enum.Font.GothamBold

local CORES: { [string]: Color3 } = {
	Fogo = rgb(255, 122, 44), Trovao = rgb(110, 200, 255), ["Água"] = rgb(70, 140, 235), Gelo = rgb(170, 225, 250), Vento = rgb(160, 225, 180),
	Sombra = rgb(140, 96, 200), Abismo = rgb(60, 170, 180), Vida = rgb(120, 205, 100), Ferro = rgb(178, 184, 196), Estelar = rgb(250, 220, 140), Tempo = rgb(226, 176, 92),
}

local LARGURA, ALTURA = 1120, 640
local X_LISTA, L_LISTA = 206, 330
local X_FICHA, L_FICHA = 574, 512

local fundo: Frame
local capa: Frame
local pagina: Frame
local avisar: (string, number?) -> () = function() end
local magiaAberta = "Fogo" -- id de Config.Magias, nome de uma magia futura ou "Maestria"
local escolhida: string? = nil

------------------------------------------------------------ peças
local function canto(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function contorno(o: GuiObject, cor: Color3, grossura: number, alfa: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = cor
	s.Thickness = grossura
	s.Transparency = alfa or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

local function quadro(pai: Instance, x: number, y: number, l: number, a: number, cor: Color3): Frame
	local f = Instance.new("Frame")
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(l, a)
	f.BackgroundColor3 = cor
	f.BorderSizePixel = 0
	f.Parent = pai
	return f
end

local function escrever(pai: Instance, conteudo: string, x: number, y: number, l: number, a: number, tamanho: number, cor: Color3, fonte: Enum.Font?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(l, a)
	t.Text = conteudo
	t.TextSize = tamanho
	t.TextColor3 = cor
	t.Font = fonte or CORPO
	t.TextWrapped = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Top
	t.Parent = pai
	return t
end

local function meio(t: TextLabel): TextLabel
	t.TextYAlignment = Enum.TextYAlignment.Center
	return t
end

local function centro(t: TextLabel): TextLabel
	t.TextXAlignment = Enum.TextXAlignment.Center
	return meio(t)
end

local function aDireita(t: TextLabel): TextLabel
	t.TextXAlignment = Enum.TextXAlignment.Right
	return meio(t)
end

local function botao(pai: Instance, x: number, y: number, l: number, a: number, cor: Color3, clicar: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(l, a)
	b.BackgroundColor3 = cor
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Text = ""
	b.Font = FORTE
	b.TextSize = 14
	b.Parent = pai
	b.MouseEnter:Connect(function()
		b.BackgroundColor3 = cor:Lerp(OSSO, 0.1)
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundColor3 = cor
	end)
	b.Activated:Connect(function()
		clicar()
	end)
	return b
end

local function virgula(n: number): string
	return (string.gsub(tostring(n), "%.", ","))
end

local desenhar: () -> ()

------------------------------------------------------------ kit
-- Coloca a habilidade no espaço. Se ela já estava em outro, os dois trocam.
local function equipar(id: string, espaco: number)
	local magia, atual = Config.lerKit(jogador)
	local kit = table.clone(atual)
	local suprema = Config.Habilidades[id].suprema == true
	if suprema and espaco ~= 5 then
		avisar("Supremas só entram no espaço 5", 2)
		return
	elseif not suprema and espaco == 5 then
		avisar("O espaço 5 é só para supremas", 2)
		return
	end
	local antes = table.find(kit, id)
	if antes then
		kit[antes] = kit[espaco]
	end
	kit[espaco] = id
	MontarKit:FireServer(magia, kit)
end

------------------------------------------------------------ colunas
local function colunaDasMagias()
	escrever(pagina, "Hazama", 28, 22, 170, 44, 40, OSSO, TITULO)
	escrever(pagina, "Livro de Magias", 30, 64, 170, 18, 13, OSSO2)
	local y = 104
	local function linha(id: string, nome: string, pronta: boolean)
		local marcada = magiaAberta == id
		local cor = CORES[id] or OURO
		local b = botao(pagina, 16, y, 172, 36, if marcada then NOITE3 else NOITE, function()
			magiaAberta = id
			escolhida = nil
			desenhar()
		end)
		canto(b, 6)
		local faixa = quadro(b, 0, 6, 4, 24, cor)
		faixa.BackgroundTransparency = if marcada then 0 elseif pronta then 0.3 else 0.75
		meio(escrever(b, nome, 16, 0, 150, 36, if marcada then 18 else 16, if marcada then OSSO elseif pronta then OSSO2:Lerp(OSSO, 0.5) else OSSO2:Lerp(NOITE, 0.35), if marcada then FORTE else CORPO))
		y += 40
	end
	for _, id in Config.OrdemDasMagias do
		linha(id, Textos.Paginas[id].nome, true)
	end
	escrever(pagina, "Em breve", 32, y + 8, 150, 16, 12, OSSO2:Lerp(NOITE, 0.25), FORTE)
	y += 30
	for _, f in Textos.Futuras do
		linha(f.nome, f.nome, false)
	end
	y += 6
	linha("Maestria", "Maestria", true)
	quadro(pagina, 196, 24, 1, ALTURA - 48, NOITE3)
end

local function linhaDaLista(y: number, a: number, nome: string, papel: string, cor: Color3, marcada: boolean, selo: string?, suprema: boolean, clicar: () -> ())
	local b = botao(pagina, X_LISTA, y, L_LISTA, a, if marcada then NOITE3 else NOITE2, clicar)
	canto(b, 6)
	if marcada then
		contorno(b, cor, 1.5)
	end
	quadro(b, 0, 0, 4, a, cor).BackgroundTransparency = if marcada then 0 else 0.35
	meio(escrever(b, nome, 18, 0, 216, a, 16, if marcada then OSSO else OSSO2:Lerp(OSSO, 0.6), if marcada then FORTE else CORPO))
	local p = aDireita(escrever(b, papel, 190, 0, if selo then 96 else 126, a, 12, if suprema then OURO else OSSO2))
	p.TextWrapped = false
	if selo then
		local s = quadro(b, L_LISTA - 34, (a - 24) / 2, 24, 24, if suprema then OURO else cor)
		canto(s, 5)
		centro(escrever(s, selo, 0, 0, 24, 24, 14, NOITE, Enum.Font.GothamBlack))
	end
end

local function paginaPronta(id: string)
	local magia, info = Config.Magias[id], Textos.Paginas[id]
	local atual, meuKit = Config.lerKit(jogador)
	local cor = CORES[id] or OURO
	local usando = atual == id
	escrever(pagina, info.nome, X_LISTA, 14, 320, 60, 56, cor, TITULO)
	escrever(pagina, info.passiva, X_LISTA, 76, L_LISTA, 36, 13, OSSO2)

	local lista = { magia.basico }
	for _, h in magia.habilidades do
		table.insert(lista, h)
	end
	local hid = escolhida or magia.habilidades[1]
	local passo = math.min(48, (ALTURA - 124 - 20) / #lista)
	for i, x in lista do
		local h = Config.Habilidades[x]
		local espaco = if usando then table.find(meuKit, x) else nil
		linhaDaLista(122 + (i - 1) * passo, passo - 6, h.nome, if h.suprema then "Suprema" else h.papel or "", h.cor, hid == x, if espaco then tostring(espaco) elseif x == magia.basico then "•" else nil, h.suprema == true, function()
			escolhida = x
			desenhar()
		end)
	end

	-- Ficha da habilidade.
	local h, ficha = Config.Habilidades[hid], Textos.Fichas[hid]
	quadro(pagina, 554, 24, 1, ALTURA - 48, NOITE3)
	escrever(pagina, h.nome, X_FICHA, 18, L_FICHA, 50, 44, OSSO, TITULO)
	quadro(pagina, X_FICHA, 72, 64, 3, h.cor)
	local rotulos = { { "Papel", if h.suprema then "Suprema" else h.papel or "" }, { "Mana", tostring(h.mana) }, { "Recarga", virgula(h.recarga) .. " s" }, { "Uso", if h.modo == "area" then "Segurar e soltar" elseif h.modo == "carga" then "Carregar" else "Um toque" } }
	local x = X_FICHA
	for i, par in rotulos do
		escrever(pagina, par[1], x, 86, 120, 14, 12, OSSO2)
		escrever(pagina, par[2], x, 101, 150, 20, 16, if h.suprema and i == 1 then OURO else OSSO, FORTE)
		x += if i == 1 then 138 elseif i == 2 then 86 elseif i == 3 then 110 else 0
	end
	escrever(pagina, h.descricao, X_FICHA, 136, L_FICHA, 46, 17, OSSO)
	escrever(pagina, "Como usar", X_FICHA, 192, L_FICHA, 16, 13, h.cor, FORTE)
	escrever(pagina, ficha.comoUsar, X_FICHA, 211, L_FICHA, 54, 15, OSSO2:Lerp(OSSO, 0.55))
	escrever(pagina, "Combina com", X_FICHA, 274, L_FICHA, 16, 13, h.cor, FORTE)
	escrever(pagina, ficha.combina, X_FICHA, 293, L_FICHA, 38, 15, OSSO2:Lerp(OSSO, 0.55))
	for i, par in ficha.numeros do
		local q = quadro(pagina, X_FICHA + (i - 1) * 174, 346, 164, 66, NOITE2)
		canto(q, 6)
		centro(escrever(q, par[2], 4, 8, 156, 30, if #par[2] > 9 then 19 else 25, h.cor:Lerp(OSSO, 0.35), Enum.Font.GothamBlack))
		centro(escrever(q, par[1], 4, 40, 156, 18, 12, OSSO2))
	end

	-- Kit: clicar num espaço equipa a habilidade aberta. Só na magia do jogador.
	if not usando then
		escrever(pagina, "A magia de cada um nasce no Despertar e não se troca.", X_FICHA, 432, L_FICHA, 20, 15, OSSO2)
		return
	end
	local basico = hid == magia.basico
	escrever(pagina, "Seu kit", X_FICHA, 432, 220, 18, 15, OSSO, FORTE)
	aDireita(escrever(pagina, if basico then "O tiro básico é o clique do mouse" elseif h.suprema then "Clique no espaço 5 para equipar" else "Clique em 1, 2, 3 ou 4 para equipar", X_FICHA + 220, 432, L_FICHA - 220, 18, 13, OSSO2))
	for i, kid in meuKit do
		local k = Config.Habilidades[kid]
		local serve = not basico and ((i == 5) == (h.suprema == true))
		local aqui = kid == hid
		local b = botao(pagina, X_FICHA + (i - 1) * 104, 458, 96, 78, if aqui then NOITE3 else NOITE2, function()
			if basico then
				avisar("O tiro básico já vem com a magia", 2)
			else
				equipar(hid, i)
			end
		end)
		canto(b, 6)
		contorno(b, if aqui then k.cor elseif serve then (if i == 5 then OURO else OSSO) else NOITE3, if aqui then 2.5 else 1.5, if aqui or not serve then 0 else 0.45)
		escrever(b, tostring(i), 9, 5, 30, 26, 22, if i == 5 then OURO else OSSO, Enum.Font.GothamBlack)
		local nome = escrever(b, k.nome, 9, 34, 80, 38, 12, OSSO2:Lerp(OSSO, 0.6), FORTE)
		nome.TextYAlignment = Enum.TextYAlignment.Bottom
		quadro(b, 40, 16, 46, 3, k.cor)
	end
	escrever(pagina, "Shift corre     Q esquiva     Espaço duas vezes pula de novo     Alt solta o mouse", X_FICHA, 560, L_FICHA, 34, 13, OSSO2)
end

local function paginaFutura(f: Textos.Futura)
	local cor = CORES[f.nome] or OURO
	escrever(pagina, f.nome, X_LISTA, 14, 500, 60, 56, cor, TITULO)
	escrever(pagina, "Ainda não dá para usar esta magia. Estas são as habilidades planejadas.", X_LISTA + 420, 22, 460, 36, 14, OURO)
	escrever(pagina, "Passiva: " .. f.passiva, X_LISTA, 76, 880, 34, 14, OSSO2)
	for i, h in f.habilidades do
		local coluna, linha = (i - 1) % 2, (i - 1) // 2
		local q = quadro(pagina, X_LISTA + coluna * 446, 122 + linha * 82, 436, 74, NOITE2)
		canto(q, 6)
		quadro(q, 0, 0, 4, 74, cor).BackgroundTransparency = if h[3] then 0 else 0.5
		escrever(q, h[1] :: string, 18, 10, 280, 20, 16, OSSO, FORTE)
		aDireita(escrever(q, if h[3] then "Suprema" else h[2] :: string, 300, 10, 122, 20, 12, if h[3] then OURO else OSSO2))
		escrever(q, h[4] :: string, 18, 34, 404, 36, 14, OSSO2)
	end
end

-- Um quadro por chefe. Conquista que falta não diz o nome nem como se ganha.
local function paginaDaMaestria()
	local minhas = string.split((jogador:GetAttribute("Maestria") :: string?) or "", ",")
	local usando = (jogador:GetAttribute("Titulo") :: string?) or ""
	local qtd, total = 0, 0
	local conquistas = table.clone(Config.Maestria.conquistas)
	table.insert(conquistas, "Completa")
	for i, chefe in Config.Maestria.chefes do
		local q = quadro(pagina, X_LISTA + (i - 1) % 2 * 446, 122 + (i - 1) // 2 * 250, 436, 242, NOITE2)
		canto(q, 6)
		escrever(q, string.split((Config :: any)[chefe].titulo, ",")[1], 18, 8, 400, 32, 28, OSSO, TITULO)
		for j, qual in conquistas do
			local id = chefe .. "." .. qual
			local tem, usa = table.find(minhas, id) ~= nil, usando == id
			total += 1
			qtd += if tem then 1 else 0
			local b = botao(q, 12, 46 + (j - 1) * 38, 412, 34, if usa then NOITE3 else NOITE, function()
				if tem then
					UsarTitulo:FireServer(if usa then "" else id)
				else
					avisar("Este título ainda não foi descoberto", 2)
				end
			end)
			canto(b, 5)
			if usa then
				contorno(b, OURO, 1.5)
			end
			meio(escrever(b, if tem then Textos.titulo(id) or qual else "???", 12, 0, 180, 34, 15, if tem then (if qual == "Completa" then OURO else OSSO) else OSSO2:Lerp(NOITE, 0.35), if tem then FORTE else CORPO))
			if tem then
				aDireita(escrever(b, Textos.Conquistas[qual], 186, 0, 216, 34, 12, OSSO2))
			end
		end
	end
	escrever(pagina, "Maestria", X_LISTA, 14, 500, 60, 56, OURO, TITULO)
	escrever(pagina, qtd .. " de " .. total .. " títulos. Clique num título seu para usá-lo ou tirá-lo.", X_LISTA, 82, 880, 20, 14, OSSO2)
end

function desenhar()
	pagina:ClearAllChildren()
	colunaDasMagias()
	if magiaAberta == "Maestria" then
		paginaDaMaestria()
	elseif Config.Magias[magiaAberta] then
		paginaPronta(magiaAberta)
	else
		for _, f in Textos.Futuras do
			if f.nome == magiaAberta then
				paginaFutura(f)
			end
		end
	end
end

------------------------------------------------------------ abrir e fechar
function Livro.aberto(): boolean
	return fundo ~= nil and fundo.Visible
end

function Livro.alternar()
	if not fundo.Visible and not jogador:GetAttribute("Magia") then
		avisar("Sua magia ainda está despertando", 2)
		return
	end
	fundo.Visible = not fundo.Visible
	if fundo.Visible then
		magiaAberta = (Config.lerKit(jogador))
		escolhida = nil
		desenhar()
		capa.Position = UDim2.new(0.5, 0, 0.5, 26)
		TweenService:Create(capa, TweenInfo.new(0.22, Enum.EasingStyle.Quart), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	end
end

function Livro.iniciar(tela: ScreenGui, aviso: (string, number?) -> ())
	avisar = aviso
	fundo = Instance.new("Frame")
	fundo.Name = "Livro"
	fundo.Size = UDim2.fromScale(1, 1)
	fundo.BackgroundColor3 = Color3.new(0, 0, 0)
	fundo.BackgroundTransparency = 0.4
	fundo.BorderSizePixel = 0
	fundo.Active = true
	fundo.Visible = false
	fundo.ZIndex = 30
	fundo.Parent = tela
	capa = quadro(fundo, 0, 0, LARGURA, ALTURA, NOITE)
	capa.AnchorPoint = Vector2.new(0.5, 0.5)
	capa.Position = UDim2.fromScale(0.5, 0.5)
	canto(capa, 12)
	contorno(capa, OURO, 1.5, 0.45)
	local escala = Instance.new("UIScale")
	escala.Parent = capa
	local function ajustar()
		local v = workspace.CurrentCamera.ViewportSize
		escala.Scale = math.clamp(math.min(v.X / (LARGURA + 60), v.Y / (ALTURA + 60)), 0.32, 1.3)
	end
	ajustar()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
	pagina = quadro(capa, 0, 0, LARGURA, ALTURA, NOITE)
	pagina.BackgroundTransparency = 1
	local fechar = botao(capa, LARGURA - 46, 14, 32, 32, NOITE2, Livro.alternar)
	canto(fechar, 6)
	fechar.Text = "X"
	fechar.TextSize = 15
	fechar.TextColor3 = OSSO

	for _, nome in { "Kit", "Magia", "Maestria", "Titulo" } do
		jogador:GetAttributeChangedSignal(nome):Connect(function()
			if fundo.Visible then
				desenhar()
			end
		end)
	end
end

return Livro
