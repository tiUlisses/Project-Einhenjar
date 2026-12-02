# Fontes editáveis do elenco no Piskel

Os arquivos desta pasta abrem no Piskel pelo comando de importar um projeto `.piskel`. Todos os projetos incluídos mostram a vista sudeste. Os nomes seguem `classe/modo/c0-r0`, em que `c` seleciona o desenho de cabelo e `r` seleciona o figurino. A primeira opção de cada peça usa o número 0; a segunda usa o número 1.

O projeto da Atiradora mantém dez planos com braços, pernas, figurino, cabelos, rosto, mãos e objetos. Os outros quatro jogadores usam cinco planos para figura integral, apoios das pernas e equipamento. Partes que compartilham o gesto, como a mão e o arco tensionado, permanecem pintadas na mesma matriz de ataque.

| Estado | Quadros na linha de tempo | Tempo por quadro no jogo |
| --- | --- | --- |
| Repouso | 1–4 | 200 ms |
| Caminhada | 5–10 | 120 ms |
| Guarda | 11–14 | 170 ms |
| Ação | 15–19 | 115 ms |
| Dano | 20–22 | 130 ms |
| Queda | 23–26 | 155 ms |
| Sentar, disponível nas cinco classes | 27–30 | 195 ms |

O Piskel usa 8 fps na prévia contínua. A galeria e os manifestos do pacote conservam as durações por estado. Nos seis inimigos, a camada Figura inteira permite retocar a animação sem desunir articulações. As matrizes desenhadas e o gerador ficam em inimigos/ameacas_anime.

## Recriar uma direção

Use Python 3 com Pillow. O argumento `--humanos` aponta para o diretório que contém `animar.py`, as matrizes de figurino e rosto e a pasta de folhas `PNG/`. O argumento `--inimigos` aponta para o diretório que contém `fontes/` e as folhas `PNG/` dos inimigos. A árvore de folhas das classes usa `PNG/classe/modo/c0-r0/SE.png`. A dos inimigos usa `PNG/nome_padrao/SE.png`.

```sh
python3 exportar_piskel.py --humanos ../humanos --inimigos ../inimigos --saida projetos --classe atirador --direcao NO
```

O mesmo comando aceita `--classe classes`, `--classe inimigos` ou `--classe todos`, e `--direcao todas`. Para conferir arquivos já exportados, acrescente `--etapa verificar`. A verificação reabre cada projeto gravado, lê os PNGs embutidos nas camadas e compara a composição RGBA com a célula equivalente na folha daquela direção. O processo conserva a transparência e os valores intermediários de alfa.
