# Ícones do inventário

A fonte de cada objeto está nas [pranchas de pintura](matrizes). Cada célula de 160 × 160 px guarda uma peça em três quartos com fundo transparente. O [índice das pranchas](pranchas.json) relaciona cada posição ao ID persistente usado pelo jogo, da esquerda para a direita e de cima para baixo.

Os 85 equipamentos, 16 consumíveis, 33 materiais, 44 edições de cordel e 12 objetos de história, moeda e recompensas usam 161 arquivos de produção. As 44 edições combinam a gravura de uma das 11 histórias com o acabamento do seu nível. Os dez folhetos rasgados conservam um trecho da gravura de origem. A edição do Cobrador já cai impressa.

Para reconstruir os PNGs finais de 64 × 64 px, execute na raiz do projeto com Python 3.9 ou superior e Pillow.

```sh
python3 tools/sprites/icones_inventario/exportar.py
```

O nome de uma prancha restringe o processamento. Por exemplo, `python3 tools/sprites/icones_inventario/exportar.py provisoes` recompõe os 16 consumíveis. Para alterar uma pintura, edite sua célula na matriz RGBA e confira o desenho em 32 px na barra de itens e em 64 px na bolsa. A moldura externa de raridade e as quantidades são desenhadas pela interface.
