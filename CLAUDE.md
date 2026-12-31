# Hazama (Roblox)

RPG de magia em terceira pessoa. Esta versão tem o mundo para explorar e o combate: magias de Fogo (9 habilidades), Trovão (7) e Gelo (8), bonecos de treino e quatro chefes (Koda, Iron, Kira e Tenryū).

- `src/shared/Config.luau`: todos os números e `Config.Magias` (o que cada magia oferece no livro). Balancear só aqui.
- `src/server/Combate.luau`: dano, escudo, queimadura e combo.
- `src/server/Fogo.luau`: habilidades de Fogo (só cálculo). `segundo` guarda o que acontece no segundo toque.
- `src/server/Chefe.luau`: base comum dos chefes (mover, ferir, avisar, começo e fim da luta).
- `src/server/Koda.luau`, `Iron.luau` e `Kira.luau`: só os ataques de cada um. Os reflexos da Kira ficam em `workspace.Reflexos` e quebram com um golpe.
- `src/server/Tenryu.luau`: luta do dragão no `workspace.Altar`. O servidor move só a cabeça e doze caixas de acerto; `AnimarTenryu.client.luau` desenha o corpo seguindo o rastro. Fora da luta ele voa em volta do Santuário da Origem. Chefe que voa passa um `Voo` para `Chefe.iniciar`.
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
- Modelos antigos, vídeos e zips ficam na Release `arquivo-2026-12-31`, fora do Git. O `Hazama.rbxl` de cada versão também vai numa Release, nunca num commit.
- `src/server/Gelo.luau` e `src/client/EfeitosGelo.luau`: magia de Gelo. `Combate.esfriar` acumula Frio; cheio, congela. A Muralha e a Armadura de Geada agem dentro de `Combate.ferirJogador`.

Regras: o servidor decide dano, mana e recarga; o cliente pede e desenha. Código em português.
Montar o lugar: `rojo build -o Hazama.rbxl` (formato binário: 5 MB em vez de 56).

## O Despertar

Cada jogador tem uma magia só, sorteada na primeira entrada (`Config.PesoDaMagia`) e guardada em DataStore. Não existe troca dentro do jogo. Se a leitura falhar, o sorteio vale só para a sessão e nada é gravado. No Studio, `Config.MagiaDeTeste` escolhe a magia. O livro mostra as outras só para leitura.

## Chefes

O jogo não ensina a vencer: nada de texto de dica. Ficam o título, as falas e as marcas no chão. Quem está fora da arena não fere o chefe, e a vida dele cresce quando entra mais gente.

## Time de agentes

`.claude/agents`: `servidor`, `visual`, `interface`, `qualidade` e `revisor`. Cada um edita só os seus arquivos. Para trabalho em paralelo, combine antes os números no `Config` e os dados dos eventos `Efeito`. O `revisor` lê tudo antes de ir para a main.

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

## O mundo

Tudo num lugar só. As seis regiões ficam em volta do Santuário da Origem (a arena de Tenryū); as arenas de Koda, Kira e Iron são ilhas ao lado de Aokiri. Essa disposição foi proposta do Claude, a história não define distância nem direção.

