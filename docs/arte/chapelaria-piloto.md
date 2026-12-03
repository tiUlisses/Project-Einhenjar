# A palha e a flor

A **palha de carnaúba** veste a testa com uma faixa escura. A aba projeta uma pequena borda sobre a franja. A **flor** prende uma mecha junto à têmpora direita. Ela aparece junto à orelha na vista frontal, acompanha a cabeça quando o personagem vira e pode ficar escondida pelo cabelo no perfil oposto. Os dois pilotos estão em avaliação visual.

![Seis figurinos de classe com a cabeça livre, com palha e com flor. A parte inferior mostra a Atiradora andando e o Capoeirista gingando nos oito ângulos.](anime-compacto/Chapelaria-piloto.webp)

A primeira parte da prancha amplia os pixels do corpo duas vezes, com a mesma direção e o mesmo figurino nas três linhas. As duas faixas inferiores ampliam a cabeça três vezes. A prancha usa os sprites, os encaixes por quadro, o corte do cabelo e a ordem de desenho usados na composição do jogo.

## Ficha dos pilotos

Os limites usam a **largura e a altura do crânio de cada corpo na direção desenhada**. O cabelo solto, tranças e coque podem ultrapassar esse contorno. O cálculo da escala é uniforme, para manter o desenho de cada pétala e a inclinação da aba.

| Medida | Palha de carnaúba | Flor |
| --- | --- | --- |
| Tamanho máximo em relação ao crânio | 122% da largura × 50% da altura | 40% da largura × 35% da altura |
| Faixa medida nas 24 combinações de classe, corte e figurino, arredondada ao pixel | 24–35 px de largura × 10–16 px de altura | 7–10 px de largura × 8–11 px de altura |
| Pivô dentro da peça | Centro da junção entre a faixa e a aba, a 80% da altura pintada | Raiz do grampo, no encontro do cálice com o caule, marcada em cada vista |
| Apoio no corpo | Testa, dentro da massa pintada, acima dos olhos | Têmpora direita, dentro da mecha |
| Cabelo e profundidade | A copa recolhe os fios que entrariam no seu interior. A franja, as costeletas e as tranças continuam abaixo da aba | A mecha conserva o volume. Nas vistas SO, O e NO, a cabeça passa à frente da presilha |

## Critérios para desenhar a próxima peça

1. Desenhar oito células transparentes de **64 × 64 px** na ordem L, SE, S, SO, O, NO, N, NE. Rever a luz no corte de cada vista e a aproximação da aba em perspectiva. A luz e o contorno precisam combinar com a pintura da Atiradora.
2. Escolher o apoio e marcar no desenho o ponto físico que encosta na cabeça. Uma copa usa a costura interna da faixa. Um adorno assimétrico acompanha a mesma orelha nas oito vistas. Registrar o pivô dentro dos pixels pintados de cada célula.
3. Encaixar a forma na grade corporal de **128 × 128 px**. Arredondar os tetos de largura e altura para baixo e aplicar o menor dos dois fatores de escala. Usar a massa do rosto na altura do olho para medir a largura do crânio. Usar crânio e nuca para medir a altura. Ao trocar o cabelo, verificar o que passa à frente e o que entra sob a copa.
4. Em cada quadro, exigir **pelo menos três pixels de contato** entre peça e cabeça na vizinhança de 3 × 3 px do pivô. Os dois desenhos devem ter alfa de pelo menos 96/255 nos mesmos pixels. A testa inclinada deve levar junto o eixo da aba. Reprovar uma cava transparente na franja, a copa atravessada pelo coque, ou a flor pulando para a orelha oposta.
5. Rever a linha dos olhos no perfil e nas diagonais à escala de jogo. Nos pontos dos olhos expostos, a camada à frente deve ter alfa de no máximo 25/255. Ver também os dois lados do passo, a guarda, a ação, o dano, a queda e o sentar. Na Estiva, incluir a ginga nos dois sentidos.
6. Comparar a peça em todas as seis classes, com os dois cortes, os dois figurinos e os estados livre e equipado. No jogo, equipar e tirar a peça na mochila e conferir a mesma figura no porto. Usar a prancha para a decisão visual antes de incorporar outro modelo ao catálogo.

## Reproduzir a prova

Na raiz do projeto, com Python 3 e Pillow, executar em ordem após alterar pinturas ou âncoras.

```sh
python3 tools/sprites/vestuario/modelar_chapeus.py
python3 tools/sprites/vestuario/conferir_chapeus.py
python3 tools/sprites/vestuario/prancha_chapelaria.py
```

A conferência percorre **26.112 combinações de peça e quadro**, incluindo os 24 quadros de cada linha de ginga, e **21.216 amostras da linha dos olhos**. A prancha é uma seleção desses desenhos. Para conferir no compositor real com Godot, rodar a [cena de teste das camadas](../../tools/testes/camadas.tscn). Ela veste os dois pilotos, verifica o contato e compara a cabeça com o quadro renderizado no mesmo visor usado pela mochila e pelo porto.
