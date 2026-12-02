# Pedidos de arte: marcas de estado

Os estados de combate que as habilidades aplicam já funcionam no jogo (`scripts/combat/estados.gd`). Hoje cada um aparece como um ponto colorido acima da cabeça de quem está sob ele. Na HUD, os estados do jogador aparecem como círculos com a inicial, embaixo do painel de vida, com os segundos que faltam. Este pedido é a arte dos ícones.

Legenda e formato geral: [README desta pasta](README.md).

## Onde a arte entra

- **Arquivo:** `assets/interface/estados_anime.png`.
- **Grade:** uma linha só, com ícones de 48 × 48 px, na ordem da tabela abaixo (coluna 0 = Lento). São 15 ícones, então o PNG tem 720 × 48 px. Um estado novo entra no fim da linha e no fim de `ORDEM_ICONES` em `scripts/combat/estados.gd`.
- **Na tela:** o ícone aparece com 14 px acima da cabeça (o personagem tem uns 73 px de altura no mapa) e com 24 px na HUD. Precisa ler bem pequeno: silhueta forte, contorno escuro, fundo transparente e no máximo duas cores além do contorno.
- **Troca:** basta salvar o PNG. Quando o arquivo existe, o jogo troca os pontos e as iniciais pelos ícones sem mudar código.
- **Estilo:** o mesmo dos ícones de técnica (`assets/interface/tecnicas_anime.png`), mas sem moldura. Ceará de 1850, noir e industrial: latão, couro, fuligem, Lume azul. Nada de símbolo moderno (raio de energia, cadeado, escudo de videogame).

## Os estados

Todos têm duração em segundos e somem sozinhos. Controle (Atordoado, Derrubado, Preso, Lento, Provocado) dura a metade em chefes e elites.

| Coluna | Id | Nome | O que faz no jogo | Cor de hoje | Ideia para o ícone |
|---|---|---|---|---|---|
| 0 | `lento` | Lento | Anda mais devagar (o valor é a fração a menos, até 80%). | azul claro | Uma bota afundando em lama ou areia molhada. |
| 1 | `apressado` | Apressado | Anda mais rápido (fração a mais). | amarelo pálido | Bota com três riscos de vento atrás. |
| 2 | `atordoado` | Atordoado | Não anda nem ataca. Interrompe o golpe que o inimigo estava preparando. Já tem estrelinhas girando acima da cabeça; o ícone soma a elas. | amarelo | Três estrelinhas de chapéu de couro ou um sino tocando. |
| 3 | `derrubado` | Derrubado | Igual ao Atordoado, mas por um golpe que joga no chão. | laranja | Um corpo deitado ou uma botina virada. |
| 4 | `preso` | Preso | Ataca, mas não anda (laço, rede, raiz, corrente). | marrom | Laço de corda de vaqueiro fechado num tornozelo. |
| 5 | `provocado` | Provocado | O inimigo só ataca quem provocou. | vermelho | Um olho bravo ou um dedo apontando. |
| 6 | `sangrando` | Sangrando | Perde vida a cada meio segundo. | vermelho-escuro | Gota de sangue com um corte. |
| 7 | `queimando` | Queimando | Perde vida a cada meio segundo (fogo ou Lume). | laranja | Chama pequena; se for de Lume, com miolo azul. |
| 8 | `envenenado` | Envenenado | Perde vida a cada meio segundo. | verde | Frasco de boticário com caveira ou gota verde. |
| 9 | `vulneravel` | Vulnerável | Recebe mais dano de todo mundo (fração a mais). | violeta | Couraça rachada. |
| 10 | `protegido` | Protegido | Recebe menos dano (fração a menos, até 90%). De 50% para cima também não é empurrado. | dourado | Broquel de couro com cravos de latão. |
| 11 | `escudo` | Escudo | Vida extra que absorve o dano até acabar. Somar escudos aumenta o valor. | azul-gelo | Bolha ou véu de água de chuva (a chuva dos Despertos). |
| 12 | `firme` | Firme | Quase não é empurrado (empurrão × 0,25). | areia | Pés plantados com uma linha de chão. |
| 13 | `marcado` | Marcado | Recebe mais dano de quem marcou. | dourado | Alvo de pano com um furo ou uma cruz de giz. |
| 14 | `cego` | Cego | Erra o próximo golpe e o estado some. | cinza | Olho com uma faixa ou fuligem na frente. |

## Estados que podem entrar (proposta)

Os kits pedem quatro estados que ainda não existem (ver a seção 7.1 de [personagem e progressão](../../design/personagem-e-progressao.md)). Se o código os criar, eles entram nas colunas 15 a 18. Não precisa desenhar antes disso; fica a ideia:

| Id | Nome | O que faria | Ideia para o ícone |
|---|---|---|---|
| `fortalecido` | Fortalecido | Causa mais dano (Toque de Corneta, Estandarte Fincado, versos do Repentista nos aliados). | Punho fechado com um laço de fita de estandarte. |
| `enfraquecido` | Enfraquecido | Causa menos dano (Peleja, último verso do Martelo Agalopado). | Facão de ponta quebrada ou caída. |
| `calado` | Calado | Perde o golpe que preparava e não começa técnica (Martelo Agalopado). | Boca atravessada por um verso de cordel ou um X de linha. |
| `imune` | Bento | Não recebe efeito ruim (Reza Forte no grau 3). | Fita de santo amarrada no pulso. |

## Fora deste pedido

- As técnicas que aplicam cada estado estão nos pedidos de cada classe (`skills-<classe>.md`).
- O brilho de chuva dos Despertos e as auras de bênção são efeitos de técnica, não marcas de estado.
