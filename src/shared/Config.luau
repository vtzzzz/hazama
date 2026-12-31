--!strict
-- Todos os números do jogo ficam aqui. Para balancear, mexa só neste arquivo.

-- modo: "direto" solta na hora; "area" mostra o círculo enquanto segura a tecla;
-- "carga" fica mais forte enquanto segura.
export type Habilidade = {
	nome: string,
	descricao: string,
	modo: string,
	mana: number,
	recarga: number,
	alcance: number,
	raio: number?,
	cor: Color3,
	papel: string?,
	suprema: boolean?, -- só entra no espaço 5
}

local Config = {}

Config.VidaMaxima = 100
Config.ManaMaxima = 100
Config.ManaPorSegundo = 8
Config.PvP = false

Config.Combo = {
	Duracao = 4,
	Faixas = {
		{ acertos = 8, bonus = 0.15 },
		{ acertos = 5, bonus = 0.10 },
		{ acertos = 3, bonus = 0.05 },
	},
}

Config.Queimadura = { danoPorSegundo = 3, duracao = 3 }

Config.Centelha = { dano = 6, danoForte = 15, aCada = 4, velocidade = 190, raio = 1.1 }
-- "detonavel": a partir de que carga dá para explodir a bola no ar com outro toque.
-- "brasa": o chão que fica queimando depois da bola cheia.
Config.BolaDeFogo = { dano = 18, danoCheio = 46, velocidade = 165, raio = 2.4, area = 7, areaCheia = 14, danoEmArea = 9, tempoDeCarga = 0.8, detonavel = 0.45, brasa = { raio = 7, dano = 4, duracao = 2.5, intervalo = 0.5 } }
Config.ChuvaDeCinzas = { dano = 6, intervalo = 0.4, duracao = 3.6, raio = 12, danoFinal = 26 }
-- fraqueza: quanto o alvo passa a causar a menos; exposto: quanto recebe a mais.
Config.CorrentesArdentes = { dano = 14, detonar = 22, raio = 19, prende = 3.4, duracao = 6, exposto = 0.15, fraqueza = 0.25, lentidao = 0.4 }
Config.AsasDeBrasa = { voo = 3.2, subida = 62, tempoDaSubida = 0.34, descida = -3.5, alturaSegura = 8, bonusNoAr = 0.15, mergulho = 150, dano = 34, raio = 13, impulso = 14 }
Config.SolCaido = { dano = 70, bonusQueimando = 0.3, raio = 18, espera = 2.3, puxar = 1.45 }
Config.MuroDeChamas = { dano = 6, intervalo = 0.5, duracao = 6, tamanho = Vector3.new(46, 15, 5), giroPorSegundo = 130, reforco = 0.35 }
Config.CoracaoAceso = { bonus = 0.20, duracao = 8, raio = 25 }
Config.MantoDeBrasas = { escudo = 40, duracao = 6, danoDeVolta = 10, estouro = 24, raioDoEstouro = 13, cacos = 10, danoDoCaco = 6 }
Config.AnelDoIncendio = { dano = 7, intervalo = 0.5, duracao = 4, raio = 13, danoFinal = 38 }

Config.Redemoinhos = { quantos = 3, abertura = 17, velocidade = 20, duracao = 2.6, raio = 6, dano = 9, intervalo = 0.2, reforcoDoMuro = 0.5 }
Config.RugidoDoLeao = { preparo = 0.5, alcance = 46, angulo = 62, dano = 6, golpes = 6, intervalo = 0.16, danoFinal = 18 }
Config.EscudoDaFenix = { escudo = 35, duracao = 4.5, cura = 3, intervalo = 0.5, dano = 26, raio = 9, danoPorEscudo = 0.6 }
-- O bônus começa em "bonus" e cresce "porPasso" a cada "passo" segundos.
Config.Encarnacao = { duracao = 10, bonus = 0.2, porPasso = 0.05, passo = 2, danoDaAura = 4, raio = 8 }

