"""Medidas físicas e dois pontos de costura na cabeça de cada quadro jogável."""
import json
import math
from pathlib import Path
from statistics import median
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
VISUAIS = ROOT / "assets/visuais"
DESTINO = ROOT / "data/modelagem_chapeus.json"
PALHA = "chapeu_de_palha_de_carnauba"
MOLDES = {PALHA: (1.22, .50), "flor": (.40, .35)}
FRENTE = ((1,0),(.707,.707),(0,1),(-.707,.707),(-1,0),(-.707,-.707),(0,-1),(.707,-.707))
GRAMPO = ((.45,.60),(.49,.62),(.50,.64),(.52,.62),(.55,.60),(.49,.57),(.50,.57),(.51,.57))


def red(v):
    return math.floor(v + .5)


def girar(x, y, graus):
    rad = math.radians(graus)
    return x*math.cos(rad) - y*math.sin(rad), x*math.sin(rad) + y*math.cos(rad)


def contorno(alpha, origem, giro, raio):
    """Extremos da mesma massa de pixels opacos na seção transversal da cabeça."""
    x, y = origem
    dx, dy = girar(1, 0, giro)
    def pintado(i):
        u, v = red(x + i*dx), red(y + i*dy)
        return 0 <= u < 128 and 0 <= v < 128 and alpha[u,v] >= 96
    tinta = [i for i in range(-raio, raio + 1) if pintado(i)]
    if not tinta:
        return None
    c = min(tinta, key=abs)
    l = r = c
    while l > -raio and pintado(l-1):
        l -= 1
    while r < raio and pintado(r+1):
        r += 1
    return l, r


def medir_corpo(folha):
    juntas = json.loads((VISUAIS / "ancoras" / (folha.stem+".json")).read_text())["ancoras"]
    saida = []
    with Image.open(folha) as im:
        for d in range(8):
            alpha = im.crop((0, d*128, 128, d*128+128)).getchannel("A")
            x, y = juntas["rosto"][d][:2]
            topo = juntas["cabeca"][d][1]
            nuca = juntas["pescoco"][d][1]
            larguras = []
            for h in range(y-4, y+3):
                faixa = contorno(alpha.load(), (x,h), 0, 20)
                if faixa:
                    larguras.append(faixa[1] - faixa[0] + 1)
            altura = max(20,min(34,nuca-topo))
            largura = red(min((median(larguras) if larguras else 24)*.89, altura*.84))
            saida.append([max(17,min(29,largura)), altura])
    return saida


def medir_peca(nome):
    medidas = []
    with Image.open(VISUAIS / "equipamentos" / (nome+".png")) as im:
        for d in range(8):
            cel = im.crop((d*64,0,d*64+64,64))
            l,t,r,b = cel.getchannel("A").point(lambda a:255 if a>=96 else 0).getbbox()
            if nome == PALHA:
                # Junção da faixa com a aba: a borda da frente desce sobre a testa.
                u,v = .50,.80
            else:
                # Junção do cálice com o caule, onde a presilha atravessa a mecha.
                u,v = GRAMPO[d]
            medidas.append([r-l, b-t, red(l+(r-l-1)*u), red(t+(b-t-1)*v)])
    return medidas


def marcas_quadro(im, juntas, d, c, giro_queda, dimensoes):
    largura, altura = dimensoes
    base, giro, destino = giro_queda
    def ponto(k,col):
        return juntas[k][d][2*col:2*col+2]
    olho = ponto("rosto",base)
    cranio = ponto("cabeca",base)
    if destino:
        x,y = girar(olho[0]-cranio[0],olho[1]-cranio[1],giro)
        olho = (destino[0]+x, destino[1]+y)
    else:
        # A inclinação da linha nuca-crânio acompanha a cabeça em ação.
        def eixo(col):
            cx,cy = ponto("cabeca", col)
            nx,ny = ponto("pescoco", col)
            return math.degrees(math.atan2(cx-nx,ny-cy))
        giro = max(-20, min(20, red(eixo(c)-eixo(0))))
    def local(x,y):
        dx,dy = girar(x,y,giro)
        return (olho[0]+dx,olho[1]+dy)
    def apoio(nivel, lateral):
        # A borda central da aba e o grampo ficam dentro do alfa real.
        # A linha da sobrancelha continua disponível para olhos e expressão.
        limite = red(largura*.7)
        for delta in (0,1,-1,2,-2,3,-3):
            centro = local(0,nivel+delta)
            faixa = contorno(im,centro,giro,limite)
            if not faixa or faixa[1]-faixa[0]<4:
                continue
            l,r = faixa
            meio = (l+r)/2
            ajuste = max(l+1,min(r-1,.54*meio+lateral))
            return [red(p) for p in local(ajuste,nivel+delta)]
        return [red(p) for p in local(lateral,nivel)]
    fx,fy = FRENTE[d]
    testa = apoio(-max(5,red(altura*.22)), -fx*largura*.045)
    temporal = apoio(-max(2,red(altura*.11))+fx*.7, -fy*largura*.42-fx*largura*.18)
    return [*testa,*temporal,giro]


def medir_apoios(folha,corpos,quedas):
    nome = folha.stem
    prefixo = "_".join(nome.split("_")[:3])
    juntas = json.loads((VISUAIS/"ancoras"/(nome+".json")).read_text())["ancoras"]
    saida = []
    with Image.open(folha) as im:
        colunas = im.width//128
        for d in range(8):
            linha = []
            for c in range(colunas):
                base, giro, destino = c, 0, None
                if "_ginga_" not in nome and 23 <= c <= 25 and nome in quedas:
                    gx,gy,giro = quedas[nome][d][c-23]
                    base = min(21,c-3) if nome.startswith("capoeirista_") else 10
                    destino = (gx,gy)
                alpha = im.crop((128*c,128*d,128*c+128,128*d+128)).getchannel("A")
                linha.extend(marcas_quadro(alpha.load(), juntas, d, c, (base,giro,destino), corpos[prefixo][d]))
            saida.append(linha)
    return saida


def main():
    corpos = {p.stem.removesuffix("_livre"):medir_corpo(p) for p in sorted(VISUAIS.glob("*_c?_r?_livre.png"))}
    quedas = json.loads((ROOT/"data/visual_equipamentos.json").read_text())["chapeus_na_queda"]
    quadros = {p.stem:medir_apoios(p,corpos,quedas) for p in sorted(VISUAIS.glob("*_c?_r?_*.png"))
               if p.stem.endswith(("_livre","_equipado"))}
    dados = {"_nota":"Crânio em px [largura,altura]. Em cada peça: [largura,altura,pivô X,Y]. Em cada quadro do corpo: testa X,Y, têmpora direita X,Y e inclinação em graus.",
             "corpos":corpos,"moldes":{k:{"limites":v,"vistas":medir_peca(k)} for k,v in MOLDES.items()},
             "apoios":quadros}
    DESTINO.write_text(json.dumps(dados,ensure_ascii=False,separators=(",",":"))+"\n")


if __name__ == "__main__":
    main()
