"""Prepara as folhas de combate a partir das pinturas de Fortaleza. Execute com Pillow."""
from math import cos, pi, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageOps

BASE = Path(__file__).resolve().parent
RAIZ = BASE.parents[2]
SAIDA = RAIZ / "assets/visuais"
VISTAS = (0, 1, 2, 1, 0, 3, 4, 3)
# As quatro faixas da matriz de oficina reservam uma fileira completa a cada figura.
FAIXAS = ((0, 273), (279, 530), (550, 826), (840, 1122))
ALTURAS = (82, 64, 86, 64)
DIR_X = (1, 0.7, 0, -0.7, -1, -0.7, 0, 0.7)
PASSO = (0, 0.85, 0.85, 0, -0.85, -0.85)
ACAO = (-0.35, -0.65, 1, 0.7, 0.2)


def limpa_chroma(img):
    rgb = img.convert("RGB")
    r, g, b = rgb.split()
    sat = ImageChops.subtract(ImageChops.darker(r, b), g)
    img = rgb.convert("RGBA")
    img.putalpha(sat.point(lambda v: 0 if v > 28 else 255))
    return img


def largura_vistas(faixa):
    """Localiza as cinco silhuetas completas, preservando as extremidades das asas."""
    colunas, _ = faixa.getchannel("A").getprojection()
    blocos, inicio = [], 0
    for i, visivel in enumerate(colunas + [0]):
        if visivel and (i == 0 or not colunas[i-1]):
            inicio = i
        if not visivel and i and colunas[i-1] and i - inicio > 12:
            blocos.append((inicio, i))
    assert len(blocos) == 5, blocos
    return blocos


def pixelizar(quadro, tamanho):
    mini = quadro.resize(tamanho, Image.Resampling.LANCZOS)
    mini.putalpha(mini.getchannel("A").point(lambda v: 255 if v > 139 else 0))
    return mini


def ler_oficina():
    matriz = limpa_chroma(Image.open(BASE / "matrizes/oficina.png"))
    folhas = []
    for (topo, base), altura in zip(FAIXAS, ALTURAS):
        faixa = matriz.crop((0, topo, matriz.width, base))
        partes = []
        for x, fim in largura_vistas(faixa):
            quadro = faixa.crop((x, 0, fim, faixa.height))
            partes.append(quadro.crop(quadro.getbbox()))
        # Uma única escala por figura. O perfil de asas não encolhe para igualar o frontal.
        fator = min(altura / max(q.height for q in partes), 105 / max(q.width for q in partes))
        originais = [pixelizar(q, tuple(max(1, round(v*fator)) for v in q.size)) for q in partes]
        folhas.append([ImageOps.mirror(originais[v]) if d in (3,4,5) else originais[v]
                       for d, v in enumerate(VISTAS)])
    return folhas


