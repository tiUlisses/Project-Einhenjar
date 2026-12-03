"""Compila as cinco vistas pintadas de cada civil do prólogo em oito direções.

Da raiz do projeto: python3 tools/sprites/prologo/animar_civis.py
Para conferir um único desenho: acrescente o ID do personagem.
"""
import argparse
import sys
from math import cos, pi
from multiprocessing import Pool
from pathlib import Path
from statistics import median

from PIL import Image, ImageChops, ImageDraw, ImageOps

PASTA = Path(__file__).resolve().parent
sys.path.insert(0, str(PASTA.parent))
from civis.passada import apoiar, caminhar_tronco, corte_da_barra, mangas, perna_de_perfil
from civis_do_cais import CELULA, ESCALA, FRENTE, SOLA, VISTAS, curvar, suavizar_matriz, transicao

# Altura nas células de 128 px e altura relativa da divisão dos membros.
# A escala de cena do Menino também se aplica ao seu próprio atlas.
ELENCO = {
    "hipolito_espadachim": (94, .66), "hipolito_mago": (91, .79),
    "hipolito_arqueiro": (93, .65), "hipolito_acolito": (92, .82),
    "hipolito_capoeirista": (90, .65), "menino_arqueiro": (86, .64),
    "aluno_seminario_acolito": (89, .65),
    "hipolito": (94, .62), "damiana": (89, .62), "querino": (96, .67),
    "venancio": (94, .83), "familiar": (87, .61), "olimpia": (89, .66),
    "diogenes": (92, .65), "inspetor": (94, .64), "menino": (86, .61),
    "higino": (96, .71), "jornaleiro": (87, .63), "moradora": (91, .82),
    "feirante": (90, .71), "povo": (88, .63), "nicolau": (92, .64),
    "henriqueta": (95, .85), "desperto_1": (91, .63), "desperto_2": (92, .80),
    "desperto_3": (88, .63), "aluno_seminario": (88, .78), "aluno_pouso": (88, .66),
}

def pisada(im):
    """Centro do apoio e linha entre as botas em coordenadas da pintura."""
    alpha = im.getchannel("A")
    caixas, divisas = [], []
    for y in range(round(im.height * .90), round(im.height * .98)):
        linha = list(alpha.crop((0, y, im.width, y + 1)).getdata())
        xs = [x for x, a in enumerate(linha) if a >= 100]
        if not xs:
            continue
        caixas.append((xs[0] + xs[-1]) / 2)
        vazios = [(b - a, (a + b) / 2) for a, b in zip(xs, xs[1:]) if b - a > 2]
        if vazios:
            divisas.append(max(vazios)[1])
    centro = median(caixas) if caixas else im.width / 2
    return centro, median(divisas) if divisas else centro


def preparar(nome, vista):
    with Image.open(PASTA / "matrizes" / nome / (vista + ".png")) as fonte:
        fonte = fonte.convert("RGBA")
    altura, junta = ELENCO[nome]
    razao = altura / fonte.height
    largura = round(fonte.width * razao)
    pe, divisa = pisada(fonte)
    x, y = 64 - round(pe * razao), SOLA - altura
    base = Image.new("RGBA", (CELULA * ESCALA, CELULA * ESCALA))
    textura = fonte.resize((largura * ESCALA, altura * ESCALA), Image.Resampling.LANCZOS)
    base.paste(textura, (x * ESCALA, y * ESCALA))
    corte = corte_da_barra(base,y,altura,y+junta*altura)
    tronco = base.copy()
    ImageDraw.Draw(tronco).rectangle((0, round((corte + 3) * ESCALA), base.width, base.height), fill=0)
    mascara = Image.new("L", base.size)
    Draw = ImageDraw.Draw(mascara)
    for linha in range(base.height):
        # Na diagonal o pé mais próximo termina depois da bota de trás.
        desloc = transicao(.92, .97, (linha / ESCALA - y) / altura) * largura * .12
        if vista not in ("SE", "NE"):
            desloc = 0
        elif vista == "NE":
            desloc = -desloc
        Draw.line((0, linha, round((x + divisa * razao + desloc) * ESCALA), linha), fill=255)
    guarda = [base.copy(), base.copy()]
    a = base.getchannel("A")
    guarda[0].putalpha(ImageChops.multiply(a, mascara))
    guarda[1].putalpha(ImageChops.multiply(a, ImageOps.invert(mascara)))
    if vista == "E":
        guarda = perna_de_perfil(base,corte,altura)
    for perna in guarda:
        ImageDraw.Draw(perna).rectangle((0, 0, base.width, round((corte - 4) * ESCALA)), fill=0)
    tronco, bracos = mangas(nome,vista,base,tronco,y,altura)
    return base, tronco, guarda, bracos, y, altura, corte


