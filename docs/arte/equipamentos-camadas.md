# Camadas de equipamento no boneco

O cabelo e a roupa que o jogador escolhe para sua classe formam o corpo de todas as poses. A guarda e as habilidades usam as mãos e o instrumento pintados no próprio figurino. Na ginga, a presença da navalha determina o repertório armado do Capoeirista. A criação, a escola, o porto, o provador e a cópia da esquiva compartilham o mesmo desenho para as seis classes. [Direção de anime compacto](anime-compacto/README.md)

## Encaixes visuais da demo

| Encaixe | Aparência | Onde escolher |
| --- | --- | --- |
| Topo | Chapéu de Palha de Carnaúba ou Flor de Mandacaru | **Cosméticos** na criação e guarda-roupa (**C**). A palha também pode ser equipada na mochila (**I**). |
| Rosto | Óculos, monóculo, lupa e máscara do catálogo. Os óculos também têm variante cosmética. | Mochila e guarda-roupa |
| Pescoço | Lenço, bentinho, plastrão e cachimbo do catálogo. O guarda-roupa também inclui lenço e bigode. | Mochila e guarda-roupa |
| Demais equipamentos | Ícone, descrição e atributos na ficha. O personagem exibe o traje e o instrumento de sua classe. | Mochila |

A peça equipada com aparência permitida tem prioridade sobre a escolha cosmética. Ao tirar a palha na mochila, a flor escolhida reaparece. Um quepe de campanha antiga conserva seu lugar na ficha e deixa aparecer a flor selecionada. Armas, secundárias, trajes, capas, calçados e acessórios de bolso seguem as regras de inventário, refino e conjuntos. [Regras dos equipamentos](../design/status-e-equipamentos.md#4-equipamento)

## Formato e encaixe

O corpo usa células de 128 × 128 px e assenta no ponto (64, 107). A folha normal de uma classe tem 30 quadros por direção. Um adorno usa PNG transparente de 512 × 64 px com oito células de 64 × 64, em ordem L, SE, S, SO, O, NO, N, NE. Uma segunda linha opcional guarda a variante de ação.

O arquivo `assets/visuais/ancoras/<folha_do_corpo>.json` fornece a posição por quadro. O rosto apoia na linha dos olhos, o pescoço na junção da nuca com a gola e a chapelaria nos pontos do molde do crânio. O pivô de uma peça ancorada fica em (32, 48) na célula do adorno. A folha normal cobre repouso, caminhada, guarda, ação, dano, queda e assento. A ginga tem seus próprios quadros e âncoras.

| Camada | Ordem de desenho sobre o corpo | Vista posterior |
| --- | ---: | --- |
| Pescoço | 2 | Desenhar a parte da peça visível na nuca ou nas costas. |
| Rosto | 4 | Mostrar a haste ou a tira quando ela contorna a cabeça. O bigode fica oculto nas três vistas posteriores. |
| Topo | 6 | Manter o volume da copa na palha e a posição da haste da flor em relação à mesma têmpora. |

### Proporções da chapelaria

A palha de carnaúba apoia a faixa na testa. A flor prende a mecha da têmpora direita e acompanha o giro da cabeça. Os dois pilotos definem as proporções, os pontos de contato e a prova das oito vistas. [Consultar o guia de modelagem e a prancha comparativa](chapelaria-piloto.md).

### Conferir os pontos do corpo

Para inspecionar um figurino, desenhe os marcadores sobre a própria folha. Na prévia, magenta marca o alto do crânio, ciano a linha dos olhos e amarelo o pescoço. Observe a mesma direção ao longo dos quadros de apoio, passagem e recuperação.

```sh
python3 tools/sprites/ancoras.py previa assets/visuais/mago_c0_r0_livre.png -o /tmp/previa-ancoras.png
```

O gerador do corpo articulado exporta as juntas junto com a pintura do Capoeirista. Nos figurinos que usam estimativa a partir da silhueta, confira especialmente os coques, a arma próxima à testa e a cabeça deitada. [Ferramentas de âncoras](../../tools/sprites/ancoras.py) · [Marcas de testa e de apoio](../../tools/sprites/vestuario/marcar.py)

## Cadastrar e conferir

A palha usa o mesmo molde ao ser equipada ou escolhida como cosmético. No catálogo, o item define a folha e o encaixe.

```json
{
  "id": "chapeu_de_palha_de_carnauba",
  "slot": "chapeu",
  "visual": {
    "folha": "chapeu_de_palha_de_carnauba",
    "modo": "ancorada",
    "ancora": "chapelaria",
    "gira_na_queda": true
  }
}
```

A Flor de Mandacaru é o cosmético inicial `flor`. A lista das opções visíveis fica em `scripts/actors/visual_equipamento.gd`. Os novos chapéus passam pela avaliação do desenho, do molde e dos pontos de contato nas direções e poses do personagem. O catálogo pode conservar a ficha, o ícone e o desenho de estudo enquanto a peça aguarda essa avaliação.

1. Em **Criar personagem → Cosméticos**, alterne entre **Nenhum**, **Chapéu de Palha** e **Flor de Mandacaru**. Confira os dois cabelos de cada classe e as vistas frontal, diagonal, lateral e traseira.
2. Em **Testar a greve**, abra a mochila (**I**) e equipe a palha. Vista camisa, capa e calçados. Confira os itens nos seus encaixes e os atributos na ficha enquanto o figurino original segue visível.
3. Abra o guarda-roupa (**C**), selecione a flor e retire a palha equipada na mochila. Caminhe no cais, entre em guarda e execute uma habilidade. A flor acompanha a têmpora nas transições.
4. Na criação, gire as vistas de dano, queda e assento para conferir o contato. No Capoeirista, inclua os quatro deslocamentos da ginga com e sem navalha.

A figura composta ocupa 192 × 208 px. A célula do corpo deixa margem de 32 px nas laterais, 64 px acima e 16 px abaixo. O ensaio de integração do Godot compara os quadros com a montagem esperada e captura as duas projeções. Com Godot 4.3 e OpenGL em Linux, execute na raiz do projeto.

```sh
xvfb-run -a godot --path . --rendering-driver opengl3 res://tools/testes/camadas.tscn -- /tmp/einhenhar-camadas
```

Na saída, `provador-equipado.png` e `provador-livre.png` mostram os adornos sobre as duas folhas do corpo. `porto-vestido.png` e `mapa-vestido.png` mostram as oito direções em cena. O resultado das comparações fica em `medidas.json`.

## Acervo do estudo anterior

A prancha de vestuário das seis escolas e os protótipos de camadas para armas, botas, capas e trajes registram uma proposta anterior. As fichas de paleta, material e ícone continuam disponíveis para consulta. [Pedidos originais](pedidos/equipamentos.md) · [Prancha histórica](anime-compacto/Vestuario-das-seis-escolas.webp)
