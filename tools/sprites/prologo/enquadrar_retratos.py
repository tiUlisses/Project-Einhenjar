"""Gera os retratos da caixa de diálogo a partir dos bustos originais com alfa."""
from pathlib import Path

from PIL import Image, ImageDraw

PASTA = Path(__file__).resolve().parent
DESTINO = PASTA.parents[2] / "assets/interface/prologo"
LADO = 192


def enquadrar(mestre):
    largura, altura = mestre.size
    escala = min(184 / largura, 203 / altura)
    busto = mestre.resize((round(largura * escala), round(altura * escala)), Image.Resampling.LANCZOS)
    placa = Image.new("RGBA", (LADO, LADO), "#25444a")
    placa.alpha_composite(busto, ((LADO - busto.width) // 2, 4))

    pincel = ImageDraw.Draw(placa)
    for margem, cor in ((2, "#392e37"), (4, "#b59367"), (6, "#d0b082")):
        pincel.ellipse((margem, margem, LADO - 1 - margem, LADO - 1 - margem), outline=cor, width=2)
    mascara = Image.new("L", (LADO * 2, LADO * 2))
    ImageDraw.Draw(mascara).ellipse((4, 4, LADO * 2 - 5, LADO * 2 - 5), fill=255)
    placa.putalpha(mascara.resize(placa.size, Image.Resampling.LANCZOS))
    return placa


if __name__ == "__main__":
    DESTINO.mkdir(parents=True, exist_ok=True)
    for arquivo in sorted((PASTA / "retratos").glob("*.png")):
        with Image.open(arquivo) as mestre:
            enquadrar(mestre.convert("RGBA")).save(DESTINO / arquivo.name, optimize=True)
