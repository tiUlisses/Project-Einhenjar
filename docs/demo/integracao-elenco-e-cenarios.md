# Integração do elenco com os próximos cenários

A Greve do Porto é a referência de escala e de movimento para as próximas áreas de Einhenhar Saga. O próximo ciclo de desenvolvimento prioriza cenários, métricas de jogo e estruturas de gameplay. A equipe revisará a HUD e os efeitos das habilidades quando os novos módulos tiverem fluxos jogáveis.

## Referência para cenários e encontros

As cinco classes da demo são Espadachim, Mago, Arqueiro, Acólito e Atirador. O sprite usa células de 128 × 128 px e o ponto de apoio dos pés fica em (64, 107), contado a partir do canto superior esquerdo. As oito linhas do atlas percorrem L, SE, S, SO, O, NO, N e NE. A sombra de contato pertence ao cenário. No piso livre as solas aparecem inteiras. Ao passar por trás de um obstáculo, a geometria à frente encobre o personagem.

| Encontro na demo de referência | Composição |
| --- | --- |
| Primeira leva | 5 Capangas dos Studart |
| Segunda leva | 3 Capangas, 2 Atiradores de aluguel e 2 Fuliginosos |
| Terceira leva | 3 Capangas, 2 Atiradores, 4 Fuliginosos e 1 Autômato de Lume |
| Guarda do armazém | 1 Devedor, 1 Atirador, 1 Fuliginoso e 1 Autômato |
| Livro-caixa | O Cobrador e os Devedores convocados |

Para conferir uma integração, percorra a criação, troque cabelo e roupa, fale com Tia Simoa, conclua as três levas e entre no armazém após falar com Francisco. A derrota do Cobrador e a entrega do livro fecham o teste da missão. Confira também a retomada da campanha por classe, a origem, a experiência, a ficha, a árvore de habilidades e os cosméticos que já estavam na `main`.

## Trabalho do prólogo

O prólogo, a escola, o centro e o Passeio Público já têm desenvolvimento próprio. Ao trazer esse trabalho para a linha do elenco, revise em conjunto os pontos de entrada da cena principal, os controles, os NPCs, o diário, os diálogos e as transições de missão. O teste da greve e o roteiro do prólogo exercitam trechos diferentes da jornada.

[Trabalho existente no prólogo e nos cenários](https://github.com/tiUlisses/Project-Einhenjar/tree/claude/project-thread-vc2vel) · [Ficha e progressão](../design/personagem-e-progressao.md)