- `ferramentas/regioes/lugares.py`: o desenho de cada lugar, conforme a história. `base.py`: terreno, casas, árvores e o visualizador. É só o coração, com 448 studs.
- `ferramentas/regioes/ermos.py`: o que fica em volta do coração até completar cerca de 900 studs: relevo, estrada em anel, as três áreas de caça (`CACAS`), as madeiras raras e a mata. Usar as peças leves dele (`arv`, `pinho`, `seca`), não as do `base.py`.
- `cd ferramentas/regioes && python3 mundo.py` gera tudo: `src/mundo/regioes` (peças), `src/terreno` (chão em letras), `src/shared/Lugares.luau` (centros, chegadas, pontos do mapa, caças e madeiras) e `src/shared/MapaDoMundo` (o desenho do mapa). Posição e giro de cada região estão em `ONDE`. Nada disso se edita à mão: quem ajustar algo no Studio passa a mudança para o `lugares.py` ou o `ermos.py`. Texto grande sai em pedaços de até 150 mil letras (`p1`, `p2`...), porque o Studio não lida bem com script acima de 200 mil.
- `ferramentas/mover.py`: põe as arenas no lugar delas no mundo; o `arenas.py` já chama. Mudou uma arena de lugar: mudar `LUGAR` nele, `ONDE` no `mundo.py` e `centro` no Config. O piso das arenas precisa ficar na altura 0,2.
- `src/server/Mundo.server.luau`: ergue o terreno com `WriteVoxels`, leva pelo mapa (RemoteEvent `Viajar`, recusado em combate) e devolve quem cai.
- `src/client/Clima.client.luau`: luz, névoa, partículas e raios de cada lugar, cores em `src/shared/Regioes.luau`. Também esconde a pasta `Detalhe` de região distante, só naquele cliente.
- `src/client/Mapa.luau`: mapa pequeno no canto superior esquerdo e grande na tecla M. Usa EditableImage, com a mesma permissão das malhas; sem ela, desenha círculos.
- `src/shared/Chao.luau`: acha o chão embaixo de um ponto. Usar sempre este, porque o mundo não é mais plano.
- `python3 previas.py` refaz `Regioes previa.jpg` e `previas-regioes/`. `python3 ferramentas/testes/mapa.py [x z]` desenha a tela do mapa. São do visualizador, não do Studio.
- Faltam as missões, os outros chefes e 30 dos 48 bichos.

## Bichos, itens e mochila

- `src/shared/Bestiario.luau`: todos os números de bichos e itens. Balancear só aqui.
- `src/server/Bichos.luau`: o servidor move uma caixa invisível por bicho, 20 vezes por segundo, só nas áreas com jogador por perto. Tipos de golpe: salto, onda, jato, leque, linha, investida, bote, tiro, nuvem e raio. Todo golpe tem aviso; no máximo dois por alvo, com folga entre eles.
- `src/client/AnimarBichos.luau`: monta e anima o corpo pelo nome do grupo (Perna, Braco, Asa, Cauda, Cabeca, Tampa, Giro). `EfeitosBichos.luau`: os golpes.
- `ferramentas/bichos.py`: os modelos. `cd ferramentas && python3 bichos.py` gera `src/malhas/Bichos*.luau` e `src/shared/MoldesDosBichos.luau` (juntas e a versão de peças). `python3 ver_bichos.py` desenha todos.
- `cd ferramentas/simular && python3 cacada.py saida.png [Bicho]`: luta de um bicho, com servidor e cliente de verdade.
- Bicho novo: função em `bichos.py` e `REG`, entrada no `Bestiario`, área em `CACAS`, e rodar `bichos.py` e `mundo.py`.
- `src/server/Mochila.luau`: itens por jogador, no DataStore "Mochila". Grava só o que foi ganho, somando ao que já está guardado. Quando houver gasto de item, essa conta precisa aceitar número negativo. `src/client/Mochila.luau`: a tela, tecla I.

## Trabalho em dupla

O Vitor mexe no projeto junto com o Caio. Regras do Vitor, de 31/12/2026:

1. Nunca enviar commit direto para a `main`. Toda mudança vai num ramo próprio e vira um PR.
2. Só juntar o PR depois que o Vitor responder que aprova.
3. Antes de começar e de novo antes de abrir o PR: `git fetch` e ler os commits e PRs novos. Se houver, verificar se dão conflito com o que foi feito (`git merge-tree --write-tree origin/main <ramo>`) e avisar.

Nunca forçar o envio. Os `.rbxl` e `.rbxlx` ficam fora do Git: gerar com o rojo.

## Primeira vez neste projeto

`bash ferramentas/instalar.sh` baixa rojo, luau e luau-lsp para `ferramentas/bin`. No Windows, usar o Git Bash. O caminho de Linux foi testado; o de Windows ainda não.

Depois de qualquer mudança no código: `bash ferramentas/testar.sh` (tipos, compilação e regras). Mexeu no livro ou na tela: `python3 ferramentas/testes/livro.py` e `tela.py`, que avisam textos cortados. `tela_corpo.luau` é uma cópia de parte do `Controle.client.luau`; atualizar junto.

