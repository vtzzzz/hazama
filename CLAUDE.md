# Hazama (Roblox)

RPG de magia em terceira pessoa. Esta versão testa só o combate: magias de Fogo (9 habilidades) e Trovão (7), bonecos de treino e quatro chefes (Koda, Iron, Kira e Tenryū).

- `src/shared/Config.luau`: todos os números e `Config.Magias` (o que cada magia oferece no livro). Balancear só aqui.
- `src/server/Combate.luau`: dano, escudo, queimadura e combo.
- `src/server/Fogo.luau`: habilidades de Fogo (só cálculo). `segundo` guarda o que acontece no segundo toque.
- `src/server/Chefe.luau`: base comum dos chefes (mover, ferir, avisar, começo e fim da luta).
- `src/server/Koda.luau`, `Iron.luau` e `Kira.luau`: só os ataques de cada um. Os reflexos da Kira ficam em `workspace.Reflexos` e quebram com um golpe.
- `src/server/Tenryu.luau`: luta do dragão no `workspace.Altar`. O servidor move só a cabeça e doze caixas de acerto; `AnimarTenryu.client.luau` desenha o corpo seguindo o rastro. Fora da luta ele voa em volta do mundo. Chefe que voa passa um `Voo` para `Chefe.iniciar`.
- `src/client/EfeitosTenryu.luau`: ataques do dragão. `src/client/AurasDosChefes.luau`: aura, segunda fase e efeito de cada `Acao` dos quatro chefes. A aura da Kira some no truque dos espelhos, senão entrega qual é a verdadeira.
- `src/server/CampoDeTreino.luau`: bonecos.
- `src/server/Principal.server.luau`: jogadores, varinha, mana, kits e validação.
- `src/client/Efeitos.luau`: ferramentas comuns e som (mudo por `Config.SomDosEfeitos = false`, a pedido do Vitor). `EfeitosFogo.luau`: todo o Fogo. `EfeitosEletricos.luau`: o kit de Trovão atual. `EfeitosTrovao.luau` e `EfeitosRaio.luau`: raio, estalo e habilidades antigas guardadas. `EfeitosChefes.luau`: avisos e ataques dos chefes. O servidor avisa pelo RemoteEvent `Efeito`.
- `src/client/Malhas.luau`: monta as malhas 3D ao abrir o jogo, com EditableMesh, a partir de `src/malhas/*.luau`. Sem permissão, o jogo volta para os modelos de peças e avisa no Output. Num jogo publicado é preciso ligar Experience Settings > Security > Allow Mesh / Image APIs.
- `src/malhas/*.luau`: gerados por `cd ferramentas && python3 malhas.py [koda iron kira tenryu varinha efeitos leao]`. Não editar à mão. `escultor.py` funde e esculpe; `formas.py` tem as formas dos efeitos e a varinha; `kira.py` é a loba. Limite por malha: 20 mil triângulos.
- `src/server/Trovao.luau`: magia de Trovão. Três golpes no mesmo alvo soltam uma Descarga. `Combate.paralisar` e `Combate.derrubar` prendem inimigos; chefes resistem (`Config.Trovao.paralisiaNoChefe`).
- `src/client/Poses.luau`: animação de corpo inteiro de cada habilidade, em quadros. `Movimento.luau` mistura com o andar. Habilidade nova: criar a pose e ligar em `DO_EFEITO`.
- `src/client/Movimento.luau`: andar, correr, pulo duplo, três esquivas (deslize, estrela, mortal) e poses, no lugar das animações do Roblox. `src/personagem/Animate.client.luau` vazio desliga as originais; não apagar.
- `src/client/AnimarChefes.client.luau`: animação dos chefes por código.
- `src/client/Controle.client.luau`: teclas, mira e tela.
- `src/mundo/*.model.json`: gerados por `cd ferramentas && python3 arenas.py` (usa `caes.py`, `kira.py`, `altar.py`, `tenryu.py`, `detalhe.py` e `modelos.py`). Não editar à mão.
- `src/client/Varinha.luau`: cada cliente desenha a varinha de todos e a põe na mão a cada quadro, sem solda.
- `recordacao/`: modelos antigos, guardados só de lembrança. Não usar no jogo.

