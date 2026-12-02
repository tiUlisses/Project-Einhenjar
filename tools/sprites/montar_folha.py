"""Monta a folha 8x8 do jogo a partir dos quadros de render_8dir.py.

    python3 tools/sprites/montar_folha.py build/sprites/capanga assets/personagens/capanga.png \
        --cores 24 --contorno

- Reduz cada quadro para 64x96 (o render sai N vezes maior).
- Opcional: --cores N reduz a paleta (visual de pixel art), --contorno desenha
  1 px de contorno escuro, --alfa-corte limpa a transparência parcial.
- Confere se os pés estão perto de (32, 86) e avisa quadros vazios.
Requer Pillow (pip install Pillow).
"""

import argparse
import os
import sys

from PIL import Image

QUADRO_L, QUADRO_A = 64, 96
PES = (32, 86)


def reduzir(img, cores, alfa_corte):
    if img.size != (QUADRO_L, QUADRO_A):
        img = img.resize((QUADRO_L, QUADRO_A), Image.Resampling.LANCZOS)
    r, g, b, a = img.split()
    a = a.point(lambda v: 255 if v >= alfa_corte else 0)
    rgb = Image.merge("RGB", (r, g, b))
    if cores:
        rgb = rgb.quantize(colors=cores, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    out = rgb.convert("RGBA")
    out.putalpha(a)
    return out


def contornar(img, cor=(20, 16, 14, 255)):
    px = img.load()
    w, h = img.size
    novo = img.copy()
    npx = novo.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3]:
                    npx[x, y] = cor
                    break
    return novo


def conferir_pes(img, nome):
    bbox = img.getchannel("A").getbbox()
    if not bbox:
        print(f"AVISO: {nome} está vazio")
        return
    x0, _, x1, y1 = bbox
    cx = (x0 + x1) / 2
    if y1 - 1 > PES[1] + 7 or abs(cx - PES[0]) > 12:
        print(f"AVISO: {nome}: base em y={y1 - 1}, centro x={cx:.0f} (esperado perto de {PES})")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("pasta", help="pasta com d<linha>_q<coluna>.png")
    p.add_argument("destino", help="PNG da folha")
    p.add_argument("--cores", type=int, default=0, help="número de cores da paleta (0 = sem redução)")
    p.add_argument("--contorno", action="store_true", help="contorno escuro de 1 px")
    p.add_argument("--alfa-corte", type=int, default=128, help="alfa mínimo para o pixel ficar opaco")
    a = p.parse_args()

    colunas = 0
    while os.path.exists(os.path.join(a.pasta, f"d0_q{colunas}.png")):
        colunas += 1
    if not colunas:
        sys.exit(f"Nenhum quadro d0_q0.png em {a.pasta}")

    folha = Image.new("RGBA", (QUADRO_L * colunas, QUADRO_A * 8), (0, 0, 0, 0))
    for lin in range(8):
        for col in range(colunas):
            nome = f"d{lin}_q{col}.png"
            img = Image.open(os.path.join(a.pasta, nome)).convert("RGBA")
            img = reduzir(img, a.cores, a.alfa_corte)
            if a.contorno:
                img = contornar(img)
            conferir_pes(img, nome)
            folha.paste(img, (col * QUADRO_L, lin * QUADRO_A))
    os.makedirs(os.path.dirname(os.path.abspath(a.destino)), exist_ok=True)
    folha.save(a.destino)
    print(f"OK: folha {colunas}x8 ({folha.size[0]}x{folha.size[1]}) em {a.destino}")


if __name__ == "__main__":
    main()
