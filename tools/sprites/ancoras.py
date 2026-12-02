#!/usr/bin/env python3
"""Âncoras por quadro das folhas do corpo (camadas de equipamento, como no Ragnarok).

Cada quadro da folha anime compacto (células de 128 x 128, chão em (64, 107), linhas de
direção L, SE, S, SO, O, NO, N, NE) ganha a posição de sete âncoras, em pixels da célula:

    cabeca        topo do crânio, no eixo da cabeça          (chapéus)
    rosto         eixo da cabeça na linha dos olhos          (óculos, monóculo, máscara)
    pescoco       eixo da cabeça onde a nuca entra na gola   (lenço, bentinho, colar)
    mao_direita   centro do punho direito                    (o que vai na mão de golpe)
    mao_esquerda  centro do punho esquerdo                   (terço, o que vai na outra mão)
    costas        meio das costas, entre as omoplatas
    cintura       meio da cintura, na linha do cinto         (polvarinho)

O jogo (scripts/actors/visual_equipamento.gd) lê assets/visuais/ancoras/<folha>.json e põe o
pivô (32, 48) de cada célula 64 x 64 dos itens "ancorada" em cima da âncora do quadro.
Guia completo: docs/arte/equipamentos-camadas.md.

Dois modos:

  marcadores  O Codex desenha <folha>_ancoras.png, com a mesma grade da folha do corpo e um
              pixel de cor por âncora em cada quadro (cabeca #ff00ff, rosto #00ffff,
              pescoco #ffff00, mao_direita #ff0000, mao_esquerda #0000ff, costas #00ff00,
              cintura #ff8000). É o modo certo: o desenhista sabe onde fica o crânio.
  auto        Reserva enquanto não há marcadores: estima as âncoras pelo alfa da folha do
              corpo (topo da silhueta, estreitamento do pescoço, proporções do corpo e a
              cabeça seguida quadro a quadro por comparação com o quadro de repouso).
              As mãos saem das pontas da silhueta na altura dos braços: valem nas folhas
              _livre e _maos; na _equipado a ponta pode ser a arma.

Uso (na pasta que tem project.godot; Python 3 e Pillow):

  python3 tools/sprites/ancoras.py todas
      Gera o JSON de todas as folhas de classe em assets/visuais
      (<classe>_c<n>_r<n>_{livre,equipado,maos}.png). Usa os marcadores de
      tools/sprites/autoria/ancoras/<folha>_ancoras.png quando existem; senão, o modo auto.
  python3 tools/sprites/ancoras.py auto assets/visuais/mago_c0_r0_livre.png [-o saida.json]
  python3 tools/sprites/ancoras.py marcadores marcas.png --corpo assets/visuais/mago_c0_r0_livre.png [-o saida.json]
  python3 tools/sprites/ancoras.py previa assets/visuais/mago_c0_r0_livre.png [--json a.json] -o previa.png
      Desenha as âncoras sobre a folha (cruz de 3 px na cor de cada âncora) para conferir.
  python3 tools/sprites/ancoras.py padrao
      Mostra a mediana das âncoras de repouso por direção e o deslocamento médio de cada
      pose (para a seção "ancoras_padrao" de data/visual_equipamentos.json).
"""

from __future__ import annotations

import argparse
import json
import re
import statistics
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageStat

CELULA = 128
PE = (64, 107)
DIRECOES = ["L", "SE", "S", "SO", "O", "NO", "N", "NE"]
ANCORAS = ["cabeca", "rosto", "pescoco", "mao_direita", "mao_esquerda", "costas", "cintura"]
CORES = {
    "cabeca": (255, 0, 255),
    "rosto": (0, 255, 255),
    "pescoco": (255, 255, 0),
    "mao_direita": (255, 0, 0),
    "mao_esquerda": (0, 0, 255),
    "costas": (0, 255, 0),
    "cintura": (255, 128, 0),
}
# Poses -> (coluna inicial, quadros), as mesmas de scripts/actors/anime_sprite.gd.
POSES = {
    "repouso": (0, 4), "andar": (4, 6), "guarda": (10, 4), "acao": (14, 5),
    "dano": (19, 3), "queda": (22, 4), "sentar": (26, 4),
}
LIMIAR_ALFA = 40
TOLERANCIA_COR = 10