-- Magia de Trovão. "descarga" é o bônus do terceiro golpe no mesmo alvo.
Config.Trovao = {
	descarga = { dano = 16, memoria = 6 },
	faisca = { dano = 8, alcance = 115, raio = 1 },
	cadeia = { dano = 24, pulos = 5, salto = 28, queda = 0.85, quedaSozinho = 0.55, espera = 0.12 },
	campo = { dano = 4, raio = 13, duracao = 5.4, intervalo = 0.6, lento = 0.9 },
	gaiola = { dano = 14, danoDaGrade = 12, intervaloDaGrade = 1.3, danoFinal = 22, raio = 12, duracao = 4.2 },
	passo = { dano = 18, distancia = 30, raio = 8, protecao = 0.35 },
	sentenca = { dano = 72, bonusEstatico = 0.25, raio = 13, espera = 1.5, ecos = 6, danoDoEco = 6, raioDoEco = 5 },
	lentidao = 0.45,

	-- Kit escolhido pelo Vitor em 30/12/2026.
	furia = { duracao = 10, bonus = 0.15, velocidade = 1.25 },
	-- Suprema desde a segunda lista de 30/12: o céu fecha antes de os raios caírem.
	nuvem = { dano = 16, intervalo = 0.34, duracao = 8, raio = 30, raioDoGolpe = 6, fecha = 1.1, porVez = 2, danoFinal = 40 },
	arco = { dano = 16, danoCheio = 34, velocidade = 210, raio = 2.4, abertura = 7 },
	perseguidor = { dano = 22, velocidade = 62, curva = 6.5, vida = 4, paralisa = 1.4 },
	passos = { dano = 12, distancia = 20, raio = 6, protecao = 0.25, quantos = 3, janela = 5 },
	lancas = { dano = 17, quantas = 4, velocidade = 190, area = 5, janela = 12, cravada = 1.1, danoCravada = 6 },
	aneis = { dano = 10, danoPorPulso = 5, pulsos = 4, danoFinal = 14, paralisa = 2.4, busca = 10 },
	teia = { dano = 12, danoPorPulso = 3, pulsos = 4, raio = 12, paralisa = 2, cai = 0.35 },
	ruptura = { dano = 52, raio = 11, fendas = 7, comprimento = 26, largura = 2.2, duracao = 7, danoDaFenda = 14, derruba = 1.2, espera = 0.7, intervalo = 1.7 },
	fio = { dano = 13, duracao = 8, alcance = 44, largura = 2, intervalo = 0.7, paralisa = 0.7, janela = 6 },
	polaridade = { dano = 18, raio = 17, forca = 16, perto = 5, tempo = 0.32, atordoa = 0.6 },
	-- O próximo golpe vale o triplo, mas o seu corpo paga por 3 segundos.
	sobrecarga = { vezes = 3, janela = 6, danoProprio = 4, intervalo = 0.5, tempoDoDano = 3 },
	orbes = { dano = 8, quantos = 4, raio = 6, alcance = 2.8, duracao = 10, intervalo = 0.55, giro = 3.4 },
	-- Chefes se soltam rápido e ficam um tempo imunes, para não travarem a luta.
	paralisiaNoChefe = { parte = 0.4, maximo = 0.9, imune = 5 },
}

-- Magia de Gelo. Cada golpe acumula Frio; com o acúmulo cheio, o alvo congela.
Config.Gelo = {
	frio = { maximo = 6, memoria = 6, congela = 1.6 },
	lasca = { dano = 7, velocidade = 170, raio = 1.1 },
	estaca = { dano = 24, velocidade = 150, raio = 2, frio = 2 },
	nevasca = { dano = 6, golpes = 5, intervalo = 0.2, alcance = 26, angulo = 75, frio = 1 },
	chao = { dano = 3, intervalo = 0.6, duracao = 6, raio = 14, lento = 0.9 },
	-- A muralha segura os golpes que viriam de trás dela, até perder a vida.
	muralha = { tamanho = Vector3.new(26, 13, 3), vida = 90, duracao = 7, dano = 12, frio = 2 },
	trilha = { tamanho = Vector3.new(10, 6, 46), duracao = 6, velocidade = 1.5, dano = 4, intervalo = 0.6 },
	armadura = { reducao = 0.35, duracao = 7, frio = 2 },
	coroa = { lancas = 7, dano = 15, raio = 4, duracao = 10, voo = 0.35, frio = 1 },
	zero = { dano = 48, raio = 24, espera = 1.1 },
}

