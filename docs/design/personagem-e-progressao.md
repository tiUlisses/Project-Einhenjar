# Personagem e progressão v0.1

> **Status: proposta, já jogável no protótipo.** Decidido antes deste documento (ver `decisoes.md` e a jornada de classes): 5 classes base, 2 linhas por classe no nível 10, 2 especializações por linha no nível 30, o protagonista é um Desperto e o Atirador é a 5ª classe. **Todo o resto aqui é proposta**, e os números são ponto de partida para teste. As suposições estão marcadas com **(S)** e reunidas na seção 8.

## 1. Resumo

- **Criação de personagem:** nome, tratamento (ele ou ela), classe, origem, aparência e atributos iniciais. As cinco classes são jogáveis e cada uma tem a sua campanha. **Testar do início** abre uma sessão temporária (o save não muda) e **Testar a greve** começa direto no porto.
- **Níveis de 1 a 50 (S).** XP vem de inimigos e de etapas de quest. O prólogo leva do nível 1 ao 5.
- **Atributos estilo Ragnarok:** 6 atributos (FOR, AGI, VIT, INT, DES, SOR). Cada nível dá pontos, e subir um atributo alto custa mais. Especializar fica caro, como no Ragnarok.
- **Árvore de habilidades por classe:** base (níveis 1 a 9), 2 linhas (nível 10) e 2 especializações em cada linha (nível 30). Cada nível dá 1 ponto de habilidade. Cada habilidade tem até 3 graus.
- **Poucas habilidades usáveis no começo:** no nível 1 o jogador tem o ataque básico, a mecânica da classe, 1 habilidade ativa e o Espaço. As outras abrem uma por nível.
- **Espaço é a habilidade de posicionamento de todas as classes.** Todo mundo começa com a Esquiva. Cada linha (nível 10) traz uma variante de posicionamento que pode ocupar o Espaço no lugar dela, como o Tiro de Rolamento do Pistoleiro.
- **Barra:** Espaço, Q, E e F desde o nível 1; T abre no nível 10 (S).
- **Telas:** criação (ao começar a demo), ficha com atributos (P) e árvore de habilidades (K). Ficha e guarda-roupa pausam o jogo no single player (no coop o mundo segue). F9 sobe 1 nível, só para teste.

![Criação de personagem](../capturas/20_criacao_personagem.png)

## 2. Criação de personagem

A criação é a tela de título. Cada classe tem a sua campanha: **Começar o prólogo** cria a campanha da classe (ou **Continuar**, se ela já existe), **Testar do início** abre uma sessão temporária que não mexe no save e **Testar a greve** começa direto no cais, no nível 3, com as técnicas da escola aprendidas. As abas são Personagem, Classe, Origem, Cosméticos e Atributos.

1. **Nome e tratamento.** De 2 a 20 letras, com espaço, hífen e apóstrofo. Os sobrenomes das 7 Casas ficam reservados (ver `lore/protagonista-e-origens.md`). Tratamento "ele" (o Desperto) ou "ela" (a Desperta).
2. **Classe.** Espadachim, Mago, Arqueiro, Acólito e Atirador têm sprites, kit de combate com a árvore inteira e o prólogo da própria escola. A aba Classe mostra papel, escola e mestre, arma, recurso, atributos principais, habilidades da base e as linhas com as especializações.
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
- Acumulado: nível 5 com 2.000, nível 10 com 16.500, nível 30 com 449.500, nível 50 com cerca de 2,08 milhões.
- Ao subir: vida cheia, pontos de atributo e 1 ponto de habilidade, e um aviso das habilidades que acabaram de abrir.
- No coop (proposta), cada jogador presente ganha a XP inteira de cada inimigo, sem dividir. A ficha é da pessoa, não do mundo (ver `docs/rede.md`).

**Orçamento do prólogo (proposta).** O prólogo começa no nível 1 e termina no 5. A jornada de classes põe a greve entre os níveis 3 e 5, então a XP da greve fica menor para dar lugar às quests 1 a 4. As levas e a guarda do armazém seguem o elenco do Codex (três levas e uma guarda mista). Detalhes em [prologo.md](prologo.md).

