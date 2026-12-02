# Elenco de Fortaleza

Escolha uma classe em humanos/PNG ou uma criatura em inimigos/PNG. Cada arquivo representa uma direção e cada linha representa uma ação. Os projetos por camadas estão em piskel/projetos. As fontes e os comandos de regeneração ficam em humanos/LEIA-ME.md, inimigos/ameacas_anime/README.md e piskel/LEIA-ME.md.

Para recriar os atlas do jogo, execute a partir desta pasta com Python 3 e Pillow (substitua PASTA_DO_JOGO pelo diretório do project.godot).

```sh
python3 exportar.py --humanos humanos/PNG --inimigos inimigos/PNG --jogo PASTA_DO_JOGO
```





## Moradores do cais

As folhas em moradores/PNG têm oito direções por personagem, com repouso na primeira linha e caminhada na segunda. Os desenhos de Francisco, Tia Simoa e Joana são individuais. Os trabalhadores da jangada compartilham o mesmo traje.