def planos(imagem, esp, direcao, coluna):
    """Anima pernas em oposição, articulação das asas e flexão do poste no próprio apoio."""
    xdirecao = DIR_X[direcao]
    repouso = sin((coluna % 4) * pi / 2)
    andar = PASSO[coluna - 4] if 4 <= coluna < 10 else 0
    golpe = ACAO[coluna - 14] if 14 <= coluna < 19 else 0
    recuo = (0.4, 1, 0.3)[coluna - 19] if 19 <= coluna < 22 else 0
    queda = (0.2, 0.52, 0.83, 1)[coluna - 22] if coluna >= 22 else 0
    w, h = imagem.size
    q = Image.new("RGBA", (128,128))
    base = 108
    if esp == "ave":
        fase = (andar if 4 <= coluna < 10 else repouso) * (1 - queda)
        # Asas se articulam na junção do corpo. As garras ficam com o eixo do tronco.
        for x in range(w):
            ponta = max(0, (abs((x + .5)/w - .5) - .13) / .37)
            parte = imagem.crop((x, 0, x+1, h))
            pt = round(13 * fase * ponta)
            q.alpha_composite(parte, (64-w//2+x+round(4*golpe*xdirecao), base-h+pt+round(4*golpe)))
    else:
        for y in range(h):
            altura = 1 - y/max(1,h-1)
            inclinacao = altura ** 2 * ((2*repouso if esp == "sino" else 0.7*repouso) + 6*golpe - 10*recuo)
            dx = round(inclinacao * (xdirecao if abs(xdirecao) > .1 or esp == "boi" else .7))
            if esp == "boi" and andar:
                # Passo oposto dos dois pares de cascos; frente e costas variam em profundidade.
                pata = max(0, 1-altura/.43)
                for lo, hi, lado in ((0,w//2,-1), (w//2,w,1)):
                    sx = round(8*andar*pata*xdirecao*lado)
                    sy = round((lado*andar-1)*pata*(4 if xdirecao == 0 else 2))
                    q.alpha_composite(imagem.crop((lo,y,hi,y+1)),(64-w//2+lo+dx+sx,base-h+y+sy))
            else:
                q.alpha_composite(imagem.crop((0,y,w,y+1)),(64-w//2+dx,base-h+y))
    if queda:
        # Queda de lado no mesmo apoio de chão; não deixa o corpo rodar para fora da célula.
        q = tombar(q, queda, xdirecao)
    return q


def tombar(q, queda, direcao):
    sil = q.crop(q.getbbox()).rotate(queda * (-72 if direcao < 0 else 72),
                                     Image.Resampling.NEAREST, expand=True)
    q = Image.new("RGBA",(128,128))
    q.alpha_composite(sil, (64-sil.width//2,108-sil.height))
    return q


def companheiro(nome, fonte, d, c):
    """Cão/carcara vêm das pinturas de passo e voo já aprovadas para a fauna."""
    marcha = (1, 2, 3, 4, 1, 3)
    if c < 4 or 10 <= c < 14:
        fr = (0, 5, 6, 7)[c % 4] if nome == "cao_de_caca" else (1, 2, 3, 4)[c % 4]
    elif c < 10:
        fr = marcha[c-4]
    elif c < 19:
        fr = (0,1,3,4,2)[c-14]
    else:
        fr = 0
    recorte = fonte.crop((96*fr,128*d,96*(fr+1),128*(d+1)))
    sil = recorte.crop(recorte.getbbox())
    mag = 1.2 if nome == "cao_de_caca" else 1.10
    sil = pixelizar(sil, (round(sil.width*mag), round(sil.height*mag)))
    golpe = ACAO[c-14] if 14 <= c < 19 else 0
    angulo = (8 if nome == "cao_de_caca" else -23) * golpe * DIR_X[d]
    if 19 <= c < 22:
        angulo = (-6, -12, -3)[c-19] * (DIR_X[d] or .8)
    sil = sil.rotate(angulo, Image.Resampling.NEAREST, expand=True)
    q = Image.new("RGBA",(128,128))
    y = -round(7 * max(0,golpe)) if nome == "cao_de_caca" else round(8 * golpe)
    q.alpha_composite(sil,(64-sil.width//2+round(9*golpe*DIR_X[d]),108-sil.height+y))
    return tombar(q,(0.2,0.52,0.83,1)[c-22],DIR_X[d]) if c >= 22 else q


def gravar(nome, quadros, colunas):
    folha = Image.new("RGBA", (128*colunas,1024))
    for d in range(8):
        for c in range(colunas):
            q = quadros(d,c)
            box = q.getbbox()
            if not box or min(box[:2]) == 0 or max(box[2:]) >= 128:
                raise ValueError((nome,d,c,box))
            folha.alpha_composite(q, (128*c,128*d))
    folha.save(SAIDA / (nome+".png"), optimize=True)


if __name__ == "__main__":
    oficina = ler_oficina()
    for i,(nome,esp) in enumerate((("boi_manada","boi"),("carcara_de_lata","ave"),
                                    ("alvo_treino","poste"),("chocalho_de_isca","sino"))):
        gravar(nome,lambda d,c: planos(oficina[i][d],esp,d,c), 10 if i == 0 else 26)
    for nome, animal in (("cao_de_caca","cachorro"),("carcara_mateiro","carcara")):
        fonte = Image.open(RAIZ / "assets/sprites/fauna" / (animal+".png")).convert("RGBA")
        gravar(nome, lambda d,c: companheiro(nome,fonte,d,c),26)
