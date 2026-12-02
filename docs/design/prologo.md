# Prólogo jogável em Fortaleza v0.1 (proposta)

Status: **proposta implementada**. O roteiro segue o doc de protagonista e origens (§5 a §7), a arquitetura de quests e a jornada do Atirador. Onde os docs não definem algo, entrou um padrão provisório, listado na seção 6. Nada aqui é decisão de canon até o usuário aprovar.

Fontes: `lore/protagonista-e-origens.md`, `design/arquitetura-de-quests.md`, `lore/jornadas-de-classe.md`, `lore/guia-de-voz-e-nomes.md`, `lore/faccoes-e-reputacao.md` e `roadmap-narrativo.md`. Esses docs ainda estão na pasta local do projeto e não na `main`.

## 1. O que dá para jogar

Uma partida nova cria o personagem e joga a cadeia `fortaleza_prologo` inteira, do nível 1 ao 5, em cerca de 40 a 60 minutos:

| # | Quest (ID) | Nível | Onde | O que acontece |
|---|---|---|---|---|
| 1 | `fortaleza_prologo_escola` | 1 a 2 | Escola, centro | Tutorial da classe com o mestre da escola (no Atirador, o Sargento Hipólito): alvos, a mecânica da classe (R), esquiva e habilidade. Três recados na cidade (Mercado, Gazeta, bairro do Lume racionado). Quatro Fuliginosos no beco |
| 2 | `fortaleza_prologo_prova` | 2 | Passeio Público | A Prova de Ofício: Autômato de Lume do Gabinete (tutorial de chefe). Chove sobre quatro alunos. O fraque sem rosto escreve, e só a Vista mostra |
| 3 | `fortaleza_prologo_noite_dos_tocados` | 2 a 3 | Passeio, centro | Macário vai preso, Damiana assina a tutela com a Casa Studart, Crispim foge. O jogador foge pelos becos e escolhe onde dorme (`prologo_abrigo`) |
| 4 | `fortaleza_prologo_chamado` | 3 | Escola, centro, porto | O menino do Mucuripe traz o recado de Joana. A Presença do Cobrador na rua do Comércio: a lousa qualquer um vê, a vitrine do penhor só com a Vista |
| 5 | `terra_da_luz_greve_do_porto` | 3 a 5 | Porto | A greve, canon da demo, inteira (quest em código) |
| 6 | `fortaleza_prologo_saida` | 5 | Centro, escola | A Gazeta conta o que a escolha do livro-caixa causou. Cartas das forças, carta do Assunto pendente e carta de ofício. Os outros Despertos no Mercado. Cartão de fim do prólogo |

A criação de personagem é a tela de título, e cada classe tem a sua campanha. **Começar o prólogo** começa do zero; **Continuar** volta para a etapa salva; **Testar do início** joga o prólogo numa sessão temporária; **Testar a greve** cria o personagem e pula direto para a greve (os passos 1 a 4 entram com os padrões: abrigo na escola, Damiana assinou, Santo Ofício um degrau abaixo, nível 3 com as técnicas que abriram já aprendidas). O doc de origens diz que personagens seguintes da mesma conta podem pular os passos 1 a 4, mas não a greve. Como o save local não tem conta, o atalho fica na criação.

## 2. Sistemas novos

