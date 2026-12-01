"""Animais procedurais (low-poly chibi, mesmo visual da KayKit) renderizados em 8 direcoes x 8 quadros.

Quadros: 0 parado, 1-4 andando (ou batendo asas), 5-6 ataque (mordida/bicada), 7 dano.
Uso: python3 render_animals.py -- <saida_raw>
"""
import bpy, math, sys, os
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_sprites as R  # reaproveita camera, luz e constantes


def mat(name, rgb, rough=0.85):
    return R.flat_mat(name, rgb, rough=rough)


class Animal:
    def __init__(self, name):
        self.name = name
        self.root = bpy.data.objects.new(name, None)
        bpy.context.collection.objects.link(self.root)
        self.parts = {}

    def part(self, key, kind, m, loc, scale=(1, 1, 1), rot=(0, 0, 0), pivot=None, parent=None, **kw):
        """Cria peca; 'pivot' vira um empty articulado (para pernas, asas, cabeca)."""
        piv = bpy.data.objects.new(f'{self.name}:{key}:piv', None)
        bpy.context.collection.objects.link(piv)
        piv.parent = self.parts[parent][0] if parent else self.root
        p = Vector(pivot if pivot else loc)
        base = Vector(self.parts[parent][2]) if parent else Vector((0, 0, 0))
        piv.location = p - base
        o = R.prim(kind, m, loc=(0, 0, 0), scale=scale, rot=rot, **kw)
        o.parent = piv
        o.location = Vector(loc) - p
        o.name = f'{self.name}:{key}'
        self.parts[key] = (piv, o, tuple(p))
        return piv

    def add(self, key, kind, m, loc, parent, **kw):
        o = R.prim(kind, m, loc=(0, 0, 0), **kw)
        piv = self.parts[parent][0]
        o.parent = piv
        o.location = Vector(loc) - Vector(self.parts[parent][2])
        o.name = f'{self.name}:{key}:{len(self.parts)}_{id(o) % 1000}'
        self.parts.setdefault('_extra', [])
        return o

    def meshes(self):
        return [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(self.name + ':')]

    def rot(self, key, x=0, y=0, z=0):
        self.parts[key][0].rotation_euler = (math.radians(x), math.radians(y), math.radians(z))


# ------------------------------------------------------------ cachorro caramelo
def make_dog():
    a = Animal('cachorro')
    car = mat('caramelo', (196, 128, 62))
    car2 = mat('caramelo_claro', (232, 186, 120))
    esc = mat('focinho', (40, 28, 26))
    olho = mat('olho', (20, 16, 16), rough=0.3)
    lingua = mat('lingua', (220, 90, 100))
    a.part('corpo', 'sphere', car, (0, 0.05, 0.62), scale=(0.32, 0.55, 0.3), v=20, rings=12)
    a.add('peito', 'sphere', car2, (0, -0.38, 0.6), 'corpo', scale=(0.26, 0.2, 0.24))
    a.part('cabeca', 'sphere', car, (0, -0.62, 1.15), scale=(0.4, 0.36, 0.34), pivot=(0, -0.45, 0.85), v=20, rings=12)
    a.add('focinho', 'sphere', car2, (0, -0.98, 1.03), 'cabeca', scale=(0.19, 0.18, 0.13))
    a.add('nariz', 'cube', esc, (0, -1.14, 1.08), 'cabeca', scale=(0.07, 0.04, 0.05))
    for x in (-0.15, 0.15):
        a.add('olho', 'sphere', olho, (x, -0.93, 1.22), 'cabeca', scale=(0.055, 0.03, 0.065))
        a.add('orelha', 'cone', car, (x * 1.5, -0.6, 1.47), 'cabeca', r1=0.12, r2=0.0, d=0.28, v=4,
              rot=(0, math.radians(15 if x > 0 else -15), 0))
    a.add('lingua', 'cube', lingua, (0.05, -1.05, 0.9), 'cabeca', scale=(0.05, 0.05, 0.03))
    for i, (x, y) in enumerate([(-0.17, -0.38), (0.17, -0.38), (-0.17, 0.45), (0.17, 0.45)]):
        a.part(f'perna{i}', 'cube', car if i > 1 else car2, (x, y, 0.2), scale=(0.08, 0.08, 0.22), pivot=(x, y, 0.42))
    a.part('rabo', 'cone', car, (0, 0.72, 0.95), r1=0.08, r2=0.02, d=0.5, v=6, rot=(math.radians(-35), 0, 0),
           pivot=(0, 0.55, 0.78))

    def pose(col):
        for i in range(4):
            a.rot(f'perna{i}')
        a.rot('cabeca'); a.rot('rabo', 0, 0, 0)
        a.root.location = (0, 0, 0)
        if col == 0:
            a.rot('rabo', 0, 0, 20)
        elif 1 <= col <= 4:
            ph = (col - 1) * math.pi / 2
            s = math.sin(ph) * 32
            a.rot('perna0', s); a.rot('perna3', s); a.rot('perna1', -s); a.rot('perna2', -s)
            a.root.location = (0, 0, abs(math.cos(ph)) * 0.05)
            a.rot('rabo', 0, 0, math.sin(ph) * 30)
        elif col == 5:
            a.rot('cabeca', -18); a.rot('perna0', -20); a.rot('perna1', -20)
            a.root.location = (0, -0.1, 0.08)
        elif col == 6:
            a.rot('cabeca', 14)
            a.root.location = (0, -0.25, 0.02)
        elif col == 7:
            a.rot('cabeca', -25); a.rot('rabo', 30)
            a.root.location = (0, 0.15, 0)
    return a, pose


