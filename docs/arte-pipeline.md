# Pipeline de arte: modelos 3D CC0 → sprites em camadas estilo Ragnarok

Os personagens e animais da demo são **modelos 3D renderizados no Blender** e empilhados em **camadas 2D**, como os bonecos do Ragnarok Online. Cada camada é uma folha própria, o que permite trocar chapéu, traje, cabelo e mascote sem redesenhar o boneco: é a base para vender cosméticos.

## Formato das folhas

- PNG com **8 linhas × 8 colunas**, quadro de **96×128 px**, fundo transparente, contorno escuro de 1 px.
- Pés no pixel **(48, 116)** de cada quadro (`LayeredSprite.FOOT`).
- **Linhas = direções** na tela: 0 Leste, 1 Sudeste, 2 Sul, 3 Sudoeste, 4 Oeste, 5 Noroeste, 6 Norte, 7 Nordeste.
- **Colunas = quadros**: 0 parado, 1 a 4 andando, 5 e 6 ataque, 7 dano.
- Sem sombra no sprite: a engine desenha a sombra.

## Camadas (encaixes)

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

## Tingimento e tom de pele

Camadas tingíveis têm `<id>_mask.png`: branco é tecido/cabelo (recebe a tinta), preto é pele (recebe o tom de pele). O shader `assets/shaders/tingir.gdshader` aplica as duas coisas em tempo real. Paleta de tintas e tons de pele ficam em `data/cosmeticos.json`.

## Cosméticos

`data/cosmeticos.json` lista os itens por encaixe, com a origem de cada um: `inicial`, `loja` (preço em Estrelas, moeda premium proposta), `conquista` ou `evento`. O guarda-roupa (tecla **C**) mostra tudo liberado para teste. A aparência fica em `WorldState.data.aparencia` e vai no save.

## NPCs, inimigos e animais

- NPCs e inimigos usam as mesmas camadas, já achatadas numa folha única com tinta e tom de pele (`tools/arte/compose_npcs.py`). Ex.: `capanga.png`, `tia_simoa.png`.
- Animais (`assets/sprites/fauna/`): vira-lata caramelo, carcará e bode, modelados por código no Blender (`tools/arte/render_animals.py`). Servem de fauna (`Fauna`, modo `vagar`/`voar`) e de mascote cosmético (modo `mascote`).

## Como regerar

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

## Créditos

Modelos e animações de personagens: **KayKit Character Pack: Adventurers** e **Skeletons**, de Kay Lousberg (www.kaylousberg.com), licença CC0. Chapéus, armas, lenço, óculos e animais: modelados por código neste projeto.

Tiles e objetos do cenário continuam sendo os placeholders de `tools/gen_placeholders.py`.
