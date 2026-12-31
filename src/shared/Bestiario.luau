--!strict
-- Bichos e itens: todos os números da caça ficam aqui.

local Bestiario = {}

-- aviso: tempo da marca no chão antes do golpe. alcance: distância em que ele começa o golpe.
export type Golpe = {
	tipo: string, dano: number, aviso: number, recarga: number, alcance: number,
	raio: number?, largura: number?, angulo: number?, distancia: number?, velocidade: number?, tiros: number?, duracao: number?,
	lento: number?, mana: number?, voo: number?,
}
export type Bicho = {
	nome: string, item: string, vida: number, andar: number, correr: number, vista: number, quantos: number,
	raiz: Vector3, golpe: Golpe?, voa: boolean?, bando: boolean?, cor: Color3, escala: number?,
	armadura: number?, explode: boolean?, refaz: boolean?, fecha: boolean?, some: boolean?,
}

local c = Color3.fromRGB
Bestiario.bichos = {
	-- Aokiri
	Chochin = { nome = "Chochin", item = "PapelEncantado", vida = 90, andar = 7, correr = 17, vista = 42, quantos = 6, raiz = Vector3.new(4.6, 6.4, 4.6), cor = c(255, 150, 70),
		golpe = { tipo = "salto", dano = 11, aviso = 0.65, recarga = 2, alcance = 20, raio = 6.5, voo = 0.45 } },
	SapoSino = { nome = "Sapo-Sino", item = "BronzeAntigo", vida = 150, andar = 6, correr = 15, vista = 38, quantos = 5, raiz = Vector3.new(6, 5, 7), cor = c(214, 164, 92),
		golpe = { tipo = "onda", dano = 13, aviso = 0.9, recarga = 2.8, alcance = 11, raio = 14, lento = 1.4 } },
	BuleZangado = { nome = "Bule Zangado", item = "PorcelanaTrincada", vida = 105, andar = 9, correr = 23, vista = 44, quantos = 6, raiz = Vector3.new(5, 6, 6), cor = c(255, 170, 110),
		golpe = { tipo = "jato", dano = 12, aviso = 0.6, recarga = 2.4, alcance = 14, angulo = 46, distancia = 18 } },
	-- Shizume
	Musgorro = { nome = "Musgorro", item = "MusgoVivo", vida = 60, andar = 8, correr = 19, vista = 40, quantos = 8, raiz = Vector3.new(4, 4.4, 4), cor = c(170, 220, 90), bando = true, explode = true,
		golpe = { tipo = "salto", dano = 8, aviso = 0.55, recarga = 2.2, alcance = 15, raio = 5, voo = 0.4 } },
	JavaliDePedra = { nome = "Javali de Pedra", item = "PresaDeRocha", vida = 230, andar = 7, correr = 16, vista = 34, quantos = 4, raiz = Vector3.new(5, 6.4, 9), cor = c(210, 180, 130),
		golpe = { tipo = "investida", dano = 20, aviso = 0.85, recarga = 3.2, alcance = 32, largura = 7, distancia = 46, velocidade = 72 } },
	FungoAndarilho = { nome = "Fungo Andarilho", item = "ChapeuDeFungo", vida = 130, andar = 5, correr = 12, vista = 40, quantos = 5, raiz = Vector3.new(5, 6.6, 5), cor = c(190, 130, 230),
		golpe = { tipo = "nuvem", dano = 4, aviso = 0.8, recarga = 4, alcance = 24, raio = 9, duracao = 3.5, lento = 0.8 } },
	-- Mizukage
	CaranguejoAltar = { nome = "Caranguejo-Altar", item = "PedraCoral", vida = 220, andar = 6, correr = 14, vista = 34, quantos = 5, raiz = Vector3.new(8, 6, 7), cor = c(255, 140, 110), fecha = true,
		golpe = { tipo = "leque", dano = 16, aviso = 0.65, recarga = 2.2, alcance = 11, angulo = 110, distancia = 13 } },
	LumeAbissal = { nome = "Lume-Abissal", item = "IscaLuminosa", vida = 110, andar = 6, correr = 13, vista = 46, quantos = 5, raiz = Vector3.new(5, 6, 6), cor = c(130, 250, 255), voa = true,
		golpe = { tipo = "tiro", dano = 12, aviso = 0.7, recarga = 2.4, alcance = 40, tiros = 1, velocidade = 46, raio = 2.4 } },
	AfogadoDeConcha = { nome = "Afogado de Concha", item = "PlacaSubmersa", vida = 180, andar = 7, correr = 17, vista = 40, quantos = 5, raiz = Vector3.new(4.4, 8, 3.4), cor = c(120, 236, 236),
		golpe = { tipo = "linha", dano = 17, aviso = 0.6, recarga = 2, alcance = 14, largura = 5, distancia = 18 } },
	-- Raikō
	BodeTrovao = { nome = "Bode-Trovão", item = "ChifreCarregado", vida = 190, andar = 9, correr = 21, vista = 38, quantos = 5, raiz = Vector3.new(4.4, 7, 7), cor = c(150, 220, 255),
		golpe = { tipo = "investida", dano = 18, aviso = 0.75, recarga = 2.8, alcance = 36, largura = 6.5, distancia = 44, velocidade = 84 } },
	GolemDeCristal = { nome = "Golem de Cristal", item = "CristalDeTrovao", vida = 300, andar = 5, correr = 11, vista = 38, quantos = 3, raiz = Vector3.new(8, 10, 6), cor = c(170, 210, 255), refaz = true,
		golpe = { tipo = "onda", dano = 24, aviso = 1, recarga = 3, alcance = 12, raio = 15 } },
	CorvoDeTempestade = { nome = "Corvo de Tempestade", item = "PenaCarregada", vida = 95, andar = 10, correr = 20, vista = 52, quantos = 6, raiz = Vector3.new(5, 5, 6), cor = c(150, 222, 255), voa = true,
		golpe = { tipo = "raio", dano = 15, aviso = 0.85, recarga = 2.6, alcance = 38, raio = 6 } },
	-- Kurai
	LoboDeTinta = { nome = "Lobo de Tinta", item = "TintaDensa", vida = 115, andar = 9, correr = 25, vista = 46, quantos = 6, raiz = Vector3.new(4, 6, 8), cor = c(120, 110, 160), bando = true, some = true,
		golpe = { tipo = "bote", dano = 13, aviso = 0.45, recarga = 2, alcance = 14, largura = 5, distancia = 17, velocidade = 80 } },
	DevoraSopro = { nome = "Devora-Sopro", item = "ResiduoDeEssencia", vida = 170, andar = 6, correr = 14, vista = 42, quantos = 4, raiz = Vector3.new(6, 7, 6), cor = c(190, 90, 255), voa = true,
		golpe = { tipo = "onda", dano = 10, aviso = 0.95, recarga = 3, alcance = 12, raio = 15, mana = 25 } },
	EscorpiaoDeObsidiana = { nome = "Escorpião de Obsidiana", item = "ObsidianaViva", vida = 170, andar = 7, correr = 16, vista = 36, quantos = 4, raiz = Vector3.new(6.4, 5, 8), cor = c(255, 130, 60), armadura = 0.4,
		golpe = { tipo = "raio", dano = 21, aviso = 0.8, recarga = 2.6, alcance = 13, raio = 5 } },
	-- Hikari
	SentinelaDePapel = { nome = "Sentinela de Papel", item = "SeloDeLuz", vida = 150, andar = 7, correr = 15, vista = 42, quantos = 5, raiz = Vector3.new(4.4, 9, 3.6), cor = c(255, 236, 200),
		golpe = { tipo = "tiro", dano = 9, aviso = 0.65, recarga = 2.4, alcance = 38, tiros = 3, velocidade = 62, raio = 1.9 } },
	LeaoAstrolabio = { nome = "Leão-Astrolábio", item = "EngrenagemEstelar", vida = 290, andar = 8, correr = 18, vista = 36, quantos = 3, raiz = Vector3.new(5, 7, 9), cor = c(255, 214, 130),
		golpe = { tipo = "onda", dano = 20, aviso = 0.85, recarga = 2.6, alcance = 12, raio = 16 } },
	MariposaEspelho = { nome = "Mariposa-Espelho", item = "PoDeEspelho", vida = 80, andar = 8, correr = 24, vista = 0, quantos = 6, raiz = Vector3.new(5, 4.4, 6), cor = c(190, 226, 255), voa = true },
} :: { [string]: Bicho }

