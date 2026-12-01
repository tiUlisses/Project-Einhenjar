# Pipeline de arte: dos placeholders aos sprites pré-renderizados

A demo usa **placeholders gerados por código** (`tools/gen_placeholders.py`) no mesmo formato que os sprites finais vão ter. Trocar a arte é só substituir os PNGs em `assets/`.

## Formato dos personagens

- Folha PNG com **8 linhas × 8 colunas**, quadro de **64×96 px**, fundo transparente.
- Os pés ficam no pixel **(32, 86)** de cada quadro.
- **Linhas = direções** (ângulo na tela): 0 Leste, 1 Sudeste, 2 Sul, 3 Sudoeste, 4 Oeste, 5 Noroeste, 6 Norte, 7 Nordeste.
- **Colunas = quadros**: 0 parado, 1 a 4 andando, 5 e 6 ataque, 7 dano.
- Sem sombra no sprite: a engine desenha a sombra.

Folhas atuais: `atirador`, `capanga`, `capanga_rifle`, `devedor`, `cobrador`, `tia_simoa`, `dragao`, `joana`, `jangadeiro`.

## Formato do cenário

- Tiles isométricos **64×32** (losango 2:1) em `assets/tiles/chao.png`, um por coluna: pedra, tábua, areia, água, terra, piso.
- Objetos (`caixote`, `parede`, `barril`, `poste_lume`, `jangada`, `mesa_livro`) são sprites soltos ancorados no centro da célula.
- O mapa é um arquivo de texto (`data/porto.txt`) com a legenda no topo de `scripts/world/level.gd`, fácil de editar sem abrir a engine.

## Caminho para a arte final (ver documento de arte do projeto)

1. Modelar ou adaptar personagens de packs **CC0** (Quaternius, Kenney) no Blender.
2. Câmera ortográfica isométrica fixa, renderizar 8 direções × animações.
3. Pós-processo para o visual 2D (paleta reduzida, contorno) e montar a folha 8×8 acima.
4. Substituir o PNG com o mesmo nome. Nenhum código muda.

Para mais quadros de animação, basta aumentar as colunas e ajustar as constantes de quadro em `scripts/actors/actor.gd`.