# ------------------------------------------------------------ carcara
def make_carcara():
    a = Animal('carcara')
    marrom = mat('carcara_marrom', (70, 50, 38))
    creme = mat('carcara_creme', (226, 214, 186))
    preto = mat('carcara_preto', (30, 24, 22))
    face = mat('carcara_face', (226, 96, 48))
    bico = mat('carcara_bico', (150, 170, 190), rough=0.4)
    pe = mat('carcara_pe', (232, 190, 60))
    olho = mat('olho', (20, 16, 16), rough=0.3)
    H = 0.6  # altura de voo base
    a.part('corpo', 'sphere', marrom, (0, 0.05, H + 0.5), scale=(0.3, 0.42, 0.3))
    a.add('peito', 'sphere', creme, (0, -0.16, H + 0.5), 'corpo', scale=(0.24, 0.24, 0.24))
    a.part('cabeca', 'sphere', creme, (0, -0.32, H + 0.95), scale=(0.24, 0.24, 0.24), pivot=(0, -0.2, H + 0.75))
    a.add('bone', 'sphere', preto, (0, -0.3, H + 1.08), 'cabeca', scale=(0.25, 0.25, 0.14))
    a.add('crista', 'cone', preto, (0, -0.12, H + 1.12), 'cabeca', r1=0.1, r2=0.0, d=0.22, v=4, rot=(math.radians(-60), 0, 0))
    a.add('face', 'sphere', face, (0, -0.5, H + 0.96), 'cabeca', scale=(0.12, 0.08, 0.1))
    a.add('bico', 'cone', bico, (0, -0.62, H + 0.92), 'cabeca', r1=0.07, r2=0.01, d=0.2, v=6, rot=(math.radians(-100), 0, 0))
    for x in (-0.13, 0.13):
        a.add('olho', 'sphere', olho, (x, -0.5, H + 1.0), 'cabeca', scale=(0.04, 0.03, 0.04))
    for s, x in (('e', -0.3), ('d', 0.3)):
        a.part(f'asa_{s}', 'cube', marrom, (x * 2.2, 0.1, H + 0.6), scale=(0.42, 0.24, 0.04), pivot=(x, 0.05, H + 0.62))
        a.add(f'ponta_{s}', 'cube', creme, (x * 3.3, 0.18, H + 0.6), f'asa_{s}', scale=(0.12, 0.18, 0.035))
    a.part('cauda', 'cube', preto, (0, 0.55, H + 0.4), scale=(0.14, 0.26, 0.03), rot=(math.radians(-20), 0, 0),
           pivot=(0, 0.35, H + 0.45))
    for x in (-0.1, 0.1):
        a.part(f'pe{x}', 'cube', pe, (x, 0.0, H + 0.12), scale=(0.035, 0.035, 0.16), pivot=(x, 0.0, H + 0.28))

    def pose(col):
        a.rot('asa_e'); a.rot('asa_d'); a.rot('cabeca'); a.rot('cauda')
        a.root.location = (0, 0, 0)
        if col == 0:
            a.rot('asa_e', 0, -10); a.rot('asa_d', 0, 10)
        elif 1 <= col <= 4:
            ph = (col - 1) * math.pi / 2
            f = math.sin(ph) * 45
            a.rot('asa_e', 0, f); a.rot('asa_d', 0, -f)
            a.root.location = (0, 0, -math.sin(ph) * 0.08)
        elif col == 5:
            a.rot('cabeca', 25); a.rot('asa_e', 0, 40); a.rot('asa_d', 0, -40)
            a.root.location = (0, -0.1, -0.2)
        elif col == 6:
            a.rot('cabeca', 45); a.rot('asa_e', 0, -30); a.rot('asa_d', 0, 30)
            a.root.location = (0, -0.3, -0.35)
        elif col == 7:
            a.rot('cabeca', -25); a.rot('asa_e', 0, 60); a.rot('asa_d', 0, -60)
            a.root.location = (0, 0.15, 0.05)
    return a, pose