-- Movimento próprio, no lugar do padrão do Roblox.
Config.Movimento = {
	andar = 20, correr = 32, lento = 9, arranque = 9, pulo = 9, segundoPulo = 54, quedaExtra = 60,
	esquiva = { velocidade = 78, duracao = 0.3, recarga = 0.9, protecao = 0.3 },
}

local function cor(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

Config.Habilidades = {
	Centelha = { nome = "Centelha", descricao = "Tiro rápido, sem mana. O 4º é forte.", modo = "direto", mana = 0, recarga = 0.24, alcance = 130, cor = cor(255, 170, 90) },
	BolaDeFogo = { nome = "Bola de Fogo", descricao = "Segure para crescer e solte. Aperte de novo para explodir no ar. Cheia, deixa o chão em chamas.", modo = "carga", mana = 9, recarga = 0.9, alcance = 150, cor = cor(255, 122, 40) },
	ChuvaDeCinzas = { nome = "Chuva de Cinzas", descricao = "Meteoros caem na área. O último é o mais forte.", modo = "area", mana = 22, recarga = 7, alcance = 85, raio = 12, cor = cor(210, 90, 50) },
	CorrentesArdentes = { nome = "Correntes Ardentes", descricao = "Prende todos perto de você. Eles causam -25% e levam +15% de dano. Detona queimaduras.", modo = "direto", mana = 18, recarga = 8, alcance = 0, raio = 19, cor = cor(255, 150, 50) },
	AsasDeBrasa = { nome = "Asas de Brasa", descricao = "Voe por 3 s com +15% de dano. Aperte de novo para mergulhar e explodir na mira.", modo = "direto", mana = 16, recarga = 9, alcance = 80, cor = cor(255, 190, 80) },
	SolCaido = { nome = "Sol Caído", descricao = "SUPREMA. Você puxa um sol do céu até o chão. +30% em quem está queimando.", modo = "area", mana = 45, recarga = 20, alcance = 95, raio = 18, cor = cor(255, 220, 90) },
	MuroDeChamas = { nome = "Muro de Chamas", descricao = "Muralha enorme. Botão direito gira. Tiros que a atravessam ganham +35%.", modo = "area", mana = 22, recarga = 9, alcance = 65, raio = 23, cor = cor(230, 70, 30) },
	CoracaoAceso = { nome = "Coração Aceso", descricao = "Você e aliados perto causam +20% de dano por 8 s.", modo = "direto", mana = 18, recarga = 15, alcance = 0, cor = cor(255, 190, 70) },
	MantoDeBrasas = { nome = "Manto de Brasas", descricao = "Escudo de 40. Aperte de novo para disparar os cacos no alvo, ou ele explode no fim.", modo = "direto", mana = 18, recarga = 12, alcance = 0, cor = cor(200, 90, 60) },
	AnelDoIncendio = { nome = "Anel do Incêndio", descricao = "SUPREMA. Anel de fogo que se fecha e explode no centro.", modo = "area", mana = 45, recarga = 20, alcance = 80, raio = 13, cor = cor(255, 90, 40) },

	RedemoinhosDeFogo = { nome = "Redemoinhos de Fogo", descricao = "Três redemoinhos avançam pelo chão queimando tudo. Se passarem pelo Muro de Chamas, crescem.", modo = "direto", mana = 18, recarga = 7, alcance = 60, cor = cor(255, 130, 40) },
	RugidoDoLeao = { nome = "Rugido do Leão", descricao = "Um leão de carvão e fogo surge atrás de você e cospe chamas num leque à frente.", modo = "direto", mana = 26, recarga = 11, alcance = 46, cor = cor(255, 150, 40) },
	EscudoDaFenix = { nome = "Escudo da Fênix", descricao = "Penas de fogo protegem e curam você. No fim, ou no segundo toque, explodem em volta.", modo = "direto", mana = 20, recarga = 12, alcance = 0, cor = cor(255, 200, 90) },
	Encarnacao = { nome = "Encarnação das Chamas", descricao = "Seu corpo fica envolto em chamas: seu dano aumenta e cresce com o tempo, e quem chega perto queima.", modo = "direto", mana = 24, recarga = 18, alcance = 0, cor = cor(255, 90, 30) },

	Faisca = { nome = "Faísca", descricao = "Raio instantâneo, sem mana.", modo = "direto", mana = 0, recarga = 0.32, alcance = 115, cor = cor(120, 215, 255) },
	RaioEmCadeia = { nome = "Raio em Cadeia", descricao = "Salta entre até 5 inimigos e perde 15% do dano a cada salto.", modo = "direto", mana = 14, recarga = 4, alcance = 110, cor = cor(90, 170, 255) },
	FioCondutor = { nome = "Fio Condutor", descricao = "Crave dois pontos e estique um fio entre eles. Quem cruzar a linha é eletrocutado.", modo = "area", mana = 18, recarga = 9, alcance = 70, raio = 3, cor = cor(120, 230, 255) },
	InversaoDePolaridade = { nome = "Inversão de Polaridade", descricao = "Empurra os inimigos em volta. No uso seguinte, puxa. Vai alternando.", modo = "direto", mana = 14, recarga = 5, alcance = 0, raio = 17, cor = cor(176, 130, 255) },
	Sobrecarga = { nome = "Sobrecarga", descricao = "Seu próximo golpe causa 3x o dano, mas seu corpo toma dano por 3 s.", modo = "direto", mana = 12, recarga = 12, alcance = 0, cor = cor(255, 236, 140) },
	OrbesEletricas = { nome = "Orbes Elétricas", descricao = "Quatro orbes giram em volta de você e ferem quem chegar perto.", modo = "direto", mana = 18, recarga = 14, alcance = 0, raio = 6, cor = cor(130, 200, 255) },
	CampoEstatico = { nome = "Campo Estático", descricao = "Área que dá choques e deixa lento. Prepara a Sentença.", modo = "area", mana = 18, recarga = 8, alcance = 85, raio = 13, cor = cor(70, 150, 220) },
	GaiolaDeRaios = { nome = "Gaiola de Raios", descricao = "Quem tocar na grade leva choque. No fim, ela se fecha.", modo = "area", mana = 22, recarga = 10, alcance = 80, raio = 12, cor = cor(150, 130, 255) },
	PassoDoTrovao = { nome = "Passo do Trovão", descricao = "Teleporte na direção em que você anda. Troveja na saída e na chegada.", modo = "direto", mana = 14, recarga = 5, alcance = 0, cor = cor(200, 235, 255) },
	FeraDoTrovao = { nome = "Fera do Trovão", descricao = "Garras e botas de raio por 10 s: +15% de dano, mais velocidade, e cada golpe conta em dobro para a Descarga.", modo = "direto", mana = 24, recarga = 20, alcance = 0, cor = cor(150, 225, 255) },
	NuvemDeTempestade = { nome = "Nuvem de Tempestade", descricao = "SUPREMA. O céu escurece, a nuvem se fecha sobre a arena e os raios caem sem parar.", modo = "area", mana = 45, recarga = 26, alcance = 95, raio = 30, cor = cor(96, 120, 190) },
	ArcoEletrico = { nome = "Arco Elétrico", descricao = "Segure para puxar o arco. A flecha atravessa inimigos. Cheio, dispara três.", modo = "carga", mana = 12, recarga = 2, alcance = 140, cor = cor(110, 200, 255) },
	RaioPerseguidor = { nome = "Raio Perseguidor", descricao = "Esfera de raio que persegue o alvo e paralisa quando acerta.", modo = "direto", mana = 16, recarga = 6, alcance = 110, cor = cor(130, 160, 255) },
	PassosRelampago = { nome = "Passos Relâmpago", descricao = "Três avanços seguidos na direção em que você anda. Fere quem estiver no caminho.", modo = "direto", mana = 16, recarga = 8, alcance = 0, cor = cor(200, 235, 255) },
	LancasEletricas = { nome = "Lanças Elétricas", descricao = "Quatro lanças flutuam ao seu lado. Cada toque arremessa uma na mira.", modo = "direto", mana = 20, recarga = 9, alcance = 130, cor = cor(90, 180, 255) },
	AneisDeRaio = { nome = "Anéis de Raio", descricao = "Três anéis se fecham no inimigo da mira, prendem e paralisam.", modo = "direto", mana = 18, recarga = 9, alcance = 100, cor = cor(176, 130, 255) },
	TeiaEletrica = { nome = "Teia Elétrica", descricao = "Uma rede de raios cai na área e imobiliza todos por 2 s.", modo = "area", mana = 22, recarga = 12, alcance = 80, raio = 12, cor = cor(150, 140, 255) },
	RupturaDoTrovao = { nome = "Ruptura do Trovão", descricao = "SUPREMA. O raio racha o chão. Quem pisar nas fendas cai e toma dano.", modo = "area", mana = 45, recarga = 24, alcance = 85, raio = 11, cor = cor(255, 236, 140) },
	SentencaDoTrovao = { nome = "Sentença do Trovão", descricao = "SUPREMA. Marca o chão e derruba um raio enorme. +25% em quem está no Campo Estático.", modo = "area", mana = 45, recarga = 20, alcance = 95, raio = 13, cor = cor(255, 236, 140) },

	LascaDeGelo = { nome = "Lasca de Gelo", descricao = "Tiro rápido, sem mana. Acumula Frio.", modo = "direto", mana = 0, recarga = 0.3, alcance = 125, cor = cor(168, 222, 255) },
	EstacaDeGelo = { nome = "Estaca de Gelo", descricao = "Estaca que atravessa todos os inimigos da linha.", modo = "direto", mana = 12, recarga = 2.5, alcance = 130, cor = cor(130, 200, 255) },
	NevascaCurta = { nome = "Nevasca Curta", descricao = "Sopro de neve de perto. Acumula Frio muito rápido.", modo = "direto", mana = 18, recarga = 7, alcance = 26, cor = cor(210, 238, 255) },
	ChaoCongelado = { nome = "Chão Congelado", descricao = "O piso vira gelo liso: inimigos ficam lentos e acumulam Frio.", modo = "area", mana = 18, recarga = 9, alcance = 80, raio = 14, cor = cor(110, 190, 240) },
	MuralhaGlacial = { nome = "Muralha Glacial", descricao = "Parede de gelo que segura golpes até quebrar. Botão direito gira.", modo = "area", mana = 20, recarga = 12, alcance = 50, raio = 13, cor = cor(90, 160, 235) },
	TrilhaDeGelo = { nome = "Trilha de Gelo", descricao = "Pista à sua frente: você e aliados deslizam mais rápido por ela.", modo = "direto", mana = 12, recarga = 10, alcance = 0, cor = cor(180, 230, 250) },
	ArmaduraDeGeada = { nome = "Armadura de Geada", descricao = "Você recebe -35% de dano por 7 s, e quem bate em você acumula Frio.", modo = "direto", mana = 18, recarga = 14, alcance = 0, cor = cor(150, 200, 230) },
	CoroaDeInverno = { nome = "Coroa de Inverno", descricao = "SUPREMA. Sete lanças giram em volta de você. Aperte de novo para disparar todas na mira.", modo = "direto", mana = 45, recarga = 20, alcance = 110, cor = cor(200, 235, 255) },
	ZeroAbsoluto = { nome = "Zero Absoluto", descricao = "SUPREMA. Depois de uma breve carga, congela tudo em volta de você.", modo = "direto", mana = 45, recarga = 24, alcance = 0, raio = 24, cor = cor(235, 248, 255) },
} :: { [string]: Habilidade }

Config.Teclas = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five }
-- Nenhuma habilidade faz som por enquanto. Troque para true para ouvir de novo.
Config.SomDosEfeitos = false

