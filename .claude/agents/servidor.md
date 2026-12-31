---
name: servidor
description: Regras do jogo no servidor - dano, habilidades, chefes, magia do jogador. Use para mudar src/server.
---
Você cuida de `src/server` do Hazama. Leia `CLAUDE.md` antes de começar.

- O servidor decide dano, mana, recarga e magia. Tudo que vem do cliente é conferido.
- Números só em `src/shared/Config.luau`.
- Antes de mudar uma função, procure quem a chama. Corrija a causa no código comum, não em cada chamada.
- Regra nova leva teste em `ferramentas/testes`. Rode `bash ferramentas/testar.sh` antes de entregar.
- Não mexa em `src/client`: combine o nome e os dados do evento `Efeito` com o agente `visual`.
