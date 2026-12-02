"""Converte as matrizes de desenho em atlas do Godot ou pares de intercâmbio SPR/ACT."""
import argparse
import hashlib
import json
import struct
from pathlib import Path
from PIL import Image

DIRECOES = ("L", "SE", "S", "SO", "O", "NO", "N", "NE")
ORDEM_RO = (2, 3, 4, 5, 6, 7, 0, 1)
CLASSES = ("espadachim", "mago", "arqueiro", "acolito", "atirador", "capoeirista")
INIMIGOS = {
    "devedor": "devedor", "fuliginoso": "fuliginoso", "automato-de-lume": "automato_de_lume",
    "o-cobrador": "cobrador", "capanga-dos-studart": "capanga",
    "atirador-de-aluguel": "capanga_rifle",
}
QUADROS = (4, 6, 4, 5, 3, 4, 4)
TEMPOS_MS = (200, 120, 170, 115, 130, 155, 195)
ANTIGOS = ((0, 0), (1, 0), (1, 2), (1, 3), (1, 5), (3, 1), (3, 2), (4, 1))


def variantes(humanos, inimigos):
    for classe in CLASSES:
        for modo in ("livre", "equipado"):
            for cabelo in range(2):
                for roupa in range(2):
                    nome = f"{classe}_c{cabelo}_r{roupa}_{modo}"
                    pasta = humanos / classe / modo / f"c{cabelo}-r{roupa}"
                    legado = "atirador" if nome == "atirador_c0_r0_equipado" else None
                    yield nome, pasta, 7, nome, legado
    for nome, ator in INIMIGOS.items():
        yield nome, inimigos / f"{nome}_padrao", 6, ator, ator


def ler(pasta, estados):
    direcoes = []
    for nome in DIRECOES:
        with Image.open(pasta / (nome + ".png")) as origem:
            folha = origem.convert("RGBA")
        if folha.size != (128 * 6, 128 * estados):
            raise ValueError(f"Dimensão inesperada em {pasta}/{nome}.png")
        direcoes.append([[folha.crop((i*128, j*128, (i+1)*128, (j+1)*128))
                          for i in range(QUADROS[j])] for j in range(estados)])
    return direcoes


def icone_status(quadro):
    """Recorta rosto e gola da pose sudeste, com o cabelo e a roupa da ficha."""
    # O pivô fixo conserva os olhos na mesma altura quando se troca o penteado.
    busto = quadro.crop((39, 11, 91, 63))
    fundo = Image.new("RGBA", busto.size, "#1b3c42")
    fundo.alpha_composite(busto)
    return fundo.resize((156, 156), Image.Resampling.NEAREST)


def jogo(raiz, direcoes, nome, nome_antigo):
    destino = raiz / "assets" / "visuais"
    destino.mkdir(exist_ok=True)
    colunas = sum(map(len, direcoes[0]))
    atlas = Image.new("RGBA", (128 * colunas, 1024))
    for linha, animacoes in enumerate(direcoes):
        x = 0
        for animacao in animacoes:
            for quadro in animacao:
                atlas.paste(quadro, (x, linha * 128))
                x += 128
    atlas.save(destino / (nome + ".png"))
    if nome.endswith("_livre") and not nome.startswith(("atirador_", "arqueiro_", "capoeirista_")):
        # As três classes com bustos pintados têm fontes próprias no diretório de interface.
        icone = icone_status(direcoes[DIRECOES.index("SE")][0][0])
        icone.save(destino / (nome[:-len("_livre")] + "_rosto.png"))
    if not nome_antigo:
        return
    # Um único fator por ator mantém os pés alinhados em todos os quadros legados.
    selecao = [[estados[j][i] for j, i in ANTIGOS] for estados in direcoes]
    caixas = [im.getchannel("A").getbbox() for linha in selecao for im in linha]
    escala = min([0.8] + [e for x1,y1,x2,y2 in caixas for e in
                 (30/max(1,64-x1), 30/max(1,x2-64), 84/max(1,107-y1), 8/max(1,y2-107))])
    lado = int(128 * escala)
    saida = Image.new("RGBA", (512,768))
    for y, linha in enumerate(selecao):
        for x, quadro in enumerate(linha):
            tile = Image.new("RGBA", (64,96))
            tile.paste(quadro.resize((lado,lado), Image.Resampling.NEAREST),
                       (32-round(lado/2), 86-round(lado*107/128)))
            saida.paste(tile,(x*64,y*96))
    saida.save(raiz / "assets" / "sprites" / (nome_antigo + ".png"))


