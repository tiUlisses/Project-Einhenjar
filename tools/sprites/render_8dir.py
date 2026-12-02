"""Renderiza um modelo 3D em quadros de sprite 8 direções para Einhenhar Saga.

Roda dentro do Blender (4.2 ou mais novo), sem interface:

    blender --background --python tools/sprites/render_8dir.py -- \
        --modelo modelos/capanga.glb --config tools/sprites/exemplo_config.json \
        --saida build/sprites/capanga

Gera 64 PNGs (8 direções x 8 quadros) com fundo transparente, já no tamanho e
com os pés no ponto do formato do jogo (docs/arte-pipeline.md):
quadro 64x96, pés em (32, 86), linhas = direções (0 Leste, 1 Sudeste, 2 Sul,
3 Sudoeste, 4 Oeste, 5 Noroeste, 6 Norte, 7 Nordeste), colunas = quadros.
Depois rode tools/sprites/montar_folha.py para montar a folha 8x8.

Ideia e parte da abordagem adaptadas de blender-sprite-render
(https://github.com/coreway-labs/blender-sprite-render, licença MIT),
reescrito para 8 direções, animações e o formato do projeto.
"""

import argparse
import json
import math
import os
import sys

import bpy
from mathutils import Vector

QUADRO_L, QUADRO_A = 64, 96
PES_Y = 86  # linha dos pés dentro do quadro (de cima para baixo)
DIRECOES = ["leste", "sudeste", "sul", "sudoeste", "oeste", "noroeste", "norte", "nordeste"]

# Colunas padrão do formato do jogo: (animação, tempo normalizado 0..1)
COLUNAS_PADRAO = [
    ["parado", 0.0],
    ["andar", 0.0], ["andar", 0.25], ["andar", 0.5], ["andar", 0.75],
    ["ataque", 0.35], ["ataque", 0.7],
    ["dano", 0.5],
]


def argumentos():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--modelo", required=True, help="arquivo .glb/.gltf/.fbx/.obj/.blend")
    p.add_argument("--saida", required=True, help="pasta dos PNGs")
    p.add_argument("--config", help="JSON com animações, colunas e câmera (ver exemplo_config.json)")
    p.add_argument("--escala-render", type=int, default=None, help="renderiza N vezes maior (padrão 4); montar_folha reduz")
    p.add_argument("--altura-metros", type=float, default=None, help="altura do personagem que ocupa o quadro (padrão 1.9)")
    p.add_argument("--motor", default=None, help="BLENDER_EEVEE, CYCLES ou BLENDER_WORKBENCH")
    p.add_argument("--listar-animacoes", action="store_true", help="só mostra as animações do modelo e sai")
    return p.parse_args(argv)


def carregar_config(caminho):
    cfg = {}
    if caminho:
        with open(caminho, encoding="utf-8") as f:
            cfg = json.load(f)
    cfg.setdefault("animacoes", {})          # nome do jogo -> nome da action no modelo
    cfg.setdefault("colunas", COLUNAS_PADRAO)
    cfg.setdefault("elevacao_graus", 30.0)    # 30 graus combina com tiles 2:1 (64x32)
    cfg.setdefault("frente_graus", 0.0)       # corrige modelos que não olham para -Y
    cfg.setdefault("altura_metros", 1.9)
    cfg.setdefault("escala_render", 4)
    cfg.setdefault("motor", "BLENDER_EEVEE")
    cfg.setdefault("luz", {"sol_energia": 3.0, "sol_angulo": [50, 0, 35], "ambiente": 0.35})
    return cfg


def limpar_cena():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def importar(caminho):
    ext = os.path.splitext(caminho)[1].lower()
    if ext in (".glb", ".gltf"):
        bpy.ops.import_scene.gltf(filepath=caminho)
    elif ext == ".fbx":
        bpy.ops.import_scene.fbx(filepath=caminho)
    elif ext == ".obj":
        bpy.ops.wm.obj_import(filepath=caminho)
    elif ext == ".blend":
        bpy.ops.wm.open_mainfile(filepath=caminho)
    else:
        raise SystemExit(f"Formato não suportado: {ext}")


def raiz_do_modelo():
    """Cria um Empty na origem e pendura nele todos os objetos sem pai."""
    raiz = bpy.data.objects.new("RaizSprite", None)
    bpy.context.scene.collection.objects.link(raiz)
    for ob in list(bpy.context.scene.objects):
        if ob is raiz or ob.type in {"CAMERA", "LIGHT"}:
            continue
        if ob.parent is None:
            ob.parent = raiz
    return raiz


def animado():
    """Objeto que recebe as actions: a armature, se houver; senão o primeiro mesh."""
    arm = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    if arm:
        return arm[0]
    malhas = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    return malhas[0] if malhas else None


def aplicar_action(ob, action):
    if ob.animation_data is None:
        ob.animation_data_create()
    ob.animation_data.action = action
    # Blender 4.4+: actions com slots
    if hasattr(ob.animation_data, "action_slot") and ob.animation_data.action_slot is None:
        slots = getattr(action, "slots", [])
        if len(slots):
            ob.animation_data.action_slot = slots[0]


