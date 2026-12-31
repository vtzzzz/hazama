--!strict
-- Textos do Livro de Magias. Os números vêm do Config, para nunca ficarem velhos.

local Config = require(script.Parent.Config)

export type Pagina = { nome: string, origem: string, passiva: string }
export type Ficha = { comoUsar: string, combina: string, numeros: { { string } } }

local Textos = {}

Textos.Paginas = {
	Fogo = { nome = "Fogo", origem = "Legado de Shinden, a força da natureza que mais assusta e mais aquece.", passiva = "Quase todo golpe deixa o alvo queimando por alguns segundos." },
	Trovao = { nome = "Trovão", origem = "Legado de Shinden, a sua maior afinidade.", passiva = "Três golpes no mesmo alvo soltam uma Descarga extra." },
	Gelo = { nome = "Gelo", origem = "Legado de Shinden, a força que faz tudo parar.", passiva = "Cada golpe acumula Frio. Com o Frio cheio, o alvo congela por um instante." },
} :: { [string]: Pagina }

local function n(valor: number): string
	return if valor % 1 == 0 then tostring(valor) else (string.gsub(string.format("%.1f", valor), "%.", ","))
end
local function pct(valor: number): string
	return "+" .. n(valor * 100) .. "%"
end

local C = Config
local T = Config.Trovao
local G = Config.Gelo
Textos.Fichas = {
	Centelha = { comoUsar = "Segure o clique para atirar sem parar. A cada quatro tiros, sai um forte que deixa queimando.", combina = "Preenche o tempo entre as habilidades e mantém o combo vivo.", numeros = { { "Dano", n(C.Centelha.dano) }, { "Quarto tiro", n(C.Centelha.danoForte) } } },
	BolaDeFogo = { comoUsar = "Segure até a barra encher e solte. Com a bola no ar, aperte de novo para explodi-la perto do alvo, mesmo sem acertar em cheio.", combina = "Atire através do Muro de Chamas para ganhar força.", numeros = { { "Dano", n(C.BolaDeFogo.dano) .. " a " .. n(C.BolaDeFogo.danoCheio) }, { "Explosão", n(C.BolaDeFogo.area) .. " a " .. n(C.BolaDeFogo.areaCheia) .. " studs" }, { "Chão em brasa", n(C.BolaDeFogo.brasa.duracao) .. " s" } } },
	RugidoDoLeao = { comoUsar = "Mire e aperte. O leão inspira por meio segundo e cospe fogo para a frente. Fique perto: ele cobre um leque largo, mas não vai longe.", combina = "Prenda o inimigo com as Correntes antes, para ele não sair do leque.", numeros = { { "Dano total", n(C.RugidoDoLeao.dano * C.RugidoDoLeao.golpes + C.RugidoDoLeao.danoFinal) }, { "Alcance", n(C.RugidoDoLeao.alcance) .. " studs" } } },
	RedemoinhosDeFogo = { comoUsar = "Três redemoinhos saem em leque e correm pelo chão. Todo inimigo no caminho queima.", combina = "Se passarem pelo Muro de Chamas, ficam 50% maiores e mais fortes.", numeros = { { "Dano por golpe", n(C.Redemoinhos.dano) }, { "Duração", n(C.Redemoinhos.duracao) .. " s" } } },
	CorrentesArdentes = { comoUsar = "Prende todos em volta de você. Os presos causam menos dano e recebem mais.", combina = "Quem já estava queimando leva uma detonação extra. Queime primeiro, prenda depois.", numeros = { { "Dano", n(C.CorrentesArdentes.dano) }, { "Detonação", "+" .. n(C.CorrentesArdentes.detonar) }, { "Alcance", n(C.CorrentesArdentes.raio) .. " studs" } } },
	MuroDeChamas = { comoUsar = "Segure a tecla para escolher o lugar, gire com o botão direito e solte para erguer.", combina = "Seus tiros que atravessam o muro ficam mais fortes, e os redemoinhos crescem.", numeros = { { "Dano por golpe", n(C.MuroDeChamas.dano) }, { "Reforço nos tiros", pct(C.MuroDeChamas.reforco) }, { "Duração", n(C.MuroDeChamas.duracao) .. " s" } } },
	AsasDeBrasa = { comoUsar = "O primeiro toque faz você voar. O segundo mergulha na mira e explode.", combina = "No ar você causa mais dano: atire bolas de fogo de cima.", numeros = { { "Mergulho", n(C.AsasDeBrasa.dano) }, { "Dano no ar", pct(C.AsasDeBrasa.bonusNoAr) }, { "Voo", n(C.AsasDeBrasa.voo) .. " s" } } },
	EscudoDaFenix = { comoUsar = "Absorve golpes e cura você enquanto durar. Aperte de novo para explodir na hora certa, ou espere o fim.", combina = "Quanto mais escudo sobrar, mais forte é a explosão. Entre no meio dos inimigos antes de estourar.", numeros = { { "Escudo", n(C.EscudoDaFenix.escudo) }, { "Cura até", n(C.EscudoDaFenix.cura * (C.EscudoDaFenix.duracao / C.EscudoDaFenix.intervalo - 1)) }, { "Explosão", n(C.EscudoDaFenix.dano) .. " a " .. n(C.EscudoDaFenix.dano + C.EscudoDaFenix.escudo * C.EscudoDaFenix.danoPorEscudo) } } },
	SolCaido = { comoUsar = "Segure para marcar o chão e solte. Você fica parado puxando o sol, então escolha bem a hora.", combina = "Causa mais dano em quem está queimando. Prenda com as Correntes antes.", numeros = { { "Dano", n(C.SolCaido.dano) }, { "Se queimando", pct(C.SolCaido.bonusQueimando) }, { "Área", n(C.SolCaido.raio) .. " studs" } } },
	Encarnacao = { comoUsar = "Seu corpo fica envolto em chamas. Elas queimam quem chega perto, e o dano de tudo cresce a cada 2 segundos.", combina = "Use no começo da luta longa e solte as outras habilidades no fim, quando o bônus está no máximo.", numeros = { { "Duração", n(C.Encarnacao.duracao) .. " s" }, { "Bônus de dano", pct(C.Encarnacao.bonus) .. " a " .. pct(C.Encarnacao.bonus + C.Encarnacao.porPasso * (C.Encarnacao.duracao / C.Encarnacao.passo - 1)) } } },
	Faisca = { comoUsar = "Segure o clique. O raio acerta na hora, sem precisar calcular a distância.", combina = "Ótima para juntar os três golpes da Descarga.", numeros = { { "Dano", n(T.faisca.dano) }, { "Descarga", n(T.descarga.dano) } } },
	FeraDoTrovao = { comoUsar = "Aperte antes de entrar na briga. Enquanto durar, você corre mais e cada golpe vale por dois na contagem da Descarga.", combina = "Com ela ativa, as quatro lanças soltam duas Descargas seguidas.", numeros = { { "Duração", n(T.furia.duracao) .. " s" }, { "Dano", pct(T.furia.bonus) }, { "Velocidade", pct(T.furia.velocidade - 1) } } },
	NuvemDeTempestade = { comoUsar = "Segure para marcar o centro e solte. O céu leva um segundo para fechar. Os raios caem na área toda e procuram inimigos.", combina = "Prenda os inimigos embaixo dela com o Fio, ou puxe todos com a Polaridade.", numeros = { { "Dano por raio", n(T.nuvem.dano) }, { "Golpe final", n(T.nuvem.danoFinal) }, { "Área", n(T.nuvem.raio) .. " studs" } } },
	ArcoEletrico = { comoUsar = "Toque para atirar rápido ou segure até a barra encher. A flecha não para no primeiro inimigo.", combina = "Espere os inimigos se alinharem, ou junte todos com a Teia.", numeros = { { "Dano", n(T.arco.dano) .. " a " .. n(T.arco.danoCheio) }, { "Flechas", "1 a 3" } } },
	RaioPerseguidor = { comoUsar = "Mire perto do inimigo e aperte. A esfera faz a curva sozinha.", combina = "Boa para começar: paralisa, e você emenda as Lanças.", numeros = { { "Dano", n(T.perseguidor.dano) }, { "Paralisa", n(T.perseguidor.paralisa) .. " s" } } },
	PassosRelampago = { comoUsar = "Ande para o lado que quiser e aperte. Você tem três avanços e alguns segundos para usar todos.", combina = "Atravesse um golpe do boss: por um instante você não leva dano.", numeros = { { "Dano por avanço", n(T.passos.dano) }, { "Distância", n(T.passos.distancia) .. " studs" }, { "Avanços", n(T.passos.quantos) } } },
	LancasEletricas = { comoUsar = "O primeiro toque cria as quatro lanças. Cada toque seguinte arremessa uma. Elas esperam por você, ficam cravadas e estouram.", combina = "Use a Sobrecarga antes da primeira lança.", numeros = { { "Dano por lança", n(T.lancas.dano) }, { "Estouro", n(T.lancas.danoCravada) }, { "Esperam", n(T.lancas.janela) .. " s" } } },
	AneisDeRaio = { comoUsar = "Mire em um inimigo e aperte. Os anéis apertam aos poucos e estouram no fim.", combina = "Um alvo só, mas por mais tempo que a Teia. Guarde para o inimigo mais perigoso.", numeros = { { "Dano total", n(T.aneis.dano + T.aneis.danoPorPulso * T.aneis.pulsos + T.aneis.danoFinal) }, { "Paralisa", n(T.aneis.paralisa) .. " s" }, { "Em chefes", "até " .. n(T.paralisiaNoChefe.maximo) .. " s" } } },
	TeiaEletrica = { comoUsar = "Segure para escolher o lugar e solte. A rede cai do alto e prende todos os que estiverem embaixo.", combina = "Prenda o grupo e solte o Arco cheio ou a Ruptura.", numeros = { { "Dano total", n(T.teia.dano + T.teia.danoPorPulso * T.teia.pulsos) }, { "Imobiliza", n(T.teia.paralisa) .. " s" }, { "Em chefes", "até " .. n(T.paralisiaNoChefe.maximo) .. " s" } } },
	RupturaDoTrovao = { comoUsar = "Segure para marcar o chão e solte. O raio cai, e as fendas continuam abertas por alguns segundos.", combina = "Prenda os inimigos em cima das fendas, ou empurre a luta para lá.", numeros = { { "Impacto", n(T.ruptura.dano) }, { "Cada queda", n(T.ruptura.danoDaFenda) }, { "Fendas", n(T.ruptura.duracao) .. " s" } } },
	FioCondutor = { comoUsar = "Segure para escolher o primeiro ponto e solte. Mire no segundo lugar e aperte de novo. Sem o segundo toque, o fio se prende aos seus pés.", combina = "Estique o fio na frente de um chefe que investe, ou empurre inimigos contra ele.", numeros = { { "Dano por choque", n(T.fio.dano) }, { "Duração", n(T.fio.duracao) .. " s" }, { "Comprimento", "até " .. n(T.fio.alcance) } } },
	InversaoDePolaridade = { comoUsar = "O primeiro uso empurra. O seguinte puxa. O nome no painel mostra qual é a vez. Chefes não saem do lugar, só travam por um instante.", combina = "Puxe todos e solte as Orbes, ou empurre para cima do Fio.", numeros = { { "Dano", n(T.polaridade.dano) }, { "Alcance", n(T.polaridade.raio) .. " studs" } } },
	Sobrecarga = { comoUsar = "Aperte e acerte logo um golpe seu. Orbes, Fio e Nuvem não gastam a carga. Você perde vida por três segundos, acerte ou não.", combina = "No Raio em Cadeia, o triplo vale em todos os saltos. Lança e Polaridade triplicam em todos que atingirem.", numeros = { { "Próximo golpe", "x" .. n(T.sobrecarga.vezes) }, { "Você perde", n(T.sobrecarga.danoProprio * T.sobrecarga.tempoDoDano / T.sobrecarga.intervalo) .. " de vida" } } },
	OrbesEletricas = { comoUsar = "Aperte e vá para perto dos inimigos. As orbes giram sozinhas e acertam quem encostar.", combina = "Polaridade em modo puxar traz todos para dentro das orbes.", numeros = { { "Dano por choque", n(T.orbes.dano) }, { "Orbes", n(T.orbes.quantos) }, { "Duração", n(T.orbes.duracao) .. " s" } } },
	RaioEmCadeia = { comoUsar = "Mire em um inimigo: o raio salta para os que estiverem por perto, cada vez mais fraco.", combina = "Junte o grupo com a Polaridade em modo puxar.", numeros = { { "Dano", n(T.cadeia.dano) }, { "Alvos", "até " .. n(T.cadeia.pulos) }, { "Por salto", "-" .. n((1 - T.cadeia.queda) * 100) .. "%" } } },
	CampoEstatico = { comoUsar = "Segure para escolher o lugar. Quem ficar dentro leva choques e anda devagar.", combina = "A Sentença do Trovão causa mais dano em quem está no campo.", numeros = { { "Dano por choque", n(T.campo.dano) }, { "Duração", n(T.campo.duracao) .. " s" } } },
	GaiolaDeRaios = { comoUsar = "Segure para escolher o lugar. Quem tocar na grade leva choque, e no fim ela se fecha.", combina = "Boa contra inimigos que correm muito.", numeros = { { "Entrada", n(T.gaiola.dano) }, { "Grade", n(T.gaiola.danoDaGrade) }, { "Fechamento", n(T.gaiola.danoFinal) } } },
	PassoDoTrovao = { comoUsar = "Você teleporta na direção em que está andando e fere quem estiver no caminho.", combina = "Atravesse um golpe do boss: por um instante você não leva dano.", numeros = { { "Dano", n(T.passo.dano) }, { "Distância", n(T.passo.distancia) .. " studs" } } },
	SentencaDoTrovao = { comoUsar = "Segure para marcar o chão e solte. O raio cai depois de um instante.", combina = "Coloque o Campo Estático antes.", numeros = { { "Dano", n(T.sentenca.dano) }, { "No campo", pct(T.sentenca.bonusEstatico) } } },
	LascaDeGelo = { comoUsar = "Segure o clique para atirar sem parar. Insista no mesmo alvo: sem levar golpe por " .. n(G.frio.memoria) .. " segundos, ele perde o Frio.", combina = "Completa o Frio que as outras habilidades começaram.", numeros = { { "Dano", n(G.lasca.dano) }, { "Frio para congelar", n(G.frio.maximo) }, { "Congelado", n(G.frio.congela) .. " s" } } },
	EstacaDeGelo = { comoUsar = "Espere os inimigos se alinharem, mire e aperte. A estaca fura todos da linha e só para no cenário.", combina = "Quem está lento no Chão Congelado é mais fácil de acertar.", numeros = { { "Dano", n(G.estaca.dano) }, { "Frio", "+" .. n(G.estaca.frio) } } },
	NevascaCurta = { comoUsar = "Chegue perto, mire e aperte. O sopro acerta várias vezes quem ficar no leque à sua frente.", combina = "O sopro inteiro quase congela o alvo. Termine com a Lasca ou a Estaca.", numeros = { { "Dano total", n(G.nevasca.dano * G.nevasca.golpes) }, { "Frio total", "+" .. n(G.nevasca.frio * G.nevasca.golpes) }, { "Alcance", n(G.nevasca.alcance) .. " studs" } } },
	ChaoCongelado = { comoUsar = "Segure para escolher o lugar e solte. Quem ficar no gelo anda devagar, leva dano e acumula Frio.", combina = "Inimigos lentos demoram a sair: solte a Nevasca ou a Estaca enquanto isso.", numeros = { { "Dano por golpe", n(G.chao.dano) }, { "Duração", n(G.chao.duracao) .. " s" }, { "Área", n(G.chao.raio) .. " studs" } } },
	MuralhaGlacial = { comoUsar = "Segure para escolher o lugar, gire com o botão direito e solte. Atrás dela, os golpes acertam o gelo no seu lugar.", combina = "Seus tiros atravessam a muralha: fique atrás e use a Estaca.", numeros = { { "Vida", n(G.muralha.vida) }, { "Duração", n(G.muralha.duracao) .. " s" }, { "Dano ao nascer", n(G.muralha.dano) } } },
	TrilhaDeGelo = { comoUsar = "Mire para onde quer ir e aperte. Na pista você corre mais, mas demora a parar e a virar.", combina = "Inimigos em cima da pista levam dano e Frio. Atravesse o grupo e termine com a Nevasca.", numeros = { { "Velocidade", pct(G.trilha.velocidade - 1) }, { "Duração", n(G.trilha.duracao) .. " s" }, { "Dano por golpe", n(G.trilha.dano) } } },
	ArmaduraDeGeada = { comoUsar = "Aperte antes de levar o golpe. Enquanto durar, você recebe menos dano e quem bater em você acumula Frio.", combina = "Dá tempo de chegar perto e usar a Nevasca Curta ou o Zero Absoluto.", numeros = { { "Dano recebido", "-" .. n(G.armadura.reducao * 100) .. "%" }, { "Frio em quem bate", "+" .. n(G.armadura.frio) }, { "Duração", n(G.armadura.duracao) .. " s" } } },
	CoroaDeInverno = { comoUsar = "O primeiro toque cria as lanças. O segundo dispara todas na mira. Se o tempo acabar, elas saem sozinhas para a frente.", combina = "Congele o alvo antes: parado, ele recebe todas.", numeros = { { "Dano por lança", n(G.coroa.dano) }, { "Lanças", n(G.coroa.lancas) }, { "Esperam", n(G.coroa.duracao) .. " s" } } },
	ZeroAbsoluto = { comoUsar = "Entre no meio dos inimigos e aperte. O gelo estoura um instante depois, no lugar onde você estiver, e enche o Frio de todos.", combina = "Chegue pela Trilha de Gelo e use a Armadura de Geada para aguentar a carga.", numeros = { { "Dano", n(G.zero.dano) }, { "Carga", n(G.zero.espera) .. " s" }, { "Área", n(G.zero.raio) .. " studs" } } },
} :: { [string]: Ficha }

