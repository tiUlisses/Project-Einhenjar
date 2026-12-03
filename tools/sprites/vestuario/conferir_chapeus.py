"""Mede o contato da tinta das duas peças e a linha dos olhos nos quadros usados pelo jogo."""
import json
import math
from PIL import Image
from modelar_chapeus import DESTINO, PALHA, ROOT, VISUAIS, girar, medir_corpo, medir_peca


def forma(dados, nome, modelo, d, col):
    prefixo = "_".join(nome.split("_")[:3])
    largura, altura = dados["corpos"][prefixo][d]
    molde = dados["moldes"][modelo]
    w, h, u, v = molde["vistas"][d]
    escala = min(1, math.floor(largura*molde["limites"][0])/w, math.floor(altura*molde["limites"][1])/h)
    t, y, f, z, giro = dados["apoios"][nome][d][5*col:5*col+5]
    x, y = (t,y) if modelo == PALHA else (f,z)
    return x, y, giro, escala, u, v


def pecas():
    resultado = {}
    for modelo in (PALHA,"flor"):
        with Image.open(VISUAIS/"equipamentos"/(modelo+".png")) as im:
            resultado[modelo] = [im.crop((64*d,0,64*d+64,64)).convert("RGBA") for d in range(8)]
    return resultado


def olhos(nome, juntas, giros, d, col):
    def ponto(k,c):
        return juntas[k][d][2*c:2*c+2]
    if "_ginga_" in nome or not 23 <= col <= 25:
        return ponto("rosto",col)
    base = min(21,col-3) if nome.startswith("capoeirista_") else 10
    rx, ry = ponto("rosto",base)
    cx, cy = ponto("cabeca",base)
    x, y, giro = giros[nome][d][col-23]
    ex, ey = girar(rx-cx,ry-cy,giro)
    return x+round(ex), y+round(ey)


def conferir():
    dados = json.loads(DESTINO.read_text())
    giros = json.loads((ROOT/"data/visual_equipamentos.json").read_text())["chapeus_na_queda"]
    artes = pecas()
    assert set(dados["moldes"]) == set(artes)
    assert len(dados["corpos"]) == 24 and len(dados["apoios"]) == 56
    for modelo in artes:
        assert medir_peca(modelo) == dados["moldes"][modelo]["vistas"], modelo
    provas = pupilas = 0
    falhas = {}
    def falha(tipo, caso):
        n, exemplos = falhas.get(tipo,(0,[]))
        falhas[tipo] = n+1, (exemplos+[caso])[:5]
    for nome, linhas in dados["apoios"].items():
        arquivo = VISUAIS/(nome+".png")
        prefixo = "_".join(nome.split("_")[:3])
        if nome == prefixo+"_livre":
            assert medir_corpo(arquivo) == dados["corpos"][prefixo], "Medidas desatualizadas: "+nome
        juntas = json.loads((VISUAIS/"ancoras"/(nome+".json")).read_text())["ancoras"]
        with Image.open(arquivo) as im:
            corpo = im.getchannel("A").load()
            ncol = im.width//128
            assert ncol == (24 if "_ginga_" in nome else 30) and len(linhas) == 8
            for d, linha in enumerate(linhas):
                assert len(linha) == 5*ncol
                for c in range(ncol):
                    ex, ey = olhos(nome,juntas,giros,d,c)
                    for modelo in artes:
                        x,y,giro,s,u,v = forma(dados,nome,modelo,d,c)
                        tinta = artes[modelo][d].getchannel("A").load()
                        def alpha(dx,dy):
                            a,b = girar(dx,dy,-giro)
                            i,j = math.floor(a/s+u),math.floor(b/s+v)
                            return tinta[i,j] if 0 <= i < 64 and 0 <= j < 64 else 0
                        contato = sum(corpo[c*128+x+i,d*128+y+j]>=96 and alpha(i+.5,j+.5)>=96
                                      for i in (-1,0,1) for j in (-1,0,1))
                        caso = (nome,modelo,d,c)
                        if contato < 3:
                            falha("contato em menos de três pixels", (caso,contato))
                        provas += 1
                        if d >= 5 or (modelo == "flor" and d in (3,4)):
                            continue
                        for dx in ((4,) if d==0 else (-4,) if d==4 else (-3,2)):
                            ox,oy = girar(dx,0,giro)
                            if alpha(ex+ox-x,ey+oy-y) > 25:
                                falha("olho coberto", (caso,dx))
                            pupilas += 1
    if falhas:
        raise AssertionError(falhas)
    print(f"{provas:,} encaixes com três pixels de contato ou mais. {pupilas:,} amostras de olho livres.")


if __name__ == "__main__":
    conferir()
