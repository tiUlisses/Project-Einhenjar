"""Prova as caminhadas dos seis jogadores e monta uma prancha com os pixels do jogo."""
import argparse
import base64
from io import BytesIO
from itertools import combinations, product
import json
from math import dist
from pathlib import Path
from statistics import median
from PIL import Image, ImageChops, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[3]
VISUAIS = RAIZ / "assets/visuais"
DESTINO = RAIZ / "docs/arte/anime-compacto/Caminhada-das-seis-escolas.webp"
ELENCO = (("atirador", "Atiradora"), ("capoeirista", "Capoeirista"),
          ("espadachim", "Espadachim"), ("arqueiro", "Arqueira"),
          ("mago", "Mago"), ("acolito", "Acólito"))
VISTAS = ((2, "Frente"), (6, "Costas"), (0, "Leste"), (4, "Oeste"),
          (1, "Sudeste"), (3, "Sudoeste"), (7, "Nordeste"), (5, "Noroeste"))
CELULA, INICIO, FRAMES, DURACAO = 128, 4, 6, 120
# A Atiradora e o Capoeirista abrem ao menos 26 px entre os centros das solas.
CONTATO_PERFIL_MINIMO = 24


def quadros(atlas, direcao):
    return [atlas.crop((col * CELULA, direcao * CELULA, (col + 1) * CELULA,
                        (direcao + 1) * CELULA)) for col in range(INICIO, INICIO + FRAMES)]


def ponto(ancoras, nome, direcao, indice):
    col = indice + INICIO
    return tuple(ancoras[nome][direcao][2 * col:2 * col + 2])


def centro_da_sola(imagem, ponto):
    # A sola pode acabar em um pixel de antialias. Medimos o centro das duas
    # últimas linhas opacas próximas à junta para não contar barra da roupa ou arma.
    x, y = ponto
    margem = 6
    alfa = imagem.getchannel("A").crop((x - margem, y - margem, x + margem + 1, y + 4))
    pixels = alfa.load()
    tinta = [(col, lin) for lin in range(alfa.height) for col in range(alfa.width) if pixels[col, lin] > 85]
    if not tinta:
        return None
    fundo = max(lin for col, lin in tinta)
    return x - margem + median(col for col, lin in tinta if lin >= fundo - 1)


def validar_contato_perfil(nome, direcao, imagens, solas):
    contatos = []
    for imagem, (direita, esquerda) in zip(imagens, solas):
        if abs(direita[0] - esquerda[0]) < CONTATO_PERFIL_MINIMO:
            continue
        a = centro_da_sola(imagem, direita)
        b = centro_da_sola(imagem, esquerda)
        if a is not None and b is not None:
            contatos.append(abs(a - b))
    if max(contatos, default=0) < CONTATO_PERFIL_MINIMO:
        raise ValueError(f"{nome} / {direcao}: perfil sem um contato com solas pintadas a {CONTATO_PERFIL_MINIMO} px")


def validar_ciclo(nome, direcao, imagens, ancoras):
    if len({im.tobytes() for im in imagens}) != FRAMES:
        raise ValueError(f"{nome} / {direcao}: quadro de caminhada repetido")
    solas = [(ponto(ancoras, "sola_dir", direcao, i), ponto(ancoras, "sola_esq", direcao, i))
             for i in range(FRAMES)]
    dx = [d[0] - e[0] for d, e in solas]
    dy = [d[1] - e[1] for d, e in solas]
    abertura_x = max(dx) - min(dx)
    abertura_y = max(dy) - min(dy)
    if direcao in (2, 6) and abertura_y < max(6, 2 * abertura_x):
        raise ValueError(f"{nome} / {direcao}: solas se abrem lateralmente na vista frontal ou traseira")
    if direcao in (0, 4):
        if abertura_x < 6:
            raise ValueError(f"{nome} / {direcao}: as solas perderam a passada em perfil")
        validar_contato_perfil(nome, direcao, imagens, solas)
    pescocos = [ponto(ancoras, "pescoco", direcao, i) for i in range(FRAMES)]
    # Um balanço que movesse a figura inteira em bloco teria amplitude zero aqui.
    for mao in ("mao_direita", "mao_esquerda"):
        marcas = [ponto(ancoras, mao, direcao, i) for i in range(FRAMES)]
        relativas = [(x - nx, y - ny) for (x, y), (nx, ny) in zip(marcas, pescocos)]
        pares = combinations(range(FRAMES), 2)
        a, b = max(pares, key=lambda par: dist(relativas[par[0]], relativas[par[1]]))
        amplitude = dist(relativas[a], relativas[b])
        if amplitude < 2:
            raise ValueError(f"{nome} / {direcao}: {mao} ficou fixa na gola ({amplitude:.1f} px)")
        for (x, y), im in zip(marcas, imagens):
            recorte = im.getchannel("A").crop((x-4, y-4, x+5, y+5))
            if recorte.getextrema()[1] < 64:
                raise ValueError(f"{nome} / {direcao}: {mao} fora da silhueta em {(x,y)}")
        # A tinta ao redor da palma deve mudar entre as extremidades do arco.
        # Alinhamos a gola antes de colher a amostra para descontar o balanço da cabeça.
        # Nas diagonais a palma distante pode estar totalmente coberta em um
        # extremo. Procuramos a mudança no destino e na origem do mesmo arco.
        mudou = False
        for rx, ry in (relativas[a], relativas[b]):
            amostras = []
            for indice in (a, b):
                nx, ny = pescocos[indice]
                x, y = nx + rx, ny + ry
                rgba = imagens[indice].crop((x-5, y-5, x+6, y+6))
                tinta = Image.new("RGB", rgba.size, "#b9c6b7")
                tinta.paste(rgba, mask=rgba.getchannel("A"))
                amostras.append(tinta)
            diferenca = ImageChops.difference(*amostras).convert("L")
            if sum(diferenca.histogram()[12:]) >= 3:
                mudou = True
                break
        if not mudou:
            raise ValueError(f"{nome} / {direcao}: os pixels de {mao} não acompanham a junta")



