"""Exporta as pinturas direcionais da fauna para o formato de LayeredSprite (Pillow)."""

from pathlib import Path

from PIL import Image, ImageChops, ImageOps

PASTA = Path(__file__).resolve().parent
RAIZ = PASTA.parents[2]
CELULA = (96, 128)
PE = (48, 116)
VISTAS = (0, 1, 2, 1, 0, 3, 4, 3)
ESPELHADAS = {3, 4, 5}
ESCALA = {"cachorro": 0.208, "bode": 0.195, "carcara": 0.244}
# Centro horizontal do tronco nas vistas L, SE, S, NE, N de cada matriz.
EIXO = {
    "cachorro": (160, 443, 714, 982, 1260),
    "bode": (150, 445, 717, 980, 1260),
    "carcara": (150, 413, 703, 987, 1260),
}
# A ponta da asa passa por baixo das garras na batida. A raiz do voo acompanha
# as garras para manter o tronco no mesmo lugar durante a mudança de silhueta.
GARRAS = (
    (266, 271, 273, 271, 280),
    (498, 498, 498, 503, 513),
    (735, 736, 739, 741, 760),
    (1057, 1059, 1058, 1052, 1069),
)


def recortar_fundo(imagem):
    r, g, b = imagem.convert("RGB").split()
    magenta = ImageChops.subtract(ImageChops.darker(r, b), g)
    alfa = magenta.point(lambda v: 0 if v > 27 else 255)
    imagem = imagem.convert("RGBA")
    imagem.putalpha(alfa)
    return imagem


def intervalos(valores):
    sequencias = []
    inicio = None
    for i, visivel in enumerate(valores + [0]):
        if visivel and inicio is None:
            inicio = i
        if not visivel and inicio is not None:
            if i - inicio >= 12:
                sequencias.append((inicio, i))
            inicio = None
    return sequencias


def quadros(imagem):
    _, linhas = imagem.getchannel("A").getprojection()
    faixas = intervalos(linhas)
    if len(faixas) != 4:
        raise ValueError(f"Esperadas quatro poses; detectadas {faixas}")
    secoes = []
    for y0, y1 in faixas:
        colunas, _ = imagem.crop((0, y0, imagem.width, y1)).getchannel("A").getprojection()
        caixas = intervalos(colunas)
        if len(caixas) != 5:
            raise ValueError(f"Esperadas cinco vistas na faixa {y0}–{y1}; detectadas {caixas}")
        secoes.append([(x0, y0, x1, y1) for x0, x1 in caixas])
    return secoes


def sprite_base(folha, especie, caixas, pose, vista):
    cx, cy, dx, dy = caixas[pose][vista]
    parte = folha.crop((cx, cy, dx, dy))
    x0, y0, x1, y1 = parte.getbbox()
    parte = parte.crop((x0, y0, x1, y1))
    x0, y0 = x0 + cx, y0 + cy
    escala = ESCALA[especie]
    mini = parte.resize((round(parte.width * escala), round(parte.height * escala)), Image.Resampling.LANCZOS)
    alpha = mini.getchannel("A").point(lambda a: 255 if a >= 118 else 0)
    mini.putalpha(alpha)
    x = PE[0] + round((x0 - EIXO[especie][vista]) * escala)
    if especie == "carcara":
        y = 92 + round((y0 - GARRAS[pose][vista]) * escala)
    else:
        y = PE[1] + 1 - mini.height
    if not (0 < x and 0 < y and x + mini.width < CELULA[0] and y + mini.height < CELULA[1]):
        raise ValueError((especie, pose, vista, x, y, mini.size))
    quadro = Image.new("RGBA", CELULA)
    quadro.alpha_composite(mini, (x, y))
    return quadro


def repouso(figura, fase):
    if fase == 0:
        return figura
    # O joelho e o apoio não se deslocam. O peito inspira e as orelhas
    # acompanham a inclinação, sem redimensionar a silhueta inteira.
    x0, y0, x1, y1 = figura.getbbox()
    corte = round(y0 + (y1 - y0) * 0.68)
    acima = figura.crop((x0, y0, x1, corte))
    elevacao, inclinacao = ((0, 0), (1, 0), (1, 1), (0, 1))[fase]
    nova = acima.resize((acima.width, acima.height + elevacao), Image.Resampling.NEAREST)
    base = figura.copy()
    base.paste((0, 0, 0, 0), (x0, y0, x1, corte))
    for y in range(nova.height):
        dx = inclinacao if y < nova.height * 0.36 else 0
        base.paste(nova.crop((0, y, nova.width, y + 1)), (x0 + dx, y0 - elevacao + y))
    return base


def contrapor_patas(quadro, vista):
    # De frente e de costas a alternância acontece em profundidade. Copiamos
    # só as patas contralaterais para conservar o lado da orelha e da pelagem.
    x0, y0, x1, y1 = quadro.getbbox()
    altura = y1 - y0
    alto = round(y1 - altura * (0.31 if vista == 2 else 0.27))
    meio = round((x0 + x1) * 0.5)
    outra = quadro.copy()
    faixa = quadro.crop((x0, alto, x1, y1))
    outra.paste((0, 0, 0, 0), (x0, alto, x1, y1))
    outra.paste(ImageOps.mirror(faixa), (2 * meio - x1, alto))
    return outra


def linha(especie, vista, poses):
    repousada, passagem, contato, retorno = poses
    if especie == "carcara":
        alto, plana, baixo, recolhe = poses
        return [plana, alto, plana, baixo, recolhe, plana, alto, recolhe]
    if vista in (2, 4):
        marcha = [passagem, contato, contrapor_patas(passagem, vista), contrapor_patas(contato, vista)]
    else:
        marcha = [passagem, contato, retorno, repousada]
    return [repousada, *marcha, *(repouso(repousada, f) for f in range(1, 4))]


def reduzir_paleta(folha):
    # A paleta e o alfa são comuns aos oito ângulos; pixels invisíveis não
    # consomem tons no median cut e as bordas nunca herdam o fundo da matriz.
    cores = [c[:3] for c in folha.getdata() if c[3]]
    amostra = Image.new("RGB", (len(cores), 1))
    amostra.putdata(cores)
    paleta = amostra.quantize(40, method=Image.Quantize.MEDIANCUT)
    com_cor = folha.convert("RGB").quantize(palette=paleta, dither=Image.Dither.NONE).convert("RGBA")
    com_cor.putalpha(folha.getchannel("A"))
    return com_cor


def exportar(especie):
    matriz = recortar_fundo(Image.open(PASTA / "matrizes" / (especie + ".png")))
    caixas = quadros(matriz)
    folha = Image.new("RGBA", (CELULA[0] * 8, CELULA[1] * 8))
    for direcao, vista in enumerate(VISTAS):
        poses = [sprite_base(matriz, especie, caixas, i, vista) for i in range(4)]
        for coluna, quadro in enumerate(linha(especie, vista, poses)):
            if direcao in ESPELHADAS:
                quadro = ImageOps.mirror(quadro)
            folha.alpha_composite(quadro, (coluna * CELULA[0], direcao * CELULA[1]))
    saida = RAIZ / "assets" / "sprites" / "fauna" / (especie + ".png")
    saida.parent.mkdir(parents=True, exist_ok=True)
    reduzir_paleta(folha).save(saida, optimize=True)


if __name__ == "__main__":
    for nome in ESCALA:
        exportar(nome)