def montar_camera(cfg, escala):
    cena = bpy.context.scene
    cena.render.resolution_x = QUADRO_L * escala
    cena.render.resolution_y = QUADRO_A * escala
    cena.render.resolution_percentage = 100
    cena.render.film_transparent = True
    cena.render.image_settings.file_format = "PNG"
    cena.render.image_settings.color_mode = "RGBA"

    cam_dados = bpy.data.cameras.new("CameraSprite")
    cam_dados.type = "ORTHO"
    cam_dados.sensor_fit = "VERTICAL"
    # ortho_scale = altura do mundo visível no quadro (com sensor vertical)
    elev = math.radians(cfg["elevacao_graus"])
    unidades_por_px = cfg["altura_metros"] / ((PES_Y - 6) * math.cos(elev))
    cam_dados.ortho_scale = unidades_por_px * QUADRO_A
    cam = bpy.data.objects.new("CameraSprite", cam_dados)
    cena.collection.objects.link(cam)
    cena.camera = cam

    # Os pés (origem) devem cair em y = PES_Y; o centro do quadro é QUADRO_A/2.
    # Um ponto a dz metros acima projeta dz*cos(elev) na tela.
    px_abaixo = PES_Y - QUADRO_A / 2
    dz = px_abaixo * unidades_por_px / math.cos(elev)
    alvo = Vector((0.0, 0.0, dz))
    # Câmera ao sul (-Y), olhando para o norte e para baixo: tela-direita = +X (leste).
    distancia = 50.0
    direcao = Vector((0.0, -math.cos(elev), math.sin(elev)))
    cam.location = alvo + direcao * distancia
    cam.rotation_euler = (math.pi / 2 - elev, 0.0, 0.0)
    cam_dados.clip_end = distancia * 3
    return cam


def montar_luz(cfg):
    luz = cfg["luz"]
    sol = bpy.data.lights.new("Sol", type="SUN")
    sol.energy = luz["sol_energia"]
    ob = bpy.data.objects.new("Sol", sol)
    ob.rotation_euler = tuple(math.radians(a) for a in luz["sol_angulo"])
    bpy.context.scene.collection.objects.link(ob)
    mundo = bpy.data.worlds.new("Mundo")
    mundo.use_nodes = True
    fundo = mundo.node_tree.nodes.get("Background")
    if fundo:
        fundo.inputs[1].default_value = luz["ambiente"]
    bpy.context.scene.world = mundo


def motor(nome):
    cena = bpy.context.scene
    try:
        cena.render.engine = nome
    except TypeError:
        cena.render.engine = "BLENDER_EEVEE_NEXT" if nome == "BLENDER_EEVEE" else "CYCLES"
    if cena.render.engine == "CYCLES":
        cena.cycles.samples = 32
        cena.cycles.device = "CPU"
    # Sem antialias exagerado: o visual final é reduzido e quantizado depois.
    cena.render.filter_size = 0.75


def quadro_da_action(action, t):
    ini, fim = action.frame_range
    return ini + (fim - ini) * t


def main():
    args = argumentos()
    cfg = carregar_config(args.config)
    escala = args.escala_render or cfg["escala_render"]
    if args.altura_metros:
        cfg["altura_metros"] = args.altura_metros

    limpar_cena()
    importar(os.path.abspath(args.modelo))

    if args.listar_animacoes:
        for a in bpy.data.actions:
            print(f"ANIMACAO: {a.name}  quadros {a.frame_range[0]:.0f}-{a.frame_range[1]:.0f}")
        return

    raiz = raiz_do_modelo()
    alvo = animado()
    motor(args.motor or cfg["motor"])
    montar_camera(cfg, escala)
    montar_luz(cfg)

    os.makedirs(args.saida, exist_ok=True)
    cena = bpy.context.scene
    faltando = set()

    for col, (anim, t) in enumerate(cfg["colunas"]):
        nome_action = cfg["animacoes"].get(anim, anim)
        action = bpy.data.actions.get(nome_action)
        if action and alvo is not None:
            aplicar_action(alvo, action)
            cena.frame_set(round(quadro_da_action(action, float(t))))
        else:
            if anim not in faltando:
                print(f"AVISO: animação '{nome_action}' não encontrada; coluna {col} usa a pose atual")
                faltando.add(anim)
            cena.frame_set(0)
        for lin, nome_dir in enumerate(DIRECOES):
            # Ângulo na tela: Leste 0, Sul 90 (sentido horário). O modelo importado
            # olha para -Y (Sul, de frente para a câmera); girar 90 - ângulo graus em Z.
            raiz.rotation_euler = (0.0, 0.0, math.radians(90 - 45 * lin + cfg["frente_graus"]))
            cena.render.filepath = os.path.join(os.path.abspath(args.saida), f"d{lin}_q{col}.png")
            bpy.ops.render.render(write_still=True)
    print(f"OK: {len(cfg['colunas']) * 8} quadros em {args.saida} (escala {escala}x)")


if __name__ == "__main__":
    main()
