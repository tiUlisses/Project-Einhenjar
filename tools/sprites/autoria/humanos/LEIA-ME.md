# Seis classes de Fortaleza

O pivô dos quadros de 128 × 128 é (64, 107). Cada classe oferece duas opções de cabelo, duas roupas, mãos livres ou equipamento, oito direções e sete animações. O jogo desenha a sombra de contato sobre o piso.

## Matrizes

- Para Espadachim, Mago, Arqueira, Acólito e Capoeirista, **matrizes-corpo/** contém pinturas completas em S, SE, L, NE e N para os quatro figurinos. Corpo, ombros, nuca e cabeça pertencem à mesma figura. As botas têm o contorno da sola no desenho-mestre. A versão em combate incorpora a pegada original na espada, no arco, no livro ou no terço. Há matrizes independentes para o gesto de mãos livres e a postura sentada.
- **herois_inteiros.py** aplica respiração, preparação e alcance do golpe, recuo, queda e ciclo de passada. Na caminhada, a Atiradora articula os membros em `animar.py`, o Capoeirista usa a ginga de `capoeira.py` e as quatro outras escolas articulam o corpo pintado em `passada_pintada.py`. O registro do chão é medido na silhueta a cada quadro. O banco de ataque usa dedos e arma pintados juntos. Para repouso equipado, a arma se prende à mão da figura relaxada.
- Para a Atiradora, **animar.py**, **acabamento.py**, **figurinos.py**, **rostos.py**, **girar_rostos.py** e os diretórios **matrizes-anatomia**, **matrizes-trajes**, **matrizes-rostos** e **giro-rostos** conservam o processo aprovado de linhas articuladas, traje e cabelo.
- **manifesto.json** descreve as sete ações e durações do autor. Cada PNG em **PNG/** corresponde a uma direção. Em cada linha ficam os quadros válidos da animação; os demais são transparentes.

### Matrizes da roda e da trilha

O Capoeirista abre a ginga sobre joelhos flexionados. Em `pintura_da_estiva.py`, cada vista conserva o contorno, o tecido e o sombreamento da pintura aprovada. As cabeças em `matrizes-corpo/capoeirista/rostos-pintados.webp` têm duas fileiras, crespo e tranças, e cinco colunas, S, SE, L, NE e N. O pescoço serve de pivô comum para a cabeça, gola e chapéu. Em `capoeira.py`, ombros, cotovelos e punhos alternam em oposição às pernas na passada. A mão sobe à frente da manga na troca de guarda. A navalha acompanha a palma direita com os dedos sobre o cabo. Chute, queda e assento usam as mesmas peças pintadas da caminhada.

Na Arqueira, a corda tensionada e os dedos junto ao rosto pertencem à matriz `combate`. A matriz `soltura` abre a mão que dispara. A versão `livre` usa as mãos vazias. As matrizes de penteado e figurino são independentes nas oito combinações de cada classe.

## Gerar as folhas

Com Python 3.9+ e Pillow 10+, execute na pasta que contém animar.py.

```sh
python3 animar.py --classe mago --saida PNG
python3 animar.py --saida PNG --trabalhos 4
```

Para exportar planos editáveis da guarda sudeste no segundo cabelo, primeiro traje, com equipamento, execute:

```sh
python3 animar.py --camadas mago SE guarda 2 1 1 0 --saida Planos-da-guarda
```

As cinco escolas de matriz integral usam cinco planos de composição no Piskel. Durante o ataque e o repouso, alguns planos ficam vazios, conforme a oclusão ou o uso da figura inteira. A Atiradora conserva dez planos.


### Caminhada das seis escolas

A Atiradora é a referência de ritmo. Em cada passo, o braço direito acompanha o avanço do pé esquerdo e o braço esquerdo acompanha o pé direito. Nas vistas de frente e de costas, as solas avançam em profundidade sobre trilhos paralelos. Em perfil e nas diagonais, o cotovelo abre espaço entre a mão próxima e a cintura. Preserve as cores das mangas, o contorno das mãos e os detalhes do traje de cada escola quando desenhar os intervalos.

A partir da raiz do projeto, os comandos abaixo atualizam as folhas, as marcas anatômicas e os editáveis de Espadachim, Arqueira, Mago e Acólito. O segundo comando recompõe as camadas sudeste das seis escolas e verifica os dois punhos contra a tinta do atlas a cada passada.

```sh
python3 tools/sprites/autoria/humanos/publicar_empunhaduras.py --modo ambos espadachim arqueiro mago acolito
python3 tools/sprites/compacto/prova_passada.py --prancha
```

Em cada perfil, pelo menos um dos seis quadros deve abrir **24 px entre os centros das duas solas**, tanto nas juntas quanto nos pixels dos sapatos ou pés. Nos dois perfis da Atiradora e do Capoeirista, a menor abertura máxima das juntas é 26 px. Nas quatro escolas pintadas, a versão anterior chegava a 18 px; o novo contato alcança 26 a 31 px conforme o figurino. Verifique também o estreitamento na passagem, quando o pé de trás se recolhe.

Compare o contato das solas e a abertura dos cotovelos na [prancha animada das seis escolas](../../../../docs/arte/anime-compacto/Caminhada-das-seis-escolas.webp). Cada coluna representa uma classe. As oito linhas mostram o mesmo ciclo de seis quadros rotacionado no cenário.

### Caminhada e combate da Roda da Estiva

Na folha principal os seis quadros de caminhada alternam pé e braço opostos. Os quatro da guarda estacionária passam pelas duas bases. As quatro folhas de cada modo de arma com sufixo `_ginga_livre` ou `_ginga_equipado` acompanham o deslocamento de combate. Cada linha conserva uma das oito orientações do peito.

| Movimento | Colunas | Tempo por quadro |
| --- | --- | --- |
| Avançar | 0–5 | 110 ms |
| Recuar | 6–11 | 110 ms |
| Passo à esquerda do personagem | 12–17 | 110 ms |
| Passo à direita do personagem | 18–23 | 110 ms |

Execute os dois comandos na pasta deste arquivo para publicar os atlas, as marcas de encaixe e as pranchas. A prova recompõe os quadros PNG e verifica o apoio, as duas solas e as palmas da ginga.

```sh
python3 capoeira.py
python3 prova_capoeira.py
```
