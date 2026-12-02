# Pedidos de arte: mobs, invocações e objetos das classes

Tudo aqui já funciona no jogo com arte provisória: folha antiga tingida, desenho feito em código (`_draw`) ou zona procedural. Este pedido é a arte que troca o provisório. Legenda (✔ ◐ ○) e formato geral: [README desta pasta](README.md).

## Formato

- **Criaturas e invocações que andam:** anime compacto, células de 128 × 128, chão no pixel (64, 107), 8 linhas de direção (L, SE, S, SO, O, NO, N, NE) e as poses em colunas. Confira a escala ao lado do jogador no cais. Detalhes no [guia do elenco](../anime-compacto/README.md).
- **Objetos parados (vela, estandarte, arapuca):** uma vista só, quadros em linha, fundo transparente, ponto de chão no centro da base.
- **Zonas no chão:** um laço de 4 a 6 quadros desenhado como elipse 2:1 (a perspectiva do chão), em tons claros quando o código tinge pela cor da classe.
- **Onde salvar:** `assets/visuais/<id>.png`. O código acha a folha pelo nome; a troca não muda código, a não ser onde está dito "precisa de código".
- **Estilo:** Ceará de 1850, noir e industrial. Latão, couro, ferro, fuligem e o azul do Lume.

## 1. Inimigos e fauna do prólogo

| Id | Onde aparece | Arte hoje | Pedido |
|---|---|---|---|
| `capanga`, `capanga_rifle`, `cobrador`, `devedor`, `fuliginoso`, `automato_de_lume` | Greve do porto e noite dos tocados | ✔ folhas do Codex | Nada pendente. |
| `alvo_treino` | Treino das 5 escolas (as falas dizem "bonecos de pano") | ○ folha antiga `assets/sprites/alvo_treino.png` | Boneco de treino de pano e palha num poste, com remendos e um alvo de giz no peito; uns 70 px. Quadros: parado (1), apanhando (3, balança para trás e volta), estourando palha (2) para o golpe forte. Uma vista só serve. Opcional: uma variante por escola (farda velha na Academia, saco de couro no Pouso, hábito puído no Seminário). |
| `cachorro`, `bode`, `carcara` | Fauna dos mapas (`scripts/actors/fauna.gd`) | ○ folhas antigas em `assets/sprites/fauna/` | Passar para anime compacto, com parado, passo e corrida nas 8 direções. O carcará voa 18 px acima da sombra. Estas folhas também servem de base para as invocações do Arqueiro abaixo. |

## 2. Invocações e objetos das classes

### Espadachim

| Id | Técnica | Comportamento | Arte hoje | Pedido |
|---|---|---|---|---|
| `estandarte_fincado` | Estandarte Fincado (General, nv 32) | Fincado no chão por 8 s, com área de 150 px de raio que fortalece o General e protege os aliados. | ○ desenhado em código (`espadachim_estandarte.gd`) | Estandarte de haste de madeira com ponteira de latão e pano neutro (o código tinge com a cor da Casa), uns 90 px de altura. Quadros: fincar (3), tremulando em laço (4), recolher (3). Mais a zona `aura_estandarte` (elipse 2:1 de 300 px, laço). |

### Mago

