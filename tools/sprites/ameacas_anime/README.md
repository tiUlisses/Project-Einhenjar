# Ameaças do porto

Os seis inimigos usam desenhos de corpo inteiro. Cada pasta traz cinco vistas autorais. As três vistas à esquerda são derivadas por simetria. A marcha alterna dois contatos pintados. A guarda, o golpe e a queda partem de desenhos distintos. O registro da sola na célula de 128 × 128 usa o pivô (64, 107).

Para regenerar uma ameaça, use Python 3 com Pillow. No repositório, a partir da pasta que contém `project.godot`:

```sh
python3 tools/sprites/ameacas_anime/animar.py --ator fuliginoso --galeria /tmp/elenco-inimigos/PNG --jogo .
```

A partir da raiz do arquivo de autoria extraído:

```sh
python3 inimigos/ameacas_anime/animar.py --ator fuliginoso --galeria inimigos/PNG --jogo PASTA_DO_PROJETO_GODOT
```

Repita `--ator` para selecionar outros inimigos na mesma operação. Os identificadores são `capanga-dos-studart`, `atirador-de-aluguel`, `fuliginoso`, `automato-de-lume`, `devedor` e `o-cobrador`. O gerador grava as oito folhas por direção, o atlas compacto e a folha de compatibilidade. No projeto, o bestiário pode ser atualizado com `python3 tools/sprites/compacto/gerar_bestiario.py`.
