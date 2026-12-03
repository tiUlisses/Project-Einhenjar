"""Costura as folhas vestíveis a partir das pinturas originais de alfaiataria e chapelaria.

As 8 células de cada peça têm seu próprio corte, pala, iluminação e perspectiva.
A sola, a gola e o alto da cabeça são os pivôs usados pelo compositor do jogo.
"""
from pathlib import Path
import math
from PIL import Image, ImageDraw, ImageOps

FONTE = Path(__file__).resolve().parent
DESTINO = FONTE.parents[2] / "assets/visuais/equipamentos"
VISTAS = (2, 1, 0, 1, 2, 3, 4, 3)
ESPELHOS = (3, 4, 5)
LANCZOS = Image.Resampling.LANCZOS
CHAPEUS = (
    ("gorro_de_fundidor", 32, 20, 10), ("chapeu_de_couro_de_vaqueiro", 43, 21, 10),
    ("touca_da_santa_casa", 34, 19, 10), ("chapeu_de_tropeiro", 47, 22, 10),
    ("cartola_de_penhor", 38, 32, 9), ("barrete_de_sacristao", 34, 20, 9),
    ("feltro_de_abas_largas", 48, 21, 10), ("capacete_de_escafandro", 40, 39, 14),
    ("morriao_do_forte", 36, 27, 10), ("chapeu_de_meia_lua", 45, 24, 9),
    ("chapeu_do_aboio_perdido", 46, 23, 10), ("turbante", 35, 23, 11),
    ("chapeu_mago", 43, 31, 9), ("elmo", 36, 27, 10), ("flor", 14, 14, 12),
)
TRAJES = ("camisa_de_algodao_cru", "avental_de_fundidor", "gibao_de_couro_de_vaqueiro",
          "peitoral_de_chapa_de_caldeira", "casaca_de_ensaio", "gibao_bordado_de_cangaceiro",
          "sobrecasaca_de_fio_de_lume", "couraca_de_cavalaria")
CAPAS = ("capa_de_oleado", "opa_de_irmandade", "capote_de_ronda",
         "capote_de_faroleiro", "capa_pes_de_bode")
# Largura da sola e altura do cano na câmera da demo (pixels).
BOTAS = {
    "alpercatas_de_romeiro": (10, 5), "tamancos_de_fundicao": (12, 7),
    "perneiras_de_couro": (11, 15), "botinas_de_ronda": (11, 10),
    "botas_de_cano_alto_do_forte": (12, 17),
}
ROSTO = ("oculos_de_fundicao","lupa_de_afinador","mascara_de_fuligem","monoculo_de_lume_de_coracao")
PESCOCO = ("bentinho_de_romeiro","lenco_contra_fuligem","cachimbo_de_barro","plastrao_de_seda","bigode")


def celula():
    return Image.new("RGBA", (64, 64))


