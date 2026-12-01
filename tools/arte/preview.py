"""Monta uma previa: empilha camadas e mostra as 8 direcoes (parado) + quadros de uma direcao.
Uso: python3 preview.py <dir_animset> <saida.png> corpo=x cabeca=y topo=z ... [dye_corpo=r,g,b]
"""
import sys, os
from PIL import Image

FW, FH = 96, 128
ORDER = ['corpo', 'cabeca', 'costas', 'baixo', 'meio', 'topo', 'mao_esq', 'arma']


def colorize(layer, mask, rgb):
    px, pm = layer.load(), mask.load()
    out = layer.copy(); po = out.load()
    for y in range(layer.size[1]):
        for x in range(layer.size[0]):
            r, g, b, a = px[x, y]
            if a and pm[x, y] > 127:
                l = (0.3 * r + 0.59 * g + 0.11 * b) / 255.0
                k = l * 1.5 + 0.1
                po[x, y] = (min(255, int(rgb[0] * k)), min(255, int(rgb[1] * k)), min(255, int(rgb[2] * k)), a)
    return out


def compose(d, sel, dyes):
    sheet = None
    for slot in ORDER:
        if slot not in sel:
            continue
        p = os.path.join(d, slot, sel[slot] + '.png')
        im = Image.open(p).convert('RGBA')
        if slot in dyes:
            mk = p.replace('.png', '_mask.png')
            if os.path.exists(mk):
                im = colorize(im, Image.open(mk).convert('L'), dyes[slot])
        if sheet is None:
            sheet = Image.new('RGBA', im.size, (0, 0, 0, 0))
        sheet.alpha_composite(im)
    return sheet


def main():
    d, out = sys.argv[1], sys.argv[2]
    sel, dyes = {}, {}
    for a in sys.argv[3:]:
        k, v = a.split('=')
        if k.startswith('dye_'):
            dyes[k[4:]] = tuple(int(x) for x in v.split(','))
        else:
            sel[k] = v
    sheet = compose(d, sel, dyes)
    sc = 2
    W = Image.new('RGBA', (FW * 8 * sc, FH * 2 * sc), (74, 78, 92, 255))
    for i in range(8):
        fr = sheet.crop((0, i * FH, FW, (i + 1) * FH)).resize((FW * sc, FH * sc), Image.NEAREST)
        W.alpha_composite(fr, (i * FW * sc, 0))
        fr = sheet.crop((i * FW, 1 * FH, (i + 1) * FW, 2 * FH)).resize((FW * sc, FH * sc), Image.NEAREST)
        W.alpha_composite(fr, (i * FW * sc, FH * sc))
    W.save(out)


if __name__ == '__main__':
    main()
