# Seis classes de Fortaleza

O pivô dos quadros de 128 × 128 é (64, 107). Cada classe oferece duas opções de cabelo, duas roupas, mãos livres ou equipamento, oito direções e sete animações. O jogo desenha a sombra de contato sobre o piso.

## Matrizes

- Para Espadachim, Mago, Arqueira, Acólito e Capoeirista, **matrizes-corpo/** contém pinturas completas em S, SE, L, NE e N para os quatro figurinos. Corpo, ombros, nuca e cabeça pertencem à mesma figura. As botas têm o contorno da sola no desenho-mestre. A versão em combate incorpora a pegada original na espada, no arco, no livro ou no terço. Há matrizes independentes para o gesto de mãos livres e a postura sentada.
- **herois_inteiros.py** aplica respiração, preparação e alcance do golpe, recuo, queda e ciclo de passada. Em caminhada separa os apoios abaixo do quadril, mantendo a parte superior contínua. O registro do chão é medido na silhueta a cada quadro. O banco de ataque usa dedos e arma pintados juntos. Para repouso equipado, a arma se prende à mão da figura relaxada.
- Para a Atiradora, **animar.py**, **acabamento.py**, **figurinos.py**, **rostos.py**, **girar_rostos.py** e os diretórios **matrizes-anatomia**, **matrizes-trajes**, **matrizes-rostos** e **giro-rostos** conservam o processo aprovado de linhas articuladas, traje e cabelo.
- **manifesto.json** descreve as sete ações e durações do autor. Cada PNG em **PNG/** corresponde a uma direção. Em cada linha ficam os quadros válidos da animação; os demais são transparentes.

### Matrizes da roda e da trilha

O Capoeirista abre a ginga sobre joelhos flexionados. O banco `chute` traz o apoio e a perna estendida na mesma pintura. Na caminhada e na ginga, `capoeira.py` desenha duas pernas e dois braços. A cabeça e a pintura de roupa reaproveitam as matrizes. A navalha acompanha a palma direita e recebe os dedos por cima do cabo em todas as vistas. A extensão do chute e o assento conservam suas pinturas integrais. Na Arqueira, a corda tensionada e os dedos junto ao rosto pertencem à matriz `combate`. A matriz `soltura` abre a mão que dispara. A versão `livre` usa as mãos vazias. As matrizes de penteado e figurino são independentes nas oito combinações de cada classe.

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
