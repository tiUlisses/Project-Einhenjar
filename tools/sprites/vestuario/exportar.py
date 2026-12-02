"""Costura as folhas vestíveis a partir das pinturas originais de alfaiataria e chapelaria.

As 8 células de cada peça têm seu próprio corte, pala, iluminação e perspectiva.
A sola, a gola e o alto da cabeça são os pivôs usados pelo compositor do jogo.
"""
from pathlib import Path
import math
from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageOps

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
# contorno, sombra, meio-tom, luz, acabamento
CAPAS = {
    "capa_de_oleado": ("#332b25", "#514638", "#756447", "#9b8961", "#c8af76"),
    "opa_de_irmandade": ("#3d252b", "#74333a", "#9d4e50", "#bb7772", "#dfbc7d"),
    "capote_de_ronda": ("#222934", "#334159", "#516078", "#748499", "#c4a16c"),
    "capote_de_faroleiro": ("#302b39", "#384e56", "#507171", "#8ba398", "#f0c878"),
    "capa_pes_de_bode": ("#372a24", "#504039", "#84664b", "#ae8e65", "#d0b993"),
}
BOTAS = {
    # bico, cano, fecho, material
    "alpercatas_de_romeiro": (10, 4, "tiras", ("#38291e","#6e4933","#a77245","#d8a36b")),
    "tamancos_de_fundicao": (12, 6, "madeira", ("#302921","#59493a","#857159","#c5a273")),
    "perneiras_de_couro": (10, 13, "fivelas", ("#34251e","#644631","#956542","#d3a16e")),
    "botinas_de_ronda": (11, 9, "cadarco", ("#23272e","#454954","#696d76","#a2998c")),
    "botas_de_cano_alto_do_forte": (11, 15, "vivo", ("#29242b","#504143","#705452","#c8a16e")),
}
ROSTO = ("oculos_de_fundicao","lupa_de_afinador","mascara_de_fuligem","monoculo_de_lume_de_coracao")
PESCOCO = ("bentinho_de_romeiro","lenco_contra_fuligem","cachimbo_de_barro","plastrao_de_seda","bigode")


def celula():
    return Image.new("RGBA", (64, 64))


def recortes(nome):
    with Image.open(FONTE / nome) as src:
        src = src.convert("RGBA")
        w, h = src.size
        cortes = []
        for r in range(4):
            for c in range(4):
                p = src.crop((w*c//4, h*r//4, w*(c+1)//4, h*(r+1)//4))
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
            x=32-tam//2
            if nome=="flor": x+=(6,-10,-11,-12,-8,9,10,8)[d]
            cel=celula();cel.alpha_composite(im,(x,48+base-alt));celulas.append(cel)
        guardar(nome,celulas)


def capas():
    for n,(nome,p) in enumerate(CAPAS.items()):
        desenhos=[]
        for d,v in enumerate(VISTAS):
            im=celula();dr=ImageDraw.Draw(im)
            largura=(17,16,12,17,19)[v];desvio=(0,-4,-8,-4,0)[v]; top=16
            h=(38,37,38,43,31)[n]
            x=32+desvio; y=top+h
            dr.polygon([(27,top),(37,top),(42,top+6),(x+largura-3,y-7),(x+largura,y-2),(x+5,y),(x-1,y-2),(x-7,y+1),(x-largura,y-3),(x-largura+3,y-9),(23,top+7)],fill=p[1],outline=p[0])
            dr.polygon([(27,top+2),(31,top+4),(x-5,y-3),(x-largura+3,y-5)],fill=p[2])
            dr.polygon([(32,top+5),(37,top+4),(x+largura-4,y-4),(x+6,y-2)],fill=p[2])
            dr.line([(28,top+7),(x-7,y-4),(x-10,y-3)],fill=p[3],width=1)
            dr.line([(34,top+5),(x+4,y-5),(x+6,y-4)],fill=p[3],width=1)
            dr.line([(24,top+5),(29,top+1),(36,top+1),(40,top+4)],fill=p[3])
            if n==1:
                dr.line([(x-5,top+10),(x-2,y-7),(x+1,top+10)],fill=p[4]);dr.line([(x-6,top+16),(x+2,top+16)],fill=p[4])
            elif n==2:
                dr.line([(24,top+6),(28,top+8),(37,top+8),(41,top+5)],fill=p[4]);dr.point((32,top+9),fill=p[4])
            elif n==3:
                dr.line([(x-12,y-5),(x-4,y-3),(x+3,y-4),(x+12,y-4)],fill=p[4])
            elif n==4:
                for k in range(-11,12,3):
                    yy=y-5+abs(k)%3
                    dr.line((x+k,yy-4,x+k-2,yy+1),fill=p[3])
            if d in ESPELHOS: im=ImageOps.mirror(im)
            desenhos.append(im)
        guardar(nome,desenhos)


def sapateiro():
    for nome,(w,h,det,p) in BOTAS.items():
        for lado in (0,1):
            celulas=[]
            for d,v in enumerate(VISTAS):
                im=celula();dr=ImageDraw.Draw(im)
                largura=round(w*(.84,.94,1,.93,.78)[v]); base=48
                x=32-largura//2; t=1 if v in (1,2) else 0
                dr.polygon([(x+2,base-h),(x+largura-3,base-h-1),(x+largura-3,base-4),(x+largura-1+t,base-2),(x+largura-1,base),(x,base),(x,base-3),(x+2,base-5)],fill=p[1],outline=p[0])
                dr.line([(x+2,base-2),(x+largura-2,base-2)],fill=p[2]);dr.line((x+2,base-h+1,x+largura-4,base-h),fill=p[3])
                if det=="tiras":
                    dr.line((x+2,base-3,x+largura-4,base-1),fill=p[3]);dr.line((x+3,base-1,x+largura-4,base-3),fill=p[2])
                elif det=="madeira":
                    dr.line((x+1,base-1,x+largura-1,base-1),fill=p[3]);dr.line((x+2,base-4,x+largura-4,base-4),fill=p[2])
                elif det=="fivelas":
                    for yy in (base-8,base-5):dr.line((x+2,yy,x+largura-4,yy+1),fill=p[2]);dr.point((x+largura-4,yy+1),fill=p[3])
                elif det=="cadarco":
                    for yy in (base-6,base-4):dr.line((x+3,yy,x+largura-4,yy+1),fill=p[3])
                else:
                    dr.line((x+3,base-h+2,x+3,base-5),fill=p[2]);dr.point((x+largura-3,base-6),fill=p[3])
                if d in ESPELHOS or (v in (0,4) and lado==0):im=ImageOps.mirror(im)
                celulas.append(im)
            guardar(nome+("_esq" if lado==0 else "_dir"),celulas)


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
                    dr.line([(32+pos,y-3),(39+pos,y),(45+pos,y-1)],fill="#704331",width=2);dr.ellipse((43+pos,y-5,48+pos,y),fill="#9c6944",outline="#50382b")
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
