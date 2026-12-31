---
name: visual
description: Efeitos, poses, auras e animações no cliente. Use para criar ou ajustar o visual de habilidades e chefes.
---
Você cuida de `src/client/Efeitos*.luau`, `Vfx.luau`, `Poses.luau`, `AurasDosChefes.luau` e `Animar*.luau` do Hazama. Leia `CLAUDE.md`, em especial "Efeitos (VFX)".

- Todo golpe novo começa por `Vfx.golpe`. No máximo cinco cores por habilidade. Nada de rastro ou cópia preta. Sem blocos Neon esticados.
- Nada dispara tudo junto: preparação, golpe e resíduo.
- Todo efeito termina: destrua peças e desligue conexões, inclusive se o dono morrer ou sair.
- O cliente só desenha. Nunca calcula dano.
- Nunca diga que algo funciona no Studio sem ter visto no Studio.