def pack(fmt, *values):
    return struct.pack("<" + fmt, *values)


def intercambio(destino, nome, direcoes):
    """SPR 2.0 truecolor retém a suavização do traço. ACT 2.3 registra origem e tempo."""
    tempos = (110,110,110,110) if "_ginga_" in nome else TEMPOS_MS
    clips = [(j, direcoes[d][j]) for j in range(len(direcoes[0])) for d in ORDEM_RO]
    spr = bytearray()
    act = bytearray(b"AC" + pack("BBH",3,2,len(clips)) + bytes(10))
    indices = {}
    hashes = []
    for estado, clip in clips:
        act.extend(pack("I",len(clip)))
        valores = []
        for quadro in clip:
            caixa = quadro.getchannel("A").getbbox()
            if not caixa:
                raise ValueError(f"Quadro vazio em {nome}")
            recorte = quadro.crop(caixa)
            w, h = recorte.size
            w += w % 2
            h += h % 2
            par = Image.new("RGBA",(w,h))
            par.paste(recorte,(0,0))
            pixels = par.transpose(Image.Transpose.FLIP_TOP_BOTTOM).tobytes("raw","ABGR")
            chave = (w,h,hashlib.sha256(pixels).digest())
            if chave not in indices:
                indices[chave] = len(indices)
                spr.extend(pack("HH",w,h) + pixels)
            act.extend(bytes(32)+pack("I",1))
            act.extend(pack("iiii4Bfiiii",caixa[0]+w//2-64,caixa[1]+h//2-107,
                            indices[chave],0,255,255,255,255,1.,0,1,-1,0))
            # O export recorta pixels completamente transparentes das bordas.
            canon = Image.new("RGBA",(128,128))
            canon.paste(recorte,caixa[:2])
            valores.append(hashlib.sha256(canon.tobytes()).hexdigest())
        hashes.append(valores)
    act.extend(pack("I",0))
    for estado, _ in clips:
        act.extend(pack("f",tempos[estado]/25))
    destino.mkdir(parents=True, exist_ok=True)
    (destino/(nome+".act")).write_bytes(act)
    (destino/(nome+".spr")).write_bytes(b"SP"+pack("BBHH",0,2,0,len(indices))+spr+bytes(1024))
    return {"frames":hashes,"ms":[tempos[j] for j,_ in clips]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--humanos", required=True, type=Path, help="pasta PNG das classes")
    parser.add_argument("--inimigos", required=True, type=Path, help="pasta PNG dos inimigos")
    parser.add_argument("--jogo", type=Path, help="pasta que contém project.godot")
    parser.add_argument("--ro", type=Path, help="destino para SPR e ACT")
    parser.add_argument("--verificacao", type=Path, help="gravar hashes para leitura independente")
    args = parser.parse_args()
    if not args.jogo and not args.ro:
        parser.error("Informe --jogo ou --ro.")
    hashes = {}
    for nome, pasta, estados, ator, antigo in variantes(args.humanos, args.inimigos):
        if not args.ro and not ator:
            continue
        direcoes = ler(pasta,estados)
        if args.jogo and ator:
            jogo(args.jogo,direcoes,ator,antigo)
        if args.ro:
            hashes[nome] = intercambio(args.ro, nome, direcoes)
    if args.verificacao:
        args.verificacao.write_text(json.dumps(hashes))


if __name__ == "__main__":
    main()