def verificar_editavel(classe, banco, cabelo, roupa, atlas):
    arquivo = RAIZ / "tools/sprites/autoria/piskel/projetos" / classe / banco / f"c{cabelo}-r{roupa}" / "SE.piskel"
    projeto = json.loads(arquivo.read_text())["piskel"]
    recomposto = Image.new("RGBA", (atlas.width, CELULA))
    for camada in projeto["layers"]:
        folha = json.loads(camada)["chunks"][0]["base64PNG"].split(",", 1)[1]
        with Image.open(BytesIO(base64.b64decode(folha))) as png:
            recomposto.alpha_composite(png.convert("RGBA"))
    original = atlas.crop((0, CELULA, atlas.width, 2 * CELULA)).convert("RGBA")
    if recomposto.tobytes() != original.tobytes():
        raise ValueError(f"{arquivo.relative_to(RAIZ)}: camadas divergem do atlas do jogo")


def conferir():
    ciclos = 0
    editaveis = 0
    for (classe, _), cabelo, roupa, banco in product(ELENCO, range(2), range(2), ("livre", "equipado")):
        nome = f"{classe}_c{cabelo}_r{roupa}_{banco}"
        ancoras = json.loads((VISUAIS / "ancoras" / (nome + ".json")).read_text())["ancoras"]
        with Image.open(VISUAIS / (nome + ".png")) as atlas:
            verificar_editavel(classe, banco, cabelo, roupa, atlas)
            editaveis += 1
            for direcao, _ in VISTAS:
                validar_ciclo(nome, direcao, quadros(atlas, direcao), ancoras)
                ciclos += 1
    print(f"{ciclos} ciclos, {ciclos * FRAMES} quadros, dois punhos por ciclo e {editaveis} editáveis SE conferidos.")


def fonte(tamanho, familia):
    fontes = {"titulo": ("Georgia.ttf", "DejaVuSerif.ttf"),
              "texto": ("Arial.ttf", "DejaVuSans.ttf"),
              "negrito": ("Arial Bold.ttf", "DejaVuSans-Bold.ttf")}
    mac, portatil = fontes[familia]
    for nome in (Path("/System/Library/Fonts/Supplemental") / mac, portatil):
        try:
            return ImageFont.truetype(str(nome), tamanho)
        except OSError:
            continue
    return ImageFont.load_default(size=tamanho)


def prancha():
    # Um pixel na imagem vale um pixel do atlas. A linha horizontal marca
    # o pivô (64, 107). Vista e passada mudam a projeção dos pés em relação a ele.
    topo, linha, inicio_x, coluna = 152, 113, 135, 136
    papel = Image.new("RGB", (inicio_x + len(ELENCO) * coluna + 20, topo + linha * 8 + 20), "#f6f0e1")
    tela = ImageDraw.Draw(papel)
    tela.rectangle((0, 0, papel.width, 94), fill="#173d3f")
    tela.text((24, 12), "Caminhada das seis escolas", font=fonte(40,"titulo"), fill="#fff1d3")
    tela.text((26, 66), "Seis quadros a 120 ms  ·  Escala original  ·  A linha indica o pivô de cada célula (64, 107)",
              font=fonte(16,"texto"), fill="#e4d6bb")
    for j, (_, nome) in enumerate(ELENCO):
        tela.text((inicio_x + (j+.5)*coluna, topo-20), nome, anchor="ms",
                  font=fonte(18,"negrito"), fill="#203a37")
    for n, (_, nome) in enumerate(VISTAS):
        y = topo + n*linha
        cor = "#dce3d5" if n % 2 == 0 else "#e6e9db"
        tela.rectangle((20, y, papel.width - 20, y+linha-2), fill=cor)
        tela.text((32, y+linha//2), nome, anchor="lm", font=fonte(16,"negrito"), fill="#374d45")
        tela.line((inicio_x+3, y+101, papel.width-29, y+101), fill="#bec8b7")
    imagens = [papel.copy() for _ in range(FRAMES)]
    for j, (classe, _) in enumerate(ELENCO):
        with Image.open(VISUAIS/f"{classe}_c0_r0_livre.png") as atlas:
            for n, (direcao, _) in enumerate(VISTAS):
                pos = (inicio_x + j*coluna + (coluna-CELULA)//2, topo + n*linha+101-107)
                for i, pintura in enumerate(quadros(atlas, direcao)):
                    imagens[i].paste(pintura, pos, pintura.getchannel("A"))
    imagens[0].save(DESTINO, save_all=True, append_images=imagens[1:], lossless=True,
                    duration=DURACAO, loop=0, method=5)
    print(DESTINO.relative_to(RAIZ))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prancha", action="store_true", help="Publica também o WebP comparativo")
    args = parser.parse_args()
    conferir()
    if args.prancha:
        prancha()