def recortes(nome, colunas=4):
    with Image.open(FONTE / nome) as src:
        src = src.convert("RGBA")
        w, h = src.size
        cortes = []
        for r in range(4):
            for c in range(colunas):
                p = src.crop((w*c//colunas, h*r//4, w*(c+1)//colunas, h*(r+1)//4))
                a = p.getchannel("A").point(lambda x: 255 if x >= 118 else 0)
                # Elimina respingos e pixels de uma peça vizinha junto à borda.
                mask = a.resize((max(1, p.width//4), max(1, p.height//4)), Image.Resampling.BOX)
                mask = mask.point(lambda x: 255 if x >= 92 else 0)
                cand = mask.getbbox()
                if not cand:
                    raise ValueError(f"Recorte vazio: {nome}/{r}/{c}")
                from collections import deque
                pontos = set()
                grupos = []
                for yy in range(mask.height):
                    for xx in range(mask.width):
                        if (xx, yy) in pontos or not mask.getpixel((xx, yy)): continue
                        q = deque([(xx, yy)]); pontos.add((xx, yy)); grupo=[]
                        while q:
                            x, y = q.popleft(); grupo.append((x,y))
                            for px,py in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
                                if (0<=px<mask.width and 0<=py<mask.height and
                                    (px,py) not in pontos and mask.getpixel((px,py))):
                                    pontos.add((px,py));q.append((px,py))
                        grupos.append(grupo)
                g=max(grupos,key=len); xs,ys=zip(*g)
                bb=(max(0,min(xs)*4-3),max(0,min(ys)*4-3),
                    min(p.width,(max(xs)+1)*4+3),min(p.height,(max(ys)+1)*4+3))
                p.putalpha(a);p=p.crop(bb);p=p.crop(p.getchannel("A").getbbox())
                cortes.append(p)
        return cortes


def selar(im):
    im.putalpha(im.getchannel("A").point(lambda a: 255 if a>=120 else 0))
    return im


def painel(im,lado,altura,desvio=0.):
    """Projeta uma superfície contínua; o ornamento central vira com o tecido."""
    fonte=im.resize((lado,altura),LANCZOS)
    if not desvio:return selar(fonte)
    out=Image.new("RGBA",fonte.size)
    for y in range(altura):
        box=fonte.crop((0,y,lado,y+1)).getchannel("A").getbbox()
        if not box:continue
        a,_,b,_=box
        trecho=b-a-1
        for x in range(a,b):
            u=(x-a)/max(1,trecho)
            v=u-desvio*math.sin(math.pi*u)
            out.putpixel((x,y),fonte.getpixel((a+max(0,min(trecho,round(v*trecho))),y)))
    return selar(out)


def girar(frente,tras,vista,lado,altura):
    if vista in (0,1):
        return painel(frente,lado,altura,.22 if vista==1 else 0)
    if vista==2:
        # O perfil mostra sobretudo a costura lateral, à esquerda da pala.
        largura=tras.width
        corte=tras.crop((0,0,round(largura*.66),tras.height))
        return painel(corte,lado,altura,.12)
    return painel(tras,lado,altura,-.20 if vista==3 else 0)


def guardar(nome,celulas):
    out=Image.new("RGBA",(512,64))
    for d,im in enumerate(celulas):
        out.alpha_composite(im,(d*64,0))
    out.save(DESTINO/(nome+".png"),optimize=True)


def costurar():
    originais=recortes("alfaiataria.webp")
    for i,nome in enumerate(TRAJES):
        linha=(i//4)*8; f=originais[linha+i%4]; b=originais[linha+4+i%4]
        celulas=[]
        for d,v in enumerate(VISTAS):
            w=(26,24,17,24,26)[v]
            h=(31,33,33,32,32)[v] + (2 if i in (1,4,6) else 0)
            im=girar(f,b,v,w,h)
            if d in ESPELHOS: im=ImageOps.mirror(im)
            cel=celula(); cel.alpha_composite(im,(32-w//2,15)); celulas.append(cel)
        guardar(nome,celulas)


# Coordenadas relativas à silhueta da vigia. Perfis expõem um só olho,
# três quartos expõem o olho próximo e parte do distante.
VIGIAS = ((.57,.49,.28,.22), (.59,.48,.34,.24), (.50,.48,.36,.24),
          (.41,.48,.34,.24), (.43,.49,.28,.22))


def vigia(im, direcao):
    l,t,r,b = im.getchannel("A").getbbox()
    x,y,rx,ry = VIGIAS[direcao]
    return (round(l+x*(r-l-1)),round(t+y*(b-t-1)),
            round(rx*(r-l)),round(ry*(b-t)))


def abrir_vigia(im, direcao):
    cx,cy,rx,ry = vigia(im,direcao)
    pintura = ImageDraw.Draw(im)
    pintura.ellipse((cx-rx-1,cy-ry-1,cx+rx+1,cy+ry+1), fill="#65391e")
    pintura.arc((cx-rx-1,cy-ry-1,cx+rx+1,cy+ry+1),180,285,fill="#f0bb72")
    pintura.ellipse((cx-rx,cy-ry,cx+rx,cy+ry),fill=(0,0,0,0))


def chapeleiro():
    frente=recortes("chapelaria.webp")
    perfis=recortes("chapelaria-perfil.webp")
    costas=recortes("chapelaria-costas.webp")
    for i,(nome,w,h,base) in enumerate(CHAPEUS):
        celulas=[]
        for d,v in enumerate(VISTAS):
            tam=round(w*(1,.96,.85,.94,1)[v]); alt=h+(1 if v>=3 else 0)
            pintura=(frente,frente,perfis,costas,costas)[v][i]
            im=painel(pintura,tam,alt,(0,.20,0,-.20,0)[v])
            if d in ESPELHOS: im=ImageOps.mirror(im)
            if nome == "capacete_de_escafandro" and d < len(VIGIAS):
                abrir_vigia(im,d)
            x=32-tam//2
            if nome=="flor": x+=(6,-10,-11,-12,-8,9,10,8)[d]
            cel=celula();cel.alpha_composite(im,(x,48+base-alt));celulas.append(cel)
        guardar(nome,celulas)


def capas():
    pinturas=recortes("capas.webp")
    for i,nome in enumerate(CAPAS):
        quadros=[]
        for d,v in enumerate(VISTAS):
            pintura=pinturas[(3,3,2,1,0)[v]*4 + i%4]
            w=(40,35,27,35,39)[v]
            h=(38,37,40,43,31)[i]
            im=painel(pintura,w,h,.17 if v==1 else 0)
            if i==4:
                # A pele de bode tem pelo de guarda em pequenas mechas sobre a dobra.
                alfa=im.getchannel("A")
                luma=ImageOps.grayscale(im)
                im=ImageOps.colorize(luma,black="#392b28",white="#e1cfa0").convert("RGBA")
                dr=ImageDraw.Draw(im)
                for y in range(4,h,4):
                    for x in range((y*3)%5,w,5):
                        if luma.getpixel((x,y))>35:
                            dr.line((x,y,x-1,y+3),fill="#ad9879")
                im.putalpha(alfa)
            if d in ESPELHOS:im=ImageOps.mirror(im)
            cel=celula()
            desvio=(0,-3,-6,-3,0)[v] * (-1 if d in ESPELHOS else 1)
            cel.alpha_composite(im,(32-w//2+desvio,15))
            quadros.append(cel)
        guardar(nome,quadros)


def sapateiro():
    pinturas=recortes("calcados.webp",colunas=5)
    for i,(nome,(w,h)) in enumerate(BOTAS.items()):
        for lado in (0,1):
            quadros=[]
            for d,v in enumerate(VISTAS):
                origem=(0,1,2,2,3)[v]*5+i
                largura=round(w*(.79,.95,1.08,.95,.75)[v])
                altura=round(h*(1.,1.,.94,.94,1.)[v])
                im=painel(pinturas[origem],largura,altura,-.16 if v==3 else 0.)
                if d in ESPELHOS or (v in (0,4) and lado==0):
                    im=ImageOps.mirror(im)
                cel=celula()
                cel.alpha_composite(im,(32-largura//2,49-altura))
                quadros.append(cel)
            guardar(nome+("_esq" if lado==0 else "_dir"),quadros)


def adornos():
    for nome in (*ROSTO,*PESCOCO):
        folhas=[]
        for d,v in enumerate(VISTAS):
            im=celula(); dr=ImageDraw.Draw(im); x=32; y=48
            frente=v<3; pos=(0,2,6,5,0)[v]
            if nome in ROSTO:
                cx=x+pos
                if nome=="mascara_de_fuligem":
                    dr.line([(18,y-2),(23,y),(39,y),(45,y-2)],fill="#49332f",width=2)
                    if frente:
                        dr.polygon([(cx-11,y+2),(cx,y+4),(cx+9,y+1),(cx+7,y+9),(cx,y+12),(cx-8,y+8)],fill="#403d47",outline="#282330")
                        dr.line([(cx-7,y+4),(cx,y+7),(cx+6,y+4)],fill="#807c77")
                else:
                    dr.line([(19,y-2),(24,y),(38,y),(44,y-2)],fill="#77543b" if nome=="oculos_de_fundicao" else "#564338")
                    if frente:
                        centers=[cx-6,cx+6] if nome=="oculos_de_fundicao" and v!=2 else [cx+3]
                        metal="#bc935b" if nome!="monoculo_de_lume_de_coracao" else "#d3a757"
                        for xx in centers:
                            dr.ellipse((xx-4,y-3,xx+4,y+4),fill="#354956",outline=metal)
                            dr.line((xx-2,y,xx,y-2),fill="#a5c3bc")
                        if nome!="oculos_de_fundicao": dr.line([(centers[0]+4,y+2),(centers[0]+5,y+7),(centers[0]+3,y+10)],fill=metal)
            elif nome=="bigode":
                if frente:dr.polygon([(30+pos,y+6),(33+pos,y+7),(36+pos,y+6),(40+pos,y+9),(36+pos,y+9),(33+pos,y+8),(29+pos,y+10),(26+pos,y+9)],fill="#332321")
            elif nome=="cachimbo_de_barro":
                if frente:
                    dr.line([(32+pos,y-3),(39+pos,y),(45+pos,y-1)],fill="#704331",width=2)
                    dr.ellipse((43+pos,y-5,48+pos,y),fill="#9c6944",outline="#50382b")
                else:
                    # De trás, apenas o cotovelo do fornilho passa pela bochecha.
                    dr.line((43,y-3,48,y-2),fill="#684635",width=2)
                    dr.ellipse((46,y-5,50,y-1),fill="#876047",outline="#50382b")
            elif nome=="bentinho_de_romeiro":
                dr.line([(24,y+1),(31+pos,y+13),(39,y+1)],fill="#a38c67")
                if frente:
                    dr.rounded_rectangle((28+pos,y+10,34+pos,y+16),radius=1,fill="#945c38",outline="#463a2c");dr.point((31+pos,y+12),fill="#ead29d")
            else:
                p=("#303946","#5e7481","#baa78a") if nome=="lenco_contra_fuligem" else ("#553940","#a77a73","#ecd2ab")
                dr.polygon([(22,y),(30,y+3),(41,y),(39,y+5),(31+pos,y+12),(27,y+8)],fill=p[1],outline=p[0])
                dr.line([(24,y+2),(31,y+5),(38,y+2)],fill=p[2])
                if nome=="plastrao_de_seda" and frente:dr.point((32+pos,y+6),fill="#ebc06b")
            if d in ESPELHOS: im=ImageOps.mirror(im)
            folhas.append(im)
        guardar(nome,folhas)


if __name__=="__main__":
    DESTINO.mkdir(parents=True,exist_ok=True)
    chapeleiro();costurar();capas();sapateiro();adornos()
