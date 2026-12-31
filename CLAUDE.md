# Hazama (Roblox)

RPG de magia em terceira pessoa. Esta versão testa só o combate: magias de Fogo (9 habilidades), Trovão (7) e Gelo (8), bonecos de treino e quatro chefes (Koda, Iron, Kira e Tenryū).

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
- Modelos antigos, vídeos e zips ficam na Release `arquivo-2026-12-31`, fora do Git. O `Hazama.rbxlx` de cada versão também vai numa Release, nunca num commit.
- `src/server/Gelo.luau` e `src/client/EfeitosGelo.luau`: magia de Gelo. `Combate.esfriar` acumula Frio; cheio, congela. A Muralha e a Armadura de Geada agem dentro de `Combate.ferirJogador`.

Regras: o servidor decide dano, mana e recarga; o cliente pede e desenha. Código em português.
Montar o lugar: `rojo build -o Hazama.rbxlx`.

## O Despertar

Cada jogador tem uma magia só, sorteada na primeira entrada (`Config.PesoDaMagia`) e guardada em DataStore. Não existe troca dentro do jogo. Se a leitura falhar, o sorteio vale só para a sessão e nada é gravado. No Studio, `Config.MagiaDeTeste` escolhe a magia. O livro mostra as outras só para leitura.

## Chefes

O jogo não ensina a vencer: nada de texto de dica. Ficam o título, as falas e as marcas no chão. Quem está fora da arena não fere o chefe, e a vida dele cresce quando entra mais gente.

## Maestria

Quatro conquistas por chefe (vencer, sem cair, sozinho, rápido) e uma quinta por reunir as quatro. Cada uma dá um título, que aparece em cima da cabeça. Regras em `src/server/Maestria.luau`, números em `Config.Maestria`, nomes em `Textos.Titulos`. O livro mostra "???" no que falta: não dizer como se ganha. O prêmio é só visual, nunca poder nem habilidade. `Registro.luau` é quem fala com o DataStore; a gravação soma com o que já existe.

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

## Regiões (lugar separado, só para ver)

`regioes.project.json` monta `Hazama regioes.rbxlx`, à parte do jogo: `ferramentas/bin/rojo build regioes.project.json -o "Hazama regioes.rbxlx"`. Teclas 1 a 6 viajam entre Aokiri, Shizume, Mizukage, Raikō, Kurai e Hikari.

- `ferramentas/regioes/lugares.py`: o desenho de cada região. `base.py`: terreno, casas, pagodes, torii, árvores e o visualizador. Cada região tem cerca de 448 studs de lado.
- `cd ferramentas/regioes && python3 gerar.py [regiao]` grava `src/regioes/mundo` (peças) e `src/regioes/dados` (terreno). Não editar esses dois à mão: quem ajustar algo no Studio deve passar a mudança para o `lugares.py`, senão ela se perde na próxima geração.
- `python3 previas.py` refaz `Regioes previa.jpg` e `previas-regioes/`. São do visualizador, não do Studio.
- O terreno só aparece com o jogo rodando: `Servidor.server.luau` o ergue com `WriteVoxels`. Clima, cores e partículas ficam em `Regioes.luau` e `Cliente.client.luau`.
- Ainda não tem luta, bicho, missão nem ligação com o combate.

## Trabalho em dupla

O Vitor mexe no projeto junto com o Caio. Regras do Vitor, de 31/12/2026, com a aprovação do Caio incluída a pedido dele no mesmo dia:

1. Nunca enviar commit direto para a `main`. Toda mudança vai num ramo próprio e vira um PR.
2. Só juntar o PR depois que o Vitor ou o Caio responder que aprova. Basta um dos dois.
3. Antes de começar e de novo antes de abrir o PR: `git fetch` e ler os commits e PRs novos. Se houver, verificar se dão conflito com o que foi feito (`git merge-tree --write-tree origin/main <ramo>`) e avisar.

Nunca forçar o envio. Os `.rbxlx` ficam fora do Git: gerar com o rojo.

## Primeira vez neste projeto

`bash ferramentas/instalar.sh` baixa rojo, luau e luau-lsp para `ferramentas/bin`. No Windows, usar o Git Bash. O caminho de Linux foi testado; o de Windows ainda não.

Depois de qualquer mudança no código: `bash ferramentas/testar.sh` (tipos, compilação e regras). Mexeu no livro ou na tela: `python3 ferramentas/testes/livro.py` e `tela.py`, que avisam textos cortados. `tela_corpo.luau` é uma cópia de parte do `Controle.client.luau`; atualizar junto.

No fim, montar o jogo com `ferramentas/bin/rojo build default.project.json -o Hazama.rbxlx`.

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

As seis regiões têm uma primeira versão visual, vista só no visualizador. Falta ele aprovar o visual e decidir o tamanho final do mapa.

Proposta feita e ainda sem resposta dele: uma segunda suprema para Fogo e para Trovão.
