--!strict
-- Animação de corpo inteiro de cada habilidade. Cada pose é uma lista de
-- quadros; o Movimento mistura com o andar, então dá para lançar correndo.
--
-- Ângulos em radianos. Braços: x para a frente e para cima, z para fora
-- (direito positivo, esquerdo negativo). "rx" negativo inclina para a frente.

local Poses = {}

export type Valores = { [string]: number }
type Pose = { dura: number, quadros: { { any } } }

local CAMPOS = { "rx", "ry", "rz", "y", "cx", "cy", "dx", "dy", "dz", "dc", "ex", "ey", "ez", "ec", "pd", "pe", "jd", "je", "n" }

-- Cada quadro: { momento, valores }. O que falta vale o descanso.
local DESCANSO: Valores = { dx = 0.91, dc = 0.12, ex = 0.28, ec = 0.75, pd = -0.1, pe = 0.15, jd = -0.12, je = -0.2 }

local LISTA: { [string]: Pose } = {
	-- Golpe rápido de varinha.
	Disparo = { dura = 0.32, quadros = {
		{ 0, { cy = 0.25, dx = 1.2 } },
		{ 0.05, { cy = 0.5, cx = -0.08, dx = 1.62, dc = 0, ex = -0.5, ec = 1.1, rx = -0.06 } },
		{ 0.32, { dx = 1 } },
	} },
	-- Bola de Fogo: arma atrás da cabeça e arremessa com o corpo todo.
	Arremesso = { dura = 0.62, quadros = {
		{ 0, { dx = 2.9, dc = 1.2, cy = -0.7, cx = 0.18, ex = 1.5, ec = 0.1, rx = 0.12, pd = -0.5, jd = -0.4, pe = 0.5 } },
		{ 0.1, { dx = 1.35, dc = 0, cy = 0.75, cx = -0.38, ex = -0.9, ec = 0.5, rx = -0.24, pd = -0.55, jd = -0.15, pe = 0.85, je = -0.75, y = -0.35 } },
		{ 0.34, { dx = 1.0, dc = 0, cy = 0.8, cx = -0.4, ex = -0.8, ec = 0.5, rx = -0.22, pd = -0.5, jd = -0.2, pe = 0.75, je = -0.7, y = -0.3 } },
		{ 0.62, {} },
	} },
	-- Correntes: abre os braços, crava e puxa com as duas mãos.
	Puxar = { dura = 1.0, quadros = {
		{ 0, { dx = 1.5, dz = 1.2, ex = 1.5, ez = -1.2, ec = 0, cx = 0.1 } },
		{ 0.12, { dx = 1.55, dz = 0.15, dc = 0, ex = 1.55, ez = -0.15, ec = 0, cx = -0.3, rx = -0.16, pd = 0.55, jd = -0.5, pe = -0.4, je = -0.2, y = -0.25 } },
		{ 0.3, { dx = 0.5, dz = 0.3, dc = 2.0, ex = 0.5, ez = -0.3, ec = 2.0, cx = 0.3, rx = 0.26, pd = 0.75, jd = -0.55, pe = -0.1, je = -0.75, y = -0.5 } },
		{ 0.72, { dx = 0.45, dz = 0.35, dc = 2.1, ex = 0.45, ez = -0.35, ec = 2.1, cx = 0.34, rx = 0.3, pd = 0.8, jd = -0.55, pe = -0.1, je = -0.8, y = -0.55 } },
		{ 1.0, {} },
	} },
	-- Asas: encolhe e abre o peito para o céu.
	Abrir = { dura = 0.6, quadros = {
		{ 0, { dx = 0.7, dc = 1.7, ex = 0.7, ec = 1.7, cx = -0.6, pd = 1, jd = -1.7, pe = 0.9, je = -1.6, y = -0.7, n = -0.4 } },
		{ 0.16, { dx = 0.35, dz = 1.75, dc = 0, ex = 0.35, ez = -1.75, ec = 0, cx = 0.42, rx = 0.18, pd = -0.3, pe = -0.45, jd = -0.3, je = -0.5, n = 0.4 } },
		{ 0.6, { dx = 0.5, dz = 1.2, ex = 0.3, ez = -1.2, cx = 0.15, pd = -0.3, pe = -0.45, jd = -0.35, je = -0.6 } },
	} },
	-- Mergulho: braço à frente, corpo reto como flecha.
	Mergulho = { dura = 0.62, quadros = {
		{ 0, { rx = -1.0, dx = 2.9, dc = 0, ex = -0.5, ez = -0.35, ec = 0.2, pd = -0.2, pe = -0.35, jd = -0.15, je = -0.3, n = 0.5 } },
		{ 0.28, { rx = -1.25, dx = 2.9, dc = 0, ex = -0.6, ez = -0.35, ec = 0.2, pd = -0.2, pe = -0.35, jd = -0.15, je = -0.3, n = 0.6 } },
		{ 0.36, { rx = -0.3, cx = -0.5, dx = 0.8, dc = 0, ex = -1.1, ez = -0.5, ec = 0.2, pd = 1.35, jd = -1.75, pe = -0.3, je = -1.35, y = -1.15 } },
		{ 0.62, {} },
	} },
	-- Muro: agacha, agarra o chão e levanta a parede.
	Erguer = { dura = 0.95, quadros = {
		{ 0, { rx = -0.3, cx = -0.7, dx = 0.9, dc = 0.1, ex = 0.9, ec = 0.1, pd = 1.1, jd = -1.6, pe = 0.7, je = -1.5, y = -0.95 } },
		{ 0.1, { rx = -0.3, cx = -0.7, dx = 0.8, dc = 0.1, ex = 0.8, ec = 0.1, pd = 1.1, jd = -1.6, pe = 0.7, je = -1.5, y = -1.0 } },
		{ 0.34, { rx = 0.1, cx = 0.28, dx = 2.8, dz = 0.45, dc = 0.2, ex = 2.8, ez = -0.45, ec = 0.2, pd = 0.3, jd = -0.2, pe = -0.3, je = -0.15, y = 0.05, n = 0.3 } },
		{ 0.65, { rx = 0.1, cx = 0.24, dx = 2.7, dz = 0.5, dc = 0.2, ex = 2.7, ez = -0.5, ec = 0.2, pd = 0.3, jd = -0.2, pe = -0.3, je = -0.15, n = 0.3 } },
		{ 0.95, {} },
	} },
	-- Redemoinhos: uma volta inteira com o braço aberto.
	Girar = { dura = 0.62, quadros = {
		{ 0, { ry = 0, dx = 1.2, dz = 1.1, dc = 0, ex = 0.6, ez = -1.3, ec = 0.1, y = -0.3, pd = 0.3, jd = -0.6, pe = -0.3, je = -0.6 } },
		{ 0.4, { ry = 6.283, dx = 1.5, dz = 1.0, dc = 0, ex = 0.5, ez = -1.4, ec = 0.1, y = -0.35, pd = 0.5, jd = -0.7, pe = -0.5, je = -0.6, rz = 0.1 } },
		{ 0.62, { ry = 6.283 } },
	} },
	-- Rugido: enche o peito, trava as pernas e ruge até o fim.
	Rugir = { dura = 1.85, quadros = {
		{ 0, {} },
		{ 0.42, { rx = 0.2, cx = 0.42, dx = -0.4, dz = 0.9, dc = 1.3, ex = -0.4, ez = -0.9, ec = 1.3, pd = 0.2, pe = -0.3, jd = -0.3, je = -0.2, n = 0.45 } },
		{ 0.54, { rx = -0.2, cx = -0.42, dx = 1.45, dz = 0.2, dc = 0, ex = -0.7, ez = -0.7, ec = 0.5, pd = 0.75, jd = -0.75, pe = -0.6, je = -0.25, y = -0.5, n = 0.4 } },
		{ 1.5, { rx = -0.18, cx = -0.36, dx = 1.5, dz = 0.2, dc = 0, ex = -0.6, ez = -0.75, ec = 0.5, pd = 0.75, jd = -0.75, pe = -0.6, je = -0.25, y = -0.5, n = 0.4 } },
		{ 1.85, {} },
	} },
	-- Fênix: braços cruzados no peito, cabeça baixa.
	Abracar = { dura = 0.95, quadros = {
		{ 0, { dx = 1.2, dz = 1.2, dc = 0, ex = 1.2, ez = -1.2, ec = 0, cx = 0.1 } },
		{ 0.2, { dx = 1.0, dy = 0.75, dc = 1.75, ex = 1.0, ey = -0.75, ec = 1.75, cx = -0.3, n = -0.45, y = -0.35, pd = 0.45, jd = -0.8, pe = 0.2, je = -0.7 } },
		{ 0.68, { dx = 1.0, dy = 0.75, dc = 1.75, ex = 1.0, ey = -0.75, ec = 1.75, cx = -0.26, n = -0.4, y = -0.3, pd = 0.4, jd = -0.7, pe = 0.2, je = -0.65 } },
		{ 0.95, {} },
	} },
	-- Fênix estoura (e Descarga da Encarnação): tudo se abre.
	Estourar = { dura = 0.6, quadros = {
		{ 0, { dx = 1.0, dy = 0.75, dc = 1.75, ex = 1.0, ey = -0.75, ec = 1.75, cx = -0.3 } },
		{ 0.07, { dx = 0.9, dz = 1.6, dc = 0, ex = 0.9, ez = -1.6, ec = 0, cx = 0.35, rx = 0.12, n = 0.4, pd = 0.35, pe = -0.35, jd = -0.2, je = -0.2 } },
		{ 0.32, { dx = 0.8, dz = 1.5, dc = 0, ex = 0.8, ez = -1.5, ec = 0, cx = 0.3, rx = 0.1, n = 0.3, pd = 0.35, pe = -0.35, jd = -0.2, je = -0.2 } },
		{ 0.6, {} },
	} },
	-- Encarnação: fecha os punhos, encolhe e explode para trás.
	Encarnar = { dura = 1.15, quadros = {
		{ 0, { dx = 0.5, dz = 0.3, dc = 1.9, ex = 0.5, ez = -0.3, ec = 1.9, cx = -0.5, n = -0.4, y = -0.5, pd = 0.6, jd = -1.1, pe = 0.4, je = -1.0 } },
		{ 0.24, { dx = 0.5, dz = 0.3, dc = 2.1, ex = 0.5, ez = -0.3, ec = 2.1, cx = -0.62, n = -0.5, y = -0.65, pd = 0.7, jd = -1.3, pe = 0.5, je = -1.2 } },
		{ 0.32, { dx = -0.35, dz = 0.95, dc = 0.4, ex = -0.35, ez = -0.95, ec = 0.4, cx = 0.45, rx = 0.14, n = 0.6, pd = 0.35, jd = -0.35, pe = -0.4, je = -0.25, y = -0.15 } },
		{ 0.85, { dx = -0.3, dz = 0.85, dc = 0.5, ex = -0.3, ez = -0.85, ec = 0.5, cx = 0.38, rx = 0.1, n = 0.5, pd = 0.35, jd = -0.35, pe = -0.4, je = -0.25, y = -0.15 } },
		{ 1.15, {} },
	} },
	-- Arco Elétrico: braço livre segura o arco, o outro puxa a corda e solta.
	Flechada = { dura = 0.6, quadros = {
		{ 0, { cy = -0.95, ex = 1.55, ez = -0.25, ey = 0.5, ec = 0, dx = 1.5, dy = -0.6, dz = 0.6, dc = 2.2, pd = -0.5, pe = 0.6, jd = -0.2, je = -0.45, n = 0.1 } },
		{ 0.06, { cy = -1.0, cx = 0.1, ex = 1.6, ez = -0.25, ey = 0.5, ec = 0, dx = 1.1, dy = -0.5, dz = 1.3, dc = 0.7, pd = -0.5, pe = 0.6, jd = -0.2, je = -0.45, n = 0.1 } },
		{ 0.34, { cy = -0.95, cx = 0.08, ex = 1.5, ez = -0.25, ey = 0.5, ec = 0.1, dx = 0.9, dy = -0.5, dz = 1.2, dc = 0.8, pd = -0.45, pe = 0.55, jd = -0.2, je = -0.4, n = 0.1 } },
		{ 0.6, {} },
	} },
	-- Teia: gira a rede por cima da cabeça e lança para baixo.
	Rede = { dura = 0.7, quadros = {
		{ 0, { dx = 2.9, dz = 0.5, dc = 0.4, ex = 2.9, ez = -0.5, ec = 0.4, cx = 0.28, cy = -0.4, n = 0.2 } },
		{ 0.18, { dx = 1.2, dz = 0.5, dc = 0, ex = 1.2, ez = -0.5, ec = 0, cx = -0.45, cy = 0.3, rx = -0.16, pd = 0.8, jd = -0.8, pe = -0.55, je = -0.3, y = -0.4 } },
		{ 0.42, { dx = 1.0, dz = 0.6, dc = 0, ex = 1.0, ez = -0.6, ec = 0, cx = -0.42, cy = 0.2, rx = -0.15, pd = 0.8, jd = -0.8, pe = -0.55, je = -0.3, y = -0.4 } },
		{ 0.7, {} },
	} },
	-- Raio em Cadeia: estocada de esgrima.
	Estocada = { dura = 0.5, quadros = {
		{ 0, { dx = 0.9, dc = 1.7, cy = -0.6, ex = 0.8, ec = 0.8 } },
		{ 0.05, { dx = 1.6, dc = 0, cy = 0.7, cx = -0.16, rx = -0.16, ex = -0.6, ez = -0.9, ec = 0.2, pd = 0.95, jd = -0.95, pe = -0.75, je = -0.1, y = -0.55 } },
		{ 0.28, { dx = 1.55, dc = 0, cy = 0.65, cx = -0.16, rx = -0.16, ex = -0.6, ez = -0.9, ec = 0.2, pd = 0.95, jd = -0.95, pe = -0.75, je = -0.1, y = -0.55 } },
		{ 0.5, {} },
	} },
	-- Campo: ergue a varinha e crava no chão, de joelho.
	Cravar = { dura = 0.85, quadros = {
		{ 0, { dx = 2.9, dc = 0.2, ex = 2.7, ec = 0.3, cx = 0.3, n = 0.3 } },
		{ 0.12, { dx = 0.75, dc = 0, ex = 0.6, ec = 0.6, cx = -0.75, rx = -0.22, pd = 1.45, jd = -1.75, pe = -0.2, je = -1.6, y = -1.2, n = 0.3 } },
		{ 0.55, { dx = 0.75, dc = 0, ex = 0.6, ec = 0.6, cx = -0.7, rx = -0.2, pd = 1.45, jd = -1.75, pe = -0.2, je = -1.6, y = -1.2, n = 0.4 } },
		{ 0.85, {} },
	} },
	-- Gaiola: as duas mãos fecham o espaço à frente.
	Fechar = { dura = 0.8, quadros = {
		{ 0, { dx = 1.5, dz = 1.3, dc = 0, ex = 1.5, ez = -1.3, ec = 0, cx = 0.15 } },
		{ 0.2, { dx = 1.6, dy = 0.35, dc = 0.35, ex = 1.6, ey = -0.35, ec = 0.35, cx = -0.22, rx = -0.08, pd = 0.4, jd = -0.45, pe = -0.35, je = -0.15, y = -0.2 } },
		{ 0.52, { dx = 1.75, dy = 0.4, dc = 0.4, ex = 1.75, ey = -0.4, ec = 0.4, cx = -0.2, rx = -0.08, pd = 0.4, jd = -0.45, pe = -0.35, je = -0.15, y = -0.2 } },
		{ 0.8, {} },
	} },
	-- Passo do Relâmpago: chega agachado, varinha cortando.
	Corte = { dura = 0.5, quadros = {
		{ 0, { rx = -0.55, cy = -0.8, dx = 1.2, dy = 1.1, dc = 0.8, ex = -1.0, ec = 0.3, pd = 1.2, jd = -1.3, pe = -0.8, je = -0.5, y = -0.6 } },
		{ 0.12, { rx = -0.35, cy = 0.9, dx = 1.3, dz = 1.2, dc = 0, ex = -0.8, ez = -0.5, ec = 0.3, pd = 1.2, jd = -1.35, pe = -0.8, je = -0.45, y = -0.75 } },
		{ 0.3, { rx = -0.3, cy = 0.85, dx = 1.2, dz = 1.2, dc = 0, ex = -0.8, ez = -0.5, ec = 0.3, pd = 1.1, jd = -1.3, pe = -0.75, je = -0.45, y = -0.7 } },
		{ 0.5, {} },
	} },
	-- Bola de Fogo na mão: o braço recua e o corpo se enrola enquanto ela cresce.
	Carregar = { dura = 0.5, quadros = {
		{ 0, { dx = 1.2, dc = 0.4 } },
		{ 0.25, { dx = 2.55, dz = 0.35, dc = 1.0, cy = -0.55, cx = 0.14, ex = 1.35, ez = -0.2, ec = 0.15, rx = 0.06, pd = -0.45, jd = -0.45, pe = 0.45, je = -0.35, y = -0.25 } },
		{ 0.5, { dx = 2.6, dz = 0.35, dc = 1.05, cy = -0.6, cx = 0.15, ex = 1.35, ez = -0.2, ec = 0.15, rx = 0.06, pd = -0.45, jd = -0.45, pe = 0.45, je = -0.35, y = -0.25 } },
	} },
	-- Sol Caído: alcança o céu, agarra e puxa em dois trancos; no terceiro, joga o
	-- corpo inteiro para baixo. Os tempos batem com TRANCOS, em EfeitosFogo.
	PuxarSol = { dura = 2.55, quadros = {
		{ 0, { dx = 0.6, ex = 0.6, cx = -0.4, pd = 0.6, jd = -1.0, pe = 0.5, je = -0.9, y = -0.5 } },
		{ 0.24, { dx = 3.0, dz = 0.35, dc = 0, ex = 3.0, ez = -0.35, ec = 0, cx = 0.34, rx = 0.1, n = 0.6, pd = -0.1, pe = 0.1, jd = -0.05, je = -0.05, y = 0.2 } },
		{ 0.42, { dx = 3.05, dz = 0.15, dc = 0.1, ex = 3.05, ez = -0.15, ec = 0.1, cx = 0.36, rx = 0.12, n = 0.65, pd = -0.1, pe = 0.1, y = 0.25 } },
		{ 0.72, { dx = 1.7, dz = 0.25, dc = 2.0, ex = 1.7, ez = -0.25, ec = 2.0, cx = -0.3, rx = 0.2, n = 0.45, pd = 0.85, jd = -1.15, pe = -0.35, je = -0.9, y = -0.75 } },
		{ 0.92, { dx = 3.0, dz = 0.2, dc = 0.15, ex = 3.0, ez = -0.2, ec = 0.15, cx = 0.3, rx = 0.1, n = 0.6, pd = 0.2, jd = -0.3, pe = -0.2, je = -0.2, y = 0.1 } },
		{ 1.26, { dx = 1.4, dz = 0.3, dc = 2.1, ex = 1.4, ez = -0.3, ec = 2.1, cx = -0.45, rx = 0.26, n = 0.5, pd = 1.05, jd = -1.45, pe = -0.45, je = -1.2, y = -1.05 } },
		{ 1.46, { dx = 3.1, dz = 0.1, dc = 0, ex = 3.1, ez = -0.1, ec = 0, cx = 0.42, rx = 0.14, n = 0.7, pd = -0.3, pe = -0.4, jd = -0.7, je = -0.8, y = 0.75 } },
		{ 1.82, { dx = 2.4, dz = 0.1, dc = 0.3, ex = 2.4, ez = -0.1, ec = 0.3, cx = -0.2, rx = -0.05, n = 0.4, pd = 0.6, jd = -0.9, pe = -0.2, je = -0.7, y = -0.4 } },
		{ 2.26, { dx = 0.55, dz = 0.15, dc = 0, ex = 0.55, ez = -0.15, ec = 0, cx = -0.85, rx = -0.3, n = 0.5, pd = 1.5, jd = -1.8, pe = -0.1, je = -1.7, y = -1.3 } },
		{ 2.55, {} },
	} },
	-- Zero Absoluto: encolhe e segura a carga; abre tudo no estouro (Config.Gelo.zero.espera).
	Recolher = { dura = 1.7, quadros = {
		{ 0, { dx = 0.9, dz = 1.4, dc = 0, ex = 0.9, ez = -1.4, ec = 0, cx = 0.2, n = 0.3 } },
		{ 0.35, { dx = 1.0, dy = 0.75, dc = 1.75, ex = 1.0, ey = -0.75, ec = 1.75, cx = -0.4, n = -0.45, y = -0.6, pd = 0.7, jd = -1.2, pe = 0.4, je = -1.1 } },
		{ 1.08, { dx = 1.0, dy = 0.8, dc = 1.9, ex = 1.0, ey = -0.8, ec = 1.9, cx = -0.55, n = -0.55, y = -0.75, pd = 0.8, jd = -1.4, pe = 0.5, je = -1.3 } },
		{ 1.18, { dx = 0.9, dz = 1.6, dc = 0, ex = 0.9, ez = -1.6, ec = 0, cx = 0.35, rx = 0.12, n = 0.5, pd = 0.35, pe = -0.35, jd = -0.2, je = -0.2 } },
		{ 1.42, { dx = 0.8, dz = 1.5, dc = 0, ex = 0.8, ez = -1.5, ec = 0, cx = 0.3, rx = 0.1, n = 0.4, pd = 0.35, pe = -0.35, jd = -0.2, je = -0.2 } },
		{ 1.7, {} },
	} },
	-- Sentença: aponta para o céu, segura e desce o braço no golpe.
	Invocar = { dura = 2.1, quadros = {
		{ 0, {} },
		{ 0.25, { dx = 3.05, dc = 0, ex = 0.2, ez = -0.7, ec = 0.4, cx = 0.22, n = 0.5, pd = 0.2, pe = -0.25, jd = -0.1, je = -0.15 } },
		{ 1.4, { dx = 3.1, dc = 0, ex = 0.1, ez = -0.9, ec = 0.4, cx = 0.3, rx = 0.06, n = 0.55, pd = 0.2, pe = -0.25, jd = -0.1, je = -0.15 } },
		{ 1.5, { dx = 0.95, dc = 0, ex = -0.9, ez = -0.6, ec = 0.3, cx = -0.5, rx = -0.25, pd = 0.95, jd = -1.1, pe = -0.6, je = -0.5, y = -0.65 } },
		{ 1.8, { dx = 0.95, dc = 0, ex = -0.8, ez = -0.6, ec = 0.3, cx = -0.46, rx = -0.24, pd = 0.95, jd = -1.1, pe = -0.6, je = -0.5, y = -0.65 } },
		{ 2.1, {} },
	} },
}

