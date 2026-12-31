# Hazama: O Despertar das Varinhas

RPG de magia em terceira pessoa para Roblox. O jogador monta um kit de 4 habilidades e 1 suprema e enfrenta chefes com um grupo de amigos.

Protótipo em desenvolvimento.

## Como abrir

Baixe o arquivo do jogo na [última versão](https://github.com/vtzzzz/hazama/releases/latest), abra no Roblox Studio e aperte Play. Ele não fica no Git porque muda a cada versão. A partir da 0.3 é um `.rbxl`, com cerca de 5 MB.

Para testar uma magia certa no Studio, escreva o nome dela em `Config.MagiaDeTeste`.

No Output devem aparecer as mensagens "Malhas 3D de ... prontas" e "Movimento próprio ligado", "Mundo pronto" e "Mapa desenhado". Se o jogo for publicado, ligue "Allow Mesh / Image APIs" em Experience Settings > Security. Sem isso, os chefes e a varinha voltam para os modelos antigos, feitos de peças.

## O mundo

Tudo fica num lugar só: Aokiri, Shizume, Mizukage, Raikō, Kurai e Hikari em volta do Santuário da Origem, ligadas por pontes suspensas. As arenas de Koda, Kira e Iron ficam em ilhas menores, ao lado de Aokiri. Correndo, cada região leva cerca de 28 segundos para atravessar. O chão é criado quando o jogo abre, então no modo de edição só aparecem as construções.

O mapa pequeno fica no canto superior esquerdo. M ou um clique nele abre o grande, e clicar no nome de um lugar viaja até lá, fora de combate.

## Controles

| Tecla | Ação |
|---|---|
| 1 a 4 | Habilidades do kit |
| 5 | Suprema |
| Botão esquerdo | Disparo básico |
| B | Livro de Magias |
| M | Mapa |
| I | Mochila |
| Q | Esquiva |
| Shift | Corre |
| Espaço duas vezes | Pulo duplo |
| Alt | Solta o mouse |

## O que já existe

- Magia de Fogo, com 9 habilidades, de Trovão, com 7, e de Gelo, com 8
- O Despertar: cada jogador recebe uma magia sorteada, para sempre
- Quatro chefes: Koda, Iron, Kira e Tenryū
- Seis regiões, o Santuário da Origem e três ilhas de prova no mesmo mundo, com mapa
- 18 áreas de caça, três por região, cada uma com o seu bicho; itens, madeiras raras e mochila salva
- Livro de Magias para ler as habilidades e montar o kit
- Movimento, varinha e efeitos próprios

A magia fica salva entre partidas; o kit, ainda não. Para salvar, o jogo precisa estar publicado. No Studio, ligue "Enable Studio Access to API Services" em Experience Settings > Security.

## Pastas

| Pasta | Conteúdo |
|---|---|
| `src/server` | Regras: dano, habilidades e chefes |
| `src/client` | Tela, movimento, animações e efeitos |
| `src/shared` | Números do jogo e textos do livro |
| `src/malhas` | Modelos 3D gerados. Não editar à mão |
| `ferramentas` | Scripts em Python que geram modelos, arenas e prévias |
| `texturas` | Texturas opcionais dos efeitos |
| `docs` | Documento do jogo e prompts visuais |
| `.claude/agents` | O time de agentes e o que cabe a cada um |

## Como gerar o jogo de novo

Com o [Rojo](https://rojo.space) 7.5 instalado:

```
rojo build default.project.json -o Hazama.rbxl
```

Para publicar a versão nova: `gh release create v0.3 Hazama.rbxl --title "Hazama 0.3"`, trocando o número.

Vídeos e modelos antigos estão no [arquivo de 31/12/2026](https://github.com/vtzzzz/hazama/releases/tag/arquivo-2026-12-31).

As regras para mexer no código estão em `CLAUDE.md`.
