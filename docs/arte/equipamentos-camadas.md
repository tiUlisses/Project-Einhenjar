# Camadas de equipamento no boneco

> Guia técnico para desenhar a arte dos equipamentos que aparecem no personagem, como os chapéus e as armas do Ragnarok. Documento novo do repositório, ainda sem cópia online.
> Design e regras do inventário: [status-e-equipamentos.md](../design/status-e-equipamentos.md), seção 7. Pedidos de cada item: [pedidos/equipamentos.md](pedidos/equipamentos.md). Formato do corpo: [anime compacto](anime-compacto/README.md#matriz-de-animação) e [pipeline de arte](../arte-pipeline.md).

A mochila, a criação, o guarda-roupa e a figura no cais usam o mesmo corpo em anime compacto. O personagem pode vestir os **15 chapéus, oito trajes, quatro capas, cinco pares de calçados, quatro adornos de rosto e quatro de pescoço** do catálogo. Cada peça acompanha o figurino e a fase da animação. A arma básica pertence ao desenho de combate da classe. Os acessórios de bolso têm ícone na ficha.

O compositor fica em `scripts/actors/visual_equipamento.gd`. A peça equipada tem prioridade sobre o cosmético do mesmo lugar. Ao tirar a peça, a escolha do guarda-roupa reaparece. A mochila e o plano iluminado do porto leem a mesma textura composta.

As [pinturas de alfaiataria, chapelaria e calçados](../../tools/sprites/vestuario/) geram as [folhas desenhadas no jogo](../../assets/visuais/equipamentos/) com `python3 tools/sprites/vestuario/exportar.py`. Os quatro primeiros chapéus conservam o [giro pintado no cais](../../tools/sprites/chapeus/). Refaça esses quatro com `python3 tools/sprites/chapeus/exportar.py`.

[Ver seis combinações de peças na frente, na passada, em ação, de costas e sentadas](anime-compacto/Vestuario-das-seis-escolas.webp).

## Dois formatos

| Formato | Para quê | Arquivo | Grade |
| --- | --- | --- | --- |
| **ancorada** | Chapéus, óculos, lenços, trajes, capas, solas e objetos presos a uma parte do corpo | `assets/visuais/equipamentos/<folha>.png` | 8 células de **64 × 64** numa linha, uma por direção; 2ª linha opcional para a pose de ação |
| **folha_inteira** | Armas, broquel, grimório e aljava com um desenho para cada quadro | `assets/visuais/equipamentos/<folha>_<classe>.png` ou `<folha>.png` | A mesma grade da folha do corpo: 30 colunas × 8 linhas de **128 × 128** |

Na folha inteira, o jogo procura primeiro a versão da classe (`espada_de_cadete_espadachim.png`) e depois a geral (`espada_de_cadete.png`). Use a versão da classe quando a pose da classe muda o desenho (a capa do Mago com o braço erguido, por exemplo). A busca pela classe também vale para a ancorada.

## O campo `visual` do item

O item do catálogo (`data/catalogo/equipamentos.json`) diz qual folha usar:

```json
{"id": "chapeu_de_couro", "slot": "chapeu", "...": "...",
 "visual": {"folha": "chapeu_de_couro", "modo": "ancorada", "tinta": "#8a5a32"}}
```

| Campo | Valores | Padrão |
| --- | --- | --- |
| `folha` | Nome do PNG em `assets/visuais/equipamentos/`, sem `.png` | (obrigatório) |
| `modo` | `ancorada` ou `folha_inteira` | O da camada do slot (`data/visual_equipamentos.json`) |
| `ancora` | `cabeca`, `rosto`, `pescoco`, `mao_direita`, `mao_esquerda`, `costas`, `cintura` | O da camada do slot |
| `tinta` | `#rrggbb`: multiplica as cores do PNG (desenhe em tons claros para tingir) | Sem tinta |
| `quando` | `sempre`, `maos` (só com a folha `_maos`), `livre` (só com a folha `_livre`) | O da camada do slot |
| `z` | Oito números, um por direção (L, SE, S, SO, O, NO, N, NE) | O da camada do slot |

`visual` também pode ser uma **lista de partes**, cada uma com os campos acima. Use para peças que passam pelos dois lados do corpo, como um chapéu com a aba de trás atrás da cabeça, ou uma espada que fica na mão em guarda (`"quando": "maos"`) e na bainha das costas quando a personagem anda com as mãos livres (`"quando": "livre"`).

## Modo ancorada

### A folha

```
x:  0      64     128    192    256    320    384    448    512
    +------+------+------+------+------+------+------+------+
    |  L   |  SE  |  S   |  SO  |  O   |  NO  |  N   |  NE  |   linha 0: todas as poses
    +------+------+------+------+------+------+------+------+
    |  L   |  SE  |  S   |  SO  |  O   |  NO  |  N   |  NE  |   linha 1 (opcional): pose "acao"
    +------+------+------+------+------+------+------+------+
```

- PNG de **512 × 64** (ou 512 × 128 com a linha da ação), fundo transparente.
- A ordem das colunas é a das linhas da folha do corpo: L (leste, olhando para a direita da tela), SE, S (de frente), SO, O, NO, N (de costas), NE.
- O **pivô** padrão é o pixel **(32, 48)**. O traje e a capa usam **(32, 16)** na gola para que a barra caiba na célula. O jogo põe esse pixel em cima da âncora do corpo naquele quadro. Há 48 px acima do pivô, 15 abaixo e 31 a 32 de cada lado.
- A peça acompanha a âncora quadro a quadro: anda, balança e senta junto com a cabeça. Só a direção escolhe a célula; a pose não (a não ser a linha da ação).

Na queda, as roupas e os adornos giram em torno do mesmo crânio. A gola acompanha a inclinação do tronco, e a barra encurta quando o personagem senta. Cada pé usa sua própria sola. No capoeirista, a marca do chute acompanha o pé elevado.

O exportador do capoeirista grava as doze juntas anatômicas junto com a pintura nas folhas normais e nas quatro sequências de deslocamento da ginga. A posição das mãos, dos pés e da testa vem da peça que o artista girou em cada quadro. Para as classes com marcas automáticas, use `marcar.py --recalcular <classe>`. Depois de alterar uma pintura, atualize as medidas e confira as poses a partir da raiz.

```sh
python3 tools/sprites/chapeus/queda.py
python3 tools/sprites/vestuario/modelar_chapeus.py
python3 tools/sprites/vestuario/conferir_chapeus.py
```

### Onde fica o pivô em cada peça

| Peça | Âncora | Apoio na pintura | Desenhe |
| --- | --- | --- | --- |
| Chapéu, quepe, touca | `rosto` e `cabeca` | Ponto da aba medido em cada direção | A aba toca a testa e deixa os olhos livres. O escafandro expõe o olho do perfil ou os dois olhos na vista frontal. |
| Traje e capa | `gola` | Encontro da nuca com os ombros | A pala assenta na gola. A inclinação acompanha o quadril. |
| Calçado | `sola_esq`, `sola_dir` | Contato de cada pé com o solo | A sola acompanha o calcanhar que sobe e o pé que recebe o peso. |
| Óculos, monóculo, venda, máscara | `rosto` | A linha dos olhos, no eixo da cabeça | As lentes na linha do pivô; a máscara desce até ~12 px abaixo |
| Lenço, bentinho, colar, cachimbo | `pescoco` | O ponto onde a nuca entra na gola | O nó no pivô e as pontas para baixo |
| Polvarinho | `cintura` | O meio da cintura, na linha do cinto | O chifre pendurado de um lado |
| Terço | `mao_esquerda` | O centro do punho esquerdo | As contas passando entre os dedos |

### Proporções da chapelaria

Os 15 chapéus do inventário e os sete enfeites de cabeça do guarda-roupa compartilham 19 pinturas. A largura do crânio é medida na altura das têmporas e a altura vai da copa à nuca. O limite pelos ombros mantém um chapéu de aba larga proporcional ao traje. O jogo conserva a escala no decorrer da passada e ajusta o ponto de contato da aba com a testa a cada quadro.

| Peça | Largura máxima em relação ao crânio | Altura máxima em relação à cabeça |
| --- | --- | --- |
| Quepe da Guarda Nacional | 101% | 45% |
| Palha de carnaúba e feltro de abas largas | 124% | 50% |
| Cartola de penhor | 105% | 75% |
| Morrião do forte | 110% | 73% |
| Escafandro, com vigia aberta sobre os olhos | 124% | 110% |
| Flor junto à têmpora | 42% | 37% |

Gorro, palha e quepe prendem os fios altos sob a copa. A franja e os cachos permanecem à vista nas têmporas. O mesmo recorte acompanha a esquiva e a queda. [Ver palha, quepe e gorro a 3× em cabelo cacheado e liso](anime-compacto/Copa-e-cabelos.webp).

A mochila e o porto mostram a mesma palha de carnaúba na Arqueira. Os dois recortes mantêm a resolução original de cada captura. [Comparar o antes e o depois no jogo](anime-compacto/Chapelaria-no-porto-e-na-mochila.webp).

A cartola e o morrião têm uma copa alta. O escafandro alcança a gola e tem vigias transparentes nas cinco vistas que mostram o rosto. A flor fica presa de um só lado do cabelo. Oito medidas em cada combinação de classe, corte e traje permitem que essas peças girem com a figura. [Moldes e medidas por direção](../../data/modelagem_chapeus.json).

Nas vistas de costas (NO, N, NE), óculos e máscaras ficam do outro lado da cabeça: desenhe só a tira ou deixe a célula vazia. Nas vistas de perfil (L, O), desenhe a peça de lado e deslocada para a frente do eixo da cabeça.

## Modo folha inteira

- PNG de **3840 × 1024**: 30 colunas × 8 linhas de 128 × 128, a mesma grade da folha do corpo. Chão em **(64, 107)**, linhas L, SE, S, SO, O, NO, N, NE.
- Desenhe cada quadro **exatamente sobre o quadro do corpo** na mesma posição: abra a folha do corpo por baixo como referência e pinte só a peça numa camada separada.
- Uma folha de inimigo (26 colunas) ou de morador (10) também serve: o jogo usa a mesma coluna do corpo e esconde a camada se a folha dela tiver menos colunas.

| Pose | Colunas | Quadros |
| --- | --- | --- |
| Repouso | 0–3 | 4 |
| Caminhada | 4–9 | 6 |
| Guarda | 10–13 | 4 |
| Ação | 14–18 | 5 |
| Dano | 19–21 | 3 |
| Queda | 22–25 | 4 |
| Sentar | 26–29 | 4 |

A ordem de desenho muda com a direção (veja abaixo). Quando uma parte da peça passa por trás do corpo numa direção em que a camada fica na frente, apague essa parte no desenho, como nas camadas KayKit do guarda-roupa. Também dá para deixar a camada sempre na frente e recortar tudo à mão, com `"z"` positivo nas oito direções no `visual` do item.

## A folha `_maos` (armas com camada)

Hoje a arma da classe é desenhada no próprio corpo, na folha `<classe>_c<cabelo>_r<roupa>_equipado.png`. Para a arma vir de uma camada, o corpo precisa de uma terceira folha:

- **`<classe>_c<cabelo>_r<roupa>_maos.png`**: as mesmas poses e quadros da `_equipado`, com as **mãos em pose de empunhar e vazias**. Sem arma, sem broquel, sem grimório e sem terço. As mãos fecham em volta de onde o cabo vai passar.
- O jogador usa a `_maos` no lugar da `_equipado` só quando a arma vestida tem camada com PNG **e** a folha `_maos` existe. Sem uma das duas, nada muda: a arma desenhada na `_equipado` continua.
- Com a `_maos`, a mão secundária sem PNG não aparece. Entregue o broquel, o grimório e o terço da classe junto com a `_maos`.
- As camadas `arma` e `mao_secundaria` vêm com `"quando": "maos"`: só aparecem com a arma em punho (guarda, golpe, recarga). Com as mãos livres, a arma some, como hoje. Para mostrar a arma guardada (bainha, coldre), acrescente uma parte com `"quando": "livre"`.
- A aljava, o polvarinho e o terço também estão com `"quando": "maos"` porque as folhas `_livre` e `_equipado` atuais ainda desenham esses objetos. Quando o corpo deixar de desenhá-los, troque para `"sempre"` em `por_tipo` de `data/visual_equipamentos.json`.
- Faça as quatro combinações de cabelo e roupa (`c0_r0` a `c1_r1`) e rode as âncoras (seção seguinte).

## Ordem de desenho por direção

Valores de `data/visual_equipamentos.json`. O corpo é 0. Número negativo fica atrás do corpo, positivo na frente; entre duas camadas, a de número maior fica por cima.

| Camada | L | SE | S | SO | O | NO | N | NE |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Capa | −2 | −2 | −2 | −2 | −2 | 5 | 5 | 5 |
| Aljava (tipo) | −3 | −3 | −3 | −3 | −3 | 4 | 4 | 4 |
| Arma (mão direita) | 3 | 3 | 3 | −1 | −1 | −1 | −1 | 3 |
| Mão secundária (esquerda) | −1 | −1 | 3 | 3 | 3 | 3 | −1 | −1 |
| Polvarinho (tipo) | 3 | 3 | 3 | 3 | 3 | −1 | −1 | −1 |
| Pescoço | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 2 |
| Rosto | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 |
| Chapéu | 6 | 6 | 6 | 6 | 6 | 6 | 6 | 6 |

A regra por trás: a capa e a aljava ficam atrás do corpo quando a personagem olha para a câmera e na frente quando ela dá as costas. A mão direita fica do lado da câmera em L, SE, S e NE; a esquerda, em S, SO, O e NO. Na frente (S), as duas mãos ficam diante do tronco. Um item pode trocar a ordem com o próprio `"z"`.

## Âncoras do corpo

Cada folha de corpo tem um arquivo `assets/visuais/ancoras/<folha>.json` com a posição de sete pontos em cada um dos 240 quadros. As peças ancoradas usam esses pontos.

| Âncora | Ponto | Cor do marcador |
| --- | --- | --- |
| `cabeca` | Topo do crânio, no eixo da cabeça | `#ff00ff` |
| `rosto` | Eixo da cabeça na linha dos olhos | `#00ffff` |
| `pescoco` | Eixo da cabeça onde a nuca entra na gola | `#ffff00` |
| `mao_direita` | Centro do punho direito | `#ff0000` |
| `mao_esquerda` | Centro do punho esquerdo | `#0000ff` |
| `costas` | Meio das costas, entre as omoplatas | `#00ff00` |
| `cintura` | Meio da cintura, na linha do cinto | `#ff8000` |

Na vista de frente (S), em repouso, as âncoras padrão ficam assim (pixels da célula 128 × 128):

```
         0                                      127
       0 +-----------------------------------------+
         |                                         |
      16 |                   C   cabeca (62,16)    |
         |                .-----.                  |
      34 |                |  R  |  rosto (62,34)   |
      43 |                 \ P /   pescoco (62,43) |
      55 |              /   K   \  costas (62,55)  |
   66-72 |          D  |    W    |  E              |
         |              \_______/                  |
         |               |     |   D mao_direita (46,66)
         |               |     |   E mao_esquerda (78,68)
     107 |                  +      chão (64,107)   |
     127 +-----------------------------------------+
```

A mão direita da personagem fica à esquerda da tela quando ela olha para a câmera (SE, S, SO) e à direita nas outras direções.

### Marcadores do Codex (o modo certo)

1. Faça um PNG com a **mesma grade da folha do corpo** (3840 × 1024), fundo transparente, e pinte em cada quadro **um pixel opaco** de cada cor da tabela no ponto da âncora. Sem antialiasing.
2. Salve em `tools/sprites/autoria/ancoras/<folha>_ancoras.png` (a pasta `autoria` fica fora da importação do Godot). Exemplo: `tools/sprites/autoria/ancoras/mago_c0_r0_livre_ancoras.png`.
3. Na pasta que tem `project.godot`, com Python 3 e Pillow:

```sh
python3 tools/sprites/ancoras.py todas
```

O comando refaz o JSON de todas as folhas de classe (`_livre`, `_equipado` e `_maos`). Usa os marcadores quando eles existem e o modo automático nas outras. Quadro sem marcador de uma âncora recebe a estimativa automática, e o comando avisa quantos faltaram. Uma folha só:

```sh
python3 tools/sprites/ancoras.py marcadores tools/sprites/autoria/ancoras/mago_c0_r0_livre_ancoras.png --corpo assets/visuais/mago_c0_r0_livre.png
```

### Modo automático (reserva)

Sem marcadores, `ancoras.py` estima as âncoras pelo alfa da folha: o topo da silhueta, o estreitamento do pescoço, as proporções do corpo e a cabeça seguida quadro a quadro por comparação com o repouso. Os JSON automáticos usam essas estimativas. O capoeirista exporta as marcas articuladas da própria pintura. Para um coque alto, uma arma junto do rosto ou uma queda fora do eixo, confira as marcas na folha e corrija a pintura ou os marcadores de origem.

Para conferir, desenhe as âncoras sobre a folha:

```sh
python3 tools/sprites/ancoras.py previa assets/visuais/mago_c0_r0_livre.png -o /tmp/previa-ancoras.png
```

Folha sem JSON (um inimigo ou morador, por exemplo) usa as âncoras padrão por direção de `data/visual_equipamentos.json`, com o deslocamento de cada pose. `python3 tools/sprites/ancoras.py padrao` recalcula esses números a partir dos JSON.

## Limites da figura

Corpo e camadas são montados numa imagem de **192 × 208 px**: a célula do corpo com 64 px livres em cima, 32 de cada lado e 16 embaixo. O que passar disso é cortado. A copa e a aba usam os limites do molde de cada peça.

## Testar

```sh
xvfb-run -a godot --path . --rendering-driver opengl3 res://tools/testes/camadas.tscn -- /tmp/einhenhar-camadas
```

Sem monitor, use `xvfb-run -a`; com monitor, rode só o `godot`. O teste gera PNGs de exemplo em `user://teste_camadas` (chapéu, óculos, lenço tingido, capa, espada só na versão do Espadachim e broquel), veste o Espadachim no porto e compara cada quadro da figura montada com a montagem esperada pelas regras deste guia. Termina com `camadas ok`. Na pasta ficam:

| Arquivo | O que mostra |
| --- | --- |
| `provador-maos.png` | A figura montada (corpo + camadas) nas 8 direções, uma coluna por pose, com a folha `_maos` |
| `provador-livre.png` | O mesmo com as mãos livres: a espada e o broquel somem |
| `porto-vestido.png`, `mapa-vestido.png` | A personagem vestida no porto em 3D e no mapa 2D, nas 8 direções |
| `porto-sem-camadas.png`, `porto-espada-guardada.png` | O antes e o depois sem camada visível: precisam ser iguais |

Para ver uma peça nova no jogo, cadastre o `visual` do item, ponha o PNG na pasta e vista a peça pela bolsa. O Godot carrega o PNG mesmo antes de importar. Antes do commit, rode `godot --headless --import` e versione o PNG com o `.import`.

## Checklist de entrega de uma peça

- [ ] PNG no formato do modo (512 × 64 ou 512 × 128 na ancorada; 3840 × 1024 na folha inteira), fundo transparente, sem sombra no chão.
- [ ] Pivô (32, 48) no ponto certo da peça, nas oito células.
- [ ] Folha inteira desenhada sobre a folha do corpo certa (`_maos` para armas e mão secundária, `_livre` e `_equipado` para capas).
- [ ] Partes que passam atrás do corpo apagadas nas direções em que a camada fica na frente.
- [ ] `visual` no item do catálogo e o pedido marcado em [pedidos/equipamentos.md](pedidos/equipamentos.md).
- [ ] Captura do teste conferida nas oito direções e nas sete poses, ao lado do jogador no cais.
- [ ] Arma com camada: folha `_maos` das quatro combinações de cabelo e roupa, JSON de âncoras refeito (`ancoras.py todas`).
