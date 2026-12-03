"""Desdobra os oito retratos pintados para a criação, a HUD e as falas do jogador."""
from pathlib import Path

from PIL import Image

FONTES = Path(__file__).resolve().parent / "matrizes" / "retratos_das_classes"
DESTINO = Path(__file__).resolve().parents[4] / "assets" / "visuais"


def exportar():
    for roupa in range(2):
        with Image.open(FONTES / f"traje_{roupa}.webp") as pintura:
            largura, altura = pintura.size
            for linha, classe in enumerate(("arqueiro", "capoeirista")):
                for cabelo in range(2):
                    limites = (cabelo * largura // 2, linha * altura // 2,
                               (cabelo + 1) * largura // 2, (linha + 1) * altura // 2)
                    retrato = pintura.crop(limites).convert("RGBA")
                    retrato = retrato.resize((192, 192), Image.Resampling.LANCZOS)
                    retrato.save(DESTINO / f"{classe}_c{cabelo}_r{roupa}_rosto.png", optimize=True)


if __name__ == "__main__":
    exportar()