| Id | Técnica | Comportamento | Arte hoje | Pedido |
|---|---|---|---|---|
| `lampiao_de_esquina` | Lampião de Esquina (base) | Objeto fincado, sem vida (não é alvo). Brota do chão em 0,18 s, arde e dispara no inimigo mais perto por até 10 s. | ◐ `assets/sprites/poste_lume.png` a 85%, com luz e halo em código (`mago_lampiao.gd`) | Poste de ferro de esquina com chama ciano de Lume. Quadros: nascer (3), arder em laço (4), disparar (2, clarão na cabeça do poste), apagar e estourar (3). |
| zonas `brasa`, `espinhos`, `chuva`, `cera` | Brasa de Caldeira (grau 3), Chão de Xique-Xique, Trovoada de Oran, Cera de Lacre | Áreas no chão com dano ou controle enquanto duram. | ○ procedurais (`mago_zona.gd`) | `brasa`: chão em brasa com fagulhas. `espinhos`: espinhos de xique-xique e areia solta. `chuva`: nuvem baixa e riscos de água, 460 px. `cera`: prévia e lacre de cera vermelha, com o preenchimento da carga. |
| `estalo` (efeito esticável) | Estalo Galvânico, Trovoada, Rasga-Céu | Arco elétrico ligando dois pontos (salto entre alvos, raio, rastro). | ○ linha quebrada em código (`mago_arco.gd`) | Arco de Lume azul desenhado na horizontal, que o código estica e gira entre os dois pontos. 3 a 4 quadros. **Precisa de código:** o `EfeitoAnime` ainda não estica entre dois pontos. |

### Arqueiro

| Id | Técnica | Comportamento | Arte hoje | Pedido |
|---|---|---|---|---|
| `cao_de_caca` | Cão e Carcará e Matilha (Mateiro) | Companheiro que segue o Arqueiro; na Matilha, caça o alvo por 6 s, salta e morde. | ◐ folha antiga `fauna/cachorro` (`arqueiro_bicho.gd`) | Cão de caça magro do sertão, pelo cor de barro, coleira de couro. Parado, corrida (6), salto e mordida (3), dano e queda; 8 direções. |
| `carcara` | Cão e Carcará (Mateiro) | Ave de companhia que voa 30 px acima da sombra, marca o alvo das flechas e bica. | ◐ folha antiga `fauna/carcara` | Carcará de capuz preto e bico amarelo. Planando em laço (4), bater de asas (4), mergulho e bicada (3), dano e queda. |
| `chocalho_de_isca` | Chocalho de Isca (base) | Vara fincada que provoca os inimigos em volta e apanha no lugar do Arqueiro. | ○ desenhado em código (`arqueiro_chocalho.gd`) | Vara com chocalho de boi de latão, uns 50 px. Cair e fincar (3), balançando em laço (4), golpe recebido (2), quebrar (3). |
| `arapuca` | Arapuca (Mateiro) | Armadilha no chão que prende e deixa vulnerável quem pisa. | ○ desenhado em código (`arqueiro_armadilha.gd`) | Laço de corda de caroá e vara envergada, 48 px de largura. Armando (3), armada em laço discreto (2), disparo (3, a vara pula e o laço fecha), recolher (2). |
| `boi_manada` | Estouro da Boiada (Aboiador) | Manada que atravessa uma faixa de 760 × 130 px e derruba. | ◐ folha `fauna/bode` tingida e aumentada (`arqueiro_boiada.gd`) | Boi sertanejo magro de chifre longo, pelo neutro (o código tinge), uns 70 px. Só corrida (6 quadros) nas 8 direções. |
| `montaria_aboiador` | Sela de Campeio (Aboiador) | Hoje é só o bônus de velocidade e Foco, sem montaria desenhada. | ○ nenhuma | Boi de sela ou cavalo de vaqueiro com sela de couro: parado, passo e corrida nas 8 direções, com o ponto do assento marcado. **Precisa de código:** sistema de montaria (ver pendências). |

### Acólito

