--!strict
-- Nome, frase e clima de cada lugar do mundo. Cores de 0 a 255.

export type Clima = {
	nome: string,
	frase: string,
	hora: number,
	brilho: number,
	ambiente: Color3,
	nevoa: Color3,
	fundo: Color3,
	densidade: number,
	bruma: number,
	nuvem: Color3,
	cobertura: number,
	agua: Color3,
	grama: Color3,
	grama2: Color3,
	particula: string,
}

local c = Color3.fromRGB

local Regioes: { [string]: Clima } = {
	Aokiri = { nome = "Aokiri", frase = "O vale de névoa, bambu e lanternas", hora = 16.6, brilho = 2.6, ambiente = c(118, 132, 138), nevoa = c(200, 220, 214), fundo = c(120, 150, 160), densidade = 0.34, bruma = 1.7, nuvem = c(240, 236, 226), cobertura = 0.5, agua = c(92, 164, 166), grama = c(108, 146, 76), grama2 = c(92, 130, 64), particula = "folhas" },
	Shizume = { nome = "Shizume", frase = "A floresta gigante que se fecha", hora = 13.2, brilho = 2, ambiente = c(88, 112, 92), nevoa = c(116, 150, 120), fundo = c(50, 84, 62), densidade = 0.44, bruma = 2.2, nuvem = c(190, 206, 190), cobertura = 0.7, agua = c(70, 110, 84), grama = c(86, 124, 58), grama2 = c(70, 108, 48), particula = "vagalumes" },
	Mizukage = { nome = "Mizukage", frase = "As ilhas sobre as ruínas afundadas", hora = 7.1, brilho = 2.6, ambiente = c(130, 150, 170), nevoa = c(226, 214, 198), fundo = c(90, 140, 180), densidade = 0.28, bruma = 1.2, nuvem = c(255, 226, 204), cobertura = 0.45, agua = c(30, 140, 164), grama = c(112, 156, 82), grama2 = c(96, 140, 72), particula = "maresia" },
	Raiko = { nome = "Raikō", frase = "As montanhas da tempestade que não acaba", hora = 17.7, brilho = 1.5, ambiente = c(98, 112, 146), nevoa = c(96, 110, 146), fundo = c(36, 44, 74), densidade = 0.36, bruma = 1.8, nuvem = c(70, 78, 104), cobertura = 0.95, agua = c(70, 110, 150), grama = c(86, 122, 88), grama2 = c(78, 112, 80), particula = "chuva" },
	Kurai = { nome = "Kurai", frase = "O reino da escuridão e dos clãs Oni", hora = 18.05, brilho = 1.6, ambiente = c(128, 98, 126), nevoa = c(120, 50, 62), fundo = c(44, 16, 40), densidade = 0.35, bruma = 2.1, nuvem = c(120, 50, 66), cobertura = 0.75, agua = c(86, 30, 92), grama = c(96, 60, 62), grama2 = c(84, 50, 56), particula = "brasas" },
	Hikari = { nome = "Hikari", frase = "O reino da luz, dos observatórios e dos arquivos", hora = 10.2, brilho = 2.8, ambiente = c(150, 156, 170), nevoa = c(236, 234, 224), fundo = c(130, 170, 224), densidade = 0.25, bruma = 1, nuvem = c(255, 252, 244), cobertura = 0.4, agua = c(90, 150, 220), grama = c(134, 170, 92), grama2 = c(118, 156, 82), particula = "luzes" },
	Origem = { nome = "Santuário da Origem", frase = "Seis selos, um para cada Escama da Realidade", hora = 17.5, brilho = 2.1, ambiente = c(134, 116, 128), nevoa = c(206, 160, 142), fundo = c(92, 62, 84), densidade = 0.3, bruma = 1.6, nuvem = c(246, 190, 160), cobertura = 0.6, agua = c(92, 164, 166), grama = c(108, 146, 76), grama2 = c(92, 130, 64), particula = "brasas" },
	ProvaKoda = { nome = "A prova de Koda", frase = "Achar o caminho", hora = 16.6, brilho = 2.6, ambiente = c(118, 132, 138), nevoa = c(200, 220, 214), fundo = c(120, 150, 160), densidade = 0.34, bruma = 1.7, nuvem = c(240, 236, 226), cobertura = 0.5, agua = c(92, 164, 166), grama = c(108, 146, 76), grama2 = c(92, 130, 64), particula = "folhas" },
	ProvaKira = { nome = "A prova de Kira", frase = "Ver o que é verdade", hora = 6.3, brilho = 1.7, ambiente = c(118, 132, 138), nevoa = c(196, 212, 240), fundo = c(120, 150, 160), densidade = 0.34, bruma = 1.7, nuvem = c(240, 236, 226), cobertura = 0.5, agua = c(92, 164, 166), grama = c(108, 146, 76), grama2 = c(92, 130, 64), particula = "luzes" },
	ProvaIron = { nome = "A prova de Iron", frase = "Não cair", hora = 17.6, brilho = 2.6, ambiente = c(118, 132, 138), nevoa = c(226, 190, 164), fundo = c(120, 150, 160), densidade = 0.34, bruma = 1.7, nuvem = c(240, 236, 226), cobertura = 0.5, agua = c(92, 164, 166), grama = c(108, 146, 76), grama2 = c(92, 130, 64), particula = "brasas" },
}

return Regioes
