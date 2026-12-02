"""Exporta as quatro camadas de cabeça a partir do giro pintado em Fortaleza."""
from pathlib import Path

from PIL import Image, ImageOps

PASTA = Path(__file__).resolve().parent
DESTINO = PASTA.parents[2] / "assets/visuais/equipamentos"
# Frente, diagonal de frente, perfil, diagonal de costas, costas.
COLUNAS = (0, 285, 555, 826, 1102, 1402)
LINHAS = (0, 280, 550, 823, 1122)
VISTAS = (2, 1, 0, 1, 2, 3, 4, 3)
FOLHAS = (
    ("chapeu_de_palha_de_carnauba", (48, 48, 46, 47, 48), (20, 21, 21, 21, 21), (10, 10, 10, 11, 11)),
    ("chapeu_coco_de_capanga", (35, 35, 34, 35, 35), (21, 21, 21, 21, 21), (9, 9, 9, 10, 10)),
    ("quepe_da_guarda_nacional", (33, 34, 35, 34, 32), (20, 20, 19, 20, 20), (10, 10, 10, 10, 10)),
    ("lenco_de_jangadeiro", (32, 32, 35, 35, 32), (14, 15, 23, 23, 23), (10, 10, 14, 14, 15)),
)


def levantar_pontas(im, direcao):
    """Sopra apenas as pontas abaixo da faixa durante o ataque."""
    saida = Image.new("RGBA", im.size)
    # Em perfil, o tecido fica atrás da cabeça. De costas, as pontas abrem.
    for y in range(64):
        deslocamento = max(0, y - 52) // 2
        linha = im.crop((0, y, 64, y + 1))
        altura = y - deslocamento // 2
        if direcao == 6:
            saida.alpha_composite(linha.crop((0, 0, 32, 1)), (-deslocamento, altura))
            saida.alpha_composite(linha.crop((32, 0, 64, 1)), (32 + deslocamento, altura))
        else:
            lado = -1 if direcao in (0, 7) else 1
            saida.alpha_composite(linha, (lado * deslocamento, altura))
    return saida


def exportar(mestre):
    DESTINO.mkdir(exist_ok=True, parents=True)
    for row, (nome, larguras, alturas, abaixo) in enumerate(FOLHAS):
        lenco = nome == "lenco_de_jangadeiro"
        folha = Image.new("RGBA", (512, 128 if lenco else 64))
        for d, vista in enumerate(VISTAS):
            caixa = (COLUNAS[vista], LINHAS[row], COLUNAS[vista + 1], LINHAS[row + 1])
            desenho = mestre.crop(caixa)
            alfa = desenho.getchannel("A").point(lambda a: 255 if a >= 160 else 0)
            desenho.putalpha(alfa)
            desenho = desenho.crop(alfa.getbbox())
            w, h = larguras[vista], alturas[vista]
            desenho = desenho.resize((w, h), Image.Resampling.LANCZOS)
            desenho.putalpha(desenho.getchannel("A").point(lambda a: 255 if a >= 112 else 0))
            centro = 32
            if nome == "quepe_da_guarda_nacional" and vista in (1, 2, 3):
                centro += 2
            if lenco and vista in (2, 3):
                centro -= 2
            celula = Image.new("RGBA", (64, 64))
            celula.alpha_composite(desenho, (centro - w // 2, 48 + abaixo[vista] - h))
            if d in (3, 4, 5):
                celula = ImageOps.mirror(celula)
            folha.alpha_composite(celula, (64 * d, 0))
            if lenco:
                acao = levantar_pontas(celula, d) if vista >= 2 else celula
                folha.alpha_composite(acao, (64 * d, 64))
        folha.save(DESTINO / (nome + ".png"), optimize=True)


if __name__ == "__main__":
    with Image.open(PASTA / "giro-fortaleza.webp") as mestre:
        exportar(mestre.convert("RGBA"))