RAIZ = Path(__file__).resolve().parents[2]
PASTA_VISUAIS = RAIZ / "assets" / "visuais"
PASTA_SAIDA = PASTA_VISUAIS / "ancoras"
PASTA_MARCADORES = RAIZ / "tools" / "sprites" / "autoria" / "ancoras"
PADRAO_FOLHA = re.compile(r"^[a-z]+_c\d+_r\d+_(livre|equipado|maos)$")


# --- utilidades ----------------------------------------------------------------------------
def grade(img: Image.Image) -> tuple[int, int]:
    return max(1, img.width // CELULA), max(1, img.height // CELULA)


def celula(img: Image.Image, coluna: int, linha: int) -> Image.Image:
    x, y = coluna * CELULA, linha * CELULA
    return img.crop((x, y, x + CELULA, y + CELULA))


def mascara(cel: Image.Image) -> Image.Image:
    """Alfa binário (255 = corpo) da célula RGBA."""
    return cel.getchannel("A").point(lambda v: 255 if v > LIMIAR_ALFA else 0)


def perfil(masc: Image.Image) -> list[tuple[int, int, int]]:
    """Por linha y: (quantos pixels, x mínimo, x máximo); (0, -1, -1) se vazia."""
    out = []
    for y in range(masc.height):
        faixa = masc.crop((0, y, masc.width, y + 1))
        caixa = faixa.getbbox()
        if caixa is None:
            out.append((0, -1, -1))
        else:
            out.append((faixa.histogram()[255], caixa[0], caixa[2] - 1))
    return out


def mediana_x(masc: Image.Image, y0: int, y1: int) -> int | None:
    """Mediana do x dos pixels do corpo nas linhas y0..y1 (inclusive)."""
    y0, y1 = max(0, y0), min(masc.height - 1, y1)
    if y1 < y0:
        return None
    faixa = masc.crop((0, y0, masc.width, y1 + 1))
    # histograma das colunas: soma de cada coluna
    colunas = [faixa.crop((x, 0, x + 1, faixa.height)).histogram()[255] for x in range(faixa.width)]
    total = sum(colunas)
    if total == 0:
        return None
    meio = total / 2.0
    acc = 0
    for x, n in enumerate(colunas):
        acc += n
        if acc >= meio:
            return x
    return None


def assinatura(cel: Image.Image) -> Image.Image:
    """Imagem para comparar quadros: luminância pré-multiplicada pelo alfa e o alfa."""
    alfa = cel.getchannel("A")
    lum = ImageChops.multiply(cel.convert("RGB").convert("L"), alfa)
    return Image.merge("RGB", (lum, alfa, alfa))


def diferenca(modelo: Image.Image, alvo: Image.Image, x: int, y: int) -> float:
    recorte = alvo.crop((x, y, x + modelo.width, y + modelo.height))
    return sum(ImageStat.Stat(ImageChops.difference(modelo, recorte)).sum)


# --- modo auto -------------------------------------------------------------------------------
def referencia(cel: Image.Image) -> dict | None:
    """Âncoras do quadro de repouso (coluna 0) de uma direção, pela silhueta."""
    masc = mascara(cel)
    caixa = masc.getbbox()
    if caixa is None:
        return None
    prf = perfil(masc)
    topo = caixa[1]
    chao = PE[1]
    altura = max(20, chao - topo)
    # pescoço: a linha mais estreita entre o queixo e os ombros
    y0 = topo + int(altura * 0.20)
    y1 = min(topo + int(altura * 0.42), chao - 1)
    pescoco_y = min(range(y0, y1 + 1), key=lambda y: (prf[y][0] if prf[y][0] > 0 else 999, y))
    cab = pescoco_y - topo
    x_topo = mediana_x(masc, topo, topo + max(2, int(cab * 0.25))) or PE[0]
    x_rosto = mediana_x(masc, topo + int(cab * 0.45), pescoco_y - 2) or x_topo
    x_pescoco = mediana_x(masc, pescoco_y - 1, pescoco_y + 1) or x_rosto
    cintura_y = topo + int(round(altura * 0.62))
    costas_y = pescoco_y + int(round((cintura_y - pescoco_y) * 0.4))
    x_costas = mediana_x(masc, costas_y - 1, costas_y + 1) or x_pescoco
    x_cintura = mediana_x(masc, cintura_y - 1, cintura_y + 1) or x_costas
    # caixa da cabeça (modelo para seguir a cabeça nos outros quadros)
    xs = [prf[y][1] for y in range(topo, pescoco_y + 1) if prf[y][0] > 0]
    xe = [prf[y][2] for y in range(topo, pescoco_y + 1) if prf[y][0] > 0]
    caixa_cabeca = (min(xs) - 2, topo - 2, max(xe) + 3, pescoco_y + 1)
    return {
        "topo": topo,
        "caixa_cabeca": caixa_cabeca,
        "cabeca": (x_topo, topo),
        "rosto": (x_rosto, topo + int(round(cab * 0.66))),
        "pescoco": (x_pescoco, pescoco_y),
        "costas": (x_costas, costas_y),
        "cintura": (x_cintura, cintura_y),
    }


def seguir_cabeca(modelo: Image.Image, origem: tuple[int, int], alvo: Image.Image,
                  palpite: tuple[int, int], largo: bool) -> tuple[int, int]:
    """Deslocamento (dx, dy) da cabeça no quadro `alvo`, procurando o modelo em volta."""
    melhor = None
    candidatos = set()
    # busca fina em volta do palpite (quadro anterior da mesma pose)
    for dy in range(-5, 6):
        for dx in range(-5, 6):
            candidatos.add((palpite[0] + dx, palpite[1] + dy))
    # busca grossa na janela toda (queda e sentar descem muito)
    passo = 4 if largo else 3
    jx = 36 if largo else 18
    jy = (-16, 64) if largo else (-14, 30)
    for dy in range(jy[0], jy[1] + 1, passo):
        for dx in range(-jx, jx + 1, passo):
            candidatos.add((dx, dy))
    for c in candidatos:
        d = diferenca(modelo, alvo, origem[0] + c[0], origem[1] + c[1]) + (abs(c[0]) + abs(c[1])) * 4.0
        if melhor is None or d < melhor[0]:
            melhor = (d, c)
    # refino em volta do melhor da busca grossa
    base = melhor[1]
    for dy in range(-2, 3):
        for dx in range(-2, 3):
            c = (base[0] + dx, base[1] + dy)
            d = diferenca(modelo, alvo, origem[0] + c[0], origem[1] + c[1]) + (abs(c[0]) + abs(c[1])) * 4.0
            if d < melhor[0]:
                melhor = (d, c)
    return melhor[1]


def maos(masc: Image.Image, linha: int, pescoco_y: int, cintura_y: int,
         padrao: dict) -> tuple[tuple[int, int], tuple[int, int]]:
    """Pontas da silhueta na altura dos braços -> (mão direita, mão esquerda)."""
    y0 = max(0, pescoco_y + 6)
    y1 = min(masc.height - 1, cintura_y + 4)
    esq = None   # ponta à esquerda da tela
    dir_ = None  # ponta à direita da tela
    for y in range(y0, y1 + 1):
        faixa = masc.crop((0, y, masc.width, y + 1))
        caixa = faixa.getbbox()
        if caixa is None:
            continue
        if esq is None or caixa[0] < esq[0]:
            esq = (caixa[0], [y])
        elif caixa[0] == esq[0]:
            esq[1].append(y)
        if dir_ is None or caixa[2] - 1 > dir_[0]:
            dir_ = (caixa[2] - 1, [y])
        elif caixa[2] - 1 == dir_[0]:
            dir_[1].append(y)
    if esq is None or dir_ is None:
        return padrao["mao_direita"], padrao["mao_esquerda"]
    p_esq = (esq[0] + 2, int(statistics.median(esq[1])))
    p_dir = (dir_[0] - 2, int(statistics.median(dir_[1])))
    # o lado da mão direita na tela depende da direção (ver docs/arte/equipamentos-camadas.md):
    # de frente (SE, S, SO) a direita fica à esquerda da tela; nas outras, à direita
    if linha in (1, 2, 3):
        return p_esq, p_dir
    return p_dir, p_esq


def auto(img: Image.Image, nome: str = "") -> dict:
    colunas, linhas = grade(img)
    ancoras = {a: [] for a in ANCORAS}
    for linha in range(linhas):
        ref_cel = celula(img, 0, linha)
        ref = referencia(ref_cel)
        if ref is None:
            # direção vazia: usa a anterior (ou o meio da célula)
            for a in ANCORAS:
                ancoras[a].append(list(ancoras[a][-1]) if ancoras[a] else [PE[0], 40] * colunas)
            continue
        cx = ref["caixa_cabeca"]
        modelo = assinatura(ref_cel).crop(cx)
        ref["mao_direita"] = ref["mao_esquerda"] = ref["cintura"]
        fileiras = {a: [] for a in ANCORAS}
        palpite = (0, 0)
        pose_anterior = None
        for col in range(colunas):
            cel = celula(img, col, linha)
            masc = mascara(cel)
            if masc.getbbox() is None:
                dx, dy = 0, 0
            elif col == 0:
                dx, dy = 0, 0
            else:
                pose = next((p for p, (c0, n) in POSES.items() if c0 <= col < c0 + n), "")
                if pose != pose_anterior:
                    palpite = (0, 0)
                largo = pose in ("queda", "sentar")
                dx, dy = seguir_cabeca(modelo, (cx[0], cx[1]), assinatura(cel), palpite, largo)
                palpite = (dx, dy)
                pose_anterior = pose
            pontos = {}
            for a in ("cabeca", "rosto", "pescoco", "costas", "cintura"):
                pontos[a] = (ref[a][0] + dx, ref[a][1] + dy)
            if masc.getbbox() is None:
                pontos["mao_direita"] = pontos["mao_esquerda"] = pontos["cintura"]
            else:
                pontos["mao_direita"], pontos["mao_esquerda"] = maos(
                    masc, linha, pontos["pescoco"][1], pontos["cintura"][1], pontos | {"mao_direita": pontos["cintura"], "mao_esquerda": pontos["cintura"]})
            for a in ANCORAS:
                x = max(-64, min(CELULA + 64, int(pontos[a][0])))
                y = max(-64, min(CELULA + 64, int(pontos[a][1])))
                fileiras[a].extend([x, y])
        for a in ANCORAS:
            ancoras[a].append(fileiras[a])
    return montar_saida(nome, "auto", colunas, linhas, ancoras)


# --- modo marcadores --------------------------------------------------------------------------
def marcadores(img: Image.Image, corpo: Image.Image | None, nome: str = "") -> tuple[dict, dict]:
    colunas, linhas = grade(img)
    reserva = auto(corpo, nome) if corpo is not None else None
    ancoras = {a: [] for a in ANCORAS}
    faltas = {a: 0 for a in ANCORAS}
    rgba = img.convert("RGBA")
    for linha in range(linhas):
        fileiras = {a: [] for a in ANCORAS}
        for col in range(colunas):
            cel = celula(rgba, col, linha)
            achados = {a: [] for a in ANCORAS}
            dados = cel.tobytes()  # RGBA, 4 bytes por pixel
            for i in range(0, len(dados), 4):
                if dados[i + 3] < 128:
                    continue
                r, g, b = dados[i], dados[i + 1], dados[i + 2]
                for a, cor in CORES.items():
                    if abs(r - cor[0]) <= TOLERANCIA_COR and abs(g - cor[1]) <= TOLERANCIA_COR and abs(b - cor[2]) <= TOLERANCIA_COR:
                        n = i // 4
                        achados[a].append((n % CELULA, n // CELULA))
                        break
            for a in ANCORAS:
                pts = achados[a]
                if pts:
                    x = int(round(sum(p[0] for p in pts) / len(pts)))
                    y = int(round(sum(p[1] for p in pts) / len(pts)))
                else:
                    faltas[a] += 1
                    if reserva is not None:
                        fila = reserva["ancoras"][a][linha]
                        x, y = fila[col * 2], fila[col * 2 + 1]
                    elif fileiras[a]:
                        x, y = fileiras[a][-2], fileiras[a][-1]
                    else:
                        x, y = PE[0], 40
                fileiras[a].extend([x, y])
        for a in ANCORAS:
            ancoras[a].append(fileiras[a])
    return montar_saida(nome, "marcadores", colunas, linhas, ancoras), faltas


# --- saída -------------------------------------------------------------------------------------
def montar_saida(nome: str, modo: str, colunas: int, linhas: int, ancoras: dict) -> dict:
    return {
        "_nota": ("Ancoras por quadro da folha do corpo %s.png, geradas por tools/sprites/ancoras.py "
                  "(modo %s). ancoras.<nome>[linha] = [x0, y0, x1, y1, ...]: pixels da celula 128x128, "
                  "um par por coluna; linhas L, SE, S, SO, O, NO, N, NE. Guia: docs/arte/equipamentos-camadas.md."
                  % (nome or "?", modo)),
        "folha": nome,
        "modo": modo,
        "celula": CELULA,
        "colunas": colunas,
        "linhas": linhas,
        "ancoras": ancoras,
    }


def gravar(dados: dict, caminho: Path) -> None:
    """JSON compacto: uma linha por direção de cada âncora (diffs legíveis)."""
    caminho.parent.mkdir(parents=True, exist_ok=True)
    partes = ["{"]
    for k in ("_nota", "folha", "modo", "celula", "colunas", "linhas"):
        partes.append("  %s: %s," % (json.dumps(k), json.dumps(dados[k], ensure_ascii=False)))
    partes.append('  "ancoras": {')
    nomes = list(dados["ancoras"].keys())
    for i, a in enumerate(nomes):
        partes.append("    %s: [" % json.dumps(a))
        filas = dados["ancoras"][a]
        for j, fila in enumerate(filas):
            fim = "," if j < len(filas) - 1 else ""
            partes.append("      " + json.dumps(fila, separators=(",", ":")) + fim)
        partes.append("    ]" + ("," if i < len(nomes) - 1 else ""))
    partes.append("  }")
    partes.append("}")
    caminho.write_text("\n".join(partes) + "\n", encoding="utf-8")


def previa(img: Image.Image, dados: dict, saida: Path) -> None:
    out = Image.new("RGBA", img.size, (58, 58, 68, 255))
    out.alpha_composite(img.convert("RGBA"))
    d = ImageDraw.Draw(out)
    colunas, linhas = dados["colunas"], dados["linhas"]
    for a in ANCORAS:
        cor = CORES[a] + (255,)
        for linha in range(min(linhas, len(dados["ancoras"][a]))):
            fila = dados["ancoras"][a][linha]
            for col in range(colunas):
                x = col * CELULA + fila[col * 2]
                y = linha * CELULA + fila[col * 2 + 1]
                d.line((x - 2, y, x + 2, y), fill=cor)
                d.line((x, y - 2, x, y + 2), fill=cor)
    saida.parent.mkdir(parents=True, exist_ok=True)
    out.save(saida)


def padrao(pasta: Path) -> dict:
    """Mediana das âncoras de repouso por direção e deslocamento médio de cada pose."""
    por_dir = {a: [[] for _ in range(8)] for a in ANCORAS}
    desl = {p: [] for p in POSES}
    for f in sorted(pasta.glob("*.json")):
        d = json.loads(f.read_text(encoding="utf-8"))
        anc = d["ancoras"]
        for a in ANCORAS:
            for linha in range(min(8, len(anc[a]))):
                fila = anc[a][linha]
                por_dir[a][linha].append((fila[0], fila[1]))
        cab = anc["cabeca"]
        for p, (c0, n) in POSES.items():
            for linha in range(min(8, len(cab))):
                fila = cab[linha]
                for col in range(c0, min(c0 + n, d["colunas"])):
                    desl[p].append((fila[col * 2] - fila[0], fila[col * 2 + 1] - fila[1]))
    out = {"ancoras_padrao": {}, "deslocamento_pose": {}}
    for a in ANCORAS:
        out["ancoras_padrao"][a] = [
            [int(statistics.median(x for x, _ in pts)), int(statistics.median(y for _, y in pts))] if pts else [PE[0], 40]
            for pts in por_dir[a]
        ]
    for p, pts in desl.items():
        out["deslocamento_pose"][p] = [0, int(round(statistics.median(y for _, y in pts)))] if pts else [0, 0]
    return out


# --- linha de comando ---------------------------------------------------------------------------
def abrir(caminho: Path) -> Image.Image:
    return Image.open(caminho).convert("RGBA")


def cmd_auto(args) -> int:
    img = abrir(Path(args.folha))
    nome = Path(args.folha).stem
    dados = auto(img, nome)
    saida = Path(args.o) if args.o else PASTA_SAIDA / (nome + ".json")
    gravar(dados, saida)
    print("auto: %s -> %s" % (args.folha, saida))
    return 0


def cmd_marcadores(args) -> int:
    img = abrir(Path(args.marcas))
    nome = Path(args.marcas).stem
    if nome.endswith("_ancoras"):
        nome = nome[: -len("_ancoras")]
    corpo = abrir(Path(args.corpo)) if args.corpo else None
    dados, faltas = marcadores(img, corpo, nome)
    saida = Path(args.o) if args.o else PASTA_SAIDA / (nome + ".json")
    gravar(dados, saida)
    total = dados["colunas"] * dados["linhas"]
    print("marcadores: %s -> %s" % (args.marcas, saida))
    for a, n in faltas.items():
        if n:
            print("  %s: sem marcador em %d de %d quadros (%s)" % (a, n, total, "modo auto" if corpo else "quadro anterior"))
    return 0


def _uma_folha(tarefa: tuple[str, str, str]) -> str:
    folha, marcas, saida = tarefa
    nome = Path(folha).stem
    if not marcas and Path(saida).is_file():
        existentes = json.loads(Path(saida).read_text())
        if existentes.get("modo") == "articulado":
            return "preservadas juntas da pintura %s" % nome
    if marcas:
        dados, faltas = marcadores(abrir(Path(marcas)), abrir(Path(folha)), nome)
        resumo = ", ".join("%s sem %d" % (a, n) for a, n in faltas.items() if n)
        gravar(dados, Path(saida))
        return "marcadores %s%s" % (nome, (" (" + resumo + ")") if resumo else "")
    gravar(auto(abrir(Path(folha)), nome), Path(saida))
    return "auto %s" % nome


def cmd_todas(args) -> int:
    pasta = Path(args.pasta)
    marcas = Path(args.marcadores)
    saida = Path(args.saida)
    tarefas = []
    for f in sorted(pasta.glob("*.png")):
        if not PADRAO_FOLHA.match(f.stem):
            continue
        m = marcas / (f.stem + "_ancoras.png")
        tarefas.append((str(f), str(m) if m.exists() else "", str(saida / (f.stem + ".json"))))
    if not tarefas:
        print("nenhuma folha de classe em %s" % pasta)
        return 1
    if args.processos > 1:
        from multiprocessing import Pool
        with Pool(args.processos) as pool:
            for linha in pool.imap(_uma_folha, tarefas):
                print(linha)
    else:
        for t in tarefas:
            print(_uma_folha(t))
    print("%d folhas -> %s" % (len(tarefas), saida))
    return 0


def cmd_previa(args) -> int:
    folha = Path(args.folha)
    img = abrir(folha)
    if args.json:
        dados = json.loads(Path(args.json).read_text(encoding="utf-8"))
    else:
        j = PASTA_SAIDA / (folha.stem + ".json")
        dados = json.loads(j.read_text(encoding="utf-8")) if j.exists() else auto(img, folha.stem)
    previa(img, dados, Path(args.o))
    print("previa: %s" % args.o)
    return 0


def cmd_padrao(args) -> int:
    print(json.dumps(padrao(Path(args.pasta)), separators=(", ", ": ")))
    return 0


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description="Âncoras por quadro das folhas do corpo (camadas de equipamento).")
    sub = ap.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("auto", help="estima as âncoras pelo alfa da folha do corpo")
    a.add_argument("folha")
    a.add_argument("-o", help="JSON de saída (padrão: assets/visuais/ancoras/<folha>.json)")
    a.set_defaults(func=cmd_auto)
    m = sub.add_parser("marcadores", help="lê o PNG de marcadores do Codex")
    m.add_argument("marcas")
    m.add_argument("--corpo", help="folha do corpo, para completar quadros sem marcador pelo modo auto")
    m.add_argument("-o", help="JSON de saída")
    m.set_defaults(func=cmd_marcadores)
    t = sub.add_parser("todas", help="gera o JSON de todas as folhas de classe")
    t.add_argument("--pasta", default=str(PASTA_VISUAIS))
    t.add_argument("--marcadores", default=str(PASTA_MARCADORES))
    t.add_argument("--saida", default=str(PASTA_SAIDA))
    t.add_argument("--processos", type=int, default=1)
    t.set_defaults(func=cmd_todas)
    p = sub.add_parser("previa", help="desenha as âncoras sobre a folha")
    p.add_argument("folha")
    p.add_argument("--json")
    p.add_argument("-o", required=True)
    p.set_defaults(func=cmd_previa)
    d = sub.add_parser("padrao", help="mediana das âncoras (para data/visual_equipamentos.json)")
    d.add_argument("--pasta", default=str(PASTA_SAIDA))
    d.set_defaults(func=cmd_padrao)
    args = ap.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