- **Missões em dados** (`scripts/world/missoes.gd`): lê `data/missoes/*.json` no formato da arquitetura de quests e encena a cadeia de `data/missoes/_cadeias.json`. A greve continua em código e entra na cadeia pelo ID que o código já usa.
- **Mapas** (`data/mapas/<id>.txt` + `<id>.json`): escola (Escola de Tiro da Guarda Nacional), centro (rua do Comércio, Mercado Central, bairro do Lume racionado, beco do bueiro, Chefatura, Gabinete, Gazeta) e Passeio Público. As saídas só abrem rumo ao mapa da etapa e ficam marcadas. Depois do prólogo, todas abrem.
- **Diálogos com condição**: linhas, escolhas e variantes aceitam `se` no formato da arquitetura (`estado`, `operador`, `valor`, `flag`, `tem_item`, `ou`). Escolha pode ter `segue` (resposta), `volta` (pergunta de lore que volta ao menu) e `eco` (a opção aparece como fala do jogador). Marcadores de tratamento e de escola: ver `scripts/world/contexto.gd`.
- **A Vista** (segurar **V**): realça pistas, sem dano. Aparece depois da chuva da Prova. Na q4 a lousa todo mundo acha e a vitrine só aparece com a Vista. Segue a regra de que a Vista ajuda e nunca tranca.
- **Diário** (**J**): missão e objetivo atuais, missões feitas, escolhas, manchetes da Gazeta do Lume, itens de história e reputação.
- **Continuar** (botão da criação): carrega ficha e mundo da classe e volta para a etapa onde parou.
- **Inimigos novos**: Fuliginoso (corpo a corpo em bando, some em fuligem), Autômato de Lume (chefe-tutorial: investida e jato de vapor em linha, pisão em círculo; abaixo de 15% de vida o Gabinete desliga a máquina, sem morte no tutorial) e alvos de treino.

## 3. Formato das missões

```json
{
  "id": "fortaleza_prologo_escola", "tipo": "principal", "regiao": "fortaleza", "cadeia": "fortaleza_prologo",
  "titulo": "A última semana de aula", "nivel_entrada": 1, "faixa_sugerida": [1, 2],
  "etapas": [
    {"id": "falar_mestre", "objetivo": "falar", "alvo": "hipolito", "mapa": "escola",
     "texto": "Fale com {mestre_curto} no pátio", "dialogo": "escola_hipolito_aula",
     "ao_iniciar": [ ... ], "ao_concluir": [ ... ]}
  ],
  "recompensas": {"xp": 30, "itens": {"cartao_brigada": 1}},
  "efeitos_ao_concluir": [ ... ], "coop_padrao": "solo", "status_canon": "proposta"
}
```

Objetivos de etapa: `falar` (um ou vários NPCs; `dialogos` por alvo), `matar` (`alvo` tipo, `quantidade`), `praticar` (`recarga_perfeita`, `esquiva`, `habilidade`), `inspecionar` (pistas criadas pela ação `pista`), `chegar` (`local` = `mapa.ponto`), `escolher` (diálogo com `escolha` e `efeitos` por opção) e `cena` (roda `acoes` e segue).

Ações (`ao_iniciar`, `ao_concluir`, `acoes`, `efeitos`, `efeitos_ao_concluir`), todas com `se` opcional: `dialogo`, `mapa`, `npc`, `npc_sai`, `mover_jogador`, `inimigos`, `chefe`, `pista`, `item`, `rep` (em degraus de 250), `estado`, `flag`, `efeito` (`luz`, `chuva`, `parar_chuva`, `lampioes_tremem`, `carcaras`, `fraque_some`, `tremer`), `gazeta`, `toast`, `esperar`, `xp`, `fim_prologo`.

Estados que o prólogo grava: `prologo_abrigo` (escola, brigada, gabinete), `cobrador_ato` (sinal na Prova, presenca no chamado, sinal de novo na saída), `cobrador_culpado` (exposto se o livro foi para o jornal, conhecido se foi para Henriqueta) e as flags `aluno_preso`, `damiana_assinou` e `prologo_concluido`.

Outros dados: `data/npcs.json` (elenco e aparência por camadas), `data/escolas.json` (as cinco escolas, todas jogáveis), `data/itens.json` (itens de história) e `data/dialogos/prologo_*.json`. Cada escola troca falas, elenco e itens por variantes `<id>@<classe>` (seção 9).

## 4. XP

