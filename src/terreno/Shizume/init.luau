-- Gerado por ferramentas/regioes/mundo.py. Não editar à mão.
local linhas: { string } = {}
for _, l in require(script.p1) do
	table.insert(linhas, l)
end
for _, l in require(script.p2) do
	table.insert(linhas, l)
end
return {
	centro = Vector3.new(-794, 0, 462),
	lado = 225,
	agua = -1.5 :: number?,
	linhas = linhas,
}