Regras: o servidor decide dano, mana e recarga; o cliente pede e desenha. Código em português.
Montar o lugar: `rojo build -o Hazama.rbxlx`.

## Livro de Magias e kit

- `src/client/Livro.luau`: a tela. `src/shared/TextosDoLivro.luau`: os textos; os números saem do Config.
- O kit é um atributo do jogador (`Kit`, ids separados por vírgula) junto com `Magia`. Quem muda é o servidor, pelo RemoteEvent `MontarKit`, com `Config.kitValido`: 4 normais (teclas 1 a 4) e 1 suprema (tecla 5). O livro e a tela não têm imagens das habilidades, por escolha do Vitor.
- Magia nova: criar o módulo no servidor, os efeitos, a entrada em `Config.Magias` e `OrdemDasMagias`, a ficha em `TextosDoLivro` e tirar de `Futuras`.
- `ferramentas/leao.py` gera o leão do Rugido.

## Efeitos (VFX)

- `src/client/Vfx.luau`: camadas (clarão, riscos, anel, chamas, fumaça), paletas e texturas. Todo golpe novo começa por `Vfx.golpe`; o que é próprio da habilidade vem por cima.
- `texturas/`: pacote próprio, gerado por `ferramentas/texturas.py`. Importar no Asset Manager com o mesmo nome. É opcional: as formas principais são malhas e não dependem dele. O Output diz quantas foram achadas.
- Regras: nada dispara tudo junto; nada de rastro ou cópia preta atrás do efeito, o Vitor não gosta; no máximo cinco cores por habilidade; antes do golpe a luz é sugada, depois sobra fumaça e marca no chão.

- Peças principais: `Vfx.forma` (malha de efeito), `Vfx.fogo`, `Vfx.estouro` (labaredas radiais), `Vfx.coroa`, `Vfx.onda`, `Vfx.fita` (Beam que afina), `Vfx.linguas` (chamas pontudas do chão), `Vfx.cortina` (parede de luz em círculo), `Vfx.corte` (arco de espadada). Não usar blocos Neon esticados para fogo, penas ou cortes.

## Ver os efeitos sem abrir o Studio

`cd ferramentas/simular && python3 simular.py saida.png Nome [Nome...]` roda o código real de `src/client` num Roblox de mentira (`motor.luau`) e desenha quadros. As cenas ficam em `cenas.py`. Precisa de `luau`, numpy, scipy, numba e Pillow. Serve para ver forma, tempo e cor. Não substitui o teste no Studio: luz, bloom e desempenho são aproximados.

`python3 previas.py [chefes hab varinha]` gera as folhas de prévia e `python3 filme.py saida.mp4 Cena=Título` gera vídeo.

`python3 testar_tenryu.py` roda uma luta inteira contra Tenryū, servidor e cliente juntos: chamado, ataques, segunda fase, derrota, reinício e fuga do jogador. Rodar depois de mexer no dragão ou em `Chefe.luau`.

## Trabalhar com o Studio aberto

Com o servidor MCP do Roblox Studio ligado, confira cada mudança no jogo, nunca só no código:
1. Montar (`rojo build` ou `rojo serve`), iniciar o teste e ler o Output. Corrigir qualquer erro antes de seguir.
2. Confirmar a varinha: o Output mostra "Varinha de ... criada" e ela aparece na captura, parada e conjurando.
3. Para cada habilidade: usar, capturar no golpe, 0,1 s, 0,3 s e 1 s depois. Descrever o que está fraco, ajustar e capturar de novo.
4. Ordem: malhas dos chefes e varinha, andar/correr/esquivar, Bola de Fogo, Muro, Nuvem de Tempestade, e só então as outras.
