"""Recompõe os ícones de bolsa a partir das pranchas em RGBA. Requer Pillow."""
import json
import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageChops

PASTA = Path(__file__).resolve().parent
RAIZ = PASTA.parents[2]
DESTINO = RAIZ / "assets" / "interface" / "itens"
LADO = 64


def encaixar(figura, limite=56):
    caixa = figura.getbbox()
    if caixa is None:
        raise ValueError("Desenho vazio na prancha")
    figura = figura.crop(caixa)
    figura.thumbnail((limite, limite), Image.Resampling.LANCZOS)
    icone = Image.new("RGBA", (LADO, LADO))
    icone.alpha_composite(figura, ((LADO - figura.width) // 2, (LADO - figura.height) // 2))
    return icone


def pedaco_de_folheto(capa):
    """O fragmento conserva a gravura reconhecível do cordel que o consome."""
    gravura = capa.crop(capa.getbbox()).convert("RGBA")
    gravura.thumbnail((52, 58), Image.Resampling.LANCZOS)
    largura, altura = gravura.size
    corte = [(0, .86), (.12, .78), (.2, .85), (.32, .73), (.41, .79),
             (.49, .65), (.58, .7), (.66, .57), (.78, .64), (.86, .5), (1, .57)]
    borda = [(round(x*(largura-1)), round(y*(altura-1))) for x, y in corte]
    recorte = Image.new("L", gravura.size)
    ImageDraw.Draw(recorte).polygon([(0, 0), (largura-1, 0)] + list(reversed(borda)), fill=255)
    acabamento = Image.new("RGBA", gravura.size)
    ImageDraw.Draw(acabamento).line(borda, fill="#ddbd87", width=2)
    bruto = gravura.getchannel("A")
    gravura.alpha_composite(acabamento)
    gravura.putalpha(ImageChops.multiply(bruto, recorte))
    return encaixar(gravura.rotate(-11, Image.Resampling.BICUBIC, expand=True))


def ornamento(indice):
    """Fitas e cantoneiras ocupam a margem externa; o meio fica transparente."""
    img = Image.new("RGBA", (64, 64))
    d = ImageDraw.Draw(img)
    def linha(p, cor, n):
        d.line(p, fill=cor, width=n, joint="curve")
    def fita(p, cor, brilho):
        d.polygon(p, fill=cor, outline="#30282a")
        linha([p[0], p[1]], brilho, 1)
    if indice in (0, 1):
        curva = [(3, 10), (15, 12), (33, 13), (48, 11), (61, 7)]
        linha(curva,"#422e24",3)
        linha([(x,y-1) for x,y in curva],"#e2c790",1)
        fita([(12, 3), (17, 4), (15, 16), (11, 15)], "#aa713f", "#ffdfa3")
        linha([(13,10),(16,10)], "#5e4336",2)
    if indice in (1, 2):
        fita([(5, 6), (10, 4), (20, 22), (14, 21), (12, 25)], "#a74640", "#ee8c69")
    if indice == 2:
        fita([(15, 6), (20, 8), (10, 23), (9, 17), (5, 19)], "#497f96", "#9ac9d5")
    if indice in (2, 3):
        cantos=[(0,0),(1,0)] if indice==2 else [(0,0),(1,0),(0,1),(1,1)]
        for dx,dy in cantos:
            pp=[(2,3),(15,3),(10,7),(7,7),(7,10),(3,15)]
            d.polygon([(63-x if dx else x,63-y if dy else y) for x,y in pp],
                      fill="#b2894a",outline="#554137")
            xc,yc=(59 if dx else 4),(58 if dy else 5)
            d.point((xc,yc),fill="#fff0ab")
    if indice==3:
        fita([(8,3),(13,3),(12,57),(9,54),(7,58)],"#c79a48","#ffe8a1")
        d.polygon([(49,8),(51,12),(55,14),(51,15),(49,19),(47,15),(44,14),(47,12)],fill="#ffe7a3")
    return img


def exportar(selecao=()):
    DESTINO.mkdir(parents=True, exist_ok=True)
    pranchas = json.loads((PASTA / "pranchas.json").read_text())
    desconhecidas = set(selecao) - pranchas.keys()
    if desconhecidas:
        raise ValueError("Pranchas desconhecidas: " + ", ".join(sorted(desconhecidas)))
    for nome, ids in pranchas.items():
        if selecao and nome not in selecao:
            continue
        with Image.open(PASTA / "matrizes" / (nome + ".webp")) as img:
            atlas = img.convert("RGBA")
        celula = atlas.width // 4
        if atlas.size != (4*celula, len(ids)//4*celula):
            raise ValueError(f"Grade incorreta em {nome}")
        for i, id_item in enumerate(ids):
            if id_item is None:
                continue
            x, y = (i % 4)*celula, (i // 4)*celula
            item = encaixar(atlas.crop((x,y,x+celula,y+celula)))
            item.save(DESTINO / (id_item + ".png"), optimize=True)
            if id_item.startswith("cordel_") and id_item != "cordel_cobrador":
                folheto = "folheto_" + id_item.removeprefix("cordel_")
                pedaco_de_folheto(item).save(DESTINO / (folheto + ".png"), optimize=True)
    for i,nivel in enumerate(("folheto_de_feira", "romance", "peleja", "cordel_de_ouro")):
        ornamento(i).save(DESTINO / ("moldura_cordel_" + nivel + ".png"), optimize=True)


if __name__ == "__main__":
    interfaces = argparse.ArgumentParser(description=__doc__)
    interfaces.add_argument("pranchas", nargs="*", help="Nomes das pranchas a exportar")
    argumentos = interfaces.parse_args()
    exportar(argumentos.pranchas)