| Fonte | Obrigatório? | XP |
|---|---|---|
| Q1, a última semana de aula: etapas 70, 4 Fuliginosos (15 cada) 60, conclusão 30 | sim | 160 |
| Q2, a Prova de Ofício: Autômato de Lume 120, conclusão 40 | sim | 160 |
| Q3, a noite dos tocados: conclusão 80 | sim | 80 |
| Fuliginosos na fuga da Q3 (3) | não | 45 |
| Q4, o chamado: conclusão 60 | sim | 60 |
| Levas no cais: 11 capangas (30), 4 atiradores de aluguel (35), 6 Fuliginosos (15) e 1 Autômato de Lume (90) | sim | 650 |
| Guarda do armazém: 1 devedor (20), 1 atirador (35), 1 Fuliginoso (15) e 1 Autômato (90) | sim | 160 |
| O Cobrador, o chefe | sim | 400 |
| Etapas da greve: defender 20, falar com o Dragão 150, armazém 40, chefe 100, conclusão 360 | sim | 670 |
| Devedores que o Cobrador invoca (20 cada) | não | varia |
| Devedores (o chefe invoca 3, duas vezes; 20 cada) | não | até 120 |
| Q6, a saída: conclusão 150 | sim | 150 |

O obrigatório antes da greve soma 460: o jogador chega ao nível 2 no beco e ao 3 na escolha do abrigo. A greve obrigatória dá 1.880, e o prólogo fecha em 2.340 (2.385 com a fuga): o nível 5 pede 2.000 e o 6 pede 3.500, então todo mundo termina no 5. Quem usa **Testar a greve** entra no nível 3, com 400, e sai com 2.280.

## 4. Atributos

| Atributo | Efeito no protótipo |
|---|---|
| **FOR** Força | Poder corpo a corpo: FOR + (FOR/10)² + DES/5 + SOR/5 + nível. Poder à distância: +FOR/5. Empurrão corpo a corpo: +1% por ponto. |
| **AGI** Agilidade | Cadência do ataque básico +1,2% por ponto. Movimento +0,2% por ponto. Recarga da Esquiva −0,4% por ponto (até −20%). |
| **VIT** Vitalidade | Vida máxima +1% por ponto. Dano recebido −0,5% por ponto (até −25%, no teto de 50). Cura recebida +1% por ponto. |
| **INT** Inteligência | Poder de Lume e fé (magias, rezas e cartuchos de Lume; a Graça do Acólito não é Lume, mas usa o mesmo poder): INT + (INT/7)² + nível. Recurso da classe +1% por ponto. Recarga das habilidades de Lume −0,3% por ponto (até −15%). |
| **DES** Destreza | Poder à distância: DES + (DES/10)² + FOR/5 + SOR/5 + nível. Velocidade de recarga da arma e de conjuração +0,8% por ponto. Menos dispersão (até −75%). |
| **SOR** Sorte | Crítico +0,3% por ponto. Dano crítico +0,5% por ponto. Faixa das ações perfeitas (a recarga perfeita do Atirador) +1% por ponto. |

- **Poder vira dano assim:** dano × (1 + poder/100). Cada habilidade diz qual poder usa (à distância, corpo a corpo, ou Lume e fé). O Cartucho de Lume do Atirador usa o poder de Lume, então INT tem uso mesmo numa classe de DES.
- **Vida:** (vida base da classe + vida por nível × (nível − 1)) × (1 + VIT/100).
- **Pontos por nível:** 3, mais 1 a cada 5 níveis (3 do 2 ao 4, 4 do 5 ao 9, 5 do 10 ao 14...). Somam 382 até o nível 50.
- **Custo para subir um atributo que está em X:** 2 + (X − 1)/10, arredondado para baixo. Ou seja, 2 até o 10, 3 até o 20, 4 até o 30, até 6 no fim. Levar um atributo de 9 a 50 custa 178 pontos: no nível 50 dá para fechar pouco mais de 2 atributos, perto da proporção do Ragnarok.
- **Teto:** 50 por atributo (S).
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

## 6. Árvores das 5 classes

