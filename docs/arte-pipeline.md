# Pipeline de arte dos personagens e do porto

O porto da demo combina volumes 3D e personagens 2D. As cinco classes, os seis oponentes da missão e os moradores do cais usam [animações de anime compacto](arte/anime-compacto/README.md).

## Formato dos personagens

Adote o [padrão de arte do elenco](arte/anime-compacto/README.md#padrão-de-arte-do-elenco) para cabeça, corpo, mãos, figurino e luz. As poses de combate já produzidas podem ser vistas no [bestiário ilustrado](arte/bestiario.html). O [roadmap do elenco](arte/roadmap-elenco.md) indica a região e a cena que precisam do próximo personagem.

As folhas de autoria têm células de 128×128 px e origem de chão em (64, 107). Em `assets/visuais/`, cada linha é uma direção e as colunas consecutivas representam os estados. As classes usam 30 colunas, os inimigos usam 26 e os civis usam 10. Nos civis, as colunas de 0 a 3 compõem o repouso e as de 4 a 9 compõem a caminhada. O guia de anime compacto documenta os intervalos e as combinações de figurino.

### Folhas de compatibilidade

- Folha PNG com **8 linhas × 8 colunas**, quadro de **64×96 px**, fundo transparente.
- Os pés ficam no pixel **(32, 86)** de cada quadro.
- **Linhas = direções** (ângulo na tela): 0 Leste, 1 Sudeste, 2 Sul, 3 Sudoeste, 4 Oeste, 5 Noroeste, 6 Norte, 7 Nordeste.
- **Colunas = quadros**: 0 parado, 1 a 4 andando, 5 e 6 ataque, 7 dano.
- Sem sombra no sprite: a engine desenha a sombra.

Folhas atuais: `atirador`, `capanga`, `capanga_rifle`, `fuliginoso`, `automato_de_lume`, `devedor`, `cobrador`, `tia_simoa`, `dragao`, `joana`, `jangadeiro`.

## Formato do cenário

- Tiles isométricos **64×32** (losango 2:1) em `assets/tiles/chao.png`, um por coluna: pedra, tábua, areia, água, terra, piso.
- Objetos (`caixote`, `parede`, `barril`, `poste_lume`, `jangada`, `mesa_livro`) são sprites soltos ancorados no centro da célula.
- O mapa é um arquivo de texto (`data/porto.txt`) com a legenda no topo de `scripts/world/level.gd`, fácil de editar sem abrir a engine.

## Processo usado nos primeiros estudos pré-renderizados

1. Modelar ou adaptar personagens de packs **CC0** (Quaternius, Kenney) no Blender.
2. Câmera ortográfica isométrica fixa, renderizar 8 direções × animações.
3. Pós-processo para o visual 2D (paleta reduzida, contorno) e montar a folha 8×8 acima.
4. Substituir o PNG com o mesmo nome. Nenhum código muda.

Para mais quadros de animação, basta aumentar as colunas e ajustar as constantes de quadro em `scripts/actors/actor.gd`.

## Catálogo de cosméticos e fauna em camadas

O guarda-roupa e a fauna conservam o catálogo KayKit e os desenhos de animais do protótipo. Para alterar uma peça desse catálogo, use o processo abaixo. Para desenhar um integrante novo do elenco, siga o [guia do anime compacto](arte/anime-compacto/README.md).

### Formato das folhas

- PNG com **8 linhas × 8 colunas**, quadro de **96×128 px**, fundo transparente, contorno escuro de 1 px.
- Pés no pixel **(48, 116)** de cada quadro (`LayeredSprite.FOOT`).
- **Linhas = direções** na tela: 0 Leste, 1 Sudeste, 2 Sul, 3 Sudoeste, 4 Oeste, 5 Noroeste, 6 Norte, 7 Nordeste.
- **Colunas = quadros**: 0 parado, 1 a 4 andando, 5 e 6 ataque, 7 dano.
- Sem sombra no sprite: a engine desenha a sombra.

### Camadas (encaixes)

Ordem de desenho fixa: `corpo, cabeca, costas, baixo, meio, topo, mao_esq, arma`.

| Encaixe | No jogo | Exemplos |
| --- | --- | --- |
| corpo | Traje | Gibão de Viajante, Colete de Estivador, Sobrecasaca de Doutor, Couraça da Guarda |
| cabeca | Cabelo/rosto | Cabelo Curto, Topete, Cabelo Liso, Careca de Barba, Capuz de Romeiro |
| costas | Capa | Capa de Estrada, Manto de Estudante, Pele de Bode |
| topo | Chapéu | Chapéu de Couro, Palha, Cartola, Turbante, Flor de Mandacaru, Elmo |
| meio | Rosto | Óculos de Engenheiro |
| baixo | Pescoço/boca | Lenço Vermelho, Bigode de Coronel |
| arma | Aparência da arma | Garrucha |

Cada camada foi renderizada com o corpo e a cabeça base como **holdout** (recorte): o que fica atrás do boneco já vem cortado. Por isso a ordem de desenho não muda com a direção.

Arquivos: `assets/sprites/camadas/<conjunto>/<encaixe>/<id>.png`. O conjunto é o jogo de animações (`pistola` para o Atirador). Outras classes vão ganhar `corte`, `rifle`, `magia` e `soco`, já previstos no script.

### Tingimento e tom de pele

Camadas tingíveis têm `<id>_mask.png`: branco é tecido/cabelo (recebe a tinta), preto é pele (recebe o tom de pele). O shader `assets/shaders/tingir.gdshader` aplica as duas coisas em tempo real. Paleta de tintas e tons de pele ficam em `data/cosmeticos.json`.

### Cosméticos

`data/cosmeticos.json` lista os itens por encaixe, com a origem de cada um: `inicial`, `loja` (preço em Estrelas, moeda premium proposta), `conquista` ou `evento`. O guarda-roupa (tecla **C**) mostra tudo liberado para teste. A aparência fica em `WorldState.data.aparencia` e vai no save.

### NPCs, inimigos e animais

- Os NPCs e inimigos do primeiro protótipo usavam as mesmas camadas, já achatadas numa folha única com tinta e tom de pele (`tools/arte/compose_npcs.py`). Ex.: `capanga.png`, `tia_simoa.png`.
- Animais (`assets/sprites/fauna/`): vira-lata caramelo, carcará e bode, modelados por código no Blender (`tools/arte/render_animals.py`). Servem de fauna (`Fauna`, modo `vagar`/`voar`) e de mascote cosmético (modo `mascote`).

### Como regerar

Requisitos: Python 3 com `bpy` (`pip install bpy`) e Pillow. Renderiza na CPU com Cycles, sem placa de vídeo.

```bash
# 1. baixar os modelos CC0 da KayKit
mkdir -p ~/kaykit && cd ~/kaykit
git clone --depth 1 https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0
git clone --depth 1 https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0
cd -
# 2. renderizar (cerca de 20 min para as 53 camadas; animais em 1 min)
python3 tools/arte/render_sprites.py -- /tmp/raw tools/arte/job_all.json
python3 tools/arte/render_animals.py -- /tmp/raw_fauna
# 3. reduzir, contornar e copiar
python3 tools/arte/post.py /tmp/raw /tmp/final
python3 tools/arte/post.py /tmp/raw_fauna assets/sprites/fauna
cp -r /tmp/final/pistola/* assets/sprites/camadas/pistola/   # (sem os arquivos *__npc)
python3 tools/arte/compose_npcs.py /tmp/final assets/sprites
# previa de um visual
python3 tools/arte/preview.py /tmp/final/pistola /tmp/previa.png corpo=ladino cabeca=ladino topo=cartola dye_corpo=90,52,112
```

Para criar um cosmético novo: modele a peça em `build_props()` (ou importe um .glb CC0) presa ao osso `head`, `chest` ou `handslot.r`, registre em `LAYERS`, adicione ao job e ao `data/cosmeticos.json`.

### Créditos

Modelos e animações de personagens: **KayKit Character Pack: Adventurers** e **Skeletons**, de Kay Lousberg (www.kaylousberg.com), licença CC0. Chapéus, armas, lenço, óculos e animais: modelados por código neste projeto.

Tiles e objetos do cenário continuam sendo os placeholders de `tools/gen_placeholders.py`.