| Fonte | XP |
|---|---|
| Q1: etapas 70, 4 Fuliginosos 60, conclusão 30 | 160 |
| Q2: Autômato 120, conclusão 40 | 160 |
| Q3: conclusão 80 (mais 3 Fuliginosos opcionais na fuga, 45) | 80 |
| Q4: conclusão 60 | 60 |
| Greve obrigatória: levas 650, guarda do armazém 160, chefe 400, etapas 670 | 1.880 |
| Q6: conclusão 150 | 150 |

O jogador chega ao nível 2 no beco, ao 3 na escolha do abrigo (400 acumulados), começa a greve no 3 e termina no 5 (o nível 5 pede 2.000 e o 6 pede 3.500; o prólogo obrigatório soma 2.340). As etapas da greve caíram de 1.100 para 670 (defender 20, falar com o Dragão 150, armazém 40, chefe 100, conclusão 360), como pedia o doc de progressão.

## 5. Arte provisória

Placeholders gerados por `tools/gen_placeholders_prologo.py`, no formato final: chão de grama e calçada, árvore, banca, lousa, banco, palanque, cadeira, sobrado, vitrine, bueiro, alvo de treino e o Autômato de Lume (8 direções). NPCs usam as camadas que já existem. Damiana, Querino, Henriqueta e os outros do Lote 2 ainda não têm retrato nem traje próprio.

## 6. Padrões provisórios (para revisar)

1. **Linha do tempo:** dia 1 com a escola de dia, a Prova no fim da tarde e a noite dos tocados. Dia 2 com a manhã do abrigo, o chamado e a greve à noite. Dia 3 com a saída de manhã. Estação: seca.
2. **Nomes:** o preso é Macário (Seminário) e o fugido é Crispim (Pouso da Liga). O inspetor do cartão fica sem nome ("Inspetor da Brigada"). O menino do Mucuripe não tem nome.
3. **O Santo Ofício não grita.** Venâncio Sá diz "Constam quatro. Tocados." e o "Serenados!" fica com o povo.
4. **Fuga sem matar o Santo Ofício.** Só Fuliginosos lutam na fuga.
5. **Reputação:** Santo Ofício −1 degrau na Prova; +1 degrau com a força do abrigo (Brigada do Oculto ou Gabinete). Um degrau vale 250.
6. **O jogador não assina a tutela** no prólogo. O contrato chega como leitura na q6.
7. **Gente do Rosário:** origem selecionável e sem falas próprias até a leitura sensível. A única menção é a página do caderno de Tertuliano Paiva na morte do Cobrador.
8. **O nome do jogador só aparece escrito** (promissória, cartas, a página). Nenhum NPC o pronuncia.
9. **Diálogos N2 provisórios**, escritos a partir do roteiro e do guia de voz. O validador `tools/validar_dialogos.py` confere os limites do guia (140 caracteres por balão, até 3 balões antes de escolha, até 4 opções de até 12 palavras, sem travessão, sem palavras proibidas, sem NPC falando o nome do jogador).
10. **O Autômato não morre:** abaixo de 15% de vida o Gabinete puxa a alavanca e a Prova conta como vencida.
11. **Coop e hub** só aparecem como aviso no cartão de fim. O prólogo é solo.

## 7. Como testar

```
python3 tools/validar_dialogos.py
xvfb-run godot --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- /tmp/capturas [escola|brigada|gabinete] [--classe=<id>]
```

O teste de fumaça joga o prólogo inteiro sozinho com a classe pedida (Atirador por padrão; escolhe o abrigo pelo segundo argumento, padrão `brigada`), passa pela greve, confere itens e estados do fim e salva capturas de cada mapa, luta e diálogo importante.

## 8. Fora do escopo desta versão

- Retratos e trajes do Lote 2; interiores dos abrigos (a manhã é uma cena no mapa).
- Trem para Quixadá e Baturité, barco para Aracati e estrada do sertão.
- Coop, hub no Mercado Central e o mestre andarilho de ofício.