As árvores documentam a progressão de longo prazo. Os kits jogáveis do cais estão em `data/classe_<id>.json` e no [guia da greve](../demo/greve-do-porto.md). ✔ = já tem código no protótipo. **Espaço** = variante de posicionamento. Os nomes das classes, linhas, especializações, mestres e habilidades marcantes vêm da bíblia e da jornada de classes; **o resto das habilidades é proposta (S)**.

### 6.1 Espadachim

Linha de frente; corpo a corpo. Arma: Espada e escudo leve (broquel). Recurso: **Fôlego**. Atributos principais: FOR, VIT. Sugestão na criação: FOR 9 AGI 5 VIT 8 INT 3 DES 2 SOR 3. Vida 240 (+14 por nível). Escola: Academia de Armas do Império, com Major Olegário Guedes.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Talho (inicial) | básico | 1 | Botão esquerdo: combo de 3 golpes de espada na direção do mouse, o último uma estocada |
| 1 | Fôlego de Cadete (inicial) | mecânica | 1 | O fôlego que a Academia treina no pátio: sobe a cada golpe que acerta e cai a cada Esquiva |
| 1 | Estocada de Cadete (inicial) | ativa | 3 | Um passo largo à frente e uma estocada em linha reta, que acerta todos na linha |
| 2 | Broquel Firme | passiva | 3 | O escudo leve da Academia segura o que vem de frente |
| 3 | Meia-Volta | ativa | 3 | Gira sobre o calcanhar, como no pátio da Academia, com a espada estendida |
| 4 | Broquelada | ativa | 3 | Pancada seca de broquel: atordoa quem está na frente por um instante e faz o alvo atacar só o Espadachim (chefes não ficam atordoados) |
| 6 | Pé Plantado | passiva | 3 | Quem não recua ganha chão: cada segundo de luta sem esquivar aumenta o dano, até um limite |
| 7 | Têmpera de Campo | ativa | 3 | Corre uma lasca de Lume pelo fio da espada, como todo cadete aprende a fazer no fio do colega |
| 8 | Ordem Unida | passiva | 3 | Anos de pátio deixam o corpo firme: empurrões e quedas duram menos |

- **Cavaleiro** (nível 10, Capitão Clementino Uchoa, Fortaleza: picadeiro da Academia e Passeio Público): Carga do Sertão (10, ativa, marcante); Arranque de Sela (11, **Espaço**); Estandarte Jurado (13, passiva); Argolinha (18, ativa); Talho de Montante (24, ativa).
  - Mestre das Armas (nível 30): Dano corpo a corpo; troca de arma em combate. Arsenal Vivo (30, ativa); Troca de Guarda (30, mecânica).
  - General (nível 30): Suporte e controle; espada ou lança. Toque de Corneta (30, ativa); Estandarte Fincado (32, ativa).
- **Errante** (nível 10, Antero Sem-Porteira, Norte: de Sobral à serra da Ibiapaba): Andança (10, **Espaço**, marcante); Sem Bandeira (12, passiva); Corte de Vereda (15, ativa); Fôlego de Estrada (20, passiva); Aparo de Sabre (25, ativa).
  - Duelista (nível 30): Dano em alvo único; sabre e punhal. Ponto Final (30, ativa); Desafio de Honra (32, ativa).
  - Sobrevivente (nível 30): Lutador de luta longa; facão e couro curtido. Teimosia (30, ativa); Osso Duro (31, passiva).

### 6.2 Mago

Distância média e longa; dano em área e controle; frágil. Arma: Cajado ou grimório. Recurso: **Mana**. Atributos principais: INT, DES. Sugestão na criação: FOR 1 AGI 4 VIT 5 INT 9 DES 7 SOR 4. Vida 170 (+9 por nível). Escola: Escola de Ciências Arcanas, ligada ao Gabinete, com Lente Vicência Lacerda.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Fagulha (inicial) | básico | 1 | Botão esquerdo: uma fagulha de Lume voa na direção do mouse |
| 1 | Diapasão (inicial) | mecânica | 1 | R bate o diapasão: o mago para, e a Mana volta depressa enquanto o zumbido corre |
| 1 | Brasa de Caldeira (inicial) | ativa | 3 | Segure a tecla para a brasa de Lume crescer e solte para lançar |
| 2 | Pulmão de Fole | passiva | 3 | O treino de canalizar abre o peito do mago como um fole de forja |
| 3 | Válvula de Escape | ativa | 3 | Solta de uma vez o calor do Lume em volta, como a válvula de uma caldeira |
| 4 | Ouvido de Afinador | passiva | 3 | O Afinador de Lume ensina a ouvir o Lume antes de soltar |
| 5 | Estalo Galvânico | ativa | 3 | Um arco de Lume sai da mão e salta de inimigo em inimigo |
| 6 | Gesto Curto | passiva | 3 | No laboratório da Escola se conjura sem gesto largo, para não quebrar os vidros |
| 8 | Lampião de Esquina | ativa | 3 | Finca no chão um lampião de Lume que clareia a esquina |

