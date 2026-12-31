--!strict
-- Maestria: o que cada jogador já conquistou contra cada chefe, e o título que ele usa.
-- Cada conquista é um id "Koda.SemCair". O atributo "Maestria" do jogador leva a lista ao cliente.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Hazama.Config)
local Textos = require(ReplicatedStorage.Hazama.TextosDoLivro)
local Registro = require(script.Parent.Registro)
local Aviso = ReplicatedStorage.Remotes.Aviso
local C = Config.Maestria

local Maestria = {}

export type Luta = { feriram: { [Player]: Model }, passaram: { [Player]: boolean }, aoVencer: () -> () }
-- "versao" sobe a cada mudança; diferente de "gravada", falta gravar.
type Estado = { usuario: number, tem: { [string]: boolean }, titulo: string?, escolheu: boolean, trocaEm: number, versao: number, gravada: number, agendada: boolean }
local estados: { [Player]: Estado } = {}

------------------------------------------------------------ guardar
local function gravar(e: Estado)
	local versao = e.versao
	local certo, erro = Registro.atualizar("Maestria", "Maestria_" .. e.usuario, function(atual)
		if atual ~= nil and typeof(atual) ~= "table" then
			return nil
		end
		-- Soma com o que está guardado: uma leitura que falhou nunca apaga conquista.
		local lista: { string } = table.clone((atual and atual.conquistas) or {})
		for id in e.tem do
			if not table.find(lista, id) then
				table.insert(lista, id)
			end
		end
		return { conquistas = lista, titulo = if e.escolheu then e.titulo else atual and atual.titulo }
	end)
	if certo then
		e.gravada = versao
	else
		warn("Maestria: não foi possível gravar agora. " .. tostring(erro))
	end
end

local function placa(personagem: Model, texto: string?)
	local cabeca = personagem:FindFirstChild("Head")
	local antiga = cabeca and cabeca:FindFirstChild("Titulo")
	if antiga then
		antiga:Destroy()
	end
	if not cabeca or not texto then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "Titulo"
	gui.Size = UDim2.fromOffset(220, 20)
	gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.MaxDistance = 60
	local letras = Instance.new("TextLabel")
	letras.Size = UDim2.fromScale(1, 1)
	letras.BackgroundTransparency = 1
	letras.Text = texto
	letras.TextSize = 15
	letras.Font = Enum.Font.GothamBold
	letras.TextColor3 = Color3.fromRGB(236, 190, 98)
	letras.TextStrokeTransparency = 0.5
	letras.Parent = gui
	gui.Parent = cabeca
end

-- Põe o título em cima da cabeça. Chamado a cada nascimento e a cada troca.
function Maestria.vestir(jogador: Player)
	local e = estados[jogador]
	if e and jogador.Character then
		placa(jogador.Character, e.titulo and Textos.titulo(e.titulo))
	end
end

local function publicar(jogador: Player, e: Estado)
	local lista: { string } = {}
	for id in e.tem do
		table.insert(lista, id)
	end
	table.sort(lista)
	jogador:SetAttribute("Maestria", table.concat(lista, ","))
	jogador:SetAttribute("Titulo", e.titulo)
	Maestria.vestir(jogador)
end

-- As quatro de um chefe, mesmo em lutas diferentes, dão a "Completa".
local function completar(e: Estado, chefe: string): boolean
	for _, qual in C.conquistas do
		if not e.tem[chefe .. "." .. qual] then
			return false
		end
	end
	local id = chefe .. ".Completa"
	local nova = not e.tem[id]
	e.tem[id] = true
	return nova
end

-- Espera o DataStore. O que o jogador ganhar antes da resposta é somado.
function Maestria.carregar(jogador: Player)
	local e: Estado = { usuario = jogador.UserId, tem = {}, titulo = nil, escolheu = false, trocaEm = 0, versao = 0, gravada = 0, agendada = false }
	estados[jogador] = e
	local lido: any = nil
	local certo, erro = Registro.atualizar("Maestria", "Maestria_" .. jogador.UserId, function(atual)
		lido = atual
		return nil
	end)
	if not certo then
		warn("Maestria: as conquistas de " .. jogador.Name .. " não foram lidas. " .. tostring(erro))
	end
	if estados[jogador] ~= e then
		return
	end
	if typeof(lido) == "table" then
		for _, id in lido.conquistas or {} do
			e.tem[id] = true
		end
		if not e.escolheu and typeof(lido.titulo) == "string" and Textos.titulo(lido.titulo) then
			e.titulo = lido.titulo
		end
		for _, chefe in C.chefes do
			if completar(e, chefe) then
				e.versao += 1
			end
		end
	end
	publicar(jogador, e)
	if e.versao ~= e.gravada then
		gravar(e)
	end
