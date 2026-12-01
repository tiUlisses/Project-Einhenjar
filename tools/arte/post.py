"""Pos-processo: reduz o render 2x, endurece a borda, aplica contorno e salva.

Uso: python3 post.py <raw_dir> <out_dir>
"""
import sys, os
from PIL import Image, ImageFilter, ImageChops

SS = 2
OUTLINE = (24, 18, 26)


def downsample(im):
    w, h = im.size
    # premultiplica para nao vazar cor da borda transparente
    r, g, b, a = im.split()
    pm = Image.merge('RGBA', (ImageChops.multiply(r, a), ImageChops.multiply(g, a), ImageChops.multiply(b, a), a))
    sm = pm.resize((w // SS, h // SS), Image.LANCZOS)
    r, g, b, a = sm.split()
    px = sm.load()
    out = Image.new('RGBA', sm.size, (0, 0, 0, 0))
    po = out.load()
    for y in range(sm.size[1]):
        for x in range(sm.size[0]):
            R, G, B, A = px[x, y]
            if A >= 110:
                k = 255.0 / A
                po[x, y] = (min(255, int(R * k)), min(255, int(G * k)), min(255, int(B * k)), 255)
    return out


def outline(im):
    a = im.split()[3]
    grown = a.filter(ImageFilter.MaxFilter(3))
    edge = ImageChops.subtract(grown, a)
    ol = Image.new('RGBA', im.size, OUTLINE + (0,))
    ol.putalpha(edge.point(lambda v: 230 if v > 0 else 0))
    res = ol.copy()
    res.alpha_composite(im)
    return res


def process(src, dst, is_mask=False, alpha_ref=None):
    im = Image.open(src).convert('RGBA')
    if is_mask:
        w, h = im.size
        m = im.convert('L').resize((w // SS, h // SS), Image.BOX).point(lambda v: 255 if v > 127 else 0)
        if alpha_ref is not None:
            m = ImageChops.multiply(m, alpha_ref.split()[3])
        m.save(dst)
        return None
    out = outline(downsample(im))
    out.save(dst)
    return out


def main():
    raw, out = sys.argv[1], sys.argv[2]
    for root, _, files in os.walk(raw):
        for f in sorted(files):
            if not f.endswith('.png') or f.endswith('_mask.png'):
                continue
            rel = os.path.relpath(root, raw)
            os.makedirs(os.path.join(out, rel), exist_ok=True)
            res = process(os.path.join(root, f), os.path.join(out, rel, f))
            mk = os.path.join(root, f.replace('.png', '_mask.png'))
            if os.path.exists(mk):
                process(mk, os.path.join(out, rel, f.replace('.png', '_mask.png')), True, res)
            print('ok', rel, f)


if __name__ == '__main__':
    main()