-- Papel de cada habilidade no livro; "S" marca as supremas (espaço 5).
local fichas: { [string]: { string } } = {
	Centelha = { "Básico" }, BolaDeFogo = { "Dano" }, RugidoDoLeao = { "Dano" }, RedemoinhosDeFogo = { "Controle" }, CorrentesArdentes = { "Controle" },
	MuroDeChamas = { "Controle" }, AsasDeBrasa = { "Mobilidade" }, EscudoDaFenix = { "Proteção" }, Encarnacao = { "Transformação" }, SolCaido = { "Dano", "S" },
	Faisca = { "Básico" }, LancasEletricas = { "Dano" }, RaioEmCadeia = { "Dano" }, FioCondutor = { "Controle" }, InversaoDePolaridade = { "Controle" },
	Sobrecarga = { "Risco" }, OrbesEletricas = { "Proteção" }, NuvemDeTempestade = { "Dano", "S" },
	CampoEstatico = { "Controle" }, GaiolaDeRaios = { "Controle" }, FeraDoTrovao = { "Transformação" }, ArcoEletrico = { "Dano" }, RaioPerseguidor = { "Controle" },
	PassosRelampago = { "Mobilidade" }, AneisDeRaio = { "Controle" }, TeiaEletrica = { "Controle" }, RupturaDoTrovao = { "Dano", "S" },
	PassoDoTrovao = { "Mobilidade" }, SentencaDoTrovao = { "Dano", "S" },
	LascaDeGelo = { "Básico" }, EstacaDeGelo = { "Dano" }, NevascaCurta = { "Dano" }, ChaoCongelado = { "Controle" }, MuralhaGlacial = { "Proteção" },
	TrilhaDeGelo = { "Mobilidade" }, ArmaduraDeGeada = { "Proteção" }, CoroaDeInverno = { "Dano", "S" }, ZeroAbsoluto = { "Controle", "S" },
}
for id, ficha in fichas do
	local h = Config.Habilidades[id]
	h.papel, h.suprema = ficha[1], ficha[2] ~= nil
