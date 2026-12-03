"""Confere olhos e proporções em todos os desenhos de corpo, inclusive os de ginga.

Execute na raiz com Python e Pillow. O teste de Godot tools/testes/camadas.gd
confere separadamente a transformação do Sprite2D nos passos, ação e queda.
"""
import json
from math import cos, floor, pi, sin
from modelar_chapeus import DESTINO, ROOT, VISUAIS, medir_corpo, medir_peca
from PIL import Image

PERFIL = (1,.67,0,-.67,-1,-.67,0,.67)
FLOR = (.50,-.38,-.39,-.48,-.50,.40,.40,.45)


def rodar(x,y,graus):
    a = graus*pi/180
    return x*cos(a)-y*sin(a), x*sin(a)+y*cos(a)


def conferir():
    dados = json.loads(DESTINO.read_text())
    giros = json.loads((ROOT/"data/visual_equipamentos.json").read_text())["chapeus_na_queda"]
    moldes = dados["moldes"]
    assert len(dados["corpos"]) == 24 and len(moldes) == 19
    tintas = {}
    for nome, molde in moldes.items():
        assert medir_peca(nome) == molde["vistas"], f"Medida de peça desatualizada: {nome}"
        with Image.open(VISUAIS/"equipamentos"/(nome+".png")) as im:
            tintas[nome] = [im.crop((d*64,0,d*64+64,64)).getchannel("A") for d in range(8)]
    provas = olhos = 0
    falhas = []
    folhas = sorted((VISUAIS/"ancoras").glob("*_c?_r?_*.json"))
    for arquivo in folhas:
        nome = arquivo.stem
        prefixo = "_".join(nome.split("_")[:3])
        if prefixo not in dados["corpos"] or not nome.endswith(("_livre","_equipado")):
            continue
        if nome == prefixo+"_livre":
            medida = medir_corpo(VISUAIS/(nome+".png"))
            assert medida == dados["corpos"][prefixo], f"Crânio desatualizado: {nome}"
        juntas = json.loads(arquivo.read_text())["ancoras"]
        ncol = len(juntas["rosto"][0])//2
        ginga = "_ginga_" in nome
        assert ncol == (24 if ginga else 30)
        for d in range(8):
            w,h,ombros = dados["corpos"][prefixo][d]
            for modelo, molde in moldes.items():
                sx,sy,px,py,copa = molde["vistas"][d]
                lw,lo,lh = molde["limites"]
                escala = min(1, floor(min(w*lw,ombros*lo))/sx, floor(h*lh)/sy)
                escala_y = escala
                if modelo not in ("flor","lenco_de_jangadeiro","capacete_de_escafandro"):
                    escala_y = min(floor(h*lh)/sy, escala*1.20)
                # Limites artísticos independentes da ficha de parametrização.
                limite_h = .60
                if modelo in ("cartola_de_penhor","chapeu_mago","morriao_do_forte","elmo"):
                    limite_h = .76
                elif modelo == "capacete_de_escafandro":
                    limite_h = 1.1
                assert sx*escala <= w*1.25 and sy*escala_y <= h*limite_h + 1e-6, (prefixo,d,modelo)
                imagem = tintas[modelo][d]
                for c in range(ncol):
                    provas += 1
                    if d > 4:
                        continue
                    queda = not ginga and 23 <= c <= 25
                    base = (min(21,c-3) if nome.startswith("capoeirista_") else 10) if queda else c
                    def a(chave):
                        return juntas[chave][d][2*base:2*base+2]
                    rx,ry = a("rosto")
                    hx,hy = a("cabeca")
                    perfil = PERFIL[d]
                    ax = .82*rx+.18*hx-perfil*w*.045
                    ay = ry-max(4,h*.27)
                    if modelo == "capacete_de_escafandro":
                        ax,ay = rx+perfil*w*.12, ry-h*.075
                    elif modelo == "flor":
                        ax += FLOR[d]*w
                    elif modelo != "lenco_de_jangadeiro":
                        ay = min(ay,max(ry-h*.46,hy+copa*escala_y-1))
                    ax,ay = floor(ax+.5),floor(ay+.5)
                    giro = 0
                    if queda:
                        # Os dois apoios ficam na mesma posição registrada no jogo.
                        # O arredondamento após girar a testa e o olho é independente.
                        gx,gy,giro = giros[nome][d][c-23]
                        ax,ay = rodar(ax-hx,ay-hy,giro)
                        rx,ry = rodar(rx-hx,ry-hy,giro)
                        ax,ay = gx+round(ax),gy+round(ay)
                        rx,ry = gx+round(rx),gy+round(ry)
                    for dx in ((4,) if d == 0 else (-4,) if d == 4 else (-3,2)):
                        olhos += 1
                        ex,ey = rodar(dx,0,giro)
                        ux,uy = rodar(rx+ex-ax,ry+ey-ay,-giro)
                        x,y = floor(ux/escala+px),floor(uy/escala_y+py)
                        if 0 <= x < 64 and 0 <= y < 64 and imagem.getpixel((x,y)) > 25:
                            falhas.append((nome,modelo,d,c,dx,x,y))
    assert not falhas, f"{len(falhas)} olhos cobertos: {falhas[:6]}"
    print(f"{provas:,} combinações de modelo e quadro, {olhos:,} amostras de olho livres.")


if __name__ == "__main__":
    conferir()
