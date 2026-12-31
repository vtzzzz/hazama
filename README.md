# Hazama: O Despertar das Varinhas

RPG de magia em terceira pessoa para Roblox. O jogador monta um kit de 4 habilidades e 1 suprema e enfrenta chefes com um grupo de amigos.

Protótipo em desenvolvimento.

## Como abrir

Baixe o `Hazama.rbxlx` na [última versão](https://github.com/vtzzzz/hazama/releases/latest), abra no Roblox Studio e aperte Play. Ele não fica mais no Git porque pesa 23 MB e muda a cada versão.

Para testar uma magia certa no Studio, escreva o nome dela em `Config.MagiaDeTeste`.

No Output devem aparecer as mensagens "Malhas 3D de ... prontas" e "Movimento próprio ligado". Se o jogo for publicado, ligue "Allow Mesh / Image APIs" em Experience Settings > Security. Sem isso, os chefes e a varinha voltam para os modelos antigos, feitos de peças.

## Ver as regiões

Gere com `rojo build regioes.project.json -o "Hazama regioes.rbxlx"`, abra no Studio e aperte Play. As teclas 1 a 6 levam a cada região, e Shift corre.

## Controles

| Tecla | Ação |
|---|---|
| 1 a 4 | Habilidades do kit |
| 5 | Suprema |
| Botão esquerdo | Disparo básico |
| B | Livro de Magias |
| Q | Esquiva |
| Shift | Corre |
| Espaço duas vezes | Pulo duplo |
| Alt | Solta o mouse |

## O que já existe

- Magia de Fogo, com 9 habilidades, de Trovão, com 7, e de Gelo, com 8
- O Despertar: cada jogador recebe uma magia sorteada, para sempre
- Maestria: cinco títulos por chefe, guardados entre partidas e escolhidos no Livro de Magias
- Quatro chefes: Koda, Iron, Kira e Tenryū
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
rojo build default.project.json -o Hazama.rbxlx
```

Para publicar a versão nova: `gh release create v0.3 Hazama.rbxlx --title "Hazama 0.3"`, trocando o número.

Vídeos e modelos antigos estão no [arquivo de 31/12/2026](https://github.com/vtzzzz/hazama/releases/tag/arquivo-2026-12-31).

As regras para mexer no código estão em `CLAUDE.md`.