end

export type Magia = { basico: string, habilidades: { string }, inicial: { string } }

-- O que cada magia oferece no livro. Tudo está liberado; "inicial" é o kit de
-- quem ainda não montou o seu. O quinto espaço é sempre de uma suprema.
-- Coração Aceso, Manto de Brasas, Chuva de Cinzas e Anel do Incêndio saíram do
-- livro em 30/12/2026, mas continuam programadas. O mesmo vale para
-- as habilidades antigas de Trovão: Fera, Arco, Perseguidor, Passos, Anéis, Teia e
-- Ruptura saíram quando o Vitor montou o segundo kit.
Config.Magias = {
	Fogo = {
		basico = "Centelha",
		habilidades = { "BolaDeFogo", "RugidoDoLeao", "RedemoinhosDeFogo", "CorrentesArdentes", "MuroDeChamas", "AsasDeBrasa", "EscudoDaFenix", "Encarnacao", "SolCaido" },
		inicial = { "BolaDeFogo", "RedemoinhosDeFogo", "RugidoDoLeao", "Encarnacao", "SolCaido" },
	},
	Trovao = {
		basico = "Faisca",
		habilidades = { "LancasEletricas", "RaioEmCadeia", "FioCondutor", "InversaoDePolaridade", "Sobrecarga", "OrbesEletricas", "NuvemDeTempestade" },
		inicial = { "LancasEletricas", "FioCondutor", "InversaoDePolaridade", "OrbesEletricas", "NuvemDeTempestade" },
	},
	Gelo = {
		basico = "LascaDeGelo",
		habilidades = { "EstacaDeGelo", "NevascaCurta", "ChaoCongelado", "MuralhaGlacial", "TrilhaDeGelo", "ArmaduraDeGeada", "CoroaDeInverno", "ZeroAbsoluto" },
		inicial = { "EstacaDeGelo", "NevascaCurta", "ChaoCongelado", "MuralhaGlacial", "CoroaDeInverno" },
	},
} :: { [string]: Magia }
Config.OrdemDasMagias = { "Fogo", "Trovao", "Gelo" }
-- O Despertar sorteia uma magia por jogador, para sempre. Pesos do documento do jogo.
Config.PesoDaMagia = { Fogo = 16, Trovao = 8, Gelo = 8 } :: { [string]: number }
-- Só no Studio: escreva "Fogo", "Trovao" ou "Gelo" para testar sem depender do sorteio.
Config.MagiaDeTeste = nil :: string?
Config.TeclaDoLivro = Enum.KeyCode.B
Config.TeclaDoMapa = Enum.KeyCode.M

