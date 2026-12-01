"""Pipeline Blender -> folhas de sprite em camadas (estilo RO) para a demo.

Monta TODOS os modelos CC0 da KayKit num unico esqueleto, cria acessorios
procedurais (chapeus, armas, lenco) e renderiza cada camada em 8 direcoes x
8 quadros, com as camadas da base usadas como "holdout" para que o que fica
atras do corpo seja recortado. Assim as camadas podem ser empilhadas em ordem
fixa na engine, como no Ragnarok.

Uso:  python3 render_sprites.py -- <saida> <job.json>
"""
import bpy, math, sys, json, os
from mathutils import Vector, Matrix, Euler

# Pacotes CC0 da KayKit (Kay Lousberg), baixados a parte (ver docs/arte-pipeline.md):
#   git clone --depth 1 https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0
#   git clone --depth 1 https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0
VENDOR = os.environ.get('KAYKIT_DIR', os.path.expanduser('~/kaykit'))
KK = os.path.join(VENDOR, 'KayKit-Character-Pack-Adventures-1.0/addons/kaykit_character_pack_adventures/Characters/gltf/')
SK = os.path.join(VENDOR, 'KayKit-Character-Pack-Skeletons-1.0/addons/kaykit_character_pack_skeletons/Characters/gltf/')

FW, FH = 96, 128          # quadro final
FOOT = (48, 116)          # pes no quadro final
SS = 2                    # supersampling do render
PX_PER_UNIT = 34.0        # escala: ~80 px de altura para o boneco

ANIMS = {
    # set: (acao de ataque, quadro A, quadro B)
    'pistola': ('1H_Ranged_Shoot', 0.25, 0.45),
    'corte': ('1H_Melee_Attack_Chop', 0.35, 0.55),
    'rifle': ('2H_Ranged_Shoot', 0.25, 0.45),
    'magia': ('Spellcast_Shoot', 0.35, 0.6),
    'soco': ('Unarmed_Melee_Attack_Punch_A', 0.3, 0.5),
}
IDLE = {'pistola': 'Idle', 'corte': 'Idle', 'rifle': '2H_Melee_Idle', 'magia': 'Idle', 'soco': 'Unarmed_Idle'}


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def import_glb(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return [o for o in bpy.data.objects if o not in before]


PARTS = {}   # id -> [objetos]
RIG = None


def build_scene():
    global RIG
    reset()
    chars = [('knight', KK + 'Knight.glb'), ('mage', KK + 'Mage.glb'), ('rogue', KK + 'Rogue.glb'),
             ('barbarian', KK + 'Barbarian.glb'), ('rogue_hood', KK + 'Rogue_Hooded.glb'),
             ('skel', SK + 'Skeleton_Minion.glb'), ('skelmage', SK + 'Skeleton_Mage.glb')]
    for key, path in chars:
        objs = import_glb(path)
        rig = [o for o in objs if o.type == 'ARMATURE'][0]
        if RIG is None:
            RIG = rig
            RIG.name = 'MASTER_RIG'
        for o in objs:
            if o.type != 'MESH':
                continue
            if o.name.startswith('Icosphere'):
                bpy.data.objects.remove(o)
                continue
            base = o.name.split('.')[0]
            o.name = f'{key}:{base}'
            if rig is not RIG:
                mw = o.matrix_world.copy()
                pt, pbn = o.parent_type, o.parent_bone
                o.parent = RIG
                o.parent_type = pt
                if pt == 'BONE':
                    o.parent_bone = pbn
                o.matrix_world = mw
                for m in o.modifiers:
                    if m.type == 'ARMATURE':
                        m.object = RIG
            o.hide_render = True
        if rig is not RIG:
            # acoes dos outros pacotes sao iguais; remove o rig extra
            bpy.data.objects.remove(rig)
    RIG.rotation_mode = 'XYZ'
    RIG.animation_data_create()
    RIG.data.pose_position = 'REST'
    bpy.context.view_layer.update()
    build_props()
    RIG.data.pose_position = 'POSE'


def O(n):
    return bpy.data.objects[n]


# ------------------------------------------------------------- materiais
def flat_mat(name, rgb, rough=0.8, metal=0.0, emit=0.0):
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*[c / 255 for c in rgb], 1)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    if emit:
        b.inputs['Emission Color'].default_value = (*[c / 255 for c in rgb], 1)
        b.inputs['Emission Strength'].default_value = emit
    m['dye'] = 1
    return m