def desenhar(dados, vista, coluna):
    base, tronco, pernas, bracos, y, altura, corte = dados
    if coluna == 0:
        return suavizar_matriz(base)
    if coluna < 4:
        subir = (0., -.62, -1.05, -.35)[coluna]
        return suavizar_matriz(curvar(base, lambda px, py: (0., subir * (1. - transicao(y + altura*.44, SOLA-7, py)))))
    fase = coluna - 4
    passo = cos(fase * pi / 3)
    lateral, frontal = FRENTE[vista]
    levanta = (0., 0., .9, 3.2, 5., 1.8)
    baixa = (0., -.58, -.94, 0., -.58, -.94)[fase]
    eixo = .35 * passo * frontal
    tela = Image.new("RGBA", base.size)
    membros = [(pernas[0], 1, 0), (pernas[1], -1, 3)]
    if vista in ("E", "SE"):
        membros.reverse()
    for perna, lado, atraso in membros:
        def mover(px, py):
            t = transicao(corte + 1, SOLA - 2, py)
            passo_atual = lado * passo
            alto = levanta[(fase+atraso) % 6]
            dx = lateral * passo_atual * 10.
            dy = frontal * passo_atual * 3.85 - alto
            if vista == "E" and lado == -1:
                dx += 2.
                dy -= 1.5
            joelho = 4 * t * (1 - t) * alto * .67
            return eixo*(1-t) + dx*t + lateral*joelho, baixa*(1-t) + dy*t
        tela.alpha_composite(curvar(perna, mover))
    tela.alpha_composite(caminhar_tronco(tronco,bracos,vista,FRENTE[vista],fase,baixa))
    return apoiar(suavizar_matriz(tela))


def exportar(args):
    nome, saida = args
    atlas = Image.new("RGBA", (CELULA * 10, CELULA * 8))
    for vista in dict.fromkeys(VISTAS):
        dados = preparar(nome, vista)
        for coluna in range(10):
            original = desenhar(dados, vista, coluna)
            for linha, orientacao in enumerate(VISTAS):
                if orientacao != vista:
                    continue
                figura = ImageOps.mirror(original) if linha in (3, 4, 5) else original
                limites = figura.getbbox()
                if not limites or min(limites[:2]) <= 0 or max(limites[2:]) >= CELULA:
                    raise ValueError(f"Figura cortada: {nome} {vista} {coluna} {limites}")
                atlas.paste(figura, (CELULA * coluna, CELULA * linha))
    atlas.save(saida / (nome + ".png"))
    return nome


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("nomes", nargs="*", help="IDs de data/npcs.json")
    ap.add_argument("--saida", type=Path, default=PASTA.parents[2] / "assets/visuais")
    ap.add_argument("--processos", type=int, default=3)
    args = ap.parse_args()
    nomes = args.nomes or list(ELENCO)
    if any(nome not in ELENCO for nome in nomes):
        ap.error("ID desconhecido")
    args.saida.mkdir(parents=True, exist_ok=True)
    with Pool(processes=max(1, args.processos)) as pool:
        for nome in pool.imap_unordered(exportar, [(nome, args.saida) for nome in nomes]):
            print(nome, flush=True)


if __name__ == "__main__":
    main()
