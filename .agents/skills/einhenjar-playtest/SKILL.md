---
name: einhenjar-playtest
description: Validar a demo Einhenhar Saga antes de uma revisão ou distribuição. Usar para rodar o teste da quest, investigar falhas de importação e conferir as exportações Web, Linux e Windows.
---

# Validar a demo

1. Abrir a raiz que contém `project.godot`. Confirmar Godot 4.3 e importar com o comando de `docs/desenvolvimento.md`.
2. Exercitar a cena principal com F5. Para verificar uma mudança de controles, conferir a entrada manual. O teste automático injeta interações e recupera a vida do personagem.
3. Rodar `tools/smoke_test.gd` com renderização e pasta de saída exclusiva. Conferir a etapa final 6 e a escolha do livro-caixa no log. Usar as imagens do cais, combate e chefe para localizar regressões visuais.
4. Em caso de falha, localizar a última etapa registrada e o primeiro erro do Godot. Reproduzir a interação, o diálogo ou a onda que precede a transição. Conferir se o marcador do mapa e o ID do diálogo existem.
5. Para uma entrega, usar os presets em `export_presets.cfg` e os templates 4.3. Conferir se o pacote abre, carrega o porto e lê os diálogos. Informar separadamente a execução da quest, a geração dos pacotes e os testes manuais feitos em cada plataforma.
