"""Exporta as pranchas da HUD com células de 128 px, sem amostrar a vizinha."""
from pathlib import Path

from PIL import Image


ORIGEM = Path(__file__).resolve().parent / "matrizes"
DESTINO = ORIGEM.parents[4] / "assets/interface"


def exportar(entrada, nome):
    with Image.open(ORIGEM / entrada) as pintura:
        largura, altura = pintura.size
        atlas = Image.new("RGB", (512, 512))
        for linha in range(4):
            for coluna in range(4):
                limites = (round(coluna * largura / 4), round(linha * altura / 4),
                           round((coluna + 1) * largura / 4), round((linha + 1) * altura / 4))
                celula = pintura.crop(limites).resize((128, 128), Image.Resampling.LANCZOS)
                atlas.paste(celula, (coluna * 128, linha * 128))
        atlas.save(DESTINO / nome, optimize=True)


def exportar_gravuras():
    # A base da jangada passa do meio da matriz. Cada coluna tem seu vão de papel.
    recortes = [(0, 0, 627, 692), (627, 0, 1254, 650),
                (0, 692, 627, 1254), (627, 650, 1254, 1254)]
    atlas = Image.new("RGBA", (512, 128))
    with Image.open(ORIGEM / "gravuras_do_cais.png") as pintura:
        for coluna, recorte in enumerate(recortes):
            selo = pintura.crop(recorte).convert("RGBA")
            selo.putalpha(selo.getchannel("A").point(lambda valor: 0 if valor < 8 else valor))
            selo = selo.crop(selo.getbbox())
            selo.thumbnail((124, 124), Image.Resampling.LANCZOS)
            x = coluna * 128 + (128 - selo.width) // 2
            atlas.alpha_composite(selo, (x, (128 - selo.height) // 2))
    atlas.save(DESTINO / "gravuras_do_cais.png", optimize=True)


if __name__ == "__main__":
    exportar("escolas-e-bolsa.png", "escolas_e_bolsa.png")
    exportar("vertentes.png", "vertentes.png")
    exportar_gravuras()
