# Civis de Fortaleza

Os 21 personagens de `data/npcs.json` e sete variantes das escolas têm pinturas próprias. As variantes incluem cinco mestres, o Tangerino e Romão. Cada pasta em `matrizes/` reúne cinco PNGs transparentes de corpo inteiro. Os nomes de vista são S, SE, E, NE e N. A diagonal frontal mostra o rosto e a posterior mostra a nuca. Ao editar uma vista, preserve a cor da pele, o volume do cabelo, a altura da gola e os acessórios que identificam a pessoa.

A autoria parte de giros originais gerados para Fortaleza, com figurinos baseados na caracterização do prólogo. O tratamento das pinturas preserva o desenho unido de rosto, pescoço e torso. As fontes registradas aqui são as matrizes já recortadas e prontas para repintura. As sombras de contato e o brilho dos Despertos são produzidos pelo jogo.

Para reconstruir os atlas, execute na raiz do projeto com Python 3 e Pillow instalados.

```sh
python3 tools/sprites/prologo/animar_civis.py
```

Um ID limita a exportação a um personagem. O comando abaixo recompõe a folha do Menino do Mucuripe.

```sh
python3 tools/sprites/prologo/animar_civis.py menino
```

Cada arquivo em `assets/visuais` tem 1.280 × 1.024 px. As oito linhas seguem L, SE, S, SO, O, NO, N e NE. As primeiras quatro colunas marcam a respiração e as seis seguintes formam a passada. O ponto de apoio em repouso é (64, 107). A projeção do passo em S e N alterna os pés em profundidade. Em perfil, o avanço se projeta na horizontal. A proporção infantil do Menino também recebe a escala configurada na cena.

O prólogo e o cais usam a mesma articulação de mangas e botas. Marque em `tools/sprites/civis/passada.py` qual mão sustenta um objeto quando o personagem carrega jornal, embrulho, guarda-sol ou maleta. A outra manga inicia o balanço pelo ombro e chega ao punho em oposição à perna. Confira os seis tempos de perfil e de costas e verifique se a bainha das roupas longas cobre a união das botas. A sola de apoio toca a linha 107 em cada tempo.

## Retratos de diálogo

Os bustos dos 16 interlocutores da base e das sete variantes falantes ficam em `retratos/`. Conserve no retrato a expressão, o tom de pele, a gola e os acessórios que o jogador viu no cenário. O enquadramento usa a moldura do elenco do cais. Para refazer os PNGs de 192 × 192 px de `assets/interface/prologo/`, execute na raiz do projeto.

```sh
python3 tools/sprites/prologo/enquadrar_retratos.py
```
