-- Gerado por ferramentas/regioes/mundo.py. Não editar à mão.
local linhas: { string } = {}
for _, l in require(script.p1) do
	table.insert(linhas, l)
end
return {
	centro = Vector3.new(-478, 0, 1166),
	lado = 113,
	agua = nil :: number?,
	linhas = linhas,
}
