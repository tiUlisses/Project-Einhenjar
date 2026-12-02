---
name: einhenjar-questline
description: Padrão para criar ou revisar questlines de Einhenhar Saga, especialmente as inspiradas em eventos históricos do Brasil (Faminto + culpado humano, Casa, região, etapas, escolhas e consequências no mundo vivo). Usar ao desenhar uma quest nova, uma cadeia de missões ou o roteiro de uma demo.
---

# Padrão de questline

Use junto com a skill `einhenjar-mundo` (canon e regras). Para implementar no Godot, veja `einhenjar-gameplay` em `.agents/skills/` e as skills `godot-quest-system` e `godot-dialogue-system`.

## Princípios

1. **Dois culpados.** Toda tragédia tem um Faminto e a pessoa que cedeu a ele (coronel, lei, lucro). Derrotar só o Faminto não resolve: se a escolha humana não for enfrentada, a tragédia volta noutra forma.
2. **História real como inspiração.** Mantém o nome e o espírito do evento para o jogador reconhecer. Causas, culpados e soluções são da lore. Datas reais servem só de referência: no jogo tudo acontece em 1850.
3. **Quem sofre decide.** O povo afetado tem nome, voz e escolha; o jogador ajuda, não salva sozinho.
4. **Mundo vivo.** Sem campanha central. A quest muda a região: reputação com Casas e facções, preços, NPCs, acesso a lugares.
5. **Escolha com custo.** Pelo menos uma decisão sem resposta certa, com consequência visível depois.
6. **Combate com motivo.** Lutas action (estilo Lost Ark) servem à história: defender, fugir, proteger alguém, enfrentar o Faminto.

## Ficha da questline

Preencha e salve no documento do assunto (em geral `docs/lore/` ou `docs/demo/`), marcada como **proposta**.

```markdown
### <Nome no jogo>

- **Inspiração real:** <evento, anos> (só referência)
- **Região / cidade:** <...>   **Casa:** <Casa, pecado/virtude>
- **Faminto:** <qual, como se manifesta aqui>
- **Culpado humano:** <quem cedeu e por quê>
- **Quem é afetado:** <grupo, com 1 ou 2 NPCs nomeados e o que eles querem>
- **Gancho:** <como o jogador chega: boato, cartaz, NPC, evento no mapa>
- **Nível sugerido / classe em foco:** <faixa> / <opcional>

**Etapas**
1. <objetivo> — <lugar> — <tipo: investigação / diálogo / combate / exploração / escolta>
2. ...
(4 a 7 etapas; uma de investigação noir no começo, chefe ou confronto no fim)

**Escolha central:** <opção A> x <opção B> (x <C>)
**Consequências:** reputação (+/-), mudança no mundo, quem vive/morre/ganha poder, quest que abre depois.
**Recompensas:** XP, réis, item, título, cosmético de mundo (nunca poder pago).
**Ambiente conta a história:** 3 detalhes de cenário (placa, recibo, oração, Lume apagado...).
**Cuidados:** <tema sensível, revisão necessária>
```

## Passo a passo

1. Leia a seção "Questlines inspiradas na história do Brasil" e a da Casa/região em `docs/lore/mundo-e-classes-v0.2.md`. Veja se a questline já existe como proposta.
2. Pesquise o evento real o bastante para respeitar o espírito dele. Anote fontes no documento.
3. Preencha a ficha. Use `key-moments` para os momentos-chave e `character-arc` para o NPC principal.
4. Rode a checagem da `einhenjar-mundo` e, para temas como escravidão, seca, violência de Estado ou fé popular, a skill `sensitivity-check`.
5. Se for virar jogo, traduza as etapas em estados (IDs estáveis) para o sistema de quest e as falas para `data/dialogos.json`, seguindo `einhenjar-gameplay`.
6. Registre a pergunta para o Ulisses em `docs/pendencias.md`. Não vire decisão sem ele.

## Exemplo de referência

A demo "A greve do porto" (`docs/demo/greve-do-porto.md`): Fortaleza, Casa Studart, O Cobrador como Faminto, o livro-caixa como culpado humano, Tia Simoa como liderança, escolha final sobre o livro-caixa.
