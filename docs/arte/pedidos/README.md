# Pedidos de arte para o Codex

Divisão de papéis (Ulisses, 2026-12-01): o Claude cuida do código, do funcionamento, da HUD, da árvore de habilidades e atributos, das quests, das descrições e do mundo. O Codex cuida da criação visual: personagens, NPCs, mobs e efeitos de skills.

Esta pasta preserva os briefings de produção. O [roadmap do elenco](../roadmap-elenco.md) identifica as folhas e faces disponíveis na demo. As fichas de habilidades e estados ajudam a comparar o efeito integrado com o comportamento planejado. A arte nova entra trocando o PNG e acrescentando o id no JSON, sem mudar código.

| Arquivo | O que pede |
|---|---|
| [skills-atirador.md](skills-atirador.md) | Efeitos e ícones do Atirador: base, Pistoleiro, Bacamarteiro e especializações |
| [skills-espadachim.md](skills-espadachim.md) | Efeitos e ícones do Espadachim |
| [skills-mago.md](skills-mago.md) | Efeitos e ícones do Mago |
| [skills-arqueiro.md](skills-arqueiro.md) | Efeitos e ícones do Arqueiro |
| [skills-acolito.md](skills-acolito.md) | Efeitos e ícones do Acólito |
| [estados.md](estados.md) | Marcas de estado acima da cabeça (atordoado, lento, sangrando...) |
| [npcs.md](npcs.md) | Briefing original dos moradores e personagens do prólogo |
| [mobs.md](mobs.md) | Briefing de inimigos do prólogo e invocações de classe |
| [equipamentos.md](equipamentos.md) | Camadas visuais (8 direções, todas as poses) e ícones dos equipamentos: chapéus, rostos, pescoços, armas, mãos secundárias e capas; ícones de trajes, calçados e acessórios. Formato em [equipamentos-camadas.md](../equipamentos-camadas.md) |
| [itens.md](itens.md) | Ícones 64 × 64 dos consumíveis, materiais e cordéis (uma capa por cordel e uma moldura por nível) |

## Legenda de estado da arte

- ✔ **Pronta:** usa um efeito ou ícone do Codex feito para ela.
- ◐ **Provisória:** funciona com um efeito do Codex de outra técnica (dito qual). Precisa de arte própria.
- ○ **Sem arte:** funciona com o clarão genérico (`Fx.burst`) ou sem ícone (a barra mostra o nome).

## Onde cada arte entra

**Efeitos de técnica.** `assets/visuais/efeitos_anime.png`: uma linha por efeito, 8 colunas de 144 × 144 px. Colunas 0 a 2 são o preparo, 3 e 4 o contato, 5 a 7 a dissipação. Para um efeito novo, acrescente a linha no fim do PNG e o id no fim de `linhas` em `data/efeitos.json`, na mesma ordem. Efeito que segue a direção do golpe entra em `direcionais` e é desenhado apontando para Leste. `espelha` só vira na horizontal. `achatar` encolhe a altura no contato (para golpes rentes ao chão). Depois, troque o campo `"efeito"` da habilidade em `data/classe_<id>.json` pelo id novo.

**Ícones.** `assets/interface/tecnicas_anime.png`: grade de 4 colunas de 128 × 128 px. O índice é `linha × 4 + coluna`. Os 16 primeiros (0 a 15) já existem: estocada, guarda, corte, feixe, onda, ignição, perfurante, triplo, chuva, prece, repulsão, círculo, rolamento, leque, cartucho e Garrafada. Ícones novos entram em linhas novas no fim do PNG, sem mudar a ordem dos que existem, e o índice vai no campo `"icone"` da habilidade. A HUD, a árvore (K) e a barra da ficha leem dali.

**Projéteis.** `assets/sprites/projeteis_anime.png`: uma linha por estilo, 4 quadros de voo de 64 × 32 px apontando para Leste. Estilos atuais: tiro, pederneira, flecha, lume, graça e moeda. Um estilo novo entra em `projeteis.estilos` de `data/efeitos.json` com a linha e a medida na tela.

**Personagens, NPCs e mobs.** Formato anime compacto: células de 128 × 128, chão no pixel (64, 107), 8 linhas de direção (L, SE, S, SO, O, NO, N, NE) e as poses em colunas. Detalhes no [guia do elenco](../anime-compacto/README.md). O código acha a folha pelo nome em `assets/visuais/<id>.png`.

## Como cada pedido está escrito

Cada habilidade tem:

- **Id, nome, tipo, nível e tecla.** O id é o que vai no JSON e no save; não muda.
- **Comportamento no jogo.** O que acontece, em que ordem e com que tempos, área e alcance em pixels da tela (o personagem tem uns 73 px de altura no mapa).
- **Números por grau.** Os mesmos do JSON.
- **Arte hoje.** ✔, ◐ ou ○, com o efeito e o ícone usados agora.
- **Pedido.** O que o efeito precisa mostrar no preparo, no contato e na dissipação, a direção, o tamanho, a cor (paleta da classe) e a ideia do ícone.

Um exemplo, do Atirador:

> **Cartucho de Lume** (`cartucho_de_lume`, ativa, nível 3, tecla E). Arremessa uma carga até 330 px na direção do mouse; um aviso circular de 85 px de raio aparece no chão e explode 0,55 s depois, com dano de Lume e empurrão. No grau 3 há uma segunda explosão menor 0,4 s depois.
> Arte: ✔ efeito `cartucho` e ícone 14.