-- Depois de quanto tempo outro nasce no lugar do que caiu.
Bestiario.renascer = { 22, 34 }
-- Chance de soltar o item, e de soltar um a mais. Quem não ganhou numa vez ganha na próxima.
Bestiario.chance = 0.7
Bestiario.chanceDeDois = 0.2
Bestiario.madeira = { segurar = 1.6, espera = 75 }

export type Item = { nome: string, regiao: string, tipo: string, cor: Color3, de: string, uso: string }
local function nucleo(nome: string, regiao: string, cor: Color3, de: string, uso: string): Item
	return { nome = nome, regiao = regiao, tipo = "Núcleo", cor = cor, de = de, uso = uso }
end
local function material(nome: string, regiao: string, cor: Color3, de: string): Item
	return { nome = nome, regiao = regiao, tipo = "Material", cor = cor, de = de, uso = "Serve para o punho da varinha." }
end
local function madeira(nome: string, regiao: string, cor: Color3, uso: string): Item
	return { nome = nome, regiao = regiao, tipo = "Madeira", cor = cor, de = "Árvore rara de " .. nome, uso = "Varinha com " .. uso .. "." }
end
Bestiario.itens = {
	BambuVelho = madeira("Bambu-Velho", "Aokiri", c(206, 214, 110), "mais vida"),
	PapelEncantado = material("Papel encantado", "Aokiri", c(255, 150, 100), "Chochin"),
	BronzeAntigo = nucleo("Bronze antigo", "Aokiri", c(206, 154, 84), "Sapo-Sino", "O primeiro golpe em cada inimigo o deixa lento."),
	PorcelanaTrincada = material("Porcelana trincada", "Aokiri", c(226, 236, 244), "Bule Zangado"),
	RaizMae = madeira("Raiz-Mãe", "Shizume", c(170, 214, 96), "mais cura"),
	MusgoVivo = nucleo("Musgo vivo", "Shizume", c(134, 196, 86), "Musgorro", "Fora de combate, a vida volta mais rápido."),
	PresaDeRocha = material("Presa de rocha", "Shizume", c(226, 214, 190), "Javali de Pedra"),
	ChapeuDeFungo = material("Chapéu de fungo", "Shizume", c(178, 116, 220), "Fungo Andarilho"),
	MadeiraDeNaufragio = madeira("Madeira de Naufrágio", "Mizukage", c(170, 124, 88), "mais mana"),
	PedraCoral = material("Pedra coral", "Mizukage", c(255, 140, 130), "Caranguejo-Altar"),
	IscaLuminosa = nucleo("Isca luminosa", "Mizukage", c(130, 250, 255), "Lume-Abissal", "Projéteis seguem levemente o alvo."),
	PlacaSubmersa = material("Placa submersa", "Mizukage", c(110, 166, 160), "Afogado de Concha"),
	CedroPartido = madeira("Cedro Partido", "Raiko", c(196, 124, 90), "mana que volta mais rápido"),
	ChifreCarregado = nucleo("Chifre carregado", "Raiko", c(214, 130, 80), "Bode-Trovão", "A cada cinco acertos, solta uma faísca."),
	CristalDeTrovao = material("Cristal de trovão", "Raiko", c(150, 210, 255), "Golem de Cristal"),
	PenaCarregada = material("Pena carregada", "Raiko", c(110, 140, 210), "Corvo de Tempestade"),
	EbanoDaNoite = madeira("Ébano da Noite", "Kurai", c(110, 84, 150), "mais poder mágico"),
	TintaDensa = nucleo("Tinta densa", "Kurai", c(90, 86, 130), "Lobo de Tinta", "Usar mobilidade deixa você difícil de ver por um instante."),
	ResiduoDeEssencia = material("Resíduo de essência", "Kurai", c(190, 90, 255), "Devora-Sopro"),
	ObsidianaViva = material("Obsidiana viva", "Kurai", c(255, 130, 60), "Escorpião de Obsidiana"),
	SalgueiroEstelar = madeira("Salgueiro Estelar", "Hikari", c(200, 214, 255), "mais armadura"),
	SeloDeLuz = material("Selo de luz", "Hikari", c(255, 236, 190), "Sentinela de Papel"),
	EngrenagemEstelar = material("Engrenagem estelar", "Hikari", c(230, 186, 100), "Leão-Astrolábio"),
	PoDeEspelho = nucleo("Pó de espelho", "Hikari", c(190, 226, 255), "Mariposa-Espelho", "De tempos em tempos, reflete um projétil."),
} :: { [string]: Item }

-- Ordem na mochila, por região: a madeira primeiro.
Bestiario.ordem = {
	{ regiao = "Aokiri", itens = { "BambuVelho", "PapelEncantado", "BronzeAntigo", "PorcelanaTrincada" } },
	{ regiao = "Shizume", itens = { "RaizMae", "MusgoVivo", "PresaDeRocha", "ChapeuDeFungo" } },
	{ regiao = "Mizukage", itens = { "MadeiraDeNaufragio", "PedraCoral", "IscaLuminosa", "PlacaSubmersa" } },
	{ regiao = "Raiko", itens = { "CedroPartido", "ChifreCarregado", "CristalDeTrovao", "PenaCarregada" } },
	{ regiao = "Kurai", itens = { "EbanoDaNoite", "TintaDensa", "ResiduoDeEssencia", "ObsidianaViva" } },
	{ regiao = "Hikari", itens = { "SalgueiroEstelar", "SeloDeLuz", "EngrenagemEstelar", "PoDeEspelho" } },
}
Bestiario.limite = 999

return Bestiario
