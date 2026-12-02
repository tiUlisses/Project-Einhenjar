# Cinco classes de Fortaleza

O pivô dos quadros de 128 × 128 é (64, 107). Cada classe oferece duas opções de cabelo, duas roupas, mãos livres ou equipamento, oito direções e sete animações. O jogo desenha a sombra de contato sobre o piso.

## Matrizes

- Para Espadachim, Mago, Arqueiro e Acólito, **matrizes-corpo/** contém pinturas completas em S, SE, L, NE e N para os quatro figurinos. Corpo, ombros, nuca e cabeça pertencem à mesma figura. As botas têm o contorno da sola no desenho-mestre. A versão em combate incorpora a pegada original na espada, no arco, no livro ou no terço. Há matrizes independentes para o gesto de mãos livres e a postura sentada.
- **herois_inteiros.py** aplica respiração, preparação e alcance do golpe, recuo, queda e ciclo de passada. Em caminhada separa os apoios abaixo do quadril, mantendo a parte superior contínua. O registro do chão é medido na silhueta a cada quadro. O banco de ataque usa dedos e arma pintados juntos. Para repouso equipado, a arma se prende à mão da figura relaxada.
- Para a Atiradora, **animar.py**, **acabamento.py**, **figurinos.py**, **rostos.py**, **girar_rostos.py** e os diretórios **matrizes-anatomia**, **matrizes-trajes**, **matrizes-rostos** e **giro-rostos** conservam o processo aprovado de linhas articuladas, traje e cabelo.
- **manifesto.json** descreve as sete ações e durações do autor. Cada PNG em **PNG/** corresponde a uma direção. Em cada linha ficam os quadros válidos da animação; os demais são transparentes.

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

As quatro novas escolas usam cinco planos de composição no Piskel. Durante o ataque e o repouso, alguns planos ficam vazios, conforme a oclusão ou o uso da figura inteira. A Atiradora conserva dez planos.