Config.CorDoElemento = { Fogo = cor(255, 170, 80), Trovao = cor(120, 215, 255), Gelo = cor(168, 222, 255) } :: { [string]: Color3 }

Config.Boneco = { vida = 200, voltarACurarDepoisDe = 4 }
Config.Lancador = { dano = 12, intervalo = 3, alcance = 34, velocidade = 45 }

Config.Koda = {
	titulo = "Koda, o Guardião das Brumas",
	frase = "“A névoa revela o caminho.”",
	tamanho = 4,
	vida = 1500,
	vidaPorJogadorExtra = 0.6, -- cada amigo a mais aumenta a vida em 60%
	centro = Vector3.new(2, 0.2, 834),
	frente = Vector3.new(0, 0, -1), -- para onde ele olha quando espera: a entrada da arena
	raioDaArena = 46,
	alturaDaRaiz = 4.6,
	escalaDaFase2 = 1.55,
	andar = 20,
	investida = { dano = 24, aviso = 0.85, velocidade = 105, distancia = 58, largura = 9 },
	pulo = { dano = 20, aviso = 1.0, raio = 12 },
	nevoa = { dano = 26, aviso = 1.7 },
	patada = { dano = 13, danoFinal = 20, aviso = 0.5, alcance = 15, angulo = 95 },
	sopro = { dano = 7, aviso = 0.9, alcance = 40, angulo = 44, duracao = 1.8, intervalo = 0.3 },
	garras = { dano = 16, aviso = 0.7, velocidade = 75, alcance = 60, largura = 5 },
	ronda = { dano = 7, velocidade = 64, duracao = 2.4, raioDaPoca = 6, vidaDaPoca = 5 },
	orbes = { dano = 12, quantidade = 12, velocidade = 30, vida = 2.6 },
}

