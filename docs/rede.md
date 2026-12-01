# Proposta de escopo de rede: mundo próprio, coop e hub

Status: **proposta**, nada disso está implementado além dos ganchos descritos em "O que já está pronto na demo".

## O modelo que o Ulisses escolheu

Estilo Genshin Impact:

1. **Cada jogador tem o seu mundo.** Quests, escolhas, reputação e o estado das regiões são só dele.
2. **Coop por convite.** Até 3 parceiros (4 no total) entram no mundo de alguém para lutar, explorar e farmar junto. Cada um ganha o seu próprio drop.
3. **Hub comum.** Uma área social (proposta: o Mercado Central de Fortaleza) onde todos se encontram, conversam e negociam.

## Regras de jogo que a rede precisa respeitar

| Regra | Por quê |
|---|---|
| Só o **dono do mundo** avança quest e faz escolhas no mundo dele | Decisões são pessoais; o visitante não pode estragar a história de ninguém |
| Visitante **luta, pega loot e ganha XP**, mas não muda o mundo do anfitrião | É o que torna o coop útil sem misturar progressos |
| **Drop instanciado**: cada jogador rola o seu próprio loot quando um inimigo morre | Ninguém rouba, ninguém precisa dividir, zero briga por item |
| Quests de história ficam **bloqueadas no coop** (como no Genshin); bosses, eventos e exploração ficam liberados | Evita conflito de diálogo e escolha com várias pessoas |
| Troca entre jogadores só acontece **no hub**, mediada pelo servidor | Impede duplicação de item e golpes |

## Arquitetura proposta

```
                 ┌───────────────────────────┐
                 │  Backend (Nakama, aberto) │  contas, saves, amigos, convites,
                 │  + banco Postgres         │  inventário oficial, mercado
                 └────────────┬──────────────┘
                              │ HTTPS / WebSocket
        ┌─────────────────────┼──────────────────────┐
        │                     │                      │
┌───────▼───────┐    ┌────────▼────────┐    ┌────────▼────────┐
│ Sessão de     │    │ Sessão de       │    │ Hub (servidor   │
│ coop: mundo   │    │ coop: mundo     │    │ Godot headless) │
│ do jogador A  │    │ do jogador B    │    │ até ~50 por     │
│ (A é o host)  │    │ (servidor       │    │ instância       │
│               │    │  dedicado leve) │    │                 │
└───────────────┘    └─────────────────┘    └─────────────────┘
```

### Coop: host com autoridade, por WebSocket

- O **dono do mundo simula** inimigos, loot e quests (`Session.is_world_authority()`).
- Visitantes mandam só **intenções de entrada** (`PlayerInput.to_dict()`: movimento, mira, botões) e recebem posições, vida e eventos.
- Transporte: `WebSocketMultiplayerPeer` do Godot, que funciona igual no **navegador e no desktop**. ENet não roda no navegador, e WebRTC exige servidor de sinalização e STUN/TURN; WebSocket com um relé simples é o caminho mais curto.
- **Fase 1:** um relé WebSocket repassa pacotes entre o host e os visitantes (o host continua sendo o próprio jogo do dono). Barato e suficiente para 4 jogadores.
- **Fase 2 (se houver trapaça ou NAT ruim):** a sessão de coop roda num servidor Godot headless, que carrega o retrato do mundo do dono (`WorldState.snapshot()`).

### Hub: servidor dedicado com autoridade total

- Instâncias Godot headless com o mapa do hub, sem combate.
- Mostra outros jogadores, chat local e **troca direta** com confirmação dupla.
- Inventário e réis são validados pelo backend. O cliente nunca diz "tenho 500 réis"; o servidor diz.

### Backend: Nakama

- Licença Apache-2.0, servidor próprio ou na nuvem, com cliente oficial para Godot 4.
- Já traz contas, amigos, grupos, convites, chat, armazenamento de dados, partidas em tempo real e chamadas de servidor para regras de troca e mercado.
- Alternativa se quiser menos dependência: servidor próprio em Godot + Postgres, mas aí é preciso escrever contas, convites e persistência do zero.

## O que já está pronto na demo

| Gancho | Onde | Para que serve |
|---|---|---|
| Estado do mundo separado da cena | `autoload/world_state.gd` | O save do mundo é um Dictionary serializável; vira o save no servidor e o retrato enviado ao visitante |
| Ficha do personagem separada do mundo | `autoload/personagem.gd` | Nível, XP, atributos e habilidades são da pessoa: o visitante leva a própria ficha (`snapshot()`) e evolui no mundo do anfitrião sem mexer nele. Ver [personagem e progressão](design/personagem-e-progressao.md) |
| Quem pode mudar o quê | `autoload/session.gd` (`is_world_authority`, `can_change_world`) | Todo código de quest, escolha, dano em inimigo e loot já pergunta antes de agir |
| Entrada como intenção | `scripts/net/player_input.gd`, `local_input.gd` | O Player lê intenções, não o teclado; no coop o host injeta as intenções do parceiro |
| Drop instanciado | `scripts/combat/loot.gd`, `pickup.gd` | Cada jogador presente recebe a sua rolagem e só vê o próprio item |
| Identidade estável de entidade | `Actor.net_id` | Base para sincronizar inimigos e jogadores |
| Efeitos só locais | `scripts/combat/fx.gd`, números de dano | Nada cosmético precisa trafegar na rede |

## Fases sugeridas e esforço aproximado

| Fase | Entrega | Esforço |
|---|---|---|
| 0 | Demo single player (esta PR) | feito |
| 1 | Coop local de teste: 2 instâncias do jogo na mesma máquina, host e visitante, via WebSocket | 1 a 2 semanas |
| 2 | Contas e saves no Nakama; convite de amigo; relé WebSocket na nuvem | 2 a 3 semanas |
| 3 | Hub: mapa social, presença, chat e troca direta validada no servidor | 3 a 4 semanas |
| 4 | Mercado assíncrono (anúncios de venda), anti-trapaça básica, servidores dedicados de coop | 4+ semanas |

## Perguntas em aberto para decidir antes da fase 1

1. Tamanho do grupo de coop: 4 como no Genshin, ou 5 para fechar com as 5 classes?
2. O que o visitante leva para casa: só loot e XP, ou também progresso de conquistas e coleção?
3. Mercado: só troca direta no hub, ou também uma casa de leilão assíncrona?
4. Hospedagem: nuvem gerenciada (Heroic Labs) ou servidor próprio (mais barato, mais manutenção)?