- **Erudito** (nível 10, Lente Estêvão Carneiro, Fortaleza: biblioteca da Escola Arcana): Raio de Lume (10, ativa, marcante); Página Virada (11, **Espaço**); Paciência de Copista (15, passiva); Cera de Lacre (20, ativa); Letra Miúda (25, passiva).
  - Arquimago (nível 30): Grandes magias de área, controle e dano bruto; cajado. Trovoada de Oran (30, ativa); Ensaio Combinado (30, mecânica).
  - Bruxo (nível 30): Dano em alvo único, pragas e controle de terreno. Mau-Olhado (30, ativa); Chão de Xique-Xique (32, ativa).
- **Lâmina Arcana** (nível 10, Lente Belmira Sampaio, Fortaleza: sala de esgrima de Lume e fundição da Liga, na rua do Fogo): Lâmina de Lume (10, ativa, marcante); Fio Carregado (10, mecânica); Bote de Cascavel (12, **Espaço**); Têmpera de Fundição (15, passiva); Guarda Acesa (20, ativa).
  - Benzedor de Guerra (nível 30): Cura corpo a corpo; ramo e bastão. Reza Forte (30, ativa); Ramo Verde (31, passiva).
  - Relampejante (nível 30): Dano corpo a corpo veloz; luvas de cobre e Lume. Rasga-Céu (30, ativa); Luvas de Cobre (30, mecânica).

### 6.3 Arqueiro

Distância média e longa; atira melhor parado. Arma: Arco e aljava de couro. Recurso: **Foco**. Atributos principais: DES, AGI. Sugestão na criação: FOR 2 AGI 7 VIT 4 INT 3 DES 9 SOR 5. Vida 190 (+10 por nível). Escola: Pouso da Liga dos Mateiros e Vaqueiros, com Mestre Tibúrcio Nogueira.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Flechada (inicial) | básico | 1 | Botão esquerdo: uma flecha na direção do mouse, de alcance longo |
| 1 | Caça de Espera (inicial) | mecânica | 1 | Caçar de espera é ficar quieto até a caça chegar |
| 1 | Flecha Retesada (inicial) | ativa | 3 | Segure para esticar a corda e solte para disparar: quanto mais tempo esticada, até 1 s, mais forte e mais longe |
| 2 | Corda de Caroá | passiva | 3 | Corda de fibra de caroá, trançada no Pouso |
| 3 | Ponta de Lume | ativa | 3 | Uma ponta com lasca de Lume, das poucas que o Pouso compra |
| 4 | Estrepes de Aroeira | ativa | 3 | Espalha estrepes de aroeira no ponto do mouse |
| 6 | Rastro Fresco | passiva | 3 | Bicho ferido deixa rastro |
| 7 | Chocalho de Isca | ativa | 3 | Joga no ponto do mouse um chocalho de boi que puxa a atenção dos inimigos perto por alguns segundos |
| 8 | Pontaria de Lajedo | passiva | 3 | Do alto do lajedo se aprende a medir a distância |

- **Caçador** (nível 10, Mestre Gervásio Holanda, Sertão Central: Quixadá, sede da Liga): Arapuca (10, ativa, marcante); Pulo de Moita (11, **Espaço**); Mão de Armador (14, passiva); Corda de Arrasto (18, ativa); Caça Encurralada (24, passiva).
  - Sentinela (nível 30): Dano à distância pura; arco longo. Flecha do Último Sol (30, ativa); Vigia da Pedra (32, passiva).
  - Mateiro (nível 30): Corpo a corpo curto com animais; peixeira. Matilha (30, ativa); Cão e Carcará (30, mecânica).