-- Efeito do servidor -> pose de quem lançou.
local DO_EFEITO: { [string]: string } = {
	Correntes = "Puxar", Asas = "Abrir", Mergulho = "Mergulho", Muro = "Erguer", Redemoinhos = "Girar", Rugido = "Rugir", Fenix = "Abracar",
	Encarnacao = "Encarnar", Anel = "Estourar", Coracao = "Abracar", Manto = "Abracar", ChuvaDeCinzas = "Invocar",
	Faisca = "Disparo", Campo = "Cravar", Gaiola = "Fechar", Passo = "Corte", Sentenca = "Invocar",
	Furia = "Encarnar", Nuvem = "Invocar", Flecha = "Flechada", Perseguidor = "Estocada", Lancas = "Abrir", LancaVoa = "Arremesso", Aneis = "Fechar", AneisVazios = "Fechar",
	Teia = "Rede", Ruptura = "Cravar", SolCaido = "PuxarSol",
	FioPonta = "Cravar", FioLiga = "Rede", Sobrecarga = "Encarnar", OrbesEletricas = "Abrir",
	NevascaCurta = "Fechar", ChaoCongelado = "Cravar", Muralha = "Erguer", Trilha = "Corte", ArmaduraDeGeada = "Abracar", Coroa = "Abrir", ZeroAbsoluto = "Recolher",
}