-- Títulos da Maestria. O livro só mostra os que o jogador já ganhou, e nenhum explica a luta.
Textos.Titulos = {
	Koda = { Vitoria = "Passo na Bruma", SemCair = "Névoa Intacta", Sozinho = "Eco Solitário", Rapida = "Vento da Manhã", Completa = "Voz das Brumas" },
	Kira = { Vitoria = "Sob a Lua Branca", SemCair = "Neve sem Pegadas", Sozinho = "Lua Solitária", Rapida = "Estrela Cadente", Completa = "Décima Cauda" },
	Iron = { Vitoria = "Marca de Ferro", SemCair = "Aço sem Trinca", Sozinho = "Contra o Colosso", Rapida = "Martelo Veloz", Completa = "Alma da Fortaleza" },
	Tenryu = { Vitoria = "Olhar do Dragão", SemCair = "Chama que Não Apaga", Sozinho = "Diante do Eterno", Rapida = "À Frente do Tempo", Completa = "Herança Primordial" },
} :: { [string]: { [string]: string } }
Textos.Conquistas = {
	Vitoria = "Venceu",
	SemCair = "Venceu do começo ao fim sem cair",
	Sozinho = "Venceu sem ajuda",
	Rapida = "Venceu em pouco tempo",
	Completa = "Reuniu as quatro conquistas",
} :: { [string]: string }