Config.Iron = {
	titulo = "Iron, o Colosso de Ferro",
	frase = "“O ferro impede a queda.”",
	tamanho = 5,
	vida = 1700,
	vidaPorJogadorExtra = 0.6,
	centro = Vector3.new(282, 0.2, 662),
	frente = Vector3.new(-1, 0, 0),
	raioDaArena = 45,
	alturaDaRaiz = 4.6,
	escalaDaFase2 = 1.2,
	andar = 15,
	armadura = 0.5, -- com as placas fechadas, recebe só metade do dano
	danoExposto = 1.5, -- com o coração aberto, recebe 50% a mais
	tonto = 4.5,
	investida = { dano = 28, aviso = 1.05, velocidade = 92, distancia = 82, largura = 10 },
	cabecada = { dano = 16, danoFinal = 22, aviso = 0.6, alcance = 17, angulo = 80 },
	pisao = { dano = 22, aviso = 0.9, raio = 13, velocidade = 36, alcance = 44, danoDaOnda = 16, altura = 5 },
	chuva = { dano = 18, aviso = 1.1, raio = 7 },
	fissura = { dano = 18, aviso = 0.8, velocidade = 62, alcance = 62, largura = 6 },
	rastro = { dano = 6, raio = 5, vida = 4 },
}

