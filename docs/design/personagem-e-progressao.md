# Personagem e progressão v0.1

> **Status: proposta, já jogável no protótipo.** Decidido antes deste documento (ver `decisoes.md` e a jornada de classes): 6 classes base, 2 linhas por classe no nível 10, 2 especializações por linha no nível 30, o protagonista é um Desperto e o Capoeirista é a 6ª classe. **Todo o resto aqui é proposta**, e os números são ponto de partida para teste. As suposições estão marcadas com **(S)** e reunidas na seção 8.

## 1. Resumo

- **Criação de personagem:** nome, tratamento (ele ou ela), classe, origem, aparência e atributos iniciais. As seis classes são jogáveis e cada uma tem a sua campanha, que começa pelo prólogo da escola ou pela Greve do Porto (**Início da campanha**, na criação). **Testar do início** abre uma sessão temporária (o save não muda) e **Testar a greve** começa direto no porto.
- **Níveis de 1 a 99** (decidido em 2026-12-02; o 50 da primeira versão está superado). A fase 1 da história leva até o **20**. Derrotar inimigos e concluir etapas rende XP. O prólogo leva do nível 1 ao 5.
- **Atributos estilo Ragnarok:** 6 atributos (FOR, AGI, VIT, INT, DES, SOR). Cada nível dá pontos, e subir um atributo alto custa mais. Especializar fica caro, como no Ragnarok.
- **Árvore de habilidades por classe:** base (níveis 1 a 9), 2 linhas (nível 10) e 2 especializações em cada linha (nível 30). Cada nível dá 1 ponto de habilidade. Cada habilidade tem até 3 graus.
- **Vertentes (2026-12-02):** a partir do nível 5, o jogador escolhe um tipo de árvore da classe (por exemplo, dano físico ou de Lume) e gasta pontos de talento nela; no nível 20 abre a **suprema** da vertente, na tecla Z. Detalhe em [status e equipamentos](status-e-equipamentos.md#6-vertentes-talentos-maestria-e-supremas) e em [vertentes/](vertentes/).
- **Equipamento e inventário (2026-12-02):** a bolsa (I), os equipamentos com status e camada visual, os consumíveis nos atalhos 1 a 4 e as classificações estilo WoW estão em [status e equipamentos](status-e-equipamentos.md).
- **Poucas habilidades usáveis no começo:** no nível 1 o jogador tem o ataque básico, a mecânica da classe, 1 habilidade ativa e o Espaço. As outras abrem uma por nível.
- **Espaço é a habilidade de posicionamento de todas as classes.** Todo mundo começa com a Esquiva. Cada linha (nível 10) traz uma variante de posicionamento que pode ocupar o Espaço no lugar dela, como o Tiro de Rolamento do Pistoleiro.
- **Barra:** Espaço, Q, E e F desde o nível 1; T abre no nível 10 (S); Z, a suprema da vertente, no nível 20. Os consumíveis ficam nos atalhos 1 a 4.
- **Telas:** criação (ao começar a demo), ficha com atributos (P) e árvore de habilidades (K). Ficha e guarda-roupa pausam o jogo no single player (no coop o mundo segue). F9 sobe 1 nível, só para teste.

![Criação de personagem](../capturas/20_criacao_personagem.png)

## 2. Criação de personagem

A criação é a tela de título. Cada classe tem a sua campanha: **Começar o prólogo** cria a campanha da classe (ou **Continuar**, se ela já existe), **Testar do início** abre uma sessão temporária que não mexe no save e **Testar a greve** começa direto no cais, no nível 3, com as técnicas da escola aprendidas. As abas são Personagem, Classe, Origem, Cosméticos e Atributos.

1. **Nome e tratamento.** De 2 a 20 letras, com espaço, hífen e apóstrofo. Os sobrenomes das 7 Casas ficam reservados (ver `lore/protagonista-e-origens.md`). Tratamento "ele" (o Desperto) ou "ela" (a Desperta).
2. **Classe.** Espadachim, Mago, Arqueira, Acólito, Atirador e Capoeirista têm sprites, kit de combate com a árvore inteira e o prólogo da própria escola. A aba Classe mostra papel, escola e mestre, arma, recurso, atributos principais, habilidades da base e as linhas com as especializações.
3. **Origem.** As 8 origens propostas em `lore/protagonista-e-origens.md`. Cada uma dá reputação inicial, um cosmético e um assunto pendente na terra natal. "Filho ou filha de fora" escolhe a Casa do pai ou da mãe.
4. **Aparência.** A prévia anime combina cabelo e traje. A aba Cosméticos permite configurar as peças iniciais, o tom de pele, as tintas e o cosmético da origem para o conjunto em camadas. O resto vem jogando ou da loja de cosméticos. Tudo muda depois no guarda-roupa (C).
5. **Atributos.** 24 pontos para distribuir, cada atributo de 1 a 9, 1 ponto por ponto. A tela mostra o efeito na hora (vida, poder, crítico, recarga da arma).

**Efeitos no mundo.** A origem soma reputação em degraus de 250 pontos (S), seguindo as faixas de `lore/faccoes-e-reputacao.md`. Ficam salvos no mundo os estados `protagonista_origem`, `protagonista_tratamento` e `protagonista_casa_de_fora`, para os diálogos usarem depois.

| Origem | Reputação inicial | Cosmético | Arte |
|---|---|---|---|
| Vaqueiro do sertão | +1 Casa Feitosa, -1 Família Monte | Chapéu de couro do avô | provisória |
| Jangadeiro | +1 Jangadeiros, -1 Casa Caminha | Lenço de pano de vela | provisória |
| Operário do Lume | +1 Liga Operária, -1 Real Companhia do Lume | Óculos de fornalha rachados | provisória |
| Retirante da seca | +1 Bandos, -1 Casa Queiroz | Rede de dormir enrolada no ombro | pendente |
| Romeiro do Cariri | +1 Irmandades, -1 Casa Alencar | Chapéu de palha com fitas de promessa | provisória |
| Aprendiz da feira | +1 Brigada do Oculto, -1 Casa Studart | Avental de banca com bolso de troco | pendente |
| Filho ou filha de fora | -1 Casa escolhida | Lenço com o brasão descosturado | provisória |
| Gente do Rosário ⚠ | +1 Sociedade Libertadora, +1 Irmandades | Fita da festa do Rosário | pendente |

Os cosméticos de origem usam peças que já existem (arte provisória). Três ainda não têm peça (arte pendente) e entram quando a arte nova chegar. ⚠ Gente do Rosário precisa de leitura sensível antes de qualquer diálogo, como já diz o documento de origens.

## 3. Níveis e XP

- XP para passar do nível N para o N+1: **50·N² + 50·N** (100, 300, 600, 1.000, 1.500...).
- Acumulado: nível 5 com 2.000, nível 10 com 16.500, nível 20 com 133.000, nível 30 com 449.500, nível 50 com cerca de 2,08 milhões e nível 99 com cerca de 16,2 milhões.
- **Teto da fase:** na fase 1 a XP para no nível 20 (`teto_da_fase` em `data/progressao.json`). O F9 e os testes passam por cima.
- Ao subir: vida cheia, pontos de atributo, 1 ponto de habilidade (e, a partir do nível 5, 1 ponto de talento), e um aviso das habilidades que acabaram de abrir.
- No coop (proposta), cada jogador presente ganha a XP inteira de cada inimigo, sem dividir. A ficha é da pessoa, não do mundo (ver `docs/rede.md`).

### XP do prólogo e da greve

As quatro missões antes do porto concedem **460 XP obrigatórios**. A escola concede 160, incluindo quatro Fuliginosos a 15 XP cada. A Prova de Ofício concede 160, dos quais 120 vêm do Autômato. A noite dos tocados concede 80 e O Chamado concede 60. Derrotar os três Fuliginosos opcionais da fuga acrescenta até 45 XP. O atalho da campanha que pula essas quatro missões completa a experiência necessária para entrar no nível 3, equivalente a 400 XP acumulados para uma ficha nova. [Roteiro do prólogo](prologo.md)

A composição dos encontros no cais é igual nas duas entradas. A recompensa de cada etapa depende do registro de conclusão de **O Chamado** no mundo salvo. Esse registro também existe quando o jogador usa o atalho do prólogo.

| XP obrigatório na greve | Greve isolada | Após O Chamado ou o atalho do prólogo |
| --- | ---: | ---: |
| Três levas do cais com 11 capangas, 4 atiradores, 6 Fuliginosos e 1 Autômato | 710 | 710 |
| Quatro guardas do armazém com 1 Devedor, 1 atirador, 1 Fuliginoso e 1 Autômato | 170 | 170 |
| O Cobrador | 400 | 400 |
| Etapas de defender, falar com o Dragão, entrar no armazém, encontrar o chefe e concluir | 40 + 250 + 60 + 150 + 600 | 20 + 150 + 40 + 100 + 360 |
| **Total da greve** | **2.380** | **1.950** |

O Fuliginoso do cais rende 25 XP e o Autômato do cais rende 90. O chefe também pode convocar seis Devedores. Cada convocado derrotado pelo jogador rende 20 XP. Ao fim da greve, o percurso completo soma **2.410 XP obrigatórios** desde a criação ou **2.350** pelo atalho. A missão de saída do prólogo concede mais 150 XP. O nível 5 exige 2.000 XP acumulados. [Encontros da greve](../demo/greve-do-porto.md)

## 4. Atributos

| Atributo | Efeito no protótipo |
|---|---|
| **FOR** Força | Poder corpo a corpo: FOR + (FOR/10)² + DES/5 + SOR/5 + nível. Poder à distância: +FOR/5. Empurrão corpo a corpo: +1% por ponto. |
| **AGI** Agilidade | Cadência do ataque básico +1,2% por ponto. Movimento +0,2% por ponto. Recarga da Esquiva −0,4% por ponto (até −20%). |
| **VIT** Vitalidade | Vida máxima +1% por ponto. Dano recebido −0,5% por ponto no começo, com retorno decrescente até −35%. Cura recebida +1% por ponto, até +50%. Regeneração e resistência a atordoar e a dano contínuo. |
| **INT** Inteligência | Poder de Lume e fé (magias, rezas e cartuchos de Lume; a Graça do Acólito não é Lume, mas usa o mesmo poder): INT + (INT/7)² + nível. Recurso da classe +1% por ponto. Recarga das habilidades de Lume −0,3% por ponto (até −15%). |
| **DES** Destreza | Poder à distância: DES + (DES/10)² + FOR/5 + SOR/5 + nível. Velocidade de recarga da arma e de conjuração +0,8% por ponto. Menos dispersão (até −75%). |
| **SOR** Sorte | Crítico +0,3% por ponto. Dano crítico +0,5% por ponto. Faixa das ações perfeitas (a recarga perfeita do Atirador) +1% por ponto. |

- **Poder vira dano assim:** dano × (1 + poder/100). Cada habilidade diz qual poder usa (à distância, corpo a corpo, ou Lume e fé). O Cartucho de Lume do Atirador usa o poder de Lume, então INT tem uso mesmo numa classe de DES.
- **Vida:** (vida base da classe + vida por nível × (nível − 1)) × (1 + VIT/100).
- **Pontos por nível:** 3, mais 1 a cada 5 níveis (3 do 2 ao 4, 4 do 5 ao 9, 5 do 10 ao 14...). Somam 91 até o nível 20, 382 até o 50 e 1.244 até o 99.
- **Custo para subir um atributo que está em X:** 2 + (X − 1)/10, arredondado para baixo. Ou seja, 2 até o 10, 3 até o 20, 4 até o 30, até 6 no fim. Levar um atributo de 9 a 50 custa 178 pontos: no nível 50 dá para fechar pouco mais de 2 atributos, perto da proporção do Ragnarok.
- **Teto:** 99 por atributo (decidido em 2026-12-02). Levar um atributo de 1 a 99 custa 628 pontos: no nível 99 dá para fechar dois atributos.
- **Retorno decrescente (2026-12-02):** a partir da v0.2 do status, os efeitos secundários dos atributos (cadência, defesa, cura recebida, recargas, precisão) usam curvas que encostam num teto, para os atributos irem até 99 sem quebrar o jogo. As fórmulas estão em [status e equipamentos](status-e-equipamentos.md#3-fórmulas-scriptssistemasstatusgd).
- **Redistribuir:** de graça na demo, para testar builds. No jogo, proposta: grátis até o nível 10 e depois um serviço pago na escola da classe (S).

## 5. Habilidades

**Tipos.**

- **Básico:** o clique esquerdo (Disparo do Atirador). Já vem aprendido.
- **Mecânica:** o jeito da classe (Recarga Ativa do Atirador). Já vem aprendida.
- **Ativa:** vai em Q, E, F ou T.
- **Passiva:** vale sempre e não ocupa tecla.
- **Posicionamento:** só vai no Espaço.

**Desbloqueio por nível.** Cada habilidade tem um nível mínimo. A árvore mostra cada uma num destes estados: aprendida, grau máximo, pode aprender, falta nível, falta pré-requisito, linha não escolhida, ou em breve (desenhada, mas sem código no protótipo). Quando o nível novo abre uma habilidade, aparece um aviso.

**Pontos e graus.** Cada nível dá 1 ponto de habilidade. Aprender custa 1 ponto, e cada grau a mais custa outro. A maioria vai até o grau 3. Até o nível 50 entram 49 pontos, e fechar a base, uma linha e uma especialização custa de 38 a 43, conforme a classe. Ou seja, no fim sobra pouco, mas no meio do caminho é preciso escolher o que subir primeiro.

**Etapas.**

- **Base**, níveis 1 a 9: 1 ativa inicial e uma habilidade nova na maioria dos níveis (7 níveis com novidade em cada classe).
- **Linha**, nível 10: a escolha vem da jornada de classe (`lore/jornadas-de-classe.md`). No protótipo, um botão na árvore deixa escolher direto (S). Cada linha tem 4 ou 5 habilidades, sempre com 1 marcante e 1 de posicionamento; o resto são ativas, passivas ou uma mecânica nova.
- **Especialização**, nível 30: 2 por linha, com 2 habilidades cada no começo (S).

**A barra e o Espaço.**

| Tecla | Abre no nível | Aceita |
|---|---|---|
| Espaço | 1 | posicionamento (começa com a Esquiva) |
| Q, E, F | 1 | ativas |
| T | 10 | ativas (S) |

- Ao aprender uma ativa, ela vai sozinha para a primeira tecla livre. Quando T abre, entra nela uma ativa aprendida que estiver fora da barra.
- Uma variante de posicionamento nunca troca a Esquiva sozinha: o jogador escolhe na árvore (K). Tirar a variante do Espaço devolve a Esquiva.
- **Esquiva**, comum a todas as classes: grau 1 com 1 carga e 2,2 s de recarga; grau 2 com 1,7 s e passo mais longo; grau 3 com 2 cargas. Fica invulnerável durante o passo.

**O que já funciona no protótipo (Atirador).**

| Nível | Habilidade | Tecla | Grau 1 → grau 3 |
|---|---|---|---|
| 1 | Esquiva | Espaço | 1 carga, 2,2 s → 2 cargas, 1,7 s |
| 1 | Disparo e Recarga Ativa | clique, R | tiro reforçado: dano ×1,7 e atravessa 2 alvos |
| 1 | Leque de Chumbo | Q | 7 chumbos de 13 → 9 chumbos de 16, recarga 5 s → 4 s |
| 2 | Mão Ligeira (passiva) | | recarga da arma −10% → −30%, faixa dourada +15% → +45% |
| 3 | Cartucho de Lume | E | 52 de dano → 70 e uma segunda explosão (poder de Lume) |
| 4 | Tiro de Pederneira | F | linha de 45 → 65 de dano, sempre crítico no grau 3 |
| 5 | Coronhada | T no 10 | empurra e interrompe quem está preparando um golpe; no grau 3 devolve 2 cargas |
| 6 | Pólvora Fina (passiva) | | tiros reforçados +15% → +45% e atravessam mais 1 |
| 8 | Olho de Guarda (passiva) | | crítico +3% → +9% |
| 10 | Tiro de Rolamento (Pistoleiro) | Espaço | rola e atira em 3 alvos → 4 alvos e 2 cargas |

**Mudança na demo:** antes o Atirador começava com Tiro de Rolamento, Leque de Chumbo e Cartucho de Lume. Agora começa só com o Leque e ganha o resto subindo de nível. O Tiro de Rolamento ficou no Pistoleiro, como na bíblia, e é a variante do Espaço dessa linha. Isso responde à pergunta 4 da jornada de classes (kit do Atirador): o Tiro de Rolamento não aparece na demo normal; F9 sobe de nível para testar. As habilidades das linhas e especializações, além do Tiro de Rolamento, estão desenhadas mas ainda sem código.

![Ficha: atributos (P)](../capturas/21_ficha_atributos.png)

![Árvore de habilidades (K), Pistoleiro no nível 10](../capturas/22_arvore_habilidades.png)

## 6. Árvores das seis classes

As árvores documentam a progressão de longo prazo. Desde 2026-12-02 toda habilidade das 5 árvores tem código (✔): os dados ficam em `data/classe_<id>.json` e o comportamento no kit da classe, em `scripts/combat/kits/kit_<id>.gd` (ver a seção 7). A arte provisória usa os efeitos e ícones do Codex; o que falta desenhar está nos pedidos em [docs/arte/pedidos/](../arte/pedidos/README.md). **Espaço** = variante de posicionamento.

Os nomes das classes, linhas, especializações, mestres e habilidades marcantes vêm da bíblia e da jornada de classes. **O resto das habilidades e todos os números são proposta (S)**, afinados no teste dos kits (`tools/testes/kits.gd`, nível 35, grau máximo).

### 6.1 Espadachim

Vertentes (tipos de árvore do nível 5 ao 20) e supremas: [vertentes/espadachim.md](vertentes/espadachim.md).

Linha de frente; corpo a corpo. Arma: Espada e escudo leve (broquel). Recurso: **Fôlego**. Atributos principais: FOR, VIT. Sugestão na criação: FOR 9 AGI 5 VIT 8 INT 3 DES 2 SOR 3. Vida 240 (+14 por nível). Escola: Academia de Armas do Império, com Major Olegário Guedes. Cor da classe #e4b27b; passo 167.

**Fôlego.** Vai de 0 a 100 e começa cheio. Na luta, não volta sozinho: cada golpe do Talho que acerta dá +14, a Esquiva tira 8 (sai mesmo sem Fôlego) e as habilidades fortes gastam de 15 a 40. Fora da luta (3 s sem causar nem levar dano), volta 20 por segundo **(S)**. Têmpera de Campo, Toque de Corneta, Estandarte Fincado, Aparo de Sabre, Desafio de Honra, Teimosia e as variantes do Espaço só têm recarga.

**Mecânica no R: broquel (S).** Segurar R ergue o broquel à frente, virado para o mouse. O dano que vem de frente cai 50%, o empurrão fica em 25% e o passo em 55%. Uma faixa acima dos atalhos mostra o broquel assentando (0,9 s), com a zona dourada de 0,12 a 0,40 s.
- **Aparo:** golpe de frente com o marcador na zona dourada. Dano zero e +15 de Fôlego; quem bateu de perto fica atordoado 0,7 s e perde o golpe que preparava (tiro aparado só não fere).
- **Resposta:** soltar o R na zona dourada. O próximo Talho, em até 1,2 s, bate 50% mais forte e dá +10 de Fôlego. Uma resposta a cada 2,5 s.
- Aparo e resposta contam como mecânica bem feita no treino do prólogo. O Espaço, o clique e as técnicas baixam o broquel.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Talho (inicial) ✔ | básico | 1 | Botão esquerdo: combo de 3 golpes na direção do mouse. Dois talhos de 28 (leque de 83 px) e uma estocada de 36 (linha de 112 px), um golpe a cada 0,37 s (a estocada espera 30% a mais); +14 de Fôlego por golpe que acerta |
| 1 | Fôlego de Cadete (inicial) ✔ | mecânica | 1 | O fôlego e a guarda do pátio: o Fôlego sobe a cada golpe que acerta e cai a cada Esquiva. R ergue o broquel (aparo e resposta na zona dourada) |
| 1 | Estocada de Cadete (inicial) ✔ | ativa | 3 | Passo largo (40 → 60 px) e estocada em linha (142 → 160 px) que acerta todos: 43 → 58 de dano, 15 de Fôlego, 3 s. Grau 3: devolve o Fôlego se acertar |
| 2 | Broquel Firme ✔ | passiva | 3 | Sem o R: bloqueia 10/18/25% do dano corpo a corpo de frente (até 120 px), com +3/4/5 de Fôlego por bloqueio. Grau 3: também tiros e flechas |
| 3 | Meia-Volta ✔ | ativa | 3 | Giro em volta (raio de 112 → 128 px): 58 → 74 de dano com empurrão, 35 de Fôlego (30 no grau 3), 7 → 6 s |
| 4 | Broquelada ✔ | ativa | 3 | Pancada de broquel no mais perto à frente (até 3 alvos no grau 3): 25 → 40 de dano, atordoa 0,8 → 1,2 s (chefes e elites não) e provoca 3 → 4 s; 20 de Fôlego, 7 → 5 s |
| 6 | Pé Plantado ✔ | passiva | 3 | +2/3/4% de dano por segundo de luta sem usar o Espaço, até +8/12/16%. Grau 3: no máximo, os golpes empurram 50% mais |
| 7 | Têmpera de Campo ✔ | ativa | 3 | Lume no fio por 5 → 6 s: cada alvo do Talho leva +10 → 16 de dano de Lume (sem crítico). Grau 3: o último golpe do combo solta um corte de Lume de 32 numa linha de 180 px. Sem Fôlego, 10 → 9 s (INT encurta) |
| 8 | Ordem Unida ✔ | passiva | 3 | Empurrões, atordoamentos e quedas 20/40/60% mais curtos. Grau 3: com Fôlego acima de 50, nada interrompe a habilidade que já saiu |

- **Cavaleiro** (nível 10, Capitão Clementino Uchoa, Fortaleza: picadeiro da Academia e Passeio Público):
  - Carga do Sertão (10, ativa, marcante, ✔): aviso em linha de 0,25 s e galope de 256 px (320 no grau 3) que atravessa os inimigos, sem ser empurrado. 80 → 110 de dano e queda de 0,5 → 0,9 s em cada um. Grau 3: volta pela mesma linha com 60%. 30 de Fôlego, 12 → 10 s.
  - Arranque de Sela (11, **Espaço**, ✔): arranque de 120 px em 0,2 s, sem invulnerabilidade, mas firme, atravessando e empurrando quem está no caminho. Grau 2: interrompe. Grau 3: 2 cargas. 3 → 2,5 s.
  - Estandarte Jurado (13, passiva, ✔): bônus da Casa jurada ×1/×2/×3. Studart: Fôlego ganho. Queiroz: escudo que volta. Caminha: defesa. Barroso: crítico. Alencar: dano das habilidades. Feitosa: dano do Talho. Frota: recargas. Grau 3: aliados a até 200 px recebem 6% menos dano.
  - Argolinha (18, ativa, ✔): estocada de lança numa linha de 230 px, 65 → 85 de dano, crítico garantido no primeiro alvo. 20 de Fôlego, 8 → 6 s. Grau 3: metade da recarga volta se o primeiro morrer.
  - Talho de Montante (24, ativa, ✔): preparo de 0,35 s quase parado, com aviso em cone, e golpe de 120 px à frente: 90 → 120 de dano e queda de 0,6 → 0,8 s. 40 de Fôlego (grátis com o Fôlego cheio no grau 3), 10 → 9 s.
  - Mestre das Armas (nível 30): Dano corpo a corpo; troca de arma em combate.
    - Arsenal Vivo (30, ativa, ✔): 4 golpes em 0,63 s (espada, lança, giro de montante, sabre), 42 → 54 de dano cada. Grau 3: o giro derruba por 0,6 s. 40 de Fôlego, 14 → 12 s.
    - Troca de Guarda (30, mecânica, ✔): cada habilidade puxa a arma dela, e o Talho segue a arma em punho. Espada: 28/28/36. Lança: 2 × 30 numa linha de 135 px. Montante: 1 × 55 num leque de 100 px. Sabre: 4 × 21. +25% no primeiro golpe depois da troca.
  - General (nível 30): Suporte e controle; espada ou lança.
    - Toque de Corneta (30, ativa, ✔): +15 → 25% de ataque para o General. Ele e os aliados a até 260 px recebem 10 → 20% menos dano por 6 → 8 s. Grau 3: tira lentidão e atordoamento. 30 → 24 s.
    - Estandarte Fincado (32, ativa, ✔): 40 de dano e empurrão em 110 px; o estandarte fica 8 s com uma área de 150 px. Na área, +10 → 20% de dano para o General e, a partir do grau 2, 10 → 15% menos dano para ele e os aliados. Grau 3: inimigos na área 20% mais lentos. 20 → 18 s.
- **Errante** (nível 10, Antero Sem-Porteira, Norte: de Sobral à serra da Ibiapaba):
  - Andança (10, **Espaço**, marcante, ✔): 2 → 3 passos de 56 px na direção do mouse, invulneráveis em cada passo, com 24 → 30 de dano por passo. Sem acerto, gasta 8 de Fôlego. 4 → 3 s.
  - Sem Bandeira (12, passiva, ✔): sem aliado a até 220 px, +8/12/16% de dano. Graus 2 e 3: +2/+3 de Fôlego por golpe do Talho. Grau 3: com 3 ou mais inimigos a até 130 px, 10% menos dano recebido.
  - Corte de Vereda (15, ativa, ✔): leque largo de 118 px, 75 → 95 de dano e +5 de Fôlego por alvo. Grau 3: sangra 10 por segundo por 3 s. 20 de Fôlego, 6 → 5 s.
  - Fôlego de Estrada (20, passiva, ✔): a Esquiva e a Andança sem acerto gastam 5/3/0 de Fôlego. Grau 3: cada passo da Andança que acerta dá +5.
  - Aparo de Sabre (25, ativa, ✔): janela de 0,4 → 0,5 s em que o golpe que chega, de qualquer lado, é aparado e vira contra-corte de 60 → 90 em 95 px. Grau 3: +20 de Fôlego. 8 → 6 s.
  - Duelista (nível 30): Dano em alvo único; sabre e punhal.
    - Ponto Final (30, ativa, ✔): 120 → 160 de dano no mais perto à frente. Mata na hora quem tem até 15 → 25% da vida; chefe e elite levam o triplo. Grau 3: se matar, a recarga zera. 30 de Fôlego, 12 → 10 s.
    - Desafio de Honra (32, ativa, ✔): marca o inimigo mais perto do mouse (até 320 px) por 10 → 12 s, com +10 → 20% de dano nele. Enquanto dura, aparar um golpe dele zera a recarga do Aparo de Sabre. Grau 3: contra-corte nele é sempre crítico. 15 → 13 s.
  - Sobrevivente (nível 30): Lutador de luta longa; facão e couro curtido.
    - Teimosia (30, ativa, ✔): por 4 → 6 s, a vida não cai abaixo de 1, nada empurra e 20 → 40% do dano causado vira cura. Grau 3: o Fôlego vai a 100 no fim. 50 → 40 s.
    - Osso Duro (31, passiva, ✔): +1% de dano a cada 5 s de luta, até +10/15/20%. Abaixo de metade da vida, +5/10/15%. Grau 3: também 10% menos dano recebido.

### 6.2 Mago

Vertentes (tipos de árvore do nível 5 ao 20) e supremas: [vertentes/mago.md](vertentes/mago.md).

Distância média e longa; dano em área e controle; frágil. Arma: Cajado ou grimório. Recurso: **Mana** (100, +1% por ponto de INT; volta 9 por segundo; todo feitiço gasta Mana, até a Fagulha). Atributos principais: INT, DES. Sugestão na criação: FOR 1 AGI 4 VIT 5 INT 9 DES 7 SOR 4. Vida 170 (+9 por nível). Escola: Escola de Ciências Arcanas, ligada ao Gabinete, com Lente Vicência Lacerda. Kit no código: `scripts/combat/kits/kit_mago.gd`, com os números em `data/classe_mago.json`. Arte provisória e pedidos ao Codex: `docs/arte/pedidos/skills-mago.md`.

**Mecânica (R): Diapasão.** R bate o diapasão: o mago para, e por 1,5 s a Mana volta 30 por segundo. Uma faixa acima dos atalhos mostra a faixa azul (de 55% a 72% do zumbido, mais larga com SOR e com o Ouvido de Afinador) e um marcador correndo. R de novo com o marcador na faixa azul: +30 de Mana na hora, e o próximo feitiço de dano sai afinado (×1,5). Fora da faixa: −5 de Mana e 1 s sem Mana voltar, nem com o diapasão. O Espaço e qualquer técnica interrompem o zumbido.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Fagulha (inicial) ✔ | básico | 1 | Botão esquerdo: fagulha de Lume na direção do mouse, uns 480 px. Dano de 25 a 29 a cada 0,43 s; gasta 4 de Mana e, sem Mana, não sai |
| 1 | Diapasão (inicial) ✔ | mecânica | 1 | R: zumbido de 1,5 s, parado, com a Mana voltando 30 por segundo. R de novo na faixa azul: +30 de Mana e o próximo feitiço de dano ×1,5. Fora da faixa: −5 de Mana e 1 s sem Mana voltar |
| 1 | Brasa de Caldeira (inicial) ✔ | ativa | 3 | Segure para a brasa crescer (cheia em 1 s) e solte: ela voa até o mouse (360 px) e estoura no primeiro inimigo, em 94 px de raio. De 32 a 64 de dano conforme a carga, 22 de Mana e recarga de 6 s. No grau 3: de 40 a 84, 18 de Mana, recarga de 5 s e, com a carga cheia, área 30% maior e chão em brasa por 3 s (12 por segundo) |
| 2 | Pulmão de Fole ✔ | passiva | 3 | +10%, 20% e 30% de Mana máxima e de Mana por segundo; no grau 3, +20% no Diapasão |
| 3 | Válvula de Escape ✔ | ativa | 3 | Jato de vapor em volta (148 px): de 31 a 42 de dano, empurrão forte e lentidão de 30% a 50% por 2 s. 20 de Mana, recarga de 8 a 7 s. No grau 3, −20% de dano recebido por 2 s |
| 4 | Ouvido de Afinador ✔ | passiva | 3 | Faixa azul 15%, 30% e 45% mais larga; afinado ×1,7 no grau 2 e ×1,9 pela metade da Mana no grau 3 |
| 5 | Estalo Galvânico ✔ | ativa | 3 | Arco em linha (390 px) no primeiro inimigo, que salta até 170 px de inimigo em inimigo, 15% mais fraco a cada salto: de 41 a 52 de dano, em 3 a 5 alvos. No grau 3, o último fica atordoado 0,5 s. 14 de Mana, recarga de 4,5 a 3,6 s |
| 6 | Gesto Curto ✔ | passiva | 3 | Segurar e conjurar 8%, 16% e 24% mais rápido (Brasa, Raio, Cera, Trovoada); no grau 3, a Brasa fica cheia em 0,7 s |
| 8 | Lampião de Esquina ✔ | ativa | 3 | Finca no mouse (até 240 px) um lampião que solta fagulhas no inimigo mais perto (até 300 px): 14 de dano por segundo por 8 s, até 20 a cada 0,85 s por 10 s. No grau 3, estoura ao apagar (50 de dano em 90 px). Um por vez. 30 de Mana, recarga de 10 s |

- **Erudito** (nível 10, Lente Estêvão Carneiro, Fortaleza: biblioteca da Escola Arcana):
  - Raio de Lume (10, ativa, marcante, ✔): segure para um feixe de 420 px que segue o mouse e atravessa todos. O dano por segundo sobe de 30 a 60 em 3 s; no grau 3, de 38 a 76, e o feixe dobra de largura cheio. 6 de Mana para acender e 12 por segundo, sem a Mana voltar; recarga de 5 s.
  - Página Virada (11, **Espaço**, ✔): salto de 142 a 178 px, invulnerável e atravessando, sem soltar o feitiço segurado. 10 de Mana; sem Mana, sai um passo comum. Recarga de 3 a 2,5 s. No grau 3, 2 cargas e lentidão de 40% no ponto de partida.
  - Paciência de Copista (15, passiva, ✔): com a carga cheia, +10% a 20% de crítico e 20% a 30% menos Mana; no grau 3, a carga cheia chega 20% antes.
  - Cera de Lacre (20, ativa, ✔): segure para alargar no mouse um círculo de 60 a 115 px e solte para lacrar. Prende de 1 a 2 s, até 1 a 3 s no grau 3, que também deixa vulnerável (+15%). Chefes só ficam lentos. 30 de Mana, recarga de 12 a 10 s.
  - Letra Miúda (25, passiva, ✔): o feitiço com a carga cheia marca o alvo por 6 s, e o próximo feitiço nele cobra +10% a 25% de dano. No grau 3, devolve 10 de Mana.
  - Arquimago (nível 30): grandes magias de área, controle e dano bruto; cajado.
    - Trovoada de Oran (30, ativa, ✔): conjura 1 s parado, com aviso de 230 px até 420 px. Depois caem de 8 a 12 raios em 4 s, com 35 de dano cada, num inimigo da área. No grau 3, a chuva deixa 30% mais lento. 60 de Mana, recarga de 35 a 30 s.
    - Ensaio Combinado (30, mecânica, ✔): marcas de brasa, vapor e estalo por 4 s. Duas diferentes reagem: escalda (20 de dano por segundo por 4 s), prende (1 s) ou estoura (60 de dano em 80 px).
  - Bruxo (nível 30): dano em alvo único, pragas e controle de terreno.
    - Mau-Olhado (30, ativa, ✔): praga no inimigo perto do mouse, com +10% a 20% de dano recebido por 8 s. Cada feitiço que acerta põe 1 praga (até 3 a 5), e ativar de novo estoura todas: 40 de dano por praga. 20 de Mana; recarga de 10 s depois do estouro. No grau 3, passa para o vizinho, que estoura sem esperar a recarga.
    - Chão de Xique-Xique (32, ativa, ✔): área de 100 a 125 px por 5 a 8 s. Prende por 1 a 1,5 s quem entra, e quem fica dentro sangra 12 por segundo. 30 de Mana, recarga de 14 s.
- **Lâmina Arcana** (nível 10, Lente Belmira Sampaio, Fortaleza: sala de esgrima de Lume e fundição da Liga, na rua do Fogo):
  - Lâmina de Lume (10, ativa, marcante, ✔): gasta toda a carga arcana num arco de 105 px. Dano de 30 +10 por carga, até 34 +12 por carga. No grau 3, com 5 cargas ou mais, solta uma onda de 380 px. Não gasta Mana; recarga de 6 a 5 s.
  - Fio Carregado (10, mecânica, ✔): o clique vira corte de 80 px, de 20 a 26 de dano (corpo a corpo) a cada 0,38 s. Cada acerto enche 1 carga, até 5, e a carga esvazia em 6 s sem acertar.
  - Bote de Cascavel (12, **Espaço**, ✔): avanço de 132 a 166 px, invulnerável e atravessando, com 20 a 34 de dano e 1 carga se acertar. Recarga de 3 a 2,5 s; no grau 3, 2 cargas.
  - Têmpera de Fundição (15, passiva, ✔): carga até 6, 7 e 8; cortes 8% e 15% mais rápidos. No grau 3, com a carga cheia, cada corte solta uma faísca de 10 de dano.
  - Guarda Acesa (20, ativa, ✔): gasta 2 cargas. Por 1 s, apara o primeiro golpe (tique de dano contínuo não conta) e devolve de 40 a 70 de dano. No grau 3, as cargas voltam. Recarga de 8 a 7 s.
  - Benzedor de Guerra (nível 30): cura corpo a corpo; ramo e bastão.
    - Reza Forte (30, ativa, ✔): cura 15% a 25% da vida dos aliados num raio de 150 px e tira 1, 2 ou todos os efeitos ruins. No grau 3, protege de novos por 2 s. 40 de Mana, recarga de 24 a 18 s.
    - Ramo Verde (31, passiva, ✔): o corte vira golpe de bastão, e cada acerto cura 2% a 4% da vida dos aliados num raio de 160 px. No grau 3, cura também o próprio Benzedor.
  - Relampejante (nível 30): dano corpo a corpo veloz; luvas de cobre e Lume.
    - Rasga-Céu (30, ativa, ✔): gasta toda a carga e atravessa 420 px invulnerável. Dano de 50 +9 por carga, até 60 +9 por carga. No grau 3, volta e acerta de novo com 40% do dano. Recarga de 16 a 14 s.
    - Luvas de Cobre (30, mecânica, ✔): carga elétrica até 10. Cheia, o próximo golpe explode (60 de dano em 90 px). Cheia por mais de 3 s, perde a carga e 5% da vida.

### 6.3 Arqueiro

Vertentes (tipos de árvore do nível 5 ao 20) e supremas: [vertentes/arqueiro.md](vertentes/arqueiro.md).

Distância média e longa; atira melhor parado. Arma: Arco e aljava de couro. Recurso: **Foco** (0 a 100, +1% por ponto de INT): enche com o Arqueiro parado (+17 por segundo depois de 0,25 s quieto; andando, nada), cada Flechada que acerta dá +2, e os disparos fortes gastam. Atributos principais: DES, AGI. Sugestão na criação: FOR 2 AGI 7 VIT 4 INT 3 DES 9 SOR 5. Vida 190 (+10 por nível). Cor `#bed69a`, velocidade 185. Escola: Pouso da Liga dos Mateiros e Vaqueiros, com Mestre Tibúrcio Nogueira. Código: `scripts/combat/kits/kit_arqueiro.gd`; arte que falta: `docs/arte/pedidos/skills-arqueiro.md`.

**Mecânica (R): Caça de Espera.** Parado, segure R para espreitar: o Foco enche +45 por segundo a mais e a faixa acima dos atalhos enche em 1 s. Faixa cheia: "Na mira!", e a próxima Flechada ou Flecha Retesada, em até 6 s, sai certeira (crítico garantido e atravessa mais 2 alvos). Andar, soltar R, atirar ou usar uma técnica desfaz a espreita; R andando mostra "Pare para espreitar". Na HUD, a barra de Foco ganha borda dourada e o rótulo "Na mira" enquanto a certeira espera, e a faixa dourada esvazia nos 6 s.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Flechada (inicial) ✔ | básico | 1 | Botão esquerdo: flecha de 20 a 24 a cada 0,33 s (mais rápido com AGI), uns 520 px de alcance; não gasta Foco e cada acerto dá +2 |
| 1 | Caça de Espera (inicial) ✔ | mecânica | 1 | R segurado parado: 1 s de espreita (+45 de Foco por segundo); a próxima flecha sai certeira |
| 1 | Flecha Retesada (inicial) ✔ | ativa | 3 | Segure para esticar (cheia em 1 s, anda a 55%) e solte: 17 a 43 de dano (20 a 50, 23 a 58), atravessa 2/3/4 alvos (3/4/todos com a corda cheia), 360 a 620 px. Foco 18/18/15, recarga 3,6/3,4/3,2 s |
| 2 | Corda de Caroá ✔ | passiva | 3 | Flechada 6/12/18% mais rápida; parado, +1/+2/+3 de Foco por acerto; grau 3: andando, +5 de Foco por segundo |
| 3 | Ponta de Lume ✔ | ativa | 3 | A flecha crava no alvo (ou no chão) e estoura 0,5 s depois: 45/55/65 de dano de Lume em 70/85/85 px; grau 3 queima 8 por segundo por 3 s. Foco 30, recarga 9/8/7 s |
| 4 | Estrepes de Aroeira ✔ | ativa | 3 | Até 330 px, caem 0,36 s depois do aviso: 30/36/42 de dano em 80/95/95 px; ficam 5/6/7 s com lentidão de 30/40/40% e sangramento de 6/6/10 por segundo; grau 3: Flechada +15% em quem está neles. Foco 25, recarga 10/9/8 s |
| 6 | Rastro Fresco ✔ | passiva | 3 | Quem a Flecha Retesada acerta fica marcado 4/5/6 s e leva +8/12/16% do Arqueiro; grau 3: cada flecha no marcado devolve 3 de Foco |
| 7 | Chocalho de Isca ✔ | ativa | 3 | Chocalho no ponto do mouse (até 300 px) que provoca os inimigos em 130/160/160 px por 3/4/5 s (chefes não vão); aguenta 3 golpes; grau 3: +30 de Foco quando quebra ou cala. Recarga 10/9/8 s |
| 8 | Pontaria de Lajedo ✔ | passiva | 3 | Flechas com até +8/14/20% de dano em alvos longe (de 150 a 450 px); grau 3: até +5% de crítico longe |

- **Caçador** (nível 10, Mestre Gervásio Holanda, Sertão Central: Quixadá, sede da Liga): Arapuca (10, ativa, marcante, ✔: arma no mouse até 300 px; o primeiro que pisa leva 45/55/65, fica preso 1,5/2/2,5 s e exposto, +15/20/25% de dano por 5/6/6 s; chefe só fica lento; até 2/2/3 no chão; recarga 10/9/9 s); Pulo de Moita (11, **Espaço**, ✔: pulo de 170 px para trás, invulnerável por 0,28 s; estrepes de 60 px no ponto de partida por 3/4/4 s, lentidão de 30%; ao cair, Tiro Triplo de 3 flechas de 24; recarga 3,5/3/3 s, 2 cargas no grau 3); Mão de Armador (14, passiva, ✔: recarga da Arapuca e dos Estrepes 10/20/30% menor, +1/+1/+2 Arapucas no chão; grau 3: +5 de Foco por flecha em alvo preso); Corda de Arrasto (18, ativa, ✔: 20 de Foco, 60/70/80 de dano, puxa até 110/170/170 px para a armadilha mais perto do alvo (até 260 px) ou para o Caçador; grau 3: até 2 alvos; chefe não é puxado; recarga 10/9/8 s); Caça Encurralada (24, passiva, ✔: +10/15/20% de crítico das flechas em alvo preso ou lento; grau 3: +25% de dano crítico nesses alvos).
  - Sentinela (nível 30): Dano à distância pura; arco longo. Flecha do Último Sol (30, ativa, ✔: pede 30 de Foco e gasta todo; segurada e parado, com linha de mira no chão, cheia em 1,2/1/1 s; atravessa até a parede (900 px) e acerta todos na linha com até 100/120/140 de dano, conforme o Foco gasto e o tempo de corda; grau 3: o primeiro fica preso 1 s, chefe não; recarga 12/11/10 s); Vigia da Pedra (32, passiva, ✔: parado por 1 s, flechas 15/20/25% mais longe e com +8/12/16% de dano; grau 3: Foco 50% mais rápido em vigia; ponto alto do mapa ainda não marcado).
  - Mateiro (nível 30): Corpo a corpo curto com animais; peixeira. Matilha (30, ativa, ✔: cão e carcará atacam o alvo marcado, ou o inimigo mais perto do mouse até 300 px, por 4/5/6 s, 30/36/42 de dano por segundo somados; a primeira mordida prende 1 s; grau 3: se o alvo cair, pulam no mais perto; recarga 18/16/16 s); Cão e Carcará (30, mecânica, ✔: o cão segura 1 s quem chega a 90 px, a cada 6 s; o carcará marca o último alvo atingido, +10% de dano por 4 s; com inimigo a até 70 px na frente, a Flechada vira peixeira, 26 a 32 x poder corpo a corpo a cada 0,4 s; bicho que cai volta em 8 s).
- **Cantador** (nível 10, Vitorina da Rabeca, Litoral Leste: feiras do Vale do Jaguaribe até Aracati): Toada (10, ativa, marcante, ✔: toca 8/10/12 s; aliados a até 200 px, ele incluso, +10/14/18% de velocidade; Flechada 8/12/15% mais rápida; grau 3: o Espaço recarrega 20% mais rápido enquanto toca; recarga 18/16/14 s); Passo Trocado (11, **Espaço**, ✔: passo de 120 px, invulnerável por 0,22 s; aliados a até 150 px com +20% de velocidade por 1,5/2/2 s; recarga 2,5/2/2 s; grau 3: 2 cargas e +1 s nas canções que tocam); Arco de Rabeca (13, passiva, ✔: cada flecha que acerta estica as canções 0,3/0,4/0,5 s, até +4/6/8 s; grau 3: +10% de dano das flechas com canção tocando); Cantiga de Cais (17, ativa, ✔: toca 8/10/10 s; aliados a até 200 px recebem 10/14/18% menos dano; grau 3: quem cai abaixo de 30% de vida recupera 10% dela, uma vez por Cantiga; recarga 20/18/16 s); Rabecada (23, ativa, ✔: 25 de Foco; cone de 130 px com 60/70/80 de dano, atordoa 0,6/0,8/1 s e corta o golpe do inimigo; chefe só perde o golpe; grau 3: empurra; recarga 10/9/8 s).
  - Aboiador (nível 30): Boiadeiro montado; controla animais com o canto. Estouro da Boiada (30, ativa, ✔: aviso de 0,6 s numa faixa de 760 x 130 px; a manada atropela todos com 110/135/160 de dano e derruba 0,5/0,8/0,8 s; chefe apanha, mas não cai; grau 3: a manada volta com 60% do dano; recarga 22/20/18 s); Sela de Campeio (30, mecânica, ✔: montado, +25% de velocidade e +6 de Foco por segundo andando; montaria ainda sem arte nem sistema próprio).
  - Repentista (nível 30): Suporte: fortalece aliados e enfraquece inimigos; viola. Martelo Agalopado (30, ativa, ✔: 3/4/5 versos, um por segundo, em 180 px; cada verso dá +5% de dano por 8 s, acumulando, e cala os inimigos perto por 1/1,5/1,5 s, menos os chefes; grau 3: o último verso cala 3 s e tira 10% do dano que os inimigos perto causam no Repentista por 6 s; recarga 22/20/18 s); Peleja (32, ativa, ✔: desafia o inimigo mais perto do mouse, até 120 px dele e 420 px do Repentista, por 6/8/8 s; o alvo causa 15/20/25% menos dano ao Repentista e recebe 10/12/15% a mais; grau 3: se o alvo cair no desafio, a recarga do Martelo cai 5 s; recarga 14/12/12 s).

### 6.4 Acólito

Vertentes (tipos de árvore do nível 5 ao 20) e supremas: [vertentes/acolito.md](vertentes/acolito.md).

Suporte e corpo a corpo curto; cura, proteção e controle. Arma: Terço e bordão. Recurso: **Graça** (0 a 100, +1% por ponto de INT; nunca usa Lume). Atributos principais: INT, VIT. Sugestão na criação: FOR 1 AGI 5 VIT 8 INT 9 DES 3 SOR 4. Vida 200 (+11 por nível). Passo 172; cor da classe `#ffe3a1`. Escola: Seminário da Província e Mosteiro da Serra, com Padre-mestre Pacífico Teles. Toda a classe escala com INT (poder de fé), até os socos do Monge. Números completos em `data/classe_acolito.json`; arte provisória e pedidos ao Codex em [skills-acolito.md](../arte/pedidos/skills-acolito.md).

**Mecânica (R): Terço de Caminho ✔.** Segure R para rezar andando a 50% da velocidade (65% e 80% com o Pé de Romeiro), sem bater. A cada 0,4 s passa uma conta: +5 de Graça. A dezena (10 contas, 4 s) dá +10 de Graça, cura 4% da vida e conta como mecânica bem feita no treino. Bater, usar habilidade, esquivar ou soltar o R interrompe a reza, e a dezena recomeça do Pai-Nosso. A faixa acima dos atalhos mostra as 10 contas acendendo e a cruz do terço ("R   Terço de Caminho   conta N de 10"). Cada Bordoada que acerta dá +3 de Graça. Fora de luta (4 s sem bater nem apanhar), a Graça volta sozinha 11 por segundo até a metade do máximo.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Bordoada (inicial) ✔ | básico | 1 | Botão esquerdo: alterna uma varredura em arco curto (80 px) e uma estocada com a ponta do bordão, que solta a luz votiva (projétil de Graça; segue mais uns 240 px, atravessa 1 inimigo e não repete quem levou a ponta). 15 a 18 de dano × poder de fé, um golpe a cada 0,36 s; +3 de Graça por golpe que acerta |
| 1 | Terço de Caminho (inicial) ✔ | mecânica | 1 | Segure R para rezar o terço andando devagar, sem atacar (acima) |
| 1 | Vela de Novena (inicial) ✔ | ativa | 3 | Finca uma vela no ponto do mouse (até 260 px). A luz, de 90 a 110 px, cura 10 a 16 por segundo e queima mortos e assombrações (12 a 20 por segundo) por 5 a 7 s. Uma vela por vez; no grau 3 devolve 10 de Graça ao apagar. 25 de Graça, recarga de 10 a 9 s |
| 2 | Joelho Calejado ✔ | passiva | 3 | +5 a 15% de vida máxima. Rezando, recebe 10 a 20% menos dano e, no grau 3, não é empurrado |
| 3 | Badalada da Matriz ✔ | ativa | 3 | Bate o bordão no chão como o badalo do sino: 33 a 48 de dano em volta (118 a 130 px), empurra e deixa 40% mais lento por 1,5 s. No grau 3 atordoa 0,6 s antes (chefes não). 18 de Graça, recarga de 6 a 5 s |
| 4 | Escapulário Bento ✔ | ativa | 3 | Escudo de 40 a 70 (× poder de fé) por 6 s no aliado perto do mouse ou no próprio Acólito. No grau 3, ao se gastar, empurra quem está a até 100 px. 22 de Graça, recarga de 10 a 8 s |
| 5 | Pé de Romeiro ✔ | passiva | 3 | Rezando, anda a 65% e depois a 80%. No grau 3, o Espaço não interrompe a reza |
| 7 | Turíbulo Aceso ✔ | ativa | 3 | Nuvem de incenso no ponto do mouse (até 220 px), 0,32 s depois do aviso: 45 a 65 de dano em 110 a 125 px (×1,5 em mortos e assombrações), cega os inimigos por 3 s e cura os aliados em 28 a 40. No grau 3, a nuvem fica 3 s no chão (15 por segundo). 25 de Graça, recarga de 7 a 6,5 s |
| 8 | Ronda de Enfermaria ✔ | passiva | 3 | Curas e escudos 8 a 24% mais fortes. No grau 3, +50% em quem está abaixo de 30% da vida |

- **Sacerdote** (nível 10, Padre Urbano Matos, Fortaleza: Seminário e Santa Casa de Misericórdia):
  - Bênção (10, ativa, marcante, ✔): cura 45 a 65 em volta (140 a 160 px), dá vida extra de 10 a 20% da vida máxima e 10 a 20% menos dano por 12 a 15 s. 35 de Graça, recarga de 20 a 16 s.
  - Ao Pé do Leito (11, **Espaço**, ✔): corre, invulnerável, até o aliado perto do mouse (até 260 ou 320 px) e cura os dois em 20 a 40. Sem aliado, dá um passo de 190 px e cura metade em si. Recarga de 3 a 2,5 s; no grau 3, tira 1 efeito ruim e tem 2 cargas.
  - Vigília de Cabeceira (15, ativa, ✔): segure a tecla para velar o aliado perto do mouse (ou a si): cura 25 a 40 por segundo, gasta 10 de Graça por segundo, anda a 40% e dura até 8 s. A recarga de 6 s corre depois de soltar. No grau 3, 15% menos dano no velado depois de 2 s.
  - Pão Repartido (20, passiva, ✔): 15 a 35% de cada cura salta para o aliado mais ferido a até 220 px. Sem ninguém ferido, vira escudo no Sacerdote por 4 s, até 10 a 20% da vida máxima. No grau 3, ele também recebe a parte.
  - Sacristia Aberta (25, ativa, ✔): risca um círculo de 120 px por 3 a 4 s, e os inimigos perdem de vista quem está dentro (vão atrás de uma sombra do lado de fora). No grau 3, o próximo golpe causa +30%. 30 de Graça, recarga de 30 a 26 s.
  - Capelão (nível 30): Cura e exorcismo; cajado e água benta.
    - Exército de Velas (30, ativa, ✔): anel de 10 a 12 velas (140 a 170 px) por 6 a 8 s. Cura 30 por segundo e queima mortos e assombrações em 45 por segundo; no grau 3, eles não entram. 50 de Graça, recarga de 35 a 30 s.
    - Água da Sé (32, ativa, ✔): leque de 160 px que cura os aliados em 50 a 70 (o Capelão, metade) e fere mortos e assombrações em 80 a 110 (os vivos, em 30 a 40). No grau 3, os mortos ficam lentos. 20 de Graça, recarga de 6 a 5 s.
  - Profano (nível 30): Brigador corrompido; punhos e correntes.
    - Chaga do Sem-Nome (30, ativa, ✔): custa 10% da vida atual. Sangramento de 2 a 3% da vida máxima do Profano por segundo, por 6 s, no inimigo mais perto (até 320 px), que pula para até 3 ou 5 inimigos. No grau 3, passa a quem está perto de quem morre. Recarga de 10 a 9 s.
    - Sangue Próprio (30, mecânica, ✔): socos de corrente de 16 a 20 de dano (× poder de fé), um a cada 0,42 s, que fazem sangrar 3 por segundo (× poder de fé) por 3 s. As habilidades custam vida no lugar da Graça (0,5% da vida atual por ponto de custo) e não saem abaixo de 15% da vida. A reza estanca o sangue e cura 1% da vida por conta.
- **Monge** (nível 10, Irmão Jacinto, Serra de Baturité: Mosteiro da Serra):
  - Palma Firme (10, ativa, marcante, ✔): 40 a 60 de dano em cone de 90 px, +8 a 12 por conta gasta (até 5). Joga longe e atordoa 0,5 a 1 s; no grau 3, o dobro em quem bate em outro inimigo ou na parede. Recarga de 7 a 6 s.
  - Terço de Pau-Ferro (10, mecânica, ✔): o clique vira um combo de 3 socos de 13 a 16 de dano (× poder de fé), um a cada 0,3 s, e o terceiro empurra. Cada soco que acerta passa uma conta (até 10) e dá +2 de Graça. Depois de 4 s sem acertar, as contas caem 1 por segundo.
  - Atalho da Serra (12, **Espaço**, ✔): passo de 165 a 205 px, invulnerável, que atravessa os inimigos e passa 1 conta por inimigo atravessado (até 2 ou 3). Recarga de 3 a 2,5 s; 2 cargas no grau 3.
  - Jejum de Noviço (15, passiva, ✔): com 5 contas ou mais, recebe 6 a 14% menos dano. No grau 3, cada soco que acerta cura 1% da vida.
  - Mão de Pilão (20, ativa, ✔): gasta 3 contas. Depois de um aviso de 0,2 s, 70 a 100 de dano em 70 a 90 px, 70 px à frente; derruba por 0,6 a 0,9 s (chefes não). Recarga de 8 a 7 s.
  - Monge de Ferro (nível 30): Tanque; punhos e postura.
    - Voto de Pedra (30, ativa, ✔): imóvel por 4 a 6 s, recebe 80% menos dano, não é empurrado e provoca quem está a até 220 px. Esquivar quebra o voto. No grau 3, devolve em 150 px 30% do dano que tentaram causar. 30 de Graça, recarga de 30 a 27 s.
    - Postura de Portão (30, mecânica, ✔): parado por 0,5 s, recebe 20% menos dano, devolve 25% do dano a quem bate a até 100 px, e cada soco provoca o alvo por 3 s.
  - Asceta (nível 30): Brigador com burst; punhos.
    - Juízo Final (30, ativa, ✔): gasta todas as contas e toda a Graça num soco de 50, +8 a 12 por conta e +0,4 a 0,6 por ponto de Graça. No grau 3, com o terço e a Graça cheios, uma onda dá metade do dano em 150 px. Recarga de 30 a 27 s.
    - Terço Cheio (31, passiva, ✔): até 15 e depois 20 contas. No grau 2, o terceiro soco passa 2 contas; no grau 3, com o terço cheio, os socos ficam 15% mais rápidos.

### 6.5 Atirador

Vertentes (tipos de árvore do nível 5 ao 20) e supremas: [vertentes/atirador.md](vertentes/atirador.md).

Distância curta e média, móvel. Arma: Garrucha e rifle de pederneira. Recurso: **Pólvora** (as cargas da garrucha: 6 no tambor, 8 com o Par de Garruchas; cada Disparo gasta 1). Atributos principais: DES, AGI. Sugestão na criação: FOR 2 AGI 7 VIT 5 INT 4 DES 9 SOR 3. Vida 210 (+12 por nível). Velocidade 175. Escola: Escola de Tiro da Guarda Nacional, com Sargento Hipólito Moreira.

**Mecânica (R): Recarga Perfeita.** R começa a recarga (1,3 s, mais rápida com DES e com a Mão Ligeira). Uma faixa acima da barra de atalhos mostra o marcador correndo. R de novo com o marcador na zona dourada (45% a 68% da faixa, mais larga com SOR e com a Mão Ligeira) faz a recarga perfeita: o tambor enche e todos os tiros dele saem reforçados (dano ×1,7, atravessam 2 alvos). Fora da zona, a arma engasga e o marcador volta 35%. Com o tambor cheio, R só avisa para atirar antes. A recarga perfeita conta como mecânica bem feita no treino do prólogo. Nas especializações, o R ganha outra função: no Ás do Gatilho, segurar R troca de arma; no Maquinista, dentro da armadura, R sai dela. O Artilheiro tem a mecânica do canhão: parado, ele arma.

Os números são do grau 1 → grau 3. O dano é multiplicado pelo poder do atributo da técnica: à distância (DES), Lume (INT) ou corpo a corpo (FOR). Tudo tem código em `scripts/combat/kits/kit_atirador.gd`, com os ajudantes `atirador_zona.gd`, `atirador_armadura.gd` e `atirador_carcara.gd`. A arte que falta está em [skills-atirador.md](../arte/pedidos/skills-atirador.md).

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Disparo (inicial) ✔ | básico | 1 | Botão esquerdo: tiro da garrucha na direção do mouse. 13 a 16 de dano, um a cada 0,24 s (mais rápido com AGI), 1 carga por tiro, crítico base de 10%. Tambor vazio recarrega sozinho |
| 1 | Recarga Ativa (inicial) ✔ | mecânica | 1 | R recarrega as 6 cargas; R na faixa dourada: recarga perfeita (tiros reforçados, dano ×1,7, atravessam 2); fora dela, engasga |
| 1 | Leque de Chumbo (inicial) ✔ | ativa | 3 | 7 chumbos de 13 num leque de 24° para cada lado, com empurrão → 9 chumbos de 16 e empurrão maior; recarga 5 → 4 s |
| 2 | Mão Ligeira ✔ | passiva | 3 | Recarga da arma −10% → −30%; faixa dourada +15% → +45%; no grau 3 a recarga perfeita tira 1 s da recarga das habilidades |
| 3 | Cartucho de Lume ✔ | ativa | 3 | Carga de Lume até 330 px; o chão avisa e 0,55 s depois explode: 52 de dano em 85 px → 70 em 110 px, mais uma segunda explosão de metade do dano; recarga 10 → 8 s |
| 4 | Tiro de Pederneira ✔ | ativa | 3 | Faixa de mira de 520 px por 0,35 s → 0,3 s; a bala atravessa todos na linha: 45 → 65 de dano, sempre crítico no grau 3; recarga 8 → 6 s |
| 5 | Coronhada ✔ | ativa | 3 | Cone de 74 px: 20 → 36 de dano (corpo a corpo), empurrão forte, interrompe o golpe preparado (chefes não); no grau 3 põe 2 cargas de volta; recarga 6 → 4 s |
| 6 | Pólvora Fina ✔ | passiva | 3 | Tiros reforçados +15% → +45% de dano; no grau 3 atravessam 1 alvo a mais |
| 8 | Olho de Guarda ✔ | passiva | 3 | Crítico +3% → +9% |

- **Pistoleiro** (nível 10, Generosa Bandeira, Fortaleza: becos e telhados da rua do Fogo):
  - Tiro de Rolamento (10, **Espaço**, marcante, ✔): rola 84 px sem levar dano e, aos 0,12 s, atira em até 3 → 4 alvos a até 340 px, 26 → 34 de dano cada; recarga 4 → 3,5 s, 2 cargas no grau 3. Preso, não rola.
  - Par de Garruchas (12, passiva, ✔): +2 cargas (8 no tambor) e cadência +0% → +15%; os tiros alternam as mãos.
  - Rajada de Beco (15, ativa, ✔): um tiro por carga do tambor, um a cada 0,07 s, num leque de 6° para cada lado, andando; cada tiro com 70% → 100% do Disparo (valem o reforço e o Sangue Frio); no grau 3 o tambor volta cheio; recarga 8 → 6 s.
  - Sangue Frio (20, passiva, ✔): depois da Esquiva ou do Tiro de Rolamento, o próximo Disparo é crítico → os 2 próximos, com +0,2 no multiplicador do crítico.
  - Marca da Brigada (25, ativa, ✔): tiro de giz de 30 → 42 no inimigo mais perto do mouse (até 450 px); por 6 → 8 s ele leva +15% → +25% de todo o dano do Atirador; no grau 3, se ele cair, a marca pula para o inimigo mais perto; recarga 12 → 10 s.
  - Ás do Gatilho (nível 30, Raimundo Meio-Dia): dano alto e mobilidade; pistolas, escopeta e rifle.
    - Duelo ao Sol (30, ativa, marcante, ✔): por até 1,5 s, os inimigos a até 560 px ficam 60% mais lentos e o mouse marca até 4 → 6 alvos; a tecla ou o clique dispara 80 → 100 de dano em cada um (crítico garantido no grau 3); se o tempo acaba, completa com os mais próximos; recarga 16 → 14 s.
    - Troca de Armas (30, mecânica, ✔): segurar R 0,22 s troca entre pistolas, escopeta (2 cargas, 5 chumbos de 70% do Disparo num leque de 9°, com empurrão) e rifle (3 cargas, 230% do Disparo, atravessa 2). Cada arma muda o Disparo e o Leque de Chumbo; a que fica no coldre recarrega sozinha.
  - Volante (nível 30, o tenente da volante): controle e perseguição; rifle e bombas de pólvora.
    - Cerco (30, ativa, marcante, ✔): aviso de 0,4 s num círculo de 130 px a até 320 px; 40 → 60 de dano ao fechar e, por 6 → 8 s, quem fica dentro tem lentidão de 30% → 50%, recebe +10% → +20% de dano e leva 8 → 12 de dano por segundo; no grau 3 quem sai fica preso 1 s; recarga 16 → 14 s.
    - Rede de Volante (32, ativa, ✔): rede até 460 px que prende o primeiro atingido por 1,5 → 2,5 s e corta o golpe dele (no grau 3, também quem está a até 70 px); sem dano; recarga 10 → 8 s.
- **Bacamarteiro** (nível 10, Capitão Militão Feijó, Cariri: Crato):
  - Estouro de Bacamarte (10, ativa, marcante, ✔): 11 → 13 chumbos de 14 → 17 num cone de 43° para cada lado e 170 px; quando os chumbos chegam, derruba por 0,5 → 1 s e joga longe; o coice empurra o atirador para trás; no grau 3, pólvora acesa no chão queima 12 por segundo por 3 s; recarga 8 → 6 s.
  - Coice (10, **Espaço**, ✔): tiro em cone de 110 px para trás, 24 → 32 de dano (derruba 0,5 s nos graus 2 e 3), e avanço de 144 px sem levar dano; recarga 4 s, 2 cargas no grau 3. Preso, não sai.
  - Boca-de-Sino (14, passiva, ✔): cones do Leque, do Estouro e do Coice 10% → 30% maiores; no grau 3, +2 chumbos no Leque e no Estouro.
  - Pólvora de Festa (20, ativa, ✔): fogos até 320 px que estouram 0,45 s depois num círculo de 95 px: 30 → 38 de dano e queimadura de 14 → 18 por segundo por 3 s; lentidão de 30% a partir do grau 2; no grau 3 os inimigos fogem do estouro por 1 s; recarga 9 → 8 s.
  - Artilheiro (nível 30, Mestre Barnabé Fogueteiro): dano em área à distância; canhão portátil de Lume.
    - Salva de São João (30, ativa, marcante, ✔): 8 → 12 explosões numa área de 170 px a até 380 px, uma a cada 0,14 s, com metade caindo nos inimigos; cada uma avisa por 0,4 s e causa 34 → 38 de dano em 55 px; no grau 3 queimam e o chão fica em brasa por 4 s; recarga 16 → 14 s.
    - Canhão de Lume (30, mecânica, ✔): parado por 0,7 s, o canhão arma (faixa ciano na HUD) e o clique vira bala de canhão: 44 de dano num raio de 75 px, uma a cada 0,85 s, 1 carga cada. Armado, não anda; andar recolhe em 0,25 s; a Esquiva e o Coice desarmam.
  - Maquinista (nível 30, o mestre da oficina): invocador mecânico; engenhocas do Gabinete.
    - Autômato de Guerra (30, ativa, marcante, ✔): veste a armadura a vapor por 8 → 12 s: escudo de 120 → 180 (cresce com o poder de Lume), 30% menos dano recebido, empurrão recebido ×0,25, passo a 85%. O clique vira murro a vapor de 30 → 36 num cone de 95 px, um a cada 0,5 s. R ou a tecla saem antes; no grau 3 a armadura explode ao sair (80 em 130 px); recarga 24 → 20 s.
    - Carcará de Lata (32, ativa, ✔): carcará mecânico por 10 → 14 s que voa até o inimigo mais perto do mouse, marca 1 → 2 alvos (+15% de dano do Atirador neles) e bica 22 → 30 por segundo; no grau 3 explode no fim (70 em 90 px); recarga 16 → 14 s.

### Capoeirista

A Roda da Estiva ensina o Jogo de Dentro, a Ginga e a Meia-lua da Estiva. O terceiro básico tem final distinto conforme a navalha esteja equipada ou as mãos livres. No nível 3 entra a Rasteira do Cais. Acertar um básico ou mudar a base com R recupera Cadência. As vertentes Pé no Chão e Jogo de Volta preparam proteção e resposta ofensiva. No nível 10, Jogo de Chão leva ao Guardião da Roda ou ao Puxador de Canto. Jogo de Fora leva ao Contramestre do Cais ou ao Batedor de Maré. As finais são de nível 30. [Ficha jogável](../../data/classe_capoeirista.json) · [História](../lore/roda-e-passagem.md)

## 7. No código

| Arquivo | O que guarda |
|---|---|
| `data/progressao.json` | Atributos e textos, criação, XP, pontos, custos, etapas, barra, XP de cada inimigo, reputação por degrau |
| `data/habilidades_comuns.json` | Esquiva (e o que mais for de todas as classes) |
| `data/classe_<id>.json` | Classe, arma básica, sugestão de atributos, base, linhas e especializações |
| `data/origens.json` | Casas, facções, origens, reputação e cosmético de cada origem |
| `autoload/personagem.gd` | A ficha (nível, XP, atributos, habilidades, barra) e todas as regras; salva junto com a campanha da classe (`user://mundo_<classe>.json`; a da Atiradora continua em `user://mundo_local.json`) a cada mudança e confere o save contra os dados ao carregar. O antigo `user://personagem.json` só é lido para migrar |
| `scripts/ui/criacao_personagem.gd` | Tela de criação |
| `scripts/ui/ficha.gd` | Ficha (P) e árvore (K) |
| `scripts/ui/editor_aparencia.gd` | Editor de peças, tintas e pele, usado pela criação e pelo guarda-roupa |
| `scripts/ui/texto_ficha.gd` | Textos de classe, origem, atributos e habilidades |
| `scripts/combat/kits/kit.gd` | Base dos kits: ganchos `usar`, `basico`, `tick`, `ao_receber_dano` (com `continuo` para tique de dano), `ao_esquivar`, `ao_matar`, `ao_cair`, `ao_reviver`, `teste_habilidade` e `alcance_basico`, mais ajudantes de dano, cura, aviso e efeito |
| `scripts/combat/kits/kit_<classe>.gd` | O kit de cada classe: básico, mecânica no R, todas as ativas, passivas e variantes do Espaço |
| `scripts/combat/kits/<classe>_*.gd` | Objetos do kit que ficam no mundo: estandarte, lampião, zonas, armadilhas, bichos da Matilha, boiada, armadura a vapor, carcará |
| `scripts/combat/estados.gd` | Os 15 estados de combate (lento, atordoado, sangrando, escudo...) e seus ícones |
| `scripts/combat/invocacao.gd` | Aliados invocados (`Invocacao.criar`) |
| `tools/testes/kits.gd` | Teste de todas as combinações de linha e especialização no nível 35 e de cada vertente com a suprema ("kits ok") |
| `scripts/sistemas/status.gd`, `autoload/inventario.gd`, `data/status.json`, `data/catalogo/` | Fórmulas de status, inventário, equipamentos e vertentes: ver [status e equipamentos](status-e-equipamentos.md#8-no-código) |
| `tools/testes/inventario.gd` | Teste do status, inventário, equipamentos, conjuntos, consumíveis, cordéis, refino, drops, vertentes e save |

- **Para criar uma habilidade nova:** basta pôr no JSON da classe (id, nome, tipo, nível, `grau_max`, `graus` com `texto` e números). Ela aparece na árvore como "em breve". Quando ganhar código no kit da classe (`scripts/combat/kits/kit_<classe>.gd`, gancho `usar`), marque `"implementada": true`. A arte provisória vem dos campos `"efeito"` e `"icone"`; o que falta desenhar fica em `docs/arte/pedidos/`. Uma passiva pode somar os modificadores que `Personagem.MODIFICADORES` conhece sem código novo.
- **O carregamento confere os dados:** número de graus, pré-requisitos que não existem, sugestão que não soma 24 e ids repetidos. O teste de fumaça falha se houver erro.
- **Ficha e mundo ficam separados.** O `WorldState` guarda o mundo do jogador (quests, escolhas, reputação). O `Personagem` guarda a pessoa. No coop, o visitante leva a própria ficha.

### 7.1 Ganchos que faltam (proposta de código)

Os kits contornam estes pontos dentro do próprio código. Cada um vira gancho comum quando a segunda classe precisar dele.

- **Estados novos:** "fortalecido" (dano causado a mais, para o bônus do Toque de Corneta, do Estandarte Fincado e dos versos do Repentista chegar aos aliados; hoje vale só para quem usa); "enfraquecido" (dano causado a menos, para a Peleja proteger qualquer aliado); "calado" (perde o preparo e não começa técnica; o Martelo Agalopado usa cego mais interrupção); imunidade a efeitos ruins (a Reza Forte limpa a cada quadro). Cada um pede ícone novo em [estados.md](../arte/pedidos/estados.md).
- **Modificador "vida"** (vida máxima em %) em `Personagem.MODIFICADORES`, para o Joelho Calejado e a Casa Queiroz do Estandarte Jurado (hoje escudo).
- **Grupo "assombracoes"** nos inimigos mortos e sobrenaturais, no lugar da lista de tipos do kit do Acólito.
- **Perder vida sem contar como golpe** (`Player.perder_vida`), para o Profano e as Luvas de Cobre do Mago.
- **Dash que atravessa inimigos** como opção do `Player._dash` (o kit do Mago liga e desliga a máscara de colisão).
- **`Kit.ao_trocar_mapa()`**, para barragens em andamento como a Salva de São João.
- **`EfeitoAnime` com tinta e esticado entre dois pontos**, para arcos, feixes e fios (Estalo, Raio de Lume, Corda de Arrasto, Chaga).
- **Folha ou camada de arma trocada pelo kit**, para a montaria, as armas do Mestre das Armas e do Ás do Gatilho e a pose de guarda ([mobs.md](../arte/pedidos/mobs.md), seção 3).
- **Mapa:** marcar pontos altos (Vigia da Pedra) e lugares fechados (Sela de Campeio), e um sistema de montaria para o Aboiador.
- **Teto geral de escudo** (hoje só o Pão Repartido tem teto) e **variante do Espaço recusada sem poder andar** no `Player.usar_habilidade` (hoje cada kit confere).
- **HUD:** brilho no atalho do Mau-Olhado quando a praga passada pode estourar antes da recarga.
- **Teste dos kits:** medir pelo tempo de física (`Engine.get_physics_frames()`); com o xvfb lento, a janela de 1,6 s do básico cobre mais tempo de jogo e infla o número.

## 8. Suposições e perguntas abertas

1. ~~**Nível máximo 50 e teto de atributo 50.**~~ Superada: o Ulisses decidiu nível 99 e atributo 99, com a fase 1 até o 20 (2026-12-02).
2. **Progressão do prólogo.** Na campanha, a greve recebe o jogador no nível 3 e distribui 670 XP por etapas. A entrada isolada no nível 1 distribui 1.100 XP por etapas. A composição dos encontros está na seção 3.
3. **Tecla T.** Aqui T é a 4ª ativa, aberta no nível 10. O GDD v0.1 punha a suprema no T e 8 habilidades equipadas. Atualizado em 2026-12-02: o Ulisses pediu a suprema no nível 20, ligada à árvore montada; ela ganhou a tecla Z (proposta) e vem da vertente.
4. **Graus lineares.** O GDD pedia aprimoramentos com escolha (por exemplo, mais dano ou lentidão). Aqui o grau só melhora números. A escolha pode entrar no grau 3 depois.
5. **Números da Esquiva.** O GDD falava em 2 cargas de 6 s. Aqui são 1 carga de 2,2 s, e 2 cargas no grau 3, porque o combate da demo é rápido.
6. **Linha escolhida na árvore.** No jogo, a linha vem da jornada de classe; o botão na árvore é só para testar.
7. **Redistribuição grátis** de atributos e habilidades só na demo.
8. **Reputação: 250 por degrau** na origem, contra +10 e +20 nas escolhas da greve. A greve precisa subir para a mesma escala.
9. **Origens:** três cosméticos sem arte (retirante, feira, Rosário). Gente do Rosário depende de leitura sensível.
10. **Habilidades das 4 outras classes:** só nomes de classe, linhas, especializações, mestres e marcantes vêm da bíblia; o resto é proposta para revisar.

### 8.1 Perguntas por classe

Levantadas ao montar as árvores (detalhe nos campos `_nota` e na descrição de cada habilidade).

- **Geral.** A tecla R é a mecânica de cada classe (recarga do Atirador, Diapasão do Mago, terço do Acólito). Isso vale para todas? A base vai do 1 ao 9 aqui, e a bíblia fala em 1 a 10. Os nomes que lembram outros jogos e vêm da bíblia ficaram como estão: Bruxo e Arquimago (Mago), Bênção (Acólito). A troca para Agoureiro e Trovoeiro, ou Rastreador e Atalaia (Arqueiro), segue a pergunta da seção 8 da jornada de classes.
- **Espadachim.** Fôlego de 0 a 100 (sobe acertando, cai com a Esquiva). O cavalo do Cavaleiro vem com a classe. Também vale no Arranque de Sela (Espaço), ou ele vira um passo a pé? O bônus de cada Casa no Estandarte Jurado ainda está desigual (Barroso fica abaixo). Ponto Final não executa chefe: nesse limite, o chefe leva o triplo do dano. Têmpera de Campo escala com INT ou com FOR?
- **Mago.** Toda magia gasta Mana, até a Fagulha. O Diapasão (R) devolve Mana. A Lâmina Arcana é híbrida (corte com FOR e AGI, feitiço com INT). "Lampião de Esquina" é o lampião de rua; se puder lembrar o cangaceiro, vira "Candeeiro de Esquina".
- **Arqueiro.** Foco enche parado e esvazia nos disparos fortes. A peixeira do Mateiro usa FOR, e a sugestão de criação tem FOR 2. Vigia da Pedra pede pontos altos marcados no mapa. Chefes resistem a prender, puxar e atordoar.
- **Acólito.** Graça não usa Lume; reza-se com R andando devagar. Toda a classe escala com INT, até os socos do Monge, e FOR fica sem uso. Precisam de leitura sensível: objetos de fé católica usados em combate (sino, turíbulo, escapulário, vela, água benta) e a Chaga aberta no próprio braço do Profano.
- **Atirador.** O kit da demo mudou: veja a seção 5.