# ------------------------------------------------------------ bode
def make_bode():
    a = Animal('bode')
    pelo = mat('bode_pelo', (236, 230, 214))
    mancha = mat('bode_mancha', (110, 72, 46))
    chifre = mat('bode_chifre', (150, 130, 100))
    olho = mat('olho', (20, 16, 16), rough=0.3)
    a.part('corpo', 'cube', pelo, (0, 0.05, 0.7), scale=(0.32, 0.55, 0.3))
    a.add('mancha', 'cube', mancha, (0, 0.25, 0.86), 'corpo', scale=(0.33, 0.25, 0.16))
    a.part('cabeca', 'cube', mancha, (0, -0.68, 1.15), scale=(0.24, 0.32, 0.26), pivot=(0, -0.45, 0.95))
    a.add('focinho', 'cube', pelo, (0, -0.98, 1.06), 'cabeca', scale=(0.15, 0.13, 0.13))
    a.add('barba', 'cone', pelo, (0, -0.92, 0.84), 'cabeca', r1=0.07, r2=0.0, d=0.24, v=4, rot=(math.radians(180), 0, 0))
    for x in (-0.12, 0.12):
        a.add('olho', 'sphere', olho, (x * 1.6, -0.86, 1.25), 'cabeca', scale=(0.04, 0.03, 0.05))
        a.add('chifre', 'cone', chifre, (x, -0.55, 1.52), 'cabeca', r1=0.07, r2=0.0, d=0.42, v=6,
              rot=(math.radians(35), math.radians(25 if x > 0 else -25), 0))
        a.add('orelha', 'cube', mancha, (x * 3, -0.6, 1.2), 'cabeca', scale=(0.14, 0.05, 0.05))
    for i, (x, y) in enumerate([(-0.18, -0.38), (0.18, -0.38), (-0.18, 0.45), (0.18, 0.45)]):
        a.part(f'perna{i}', 'cube', pelo, (x, y, 0.22), scale=(0.07, 0.07, 0.25), pivot=(x, y, 0.47))
    a.part('rabo', 'cone', pelo, (0, 0.66, 1.0), r1=0.06, r2=0.0, d=0.2, v=4, rot=(math.radians(-40), 0, 0), pivot=(0, 0.58, 0.9))

    def pose(col):
        for i in range(4):
            a.rot(f'perna{i}')
        a.rot('cabeca')
        a.root.location = (0, 0, 0)
        if 1 <= col <= 4:
            ph = (col - 1) * math.pi / 2
            s = math.sin(ph) * 28
            a.rot('perna0', s); a.rot('perna3', s); a.rot('perna1', -s); a.rot('perna2', -s)
            a.root.location = (0, 0, abs(math.cos(ph)) * 0.04)
        elif col == 5:
            a.rot('cabeca', 35); a.root.location = (0, 0.1, 0.05)
        elif col == 6:
            a.rot('cabeca', -15); a.root.location = (0, -0.3, 0.0)
        elif col == 7:
            a.rot('cabeca', -20); a.root.location = (0, 0.15, 0)
    return a, pose


def polish(a):
    """Cantos arredondados e sombreamento suave, no visual da KayKit."""
    for o in a.meshes():
        bev = o.modifiers.new('bevel', 'BEVEL')
        bev.width = 0.03
        bev.segments = 2
        for p in o.data.polygons:
            p.use_smooth = True


def render_animal(a, pose, out, scale=1.0):
    polish(a)
    from PIL import Image
    s = bpy.context.scene
    for o in bpy.data.objects:
        if o.type == 'MESH':
            o.hide_render = not o.name.startswith(a.name + ':')
            o.is_holdout = False
    a.root.scale = (scale, scale, scale)
    tmp = '/tmp/_aframe.png'
    sheet = Image.new('RGBA', (R.FW * 8 * R.SS, R.FH * 8 * R.SS), (0, 0, 0, 0))
    for d in range(8):
        a.root.rotation_euler = (0, 0, R.yaw_for_dir(d))
        for c in range(8):
            pose(c)
            bpy.context.view_layer.update()
            s.render.filepath = tmp
            bpy.ops.render.render(write_still=True)
            sheet.paste(Image.open(tmp).convert('RGBA'), (c * R.FW * R.SS, d * R.FH * R.SS))
    os.makedirs(out, exist_ok=True)
    sheet.save(os.path.join(out, a.name + '.png'))
    print('DONE', a.name, flush=True)


def main():
    out = sys.argv[sys.argv.index('--') + 1]
    R.reset()
    R.setup_render()
    animals = [(make_dog(), 1.0), (make_carcara(), 0.85), (make_bode(), 1.0)]
    for (a, pose), sc in animals:
        render_animal(a, pose, out, sc)


if __name__ == '__main__':
    main()