No fim, montar o jogo com `ferramentas/bin/rojo build default.project.json -o Hazama.rbxl`.

Documento do jogo: editar `docs/gerador/content.js` e gerar com `cd docs/gerador && npm install && node build.js`. Mudou o jogo, mudou o documento e o `docs/Hazama Prompts Visuais.md`.

## Como trabalhar com o Vitor

- Responder em português, direto e crítico. Contrariar quando for o caso e dizer quando não tiver certeza.
- Ele dita por voz: nomes podem chegar trocados. Entender pelo contexto.
- Não mudar o que ele já deixou claro, nem sugerir trocar.
- Manter documento e prompts sempre atualizados. Fazer prompt visual de cada chefe, bicho e habilidade nova, e mostrar imagem ou vídeo do resultado.
- Commits só no nome dele, sem coautoria.
- Não copiar personagens nem produtos conhecidos: o desenho é original, mesmo quando ele manda uma referência.
- Nunca dizer que algo funciona no Studio sem ter visto no Studio.

## Decisões fechadas

- Roblox, terceira pessoa, só magia, com varinha. Público, começando pelos amigos. São 11 magias; Estelar, Tempo e Sombra são raras. Moeda: Lume.
- Kit de 4 normais e 1 suprema, montado livremente. Teclas 1 a 5. Explicação só ao passar o mouse.
- Tudo num arquivo só, com as regiões no mesmo mundo. Mapa no canto superior esquerdo.
- Mundo grande, com áreas para caçar e juntar itens, e bichos que combinam com cada região.
- Vida e mana no canto superior direito. Habilidades sem som e sem imagem.
- Fogo (9): Bola de Fogo, Rugido do Leão, Redemoinhos, Correntes Ardentes, Muro de Chamas, Asas de Brasa, Escudo da Fênix, Encarnação das Chamas (normal, aumenta o dano) e Sol Caído (suprema, o boneco puxa o sol sem correntes).
- Trovão (7): Lanças Elétricas, Raio em Cadeia, Fio Condutor, Inversão de Polaridade, Sobrecarga, Orbes Elétricas e Nuvem de Tempestade (suprema, escurece a tela).
- Ele gostou do desenho do leão do Rugido: não trocar.
- Koda, Kira e Iron são os cachorros dele. Iron com os dentes de baixo para fora. Kira: loba branca peluda, cabeça baixa, olhos em fenda, marcas ciano, contas, nove caudas e a coleira.
- Varinha: caveira no punho, cabo de vértebras, madeira preta torcida.

## Situação em 31/12/2026

Pronto no código e visto só no simulador, ainda sem confirmação no Studio: malhas 3D dos quatro chefes, varinha nova, andar, correr e esquivas, efeitos novos de Fogo e Trovão, tela e livro novos.

Próximos passos, nesta ordem:
1. Confirmar no Studio que as malhas, a varinha e o movimento aparecem. O Output deve mostrar "Malhas 3D de ... prontas" e "Movimento próprio ligado". A cor por vértice das malhas é o ponto com mais dúvida.
2. Ajustar o visual das habilidades com o que ele vir em jogo.
3. Modelar em 3D os chefes que faltam: Iwane, Minazoko, Hatagami, Kagetomo, Hoshin, Kurazane e a manifestação de Shinden.
4. Salvar o kit entre partidas.
5. Medir o desempenho no celular. Kira tem cerca de 83 mil triângulos e Tenryū, 68 mil.

Magia de Gelo, primeira versão, feita em 31/12 a pedido do Caio: também sem confirmação no Studio. Faltam Lâmina Fria, Silêncio Branco, Casulo e Fortaleza de Gelo, que são de apoio ao grupo.

As seis regiões foram refeitas conforme a história e juntadas ao combate, com mapa. Ele escolheu o dobro do tamanho e começar com três bichos por região. Tudo visto só no visualizador. Falta ele ver no Studio e aprovar a disposição do mundo.

Proposta feita e ainda sem resposta dele: uma segunda suprema para Fogo e para Trovão.