| Id | Técnica | Comportamento | Arte hoje | Pedido |
|---|---|---|---|---|
| `vela_de_novena` | Vela de Novena (base) e Exército de Velas (Capelão) | Objeto sem colisão nem vida. Uma vela cura em volta; no Exército, 10 a 12 velas em anel. | ○ desenhada em código (`acolito_zona.gd`) | Vela comprida de cera creme num pires de barro, uns 30 px. Acender (3), arder em laço (4), apagar (3). A mesma folha a 80% serve para o anel. |
| zonas `luz_de_vela`, `exercito_de_velas`, `nuvem_de_incenso`, `sacristia` | Vela de Novena, Exército de Velas, Turíbulo Aceso, Sacristia Aberta | Áreas de cura, de luz que fere assombrações, de cegueira e de esconderijo. | ○ procedurais (`acolito_zona.gd`) | `luz_de_vela`: laço de 180 a 220 px, luz quente. `exercito_de_velas`: laço de 280 a 340 px. `nuvem_de_incenso`: fumaça cinza de 250 px, laço de 3 s. `sacristia`: círculo de giz com uma porta entreaberta, 240 px. |
| `chaga_fio` (efeito esticável) | Chaga do Sem-Nome (Profano) | Fio que liga os alvos por 0,3 s. | ○ desenhado em código | Fio cor de ferrugem com miolo violeta, **sem sangue**. Mesmo pedido de código do `estalo` do Mago. |
| sombra da Sacristia | Sacristia Aberta | Invocação invisível que os inimigos perseguem. | sem arte, de propósito | Nada. Se um dia tiver desenho: silhueta escura e translúcida de hábito, sem rosto. |

### Atirador

| Id | Técnica | Comportamento | Arte hoje | Pedido |
|---|---|---|---|---|
| `automato_de_guerra` | Armadura a vapor (Maquinista) | O Atirador entra na armadura: anda devagar, dá murros com escudo, R sai. | ◐ folha `automato_de_lume` tingida de latão, escala 0,92 | Armadura a vapor do Gabinete com o Atirador dentro (rosto na viseira), placas de latão, caldeira de Lume no peito e escapes de vapor nos ombros; uns 90 px. Repouso, andar pesado, murro (2 ou 3), guarda e queda; 8 direções. |
| `carcara_de_lata` | Carcará de Lata (Maquinista) | Ave mecânica que marca os alvos e bica, 30 px acima do chão. | ◐ folha antiga `fauna/carcara` tingida | Carcará de lata rebitada, olhos de vidro com brilho de Lume e asas de chapa articulada. Voo pairando, mergulho e bicada, queda; 8 direções, sombra separada. |
| zonas `cerco`, `polvora`, `brasa` | Cerco, Estouro de Bacamarte (grau 3), Salva de São João (grau 3) | Áreas no chão. | ○ procedurais (`atirador_zona.gd`) | `cerco`: estacas e corda em círculo. `polvora`: pólvora acesa espalhada no chão. `brasa`: brasa de fogos de São João. |

## 3. Poses e armas do jogador (precisam de código)

Estas pedem um ponto novo no Player para trocar a folha ou pôr uma camada de arma. Ficam registradas para a arte e o código andarem juntos.

| Classe | O que | Quando aparece |
|---|---|---|
| Espadachim | Pose de guarda com o broquel erguido no peito e a espada recolhida (8 direções, 1 ou 2 quadros) | Segurando o R. Com ela, o efeito `guarda` vira só o brilho do aro. |
| Espadachim | Cavalo da Academia (`espadachim_montado.png`, ou `cavalo_academia.png` só com o cavalo): galope (4), arranque (2), lança baixa | Carga do Sertão e Arranque de Sela (Cavaleiro) |
| Espadachim | Lança, montante e sabre nas colunas de ataque (`espadachim_lanca`, `_montante`, `_sabre`) ou uma camada de arma | Troca de Guarda e Arsenal Vivo (Mestre das Armas) |
| Atirador | Pistolas, escopeta e rifle; as duas garruchas; o canhão portátil de Lume; o bacamarte boca-de-sino | Ás do Gatilho, Par de Garruchas, Artilheiro, Bacamarteiro |

## Fora deste pedido

- Efeitos e ícones de cada técnica: `skills-<classe>.md`.
- Marcas de estado acima da cabeça: [estados.md](estados.md).
- Moradores e personagens com fala: [npcs.md](npcs.md).
