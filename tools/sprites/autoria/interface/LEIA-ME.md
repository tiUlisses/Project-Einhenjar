# Ilustrações do porto

As matrizes preservam as pinturas originais da interface. O retrato do Cobrador utiliza um medalhão de 192 px. O livro, a gola e a cartola identificam o cobrador sem feições no armazém.

A prancha de técnicas tem 16 células quadradas. Lidas da esquerda para a direita e de cima para baixo, correspondem a Q, E e F de Espadachim, Mago, Arqueiro, Acólito e Atirador, seguidas da Garrafada. A versão de jogo ocupa 512 × 512 px. A prancha de quatro objetos reúne esquiva, livro-caixa, página arrancada e pólvora fina nessa ordem. O ícone de esquiva tem 128 px e os itens do chão ocupam células transparentes de 22 px.

## Ícones das escolas e vertentes

A pintura `escolas-e-bolsa.png` tem as técnicas das escolas e a bolsa de couro do inventário. A pintura `vertentes.png` reúne as onze supremas da tecla Z e uma passiva inicial de cada classe. O mapeamento completo entre nomes de habilidade e células está em `scripts/ui/hud.gd`. A árvore e a barra de combate compartilham as mesmas ilustrações. As células são contadas a partir de zero, por linhas, da esquerda para a direita.

Para gerar os atlas de jogo em `assets/interface/`, execute o comando a partir da raiz do projeto com Python e Pillow instalados.

```sh
python3 tools/sprites/autoria/interface/exportar_hud.py
```

## Retratos da Arqueira e do Capoeirista

As duas pinturas em `matrizes/retratos_das_classes/` mostram os mesmos rostos com figurinos distintos. A linha superior pertence à Arqueira da Passagem do Barro e a inferior ao Capoeirista da Estiva. A coluna identifica o penteado. As oito imagens de 192 px são compartilhadas pela criação de personagem, pela HUD e pelas respostas de diálogo.

```sh
python3 tools/sprites/autoria/interface/exportar_retratos_classes.py
```


## Gravuras do cais

A jangada tem a vela inclinada e a base de toras visível. A carnaúba tem as folhas em leque. O sol acompanha a linha das ondas, e a renda de bilro forma uma roseta. Esses quatro desenhos compartilham o papel claro e o ocre da estampa. A matriz conserva os recortes vazados para o fundo da interface aparecer entre os traços. O mesmo exportador da HUD dispõe as quatro gravuras nessa ordem em células transparentes de 128 × 128 px.
