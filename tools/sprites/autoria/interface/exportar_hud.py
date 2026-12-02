"""Exporta as duas pranchas da HUD com células de 128 px, sem amostrar a vizinha."""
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


if __name__ == "__main__":
    exportar("escolas-e-bolsa.png", "escolas_e_bolsa.png")
    exportar("vertentes.png", "vertentes.png")
