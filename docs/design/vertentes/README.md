# Vertentes das classes

> **Proposta v0.1 (2026-12-02).** A vertente é o tipo de árvore que o jogador monta dentro da classe a partir do nível 5, com talentos, uma maestria e a suprema do nível 20 (tecla Z). Ela prepara a linha (nível 10) e a especialização (nível 30), mas não prende: qualquer vertente pode seguir para qualquer linha. Regras gerais e esquema do JSON: [status e equipamentos, seção 6](../status-e-equipamentos.md#6-vertentes-talentos-maestria-e-supremas). Perguntas abertas: [pendências](../../pendencias.md), seção "Vertentes de cada classe".

| Classe | Vertente | Foco | Maestria | Suprema (nível 20) | Prepara |
|---|---|---|---|---|---|
| [Espadachim](espadachim.md) | Guarda do Forte | proteção e controle | Couro e Latão (mitigação) | Pedra e Cal | Cavaleiro, General, Sobrevivente |
| | Ponta e Fio | dano físico e contra-ataque | Tempo Certo (dano crítico) | Fio da Navalha | Errante, Duelista, Mestre das Armas |
| [Mago](mago.md) | Fornalha | Lume à distância, área e queima | Tiragem (dano de Lume) | Boca de Fornalha | Erudito, Arquimago, Bruxo |
| | Esgrima de Lume | lâmina e Lume de perto | Ferro e Lume (todo dano) | Redemoinho de Lume | Lâmina Arcana, Benzedor de Guerra, Relampejante |
| [Arqueiro](arqueiro.md) | Tocaia | crítico, armadilha e tiro certeiro | Mão Quieta (dano crítico) | Mundéu | Caçador, Sentinela, Mateiro |
| | Voz de Feira | apoio ao grupo e controle | Fôlego de Aboio (controle) | Pé de Parede | Cantador, Aboiador, Repentista |
| [Acólito](acolito.md) | Penitência | dano físico | Braço de Romeiro (dano físico) | Ofício de Trevas | Monge, Monge de Ferro, Asceta, Profano |
| | Esconjuro | dano de fé contra o que não é deste mundo | Palavra de Esconjuro (dano de Lume e fé) | Quebra da Barra | Sacerdote, Capelão |
| | Misericórdia | cura e proteção | Obra de Misericórdia (cura) | Corrente de Oração | Sacerdote, Capelão |
| [Atirador](atirador.md) | Gatilho Ligeiro | pistola, precisão, crítico e recarga perfeita | Sol a Pino (dano crítico) | Rua Varrida | Pistoleiro, Ás do Gatilho, Volante |
| | Chumbo Grosso | pólvora pesada, área e explosão | Pólvora de Arroba (todo dano) | Fogo na Pedreira | Bacamarteiro, Artilheiro, Maquinista |
| [Capoeirista](../../../data/classe_capoeirista.json) | Pé no Chão | Controle e proteção | Firmeza | Giro do Terreiro | Jogo de Chão |
|  | Jogo de Volta | Ataque e contra-ataque | Hora da Volta | Volta do Mundo | Jogo de Fora |

As cinco primeiras escolas têm oito talentos por vertente. A Roda começa com três por vertente, cada um com três graus. A suprema da Roda pede nível 20 e oito pontos investidos na vertente.
- As supremas têm código e efeito provisório; a arte final está nos pedidos de cada classe, em [arte/pedidos/](../../arte/pedidos/README.md), seção "Vertentes e supremas".
- O teste dos kits (`tools/testes/kits.gd`) usa cada vertente com a suprema no nível 35; o teste do inventário confere talentos, maestria e a suprema no nível 20.