end

function Maestria.esquecer(jogador: Player)
	local e = estados[jogador]
	estados[jogador] = nil
	if e and e.versao ~= e.gravada then
		task.spawn(gravar, e)
	end
end

-- Servidor fechando: grava o que falta de todos e espera.
function Maestria.fechar()
	for jogador in table.clone(estados) do
		Maestria.esquecer(jogador)
	end
	Registro.esperar()
end

-- Pedido do livro: usar um título que já ganhou, ou tirar com "".
function Maestria.usarTitulo(jogador: Player, id: unknown)
	local e = estados[jogador]
	if not e or typeof(id) ~= "string" or (id ~= "" and not (e.tem[id] and Textos.titulo(id))) then
		return
	end
	local novo = if id == "" then nil else id
	-- A placa vai para todos os clientes: pedido repetido ou em rajada é ignorado.
	if novo == e.titulo or os.clock() < e.trocaEm then
		return
	end
	e.trocaEm = os.clock() + 0.3
	e.titulo = novo
	e.escolheu = true
	e.versao += 1
	publicar(jogador, e)
	-- Quem fica trocando grava uma vez só.
	if not e.agendada then
		e.agendada = true
		task.delay(6, function()
			e.agendada = false
			if estados[jogador] == e and e.versao ~= e.gravada then
				gravar(e)
			end
		end)
	end
end

------------------------------------------------------------ conquistar
local function conceder(jogador: Player, chefe: string, quais: { string })
	local e = estados[jogador]
	if not e then
		return
	end
	local novos: { string } = {}
	for _, qual in quais do
		local id = chefe .. "." .. qual
		if not e.tem[id] then
			e.tem[id] = true
			table.insert(novos, Textos.titulo(id) or qual)
		end
	end
	if completar(e, chefe) then
		table.insert(novos, Textos.titulo(chefe .. ".Completa") or "Completa")
	end
	if #novos == 0 then
		return
	end
	e.versao += 1
	publicar(jogador, e)
	task.spawn(gravar, e)
	-- Depois da frase do chefe.
	task.delay(8, function()
		if jogador.Parent then
			Aviso:FireClient(jogador, if #novos == 1 then "Novo título: " .. novos[1] else #novos .. " títulos novos. Veja no Livro de Magias", 5)
		end
	end)
end

-- Começa quando o chefe já pode ser ferido. "naArena" diz quem está vivo lá dentro.
function Maestria.comecar(chefe: string, naArena: () -> { Model }): Luta
	local inicio = os.clock()
	local function presentes(): { [Player]: Model }
		local lista: { [Player]: Model } = {}
		for _, personagem in naArena() do
			local jogador = Players:GetPlayerFromCharacter(personagem)
			if jogador then
				lista[jogador] = personagem
			end
		end
		return lista
	end
	local doComeco = presentes()
	local luta: Luta = { feriram = {}, passaram = {}, aoVencer = function() end }
	for jogador in doComeco do
		luta.passaram[jogador] = true
	end

	function luta.aoVencer()
		local tempo = os.clock() - inicio
		local vivos = presentes()
		local grupo = table.clone(luta.passaram)
		for jogador in vivos do
			grupo[jogador] = true
		end
		for jogador in luta.feriram do
			grupo[jogador] = true
		end
		local quantos = 0
		for _ in grupo do
			quantos += 1
		end
		-- Só ganha quem feriu o chefe. Quem caiu lutando também vence; quem largou a arena, não.
		for jogador, personagem in luta.feriram do
			local vida = personagem:FindFirstChildOfClass("Humanoid")
			local caiu = jogador.Character ~= personagem or not vida or vida.Health <= 0
			if vivos[jogador] or caiu then
				local quais = { "Vitoria" }
				if vivos[jogador] and doComeco[jogador] then
					-- Mesmo personagem do começo ao fim: não morreu nenhuma vez.
					if doComeco[jogador] == vivos[jogador] then
						table.insert(quais, "SemCair")
					end
					if quantos == 1 then
						table.insert(quais, "Sozinho")
					end
					if tempo <= C.rapida[chefe] then
						table.insert(quais, "Rapida")
					end
				end
				conceder(jogador, chefe, quais)
			end
		end
	end
	return luta
end

return Maestria
