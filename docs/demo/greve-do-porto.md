# Demo: Terra da Luz, A Greve do Porto

Primeiro protótipo jogável, em Godot 4.3. Single player, cerca de 15 minutos, personagens em anime compacto. O recorte foi confirmado pelo Ulisses em 1 de dezembro de 2026.

## O que o jogador faz

Porto de Fortaleza à noite. Os jangadeiros, liderados por **Tia Simoa** e **Francisco, o Dragão do Mar**, se recusam a levar pessoas escravizadas até o brigue da Casa Studart. O jogador cria um personagem de uma das seis classes, Espadachim, Mago, Arqueira, Acólito, Atirador ou Capoeirista e percorre a mesma missão.

1. Fala com Tia Simoa no cais.
2. Defende o bloqueio contra três levas que reúnem capangas, fuzileiros de aluguel, fuligem viva e uma máquina da Casa.
3. Entra no Armazém Studart atrás do livro-caixa que prova quem financia o tráfico.
4. Enfrenta **O Cobrador**, o Faminto da Avareza.
5. Decide para onde vai o livro-caixa. A escolha fica salva no mundo do jogador.

Corresponde às missões 2 e 4 da subtrama Terra da Luz na [bíblia de lore](../lore/mundo-e-classes-v0.2.md).

## O que já existe no código

- Criação, figurino e campanha por classe. **Testar do início** abre uma sessão temporária. **Esc → Trocar de personagem** retorna à criação.
- Seis kits jogáveis. O Espadachim usa espada e escudo, o Mago canaliza Lume, a Arqueira dispara flechas, o Acólito cura e repele adversários, o Atirador usa garrucha e recarga ativa e o Capoeirista alterna a ginga com golpes de perto, de mãos livres ou com navalha.
- Seis adversários com avisos de ataque, poses de guarda e tempo de recuperação. Cada leva concluída fica registrada na campanha. A derrota dos quatro guardas libera a mesa do livro-caixa.
- Loot instanciado, réis, lasca de Lume e pólvora fina como itens.
- Estado do mundo serializável e checagem de autoridade, prontos para o coop ([rede.md](../rede.md)).
- Teste automático que joga a questline inteira e tira capturas (`tools/smoke_test.gd`).

Controles, estrutura de pastas e comandos estão no [README da raiz](../../README.md).

## Onde encontrar cada adversário

| Encontro | Composição | O que observar |
| --- | --- | --- |
| Primeira leva do cais | 5 Capangas dos Studart | O braço prepara a peixeirada e o golpe se abre em arco. |
| Segunda leva | 3 Capangas, 2 Atiradores de aluguel e 2 Fuliginosos | O rifle mira de longe. Os Fuliginosos curvados se aproximam em bando e varrem o chão com fuligem azul. |
| Terceira leva | 3 Capangas, 2 Atiradores, 4 Fuliginosos e 1 Autômato de Lume | O brilho da caldeira avisa a descarga em linha. A máquina fica exposta enquanto esfria. |
| Guarda do Armazém Studart | 1 Devedor, 1 Atirador, 1 Fuliginoso e 1 Autômato | O Devedor estende o braço e risca uma faixa violeta curta. Elimine os quatro para examinar a mesa. |
| Livro-caixa | O Cobrador e os Devedores que ele convoca | Observe os selos de Cobrança, as moedas de Juros, a investida de Assinatura e o chamado dos Credores. |

Para percorrer as três levas novamente sem alterar a campanha, escolha **Testar a greve** na criação: a sessão temporária começa direto no cais, no nível 3, com as técnicas da escola já aprendidas. **Testar do início** refaz o prólogo inteiro. Quem retoma uma campanha anterior continua da etapa salva.

## Continuidade

O [guia de integração com os cenários](integracao-elenco-e-cenarios.md) descreve o ponto de partida do prólogo, a ordem da revisão visual e o roteiro de validação desta missão.
