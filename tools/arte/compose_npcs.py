"""Achata as camadas dos NPCs/inimigos numa folha unica, com tinta e tom de pele.
Mesma formula do shader tingir.gdshader.
Uso: python3 compose_npcs.py <final_dir> <assets/sprites>
"""
import sys, os, json
from PIL import Image

ORDER = ['corpo', 'cabeca', 'costas', 'baixo', 'meio', 'topo', 'mao_esq', 'arma']
PELES = [(1.0, 1.0, 1.0), (0.93, 0.82, 0.72), (0.8, 0.62, 0.5), (0.66, 0.48, 0.36), (0.52, 0.37, 0.28), (0.4, 0.28, 0.22)]

LOOKS = {
    'capanga': dict(tinta={'corpo': '#6b4a2e', 'topo': '#4a2e1a', 'cabeca': '#2a1d16'}, pele=3),
    'capanga_rifle': dict(tinta={'corpo': '#5d5a3c', 'topo': '#6b4423', 'cabeca': '#1e1612'}, pele=2),
    'devedor': dict(tinta={'corpo': '#4a3a6a', 'cabeca': '#6a5a8a', 'costas': '#2a1f3a'}, pele=0),
    'cobrador': dict(tinta={'corpo': '#1a1a1e', 'cabeca': '#d8d2c4'}, pele=0),
    'tia_simoa': dict(tinta={'corpo': '#a8322a', 'cabeca': '#1e1612'}, pele=5),
    'dragao': dict(tinta={'corpo': '#d8d2c4', 'topo': '#c9a75e', 'cabeca': '#1e1612'}, pele=4),
    'joana': dict(tinta={'corpo': '#3f6b3a', 'costas': '#2f4f8a', 'cabeca': '#1e1612'}, pele=4),
    'jangadeiro': dict(tinta={'corpo': '#cfc6b0', 'topo': '#c9a75e', 'cabeca': '#2a1d16'}, pele=3),
}


def hexrgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def tint(layer, mask, cor, pele):
    px, pm = layer.load(), mask.load()
    out = layer.copy()
    po = out.load()
    for y in range(layer.size[1]):
        for x in range(layer.size[0]):
            r, g, b, a = px[x, y]
            if not a:
                continue
            if pm[x, y] > 127:
                if cor is None:
                    continue
                l = (0.3 * r + 0.59 * g + 0.11 * b) / 255.0
                k = l * 1.55 + 0.08
                po[x, y] = (min(255, int(cor[0] * k)), min(255, int(cor[1] * k)), min(255, int(cor[2] * k)), a)
            else:
                po[x, y] = (int(r * pele[0]), int(g * pele[1]), int(b * pele[2]), a)
    return out


def main():
    final, dst = sys.argv[1], sys.argv[2]
    npcs = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'npcs.json')))
    for name, (aset, sel) in npcs.items():
        look = LOOKS.get(name, {})
        pele = PELES[look.get('pele', 0)]
        sheet = None
        for slot in ORDER:
            if slot not in sel:
                continue
            iid = sel[slot] if slot in ('corpo', 'cabeca') else f'{sel[slot]}__{name}'
            p = os.path.join(final, aset, slot, iid + '.png')
            if not os.path.exists(p):  # camada compartilhada com o jogador
                p = os.path.join(final, aset, slot, sel[slot] + '.png')
            im = Image.open(p).convert('RGBA')
            mk = p.replace('.png', '_mask.png')
            if os.path.exists(mk):
                cor = look.get('tinta', {}).get(slot)
                im = tint(im, Image.open(mk).convert('L'), hexrgb(cor) if cor else None, pele)
            if sheet is None:
                sheet = Image.new('RGBA', im.size, (0, 0, 0, 0))
            sheet.alpha_composite(im)
        sheet.save(os.path.join(dst, name + '.png'))
        print('npc', name)


if __name__ == '__main__':
    main()