def finish(obj, mat, smooth=False):
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.use_smooth = smooth
    bpy.context.collection.objects.link(obj) if obj.name not in bpy.context.collection.objects else None
    obj.hide_render = True
    return obj


def join(objs, name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.name = name
    return o


def prim(kind, mat, loc=(0, 0, 0), scale=(1, 1, 1), rot=(0, 0, 0), **kw):
    if kind == 'cyl':
        bpy.ops.mesh.primitive_cylinder_add(vertices=kw.get('v', 16), location=loc, rotation=rot)
    elif kind == 'cone':
        bpy.ops.mesh.primitive_cone_add(vertices=kw.get('v', 16), radius1=kw.get('r1', 1), radius2=kw.get('r2', 0),
                                        depth=kw.get('d', 1), location=loc, rotation=rot)
    elif kind == 'torus':
        bpy.ops.mesh.primitive_torus_add(major_radius=kw.get('R', 1), minor_radius=kw.get('r', 0.2),
                                         major_segments=kw.get('ms', 20), minor_segments=kw.get('ns', 8),
                                         location=loc, rotation=rot)
    elif kind == 'sphere':
        bpy.ops.mesh.primitive_uv_sphere_add(segments=kw.get('v', 16), ring_count=kw.get('rings', 8), location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cube_add(location=loc, rotation=rot)
    o = bpy.context.active_object
    o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.data.materials.append(mat)
    return o


def attach_head(o, name):
    mw = o.matrix_world.copy()
    o.parent = RIG
    o.parent_type = 'BONE'
    o.parent_bone = 'head'
    o.matrix_world = mw
    o.name = name
    o.hide_render = True
    return o


def attach_like(o, ref, name):
    """Acopla o objeto ao mesmo osso/transform da arma de referencia (coordenadas locais da arma)."""
    r = O(ref)
    o.parent = RIG
    o.parent_type = 'BONE'
    o.parent_bone = r.parent_bone
    o.matrix_parent_inverse = r.matrix_parent_inverse.copy()
    o.matrix_basis = r.matrix_basis.copy()
    o.name = name
    o.hide_render = True
    return o


def build_props():
    # cabeca da KayKit: centro ~ (0, -0.02, 1.77), raio ~0.54, topo z=2.32
    HZ = 2.18
    couro = flat_mat('couro', (120, 74, 40))
    couro_esc = flat_mat('couro_esc', (78, 46, 24))
    palha = flat_mat('palha', (214, 182, 112))
    preto = flat_mat('preto', (28, 26, 30), rough=0.5)
    fita = flat_mat('fita', (150, 30, 32))
    pano = flat_mat('pano', (232, 200, 90))
    pano2 = flat_mat('pano2', (190, 60, 40))
    lenco = flat_mat('lenco', (170, 30, 34))
    metal = flat_mat('metal', (150, 150, 158), rough=0.35, metal=0.8)
    madeira = flat_mat('madeira', (110, 70, 40))
    vidro = flat_mat('vidro', (40, 40, 48), rough=0.2)
    estrela = flat_mat('estrela', (220, 180, 70), rough=0.4, metal=0.6)
    flor = flat_mat('flor', (226, 80, 110))
    folha = flat_mat('folha', (60, 130, 60))

    # chapeu de couro de vaqueiro: copa baixa + aba em meia-lua virada pra cima na frente
    copa = prim('cyl', couro, loc=(0, -0.02, HZ + 0.12), scale=(0.5, 0.5, 0.2), v=20)
    aba = prim('cyl', couro_esc, loc=(0, -0.02, HZ - 0.03), scale=(0.82, 0.82, 0.03), v=24)
    frente = prim('cyl', couro_esc, loc=(0, -0.4, HZ + 0.14), scale=(0.5, 0.5, 0.025), rot=(math.radians(62), 0, 0), v=24)
    star = prim('cyl', estrela, loc=(0, -0.44, HZ + 0.19), scale=(0.11, 0.11, 0.03), rot=(math.radians(62), 0, 0), v=5)
    attach_head(join([copa, aba, frente, star], 'tmp'), 'prop:chapeu_couro')

    # chapeu de palha largo
    c = prim('cone', palha, loc=(0, -0.02, HZ + 0.2), r1=0.5, r2=0.25, d=0.36, v=20)
    a = prim('cyl', palha, loc=(0, -0.02, HZ), scale=(1.0, 1.0, 0.025), v=28)
    f = prim('cyl', fita, loc=(0, -0.02, HZ + 0.06), scale=(0.47, 0.47, 0.06), v=20)
    attach_head(join([c, a, f], 'tmp'), 'prop:chapeu_palha')

    # cartola
    c = prim('cyl', preto, loc=(0, -0.02, HZ + 0.4), scale=(0.42, 0.42, 0.42), v=20)
    a = prim('cyl', preto, loc=(0, -0.02, HZ), scale=(0.66, 0.66, 0.03), v=24)
    f = prim('cyl', fita, loc=(0, -0.02, HZ + 0.1), scale=(0.43, 0.43, 0.07), v=20)
    attach_head(join([c, a, f], 'tmp'), 'prop:cartola')

    # turbante
    parts = []
    for i, (z, R) in enumerate([(HZ - 0.05, 0.5), (HZ + 0.07, 0.47), (HZ + 0.19, 0.4), (HZ + 0.29, 0.3)]):
        parts.append(prim('torus', pano if i % 2 == 0 else pano2, loc=(0, -0.02, z), R=R, r=0.12))
    parts.append(prim('sphere', pano, loc=(0, -0.02, HZ + 0.2), scale=(0.38, 0.38, 0.22)))
    attach_head(join(parts, 'tmp'), 'prop:turbante')

    # flor no cabelo (encaixe de cima, pequeno)
    p = [prim('sphere', flor, loc=(0.38 + 0.1 * math.cos(t), -0.2, HZ - 0.05 + 0.1 * math.sin(t)), scale=(0.09, 0.05, 0.09))
         for t in [i * 2 * math.pi / 5 for i in range(5)]]
    p.append(prim('sphere', pano, loc=(0.38, -0.24, HZ - 0.05), scale=(0.06, 0.05, 0.06)))
    p.append(prim('sphere', folha, loc=(0.5, -0.12, HZ - 0.18), scale=(0.12, 0.04, 0.06)))
    attach_head(join(p, 'tmp'), 'prop:flor')

    # oculos redondos (meio)
    p = [prim('torus', metal, loc=(x, -0.56, 1.78), rot=(math.radians(90), 0, 0), R=0.13, r=0.025) for x in (-0.18, 0.18)]
    p += [prim('cyl', vidro, loc=(x, -0.555, 1.78), rot=(math.radians(90), 0, 0), scale=(0.12, 0.12, 0.01)) for x in (-0.18, 0.18)]
    p.append(prim('cube', metal, loc=(0, -0.57, 1.8), scale=(0.06, 0.015, 0.015)))
    attach_head(join(p, 'tmp'), 'prop:oculos')

    # bigode (baixo)
    p = [prim('sphere', preto, loc=(x, -0.54, 1.52), scale=(0.15, 0.06, 0.05), rot=(0, math.radians(r), 0))
         for x, r in ((-0.11, -18), (0.11, 18))]
    attach_head(join(p, 'tmp'), 'prop:bigode')

    # lenco no pescoco (baixo): anel + ponta triangular na frente
    r = prim('torus', lenco, loc=(0, -0.02, 1.24), R=0.36, r=0.09)
    t = prim('cone', lenco, loc=(0, -0.36, 1.13), rot=(math.radians(180), 0, 0), r1=0.2, r2=0.0, d=0.28, v=3)
    attach_head(join([r, t], 'tmp'), 'prop:lenco')

    # ---- armas (coordenadas locais da espada: cabo na origem, lamina ao longo de +Z)
    p = [prim('cyl', metal, loc=(0, 0, 0.5), scale=(0.07, 0.07, 0.34), v=10),       # cano
         prim('cyl', metal, loc=(0, 0, 0.16), scale=(0.13, 0.13, 0.1), v=8),        # tambor
         prim('cube', madeira, loc=(0, 0.08, -0.08), scale=(0.07, 0.1, 0.2), rot=(math.radians(-25), 0, 0)),  # coronha
         prim('cube', metal, loc=(0, 0.12, 0.1), scale=(0.02, 0.06, 0.04))]
    attach_like(join(p, 'tmp'), 'knight:1H_Sword', 'prop:garrucha')

    p = [prim('cube', metal, loc=(0, 0, 0.55), scale=(0.04, 0.02, 0.5)),
         prim('cube', madeira, loc=(0, 0, -0.05), scale=(0.05, 0.05, 0.14)),
         prim('cube', estrela, loc=(0, 0, 0.06), scale=(0.07, 0.06, 0.02))]
    attach_like(join(p, 'tmp'), 'knight:1H_Sword', 'prop:peixeira')

    p = [prim('cyl', metal, loc=(0, 0, 0.75), scale=(0.05, 0.05, 0.7), v=10),
         prim('cube', madeira, loc=(0, 0.02, 0.25), scale=(0.08, 0.08, 0.4)),
         prim('cube', madeira, loc=(0, 0.1, -0.3), scale=(0.07, 0.14, 0.22), rot=(math.radians(-15), 0, 0))]
    attach_like(join(p, 'tmp'), 'knight:1H_Sword', 'prop:rifle')

    p = [prim('cyl', madeira, loc=(0, 0, 0.5), scale=(0.05, 0.05, 1.0), v=8),
         prim('cube', madeira, loc=(0, 0, 1.55), scale=(0.18, 0.03, 0.3))]
    attach_like(join(p, 'tmp'), 'knight:1H_Sword', 'prop:remo')


# ------------------------------------------------------------- partes
def P(*names):
    return list(names)


LAYERS = {
    'corpo': {
        'cavaleiro': P('knight:Knight_Body', 'knight:Knight_ArmLeft', 'knight:Knight_ArmRight', 'knight:Knight_LegLeft', 'knight:Knight_LegRight'),
        'mago': P('mage:Mage_Body', 'mage:Mage_ArmLeft', 'mage:Mage_ArmRight', 'mage:Mage_LegLeft', 'mage:Mage_LegRight'),
        'ladino': P('rogue:Rogue_Body', 'rogue:Rogue_ArmLeft', 'rogue:Rogue_ArmRight', 'rogue:Rogue_LegLeft', 'rogue:Rogue_LegRight'),
        'barbaro': P('barbarian:Barbarian_Body', 'barbarian:Barbarian_ArmLeft', 'barbarian:Barbarian_ArmRight', 'barbarian:Barbarian_LegLeft', 'barbarian:Barbarian_LegRight'),
        'esqueleto': P('skel:Skeleton_Minion_Body', 'skel:Skeleton_Minion_ArmLeft', 'skel:Skeleton_Minion_ArmRight', 'skel:Skeleton_Minion_LegLeft', 'skel:Skeleton_Minion_LegRight'),
    },
    'cabeca': {
        'cavaleiro': P('knight:Knight_Head'), 'mago': P('mage:Mage_Head'), 'ladino': P('rogue:Rogue_Head'),
        'barbaro': P('barbarian:Barbarian_Head'), 'capuz': P('rogue_hood:Rogue_Head_Hooded'),
        'caveira': P('skel:Skeleton_Minion_Head', 'skel:Skeleton_Minion_Jaw', 'skel:Skeleton_Minion_Eyes'),
    },
    'costas': {
        'capa_cavaleiro': P('knight:Knight_Cape'), 'capa_mago': P('mage:Mage_Cape'), 'capa_ladino': P('rogue:Rogue_Cape'),
        'capa_barbaro': P('barbarian:Barbarian_Cape'), 'manto_esqueleto': P('skel:Skeleton_Minion_Cloak'),
    },
    'topo': {
        'elmo': P('knight:Knight_Helmet'), 'chapeu_mago': P('mage:Mage_Hat'), 'chapeu_barbaro': P('barbarian:Barbarian_Hat'),
        'chapeu_couro': P('prop:chapeu_couro'), 'chapeu_palha': P('prop:chapeu_palha'), 'cartola': P('prop:cartola'),
        'turbante': P('prop:turbante'), 'flor': P('prop:flor'),
    },
    'meio': {'oculos': P('prop:oculos')},
    'baixo': {'bigode': P('prop:bigode'), 'lenco': P('prop:lenco')},
    'arma': {
        'garrucha': P('prop:garrucha'), 'peixeira': P('prop:peixeira'), 'rifle': P('prop:rifle'), 'remo': P('prop:remo'),
        'espada': P('knight:1H_Sword'), 'cajado': P('mage:2H_Staff'), 'besta': P('rogue:1H_Crossbow'),
        'machado': P('barbarian:1H_Axe'), 'livro': P('mage:Spellbook_open'),
    },
    'mao_esq': {'escudo': P('knight:Round_Shield'), 'livro': P('mage:Spellbook')},
}
DYEABLE = {'corpo', 'cabeca', 'costas', 'topo'}


# ------------------------------------------------------------- render
def setup_render():
    s = bpy.context.scene
    s.render.engine = 'CYCLES'
    s.cycles.device = 'CPU'
    s.cycles.samples = 12
    s.cycles.use_denoising = False
    s.cycles.max_bounces = 3
    s.render.film_transparent = True
    s.render.resolution_x = FW * SS
    s.render.resolution_y = FH * SS
    s.render.image_settings.color_mode = 'RGBA'
    s.view_settings.view_transform = 'Standard'
    cam = bpy.data.cameras.new('cam')
    cam.type = 'ORTHO'
    cam.ortho_scale = FH / PX_PER_UNIT       # altura do quadro em unidades (sensor_fit vertical)
    cam.sensor_fit = 'VERTICAL'
    co = bpy.data.objects.new('cam', cam)
    s.collection.objects.link(co)
    s.camera = co
    e = math.radians(30.0)                    # 2:1 isometrico
    # pe (origem) deve cair em FOOT: desloca o centro do quadro
    up = Vector((0, math.sin(e), math.cos(e)))    # "para cima" da tela no mundo
    dist = 30.0
    fwd = Vector((0, math.cos(e), -math.sin(e)))  # camera olha para +Y descendo
    center_px_up = (FOOT[1] - FH / 2) / PX_PER_UNIT
    center = Vector((0, 0, 0)) + up * center_px_up - Vector((((FOOT[0] - FW / 2) / PX_PER_UNIT), 0, 0))
    co.location = center - fwd * dist
    co.rotation_euler = (math.radians(90) - e, 0, 0)
    sun = bpy.data.lights.new('sun', 'SUN')
    sun.energy = 2.6
    sun.angle = math.radians(20)
    so = bpy.data.objects.new('sun', sun)
    s.collection.objects.link(so)
    so.rotation_euler = (math.radians(50), 0, math.radians(-35))
    w = bpy.data.worlds.new('w')
    s.world = w
    w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[1].default_value = 0.9


def yaw_for_dir(d):
    a = math.radians(d * 45.0)
    gx, gy = math.cos(a), -2.0 * math.sin(a)   # tela -> chao (y da tela cresce para baixo)
    return math.atan2(gy, gx) + math.pi / 2.0  # frente do modelo e -Y


def frame_poses(animset):
    atk, fa, fb = ANIMS[animset]
    idle = IDLE[animset]
    acts = bpy.data.actions
    def at(name, t):
        a = acts[name]
        return (name, a.frame_range[0] + (a.frame_range[1] - a.frame_range[0]) * t)
    return [at(idle, 0.0)] + [at('Walking_A', t) for t in (0.0, 0.25, 0.5, 0.75)] + [at(atk, fa), at(atk, fb), at('Hit_A', 0.3)]


MASK_CACHE = {}
ORIG = {}


def mask_image_for(img):
    """Mascara de tingimento: branco onde a textura NAO e pele."""
    if img.name in MASK_CACHE:
        return MASK_CACHE[img.name]
    w, h = img.size
    px = list(img.pixels)
    # pele de referencia: celula (0,0) do atlas (canto superior esquerdo na imagem)
    def cell_mean(cx, cy, cw=w // 8, ch=h // 4):
        acc = [0, 0, 0]; n = 0
        for y in range(h - (cy + 1) * ch, h - cy * ch, 8):
            for x in range(cx * cw, (cx + 1) * cw, 8):
                i = (y * w + x) * 4
                acc[0] += px[i]; acc[1] += px[i + 1]; acc[2] += px[i + 2]; n += 1
        return [a / n for a in acc]
    skin = cell_mean(0, 0)
    out = [0.0] * (w * h * 4)
    cw, ch = w // 8, h // 4
    for cy in range(4):
        for cx in range(8):
            m = cell_mean(cx, cy)
            dist = sum((m[i] - skin[i]) ** 2 for i in range(3)) ** 0.5
            v = 0.0 if dist < 0.12 else 1.0
            for y in range(h - (cy + 1) * ch, h - cy * ch):
                base = y * w * 4
                for x in range(cx * cw, (cx + 1) * cw):
                    i = base + x * 4
                    out[i] = out[i + 1] = out[i + 2] = v
                    out[i + 3] = 1.0
    mi = bpy.data.images.new(img.name + '_mask', w, h)
    mi.pixels = out
    MASK_CACHE[img.name] = mi
    return mi


def set_mask_mode(objs, on):
    """Troca os materiais por emissao da mascara (pele=preto) ou restaura."""
    for o in objs:
        for si, slot in enumerate(o.material_slots):
            m = slot.material
            if m is None:
                continue
            if on:
                key = m.name + '__mask'
                mm = bpy.data.materials.get(key)
                if mm is None:
                    mm = bpy.data.materials.new(key)
                    mm.use_nodes = True
                    nt = mm.node_tree
                    nt.nodes.clear()
                    outn = nt.nodes.new('ShaderNodeOutputMaterial')
                    em = nt.nodes.new('ShaderNodeEmission')
                    nt.links.new(em.outputs[0], outn.inputs[0])
                    tex = None
                    if m.use_nodes:
                        for n in m.node_tree.nodes:
                            if n.type == 'TEX_IMAGE' and n.image:
                                tex = n.image
                    if tex is not None:
                        t = nt.nodes.new('ShaderNodeTexImage')
                        t.image = mask_image_for(tex)
                        t.interpolation = 'Closest'
                        nt.links.new(t.outputs[0], em.inputs[0])
                    else:
                        em.inputs[0].default_value = (1, 1, 1, 1) if m.get('dye') else (0, 0, 0, 1)
                ORIG[(o.name, si)] = m.name
                slot.material = mm
            else:
                if (o.name, si) in ORIG:
                    slot.material = bpy.data.materials[ORIG.pop((o.name, si))]


def render_layer(objs_show, objs_holdout, animset, outpath, mask=False):
    s = bpy.context.scene
    for o in bpy.data.objects:
        if o.type == 'MESH':
            o.hide_render = True
            o.is_holdout = False
    for o in objs_holdout:
        o.hide_render = False
        o.is_holdout = True
    for o in objs_show:
        o.hide_render = False
    if mask:
        set_mask_mode(objs_show, True)
        s.cycles.samples = 4
    poses = frame_poses(animset)
    os.makedirs(os.path.dirname(outpath), exist_ok=True)
    tmp = '/tmp/_frame.png'
    from PIL import Image
    sheet = Image.new('RGBA', (FW * 8 * SS, FH * 8 * SS), (0, 0, 0, 0))
    for d in range(8):
        RIG.rotation_euler = (0, 0, yaw_for_dir(d))
        for c, (act, fr) in enumerate(poses):
            RIG.animation_data.action = bpy.data.actions[act]
            s.frame_set(int(fr), subframe=fr - int(fr))
            s.render.filepath = tmp
            bpy.ops.render.render(write_still=True)
            sheet.paste(Image.open(tmp).convert('RGBA'), (c * FW * SS, d * FH * SS))
    sheet.save(outpath)
    if mask:
        set_mask_mode(objs_show, False)
        s.cycles.samples = 12


def objs(names):
    return [O(n) for n in names]


def main():
    argv = sys.argv[sys.argv.index('--') + 1:]
    out, jobfile = argv[0], argv[1]
    job = json.load(open(jobfile))
    build_scene()
    setup_render()
    for item in job:
        # item: {"animset":..., "slot":..., "id":..., "base": {"corpo": id, "cabeca": id}}
        aset, slot, iid = item['animset'], item['slot'], item['id']
        base = item.get('base', {'corpo': 'cavaleiro', 'cabeca': 'cavaleiro'})
        show = objs(LAYERS[slot][iid])
        hold = []
        if slot != 'corpo':
            hold += objs(LAYERS['corpo'][base['corpo']])
        if slot not in ('corpo', 'cabeca'):
            hold += objs(LAYERS['cabeca'][base['cabeca']])
        p = os.path.join(out, aset, slot, item.get('out_id', iid) + '.png')
        render_layer(show, hold, aset, p)
        if slot in DYEABLE and not item.get('nomask'):
            render_layer(show, hold, aset, p.replace('.png', '_mask.png'), mask=True)
        print('DONE', aset, slot, iid, flush=True)


if __name__ == '__main__':
    main()