- **Cantador** (nível 10, Vitorina da Rabeca, Litoral Leste: feiras do Vale do Jaguaribe até Aracati): Toada (10, ativa, marcante); Passo Trocado (11, **Espaço**); Arco de Rabeca (13, passiva); Cantiga de Cais (17, ativa); Rabecada (23, ativa).
  - Aboiador (nível 30): Boiadeiro montado; controla animais com o canto. Estouro da Boiada (30, ativa); Sela de Campeio (30, mecânica).
  - Repentista (nível 30): Suporte: fortalece aliados e enfraquece inimigos; viola. Martelo Agalopado (30, ativa); Peleja (32, ativa).

### 6.4 Acólito

Suporte e corpo a corpo curto; cura, proteção e controle. Arma: Terço e bordão. Recurso: **Graça**. Atributos principais: INT, VIT. Sugestão na criação: FOR 1 AGI 5 VIT 8 INT 9 DES 3 SOR 4. Vida 200 (+11 por nível). Escola: Seminário da Província e Mosteiro da Serra, com Padre-mestre Pacífico Teles.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Bordoada (inicial) | básico | 1 | Botão esquerdo: dois golpes de bordão em arco curto na direção do mouse |
| 1 | Terço de Caminho (inicial) | mecânica | 1 | Aperte R para rezar o terço andando devagar, sem atacar |
| 1 | Vela de Novena (inicial) | ativa | 3 | Finca uma vela acesa no chão, no ponto do mouse |
| 2 | Joelho Calejado | passiva | 3 | Anos de novena no chão de pedra do Seminário |
| 3 | Badalada da Matriz | ativa | 3 | Bate o bordão no chão como o badalo do sino da matriz |
| 4 | Escapulário Bento | ativa | 3 | Põe um escapulário bento no aliado mais perto do mouse; sem aliado por perto, no próprio Acólito |
| 5 | Pé de Romeiro | passiva | 3 | Romeiro reza andando léguas |
| 7 | Turíbulo Aceso | ativa | 3 | Balança o turíbulo e solta uma nuvem de incenso à frente |
| 8 | Ronda de Enfermaria | passiva | 3 | O Seminário manda os acólitos à Santa Casa, e lá se aprende a cuidar depressa |

- **Sacerdote** (nível 10, Padre Urbano Matos, Fortaleza: Seminário e Santa Casa de Misericórdia): Bênção (10, ativa, marcante); Ao Pé do Leito (11, **Espaço**); Vigília de Cabeceira (15, ativa); Pão Repartido (20, passiva); Sacristia Aberta (25, ativa).
  - Capelão (nível 30): Cura e exorcismo; cajado e água benta. Exército de Velas (30, ativa); Água da Sé (32, ativa).
  - Profano (nível 30): Brigador corrompido; punhos e correntes. Chaga do Sem-Nome (30, ativa); Sangue Próprio (30, mecânica).
- **Monge** (nível 10, Irmão Jacinto, Serra de Baturité: Mosteiro da Serra): Palma Firme (10, ativa, marcante); Terço de Pau-Ferro (10, mecânica); Atalho da Serra (12, **Espaço**); Jejum de Noviço (15, passiva); Mão de Pilão (20, ativa).
  - Monge de Ferro (nível 30): Tanque; punhos e postura. Voto de Pedra (30, ativa); Postura de Portão (30, mecânica).
  - Asceta (nível 30): Brigador com burst; punhos. Juízo Final (30, ativa); Terço Cheio (31, passiva).

### 6.5 Atirador

Distância curta e média, móvel. Arma: Garrucha e rifle de pederneira. Recurso: **Pólvora**. Atributos principais: DES, AGI. Sugestão na criação: FOR 2 AGI 7 VIT 5 INT 4 DES 9 SOR 3. Vida 210 (+12 por nível). Escola: Escola de Tiro da Guarda Nacional, com Sargento Hipólito Moreira.