local tocando: { [Model]: { nome: string, desde: number } } = {}

function Poses.calcular(nome: string, t: number): (Valores?, number)
	local pose = LISTA[nome]
	if not pose or t < 0 or t >= pose.dura then
		return nil, 0
	end
	local q = pose.quadros
	local i = 1
	while i < #q - 1 and t >= q[i + 1][1] do
		i += 1
	end
	local de, ate = q[i], q[i + 1]
	local k = math.clamp((t - de[1]) / (ate[1] - de[1]), 0, 1)
	k = 1 - (1 - k) ^ 2.4
	local v: Valores = {}
	for _, campo in CAMPOS do
		local a = de[2][campo] or DESCANSO[campo] or 0
		local b = ate[2][campo] or DESCANSO[campo] or 0
		v[campo] = a + (b - a) * k
	end
	return v, math.clamp((pose.dura - t) / 0.18, 0, 1)
end

function Poses.tocar(personagem: Model?, nome: string)
	if personagem and LISTA[nome] then
		tocando[personagem] = { nome = nome, desde = os.clock() }
	end
end

-- Segura uma pose enquanto a tecla estiver apertada; chamar a cada quadro.
function Poses.manter(personagem: Model, nome: string, t: number)
	if LISTA[nome] then
		tocando[personagem] = { nome = nome, desde = os.clock() - math.min(t, LISTA[nome].dura - 0.02) }
	end
end

function Poses.atual(personagem: Model): (Valores?, number)
	local x = tocando[personagem]
	if not x then
		return nil, 0
	end
	local v, peso = Poses.calcular(x.nome, os.clock() - x.desde)
	if not v then
		tocando[personagem] = nil
	end
	return v, peso
end

-- Chamado antes de cada efeito. Diz se o corpo já tem animação própria.
function Poses.doEfeito(efeito: string, d: any)
	local nome = DO_EFEITO[efeito]
	if efeito == "Projetil" then
		nome = if d.tipo == "BolaDeFogo" then "Arremesso" else "Disparo"
	elseif efeito == "GeloTiro" then
		nome = if d.tipo == "EstacaDeGelo" then "Estocada" else "Disparo"
	elseif efeito == "CoroaDispara" and d.autor then
		nome = "Arremesso"
	elseif efeito == "Polaridade" then
		nome = if d.puxa then "Puxar" else "Estourar"
	elseif efeito == "Cadeia" and not d.de then
		nome = "Estocada"
	end
	if nome then
		Poses.tocar(if d.autor and d.autor.Character then d.autor.Character else d.quem, nome)
	end
end

Poses.LISTA = LISTA
return Poses
