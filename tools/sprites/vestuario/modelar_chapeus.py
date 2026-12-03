"""Medidas de chapelaria nas 8 vistas. O perímetro segue a cabeça, não o coque.

Os limites são frações da largura do crânio, largura dos ombros e altura da
cabeça. O brim toca a testa; top hats, morriões e escafandro têm tetos próprios.
"""
import json
from pathlib import Path
from statistics import median

from PIL import Image
from exportar import VIGIAS, vigia

ROOT = Path(__file__).resolve().parents[3]
VISUAIS = ROOT / "assets/visuais"
DESTINO = ROOT / "data/modelagem_chapeus.json"

# Largura total / crânio, largura total / ombros, altura total / crânio.
MOLDES = {
    "lenco_de_jangadeiro": (.98, .88, .39),
    "chapeu_de_palha_de_carnauba": (1.24, 1.07, .50),
    "chapeu_coco_de_capanga": (1.08, .98, .52),
    "quepe_da_guarda_nacional": (1.01, .94, .45),
    "gorro_de_fundidor": (.99, .92, .48),
    "chapeu_de_couro_de_vaqueiro": (1.18, 1.02, .52),
    "touca_da_santa_casa": (1.04, .96, .53),
    "chapeu_de_tropeiro": (1.19, 1.04, .52),
    "cartola_de_penhor": (1.05, .97, .75),
    "barrete_de_sacristao": (1.02, .94, .49),
    "feltro_de_abas_largas": (1.24, 1.07, .50),
    "capacete_de_escafandro": (1.24, 1.14, 1.10),
    "morriao_do_forte": (1.10, .98, .73),
    "chapeu_de_meia_lua": (1.21, 1.05, .59),
    "chapeu_do_aboio_perdido": (1.18, 1.03, .54),
    "turbante": (1.00, .91, .51),
    "chapeu_mago": (1.12, .98, .75),
    "elmo": (1.07, .97, .74),
    "flor": (.42, .37, .37),
}


def largura_perto(alpha, x, y, margem):
    """Uma fileira contínua de pele/cabelo; ignora armas afastadas da face."""
    pts = alpha.load()
    lo, hi = max(0, x-margem), min(alpha.width-1, x+margem)
    centro = min(range(lo, hi+1), key=lambda k: abs(k-x) if pts[k,y] > 120 else 256)
    if pts[centro,y] <= 120:
        return 0
    l = r = centro
    while l > lo and pts[l-1,y] > 80:
        l -= 1
    while r < hi and pts[r+1,y] > 80:
        r += 1
    return r-l+1


def medir_corpo(folha):
    a = json.loads((VISUAIS / "ancoras" / (folha.stem+".json")).read_text())["ancoras"]
    saida = []
    with Image.open(folha) as im:
        for d in range(8):
            alpha = im.crop((0, 128*d, 128, 128*d+128)).getchannel("A")
            x,y = a["rosto"][d][:2]
            _, topo = a["cabeca"][d][:2]
            gola, nuca = a["pescoco"][d][:2]
            cabelo = median(largura_perto(alpha,x,py,22) for py in range(y-5,y+3))
            ombros = median(largura_perto(alpha,gola,py,22) for py in range(nuca+4,nuca+10))
            # Crânio medido nas têmporas. Tranças e cachos podem avançar pelas
            # laterais; sua largura extra não aumenta o tamanho do chapéu.
            altura = max(20,min(34,nuca-topo))
            cranio = max(17,min(28,round(min(cabelo*.85,altura*.83))))
            saida.append([cranio,altura,max(cranio,round(ombros))])
    return saida


def medir_peca(nome):
    medidas = []
    with Image.open(VISUAIS / "equipamentos" / (nome+".png")) as im:
        for d in range(8):
            alpha = im.crop((64*d,0,64*d+64,64)).getchannel("A")
            alpha = alpha.point(lambda x: 255 if x >= 110 else 0)
            l,t,r,b = alpha.getbbox()
            if nome == "capacete_de_escafandro":
                if d < len(VIGIAS):
                    cx,cy,_,_ = vigia(im.crop((64*d,0,64*d+64,64)), d)
                else:
                    cx,cy=round((l+r-1)*.5),round((t+b-1)*.5)
            else:
                cx = round((l+r-1)*.5)
                # Abaixar até a testa o ponto mais baixo do painel central.
                # As pontas de lenço e a aba afastada podem cair atrás da orelha.
                frente = alpha.crop((round(l+(r-l)*.19),0,round(l+(r-l)*.82),64)).getbbox()
                cy = (frente[3] if frente else b)-1
            medidas.append([r-l,b-t,cx,cy,cy-t])
    return medidas


def main():
    moldes = {nome: {"limites": limites, "vistas": medir_peca(nome)} for nome,limites in MOLDES.items()}
    corpos = {p.stem.removesuffix("_livre"): medir_corpo(p) for p in sorted(VISUAIS.glob("*_c?_r?_livre.png"))}
    dados = {
        "_nota": "Medidas em pixels antes da composição. Corpos: [largura de crânio, altura, largura de ombros]. Vistas de cada peça: [largura, altura, x e y do apoio local, distância do apoio ao alto da copa]. Moldes em frações de crânio, ombros e altura de cabeça.",
        "corpos": corpos, "moldes": moldes,
    }
    DESTINO.write_text(json.dumps(dados, ensure_ascii=False, separators=(",",":"))+"\n")


if __name__ == "__main__":
    main()
