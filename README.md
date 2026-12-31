# Hazama: O Despertar das Varinhas

RPG de magia em terceira pessoa para Roblox. O jogador monta um kit de 4 habilidades e 1 suprema e enfrenta chefes com um grupo de amigos.

Protótipo em desenvolvimento.

## Como abrir

Abra o `Hazama.rbxlx` no Roblox Studio e aperte Play.

No Output devem aparecer as mensagens "Malhas 3D de ... prontas" e "Movimento próprio ligado". Se o jogo for publicado, ligue "Allow Mesh / Image APIs" em Experience Settings > Security. Sem isso, os chefes e a varinha voltam para os modelos antigos, feitos de peças.

## Controles

| Tecla | Ação |
|---|---|
| 1 a 4 | Habilidades do kit |
| 5 | Suprema |
| Botão esquerdo | Disparo básico |
| B | Livro de Magias |
| T | Troca de magia |
| Q | Esquiva |
| Shift | Corre |
| Espaço duas vezes | Pulo duplo |
| Alt | Solta o mouse |

## O que já existe

- Magia de Fogo, com 9 habilidades, e de Trovão, com 7
- Quatro chefes: Koda, Iron, Kira e Tenryū
- Livro de Magias para ler as habilidades e montar o kit
- Movimento, varinha e efeitos próprios

O kit ainda não fica salvo entre partidas.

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
| `recordacao` | Versões antigas dos modelos |

## Como gerar o jogo de novo

Com o [Rojo](https://rojo.space) 7.5 instalado:

```
rojo build default.project.json -o Hazama.rbxlx
```

As regras para mexer no código estão em `CLAUDE.md`.