| Nv | Habilidade | Tipo | Graus | O que faz |
|---|---|---|---|---|
| 1 | Disparo (inicial) ✔ | básico | 1 | Botão esquerdo: tiro da garrucha na direção do mouse |
| 1 | Recarga Ativa (inicial) ✔ | mecânica | 1 | R recarrega as 6 cargas |
| 1 | Leque de Chumbo (inicial) ✔ | ativa | 3 | Um cartucho de chumbo em cone: vários projéteis curtos que empurram quem está perto |
| 2 | Mão Ligeira ✔ | passiva | 3 | Treino de recarga no campo de tiro das dunas |
| 3 | Cartucho de Lume ✔ | ativa | 3 | Arremessa uma carga de Lume no ponto do mouse |
| 4 | Tiro de Pederneira ✔ | ativa | 3 | Puxa o rifle de pederneira: uma faixa mostra a linha de tiro e, um instante depois, a bala atravessa todos nela |
| 5 | Coronhada ✔ | ativa | 3 | Golpe de coronha em cone curto: joga longe quem está colado e interrompe o golpe que ele preparava (chefes não são interrompidos) |
| 6 | Pólvora Fina ✔ | passiva | 3 | Pólvora peneirada na Escola de Tiro |
| 8 | Olho de Guarda ✔ | passiva | 3 | Quem vigia o cais à noite aprende onde mirar |

- **Pistoleiro** (nível 10, Generosa Bandeira, Fortaleza: becos e telhados da rua do Fogo): Tiro de Rolamento (10, **Espaço**, marcante, ✔); Par de Garruchas (12, passiva); Rajada de Beco (15, ativa); Sangue Frio (20, passiva); Marca da Brigada (25, ativa).
  - Ás do Gatilho (nível 30): Dano alto e mobilidade; pistolas, escopeta e rifle. Duelo ao Sol (30, ativa); Troca de Armas (30, mecânica).
  - Volante (nível 30): Controle e perseguição; rifle e bombas de pólvora. Cerco (30, ativa); Rede de Volante (32, ativa).
- **Bacamarteiro** (nível 10, Capitão Militão Feijó, Cariri: Crato): Estouro de Bacamarte (10, ativa, marcante); Coice (10, **Espaço**); Boca-de-Sino (14, passiva); Pólvora de Festa (20, ativa).
  - Artilheiro (nível 30): Dano em área à distância; canhão portátil de Lume. Salva de São João (30, ativa); Canhão de Lume (30, mecânica).
  - Maquinista (nível 30): Invocador mecânico; engenhocas do Gabinete. Autômato de Guerra (30, ativa); Carcará de Lata (32, ativa).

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

- **Para criar uma habilidade nova:** basta pôr no JSON da classe (id, nome, tipo, nível, `grau_max`, `graus` com `texto` e números). Ela aparece na árvore como "em breve". Quando ganhar código no kit da classe (`scripts/combat/kits/kit_<classe>.gd`, gancho `usar`), marque `"implementada": true`. A arte provisória vem dos campos `"efeito"` e `"icone"`; o que falta desenhar fica em `docs/arte/pedidos/`. Uma passiva pode somar os modificadores que `Personagem.MODIFICADORES` conhece sem código novo.
- **O carregamento confere os dados:** número de graus, pré-requisitos que não existem, sugestão que não soma 24 e ids repetidos. O teste de fumaça falha se houver erro.
- **Ficha e mundo ficam separados.** O `WorldState` guarda o mundo do jogador (quests, escolhas, reputação). O `Personagem` guarda a pessoa. No coop, o visitante leva a própria ficha.

## 8. Suposições e perguntas abertas

1. **Nível máximo 50 e teto de atributo 50.** O 50 vem da bíblia como suposição.
2. **O prólogo começa no nível 1 e termina no 5.** Pela jornada, a greve fica entre os níveis 3 e 5; com o prólogo, a XP das etapas da greve caiu de 1.100 para 670.
3. **Tecla T.** Aqui T é a 4ª ativa, aberta no nível 10. O GDD v0.1 punha a suprema no T e 8 habilidades equipadas. Proposta: a suprema chega com a especialização (nível 30) e ganha uma tecla própria. Serve?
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