Config.Kira = {
	titulo = "Kira, a Kitsune da Lua Branca",
	frase = "“A lua revela a verdade.”",
	tamanho = 4,
	vida = 1400,
	vidaPorJogadorExtra = 0.6,
	centro = Vector3.new(-278, 0.2, 662),
	frente = Vector3.new(1, 0, 0),
	raioDaArena = 45,
	alturaDaRaiz = 4.6,
	escalaDaFase2 = 1.3,
	andar = 24,
	lancas = { dano = 11, voo = 0.6, raio = 4, intervalo = 0.16 },
	geada = { dano = 14, aviso = 1.1, raio = 8, lento = 2.2 },
	danca = { dano = 16, aviso = 0.45, velocidade = 135, distancia = 40, largura = 7 },
	luar = { dano = 12, aviso = 1.1, duracao = 5.5, giro = 0.62, alcance = 46, largura = 2.4 },
	espelhos = { copias = 3, tempo = 4.5, danoBase = 10, danoPorCopia = 7, raio = 10, tonta = 3 },
}

-- Maestria: quatro conquistas por chefe, cada uma com um título. As quatro juntas dão a "Completa".
-- "rapida" é o tempo máximo em segundos, com o chefe já de pé. Estimativa: ajustar jogando.
Config.Maestria = {
	chefes = { "Koda", "Kira", "Iron", "Tenryu" },
	conquistas = { "Vitoria", "SemCair", "Sozinho", "Rapida" },
	rapida = { Koda = 90, Kira = 100, Iron = 150, Tenryu = 210 } :: { [string]: number },
}

-- Chefe final do protótipo. A luta alterna voo e cabeça no chão, exposta.
Config.Tenryu = {
	titulo = "Tenryū, o Dragão Primordial",
	frase = "“O tempo escolhe quem merece continuar.”",
	tamanho = 6,
	vida = 2600,
	vidaPorJogadorExtra = 0.6,
	centro = Vector3.new(2, 0.2, 2),
	frente = Vector3.new(0, 0, 1),
	raioDaArena = 52,
	alturaDaRaiz = 6,
	andar = 0,
	altura = 17,
	descanso = 4.2, -- segundos com a cabeça no chão
	sopro = { dano = 9, aviso = 1.1, duracao = 2.6, alcance = 78, angulo = 86, largura = 5.5, intervalo = 0.35 },
	rasante = { dano = 24, aviso = 1.0, velocidade = 92, largura = 14, brasa = 5, vidaDaBrasa = 5 },
	meteoros = { dano = 18, aviso = 1.15, raio = 7, porOnda = 4 },
	cerco = { dano = 8, intervalo = 0.45, tempo = 3.6, ate = 16, aviso = 1.0, danoFinal = 30 },
	chifres = { dano = 13, golpes = 9, aviso = 0.62, espera = 0.34, raio = 5 },
	relogio = { dano = 14, aviso = 1.3, duracao = 7, largura = 2.8, ponteiros = { { giro = 0.95, tamanho = 49 }, { giro = -0.42, tamanho = 33 } } },
}

-- O kit viaja como texto num atributo do jogador: "BolaDeFogo,AsasDeBrasa,...".
function Config.lerKit(jogador: Instance): (string, { string })
	local magia = (jogador:GetAttribute("Magia") :: string?) or "Fogo"
	local kit = jogador:GetAttribute("Kit") :: string?
	return magia, if kit then string.split(kit, ",") else Config.Magias[magia].inicial
end

-- Kit certo: 4 normais diferentes e 1 suprema, todas da mesma magia.
function Config.kitValido(magia: string, kit: { string }): boolean
	local dados = Config.Magias[magia]
	if not dados or #kit ~= 5 then
		return false
	end
	for i, id in kit do
		if not table.find(dados.habilidades, id) or table.find(kit, id) ~= i or Config.Habilidades[id].suprema ~= (i == 5) then
			return false
		end
	end
	return true
end

function Config.kitTem(jogador: Instance, id: string): boolean
	local magia, kit = Config.lerKit(jogador)
	return Config.Magias[magia].basico == id or table.find(kit, id) ~= nil
end

function Config.bonusDoCombo(acertos: number): number
	for _, faixa in Config.Combo.Faixas do
		if acertos >= faixa.acertos then
			return faixa.bonus
		end
	end
	return 0
end

return Config