-- "Koda.SemCair" vira o título escrito. Id que não existe mais devolve nil.
function Textos.titulo(id: string): string?
	local partes = string.split(id, ".")
	local doChefe = Textos.Titulos[partes[1]]
	return doChefe and doChefe[partes[2] or ""]
end

-- Magias que já têm desenho no documento, mas ainda não foram programadas.
-- Cada linha: nome, papel, é suprema?, o que faz.
export type Futura = { nome: string, origem: string, passiva: string, habilidades: { { any } } }
Textos.Futuras = {
	{ nome = "Água", origem = "legado de Shinden.", passiva = "acertar habilidades seguidas aumenta aos poucos a força da próxima, como uma maré.", habilidades = {
		{ "Jato Cortante", "Dano", false, "Linha de água de longo alcance." },
		{ "Bolhas Explosivas", "Dano", false, "Três bolhas lentas que estouram ao toque." },
		{ "Grande Maré", "Dano", true, "Onda que varre tudo à sua frente." },
		{ "Redemoinho", "Controle", false, "Puxa inimigos para o centro." },
		{ "Prisão de Bolha", "Controle", false, "Ergue um inimigo no ar por um instante." },
		{ "Dilúvio", "Controle", true, "Alaga a área: inimigos lentos, aliados rápidos." },
		{ "Correnteza", "Suporte", false, "Caminho de água que acelera aliados." },
		{ "Fonte Clara", "Suporte", false, "Poça que devolve mana a quem pisa nela." },
		{ "Maré Alta", "Suporte", true, "Reduz a recarga das habilidades do grupo por um tempo." },
		{ "Véu de Chuva", "Proteção", false, "Cura leve e contínua em área." },
		{ "Escudo de Água", "Proteção", false, "Protege um aliado e empurra inimigos quando estoura." },
		{ "Ventre do Oceano", "Proteção", true, "Cúpula que absorve dano e cura com parte dele." },
	} },
	{ nome = "Vento", origem = "legado de Shinden.", passiva = "mover-se carrega o Vento; com a carga cheia, a próxima habilidade alcança mais longe.", habilidades = {
		{ "Foice de Ar", "Dano", false, "Lâmina que vai e volta." },
		{ "Rajadas", "Dano", false, "Sequência de tiros rápidos e fracos." },
		{ "Olho do Tufão", "Dano", true, "Tornado que anda e causa dano contínuo." },
		{ "Empurrão", "Controle", false, "Rajada que afasta inimigos." },
		{ "Vácuo", "Controle", false, "Junta inimigos num ponto." },
		{ "Céu Pesado", "Controle", true, "Derruba tudo o que voa e deixa inimigos lentos." },
		{ "Salto do Falcão", "Suporte", false, "Pulo alto com queda controlada." },
		{ "Vento a Favor", "Suporte", false, "Aumenta a velocidade do grupo." },
		{ "Asas do Bando", "Suporte", true, "O grupo inteiro ganha impulsos extras por um tempo." },
		{ "Cortina de Ar", "Proteção", false, "Desvia projéteis por instantes." },
		{ "Resgate", "Proteção", false, "Puxa um aliado até você." },
		{ "Calmaria", "Proteção", true, "Cancela projéteis na área e dá escudo ao grupo." },
	} },
	{ nome = "Sombra", origem = "domínio de Kurazane e de Kurai.", passiva = "atacar pelas costas ou sem ser visto causa mais dano.", habilidades = {
		{ "Garra Sombria", "Dano", false, "Golpe curto e forte à sua frente." },
		{ "Corvos de Tinta", "Dano", false, "Três projéteis que perseguem o alvo." },
		{ "Eclipse", "Dano", true, "A área escurece e as sombras atacam quem está dentro." },
		{ "Mãos do Chão", "Controle", false, "Sombras prendem os pés dos inimigos." },
		{ "Névoa Negra", "Controle", false, "Nuvem que reduz a visão dos inimigos." },
		{ "Fim da Noite", "Controle", true, "Impede inimigos de usar mobilidade por instantes." },
		{ "Mergulho na Sombra", "Suporte", false, "Você some e reaparece adiante." },
		{ "Pacto", "Suporte", false, "Troca parte da sua vida por mana." },
		{ "Manto da Noite", "Suporte", true, "Deixa o grupo invisível por poucos segundos." },
		{ "Sombra Dupla", "Proteção", false, "Um clone recebe os golpes no seu lugar." },
		{ "Drenar", "Proteção", false, "Causa dano e cura você com parte dele." },
		{ "Véu do Vazio", "Proteção", true, "O grupo recebe muito menos dano, mas causa menos." },
	} },
	{ nome = "Vida", origem = "domínio de Renju e de Shizume.", passiva = "curar um aliado também cura um pouco você.", habilidades = {
		{ "Espinho Vivo", "Dano", false, "Projétil que cresce e fere ao se soltar." },
		{ "Pétalas Cortantes", "Dano", false, "Leque de pétalas afiadas à sua frente." },
		{ "Ira da Floresta", "Dano", true, "Raízes gigantes rasgam o chão em linha." },
		{ "Raízes", "Controle", false, "Prende um inimigo no lugar." },
		{ "Pólen", "Controle", false, "Nuvem que deixa inimigos lentos e fracos." },
		{ "Jardim Fechado", "Controle", true, "Muralha viva que cerca a área." },
		{ "Semente da Coragem", "Suporte", false, "Um aliado ganha dano e velocidade." },
		{ "Trilha Verde", "Suporte", false, "Caminho que dá vida a quem o segue." },
		{ "Primavera", "Suporte", true, "Remove efeitos ruins e fortalece todo o grupo." },
		{ "Toque da Seiva", "Proteção", false, "Cura forte num único aliado." },
		{ "Casca", "Proteção", false, "Escudo que se regenera se não for atingido." },
		{ "Árvore-Mãe", "Proteção", true, "Árvore que cura o grupo enquanto estiver de pé." },
	} },
	{ nome = "Ferro", origem = "domínio de Gensai e de Aokiri: corpo, técnica e firmeza.", passiva = "ficar parado por um instante aumenta a sua resistência.", habilidades = {
		{ "Punho de Ferro", "Dano", false, "Um punho de metal avança e empurra." },
		{ "Lascas", "Dano", false, "Disparo espalhado de curta distância." },
		{ "Queda do Sino", "Dano", true, "Um sino gigante cai do céu." },
		{ "Correntes", "Controle", false, "Prende um inimigo a um ponto do chão." },
		{ "Ímã", "Controle", false, "Puxa inimigos para você." },
		{ "Portões de Aokiri", "Controle", true, "Dois portões se fecham sobre os inimigos." },
		{ "Forja", "Suporte", false, "Aliados ganham armadura e dano." },
		{ "Grito do Nome", "Suporte", false, "Provoca os inimigos e fortalece aliados, como no Nanori." },
		{ "Sino da Guerra", "Suporte", true, "Uma batida que fortalece e protege todo o grupo." },
		{ "Pele de Ferro", "Proteção", false, "Reduz muito o dano por instantes." },
		{ "Escudo Erguido", "Proteção", false, "Barreira à frente que protege quem está atrás." },
		{ "Último Bastião", "Proteção", true, "O grupo não pode cair por alguns segundos." },
	} },
	{ nome = "Abismo", origem = "domínio de Kaishin e de Mizukage: a pressão das profundezas.", passiva = "inimigos atingidos ficam Pressionados e recebem um pouco mais de dano.", habilidades = {
		{ "Esmagar", "Dano", false, "Coluna de pressão sobre um ponto." },
		{ "Dentes do Fundo", "Dano", false, "Mandíbulas de energia mordem à frente." },
		{ "Fossa", "Dano", true, "Um poço se abre e esmaga quem estiver nele." },
		{ "Peso", "Controle", false, "Deixa um alvo muito lento." },
		{ "Âncora", "Controle", false, "Prende você e um inimigo na mesma área." },
		{ "Profundeza", "Controle", true, "A gravidade da área aumenta: ninguém salta nem corre." },
		{ "Eco do Sonar", "Suporte", false, "Revela inimigos e pontos fracos." },
		{ "Corrente Profunda", "Suporte", false, "Puxa o grupo para longe do perigo." },
		{ "Memória do Mar", "Suporte", true, "Repete a última habilidade usada por um aliado." },
		{ "Casco", "Proteção", false, "Escudo grande e lento." },
		{ "Descompressão", "Proteção", false, "Transforma o dano recebido em empurrão." },
		{ "Sepulcro", "Proteção", true, "Protege um aliado por completo, mas ele não pode agir." },
	} },
	{ nome = "Estelar", origem = "domínio de Hoshin e de Hikari. Muito rara no sorteio.", passiva = "cada habilidade que acerta deixa uma estrela no lugar; três estrelas formam uma constelação, que fere inimigos e cura aliados dentro dela.", habilidades = {
		{ "Estrela Cadente", "Dano", false, "Projétil que cai em curva sobre o alvo." },
		{ "Traço de Luz", "Dano", false, "Linha que atravessa inimigos e liga as estrelas já marcadas." },
		{ "Chuva de Meteoros", "Dano", true, "Vários meteoros caem, um em cada estrela marcada." },
		{ "Órbita", "Controle", false, "Inimigos próximos giram em volta de um ponto." },
		{ "Peso da Lua", "Controle", false, "Área em que pulos e avanços ficam mais curtos." },
		{ "Horizonte Escuro", "Controle", true, "Um pequeno buraco negro puxa tudo para o centro." },
		{ "Estrela-Guia", "Suporte", false, "Marca um inimigo; o grupo causa mais dano nele." },
		{ "Salto Estelar", "Suporte", false, "Teleporte até uma das estrelas marcadas." },
		{ "Céu Aberto", "Suporte", true, "O grupo gasta menos mana e enxerga inimigos escondidos." },
		{ "Véu da Aurora", "Proteção", false, "Cortina de luz que reduz o dano de quem está atrás." },
		{ "Pó de Estrelas", "Proteção", false, "Cura leve que salta entre aliados próximos." },
		{ "Primeiro Brilho", "Proteção", true, "Escudo no grupo inteiro; ao acabar, vira cura." },
	} },
	{ nome = "Tempo", origem = "Tenryū, e nenhum Pilar. Lendária no sorteio.", passiva = "cada três habilidades usadas adiantam a recarga da próxima.", habilidades = {
		{ "Segundo Partido", "Dano", false, "Golpe que acerta agora e de novo um instante depois." },
		{ "Ponteiro", "Dano", false, "Lâmina de luz que gira ao seu redor, como a de um relógio." },
		{ "Hora Final", "Dano", true, "Marca inimigos; ao fim da contagem, parte do dano que sofreram se repete." },
		{ "Areia Lenta", "Controle", false, "Área em que inimigos e projéteis ficam lentos." },
		{ "Tropeço", "Controle", false, "O alvo volta para onde estava dois segundos antes." },
		{ "Instante Parado", "Controle", true, "Congela uma área por um momento curto. Em duelo, respeita o limite de meio segundo." },
		{ "Passo Adiantado", "Suporte", false, "Avanço que deixa você mais rápido por um tempo." },
		{ "Corda", "Suporte", false, "Adianta a recarga das habilidades de um aliado." },
		{ "Hora Dourada", "Suporte", true, "O grupo conjura e se move mais rápido por alguns segundos." },
		{ "Retorno", "Proteção", false, "Você volta à posição e à vida de três segundos antes." },
		{ "Adiar", "Proteção", false, "O dano que um aliado sofrer chega aos poucos, em vez de uma vez." },
		{ "Laço do Instante", "Proteção", true, "Se um aliado cair durante o efeito, volta ao momento em que ele começou. Uma vez por luta." },
	} },
} :: { Futura }

return Textos
